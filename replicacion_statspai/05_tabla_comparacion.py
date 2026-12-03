# ==============================================================================
# replicacion_statspai/05_tabla_comparacion.py
# Arma resultados/tabla_comparacion.md con los CSV de 02 (y de 03 y 04 si existen): original, StatsPAI y diferencia
# por estimación. Correr después de 02, 03 y 04, desde la raíz del repo.
# ==============================================================================
from pathlib import Path

import pandas as pd

RES = Path(__file__).resolve().parent / "resultados"


def g(x, d=6):
    return f"{x:.{d}f}"


def e(x):
    return f"{x:.1e}"


L = []
abc = pd.read_csv(RES / "comparacion_sdid_sc.csv")
nombres = {"A_sdid_pool": "A. SDID, pool de 18", "B_sdid_universo": "B. SDID, universo de 50",
           "C_sc_intercepto_pool": "C. Control sintético con intercepto, pool de 18"}
L += ["## A a C. SDID y control sintético (efecto de QF, error previo y lugar entre las carreras)", "",
      "N = carreras × 13 años (2007-2019). Sin error estándar: la inferencia del paper es el lugar de QF.", "",
      "| Estimación | Eslabón | ATT QF original | ATT QF StatsPAI | Diferencia | Máx. dif. ATT (todas) | "
      "Error previo QF orig. / StatsPAI | Lugar QF orig. / StatsPAI | Mismo orden |",
      "|---|---|---|---|---|---|---|---|---|"]
for _, r in abc.iterrows():
    L.append(f"| {nombres[r.estimacion]} | {r.eslabon} (desde {r.desde}) | {g(r.att_QF_original)} | {g(r.att_QF_statspai)} | "
             f"{e(r.dif_att_QF)} | {e(r.max_dif_att_todas)} | {g(r.pre_QF_original, 4)} / {g(r.pre_QF_statspai, 4)} | "
             f"{r.lugar_QF_original}/{r.unidades} / {r.lugar_QF_statspai}/{r.unidades} | {'sí' if r.orden_identico else 'no'} |")

D = pd.read_csv(RES / "D_event_study_comparacion.csv").set_index("termino")
L += ["", "## D. Event study de la matrícula, base 2017 (pool de 18, N = 234)", "",
      "| Año | Coef. original | Coef. StatsPAI | EE iid original | EE iid StatsPAI | EE agrupado original (plm HC1) | "
      "EE agrupado `sp.panel` | EE agrupado `sp.feols` (CRV1) | Razón feols / original |",
      "|---|---|---|---|---|---|---|---|---|"]
for t, r in D.iterrows():
    L.append(f"| {int(r.anio)} | {g(r.coef_original)} | {g(r.coef_panel)} | {g(r.se_iid_original)} | {g(r.se_iid_panel)} | "
             f"{g(r.se_agrupada_original)} | {g(r.se_agrupada_panel)} | {g(r.se_CRV1_feols)} | {r.razon_se_CRV1_feols_vs_original:.4f} |")
import json
M = json.load(open(RES / "D_event_study_meta.json"))
L += ["", f"Máxima diferencia en coeficientes: `sp.panel` {e(D.dif_coef_panel.abs().max())}, `sp.feols` "
      f"{e(D.dif_coef_feols.abs().max())}; en EE agrupado, `sp.panel` {e(D.dif_se_agrupada_panel.abs().max())}. "
      f"R² within: plm {g(M['r2_within_original_plm'], 4)}, `sp.panel` {g(M['r2_panel'], 4)}, `sp.feols` "
      f"{g(M['r2_within_feols'], 4)}. R² con los efectos fijos: lm {g(M['r2_lsdv_original'], 4)}, `sp.feols` "
      f"{g(M['r2_feols'], 4)}."]

E = pd.read_csv(RES / "E_elasticidades_comparacion.csv")
L += ["", "## E. Elasticidades al ingreso publicado (EE agrupado por carrera)", "",
      "| Estimación | Coef. original | Coef. StatsPAI | EE original (vcovCL HC1) | EE `sp.regress` | EE `sp.feols` | "
      "N orig. / StatsPAI | Carreras | R² orig. / StatsPAI |", "|---|---|---|---|---|---|---|---|---|"]
for _, r in E.iterrows():
    L.append(f"| {r.estimacion} | {g(r.coef_original)} | {g(r.coef_regress)} | {g(r.se_original_vcovCL_HC1)} | "
             f"{g(r.se_regress_cluster)} | {g(r.se_feols_CRV1)} | {r.n_original} / {r.n_statspai} | {r.clusters} | "
             f"{g(r.r2_original, 4)} / {g(r.r2_regress, 4)} |")
L += ["", f"Máxima diferencia con `sp.regress`: coeficiente {e(E.dif_coef_regress.abs().max())}, EE "
      f"{e(E.dif_se_regress.abs().max())}."]

if (RES / "C_diagnostico_sc_intercepto.csv").exists():
    C = pd.read_csv(RES / "C_diagnostico_sc_intercepto.csv")
    var = [c for c in C.columns if c.startswith("dif_")]
    t = C.groupby("eslabon")[var].agg(lambda s: s.abs().max())
    L += ["", "## Diagnóstico de C: máxima diferencia absoluta entre StatsPAI y cada variante de synthdid", "",
          "| Eslabón | " + " | ".join(v.replace("dif_", "") for v in var) + " |", "|---" * (len(var) + 1) + "|"]
    for esl, r in t.iterrows():
        L.append(f"| {esl} | " + " | ".join(e(r[v]) for v in var) + " |")

if (RES / "D_event_study_fixest_R.csv").exists():
    R = pd.read_csv(RES / "D_event_study_fixest_R.csv").set_index("termino")
    F = pd.read_csv(RES / "E_elasticidades_fixest_R.csv").set_index("estimacion")
    Ei = E.set_index("estimacion")
    L += ["", "## `sp.feols` (motor nativo) frente a `fixest::feols` de R", "",
          f"Event study: máx. dif. coeficiente {e((D.coef_feols - R.coef).abs().max())}, EE iid "
          f"{e((D.se_iid_feols - R.se_iid).abs().max())}, EE CRV1 {e((D.se_CRV1_feols - R.se_CRV1).abs().max())}. "
          f"Elasticidades: máx. dif. coeficiente {e((Ei.coef_feols - F.coef).abs().max())}, EE CRV1 "
          f"{e((Ei.se_feols_CRV1 - F.se_CRV1).abs().max())}, R² {e((Ei.r2_feols - F.r2).abs().max())}."]

V = pd.read_csv(RES / "validation_status.csv")
L += ["", "## validation_status de cada función usada", "", "| Función | validation_status | Evidencia | Referencia |",
      "|---|---|---|---|"]
for _, r in V.iterrows():
    L.append(f"| `{r.funcion}` | {r.validation_status} | {r.evidencia} | {r.referencia} |")

(RES / "tabla_comparacion.md").write_text("\n".join(L) + "\n", encoding="utf-8")
print("\n".join(L))
