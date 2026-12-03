---
title: |
  Apéndice en línea
subtitle: |
  Del mesón a la matrícula: la transmisión de un mandato de dotación farmacéutica a la educación superior en Chile
author: |
  Diego Pakomio^[Facultad de Economía y Negocios, Universidad de Chile. Correo: dpakomio@fen.uchile.cl. En la programación de los análisis, la revisión de consistencia y la edición del texto se usó un asistente de inteligencia artificial (Claude, de Anthropic). La pregunta, las decisiones de diseño y la interpretación de los resultados son responsabilidad del autor.]
date: Octubre de 2026
header-includes: |
  \renewcommand{\abstractname}{Resumen}
  \setkeys{Gin}{width=0.64\linewidth,keepaspectratio}
  \usepackage{float}
  \makeatletter\newcommand{\pedirespacio}[1]{\begingroup\setlength{\dimen@}{#1}\vskip\z@\@plus\dimen@\penalty-100\vskip\z@\@plus-\dimen@\vskip\dimen@\penalty9999\vskip-\dimen@\vskip\z@skip\endgroup}\makeatother
  \usepackage[labelformat=empty]{caption}
  \setlength{\parindent}{1.5em}
  \setlength{\parskip}{0pt}
  \renewcommand{\baselinestretch}{1.15}
  \makeatletter\let\@afterindentfalse\@afterindenttrue\@afterindenttrue\makeatother
  \makeatletter
  \renewcommand\fps@figure{tb}
  \renewcommand\@fnsymbol[1]{\ensuremath{\ifcase#1\or \dagger\or \ddagger\or \mathsection\or \mathparagraph\else\@ctrerr\fi}}
  \makeatother
---

Este apéndice reúne el detalle de las versiones anteriores del resultado que el paper resume en su Cuadro A2: la
matrícula con la ley fechada en 2014, que es la versión registrada antes de estimar, la fechada en 2015, la cadena con
la oferta medida en instituciones y las formas de medir la cadena anteriores al calendario por eslabón. Reúne también
pruebas y contexto de los eslabones que el paper resume en una oración: el parque de farmacias, el salario de
contratación en otras ventanas y horizontes, la empleabilidad, la prensa, la respuesta al ingreso publicado en el resto
del sistema, la participación en el sistema centralizado, las búsquedas en Google, la demanda frente a los cupos, la
reversión a la media en el sistema centralizado y la oferta de programas y de profesionales. Las cifras de las
secciones sobre la ley en 2014 y en 2015 son de esas versiones, reemplazadas por la cadena con calendario, y no las del
resultado vigente. Las secciones, cuadros y figuras del paper se citan con su número seguido de "del paper".

## La matrícula con la ley en 2014

El análisis registrado antes de estimarlo fechaba la ley en
2014 para la matrícula, con 2013 como año base (Cuadro A2 del paper). Con el SDID, el efecto promedio de 2014-2019 es +0,239 log
puntos (+27%) y el de 2016-2019, +0,298 (+35%), con un error de ajuste previo de 0,039 y pesos de donantes difusos: el
mayor, 0,13, corresponde a Medicina Veterinaria. Por el valor absoluto del efecto, QF queda segunda de
dieciocho (p = 0,111), y por el cociente de RMSPE posterior sobre previo, primera (7,6; p = 0,056); el intervalo con la
varianza placebo es [-0,03; 0,51], y el test de rearrangement de Hagemann (2025) la ubica segunda sin rechazar la nula. La
separación proviene de 2018 y 2019: en 2014-2017 la brecha media es +0,121, séptima de dieciocho. Con los datos de 2007 a
2013 y la ley fingida en cada año entre 2009 y 2013, un placebo en el tiempo (Abadie, Diamond y Hainmueller, 2015), el
método entrega efectos de -0,155 a +0,103 (Figura AL1), y sacando un donante a la vez el efecto queda entre +0,218 y +0,265
(Figura AL2).

La magnitud de esa versión se mantiene con otros estimadores y grupos de control, entre +0,20 y +0,29, pero el lugar de
QF cambia con ellos: cuarta de dieciocho con el control sintético con intercepto, séptima con diferencias en
diferencias, tercera y sexta con los controles más parecidos en primeras preferencias, y primera con los pools de salud
y de otras áreas (Cuadros AL1 y AL2). Con diferencias en diferencias, Terapia Ocupacional y Obstetricia, que venían
creciendo, muestran efectos de +0,692 y +0,608. Frente a las 81 carreras genéricas del sistema, QF queda 23 de 81 (p =
0,284), y de las veintidós que se mueven más, catorce lo hacen hacia abajo, entre ellas las de minería, geología y
prevención de riesgos (Cuadro AL3). Sin los programas abiertos después de 2014, el efecto es +0,149 (+16%), sexta de
dieciocho, y comparando a QF con las demás carreras de su misma universidad y año, +0,136 (+14,5%), octava. El
event-study con base 2013 da coeficientes de 0,450 y 0,614 en 2018 y 2019, después de una deriva previa descendente de
0,32 log puntos entre 2007 y 2012; con HonestDiD, el de 2019 resiste magnitudes relativas hasta $\bar{M} \approx 1$ con
varianza agrupada y se pierde al admitir curvaturas de 0,01 a 0,02 log puntos por año. Esa fragilidad es de esta
versión: con la matrícula fechada en 2018 y base 2017, el intervalo excluye el cero mientras la curvatura no supere
unos 0,2 log puntos (apéndice del paper).

## La matrícula con la ley en 2015

Con 2014 como último año previo, el efecto promedio de
2015-2019 es +0,145 (+16%), quinto de dieciocho (p = 0,278), con un ajuste previo undécimo, y no se distingue. Las brechas
de 2015, 2016 y 2017 son casi nulas (+0,006, +0,018 y +0,001), y el bloque de 2018-2019, +0,350 (+42%), queda segundo,
detrás de Ingeniería en Construcción (-0,388). El event-study con base 2014 deja a 2018 y 2019 primeros de dieciocho,
pero la subida de 2012-2014, prolongada en línea recta, alcanza el tamaño del salto. Con la matrícula fechada en 2018, la
meseta de 2015-2017 pasa al período previo y la extrapolación lineal deja de absorber el salto (Sección VI del paper).

## La cadena con instituciones

Con la oferta medida como número de instituciones que dictan la carrera, la cadena se
cumple en el pool: QF queda primera en ingreso, fracción en primera preferencia y matrícula y segunda en instituciones (+0,098), detrás de
Obstetricia, que tiene el peor ajuste previo del pool, con p = 0,111. Su fuerza, la suma de sus efectos divididos cada uno por la desviación estándar de los placebos de su eslabón, es 11,12, a 4,17 de Obstetricia. También
pasan la ley fingida (en 2009, quinta, tercera y cuarta; en 2010, cuarta, decimoquinta y primera) y los controles
negativos (Bioquímica 12, 2 y 1; Química 6, 18 y 10). Frente al universo de cincuenta carreras, en cambio, no se cumple:
QF queda segunda en demanda y en matrícula y séptima en instituciones (+0,105), detrás de seis carreras encabezadas por
Biología, Ingeniería en Control de Gestión, Ingeniería Civil Ambiental, Administración Pública e Ingeniería Civil Mecánica. Contar instituciones pierde las
sedes nuevas: en 2018 Química y Farmacia suma cinco programas y una sola institución, la Autónoma.

## Otras formas de mirar la cadena

Antes del calendario, la cadena se midió sumando los lugares de Química y Farmacia en
cuatro eslabones, sin fechas propias: el cambio del ingreso al primer año, el efecto sobre la fracción en primera preferencia, el cambio en el aporte
de las aperturas y el efecto sobre la matrícula con la ley en 2014. QF suma 5 frente a un mínimo posible de 4, y la
siguiente, Medicina Veterinaria, 12; con la aceleración de las primeras preferencias como medida de demanda, 5 y 11, y con
la matrícula desde 2015, 6 y 10. La inferencia permuta carreras enteras, y con diecisiete el p más bajo posible es 0,059,
que QF alcanza en todas las versiones; QF sigue primera con un índice que pondera los eslabones según su información
(Anderson, 2008). Cada lugar ya se conocía cuando se sumaron. Una segunda versión pide el orden en el tiempo: con el año de
quiebre de cada eslabón frente al promedio de las demás carreras y la oferta medida como logaritmo del número de
instituciones, QF es la única de dieciocho cuyos tres quiebres van al alza, ocurren desde 2015 y siguen el orden de la
cadena (demanda en 2015, oferta en 2017 y matrícula en 2018). Con la oferta en niveles, que fue la primera versión,
ninguna carrera cumple; en el universo de cincuenta el orden falla, porque la demanda de QF se fecha en 2018, y entre las
32 carreras con al menos cinco universidades QF vuelve a ser la única. La tercera pide un solo contrafactual para toda la
cadena, con pesos comunes para demanda, corte, oferta y matrícula (Sun, Ben-Michael y Feller, 2025). Con el ajuste en
2007-2013, QF queda tercera de dieciocho, detrás de Obstetricia y Terapia Ocupacional; con el ajuste en 2007-2014, segunda,
y con la versión con fechas por eslabón del apéndice del paper, la matrícula queda tercera y la cadena no se cumple.

## El parque de farmacias

El cálculo de la Sección VII.A del paper toma el parque de 2014, pero la exigencia recae sobre cada local que abre
después. Entre 2015 y 2019 el registro del Instituto de Salud Pública suma 1.228 farmacias
privadas nuevas y 170 municipales, y cada una queda sujeta al mismo estándar, de modo que la
demanda mandatada crece con el parque. Sin fecha de cierre en el registro, el stock de 2019 no
se puede calcular y el ejercicio se queda en el año base.

Cabe la objeción contraria: si la exigencia encareció operar una farmacia, el mandato pudo
reducirse a sí mismo cerrando locales o desalentando aperturas. En las entradas no hay señal de
contracción. Las aperturas de farmacias privadas promedian 198 por año entre 2007 y 2013 y 245
entre 2014 y 2019, y el total pasa de 1.386 a 1.469. Tampoco se ve sustitución hacia el almacén
farmacéutico, la figura que vende medicamentos sin director técnico: sus aperturas suben de 16 a
33 en los mismos períodos, cifras menores frente a las 1.469 farmacias.

Las salidas son otra cosa. El registro clasifica cada establecimiento como habilitado o
inhabilitado, pero no fecha la inhabilitación, y la proporción de inhabilitados no aumenta con la
antigüedad de la cohorte de apertura, como exigiría la acumulación de cierres: ronda entre 22% y
32% desde las farmacias abiertas en los años noventa hasta las de 2014 a 2019. El campo recoge el
estado administrativo vigente, no la historia del parque, de modo que los cierres del período no
se reconstruyen. La ausencia de contracción en las entradas no equivale entonces a ausencia de
ajuste, y hay una razón de fondo para no confundirlas: el margen más directo por el que una
farmacia cumple sin contratar es acortar su horario de atención, que el mismo reglamento deja
al propietario salvo en los días de turno que fija la autoridad sanitaria (arts. 41 y 42). Ese
es justamente el supuesto del que depende el rango de 1.310 a 1.840 puestos, y no se observa
en ningún registro.

El gremio, por su parte, describe la farmacia comunitaria como el área donde ejerce la mayor parte
de la profesión y estima que cubrir el horario completo exige dos químicos farmacéuticos por local
(Morris Peralta, 2025), algo más de lo que supone el cálculo de la Sección VII.A del paper.

Las farmacias municipales son parte de ese crecimiento y merecen mención aparte, porque su
origen no es la ley. La primera abrió en Recoleta el 15 de octubre de 2015 (Cooperativa, 2015) y
el modelo se replicó en decenas de comunas, 124 de ellas en 2016. Como cualquier otra farmacia,
cada una necesita un químico farmacéutico durante su horario de funcionamiento, así que operan
por el mismo canal del mandato y no contra él; en escala son menores, del orden de un décimo del
techo calculado. Donde sí constituyen un episodio aparte es en la visibilidad que dieron a la
profesión (Sección VII.C del paper).

## El salario de contratación

**La ventana 2012-2014 y la conversión de los incentivos.** La ventana 2012-2014 incluye el año de
la reforma, pero no la contamina: entre las doce carreras que figuran también en la edición intermedia, la razón de QF es
1,22 en 2012-2014, 1,22 en 2013-2015 y 1,35 en 2014-2016. La misma secuencia descarta que el alza venga de la conversión de
los incentivos a la venta que ordenó la ley (Sección II del paper). La conversión debía completarse en 2014, y la ventana 2013-2015,
que ya lo contiene, deja la razón igual. La norma, además, obligaba a mantener el monto de la remuneración variable pactada
y alcanzaba a todos los QF con incentivos, mientras el alza es mayor al primer año de titulación que al cuarto.

**Trayectorias, cuarto y quinto año.** La cohorte titulada en 2008, seguida entre 2009 y 2018,
muestra la razón de QF cayendo hasta 1,04 en 2013 y subiendo desde 2014 hasta 1,18 en 2018, y frente a una cohorte anterior
que recorre los mismos años de experiencia sin la reforma, su quiebre (0,15 en logaritmo) es el mayor del pool. Al cuarto
año de titulación, con tres ventanas anteriores a la ley, la razón de QF pasa de entre 1,19 y 1,21 en 2009-2013 a 1,32 y
1,34 en 2016-2019, y su SDID desde la ventana 2014-2016 la deja segunda de dieciocho (+0,110 en logaritmo, con el cuarto
mejor ajuste previo) y segunda de 45 en el universo (+0,154), en los dos casos detrás de Obstetricia, cuyo ajuste previo en
el pool cae en el tercio peor. En el pool QF ya subía un poco antes de la ley (la sexta alza de dieciocho), aunque frente al
universo no (vigesimotercera de 45); con el promedio simple o la mediana entre programas queda cuarta o tercera, y la
reconstrucción exagera su alza frente a la cifra oficial (0,147 en logaritmo entre 2014-2016 y 2017-2019, frente a 0,087).
En nivel, el ingreso al cuarto año vuelve al de 2004 (1,32), y al quinto año la razón pasa de 1,17 en 2006-2007 a 1,09 en
2012-2014 y vuelve a 1,17: quienes llevan años en la profesión recuperan lo que se pagaba antes de la caída, sin superarlo.
Los titulados de estas ventanas ingresaron a estudiar antes de la reforma, de modo que el alza corresponde a lo que paga el
título y no a un cambio en quién estudia la carrera.

## La empleabilidad

El marco anticipa que la empleabilidad, cerca de su techo, se mueva poco. El indicador que publica el portal mifuturo, la fracción de titulados con ingresos informados que en el primer año tras titularse gana al menos el salario mínimo, era para QF de 96,3% en la edición 2013-2014 y de 95,9% en la 2014-2015 (Emol, 2013b; 24horas, 2014). Sube a 97,7% en la edición 2016-2017 y a 97,9% en la 2017-2018, y en las ediciones siguientes oscila entre 97,7% y 99,0%. Son cerca de dos puntos sobre un nivel que ya era de los más altos del sistema. En el ordenamiento de carreras universitarias por ese indicador, QF pasó del noveno lugar en la edición 2015-2016 al segundo en la 2016-2017 (Emol, 2016).

## La demanda estudiantil

**Prensa.** En las notas de catorce medios nacionales archivadas en el Internet Archive (Internet
Archive, 2026) entre enero de 2013 y enero de 2016 cuya dirección contiene "farmac" o "quimic" (863 notas), las 128 que
nombran al químico farmacéutico se clasificaron con categorías fijadas antes de la búsqueda. Antes del 14 de febrero de
2014, ninguna nota sobre la ley dice que el químico farmacéutico deba estar presente durante todo el horario, una
descripción que aparece en un resumen del Senado de fines de diciembre de 2013 (Senado de Chile, 2013). Después, la
exigencia se hace visible sobre todo por la fiscalización: 29 notas sobre sumarios o cierres de farmacias por su ausencia
entre febrero de 2014 y enero de 2016, la mayoría desde el segundo semestre de 2015 (por ejemplo, T13, 2015). Las farmacias
municipales ocupan 26 de las 128 notas entre octubre de 2015 y enero de 2016, cinco de ellas con la exigencia de presencia
(Emol, 2015); su ola de aperturas, de 2016, alcanza a la admisión 2017 y no a las dos primeras posteriores a la ley.

**Respuesta al ingreso publicado en el resto del sistema.** Para medir si el
número publicado mueve por sí mismo la decisión de estudiar, esa relación se estima fuera del caso.
Las Estadísticas por Carrera informan el ingreso promedio al primer año de titulación por carrera
genérica, y esa etiqueta es la misma del registro de matrícula y del sistema de admisión, de modo
que las tres fuentes se cruzan por nombre o por código. Con efectos fijos de carrera y de año, y
errores agrupados por carrera, la elasticidad de la matrícula de primer año al ingreso publicado el
año anterior es 0,02, con un intervalo de 95% entre -0,61 y 0,66, sobre 88 carreras genéricas
universitarias; en primeras diferencias es 0,15. Como la matrícula está limitada por los cupos, el
mismo ejercicio se repite con las postulaciones de primera preferencia, que no lo están, y el
resultado no cambia: 0,20 con intervalo entre -0,60 y 1,01, y 0,19 en primeras diferencias. Ninguna
de las cuatro estimaciones se distingue de cero y las cuatro quedan muy por debajo de la razón
entre los movimientos de ingreso y de matrícula del caso. Los datos disponibles para este ejercicio
cubren las admisiones 2018 y 2020 a 2024, con un sistema de admisión que cambió en el período, los
años de pandemia y una expansión del sistema centralizado que llevó las primeras preferencias de
132.000 a 206.000. Es una ventana posterior a la del trabajo, y el ejercicio sirve como referencia
externa sobre cuánto suele mover ese número.

**Participación en el sistema.** El alza tampoco es un artefacto del tamaño del sistema. Entre 2013 y 2019 el total de postulaciones de primera preferencia del sistema centralizado creció 30%. Las de Química y Farmacia, sumando todos sus programas, crecieron mucho más: su participación en el pool de postulantes pasó de 0,69% a 1,38%, casi el doble (razón 1,99), tras mantenerse plana o en descenso antes de la reforma (1,1% en 2007, 0,64% en 2009). Es el segundo mayor aumento de las dieciocho carreras (Figura AL3; Cuadro AL4). La medida suma todos los programas del sistema centralizado, al que varias universidades con la carrera se incorporaron durante el período; restringida a las universidades presentes en 2013 y 2019, la primera preferencia por QF crece 76%, el tercer mayor aumento. Las dos carreras que crecen más en nivel, Obstetricia y Medicina Veterinaria, venían creciendo antes. Obstetricia, la de mayor alza previa de la fracción en primera preferencia del pool (Sección V del paper), prolongó esa tendencia; QF venía plana o en descenso antes de 2014 y revirtió después. Medida por la aceleración, el cambio en la tasa de crecimiento entre el período previo y el posterior, QF presenta el mayor quiebre de las dieciocho carreras y Obstetricia retrocede al tercer lugar. Medicina Veterinaria, segunda en aceleración, muestra también un quiebre: QF no es la única carrera que responde, pero su patrón anterior y posterior a la reforma es el más nítido del pool.

**Búsquedas en Google.** Una medida ajena al sistema de admisión muestra un
alza del interés por la carrera, pero no permite fecharla en la reforma. El interés de búsqueda en
Google por el nombre de la carrera en Chile (Google, 2026) sube 35% entre 2012-2014 y las
admisiones 2015-2016, el mayor aumento entre las ocho carreras del pool cuyo nombre identifica a la
carrera y también entre las diecisiete con datos suficientes, después de haber caído en los años
previos (Figura AL4). El giro, sin embargo, empieza en la segunda mitad de 2013, antes de la
publicación de la ley, y en esos meses concurren varias causas posibles: la ley terminaba su
trámite en el Congreso (Biblioteca del Congreso Nacional de Chile, 2014) sin que la prensa
mencionara la exigencia, el juicio penal por la colusión de las cadenas tuvo su mayor cobertura
(BioBioChile, 2013; Emol, 2013a) y dos universidades con la carrera acababan de incorporarse al
sistema centralizado. Ese giro no se puede atribuir a la ley. Frente al nivel de la admisión 2014,
la de 2015 no se distingue, y la carrera se separa desde 2016. Las búsquedas del nombre de la
profesión no se mueven distinto de las de otras profesiones.

Se usa el índice mensual de Google Trends para Chile entre 2009 y 2019 (Google, 2026), que expresa las búsquedas de un término como fracción del total de búsquedas del país, escalada a 100 en su máximo; por eso se comparan cambios en logaritmo dentro de cada término, que no dependen de esa escala. Cada nombre de carrera se consulta por separado, sumando su escritura con y sin tildes, y los meses se agrupan por año de admisión, de febrero del año anterior a enero. La comparación principal usa las carreras del pool cuyo nombre, como búsqueda, designa sobre todo a la carrera. Las que también nombran una disciplina, un servicio de salud o una palabra de uso común (Medicina, Derecho, Arquitectura, Psicología, Enfermería, Odontología, Kinesiología, Fonoaudiología y Terapia Ocupacional) entran solo en la comparación con el pool completo, y Obstetricia y Puericultura queda fuera por falta de volumen.

**Cupos y corte en el mercado completo.** Por la ecuación (2) (Sección III del paper), un mismo aumento de la demanda se manifiesta según el régimen de cupos: por selectividad donde el cupo es vinculante y por cantidad donde no lo es. Sobre un conjunto balanceado de programas presentes en 2013 y 2019, QF exhibe, entre las dieciocho carreras, el tercer mayor aumento del puntaje de corte (+46 puntos) y de las postulaciones por cupo (+0,52). El corte de QF subió mientras el de varias carreras comparables cayó (Fonoaudiología -49, Odontología -17 puntos; Figura AL5), y las postulaciones de primera preferencia por cupo aumentaron pese a que QF expandió sus vacantes; si el crecimiento hubiera sido mera apertura de cupos, esa razón habría caído, como en Enfermería (-1,37).

Contrastar las vacantes ofrecidas con las postulaciones de primera
preferencia, año a año, muestra primero el paso de un régimen a otro en el mercado completo.
La serie de 2007 a 2019 dibuja una trayectoria en forma de V, y mezcla la demanda por la
carrera con la incorporación de universidades al sistema, que pasa de siete universidades con
la carrera en 2011 a catorce en 2019. La demanda venía cayendo desde su nivel alto de 2007
hasta un piso en torno a 2012-2014. En esos años el sistema ofrecía más cupos que primeras
preferencias recibía, en parte porque en 2012 y 2013 se incorporaron dos universidades con la
carrera, una de ellas con muchos cupos. Los programas se llenaban con postulantes de segunda o
tercera opción y el puntaje de corte quedaba hundido. El balance se invierte
justo después de la reforma, con casi las mismas universidades en el sistema: la primera
preferencia supera a las vacantes desde 2015, y la brecha se ensancha hacia 2019, con 2.120
primeras preferencias frente a 1.855 cupos. Entre el piso de 2013 y 2019 se suman al sistema cinco universidades con la carrera. En ese
lapso las vacantes casi se duplicaron, pero la primera preferencia creció más rápido, 159%
frente a 82%: el mercado pasó de un exceso de oferta antes de la reforma a un exceso de demanda
después (Figura AL6). Hay una comparación que no
depende de quién entra al sistema: la de las siete universidades que dictan la carrera durante
todo el período. Sus cupos permanecen cerca de 600, y su primera preferencia cae de 1.068 en
2007 a 645 en 2013 y vuelve a 1.092 en 2019 (Figura AL7).

En niveles, la demanda de 2019 vuelve a la de 2007 (2% más). En este sistema esa recuperación completa es rara: entre
carreras, la caída previa casi no predice el alza posterior, y con la caída de QF esa relación predice un alza de 0,10 en
logaritmo, frente a la observada de 0,55; entre las catorce carreras que cayeron al menos 0,20 en logaritmo, QF es la que
más sube. Las primeras preferencias en niveles no tienen, sin embargo, un contrafactual propio: un SDID estimado
directamente sobre ellas no reproduce la caída previa de QF (RMSPE previo de 0,153, frente a 0,039 en matrícula), y por eso
la cadena mide la demanda con la fracción en primera preferencia.

Dentro del mercado aparecen los dos regímenes a la vez. Los diez programas que ofrecían la carrera en 2013 siguen en 2019, y
los diez subieron su puntaje de corte, con una mediana de 46 puntos, mientras sus vacantes bajaban de 1.021 a 966: la
presión de demanda salió por el corte, y el aumento de vacantes del sistema, hasta 1.855 en 2019, proviene por completo de
programas que en 2013 no estaban en él, de baja selectividad, donde ocurre el grueso del alza de matrícula. Que ocho de esos
diez programas recortaran cupos abre una explicación rival: el corte pudo subir solo porque había menos cupos. Con la fila
de cada programa, los postulantes seleccionados o en lista de espera que cumplen los requisitos y no quedaron en una opción
que ponían antes, y una descomposición de Shapley (Shorrocks, 2013), de los 47,2 puntos que sube en promedio el corte de los
diez entre 2013 y 2019, 43,5 corresponden a la fila y 3,7 a los cupos (Figura AL8); con la
fila de 2013 y los cupos de 2019, el corte habría cambiado -0,2 puntos. Ya en la admisión 2014, cuyas listas se cerraron
antes de la ley, el corte sube 6 puntos, todos por la fila. Frente a las otras diecisiete carreras, la parte de la fila de
QF es la tercera, detrás de Obstetricia y Medicina Veterinaria: el alza del corte de QF es demanda, pero no la mayor del
pool.

**Reversión a la media en el sistema centralizado.** La primera preferencia de QF se compara con la de
los programas y las carreras completas del resto del sistema centralizado (Figura AL9).^[Las
comparaciones usan las primeras preferencias de cada carrera en cada universidad presentes en
el sistema todos los años entre 2007 y 2019, con al menos 30 en promedio en 2007-2008 (440
programas), sumas al azar de siete de esos programas de siete universidades distintas (5.000
sorteos) y carreras completas con al menos cuatro universidades (30). La caída se mide entre
2007-2008 y 2012-2014 y el alza, entre 2012-2014 y 2018-2019.]
QF se aparta del ciclo del sistema en el momento y en la magnitud. Su caída ocurre entre 2007 y 2009 y la deja seis años en
una meseta, y el alza empieza con la admisión 2015, con un salto más marcado que el de 99% de los programas que también
cayeron y se recuperaron, que el de 98,8% de sumas al azar de siete de ellos y que el de las ocho carreras completas con esa
trayectoria. En el sistema lo que cae se recupera poco, y QF recupera más de lo que cayó: su alza por encima de lo que
predice la reversión supera a la de 87,5% de los programas, a la de 99,7% de las sumas de siete programas y a la de 29 de
las 30 carreras completas, y solo la supera Obstetricia, que no había caído (Figura AL10).
Después de 2015, los programas que también cayeron y se recuperaron siguen una trayectoria parecida a la de QF; lo que la
separa de ellos es la meseta de seis años anterior a la reforma.

## La oferta

**Dónde se expandió.** Entre 2013 y 2017, con casi las mismas universidades en el sistema centralizado, las
vacantes no crecieron (1.021 y 934) mientras las primeras preferencias subían de 819 a 1.203, y la matrícula de primer año
creció en los programas que ya existían, de 792 a 941,^[Las matrículas provienen de los registros del Ministerio de Educación y las vacantes y primeras preferencias, del sistema centralizado de admisión, de modo que las cifras de ambas fuentes no son directamente comparables. En 2019, por ejemplo, el sistema centralizado ofreció 1.855 vacantes y la matrícula de primer año fue de 1.539.] sobre todo en universidades privadas de baja
selectividad: entre 2013 y 2019 crece 280% en la Universidad San Sebastián y 79% en la Andrés Bello, frente a -5% en la
Universidad de Chile, -3% en la de Concepción y +13% en la Católica. Del alza de la matrícula de primer año de la carrera
entre 2013 y 2019, el 53% proviene de los programas que ya existían y el 47% de las aperturas.^[La descomposición se define por institución, de modo que las sedes nuevas de universidades que ya dictaban la carrera cuentan con los programas existentes.] La
Universidad de Chile recibe entre 1,7 y 2,3 primeras preferencias por cupo en 2015-2019 y aun así no amplía los suyos, que
se mueven entre 144 y 154, mientras las universidades que entran al sistema lo hacen con cupos cercanos o superiores a sus
primeras preferencias. Las aperturas vinieron después: La Frontera en 2016, Bernardo O'Higgins en 2017, Autónoma en 2018 y
Católica del Maule en 2019. De las 341 matrículas de primer año adicionales de 2018, 334 corresponden a tres universidades
privadas de baja selectividad y 244 a programas que el año anterior no existían: la Autónoma en Santiago, Talca y Temuco
(159), la Andrés Bello en Concepción (55) y la San Sebastián en Puerto Montt (30). En los programas selectivos la matrícula
no cambia (Universidad de Chile, -8; Católica, -9).

**Vacantes de todo el sistema.** Las vacantes que cada institución informa al SIES entre octubre y diciembre del
año anterior a la admisión incluyen la ampliación de los programas que ya existían y a las instituciones que no seleccionan
por el sistema centralizado, de modo que miden con más amplitud la objeción de una expansión general (Sección VII.D del paper). Entre
2013 y 2019 las vacantes de Química y Farmacia suben 84% y las del resto de los programas profesionales de sus mismas
instituciones, 11%, y su peso en la oferta de esas instituciones pasa de 1,5% a 2,5%. Ganar o perder peso en la oferta
propia es, sin embargo, frecuente en el pool: con el SDID sobre ese peso desde el proceso de 2015, el primero que las
instituciones informaron después de la ley, QF queda novena de dieciocho, y tercera sin dividir por el resto de la oferta de
cada institución.^[Las
vacantes son las que cada institución informa para el primer y el segundo semestre, en los programas
profesionales de plan regular vigentes con estudiantes nuevos. Fuera del sistema centralizado no se
usan para seleccionar y miden lo que la institución planea recibir. Algunos programas activos informan
cero vacantes en ciertos años, sobre todo en 2011; a esos ceros se les asignan las vacantes del mismo
programa en los años informados más cercanos, y sin esa corrección QF también queda novena. En Química y
Farmacia, las vacantes del SIES crecen casi lo mismo que los cupos del sistema centralizado entre 2013
y 2019 (84% y 82%).] Donde la carrera se distingue es en las aperturas, en número y en la capacidad que
agregan (Sección VI del paper).

**La oferta de profesionales.** La oferta de químicos farmacéuticos queda fija mientras las cohortes nuevas no se titulan
(Sección III del paper). Antes de la ley se titulaban 497 por año (2013-2015); entre 2014 y 2021 el flujo queda en ese nivel o bajo él,
con la caída de la pandemia en 2020 (348) y 2021 (440), y sube después hasta 955 en 2023, 1.051 en 2024 y 1.007 en
2025.^[Titulados de pregrado profesional de la carrera en el registro del Ministerio de Educación, con la misma regla de glosas que la matrícula: versión de julio de 2025 para 2007-2023 y de agosto de 2026 para 2024 y 2025 (Ministerio de Educación de Chile, 2026).] En esos tres años se titulan 1.522 químicos farmacéuticos más que al ritmo previo a la ley.
Los ocho programas abiertos entre 2016 y 2019 aportan 532, y los otros 990 salen de los programas que ya existían, que
incluyen la expansión de 2013-2014, anterior a la ley, y la titulación atrasada de la pandemia. Con farmacias abiertas doce
horas, el mandato exige entre 1.310 y 1.840 profesionales a jornada completa (Sección VII.A del paper): los titulados de 2023-2025 por
sobre el nivel previo equivalen a entre 83% y 116% de esos puestos. Esa es la oferta total observada, que suma a quienes
entraron antes de la ley y la titulación atrasada de la pandemia, y no mide cuánto de ella agregó el mandato; lo más
cercano a eso son los titulados de los programas nuevos, que equivalen a entre 29% y 41% de los puestos. Las proporciones
suben con un horario más corto y bajan con uno más largo. La comparación junta un flujo de tres años con un
número de puestos exigido desde 2014, y deja fuera que un titulado puede trabajar en hospitales, industria o distribución y
que desde 2018 entran químicos farmacéuticos con título extranjero: los inscritos en el registro de prestadores pasan de
598 en julio de 2018 a 1.977 en febrero de 2025 (Superintendencia de Salud, 2026). La oferta formada en el país
empezó a crecer ocho años después del mandato.

```{=latex}
\makeatletter\renewcommand\fps@figure{H}\makeatother
```

**Cuadro AL1.** La matrícula con la ley en 2014: otros estimadores y otros grupos de control.

| Variante | ATT 2014-2019 | Lugar por \|ATT\| | Lugar por ajuste previo | Lugar por cociente |
|---|--:|--:|--:|--:|
| SDID, pool del paper | 0,239 (+27%) | 2 de 18 | 3 | 1 |
| Diferencias en diferencias | 0,208 (+23%) | 7 de 18 | 8 | 6 |
| Control sintético con intercepto | 0,221 (+25%) | 4 de 18 | 5 | 2 |
| SDID, pre-período 2010-2013 | 0,260 (+30%) | 1 de 18 | 10 | 2 |
| SDID, pool del paper con carreras genéricas | 0,243 (+28%) | 3 de 18 | 9 | 1 |
| SDID, pool por primeras preferencias por cupo | 0,286 (+33%) | 3 de 18 | 1 | 1 |
| SDID, pool por número de primeras preferencias | 0,294 (+34%) | 6 de 18 | 1 | 1 |

*Notas: ATT en log puntos (efecto porcentual entre paréntesis). Cada variante se compara con la inferencia placebo in-space de su propio grupo de dieciocho carreras, con Química y Farmacia fuera de los donantes de cada placebo. Lugar: posición de QF, donde el primero tiene el mayor valor absoluto del ATT, el menor error de ajuste previo o el mayor cociente de RMSPE post/pre. Diferencias en diferencias: pesos uniformes de unidad y de tiempo. Control sintético con intercepto: pesos de unidad del control sintético con un intercepto y pesos de tiempo uniformes (Doudchenko e Imbens, 2016; Ferman y Pinto, 2021), resueltos con el paquete synthdid, que se detiene antes del óptimo; en la cadena del paper, la solución exacta mueve los efectos en el tercer decimal y deja los mismos lugares. Carreras genéricas: las mismas diecisiete donantes, agregadas con la carrera genérica del registro del MINEDUC en lugar de la regla de glosas. Pools por primeras preferencias: las diecisiete carreras más cercanas a QF, en logaritmo, en primeras preferencias por cupo (QF: 0,88) o en número de primeras preferencias (QF: 718) en 2011-2013, entre las 49 con al menos tres universidades en el sistema centralizado todos los años entre 2007 y 2019; comparten cuatro y dos donantes con el pool del paper. Fuente: MINEDUC 2007-2019 y DEMRE.*

**Cuadro AL2.** La matrícula con la ley en 2014: SDID con distintas composiciones del pool.

| Pool | Donantes | ATT 2014-2019 | Rango \|ATT\| | ATT 2016-2019 | Rango \|ATT\| | RMSPE pre | Rango ratio |
|---|--:|--:|--:|--:|--:|--:|--:|
| Completo | 17 | 0,239 (+27%) | 2 de 18 | 0,298 (+35%) | 3 de 18 | 0,039 | 1 |
| Salud | 9 | 0,292 (+34%) | 1 de 10 | 0,368 (+44%) | 1 de 10 | 0,080 | 1 |
| Otras áreas | 8 | 0,270 (+31%) | 1 de 9 | 0,334 (+40%) | 1 de 9 | 0,024 | 1 |
| Salud amplio | 11 | 0,203 (+23%) | 4 de 12 | 0,249 (+28%) | 4 de 12 | 0,063 | 1 |

*Notas: ATT en log puntos (efecto porcentual entre paréntesis). Salud: las nueve carreras del pool clasificadas en el área CINE "Salud y Bienestar" del registro MINEDUC (Enfermería, Fonoaudiología, Kinesiología, Medicina, Nutrición y Dietética, Obstetricia y Puericultura, Odontología, Tecnología Médica y Terapia Ocupacional). Otras áreas: las ocho restantes. Salud amplio: salud más Medicina Veterinaria y Psicología. Rango |ATT|: posición de QF en la inferencia placebo in-space por valor absoluto del ATT; el p es el rango dividido por el número de unidades. RMSPE pre y rango del cociente de RMSPE post/pre, ventana 2014-2019; el rango del cociente es 1 en ambas ventanas y en las cuatro composiciones. Fuente: MINEDUC 2007-2019.*

**Cuadro AL3.** La matrícula con la ley en 2014 frente al universo de carreras genéricas.

| Variante | Unidades | Rango \|ATT\| | Rango cociente RMSPE |
|---|--:|--:|--:|
| Principal: al menos 100 matriculados por año | 81 | 23 | 3 |
| Al menos 50 por año | 92 | 25 | 4 |
| Al menos 200 por año | 67 | 14 | 3 |
| Sin placebos con MSPE previo mayor a 20 veces el de QF | 59 | 12 | 3 |
| Sin placebos con MSPE previo mayor a 5 veces el de QF | 38 | 6 | 2 |
| Sin placebos con MSPE previo mayor a 2 veces el de QF | 18 | 3 | 2 |
| Universo completo como donantes (ATT de QF 0,273) | 81 | 16 | 1 |
| Ventana 2016-2019 (ATT de QF 0,298) | 81 | 25 | 3 |

*Notas: cada carrera genérica del registro de matrícula del MINEDUC con el mínimo indicado de matriculados de primer año en todos los años 2007-2019 se trata en 2014 y se estima con el SDID sobre el pool de diecisiete donantes (dieciséis cuando la carrera es una de ellas); las donantes conservan su serie del panel. Se excluyen trece categorías de educación (las pedagogías, los programas de formación pedagógica y otros profesionales de la educación), cuatro sustitutos cercanos de QF (Bioquímica, Química, Ingeniería Civil Química e Ingeniería en Química) y cuatro categorías residuales de ingeniería y tecnología. ATT de QF 0,239 y ventana 2014-2019, salvo donde se indica. Rango: posición de QF, con empates en su contra; el p es el rango dividido por el número de unidades. La exclusión por ajuste previo sigue a Abadie et al. (2010). Fuente: MINEDUC 2007-2019.*

**Cuadro AL4.** Participación en el pool de postulantes por carrera (1ª preferencia, DEMRE).

| Carrera | 2013 (%) | 2019 (%) | Razón 2019/2013 |
|---|--:|--:|--:|
| Obstetricia y Puericultura | 1,56 | 3,69 | 2,36 |
| Química y Farmacia | 0,69 | 1,38 | 1,99 |
| Medicina Veterinaria | 1,04 | 1,71 | 1,64 |
| Psicología | 4,08 | 6,26 | 1,54 |
| Terapia Ocupacional | 1,26 | 1,93 | 1,52 |
| Tecnología Médica | 1,99 | 2,82 | 1,41 |
| Medicina | 4,47 | 5,73 | 1,28 |
| Contador Auditor | 0,95 | 1,15 | 1,21 |
| Derecho | 5,27 | 5,93 | 1,13 |
| Arquitectura | 2,16 | 2,40 | 1,11 |
| Ingeniería Civil Industrial | 3,21 | 2,84 | 0,89 |
| Ingeniería Comercial | 6,83 | 6,02 | 0,88 |
| Nutrición y Dietética | 2,03 | 1,77 | 0,88 |
| Kinesiología | 3,00 | 2,31 | 0,77 |
| Fonoaudiología | 1,50 | 1,08 | 0,72 |
| Odontología | 2,53 | 1,76 | 0,70 |
| Ingeniería en Construcción | 1,03 | 0,69 | 0,67 |
| Enfermería | 7,70 | 4,65 | 0,60 |

*Notas: participación de cada carrera en el total de postulaciones de primera preferencia del sistema centralizado (DEMRE), 2013 y 2019, ordenada por la razón 2019/2013. QF casi duplica su participación (razón 1,99), la segunda mayor de las dieciocho; solo Obstetricia crece más, por su crecimiento previo (Sección VII.C del paper). Fuente: DEMRE, Portal de Datos Abiertos.*

![**Figura AL1.** Placebos en el tiempo de la matrícula de Química y Farmacia. Con los datos de 2007 a 2013, la ley se finge en cada año entre 2009 y 2013 y se estima el SDID con las diecisiete donantes; cada barra es el efecto falso promedio entre el año fingido y 2013. La línea cortada marca el efecto estimado para 2014-2019 con la ley en 2014, la versión registrada antes de estimarla.](../output/figuras/cadena_placebos_tiempo_matricula.png)

![**Figura AL2.** Robustez leave-one-donor-out del efecto sobre la matrícula con la ley en 2014. Cada punto reestima el ATT del SDID de 2014-2019 excluyendo a un donante del pool. El ATT permanece en [+0,218; +0,265] log puntos (+24% a +30%) y nunca se acerca a cero.](../output/figuras/scm_leave_one_out.png)

![**Figura AL3.** Participación de QF en el pool de postulantes frente a los donantes (DEMRE), indexada a 2013 = 100. Postulaciones de primera preferencia de cada carrera como porcentaje del total del sistema centralizado; cada carrera se normaliza a su valor de 2013. La participación de QF (rojo) se mantiene plana o cae antes de 2014 y luego casi se duplica.](../output/figuras/demre_participacion_indexada.png)

![**Figura AL4.** Interés de búsqueda en Google por el nombre de cada carrera, Chile. Promedio mensual del índice de Google Trends por año de admisión (febrero del año anterior a enero), en logaritmo respecto de la admisión 2014. Química y Farmacia en rojo; en gris, las siete carreras del pool cuyo nombre identifica a la carrera y que tienen datos suficientes. La línea cortada marca la publicación de la Ley 20.724, en febrero de 2014.](../output/figuras/google_trends_interes_carrera.png)

![**Figura AL5.** Puntaje de corte de QF frente a los donantes, admisión centralizada (DEMRE). Cambio del puntaje del último seleccionado entre 2013 y 2019 sobre el conjunto balanceado de programas. El corte de QF sube mientras el de varias carreras comparables cae.](../output/figuras/demre_corte_qf_vs_donantes.png)

![**Figura AL6.** Cupos, demanda y matrícula de Química y Farmacia, 2007-2019. Vacantes ofrecidas y postulaciones de primera preferencia en el sistema centralizado (DEMRE, todos los programas), y matrícula de primer año de esas mismas universidades (Ministerio de Educación). La vertical marca la Ley 20.724. La serie incluye a las universidades que se incorporan al sistema centralizado durante el período (siete con la carrera en 2011, catorce en 2019). Antes de la reforma la oferta supera a la demanda (exceso de oferta, corte hundido); el balance se da vuelta en 2015 y después la demanda supera a la oferta (exceso de demanda, corte al alza).](../output/figuras/cupos_vs_preferencias_qf.png)

![**Figura AL7.** Cupos ofrecidos y demandados en QF, universidades que ya dictaban la carrera, 2007-2019 (DEMRE). Vacantes ofrecidas frente a postulaciones de primera preferencia, restringido a las siete universidades que dictan la carrera de forma continua en todo el período. Al fijar la capacidad instalada se aísla la demanda de la respuesta de oferta: los cupos permanecen cerca de 600 mientras la primera preferencia, tras tocar un piso en 2012-2014, sube 69% hacia 2019 y vuelve al nivel de 2007. La demanda de QF sigue una trayectoria en U, alta en 2007, mínima en torno a la reforma y creciente después.](../output/figuras/demre_cupos_ofrecidos_vs_demandados_incumbentes.png)

![**Figura AL8.** Descomposición del alza del puntaje de corte entre 2013 y 2019 en los diez programas de Química y Farmacia que ya estaban en el sistema centralizado en 2013, ordenados por su corte de 2013. Cada barra separa el alza en la parte que corresponde a la fila de postulantes (seleccionados y en lista de espera) y la que corresponde al cambio de cupos, con una descomposición de Shapley; el rombo es el alza total. En promedio, 43,5 puntos corresponden a la fila y 3,7 a los cupos.](../output/figuras/cadena_descomposicion_corte.png)

![**Figura AL9.** Primera preferencia de Química y Farmacia frente al resto del sistema centralizado, 2007-2019 (DEMRE). Índice 2012-2014 = 100. QF (rojo) suma las siete universidades que dictan la carrera en todo el período. La banda gris cubre del percentil 10 al 90 de los 440 programas presentes todo el período; la línea continua es su mediana y la discontinua, la mediana de los 116 que cayeron y se recuperaron al menos 20%. La vertical separa la admisión 2014, anterior a la ley, de la 2015.](../output/figuras/reversion_momento_qf_vs_programas.png)

![**Figura AL10.** Recuperación de la primera preferencia frente a la caída previa, carreras completas (DEMRE). Caída entre 2007-2008 y 2012-2014 y alza entre 2012-2014 y 2018-2019, en logaritmo. Cada punto es una carrera que suma sus universidades presentes todo el período (al menos cuatro); Química y Farmacia en rojo. La línea discontinua es la regla de reversión estimada en las otras 30 carreras y la banda gris su intervalo de confianza al 95%.](../output/figuras/reversion_magnitud_carreras.png)

## Referencias

24horas (2014). *Ranking: estas son las carreras universitarias con mayor empleabilidad*. 24horas.cl, 10 de noviembre de 2014.

Abadie, A., Diamond, A. y Hainmueller, J. (2010). Synthetic Control Methods for Comparative Case Studies: Estimating the Effect of California's Tobacco Control Program. *Journal of the American Statistical Association*, 105(490), 493–505.

Abadie, A., Diamond, A. y Hainmueller, J. (2015). Comparative Politics and the Synthetic Control Method. *American Journal of Political Science*, 59(2), 495–510.

Anderson, M. L. (2008). Multiple Inference and Gender Differences in the Effects of Early Intervention: A Reevaluation of the Abecedarian, Perry Preschool, and Early Training Projects. *Journal of the American Statistical Association*, 103(484), 1481–1495.

Biblioteca del Congreso Nacional de Chile (2014). *Historia de la Ley N° 20.724*. BCN.

BioBioChile (2013). *Ejecutivos aceptan clases de ética para evitar juicio en caso de colusión de farmacias*. BioBioChile, 8 de julio de 2013.

Cooperativa (2015). *Recoleta inauguró la primera farmacia municipal del país*. Cooperativa.cl, 15 de octubre de 2015.

Doudchenko, N. e Imbens, G. W. (2016). Balancing, Regression, Difference-In-Differences and Synthetic Control Methods: A Synthesis. NBER Working Paper 22791.

Emol (2013a). *Caso Farmacias: Corte revoca suspensión del procedimiento y ejecutivos deberán ir a juicio oral*. Emol.com, 30 de agosto de 2013.

Emol (2013b). *Datos clave para postular: mejores universidades, diferencias de arancel y carreras más y menos rentables*. Emol.com, 29 de noviembre de 2013.

Emol (2015). *Los requisitos que deben cumplir los municipios para abrir una "farmacia popular"*. Emol.com, 20 de noviembre de 2015.

Emol (2016). *Conoce las carreras universitarias donde es más rápido encontrar trabajo tras egresar*. Emol.com, 12 de diciembre de 2016.

Ferman, B. y Pinto, C. (2021). Synthetic Controls with Imperfect Pretreatment Fit. *Quantitative Economics*, 12(4), 1197–1221.

Google (2026). *Google Trends: interés de búsqueda en Chile, enero de 2009 a diciembre de 2019*. trends.google.com, consultado el 18 de septiembre de 2026.

Hagemann, A. (2025). Inference with a Single Treated Cluster. *The Review of Economic Studies*, 92(6), 3968–3994.

Internet Archive (2026). *Wayback Machine*. web.archive.org, consultado en septiembre de 2026.

Ministerio de Educación de Chile (2026). *Titulados de educación superior, 2007-2025*. Portal de Datos Abiertos, datosabiertos.mineduc.cl, versiones del 18 de julio de 2025 y del 17 de agosto de 2026.

Morris Peralta, A. (2025). *Evolución de la carrera de Química y Farmacia y la empleabilidad para la próxima década*. Informe, julio de 2025.

Senado de Chile (2013). *Los cambios que trae la ley de Fármacos*. Senado.cl, 28 de diciembre de 2013.

Shorrocks, A. F. (2013). Decomposition Procedures for Distributional Analysis: A Unified Framework Based on the Shapley Value. *The Journal of Economic Inequality*, 11(1), 99–126.

Sun, L., Ben-Michael, E. y Feller, A. (2025). Using Multiple Outcomes to Improve the Synthetic Control Method. *The Review of Economics and Statistics*, publicado en línea, doi:10.1162/rest_a_01592.

Superintendencia de Salud (2026). *Registro Nacional de Prestadores Individuales de Salud: químicos farmacéuticos inscritos, corte de junio de 2026*. Entregado por solicitud de acceso a la información pública (Ley N° 20.285), julio de 2026.

T13 (2015). *ISP revela que la falta más frecuente en farmacias, es la ausencia de químicos farmacéuticos*. T13.cl, 15 de julio de 2015.
