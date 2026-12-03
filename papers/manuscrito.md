---
title: |
  Del mesón a la matrícula: la transmisión de un mandato de dotación farmacéutica a la educación superior en Chile
author: |
  Diego Pakomio^[Facultad de Economía y Negocios, Universidad de Chile. Correo: dpakomio@fen.uchile.cl. Agradezco a Paola Bordón por sus comentarios a lo largo del trabajo. En la programación de los análisis, la revisión de consistencia y la edición del texto se usó un asistente de inteligencia artificial (Claude, de Anthropic). La pregunta, las decisiones de diseño y la interpretación de los resultados son responsabilidad del autor.]
date: |
  Versión preliminar, diciembre de 2026. Por favor no citar sin autorización del autor.
abstract: |
  La Ley 20.724 (2014) reformó la regulación farmacéutica chilena, y una de sus normas, el Art. 129 A del Código Sanitario, obliga a las farmacias a operar con un químico farmacéutico presente durante todo su horario. Este trabajo sigue la transmisión de la reforma hasta la educación superior como una cadena: hay más matrícula si las universidades abren programas, y los abren cuando los postulantes prefieren la carrera y el mercado contrata a sus titulados, lo que ocurre si la carrera paga mejor que las demás, como cuando la ley obliga a contratar con la oferta de profesionales fija. Con 2007-2014 como período previo común, cada eslabón se mide año a año con diferencias en diferencias sintéticas, frente a un pool de carreras fijado de antemano y frente a cincuenta carreras. En Química y Farmacia, el ingreso relativo de los recién titulados sube desde 2014, porque en pesos constantes se sostuvo mientras el de las demás carreras caía; la fracción de postulantes que la pone primera sube desde la admisión 2015, y los programas y la matrícula de primer año saltan en 2018-2019, tras tres años casi quietos, con la matrícula 42% sobre su contrafactual. Es la única carrera del pool primera o segunda en los cuatro eslabones, y la única de las cincuenta del universo entre las cinco primeras en los cuatro, con el ingreso anterior a la ley medido en 34 de ellas. La cadena no aparece con una ley fingida ni en dos carreras sin mandato que comparten sus postulantes.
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

**Palabras clave:** licencias ocupacionales, piso de demanda regulado, matrícula universitaria, inversión en capital humano, regulación farmacéutica, Chile.

**Códigos JEL:** J44, I23, J24, L51, K23.

```{=latex}
\newpage
```

## I. Introducción

En Chile, el 32,3% de los trabajadores declara que su ocupación exige una licencia otorgada por el Estado, más que el
28,0% de Estados Unidos y el valor más alto de las seis economías latinoamericanas medidas con el mismo instrumento
(Hartley y Kleiner, 2026). La economía ha estudiado esas licencias casi siempre como una barrera de entrada que eleva
el salario de quienes tienen la licencia al limitar su número. Una clase distinta de regulación opera por el margen
opuesto: exige la presencia o una dotación mínima de quienes tienen la licencia, como en la enfermería de hospitales y
hogares de ancianos (Cook, Gaynor, Stephens y Taylor, 2012; Matsudaira, 2014), y amplía así el conjunto de tareas que
la ley les reserva. Este trabajo sigue cómo un mandato de ese tipo se transmitió desde el mercado laboral hasta la
inversión educativa, con la entrada a la ocupación abierta.

El caso es el Art. 129 A del Código Sanitario chileno, introducido por la Ley 20.724 de 2014, que obliga a las farmacias a
operar con un químico farmacéutico (QF) presente durante todo su horario de funcionamiento, en lugar de las ocho horas que
exigía el reglamento de 1984. Sobre el parque de farmacias, la exigencia equivale como máximo a entre 2,6 y 3,7 cohortes
anuales de titulados, y fue vinculante desde el primer año: en 2014 el Instituto de Salud Pública prohibió funcionar a 51
farmacias de la Región Metropolitana. La transmisión se entiende mejor de atrás para adelante. Hay más matrícula de primer
año en una carrera si las universidades abren programas, y los abren cuando reciben dos señales de que la carrera vale más:
postulantes que la prefieren y un mercado de trabajo que contrata a sus titulados. Los postulantes la prefieren si se vuelve
más atractiva, y se vuelve más atractiva si paga mejor que las alternativas al titularse. Paga mejor si sube la demanda por quienes tienen el
título mientras su número está fijo, y eso es lo que hizo la ley: obligó a las farmacias a contratar químicos farmacéuticos
cuando la oferta de profesionales formados en el país solo crecía con los titulados de una carrera de cinco años o más. Cada
flecha toma tiempo; en el sistema chileno, las universidades abren programas unos cuatro años después de que sube la
demanda por una carrera.

La ley se publicó en febrero de 2014, con la admisión de ese año ya cerrada, y la primera cohorte que pudo responder a
ella es la de la admisión 2015. Cada eslabón se mide año a año desde esa fecha, con 2007-2014 como período previo común,
frente a las diecisiete carreras de un pool fijado de antemano y frente a las cincuenta carreras con presencia sostenida
en la admisión centralizada. Los eslabones con series anuales se estiman con diferencias en diferencias sintéticas
(SDID; Arkhangelsky et al., 2021), que comparan la trayectoria de la carrera con una combinación de las demás
que reproduce su pasado; el supuesto es que, sin la ley, Química y Farmacia habría seguido a esa combinación. Lo que pone
a prueba la transmisión es el calendario del marco: el ingreso relativo de los recién titulados puede moverse desde los
ingresos de 2014, la demanda desde la admisión 2015, y los programas y la matrícula, por el tiempo que toma abrir un
programa, en 2018-2019, después de tres años en que la matrícula apenas se aparta de su trayectoria. La cadena se cumple
si la carrera se separa de las demás en todos los eslabones, cada uno en su ventana, una prueba de intersección-unión
cuyo p es el del eslabón más débil (Berger, 1982).

Química y Farmacia queda primera en tres eslabones y segunda en el cuarto frente a las carreras del pool. El ingreso de
sus recién titulados venía cayendo y pasa de 1,28 a 1,52 veces la mediana de las demás carreras, el mayor aumento del
pool; en pesos constantes, ese ingreso se mantiene mientras el de las demás carreras cae 14%. Desde la admisión 2015,
entre quienes incluyen la carrera en su lista, la fracción que la pone primera queda 5,75 puntos sobre su contrafactual.
Sus programas y su matrícula de primer año casi no se apartan de su trayectoria en 2015-2017 y saltan en 2018-2019,
cuando entran los programas decididos frente a esa demanda: en esos dos años la carrera tiene 47% más programas que su
contrafactual, segunda detrás de Obstetricia, y 42% más matrícula, la primera de dieciocho, con 854 estudiantes de primer
año por sobre el contrafactual. Ninguna de las diecisiete carreras de control queda primera o segunda en los cuatro
eslabones, y el p de la cadena es 0,111. Frente a las cincuenta del universo, Química y Farmacia es la única que queda
entre las cinco primeras en los cuatro: segunda en demanda, cuarta en programas y en matrícula, y tercera en el
ingreso, entre las 34 carreras en que se mide; Ingeniería en Control de Gestión queda entre las tres primeras
en los otros tres, pero no está entre las 34 del ingreso y su ajuste previo es de los peores de las
cincuenta. La cadena no aparece con la ley fingida en
2009 o en 2010 ni en Bioquímica y Química, que comparten postulantes con Química y Farmacia.

Sacando una carrera de comparación a la vez, Química y Farmacia queda primera o segunda en cada eslabón en las diecisiete
versiones, y la cadena se cumple en catorce; en las otras tres falla por el ajuste previo de la matrícula, undécimo de
dieciocho en la versión principal. El lugar de la carrera depende también de cómo trate el estimador los años previos.
Química y Farmacia era, antes de la ley, la carrera más chica del pool y casi no crecía, mientras Terapia Ocupacional y
Obstetricia tenían el mayor crecimiento previo del pool. Con un control sintético que no pondera los años previos, esas
dos carreras quedan delante de Química y Farmacia en programas y la cadena no se cumple.

La lógica de las licencias que restringen la entrada la documentan Kleiner y Krueger (2013) y Kleiner y Soltas (2023),
y es el terreno donde se dirime el contraste entre la teoría del interés público y la de la captura regulatoria
(Stigler, 1971). El Art. 129 A opera por el canal contrario: amplía las tareas reservadas a quien ya tiene la licencia.
Que mover ese límite cambia los precios está documentado en el sentido inverso, porque reservar a los médicos la
prescripción de ciertos medicamentos reduce el salario de las enfermeras practicantes y encarece entre 3% y 16% una
consulta pediátrica de rutina (Kleiner, Marier, Park y Wing, 2016). En la misma literatura de ámbito de práctica, dar
independencia a las enfermeras practicantes aumenta los controles de rutina y reduce las visitas a urgencias (Traczynski y
Udalova, 2018), y quitar las barreras a las matronas baja las tasas de parto inducido y de cesárea sin cambiar la salud
de los recién nacidos (Markowitz, Adams, Lewitt y Dunlop, 2017). Los mandatos de dotación se han estudiado desde la
firma regulada: la ley de dotación de enfermeras de California elevó el empleo de enfermeras (Cook, Gaynor, Stephens y
Taylor, 2012; Raja, 2023) y una exigencia de dotación mínima en hogares de ancianos aumentó las horas de personal
alrededor de 10% (Matsudaira, 2014). Del otro lado, los retornos difieren mucho entre campos de estudio y los
estudiantes eligen en parte según su ventaja comparativa (Kirkebøen, Leuven y Mogstad, 2016), y la elección responde a
los ingresos esperados, con una elasticidad pequeña (Beffy, Fougère y Maurel, 2012), y a shocks de demanda laboral
(Acton, 2021; Blom, Cadena y Keys, 2021). Las universidades más expuestas a un auge sectorial reorientan sus títulos
hacia los sectores afectados (Weinstein, 2022), y en Colombia las instituciones abren programas técnicos cortos en
respuesta a la demanda laboral local (Carranza, Ferreyra y Gazmuri, 2023). En Chile la carrera se elige al postular,
junto con la institución y antes de conocer el propio ajuste con ella (Bordón y Fu, 2015), y el retorno de un título
depende de qué carrera y en qué institución se estudia (Rodríguez, Urzúa y Reyes, 2016; Hastings, Neilson y Zimmerman,
2013). La
expansión de la carrera ya fue descrita por el gremio de la profesión (Morris Peralta, 2025); lo que se agrega acá es
el contrafactual que la separa de la del resto del sistema y la secuencia que la conecta con el mandato.

El aporte principal es mostrar, con una misma fecha y un mismo período previo para todos los eslabones, que después de un
mandato de dotación sobre una ocupación licenciada el mercado de trabajo y la inversión educativa se movieron en la
secuencia que predice la transmisión del shock, por el canal opuesto al de las licencias que restringen la entrada, donde el premio queda en
quienes ya tienen el título. Con una sola carrera tratada, un efecto aislado sobre la matrícula admite muchas
explicaciones, y una cadena de movimientos con su orden y sus fechas, en la misma carrera y en ninguna otra, admite muy
pocas; es la recomendación de hacer elaboradas las teorías causales en los estudios observacionales (Rosenbaum, 2002).
Chile permite probarla: la admisión centralizada registra las listas completas de postulación, que miden la demanda
antes de que se resuelva en matrícula; el registro de matrícula identifica cada programa por institución y región, y el
salario de contratación se reconstruye con ingresos administrativos por carrera recuperados para el período anterior a
la reforma, en el pool y en 34 de las cincuenta carreras del universo.

Con una sola carrera tratada, la inferencia descansa en el lugar de Química y Farmacia entre las carreras de control, y
el p más bajo posible es 1/18 por eslabón. La fecha común, el período previo, las ventanas y las medidas de la oferta y
la demanda se fijaron conociendo otras versiones del resultado, que el apéndice reúne; la registrada antes de estimar,
con la ley en 2014, deja la matrícula segunda de dieciocho (+0,239 log puntos), y si cada carrera de control elige su
ventana en cada eslabón, ninguna iguala la cadena de Química y Farmacia (p afinado de 1/18). La cadena muestra que los eslabones se
movieron en sus ventanas en esta carrera y no en las demás, pero no separa si los postulantes
respondieron al ingreso del primer año o a otras señales del mismo shock, ni cuál de las dos señales pesó más en las
universidades. La Ley 20.724 fue, además, un paquete regulatorio, y en el período ocurrieron otros episodios, de modo
que lo que el contrafactual aísla es el efecto conjunto de lo que alcanzó a esta carrera y dejó fuera a las
comparables. El mandato es el primero de esos episodios y el que aporta más de la mitad de la demanda nueva de químicos
farmacéuticos (Sección VII.A): rige desde febrero de 2014 y se fiscaliza desde ese mismo año, antes de que la demanda
estudiantil se mueva en la admisión 2015.

La Sección II describe la ley; la Sección III presenta el marco que ordena la transmisión y su calendario; la Sección IV,
los datos; la Sección V, la estrategia empírica; la Sección VI, la cadena; la Sección VII enfrenta cada eslabón con su
explicación rival, y la Sección VIII concluye.

## II. Antecedentes institucionales

En Chile, la venta al público de medicamentos está reservada a farmacias bajo dirección
técnica de un químico farmacéutico (QF). Hasta 2014 ese cargo se cumplía a tiempo parcial.
El Reglamento de Farmacias (D.S. N°466; Ministerio de Salud de Chile, 1984) exigía al
director técnico al menos ocho horas diarias en sus artículos 23 y 24, según lo declaró el
propio Ministerio de Salud ante la Comisión de Salud del Senado (Biblioteca del Congreso
Nacional de Chile, 2014, p. 76; en adelante, Historia de la Ley). La Ley N°20.724 (Congreso
Nacional de Chile, 2014) reemplazó ese estándar. Su Art. 129 A del Código Sanitario dispone
que las farmacias "serán dirigidas técnicamente por un químico farmacéutico, que deberá
estar presente durante todo el horario de funcionamiento del establecimiento" (Historia de
la Ley, p. 295). La dirección técnica deja de ser un requisito parcial y pasa a ser un piso
de demanda continuo: cada local abierto necesita un QF presente en todo momento de atención.

El mismo reglamento regula al personal que trabaja con el químico farmacéutico. El auxiliar de farmacia se desempeña "bajo
la supervisión del Director Técnico" (D.S. N°466, art. 28, en su texto vigente desde 2013), y quien tiene el título de
técnico en farmacia de nivel superior puede desempeñarse como práctico de farmacia (art. 66), la figura que responde de un
almacén farmacéutico, el local que vende un petitorio restringido de medicamentos sin director técnico. El Art. 129 A no
tocó ninguna de esas figuras, y por eso el técnico en farmacia sirve de término de comparación en la Sección VII: trabaja
para los mismos empleadores, y el mandato no le exige nada nuevo.

La ley no nació con esa redacción. La moción original (Boletín N°6.037-11, senadores Alvear y Ruiz-Esquide) pedía "un
farmacéutico o químico farmacéutico adicional por cada 500 atenciones de farmacia diarias" (Historia de la Ley, p. 14).
La Comisión de Salud del Senado descartó ese criterio en su Primer Informe: el Ministerio de Salud objetó que atar la
exigencia al número de boletas generaría "inestabilidad laboral" y permitiría eludir la norma (p. 76), y el senador
Arancibia propuso reemplazarlo por la obligación del QF de "permanecer en el mesón" (p. 76). El Ejecutivo redactó el
texto final y dejó dicho que no buscaba "obligar a todas las farmacias a contar con un número determinado de
profesionales" (p. 78). El motivo que se declaró en el trámite fue la estabilidad del empleo profesional, un canal de
demanda de trabajo, el mismo mecanismo que este trabajo pone a prueba.

La Ley 20.724 fue, sin embargo, un paquete amplio. Además del piso de demanda introdujo bioequivalencia, sustitución de
genéricos y transparencia de precios, en respuesta al caso de colusión de las cadenas farmacéuticas, por el que
Cruz Verde y Salcobrand fueron condenadas en 2012 por coludirse para alzar los precios de al menos 206 medicamentos entre
diciembre de 2007 y marzo de 2008 (Tribunal de Defensa de la Libre Competencia, 2012). Una de sus
normas prohibió los incentivos económicos que se pagaban a quienes dispensan medicamentos por privilegiar determinados
productos, y obligó a los empleadores a convertirlos en otras remuneraciones variables sin disminuir su monto (Historia de
la Ley, pp. 1072-1073 y 1088-1089); el apéndice en línea muestra por qué esa conversión no explica el alza relativa del ingreso al primer
año. Lo que el diseño identifica es el efecto conjunto del paquete sobre la carrera, y la Sección VIII vuelve sobre eso.

## III. Marco conceptual

La reforma actúa sobre dos mercados conectados. En el de trabajo, el mandato obliga a cada farmacia a contratar horas de
químico farmacéutico que antes no necesitaba; en el de educación superior, la carrera que habilita para esas horas cambia de
valor para quien decide qué estudiar. Entre la ley y la matrícula hay cuatro eslabones observables: el salario de
contratación, la demanda por estudiar la carrera, la oferta de programas y la matrícula de primer año. A diferencia de una
licencia que restringe la entrada, aquí nada limita la formación de nuevos profesionales, de modo que el premio que crea el
mandato atrae entrada y, con el rezago de la formación, tiende a disiparse.

**Demanda de trabajo mandatada.** Sea $H_j$ el número de horas semanales que funciona la farmacia $j$ y $\underline{h}$ la
cobertura semanal que exigía el reglamento de 1984 en sus artículos 23 y 24, ocho horas por cada día de funcionamiento. El
Art. 129 A eleva las horas de químico farmacéutico que la farmacia debe cubrir desde $\underline{h}$ hasta $H_j$. Medido en
profesionales a jornada completa de 45 horas, el aumento de la demanda de trabajo es

$$\Delta L = \frac{1}{45}\sum_{j} \max\{H_j - \underline{h},\; 0\}. \tag{1}$$

La expresión es un techo. La farmacia puede absorber parte de la exigencia acortando su horario, reorganizando turnos o
cerrando, y cada uno de esos márgenes reduce $\Delta L$. Lo que el mandato no permite es atender sin el profesional presente.

