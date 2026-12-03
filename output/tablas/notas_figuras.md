# Notas de figuras (estilo AER)

> Cada nota especifica: método, categoría de referencia, tipo de IC, muestra y N.
> Las figuras están en `output/figuras/` como PNG. Para un submission formal habría
> que reexportarlas a vector (PDF), fuente sans-serif ≥9pt, paleta viridis/grises;
> para el portafolio CNEP el PNG basta. Los `\caption` van **debajo** de la figura.

## Figura 1 — `event_study_formal_matricula.png`
**Caption:** Event-study del efecto de la Ley 20.724 sobre la matrícula de primer
año de Química y Farmacia.
**Notas:** La figura grafica los coeficientes de interacción QF×año de la
ecuación de event-study (efectos fijos de carrera y de año), sobre el panel de 6
carreras (QF más 5 controles). El período omitido es 2013 (año base). Las barras
son intervalos de 95% con errores estándar i.i.d., que sobre-rechazan con pocos
clusters; la inferencia apropiada (wild bootstrap, permutación) está en el
Cuadro 3. N = 114 (6 carreras × 19 años); 6 clusters.

## Figura 2 — `scm_sdid_matricula.png`
**Caption:** Trayectoria de la matrícula de QF y su control sintético (Synthetic
DiD).
**Notas:** Serie observada de log-matrícula de primer año de QF frente a su
contrafactual Synthetic DiD (Arkhangelsky et al., 2021), construido como
combinación ponderada de 17 carreras donantes. La línea vertical marca 2014. El
ATT es +0,239 log puntos (+27%) en 2014-2019 (Cuadro 2); RMSPE pre-tratamiento =
0,039. N = 18 unidades (1 tratada + 17 donantes) × 2007-2019.

## Figura 3 — `scm_placebo_inspace.png`
**Caption:** Inferencia placebo in-space del ATT de QF.
**Notas:** Distribución placebo obtenida al reasignar la etiqueta de "tratada" a
cada una de las 17 carreras donantes y reestimar el SDID. QF (línea destacada) se
ubica en el rango 2-3/18 por |ATT| (p = 0,111) y 1/18 por ratio RMSPE (p = 0,056).
N = 18 estimaciones (1 real + 17 placebo).

## Figura 4 — `scm_leave_one_out.png`
**Caption:** Robustez leave-one-donor-out del ATT.
**Notas:** Cada punto reestima el ATT del SDID excluyendo a un donante del pool.
El ATT permanece en [+0,218; +0,265] log puntos (+24% a +30%) y nunca se acerca a
cero; el mínimo corresponde a excluir Ingeniería en Construcción y el máximo a
excluir Medicina Veterinaria. N = 17 reestimaciones.
