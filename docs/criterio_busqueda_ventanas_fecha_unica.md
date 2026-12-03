# Criterio fijado antes de correr: la búsqueda de ventanas con la cadena con una sola fecha

**Estado:** aprobado por Diego el 2026-10-19 ("Apruebo el criterio de D8 tal como está"), antes de correr. Al aprobarlo
no se había calculado el lugar de ninguna carrera de control con otra ventana. **Script:** el 138. **Hallazgo:** el 1dd. **Origen:** R1.1 de la duodécima corrida
del referato simulado (`feedback/referato_simulado_2026-10-19.md`; triage en `docs/decisiones.md` §1q).

Pasa el filtro de alcance (`docs/decisiones.md` §14): enfrenta a la cadena con la rival que sigue en pie contra su
inferencia, que la cadena se cumpla porque la ventana de programas y matrícula (2018-2019) se eligió conociendo el
resultado. La búsqueda afinada del apéndice no la descuenta, porque se hizo con la versión con fechas por eslabón y
ninguna de sus 10.584 especificaciones es la del diseño principal.

## Qué se sabe antes de fijar esto

Se declara todo lo que ya se conoce:

| Eslabón | QF con cada ventana (lugar con signo entre 18) | Fuente |
|---|---|---|
| Fracción en primera preferencia | 2015-2017 +3,59 (1); 2015-2019 +5,75 (1); 2018-2019 +8,99 (1) | 1cz |
| Programas | 2015-2017 +0,029 (5); 2015-2019 +0,172 (2); 2018-2019 +0,387 (2), detrás de Obstetricia | 1cz |
| Matrícula de primer año | 2015-2017 +0,009 (7); 2015-2019 +0,145 (3); 2018-2019 +0,350 (1) | 1cz |
| Ingreso al primer año | +0,174 (1 de 17); no depende de la ventana | 1t, 1cz |

- Con 2015-2019 en programas y matrícula, la cadena de QF no se cumple (la matrícula queda tercera). Está en el Cuadro A2.
- La Figura 2 muestra las brechas de cada carrera de control año a año. **No se calculó** el lugar de ninguna carrera de
  control con otra ventana, ni la mejor cadena de ninguna.
- Los lugares de QF con 2016-2019 y 2017-2019, y con las ventanas que terminan antes de 2019, no se han calculado.

## El diseño

**Lo que no cambia.** El diseño de `docs/criterio_cadena_fecha_unica.md`, igual que en los scripts 134 y 135:
- la ley en 2014 y la admisión 2015 como primera cohorte expuesta;
- 2007-2014 como período previo y 2015-2019 como período posterior del ajuste;
- el SDID de `synthdid` sin covariables, con cada carrera de control tratada por turno y QF fuera de sus donantes;
- las medidas de cada eslabón, el pool de 17 y el universo de 50;
- la regla de ajuste: el error previo de 2007-2014 fuera del tercio peor.

Como el período previo y el ajuste no cambian, las brechas de cada año y el lugar del ajuste de cada carrera son los mismos
del script 134. La ventana solo cambia qué años se promedian.

**Lo que se busca.** Cada carrera elige su ventana en cada eslabón con series anuales, por separado. Una ventana es
cualquier tramo de años seguidos de al menos dos años dentro de 2015-2019. Son diez:
- 2015-2016, 2015-2017, 2015-2018 y 2015-2019;
- 2016-2017, 2016-2018 y 2016-2019;
- 2017-2018 y 2017-2019;
- 2018-2019.

Con diez ventanas en la demanda, diez en programas y diez en matrícula, son 1.000 especificaciones. El ingreso tiene una
sola medida, porque su ventana la fijan las ediciones y no depende de esta elección.

**Por qué este menú.** Da a cada carrera de control toda la libertad que tuvo QF al elegir sus ventanas: el inicio y el
fin, y cada eslabón por separado. Más libertad solo puede perjudicar a QF, porque cada placebo tiene más ocasiones de armar
su cadena. Por eso no se elige una versión más chica después de ver el resultado.

