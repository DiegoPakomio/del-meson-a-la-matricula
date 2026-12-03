# Criterio: la búsqueda afinada con todas las medidas de cada eslabón

Propuesto y aprobado por Diego el 2026-10-10 ("confío en tu criterio"): opción 1 (el menú completo es la inferencia del paper, resista o no) y la figura en el cuerpo como Figura 3. Nace de la revisión de un amigo de Diego (2026-10-10). Pidió tres cosas:
- "tirarle bombas nucleares al modelo";
- buscar más maneras lógicas de medir cada eslabón;
- presentar como figura principal la de todas las simulaciones, con el ingreso al cuarto año entre las medidas.

Script 130 (la búsqueda) y 131 (la figura), hallazgo 1cv. Usa medidas que calcula el script 129
(`docs/criterio_medidas_ingreso_y_demanda.md`), así que corre después de él. Se sube aprobado y antes de correr.

## Lo que ya existe

La inferencia del paper es el p afinado (1cn, 1cp, 1cr, 1cs). Cada carrera elige su mejor cadena dentro de un menú de
especificaciones, y el p es la fracción de carreras cuya mejor cadena queda igual o mejor que la de QF.

**El menú vigente.**
- Fecha de programas y matrícula: 2016, 2017 o 2018.
- Oferta: instituciones; programas con tres definiciones; cupos.
- Demanda: siete medidas, con tres estimadores (SDID, control sintético clásico, diferencia de promedios).
- Ingreso en el pool: cuatro medidas:
  - 1t, el primer año, que es la del paper;
  - 1q, la cohorte de 2008;
  - 1r, el cuarto año con horizonte fijo;
  - 4a, el cuarto año con las ediciones del buscador anteriores a la ley.
- Ingreso en el universo: 1t y 4a.

**El tamaño.** Son 1.260 especificaciones en el pool y 630 en el universo, y el p afinado es 1/17 y 1/46.

**Por qué la figura no muestra el cuarto año.** El ingreso al cuarto año ya está en la búsqueda dos veces (1r y 4a); en el
universo, la mejor cadena de QF lo usa (1cs). La Figura A3, en cambio, es la curva de las 63 especificaciones de 1cn, sin el
ingreso, y por eso no lo muestra.

## La rival

La medida de cada eslabón pudo elegirse mirando a QF. El p afinado responde dándole a cada carrera de control su mejor cadena,
y mientras más grande el menú, más oportunidades tienen las demás.

**En el pool.** En su mejor especificación, QF ya queda primera en los cuatro eslabones (1, 1, 1 y 1; Figura A4). Su nivel
es el mínimo posible, así que agregar medidas no puede mejorar su p: solo puede empeorarlo, si otra carrera encuentra una
cadena tan buena.

**En el universo.** El nivel de QF es 2 de 45 y puede bajar, igual que el de las demás.

Agrandar el menú es entonces la prueba más dura disponible, y en el pool no puede favorecer a QF.

## Lo que se agrega

En cada eslabón se agregan medidas de lo mismo que responden a una rival ya planteada. No se agrega otro estimador para
programas y matrícula: Diego decidió no correrlo en la novena corrida (`docs/decisiones.md` §1k, R1.1).

**Demanda.** Ventana 2015-2017, además de 2015-2019, para las siete medidas y los tres estimadores (Parte D del script 129).
La rival es que el efecto de 2015-2019 incluye el escalón de 2018-2019, en parte mecánico (1bl).

**Oferta.** Se agregan dos medidas de 1co (script 120), calculadas para cada fecha del menú:
- las aperturas contadas sin logaritmo, con la cola binomial de las aperturas posteriores a la fecha;
- la capacidad que agregan, con su SDID desde la fecha.

La rival es la base chica: QF es la carrera más chica del pool desde 2010 (1cm), y el logaritmo agranda los cambios de las
carreras chicas.

**Matrícula.** Se agrega la medida en número de estudiantes: el SDID en niveles desde la fecha, dividido por la matrícula
media de la carrera en los tres años anteriores a la fecha, para que se pueda comparar entre carreras. Responde a la misma
rival de la base chica, en el último eslabón.

**Ingreso.** Se agregan dos medidas, en el pool y en el universo:
- El residuo de la reversión: en el pool, el de 1ag con los diecisiete; en el universo, el de la Parte C del script 129,
  con las carreras que tengan los dos puntos. Responde a la reversión a la media.
