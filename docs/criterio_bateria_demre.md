# Criterio fijado antes de correr: batería de demanda con las postulaciones del DEMRE

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Origen:** reunión con Paola Bordón (2026-10-05,
`docs/decisiones.md` §14, punto 1). **Script:** 84.

## Lo que ya se vio antes de fijar este criterio

- Medida (a), repetir la carrera en otra universidad: nula, 9 de 18 (hallazgo 1bg). No se vuelve a correr.
- En QF, quienes la ponen primero en las siete universidades de todo el período pasaron a tener más puntaje: 565 de
  1.092 en el tercio alto de 2013, frente a 197 de 645. Por eso la medida (d) no es a ciegas en QF; sí lo es la
  comparación con las otras 17 carreras.

## Reglas comunes

1. **Datos.** Archivo D 2007-2019, vía regular (sin columnas BEA), primeras 8 posiciones de cada lista.
2. **Programas.** Carreras clasificadas con las reglas de nombre del script 26. Solo universidades que tienen la
   carrera en el DEMRE los 13 años (conjunto balanceado, como en (a) y el script 37).
3. **Tiempo.** Las listas de la admisión 2014 se cerraron en enero de 2014, antes de publicarse la ley. Por eso aquí
   el período posterior es la admisión 2015-2019 y el previo, 2007-2014. La medida (a) siguió la convención de la
   matrícula (desde 2014); no se rehace.
4. **Prueba, la misma para todas las medidas.** Diferencias en diferencias simple: para cada carrera, promedio
   2015-2019 menos promedio 2007-2014. Rango de QF por el valor absoluto de esa diferencia entre las 18 carreras del
   pool, p = rango / 18. Se distingue solo si QF queda primera o segunda (la misma vara que la matrícula). No se usa
   SDID: el de las primeras preferencias no logró ajustar el período previo (hallazgo 1j), y una sola prueba simple
   para todas las medidas es más fácil de leer y de defender.
5. **Event-study** por medida (efectos fijos de carrera y año, QF × año, base 2014) con la banda de los placebos,
   para ver la trayectoria previa. No cambia la lectura de la prueba.

## Las medidas

**(b) De plan B a plan A. PRINCIPAL de la batería.** Entre quienes ponen algún programa de la carrera en su lista,
fracción que la pone en primera preferencia. Si QF pasó de opción de respaldo a opción preferida, sube. Es la
principal porque descuenta cuántas personas consideran la carrera y mira solo el lugar que le dan.

**(c) De dónde vienen.** Descriptiva, sin prueba. Entre quienes ponen QF en primera preferencia, distribución de su
segunda preferencia en seis grupos: otro programa de QF; Bioquímica o Química; otra carrera de salud del pool;
Medicina u Odontología; cualquier otra; sin segunda preferencia. Promedio 2007-2014 frente a 2015-2019. Y al revés:
entre quienes ponen QF en segunda preferencia, la carrera de su primera.

**(d) Quiénes postulan.** Puntaje ponderado promedio de la primera preferencia entre quienes ponen la carrera
primero. Puntaje en escala de puntos (las centésimas hasta 2017 se dividen por 100; 0 = no informado).

**(e) Quiénes llenan los cupos.** Entre los seleccionados en la carrera (estado 24, en cualquier posición), fracción
que la tenía en primera preferencia. Si el libro de códigos confirma un estado de lista de espera, se agrega como
secundaria la lista de espera por cupo; si no, se omite.

**(f) Quiénes insisten.** Entre quienes ponen la carrera primero y no quedan seleccionados en ella, fracción que
vuelve a ponerla primero al año siguiente. Período posterior 2015-2018 (hace falta el año siguiente). Condición
previa: el identificador `ID_aux` tiene que ser estable entre años, lo que se acepta si el solapamiento entre años
consecutivos está entre 10% y 30% en todos los pares y cae entre años más separados. Si no se cumple, (f) se
descarta sin calcularla.

## Lectura conjunta

- La batería apoya el eslabón de demanda si la principal, (b), distingue a QF. Las demás se reportan como
  complementarias, distingan o no.
- Se reportan todas, con (a), en un cuadro del apéndice. Con cuatro pruebas, que una sola quede primera o segunda es
  esperable por azar (cada una tiene 2 en 18 de hacerlo); el cuadro lo dice.
- Ninguna medida cambia el estatus del eslabón de demanda en el paper (descriptivo) si (b) no distingue.