**Oferta de trabajo en el corto plazo.** El número de químicos farmacéuticos que pueden ejercer crece solo con los
titulados de la carrera, que llegan con el rezago de una formación de cinco años formales y más en la práctica, de modo
que frente al mandato la oferta queda prácticamente fija.^[La entrada de profesionales con título extranjero cambia eso
desde 2018. En el registro de prestadores individuales de la Superintendencia de Salud, los químicos farmacéuticos con título
extranjero inscritos pasan de 598 (6,3% de los inscritos) en julio de 2018 a 1.977 (12,8%) en febrero de 2025
(Superintendencia de Salud, 2026); como el registro es de 2026 y no trae a quienes salieron de él antes, son un piso. Hacia
adelante, esa entrada debería acelerar la disipación del premio que el marco anticipa.] Si además casi todos los
titulados ya trabajan, el ajuste recae en lo que se paga: la remuneración de las contrataciones nuevas, que son las que
el mandato obliga a hacer, sube frente a la que habría sin el mandato, mientras la empleabilidad, cerca de su techo,
tiene poco margen para moverse. Es la dinámica de rezago entre el salario de contratación y la oferta de nuevos
profesionales que Freeman (1976) documentó para la ingeniería y Ryoo y Rosen (2004) formalizaron.

**Retorno esperado del título.** Para quien elige carrera, el valor de estudiar Química y Farmacia depende de la
probabilidad de estar empleado tras titularse y del ingreso que obtendrá, netos del costo de estudiar. Los estudiantes
ajustan esa decisión al actualizar sus creencias sobre los ingresos del campo (Wiswall y Zafar, 2015; Altonji, Arcidiacono y
Maurel, 2016), y la elección agregada sigue a los salarios de la ocupación de destino (Long, Goldhaber y Huntington-Klein,
2015), más cuando el vínculo entre carrera y ocupación es estrecho, como acá. En Chile, entregar a los postulantes
información de ingresos y costos por carrera e institución redujo la demanda de los estudiantes de menores ingresos por
programas de bajo retorno (Hastings, Neilson y Zimmerman, 2015). El postulante no necesita conocer la ley: basta con que las
señales del mercado de trabajo recojan el cambio, y las estadísticas oficiales son la más tardía de esas señales.

**Demanda estudiantil y cupos.** La matrícula de primer año de un programa $p$ en el año $t$ es el menor valor entre los
postulantes dispuestos a matricularse en él, $D_{pt}$, que crece con el retorno esperado, y los cupos que ofrece, $K_{pt}$:

$$M_{pt} = \min\{D_{pt},\; K_{pt}\}. \tag{2}$$

En un sistema de admisión con listas ordenadas, $D_{pt}$ depende también del lugar que cada postulante le da al
programa: quien lo pone primero queda en él si alcanza su corte, y quien lo pone más abajo, solo si no alcanza los que
prefiere. Una fracción mayor de postulantes que pone la carrera primera es así una $D_{pt}$ mayor, aunque no cambie
cuántos la listan. Por la ecuación (2), en los programas selectivos, donde el cupo es vinculante y queda acotado por su
planta docente y sus campos clínicos, una demanda mayor sube su corte y no su matrícula (apéndice en línea). La
matrícula de la carrera crece cuando se abren programas y sedes nuevas, sobre todo de baja selectividad, y las
universidades los abren cuando ven a la vez a los postulantes que prefieren la carrera y un mercado de trabajo que
contrata a sus titulados, dos señales del mismo shock.

**Implicaciones y calendario.** Frente a carreras comparables, el marco predice que sube primero el salario de
contratación relativo de la ocupación, mientras su empleabilidad sube poco; después, la demanda por estudiar la
carrera, que supera los cupos antes de que la oferta se expanda; luego los programas, y con ellos la matrícula. Cada
eslabón necesita que el anterior ya haya ocurrido, y por eso tiene fecha. El ingreso de los recién titulados puede
moverse desde el primer año de vigencia; la demanda, desde la primera admisión cuya postulación se abre después de la
ley; la oferta, cuando entran en operación los programas que se deciden frente a esa demanda y al mercado de trabajo,
varios años después; y la matrícula de primer año sigue a la oferta, porque en los programas selectivos el cupo no se
mueve. Entre el alza de la demanda y la de la oferta hay así años en que la cadena se arma y la matrícula apenas se
aparta de su trayectoria. Las Secciones V y VI miden cada eslabón año a año desde la ley y comparan su separación con
la ventana que predice este calendario, y la Sección VII enfrenta cada uno con su explicación rival.

## IV. Datos

**Fuente.** Se usan los registros administrativos de Matrícula de Educación Superior del Ministerio de Educación (MINEDUC / SIES), años 2007-2025 (Ministerio de Educación de Chile, 2025b), a nivel de estudiante-programa-año.^[Los microdatos de matrícula y de titulados provienen del portal de Datos Abiertos de MINEDUC (Ministerio de Educación de Chile, 2025b, 2026a) y los de admisión centralizada, del DEMRE (DEMRE, 2026), todos de acceso público. Las vacantes de todas las instituciones provienen de las bases de oferta académica del SIES (SIES, 2025). Los ingresos por carrera provienen de las bases de Estadísticas por Carrera de mifuturo.cl (Ministerio de Educación de Chile, 2025a, 2026c), de dos informes del SIES (SIES, 2016a, 2016b) y de capturas del Internet Archive de mifuturo.cl y futurolaboral.cl (Ministerio de Educación de Chile, 2010a, 2010b, 2015; Internet Archive, 2026). Las búsquedas provienen de Google Trends (Google, 2026) y las notas de prensa de 2013 a 2016, de copias del mismo archivo. La construcción completa de la muestra y el análisis son reproducibles y están disponibles a solicitud del autor, junto con la regla de glosas, el pool de comparación y los criterios de lectura de las pruebas, cada uno en un documento fechado.] Es un censo del sistema de educación superior, que permite identificar la carrera de Química y Farmacia en cada programa y año. La matrícula de primer año, el último eslabón, cuenta a los estudiantes de pregrado profesional cuyo año de ingreso a la carrera coincide con el del registro, con una regla de glosas que se aplica por igual a todas las carreras;^[El registro nombra a una misma carrera con varias glosas entre universidades y años. La Universidad de Chile cambió la de Química y Farmacia de "…, LICENCIATURA EN FARMACIA" (hasta 2013) a "QUIMICA Y FARMACIA" (desde 2014), y un filtro de coincidencia exacta de nombre habría registrado un salto espurio de nivel en el borde del tratamiento. La misma "cola LICENCIATURA", presente solo hasta 2013, existe en varias carreras del pool, y por eso la regla se aplica a todas. El informe gremial de julio de 2025 (Morris Peralta, 2025) reproduce ese error: sus cifras de matrícula anteriores a 2014 coinciden con las que entrega un filtro exacto de nombre, esto es, sin los estudiantes de la Universidad de Chile.] el embudo de la muestra está en el apéndice. Con la misma regla se cuentan los programas de cada carrera, definidos en la Sección V.

**Ingresos por carrera.** Lo que paga el título se mide con los ingresos por carrera genérica que publica el SIES a
partir del cruce de sus registros de titulados con las declaraciones de renta ante el Servicio de Impuestos Internos:
el ingreso bruto mensual promedio de los titulados universitarios al primer año desde la titulación, calculado sobre
tres cohortes. Las ediciones publicadas como bases oficiales desde 2017-2018 cubren ingresos de 2014-2016 en adelante
(Ministerio de Educación de Chile, 2025a). La edición 2015-2016, con ingresos de 2012-2014, no está publicada como
base; se reconstruye con dos informes del SIES de 2016 (SIES, 2016a, 2016b), que imprimen los montos de doce carreras
del pool, y con las fichas por carrera del portal de esa edición (Ministerio de Educación de Chile, 2015) conservadas
en el Internet Archive (Internet Archive, 2026), para las cinco restantes. Ambas fuentes coinciden al peso donde se
superponen, y también con las cifras que la prensa publicó en texto para trece de las diecisiete carreras (BioBioChile,
2015). El punto de Química y Farmacia sale del informe de salud, y con las doce carreras de los informes solas, una
sola fuente, su ingreso al primer año queda primero en la medida de la Sección VI (+0,200). Las mismas dos fuentes dan
ese punto para 34 de las cincuenta carreras del universo; las dieciséis restantes, sobre todo ingenierías, no aparecen
en los informes ni en las fichas conservadas. El ingreso al cuarto año de titulación se publica por programa, en
tramos, en el Buscador de Empleabilidad e Ingresos del mismo portal, con ediciones desde ingresos de 2009-2011
(Ministerio de Educación de Chile, 2013, 2025c), y las mismas bases publican desde 2017-2018 el ingreso al primer año
de Técnico en Farmacia. Como cada edición expresa los montos en pesos de su propio año, las comparaciones se hacen
dentro de una edición y en términos relativos, salvo en la Sección VII, que lleva el ingreso de las cuatro ediciones a
pesos de un mismo mes con el índice de precios al consumidor (Instituto Nacional de Estadísticas, 2026). Las bases
oficiales de las ediciones 2012-2013 a 2016-2017, obtenidas por Ley de Transparencia (Ministerio de Educación de Chile,
2026c), coinciden con la reconstrucción de la edición 2015-2016, con diferencias de hasta medio peso, y se usan aquí
solo en la Figura 1, para los puntos con ingresos de 2009-2011 a 2011-2013 y de 2013-2015. El punto de 2006-2009 y la reconstrucción del cuarto
año se describen en el apéndice.

**Admisión centralizada y oferta.** La demanda por estudiar la carrera se observa en las bases del sistema centralizado de
admisión para las admisiones 2007 a 2019 (DEMRE, 2026). Cada postulante ordena hasta ocho programas hasta 2011 y hasta diez
desde 2012, y la base registra el puntaje ponderado de cada postulación y su estado final, seleccionado o en lista de espera.
Para cada programa y año se conocen así la fila de postulantes, los cupos y el puntaje del último seleccionado. Un
identificador anónimo une esas listas con la ficha de inscripción, que desde la admisión 2008 informa el tramo de ingreso
bruto familiar del postulante y la dependencia de su colegio. Las vacantes de todas las instituciones, también las de las
que no seleccionan por ese sistema, provienen de las bases de oferta académica del SIES para 2010 a 2019 (SIES, 2025).

**Estadística descriptiva.** El Cuadro A1 del apéndice lista las dieciocho carreras del pool, con
su matrícula de 2013 y 2019. Química y Farmacia es la más pequeña: 792 matriculados de primer año en 2013, frente a 1.337 de
Obstetricia, la siguiente. La Figura 1 sigue a la carrera de 2007 a 2026. Su matrícula es plana antes de la reforma (687 en
2007, 735 en 2012, 792 en 2013) y crece después: 1.539 en 2019, 2.946 en 2025 y 3.831 en 2026, mientras sus programas pasan
de doce en 2013 a veinte en 2019 y 35 en 2026. Las aperturas llegan en dos olas. En la primera, de 2016 a 2019, crecen sobre
todo las universidades privadas fuera del Consejo de Rectores, cuya matrícula de primer año en la carrera pasa de 231 en
2013 a 774 en 2019; la segunda, desde 2023, la encabezan las universidades estatales del Consejo de Rectores, que pasan de
382 estudiantes en 2019 a 1.084 en 2026. El análisis termina en 2019, antes de la pandemia y de la segunda ola. El ingreso relativo de los
recién titulados también sigue subiendo después de 2019, hasta 1,70 veces la mediana del pool en la edición 2025-2026;
esas ediciones incluyen los años de la pandemia y no entran en la inferencia. Para dar una
escala, en 2026 la matrícula de primer año de la carrera es casi cinco veces la de 2013, y la de la carrera mediana del pool,
un tercio más (Figura A1).^[Las series posteriores a 2019 provienen de los mismos registros del Ministerio de Educación hasta 2025 (Ministerio de Educación de Chile, 2025b), de la base de matrícula por programa de 2026 (Ministerio de Educación de Chile, 2026b), de las bases de oferta académica del SIES hasta 2025 (SIES, 2025), de la base INDICES para las vacantes de 2026 (Consejo Nacional de Educación, 2026), que coincide con la del SIES en 2021-2025, y de las bases de postulación del DEMRE hasta la admisión 2025 (DEMRE, 2026) y de la admisión 2026 (Ministerio de Educación de Chile, 2026d). Desde la admisión 2023, primera de la nueva prueba de acceso, las listas de postulación admiten veinte opciones; la fracción en primera preferencia usa siempre las ocho primeras.]

```{=latex}
\makeatletter\renewcommand\fps@figure{p}\makeatother
```

![**Figura 1.** Química y Farmacia, 2007-2026. Matrícula de primer año, total y por tipo de universidad; programas (carrera dictada por una institución en una región, con al menos cinco estudiantes de primer año) e instituciones; vacantes de toda la carrera; porcentaje que la pone en primera preferencia entre quienes la incluyen en su lista, en las siete universidades que la dictan desde 2007; ingreso al primer año de titulación dividido por la mediana de las demás carreras del pool en cada edición, según el año central de los ingresos que promedia (cada punto abarca tres años, de modo que los de 2013 y 2014 ya incluyen ingresos de 2014; el último es el de 2022-2024, y el círculo, el de 2006-2009, viene de otra fuente); y titulados, hasta 2025. Líneas verticales: la ley, entre las admisiones 2014 y 2015 (guiones); el inicio de la gratuidad, en la admisión 2016, y el Decreto N°17, antes de la admisión 2018 (puntos); y el fin del período del análisis, en 2019 (continua). Franjas: la pandemia (2020-2021) y la segunda ola de aperturas (2023-2026). Los círculos de 2026 marcan un cambio de fuente: la matrícula y los programas vienen de la base de matrícula por programa; las vacantes, de la base INDICES del Consejo Nacional de Educación, y el porcentaje en primera preferencia, de las bases de postulación de la admisión 2026.](../output/figuras/evolucion_qf_2007_2026.png){width=83%}

```{=latex}
\makeatletter\renewcommand\fps@figure{tb}\makeatother
```

## V. Estrategia empírica

Se estima la cadena completa: para cada eslabón, cuánto se apartó Química y Farmacia de su contrafactual en cada año desde
la ley, y si la carrera se separa de las demás en todos los eslabones en la ventana que predice la Sección III. Hay una sola
carrera tratada, y esa estructura fija la elección del estimador y, sobre todo, la de la inferencia.

**Fecha, período previo y ventanas.** La ley se publicó el 14 de febrero de 2014, con la admisión de ese año ya cerrada, de
modo que la primera cohorte que pudo responder a ella es la de la admisión 2015. Todas las series anuales se comparan con
un mismo período previo, 2007-2014, y la brecha de Química y Farmacia con su contrafactual se estima para cada año desde
2015. Lo que distingue a cada eslabón es la ventana en que el marco predice que se mueve. El ingreso de los recién
titulados puede moverse desde los ingresos de 2014, y se mide con el ingreso al primer año de titulación relativo a la
mediana de las demás carreras, como su cambio en logaritmo entre la edición que cubre los ingresos de 2012-2014 y las tres
que cubren los de 2014 a 2019 (Sección IV). La demanda puede moverse desde la admisión 2015, y su medida es la fracción en
primera preferencia: entre quienes incluyen la carrera entre las ocho primeras opciones de su lista de postulación, la
fracción que la pone primera; se cuentan ocho opciones en todos los años porque desde 2012 las listas admiten diez. Un
programa es una carrera dictada por una institución en una región, y se cuenta como activo si recibe al menos cinco
estudiantes de primer año; una sede nueva en otra región es, así, un programa nuevo. Abrir uno toma tiempo. Tiene que
figurar en la oferta preliminar del sistema de admisión en junio del año anterior a recibir estudiantes, y en las otras 49
carreras del universo que se describe más abajo el número de programas sigue a la demanda con unos cuatro años de
rezago.^[En una regresión del logaritmo del número de programas sobre los rezagos de la fracción en primera preferencia, con efectos fijos de carrera y de año, estimada en 2011-2019 con las 49 carreras del universo distintas de Química y Farmacia, el coeficiente del cuarto rezago es 0,0105 (p = 0,011, con errores agrupados por carrera) y los de los tres primeros no se distinguen de cero.] De las dos señales que reciben las universidades, solo la de los
postulantes tiene una serie anual por carrera desde antes de la ley, y por eso es la que fecha la ventana de la oferta:
los programas que reciben estudiantes en 2018 se decidieron frente a la demanda de las admisiones 2015 y 2016, y la
ventana de los programas y de la matrícula es 2018-2019. En 2015-2017, aunque ya son años posteriores a la ley, el marco
predice una matrícula que apenas se aparta de su trayectoria: la demanda había subido y los programas nuevos se estaban
decidiendo, pero todavía no recibían estudiantes. Las aperturas de La Frontera (2016) y de la Bernardo O'Higgins (2017)
caen en esos años y cuentan en el período posterior. El período termina en 2019, como lo fijó el análisis registrado
antes de estimar, para dejar fuera la pandemia, desde 2020, y la segunda ola de aperturas (Sección IV).

La fecha común, el período previo y las ventanas se fijaron conociendo los resultados de otras versiones, que el Cuadro A2
resume. El análisis registrado antes de estimar fechaba la ley en 2014 para la matrícula, con 2014 en el período
posterior: el efecto de 2014-2019 es +0,239 log puntos, segundo de dieciocho. Al fijar este diseño ya se sabía que la
matrícula casi no se apartaba de su contrafactual en 2015-2017 y que la cadena se cumplía midiendo cada eslabón desde su
propia fecha, una versión que ajusta el contrafactual de programas y matrícula con años posteriores a la ley. La oferta
se había medido primero como número de instituciones, que no ve las sedes nuevas. La medida de la demanda es una de seis
sobre la conducta de postulación que se compararon primero con una prueba de promedios, en la que ninguna separaba a
Química y Farmacia, y el SDID, que descuenta las tendencias previas de las demás carreras, se aplicó después; si las seis
fueran independientes, la probabilidad de que alguna quedara primera de dieciocho por azar sería 0,29. La Sección VI
aplica el mismo diseño donde la cadena no debería aparecer: una ley fingida antes de 2014 y dos carreras sin mandato que
comparten postulantes con Química y Farmacia.

El puntaje de corte no entra como eslabón. Lo fija la competencia entre postulantes por cupos dados, y frente a las demás
carreras el de QF se separa recién desde la admisión 2017: exigido como quinto eslabón desde 2015, queda quinto de
dieciocho (+13,0 puntos). Dentro de la carrera es evidencia de la demanda: con los cupos fijos, el alza de la fila de
postulantes sube el corte (Sección VII.D).

**Comparación.** Las diecisiete carreras de control del pool se fijaron antes de estimar y no se modificaron después. Son
carreras profesionales universitarias con matrícula en todo el período, en tres grupos: cinco profesiones tradicionales
(Derecho, Ingeniería Comercial, Ingeniería Civil Industrial, Medicina y Odontología); ocho de salud y ciencias cuya oferta
de formación, como la de Química y Farmacia, puede ampliarse con la entrada de nuevas universidades (Enfermería,
Fonoaudiología, Kinesiología, Medicina Veterinaria, Nutrición y Dietética, Obstetricia y Puericultura, Tecnología Médica y
Terapia Ocupacional); y cuatro profesiones de oferta también elástica (Arquitectura, Contador Auditor, Ingeniería en
Construcción y Psicología). Quedan fuera las pedagogías, cuyos requisitos de ingreso cambió la Ley 20.903 desde 2017
(Congreso Nacional de Chile, 2016), y los sustitutos cercanos de Química y Farmacia, como Bioquímica y Química: si la
reforma desvió postulantes desde ellas, su caída inflaría el efecto medido. Esas dos carreras sirven, en cambio, como
controles negativos. La misma regla de glosas se aplica a todas las carreras (Sección IV).

