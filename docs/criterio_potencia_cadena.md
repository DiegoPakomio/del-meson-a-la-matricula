# Criterio: la potencia de la prueba de la cadena con cadenas plantadas en las carreras de control

**Estado:** aprobado por Diego el 2026-10-07 ("apruebo los dos y córrelos"), sin cambios, antes de correr. **Script:** 122. **Hallazgo:** 1cq. **Origen:** referato
simulado de la octava corrida (`feedback/referato_simulado_2026-10-07b.md`), R3.2: la introducción dice que "la forma de
la prueba es la otra parte del aporte", y el referí pide mostrar su tamaño y su potencia o retirar la frase. Diego decidió
el 2026-10-07 hacer la prueba y, si no da concluyente, retirar la frase sin declararlo.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). No es una pregunta lateral: decide si el paper puede
afirmar algo sobre la prueba que usa para establecer su resultado. Responde a la rival de que la cadena de QF, aunque
única, provenga de una prueba que casi nunca detecta cadenas reales o que las fabrica.

## Diseño

**Especificación:** la del paper. Ingreso al primer año (cambio de 1t), "plan A" desde la admisión 2015, programas (región,
umbral 5) y matrícula desde 2018, SDID con la convención de siempre, orden con signo, regla de ajuste (fuera del tercio
peor) e intersección-unión.

**Comparación:** las diecisiete carreras de control del pool, sin Química y Farmacia, cuya serie lleva el efecto
verdadero. Cada carrera de control hace por turno de carrera "tratada" frente a las otras dieciséis, con la carrera
tratada fuera de los donantes de cada placebo. Con diecisiete carreras, un eslabón se cumple si la tratada queda primera o
segunda con el ajuste en los once mejores (fuera del tercio peor de 17); en el ingreso, entre dieciséis carreras (falta
Derecho), primera o segunda. Para Derecho, la cadena se evalúa en los tres eslabones con series anuales.

**Cadena plantada.** A la serie de la carrera tratada se le suma, en cada eslabón y desde su fecha, la brecha año a año
que el SDID estima para Química y Farmacia en ese eslabón (en puntos para "plan A" y en logaritmo para programas y
matrícula), y al cambio de su ingreso, el de QF (+0,174). El período previo no cambia, así que el ajuste tampoco. Dos
tamaños: la cadena de QF entera (δ = 1) y la mitad (δ = 0,5).

**Sin planta.** La misma prueba con las series observadas: cuántas de las diecisiete carreras arman su cadena cuando les
toca ser la tratada. Es la tasa de cadenas falsas de la prueba en estos datos.

## Estadísticos

- **Potencia:** la fracción de las diecisiete carreras en que la cadena plantada se detecta (todos sus eslabones se
  cumplen), con δ = 1 y con δ = 0,5. Se informa también por eslabón.
- **Cadenas falsas:** el número de carreras que arman su cadena sin planta.

## Lectura, fijada ahora

- **Concluyente** si, con la cadena del tamaño de la de QF (δ = 1), la prueba la detecta en al menos 80% de las carreras
  (14 de 17 o más), y sin planta arman su cadena a lo sumo dos de las diecisiete (el nivel nominal de cada eslabón es 2/17).
  La frase del aporte se mantiene, y V o el apéndice informan la potencia y las cadenas falsas en una oración.
- **No concluyente** en cualquier otro caso: la frase "La forma de la prueba es la otra parte del aporte" sale de la
  introducción, sin declararlo, y la prueba queda como el método del paper.
- δ = 0,5 se informa sin lectura: describe cómo cae la potencia con el tamaño.

## Lo que se sabe antes de fijar esto

- Con la especificación del paper, QF queda primera en los cuatro eslabones con ajustes 8, 3 y 8 (y el ingreso sin
  ajuste); ninguna carrera de control completa su cadena en ninguna de las 63 especificaciones de 1cn, con QF entre las
  comparadas.
- Las cadenas reales fechadas con las ventanas de las leyes fingidas se detectan (1cn, parte B): con menos años previos,
  la prueba sigue viendo la cadena de QF.
- Las carreras con peor ajuste previo (Obstetricia y Terapia Ocupacional, por sus tendencias) pueden no detectar una
  cadena plantada aunque el efecto sea grande, porque el ajuste no cambia con la planta. Eso baja la potencia y es parte
  de lo que la prueba mide.

## Guardas

- Las brechas de QF que se plantan reproducen sus efectos: +5,75 en "plan A", +0,319 en programas y +0,328 en matrícula
  (promedios de las brechas desde la fecha de cada eslabón).
- Con QF incluida, la especificación del paper reproduce los lugares y ajustes de 1cn.

## Límites

- Plantar las brechas de QF supone que el efecto se suma a la trayectoria de cada carrera sin cambiarla antes de la fecha.
- Diecisiete carreras dan una potencia estimada con poca precisión (cada carrera vale casi seis puntos).
- La prueba no dice nada sobre otros diseños con una unidad tratada; mide esta prueba en estos datos.
