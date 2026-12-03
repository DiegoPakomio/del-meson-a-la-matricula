# Criterio: la cadena con placebos afinados por la misma regla que Química y Farmacia, la potencia de la ley fingida y el ingreso medido como residuo de la reversión

**Estado:** aprobado por Diego el 2026-10-07 ("dale"), sin cambios al menú, antes de correr nada. **Script:** 119.
**Hallazgo:** 1cn. **Origen:** referato simulado del 2026-10-07 (`feedback/referato_simulado_2026-10-07.md`): R1.1, el
único bloqueante, más R1.3, R1.5 y R1.2, que se responden con los mismos insumos. Triage en `docs/decisiones.md` §1j.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). La rival que sigue en pie es la búsqueda de
especificación: el calendario de la oferta, la medida de la oferta y la medida de la demanda se eligieron mirando a QF
(Sección V lo declara), y los placebos se evalúan solo con lo que se eligió para QF. Si cualquier carrera del pool,
con la misma libertad de elegir, consigue una cadena como la de QF, la cadena no distingue a QF. La prueba robustece los
tres eslabones con series anuales frente a esa rival. Los análisis de las partes B y C robustecen la falsificación y el
eslabón del ingreso; la parte D es descriptiva.

## Parte A. La cadena con placebos afinados (R1.1 y R1.3)

### La idea

La inferencia por placebos compara a QF con las carreras de control tratadas por turno. Eso es válido si el estadístico
de QF y el de cada placebo se calculan con la misma función de los datos. Hoy no lo es: el de QF sale de la
especificación que se eligió para QF entre varias, y el de cada placebo, de esa misma especificación. Se corrige
aplicando a cada carrera, QF incluida, la misma regla de elección sobre el mismo menú. Bajo la nula de que QF es
intercambiable con las carreras de control, el lugar del estadístico afinado de QF entre los afinados de todas es un p
de permutación válido, por mucho que el menú sea grande. El precio es potencia: cuantas más especificaciones, más alto
queda el mejor resultado de cada placebo. Ferman, Pinto y Possebom (2020, *Journal of Policy Analysis and Management*
39(2): 510-532) muestran que en control sintético, con pocos años previos, elegir entre especificaciones habituales sube
mucho la probabilidad de un resultado significativo por azar; es el problema que esta prueba descuenta.

### El menú: todo lo que se probó para QF en los tres eslabones con series anuales

| Dimensión | Opciones | Dónde se probó para QF |
|---|---|---|
| Fecha de programas y matrícula (comparten fecha, como en 1cd) | 2016, 2017, 2018 | 1cd y 1cm (2018 principal; 2016 y 2017 como sensibilidades) |
| Medida de la oferta (log) | instituciones; programas; cupos del sistema centralizado | 1bm y 1cd (instituciones), 1ch (programas; cupos como sensibilidad del universo) |
| Medida de la demanda, desde la admisión 2015 | las siete de 1bi: (b) "plan A"; (a) repite la carrera; (d) puntaje de la 1a preferencia; (e) seleccionados que la tenían 1a; (e) lista de espera por cupo; (f) no quedan y la vuelven a poner 1a (2015-2018); log de las primeras preferencias | 1bh y 1bi |

Son 3 × 3 × 7 = 63 especificaciones. Lo demás queda fijo, porque no se eligió mirando a QF o porque responde al
calendario institucional: la demanda desde la admisión 2015 (la primera posterior a la ley), el pool congelado de 18,
el SDID (preregistrado el 2026-08-16, `docs/preregistro_scm_matricula.md`), QF fuera de los donantes de cada placebo,
el orden con signo, la regla de ajuste (tercio peor = no concluyente) y la matrícula en log de primer año.

Fuera del menú, declarado: las fechas de la matrícula en 2014 y 2015 (versiones de la matrícula sola, anteriores a la
cadena; con la demanda desde 2015, una oferta fechada en 2015 o antes no puede responder a ella) y la oferta en niveles
(1bl usó otra prueba, el año de quiebre).

### La regla de elección, igual para las 18 carreras

Para cada carrera c y especificación s:

1. Se estima el SDID de c en cada eslabón k (demanda, oferta, matrícula) con los donantes de siempre (las otras 16 y sin
   QF si c es un placebo; las 17 si c es QF).
2. Lugar r_k(c, s): posición de c entre los 18 efectos con signo de esa especificación, el mayor primero; los empates
   cuentan en contra de c. Ajuste f_k(c, s): posición de su error previo entre los 18.
