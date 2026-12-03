# Criterio fijado antes de correr: la cadena con una sola fecha

**Estado:** aprobado por Diego el 2026-10-18 ("dale"), antes de correr. Al aprobarlo no se había corrido nada con este
diseño. **Scripts:** desde el 134. **Hallazgos:** desde 1cz. **Origen:** decisión A1 del plan de mejora
(`docs/plan_mejora_manuscrito.md`; `docs/decisiones.md` §18, 2026-10-18), que responde la objeción de Paola a los
períodos previos distintos por eslabón.

Pasa el filtro de alcance (`docs/decisiones.md` §14): enfrenta a la cadena con la rival que sigue en pie contra su
calendario, que el contrafactual de programas y matrícula absorba las aperturas de 2016 y 2017 al ajustarse con años
posteriores a la ley.

## Decisiones tomadas al aprobarlo (Diego, 2026-10-18)

1. **A3: Obstetricia queda en el grupo principal (opción A).** La versión sin ella se informa siempre como robustez.
2. **El corte es evidencia del eslabón de demanda, fuera de la regla.** Argumento de Diego: el puntaje de corte mide que
   la carrera se volvió más competitiva porque mucha gente la demandaba. Los datos lo respaldan: con los cupos fijos, de
   los 47,2 puntos que sube el corte en los programas del sistema en 2013, 43,5 vienen de la fila de postulantes (1bp).
   No entra como condición de la regla porque frente a las demás carreras el de QF se separa recién desde la admisión 2017
   (exigido desde 2015 queda quinto de 18, +13,0 puntos), y el corte de cada carrera también se mueve con sus propios
   cupos. Corrige §18 y `CLAUDE.md`, que lo habían puesto como un margen con ventana propia.
3. **Las vacantes salen del SIES** (2010-2025, ya en el repo), con su período previo más corto y su falla de reporte
   declarada. La base INDICES del CNED no está en el disco, y bajarla queda para cuando Diego lo decida.

## Qué se sabe antes de fijar esto

Se declara todo lo que ya se conoce con este diseño o con uno muy parecido:

| Margen | Lo que ya se sabe | Fuente |
|---|---|---|
| Ingreso al primer año relativo | Cambio de +0,174 en logaritmo, 1 de 17; 3 de 34 en el universo. No cambia con este diseño | Cuadro 2; 1t y 1cs |
| Fracción en primera preferencia | Ya se mide desde la admisión 2015 con 2007-2014 como período previo: +5,75 puntos, 1 de 18 (ajuste 8); en el universo +5,52, 2 de 50 (ajuste 27) | Cuadro 2 |
| Matrícula de primer año (pool) | Desde 2015 con 2007-2014: 2015 +0,006 (17), 2016 +0,018 (16), 2017 +0,001 (18), 2018 +0,288 (2), 2019 +0,411 (1); 2015-2017 +0,009 (16); 2018-2019 +0,350 (2 por tamaño absoluto, detrás de Ingeniería en Construcción −0,388; primera con signo); 2015-2019 +0,145 (5) | 1bz (criterio aaa3c84) |
| Matrícula, otros pools | Salud: 2015-2019 1 de 10 (ajuste en el tercio peor), 2018-2019 +0,406 (1). Universo de 81 carreras genéricas: 2018-2019 +0,350, 23 de 81 | 1ca |
| Matrícula de los programas preexistentes | 2015-2019 +0,038 (14 de 18); 2018-2019 +0,132 (9 de 18). No se separa, como predice el cupo lleno | 1ca |
| Ley fingida, matrícula | Con datos 2007-2014, la ley fingida en 2013 da +0,161, más que el promedio de 2015-2019: la expansión de 2013-2014, anterior a la ley | 1bz |
| Vacantes del SIES, sin normalizar | Desde 2015 con 2010-2014: +0,210, 3 de 18 | 1bx, S1 |
| Corte | En los diez programas del sistema en 2013 sube 46 puntos en la mediana; 43,5 de los 47,2 del promedio son demanda. Frente a las demás carreras se separa desde 2017 | 1bp; V |
| Programas | Número de programas de QF: 12 en 2013-2015, 13 en 2016, 14 en 2017, 19 en 2018 y 20 en 2019. Con la fecha en 2018 (período previo 2007-2017): +0,319, 1 de 18 | 1ch; Cuadro 2 |

