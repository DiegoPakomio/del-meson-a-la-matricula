# Criterio: el ingreso al cuarto año con las ediciones del buscador anteriores a la ley

**Estado:** aprobado por Diego el 2026-10-07 ("apruebo el criterio y córrelo"), sin cambios, antes de correr. **Script:** 123. **Hallazgo:** 1cr. **Origen:** Paola Bordón
envió el 2026-10-07 las bases del Buscador de Empleabilidad e Ingresos de mifuturo de las ediciones 2012-2013 a 2016-2017,
que el ministerio retiró de la web y que pide el amparo C13336-26 (`docs/solicitud_transparencia_sies.md`). Están en
`data/raw/mifuturo_buscador_2013_2017/`, con sus huellas SHA-256 en `sha256.txt`. Los otros siete archivos que mandó son
idénticos, byte a byte, a ediciones que ya estaban en `data/raw/mifuturo/`.

**Lo que se miró antes de fijar esto:** solo la estructura de los cinco archivos (hojas, nombres de columna, número de filas
y cuántas filas tienen "farmacia" en el nombre de la carrera), y la nota metodológica de la edición 2015-2016. Ningún valor
de ingreso ni de empleabilidad de las ediciones nuevas. Para la medida se miraron además los encabezados de "Estadísticas
por Carrera" de 2017-2018 y 2020-2021, una base que ya se usa en 1t y 1r.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). El hallazgo 1o dejó abierta una rival para el ingreso
medido en el buscador: "que QF ya viniera subiendo antes de 2014. No hay ventana previa". Las ediciones nuevas traen tres
ventanas previas a la ley para todas las carreras, así que permiten medir el ingreso al cuarto año con SDID frente al pool y,
por primera vez, frente al universo de 50, que hoy no tiene ingreso.

## Qué contienen las ediciones nuevas

Una fila por programa (carrera × institución), de todo tipo de institución: 1.409 programas en la edición 2012-2013, 1.637
en la 2013-2014, 1.651 en la 2014-2015, 1.589 en la 2015-2016 y 1.641 en la 2016-2017. Columnas: institución, área,
acreditación, nombre de la carrera, porcentaje de alumnos de establecimientos subvencionados, deserción (o retención) de
primer año, duración real, empleabilidad al primer año, ingreso promedio al cuarto año de titulación (en tramos) y arancel.
Las ediciones 2015-2016 y 2016-2017 traen además la carrera genérica; la 2012-2013 no trae el tipo de institución.

No traen el ingreso al primer año. Ese dato está en la otra base del mismo sitio, "Estadísticas por Carrera", que no llegó.
Por eso esta prueba no cambia el eslabón de la cadena, que mide el salario de contratación con el ingreso al primer año
(1t), y mide otro objeto: lo que paga la profesión a mitad de carrera.

## Precisiones de implementación, aprobadas por Diego antes de correr (2026-10-07)

Al implementar, antes de calcular ningún resultado, la guarda de cobertura no se cumplía con la regla de asignación de la
carrera: con coincidencia exacta de institución y nombre, Contador Auditor quedaba con 16 de 19 programas en 2012-2013 (84%)
y 20 de 24 en 2013-2014 (83%). Diego aprobó ("apruébalo y córrelo") dos cambios, más tres precisiones que no cambian la regla:

- **Nombres de institución que cambiaron:** "Universidad Nacional Andrés Bello" = "Universidad Andrés Bello"; "Universidad
  Católica Silva Henríquez" y "Universidad Católica Cardenal Silva Henríquez" = "Universidad Católica Cardenal Raúl Silva
  Henríquez"; "Universidad Internacional SEK" = "Universidad SEK". Se igualan antes de cualquier cruce, también con la base
  de titulados, con una tabla explícita en el script.
- **Asignación por nombre cuando no hay par exacto:** un programa sin par exacto de institución y nombre en 2015-2016 o
  2016-2017 se asigna por su nombre, si ese nombre pertenece a una sola carrera genérica entre los programas universitarios
  de esas dos ediciones. Se informa cuántos programas entran por cada vía. La guarda de cobertura se mide sobre los programas
  universitarios con dato cuyo nombre identifica una carrera del pool.
- **Ventanas:** las metodologías de 2012-2013 a 2014-2015 y de 2016-2017 no están en el Internet Archive (solo la de
  2015-2016). Las ventanas quedan confirmadas de forma indirecta por las fichas de esas mismas ediciones rescatadas en el
  noveno barrido (`archivo/docs/busqueda_datos_empleabilidad_publicos.md`): la de julio de 2013 da el cuarto año de las
  cohortes 2005-2007 (ingresos de 2009 a 2011) y la de 2016-2017, el corrimiento de un año. Se declara así.
