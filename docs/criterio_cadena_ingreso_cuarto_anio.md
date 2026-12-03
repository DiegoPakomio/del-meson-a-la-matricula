# Criterio: la cadena con calendario con el ingreso al cuarto año de titulación como eslabón del ingreso

**Estado: NO ADOPTADO.** Propuesto el 2026-10-07 y descartado por Diego el mismo día, sin correr: el eslabón de la cadena sigue siendo el ingreso al primer año, y el ingreso entra al universo con esa misma medida (`docs/criterio_cadena_universo_ingreso_primer_anio.md`). El cuarto año queda como versión adicional (1cr).

**Decisión de Diego (2026-10-07), tomada después de ver 1cr:** el eslabón del ingreso de la cadena pasa a ser el ingreso
promedio al cuarto año de titulación (la medida de 1cr), en el pool y en el universo, porque es la cifra que publican el portal
mifuturo (por carrera e institución) y la prensa: hasta 2014 la prensa publicó solo el ingreso al cuarto año del buscador, y de
la edición 2016-2017 también publicó solo ese (`archivo/docs/busqueda_datos_empleabilidad_publicos.md`, noveno barrido). El
ingreso al primer año (1t) deja de ser eslabón y queda en VII.B como la medida del salario de contratación. La medida misma se
fijó antes de abrir los valores (`docs/criterio_ingreso_4to_anio_ediciones_previas.md`); lo que se decidió después de verla es
que sea el eslabón. La inferencia afinada ya incluye las cuatro formas de medir el ingreso en su menú (1cr, parte C), así que el
p afinado descuenta esa elección.

## Qué se corre

**A. La cadena principal en el pool de 18.** Ingreso al cuarto año (SDID desde la ventana 2014-2016, con 2009-2011, 2010-2012
y 2011-2013 como previas; la tabla de 1cr, 18 carreras), "plan A" desde la admisión 2015, programas (carrera × institución ×
región, al menos cinco estudiantes) y matrícula desde 2018. Todos con SDID, orden con signo, empates en contra de QF y QF fuera
de los donantes. Regla de siempre: cada eslabón se cumple si QF queda primera o segunda de 18 con el ajuste previo fuera del
tercio peor (lugar 12 o mejor); la cadena se cumple si se cumplen los cuatro, y su p es el mayor de los cuatro. Se informa la
fuerza (suma de los efectos estandarizados) y el lugar de QF.

**B. La cadena en el universo.** Los mismos cuatro eslabones. Demanda, programas y matrícula quedan como están, entre las 50
carreras (2 de 50 cada uno); el ingreso, entre las 45 que tienen dato en las siete ventanas (1cr). Solo pueden completar la
cadena las 45 con ingreso; las otras cinco (Antropología, Biología, Ingeniería Civil Ambiental, Ingeniería en Control de Gestión
e Ingeniería en Matemática y Estadística) siguen como donantes y como placebos en los otros tres eslabones. Regla: entre las
cinco primeras de 50 en demanda, programas y matrícula, y entre las cuatro primeras de 45 en el ingreso (10% de n), con el
ajuste fuera del tercio peor (lugar 33 de 50, 30 de 45). p de la cadena: el mayor de los cuatro lugares divididos por su n. Se
informa la fuerza sobre las 45.

**C. La robustez de la cadena (la de 1cj) con el eslabón nuevo, en el pool:**
- Control sintético con intercepto en los cuatro eslabones, ahora también en el ingreso (en 1cj el ingreso no cambiaba).
- Sin cada carrera: se saca una de las 17 de comparación y se repite la prueba completa (QF y 16).
- Tendencias previas: cociente entre el efecto y el error de ajuste previo, y exclusión de los placebos con error previo
  cuadrático mayor a cinco veces el de QF, en los cuatro eslabones.

**D. La inferencia afinada.** En el pool, el menú con el ingreso (las cuatro formas de medirlo × 315) sobre las 18 carreras:
Derecho, que no tiene ingreso al primer año, compite solo con las especificaciones del cuarto año. En el universo, la cadena de
cuatro eslabones de 1cr (315 especificaciones, 45 carreras). Regla de 1cn: resiste si a lo sumo 2 de 18 en el pool y a lo sumo
4 de 45 en el universo tienen una mejor cadena igual o mejor que la de QF.

**E. Falsificación (la de 1cm).** La ley fingida en 2009 y 2010 no puede llevar el ingreso, porque la primera ventana es
2009-2011: queda como en 1cm, sin ingreso. Bioquímica y Química como control negativo: si tiene ingreso al cuarto año en las
siete ventanas, se agrega el eslabón; si no, queda como en 1cm.