## Estadístico y lectura, fijados ahora

Son los de la búsqueda anterior (`docs/criterio_cadena_placebos_afinados.md` y `docs/criterio_menu_afinado_completo.md`),
sin cambios:
- **Lugar.** El lugar de cada carrera c en el eslabón k con la especificación s es su posición entre los 18 efectos con
  signo de esa especificación (17 en el ingreso, sin Derecho), con los empates en contra. Para cada ventana se calcula el
  efecto de las 18 carreras y se ordenan.
- **Nivel.** El nivel de la cadena de c en s es el mayor de sus lugares relativos (lugar dividido por el número de carreras
  del eslabón) si su ajuste está fuera del tercio peor en los tres eslabones con series anuales; si no, es 1.
- **Mejor cadena.** Q(c) es el menor nivel de c entre las 1.000 especificaciones.
- **p afinado.** Es el número de carreras con Q(c) ≤ Q(QF), QF incluida, dividido por el número de carreras que compiten.
  Los empates cuentan en contra de QF.

**La prueba principal usa los tres eslabones con series anuales** (demanda, programas y matrícula), con las 18 carreras.
Con el ingreso dentro, la prueba no puede fallar por la ventana. El ingreso no depende de ella, QF es primera en él, y
cualquier carrera de control queda a lo sumo segunda de 17 (nivel 2/17 = 0,118). La mejor cadena de QF tiene a lo más
nivel 2/18 = 0,111, así que ninguna carrera de control podría igualarla. La versión con el ingreso se informa igual, con
las 17 carreras que lo tienen.

**Resiste si** el p afinado con tres eslabones es ≤ 2/18 = 0,111: a lo sumo una carrera de control iguala o mejora la
mejor cadena de QF en alguna especificación. Es el umbral de la búsqueda anterior con tres eslabones.

**Secundario: el universo de 50.** Es el mismo menú con las 50 carreras como donantes y placebos. El script 135 no guardó
las brechas anuales del universo, así que se estiman de nuevo con el mismo código. Antes de calcular cualquier número
nuevo, el script reproduce los efectos de QF del Cuadro 2. La prueba principal usa los tres eslabones, con las 50 carreras; resiste si el p afinado es ≤ 5/50, el 10% de la regla
del universo. La versión con el ingreso, con las 34 carreras que lo tienen, se informa igual.

**Se informa siempre, resista o no:**
- un cuadro del apéndice con el lugar de QF en cada eslabón y cada ventana;
- la mejor cadena de QF y la de las dos carreras de control que más se acercan, con sus ventanas;
- la versión reducida, con la demanda fija en 2015-2019 y una sola ventana común a programas y matrícula entre las cuatro
  que terminan en 2019 (cuatro especificaciones). Es la elección que el diseño hizo de verdad.

## Qué cambia en el manuscrito según el resultado

**Si resiste.**
- La oración de V sobre la búsqueda pasa a describir esta búsqueda, con su p afinado, en el diseño principal. La búsqueda
  de la versión con fechas por eslabón queda en el apéndice como antes.
- El cuadro de las ventanas va al apéndice.
- El resumen y la introducción no cambian, salvo una cláusula en I con el dato.

**Si no resiste.**
- V y VI dicen que la cadena depende de la ventana y que la ventana se eligió conociendo el resultado, con el p afinado y
  las carreras que arman su cadena.
- El resumen, la introducción y la conclusión lo recuerdan con el dato.
- El resultado no se esconde ni se cambia el menú.

## Guardas, antes de cualquier número nuevo

Con las brechas del script 134 y la ventana 2018-2019, el script reproduce:
- la demanda en 2015-2019: +5,75, 1 de 18, ajuste 8;
- programas: +0,387, 2 de 18, ajuste 4;
- matrícula: +0,350, 1 de 18, ajuste 11;
- la cadena: p = 0,111.