La segunda comparación es más amplia. Reúne las cincuenta carreras genéricas de la clasificación del MINEDUC con al menos
tres universidades en el sistema centralizado de admisión en los trece años de 2007 a 2019, entre ellas Química y Farmacia.
El ingreso al primer año antes de la ley se reconstruye para 34 de ellas con las mismas fuentes que en el pool (Sección
IV); las dieciséis restantes siguen como donantes y placebos en los otros eslabones, pero no pueden completar la cadena.

**Estimador.** Los tres eslabones con series anuales se estiman con el SDID de Arkhangelsky et al. (2021), diseñado para
pocas unidades tratadas y un pool de donantes. Para el eslabón $k$ resuelve

$$(\hat\tau_k, \hat\mu, \hat\alpha, \hat\beta) = \arg\min_{\tau,\mu,\alpha,\beta} \sum_{c}\sum_{t} \bigl(Y^k_{ct} - \mu - \alpha_c - \beta_t - W^k_{ct}\,\tau\bigr)^2 \,\hat\omega_c\,\hat\lambda_t,$$

donde $Y^k_{ct}$ es la serie del eslabón para la carrera $c$ en el año $t$ (la fracción en primera preferencia en puntos, o el logaritmo del número de
programas o de la matrícula de primer año) y $W^k_{ct}$ vale uno para Química y Farmacia desde 2015. Los pesos de unidad
$\hat\omega_c$ eligen la combinación de donantes cuya trayectoria de 2007-2014 sigue a la de QF, y los de tiempo
$\hat\lambda_t$, los años previos que mejor representan al período posterior. En los tres eslabones ese peso cae casi entero
en 2014 (Cuadro A1), de modo que el contrafactual se ancla en el último año previo; con pesos de tiempo uniformes, en el
control sintético con intercepto de la Sección VI, la matrícula de QF sigue primera y sus programas quedan terceros. La brecha de cada año es la diferencia entre
QF y su sintético, y el efecto de cada eslabón, el promedio de sus brechas en la ventana del eslabón: 2015-2019 en la
demanda y 2018-2019 en programas y matrícula. El ingreso, que solo se observa en una edición previa y tres posteriores,
entra con su cambio.

La elección responde a cómo era Química y Farmacia antes de la ley. Era la carrera más chica del pool desde 2010 y casi no
crecía: su matrícula de primer año pasó de 687 estudiantes en 2007 a 868 en 2014, con la décima pendiente de dieciocho, sus
programas de nueve a doce, y su fracción en primera preferencia se movió 1,6 puntos. En esos años Terapia Ocupacional pasó de
567 a 2.163 estudiantes y de diez a 35 programas, y Obstetricia de 577 a 1.320 estudiantes y de nueve a diecisiete programas;
son las dos de mayor crecimiento previo del pool, y su fracción en primera preferencia subió unos diez puntos antes de la
ley. Diferencias en diferencias supone que, sin la ley, QF habría seguido el promedio simple de los controles, un supuesto
que con estas trayectorias falla antes de empezar. El SDID reemplaza ese promedio por una combinación que reproduce la
trayectoria previa de QF, y con el efecto fijo de carrera admite que difiera de ella en nivel.^[El control sintético clásico en niveles (Abadie, Diamond y Hainmueller, 2010), sin efecto fijo de unidad, no sirve en este caso. Con la matrícula y la ley fechada en 2014, QF queda fuera del casco convexo de los donantes desde 2010, de modo que el método no puede reproducir su nivel y arroja un efecto espurio de -0,426 log puntos (-35%), con un error de ajuste previo de 0,28 log puntos, siete veces el del SDID, y 91% del peso en Obstetricia.]

**Supuesto de identificación.** Sin la ley, cada serie de Química y Farmacia habría seguido desde 2015 a la combinación
de carreras de control que reproduce su trayectoria de 2007 a 2014. La amenaza es un shock distinto del mandato que alcance
a QF y no a sus donantes, y para explicar la cadena tendría que mover en la misma carrera, y en ese orden, el ingreso al
primer año desde 2014, la demanda desde 2015 y los programas y la matrícula en 2018-2019, sin mover la matrícula en
2015-2017.

Seis episodios del período podrían hacerlo, y cada uno se prueba donde corresponde. La expansión de la oferta de
2012-2013, cuando los cupos de la carrera en el sistema centralizado subieron de 605 a 1.021 sin que subiera la
demanda, se enfrenta a la ley fingida en 2009 y 2010, y un auge de las carreras de salud o de las ciencias, a
Bioquímica y Química, que comparten postulantes con Química y Farmacia y no están sujetas al mandato (Sección VI). El
caso de colusión de las cadenas farmacéuticas, con su mayor cobertura en 2013, y la gratuidad, desde 2016, se enfrentan
al año de quiebre de la demanda y a la demanda por grupo de ingreso (Sección VII.C). Las farmacias municipales, desde
fines de 2015, operan por el canal del mandato y entran en el reparto del shock (Sección VII.A). El Decreto N°17 de
2017 incorporó Farmacia Clínica y otras especialidades químico-farmacéuticas a la certificación de especialidades de
salud (Ministerio de Salud de Chile, 2017), una certificación voluntaria de postítulo que no habilita para ejercer ni
obliga a contratar. Se publicó el 29 de diciembre de 2017, cuando la postulación a la admisión 2018 estaba por cerrar
(La Tercera, 2017) y los programas del salto de 2018 ya estaban decididos (Sección VII.D): pudo cambiar quiénes se
matricularon desde 2018, pero no qué programas abrieron ese año ni la demanda desde 2015. Alcanzó también a Bioquímica,
que la Ley 20.724 no afecta.^[Si se restara al efecto de QF sobre la matrícula de 2018-2019 (+0,350) el de Bioquímica (+0,121),
quedaría +0,229 log puntos (+26%).]

**Inferencia.** Con una sola carrera tratada, la incertidumbre se mide con placebos in-space. Cada una de las
diecisiete carreras de control se trata por turno con la misma fecha y las mismas ventanas, con Química y Farmacia fuera de
sus donantes, y QF se ubica en la distribución resultante. Como el mandato predice alzas, el orden es con signo, y los empates se
cuentan en contra de QF. Un eslabón separa a QF si queda primera o segunda y si su error de ajuste previo no está en el
tercio peor de las dieciocho, de modo que un efecto grande sobre un contrafactual que no reproduce el pasado no cuenta. La regla se aplica a QF y no a
las carreras placebo, así que una carrera de control con mal ajuste puede quedar delante de ella: es conservadora. Las figuras marcan con una franja los lugares que exige esa regla.
Con dieciocho carreras el p más bajo posible es 1/18 = 0,056, y con diecisiete, en el ingreso, 1/17 = 0,059. La cadena
se cumple si se cumplen todos sus eslabones. Es una prueba de intersección-unión (Berger, 1982): la hipótesis nula, que
la cadena no opera en al menos un eslabón, se rechaza solo si se rechaza en cada uno, de modo que el p de la cadena es
el mayor de los p de sus eslabones y no requiere corrección por comparaciones múltiples ni supuestos sobre la
dependencia entre los eslabones. En el universo la regla pide el mismo nivel, cerca de 0,10, que con cincuenta carreras
corresponde a quedar entre las cinco primeras y, con las 34 que tienen ingreso, entre las tres primeras.

Con pocos años previos, elegir entre especificaciones habituales aumenta mucho la probabilidad de un resultado
significativo por azar (Ferman, Pinto y Possebom, 2020), y las ventanas de este diseño se fijaron conociendo los
resultados. Por eso cada carrera de control recibe la misma libertad que tuvo Química y Farmacia: elige su ventana en cada
eslabón, entre las diez de dos años o más dentro de 2015-2019, y su mejor cadena se compara con la mejor de QF. El p
afinado es la fracción de carreras cuya mejor cadena iguala o mejora la de QF, con los empates en contra; como todas eligen
con la misma regla, es un p de permutación válido por grande que sea el menú (Cuadro A3). La versión con fechas por
eslabón tiene su propia búsqueda, entre 10.584 especificaciones (Cuadro A4 y Figuras A2 a A4). La regla de cada prueba de
la cadena se registró antes de calcularla, y el Cuadro 1 las resume.

```{=latex}
\pedirespacio{16\baselineskip}
```

**Cuadro 1.** Reglas de decisión de la cadena.

| | Pool | Universo |
|---|---|---|
| Carreras comparadas | 18 con QF (17 en el ingreso, sin Derecho) | 50 con QF (34 en el ingreso) |
| Un eslabón se cumple si QF queda | primera o segunda, con su ajuste previo fuera del tercio peor | en el 10% superior (cinco de cincuenta; tres de 34 en el ingreso), con su ajuste previo fuera del tercio peor |
| p de un eslabón | lugar de QF sobre el número de carreras, con signo y los empates en contra | igual |
| p de la cadena | el mayor de los p de sus eslabones (intersección-unión) | igual |
| Ventana de cada eslabón | ingresos de 2014 en adelante; fracción en primera preferencia, 2015-2019; programas y matrícula, 2018-2019 | igual |

*Notas: el período previo es 2007-2014 en todos los eslabones con series anuales. El ajuste previo se ordena de mejor a peor entre las carreras comparadas; el ingreso al primer año, sin un período previo ajustado, no lleva la regla de ajuste. La cadena se cumple si se cumplen sus cuatro eslabones.*

## VI. Resultados

**La cadena.** La Figura 2 muestra la brecha de Química y Farmacia con su contrafactual en cada año, sobre la de cada
carrera de control tratada como placebo, y el Cuadro 2 resume los efectos en la ventana de cada eslabón. En el pool, QF
queda primera en el ingreso, en la demanda y en la matrícula y segunda en los programas, y ninguna de las diecisiete
carreras de control queda primera o segunda en los cuatro eslabones. El p de la cadena, 0,111, es el de los programas.

```{=latex}
\makeatletter\renewcommand\fps@figure{!tbp}\makeatother
```

![**Figura 2.** Química y Farmacia frente a su contrafactual, año a año. Brecha entre Química y Farmacia (rojo) y su sintético del SDID, con las diecisiete carreras del pool como donantes, 2007-2014 como período previo y 2015-2019 como posterior; en gris, la misma brecha para cada carrera de control tratada como placebo. La línea punteada separa las admisiones 2014 y 2015 y la franja marca la ventana de cada eslabón: 2015-2019 en la fracción en primera preferencia y 2018-2019 en programas y matrícula. Las vacantes, desde 2010, no forman parte de la cadena. Programas, matrícula y vacantes en logaritmo.](../output/figuras/cadena_fecha_unica_brechas.png){width=100%}

```{=latex}
\makeatletter\renewcommand\fps@figure{tb}\makeatother
```

El ingreso al primer año de los titulados de Química y Farmacia venía bajando y se da vuelta: pasa de 1,28 veces la mediana
de las demás carreras en 2012-2014 a 1,52 en las ediciones posteriores, un cambio de +0,174 en logaritmo, el mayor de
diecisiete. Siguen Medicina (+0,149) y Contador Auditor (+0,107). Con el residuo sobre la relación entre caída y alza
de las demás carreras, que descuenta la reversión a la media (Sección VII) y se calcula para cada placebo con una recta que
deja fuera a QF, Química y Farmacia también queda primera (+0,162; sigue Medicina, +0,113). El alza es
gradual. Con los ingresos de 2014-2016 solos,
QF queda tercera (+0,102), y se separa de las demás desde los de 2016-2018 (+0,185).

La demanda se mueve en la primera admisión posterior a la ley. Entre 2007 y 2014 la brecha de la fracción en primera preferencia frente a su contrafactual oscila entre -2,1 y +1,4 puntos; en 2015 es +3,8, se mantiene cerca de ese nivel hasta 2017 y sube a +7,0 en 2018 y +11,0 en 2019. El promedio desde 2015, +5,75 puntos sobre un promedio previo de 25,9%, es el mayor de dieciocho, seguido por Obstetricia (+3,44) y Medicina Veterinaria (+2,19). Con el período posterior cortado en 2017, antes de los programas nuevos, Química y Farmacia ya queda primera de dieciocho (+3,57) y tercera de cincuenta. El segundo escalón, el de 2018-2019, coincide con la entrada de los programas nuevos y se examina en la Sección VII.

La oferta tarda. Química y Farmacia tiene doce programas en 2013-2015, trece en 2016 y catorce en 2017, y pasa a diecinueve
en 2018 y veinte en 2019, cuando entran los tres programas de la Autónoma, el de la Andrés Bello en el Biobío, el de la San
Sebastián en Los Lagos y, al año siguiente, el de la Católica del Maule. Su brecha oscila entre -0,06 y +0,02 hasta 2014,
sube a +0,05 en 2016 y 2017, con las aperturas de La Frontera y la Bernardo O'Higgins, y salta a +0,37 en 2018 y +0,40 en
2019. En 2018-2019 el logaritmo de sus programas queda +0,387 sobre su sintético, un 47% más programas, con el cuarto mejor
ajuste previo; queda segunda de dieciocho, detrás de Obstetricia (+0,414) y delante de Terapia Ocupacional (+0,193).

La matrícula sigue a los programas. Su brecha oscila entre -0,14 y 0,00 de 2007 a 2014, queda casi nula en 2015, 2016 y
2017 (+0,006, +0,018 y +0,001) y salta a +0,288 en 2018 y +0,411 en 2019, la mayor de dieciocho en los dos años. El
efecto de 2018-2019, +0,350 log puntos (+42%), es el mayor de dieciocho, con Medicina Veterinaria (+0,329) y Obstetricia
(+0,285) a continuación, y su ajuste previo es el undécimo. Las cohortes de 2018 y 2019 suman 854 estudiantes de primer
año por sobre su contrafactual, y en 2019 la matrícula de 1.539 se compara con un contrafactual de 1.020. Que la brecha de
2015-2017 sea casi nula es lo que predice el marco: la demanda ya había subido y los programas nuevos todavía no recibían
estudiantes. La matrícula de los programas que existían antes de la ley no se separa de las demás carreras (decimocuarta
de dieciocho por el tamaño del efecto de 2015-2019 y novena en 2018-2019), y las vacantes de toda la carrera, que no
forman parte de la cadena, quedan primeras en 2018-2019 (+0,457 en logaritmo).

```{=latex}
\pedirespacio{18\baselineskip}
```

**Cuadro 2.** La cadena con una sola fecha: efecto de Química y Farmacia en cada eslabón.

| Eslabón | Ventana | Pool: efecto de QF | Lugar (ajuste) | Universo: efecto de QF | Lugar (ajuste) |
|---|---|---|---|---|---|
| Ingreso al primer año | Ingresos de 2014 en adelante | +0,174 | 1 de 17 | +0,093 | 3 de 34 |
| % en primera preferencia | 2015-2019 | +5,75 | 1 de 18 (8) | +5,52 | 2 de 50 (27) |
| Programas | 2018-2019 | +0,387 | 2 de 18 (4) | +0,451 | 4 de 50 (4) |
| Matrícula de primer año | 2018-2019 | +0,350 | 1 de 18 (11) | +0,385 | 4 de 50 (20) |
| p de la cadena | | | 0,111 | | 0,088 |

*Notas: Efecto: promedio de las brechas entre Química y Farmacia y su sintético (SDID con 2007-2014 como período previo y 2015-2019 como posterior) en la ventana del eslabón, en puntos porcentuales para la fracción en primera preferencia y en logaritmo para programas y matrícula; en el ingreso, cambio del logaritmo del ingreso al primer año relativo a la mediana de las demás carreras, entre la edición de 2012-2014 y las tres posteriores. Lugar: con signo, entre QF y las carreras de control tratadas por turno como placebo con la misma fecha y las mismas ventanas (en el ingreso, diecisiete en el pool, sin Derecho, y 34 en el universo). Ajuste: lugar del error de ajuste previo, de mejor a peor. Un eslabón se cumple si QF queda primera o segunda en el pool, o en el 10% superior en el universo (cinco de cincuenta; tres de 34 en el ingreso), con el ajuste fuera del tercio peor. p de la cadena: el mayor p de sus eslabones (intersección-unión). En el universo, el ingreso se mide en las 34 carreras con el punto de 2012-2014 reconstruido (Sección IV); las demás no pueden completar la cadena. En el pool, los efectos equivalen a un alza de 22% sobre el promedio previo de esa fracción (25,9%), 47% más programas y 42% más matrícula que el contrafactual; en el ingreso, la razón pasa de 1,28 a 1,52 veces la mediana.*

**El universo.** Frente a las cincuenta carreras del universo, Química y Farmacia queda segunda en la fracción en primera
preferencia (+5,52 puntos), detrás de Ingeniería en Control de Gestión, y cuarta en programas (+0,451) y en matrícula
(+0,385), con ajustes previos 27, 4 y 20 de cincuenta. En programas la superan Administración Pública, Ingeniería en
Geomensura e Ingeniería en Control de Gestión, y en matrícula, Administración Pública, Ingeniería en Control de Gestión y
Terapia Ocupacional. En el ingreso al primer año, que se mide en 34 de ellas (Sección IV), queda tercera (+0,093),
detrás de Trabajo Social y Artes, y cuarta si el período posterior incluye las ediciones de la pandemia. Las dos siguen
delante con la reversión a la media descontada. Con el residuo sobre la relación entre caída y alza, estimada para cada
carrera con todas las demás, en las 29 carreras que tienen también el punto de 2006-2009, Química y Farmacia queda segunda,
detrás de Artes, en el límite de la regla; con la recta de cada placebo estimada sin QF, como en el pool, queda cuarta y el
eslabón no se cumple. El punto de 2006-2009 de las doce carreras de fuera del pool viene de fichas que no distinguen el tipo
de institución, y Trabajo Social, que en esa edición tiene dos, queda primera con cualquiera de ellas; con ella QF pasa a
tercera o cuarta de treinta. Química y Farmacia es la única de las cincuenta que queda entre las cinco primeras en los
cuatro eslabones, y la cadena se cumple al 10%, con p = 3/34 = 0,088. Ingeniería en
Control de Gestión queda entre las tres primeras en la demanda, los programas y la matrícula, pero no se le mide
el ingreso, porque no está entre las 34 carreras con el punto de 2012-2014 reconstruido, y su ajuste previo es de los peores de las cincuenta en los
tres eslabones (lugares 50, 46 y 49). Administración Pública, primera en programas y en matrícula,
queda vigesimoctava en la demanda, y Terapia Ocupacional, vigesimoséptima.

