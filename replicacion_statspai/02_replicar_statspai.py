# ==============================================================================
# replicacion_statspai/02_replicar_statspai.py
# Replica con StatsPAI 1.39.6 las estimaciones principales exportadas por 01_exportar_insumos.R y compara cada una
# con su resultado original. No toca scripts, datos ni resultados del pipeline en R.
#
#   A. SDID por eslabón en el pool de 18 (QF y sus 17 placebos)        sp.sdid
#   B. SDID por eslabón en el universo de 50                            sp.sdid
#   C. Control sintético con intercepto en el pool                      sp.synth(method="demeaned")
#   D. Event study de la matrícula, base 2017                           sp.panel (como plm), sp.feols, sp.event_study
#   E. Elasticidades al ingreso publicado (matrícula y postulaciones)   sp.regress (como lm + vcovCL), sp.feols
#
# sp.feols corre con backend="native": el backend por defecto (pyfixest, el de la paridad certificada con fixest)
# no está instalado.
#
# Correr desde la raíz del repo:  D:\Python\Python312\python.exe replicacion_statspai\02_replicar_statspai.py
# ==============================================================================
import json
import warnings
from pathlib import Path

import numpy as np
import pandas as pd
import statspai as sp

warnings.simplefilter("ignore")
BASE = Path(__file__).resolve().parent
INS, ORIG, RES = BASE / "insumos", BASE / "originales", BASE / "resultados"
RES.mkdir(exist_ok=True)

QF_POOL, QF_UNI = "QUIMICA Y FARMACIA", "Química y Farmacia"
FECHAS = {"demanda": 2015, "programas": 2018, "matricula": 2018}


def leer(nombre, carpeta=INS):
    return pd.read_csv(carpeta / nombre, encoding="utf-8")


# --- A, B y C: una estimación por unidad tratada (QF y cada placebo, con QF fuera de los donantes) ---------------
def pre_rmspe(Y, tratada, omega, lam, inicio):
    """Error previo como en R: brecha = Y_tr - (omega'Y_co + sum(lambda * (Y_tr - omega'Y_co) en el período previo))."""
    sc = (Y.loc[omega.index].mul(omega, axis=0)).sum(axis=0)
    pre_anios = [a for a in Y.columns if a < inicio]
    cf = sc + float((lam.reindex(pre_anios).fillna(0) * (Y.loc[tratada, pre_anios] - sc[pre_anios])).sum())
    gap = Y.loc[tratada] - cf
    return float(np.sqrt(np.mean(gap[pre_anios] ** 2)))


def ajustar(d, tratada, donantes, inicio, estimador):
    sub = d[d.carrera.isin([tratada] + donantes)].copy()
    Y = sub.pivot(index="carrera", columns="anio", values="valor")
    if estimador == "sdid":
        sub["treat"] = ((sub.carrera == tratada) & (sub.anio >= inicio)).astype(int)
        r = sp.sdid(sub, outcome="valor", unit="carrera", time="anio", treat="treat", se_method="noinference")
        assert r.model_info["design"] == "block"  # una cohorte: columnas = año de adopción
        omega = r.model_info["unit_weights"][inicio]
        lam = r.model_info["time_weights"][inicio]
    else:  # control sintético de-mediado: pesos de unidad en el simplex, intercepto y lambda = 1/T0
        r = sp.synth(sub, outcome="valor", unit="carrera", time="anio", treated_unit=tratada,
                     treatment_time=inicio, method="demeaned", placebo=False)
        w = r.model_info["weights"]
        omega = pd.Series(w["weight"].values, index=w["unit"].values)
        pre_anios = [a for a in Y.columns if a < inicio]
        lam = pd.Series(1 / len(pre_anios), index=pre_anios)
    return float(r.estimate), pre_rmspe(Y, tratada, omega, lam, inicio)


def todas(d, unidades, foco, inicio, estimador):
    otras = [u for u in unidades if u != foco]
    filas = []
    for u in [foco] + otras:
        donantes = otras if u == foco else [x for x in otras if x != u]
        att, pre = ajustar(d, u, donantes, inicio, estimador)
        filas.append({"carrera": u, "att": att, "pre": pre})
    return pd.DataFrame(filas)


def lugar(ef, foco):
    return int((ef >= ef[foco] - 1e-12).sum())


