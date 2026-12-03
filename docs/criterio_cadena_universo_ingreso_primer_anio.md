# Criterio: el ingreso al primer año en el universo y la cadena del universo con cuatro eslabones

**Estado:** aprobado por Diego el 2026-10-07 ("apruebo el criterio y córrelo"), sin cambios, antes de correr. **Script:** 124. **Hallazgo:** 1cs. Reemplaza al criterio no
adoptado `docs/criterio_cadena_ingreso_cuarto_anio.md`.

**Decisión de Diego (2026-10-07):** el ingreso tiene que entrar a la cadena del universo, y entra con la misma medida que en el
pool: el cambio del ingreso al primer año de titulación (la medida de 1t). El ingreso al cuarto año (1cr) queda como versión
adicional del universo, ya corrida (QF 2 de 45; cadena de cuatro eslabones con p afinado 1/45).

**Lo que se miró antes de fijar esto:** solo qué carreras del universo tienen el punto previo (conteo, sin valores). De las 50,
34 lo tienen: 23 por las fichas del sitio antiguo guardadas en el Internet Archive (edición 2015-2016, identificadas con el
método del script 48) y 12 por los informes del SIES N°5 y N°7, con una en ambas. El lote de informes del SIES de 2016 no
tiene más fuentes: el N°6 (Educación, descargado el 2026-10-07 en `data/raw/sies_reportes/descarga_n6/`) trae solo
pedagogías, que no están en el universo, y los N°1 a N°4 son de otros temas.

Las 16 sin punto previo: Biología, Ciencias Políticas, Derecho, Traducción e Interpretación, e Ingeniería Civil Ambiental,
Civil Mecánica, Civil Metalúrgica, en Alimentos, en Biotecnología y Bioingeniería, en Computación e Informática, en Control de
Gestión, en Electricidad, en Geomensura y Cartografía, en Matemática y Estadística, en Medio Ambiente y Mecánica.

## La medida (la de 1t, sin cambios)

- **Ingreso al primer año de titulación** de cada carrera genérica en universidades.
- **Antes:** la edición 2015-2016 de "Estadísticas por Carrera" (ingresos de 2012 a 2014), reconstruida con las fichas del
  sitio antiguo y los informes N°5 y N°7, como en el script 48. Donde una carrera está en las dos fuentes, los valores deben
  coincidir.
- **Después:** las ediciones oficiales 2017-2018, 2019-2020 y 2020-2021 (ingresos de 2014-2016 a 2017-2019), sin pandemia.
- **Razón:** el ingreso de la carrera dividido por la mediana de las demás carreras de la comparación en la misma edición (las
  otras 33 del universo con dato).
- **Cambio:** log del promedio de las tres razones posteriores sobre la razón previa.

## Parte A. El eslabón del ingreso en el universo

QF y las 33 carreras con dato, ordenadas por el cambio, con los empates en contra de QF. No hay ajuste previo (un solo punto
antes), igual que en el pool. **Regla:** el eslabón se cumple si QF queda entre las tres primeras de 34 (10% de n, la regla del
universo).

## Parte B. La cadena del universo con cuatro eslabones

Ingreso (entre las 34), "plan A", programas y matrícula (entre las 50, como están: QF 2 de 50 en cada uno, ajustes 27, 23 y 2).
Solo las 34 con ingreso pueden completar la cadena; las otras 16 siguen como donantes y placebos en los otros tres eslabones.
La cadena se cumple si se cumplen los cuatro; su p es el mayor de los lugares divididos por su n. Se informa la fuerza (suma de
los efectos estandarizados) sobre las 34 y el lugar de QF.

## Parte C. La inferencia afinada en el universo con el ingreso

El menú de 1cp (315 especificaciones) por dos medidas del ingreso, las dos que se probaron en el universo: esta y el cuarto año
de 1cr (630 especificaciones). Compiten las carreras con al menos una de las dos (las que tienen solo una compiten solo con
ella). Regla de 1cn: resiste si a lo sumo el 10% de esas carreras tiene una mejor cadena igual o mejor que la de QF.

## Sensibilidades, sin lectura

- El promedio de las demás en lugar de la mediana (chequeo (i) de 1t).
- El después con las ediciones de pandemia, hasta la 2025-2026 (chequeo (iv) de 1t).

## Lo que se sabe antes de fijar esto

- En el pool, QF es primera de 17 con este cambio (+0,174; 1t). En las ediciones posteriores, su razón contra la mediana de las
  demás del pool es 1,41 a 1,59. Frente a las 33 del universo no se ha calculado.
- Dos de las carreras que le ganan a QF en un eslabón del universo de 50 no tienen punto previo: Biología (primera en programas)
  e Ingeniería en Control de Gestión (primera en "plan A"). Como no pueden completar la cadena, su salida favorece a QF en la
  cadena, la fuerza y la búsqueda afinada; se informa.
- Las 16 sin dato son sobre todo ingenierías: el universo con ingreso al primer año tiene menos carreras técnicas que el de 50.
- La versión con el cuarto año: QF 2 de 45 (ajuste 2), p afinado 1/45 (1cr).

## Guardas

- Con las 17 del pool como comparación, el script reproduce 1t: QF +0,174, primera de 17.
- La identificación de las fichas reproduce la del script 48 (umbrales de coincidencia de trayectoria) y cada carrera tiene un
  solo valor por edición; donde hay ficha e informe, coinciden.
- Las carreras del universo con punto previo son 34; si el script encuentra otra cifra, se detiene y se informa.
- La búsqueda afinada del universo sin ingreso reproduce 1cp (1/50) y con el cuarto año, 1cr (1/45).
- Si alguna guarda no se cumple, el script se detiene y se informa antes de seguir.

## Lectura, fijada ahora

- **El eslabón se cumple (QF entre las tres primeras de 34):** la cadena del universo pasa a tener cuatro eslabones, con el
  ingreso al primer año, igual que el pool.
- **No se cumple:** frente al universo, la cadena se cumple en demanda, programas y matrícula y no en el ingreso; se informa el
  lugar de QF. Diego decide cómo se presenta.
- La versión con el cuarto año (45 carreras) se informa en los dos casos, como adicional.

## Qué cambia en el manuscrito (fijado ahora)

- **Cuadro 1:** la fila del ingreso suma la columna del universo (efecto y lugar entre 34); p de la cadena y p afinado del
  universo con el ingreso; la nota deja de decir que el universo no tiene ingreso y dice cuántas carreras lo tienen.
- **Resumen, I, V, VI y VIII:** donde se describe el universo (hoy "la única de las cincuenta con los tres"), con el ingreso y el
  resultado que salga; V dice de dónde sale el punto previo para las 34 y que las 16 sin dato no completan la cadena.
- **VI o el apéndice:** la versión con el cuarto año (45 carreras) como adicional, con sus matices una vez.
- **Cuadro A2:** filas nuevas.

## Límites

- Un solo punto previo, sin ajuste: el cambio no descuenta tendencias previas de cada carrera.
- El punto previo se reconstruyó de dos fuentes que coinciden con la base oficial, pero no es la planilla oficial.
- 16 carreras sin dato, entre ellas dos que superan a QF en un eslabón del universo de 50.
