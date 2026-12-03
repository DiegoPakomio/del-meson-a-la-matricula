## Tabla 1 — Matrícula de primer año por carrera (panel núcleo)

| Carrera | 2013 | 2019 | Media 2007-2013 | Cambio 2013→2019 |
|---|--:|--:|--:|--:|
| Ingenieria Comercial | 8,689 | 8,269 | 7,332 | -5% |
| Derecho | 6,856 | 8,931 | 7,704 | +30% |
| Ingenieria Civil Industrial | 4,007 | 4,599 | 3,650 | +15% |
| Odontologia | 2,338 | 2,075 | 2,305 | -11% |
| Medicina | 1,730 | 2,369 | 1,703 | +37% |
| Quimica y Farmacia | 792 | 1,539 | 738 | +94% |

*Nota: matrícula de primer año (`anio_ing_carr_ori == cat_periodo`), MINEDUC. QF es la carrera tratada. El control sintético (Tabla 2) usa un pool de 17 carreras donantes, no solo estas cinco. Cambio 2013→2019 es bruto (incluye tendencia común); el efecto causal neto está en la Tabla 2.*

## Tabla 2 — Resultado principal: Synthetic DiD

| | (1) 2014-2019 | (2) 2016-2019 |
|---|--:|--:|
| ATT (log puntos) | 0.239 | 0.298 |
| ATT (%) | +27 | +35 |
| SE (placebo) | 0.139 | 0.188 |
| IC 95% (log pts) | [-0.03, 0.51] | [-0.07, 0.67] |
| $p$ (|ATT|, 2 colas) | 0.111 | 0.167 |
| $p$ (ratio RMSPE) | 0.056 | 0.056 |
| Rango QF (de 18) | 2--3 | 2--3 |
| Rango QF (ratio RMSPE) | 1/18 | 1/18 |
| RMSPE pre-tratamiento | 0.039 | 0.039 |
| Donantes | 17 | 17 |

*Nota: ATT del SDID (Arkhangelsky et al. 2021) sobre log-matrícula de primer año de QF vs. pool de 17 donantes. Inferencia placebo in-space (reasignación de la etiqueta de tratada a cada donante). Columna (1): ventana causal completa; (2): primera ola de aperturas. p(|ATT|) es la métrica primaria pre-registrada; p(ratio RMSPE) es la métrica clásica de Abadie, normalizada por ajuste.*

## Tabla 3 — Event-study de matrícula (base 2013)

| Año | β (log pts) | SE | β (%) | p (iid) | p (wild boot) | p (perm, 2 colas) |
|--:|--:|--:|--:|--:|--:|--:|
| 2007 | 0.017 | 0.165 | +2 | 0.921 | 0.844 | 1.000 |
| 2008 | 0.020 | 0.165 | +2 | 0.902 | 0.875 | 1.000 |
| 2009 | -0.014 | 0.165 | -1 | 0.931 | 0.875 | 1.000 |
| 2010 | 0.005 | 0.165 | +1 | 0.975 | 0.875 | 1.000 |
| 2011 | -0.094 | 0.165 | -9 | 0.571 | 0.344 | 0.500 |
| 2012 | -0.141 | 0.165 | -13 | 0.398 | 0.281 | 0.333 |
| 2014 | 0.022 | 0.165 | +2 | 0.897 | 0.469 | 0.833 |
| 2015 | 0.044 | 0.165 | +5 | 0.790 | 0.344 | 0.500 |
| 2016 | 0.072 | 0.165 | +7 | 0.667 | 0.469 | 0.333 |
| 2017 | 0.088 | 0.165 | +9 | 0.597 | 0.406 | 0.500 |
| 2018 | 0.415 | 0.165 | +51 | 0.016 | 0.219 | 0.167 |
| 2019 | 0.555 | 0.165 | +74 | 0.002 | 0.188 | 0.167 |

*Nota: coeficientes de interacción QF×año del event-study (panel de 6 carreras, EF de carrera y año, base 2013). p(iid) sobre-rechaza; p(wild boot) y p(perm) son apropiados para pocos clusters; el p de permutación tiene piso 1/6≈0,167.*

## Tabla 4 — Robustez del ATT

| Chequeo | 2014-2019 | 2016-2019 |
|---|--:|--:|
| SDID (principal) | 0.239 (+27%) | 0.298 (+35%) |
| DiD (pesos tiempo uniformes) | 0.208 (+23%) | 0.282 (+33%) |
| SC clásico (artefacto casco convexo) | -0.426 (-35%) | -0.420 (-34%) |
| Leave-one-out (rango ATT) | [0.218, 0.265] | — |
| Placebo in-time (trat. falso 2011) | -0.061 | — |
| Hagemann pooled (θ_QF; rango) | 0.644; 2/18 | — |

*Nota: el SC clásico negativo es un artefacto (QF fuera del casco convexo por ser la carrera más pequeña), no un efecto real. LOO: el ATT nunca se acerca a cero. Placebo in-time ≈ 0: el método no fabrica efectos. Hagemann no rechaza.*