Con 2015-2019 en matrícula reproduce +0,145, 3 de 18 con signo. En el universo reproduce el Cuadro 2: 2, 4 y 4 de 50, y
p = 0,088.

## Adenda: la búsqueda sin la regla de ajuste

**Estado:** propuesta el 2026-10-19, después de correr el script 138 y antes de calcular esta versión; aprobada por Diego
el mismo día ("Apruebo la adenda tal como está"), antes de correr. **Script:** el 139. **Hallazgo:** el 1de.

**Por qué.** Con la regla de ajuste quedan 8 de 18 carreras en el pool y 19 de 50 en el universo (1dd). La pregunta obvia de
un referí es qué pasa sin ella. Es la misma sensibilidad que se informó con la búsqueda de la versión con fechas por eslabón
(1ct y 1cx; `docs/criterio_menu_completo_sin_regla_ajuste.md`), con la misma lectura.

**Qué se calcula.** El mismo menú de 1.000 especificaciones, con las tablas de `data/processed/busqueda_ventanas_fecha_unica.rds`
y sin la regla: el nivel de cada carrera en cada especificación es el peor de sus lugares relativos, cualquiera sea su
ajuste previo. No se estima nada nuevo. Se calcula en el pool y en el universo, con tres eslabones y con el ingreso, y en la
versión reducida.

**Se informa:**
- el p afinado sin la regla;
- las carreras que igualan o superan a QF, con su mejor especificación y el lugar de su ajuste previo en cada eslabón;
- en el universo, la mejor cadena de Ingeniería en Control de Gestión y de Administración Pública, las que VI nombra.

**Guarda:** con la regla, el script reproduce los p de 1dd: 1/18, 1/17, 1/50 y 1/34, y 1/18 y 1/50 en la versión reducida.

### Lo que ya se sabe

- **El lugar de ajuste previo de cada carrera en cada eslabón** (1dd). En el pool, QF tiene 8, 4 y 11; Obstetricia, 18, 18
  y 16; Terapia Ocupacional, 13, 17 y 18; Medicina Veterinaria, 12, 15 y 10. En el universo, Ingeniería en Control de
  Gestión tiene 50, 46 y 49.
- **Lo que dice el manuscrito con la ventana del diseño.** Obstetricia queda segunda en la demanda (+3,44), primera en
  programas (+0,414) y tercera en matrícula (+0,285) en 2018-2019. Es probable que, eligiendo ventanas, iguale o supere a
  QF. En el universo, Ingeniería en Control de Gestión queda entre las tres primeras en los tres eslabones con esa ventana,
  y Administración Pública, primera en programas y en matrícula.
- **No se conoce** el nivel sin la regla de ninguna carrera de control. El script 138 calculó y guardó sus lugares en cada
  ventana, pero solo imprimió los de QF, Tecnología Médica y Contador Auditor.

### Lectura fijada

La regla de ajuste sigue siendo la principal: está en el Cuadro 1 desde antes de estimar, y el p afinado del paper es el de
1dd. Esta versión se informa siempre, como sensibilidad.
- **Si sin la regla el p queda dentro de los umbrales** (≤ 2/18 en el pool y ≤ 5/50 en el universo, con tres eslabones): el
  apéndice y una cláusula de V dicen quién iguala a QF sin la regla y que el p no sale de esos umbrales.
- **Si sale de ellos:** V dice que la búsqueda de ventanas resiste con la regla de ajuste y no sin ella, y nombra las
  carreras que igualan o superan a QF, con el lugar de su ajuste previo. El resumen, I y VIII lo recuerdan con el dato.

En los dos casos, VI corrige lo que dice de Ingeniería en Control de Gestión: además de no tener ingreso previo, su ajuste
está en el tercio peor en los tres eslabones (1dd).