3. La cadena de c en s tiene nivel q(c, s) = máx_k r_k(c, s) / 18 si su ajuste está fuera del tercio peor (12 o mejor)
   en los tres eslabones; si no, q(c, s) = 1.

**Estadístico afinado:** Q(c) = mín_s q(c, s), la mejor cadena que c consigue en el menú.

**p afinado de la cadena:** número de carreras con Q(c) ≤ Q(QF), QF incluida, dividido por 18. Los empates cuentan en
contra de QF.

**Lectura, fijada ahora:**
- **Resiste la búsqueda de especificación** si el p afinado es ≤ 2/18 = 0,111, el nivel de cada eslabón en la regla
  principal. Como Q(QF) = 1/18 en la especificación del paper (1, 1 y 1; 1ch), resiste si a lo sumo una carrera de
  control queda primera en los tres eslabones en alguna especificación del menú, con ajuste aceptable.
- **No resiste** si dos o más carreras de control lo logran.

### Secundarios

1. **Fuerza afinada.** F(c, s) = suma de los tres efectos de c divididos por la desviación estándar de los efectos de
   las 17 carreras distintas de QF en ese eslabón y esa especificación (la convención de 1cd). F*(c) = máx_s F(c, s).
   Lugar de QF entre 18, con empates en contra; se informan la segunda y el margen.
2. **Con el ingreso (cuatro eslabones, 17 carreras con todos los datos).** Se agregan al menú las tres mediciones del
   ingreso fijadas de antemano en septiembre: el cambio al primer año de 1t (la del paper), la cohorte de 2008 de 1q y
   el cuarto año de 1r. 63 × 3 = 189 especificaciones; regla, estadístico y lectura iguales, con p ≤ 2/17. Se declara
   que QF queda primera con 1t y con 1q, de modo que solo una carrera que la supere con 1r puede empatarla.
3. **Curva de especificaciones.** Para las 63 especificaciones: lugares de QF en cada eslabón, su ajuste y si la cadena
   se cumple. Para cada carrera de control: en cuántas especificaciones se cumple su cadena y cuál es su mejor. Figura:
   q(QF, s) ordenado, con una fila por dimensión que marca la opción de cada especificación.
4. **La oferta como capacidad en el pool (R1.3).** De la curva se informa aparte la especificación con cupos del sistema
   centralizado y fecha 2018, con "plan A": lugares, ajustes y si la cadena se cumple en el pool. En el universo ya está
   (cupos 4 de 50, 1ch). Se informa sea cual sea el resultado.
5. **El universo de 50.** La misma prueba con las 50 carreras de 1bo, sus donantes y la regla del universo (ajuste fuera
   de los lugares 34 a 50; nivel q = máx_k r_k / 50). Menú: las tres fechas y las tres medidas de oferta, y en la demanda
   las siete medidas de 1bi construidas con las reglas de `docs/criterio_bateria_demre.md` (Archivo D, vía regular,
   ocho primeras posiciones, universidades con la carrera en el sistema los trece años). Si una medida no puede
   construirse para alguna carrera, esa combinación queda sin dato para ella y compite con las demás. **Lectura:** resiste
   si el p afinado es ≤ 5/50 = 0,10.

## Parte B. La potencia de la ley fingida (R1.5)

La ley fingida falla en parte porque con datos hasta 2014 la demanda tiene tres o cuatro años previos y su ajuste cae en
el tercio peor (1cm). La pregunta es si con esas mismas ventanas la cadena verdadera se habría detectado. Se corre la
cadena real (pool, tres eslabones, programas, especificación del paper) con las ventanas de cada ley fingida corridas a
las fechas reales:

| Espejo de | "Plan A": previo / posterior | Programas y matrícula: previo / posterior |
|---|---|---|
| Ley fingida en 2009 | 2012-2014 / 2015-2019 | 2012-2017 / 2018-2019 |
| Ley fingida en 2010 | 2011-2014 / 2015-2018 | 2011-2017 / 2018 |

**Lectura:** si la cadena real se cumple por la regla principal con las ventanas de una ley fingida, esa ley fingida
tenía potencia y su fracaso informa. Si no se cumple, esa ley fingida no informa, y la falsificación de la Sección VI
descansa en Bioquímica y Química.

## Parte C. El ingreso medido como residuo de la reversión, fuera de la muestra (R1.2)

