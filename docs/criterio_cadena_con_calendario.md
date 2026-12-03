# Criterio fijado antes de correr: la cadena con calendario

**Estado:** aprobado por Diego el 2026-10-06 ("dale, sube el criterio y córrelo"), antes de correr.
**Scripts:** 109 en adelante. **Hallazgos:** desde 1cd. **Origen:** idea de Diego (2026-10-06), tras fechar la matrícula
en 2015 (1bz a 1cc).

**Decisión de Diego (2026-10-06):** el objeto causal del paper es la cadena completa, no la matrícula sola. Que entre
2015 y 2017 no haya matrícula adicional es lo que la cadena predice: en esos años se estaba armando lo que hace posible
la matrícula de 2018-2019. Cada eslabón se mide desde el momento en que el anterior lo hace posible. Diego también
decidió que el diseño puede fijarse después de ver los resultados de los eslabones, declarándolo; abajo se lista todo
lo que se sabe antes de fijarlo.

Pasa el filtro de alcance (`docs/decisiones.md` §14): enfrenta a la cadena con las rivales que siguen en pie
(movimiento del sistema, la expansión de la oferta previa a la ley, el Decreto N°17 y la publicación del ingreso a fines
de 2017, la tendencia previa extrapolada).

## La cadena, de atrás para adelante

Hay matrícula nueva si las universidades abren programas. Las universidades abren programas si ven que los estudiantes
demandan la carrera. Los estudiantes la demandan más si se vuelve más atractiva. Se vuelve más atractiva si paga mejor al
titularse. Paga mejor porque las farmacias deben contratar más químicos farmacéuticos con la misma oferta de
profesionales. Y deben contratarlos por la ley.

## Eslabones, medidas y fechas de inicio

| Eslabón | Medida (la del paper) | Empieza en | Efecto |
|---|---|---|---|
| Matrícula | Log de la matrícula de primer año | Admisión 2018 | Promedio de las brechas 2018-2019 |
| Las universidades abren programas | Log del número de instituciones con matrícula de primer año en la carrera (1bm) | Admisión 2018 | Promedio de las brechas 2018-2019 |
| Los estudiantes la demandan | "De plan B a plan A" (1bi) | Admisión 2015 | Promedio de las brechas 2015-2019 |
| Paga mejor | Log de la razón del ingreso al primer año frente a la mediana de las demás (1t) | Titulados 2014-2016 | Cambio de la edición 2015-2016 (titulados 2012-2014) al promedio de las tres ediciones posteriores (1t) |
| La ley | Publicada el 14-02-2014 | | |

Por qué cada fecha, con el calendario institucional y no con los datos:

- **Paga mejor:** desde febrero de 2014 las farmacias contratan bajo la regla nueva. Los titulados de 2014-2016 son los
  primeros que entran a ese mercado.
- **La demanda:** la primera postulación posterior a la ley es la de diciembre de 2014, admisión 2015.
- **Las aperturas y la matrícula:** un programa nuevo tiene que figurar en la oferta preliminar del DEMRE en junio del año
  anterior a su ingreso (la de la admisión 2018 se publicó el 01-06-2017; 1ae). Abrir un programa de QF exige planta,
  laboratorios y campos clínicos. Una universidad que ve la demanda de las admisiones 2015 y 2016 decide durante 2016 y
  entra en la oferta de junio de 2017, para la admisión 2018. Las decisiones documentadas calzan con eso: la Autónoma
  figura en la oferta preliminar del 01-06-2017; la Andrés Bello en Concepción y la San Sebastián en Puerto Montt, en la
  definitiva del 21-09-2017; la Católica del Maule anuncia la suya el 10-09-2018 (1ae). Abrir y matricular son el mismo
  evento, así que los dos eslabones comparten fecha. **Esta fecha coincide con el salto de matrícula ya conocido.** Por
  eso se informa también con 2017 y 2016 (sensibilidades), y por eso pesan las pruebas de falsificación.
- **2015-2017** son, para las aperturas y la matrícula, años previos: el período en que se arma lo que hace posible el
  último eslabón.

**Lo que no entra como eslabón obligatorio:**
- **La empleabilidad:** QF ya estaba en el techo antes de la ley (1s); el atractivo se movió por el ingreso.
- **El corte:** la universidad no lo fija. Es el puntaje del último seleccionado, el resultado de la competencia entre
  postulantes por cupos dados, así que mide la demanda frente a los cupos y no una decisión de la universidad. Por eso
  entra como evidencia dentro del eslabón de demanda (secundario 3) y no como un paso aparte. Se decide por la forma de la
  cadena que plantea Diego, y se declara que además es la medida que frente a otras carreras se mueve tarde (1bl, 1bn):
  como eslabón obligatorio, la cadena quedaría tan fuerte como el corte. Esa versión se informa como sensibilidad.

