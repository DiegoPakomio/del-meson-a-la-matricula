## A a C. SDID y control sintético (efecto de QF, error previo y lugar entre las carreras)

N = carreras × 13 años (2007-2019). Sin error estándar: la inferencia del paper es el lugar de QF.

| Estimación | Eslabón | ATT QF original | ATT QF StatsPAI | Diferencia | Máx. dif. ATT (todas) | Error previo QF orig. / StatsPAI | Lugar QF orig. / StatsPAI | Mismo orden |
|---|---|---|---|---|---|---|---|---|
| A. SDID, pool de 18 | demanda (desde 2015) | 5.749418 | 5.749418 | -4.9e-14 | 5.9e-14 | 1.1160 / 1.1160 | 1/18 / 1/18 | sí |
| A. SDID, pool de 18 | programas (desde 2018) | 0.318861 | 0.318861 | -2.3e-15 | 9.8e-15 | 0.0318 / 0.0318 | 1/18 / 1/18 | sí |
| A. SDID, pool de 18 | matricula (desde 2018) | 0.327691 | 0.327691 | -1.8e-15 | 9.3e-15 | 0.0438 / 0.0438 | 1/18 / 1/18 | sí |
| B. SDID, universo de 50 | demanda (desde 2015) | 5.520597 | 5.520597 | -4.2e-14 | 6.4e-13 | 0.8185 / 0.8185 | 2/50 / 2/50 | sí |
| B. SDID, universo de 50 | programas (desde 2018) | 0.274360 | 0.274360 | -2.1e-15 | 1.0e-14 | 0.0442 / 0.0442 | 2/50 / 2/50 | sí |
| B. SDID, universo de 50 | matricula (desde 2018) | 0.295966 | 0.295966 | -3.2e-15 | 9.3e-15 | 0.0200 / 0.0200 | 2/50 / 2/50 | sí |
| C. Control sintético con intercepto, pool de 18 | demanda (desde 2015) | 5.719188 | 5.718922 | -2.7e-04 | 2.2e-02 | 0.7720 / 0.7720 | 2/18 / 2/18 | sí |
| C. Control sintético con intercepto, pool de 18 | programas (desde 2018) | 0.322732 | 0.326037 | 3.3e-03 | 3.3e-03 | 0.0116 / 0.0116 | 3/18 / 3/18 | sí |
| C. Control sintético con intercepto, pool de 18 | matricula (desde 2018) | 0.299757 | 0.299794 | 3.7e-05 | 3.0e-03 | 0.0357 / 0.0357 | 1/18 / 1/18 | no |

## D. Event study de la matrícula, base 2017 (pool de 18, N = 234)

| Año | Coef. original | Coef. StatsPAI | EE iid original | EE iid StatsPAI | EE agrupado original (plm HC1) | EE agrupado `sp.panel` | EE agrupado `sp.feols` (CRV1) | Razón feols / original |
|---|---|---|---|---|---|---|---|---|
| 2007 | 0.080133 | 0.080133 | 0.289564 | 0.289564 | 0.106776 | 0.106776 | 0.109899 | 1.0292 |
| 2008 | 0.036046 | 0.036046 | 0.289564 | 0.289564 | 0.101534 | 0.101534 | 0.104503 | 1.0292 |
| 2009 | -0.021251 | -0.021251 | 0.289564 | 0.289564 | 0.098855 | 0.098855 | 0.101746 | 1.0292 |
| 2010 | -0.100546 | -0.100546 | 0.289564 | 0.289564 | 0.074754 | 0.074754 | 0.076940 | 1.0292 |
| 2011 | -0.201439 | -0.201439 | 0.289564 | 0.289564 | 0.069754 | 0.069754 | 0.071794 | 1.0292 |
| 2012 | -0.243816 | -0.243816 | 0.289564 | 0.289564 | 0.058058 | 0.058058 | 0.059756 | 1.0292 |
| 2013 | -0.140454 | -0.140454 | 0.289564 | 0.289564 | 0.034787 | 0.034787 | 0.035805 | 1.0292 |
| 2014 | -0.029242 | -0.029242 | 0.289564 | 0.289564 | 0.028074 | 0.028074 | 0.028895 | 1.0292 |
| 2015 | -0.019762 | -0.019762 | 0.289564 | 0.289564 | 0.016579 | 0.016579 | 0.017064 | 1.0292 |
| 2016 | 0.009457 | 0.009457 | 0.289564 | 0.289564 | 0.012467 | 0.012467 | 0.012831 | 1.0292 |
| 2018 | 0.309261 | 0.309261 | 0.289564 | 0.289564 | 0.019149 | 0.019149 | 0.019709 | 1.0292 |
| 2019 | 0.473377 | 0.473377 | 0.289564 | 0.289564 | 0.035724 | 0.035724 | 0.036769 | 1.0292 |

