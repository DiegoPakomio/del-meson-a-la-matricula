# Scripts

Los scripts del proyecto (01 a 144 al 2026-12-01; el próximo número libre es el 145), agrupados por lo que hacen. El
detalle de resultados está en `docs/hallazgos.md`; acá está qué corre cada uno y por qué existe. Los scripts de
análisis que se cerraron sin entrar al paper se conservan porque respaldan una entrada de `docs/hallazgos.md`.

## Qué script genera cada figura del manuscrito

Actualizado el 2026-10-07 con la reescritura de V, VI, VII y el apéndice: las figuras 1 a 4 de la versión con la ley en
2014 salieron del cuerpo, y las del cuerpo y del apéndice se renumeraron por orden de primera cita. La curva de especificaciones del 119 entró como Figura A1 el mismo día (la cita la Sección VI) y las demás del apéndice se corrieron un número. Después (2026-10-07), el event-study de la matrícula pasó de Figura 2 a Figura A2, las del cuerpo se corrieron un número hacia arriba y las del apéndice uno hacia abajo; las de la ley en 2014 (placebos en el tiempo y leave-one-donor-out) pasaron al apéndice en línea (`papers/apendice_en_linea.md`) como AL1 y AL2. Más tarde el mismo día, la cadena en lugares del script 125 entró como Figura 1 (pool y universo), la de las brechas año a año del 118 pasó a Figura A1 (la cita la Sección VI) y las demás del apéndice se corrieron un número. Después, QF y su contrafactual en los cuatro eslabones del pool (script 126) entró como Figura 2; la antigua Figura 3 ("plan A" y su sintético, script 102) salió porque es su panel de arriba a la derecha, y la del ingreso relativo pasó de 2 a 3. La versión del universo (`cadena_qf_sintetico_universo.png`, script 126) entró como Figura A2, citada en el párrafo del universo de VI, y las del apéndice desde la A2 se corrieron un número. Con la versión al grano (2026-10-08, `docs/esqueleto_version_al_grano.md`), las Figuras 3 a 6 del cuerpo pasaron al apéndice y todas las del apéndice se renumeraron por orden de primera cita (A1 a A16). Los rótulos "plan A" de las figuras de los scripts 118, 119 y 126 pasaron a "% en primera preferencia" y "fracción en primera preferencia" el mismo día; los scripts se corrieron de nuevo con sus guardas y los números no cambian. Después, la cadena con placebos afinados carrera por carrera (script 127) entró como Figura A4, citada en el párrafo de la búsqueda de especificación de VI, y las del apéndice desde la A4 se corrieron un número (A1 a A17). Con el apéndice corto (2026-10-08, plan aprobado por Diego), la participación en el sistema, Google, el corte frente a los donantes y la serie de cupos del mercado completo pasaron al apéndice en línea como AL3 a AL6 (con el Cuadro AL4, que era el A4), y las del apéndice del paper quedaron de A1 a A13; el Cuadro A5 pasó a A4. Con el menú afinado completo (2026-10-10, hallazgo 1cv), la figura de cada carrera en todas las especificaciones (script 131) entró como Figura 3; la curva de las 63 especificaciones del 119 dejó la Figura A3 a la curva del menú completo, y la Figura A4 pasó a la versión del 131. El cuadro de las medidas del menú entró como Cuadro A2 (lo cita V) y los demás del apéndice se corrieron un número: A3 rivales, A4 aperturas por carrera, A5 versiones anteriores. Con el recorte del apéndice (2026-10-10, Diego), las Figuras A9 a A12 pasaron al apéndice en línea como AL9, AL10, AL7 y AL8, con las secciones que las citaban, y la A13 pasó a A9.

El 2026-10-18 (tarea E1 del plan de mejora) el manuscrito pasó a la cadena con una sola fecha: las Figuras 1 y 2 del
cuerpo son nuevas, la antigua Figura 3 pasó a A2, y las antiguas A1 y A2 (la versión con fechas por eslabón) pasaron a
A10 y A11.

| Figura | Archivo | Script |
|---|---|---|
| 1 | `evolucion_qf_2007_2026.png` | 144 (datos del 136) |
| 2 | `cadena_fecha_unica_brechas.png` | 134 |
| A1 | `evolucion_qf_indice_pool.png` | 144 (datos del 136) |
| A2 | `cadena_menu_completo.png` | 131 (datos del 130) |
| A3 | `cadena_curva_menu_completo.png` | 131 (datos del 130) |
| A4 | `cadena_afinada_mejores_completo.png` | 131 (datos del 130) |
| A5 | `ingreso_1er_anio_qf_con_2009.png` | 59 |
| A6 | `reversion_ingreso_1er_anio_apendice.png` | 59 |
| A7 | `cadena_fraccion_primera_sustitutos.png` | 102 (datos de los 85 y 86) |
| A8 | `cadena_fraccion_primera_ingreso.png` | 102 (datos del 100) |
| A9 | `cadena_calendario_event_study_2017.png` | 112 |
| A10 | `cadena_calendario_qf_programas.png` | 118 |
| A11 | `cadena_qf_sintetico_universo.png` | 126 |
| AL1 (apéndice en línea) | `cadena_placebos_tiempo_matricula.png` | 102 (datos del 99) |
| AL2 (apéndice en línea) | `scm_leave_one_out.png` | 20 |
| AL3 (apéndice en línea) | `demre_participacion_indexada.png` | 32 |
| AL4 (apéndice en línea) | `google_trends_interes_carrera.png` | 61 |
| AL5 (apéndice en línea) | `demre_corte_qf_vs_donantes.png` | 25 |
| AL6 (apéndice en línea) | `cupos_vs_preferencias_qf.png` | 35 |
| AL7 (apéndice en línea) | `demre_cupos_ofrecidos_vs_demandados_incumbentes.png` | 33 |
| AL8 (apéndice en línea) | `cadena_descomposicion_corte.png` | 102 (datos del 93) |
| AL9 (apéndice en línea) | `reversion_momento_qf_vs_programas.png` | 54 |
| AL10 (apéndice en línea) | `reversion_magnitud_carreras.png` | 54 |
| Fuera del manuscrito | desde el 2026-10-18: `cadena_lugares_pool_universo.png` (125) y `cadena_qf_sintetico_pool.png` (126); desde el 2026-10-07: `cadena_fraccion_primera_sdid.png` (102), `event_study_matricula_pool18.png` (28), `scm_sdid_matricula.png` (18), `scm_placebo_inspace.png` (19), `sdid_incumbentes_gap.png` (23) | |

Cuadros desde el 2026-10-18: 1 las reglas de decisión (V); 2 la cadena con una sola fecha (VI); antes, 1 la cadena con calendario (VI); 2 implicaciones y evidencia (VII); 3 las aperturas frente a
las señales públicas (VII.E, sin script: fechas de fuentes documentales); A1 pool de comparación; A2 cada eslabón frente a
su rival; A3 participación en el pool de postulantes; A4 aperturas; A5 versiones anteriores de la matrícula y de la cadena.
En el apéndice en línea: AL1 a AL3, la matrícula con la ley en 2014 (estimadores, composición del pool, universo), que
eran los Cuadros A6 a A8.

Los scripts 03-09 y 30 (event-study de 6 carreras, titulados, Superintendencia) son de la etapa previa al pool de 18 o
de resultados que salieron del paper; se conservan por trazabilidad.

## Paneles base (01-02)

- `01_construccion_panel.R`: construye panel de titulados 2007-2024, 6 carreras, filtro
  `nivel_global=="Pregrado"` + `nivel_carrera_1 %in% c("Profesional Con Licenciatura","Profesional Sin Licenciatura")`.
  Incluye la normalización del nombre de carrera que corrige el bug de la glosa de U. de Chile.
  Guarda `panel_titulados_2007_2024.rds` y `titulados_microdatos_2007_2024.rds`.