**La ventana.** La cadena no depende de haber elegido 2018-2019. Con cualquier ventana, la demanda de Química y Farmacia
queda primera, y sus programas quedan segundos en todas las que incluyen 2018; la matrícula queda primera solo en
2018-2019, segunda en 2017-2019 y entre tercera y novena en las demás, como predice el rezago de las aperturas (Cuadro A3).
Si cada carrera elige su mejor ventana en cada eslabón, ninguna de control iguala la cadena de QF: la más cercana,
Tecnología Médica, deja su peor eslabón en el cuarto lugar, y el p afinado es 1/18 en el pool y 1/50 en el universo. Sin la
regla de ajuste, que deja fuera a diez carreras del pool, sigue en 1/18; en el universo pasa a 3/50, porque Obstetricia
iguala a QF e Ingeniería en Control de Gestión la supera con ventanas de 2015-2016, las dos con su ajuste previo en el
tercio peor.

**Falsificación.** El diseño no produce la cadena donde el mandato no estaba. Con los datos hasta 2014 y la ley fingida en
2009, con la primera cohorte expuesta en 2010 y los programas y la matrícula medidos en 2013-2014, Química y Farmacia queda
quinta en la demanda, quinta en programas y décima en matrícula; con la ley fingida en 2010, cuarta, cuarta y séptima. En la
demanda, además, el ajuste previo de las dos leyes fingidas cae en el tercio peor. La expansión de 2013-2014, anterior a la
ley, cae en la ventana de la ley fingida en 2010 y tampoco produce la cadena.

Las dos carreras sin mandato que comparten postulantes con Química y Farmacia tampoco la reproducen. La fracción en primera
preferencia de Bioquímica no sube desde 2015 (-0,46 puntos, duodécima de dieciocho), y queda quinta en programas (+0,057) y
cuarta en matrícula (+0,121); Química queda sexta en la demanda, cuarta en programas y séptima en matrícula. El Decreto N°17,
que a fines de 2017 dio especialidades a Bioquímica y a Química y Farmacia, llegó cuando los programas de 2018 ya estaban
decididos.

**Robustez.** El lugar de Química y Farmacia no depende de una carrera de comparación. Sacando una a la vez, queda primera o
segunda en los cuatro eslabones en las diecisiete versiones, y la cadena se cumple en catorce. En las otras tres, sin
Terapia Ocupacional, sin Obstetricia y sin Ingeniería en Construcción, falla por la regla de ajuste: el de la matrícula
queda duodécimo o decimotercero de diecisiete, justo dentro del tercio peor; sin Obstetricia, que es donante del sintético
de QF en programas, también el de programas queda en el tercio peor, aunque QF pasa a primera en ese eslabón. El ajuste
previo de la matrícula es el punto débil del diseño. Su período previo incluye la caída de la carrera frente a su sintético
en 2011-2013 y la expansión de 2013-2014, anterior a la ley, y su error, 0,086 en logaritmo, queda undécimo de dieciocho.
Frente a las nueve carreras de salud del pool, Química y Farmacia queda primera en el ingreso, la demanda y la matrícula y
segunda en programas, con el ajuste de la matrícula en el tercio peor (séptimo de diez); con diez carreras, el p más bajo
posible es 0,1.

Lo que sí depende del estimador es el lugar de Química y Farmacia frente a Terapia Ocupacional y Obstetricia. Con el control
sintético con intercepto (Doudchenko e Imbens, 2016; Ferman y Pinto, 2021), que pondera a los donantes y da el mismo peso a
todos los años previos, QF sigue primera en el ingreso y en la matrícula (+0,465), pero queda segunda en la fracción en
primera preferencia, detrás de Obstetricia (+7,24 frente a +5,72), y tercera en programas (+0,425), detrás de Obstetricia
(+0,692) y Terapia Ocupacional (+0,470). Por la regla, la cadena no se cumple (p = 0,167). Las dos carreras que pasan
adelante son las que más crecían antes de la ley, y un estimador que no pondera los años previos convierte esa expansión
propia en efecto.

## VII. Cada eslabón frente a su rival

La Sección VI muestra que cada eslabón de Química y Farmacia se aparta de las demás carreras en la ventana que predice el
marco. Esta sección
enfrenta cada uno con la explicación rival que podría producir el mismo movimiento sin el mandato, y con la prueba que la
separa. El Cuadro A5 del apéndice reúne todas las pruebas, también las que no la separan.

### A. El shock laboral

El Art. 129 A elevó la exigencia de presencia de QF por farmacia desde las ocho horas del reglamento de 1984 hasta el
horario completo del local. El registro de establecimientos del Instituto de Salud Pública, obtenido por Ley de
Transparencia (Instituto de Salud Pública de Chile, 2026), contiene 2.952 farmacias con resolución de apertura hasta 2014.
Si cada local abre doce horas diarias los siete días de la semana, frente a las ocho que cubría el reglamento anterior,
debe cubrir 28 horas semanales adicionales, 0,62 jornadas completas de 45 horas, y el parque, 1.840 profesionales a
jornada completa según la ecuación (1). Frente a una titulación cercana a 497 egresados anuales en 2013-2015, son unas 3,7
cohortes de titulados. Con diez horas diarias la cifra baja a 920 y con catorce sube a 2.760.^[El cálculo aplica la ecuación (1) con $H_j$ = 84 horas semanales (doce horas por siete días) y $\underline{h}$ = 56 (ocho por siete), iguales para los 2.952 locales. Como la expresión es lineal en $H_j - \underline{h}$, el rango se obtiene variando las horas diarias o los días de funcionamiento; si el local cierra un día a la semana, la cifra cae alrededor de 15%.] Mandatos de dotación análogos en el
sector salud elevan el empleo de la ocupación regulada (Cook, Gaynor, Stephens y Taylor, 2012; Matsudaira, 2014).

La cifra es un techo. Mide horas legalmente exigidas y no empleo: el registro no informa horarios ni dotación, y una
farmacia puede cumplir acortando su horario. Las estadísticas de empresas del Servicio de Impuestos Internos informan
los trabajadores dependientes de las farmacias, pero no su ocupación, y su serie la mueven unos pocos empleadores
grandes que entran y salen del código de actividad (Servicio de Impuestos Internos, 2025). Ninguna fuente pública
registra la dotación de químicos farmacéuticos de las farmacias antes y después de la ley, de modo que este eslabón es
la exigencia legal y su fiscalización, y su primer efecto observado es el ingreso (Subsección B). Supone además que la
cobertura previa era el mínimo de ocho horas diarias, y con diez horas ya cubiertas el incremento cae a la mitad. El
registro tampoco fecha los cierres: las farmacias abiertas hasta 2014 y todavía habilitadas son 2.110, que llevarían el
cálculo a unos 1.310 puestos, 2,6 cohortes. En todo ese rango el shock tiene el tamaño de varias cohortes anuales de
titulados, y fue vinculante desde el primer año. En 2014 el Instituto de Salud Pública fiscalizó 189 farmacias de la
Región Metropolitana: el 69% incurrió en faltas y se dictaron 51 prohibiciones de funcionamiento, por infracciones como
la ausencia del químico farmacéutico (La Tercera, 2015).

La explicación rival del eslabón es que la demanda nueva de químicos farmacéuticos la haya creado la expansión del sector
y no el mandato. Entre 2015 y 2019 el registro suma 1.228 farmacias privadas nuevas y 170 municipales, estas últimas desde
octubre de 2015 y por un origen distinto de la ley, aunque cada una necesita, como cualquier farmacia, un químico
farmacéutico durante todo su horario. Con el mismo registro y la misma fórmula, la demanda nueva se puede repartir. Las
farmacias privadas que abren entre 2014 y 2019 por encima del ritmo de 2007-2013, más las municipales, cada una con un
químico farmacéutico las ocho horas diarias que ya exigía el reglamento anterior, suman entre 520 y 560 puestos a jornada
completa, frente a los 1.310 a 1.840 que el mandato agrega sobre el parque de 2014. El crecimiento del sector aporta así
entre 23% y 28% de la demanda nueva, y entre 17% y 44% según el horario que se suponga para el mandato; en todo ese rango,
el mandato aporta más de la mitad. Sin descontar el ritmo previo de aperturas, la parte del sector sube a 53% o 54%, pero
esa versión falla en las fechas: la misma cuenta aplicada a las aperturas de 2007-2013 crea entre 1.190 y 1.730 puestos, en
años en que la matrícula y la demanda por estudiar la carrera estaban planas. Las entradas y salidas del parque están en el
apéndice en línea.

### B. El retorno del título

Con la oferta de profesionales fija, el ajuste recae en el salario de contratación, que se mide con el ingreso al
primer año de titulación relativo a la mediana de las demás carreras del pool en la misma edición (Sección IV). La
razón de QF baja de 1,46 en 2006-2009 a 1,28 en 2012-2014 y sube a 1,52 en 2014-2019 (Figura A5): la carrera venía
perdiendo posición y después de la reforma la recupera, con el mayor aumento del pool (Sección VI). El alza no es común
a las carreras de salud: Tecnología Médica, Odontología y Enfermería retroceden, esta última con la mayor caída del
pool (-0,17). Frente a las diez carreras del informe de salud del SIES, QF también queda primera (+0,217). La razón
sube sobre todo porque bajan las demás. En pesos constantes, el ingreso al primer año de QF sube 1,8% entre 2012-2014 y
las tres ediciones posteriores, el único aumento de las diecisiete carreras, mientras la mediana de las otras dieciséis
cae 14,3%. Esa comparación en nivel supone que las ediciones miden el ingreso de la misma manera, algo que la razón no
necesita. Lo que el mandato habría hecho es sostener el ingreso de los recién titulados de QF mientras el de las demás
carreras caía, y ese es el premio que la Sección III anticipa y que debería disiparse con la llegada de nuevos
profesionales. En nivel, un químico farmacéutico gana 1,33 millones de pesos mensuales brutos en su primer año de
titulación, según la edición de 2019-2020, frente a 0,86 millones de la mediana de las demás carreras del pool. Ese
promedio abarca también a quienes trabajan en industria, laboratorios u hospitales, donde la bioequivalencia que
introdujo la misma ley pudo subir también la demanda de químicos farmacéuticos, de modo que el alza mide lo que la
reforma hizo con el ingreso de toda la carrera, y como la renta declarada no informa jornada, tampoco separa lo que se
paga por hora de las horas trabajadas.

Que el ingreso de las demás carreras caiga puede deberse a que titulan más. Entre las cohortes que mide la edición
anterior a la ley, tituladas en 2011-2013, y las que miden las tres posteriores, de 2013 a 2018, la mediana de las
otras dieciséis carreras titula 47% más por año y QF, 5,7% más, la segunda que menos crece.^[Titulados de pregrado
profesional en universidades, por carrera genérica, la clasificación del portal del ingreso (Ministerio de Educación de
Chile, 2026a). La cohorte titulada en un año percibe su ingreso al primer año en el siguiente.] En esas dieciséis, las
que más aumentan sus titulados pierden ingreso relativo (pendiente de -0,17, R² de 0,29), y con la oferta de QF esa
relación predice un alza de 0,08; la observada es 0,17, el segundo mayor residuo de diecisiete, detrás de Terapia
Ocupacional, que casi triplica sus titulados sin que su ingreso relativo baje. Con la recta de cada placebo estimada
sin QF, QF queda tercera, y en las 34 carreras del universo con el ingreso al primer año, séptima.

Una caída seguida de un alza puede ser reversión a la media. En las otras dieciséis carreras el patrón es el contrario:
las que pierden posición entre 2006-2009 y 2012-2014 tienden a seguir abajo después, con una relación positiva y débil
entre caída y alza (pendiente de 0,16). Con la caída de QF, de 0,13 en logaritmo, esa relación predice un alza de 0,01;
la observada es 0,17, el mayor residuo de las diecisiete carreras (Figura A6), y también queda primera con la recta de
cada placebo estimada sin QF (Sección VI). Tampoco explican el alza que la ventana 2012-2014 incluya el año de la
reforma ni la conversión de los incentivos a la venta que ordenó la misma ley (Sección II y apéndice en línea).

La explicación rival más directa es un auge del sector farmacéutico que haya subido lo que se paga en todas las farmacias.
El técnico en farmacia permite separarla, porque trabaja para los mismos empleadores y el mandato no le exige nada nuevo
(Sección II): un auge del sector debería subir el ingreso de los dos, y el mandato, solo el del químico farmacéutico. En
las tres ediciones con ingresos de 2014-2016 a 2017-2019, la razón de QF frente al pool sube de 1,42 a 1,61, 0,127 en
logaritmo. La del técnico frente a las 44 carreras de centros de formación técnica, su propio mercado de títulos, pasa de 1,007 a 1,011, el 3% del alza
de QF y menos que el movimiento habitual de esas carreras entre las mismas ediciones (0,053 en logaritmo, la mediana en
valor absoluto), y frente a los otros técnicos de salud baja. La prueba tiene dos límites. No hay un punto confiable del
técnico anterior a la ley, y su oferta crece con fuerza en esos años: su matrícula de primer año pasa de 153 estudiantes
en 2013 a 844 en 2019, algo que frena su ingreso relativo aunque su demanda suba. Esa separación de su matrícula frente a
los otros técnicos de salud empieza en 2010 y avanza al mismo ritmo antes y después de la ley, en años en que ni la
matrícula ni la demanda por Química y Farmacia se movían.

Más adelante en la vida laboral el alza es menor. Al cuarto año de titulación, que el portal publica por programa con tres
ventanas anteriores a la ley (Sección IV), la razón de QF pasa de entre 1,19 y 1,21 en 2009-2013 a 1,32 y 1,34 en
2016-2019, y su SDID desde la ventana 2014-2016 la deja segunda de dieciocho (+0,110 en logaritmo) y segunda de 45 en el
universo (+0,154), aunque en el pool ya subía un poco antes de la ley. En nivel, ese ingreso solo vuelve al de 2004, y al
quinto año la razón de QF recupera su nivel previo sin superarlo (apéndice en línea). El alza es mayor al primer año, que es el que
observa un postulante al elegir carrera. La empleabilidad, cerca de su techo, sube cerca de dos puntos (apéndice en línea).

### C. La demanda por estudiar la carrera

La demanda se mide con la fracción en primera preferencia (Sección V), que separa el interés por la carrera del tamaño de
cada cohorte. En las siete universidades que dictan la carrera desde 2007, oscila en torno a 25,9% entre 2007 y 2014 y
promedia 33,0% en 2015-2019 (Figura 1). El desplazamiento no aparece en
Bioquímica ni en Química, que comparten postulantes y área con ella (Sección VI y
Figura A7), y empieza con la ley. El año de quiebre que mejor ajusta la serie de QF, medida
como diferencia con el promedio del pool, es 2015, con un salto de 6,8 puntos. Si a cada año candidato se le asigna un
peso según qué tan bien ajusta, 2015 recibe 0,45, frente a 0,07 de 2013 y 2014 juntos, los años de mayor cobertura del
juicio por la colusión de las cadenas farmacéuticas (BioBioChile, 2013; Emol, 2013), y 0,13 de 2016, el primero de la
gratuidad. La serie tiene un segundo ascenso en 2018-2019, y la mitad de ese escalón es mecánica: desaparece al excluir a
los postulantes que listan programas de las universidades que entran al sistema en esos años, que absorben a quienes antes
ponían QF como respaldo. El primer escalón se mantiene casi entero sin ellos (3,7 de 4,1 puntos), y con la serie cortada en 2017, antes de que entren esas universidades, QF queda primera de dieciocho (Sección VI).

Una fracción también sube cuando se achica su denominador. Los postulantes chilenos omiten de su lista los programas donde
ven poca probabilidad de admisión (Larroucau y Ríos, 2020), y el corte de QF sube desde 2014 (apéndice en línea), así que quienes la
tenían de respaldo con puntajes bajos podrían haber dejado de listarla sin que nadie la prefiriera más. El primer escalón
no viene de ahí. Por cada 1.000 postulantes del sistema, quienes ponen QF primera pasan de 5,2 en 2012-2014 a 6,2 en
2015-2016, y quienes la listan sin ponerla primera, de 14,4 a 13,5. Con una descomposición de Shapley (Shorrocks, 2013),
3,6 de los 4,9 puntos que sube la fracción entre esos períodos corresponden a los primeros. Entre los postulantes cuyo
puntaje ya alcanzaba el corte del año anterior en algún programa de QF de su lista, a quienes el alza del corte no les
cambiaba la admisión, la fracción en primera preferencia sube 9,8 puntos frente a su control sintético, y QF vuelve a ser
la primera de dieciocho, con un ajuste previo duodécimo, justo fuera del tercio peor.

La gratuidad, que desde la admisión 2016 cubre el arancel de los estudiantes del 50% de hogares de menores ingresos en las
universidades adscritas, y del 60% desde la Ley 21.091 (Williamson, Muñoz y Villalobos, 2024), predice un alza concentrada
en ellos y desde 2016. Ocurre lo contrario. Al dividir cada año a los postulantes entre el 60% de menores ingresos y el 40%
restante según el tramo de ingreso familiar, el alza aparece en los dos grupos desde 2015 y es mayor arriba: frente a
2012-2014, la fracción en primera preferencia sube 6,9 puntos en el 40% de mayores ingresos y 3,8 en el 60% de menores
ingresos en la admisión 2015 (Figura A8). Con el SDID, QF es la primera de dieciocho en
el grupo de mayores ingresos (+7,5 puntos), al que la gratuidad casi no alcanza, y también entre los egresados de colegios
particulares pagados (+10,6) y de los demás colegios (+5,2); en el de menores ingresos queda segunda (+4,7), con un ajuste
previo en el tercio peor. Tampoco explica el salto de la matrícula: la mitad del de 2018 (175 de 341 estudiantes) ocurre
en la Andrés Bello y la San Sebastián, que ese año no estaban adscritas (T13, 2018).

La demanda se mueve antes de que las estadísticas oficiales registren una mejora. La edición del portal mifuturo que
muestra el salto de QF en empleabilidad se publicó en diciembre de 2016, para la admisión 2017, y la que publica su
ingreso al primer año de 2014-2016, 1,42 veces la mediana de las demás carreras del pool frente a 1,28 con los
ingresos de 2012-2014, en noviembre de 2017, para la admisión 2018 (Ministerio de Educación de Chile, 2016,
2017). En las admisiones 2015 y 2016 la demanda sube antes de cualquier estadística de mejora. La prensa no menciona la
exigencia antes de la publicación de la ley, y después la hace visible sobre todo la fiscalización, desde el segundo
semestre de 2015 (apéndice en línea), de modo que el alza de la admisión 2015 llega también antes de la mayor parte de
esa cobertura. El diseño fecha la respuesta de los postulantes, pero no observa qué señal del mercado laboral les
llegó. Desde la admisión 2017 se suman las estadísticas publicadas y la expansión de las farmacias municipales, cuya
ola de aperturas es de 2016. El ingreso publicado es un tipo de información que en Chile modifica las postulaciones
cuando se entrega de forma dirigida (Hastings, Neilson y Zimmerman, 2015), pero su publicación anual no mueve de forma
detectable la matrícula ni las postulaciones del resto de las carreras (apéndice en línea).