Máxima diferencia en coeficientes: `sp.panel` 7.0e-15, `sp.feols` 7.9e-15; en EE agrupado, `sp.panel` 4.9e-15. R² within: plm 0.3797, `sp.panel` 0.3797, `sp.feols` 0.0538. R² con los efectos fijos: lm 0.9321, `sp.feols` 0.9321.

## E. Elasticidades al ingreso publicado (EE agrupado por carrera)

| Estimación | Coef. original | Coef. StatsPAI | EE original (vcovCL HC1) | EE `sp.regress` | EE `sp.feols` | N orig. / StatsPAI | Carreras | R² orig. / StatsPAI |
|---|---|---|---|---|---|---|---|---|
| matricula efectos fijos | 0.023337 | 0.023337 | 0.323424 | 0.323424 | 0.294667 | 519 / 519 | 88 | 0.9542 / 0.9542 |
| matricula primeras diferencias | 0.153278 | 0.153278 | 0.199575 | 0.199575 | 0.199575 | 431 / 431 | 88 | 0.1480 / 0.1480 |
| postulaciones efectos fijos | 0.201728 | 0.201728 | 0.410663 | 0.410663 | 0.373821 | 538 / 538 | 92 | 0.9684 / 0.9684 |
| postulaciones primeras diferencias | 0.184643 | 0.184643 | 0.241678 | 0.241678 | 0.241678 | 446 / 446 | 92 | 0.2520 / 0.2520 |

Máxima diferencia con `sp.regress`: coeficiente 3.9e-13, EE 6.1e-14.

## Diagnóstico de C: máxima diferencia absoluta entre StatsPAI y cada variante de synthdid

| Eslabón | original | sin_esparsificar | convergida | convergida_sin_esparsificar |
|---|---|---|---|---|
| demanda | 2.2e-02 | 5.7e-03 | 4.7e-04 | 5.0e-05 |
| matricula | 3.0e-03 | 4.0e-04 | 8.2e-05 | 4.1e-06 |
| programas | 3.3e-03 | 2.5e-04 | 1.8e-04 | 2.9e-06 |

## `sp.feols` (motor nativo) frente a `fixest::feols` de R

Event study: máx. dif. coeficiente 8.0e-16, EE iid 1.1e-16, EE CRV1 4.0e-16. Elasticidades: máx. dif. coeficiente 2.8e-15, EE CRV1 6.1e-15, R² 5.0e-16.

## validation_status de cada función usada

| Función | validation_status | Evidencia | Referencia |
|---|---|---|---|
| `sdid` | certified | bit-exact | synthdid::synthdid_estimate |
| `synth` | certified | bit-exact | Synth::synth |
| `demeaned_synth` | certified | aligned | augsynth::augsynth(progfunc = 'None', fixedeff = TRUE) 0.2.0 (de-meaned SCM) |
| `panel` | certified | bit-exact | plm::plm + plm::phtest |
| `feols` | certified | bit-exact | fixest::feols |
| `event_study` | certified | bit-exact | fixest::feols(y ~ i(rel, treat, ref=-1) |
| `regress` | certified | bit-exact | lm + sandwich::vcovHC |
