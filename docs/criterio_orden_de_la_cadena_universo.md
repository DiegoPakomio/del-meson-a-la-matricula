# Criterio fijado antes de correr: el orden de la cadena en el universo de carreras (prueba C)

**Estado:** aprobado por Diego el 2026-10-05, antes de correr, con la vara de a lo más 5 de 50. **Script:** 92.
**Origen:** propuesta de Diego tras el hallazgo 1bm. Factibilidad en el script 91 (solo cobertura, sin resultados).

## Por qué

La prueba del orden con la oferta en logaritmos (1bm) dejó a QF como la única de 18 carreras que sigue la cadena, pero
esa versión se decidió después de ver la anterior (1bl) y el p mínimo con 18 carreras es 0,056. C aplica **la misma
prueba, congelada**, a un universo de 50 carreras, 32 de ellas nunca miradas en este análisis. Es una prueba fuera de
la muestra en que se eligió la especificación.

## Universo

Las 81 carreras genéricas del placebo del script 80 (al menos 100 matriculados de primer año cada año 2007-2019, con
sus exclusiones: educación, sustitutos de QF, residuales) que tienen **al menos tres universidades en el DEMRE los 13
años** según la asignación del script 91: **50 carreras**, entre ellas QF y las 17 del pool.

## Series (2007-2019, clasificación genérica del MINEDUC para todas)

- **Demanda:** "de plan B a plan A". Entre quienes listan algún programa de la carrera de las universidades que la
  tienen en el DEMRE los 13 años (primeras 8 posiciones), fracción que la pone primera.
- **Oferta:** log del número de instituciones con matrícula de primer año en la carrera.
- **Matrícula:** log de la matrícula de primer año.
- Guardas: las series de QF deben ser idénticas a las de los scripts 84 (demanda) y 88 (oferta y matrícula). Si no lo
  son, el script se detiene y se reporta.

## Prueba, congelada como en 1bm

- Cada carrera menos el promedio de las otras 49; para cada carrera distinta de QF, el de las otras 48, sin QF.
- Un solo cambio de nivel, candidatos 2010-2018, año = mínimo error cuadrático.
- Una carrera sigue la cadena si: (1) los tres quiebres son al alza; (2) los tres ocurren en 2015 o después;
  (3) año de la demanda ≤ año de la oferta ≤ año de la matrícula.

## Lectura, fijada antes

Sea m el número de carreras de las 50 que siguen la cadena; p = m / 50.

- **Apoya la cadena** si QF la sigue y m ≤ 5 (p ≤ 0,10).
- **Débil** si QF la sigue y m > 5.
- **No apoya** si QF no la sigue; se reporta qué condición falla.

**Secundario:** lo mismo dentro de las 32 carreras con al menos cinco universidades en el DEMRE los 13 años (el promedio
de las otras se toma dentro de ese grupo).

## Lo que no entra y por qué

Ingreso y empleabilidad no tienen serie anual previa a 2014 para estas carreras, y la empleabilidad de QF ya estaba en
el techo antes de la ley (1s). Si el amparo del SIES entrega las bases de 2012 a 2016-2017, se evalúa agregar el ingreso.