### D. La respuesta de las universidades

Las universidades que ya dictaban la carrera no ampliaron su oferta. Entre 2013 y 2017, con casi las mismas universidades
en el sistema centralizado, las vacantes no crecieron (1.021 y 934) mientras las primeras preferencias subían de 819 a
1.203, y desde la admisión 2015 las primeras preferencias superan a las vacantes. En los diez programas que ya estaban en el
sistema en 2013, la presión salió por el puntaje de corte, que sube 46 puntos en la mediana: de los 47,2 puntos del
promedio, 43,5 corresponden a la fila de postulantes y 3,7 al recorte de cupos (apéndice en línea). Los programas selectivos
mantienen su cupo. La Universidad de Chile recibe entre 1,7 y 2,3 primeras preferencias por cupo en 2015-2019 y sus cupos se
mueven entre 144 y 154.

La expansión llegó después, y por programas nuevos. Cuatro universidades abrieron la carrera entre dos y cinco años después
de la reforma, La Frontera en 2016, Bernardo O'Higgins en 2017, Autónoma en 2018 y Católica del Maule en 2019, y la Andrés
Bello y la San Sebastián abrieron sedes en regiones donde no la dictaban. De las 341 matrículas de primer año adicionales de
2018, 334 corresponden a tres universidades privadas de baja selectividad, y 244 a programas que el año anterior no
existían: la Autónoma en Santiago, Talca y Temuco (159), la Andrés Bello en Concepción (55) y la San Sebastián en Puerto
Montt (30). En los programas selectivos la matrícula no cambia (Universidad de Chile, -8; Católica, -9).

La explicación rival del eslabón es una expansión general: que las universidades que abrieron la carrera hayan abierto a la
vez muchas otras. La pregunta pesa porque el último eslabón descansa en buena parte en esas aperturas. La matrícula de
primer año queda 335 y 519 estudiantes por sobre el contrafactual en 2018 y 2019, y los programas que no existían en 2017
reciben 244 y 366. Seis universidades abren un programa de QF entre 2014 y 2019, y dentro de ellas los programas nuevos de
la carrera equivalen al 56% de su matrícula de 2013, frente a 29% o menos en cada una de las demás carreras del pool (
Cuadro A6); en todo el sistema, las aperturas de estas dieciocho carreras caen de 438 a 126 entre
2008-2013 y 2014-2019, mientras las de QF pasan de tres a ocho. Parte de esa caída coincide con la gratuidad: desde 2016,
las universidades adscritas no podían aumentar su matrícula de primer año en más de 2,7%, y en 2017 el límite se aplicaba
a cada programa frente al año anterior, salvo las excepciones que autorizara el Ministerio de Educación, entre ellas las
decisiones institucionales adoptadas antes de 2016 (Holz, 2019; Contraloría General de la República, s. f.). Tres de las
seis universidades que abren Química y Farmacia en 2016-2019 estaban adscritas cuando decidieron abrirla, La Frontera, la Autónoma
y la Católica del Maule, con cinco de los ocho programas nuevos; la Bernardo O'Higgins, la Andrés Bello y la San
Sebastián no lo estaban (T13, 2015, 2018; Contraloría General de la República, s. f.). En las seis universidades que abren QF en esos años, las demás carreras del pool abren entre cero y tres programas cada una, frente a ocho de QF, así que tampoco hubo en ellas una expansión general. Como ese contraste se mide en universidades elegidas por
haber abierto QF, la misma definición se aplica a cada carrera, y la fracción de la expansión que se lleva la carrera que
define el conjunto es 48% en QF, el tercer valor del pool medido en 2019. El peso de QF en las vacantes de sus propias
instituciones pasa de 1,5% a 2,5% entre 2013 y 2019, pero ganar o perder peso en la oferta propia es frecuente, y con el
SDID sobre ese peso QF queda novena de dieciocho (apéndice en línea). Donde la carrera se distingue es en el número de aperturas y en
la capacidad que agregan (Sección VI).

Frente a la respuesta habitual del sistema, la oferta de QF reaccionó más de lo esperable. En las otras 49 carreras del
universo, el número de programas sigue a la demanda con unos cuatro años de rezago (Sección V). Con esa respuesta, el alza
de la fracción en primera preferencia de QF predice un décimo del aumento de sus programas entre 2011-2014 y 2018-2019
(+0,052 de +0,529 en logaritmo), y el resto, +0,502, es el tercer residuo más grande de cincuenta. Su matrícula, en cambio,
es la que predicen sus programas y su demanda, con un residuo de -0,010.

Las aperturas de 2016 a 2018 se decidieron antes de que se hicieran públicas las dos novedades que coinciden
con el salto: la edición del portal con el ingreso al primer año de 2014-2016, publicada en noviembre de 2017, y el Decreto N°17,
publicado en diciembre. La Universidad de La Frontera creó la carrera a fines de 2015 y recibió a
42 estudiantes en marzo de 2016 (Universidad de La Frontera, 2016), y la Bernardo O'Higgins abrió
en 2017. Los tres programas de la Autónoma ya figuraban en la nómina preliminar de carreras de la
admisión 2018, publicada por el sistema centralizado el 1 de junio de 2017 (DEMRE, 2017), y la
universidad los anunció el 11 de agosto (Universidad Autónoma de Chile, 2017). Las sedes nuevas de
la Andrés Bello y la San Sebastián se agregaron en la oferta definitiva de carreras y vacantes,
publicada el 21 de septiembre de 2017 (T13, 2017), y a comienzos
de noviembre la prensa ya informaba las aperturas de 2018, entre ellas la sede de la San Sebastián
en Puerto Montt (Emol, 2017). Quiénes llenaron esos cupos pudo depender de la información de fines
de 2017, pero los cupos mismos estaban decididos, y lo estaban antes de la llegada de
químicos farmacéuticos con título extranjero, que cambia la oferta desde 2018 (Sección III). El Cuadro 3 ordena cada apertura frente a lo que era
público cuando se decidió.

**Cuadro 3.** Las aperturas de Química y Farmacia frente a las señales públicas.

| Apertura | Abre | Decisión pública | Señales públicas a esa fecha | Motivo declarado |
|--------------|------|--------------|----------------------|--------------|
| La Frontera (Temuco) | 2016 | Creación de la carrera, fines de 2015 | Fracción en primera preferencia al alza desde la admisión 2015; la fiscalización del mandato en la prensa desde el segundo semestre de 2015 | Inclusión del químico farmacéutico en el equipo de salud |
| Bernardo O'Higgins (Santiago) | 2017 | Sin fecha documentada | | |
| Autónoma (Santiago, Talca y Temuco) | 2018 | Nómina preliminar de la admisión, 1 de junio de 2017 | Las anteriores y el salto de la empleabilidad en el portal (diciembre de 2016) | Empleabilidad e ingreso de los titulados publicados en el portal |
| Andrés Bello (Concepción) y San Sebastián (Puerto Montt) | 2018 | Oferta definitiva de vacantes, 21 de septiembre de 2017 | Las mismas | Sin declaración documentada |
| Católica del Maule (Talca) | 2019 | Anuncio de la universidad, 2018 | Las anteriores y el ingreso al primer año de 2014-2016 en el portal (noviembre de 2017) | Necesidad regional de estos profesionales |

*Notas: Decisión pública: la primera fecha en que la apertura consta en un documento público. Señales públicas: la fracción en primera preferencia en el sistema centralizado (Sección VI); las notas de prensa sobre la exigencia (apéndice en línea); las ediciones del portal mifuturo que muestran el salto de la empleabilidad de la carrera y el del ingreso al primer año (Ministerio de Educación de Chile, 2016, 2017). Para la Bernardo O'Higgins no se encontró un documento público con la fecha de la decisión ni con su motivo. Las fechas se buscaron en los documentos públicos de cada universidad, del sistema centralizado de admisión y de la prensa. Fuentes de las aperturas: Universidad de La Frontera (2016), DEMRE (2017), Universidad Autónoma de Chile (2017), T13 (2017) y Universidad Católica del Maule (2018).*

### E. Preguntas abiertas

Quedan abiertas dos flechas de la cadena y una distinción normativa. La primera flecha va del retorno a la demanda. Salario
de contratación y demanda estudiantil se mueven en la misma dirección tras la misma reforma, pero con una sola carrera no se
separa la respuesta al ingreso de la respuesta a otras señales del mismo shock, como la apertura de programas, la
visibilidad de la profesión o la expansión de las farmacias municipales. En el resto del sistema, el ingreso que el portal
publica no mueve de forma detectable la matrícula ni las postulaciones de primera preferencia del año siguiente, con
elasticidades mucho menores que la razón entre el alza del ingreso relativo de QF (0,174 en logaritmo) y la de su
matrícula frente al contrafactual en 2018-2019 (0,350) (apéndice en línea). Si los postulantes de Química y Farmacia respondieron, difícilmente
fue solo a la cifra publicada.

La segunda llega a la oferta, que tiene dos entradas: las universidades ven a la vez a los postulantes que prefieren la
carrera y un mercado de trabajo que contrata a sus titulados, y las dos señales nacen del mismo mandato. Química y Farmacia
abrió más programas de los que su demanda predice con la respuesta de las otras carreras (Subsección D), lo que deja espacio
para la señal del mercado, y las fechas del Cuadro 3 son compatibles con las dos. La Frontera
decidió abrir cuando la demanda ya había subido y antes de cualquier estadística oficial de mejora; la Autónoma, seis meses
después de que el portal publicara el salto de la empleabilidad, que citó al anunciar sus programas. Como ninguna serie
anual mide la señal del mercado por carrera desde antes de la ley, el diseño no separa cuál de las dos pesó más.

La distinción normativa es otra. El diseño no observa la productividad de los profesionales formados ni resultados
sanitarios, así que deja abiertas dos lecturas: inversión en capital humano productivo, la lectura de interés público, si el
QF adicional mejora la atención, o la adquisición de una credencial para acceder a una demanda mandatada por ley, la lectura
de renta, si el mandato solo redistribuye. Esa es la pregunta de política relevante, y queda abierta.

## VIII. Conclusión

La Ley 20.724 de 2014 obligó a las farmacias chilenas a contar con un químico farmacéutico presente durante todo su
horario de funcionamiento, una demanda de trabajo que, calculada sobre el parque de farmacias, equivale como máximo a
1.310 a 1.840 profesionales a jornada completa, varias cohortes anuales de titulados. Con la oferta de profesionales
fija, el ajuste recayó en el ingreso de los recién titulados: en pesos constantes se mantuvo mientras el de las demás
carreras caía 14%, y pasó de 1,28 a 1,52 veces su mediana, el mayor aumento de diecisiete, también descontada la
reversión a la media. Desde la admisión 2015, entre quienes incluyen la carrera en su lista, la fracción que la pone
como primera opción quedó 5,75 puntos sobre su contrafactual. Los programas que entraron en 2018 se decidieron antes de
fines de 2017, y en 2018-2019 el número de programas de la carrera y su matrícula de primer año se apartan de su
contrafactual: la matrícula queda 42% por encima, después de tres años en que apenas se movió, como predice el tiempo que
toma abrir un programa. La expansión siguió después del período del análisis: en 2026 la carrera matricula 3.831
estudiantes de primer año en 35 programas, casi cinco veces su matrícula de 2013.

Con todos los eslabones medidos desde la misma fecha y con el mismo período previo, Química y Farmacia es la única de
las diecisiete carreras con todos los datos que queda primera o segunda en los cuatro y, frente a las cincuenta con
presencia sostenida en la admisión centralizada, la única que completa la cadena, con el ingreso medido en 34
de ellas; ninguna carrera de control la iguala aunque elija la ventana de cada eslabón. La cadena no aparece con la ley fingida antes de 2014 ni en Bioquímica y Química, y el
lugar de la carrera en cada eslabón no depende de una carrera de comparación; su punto débil es el ajuste previo de la
matrícula, que hace fallar la regla en tres de las diecisiete versiones sin una carrera. No se sostiene con un estimador
que no pondera los años previos, con el que Terapia Ocupacional y Obstetricia, las dos carreras que más crecían antes de
la ley, quedan delante en programas. Como la Ley 20.724 fue un paquete regulatorio y otros episodios alcanzaron a la carrera en el período, lo
estimado es el efecto conjunto de lo que la tocó a ella y dejó fuera a las comparables.

En este caso, una exigencia de dotación mínima sobre una ocupación licenciada no se agotó en las firmas que debían
cumplirla. La exigencia de presencia rige también en otros países: en España la presencia de un farmacéutico es condición para
dispensar medicamentos (Jefatura del Estado, 1997, art. 5.1), y en el Reino Unido el farmacéutico responsable puede
ausentarse de la farmacia a lo más dos horas durante su horario de atención (Reino Unido, 2008, reg. 3). Lo que el caso chileno permite observar es un cambio de la regla en una fecha
conocida, y reúne tres condiciones que hacen visible esa transmisión: el mandato es grande frente al flujo anual de
titulados, el acceso a la formación no está restringido y hay universidades privadas capaces de ampliar y abrir programas
en pocos años. Donde falte alguna, el marco predice una transmisión más débil. Si el mandato es pequeño frente a los
titulados, el salario de contratación apenas se mueve; si los cupos de formación los fija una autoridad o los limitan los
campos clínicos, la mayor demanda se queda en puntajes de corte más altos y no llega a la matrícula. A diferencia de una
licencia que restringe la entrada, el premio relativo que crea el mandato debería disiparse con la llegada de nuevos profesionales, y
esa llegada es lenta: los titulados de la carrera se mantienen en su nivel previo hasta 2021 y en 2023-2025 lo superan en
1.522, 532 de ellos de los programas abiertos después de la ley (apéndice en línea). Los ingresos que usa este trabajo terminan antes de esa llegada, así que la disipación queda como una predicción del marco.

Las dos preguntas que quedan abiertas (Sección VII.E), a qué señal respondieron los postulantes y si la inversión
adicional es capital humano productivo o una credencial para captar una demanda creada por ley, piden otra variación:
en la información disponible, la primera, y en la productividad observada de los profesionales formados, la segunda.

```{=latex}
\newpage
```

## Referencias

Abadie, A., Diamond, A. y Hainmueller, J. (2010). Synthetic Control Methods for Comparative Case Studies: Estimating the Effect of California's Tobacco Control Program. *Journal of the American Statistical Association*, 105(490), 493–505.

Acton, R. K. (2021). Community College Program Choices in the Wake of Local Job Losses. *Journal of Labor Economics*, 39(4), 1129–1154.

Altonji, J. G., Arcidiacono, P. y Maurel, A. (2016). The Analysis of Field Choice in College and Graduate School: Determinants and Wage Effects. En *Handbook of the Economics of Education*, vol. 5 (pp. 305–396). Elsevier.

Arkhangelsky, D., Athey, S., Hirshberg, D. A., Imbens, G. W. y Wager, S. (2021). Synthetic Difference-in-Differences. *American Economic Review*, 111(12), 4088–4118.

Beffy, M., Fougère, D. y Maurel, A. (2012). Choosing the Field of Study in Postsecondary Education: Do Expected Earnings Matter? *Review of Economics and Statistics*, 94(1), 334–347.

Berger, R. L. (1982). Multiparameter Hypothesis Testing and Acceptance Sampling. *Technometrics*, 24(4), 295–300.

Biblioteca del Congreso Nacional de Chile (2014). *Historia de la Ley N° 20.724*. BCN.

BioBioChile (2013). *Ejecutivos aceptan clases de ética para evitar juicio en caso de colusión de farmacias*. BioBioChile, 8 de julio de 2013.

BioBioChile (2015). *Las 35 carreras universitarias mejor pagadas en 2015*. BioBioChile, 18 de noviembre de 2015.

Blom, E., Cadena, B. C. y Keys, B. J. (2021). Investment over the Business Cycle: Insights from College Major Choice. *Journal of Labor Economics*, 39(4), 1043–1082.

Bordón, P. y Fu, C. (2015). College-Major Choice to College-Then-Major Choice. *Review of Economic Studies*, 82(4), 1247–1288.

Carranza, J. E., Ferreyra, M. M. y Gazmuri, A. M. (2023). The Dynamic Market for Short-Cycle Higher Education Programs. EdWorkingPaper 23-712, Annenberg Institute, Brown University.

Congreso Nacional de Chile (2014). *Ley N° 20.724: Modifica el Código Sanitario en materia de regulación de farmacias y medicamentos*. Diario Oficial de la República de Chile, 14 de febrero de 2014.

Congreso Nacional de Chile (2016). *Ley N° 20.903: Crea el sistema de desarrollo profesional docente y modifica otras normas*. Diario Oficial de la República de Chile, 1 de abril de 2016.

Consejo Nacional de Educación (2026). *INDICES: base de matrícula 2005-2026*. cned.cl, versión del 18 de agosto de 2026.

Contraloría General de la República (s. f.). *Financiamiento fiscal del acceso gratuito a las instituciones de educación superior 2017*. contraloria.cl, consultado el 19 de octubre de 2026.

Cook, A., Gaynor, M., Stephens Jr., M. y Taylor, L. (2012). The Effect of a Hospital Nurse Staffing Mandate on Patient Health Outcomes: Evidence from California's Minimum Staffing Regulation. *Journal of Health Economics*, 31(2), 340–348.

DEMRE, Departamento de Evaluación, Medición y Registro Educacional (2017). *Proceso de Admisión 2018: nómina preliminar de carreras y ponderaciones*. Universidad de Chile, 1 de junio de 2017.

DEMRE, Departamento de Evaluación, Medición y Registro Educacional (2026). *Bases de datos de inscripción, postulación y selección, procesos de admisión 2007 a 2025*. Portal de Datos Abiertos del DEMRE, Universidad de Chile, consultado en agosto, septiembre y octubre de 2026.

Doudchenko, N. e Imbens, G. W. (2016). Balancing, Regression, Difference-In-Differences and Synthetic Control Methods: A Synthesis. NBER Working Paper 22791.

Emol (2013). *Caso Farmacias: Corte revoca suspensión del procedimiento y ejecutivos deberán ir a juicio oral*. Emol.com, 30 de agosto de 2013.

