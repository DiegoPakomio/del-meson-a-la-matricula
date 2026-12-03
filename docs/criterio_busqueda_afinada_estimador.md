# Criterio: la búsqueda afinada con el estimador de la demanda y la definición del programa

**Estado:** aprobado por Diego el 2026-10-07 ("apruebo los dos y córrelos"), sin cambios, antes de correr. **Script:** 121. **Hallazgo:** 1cp. **Origen:** referato
simulado de la octava corrida (`feedback/referato_simulado_2026-10-07b.md`), R1.1: el menú de la inferencia afinada (1cn)
no incluye el estimador de la demanda, que se eligió después de ver los datos, ni las variantes de la definición del
programa que VI usa en el universo. Diego aprobó escribir el criterio el 2026-10-07.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). Es la misma rival de 1cn, la búsqueda de especificación,
con el menú completo: el p afinado es válido solo si el menú contiene todo aquello entre lo que se eligió la
especificación de QF. La Sección V declara que "plan A" se comparó primero con una prueba de promedios, en la que QF
quedaba cuarta de dieciocho, y que el SDID se aplicó después; el control sintético clásico también se probó (6 de 18,
script 86).

## El menú ampliado

| Dimensión | Opciones | Origen |
|---|---|---|
| Fecha de programas y matrícula | 2016, 2017, 2018 | 1cn |
| Medida de la oferta | instituciones; programas (región, umbral 5); programas (región, umbral 1); programas (comuna, umbral 5); cupos del sistema centralizado | 1cn, más las dos variantes de programa de 1ch |
| Medida de la demanda | las siete de 1bi | 1cn |
| **Estimador de la demanda** | **SDID; control sintético clásico (sin intercepto ni pesos de tiempo, `sc_estimate`); diferencia de promedios (2015-2019 menos 2007-2014)** | 1bh, 1bi, script 86 |

Son 3 × 5 × 7 × 3 = 315 especificaciones en el pool; con las tres mediciones del ingreso (1t, 1q, 1r), 945. En el
universo, las mismas 315.

**El control sintético clásico y el casco convexo.** El paper descarta el control sintético clásico para la matrícula
porque QF es la carrera más chica del pool desde 2010 (lugar 18 de 18 todos los años) y queda fuera del casco convexo de
sus donantes (nota de la Sección V). En la demanda no pasa: en las siete medidas, QF queda dentro del rango de las otras
diecisiete en los ocho años previos (en "plan A", entre el lugar 12 y el 17 por nivel), y el control sintético clásico de
"plan A" ajustó en el lugar 10 de 18 (script 86). Por eso entra al menú solo en la demanda. Donde una carrera queda en un
extremo y el método no la reproduce, su ajuste previo cae al tercio peor y la regla de ajuste descarta esa especificación,
de modo que la opción no puede favorecer a QF; a lo sumo da una opción más a las carreras de control.

**Reglas por estimador.** Con el SDID y el control sintético clásico, el eslabón usa el orden con signo y la regla de
ajuste de siempre (lugar del error previo fuera del tercio peor). La diferencia de promedios no ajusta un período previo:
para ella no se aplica la regla de ajuste, lo que favorece a las carreras de control (una carrera con tendencia previa al
alza gana con promedios y no paga por su mal ajuste). Programas y matrícula se estiman siempre con SDID.

**Fuera del menú, declarado.** El estimador de programas y matrícula: el SDID estaba en el análisis registrado antes de
estimar la matrícula (preregistro del 2026-08-16) y la cadena lo usa en todos sus eslabones con series anuales; el control
sintético con intercepto se informa aparte en VI como robustez, y con él la cadena no se cumple. Las fechas de 2014 y 2015
para la matrícula, por las razones de 1cn.

## Estadístico, p y lectura (los de 1cn)

Para cada carrera y especificación, el nivel de su cadena es su peor lugar entre los eslabones dividido por el número de
carreras, si cumple el ajuste en todos los que lo piden; si no, 1. Cada carrera se queda con su mejor nivel en el menú. El
p afinado es la fracción de carreras cuyo mejor nivel iguala o mejora el de QF, con los empates en contra de QF.

- **Resiste** si el p afinado es ≤ 2/18 en el pool (con el ingreso, ≤ 2/17).
- **No resiste** si dos o más carreras de control igualan o mejoran el mejor nivel de QF.
- El universo se informa con su regla (≤ 5/50) y no cambia la lectura del pool.

Se informan además las carreras de control que completan su cadena en alguna especificación, con cuál, y la
especificación en que lo hacen.

## Lo que se sabe antes de fijar esto

- Con el menú de 1cn: p afinado 1/18 en el pool, 1/17 con el ingreso, 1/50 en el universo; ninguna carrera de control
  completa su cadena en el pool; sin la regla de ajuste, la mejor de Obstetricia tiene un eslabón en segundo lugar.
- En "plan A", con promedios, QF queda cuarta y la superan Obstetricia (+12,6), Odontología (−9,8) y Kinesiología (−7,2)
  por valor absoluto (1bh); con signo, el orden no se calculó. Con el control sintético clásico QF queda sexta (+3,92,
  ajuste 10 de 18).
- Obstetricia tiene el mayor alza previa de "plan A" del pool, y con promedios es la que más gana. Es la candidata a
  igualar a QF: le haría falta además quedar primera en programas y en matrícula con ajuste aceptable, cosa que con el
  menú de 1cn no logra (su ajuste de matrícula es 16 de 18).
- Las variantes de programa (umbral 1, comuna) dejan a QF tercera y segunda en el universo (1ch); en el pool no se
  calcularon.

## Guardas

- Con SDID y las especificaciones de 1cn, el script reproduce los niveles de 1cn (QF 1/18; los mejores niveles de las
  demás carreras de la tabla de 1cn).
- Con promedios, "plan A" reproduce 1bh (QF +7,2 puntos); con el control sintético clásico, 1bi y el script 86 (QF +3,92,
  ajuste 10 de 18).
- Las series de programas con umbral 1 y por comuna reproducen, en el universo, los lugares de 1ch (3 y 2 de 50).

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **Resiste:** la oración de V que describe el menú suma el estimador de la demanda y las definiciones del programa, y
  el número de especificaciones pasa a 315; VI informa el p afinado con ese menú. La curva del apéndice se queda con las 63
  de 1cn y se dice que el menú ampliado no cambia el resultado.
- **No resiste:** VI informa el p afinado con el menú ampliado como la inferencia de la cadena y nombra las carreras que
  igualan a QF y con qué estimador. Cómo se reorganiza el paper lo decide Diego. No se agregan pruebas para recuperarlo.

## Límites

- La diferencia de promedios sin regla de ajuste es generosa con las carreras de control, a propósito: es la opción que
  la Sección V declara haber probado.
- Las opciones del menú están correlacionadas, así que el menú efectivo es menor que 315.
