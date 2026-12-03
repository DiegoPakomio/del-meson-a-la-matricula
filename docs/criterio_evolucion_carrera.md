# Criterio fijado antes de correr: Química y Farmacia, 2007-2026

**Estado:** aprobado por Diego el 2026-10-18, antes de correr, con las tres recomendaciones: dos figuras, cuatro líneas y
dos franjas, y las farmacias fuera. **Script:** 136. **Hallazgo:** 1db. **Origen:** idea de Diego (2026-10-18), tarea D2 del plan de mejora
(`docs/plan_mejora_manuscrito.md`). Responde también a la matrícula de 2020 en adelante, descriptiva (R1.1 de la décima
corrida y R2.3 de la undécima), y al pedido de Paola de llevar las series hasta 2025-2026.

**Qué es y qué no es.** Es una descripción de cómo evolucionó la carrera, para el lector. No estima efectos ni ordena carreras: la inferencia del paper sigue siendo la cadena con una sola fecha en 2007-2019
(1cz y 1da). La regla del proyecto vale aquí: los niveles ilustran, y la prueba es QF frente a las carreras comparables.

## Decisiones tomadas al aprobarlo (las tres recomendaciones)

1. **Una figura o dos.** Recomendación: dos.
   - **Figura de niveles de QF (cuerpo del paper y primera lámina):** muestra la carrera tal como creció.
   - **Figura índice, 2013 = 100 (apéndice):** QF frente a la mediana y el rango intercuartil del pool. Es la que
     permite decir "más que las demás" sin poner dos escalas en un mismo panel.
2. **Qué fechas marcar.** Recomendación: cuatro líneas y dos franjas, para que la figura se lea:
   - la ley, entre las admisiones 2014 y 2015;
   - la gratuidad, desde la admisión 2016;
   - el Decreto N°17, antes de la admisión 2018;
   - el fin de la ventana del paper, entre 2019 y 2020;
   - la pandemia (2020-2021), como franja;
   - la segunda ola de aperturas (2023-2026), como franja en los paneles de oferta.
   
   El caso de colusión (2012-2013) y la fiscalización (2014-2015) van en la nota, no en el gráfico.
3. **Las farmacias abiertas por año (registro del ISP).** Recomendación: dejarlas fuera de esta figura y usarlas en la
   lámina del shock. Son contexto del mercado laboral, no de la carrera.

## Paneles y fuentes

| Panel | Medida | Fuente | Años |
|---|---|---|---|
| Matrícula de primer año | Total de QF, y por tipo de universidad (estatales del CRUCH, privadas del CRUCH y privadas fuera del CRUCH) | Microdatos del Mineduc con la regla de glosas del pool (2007-2025); archivo por programa de 2026 con la misma regla | 2007-2026 |
| Programas e instituciones | Programas (carrera × institución × región de la sede, con al menos cinco estudiantes de primer año, la definición de 1ch) e instituciones | Las mismas | 2007-2026 |
| Vacantes | Vacantes de QF de todo el sistema (semestre uno más dos), con la corrección de la falla de reporte de 1bx | Oferta Académica del SIES | 2010-2025 |
| Demanda | Fracción en primera preferencia de QF (las ocho primeras opciones de la lista) | Archivos D del DEMRE | Admisiones 2007-2025 |
| Ingreso al primer año | Razón del ingreso de QF frente a la mediana del pool, por edición, rotulada con su ventana de ingresos | Las ediciones de mifuturo que ya usa el paper (desde 2006-2009 y 2012-2014 hasta 2025-2026) | Ediciones disponibles |
| Titulados | Titulados de QF por año, pregrado profesional en universidades | Titulados del Mineduc (versión 20260817 para 2024-2025) | 2007-2025 |

**Lo que se deja fuera, y por qué.**
- **El puntaje de corte.** La escala cambia: PSU hasta la admisión 2020, PDT en 2021-2022 y PAES desde 2023. Un corte
  de 2019 y uno de 2024 no se comparan. Queda en VII.D para 2007-2019.
- **La admisión 2026 del DEMRE.** No está en este repo; está en el repo conjunto, y traerla exige citar su fuente. El panel
  de demanda termina en 2025.

## Reglas

- **Una fuente por serie, con su corte declarado.** El punto de 2026 de matrícula y programas sale de otra base (el
  archivo por programa), y la figura lo marca distinto. Su diferencia con la cifra de INDICES que da Paola para 2026
  (3.900) se informa sin forzarla.
- **Composición declarada.** La matrícula y la demanda de todo el mercado cambian de composición cuando entran
  universidades (7 con QF en el sistema en 2011, 14 en 2019). La nota de la figura lo dice.
- **La demanda con el cambio de prueba.** Antes de correr se revisa en los libros de códigos de 2020-2025 cuántas
  opciones admite la lista cada año. La medida usa siempre las ocho primeras, y si el largo de la lista cambia, la nota lo
  dice; no se corrige.
- **Los titulados como oferta de profesionales.** Se muestran como la oferta que llega al mercado, sin proyectar, y no
  como un resultado de la decisión de estudiar (regla de `CLAUDE.md`).
- **El ingreso como razón.** El panel muestra el ingreso relativo a la mediana del pool, y su rótulo lo dice.
- **Sin inferencia.** No hay lugares, p ni contrafactual. La figura índice muestra la mediana y el rango intercuartil del
  pool para dar escala, no para probar nada.

## Guardas (antes de cualquier número nuevo)

- **Matrícula de primer año de QF:** 687 en 2007, 792 en 2013, 1.338 en 2018 y 1.539 en 2019 (Sección IV), igual que el
  panel del script 10 en 2007-2025.
- **Programas de QF:** 12 en 2013, 2014 y 2015, 13 en 2016, 14 en 2017, 19 en 2018 y 20 en 2019 (1ch).
- **Fracción en primera preferencia de QF en 2007-2019:** idéntica a la serie de la cadena (`orden_de_la_cadena.rds`).
- **Vacantes de QF en 2010-2019:** idénticas al panel de 1bx.
- **Titulados de QF:** 955, 1.051 y 1.007 en 2023-2025, y el nivel de 2013-2015 de 497 al año (1cl).
- **Razón del ingreso de QF:** 1,46 en 2006-2009, 1,28 en 2012-2014 y 1,52 en las ediciones de 2014-2019 (VII.B).

## Qué se sabe antes de fijar esto

Las cifras de las guardas. Además, la figura de Paola con INDICES: QF pasa de 12 programas en 2013 a 35 en 2026 y de 801
matrículas de primer año a 3.900. Hubo una ola de privadas fuera del CRUCH entre 2016 y 2021 y otra encabezada por
universidades del CRUCH, sobre todo estatales, entre 2023 y 2026. Lo nuevo es todo lo posterior a 2019 con las fuentes
de este repo, y la figura índice.

## Qué se entrega

- **La figura de niveles:** `output/figuras/evolucion_qf_2007_2026.png`.
- **La figura índice:** `output/figuras/evolucion_qf_indice_pool.png`.
- **Las series:** `data/processed/evolucion_qf_2007_2026.rds`.
- **El hallazgo 1db,** con las cifras de cada panel en 2013, 2019 y el último año.

Entra al manuscrito en E1 (Sección IV, o un párrafo nuevo antes de V).