Emol (2017). *¿El boom de Química y Farmacia? Expertos analizan una de las carreras universitarias con mayor empleabilidad*. Emol.com, 8 de noviembre de 2017.

Ferman, B. y Pinto, C. (2021). Synthetic Controls with Imperfect Pretreatment Fit. *Quantitative Economics*, 12(4), 1197–1221.

Ferman, B., Pinto, C. y Possebom, V. (2020). Cherry Picking with Synthetic Controls. *Journal of Policy Analysis and Management*, 39(2), 510–532.

Freeman, R. B. (1976). A Cobweb Model of the Supply and Starting Salary of New Engineers. *Industrial and Labor Relations Review*, 29(2), 236–248.

Google (2026). *Google Trends: interés de búsqueda en Chile, enero de 2009 a diciembre de 2019*. trends.google.com, consultado el 18 de septiembre de 2026.

Hartley, J. S. y Kleiner, M. M. (2026). Analyzing Occupational Licensing Across Nations. NBER Working Paper 35424.

Hastings, J. S., Neilson, C. A. y Zimmerman, S. D. (2013). Are Some Degrees Worth More than Others? Evidence from College Admission Cutoffs in Chile. NBER Working Paper 19241.

Hastings, J. S., Neilson, C. A. y Zimmerman, S. D. (2015). The Effects of Earnings Disclosure on College Enrollment Decisions. NBER Working Paper 21300.

Holz, M. (2019). *Implementación presupuestaria de las leyes N° 21.091 sobre Educación Superior, y N° 21.094, sobre Universidades Estatales*. Asesoría Técnica Parlamentaria, Biblioteca del Congreso Nacional de Chile, diciembre de 2019.

Instituto de Salud Pública de Chile (2026). *Registro de establecimientos farmacéuticos*. Entregado por solicitud de acceso a la información pública (Ley N° 20.285), 10 de septiembre de 2026.

Instituto Nacional de Estadísticas (2026). *Serie histórica empalmada del Índice de Precios al Consumidor, diciembre de 2009 a la fecha*. ine.gob.cl, consultada el 10 de octubre de 2026.

Internet Archive (2026). *Wayback Machine*. web.archive.org, consultado en septiembre de 2026.

Jefatura del Estado (1997). *Ley 16/1997, de 25 de abril, de regulación de servicios de las oficinas de farmacia*. Boletín Oficial del Estado, núm. 100, 26 de abril de 1997.

Kirkebøen, L. J., Leuven, E. y Mogstad, M. (2016). Field of Study, Earnings, and Self-Selection. *Quarterly Journal of Economics*, 131(3), 1057–1111.

Kleiner, M. M. y Krueger, A. B. (2013). Analyzing the Extent and Influence of Occupational Licensing on the Labor Market. *Journal of Labor Economics*, 31(S1), S173–S202.

Kleiner, M. M., Marier, A., Park, K. W. y Wing, C. (2016). Relaxing Occupational Licensing Requirements: Analyzing Wages and Prices for a Medical Service. *The Journal of Law and Economics*, 59(2), 261–291.

Kleiner, M. M. y Soltas, E. J. (2023). A Welfare Analysis of Occupational Licensing in U.S. States. *The Review of Economic Studies*, 90(5), 2481–2516.

La Tercera (2015). *Fiscalización Ley de Fármacos: 69% de las farmacias incurrieron en faltas durante 2014*. La Tercera, 20 de febrero de 2015.

La Tercera (2017). *Proceso de admisión 2018: revisa las fechas para postular a la educación superior*. La Tercera, 26 de diciembre de 2017.

Larroucau, T. y Ríos, I. (2020). Do "Short-List" Students Report Truthfully? Strategic Behavior in the Chilean College Admissions Problem. Documento de trabajo, University of Pennsylvania y Stanford Graduate School of Business, versión del 10 de abril de 2020.

Long, M. C., Goldhaber, D. y Huntington-Klein, N. (2015). Do Completed College Majors Respond to Changes in Wages? *Economics of Education Review*, 49, 1–14.

Markowitz, S., Adams, E. K., Lewitt, M. J. y Dunlop, A. L. (2017). Competitive Effects of Scope of Practice Restrictions: Public Health or Public Harm? *Journal of Health Economics*, 55, 201–218.

Matsudaira, J. D. (2014). Government Regulation and the Quality of Healthcare: Evidence from Minimum Staffing Legislation for Nursing Homes. *Journal of Human Resources*, 49(1), 32–72.

Ministerio de Educación de Chile (2010a). *Futuro Laboral: ingresos por carrera, cohortes de titulados 2005 y 2006 (pesos de 2009)*. Portal futurolaboral.cl, versión vigente en septiembre de 2010, fichas por carrera archivadas en el Internet Archive.

Ministerio de Educación de Chile (2010b). *Futuro Laboral: actualización de diciembre de 2010*. Portal futurolaboral.cl, fichas por carrera y páginas por institución archivadas en el Internet Archive.

Ministerio de Educación de Chile (2013). *Buscador de Empleabilidad e Ingresos: bases de datos, ediciones 2012-2013 a 2016-2017*. Portal mifuturo.cl; ediciones retiradas del portal.

Ministerio de Educación de Chile (2015). *Estadísticas por carrera, edición 2015-2016*. Portal mifuturo.cl, fichas por carrera archivadas en el Internet Archive.

Ministerio de Educación de Chile (2016). *Mifuturo.cl actualiza sus buscadores de cara al proceso de admisión 2017*. Comunicado, 6 de diciembre de 2016.

Ministerio de Educación de Chile (2017). *Nuevos datos: ingreso y empleabilidad de las carreras*. Comunicado, 22 de noviembre de 2017.

Ministerio de Educación de Chile (2025a). *Estadísticas por carrera: bases de datos, ediciones 2017-2018 a 2025-2026*. Portal mifuturo.cl.

Ministerio de Educación de Chile (2025b). *Matrícula en educación superior, 2007-2025*. Portal de Datos Abiertos, datosabiertos.mineduc.cl, versión del 29 de julio de 2025.

Ministerio de Educación de Chile (2025c). *Buscador de Empleabilidad e Ingresos: bases de datos, ediciones 2017-2018 a 2024-2025*. Portal mifuturo.cl.

Ministerio de Educación de Chile (2026a). *Titulados de educación superior, 2007-2025*. Portal de Datos Abiertos, datosabiertos.mineduc.cl, versiones del 18 de julio de 2025 y del 17 de agosto de 2026.

Ministerio de Educación de Chile (2026b). *Matrícula en educación superior 2026, base por programa*. Servicio de Información de Educación Superior, archivo del 10 de julio de 2026.

Ministerio de Educación de Chile (2026c). *Estadísticas por carrera: bases de datos, ediciones 2012-2013 a 2016-2017*. Servicio de Información de Educación Superior, entregadas por solicitud de acceso a la información pública (Ley N° 20.285), noviembre de 2026.

Ministerio de Educación de Chile (2026d). *Pruebas de admisión a la educación superior: bases de postulación y oferta de programas, admisiones 2024 a 2026*. Portal de Datos Abiertos, datosabiertos.mineduc.cl, consultado en octubre de 2026.

Ministerio de Salud de Chile (1984). *Decreto N° 466: aprueba reglamento de farmacias, droguerías, almacenes farmacéuticos, botiquines y depósitos autorizados*. Diario Oficial, 12 de marzo de 1985; texto actualizado al 16 de octubre de 2013, Biblioteca del Congreso Nacional.

Ministerio de Salud de Chile (2017). *Decreto N° 17: modifica Decreto N° 8, de 2013, del Ministerio de Salud, Reglamento de certificación de las especialidades de los prestadores individuales de salud y de las entidades que las otorgan*. Diario Oficial N° 41.944, 29 de diciembre de 2017.

Morris Peralta, A. (2025). *Evolución de la carrera de Química y Farmacia y la empleabilidad para la próxima década*. Informe, julio de 2025.

Raja, C. (2023). How Do Hospitals Respond to Input Regulation? Evidence from the California Nurse Staffing Mandate. *Journal of Health Economics*, 92, 102826.

Rambachan, A. y Roth, J. (2023). A More Credible Approach to Parallel Trends. *The Review of Economic Studies*, 90(5), 2555–2591.

Reino Unido (2008). *The Medicines (Pharmacies) (Responsible Pharmacist) Regulations 2008*. Statutory Instrument 2008 N° 2789, legislation.gov.uk.

Rodríguez, J., Urzúa, S. y Reyes, L. (2016). Heterogeneous Economic Returns to Post-Secondary Degrees: Evidence from Chile. *Journal of Human Resources*, 51(2), 416–460.

Rosenbaum, P. R. (2002). *Observational Studies* (2.ª ed.). Springer.

Ryoo, J. y Rosen, S. (2004). The Engineering Labor Market. *Journal of Political Economy*, 112(S1), S110–S140.

Shorrocks, A. F. (2013). Decomposition Procedures for Distributional Analysis: A Unified Framework Based on the Shapley Value. *The Journal of Economic Inequality*, 11(1), 99–126.

Servicio de Impuestos Internos (2025). *Estadísticas de empresas por actividad económica, 2005-2024*. sii.cl, versión del 25 de noviembre de 2025.

SIES, Servicio de Información de Educación Superior (2016a). *Empleabilidad e ingresos en carreras del área de la Salud*. Ministerio de Educación de Chile.

SIES, Servicio de Información de Educación Superior (2016b). *Empleabilidad e ingresos en carreras de Tecnología*. Ministerio de Educación de Chile.

SIES, Servicio de Información de Educación Superior (2025). *Oferta académica 2010-2025: base de datos*. Portal mifuturo.cl, versión del 2 de junio de 2025.

Stigler, G. J. (1971). The Theory of Economic Regulation. *The Bell Journal of Economics and Management Science*, 2(1), 3–21.

Superintendencia de Salud (2026). *Registro Nacional de Prestadores Individuales de Salud: químicos farmacéuticos inscritos, corte de junio de 2026*. Entregado por solicitud de acceso a la información pública (Ley N° 20.285), julio de 2026.

T13 (2015). *¿Qué universidades tendrán gratuidad en 2016?* T13.cl, 28 de diciembre de 2015.

T13 (2017). *Admisión 2018: Demre da a conocer oferta definitiva de carreras, vacantes y ponderaciones*. T13.cl, 21 de septiembre de 2017.

T13 (2018). *Gratuidad 2018: estas son las instituciones adscritas al proceso*. T13.cl, 3 de enero de 2018.

Traczynski, J. y Udalova, V. (2018). Nurse Practitioner Independence, Health Care Utilization, and Health Outcomes. *Journal of Health Economics*, 58, 90–109.

Tribunal de Defensa de la Libre Competencia (2012). *Sentencia N° 119/2012: requerimiento de la Fiscalía Nacional Económica contra Farmacias Ahumada S.A. y otros (Rol C-184-08)*. Santiago, 31 de enero de 2012.

Universidad Autónoma de Chile (2017). *Química y Farmacia se suma a oferta académica de Facultad de Ciencias de la Salud*. Noticias UA, 11 de agosto de 2017.

Universidad Católica del Maule (2018). *Química y Farmacia se dictará en Talca*. Noticias UCM, 10 de septiembre de 2018.

Universidad de La Frontera (2016). *Carrera de Química y Farmacia inauguró nuevos laboratorios y salas de clases*. Facultad de Medicina, 10 de noviembre de 2016.

Weinstein, R. (2022). Local Labor Markets and Human Capital Investments. *Journal of Human Resources*, 57(5), 1498–1525.

Williamson, C., Muñoz, I. y Villalobos, M. (2024). *Gratuidad y financiamiento universitario*. Documento de Trabajo N° 139, Clapes UC, 10 de agosto de 2024.

Wiswall, M. y Zafar, B. (2015). Determinants of College Major Choice: Identification Using an Information Experiment. *The Review of Economic Studies*, 82(2), 791–824.

```{=latex}
\newpage
```

## Apéndice

**Muestra.** La matrícula de primer año sale de los diecinueve archivos anuales del registro del MINEDUC de 2007 a 2025, con
el mismo embudo para la carrera tratada y para todos los controles: pregrado profesional, con o sin licenciatura, sin
técnicos ni posgrados; estudiantes cuyo año de ingreso a la carrera coincide con el del registro, para separarlos de la
matrícula renovada de cohortes previas; y una regla de glosas registrada antes de estimar, que suma a cada carrera sus
sinónimos (como la cola "…LICENCIATURA EN FARMACIA") y excluye prosecución, planes especiales y programas para
profesionales o técnicos. Quedan 1.357.475 registros de matrícula de primer año, 454.951 de ellos en 2007-2013, en un panel
balanceado de dieciocho carreras; Química y Farmacia aporta 23.920, el menor del conjunto. Con el mismo embudo se cuentan
los programas. Los tramos de ingreso familiar de la ficha del sistema centralizado cambian de definición en 2011 y en 2017,
así que los grupos de ingreso se definen dentro de cada año.

**Ingresos: las fuentes.** El punto de 2006-2007 viene del portal Futuro Laboral, antecesor de mifuturo.cl (Ministerio
de Educación de Chile, 2010a), con las cohortes 2005 y 2006 y agrupaciones algo distintas: Kinesiología y Terapia
Ocupacional figuran juntas y Tecnología Médica no aparece. El de 2006-2009 viene de su actualización de diciembre de
2010 (Ministerio de Educación de Chile, 2010b), conservada en el Internet Archive: promedia el primer año de las
cohortes tituladas de 2005 a 2008, con ingresos percibidos entre 2006 y 2009, así que se superpone con el anterior, y
tiene las diecisiete carreras y la agrupación de las ediciones posteriores. El ingreso al cuarto año sale de las
ediciones del Buscador de Empleabilidad e Ingresos de 2012-2013 a 2016-2017, retiradas del portal (Ministerio de
Educación de Chile, 2013), y de las siguientes (Ministerio de Educación de Chile, 2025c). El promedio de cada carrera
pondera a cada universidad por sus titulados de la carrera, y donde existe la cifra oficial por carrera, desde
2017-2018, la sigue con una correlación de 0,99 entre las carreras del pool. Las mismas bases publican, desde la
edición 2017-2018, el ingreso al primer año de Técnico en Farmacia.

**Robustez de la cadena: detalle.** Sacando una carrera de comparación a la vez, Química y Farmacia queda primera en el
ingreso y en la demanda en las diecisiete versiones; en matrícula, primera salvo sin Terapia Ocupacional, sin Obstetricia
y sin Ingeniería en Construcción, donde queda segunda, y en programas, segunda salvo sin Obstetricia, donde queda primera.
En esas tres versiones el ajuste previo de la matrícula queda duodécimo, duodécimo y decimotercero de diecisiete, y sin
Obstetricia el de programas, decimocuarto. El control sintético con intercepto da los mismos lugares cuando sus pesos se
resuelven hasta el óptimo (programas +0,427, frente a +0,425). Los pesos de cada donante en el sintético de Química y
Farmacia están en el Cuadro A1.

**La búsqueda de ventanas.** En el diseño principal cada carrera, QF incluida, elige en cada eslabón una ventana entre las
diez de dos años o más dentro de 2015-2019, con el período previo y el ajuste de siempre, que no dependen de la ventana:
son 1.000 combinaciones. La cadena de Química y Farmacia se cumple en 140 de ellas, y su mejor cadena deja el peor eslabón
en el segundo lugar. La de Tecnología Médica lo deja en el cuarto y la de Contador Auditor en el noveno, y diez de las
diecisiete carreras de control tienen el ajuste previo en el tercio peor en algún eslabón. Con el ingreso, el p afinado es
1/17, y si solo se elige una ventana común a programas y matrícula entre las cuatro que terminan en 2019, con la demanda en
2015-2019, es 1/18. Sin la regla de ajuste, la mejor cadena de Obstetricia, cuyo ajuste previo es de los peores del pool en
los tres eslabones, deja su peor eslabón en el tercer lugar. En el universo, la cadena de QF se cumple en 60 de las 1.000
combinaciones y su mejor cadena deja el peor eslabón en el cuarto lugar; siguen Tecnología Médica (noveno) y Medicina
Veterinaria (undécimo). Sin la regla, Ingeniería en Control de Gestión la supera con las ventanas de 2015-2016 en los tres
eslabones (primera, segunda y primera), con el peor o casi el peor ajuste previo de las cincuenta, y Obstetricia la iguala.

**La versión con fechas por eslabón.** En otra versión, cada eslabón se mide desde su propia fecha: la fracción en
primera preferencia desde 2015 y los programas y la matrícula desde 2018, con 2007-2017 como período previo de estos dos
(Figuras A10 y A11). Con ella, Química y Farmacia queda primera en los cuatro eslabones del pool (programas +0,319,
matrícula +0,328, +39%) y segunda en los tres con series anuales del universo, y la cadena se cumple con p = 0,059 en el
pool y 0,088 en el universo; con programas y matrícula fechados en 2017 o en 2016, se cumple con p = 0,111. Su
contrafactual de programas y matrícula se ajusta con 2015-2017, años posteriores a la ley en que abren La Frontera y la
Bernardo O'Higgins, y por eso el diseño principal usa un solo período previo. En esa versión, la cadena se cumple en
dieciséis de las diecisiete versiones sin una carrera de comparación, en las que los efectos de Química y Farmacia quedan
entre +5,47 y +6,06 puntos en la fracción en primera preferencia, entre +0,301 y +0,357 en programas y entre +0,315 y +0,350
en matrícula. En el universo, el eslabón de programas se sostiene con un umbral de un estudiante (tercera de cincuenta) y con
la comuna de la sede en lugar de la región (segunda). Pasar de catorce a veinte programas es +0,36 en logaritmo, algo que
una carrera con decenas de programas no logra con seis aperturas; contadas sin logaritmo, a las aperturas de Química y
Farmacia las siguen Medicina Veterinaria y Obstetricia, que la supera si el período posterior empieza en 2016 o en 2014.
Con los cupos del sistema
centralizado, el efecto de QF en la oferta es +0,225 en el pool, y queda cuarta de cincuenta en el universo. Por la regla
que deja fuera los placebos cuyo error previo cuadrático supera cinco veces el de QF, Terapia Ocupacional y Obstetricia
quedan fuera en programas y en matrícula. Las seis aperturas de Química y Farmacia en
2018-2019, frente a cinco en 2008-2017, son las más improbables de dieciocho si cada
carrera siguiera el ritmo de apertura de las demás, y la capacidad que agregan, medida como la fracción de la matrícula de
primer año que entra a un programa de a lo sumo dos años, queda 16,7 puntos sobre su contrafactual, la mayor de dieciocho.
Los cupos del sistema centralizado no sirven para esa comparación: en 2018 y 2019 entran a ese sistema cinco universidades
con programas que en su mayoría ya existían, y los cupos suben en las carreras que dictaban aunque su matrícula no lo haga
(Psicología suma 2.832 cupos y 30 estudiantes de primer año, Terapia Ocupacional 1.256 y 160, y Química y Farmacia 753 y
441); con cupos, QF queda cuarta de dieciocho en la oferta.