- **Tramos abiertos de abajo** ("Menos de $X", "Menor a $X"): se fijan en X, igual que los de arriba se fijan en su piso.
  En 2012-2013 los tramos miden 200 mil pesos (100 mil después) y en 2012-2013 y 2013-2014 el último es "Sobre $2
  millones": el ingreso previo de las carreras más altas queda subestimado y su alza, inflada. Se informa qué carreras tienen
  programas en ese tramo.
- **Sensibilidad con la pandemia:** llega hasta la ventana 2021-2023 (edición 2024-2025), porque la edición 2025-2026
  (ventana 2022-2024) informa como cuarto año el dato del quinto (1o).

## Ventanas de ingreso

La nota metodológica de la edición 2015-2016 dice que el ingreso al cuarto año corresponde a los titulados de 2008, 2009 y
2010, con sus ingresos de 2012, 2013 y 2014. Las ediciones de 2017-2018 en adelante tienen sus ventanas leídas de sus
metodologías (1o): de 2014-2016 a 2022-2024. Los cinco archivos nuevos son ediciones anuales consecutivas (el arancel que
informan es de 2012, 2013, 2014, 2015 y 2016). Con el corrimiento de un año por edición:

| Edición | Ventana de ingresos | Uso |
|---|---|---|
| 2012-2013 | 2009-2011 | Previa |
| 2013-2014 | 2010-2012 | Previa |
| 2014-2015 | 2011-2013 | Previa |
| 2015-2016 | 2012-2014 (verificada) | Mixta, fuera |
| 2016-2017 | 2013-2015 | Mixta, fuera |
| 2017-2018 a 2020-2021 | 2014-2016 a 2017-2019 (verificadas, 1o) | Posteriores |
| 2021-2022 en adelante | desde 2018-2020 | Pandemia, fuera |

2014 cuenta como año posterior, igual que en el eslabón del ingreso de la cadena (desde los titulados de 2014). Las ventanas
que mezclan años previos y posteriores quedan fuera, y también las que incluyen 2020, por la pandemia (1o).

## Medida

- **Programas:** solo universidades, como el universo de la cadena. El tipo de institución sale de la columna del archivo;
  en la edición 2012-2013, que no la trae, del tipo que la misma institución tiene en la 2013-2014.
- **Carrera:** la carrera genérica. En las ediciones 2015-2016 en adelante viene en el archivo. En las tres anteriores se
  asigna por coincidencia exacta de institución y nombre normalizado del programa con las ediciones 2015-2016 y 2016-2017;
  lo que no coincide queda fuera y se informa la fracción asignada por carrera. Química y Farmacia se asigna por nombre en
  todas las ediciones (contiene "Química" y "Farmacia", sin "Técnico").
- **Ingreso del programa:** la columna "Ingreso promedio al 4° año de titulación" del buscador (en la edición 2012-2013,
  "Ingreso promedio al 4° año"), que es el promedio del ingreso bruto mensual de los titulados del programa en su cuarto
  año, publicado en tramos. Es la única columna de ingreso de estos archivos y no está en el paper: el cuarto año de 1r
  viene de otra base ("Estadísticas por Carrera", por carrera genérica y cohorte). Se usa el punto medio del tramo; los
  tramos abiertos ("Sobre $X") se fijan en su piso, como en 1o.
- **Ingreso de la carrera: el promedio que el sitio muestra para la carrera** (decisión de Diego, 2026-10-07). Quien busca una
  carrera en mifuturo ve su ingreso promedio al cuarto año de titulación, que el sitio publica en "Estadísticas por
  Carrera" (por carrera genérica y tipo de institución, en pesos, como promedio de sus titulados con ingreso informado). Esa base no llegó
  para las ediciones anteriores a 2017-2018, y el buscador por programa no trae la cifra de la carrera, así que se
  reconstruye en dos pasos: el ingreso de cada institución en la carrera es el promedio de sus programas, y el de la carrera
  es el promedio entre instituciones ponderado por sus titulados de la carrera en las tres cohortes de la ventana (base de
  titulados del MINEDUC, por institución y carrera genérica; solo conteos). Las cohortes de una ventana son las tituladas
  cuatro años antes (la ventana 2009-2011 corresponde a los titulados de 2005 a 2007). La base de titulados empieza en 2007:
  la ventana 2009-2011 pondera con los titulados de 2007 y la 2010-2012 con los de 2007 y 2008.