- `02_construccion_panel_matricula.R`: igual pero matrícula de PRIMER año. Filtro clave:
  `anio_ing_carr_ori == cat_periodo`, para excluir matrícula renovada de cohortes antiguas. Guarda
  `panel_matricula_2007_2024.rds` y `matricula_microdatos_2007_2024.rds`.

## Event-studies iniciales sobre 6 carreras (03-04)

- `03_event_study_matricula.R`: event-study formal con `plm`, efectos fijos de carrera y año, dummies
  de interacción tratamiento×año construidas A MANO (no con `factor()` automático). Ventana 2007-2019,
  base 2013.
- `04_event_study_titulados.R`: misma lógica, ventana completa 2007-2024 (titulados tiene rezago
  largo y necesita más años para que el efecto pueda verse).

## Registro de Superintendencia — descartado del diseño causal (05-07)

- `05_construccion_panel_control_supersalud.R`, `06_event_study_supersalud.R`,
  `07_panel_supersalud_organico.R`: panel de control, event-study y panel "orgánico" que filtra el
  backlog de digitalización. Se conservan, pero el outcome quedó descartado por validez de medición
  (hallazgo 3). No los corras como parte del análisis principal.

## Inferencia robusta con pocos clusters (08-09)

- `08_inferencia_robusta_matricula.R`: wild cluster bootstrap restringido (enumeración exacta de 64
  signos, usa `sandwich::vcovCL`) y permutación in-space, para el problema de 6 clusters con un solo
  tratado. Incluye chequeo de equivalencia plm-within vs. lm-LSDV. Guarda
  `inferencia_robusta_matricula.rds` y `permutacion_inspace_coefs_matricula.rds`.
- `09_inferencia_robusta_titulados.R`: la misma inferencia sobre titulados, ventana 2007-2024. Agrega
  columnas de permutación de una cola positiva y negativa, porque el patrón de titulados es negativo.

## Pool ampliado de 18 y test de Hagemann (10-11)

- `10_construccion_panel_ampliado_hagemann.R`: panel de matrícula para el pool pre-especificado ex
  ante (commit baaf3df): QF tratada + 17 controles. Fija las reglas de medición D0 (fold-in de la cola
  LICENCIATURA), D5 (Tecnología Médica = paraguas + todas las menciones), D6 (Contador Auditor = 8
  glosas núcleo) y D9 (sin Ingeniería en Alimentos). Guarda el mapa glosa→carrera que reusan los
  scripts posteriores.
- `11_test_hagemann_matricula.R`: test de rearrangement de Hagemann (2025) para inferencia con un
  único cluster tratado. Mapeo al Ejemplo 3.3 (two-way FE): θ̂_k(τ) = log(matrícula_k en τ) − promedio
  2010-2013 de log(matrícula_k), y `stc()` con x1 = θ̂_QF y x0 = los 17 controles.

## Diagnóstico de pre-tendencias (12-15)

- `12_pretrend_tres_carreras.R`: pendientes pre-2014 de las tres carreras que compiten por el rank 1
  en Hagemann (QF, Obstetricia, Terapia Ocupacional), lado a lado.
- `13_pretrend_pool_completo.R`: extiende el diagnóstico a las 19 carreras del panel ampliado, para
  ver si la pre-tendencia empinada es puntual o sistémica de las carreras de salud.
- `14_pretrend_qf_vs_nosalud.R`: test formal de si la pendiente pre-reforma de QF es indistinguible de
  la de los controles no-salud y a la vez distinta de Obstetricia y TO.
- `15_theta_destendenciado_reranking.R`: reemplaza la base plana del θ̂ de Hagemann por la
  extrapolación lineal de la pre-tendencia propia de cada carrera, y re-rankea el pool.

## Control sintético y SDID (16-20)

- `16_scm_paso1_viabilidad.R`: diagnóstico de viabilidad OUTCOME-BLIND, solo pre-2014. No estima
  efecto: pregunta si es viable construir un QF sintético que replique la trayectoria previa y si los
  pesos son sensatos.
- `17_scm_paso1c_demeaned_proxy.R`: proxy de-mediado, también outcome-blind, tras el fracaso del SCM
  clásico en niveles (QF fuera del casco convexo por ser la carrera más chica).
- `18_scm_paso3_sdid.R`: estimación Synthetic DiD (Arkhangelsky et al. 2021). Primer vistazo al
  post-2014. Todo pre-comprometido en `docs/preregistro_scm_matricula.md` (commit 36cf743): estimador,
  pool, ventana, transformación y estimandos no se eligen acá, se ejecutan.
- `19_scm_paso4_placebo.R`: inferencia placebo, el número decisivo. Cubre cross-unit e in-time
  placebo y reporta IC 95% junto al p-value.
- `20_scm_paso5_robustez.R`: trío SDID/SC/DiD (el DiD usa pesos de tiempo uniformes, para probar si el
  efecto depende del λ concentrado en 2013) y leave-one-donor-out.

## Márgenes intensivo y extensivo (22-23)

- `22_descomposicion_margenes.R`: separa el alza de matrícula de QF entre programas que ya existían
  antes de 2014 y programas abiertos después. Responde a "¿el alza es solo apertura de programas
  nuevos?".
- `23_sdid_incumbentes.R`: SDID borrando toda la matrícula de programas de QF abiertos tras la
  reforma. Mismo pool, ventana y estimador que los scripts 18-19, para que la comparación sea
  apples-to-apples.

## Demanda estudiantil: datos DEMRE (24-26, 31-35)

- `24_panel_demre_cortes.R`: panel de puntaje de corte y competencia por cupo, 2007-2019. El corte y
  los postulantes por cupo son el termómetro de demanda que la matrícula sola no da.
- `25_comparacion_qf_donantes.R`: QF vs. donantes en selectividad y demanda, 2013→2019. El corte solo
  no basta porque depende de la marea del sistema; lo válido es QF relativo al pool.
- `26_demre_quiebre_pretrend.R`: ranking por ACELERACIÓN (crecimiento post menos crecimiento pre), que
  neutraliza el "Obstetricia le gana": Obstetricia venía subiendo de antes, QF tiene un quiebre limpio.
- `31_demre_participacion_pool.R`: participación de QF en el pool total de postulantes, para descartar
  que el crecimiento nominal sea artefacto de que el pool creciera. Incluye el rank de QF entre las 18.
- `32_figuras_demanda_oferta.R`: participación indexada a 2013=100, demanda vs. cupos en las 7
  incumbentes, y expansión de instituciones con QF en MINEDUC.
- `33_cupos_ofrecidos_vs_demandados.R`: cupos ofrecidos vs. demandados en niveles absolutos, mercado
  completo e incumbentes.
- `34_figura_v_corte.R`: la "V" del puntaje de corte, 2007-2019. Venía a la baja antes de la reforma y
  gira al alza después, con el fondo en 2013-2014.
- `35_figura_cupos_vs_preferencias.R`: oferta vs. demanda extendida hacia atrás para mostrar la V
  completa: exceso de oferta antes de la reforma, exceso de demanda después.

## Pool de 18: event-study, HonestDiD y titulados (28-30)

- `28_event_study_matricula_pool18.R`: event-study de matrícula sobre el pool congelado de 18,
  réplica del script 03. Reemplaza el event-study de 6 y sirve de insumo para HonestDiD.
