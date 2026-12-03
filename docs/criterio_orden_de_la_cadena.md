# Criterio fijado antes de correr: el orden de la cadena

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 88. **Origen:** `docs/pendientes.md` §1, punto
(A). Extiende el método del hallazgo 1bk a los demás eslabones.

## Pregunta

La ley no predice solo que cada eslabón suba. Predice el orden: primero la demanda de los postulantes, después la
respuesta de las universidades y al final la matrícula, y todo después de la ley. ¿Siguen los eslabones de QF ese
orden? ¿Cuántas de las otras 17 carreras lo siguen por azar?

## Series (2007-2019, las 18 carreras del pool)

| Eslabón | Serie | Fuente |
|---|---|---|
| Demanda | "De plan B a plan A" (%), universidades con la carrera los 13 años | Script 84 |
| Oferta universitaria | Número de instituciones con matrícula de primer año en la carrera | `panel_matricula_programa_pool18.rds` (script 38) |
| Matrícula | Log de la matrícula de primer año | `panel_matricula_ampliado_2007_2025.rds` |
| Corte (secundario) | Puntaje de corte promedio de los programas de las universidades con la carrera los 13 años | Panel DEMRE (script 24) |

El retorno no entra: no tiene serie anual antes de 2014.

## Método, idéntico al de 1bk

- Cada serie de cada carrera, menos el promedio de las otras carreras del pool (para QF, las 17; para cada donante,
  las otras 16, sin QF).
- Un solo cambio de nivel; candidatos 2010-2018; año estimado = mínimo error cuadrático; se reporta el salto (signo y
  tamaño) y el peso del año, como en 1bk.

## La prueba

Una carrera **sigue la cadena** si cumple las tres condiciones:

1. Los tres quiebres principales (demanda, oferta, matrícula) son **al alza**.
2. Los tres ocurren **en 2015 o después**.
3. Están **en orden**: año de la demanda ≤ año de la oferta ≤ año de la matrícula.

Se cuenta cuántas de las 18 carreras siguen la cadena. Si QF la sigue y lo hacen m carreras en total, la
probabilidad de que una carrera al azar la siga es m/18.

**Lectura, fijada antes:**
- **Apoya la cadena** si QF la sigue y la siguen a lo más dos carreras en total (p ≤ 0,111, la misma vara de siempre).
- **Débil** si QF la sigue pero también otras dos o más.
- **No apoya** si QF no la sigue. Se reporta cuál condición falla.

## Secundarios

- **El corte:** si el quiebre del corte de QF es al alza y no antes del de la demanda.
- **El segundo escalón de "plan A" en 2018-2019, ¿es mecánico?** Se recalcula "plan A" en QF solo entre quienes no
  ponen ningún programa de QF de universidades fuera de las siete. Si el alza de 2018-2019 frente al promedio
  2015-2017 se mantiene en al menos la mitad, no es mecánico; si cae a menos de la mitad, se atribuye sobre todo a
  los programas nuevos.
- La tabla completa de años y saltos de las 18 carreras, para ver qué carreras se acercan al patrón.

## Lo que esta prueba no dice

No muestra que cada eslabón cause el siguiente. Muestra si el orden y el momento son los que predice la ley, y si ese
patrón es raro entre las carreras comparables.