**No se sabe:**
- los programas con 2007-2014 como período previo, en el pool y en el universo;
- las vacantes por bloques;
- la matrícula en el universo de 50 con este período previo;
- cada prueba de robustez con este diseño.

## El diseño

**Fecha y períodos.**
- **La fecha:** la ley se publicó el 14 de febrero de 2014.
- **La primera cohorte expuesta:** la admisión 2015, porque la de 2014 eligió antes de la ley.
- **El período previo, común a todas las series anuales:** 2007-2014. La excepción son las vacantes, cuya serie del SIES
  empieza en 2010, y que usan 2010-2014.
- **El período posterior de la inferencia:** 2015-2019. Termina en 2019, como lo fijó el preregistro, antes de la pandemia
  y de la segunda ola de aperturas. Lo posterior entra como descriptivo en D2.

**Grupo de comparación (A3, decidida: opción A).** El pool de 17 fijado antes de estimar (commit baaf3df), con
Obstetricia. La versión sin Obstetricia, que pidió Paola por la Ley 20.533 de 2011 (las matronas pueden recetar
anticonceptivos), se informa siempre como robustez, con su piso de 1/17. La razón: el pool se fijó antes de estimar, y
sacar después a la carrera que más compite con QF se leería como una elección mirando el resultado. La Ley 20.533 cae en
el período previo, cuya trayectoria el SDID pondera para cada donante.

**Márgenes.** Los cuatro primeros forman la cadena. Los demás no entran a la regla: muestran que el cupo está lleno, o
respaldan la demanda en el caso del corte.

| Margen | Medida | Ventana que predice el modelo | ¿Entra a la regla de la cadena? |
|---|---|---|---|
| Ingreso | Cambio del logaritmo del ingreso al primer año relativo a la mediana de las demás, de la edición de 2012-2014 a las tres posteriores (1t) | Ingresos de 2014 en adelante | Sí |
| Demanda | Fracción en primera preferencia (las ocho primeras opciones de la lista) | 2015-2019 | Sí |
| Programas | Log del número de programas: carrera × institución × región de la sede, con al menos cinco estudiantes de primer año (1ch) | 2018-2019 | Sí |
| Matrícula | Log de la matrícula de primer año, regla de glosas del pool | 2018-2019 | Sí |
| Vacantes | Log de las vacantes del SIES de la carrera, sin normalizar (1bx, S1) | 2018-2019 | No: capacidad, secundario |
| Matrícula de los programas preexistentes | Log de la matrícula de primer año en los programas que ya existían antes de la ley, con la definición de 1ca | Predicción: no se separa | No: prueba del cupo lleno |
| Corte | Corte de los programas que estaban en el sistema en 2013, y su descomposición entre fila de postulantes y cupos (1bp) | Desde 2015, dentro de QF | No: evidencia del eslabón de demanda (decisión 2) |

Las ventanas de programas y matrícula salen del calendario de oferta del DEMRE: un programa tiene que estar en la oferta
preliminar de junio del año anterior, y las aperturas de 2018 constan ahí el 1 de junio de 2017. Los años 2015-2017 son
años posteriores a la ley, y en ellos la matrícula ya puede moverse. La Frontera (2016) y la Bernardo O'Higgins (2017)
quedan en el período posterior.

**Estimador.** El SDID de `synthdid::synthdid_estimate`, sin covariables, como en los scripts 113 y 118. StatsPAI lo
reproduce al decimal (`replicacion_statspai/`). Cada carrera de control se trata por turno con la misma fecha, con las
otras 16 como donantes y QF fuera.

**Qué se calcula.** Para cada margen y cada carrera:
- la brecha de cada año 2007-2019, con los años previos a la vista;
- los promedios de 2015-2017, de 2018-2019 y de 2015-2019;
- el error de ajuste previo (RMSPE de 2007-2014);
- los pesos de unidad y de tiempo (D1).