def comparar_cadena(nombre, insumo, original, foco, estimador):
    datos, orig = leer(insumo), leer(original, ORIG)
    filas = []
    for esl, inicio in FECHAS.items():
        d = datos[datos.eslabon == esl]
        unidades = sorted(d.carrera.unique(), key=lambda x: (x != foco, x))
        sp_res = todas(d, unidades, foco, inicio, estimador).set_index("carrera")
        o = orig[orig.eslabon == esl].set_index("carrera").loc[sp_res.index]
        ef_o, ef_s = o["att"], sp_res["att"]
        filas.append({
            "estimacion": nombre, "eslabon": esl, "desde": inicio, "unidades": len(unidades),
            "obs_por_ajuste": d.anio.nunique() * len(unidades) - d.anio.nunique(),
            "att_QF_original": ef_o[foco], "att_QF_statspai": ef_s[foco], "dif_att_QF": ef_s[foco] - ef_o[foco],
            "max_dif_att_todas": float((ef_s - ef_o).abs().max()),
            "pre_QF_original": o.loc[foco, "pre"], "pre_QF_statspai": sp_res.loc[foco, "pre"],
            "max_dif_pre_todas": float((sp_res["pre"] - o["pre"]).abs().max()),
            "lugar_QF_original": lugar(ef_o, foco), "lugar_QF_statspai": lugar(ef_s, foco),
            "orden_identico": list(ef_o.sort_values(ascending=False).index) == list(ef_s.sort_values(ascending=False).index),
        })
        sp_res.assign(eslabon=esl).to_csv(RES / f"{nombre}_{esl}_todas.csv", encoding="utf-8")
    return pd.DataFrame(filas)


print("A. SDID en el pool de 18...")
A = comparar_cadena("A_sdid_pool", "pool_eslabones.csv", "sdid_pool.csv", QF_POOL, "sdid")
print("B. SDID en el universo de 50...")
B = comparar_cadena("B_sdid_universo", "universo_eslabones.csv", "sdid_universo.csv", QF_UNI, "sdid")
print("C. Control sintético con intercepto en el pool...")
C = comparar_cadena("C_sc_intercepto_pool", "pool_eslabones.csv", "sc_int_pool.csv", QF_POOL, "sc")
ABC = pd.concat([A, B, C], ignore_index=True)
ABC.to_csv(RES / "comparacion_sdid_sc.csv", index=False, encoding="utf-8")

# Error estándar que StatsPAI reporta para QF por defecto (placebo, 200 repeticiones). El paper no lo usa: su
# inferencia es el lugar de QF entre las carreras. Se informa para que quede a la vista qué devuelve la función.
se_info = []
pool = leer("pool_eslabones.csv")
for esl, inicio in FECHAS.items():
    d = pool[pool.eslabon == esl]
    r = sp.sdid(d, outcome="valor", unit="carrera", time="anio", treated_unit=QF_POOL, treatment_time=inicio,
                se_method="placebo", n_reps=200, seed=2026)
    se_info.append({"eslabon": esl, "att": r.estimate, "se_placebo_statspai": r.se, "n_obs": r.n_obs})
pd.DataFrame(se_info).to_csv(RES / "sdid_pool_qf_se_placebo_statspai.csv", index=False, encoding="utf-8")

# --- D. Event study, base 2017 --------------------------------------------------------------------------------
print("D. Event study...")
es = leer("panel_event_study.csv")
anios = [a for a in range(2007, 2020) if a != 2017]
for a in anios:
    es[f"d{a}"] = ((es.carrera == QF_POOL) & (es.anio == a)).astype(int)
dums = " + ".join(f"d{a}" for a in anios)
# Como el original: plm within con efectos de carrera y dummies de año como regresores
pa_iid = sp.panel(es, f"logm ~ {dums} + C(anio)", entity="carrera", time="anio", method="fe")
pa_cl = sp.panel(es, f"logm ~ {dums} + C(anio)", entity="carrera", time="anio", method="fe", cluster="entity")
# Como fixest: los dos efectos fijos absorbidos
fx_iid = sp.feols(f"logm ~ {dums} | carrera + anio", es, vcov="iid", backend="native")
fx_cl = sp.feols(f"logm ~ {dums} | carrera + anio", es, vcov={"CRV1": "carrera"}, backend="native")
# El envoltorio de event study (una sola tratada, fecha 2018, base 2017 = período relativo -1)
es["g"] = np.where(es.carrera == QF_POOL, 2018, np.nan)
try:
    m_es = sp.event_study(es, y="logm", treat_time="g", time="anio", unit="carrera", window=(-11, 1), ref_period=-1,
                          cluster="carrera")
    det = m_es.detail.copy()