**No se repite:** la potencia de la prueba (1cq; no sostiene ninguna afirmación del paper), HonestDiD (solo matrícula), la
cadena con cada eslabón dependiente del anterior (1ci, sin ingreso) y la oferta sin logaritmo (1co).

## Lo que se sabe antes de fijar esto

- **El eslabón nuevo (1cr):** QF +0,110, 2 de 18 (ajuste 4) en el pool; +0,154, 2 de 45 (ajuste 2) en el universo. Por eso,
  si los otros tres eslabones siguen 1 de 18, **el p de la cadena en el pool pasa de 0,059 a 0,111**: el ingreso deja de ser
  el eslabón más fuerte (1t, 1 de 17) y pasa a ser el más débil. En el universo, el p de la cadena sería 2/45 = 0,044 (antes
  0,04 con tres eslabones).
- En el pool QF ya subía un poco antes de la ley (6 de 18), el lugar 2 depende de la agregación (3 o 4 en cuatro de seis
  sensibilidades) y la reconstrucción exagera el alza posterior frente a la cifra oficial (1cr).
- Los otros eslabones (Cuadro 1): "plan A" +5,75, 1 de 18 (ajuste 8); programas +0,319, 1 de 18 (3); matrícula +0,328, 1 de
  18 (8); en el universo, 2 de 50 en los tres (ajustes 27, 23 y 2).
- La inferencia afinada con la medida en el menú: 1 de 17 en el pool y 1 de 45 en el universo (1cr).
- 1cj con el primer año: con control sintético con intercepto la cadena no se cumple (programas 3 de 18); sin cada carrera se
  cumple en 16 de 17; con cociente y exclusión, QF primera en los cuatro.

## Guardas

- La tabla del ingreso reproduce 1cr: QF +0,110, 2 de 18, ajuste 4; en el universo +0,154, 2 de 45, ajuste 2.
- Los otros tres eslabones reproducen el Cuadro 1 en el pool y en el universo.
- Con el ingreso al primer año en lugar del cuarto año, el script reproduce la cadena del Cuadro 1 (p 0,059) y los resultados
  de 1cj.
- Si alguna guarda no se cumple, el script se detiene y se informa antes de seguir.

## Lectura, fijada ahora

- **Se cumple en el pool y en el universo:** el Cuadro 1 cambia la fila del ingreso por el cuarto año, con sus efectos y
  lugares en el pool y en el universo, y el p de la cadena que resulte.
- **No se cumple en el pool o en el universo:** se informa así, con el eslabón que falla. Diego decide si el ingreso al cuarto
  año sigue siendo el eslabón.
- La robustez y la falsificación se informan sea cual sea el resultado, como en 1cj y 1cm.

## Qué cambia en el manuscrito (fijado ahora, si la cadena se cumple)

- **Cuadro 1:** la fila del ingreso pasa a "Ingreso al cuarto año de titulación", desde la ventana 2014-2016, con pool y
  universo; p de la cadena y p afinado nuevos; notas reescritas (sin "el universo no tiene ingreso").
- **Resumen, I, V, VI y VIII:** el eslabón del ingreso es el ingreso promedio al cuarto año de titulación, la cifra que publican
  el portal y la prensa; el universo pasa a tener los cuatro eslabones; los números que cambien.
- **La declaración de lo elegido después de ver los datos** (I, V y el párrafo de la inferencia afinada): donde hoy dice "el
  calendario y las medidas de la oferta y la demanda", dirá "el calendario y las medidas de los eslabones", sin relato del
  proceso. Esta redacción la aprueba Diego.
- **III y VII.B:** el ingreso al primer año queda como la medida del salario de contratación (1t), y el cuarto año, como el
  eslabón de la cadena; VII.B informa 1cr con sus tres matices una sola vez.
- **Robustez de VI, Cuadro A2 y la figura de la cadena:** con el eslabón nuevo.
- **"A mitad de carrera"** se reemplaza por "al cuarto año de titulación" (decisión de Diego, 2026-10-07).

## Límites

- El universo con ingreso tiene 45 carreras: las cinco sin dato no pueden completar la cadena. Dos de ellas superan a QF en un
  eslabón del universo de 50 (Biología en programas e Ingeniería en Control de Gestión en "plan A"), y su salida favorece a QF
  en la fuerza y en la búsqueda afinada; se informa.
- Los tres matices de 1cr: QF ya subía un poco en el pool, el lugar depende de la agregación y la reconstrucción exagera el alza.