- **Si llega "Estadísticas por Carrera" de 2012-2013 a 2016-2017 antes de correr**, su ingreso promedio al cuarto año de
  universidades reemplaza a la reconstrucción como medida principal, y la reconstrucción pasa a sensibilidad.
- **Variable:** el logaritmo de la razón entre el ingreso de la carrera y la mediana de las demás carreras de la misma
  comparación en la misma edición (las otras 17 en el pool, las otras 49 en el universo). Como en 1o y 1r, la razón no
  depende del deflactor de cada edición.
- **Panel:** siete ediciones (tres previas, cuatro posteriores). Una carrera entra si tiene dato en las siete; las que
  faltan se listan.

## Parte A. El SDID del ingreso al cuarto año

**Estimador.** El SDID de la cadena, con la ley en la ventana 2014-2016 y las tres ventanas previas como período de ajuste;
el orden con signo, los empates en contra de QF y QF fuera de los donantes de cada placebo.

**Regla.** En el pool, el eslabón se cumple si QF queda primera o segunda de 18 (p ≤ 0,111) y su ajuste previo no está en
el tercio peor (lugar 13 o peor = no concluyente). En el universo, si queda entre las cinco primeras de 50 (p ≤ 0,10) y su
ajuste no está en el lugar 34 o peor. Si el panel balanceado deja menos carreras, el tercio peor y los umbrales se
recalculan con la misma fórmula (lugar ≤ 2 de n en el pool; ≤ 10% de n en el universo).

## Parte B. Si QF ya venía subiendo

Descriptivo, con lectura fijada: el cambio de la variable de QF entre las ventanas 2009-2011 y 2011-2013, y su lugar entre
las carreras del pool y del universo. Si QF queda en el tercio de mayor alza del pool, la rival "ya venía subiendo" sigue
en pie para el ingreso al cuarto año, sea cual sea el resultado de la parte A.

## Parte C. El menú afinado

El menú de la inferencia afinada incluye todas las formas de medir cada eslabón que se probaron. Con el ingreso, hoy son
tres (el cambio al primer año, la cohorte de titulados de 2008 y el cuarto año de 1r; 945 especificaciones en el pool).
Esta medida se suma como cuarta (1.260 especificaciones) y se informa el p afinado con el ingreso. En el universo se informa,
como versión adicional, la cadena con esta medida como cuarto eslabón y su p afinado (315 especificaciones con el ingreso).
La cadena principal del universo sigue con tres eslabones.

## Sensibilidades, sin lectura

- Las ventanas mixtas como posteriores (la ley desde 2012-2014).
- Las ventanas posteriores hasta 2022-2024, con la pandemia.
- Todo tipo de institución, la definición de 1o.
- El promedio entre programas sin ponderar, y la mediana entre programas (la agregación de 1o).
- Solo los programas con dato en las siete ediciones, para descontar la entrada de programas nuevos.

## Lectura, fijada ahora

- **Se cumple en el pool:** con tres ventanas previas, el ingreso al cuarto año de QF se separa de las demás desde 2014. La
  frase "a mitad de carrera, el ingreso solo recupera su nivel previo" se reescribe con este resultado; el nivel frente a
  2004 (1r) se mantiene si sigue siendo cierto.
- **No se cumple en el pool** (lugar 3 o peor, o ajuste en el tercio peor): a mitad de carrera, el ingreso de QF no se
  separa de las demás frente a su propio pasado reciente. Es lo que el paper ya dice ("solo recupera su nivel previo"),
  ahora con una prueba en lugar de dos puntos que no permiten concluir. No se agregan pruebas para recuperarlo.
- El universo se informa sea cual sea el resultado. Si se cumple en el universo y no en el pool, o al revés, se dice así.
- El eslabón del ingreso de la cadena (el primer año, 1t) no cambia con ningún resultado.

## Lo que se sabe antes de fijar esto

- **El buscador después de la ley (1o, con la mediana entre programas):** la razón de QF frente a la mediana del pool
  (incluida QF) es 1,16 en 2014-2016
  (lugar 4), 1,22 en 2015-2017 (3), 1,24 en 2016-2018 (3) y 1,29 en 2017-2019 (2); el cambio de 2014-2016 a 2017-2019 es
  +0,110 en logaritmo. No hay ventana previa.
