# Criterio fijado antes de correr: la falsificación, la fuerza y la figura de la cadena con la oferta medida en programas, y el perfil previo de QF, Terapia Ocupacional y Obstetricia

**Estado:** fijado, aprobado por Diego el 2026-10-07 antes de correr. **Script:** 118. **Hallazgo:** 1cm. **Origen:** el esqueleto de la
reescritura aprobado por Diego el 2026-10-07. La cadena que va al cuerpo del paper mide la oferta en programas (1ch), pero la
falsificación (1cf), la fuerza, el conteo y las sensibilidades de fecha (1cd) y la figura del calendario (1cg) se hicieron
contando instituciones. Este criterio los repite con programas, sin cambiar nada más, y registra los datos de Terapia
Ocupacional y Obstetricia frente a QF que el paper usa para explicar el estimador y el resultado con control sintético con
intercepto (1cj). No agrega pruebas nuevas.

## Lo que no cambia

Todo lo de `docs/criterio_cadena_con_calendario.md` y `docs/criterio_cadena_universo_programas.md`, salvo la medida de
la oferta: SDID por eslabón desde su fecha, pool de 18, QF fuera de los donantes de cada placebo, orden con signo y empates
en contra de QF, regla de ajuste (QF fuera del tercio peor del error previo, 13 o peor de 18), intersección-unión (p de la
cadena = el mayor p de sus eslabones). Programa = carrera × institución × región de la sede, activo con al menos cinco
estudiantes de primer año (1ak, 1ch); en el pool, con las glosas del paper (serie `series_programas_pool` del script 113).
Ingreso, "plan A" y matrícula son las series de 1cd.

## Qué se corre

1. **La ley fingida con programas.** Datos hasta 2014, sin ingreso. Ley fingida en 2009 (plan A desde 2010; programas y
   matrícula desde 2013) y en 2010 (plan A desde 2011; programas y matrícula en 2014). **Pasa** si la cadena fingida no
   se cumple con ninguna de las dos fechas por la regla principal.
2. **Bioquímica y Química con programas.** Clasificación genérica del MINEDUC ("Bioquímica" y "Química, Licenciado en
   Química"), sus programas con la misma definición, fechas reales (plan A 2015; programas y matrícula 2018), cada una
   tratada frente a las 17 del pool y ubicada entre ella y los 17 placebos. Tres eslabones, sin ingreso. **Pasa** si en
   ninguna de las dos se cumple la cadena y las dos quedan bajo QF en la fuerza de esos tres eslabones. Si alguna tiene
   cero programas en algún año, se informa y se usa el logaritmo de uno más los programas para las tres series en
   competencia.
3. **Fuerza y conteo con programas** (secundarios 1 y 2 de 1cd). Cada efecto dividido por la desviación estándar de los
   17 placebos de su eslabón; suma de los cuatro; lugar de QF entre las 17 carreras con todos los datos, la segunda y el
   margen. Conteo: en cuántos eslabones queda QF primera o segunda y cuántas carreras llegan a ese número.
4. **Sensibilidades de fecha y de signo con programas** (las de 1cd que dependían de la medida): programas y matrícula
   desde 2017 y desde 2016, y orden por tamaño absoluto. Cada una con sus lugares, el p de la cadena y si se cumple. Las
   de tendencias previas (cociente y exclusión de Abadie) ya están con programas en 1cj y no se repiten.
5. **La figura del calendario con programas.** La de 1cg (QF y Bioquímica, una fila por eslabón con la brecha año a año,
   su lugar y los hitos), con la fila de programas en lugar de la de instituciones.
6. **El perfil previo de QF, Terapia Ocupacional y Obstetricia (descriptivo).** Para las 18 carreras del pool, con las
   series de 1cd y 1ch:
   - matrícula de primer año en 2007, 2011, 2014 y 2017, y el lugar de cada carrera por tamaño en cada año de 2007 a 2017;
   - pendiente de la log-matrícula en 2007-2017 (mínimos cuadrados sobre el año) y su lugar entre 18;
   - programas activos en 2007, 2014 y 2017, y el cambio de su logaritmo entre 2007 y 2014 con su lugar;
   - "plan A" en 2007 y 2014, su cambio en puntos y su pendiente en 2007-2014, con sus lugares.
   Sin regla: se informan los números.

## Lo que se sabe antes de fijar esto

- **Con instituciones:** la ley fingida no produce la cadena (en 2009, plan A 5, instituciones 3 y matrícula 4; en 2010,
  plan A 4, instituciones 15 y matrícula 1 de 18); Bioquímica queda 12, 2 y 1 y Química 6, 18 y 10, con fuerza 3,96 y
  −6,52 frente a 8,91 de QF (1cf). Fuerza de QF con instituciones 11,12, primera de 17, margen 4,17 sobre Obstetricia
  (1cd). Con fechas 2017 y 2016 y con tamaño absoluto la cadena se cumple (1cd).
- **Con programas:** en el pool QF queda 1 en los cuatro eslabones (programas +0,319, ajuste 3; siguen Terapia
  Ocupacional y Obstetricia), p de la cadena 0,059 (1ch). Programas activos de QF: 9 en 2007, 12 en 2013-2015, 13 en
  2016, 14 en 2017, 19 en 2018 y 20 en 2019 (1ch). La ley fingida y los controles negativos nunca se corrieron con
  programas.
- **Perfil previo, mirado en el chat del 2026-10-07 y no registrado:** matrícula 2007 → 2014 de Terapia Ocupacional 567 →
  2.163, Obstetricia 577 → 1.320 y QF 687 → 868; QF la más chica del pool desde 2011; pendiente de la log-matrícula
  2007-2017 de 0,161 (Terapia Ocupacional, primera), 0,122 (Obstetricia, segunda) y 0,035 (QF, novena); programas 2007 →
  2014 de 10 → 35, 9 → 17 y 9 → 12; el "plan A" de Terapia Ocupacional y Obstetricia sube unos diez puntos antes de la ley
  y el de QF queda plano. El script los recalcula; si alguno difiere, manda el del script y se anota la diferencia.

## Guardas

- La serie de programas del pool reproduce los conteos de QF de 1ch y la prueba principal de 1ch (1, 1, 1 y 1; p 0,059).
- Con instituciones, la ley fingida y los controles negativos reproducen los lugares y la fuerza de 1cf, y la fuerza de
  QF reproduce la de 1cd (11,12).
- La matrícula genérica de Bioquímica reproduce 378 en 2013 y 494 en 2018 (1u, 1cf).

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **Pasan la ley fingida y los controles negativos con programas:** la Sección VI informa la falsificación con programas,
  y la versión con instituciones va al apéndice junto con el resto de la cadena con instituciones.
- **No pasa alguna:** se informa en la Sección VI cuál falla y por qué eslabón, con la versión de instituciones al lado. No
  se agregan pruebas para recuperarla.
- La fuerza, el conteo y las sensibilidades con programas reemplazan a los de 1cd en el cuerpo, se cumplan o no.
- El perfil previo entra en la Sección V (por qué SDID) y en la VI (el resultado con control sintético con intercepto),
  con los números del script.

## Límites

- La medida de programas se eligió después de ver que la de instituciones fallaba en el universo (1ch). Esta corrida no
  cambia esa condición: repite con la misma medida las pruebas que ya se habían hecho, para que el paper informe una sola
  versión.
- Con datos hasta 2014, la ley fingida tiene tres y cuatro años previos en la demanda.
