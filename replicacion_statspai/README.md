# Replicación con StatsPAI (2026-10-18)

Réplica de las estimaciones principales del paper con StatsPAI 1.39.6 (Python 3.12), aparte del pipeline en R. No
modifica scripts, datos ni resultados existentes: lee `data/processed/` y escribe solo en esta carpeta. No entra al
paper ni a `docs/hallazgos.md`; es un control de software.

Cómo correrlo, desde la raíz del repo:

```bash
"/c/Users/diego/AppData/Local/Programs/R/R-4.6.1/bin/Rscript.exe" replicacion_statspai/01_exportar_insumos.R
"D:/Python/Python312/python.exe" replicacion_statspai/02_replicar_statspai.py
"/c/Users/diego/AppData/Local/Programs/R/R-4.6.1/bin/Rscript.exe" replicacion_statspai/03_diagnostico_sc_intercepto.R
"/c/Users/diego/AppData/Local/Programs/R/R-4.6.1/bin/Rscript.exe" replicacion_statspai/04_contraste_fixest.R
"D:/Python/Python312/python.exe" replicacion_statspai/05_tabla_comparacion.py
```

El 01 exporta a `insumos/` las series por carrera y año (agregadas, sin datos personales) y a `originales/` los
resultados guardados por los scripts del paper; reestima D y E con el mismo código del original para tener error
estándar, N y R², con guardas que exigen el mismo coeficiente y error estándar que el `.rds` guardado. El 03 tarda unos
15 minutos. La tabla completa queda en `resultados/tabla_comparacion.md`.

## Inventario

| | Estimación | Script y resultado guardado | Especificación | Muestra | Efectos fijos o pesos | Inferencia |
|---|---|---|---|---|---|---|
| A | SDID por eslabón, pool | 118 (`cadena_programas_falsificacion.rds`); la regla de 109 | `synthdid_estimate` sin covariables: fracción en primera preferencia desde 2015; log de programas y log de matrícula de primer año desde 2018 | 18 carreras × 2007-2019 (234 obs.) | Pesos de unidad y de tiempo del SDID | Lugar de QF entre 18 (cada placebo sin QF entre sus donantes); sin error estándar |
| B | SDID por eslabón, universo | 113 (`cadena_universo_programas.rds`) | La misma | 50 carreras × 13 años (650 obs.) | La misma | Lugar entre 50 |
| C | Control sintético con intercepto | 115 (`cadena_estimador_y_sin_cada_carrera.rds`) | `synthdid_estimate` con `eta.omega = 1e-6`, intercepto en omega y lambda = 1/T0 | Pool de 18 | Pesos de unidad con intercepto; tiempo uniforme | Lugar entre 18 |
| D | Event study de la matrícula, base 2017 (Figura A9) | 112 (`cadena_calendario_honestdid.rds`) | `plm` within: log matrícula ~ 12 dummies QF × año + `factor(anio)` | 234 obs. | Carrera (within) y año (dummies) | iid y agrupada por carrera (`vcovHC`, Arellano, HC1); sobre ellas, HonestDiD |
| E | Elasticidades al ingreso publicado (apéndice en línea) | 70 y 71 (`elasticidad_*_ingreso_publicado.rds`) | `lm`: log matrícula (o primeras preferencias) ~ log ingreso publicado + carrera + año; y en primeras diferencias con año | 519 y 538 obs. (88 y 92 carreras); 431 y 446 en diferencias | Carrera y año (dummies) | `vcovCL` por carrera (HC1); IC con 1,96 |

No se replican por separado: el eslabón del ingreso, que es un cambio de razón calculado antes (0,174) y no una
estimación; la búsqueda entre 10.584 especificaciones (script 130), la ley fingida y el sacar cada carrera, que repiten la
misma llamada a `synthdid_estimate` que A y B; y HonestDiD, que se aplica sobre los coeficientes y varianzas de D.

## Resultado

Resumen; los números completos están en `resultados/tabla_comparacion.md`.

- **A y B, SDID.** `sp.sdid` reproduce el original con diferencias menores a 10⁻¹² en las 204 estimaciones (QF y cada
  placebo en los tres eslabones del pool y del universo): el mismo efecto, el mismo error previo y el mismo orden de las
  carreras. QF queda 1 de 18 en los tres eslabones del pool y 2 de 50 en los del universo, igual que en el original.