- **El cuarto año en la otra base (1r):** con "Estadísticas por Carrera" y la cohorte como unidad, QF marca 1,323 en 2004
  y 1,091 en 2012, a lados opuestos de su promedio posterior; el ejercicio fue no informativo. Si las ventanas de 2009-2013
  se parecen a 2012, la parte A debería favorecer a QF; si se parecen a 2004, no. No se sabe.
- **El primer año (1t):** la razón de QF venía bajando entre 2006-2007 y 2012-2014 (−0,010 por año).

## Guardas

- **Ventanas:** antes de correr se buscan en el Internet Archive las metodologías de las ediciones 2012-2013, 2013-2014,
  2014-2015 y 2016-2017. Si una confirma una ventana distinta de la del cuadro, manda la confirmada (una ventana que
  incluye 2014 o un año posterior no es previa). Si no se encuentra, se usa el corrimiento y se declara en el hallazgo.
- **Autenticidad:** los programas que aparecen en la copia del buscador del 31-12-2016 guardada en el Internet Archive
  (`data/raw/futurolaboral_wayback/buscador_mifuturo_20161231_con_QF.html`) deben tener el mismo tramo de ingreso y la
  misma empleabilidad en el archivo de la edición 2016-2017 (o, si la copia muestra la edición anterior, en el de la
  2015-2016). El script compara sin imprimir valores.
- **La reconstrucción reproduce lo que muestra el sitio:** en las ediciones que tienen las dos bases (2017-2018, 2019-2020 y
  2020-2021), el logaritmo de la razón reconstruida y el de la razón con el promedio oficial de "Estadísticas por Carrera"
  (universidades) deben tener una correlación de al menos 0,9 entre las 18 carreras del pool en cada edición. Se informa
  también la diferencia de QF en cada edición, y la misma correlación para el promedio sin ponderar y para la mediana.
- **Titulados:** las instituciones del buscador encuentran su par en la base de titulados en al menos el 90% de los
  programas universitarios con dato de cada carrera del pool; las que no lo encuentran quedan fuera y se listan.
- **Reproducción de 1o:** con la definición de 1o (todo tipo de institución, mediana del pool incluida QF) y las ediciones
  de 2017-2018 a 2020-2021, la razón de QF es 1,16, 1,22, 1,24 y 1,29, con lugares 4, 3, 3 y 2.
- **Cobertura:** QF tiene dato en las siete ediciones; en las tres ediciones sin carrera genérica, al menos el 90% de los
  programas universitarios con dato de cada carrera del pool quedan asignados.
- Si alguna guarda no se cumple, el script se detiene y se informa antes de seguir.

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **En todos los casos:** VII.B reemplaza la oración de los dos puntos previos del cuarto año ("1,32 en 2004 y 1,09 en
  2012 ... no permiten concluir") por el resultado del SDID en el pool y el universo, con la parte B. IV describe las
  ediciones 2012-2013 a 2016-2017 del buscador como fuente, citadas al ministerio. V suma esta medida a las formas de medir
  el ingreso en la inferencia afinada, y VI y la nota del Cuadro 1 informan el p afinado con el ingreso que resulte. Nueva
  fila en el Cuadro A2. Si la cadena del universo con cuatro eslabones se cumple, V deja de decir que el universo no tiene
  ingreso.
- **Se cumple en el pool:** la frase de mitad de carrera de la introducción, la conclusión y el apéndice se reescribe con el
  resultado; Diego aprueba la redacción.
- **No se cumple:** esas frases se mantienen.
- Cómo se agradece el acceso a los archivos lo decide Diego.

## Límites

- Mide el ingreso a mitad de carrera, no el salario de contratación. Los titulados de estas ventanas se titularon entre
  2005 y 2015 y entraron a estudiar antes de la ley: el alza, si la hay, es lo que paga el título.
- Las ventanas se superponen (cada una comparte dos años con la siguiente), así que la serie es suave y el ajuste previo
  con tres ventanas es más fácil que con años sueltos.
- El ingreso viene en tramos, y la reconstrucción pondera por todos los titulados de la carrera en la institución, mientras
  que el promedio oficial usa solo a los que tienen ingreso informado. La primera ventana previa pondera con una sola
  cohorte de titulados y la segunda con dos.
- Los programas que entran y salen del buscador cambian la composición de cada carrera; la sensibilidad con programas
  presentes en las siete ediciones lo acota.
- Con tres ventanas previas, el SDID ajusta pocos puntos; el lugar de QF por ajuste previo se informa siempre.
