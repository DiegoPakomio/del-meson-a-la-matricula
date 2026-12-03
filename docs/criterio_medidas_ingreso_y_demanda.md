# Criterio: las medidas del ingreso y de la demanda que pidió la décima corrida

Propuesto y aprobado por Diego el 2026-10-10 ("confío en tu criterio"), con la descarga del IPC del INE. Responde a los cuatro análisis con prioridad de `docs/pendientes.md` §1 (referato simulado de la
décima corrida, `feedback/referato_simulado_2026-10-08b.md`, triage en `docs/decisiones.md` §1l; la opción en pesos
constantes viene del referato externo de Gemini, §1m). Script 129, hallazgo 1cu. Se sube aprobado y antes de correr.

Los cuatro tocan los dos eslabones que fijan el p de la cadena o su orden: el ingreso, que en el universo deja a QF en el
límite de la regla (3 de 34, 1cs), y la demanda, que debe subir antes que la oferta. Cada parte enfrenta una rival que sigue
en pie (filtro de alcance, `docs/decisiones.md` §14).

Nada de lo que sigue cambia la especificación del paper. Cada parte se informa como prueba de ese eslabón, con la lectura
fijada abajo, y la especificación del Cuadro 2 queda como está.

## Parte A. El ingreso con una sola fuente (R1.2)

**Rival.** El punto previo del ingreso al primer año (ingresos de 2012-2014) mezcla dos fuentes: los informes del SIES de 2016
para doce carreras del pool y las fichas del portal para las otras cinco. Si las dos fuentes difieren en composición, el
lugar de QF puede venir de la mezcla.

**Hecho, sin cuenta.** El punto de QF sale del informe N°5 del SIES (Salud, p. 14;
`data/raw/sies_reportes/reportes_sies_2016_ingresos_universidades.csv`). Las doce carreras de los informes son las diez del
informe de salud (Medicina, Odontología, Química y Farmacia, Tecnología Médica, Enfermería, Obstetricia y Puericultura,
Kinesiología, Fonoaudiología, Nutrición y Dietética, Terapia Ocupacional) y dos del informe de tecnología (Ingeniería Civil
Industrial e Ingeniería en Construcción). Las cinco de las fichas son Ingeniería Comercial, Medicina Veterinaria,
Arquitectura, Psicología y Contador Auditor.

**Cuenta.** La misma de 1t (script 48), con la comparación reducida a las doce carreras de los informes: en cada edición, la
razón del ingreso al primer año de cada carrera contra la mediana de las otras once; cambio = log del promedio de las
ediciones 2017-2018, 2019-2020 y 2020-2021 sobre la razón de 2012-2014. Lugar de QF entre doce.

**Regla.** La del ingreso en el pool: el eslabón se cumple si QF queda primera o segunda.

**Lectura fijada.**
- Si se cumple: IV dice de qué informe sale el punto de QF, y que entre las doce carreras de esa fuente QF queda en ese
  lugar. Una oración.
- Si no se cumple: IV dice lo mismo con el lugar, y VI declara que el lugar de QF en el ingreso depende de comparar
  carreras de dos fuentes; recuerda que el ingreso al cuarto año, de una sola fuente y con tres ventanas previas, la deja
  segunda de dieciocho (1cr).

## Parte B. Numerador y denominador del ingreso (R2.2, con la opción de Gemini)

**Rival.** La razón de QF sube de 1,28 a 1,52 si sube el ingreso de QF o si baja la mediana de las demás carreras. El pool
tiene ingenierías y carreras de negocios cuyo ingreso al primer año sigue al ciclo.

**B1. Frente a las carreras de la salud.** La misma cuenta de la Parte A, con la comparación reducida a las diez carreras del
informe de salud del SIES: la razón de cada una contra la mediana de las otras nueve. La clasificación es la del SIES y no
se elige. Lugar de QF entre diez. Regla: primera o segunda.

**B2. El cambio separado en sus dos partes.** El cambio del log de la razón de QF es el cambio del log de su ingreso menos el
cambio del log de la mediana de las demás. Cada edición expresa los montos en pesos de su propio año, así que las dos partes
solo tienen sentido en pesos de un mismo año: se convierten con el índice de precios al consumidor del INE. La base de
precios de cada edición se toma de su metodología (las de 2018-2019 en adelante están en
`data/raw/mifuturo_estadisticas_carrera/`; la de la edición 2015-2016, del informe del SIES). Si la base de alguna edición no
está documentada, B2 se informa solo con las ediciones documentadas, y se dice cuáles quedan fuera.

**Requiere descargar** la serie del IPC del INE (ine.gob.cl). Se pide a Diego junto con la aprobación de este criterio, y la
serie entra al `.bib` y a `docs/data_sources.md`.

**Lo que no cambia con el IPC.** Entre dos ediciones, el deflactor es el mismo para todas las carreras, así que el orden de
las carreras por el cambio de su ingreso es el mismo en pesos corrientes y constantes. El IPC sirve para separar el cambio de
la razón en sus dos partes, no para el lugar de QF. Ese lugar, el de QF por el cambio de su propio ingreso entre las
diecisiete, se informa como B3.

