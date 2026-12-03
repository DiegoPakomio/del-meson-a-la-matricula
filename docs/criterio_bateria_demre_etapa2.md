# Criterio de la segunda etapa de la batería del DEMRE: descontar las tendencias previas

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 85.

## Por qué existe y qué peso tiene

La primera etapa (`docs/criterio_bateria_demre.md`, hallazgo 1bh) comparó promedios antes y después de la ley. En
la medida principal (b), QF quedó 4 de 18. El event-study de esa misma medida mostró a QF plana y dentro de la banda
de los placebos hasta 2014, y por encima de ella todos los años desde 2015. Las carreras que la superaron en la
prueba de promedios (Obstetricia, Odontología, Kinesiología) traían tendencias desde antes, y la prueba de promedios
no las descuenta.

**Esta etapa se diseñó después de ver ese resultado. Se declara así en todo reporte y pesa menos que una prueba
fijada a ciegas.** Para no elegir la medida que favorece a QF, se aplica la misma prueba a todas las medidas de la
batería, se mantiene la principal de la primera etapa y se reportan las dos etapas juntas.

## Estimador

SDID, el estimador del paper, que elige donantes y años previos para reproducir la trayectoria previa de la unidad
tratada y así descuenta tendencias distintas entre carreras.

- Pool congelado de 18, mismas series de la primera etapa (script 84; la (a) del script 83).
- Tratamiento: QF desde la admisión 2015 (las listas de 2014 se cerraron antes de la ley). Ventana 2007-2019; para
  (f), 2007-2018.
- Unidades: puntos porcentuales o puntos de puntaje, en niveles; primeras preferencias en logaritmo, como el
  hallazgo 1j.
- Inferencia: placebo in-space con QF fuera del pool en cada reasignación. Primario: rango de QF por |ATT| entre 18.
  Secundario: cociente |ATT| / RMSPE previo.

## Medidas, todas a la vez

| Medida | Origen | Nota |
|---|---|---|
| (b) Entre quienes la listan, fracción que la pone 1a | Script 84 | **Principal**, la misma de la primera etapa |
| (a) Fracción que repite la carrera | Script 83 | Con tratamiento desde 2014 dio 9 de 18; aquí, desde 2015 |
| (d) Puntaje de la 1a preferencia | Script 84 | |
| (e) Seleccionados que la tenían 1a | Script 84 | |
| (e) Lista de espera por cupo | Script 84 | |
| (f) No quedan y la vuelven a poner 1a | Script 84 | Ventana hasta 2018 |
| Primeras preferencias (log, conjunto balanceado) | Script 37 | Con tratamiento desde 2014 dio 8 de 18 con mal ajuste (hallazgo 1j) |

## Lectura, fijada antes de correr

- **Se distingue** si QF queda primera o segunda de 18 por |ATT| y su ajuste previo no está en el tercio peor del pool
  (rango de RMSPE previo de 13 o peor). Con ajuste en el tercio peor, el resultado es no concluyente, sin buscar
  otra especificación.
- **Si (b) distingue aquí y no en la primera etapa**, se reportan las dos y se escribe que el resultado depende de
  descontar las tendencias previas de las otras carreras, con la advertencia de que esta etapa es posterior. En ese
  caso se agrega, fijado ahora, un leave-one-donor-out de (b): el rango de ATT al sacar cada donante.
- **Si (b) no distingue,** el eslabón de demanda queda descriptivo con las dos etapas.
- Con siete medidas, que alguna quede 1a o 2a es esperable por azar (en promedio 0,8 de 7). Las medidas distintas de
  (b) se reportan como complementarias.