- `29_honestdid_matricula_pool18.R`: HonestDiD (Rambachan y Roth, 2023) sobre esos coeficientes.
  Sensibilidad de la conclusión a violaciones de tendencias paralelas, bajo Relative Magnitudes y bajo
  Smoothness, reportada con dos matrices de varianza.
- `30_titulados_pool18_event_study.R`: migra el outcome de titulados del panel de 6 al pool de 18, con
  reglas de glosa idénticas a las del script 10.

## Trabajo posterior a las revisiones externas (36-40)

- `36_duracion_efectiva_titulacion.R`: duración efectiva ingreso→título de QF, contra la duración
  formal. Responde el comentario #3 de la revisión externa 2026-09-09, que objetó la ventana de
  predicción de titulados. Guarda `duracion_efectiva_qf.rds`.
- `37_sdid_demre_primeras_preferencias.R`: SDID sobre postulaciones de primera preferencia, para
  separar el efecto de una reversión a la media. Resultado negativo: el test no concluye (hallazgo 1j).
  No re-correr esperando otro resultado.
- `38_panel_programa_pool18.R`: panel de matrícula a nivel programa (carrera × institución × año) para
  el pool de 18. Reutiliza el mapa glosa→carrera del script 10 y verifica que al agregar reproduce
  exacto el panel carrera-año.
- `39_event_study_fe_univ_anio.R`: event-study a nivel programa con efectos fijos universidad × año,
  en cuatro especificaciones. Responde la observación general #2 de la revisión externa 2026-09-09.
- `40_isp_farmacias_panel_y_shock.R`: limpia el registro de establecimientos farmacéuticos del ISP,
  acota el stock de farmacias circa 2013/2014 y arma la tabla de escenarios del shock.

## Exhibits del manuscrito (21, 27)

- `21_tablas_manuscrito.R`: genera las tablas desde los objetos de resultados, en `.tex` (booktabs,
  estilo AER) y `.md` legible. No hardcodea cifras: las lee de `data/processed/*.rds`.
- `27_tabla_apendice_pool.R`: Cuadro A1 del apéndice, con QF y los 17 donantes, su matrícula 2013/2019,
  el peso ω en el sintético y el RMSPE pre-tratamiento de cada uno.
- `41_sdid_pool_salud.R`: SDID con el pool de donantes partido en salud y no salud según la
  clasificación CINE-F 13 de los microdatos MINEDUC. Responde el comentario #1 de la revisión externa
  2026-09-09: el efecto sobrevive y crece contra el pool de salud (hallazgo 1n).
- `42_titulados_covid_desfase.R`: descriptivo del atraso de titulación 2020-2024 de QF contra las
  carreras de salud y no salud del pool. Muestra que el coeficiente negativo de 2021 es un desfase de
  timing de la pandemia, no un atraso mayor de QF (hallazgo 2d).
- `43_titulados_version_20260817.R`: compara la versión de titulados del proyecto (20250718) con la
  republicada por MINEDUC en septiembre de 2026 (20260817), con las reglas de glosa del script 30, y
  arma los titulados 2025 por carrera del pool de 18.
- `44_titulados_event_study_2025.R`: event-study de titulados del pool de 18 extendido a 2025, con
  placebo in-space. Criterio de lectura commiteado antes de correrlo. La predicción falsable no se
  confirma en su primer año (hallazgo 2e).
- `45_panel_mifuturo_pool18.R`: panel de empleabilidad e ingresos de las 18 carreras con las 9 ediciones
  del buscador de mifuturo. Descriptivo, sin período previo: la posición de ingreso de QF sube más que
  la de ninguna otra carrera (hallazgo 1o).

## Ingresos por cohorte (46)

- `46_ingresos_cohorte_evolucion.R`: el eslabón de precio con período previo. Lee la columna de
  evolución a diez años de las ediciones 2019-2020 (cohorte 2008) y 2017-2018 (cohortes 2000-2001) de
  "Estadísticas por Carrera", calcula la razón de cada carrera contra la mediana leave-self-out de las
  otras 16, y estima una diferencia triple con la cohorte vieja como placebo. Trae el criterio de
  lectura pre-comprometido y tres chequeos: reversión a la media estimada en el placebo, ruptura año
  por año, y robustez (sin 2014, con promedio, leave-one-out). Hallazgo 1q.
- `47_ingreso_4to_anio_horizonte_fijo.R`: el mismo eslabón de precio a horizonte fijo (ingreso al 4°
  año de titulación, cohorte por cohorte, 2004 y 2012 antes de la reforma, 2015-2024 después).
  Encadena las siete ediciones y verifica que coincidan en los años que se solapan. Criterio
  pre-comprometido. Hallazgo 1r: NO INFORMATIVO, porque las dos observaciones previas se contradicen.
- `48_ingreso_1er_anio_previo_2012_2014.R`: el eslabón de precio con un punto previo pegado a la
  reforma: ingreso al 1er año de titulación en ~2006-07 (Futuro Laboral), 2012-2014 (edición 2015-2016,
  reconstruida de informes SIES y fichas de la Wayback, identificadas por trayectoria) y 2014-2019.
  Criterio pre-comprometido de tres condiciones y cinco chequeos. Hallazgo 1t: SE SOSTIENE.
- `49_placebo_bioquimica_decreto17.R`: placebo para el Decreto N°17 de 2017. Salto de matrícula en
  2018-2019 (SDID, pre 2007-2017) para QF, Bioquímica (afectada por el decreto, no por la ley) y cada
  control como placebo; chequeo del sueldo publicado de Bioquímica. Criterio pre-comprometido.
  Hallazgo 1u: NO CONCLUYENTE; Bioquímica salta 45% de QF y más que cualquier control.
- `50_desborde_bioquimica_a_qf.R`: sigue a los entrantes a Bioquímica por mrun (cohortes 2014-2019) y
  mide cuántos se cambian a QF en uno o dos años, para probar si el salto de Bioquímica de 2018-2019
  es desborde de la demanda por QF. Criterio pre-comprometido. Hallazgo 1v: NO lo explica (≈2%).
- `51_reversion_a_la_media_demre.R`: ¿es la recuperación de la demanda por QF una reversión a la media?
  Dos pruebas contra 440 programas DEMRE (universidad × carrera normalizada, balanceados 2007-2019):
  magnitud (alza 2012-14 → 2018-19 frente a la que predice la caída 2007-08 → 2012-14 en el sistema) y
  momento (salto en 2015 en un AR(1) frente a programas que también cayeron y se recuperaron). Criterio
  pre-comprometido; modos `--solo-lectura` y `--falso` para verificar sin mirar resultados.
- `52_reversion_agregados_placebo.R`: chequeo del script 51 con QF frente a 5.000 sumas al azar de siete
  programas de siete universidades distintas, para igualar el ruido. Prueba 2A (momento) solo confirma o
  retira el resultado del 51 (umbral 90); prueba 1A (magnitud) con umbral 95 por haberse diseñado tras
  ver el 51. Criterio pre-comprometido; modo `--falso`.
- `53_reversion_carreras_completas.R`: tercera comparación de reversión a la media: QF frente a 30 carreras
  completas (suma de sus universidades balanceadas, al menos 4). Momento (t del salto en 2015, grupo en
  cascada de carreras que cayeron y se recuperaron) y magnitud (exceso sobre la regla de reversión entre
  carreras, umbral 95). Criterio pre-comprometido; modos `--solo-lectura` y `--falso`.
- `54_figuras_reversion.R`: figuras del paper para la reversión a la media, sin estimar nada nuevo. Figura 9:
  primera preferencia de QF indexada (2012-2014 = 100) frente a la banda y mediana de los 440 programas y la
  mediana de los 116 que cayeron y se recuperaron. Figura A5 (antes A3 y A4): caída frente a alza de 31 carreras completas con
  la regla de reversión.
