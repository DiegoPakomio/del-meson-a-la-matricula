# Criterio de la versión posterior: el orden de la cadena con la oferta en logaritmos

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. Diego preguntó antes por medir la oferta como aceleración; no sirve para fechar el quiebre y ya está medida (1ak, 1an), así que se mantiene el logaritmo. **Script:** 89.

## Por qué existe y qué peso tiene

La prueba fijada (`docs/criterio_orden_de_la_cadena.md`, hallazgo 1bl) midió la oferta como número de instituciones
en niveles, frente al promedio de las otras carreras. Con carreras de 10 instituciones al lado de carreras de 30 a 50,
esa medida compara cambios absolutos de tamaños muy distintos, y la serie de QF quedó con forma de V. El método eligió
un quiebre a la baja en 2010, y la prueba no apoyó la cadena.

**Esta versión se diseñó después de ver ese resultado. Se declara así en todo reporte y pesa menos que la fijada,
que queda registrada tal como salió.**

## Un solo cambio

La oferta pasa a ser el **logaritmo** del número de instituciones con matrícula de primer año en la carrera. Así cada
carrera se compara por su cambio relativo y no por el absoluto. Todo lo demás queda idéntico al criterio original:

- las mismas series de demanda ("plan A") y matrícula (log), y el corte como secundario;
- cada carrera menos el promedio de las otras (para QF, las 17; para cada donante, las otras 16, sin QF);
- un solo cambio de nivel, candidatos 2010-2018, año = mínimo error cuadrático;
- las mismas tres condiciones: los tres quiebres al alza, los tres en 2015 o después, y en orden
  demanda ≤ oferta ≤ matrícula;
- la misma lectura: apoya la cadena si QF la sigue y la siguen a lo más dos carreras en total; débil si la siguen
  tres o más; no apoya si QF no la sigue.

No se cambia la condición de los tres quiebres desde 2015 aunque ninguna carrera la cumplió en la versión fijada.
Cambiar más de una cosa después de ver el resultado sería buscar la especificación que funcione.

## Cómo se reporta

Las dos versiones juntas: la fijada (no apoya) y esta, con su resultado sea cual sea, y la advertencia de que esta es
posterior.