## Estimador

- **Matrícula, aperturas y demanda:** SDID con el pool congelado de 18, cada eslabón con su fecha de inicio y período
  previo desde 2007 hasta el año anterior. Cada carrera se trata por turno en la misma fecha, con las otras 16 como
  donantes (QF fuera), la convención del script 19.
- **Ingreso:** no tiene serie anual. Se usa el cambio de la razón de 1t, calculado igual para las 17 carreras con dato
  (falta Derecho).
- **Dirección:** la cadena predice alzas, así que en cada eslabón las carreras se ordenan por el efecto con signo, el
  mayor primero, como el test conjunto (1ay, 1bu). Empates contra QF. Se informa también el orden por tamaño absoluto.
  Se declara que se sabe que el orden con signo favorece a QF: las carreras que caen dejan de competir. En el universo
  de 81, 14 de las 22 carreras que superaban a QF por tamaño absoluto eran caídas (el fin del superciclo del cobre en
  Ingeniería en Minas, Geología y Metalurgia, el auge y caída de Prevención de Riesgos, declives largos como Publicidad),
  y con una cola QF pasaba de 23 a 9 de 81 (1bd). En el pool, Ingeniería en Construcción (−0,388) supera a QF en el bloque
  2018-2019 por tamaño absoluto (1bz). La justificación es la dirección que predice la cadena, no esa ventaja.
- **Ajuste previo:** en cada eslabón con SDID se informa el lugar de QF por RMSPE previo. Si cae en el tercio peor (13 o
  peor de 18), ese eslabón cuenta como no concluyente (regla de 1bi).

## Prueba principal: la cadena se cumple si se cumple cada eslabón

p de cada eslabón = lugar de QF / número de carreras. **p de la cadena = el mayor de los cuatro.**

Es un test de intersección-unión (Berger, 1982, *Technometrics* 24: 295-300). La hipótesis nula es que al menos un
eslabón no se mueve; se rechaza solo si se rechaza en cada uno. No requiere corrección por multiplicidad: como se exigen
los cuatro, la probabilidad de aprobar la cadena por azar no supera la de aprobar un eslabón.

**Lectura, fijada ahora:** la cadena **se cumple** si QF queda primera o segunda en cada uno de los cuatro eslabones
(p ≤ 2/18 = 0,111; 2/17 = 0,118 en el ingreso), con ajuste previo fuera del tercio peor. Si un eslabón falla, la cadena
**no se cumple** y se informa cuál es el eslabón más débil.

## Secundarios

1. **Fuerza de la cadena.** Cada efecto se divide por la desviación estándar de los efectos placebo de ese eslabón (las
   17 carreras sin QF), para que pesos, puntos y logaritmos sean comparables, y se suman los cuatro. Se ordena a las 17
   carreras con todos los datos por esa suma; se informan el lugar de QF, la segunda y el margen. Es la suma de los SDID
   que propuso Diego.
2. **La predicción de Diego, contada:** en cuántos de los cuatro eslabones QF queda primera o segunda, y cuántas carreras
   llegan a ese número.
3. **El corte como evidencia de la demanda:** SDID desde la admisión 2015, con su lugar y su ajuste. Sensibilidad: la
   prueba principal con el corte como quinto eslabón obligatorio.
4. **Universo de 50 carreras** (las de 1bo, con al menos tres universidades en el DEMRE los 13 años), con demanda,
   aperturas y matrícula (el ingreso no existe para el universo). Donantes: las otras carreras del universo, sin QF en
   los placebos. **Lectura:** la cadena se cumple en el universo si QF queda entre las cinco primeras de 50 (p ≤ 0,10)
   en los tres eslabones. Es la prueba contra el movimiento del sistema, donde la matrícula de 2014-2019 quedaba 23 de 81.
5. **Sensibilidades,** cada una con el p de la cadena y el eslabón más débil:
   - fecha de aperturas y matrícula en 2017 y en 2016;
   - orden por tamaño absoluto (dos lados);
   - **carreras con tendencia previa:** sin los placebos cuyo error previo cuadrático supera cinco veces el de QF (la
     exclusión de Abadie, Diamond y Hainmueller, 2010); y con el cociente de RMSPE posterior sobre previo como estadístico,
     que divide el efecto de cada carrera por su propio error previo;
   - el control sintético común de 1cc, con pesos ajustados en 2007-2014 y el efecto de cada eslabón medido desde su
     fecha.