- `55_titulados_adicionales_ecuacion2.R`: cálculo con la ecuación (2). Matrícula adicional 2014-2019 (brechas
  SDID, con y sin el ajuste del Decreto N°17) por la curva de titulación F(k) de las cohortes 2007-2010
  (enlace por mrun matrícula-titulados; todas las universidades y Andrés Bello + San Sebastián), a 2026 y a 14
  años, frente al shock de 1.310-1.840. Criterio fijado en el encabezado; modos `--solo-lectura` y `--falso`.
- `56_placebo_ventana_2014_2017.R`: inferencia placebo in-space del efecto de 2014-2017 (+13%) con los ajustes
  del script 19 (media de brechas por unidad; |ATT| dos colas primaria, ratio RMSPE secundaria) y chequeo
  reestimando el SDID con ventana 2007-2017. Criterio en el encabezado; modo `--solo-lectura`.
- `57_ingreso_1er_anio_punto_2009.R`: tercer punto previo del eslabón de precio, con la edición de
  diciembre de 2010 de Futuro Laboral rescatada del archivo (1er año = cohorte 2008, ingresos de 2009;
  las 17 carreras del pool, cruzando las fichas por carrera con las páginas por institución de la sección
  "44 carreras"). Clasifica la trayectoria previa con los tres puntos (2006-07, 2009, 2012-14) y re-corre
  el criterio del script 48 exigiendo que el después supere a los tres previos. Criterio en el encabezado;
  modos `--solo-lectura` y `--falso`.
- `58_reversion_ingreso_1er_anio.R`: ¿es reversión a la media la recuperación del ingreso de entrada de QF?
  Para las 17 carreras mide la caída 2009 → 2012-14 y el rebote 2012-14 → después (razón del 1er año de los
  scripts 48 y 57), ajusta rebote sobre caída con las demás carreras y ordena los residuos. Chequeos: promedio,
  leave-one-out, exceso sobre el nivel previo propio, comparación sin recta entre las que cayeron, y caída
  desde 2006-07. Criterio en el encabezado; modos `--solo-lectura` y `--falso`.
- `59_figuras_precio.R`: figuras del paper para el eslabón de precio con el punto de 2009, sin estimar nada
  nuevo. Figura 5: ingreso al 1er año relativo al pool de 2006-07 a 2022-24 (razones del script 57). Figura A2:
  caída 2009 → 2012-14 frente a alza posterior con la recta de las otras 16 carreras (script 58).
- `60_descarga_google_trends.R`: descarga de Google Trends (Chile, mensual, 2009-2019) de 31 términos, cada
  uno en su propia consulta, a `data/raw/google_trends/` con un manifiesto. No imprime valores. Modo `--prueba`
  con un término neutro.
- `61_google_trends_interes_carrera.R`: interés de búsqueda por la carrera entre el piso 2012-2014 y la fase 1
  (admisiones 2015-2016) frente a las carreras del pool de nombre inequívoco. Chequeos: pool completo,
  temporada de postulación, año por año, nombre de la profesión, sueldo y muestreo. Criterio fijado antes de
  descargar; modos `--solo-lectura`, `--falso` y `--dir=` para probar con datos sintéticos. Su figura es la
  Figura A3 del paper.
- `62_prensa_ley_farmacos.R`: ruta B. Toma las direcciones del barrido de índices del Internet Archive
  (`data/raw/prensa_ley_farmacos/cdx_hits_w*.tsv`), aplica las reglas de universo, baja la copia archivada de
  cada nota y extrae las frases que nombran al QF o hablan de horario o permanencia (`frases_qf.tsv`). Modo
  `--sin-descarga` para rehacer la extracción con las copias ya bajadas.
- `63_prensa_clasificacion.R`: clasificación manual (categorías A, R, B1, B2, C del protocolo) de los 169 registros (128 notas distintas)
  que nombran al QF, deduplicación por medio, fecha y título, y conteo por período y semestre. Escribe
  `data/processed/prensa_ley_farmacos_clasificacion.tsv`.
- `64_sii_empleo_farmacias.R`: ruta A del shock. Trabajadores-año y renta por trabajador de las farmacias
  (actividad SII 477201) frente a 36 actividades del comercio minorista, 2010-2013 contra 2015-2019, con
  placebo 2006-2009 y magnitud implícita frente al rango de 1.310 a 1.840. Criterio en el encabezado; modos
  `--solo-lectura` y `--falso`.
- `65_sii_diagnostico_reclasificacion.R`: diagnóstico no pre-comprometido del script 64. Trabajadores-año y
  número de empresas del tramo de 250 o más trabajadores en farmacias (477201) y en el mayorista de productos
  farmacéuticos (464907), año por año.
- `66_aperturas_por_carrera.R`: aperturas de programas (carrera × institución × región) por carrera del pool,
  2008-2013 y 2014-2019, en las seis universidades que abren QF y en el sistema. Responde el comentario mayor 3
  del referato simulado (¿expansión general de esas universidades?). Criterio en el encabezado; modos
  `--solo-lectura` y `--falso`.
- `67_aperturas_placebo_por_carrera.R`: versión simétrica del script 66. Para cada carrera del pool toma las
  universidades que la abren en 2014-2019 y mide qué fracción de la expansión de esas universidades se lleva.
  Responde el comentario R1.2 del referato del 2026-09-20. Criterio en el encabezado; modo `--falso`.
- `68_sdid_ventana_previa_corta.R`: SDID con ventana previa 2010-2013 en lugar de 2007-2013, con placebo
  in-space por las dos métricas. Responde R1.3. Replica primero la especificación del paper como control.
  OJO: el placebo excluye a QF del pool de donantes, igual que el script 19.
- `69_costo_de_la_matricula_adicional.R`: aranceles de los programas de QF (campos `valor_arancel` y
  `valor_matricula` de MINEDUC) y costo de arancel de la matrícula adicional atribuible. Responde R3.2.
- `70_elasticidad_matricula_ingreso_publicado.R`: elasticidad de la matrícula de primer año al ingreso
  publicado el año anterior, sobre 88 carreras genéricas universitarias (2018 y 2020-2024). Cruza
  Estadísticas por Carrera con `area_carrera_generica` de MINEDUC. Criterio en el encabezado; modos
  `--solo-lectura` y `--falso`. Resultado: cero con intervalos anchos (hallazgo 1ap).
- `71_elasticidad_postulaciones_ingreso_publicado.R`: lo mismo que el 70 pero con primeras preferencias del
  DEMRE como resultado (admisiones 2018 y 2020-2024). Detecta el formato del Archivo D (ancho hasta 2023,
  largo desde 2024) y arma el crosswalk código DEMRE -> carrera genérica desde MINEDUC. Resultado: también
  cero, con intervalos anchos (hallazgo 1aq).
- `72_trends_semanal_publicaciones.R`: event study semanal de Google Trends alrededor de las dos fechas de
  publicación de las estadísticas (2016 y 2017), nueve carreras de nombre inequívoco, con placebo in-time
  sobre las 150 semanas de la ventana. Modo `--sin-descarga`. Resultado: el salto no sobrevive al placebo
  (hallazgo 1ar).
- `73_aleatorizacion_fe_univ_anio.R`: inferencia por aleatorización para la especificación de universidad ×
  año (script 39, spec B), tratando por turno a cada una de las 18 carreras. Criterio en el encabezado; modo
  `--rapido`. Resultado: QF rango 8/18, no se distingue (hallazgo 1as).
