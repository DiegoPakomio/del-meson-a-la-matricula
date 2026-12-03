# Criterio: el eslabón de la oferta contado sin logaritmo y medido en la capacidad que agregan los programas nuevos

**Estado:** aprobado por Diego el 2026-10-07 ("apruebo el criterio y córrelo"), sin cambios, antes de correr. **Script:** 120. **Hallazgo:** 1co. **Origen:** referato
simulado de la octava corrida (`feedback/referato_simulado_2026-10-07b.md`), R1.2: el eslabón de la oferta separa a QF
solo cuando se cuentan programas en logaritmo; con cupos queda 4 de 18 en el pool (1cn) y con las vacantes del SIES, 9 de
18 (1bx). Como QF es la carrera más chica del pool, seis aperturas sobre catorce programas son +0,36 en logaritmo, algo que
una carrera con decenas de programas no logra con las mismas aperturas.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). La rival que sigue en pie es que el eslabón de la oferta
sea un artefacto de la base chica: el logaritmo de un conteo pequeño se mueve mucho con pocas aperturas y es ruidoso, de
modo que la carrera más chica tiene más probabilidad de quedar en un extremo por azar. La prueba robustece el eslabón de
la oferta frente a esa rival, con dos medidas que no dependen del logaritmo de un conteo pequeño.

## Definiciones comunes

- **Programa:** carrera × institución × región de la sede, activo en un año si tiene al menos cinco estudiantes de primer
  año (la definición de 1ak y 1ch). En el pool, la carrera sale de la regla de glosas del paper; en el universo, de la
  carrera genérica del MINEDUC. Datos: el caché del script 113 (`mineduc_primer_anio_programas_2007_2019.rds`).
- **Apertura en el año t:** un programa activo en t que no estuvo activo en ningún año entre 2007 y t − 1 (1ak). Se
  cuentan aperturas de 2008 a 2019. Los cierres no se cuentan.
- **Comparación:** el pool de 18 (principal) y el universo de 50 (secundario), con QF fuera de las comparaciones de cada
  placebo, como en todo el paper.

## Parte A. Las aperturas contadas, sin logaritmo

**Estadístico.** Para cada carrera c, O_post(c) son sus aperturas en 2018-2019, el período posterior del eslabón de la
oferta en la cadena, y N(c) sus aperturas en 2008-2019. Si las aperturas de c siguieran el calendario de las demás
carreras, O_post(c) sería binomial con N(c) intentos y probabilidad π(c), la fracción de las aperturas de 2008-2019 de las
demás carreras que ocurre en 2018-2019 (para QF, las otras 17; para un placebo, las otras 16 sin QF). El estadístico es la
probabilidad de cola superior p(c) = P(Bin(N(c), π(c)) ≥ O_post(c)). Una carrera sin aperturas tiene p(c) = 1.

La cola binomial cuenta aperturas y descuenta el tamaño: una carrera con muchas aperturas previas necesita muchas más en
2018-2019 para quedar en el extremo, y una carrera chica no gana nada por tener una base chica. Netea además la caída común
de las aperturas del sistema, porque π(c) sale de las demás carreras. La inferencia es el lugar de QF entre las dieciocho
por p(c), de menor a mayor, con los empates en contra de QF; la probabilidad binomial misma no se usa como p, porque
supone aperturas independientes.

**Regla.** El eslabón se cumple en el pool si QF queda primera o segunda de 18, y en el universo si queda entre las cinco
primeras de 50. No hay regla de ajuste: el estadístico no tiene un período previo ajustado. Se informa el p de la cadena con
este eslabón en lugar de los programas (ingreso, "plan A", aperturas y matrícula en el pool; sin ingreso en el universo).

**Sensibilidades, sin lectura:** el período posterior en 2016-2019 (la fecha de 2016 de 1cm) y en 2014-2019 (las ventanas
de 1ak).

## Parte B. La capacidad que agregan los programas nuevos

**Serie.** Para cada carrera c y año t entre 2009 y 2019, A(c, t) = 100 × (matrícula de primer año en t en programas
abiertos en t − 1 o en t) / (matrícula de primer año de c en t): el porcentaje de quienes entran a la carrera que lo hace
en un programa de a lo sumo dos años. Pondera cada apertura por los estudiantes que recibe y queda en proporción del tamaño
de la carrera, así que mide capacidad y no número. Empieza en 2009 porque las aperturas se definen desde 2008.

**Estimador y regla.** El SDID de la cadena desde 2018, con 2009-2017 como período previo, el orden con signo, los
empates en contra y la regla de ajuste (fuera del tercio peor). El eslabón se cumple con las reglas de la cadena: primera o
segunda de 18 en el pool, entre las cinco primeras de 50 en el universo. Se informa el p de la cadena con este eslabón en
lugar de los programas.

Con la fecha en 2018, las aperturas de La Frontera (2016) y de la Bernardo O'Higgins (2017) quedan en el período previo de
QF y empeoran su ajuste; se deja así porque es el calendario de la cadena.

