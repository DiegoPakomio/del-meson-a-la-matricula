# Pre-registro interno — Control Sintético (Synthetic DiD) para matrícula de QF

**Fecha de fijación:** 2026-08-16
**Autor:** Diego Pakomio
**Estado del análisis al momento de fijar:** el gap post-2014 (QF real vs. QF
sintético) **NO ha sido estimado ni mirado**. Este documento se commitea en su
propio commit, con timestamp, ANTES de que exista cualquier script de estimación
SCM del efecto. El git log es la evidencia del orden.

> **INTEGRIDAD (registro de provenance).** Este pre-registro fija estimador,
> transformación, ventana, donor pool e inferencia ANTES de ver el efecto. La
> estimación reportará el signo y la magnitud que salgan, **con la misma
> prominencia**, sea positivo, nulo o negativo. No se cambiará el estimador, la
> ventana ni el pool en función del resultado. Si el QF sintético absorbe el boom
> sectorial y el gap se cierra, se reporta tal cual.

---

## 0. Estatus epistémico (leer primero)

Este diseño es **secundario, post-hoc y NO pre-registrado externamente**. Se
adoptó en la sesión 2026-08-15, DESPUÉS de correr el test de Hagemann (que dejó
matrícula en "sugestiva-no-concluyente", QF rank 2/18). El pivote a SCM no busca
dar vuelta ese resultado: busca aplicar el **estimador canónico** para la
estructura del problema (1 tratado + donor pool + intervención agregada), que es
lo que Hagemann parchaba a mano. Todo output debe etiquetar este análisis como
**secundario / post-hoc**. La identificación primaria declarada del proyecto
sigue siendo el event-study de matrícula con su inferencia robusta (scripts 03,
08); SCM entra como el estimador estructuralmente correcto, no como un rescate.

---

## 1. Estimador primario

**Synthetic Difference-in-Differences (SDID)**, Arkhangelsky, Athey, Hirshberg,
Imbens & Wager (2021, *American Economic Review*). Implementación: paquete
`synthdid` 0.0.9 (repo `synth-inference/synthdid`, GitHub; instalado y verificado
2026-08-16, reproduce el ATT canónico de Prop 99 = −15.6).

**Por qué SDID y no Abadie clásico (justificado por el diagnóstico de viabilidad,
PASO 1, scripts 16-17):** QF es el programa más chico del pool (792 matrículas en
2013) y cae **fuera del casco convexo** de los donantes en los años pre-2014, lo
que vuelve **inviable** el SC clásico en niveles (RMSPE pre 0.28, pesos perversos
que cargan 91% en el donante contaminado). SDID incorpora **efectos fijos de
unidad nativos**: absorbe el problema de nivel (que QF sea chica) vía el intercepto
de unidad, exactamente lo que el de-mediado manual resolvía en el script 17
(RMSPE pre 0.28 → 0.01, Obstetricia de 91% a 5% por sí sola). Por eso SDID es la
elección *principista*, no de conveniencia. Además SDID pondera también los
**períodos pre** (time weights), mitigando el sobreajuste a años pre irrelevantes.

**SDID puro, SIN covariables** (decisión de Diego, 2026-08-16): solo trayectoria
de outcome. Con 7 años pre y ajuste ya dominado por el de-mediado nativo, meter
covariables agrega grados de libertad y ruido sin ganancia de identificación.

---

## 2. Outcome, transformación y panel

- **Outcome:** matrícula de **primer año** (filtro `anio_ing_carr_ori ==
  cat_periodo`, para excluir matrícula renovada de cohortes antiguas).
- **Transformación:** `log(matrícula)`. Se alimenta a `synthdid` como matriz
  unidades × años en niveles-log; SDID hace el de-mediado (efectos fijos de
  unidad y tiempo) internamente. **No** se de-media a mano.
- **Panel congelado:** `data/processed/panel_matricula_ampliado_2007_2025.rds`,
  producido por `scripts/10_construccion_panel_ampliado_hagemann.R`. Pool
  **congelado en commit `baaf3df`**; reglas de medición D0/D5/D6/D9 resueltas
  (fold-in de la cola LICENCIATURA en TODAS las carreras; Tec. Médica =
  paraguas + todas las menciones; Contador Auditor = 8 glosas; sin Ing. en
  Alimentos). Detalle en `docs/pool_control_hagemann_preespecificado.md`.