- El cambio del propio ingreso, sin dividir por las demás (B3 del script 129). Responde a la rival de que la razón sube
  porque baja el denominador.

**Tamaño del menú completo.**
- Pool: 3 fechas × 7 ofertas × 42 demandas (7 medidas × 3 estimadores × 2 ventanas) × 2 matrículas = 1.764 especificaciones
  con tres eslabones. Con seis medidas del ingreso son 10.584, con diecisiete carreras.
- Universo: 1.764 con tres eslabones. Con cuatro medidas del ingreso son 7.056, con las carreras que tengan al menos una.

## Estadístico, reglas y umbrales

Los de 1cn, 1cp y 1cs, sin cambios:
- el nivel de cada carrera en cada especificación es el peor de sus eslabones, en lugar relativo;
- el p afinado es la fracción de carreras con un nivel igual o mejor que el de QF, con los empates contados en contra.

**La regla de ajuste.** La misma regla de ajuste previo, salvo en las medidas sin período previo comparable. Esas son la
diferencia de promedios y la cola binomial, como ya pasaba con la diferencia de promedios en 1cp.

**Resiste si:**
- en el pool con tres eslabones, p ≤ 2/18;
- en el pool con cuatro, p ≤ 2/17;
- en el universo con tres, p ≤ 5/50;
- en el universo con cuatro, a lo sumo el 10% de las carreras con ingreso.

## La decisión que se toma antes de correr (Diego)

**Opción 1 (recomendada):** el menú completo pasa a ser la inferencia del paper, resista o no. Es la prueba más dura, y en el
pool solo puede perjudicar a QF, así que elegirla no es buscar un resultado.

**Opción 2:** el menú completo se informa como robustez, y la inferencia sigue siendo la de 1.260 y 630.

**Lectura fijada con la opción 1.**
- Si resiste: V describe el menú una vez, con sus dimensiones y su número de especificaciones, y VI informa el p afinado.
  El resumen, I y VIII lo recuerdan con el dato, y los menús de 1.260 y 630 pasan al apéndice como versión anterior, en una
  oración.
- Si no resiste: VI informa que con el menú completo la cadena no resiste, con el p, las carreras que completan su cadena y
  la especificación con que lo hacen. El resumen, I y VIII dan ese p. El menú no se recorta después de ver el resultado.

**Lectura con la opción 2.** VI informa el p del menú completo en la robustez, en una oración, resista o no.

## La figura

La pide el amigo, y no agrega ninguna estimación. La curva de QF va sobre todas las especificaciones del pool con cuatro
eslabones, ordenadas por el nivel de la cadena de QF:
- arriba, el lugar de QF en cada eslabón;
- abajo, la opción de cada dimensión, con el ingreso entre ellas (las seis medidas, el cuarto año incluido).

Con más de diez mil especificaciones, las columnas se agrupan y la figura se muestra como borrador antes de llevarla al
manuscrito. Junto a la curva, cada carrera muestra en qué fracción de las especificaciones se cumple su cadena. Esa es la
comparación que hace el p afinado, y sin ella la curva muestra solo a QF.

**Dónde va (Diego).** Recomendación: en el cuerpo, como Figura 3, en VI junto al p afinado. Reemplaza a la Figura A3, y la
Figura A4 se rehace con el menú completo y queda en el apéndice.

La fracción en primera preferencia sigue siendo la medida de la demanda del paper (Cuadro 2 y Figuras 1 y 2). En la curva
es una de las siete.

## Guardas (detienen el script si fallan)

Restringido a las opciones del menú vigente, el script reproduce:
- 945 especificaciones: 1/17 (1cp);
- 1.260: 1/17, con la mejor cadena de QF 1, 1, 1 y 1 (1cr);
- 315 con tres eslabones: 1/18 en el pool y 1/50 en el universo (1cp);
- 630 en el universo: 1/46 (1cs).

Las aperturas y la capacidad con fecha 2018 reproducen 1co: QF 1 de 18 y 2 de 50 en las dos.

## Declaración de lo que ya se sabe

- Se conocen los lugares de QF con:
  - las aperturas sin logaritmo y la capacidad, con fecha 2018 (1co);
  - el residuo en el pool (1ag);
  - las medidas 1q, 1r y 4a del ingreso.
- No se conocen:
  - esas medidas con las fechas 2016 y 2017;
  - la matrícula en número de estudiantes de ninguna carrera;
  - ninguna cadena del menú completo, ni de QF ni de las demás.