except Exception as e:  # se informa sin detener la comparación
    m_es, det = None, pd.DataFrame({"error": [str(e)[:500]]})
det.to_csv(RES / "D_event_study_envoltorio_detalle.csv", index=False, encoding="utf-8")

o = leer("event_study.csv", ORIG).set_index("termino")
v = list(o.index)
n, G = int(o["n"].iloc[0]), es.carrera.nunique()
k_plm = len(anios) + 12          # plm within: 12 dummies QF x año y 12 dummies de año
k_fx = len(anios) + 12 + 1       # fixest: 12 regresores + 12 niveles de año + 1; la carrera, anidada en el cluster, no cuenta
f_plm, f_fx = n / (n - k_plm), G / (G - 1) * (n - 1) / (n - k_fx)
D = pd.DataFrame({
    "anio": o["anio"], "coef_original": o["coef"],
    "coef_panel": pa_iid.params[v].values, "coef_feols": fx_iid.params[v].values,
    "se_iid_original": o["se_iid"], "se_iid_panel": pa_iid.std_errors[v].values, "se_iid_feols": fx_iid.std_errors[v].values,
    "se_agrupada_original": o["se_agrupada"], "se_agrupada_panel": pa_cl.std_errors[v].values,
    "se_CRV1_feols": fx_cl.std_errors[v].values,
})
D["se_CRV1_feols_con_correccion_plm"] = D.se_CRV1_feols * np.sqrt(f_plm / f_fx)
for c in ["coef_panel", "coef_feols"]:
    D[f"dif_{c}"] = D[c] - D.coef_original
D["dif_se_iid_panel"] = D.se_iid_panel - D.se_iid_original
D["dif_se_iid_feols"] = D.se_iid_feols - D.se_iid_original
D["dif_se_agrupada_panel"] = D.se_agrupada_panel - D.se_agrupada_original
D["razon_se_CRV1_feols_vs_original"] = D.se_CRV1_feols / D.se_agrupada_original
D["dif_se_feols_corregida"] = D.se_CRV1_feols_con_correccion_plm - D.se_agrupada_original
if m_es is not None and "estimate" in det.columns:
    rel = {a: a - 2018 for a in anios}
    col_t = [c for c in det.columns if c in ("relative_time", "rel_time", "event_time", "period")]
    if col_t:
        dd = det.set_index(col_t[0])
        D["coef_event_study"] = [float(dd.loc[rel[a], "estimate"]) if rel[a] in dd.index else np.nan for a in D.anio]
        D["dif_coef_event_study"] = D.coef_event_study - D.coef_original
D.to_csv(RES / "D_event_study_comparacion.csv", encoding="utf-8")
D_meta = {"n_original": n, "n_panel": int(pa_iid.data_info.get("nobs", -1)) if hasattr(pa_iid, "data_info") else None,
          "df_resid_original": int(o["df_resid"].iloc[0]),
          "r2_within_original_plm": float(o["r2_within"].iloc[0]), "r2_panel": pa_iid.diagnostics.get("R-squared"),
          "r2_lsdv_original": float(o["r2_lsdv"].iloc[0]), "r2_feols": fx_iid.diagnostics.get("R-squared"),
          "r2_within_feols": fx_iid.diagnostics.get("R-squared (within)"),
          "factor_plm_HC1": f_plm, "factor_fixest_CRV1": f_fx, "k_plm": k_plm, "k_fixest": k_fx, "G": G}

