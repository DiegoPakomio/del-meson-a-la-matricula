# Criterio fijado antes de correr: controles negativos y diagnósticos de "de plan B a plan A"

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 86. **Origen:** mapa de rivales
(`docs/mapa_rivales_cadena.md`, prueba 1) y diagnósticos que exige la skill de identificación para el control
sintético (placebo en el tiempo). Medida y conjunto de universidades: los del hallazgo 1bi.

## 1. Control negativo: Bioquímica y Química

- **Carreras.** Bioquímica: nombre normalizado que empieza con "BIOQUIMICA". Química: nombre que empieza con "QUIMICA"
  o contiene "LICENCIATURA EN QUIMICA", excluida Química y Farmacia. Solo universidades que tienen la carrera en el
  DEMRE los 13 años. Con menos de tres universidades, la carrera se reporta solo como descripción.
- **Medida.** "De plan B a plan A": entre quienes listan la carrera (primeras 8 posiciones), fracción que la pone 1a.
- **Procedimiento idéntico al de QF.** Cada carrera se trata como unidad tratada frente a las 17 del pool, sin QF.
  - Primera etapa: promedio 2015-2019 menos 2007-2014; rango entre la carrera y las 17 del pool.
  - Segunda etapa: SDID con tratamiento desde 2015; rango de |ATT| entre la carrera y los 17 placebos del hallazgo
    1bi. Ajuste previo comparado con los RMSPE de esos 17.
- **Lectura (sobre la segunda etapa, que es la que distingue a QF):**
  - **Apoya al mandato** si las dos carreras tienen ATT menor que la mitad del de QF (2,87 pp) y ninguna queda 1a o
    2a.
  - **Rival serio** si alguna tiene ATT de al menos 2,87 pp y queda 1a o 2a.
  - **Mixto** en cualquier otro caso.
  - Una carrera con ajuste previo en el tercio peor frente a los 17 placebos es no concluyente.
- **Advertencia.** Bioquímica no está del todo libre de la Ley 20.724 (bioequivalencia en laboratorios). Eso empuja a
  favor del rival.

## 2. Placebo en el tiempo para QF

- Solo datos 2007-2014. Leyes falsas en 2010, 2011 y 2012 (con 3, 4 y 5 años previos). SDID con QF tratada desde la
  fecha falsa y placebo in-space con las 17 en la misma fecha.
- **Pasa** si en ninguna fecha falsa QF queda 1a o 2a con |ATT| de al menos 2,87 pp. Si falla en alguna, se reporta
  como debilidad del resultado.

## 3. Control sintético clásico como chequeo

- El mismo panel de 18, tratamiento desde 2015, control sintético sin intercepto ni pesos de tiempo
  (`synthdid::sc_estimate`), placebo in-space.
- Se reporta ATT, ajuste previo y rango. Comparte variación con el SDID, así que no cuenta como confirmación
  independiente. Si no distingue, se escribe que el resultado depende de permitir una diferencia de nivel entre QF y
  su sintético.