- `74_isp_diagnostico_cierres.R`: diagnóstico del campo `Estado` del registro del ISP como medida de cierres
  de farmacias. Dos criterios fijados de antemano: qué fecha trae `Fecha Res.` y si la proporción de
  inhabilitadas por cohorte de apertura se comporta como supervivencia. Los dos fallan: la fecha es de
  apertura y el registro no conserva los cierres históricos (hallazgo 1au).
- `75_test_conjunto_rangos_cadena.R`: test de permutación conjunto sobre los rangos de los cuatro
  eslabones de la cadena (ingreso al primer año, aceleración de demanda DEMRE, flujo de aperturas, ATT
  del SDID), en respuesta a la sugerencia externa de "hacer un GMM con todas las proxies". Criterio y
  cinco sensibilidades fijados en el encabezado y commiteados antes de correr (a1fa32e). Resultado: QF
  rango 1 de 17 con suma de rangos 5 sobre un mínimo de 4, p = 0,059 en su piso mecánico (hallazgo 1ay).
- `76_coherencia_de_la_cadena_minima_distancia.R`: test de sobreidentificación de la cadena por mínima
  distancia, versión aplicable de la sugerencia externa de GMM. Modelo de dos ecuaciones y dos
  parámetros contra cuatro momentos ya estimados; no usa datos nuevos. Criterio, cinco amenazas y cinco
  sensibilidades en el encabezado, commiteados en `d4fceb3` antes de correr. Veredicto (a): la cadena
  exige una elasticidad de 1,07 a 1,96 y ninguna de las cuatro estimaciones directas se superpone,
  aunque por poco (hallazgo 1az).
- `77_trends_profesiones_aceleracion.R`: aceleración del interés de búsqueda por los diez nombres de
  profesión, con placebo in-time sobre 84 fechas de corte candidatas. Criterio y seis sensibilidades
  commiteados en `89da572` antes de correr. Veredicto NULO: QF queda rango 1 de 10 con el corte de
  2014, pero también en el 85,7% de las fechas candidatas, así que la reforma no se distingue
  (hallazgo 1bb).
- `78_cupos_programas_preexistentes.R`: corte y cupos de los diez programas de QF del sistema
  centralizado en 2013, seguidos a 2019, por código de programa del DEMRE. Corrige el hallazgo 1ba, que
  se había calculado por universidad y contaba una sede nueva como capacidad instalada: los diez
  suben el corte (mediana +46,2) mientras sus cupos bajan de 1.021 a 966. Incluye el scatter de
  selectividad rehecho (+0,70) y la serie de cupos por grupo, donde los preexistentes de baja
  selectividad recortan 22% entre 2013 y 2015 (`consultas_profe/21`). Descriptivo, sin criterio de
  rechazo.
- `79_mercado_laboral_regional.R`: diseño regional del primer eslabón. ¿Creció más la fuerza laboral
  registrada de QF, frente a diez profesiones de salud, en las regiones con más farmacias por QF antes
  de 2014? Poisson con efectos fijos profesión x región, profesión x año y región x año, 15 regiones,
  2012-2019, inferencia por aleatorización de la exposición. Corrido el 2026-09-30 (hallazgo 1bc):
  +0,25 por DE, p = 0,015, pero el gradiente ya subía desde 2010 y Odontología da lo mismo. **Criterio fijado antes de
  escribir el código** (regla de decisión, amenazas y guardas en el encabezado).
- `80_placebo_universo_carreras.R`: inferencia placebo del SDID de matrícula sobre el universo de
  carreras genéricas del MINEDUC (80 tras las exclusiones), sin cambiar la estimación de QF. Corrido el
  2026-09-30 (hallazgo 1bd): QF queda 23 de 81 por |ATT| (p = 0,284), no se distingue del movimiento del
  sistema; el cociente de RMSPE la deja 3 de 81 (secundaria). **Criterio fijado el 2026-09-30, antes de
  escribir el código** (consulta 23).
- `81_diagnostico_potencia_origen.R`: diagnóstico de estructura y potencia del diseño por origen del
  estudiante (consulta 24), antes de fijar su criterio. Cruza la matrícula de primer año con la base de
  egresados de enseñanza media por MRUN, mide la dispersión de la exposición (farmacias por egresado) y el
  efecto mínimo detectable con 2008-2013 y un posterior ficticio. Sin potencia: se paró (hallazgo 1be).
- `82_casen_estructura.R`: tamaños de muestra sin ponderar de la CASEN 2009-2017 por ocupación (CIUO-88 a 4
  dígitos) y dentro de las farmacias (rama 5231), antes de fijar un criterio para el primer eslabón. Muestra
  que 2009 no separa las farmacias y que la codificación de ocupaciones cambia entre rondas: se cerró sin
  estimar (hallazgo 1bf).
- `83_demre_profundidad_carrera.R`: entre quienes ponen una carrera en primera preferencia (universidades con la
  carrera en el DEMRE los 13 años), fracción que la repite en otra universidad dentro de las primeras 8
  posiciones; SDID con el pool de 18, placebo in-space, event-study y corte por tercio de puntaje. Pedido de Paola
  Bordón; criterio en `docs/criterio_demre_profundidad_carrera.md` (hallazgo 1bg).
- `84_bateria_demre.R`: batería de demanda con el Archivo D, medidas (b) a (f) del criterio
  `docs/criterio_bateria_demre.md`: lugar que se le da a la carrera en la lista, puntaje, seleccionados que la
  tenían primera, lista de espera por cupo, re-postulación y segunda preferencia; prueba de promedios con rango
  entre 18 y event-study con banda de placebos (hallazgo 1bh).
- `85_bateria_demre_sdid.R`: segunda etapa de la batería del DEMRE, declarada posterior a la primera: SDID sobre cada
  medida (QF tratada desde la admisión 2015), placebo in-space y leave-one-donor-out de la principal (hallazgo 1bi).
  Criterio en `docs/criterio_bateria_demre_etapa2.md`.
- `86_plan_a_controles_y_diagnosticos.R`: "de plan B a plan A" en Bioquímica y Química como controles negativos (mismo
  procedimiento que QF), placebo en el tiempo con leyes falsas 2010-2012 y control sintético clásico (hallazgo 1bj).
- `87_anio_de_quiebre_plan_a.R`: año de quiebre de "de plan B a plan A" (QF menos el pool), con el peso de cada año
  candidato frente a colusión, ley, gratuidad y episodios de fines de 2017, y el mismo cálculo en las 17 del pool
  (hallazgo 1bk).
- `88_orden_de_la_cadena.R`: año de quiebre de la demanda, la oferta (instituciones) y la matrícula en las 18 carreras,
  prueba del orden que predice la ley y chequeo de si el segundo escalón de "plan A" es mecánico (hallazgo 1bl).
- `89_orden_de_la_cadena_log.R`: versión posterior del script 88 con la oferta en log del número de instituciones; un
  solo cambio, verificado contra los quiebres del 88 (hallazgo 1bm).
- `90_control_sintetico_comun.R`: un solo control sintético con pesos comunes para demanda, corte, oferta y matrícula
  (Sun, Ben-Michael y Feller, 2025), con índice de la cadena y placebo in-space; solver `osqp` (hallazgo 1bn).
- `91_mapeo_demre_genericas.R`: factibilidad de la prueba C. Asigna cada programa del DEMRE 2007-2019 a su carrera
  genérica del MINEDUC (código del DEMRE en la base de matrícula, el mismo código en otro año, nombre del programa y
  el mismo programa en otro año) y cuenta cobertura, sin calcular resultados. Asigna 86% de los programas y 90-94% de
  las primeras preferencias; coincide en 99,8% con las reglas de nombre de las 18 del pool; 50 de las 81 carreras del
  universo tienen al menos tres universidades en el DEMRE los 13 años. Guarda `mapeo_demre_genericas.rds`.