## Parte C. Descriptivo: de dónde viene la capacidad en las carreras que superan a QF con cupos

Para QF, Terapia Ocupacional, Obstetricia y Psicología (las tres que quedan sobre QF con cupos en el pool, 1cn): la
matrícula de primer año (MINEDUC) y los cupos del sistema centralizado (DEMRE) en 2017 y en el promedio de 2018-2019,
separados entre programas activos en 2017 y programas abiertos en 2018-2019. Sin regla. Muestra si las tres crecieron en
capacidad por programas que ya existían o por programas nuevos, y si los programas de QF que ya existían perdieron cupos,
como dice VII.D (de 1.021 a 966 en los diez del sistema centralizado).

## Lectura, fijada ahora

- **A y B se cumplen en el pool:** el eslabón de la oferta no es un artefacto de la base chica. QF se separa en número de
  aperturas, contado sin logaritmo, y en la capacidad que esas aperturas agregan; con los cupos totales no se separa porque
  los programas que ya existían racionaron con el corte y recortaron cupos, lo que el marco predice (implicación v).
- **A se cumple y B no:** QF se separa en número de aperturas y no en la capacidad que agregan. El paper dice que el
  eslabón de la oferta se cumple en número de programas y sedes, y no en capacidad.
- **A no se cumple:** el resultado en programas depende del logaritmo de una base chica. El paper lo dice así en la
  introducción y en VI; cómo cambia el estatus del eslabón lo decide Diego. No se agregan pruebas para recuperarlo.
- El universo se informa sea cual sea el resultado y no cambia la lectura del pool.

## Lo que se sabe antes de fijar esto

- **Aperturas (1ak, con las ventanas de la ley en 2014):** QF pasa de 3 aperturas en 2008-2013 a 8 en 2014-2019, mientras
  las del pool caen de 438 a 126; solo QF, Obstetricia (7 a 12) y Medicina (4 a 6) abren más que antes. Por eso la parte A
  se espera favorable. Lo que agrega es la prueba de conteo con el calendario de la cadena (2018-2019) y el lugar de QF
  entre las dieciocho con un estadístico que no premia a las carreras chicas.
- **Capacidad de las aperturas (1ak):** la matrícula de 2019 en programas abiertos en 2014-2019 sobre la de 2013 es 0,56
  en QF, segunda tras Obstetricia (0,64); su cambio frente a 2008-2013 es +0,41, primera de 18 (Medicina Veterinaria
  +0,14). La parte B es la versión fechada en 2018 y con el SDID de la cadena.
- **Programas de QF:** 12 en 2013-2015, 13 en 2016, 14 en 2017, 19 en 2018 y 20 en 2019; aperturas en 2016 (La
  Frontera), 2017 (Bernardo O'Higgins), cinco en 2018 y una en 2019 (Católica del Maule). Los cinco programas nuevos de
  2018 reciben 244 estudiantes (1ae, 1cn).
- **Capacidad total:** cupos 4 de 18 en el pool (+0,225; Terapia Ocupacional +0,367, Obstetricia +0,349, Psicología
  +0,240; 1cn); vacantes del SIES 9 de 18 (1bx); los diez programas de QF del sistema centralizado en 2013 bajan de 1.021 a
  966 cupos en 2019 (VII.D).

## Guardas

- Programas de QF por año: 12, 12, 12, 13, 14, 19 y 20 en 2013-2019; el SDID de programas del pool reproduce +0,319, 1 de 18.
- Aperturas con las ventanas de 1ak: QF 3 y 8; pool 438 y 126.
- Matrícula de 2018 en los cinco programas nuevos de QF: 244; matrícula de QF 1.338 y 1.539 en 2018 y 2019.
- Si alguna guarda no se cumple, el script se detiene y se informa antes de seguir.

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **A y B se cumplen:** en VI, la oración de los cupos dice que el eslabón se sostiene contado sin logaritmo y en la
  capacidad que agregan las aperturas, y no en los cupos totales, porque los programas que ya existían recortaron
  (Sección VII); en I y VIII, el límite de los cupos se dice con esa razón; nueva fila en el Cuadro A2.
- **A sí y B no:** I, VI y VIII dicen que el eslabón de la oferta se cumple en número de programas y sedes y no en
  capacidad.
- **A no:** I y VI dicen que el resultado en programas depende de la escala logarítmica; Diego decide el estatus del eslabón.
- **Parte C:** una oración en VII.E, junto con R2.3, si Diego la quiere.

## Límites

- Las aperturas se cuentan por región: una segunda sede dentro de la misma región no es una apertura (1ak).
- Muchas carreras tienen pocas aperturas, y en la parte A puede haber empates en p(c) = 1 al final del orden; los
  empates de arriba se cuentan en contra de QF.
- La parte B es una proporción y también es más ruidosa en carreras chicas; lo que cambia frente al logaritmo de programas
  es que pondera por estudiantes, de modo que una apertura chica pesa poco.
- Ninguna de las dos partes dice por qué abrieron las universidades; eso sigue en VII.G.
