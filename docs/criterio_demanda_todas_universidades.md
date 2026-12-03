# Criterio fijado antes de correr: la fracción en primera preferencia con todas las universidades, 2007-2025

**Estado:** sin aprobación previa, por decisión de Diego (2026-10-21: "esto es solo un gráfico informativo para mostrarle
a la gente cómo ha ido evolucionando la carrera a través del tiempo después de 2019"); queda como registro de lo que
hace el script. **Script:** 142. **Hallazgo:** 1dg. **Origen:**
pedido de Diego (2026-10-21) de extender hasta 2026 la serie de la demanda por la carrera: "% en primera
preferencia vas a generarlo para todas las universidades, no solo para las 7, y para todas las carreras". Es una
excepción, decidida por Diego, a la regla de no correr análisis nuevos mientras el manuscrito estaba congelado.

**Qué es y qué no es.** Una serie descriptiva. No entra al manuscrito ni a la
cadena, que sigue midiendo la demanda con la medida b del script 84 en 2007-2019. No estima efectos ni ordena carreras.

## La medida

Para cada carrera del pool de 18 y cada admisión de 2007 a 2025: entre los postulantes que ponen la carrera, en
cualquier universidad del sistema centralizado, en alguna de sus ocho primeras preferencias regulares, la fracción que
la pone primera. Es la medida b del 84 sin la restricción a las universidades que dictan la carrera en el DEMRE los 13
años (en QF, siete).

- **Ocho primeras preferencias** siempre, como la cadena y la Figura 1: las listas admiten 10 opciones hasta 2022 y 20
  desde la admisión 2023, la primera de la PAES.
- **Archivos D del DEMRE**, 2007-2025. Formato ancho hasta 2023 y largo desde 2024 (preferencias `REGULAR`), como en el 136.
- **De código del DEMRE a carrera.** 2007-2019: el panel de programas del DEMRE con las reglas de nombres del 84 (las del
  script 26). 2020-2025: la columna `codigo_demre` de la matrícula del Mineduc del mismo año con la regla de glosas del
  pool, como en el 136. Se excluyen los códigos vacíos o "0" (desde 2023 la U. de Chile registra estudiantes sin código).

## Guardas, fijadas antes de correr

1. Con las universidades del conjunto balanceado, 2007-2019 reproduce la medida b del 84 en las 18 carreras (diferencia
   menor que 1e-8).
2. Con las siete universidades de QF, 2020-2025 reproduce la serie de QF del 136.
3. La admisión 2019 se calcula con las dos asignaciones de códigos (la del DEMRE y la del Mineduc). Si en una carrera
   difieren en un punto o más, se informa y sus años 2020-2025 no van en la figura.

## Cómo se muestra

En la lámina 16, después del clic, el panel de la demanda pasa a esta medida en 2007-2025 para las 18 carreras, con la
admisión 2023 marcada (PAES). El texto dice que la medida usa todas las universidades, mientras la lámina 4 y la cadena
usan las que dictan la carrera desde 2007, y que desde 2023 las listas son más largas. No se interpreta la caída de 2023.