- `92_orden_de_la_cadena_universo.R`: prueba C, el orden de la cadena con la especificación congelada de 1bm sobre
  las 50 carreras del universo (secundario: 32), con la clasificación genérica y guardas contra las series de QF de los
  scripts 84 y 88 (hallazgo 1bo).
- `93_descomposicion_corte.R`: prueba 3 del mapa de rivales. Descompone el alza del corte 2013-2019 de los diez
  programas de QF que ya estaban en 2013 en una parte de demanda (la fila de seleccionados y lista de espera) y una de
  cupos (Shapley), con el contrafactual del rival, la serie año a año y la misma cuenta para las 18 del pool (hallazgo
  1bp).
- `94_ingreso_tecnico_farmacia.R`: el ingreso al primer año del técnico en farmacia (relativo a las carreras de centros
  de formación técnica) frente al de QF (relativo al pool, como 1t) en las ediciones posteriores a la ley, como
  termómetro de un auge del sector; secundarios con técnicos de salud, pandemia y Futuro Laboral (hallazgo 1bq).
- `95_cantidades_tecnico_farmacia.R`: aceleración de la matrícula de primer año de Técnico en Farmacia frente a los
  otros 8 técnicos de salud y las 67 carreras técnicas; titulados, instituciones y serie año a año (hallazgo 1br).
  Lee los titulados con `encoding = "UTF-8"`.
- `96_demanda_sector_vs_mandato.R`: contabilidad de la demanda de QF que crea el crecimiento de las farmacias (exceso de
  aperturas sobre el ritmo previo, registro del ISP) frente a la del mandato (fórmula de la Sección VII.A), con piso y
  techo de cierres y cobertura con titulados (hallazgo 1bs).
- `97_control_por_magnitud.R`: punto 3 de Bordón. SDID de matrícula (clasificación genérica) con pools de las 17
  carreras más cercanas a QF en razón y en volumen de primeras preferencias 2011-2013, placebo in-space dentro de cada
  pool; pools de 10 y 25 y el del paper con la clasificación genérica (hallazgo 1bt).
- `98_test_conjunto_plan_a.R`: el test conjunto de 1ay (script 75) con "plan A" como medida de demanda, con las mismas
  sensibilidades (hallazgo 1bu).
- `99_bateria_matricula.R`: placebos en el tiempo con la ley fingida en 2009-2013 y rango de QF entre las 18 con SDID,
  DiD y control sintético con intercepto (hallazgo 1bv).
- `100_demanda_por_ingreso.R`: cruza el Archivo B (ingreso familiar, dependencia) con el Archivo D por `ID_aux` y estima
  el SDID de "plan A" por grupo de ingreso, 2008-2019, contra la gratuidad como rival (hallazgo 1bw). La persona se
  identifica por fila del Archivo D, como en el script 84, porque hay unos pocos `ID_aux` repetidos.
- `101_vacantes_oferta.R`: vacantes de la Oferta Académica del SIES 2010-2019 (todas las instituciones). SDID sobre el
  peso de cada carrera en la oferta profesional de las instituciones que la dictan, contra la expansión general como
  rival del eslabón de la oferta (hallazgo 1bx). Corrige los ceros de programas activos con sus años informados más
  cercanos. Lee el CSV de 241 MB una vez y guarda `sies_oferta_profesional_2010_2019.rds`.
- `102_figuras_manuscrito_cadena.R`: rehace para el manuscrito, con coma decimal y rótulos sin jerga de trabajo, las
  figuras de los scripts 85, 86, 93, 99 y 100 (Figuras 8 y A7 a A10). No estima nada; verifica que los números de los
  rótulos coincidan con los hallazgos.
- `103_denominador_primera_opcion.R`: separa el alza de la fracción que pone QF primera entre quienes la listan en la parte
  de quienes la ponen primera y la de quienes la listan solo de respaldo (Shapley), contra la omisión estratégica como
  rival (hallazgo 1by). Agrega la fracción entre los postulantes de admisión probable, con el
  corte del año anterior de cada programa (los códigos de 2011 se traducen a los de cinco dígitos de 2012), y su SDID.
- `104_matricula_desde_2015_nucleo.R`: el SDID de matrícula con tratamiento desde 2015 (2014 al período previo), con
  su inferencia placebo, el efecto de cada año y el bloque 2018-2019, la ventana 2016-2019, el leave-one-out, los
  placebos en el tiempo con datos hasta 2014, la brecha de 2014 frente a las demás carreras, la ventana previa
  2011-2014 y la matrícula de QF por institución en 2011-2015 (hallazgo 1bz). Reproduce primero la versión con 2014.
- `105_matricula_desde_2015_bateria.R`: la batería de la matrícula desde 2015 (DiD, control sintético con intercepto,
  pools por primeras preferencias, carreras genéricas, pools de salud, programas preexistentes, universo de carreras
  genéricas y comparación dentro de cada universidad), con el bloque 2018-2019 como dato adicional (hallazgo 1ca). Cada
  análisis reproduce primero su número con 2014.
- `106_matricula_desde_2015_eventstudy.R`: event-study de las 18 carreras con base 2014 y su banda de placebos,
  HonestDiD sobre 2018 y 2019 con siete años previos, y test de Hagemann con normalización 2011-2014 (hallazgo 1cb).
  Reproduce primero la base 2013 y la normalización 2010-2013.
- `107_matricula_desde_2015_cadena.R`: con la matrícula desde 2015, el test conjunto de la cadena, el control sintético
  común con ajuste 2007-2014, la magnitud de 2019, la cobertura del shock con 10, 12 y 14 horas y el costo (hallazgo 1cc).
- `108_figuras_matricula_desde_2015.R`: figuras que comparan el SDID de matrícula con la ley en 2014 y en 2015 (QF y su
  contrafactual; brechas de QF y de los placebos), desde el .rds del script 104. No estima nada (consulta 34).
- `109_cadena_calendario_pool.R`: la cadena con calendario en el pool de 18. Cada eslabón con su SDID desde su fecha
  (ingreso de 1t; plan A desde 2015; instituciones y matrícula desde 2018), prueba de intersección-unión, fuerza, conteo,
  el corte y sensibilidades (fechas 2016 y 2017, dos lados, exclusión de Abadie, cociente, corte obligatorio, control
  sintético común) (hallazgo 1cd).
- `110_cadena_calendario_universo.R`: la misma prueba en las 50 carreras de 1bo, sin ingreso (hallazgo 1ce).
- `111_cadena_calendario_falsificacion.R`: ley fingida en 2009 y 2010 (datos hasta 2014) y controles negativos
  (Bioquímica y Química, clasificación genérica del MINEDUC) (hallazgo 1cf).
- `112_cadena_calendario_honestdid_figura.R`: event-study con base 2017 y HonestDiD sobre 2018-2019, los dos episodios de
  expansión de QF y la figura del calendario de la cadena (QF y Bioquímica) (hallazgo 1cg).
- `113_cadena_universo_programas.R`: declarado posterior a 1ce. La cadena con calendario con la oferta medida en programas
  (carrera genérica × institución × región de la sede, al menos cinco estudiantes), en el universo de 50 y en el pool, con
  sensibilidades (umbral 1, comuna, cupos del DEMRE) y el descriptivo de las carreras sobre QF. Arma el caché
  `mineduc_primer_anio_programas_2007_2019.rds` desde los crudos (hallazgo 1ch).