- **C, control sintético con intercepto.** `sp.synth(method = "demeaned")` no coincide al decimal. Las diferencias en el
  efecto de QF son de −0,0003 en demanda, +0,0033 en programas y +0,00004 en matrícula. El lugar de QF no cambia (2, 3 y
  1 de 18). En matrícula se intercambian dos pares de placebos de los lugares 9 a 12, con efectos muy cercanos.
- **D, event study.** `sp.panel` reproduce `plm` con diferencias menores a 10⁻¹⁴: los coeficientes, el error iid, el
  error agrupado y el R² within (0,3797). `sp.feols` da los mismos coeficientes y el mismo error iid, pero un error
  agrupado 2,92% mayor en todos los años.
- **E, elasticidades.** `sp.regress` reproduce `lm` con `vcovCL` con diferencias menores a 10⁻¹²: coeficiente, error
  agrupado, error iid, N y R². Con `sp.feols`, el error agrupado de la versión con efectos fijos es 8,9% menor en
  matrícula y 9,0% menor en postulaciones; en primeras diferencias es idéntico.

## Diagnóstico de las diferencias

**Errores agrupados de `sp.feols` (D y E).** Son la corrección de muestra pequeña, no el estimador. `sp.feols` sigue la
convención de `fixest`, y su motor nativo coincide con `fixest::feols` 0.14.2 de R al decimal 15 (script 04).
- **En D.** `plm` con HC1 multiplica la varianza por n/(n−k) = 234/210. `fixest` la multiplica por
  G/(G−1) × (n−1)/(n−K) = 18/17 × 233/209. Con la corrección de `plm`, el error de `feols` coincide con el original
  con diferencias menores a 10⁻¹⁴.
- **En E.** `sandwich::vcovCL` sobre `lm` cuenta en k las dummies de carrera (87 y 91), y su k total es 94 y 98.
  `fixest` no cuenta los efectos fijos anidados en el cluster, así que su K es 7. Por eso la razón entre ambos errores
  es √((n−k_lm)/(n−K_fixest)) ≈ 0,91. En primeras diferencias no hay efecto de carrera y los dos K coinciden.

No hay singletons ni datos faltantes que cambien N: el N es el mismo en todas las versiones.

**R².** El R² within de `sp.feols` (0,054) no es el de `plm` (0,380). `plm` cuenta las dummies de año como regresores;
`fixest` las absorbe y mide el within neto de los dos efectos fijos. El R² con los efectos fijos es el mismo (0,9321).

**Distribución t o z.** `sp.regress` arma el intervalo con t(G−1), la convención de Stata; los scripts 70 y 71 usaban
1,96. En la elasticidad de la matrícula con efectos fijos el intervalo pasa de [−0,611; 0,657] a [−0,620; 0,666]. El
veredicto de 1ap no cambia.

**Control sintético con intercepto (C).** Se debe a cómo resuelve los pesos `synthdid`, no a StatsPAI. El problema es
el mismo en los dos: pesos de unidad en el simplex con intercepto y lambda = 1/T0. Lo que cambia es cómo cada uno llega a
la solución:
- **`synthdid`** usa Frank-Wolfe y se detiene cuando la mejora cae bajo 1e-5 × el nivel de ruido, o a las 10.000
  iteraciones. Después anula los pesos menores a un cuarto del máximo y vuelve a optimizar.
- **`demeaned_synth` de StatsPAI** resuelve el problema hasta el óptimo.

El script 03 vuelve a estimar con `synthdid` cada carrera de los tres eslabones con cuatro variantes. Esta es la máxima
diferencia absoluta con StatsPAI en cada una:

| Eslabón | Original | Sin esparsificar | Convergida (10⁶ iteraciones) | Convergida y sin esparsificar |
|---|---|---|---|---|
| Demanda | 0,022 | 0,0057 | 0,00047 | 0,00005 |
| Programas | 0,0033 | 0,00025 | 0,00018 | 0,000003 |
| Matrícula | 0,0031 | 0,00041 | 0,00008 | 0,000004 |

Con las dos cosas corregidas, `synthdid` llega a lo mismo que StatsPAI y ordena las carreras igual en los tres
eslabones. El resto de la diferencia, de 10⁻⁵ o menos, es compatible con el `eta.omega = 1e-6` del original y con la
tolerancia de cada optimizador. En ninguna carrera el error previo de StatsPAI es mayor que el del original (salvo
redondeo de máquina): llega a un ajuste igual o mejor. QF queda 2, 3 y 1 de 18 en las cinco versiones.