**La búsqueda de especificación.** Como el calendario y las medidas de la oferta y la demanda se eligieron mirando a
Química y Farmacia, en la versión con fechas por eslabón cada carrera, QF incluida, elige su mejor cadena, la de menor p
por la regla del Cuadro 1, en un menú que mide cada eslabón de varias maneras: la fecha de programas y matrícula (2016,
2017 o 2018), siete medidas de la oferta, siete de la demanda, cada una con tres estimadores y con el período posterior
hasta 2017 o hasta 2019, dos de la matrícula y seis del ingreso. Son 1.764 especificaciones con los tres eslabones que
tienen series anuales y 10.584 con el ingreso; en el universo, 7.056, y compiten las 46 carreras con al menos una medida
del ingreso. El p afinado es la fracción de carreras cuya mejor cadena iguala o mejora la de QF; si todas eligen con la
misma regla, es un p de permutación válido por grande que sea el menú, al precio de perder potencia. Es 1/17 en el pool
(1/18 sin el ingreso) y 1/46 en el universo (1/50 sin el ingreso), y ninguna carrera de control del pool completa su
cadena en ninguna especificación (Figura A2). La cadena de QF se cumple en 2.090 de las 10.584 (19,7%): en la mitad de las
que miden la demanda por el lugar que se le da a la carrera en la lista y en ninguna de las que la miden por el número de
primeras preferencias, la lista de espera o la repetición de la carrera en la lista. Sin la regla de ajuste, la mejor
cadena de Obstetricia iguala a la de QF en el pool y el p afinado pasa a 2/17 (2/18 sin el ingreso; 2/46 y 3/50 en el
universo). El Cuadro A4 define las medidas del menú y dice en qué fracción de
las especificaciones que usan cada una se cumple la cadena de Química y Farmacia, en el pool y en el universo. La
Figura A3 ordena las 10.584 especificaciones del pool por el nivel de la cadena de QF y
muestra, en cada tramo, cuántas usan cada medida. En el pool, la cadena se cumple con cualquier fecha, con cualquier
medida de la oferta, aunque con los cupos solo en el 7,3% de las especificaciones, con las dos medidas de la matrícula
y con cinco de las seis del ingreso, y depende de la demanda: se cumple con las medidas del lugar que se le da a la
carrera en la lista y no con las que cuentan postulantes. La Figura A4 muestra la
mejor cadena de cada carrera. En el pool, la mejor de una carrera de control con ajuste aceptable es la de Medicina
Veterinaria, con su peor eslabón en el tercer lugar, y le siguen Medicina (cuarto) y Contador Auditor (quinto). En el
universo, la de Obstetricia entra a la franja en los cuatro eslabones con su peor eslabón en el tercer lugar de
cincuenta, y la de QF, en el segundo de 45. El menú anterior tenía 315 especificaciones sin el ingreso y 1.260 con él
(630 en el universo), sin las aperturas, la capacidad, el período posterior hasta 2017, la matrícula en número de
estudiantes, el residuo de la reversión ni el ingreso propio. Con él, el p afinado era el mismo (1/18, 1/17, 1/50 y
1/46), la cadena de QF se cumplía en 65 de las 315, y la regla de ajuste solo pesaba frente a Obstetricia: sin ella, su
mejor cadena igualaba a la de QF en el pool, con y sin el ingreso, y en el universo sin el ingreso, y la superaba en el
universo con el ingreso, siempre con la demanda medida por la diferencia de promedios y la oferta por las instituciones
desde 2017, donde su error de ajuste previo es el peor de dieciocho, y el p afinado pasaba a 2/18, 2/17, 2/50 y 2/46.

**La matrícula frente a su tendencia.** La matrícula de Química y Farmacia venía de recuperarse cuando llegó la ley.
Frente al promedio simple de las otras diecisiete carreras, su diferencia baja de +0,080 en 2007 a -0,244 en 2012, vuelve
a -0,029 en 2014 y queda cerca de cero hasta 2017 (Figura A9). Esa recuperación, prolongada en línea recta,
pasaría por +0,30 en 2017, donde QF está en cero: se detuvo en 2014, y el salto de 2018 no la continúa.

El event-study de la Figura A9 compara la matrícula de Química y Farmacia con el
promedio simple de las otras diecisiete, con 2017 como año base. Ese es el supuesto que el SDID evita, y el event-study
sirve para preguntar cuánto tendría que desviarse la tendencia de QF de la de ese promedio para que el salto desaparezca.
Los coeficientes previos se describen en el párrafo anterior; los de 2018 y 2019, +0,309 y +0,473, son los mayores de dieciocho.
Con el procedimiento de Rambachan y Roth (2023) sobre el promedio de 2018 y 2019 (+0,391) y la varianza agrupada por
carrera, el intervalo excluye el cero mientras el cambio de la tendencia diferencial posterior no supere unas dos veces el
mayor cambio observado antes de 2017, con la restricción de magnitudes relativas, y mientras su curvatura no supere unos 0,2
log puntos, con la de suavidad. La mayor observada en el período previo es 0,146, en el quiebre de 2012. Con errores
homoscedásticos, el intervalo original ya incluye el cero ([-0,100; 0,883]). Con una sola carrera tratada, ninguna de las dos
varianzas tiene cobertura garantizada, y por eso la inferencia descansa en los placebos.

**Versiones anteriores.** El Cuadro A2 resume las versiones del resultado distintas de la de la Sección V. La
registrada antes de estimar fechaba la ley en 2014 para la matrícula, con 2013 como año base: el efecto de 2014-2019 es
+0,239 log puntos (+27%), segundo de dieciocho por su tamaño y primero por el cociente de RMSPE posterior sobre previo, y
la separación viene de 2018 y 2019. Su detalle, con otros estimadores, otras composiciones del pool y el universo de 81
carreras genéricas, está en el apéndice en línea, junto con la matrícula con la ley en 2015, la cadena con instituciones y
las formas de medir la cadena anteriores al calendario.

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A1.** El pool de comparación (18 carreras) y los pesos del sintético de Química y Farmacia.

| Carrera | Matríc. 2013 | Matríc. 2019 | $\omega$ demanda | $\omega$ programas | $\omega$ matrícula | RMSPE pre, matrícula |
|------------------------------|---------:|---------:|---------:|----------:|----------:|----------:|
| Química y Farmacia | 792 | 1.539 | (tratada) | (tratada) | (tratada) | 0,086 |
| Derecho | 7.261 | 8.931 | 0,056 | 0,057 | 0,138 | 0,055 |
| Ingeniería en Construcción | 3.021 | 2.450 | 0,031 | 0,028 | 0,121 | 0,098 |
| Medicina Veterinaria | 1.514 | 2.466 | 0,072 | 0,049 | 0,121 | 0,082 |
| Medicina | 1.924 | 2.369 | 0,111 | 0,074 | 0,110 | 0,034 |
| Arquitectura | 2.289 | 2.737 | 0,109 | 0,045 | 0,107 | 0,027 |
| Contador Auditor | 5.430 | 5.318 | 0,030 | 0,051 | 0,091 | 0,091 |
| Psicología | 6.226 | 8.259 | 0,081 | 0,070 | 0,082 | 0,047 |
| Ingeniería Comercial | 9.109 | 8.269 | 0,024 | 0,102 | 0,068 | 0,048 |
| Obstetricia y Puericultura | 1.337 | 2.036 | 0,116 | 0,196 | 0,068 | 0,162 |
| Tecnología Médica | 2.330 | 2.826 | 0,079 | 0,073 | 0,043 | 0,033 |
| Odontología | 2.446 | 2.075 | 0,137 | 0,033 | 0,026 | 0,033 |
| Ingeniería Civil Industrial | 4.007 | 4.599 | 0,009 | 0,091 | 0,025 | 0,039 |
| Terapia Ocupacional | 2.167 | 2.923 | 0,090 | 0,056 | 0,001 | 0,242 |
| Enfermería | 8.147 | 6.341 | 0,000 | 0,030 | 0,000 | 0,093 |
| Fonoaudiología | 2.827 | 1.957 | 0,000 | 0,000 | 0,000 | 0,112 |
| Kinesiología | 5.190 | 4.061 | 0,018 | 0,024 | 0,000 | 0,227 |
| Nutrición y Dietética | 3.513 | 2.873 | 0,037 | 0,023 | 0,000 | 0,023 |

*Notas: pool de diecisiete carreras de control fijado antes de estimar. $\omega$ es el peso de cada donante en el sintético de Química y Farmacia de cada eslabón, con 2007-2014 como período previo (0 = no utilizado); en la demanda y la matrícula casi todo el peso de tiempo cae en 2014, y en programas, 0,78 en 2014 y 0,22 en 2013. RMSPE pre es el error de ajuste de la matrícula en 2007-2014 cuando la carrera se trata en el placebo in-space; el de QF (0,086) es el undécimo de dieciocho. En niveles de 2013, QF es la carrera más pequeña del pool. El pool aplica la regla de glosas simétrica, descrita en la Sección IV. Fuente: MINEDUC 2007-2025.*

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A2.** Otras versiones de la matrícula y de la cadena.

| Versión | Qué cambia frente a la principal | Resultado de QF |
|---|---|---|
| Cadena con fechas por eslabón | Programas y matrícula desde 2018, con 2007-2017 como período previo de esos eslabones | Pool: 1, 1, 1 y 1; p = 0,059. Universo: 3 de 34 y 2, 2 y 2 de 50; p = 0,088. p afinado 1/17 |
| Lo mismo, con la oferta desde 2017 o 2016 | Fecha de programas y matrícula | 1 o 2 en los cuatro; p = 0,111 |
| Matrícula con la ley en 2014 (registrada antes de estimarla) | Efecto promedio de 2014-2019, base 2013 | +0,239 (+27%); 2 de 18; cociente 1 de 18; universo 23 de 81 |
| Matrícula, promedio de 2015-2019 | Toda la ventana posterior en lugar de 2018-2019 | +0,145 (+16%); 3 de 18 con signo, 5 por tamaño absoluto |
| Cadena con instituciones, pool | Oferta como número de instituciones, con fechas por eslabón | 1, 1, 2 y 1 de 18; p = 0,111; se cumple |
| Cadena con instituciones, universo | Lo mismo, frente a cincuenta carreras | 2, 7 y 2 de 50; no se cumple |
| Suma de lugares (ley en 2014) | Lugares sumados, sin fechas por eslabón | 5 sobre un mínimo de 4; la segunda, 12; 1 de 17 |
| Orden de los años de quiebre | Fecha de quiebre de cada eslabón | Única de 18 con la oferta en logaritmo; falla en 50; única de 32 |
| Control sintético común | Pesos comunes a todos los eslabones | 3 de 18 (ajuste 2007-2013); 2 de 18 (2007-2014); matrícula 3 de 18 con el calendario |
| Menú afinado anterior | 315 especificaciones sin el ingreso y 1.260 con él (630 en el universo) | p afinado 1/18 y 1/17 (1/50 y 1/46 en el universo); la cadena de QF se cumple en 65 de las 315 |

*Notas: lugares de Química y Farmacia entre las carreras comparadas, por valor absoluto del efecto en las versiones de la matrícula registrada y con signo en las de la cadena. La versión principal es la cadena con una sola fecha de las Secciones V y VI (Cuadro 2). El detalle de la ley en 2014 y en 2015, de la cadena con instituciones y de las tres formas de mirar la cadena anteriores al calendario está en el apéndice en línea. Fuente: MINEDUC 2007-2019 y DEMRE.*

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A3.** La cadena de Química y Farmacia con cada ventana.

| Ventana | % en primera preferencia | Programas | Matrícula de primer año |
|---|--:|--:|--:|
| 2015-2016 | +3,40 (1) | +0,018 (6) | +0,012 (8) |
| 2015-2017 | +3,59 (1) | +0,029 (5) | +0,009 (7) |
| 2015-2018 | +4,45 (1) | +0,115 (2) | +0,079 (4) |
| 2015-2019 | +5,75 (1) | +0,172 (2) | +0,145 (3) |
| 2016-2017 | +3,50 (1) | +0,049 (4) | +0,010 (9) |
| 2016-2018 | +4,68 (1) | +0,157 (2) | +0,103 (4) |
| 2016-2019 | +6,25 (1) | +0,218 (2) | +0,180 (3) |
| 2017-2018 | +5,49 (1) | +0,212 (2) | +0,145 (4) |
| 2017-2019 | +7,31 (1) | +0,275 (2) | +0,234 (2) |
| 2018-2019 | +8,99 (1) | +0,387 (2) | +0,350 (1) |

*Notas: promedio de las brechas entre Química y Farmacia y su sintético en cada ventana, con el ajuste de la Sección V (2007-2014 como período previo y 2015-2019 como posterior), en puntos porcentuales para la fracción en primera preferencia y en logaritmo para programas y matrícula; entre paréntesis, el lugar de QF con signo entre las dieciocho carreras del pool, con los empates en contra. Con el período posterior cortado en 2017, que cambia el ajuste, la demanda de 2015-2017 es +3,57 (Sección VI). El ajuste previo no depende de la ventana: QF queda octava, cuarta y undécima. Si cada carrera elige su ventana en cada eslabón (1.000 combinaciones), el p afinado es 1/18 en el pool y 1/50 en el universo; sin la regla de ajuste, 1/18 y 3/50. Fuente: elaboración propia con los datos de la Sección IV.*

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A4.** Las medidas del menú de la búsqueda afinada (versión con fechas por eslabón).

| Eslabón | Medida | Qué mide | Pool | Universo |
|---------|----------------------|--------------------------------------|-----|------|
| Ingreso | Primer año (Cuadro 2) | Cambio del logaritmo del ingreso al primer año de titulación relativo a la mediana de las demás, de 2012-2014 a 2014-2019 | 23,7 | 18,7 |
|  | Cohorte de 2008 | Ingresos de los años 6 a 10 de la cohorte titulada en 2008 frente a los años 1 a 5, descontado el perfil de las cohortes 2000-2001 | 23,7 | -- |
|  | Cuarto año, horizonte fijo | Ingreso relativo al cuarto año de titulación, después de la ley frente a 2004 y 2012 | 0,0 | -- |
|  | Cuarto año, buscador | Ingreso promedio relativo al cuarto año, con tres ventanas anteriores a la ley (SDID) | 23,7 | 18,7 |
|  | Residuo de la reversión | Alza de la razón del primer año menos la que predice su caída entre 2006-2009 y 2012-2014 | 23,7 | 18,7 |
|  | Ingreso propio | Cambio del ingreso al primer año en pesos constantes, sin dividir por las demás | 23,7 | 18,7 |
| Demanda | Fracción en primera preferencia (Cuadro 2) | Entre quienes incluyen la carrera en su lista, porcentaje que la pone primera | 50,3 | 59,5 |
|  | La ponen primera y la repiten | Entre quienes la ponen primera, porcentaje que lista también otro programa de la carrera | 0,0 | 0,0 |
|  | Puntaje de la primera preferencia | Puntaje promedio de quienes la ponen primera | 25,1 | 47,6 |
|  | Seleccionados que la tenían primera | Entre los seleccionados en la carrera, porcentaje que la tenía en primera preferencia | 50,3 | 23,8 |
|  | Lista de espera | Postulantes en lista de espera por cupo ofrecido | 0,0 | 0,0 |
|  | No quedan y la repiten primera | Entre quienes la ponen primera y no quedan, porcentaje que la vuelve a poner primera al año siguiente | 12,6 | 0,0 |
|  | Primeras preferencias | Logaritmo del número de postulaciones en primera preferencia | 0,0 | 0,0 |
|  | Estimador: SDID (Cuadro 2) |  | 21,5 | 20,4 |
|  | Estimador: control sintético clásico |  | 21,5 | 30,6 |
|  | Estimador: diferencia de promedios | Promedio posterior menos promedio de 2007-2014 | 16,2 | 5,1 |
|  | Posterior 2015-2019 (Cuadro 2) |  | 18,0 | 20,4 |
|  | Posterior 2015-2017 | Antes de los programas nuevos | 21,5 | 17,0 |
| Oferta | Instituciones | Logaritmo del número de instituciones que dictan la carrera | 21,8 | 0,0 |
|  | Programas (Cuadro 2) | Logaritmo del número de programas (carrera, institución y región de la sede) con al menos cinco estudiantes de primer año | 21,8 | 21,8 |
|  | Programas, umbral uno | Igual, con al menos un estudiante | 21,8 | 21,8 |
|  | Programas por comuna | Igual, por comuna de la sede | 21,8 | 21,8 |
|  | Cupos | Logaritmo de los cupos de la carrera en el sistema centralizado | 7,3 | 21,8 |
|  | Aperturas sin logaritmo | Probabilidad binomial de abrir tantos programas desde la fecha, con la fracción de las aperturas de las demás carreras que cae en esos años | 21,8 | 21,8 |
|  | Capacidad de las aperturas | Porcentaje de la matrícula de primer año en programas abiertos ese año o el anterior | 21,8 | 21,8 |
| Matrícula | Logaritmo (Cuadro 2) | Logaritmo de la matrícula de primer año | 19,7 | 15,0 |
|  | Estudiantes | Matrícula de primer año relativa a su promedio de los tres años anteriores a la fecha | 19,7 | 22,4 |
| Fecha | 2016 | Inicio de programas y matrícula | 21,8 | 11,2 |
|  | 2017 |  | 18,7 | 22,4 |
|  | 2018 (Cuadro 2) |  | 18,7 | 22,4 |

*Notas: Pool y Universo: porcentaje de las especificaciones con esa medida en que se cumple la cadena de Química y Farmacia, entre las 10.584 del pool (17 carreras) y las 7.056 del universo (46 carreras con alguna medida del ingreso, que allí tiene cuatro; --, la medida no existe para sus carreras). En total se cumple en 19,7% y 18,7%. Las siete medidas de la demanda se combinan con los tres estimadores y los dos períodos posteriores, y las de la oferta y la matrícula se miden desde la fecha. Cuando QF queda primera o segunda con una medida en todas sus combinaciones, el porcentaje de esa medida lo fijan las demás dimensiones, y por eso se repite. (Cuadro 2) marca las medidas que usa también la cadena con una sola fecha de la Sección V; las fechas del menú son las de la versión con fechas por eslabón. Fuente: elaboración propia con los datos de la Sección IV.*

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A5.** Cada eslabón frente a su explicación rival.