## Lectura, fijada ahora

- **Un eslabón se cumple** si QF queda primera o segunda en la ventana de su margen, con orden con signo y empates en
  contra, y con su error de ajuste previo fuera del tercio peor (13 o peor de 18). Es la regla del Cuadro 1. El p del
  eslabón es el lugar sobre 18; en el ingreso, sobre 17.
- **La cadena se cumple** si se cumplen los cuatro eslabones. El p de la cadena es el mayor de los cuatro
  (intersección-unión). El piso de 1/18 se dice en el texto.
- **Se informan siempre, sin entrar a la regla:** el promedio de 2015-2019 de cada margen y el orden por tamaño absoluto.
  Si alguna conclusión cambia con ellos, se dice.
- **La predicción del rezago se informa.** En la matrícula de 2015-2017 QF no debería separarse; ya se sabe que queda 16
  de 18. En los programas de 2015-2017 se informa el lugar sin predicción de cero, porque las dos aperturas tempranas
  caen ahí.
- **La prueba del cupo lleno se informa:** la matrícula de los programas preexistentes no debería separarse (ya se sabe:
  14 de 18 en 2015-2019).

## Secundarios y robustez, cada uno con la misma regla

1. **El universo de 50** (demanda, programas y matrícula; el ingreso en 34). El eslabón se cumple con QF entre las cinco
   primeras.
2. **La ley fingida.** Con datos hasta 2014 y el mismo diseño corrido hacia atrás:
   - 2009: período previo 2007-2009, demanda desde 2010, programas y matrícula en 2013-2014;
   - 2010: período previo 2007-2010, demanda desde 2011, programas y matrícula en 2014.
   
   La cadena no debería cumplirse. Ya se sabe que en la matrícula la ley fingida en 2013 da +0,161 por la expansión de
   2013-2014.
3. **Controles negativos:** Bioquímica y Química, cada una frente a los 17 placebos, con el mismo diseño.
4. **Sacar cada carrera de comparación:** 17 versiones.
5. **Obstetricia:** la versión sin ella (A3).
6. **Control sintético con intercepto,** con la solución que decida A4. Si A4 sigue abierta, se informan la de `synthdid`
   y la convergida.
7. **El pool de salud** (QF y las otras nueve de salud del pool), con su piso de 1/10 dicho.

## Guardas (antes de cualquier número nuevo)

- **Demanda:** el script reproduce +5,75 puntos, 1 de 18 y ajuste 8.
- **Matrícula:** reproduce 1bz, con un ATT de 2015-2019 de 0,145, las cinco brechas de arriba y el bloque 2018-2019 de
  0,350.
- **Vacantes:** reproducen el +0,210 (3 de 18) de 1bx.
- **Programas de QF:** 12 en 2013, 2014 y 2015, 13 en 2016, 14 en 2017, 19 en 2018 y 20 en 2019.

## Qué se informa y dónde (tareas E1 y E7 del plan)

- **Una figura por margen:** la brecha de QF año a año sobre la banda de las 17 carreras placebo, con la fecha de la ley y
  la ventana del margen marcadas. Reemplaza a la Figura 2 si Diego lo aprueba al integrar.
- **Un cuadro de la cadena con una sola fecha:** el efecto en la ventana, el lugar y el ajuste de cada eslabón, y el p
  de la cadena.
- **El cuadro de todas las versiones (E7):** la preregistrada con 2014, la de 2015, la cadena con períodos previos por
  eslabón (2018, 2017 y 2016) y esta.
- **La búsqueda entre 10.584 especificaciones y el p afinado,** en el apéndice (A2).
- **En V, una vez:** el diseño se fijó conociendo los resultados de la tabla de arriba.

## Lo que no cambia

El pool, la regla de glosas, las medidas de cada margen, el estimador, la convención de los placebos y el fin de la
ventana en 2019. El ingreso se mide igual que hoy.
