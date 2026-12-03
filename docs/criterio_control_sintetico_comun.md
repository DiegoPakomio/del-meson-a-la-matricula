# Criterio fijado antes de correr: un solo control sintético para toda la cadena

**Estado:** aprobado por Diego el 2026-10-05 ("escribe el criterio de B y córrelo"), antes de correr. **Script:** 90.
**Origen:** `docs/pendientes.md` §1, punto (B). Método: Sun, Ben-Michael y Feller (2025, *Review of Economics and
Statistics*), pesos comunes para varios resultados.

## Pregunta

Hoy cada eslabón tiene su propio contrafactual. ¿Qué pasa si se arma una sola QF sintética, con los mismos pesos de
donantes para todos los eslabones, y se mira cuánto se aparta cada uno de ella? ¿Se aparta la cadena completa más que
la de cualquier otra carrera?

## Resultados (las 18 carreras del pool, 2007-2019; series del script 88)

| Eslabón | Serie |
|---|---|
| Demanda | "De plan B a plan A" (%) |
| Corte | Puntaje de corte promedio de los programas de las universidades con la carrera los 13 años |
| Oferta | Log del número de instituciones con matrícula de primer año (la escala de 1bm) |
| Matrícula | Log de la matrícula de primer año |

## Estimador

1. **Años para ajustar los pesos: 2007-2013**, anteriores a cualquier eslabón tratado (la matrícula de 2014 ya es
   posterior a la ley). 2014 se reporta como primer año posterior; en las series del DEMRE funciona como control,
   porque sus listas se cerraron antes de la ley.
2. **Cada serie se centra en el promedio 2007-2013 de su carrera** (permite que QF tenga un nivel distinto al de su
   sintético, como el SDID y Ferman y Pinto, 2021) y **se divide por la desviación estándar de las series centradas de
   las 17 carreras de control en 2007-2013**, para que cada eslabón pese parecido.
3. **Pesos:** no negativos, que suman uno, y minimizan la distancia entre QF y la combinación de donantes en los 4 × 7
   = 28 puntos previos apilados. Solver: programación cuadrática (`osqp`).
4. **Brecha** de cada eslabón y año = QF menos su sintético, en las unidades estandarizadas y en las originales.
   **Efecto por eslabón** = brecha promedio 2015-2019. Para la matrícula se reporta también 2014-2019.
5. **Índice de la cadena** = promedio de los efectos estandarizados de los cuatro eslabones. Todos deben subir, así
   que se lee con signo.

## Inferencia

Placebo in-space: cada carrera de control se trata como si fuera QF, con QF fuera del pool, y se repite todo el
procedimiento, incluidos la estandarización y los pesos.

- **Principal:** lugar de QF por el índice de la cadena, con signo, entre las 18. p = lugar / 18.
- **Secundarios:** lugar de cada eslabón por su efecto con signo; ajuste previo (RMSPE estandarizado de los 28
  puntos) y su lugar; pesos de los donantes; brecha de 2014.

## Lectura, fijada antes

- **Distingue la cadena** si QF queda primera o segunda por el índice (p ≤ 0,111) y su ajuste previo no está en el
  tercio peor del pool (lugar 13 o peor = no concluyente).
- **No distingue** si queda tercera o más abajo.
- Por eslabón se reporta el lugar, sin lectura propia: el principal es el índice.
- Los pesos comunes valen para todos los eslabones, así que un eslabón con mal ajuste individual se reporta como tal,
  sin rehacer los pesos.
- Este control sintético comparte variación con el SDID de la matrícula: no es una confirmación independiente de ese
  resultado. Lo nuevo es que toda la cadena se mide contra un solo contrafactual.