- `114_cadena_dependiente.R`: la cadena con cada eslabón como dependiente del anterior en el universo de 50 (programas según
  la demanda rezagada; matrícula según programas y demanda), estimada sin QF, con el residuo de cada carrera (hallazgo 1ci).
- `115_cadena_estimador_y_sin_cada_carrera.R`: la cadena con calendario (oferta en programas) con control sintético con
  intercepto, sacando cada carrera de comparación y frente a las tendencias previas (cociente y exclusión de Abadie)
  (hallazgo 1cj).
- `116_cobertura_matricula_desde_2018.R`: cobertura del shock, costo y magnitud de 2019 con la matrícula fechada en 2018
  (hallazgo 1ck). Reproduce primero la cuenta de 1cc.
- `117_titulados_recientes.R`: los titulados observados de QF en 2007-2025 (total, por institución y por año de apertura
  del programa), el nivel previo a la ley y los titulados de 2023-2025 frente a los puestos del mandato, sin proyectar
  nada (hallazgo 1cl). Reproduce primero el panel del script 30 y los conteos del script 43.
- `118_cadena_programas_falsificacion.R`: la cadena con la oferta medida en programas frente a la ley fingida y a Bioquímica y
  Química, con la fuerza, el conteo, las fechas 2016 y 2017 y el tamaño absoluto, la figura del calendario
  (`cadena_calendario_qf_programas.png`) y el perfil previo de QF, Terapia Ocupacional y Obstetricia (hallazgo 1cm).
  Reproduce primero con instituciones los resultados de 1cd y 1cf.
- `119_cadena_placebos_afinados.R`: la cadena con placebos afinados (referato del 2026-10-07, R1.1): cada carrera elige con
  la misma regla su mejor cadena entre 63 especificaciones (fecha 2016-2018 × instituciones, programas o cupos × las siete
  medidas de demanda de 1bi), en el pool (también con el ingreso, 189) y en el universo de 50; la curva de especificaciones
  (`cadena_curva_especificaciones.png`), la cadena con cupos en el pool (R1.3), la cadena real con las ventanas de la ley
  fingida (R1.5), el residuo de la reversión con QF fuera de las rectas de los placebos (R1.2) y la matrícula de 2018-2019
  en programas nuevos (R2.2). Construye la batería de demanda para el pool y el universo desde el Archivo D (caché
  `demre_bateria_pool_universo.rds`) y verifica primero que el pool reproduce los scripts 83, 84 y 85, y el universo el
  "plan A" del 92. Escrito el 2026-10-07 en la nube y corrido el mismo día en el equipo de Diego (hallazgo 1cn). El 2026-10-08 la Figura A3 pasó a rótulos explícitos de la demanda y sin filas de lugares vacías (referato de la novena corrida, R3 c); se corrió de nuevo y sus guardas no cambian.
- `120_oferta_aperturas_y_capacidad.R`: el eslabón de la oferta sin el logaritmo de programas (referato de la octava corrida,
  R1.2): aperturas contadas con la cola binomial frente al calendario de las demás carreras (2018-2019; sensibilidades
  2016-2019 y 2014-2019) y la capacidad que agregan las aperturas (porcentaje de la matrícula de primer año en programas de a
  lo sumo dos años, SDID desde 2018), en el pool y el universo; descriptivo de matrícula y cupos de QF, Terapia Ocupacional,
  Obstetricia y Psicología entre programas de 2017 y nuevos. Reproduce primero los programas de 1ch y las aperturas del 66
  (hallazgo 1co).
- `121_busqueda_afinada_estimador.R`: la búsqueda afinada de 1cn con el menú completo (referato de la octava corrida,
  R1.1): suma el estimador de la demanda (SDID, control sintético clásico, diferencia de promedios) y dos definiciones de
  programa (umbral 1, comuna), 315 especificaciones en el pool y el universo y 945 con el ingreso. Reutiliza las tablas del
  119 y reproduce primero sus resultados (hallazgo 1cp).
- `122_potencia_cadena.R`: potencia de la prueba de la cadena (R3.2): planta la cadena de QF (entera y a la mitad) en cada
  una de las 17 carreras de control, sin QF en la comparación, y cuenta cuántas veces se detecta y cuántas cadenas falsas
  aparecen sin planta (hallazgo 1cq).
- `123_ingreso_4to_anio_ediciones_previas.R`: el ingreso promedio al cuarto año con las ediciones 2012-2013 a 2016-2017
  del Buscador de Empleabilidad e Ingresos que envió Paola Bordón: reconstruye el promedio de cada carrera ponderando
  universidades por sus titulados, lo valida contra "Estadísticas por Carrera", SDID con tres ventanas previas en el pool y
  el universo, si QF ya venía subiendo, sensibilidades y la medida en el menú afinado (hallazgo 1cr).
- `124_cadena_universo_ingreso_primer_anio.R`: el ingreso al primer año (la medida de 1t) en el universo, con el punto previo
  de las fichas del sitio antiguo y los informes SIES N°5 y N°7 (34 de 50 carreras); la cadena del universo con cuatro
  eslabones y la búsqueda afinada con las dos medidas del ingreso (hallazgo 1cs).
- `125_figura_cadena_lugares.R`: Figura 1 del manuscrito, la cadena en lugares. No estima nada: dibuja el lugar de cada
  carrera en los cuatro eslabones, en el pool y en el universo, con las tablas de los scripts 119 y 124, la franja de la
  regla y el ajuste previo en el tercio peor como punto hueco. Verifica que los lugares de QF son los del Cuadro 1.
  Diseñada al ancho de página (6,5 pulgadas) y puesta en el manuscrito a ancho completo, en página propia.
- `126_figura_qf_sintetico.R`: Química y Farmacia y su contrafactual en los cuatro eslabones, frente al pool (Figura 2) y
  frente al universo de 50 (Figura A2). No estima nada nuevo: repite el SDID de QF de los scripts 118 y 119 (sintético más el desvío
  previo ponderado por lambda) y la medida del ingreso de 1t y 1cs, cuyo contrafactual es la razón previa. Programas y
  matrícula en nivel. Verifica los efectos y lugares de QF del Cuadro 1 y la matrícula de 2019 (1.539 frente a 1.049).
- `127_figura_cadena_afinada.R`: la cadena con placebos afinados en lugares (`cadena_afinada_mejores.png`, 2026-10-08): la
  mejor cadena de cada carrera en la búsqueda afinada con el ingreso (1.260 especificaciones en el pool de 17, script 123;
  630 en el universo de 46, script 124) y su lugar en cada eslabón, leído en las tablas de los scripts 119, 121, 123 y 124.
  Una fila por carrera, ordenadas por el lugar de su peor eslabón; del universo, las 13 con el peor eslabón en la mitad de
  arriba. No estima nada nuevo. Verifica que el nivel recalculado de cada carrera es el guardado y que el p afinado es el del
  Cuadro 1 (1/17 y 1/46).
- `128_afinada_sin_regla_ajuste.R`: la búsqueda afinada sin la regla de ajuste (referato de la novena corrida, R1.2): recalcula
  el p afinado de los cuatro menús del paper con las tablas de los scripts 119, 121, 123 y 124, con la regla registrada
  (guarda) y sin ella, y dice quién iguala a QF. No estima nada (hallazgo 1ct).
- `129_medidas_ingreso_y_demanda.R`: las medidas del ingreso y de la demanda que pidió la décima corrida (criterio
  `docs/criterio_medidas_ingreso_y_demanda.md`): el ingreso al primer año con una sola fuente y frente a las carreras de
  salud; la razón de QF separada en su ingreso y la mediana de las demás en pesos constantes (IPC del INE,
  `data/raw/ine_ipc/`); el residuo de la reversión en el universo con el punto de 2009 de Futuro Laboral; la fracción en
  primera preferencia con posterior 2015-2017 (hallazgo 1cu).