## Falsificación

1. **La ley fingida (placebo de tratamiento).** Todo el calendario se corre hacia atrás, con datos hasta 2014 y sin
   ingreso: ley fingida en 2009 (demanda desde 2010, aperturas y matrícula desde 2013) y en 2010 (demanda desde 2011,
   aperturas y matrícula en 2014). Pasa si la cadena fingida no se cumple por la regla principal. Es la prueba contra la
   expansión previa a la ley: el alza de 2013-2014 fue de oferta (la apertura de la Universidad de Santiago y la expansión
   de la Andrés Bello y la San Sebastián, 1bz), y si no la precedió la demanda, la cadena fingida debe fallar en la
   demanda.
2. **Carreras de control negativo (placebo de población).** Bioquímica y Química, que comparten postulantes con QF y no
   tienen mandato, con las mismas fechas y el mismo procedimiento frente a las 17 del pool. Pasa si en ninguna de las dos
   se cumple la cadena y las dos quedan bajo QF en la fuerza. Bioquímica también recibió el Decreto N°17 en 2017: si salta
   en aperturas o matrícula en 2018 sin el eslabón de demanda desde 2015, el calendario separa a la ley del decreto.
3. **HonestDiD de la matrícula con su fecha.** Event-study con base 2017 (previos 2007-2016) y HonestDiD sobre el promedio
   de 2018-2019, con magnitudes relativas y con suavidad. **Lectura:** resiste si el intervalo excluye el cero con
   magnitudes relativas hasta 1 y con suavidad hasta la mayor segunda diferencia de los coeficientes previos. Se grafica
   la extrapolación lineal de 2012-2014 sobre el event-study (Freyaldenhoven, Hansen, Pérez Pérez y Shapiro, 2021, NBER WP
   29170). Responde la pregunta abierta de 1cb.
4. **Cuadro de rivales (descriptivo).** Para cada rival, qué eslabón o qué fecha predice distinto y qué muestran los
   datos:

   | Rival | Predicción distinta |
   |---|---|
   | Expansión de la oferta previa a la ley | Aperturas y matrícula suben sin demanda antes |
   | Movimiento del sistema | Nada propio de QF; en el universo, otras carreras con la misma cadena |
   | Auge de la salud o las ciencias | Bioquímica, Química y las carreras de salud del pool con la misma cadena |
   | Decreto N°17 y publicación del ingreso (fines de 2017) | Demanda solo desde 2018; Bioquímica igual que QF; aperturas decididas después de agosto de 2017. Los programas de la Autónoma ya figuraban en la oferta preliminar del 01-06-2017 (1ae) |
   | Tendencia previa extrapolada | Matrícula subiendo también en 2015-2017 |

5. **Los dos episodios de expansión de QF (descriptivo).** 2012-2014 frente a 2016-2019: qué hicieron la demanda, el
   corte y la razón de primeras preferencias por cupo antes de cada uno, y cuándo se decidieron las aperturas. Con las
   series ya construidas.

## Figura

**El calendario de la cadena,** de atrás para adelante o en el orden de la ley: una fila por eslabón con la brecha de QF
año a año y su lugar entre las 18 (el ingreso como barras por ventana de titulados), la fecha de inicio de cada eslabón
marcada y los hitos: ley (14-02-2014), primera admisión posterior (2015), apertura de La Frontera (2016), oferta
preliminar con la Autónoma (01-06-2017), Decreto N°17 dictado (28-08-2017) y publicado (29-12-2017), publicación del
ingreso (22-11-2017), entrada de los programas nuevos (2018) y de la Católica del Maule (2019). Al lado, la misma figura
para Bioquímica.

## Lo que se sabe antes de fijar esto

- **Ingreso:** cambio +0,174 en log, QF 1 de 17 (1t). Ya conocido.
- **Demanda:** SDID desde 2015, +5,7 pp, QF 1 de 18 por tamaño absoluto y también con signo (segunda Enfermería, −4,8;
  tercera Obstetricia, +3,4), ajuste 8 de 18 (1bi). Ya conocido.
- **Aperturas desde 2018:** nunca estimado. Se sabe que el número de instituciones de QF quiebra en 2017 frente a las
  demás (1bm) y que La Frontera y la Bernardo O'Higgins abrieron en 2016 y 2017 (1ae), que con la fecha 2018 quedan en el
  período previo.
