# Criterio fijado antes de correr: ¿los postulantes quieren la carrera o la universidad?

**Fecha:** 2026-10-05, aprobado por Diego antes de ver resultados. **Origen:** reunión con Paola Bordón del mismo
día (`docs/decisiones.md` §14, punto 1): cuántas veces se pone Química y Farmacia después de ponerla en
primera preferencia. **Script:** 83.

## Pregunta

Entre quienes ponen la carrera en primera preferencia, ¿qué fracción vuelve a ponerla en otra universidad más abajo
en su lista? Si esa fracción sube después de la ley más que en las carreras del pool, el objeto de la elección pasó a
ser la carrera.

## Definiciones

1. **Población.** Postulantes del Archivo D cuya primera preferencia es un programa de la carrera en una universidad
   que la dicta en el DEMRE los 13 años de 2007 a 2019 (conjunto balanceado del script 37; en QF, las siete de la
   Figura A4). La misma regla para cada carrera del pool. Se cuentan todas las filas con código válido, como en el
   script 24. Las columnas de la vía BEA no se usan.
2. **Indicador principal.** Fracción de esa población que lista al menos otro programa de la misma carrera en el
   conjunto balanceado. **Secundario:** número promedio de programas distintos de la carrera, en el mismo conjunto, en
   la lista.
3. **Posiciones.** Solo las primeras 8, porque hasta 2011 la lista admitía 8 y desde 2012, 10.
4. **Clasificación de carreras.** Reglas de nombre del script 26 sobre el panel de programas del script 24.

## Estimación

- SDID sobre la fracción en puntos porcentuales, pool congelado de 18, 2007-2019, tratamiento de QF desde 2014 (misma
  convención que la matrícula y el script 37).
- Placebo in-space: cada donante tratado con QF fuera del pool. Primario: rango de QF por |ATT| entre 18.
  Secundario: cociente |ATT| / RMSPE previo.
- Event-study año a año (efectos fijos de carrera y año, QF × año, base 2013) para la figura, con la banda de los
  placebos.
- Lo mismo para el indicador secundario.
- Secundario descriptivo: el indicador de QF por tercio del puntaje ponderado de la primera preferencia, 2013 frente a
  2019, con los cortes de tercio de 2013 aplicados a los dos años.

## Lectura, fijada de antemano

- Se distingue solo si QF queda primera o segunda de 18 por |ATT| (la misma vara que la matrícula).
- Si el RMSPE previo de QF está entre los peores del pool, el resultado es no concluyente, como el hallazgo 1j. No
  se busca otra especificación.
- 2014 funciona como control interno: las listas de la admisión 2014 se cerraron en enero de 2014, antes de la
  publicación de la ley. Si el indicador responde a la ley, ese año no debería moverse.
- Si sube, una lectura alternativa es el aseguramiento ante un corte más alto (el de QF subió 46 puntos). También sería
  preferencia por la carrera, porque el postulante se asegura dentro de QF y no en otra carrera. El corte por tercio de
  puntaje muestra de dónde viene.