**Lectura fijada.**
- B1: VII.B informa el lugar de QF entre las diez de la salud, en una oración.
- B2: VII.B informa cuánto cambió en pesos constantes el ingreso de QF y cuánto la mediana de las demás. Si la mediana
  baja, la oración dice que la razón sube también por eso, con el número. Si sube o no cambia, dice que el alza de la
  razón viene del ingreso de QF.
- B3: una cláusula junto a B2.

## Parte C. El residuo de la reversión en el universo (R1.3)

**Rival.** En el universo, QF queda tercera en el ingreso detrás de Trabajo Social y Artes, y el texto las descarta porque
"suben desde abajo", sin prueba. En el pool la misma objeción se responde con el residuo sobre la recta entre la caída previa
y el alza (1ag: QF primera de diecisiete, residuo +0,162).

**Cuenta.** La de 1ag (script 58) en el universo. Entran las carreras de las 34 con punto de 2012-2014 que tienen también el
punto de 2009 en las fichas de Futuro Laboral (actualización de diciembre de 2010,
`data/raw/futurolaboral_wayback/edicion_dic2010/`). La correspondencia de nombres se fija en el script antes de calcular
cualquier razón: nombre igual después de normalizar, o una correspondencia uno a uno escrita en una tabla. Si un grupo de
2009 junta dos carreras del universo (por ejemplo "Administración Pública y Ciencias Políticas"), esas carreras quedan
fuera. Razón contra la mediana de las demás carreras con dato en cada edición; caída = log(r 2012-2014 / r 2009); alza =
log(r después / r 2012-2014); para cada carrera, la recta alza sobre caída con las demás y su residuo. Como en el script 57,
el punto de 2009 es el de universidades; donde la ficha no separa por tipo de institución, entra el valor de la ficha y la
carrera queda marcada, y se informa la versión sin las marcadas.

**Regla.** La del ingreso en el universo: QF en el 10% superior de las carreras con los dos puntos.

**Mínimo.** Si menos de veinte carreras tienen los dos puntos, la prueba no se informa y VI saca la frase "dos carreras de
ingreso bajo que suben desde abajo", que queda sin prueba.

**Lectura fijada.** VI reemplaza "suben desde abajo" por el resultado:
- si Trabajo Social y Artes quedan detrás de QF, VI dice que, descontada la reversión, QF queda en su lugar;
- si siguen delante, VI dice que lo siguen estando con la reversión descontada.

Se informa además, sin lectura, el p de la cadena del universo con el residuo en lugar del cambio en el ingreso, como en 1cn
(Parte C) para el pool.

## Parte D. La demanda antes de los programas nuevos (R2.1)

**Rival.** El efecto de la demanda que entra a la cadena (+5,75 puntos, promedio de 2015-2019) incluye el escalón de
2018-2019, que llega con las universidades que entran al sistema, y la mitad de ese escalón es mecánica (1bl). La cadena pide
que la demanda suba antes que la oferta.

**Cuenta.** El SDID de la fracción en primera preferencia (medida b) con el tratamiento desde la admisión 2015 y el panel
cortado en 2017: período posterior 2015-2017. En el pool (dieciocho carreras) y en el universo (cincuenta). Lugar de QF y
ajuste previo, con los placebos de cada carrera calculados igual.

**Regla.** La de la demanda en la cadena: en el pool, primera o segunda con el ajuste previo fuera del tercio peor; en el
universo, el 10% superior (5 de 50) con la misma regla de ajuste. Se informa también el p de la cadena con esa demanda.

**Lectura fijada.**
- Si se cumple en el pool y en el universo: VI dice que la demanda separa a QF ya en 2015-2017, antes de los programas
  nuevos, con su lugar. VII.C usa ese número al hablar del escalón mecánico.
- Si no se cumple en alguno: VI y VII.C dicen que, medida antes de los programas nuevos, la demanda deja a QF en ese lugar.
  La frase de que la demanda subió antes que la oferta se apoya entonces solo en las fechas del Cuadro 3, y se escribe así
  en I y III.

## Guardas (detienen el script si fallan)

- Con las diecisiete carreras se reproduce 1t: QF +0,174, primera de diecisiete, razón 1,282 antes y 1,525 después.
- Con el pool se reproduce 1ag: residuo de QF +0,162, primero de diecisiete.
- En el universo se reproduce 1cs: QF +0,093, tercera de 34.
- La demanda con la ventana completa reproduce 1cd y 1ch: QF primera de dieciocho y segunda de cincuenta.
- Los montos del informe coinciden con la transcripción del script 48.

## Declaración de lo que ya se sabe

- Se sabe que el punto de QF sale del informe de salud, por la transcripción del script 48.
- Se conocen los montos de las doce carreras de los informes, pero no la razón, la mediana ni el lugar de QF entre las doce
  ni entre las diez de la salud.
- Se conocen las brechas de QF en la demanda con la ventana completa: +3,8 en 2015, cerca de ese nivel hasta 2017 (VI). No
  se conocen las de los placebos con el panel cortado en 2017, ni el lugar de QF.
- Se conocen las razones de Trabajo Social y Artes en 2012-2014 y después (1cs). No se conoce su punto de 2009 ni el de las
  demás carreras del universo, salvo las diecisiete del pool.
- No se ha mirado el IPC.