- **Matrícula desde 2018:** nunca estimado con esa fecha. Con la fecha 2015, las brechas de 2015-2017 son casi cero y el
  bloque 2018-2019 es +0,350, segundo de 18 por tamaño absoluto detrás de Ingeniería en Construcción (−0,388), y primero
  con signo (1bz).
- **Corte:** frente al promedio del pool quiebra en 2018 (1bl); frente al control sintético común queda bajo su sintético
  en 2015-2017 (1bn).
- **Universo:** QF es la única de 50 con demanda, aperturas y matrícula al alza y quebrando desde 2015 (1bo).
- **Bioquímica:** su matrícula salta en 2018 (+0,147, 1u); su "plan A" no se mueve en 2015 (1bj).
- **Carreras con tendencia previa:** Obstetricia y Terapia Ocupacional superan a QF en matrícula con DiD y control
  sintético con intercepto, siempre con ajustes previos en el tercio peor (1bv), y Obstetricia quiebra antes de la ley en
  demanda y matrícula (1bm).

La prueba principal se decide en las aperturas y la matrícula con fecha 2018, que nadie ha visto. Tampoco se han visto
el universo con estas fechas, la ley fingida de la cadena completa, Bioquímica y Química con la cadena completa ni
HonestDiD con base 2017.

## Guardas

- Matrícula: con fecha 2015, el script reproduce las brechas de 1bz (+0,006, +0,018, +0,001, +0,288 y +0,411).
- Demanda: reproduce el ATT de 1bi (+5,7 pp) y su lugar 1 de 18.
- Ingreso: reproduce el cambio de 1t (+0,174) y el lugar 1 de 17.
- Aperturas: la serie de QF es idéntica a la del script 89.
- Universo: las 50 carreras y las series de QF de 1bo.
- Bioquímica: su matrícula reproduce la de 1u (378 en 2013 y 494 en 2018).

## Límites

- **Se diseñó después de ver.** La fecha 2018 de aperturas y matrícula coincide con el salto conocido. La justifica el
  calendario de creación de programas, pero un lector debería pesar sobre todo las pruebas que nadie ha visto.
- **Poca potencia por construcción.** Con 18 carreras, cada eslabón exige que QF quede primera o segunda; si uno falla, la
  cadena no se cumple aunque los otros sean claros. Por eso se informan también la fuerza y el eslabón más débil.
- **Piso del p:** 1/18 por eslabón en el pool y 1/50 en el universo.
- **No identifica cada flecha.** Muestra que cada eslabón se mueve, en su momento, más que en las demás carreras, y que
  las rivales listadas no reproducen ese calendario.
- **La ley fingida tiene pocos años previos** en la demanda (tres y cuatro).

## Precisiones de implementación, declaradas antes de correr (2026-10-06)

Escritas al revisar los insumos, sin haber estimado nada:

- **Controles negativos sin ingreso.** El cambio del ingreso de 1t usa un punto previo (edición 2015-2016) armado con
  informes del SIES y fichas solo para las 17 carreras del pool; Bioquímica y Química no lo tienen con ese procedimiento.
  Se evalúan con tres eslabones (demanda, aperturas y matrícula), y su fuerza se compara con la de QF en esos mismos
  tres. Su aperturas y matrícula salen de la clasificación genérica del MINEDUC ("Bioquímica"; "Química, Licenciado en
  Química"), que para Bioquímica reproduce la matrícula de 1u (378 en 2013 y 494 en 2018); su "plan A", de 1bj (script 86).
  Su lugar se mide entre ellas y los 17 placebos del pool.
- **Ajuste en el universo:** el tercio peor se extiende a 50 (lugar 34 o peor por RMSPE previo = no concluyente).
- **Fuerza:** la desviación estándar de cada eslabón se calcula con los efectos placebo de las carreras distintas de QF
  que tienen dato (16 en el ingreso).
- **La ley fingida** aplica también la regla de ajuste.

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **Se cumple en el pool y en el universo:** la cadena con calendario pasa a ser el resultado central. La Sección V
  describe el diseño con las fechas de cada eslabón, la Sección VI informa la cadena, la matrícula desde 2018 y la figura
  del calendario, y VII.G se reescribe a partir de ella.
- **Se cumple en el pool y no en el universo:** se informa así; el paper dice que frente al sistema completo la cadena de
  QF no es única.
- **No se cumple en el pool:** se informa cuál eslabón falla. No se agregan pruebas para recuperarla.
- En cualquier caso, la versión con la matrícula desde 2015 y los años de quiebre de 1bl, 1bm y 1bo quedan en el
  apéndice como versiones anteriores.