| Eslabón | Explicación rival | Prueba | Resultado | Dónde |
|--------------|--------------|--------------------|--------------------|------|
| Shock laboral | Crecimiento del sector | Reparto de la demanda nueva entre aperturas por sobre el ritmo previo y mandato | El sector aporta 17% a 44% según el horario (23% a 28% con doce horas) | VII.A |
| Salario de contratación | Reversión a la media | Alza frente a la que predice la caída previa | Mayor residuo de diecisiete | VII.B |
| Salario de contratación | Auge salarial del sector | Ingreso del técnico en farmacia | 3% del alza de QF; baja frente a los técnicos de salud (descriptiva: sin punto anterior a la ley) | VII.B |
| Salario de contratación | Ya venía subiendo | Ingreso al cuarto año de titulación con tres ventanas previas (SDID) | 2 de 18 y 2 de 45; en el pool ya subía un poco antes de la ley (6 de 18), en el universo no (23 de 45) | VII.B |
| Salario de contratación | Movimiento del sistema | Ingreso al primer año frente al universo | 3 de 34 (4 de 34 con las ediciones de pandemia) | VI |
| Salario de contratación | Reversión a la media en el universo | Alza frente a la que predice la caída previa, en las 29 carreras con punto de 2006-2009 | 2 de 29, detrás de Artes (4 de 29 con la recta de cada placebo sin QF); Trabajo Social, primera con cualquiera de sus dos fichas | VI |
| Salario de contratación | Punto previo de dos fuentes | Las doce carreras de los informes del SIES, una sola fuente | 1 de 12 | IV |
| Salario de contratación | Las demás carreras titulan más | Alza frente a la que predice el crecimiento de los titulados de cada carrera | 2 de 17, detrás de Terapia Ocupacional (3 de 17 con la recta de cada placebo sin QF; 7 de 34 en el universo) | VII.B |
| Salario de contratación | Baja el denominador | Frente a las diez carreras de salud; ingreso de QF y mediana de las demás en pesos constantes | 1 de 10; la razón sube sobre todo porque la mediana real cae 14,3%; el ingreso real de QF, +1,8%, es el único de diecisiete que sube | VII.B |
| Demanda | Movimiento común de las carreras | Fracción en primera preferencia con SDID desde 2015\* | 1 de 18 y 2 de 50; 4 de 18 con promedios; 6 de 18 con control sintético clásico | V, VI |
| Demanda | Auge de la salud o de las ciencias | Fracción en primera preferencia en Bioquímica y Química | 12 y 6 de 18 | VI |
| Demanda | Fecha arbitraria | Fracción en primera preferencia con la ley fingida en 2009 y 2010 | 5 y 4 de 18, con el ajuste en el tercio peor | VI |
| Demanda | Caso de colusión (2013) | Año de quiebre | 2015 (peso 0,45; 2013-2014, 0,07) | VII.C |
| Demanda | Gratuidad (2016) | La misma medida por grupo de ingreso familiar | 1 de 18 en el 40% de mayores ingresos; alza desde 2015 | VII.C |
| Demanda | Programas nuevos que absorben postulantes | Serie sin quienes listan universidades que entran al sistema; la medida solo hasta 2017 | Primer escalón casi entero; la mitad del segundo es mecánica; hasta 2017, 1 de 18 y 3 de 50 | VI, VII.C |
| Demanda | Quienes la listaban de respaldo la omiten al subir el corte | Descomposición de Shapley de la fracción; la misma medida entre quienes alcanzaban el corte del año anterior | 73% del primer escalón por quienes la ponen primera; 1 de 18 entre quienes alcanzaban el corte | VII.C |
| Demanda | Reversión de un ciclo propio | Recuperación frente a la reversión del sistema centralizado | La mayor entre catorce carreras que cayeron | Apéndice en línea |
| Cupos y corte | Recorte de cupos | Descomposición de Shapley del alza del corte | 43,5 de 47,2 puntos por la fila de postulantes | Apéndice en línea |
| Oferta | Expansión general de las instituciones | Concentración de las aperturas | 3 de 18 | VII.D |
| Oferta | Expansión general de las instituciones | Peso en las vacantes de sus instituciones | 9 de 18; 3 de 18 sin normalizar | VII.D |
| Oferta | Shock de 2018 en las universidades que se expandieron | Aperturas de las demás carreras del pool en las seis universidades que abren QF (Cuadro A6) | Entre cero y tres por carrera en 2014-2019, frente a ocho de QF | VII.D |
| Oferta | Respuesta habitual a la demanda | Programas según la demanda rezagada en las otras 49 carreras\* | Residuo 3 de 50: abre más de lo que su demanda predice | VII.D |
| Oferta | El logaritmo del número de programas favorece a las carreras chicas | Aperturas contadas sin logaritmo; capacidad que agregan las aperturas (versión con fechas por eslabón) | 1 de 18 en las dos (2 de 50); con los cupos del sistema centralizado, 4 de 18, pero esos cupos suben por la entrada de cinco universidades al sistema | Apéndice |
| Oferta y matrícula | Decreto N°17 (2017) | Su fecha frente a la de las aperturas; la cadena en Bioquímica, que también recibió especialidades | Publicado con los programas de 2018 ya decididos; Bioquímica no completa la cadena (fracción en primera preferencia 12, programas 5 y matrícula 4 de 18) | V, VI |
| Matrícula | Expansión de la oferta previa a la ley | Ley fingida en 2009 y 2010 | La cadena no aparece: 5, 5 y 10 de 18 con la ley en 2009; 4, 4 y 7 con la ley en 2010 | VI |
| Matrícula | Tendencia previa extrapolada | Event-study con base 2017 y extrapolación lineal de la recuperación de 2012-2014 | La extrapolación pasaría por +0,30 en 2017, donde QF está en cero; el salto de 2018 no la continúa. HonestDiD se informa en el apéndice, con una varianza sin cobertura garantizada | VI, apéndice |
| Cadena completa | Tendencias propias de otras carreras | Control sintético con intercepto | Programas 3 de 18, detrás de Obstetricia y Terapia Ocupacional; la cadena no se cumple (p = 0,167) | VI |
| Cadena completa | Una carrera de comparación decisiva | Sin cada carrera del pool | QF primera o segunda en cada eslabón en las 17 versiones; la cadena se cumple en 14, y en las otras tres falla por el ajuste previo de la matrícula | VI |
| Cadena completa | Movimiento del sistema | Universo de cincuenta carreras\* | 3 de 34 en el ingreso, 2 de 50 en la demanda y 4 de 50 en programas y matrícula; única entre las cinco primeras en los cuatro (p = 0,088); Ingeniería en Control de Gestión queda entre las tres primeras en los otros tres, sin el ingreso medido y con el ajuste en el tercio peor en los tres | VI |
| Cadena completa | Movimientos independientes que coinciden | Intersección-unión con una sola fecha y período previo común\* | 1 de 17 en el ingreso; 1, 2 y 1 de 18 en demanda, programas y matrícula (p = 0,111) | V, VI |
| Cadena completa | Contrafactual ajustado con años posteriores a la ley | Período previo común, 2007-2014 | La matrícula no se mueve en 2015-2017 (7 de 18) y queda 1 de 18 en 2018 y en 2019 | V, VI |
| Cadena completa | Ventana elegida mirando a QF | Cada carrera elige su ventana en cada eslabón, entre las diez de dos años o más dentro de 2015-2019 (Cuadro A3) | p afinado 1/18 en el pool y 1/50 en el universo; sin la regla de ajuste, 1/18 y 3/50 (en el universo igualan o superan a QF Obstetricia e Ingeniería en Control de Gestión, con el ajuste en el tercio peor) | V, VI, apéndice |
| Cadena completa | Calendario y medidas elegidos mirando a QF | Placebos afinados en la versión con fechas por eslabón: cada carrera elige su mejor cadena entre 10.584 especificaciones (Cuadro A4) | p afinado 1/17 (1/18 sin el ingreso; 1/46 y 1/50 en el universo); ninguna carrera de control completa su cadena en el pool; sin la regla de ajuste, Obstetricia iguala a QF y el p pasa a 2/17 (2/18 sin el ingreso; 2/46 y 3/50 en el universo) | V, apéndice |

*Notas: lugares de Química y Farmacia entre las carreras comparadas, con signo en las pruebas de la cadena y por valor absoluto en las demás. \* Prueba o medida diseñada después de ver una primera versión que no separaba a QF; la versión anterior se informa en el texto o en este apéndice. Fuente: elaboración propia con los datos de la Sección IV.*

```{=latex}
\pedirespacio{14\baselineskip}
```

**Cuadro A6.** Aperturas de programas por carrera, 2008-2013 y 2014-2019.

| Carrera | Seis univ., 2008-13 | Seis univ., 2014-19 | Sistema, 2008-13 | Sistema, 2014-19 | Aporte, seis univ. | Cambio, seis univ. | Cambio, sistema |
|--------------------------------|---------:|---------:|---------:|---------:|---------:|---------:|---------:|
| Química y Farmacia | 2 | 8 | 3 | 8 | 0,56 | +0,47 | +0,41 |
| Obstetricia y Puericultura | 5 | 3 | 7 | 12 | 0,29 | -0,55 | -0,42 |
| Medicina Veterinaria | 0 | 2 | 5 | 4 | 0,10 | +0,10 | +0,14 |
| Medicina | 2 | 2 | 4 | 6 | 0,06 | -0,01 | +0,03 |
| Terapia Ocupacional | 6 | 1 | 27 | 12 | 0,04 | -0,61 | -2,02 |
| Tecnología Médica | 2 | 1 | 15 | 2 | 0,03 | -0,03 | -0,29 |
| Ingeniería Civil Industrial | 8 | 1 | 32 | 6 | 0,03 | -0,17 | -0,31 |
| Fonoaudiología | 5 | 2 | 36 | 8 | 0,02 | -0,21 | -1,01 |
| Ingeniería en Construcción | 1 | 1 | 17 | 5 | 0,01 | -0,02 | -0,35 |
| Derecho | 2 | 1 | 28 | 7 | 0,01 | -0,02 | -0,06 |
| Contador Auditor | 4 | 1 | 72 | 11 | 0,00 | -0,01 | -0,19 |
| Kinesiología | 2 | 0 | 35 | 3 | 0,00 | -0,02 | -0,25 |
| Ingeniería Comercial | 3 | 0 | 31 | 8 | 0,00 | -0,02 | -0,10 |
| Psicología | 2 | 0 | 31 | 8 | 0,00 | -0,03 | -0,09 |
| Arquitectura | 2 | 0 | 9 | 2 | 0,00 | -0,03 | +0,01 |
| Enfermería | 2 | 0 | 33 | 10 | 0,00 | -0,05 | -0,63 |
| Odontología | 3 | 0 | 12 | 1 | 0,00 | -0,09 | -0,17 |
| Nutrición y Dietética | 5 | 0 | 41 | 13 | 0,00 | -0,16 | -0,69 |

*Notas: un programa es una carrera dictada por una institución en una región; abre el primer año en que matricula al menos cinco estudiantes de primer año, sin haberlo hecho en ningún año anterior desde 2007. Seis universidades: las que abren un programa de QF entre 2014 y 2019, cuatro por primera vez (Autónoma, Bernardo O'Higgins, Católica del Maule y La Frontera) y dos en una región donde no dictaban la carrera (Andrés Bello y San Sebastián). Las cuatro primeras columnas cuentan aperturas en esas universidades y en todo el sistema. Aporte: matrícula de primer año de 2019 en los programas que esas universidades abren en 2014-2019, dividida por la matrícula de primer año de toda la carrera en 2013. Cambio: ese aporte menos el de 2008-2013 (matrícula de 2013 en los programas abiertos en 2008-2013, dividida por la de 2007), en las seis universidades y en todo el sistema. Ordenado por el aporte. Fuente: MINEDUC 2007-2019.*

```{=latex}
\makeatletter\renewcommand\fps@figure{H}\makeatother
```

![**Figura A1.** Química y Farmacia frente al pool, 2007-2026 (2013 = 100). Matrícula de primer año, programas, vacantes y titulados de Química y Farmacia (rojo) y de la carrera mediana del pool (gris), con el rango intercuartil de las diecisiete carreras de control. Las líneas y las franjas son las de la Figura 1; los círculos de 2026 vienen de la base de matrícula por programa. Las vacantes y los titulados llegan a 2025.](../output/figuras/evolucion_qf_indice_pool.png){width=100%}

![**Figura A2.** La cadena con todas las formas de medirla, en la versión con fechas por eslabón. Cada barra reparte las especificaciones de una carrera según qué tan cerca queda de completar su cadena con la regla del Cuadro 1: en rojo, las que la completan; en gris oscuro, las que dejan su peor eslabón justo fuera de la franja (tercera o cuarta en el pool, hasta el 20% superior en el universo); en gris medio, las que quedan más lejos, y en el gris más claro, las que tienen el ajuste previo en el tercio peor en algún eslabón y no cuentan. A la derecha, en cuántas especificaciones completa la carrera su cadena. Arriba, las diecisiete carreras del pool con el ingreso, entre 10.584 especificaciones; abajo, las 46 del universo con alguna medida del ingreso, entre 7.056, con las dos que más se acercan a Química y Farmacia y las demás juntas. El p afinado compara la mejor cadena de cada carrera, y la de Obstetricia, que completa 48, queda debajo de la de QF. Las medidas de cada eslabón están en el Cuadro A4.](../output/figuras/cadena_menu_completo.png){width=88%}

![**Figura A3.** Las especificaciones de la cadena de Química y Farmacia en el pool, en la versión con fechas por eslabón. Las 10.584 especificaciones, ordenadas por el nivel de la cadena de QF y agrupadas en 126 columnas de 84. Arriba, la fracción de cada columna en que la cadena de QF se cumple y en que QF queda primera o segunda, con el ajuste previo aceptable, en cada eslabón; abajo, la fracción de cada columna que usa cada medida (Cuadro A4). La cadena se cumple en las columnas de la izquierda.](../output/figuras/cadena_curva_menu_completo.png){width=100%}

![**Figura A4.** La cadena con placebos afinados, carrera por carrera, en la versión con fechas por eslabón. Cada fila es una carrera en su mejor cadena, la especificación en que su peor eslabón queda más arriba, entre las 10.584 del pool (arriba; las diecisiete carreras con el ingreso) y las 7.056 del universo (abajo; las 46 con alguna medida del ingreso), con su lugar en cada eslabón. Las carreras sin ninguna cadena con el ajuste previo aceptable aparecen con la de mayor suma de efectos estandarizados. Como cada carrera tiene su propia especificación, dos carreras pueden compartir un lugar. Las filas van ordenadas por el lugar del peor eslabón relativo al número de carreras del eslabón, que es lo que compara el p afinado. La franja es lo que exige la regla del Cuadro 1 (primera o segunda en el pool; el 10% superior en el universo) y los puntos huecos tienen el ajuste previo en el tercio peor. Del universo se muestran las trece carreras con su peor eslabón en la mitad de arriba.](../output/figuras/cadena_afinada_mejores_completo.png){width=100%}

![**Figura A5.** Ingreso al primer año de titulación relativo al pool. Ingreso promedio de cada carrera dividido por la mediana de las demás carreras de la misma edición, según los años en que se percibe. QF en rojo. La vertical marca la Ley 20.724 y el fondo gris, las ventanas con años de pandemia. Los puntos de 2006-2007 y 2006-2009 provienen del portal Futuro Laboral; el primero tiene agrupaciones de carrera algo distintas, y el segundo promedia las cohortes tituladas de 2005 a 2008 y se superpone con el primero.](../output/figuras/ingreso_1er_anio_qf_con_2009.png)

![**Figura A6.** Recuperación del ingreso al primer año frente a la caída previa. Caída de la razón del ingreso al primer año de titulación entre 2006-2009 y 2012-2014 y alza entre 2012-2014 y 2014-2019, en logaritmo, para las diecisiete carreras del pool; Química y Farmacia en rojo. La línea es la relación entre caída y alza estimada en las otras dieciséis carreras.](../output/figuras/reversion_ingreso_1er_anio_apendice.png)

![**Figura A7.** Química y Farmacia, Bioquímica y Química como primera opción. Porcentaje que pone la carrera en primera preferencia entre los postulantes que la incluyen en su lista, en las universidades que dictan cada carrera en el sistema centralizado todos los años entre 2007 y 2019 (siete para Química y Farmacia y seis para Bioquímica y para Química). La vertical separa la admisión 2014, cuyas listas se cerraron antes de la ley, de la 2015.](../output/figuras/cadena_fraccion_primera_sustitutos.png)

![**Figura A8.** Química y Farmacia como primera opción, por ingreso familiar del postulante. Porcentaje que pone la carrera en primera preferencia entre quienes la incluyen en su lista, con los postulantes de cada año divididos entre el 60% de menores ingresos y el resto según el tramo de ingreso bruto familiar de la ficha de inscripción; por el ancho de los tramos, el primer grupo cubre entre 54% y 68% de los inscritos según el año. La serie gris clara es el total. El sombreado marca la admisión 2015, la primera posterior a la ley, y la línea punteada, el inicio de la gratuidad en la admisión 2016.](../output/figuras/cadena_fraccion_primera_ingreso.png)

![**Figura A9.** Event-study de la matrícula de primer año con base 2017. Diferencia en logaritmo entre Química y Farmacia (rojo) y el promedio de las demás carreras del pool, con efectos fijos de carrera y de año; las líneas grises son los placebos, con cada carrera de control tratada por turno. La banda sombreada marca 2015-2017, años previos de la matrícula en que la demanda ya había subido. La línea punteada prolonga la recuperación de 2012-2014.](../output/figuras/cadena_calendario_event_study_2017.png)

![**Figura A10.** La versión con fechas por eslabón. Brecha de cada eslabón de Química y Farmacia (izquierda) y de Bioquímica, control negativo (derecha), frente a su contrafactual del SDID, estimado con las diecisiete carreras del pool desde la fecha de inicio del eslabón (línea punteada): la fracción en primera preferencia desde la admisión 2015, programas y matrícula desde 2018. El ingreso al primer año se muestra como el cambio del logaritmo de la razón frente a la edición de 2012-2014, en cada edición posterior. Las líneas y puntos grises son los placebos, y los números, el lugar de la carrera entre dieciocho en cada año (entre diecisiete en el ingreso). Un programa es una carrera dictada por una institución en una región, con al menos cinco estudiantes de primer año.](../output/figuras/cadena_calendario_qf_programas.png)

![**Figura A11.** La versión con fechas por eslabón, en el universo. Química y Farmacia frente a su contrafactual en cada eslabón, con las otras 49 carreras como donantes del SDID en la demanda, los programas y la matrícula, cada uno desde su fecha; en el ingreso al primer año, la razón frente a la mediana de las demás entre las 34 carreras con el punto de 2012-2014 reconstruido.](../output/figuras/cadena_qf_sintetico_universo.png){width=100%}