**Qué cambia en el manuscrito.**
- **Sección VI.** Informa con tres decimales los efectos del control sintético con intercepto. Con la solución
  convergida solo cambia uno: QF en programas pasa de +0,323 a +0,326. Los de Terapia Ocupacional (+0,348) y Obstetricia
  (+0,343) en programas, los de demanda (+5,72 y +7,24) y los de matrícula (+0,300 y +0,245) quedan iguales al redondeo.
  QF sigue tercera en programas y la cadena sigue sin cumplirse con este estimador.
- **Apéndice en línea, Cuadro AL1.** El control sintético con intercepto de la versión con la ley en 2014 (scripts 99 y
  105) usa la misma llamada y no se replicó aquí; puede moverse en el tercer decimal por la misma razón.

**El error estándar del SDID.** `sp.sdid` reporta por defecto un error placebo con 200 repeticiones. Para QF da 1,90 en
demanda, 0,083 en programas y 0,080 en matrícula (semilla 2026; `resultados/sdid_pool_qf_se_placebo_statspai.csv`). El
paper no lo usa: su inferencia es el lugar de QF. Con una sola carrera tratada, ese error depende de las mismas carreras
placebo y no agrega información.

## validation_status

| Función | Uso | validation_status | Referencia de la paridad |
|---|---|---|---|
| `sdid` | A, B | certified, bit-exact | `synthdid::synthdid_estimate` 0.0.9 |
| `synth` (`method = "demeaned"`) | C | certified (`synth`), bit-exact para el SCM clásico; la certificación es por variante | `Synth::synth` 1.1.10 |
| `demeaned_synth` | C (la variante usada) | certified, "aligned" (no bit-exact) | `augsynth` 0.2.0 con `fixedeff = TRUE` |
| `panel` | D | certified, bit-exact (EE con tolerancia 1e-3) | `plm::plm` 2.6.7 |
| `feols` | D, E | certified, bit-exact, en el backend `pyfixest`; aquí corrió el motor nativo, que coincide con `fixest` en este caso (script 04) | `fixest::feols` 0.14.0 |
| `event_study` | D | certified, bit-exact | `fixest::feols(y ~ i(rel, treat, ref = -1))` |
| `regress` | E | certified, bit-exact | `lm` + `sandwich` |

## Recomendación

Mantener el pipeline en R y usar StatsPAI como segundo motor de verificación.

Los resultados del paper ya quedaron reproducidos en dos lenguajes. El motor de la cadena (SDID) coincide bit a bit, y
`plm` y `lm` + `sandwich` también. Pasar el pipeline a Python significaría reescribir 133 scripts con sus guardas, y no
cambiaría ningún número.

Donde sí sirve es en lo que viene. Si se hace el event study con 2014 y la base INDICES que pidió Paola, conviene correr
la especificación principal en R y en StatsPAI y declarar en el paquete de replicación que coinciden. HonestDiD se puede
contrastar igual con `sp.honest_did`, que también está certificada.

Cuatro cuidados si se usa:
1. **Convención del error agrupado.** Declarar cuál se usa (`plm`, `sandwich` o `fixest`): entre ellas el error cambia
   entre 3% y 9% en estos modelos. Para reproducir lo que hay, usar `sp.panel` y `sp.regress`.
2. **`sp.feols` y su ruta certificada.** La paridad certificada es la del backend `pyfixest`, que no está instalado.
   Instalarlo es una descarga desde PyPI y se hace solo con tu visto bueno. El motor nativo coincidió con `fixest` en
   estos modelos, pero esa ruta no está certificada.
3. **Robustez y tablas.** No usar `audit_result` ni `spec_curve` para agregar baterías: cada análisis nuevo pasa por el
   filtro de alcance y su criterio fechado, y Paola pidió sacar la búsqueda de especificaciones. Para las tablas no
   aporta: el manuscrito usa coma decimal y su propio formato.
4. **Control sintético con intercepto.** StatsPAI da la solución exacta. El +0,323 de programas en la Sección VI es
   +0,326 con la solución convergida. Corregirlo, en R con `max.iter` y sin esparsificar o con StatsPAI, es una decisión
   tuya: no cambia ningún lugar.