---

## 3. Unidades: 1 tratada + 17 donantes (donor pool)

**Tratada (1):** Química y Farmacia.

**Donor pool (17), congelado ex ante — NO se agrega ni saca ninguna en función
del resultado:**

| Tier | Carreras |
|---|---|
| 5 originales | Derecho · Ing. Comercial · Ing. Civil Industrial · Medicina · Odontología |
| Tier A (salud/ciencia licenciada) | Enfermería · Kinesiología · Nutrición y Dietética · Tecnología Médica · Fonoaudiología · Terapia Ocupacional · Medicina Veterinaria · Obstetricia y Puericultura |
| Tier B (oferta elástica) | Psicología · Contador Auditor · Arquitectura · Ing. en Construcción |

**Total: 18 unidades (1 + 17).**

**Exclusiones ex ante (documentadas, NO revisables por resultado):**
- **Bioquímica y Química:** fuera por **SUTVA** (sustitutos cercanos; si la ley
  desvió estudiantes hacia QF desde ahí, contaminarían el contrafactual).
- **Pedagogías:** shock propio (Carrera Docente 2016) → violaría paralelismo.
- **Obstetricia y Puericultura y Terapia Ocupacional SE QUEDAN** aunque en
  Hagemann superaran o igualaran a QF. Sacarlas a mano sería violación de
  pre-especificación. SDID las pesará según ajuste de forma; si su momentum
  propio (pre-tendencia +16%/año y +27%/año, scripts 12-15) las vuelve malos
  donantes, el método las castiga solo, sin intervención manual.

---

## 4. Ventana temporal

- **Año de tratamiento:** 2014 (entrada en vigor de la Ley 20.724).
- **Pre-período:** 2007–2013 (7 años). Base para las time weights y para el
  chequeo visual de ajuste pre.
- **Post-período (bloque de tratamiento):** **2014–2019** (6 años), truncado
  **antes de la pandemia (2020)** y de la 2ª ola de aperturas (2023-2024),
  demasiado tardía para atribuirse a 2014 y confundida con el boom
  post-pandemia de carreras de salud.

---

## 5. Estimando primario e inferencia

**Estimando primario:** el **ATT agregado** de SDID sobre el bloque post
**2014–2019** completo (un escalar). Es el gap promedio QF real − QF sintético en
el post-período. Es el más conservador: promedia adentro los años de rezago
institucional (2014–2015, efecto ≈ 0 esperado porque los programas nuevos aún no
abren), lo que **diluye** el efecto a la baja.

**Estimando secundario, PRE-COMPROMETIDO ahora (no es sub-ventana elegida ex
post):** el **ATT agregado sobre 2016–2019** (la 1ª ola de aperturas). Se declara
ex ante porque el rezago de 2–5 años para diseñar y acreditar un programa nuevo
es una característica del mecanismo **documentada ANTES de este análisis**
(hallazgo 1, "dos olas": la 1ª ola se concentra en 2016–2019). No se elige la
ventana tras ver el gap; se pre-registra una **predicción teórica falsable** de
que el efecto se concentra ahí. Ambos estimandos (2014–2019 y 2016–2019) se
**reportan siempre**, con el bloque completo como primario. No se pre-registra
ningún otro recorte.

**Reporte descriptivo acompañante (no inferencial):** la **trayectoria del gap
año a año** 2007–2019, para (i) inspección visual del ajuste pre (¿el sintético
calza a QF antes de 2014?) y (ii) dinámica post (¿el gap aparece con el rezago
institucional esperado o de golpe?). Esto NO es un test, es diagnóstico.