En 1ag (script 58) el residuo de cada carrera ya es fuera de la muestra: su recta se ajusta con las otras 16. Pero las
rectas de los placebos incluyen a QF. Aquí, como en los demás placebos del paper, QF queda fuera de ellas: para cada
carrera de control la recta se ajusta con las otras 15 distintas de ella y de QF, y para QF con las 16 de siempre.
(Corregido el 2026-10-07, antes de correr: la versión aprobada decía que los residuos de 1ag eran dentro de la
muestra, lo que es falso según el script 58; el cálculo de esta parte no cambia.) **Lectura:** se informa el
lugar de QF y el p de la cadena con ese residuo como estadístico del eslabón del ingreso.

## Parte D. Descriptivo: la matrícula de 2018-2019 en programas nuevos (R2.2)

Matrícula de primer año de QF en 2018 y 2019 en programas (carrera × institución × región) que no existían en 2017,
frente a las brechas del SDID de esos años (319 y 490, 1ck). Sin regla.

## Lo que se sabe antes de fijar esto

- **Especificación del paper:** QF 1, 1 y 1 de 18 (ajustes 8, 3 y 8), p de la cadena 0,059 con el ingreso (1ch).
- **Otras especificaciones de QF ya vistas:** con instituciones y fecha 2018, 1, 2 y 1 (sobre QF, Obstetricia, con
  ajuste 18 de 18; 1cd); con programas y fechas 2017 y 2016, 1, 2, 2 y 1, 2, 1 (1cm). En el universo, cupos 4 de 50 (1ch).
- **Las siete medidas de demanda para QF** (1bi, ordenadas por tamaño absoluto): (b) 1 (ajuste 8), (a) 6 (5), (d) 1
  (14), (e) seleccionados 1 (12), (e) lista de espera 16 (12), (f) 5 (16), primeras preferencias 7 (16). Con signo
  nunca se ordenaron todas.
- **Ingreso:** 1t, +0,174, 1 de 17; 1q, +0,146, 1 de 17; 1r, cambio +0,088, 3 de 17. Residuo de 1ag, +0,162, 1 de 17.
- **Carreras de control:** su mejor especificación nunca se buscó. Se sabe que Obstetricia y Terapia Ocupacional quedan
  sobre QF en programas con control sintético con intercepto y que son las de mayor crecimiento previo (1cj, 1cm), y que
  Obstetricia es segunda en "plan A" y queda sobre QF en instituciones con el peor ajuste del pool (1cd).
- La versión ampliada de la batería de demanda para el universo nunca se construyó.

## Guardas

- Especificación del paper: lugares 1, 1 y 1, fuerza de tres eslabones de QF 10,26 (1cm) y de cuatro 12,46.
- Instituciones con fecha 2018: 1, 1, 2 y 1 (1cd). Programas con 2017 y 2016: los lugares de 1cm.
- Las siete medidas de demanda reproducen los ATT de QF de 1bi (+5,7; +2,3; +14,9; +11,2; +0,14; +1,8; +0,204).
- Ingreso: 1t, 1q y 1r reproducen +0,174, +0,146 y +0,088; la recta de 1ag, +0,032 + 0,164 × caída.
- Universo: la especificación del paper reproduce 1ch (2, 2 y 2 de 50) y la de cupos, 4 de 50.

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- **Resiste en el pool:** la Sección VI informa el p afinado junto al de la especificación del paper, y la Sección V
  dice una vez que la inferencia da a cada carrera de control la misma búsqueda; la curva de especificaciones va al
  apéndice. Si resiste también en el universo, igual.
- **No resiste:** la Sección VI informa el p afinado como la inferencia de la cadena y dice qué carreras consiguen una
  cadena completa eligiendo su especificación. El resultado pasa a describir la secuencia de QF; cómo se reorganiza el
  paper lo decide Diego. No se agregan pruebas para recuperarlo.
- **Cupos en el pool (R1.3):** entra al párrafo de robustez de la Sección VI con su resultado.
- **Parte B:** una oración en la falsificación de la Sección VI, según su lectura.
- **Parte C:** una oración en el párrafo del ingreso de la Sección VI.
- **Parte D:** una oración en VII.E, si Diego la quiere.

## Límites

- El p afinado es válido si el menú contiene todas las opciones entre las que se eligió la de QF. Las que quedan fuera
  están declaradas arriba; agregar opciones solo lo vuelve más conservador.
- Con 63 especificaciones y 17 carreras de control, la prueba pierde potencia. Si no resiste, no se distingue entre
  "la cadena de QF no es rara" y "la prueba no puede verla"; la parte B ayuda a leerlo.
- Las medidas de demanda están correlacionadas (b y e miden el lugar que se le da a la carrera), así que el menú efectivo
  es menor que 63.
- Piso del p: 1/18 en el pool, 1/17 con el ingreso y 1/50 en el universo.