- `130_menu_afinado_completo.R`: la búsqueda afinada con todas las medidas de cada eslabón (criterio
  `docs/criterio_menu_afinado_completo.md`): 1.764 especificaciones con tres eslabones y 10.584 con el ingreso en el pool,
  1.764 y 7.056 en el universo; agrega a los menús de 121, 123 y 124 la demanda con posterior 2015-2017, las aperturas sin
  logaritmo y la capacidad de 1co con cada fecha, la matrícula en número de estudiantes y dos medidas del ingreso (residuo de
  la reversión e ingreso propio real, del 129). Reproduce los menús anteriores como guarda (hallazgo 1cv; unos 15 minutos).
- `131_figura_menu_completo.R`: la figura del menú completo (`cadena_menu_completo.png`: cada carrera en las 10.584
  especificaciones y la curva de QF agrupada) y la Figura A4 rehecha con el menú completo
  (`cadena_afinada_mejores_completo.png`, reemplaza a la del 127). No estima nada (hallazgo 1cv).
- `132_menu_completo_sin_regla_ajuste.R`: el p afinado de los cuatro menús completos del 130 sin la regla de ajuste, con
  las tablas guardadas (criterio `docs/criterio_menu_completo_sin_regla_ajuste.md`; R1.2 de la undécima corrida). No estima
  nada; con la regla reproduce 1cv. Hallazgo 1cx: 2/18, 2/17, 3/50 y 2/46, dentro de la franja.
- `133_ingreso_y_titulados.R`: el cambio del ingreso relativo al primer año frente al cambio de la oferta de titulados de
  cada carrera (titulados MINEDUC de universidades, pregrado profesional, por carrera genérica), con la prueba de residuos
  de la reversión (criterio `docs/criterio_ingreso_y_titulados.md`; R2.1 de la undécima corrida). Hallazgo 1cy: QF 2 de 17.
- `134_cadena_fecha_unica_nucleo.R`: la cadena con una sola fecha en el pool de 18 (tarea D3 del plan de mejora; criterio
  `docs/criterio_cadena_fecha_unica.md`): período previo común 2007-2014, SDID de demanda, programas, matrícula y vacantes
  con las ventanas del modelo, la regla del Cuadro 1, los pesos del sintético de QF y la figura de brechas
  (`cadena_fecha_unica_brechas.png`). Reproduce primero la demanda de la cadena, 1bz y 1bx. Hallazgo 1cz.
- `135_cadena_fecha_unica_robustez.R`: la robustez del criterio de la cadena con una sola fecha: universo de 50, ley
  fingida en 2009 y 2010, Bioquímica y Química, sin cada carrera (y sin Obstetricia), control sintético con intercepto de
  `synthdid` y convergido, y el pool de salud. Reproduce primero el núcleo del 134 y una cifra conocida de cada bloque.
  Hallazgo 1da.
- `136_evolucion_carrera.R`: Química y Farmacia en 2007-2026, descriptivo (tarea D2; criterio
  `docs/criterio_evolucion_carrera.md`): matrícula de primer año por tipo de universidad, programas e instituciones,
  vacantes del SIES, fracción en primera preferencia (Archivos D 2020-2025 con la columna `codigo_demre` del Mineduc),
  ingreso relativo por edición y titulados; figura de niveles (`evolucion_qf_2007_2026.png`) y figura índice frente al pool
  (`evolucion_qf_indice_pool.png`). Hallazgo 1db.
- `137_qf_formados_extranjero.R`: químicos farmacéuticos formados en el extranjero inscritos en el registro de la
  Superintendencia de Salud al 31-07-2018 y al 28-02-2025 (tarea C1). Reproduce el conteo del script 31 del repo conjunto
  y reemplaza la cifra del informe gremial en III y en el apéndice en línea. Solo guarda conteos. Hallazgo 1dc.
- `138_busqueda_ventanas_fecha_unica.R`: la búsqueda de ventanas con la cadena con una sola fecha (tarea D8; criterio
  `docs/criterio_busqueda_ventanas_fecha_unica.md`). Con las brechas anuales del 134 en el pool y el universo estimado de
  nuevo con el código del 135, cada carrera elige su ventana en cada eslabón (1.000 especificaciones) y se calcula el p
  afinado. Reproduce primero el núcleo del 134 y el universo del 135. Hallazgo 1dd.
- `139_busqueda_ventanas_sin_regla_ajuste.R`: la búsqueda de ventanas del 138 sin la regla de ajuste (adenda del criterio de
  D8), con los lugares que guardó el 138; reproduce primero sus p con la regla. Hallazgo 1de.
- `141_sintetico_intercepto_anio_a_anio.R`: exploratorio, sin criterio previo (pedido de Diego el
  2026-10-20). El SDID del 134 y el control sintético con intercepto del bloque 5 del 135, con QF y los 17 placebos, guardando
  el contrafactual, la brecha de cada año, el ajuste previo y los pesos; figuras de QF frente a los dos contrafactuales en
  `output/figuras/sintetico_intercepto_*.png`. Guardas: +0,350 y +0,387 (SDID); +0,465, +0,425 y +5,72 (con intercepto).
  Hallazgo 1df; insumo de D13 y D14.
- `142_demanda_todas_universidades.R`: descriptivo, sin criterio previo (pedido de Diego el
  2026-10-21). La fracción en primera preferencia de las 18 carreras del pool con todas las universidades, admisiones
  2007-2025, con las ocho primeras opciones y los códigos asignados por el nombre del programa en la oferta del DEMRE
  (panel de programas hasta 2019; hoja de oferta del libro de códigos desde 2020), sin bachilleratos. Guardas: con el
  conjunto balanceado reproduce la medida b del 84 en 2007-2019, y QF con sus siete universidades, la serie del 136 en
  2019-2025. Hallazgo 1dg.
- `143_ingreso_ediciones_oficiales.R`: criterio `docs/criterio_ingreso_primer_anio_ediciones_oficiales.md`, aprobado
  antes de correr (e129583, con la precisión de cobertura de 0e1e4e1). El ingreso al primer y al cuarto año con las
  "Estadísticas por Carrera" oficiales de las ediciones 2012-2013 a 2016-2017 (entrega del SIES del 2026-11-04,
  `data/raw/mifuturo_estadisticas_2013_2017/`) y las posteriores de `data/raw/mifuturo_estadisticas_carrera/`: SDID por
  ediciones con tres ventanas previas y tres posteriores en el pool (18) y el universo (45), la parte B, la cadena con el
  eslabón nuevo (núcleo del 134 y universo del 135), la búsqueda de ventanas del 138 con el ingreso (3.000
  especificaciones), el menú afinado del 130 con las dos medidas nuevas (14.112 y 10.584) y las sensibilidades. Guardas:
  la huella del zip, las ventanas, 1t y los eslabones del 134 y el 135, la reconstrucción de 2015-2016 y 2016-2017
  contra la base oficial, la validación del cuarto año de 1cr y las especificaciones anteriores del menú. Figura
  `output/figuras/ingreso_ediciones_oficiales_brechas.png`; datos en `data/processed/ingreso_ediciones_oficiales.rds`
  (4,7 minutos). Hallazgo 1dh.
- `144_figura1_hasta_2026.R`: las Figuras 1 y A1 con las series hasta su último dato (reemplaza el dibujo del 136): la
  demanda de QF en 2026 (archivo C del Mineduc), las vacantes de 2026 (INDICES) y el ingreso de las doce ediciones con 17
  carreras. Hallazgo 1di.