**Inferencia primaria: placebo in-space (permutación de rearrangement).**
Se reasigna el "tratamiento" a cada uno de los 17 donantes, se re-estima el SDID
para cada placebo con el mismo pool (dejando fuera la unidad-placebo del rol de
donante), y se **rankea** el ATT de QF entre las 18 estimaciones. El p-value es
el rango exacto:
- **Piso de resolución: p ≈ 1/18 ≈ 0.056** (mínimo alcanzable con 18 unidades).
  QF alcanza el piso solo si es la unidad **más extrema** de las 18.
- Test **de dos colas por defecto** (rank de |ATT|), reportando también la
  cola con signo. Justificación: a diferencia de Hagemann (una cola, QF>todos),
  acá NO pre-comprometemos el signo — el estatus post-hoc obliga a admitir que
  el efecto podría ser nulo o negativo, y la inferencia debe poder detectar
  ambos.

**Inferencia suplementaria (reportada, no primaria):** la SE placebo nativa de
`synthdid` (`vcov(est, method="placebo")`), como referencia. Con 1 tratado el
jackknife no aplica; se documenta que no se usa.

---

## 6. Reglas anti-jardín-de-senderos (vinculantes)

1. **Solo SDID como primario.** NO se corren SDID, Augmented SCM (Ben-Michael et
   al.) y scpi (Cattaneo et al.) para después elegir el más favorable. AugSCM y/o
   scpi pueden correrse **únicamente** como robustez explícitamente etiquetada, y
   su resultado se reporta **exista o no** concordancia con SDID.
2. **Pool congelado.** Ninguna carrera entra o sale por su efecto sobre el
   resultado (§3).
3. **Ventanas congeladas.** Solo dos estimandos, ambos fijados ex ante en §5:
   ATT 2014–2019 (primario) y ATT 2016–2019 (secundario, teórico). No se extiende
   el post más allá de 2019 ni se prueba ningún otro recorte para
   maximizar/minimizar el gap.
4. **Sin covariables** (§1). No se agregan predictores para mejorar el ajuste.
5. **Sin selección de transformación.** log(matrícula), no niveles ni per-cápita
   ni otra escala elegida ex post.
6. **Signo reportado con igual prominencia.** El resultado central del abstract
   y las conclusiones refleja el signo estimado, sea cual sea.

---

## 7. Interpretación pre-comprometida (qué significará cada resultado)

Fijado ANTES de estimar, para no racionalizar ex post:

- **Gap positivo grande + placebo rank bajo (p→0.056) + ajuste pre limpio:**
  apoyo causal fuerte; QF subió más que cualquier contrafactual sintético
  creíble. Sería el resultado más favorable — y hay que sospecharlo justamente
  por eso (¿el sintético no logró absorber el boom por falta de buenos donantes?).
- **Gap chico/nulo + QF sintético que sube post-2014:** el contrafactual absorbió
  el boom sectorial de salud → confirma la lectura de Hagemann ("efecto no
  separable del boom"). **Resultado esperado como modal** dado lo que mostraron
  las pre-tendencias del pool. Se reporta como el hallazgo honesto, no como
  fracaso.
- **Gap negativo:** QF creció menos que su sintético → contradiría el mecanismo;
  se reporta y se discute como tensión (paralelo al patrón negativo de titulados
  2014-2021).
- **Ajuste pre malo (RMSPE pre alto / trayectoria pre que no calza):** el diseño
  no identifica; se reporta la no-viabilidad y SCM queda como intento
  documentado, sin leer el gap post como causal. (PASO 1 sugiere ajuste viable,
  pero con caveats: planitud lograda por cancelación de donantes, frágil.)

---

## 8. Qué NO se hará

- No se mirará el gap post-2014 hasta que este documento esté commiteado.
- No se correrán variantes de estimador/ventana/pool para elegir la más
  favorable.
- No se reescribirá este pre-registro después de estimar. Correcciones (si las
  hay) van en un commit posterior fechado, dejando este intacto en el historial.

---

## 9. Plan de ejecución posterior (referencia, fuera del alcance de este doc)

- **PASO 3:** estimar SDID (ATT agregado + trayectoria del gap). Script 18.
- **PASO 4:** inferencia placebo in-space (§5). Script 19.
- **PASO 5:** robustez declarada (AugSCM y/o scpi) y contraste con Hagemann.