# --- E. Elasticidades al ingreso publicado ---------------------------------------------------------------------
print("E. Elasticidades...")
oe = leer("elasticidades.csv", ORIG).set_index("estimacion")
E_filas = []
for nombre in ["matricula", "postulaciones"]:
    p = leer(f"panel_{nombre}.csv").sort_values(["generica", "anio_t"])
    p["d_y"] = p.groupby("generica")["l_y"].diff()
    p["d_ing"] = p.groupby("generica")["l_ing"].diff()
    q = p.dropna(subset=["d_y"])
    modelos = {
        "efectos fijos": dict(
            var="l_ing", datos=p,
            reg=sp.regress("l_y ~ l_ing + C(generica) + C(anio_t)", p, cluster="generica"),
            reg_iid=sp.regress("l_y ~ l_ing + C(generica) + C(anio_t)", p),
            fx=sp.feols("l_y ~ l_ing | generica + anio_t", p, vcov={"CRV1": "generica"}, backend="native")),
        "primeras diferencias": dict(
            var="d_ing", datos=q,
            reg=sp.regress("d_y ~ d_ing + C(anio_t)", q, cluster="generica"),
            reg_iid=sp.regress("d_y ~ d_ing + C(anio_t)", q),
            fx=sp.feols("d_y ~ d_ing | anio_t", q, vcov={"CRV1": "generica"}, backend="native")),
    }
    for etiqueta, M in modelos.items():
        orow, var = oe.loc[f"{nombre} {etiqueta}"], M["var"]
        nn, kk = int(orow["n"]), int(orow["k"])
        E_filas.append({
            "estimacion": f"{nombre} {etiqueta}",
            "coef_original": orow["coef"], "coef_regress": float(M["reg"].params[var]), "coef_feols": float(M["fx"].params[var]),
            "se_original_vcovCL_HC1": orow["se_vcovCL_HC1"], "se_regress_cluster": float(M["reg"].std_errors[var]),
            "se_feols_CRV1": float(M["fx"].std_errors[var]),
            "se_iid_original": orow["se_iid"], "se_iid_regress": float(M["reg_iid"].std_errors[var]),
            "n_original": nn, "n_statspai": len(M["datos"]), "k_original": kk, "clusters": int(orow["clusters"]),
            "r2_original": orow["r2"], "r2_regress": float(M["reg"].diagnostics.get("R-squared", np.nan)),
            "r2_feols": float(M["fx"].diagnostics.get("R-squared", np.nan)),
        })
E = pd.DataFrame(E_filas)
E["dif_coef_regress"] = E.coef_regress - E.coef_original
E["dif_coef_feols"] = E.coef_feols - E.coef_original
E["dif_se_regress"] = E.se_regress_cluster - E.se_original_vcovCL_HC1
E["dif_se_feols"] = E.se_feols_CRV1 - E.se_original_vcovCL_HC1
E["razon_se_feols_vs_original"] = E.se_feols_CRV1 / E.se_original_vcovCL_HC1
E.to_csv(RES / "E_elasticidades_comparacion.csv", index=False, encoding="utf-8")

# --- validation_status de cada función usada -------------------------------------------------------------------
V = []
for f in ["sdid", "synth", "demeaned_synth", "panel", "feols", "event_study", "regress"]:
    dsc = sp.describe_function(f)
    ev = dsc.get("evidence") or {}
    V.append({"funcion": f, "validation_status": dsc.get("validation_status"), "stability": dsc.get("stability"),
              "evidencia": ev.get("status"), "referencia": ev.get("reference"),
              "versiones_referencia": json.dumps(ev.get("reference_versions"), ensure_ascii=False),
              "tolerancia": ev.get("tolerance"), "limitaciones": " | ".join(dsc.get("limitations") or [])})
pd.DataFrame(V).to_csv(RES / "validation_status.csv", index=False, encoding="utf-8")
json.dump(D_meta, open(RES / "D_event_study_meta.json", "w"), indent=1)

pd.set_option("display.width", 250, "display.max_columns", 30)
print("\n=== A-C: SDID y control sintético ===")
print(ABC[["estimacion", "eslabon", "att_QF_original", "att_QF_statspai", "dif_att_QF", "max_dif_att_todas",
           "max_dif_pre_todas", "lugar_QF_original", "lugar_QF_statspai", "orden_identico"]].to_string(index=False))
print("\n=== D: event study ===")
print(D.round(6).to_string())
print(D_meta)
print("\n=== E: elasticidades ===")
print(E.round(6).to_string(index=False))
print("\n=== validation_status ===")
print(pd.DataFrame(V)[["funcion", "validation_status", "evidencia", "referencia"]].to_string(index=False))
