# Criterio fijado antes de correr: ¿la fracción que pone QF primera sube por el denominador?

**Estado:** aprobado por Diego el 2026-10-06, antes de correr. **Script:** 103. **Origen:** referato simulado
del 2026-10-06, comentario R2.1. Pasa el filtro de alcance (`docs/decisiones.md` §14): enfrenta el eslabón de la demanda
con una explicación rival que sigue en pie.

## Por qué

La medida de demanda que separa a QF es, entre quienes incluyen la carrera en su lista, la fracción que la pone primera
(1bi a 1bk, Sección VII.C). Sea A el número de postulantes que ponen QF primera y B el de quienes la listan solo de
respaldo, en otra posición. La fracción es A / (A + B).

Los postulantes chilenos omiten de su lista los programas donde tienen poca probabilidad de admisión (Larroucau y Ríos,
documento de trabajo citado como 2020). Desde la admisión 2014 el corte de QF sube (1bp). La rival: los postulantes de
menor puntaje que antes ponían QF de respaldo dejan de listarla, B cae y la fracción sube aunque nadie la prefiera más.
El mandato predice lo contrario: el alza viene de que más postulantes la ponen primera, es decir, de que A sube.

## Qué se sabe antes de fijar esto

- La fracción de QF en las siete universidades: 25,9% en promedio en 2007-2014 y 33,0% en 2015-2019 (1bh).
- A en las siete universidades: 645 en 2013 y 1.092 en 2019 (Sección VII.D).
- B no se ha calculado en ningún año.
- La mitad del segundo escalón (2018-2019) ya se sabe mecánica, por las universidades que entran al sistema (1bl).

## Definiciones

- **Conjunto de programas:** el del script 84 (la medida b): programas de las universidades que dictan la carrera en el
  sistema centralizado los 13 años; vía regular; primeras 8 posiciones.
- **A(t):** postulantes que ponen un programa de la carrera en primera posición.
- **B(t):** postulantes que listan algún programa de la carrera en las posiciones 2 a 8 y no lo ponen primero.
- **Normalización:** A y B por cada 1.000 postulantes del sistema ese año, para que el tamaño de cada cohorte no mueva
  la descomposición.
- **Períodos:** antes, 2012-2014 (el piso que usa el paper); primer escalón, 2015-2016 (antes de que entren las
  universidades nuevas); segundo escalón, 2018-2019.

## Prueba principal: descomposición del primer escalón

La fracción es f(A, B) = A / (A + B). El cambio de f entre 2012-2014 y 2015-2016 se reparte entre A y B con una
descomposición de Shapley, que promedia los dos órdenes, como en la descomposición del corte (1bp). La parte del
denominador es la que atribuye la rival.

**Lectura, fijada antes**, con m = parte de B / cambio total de f:

| Resultado | Lectura |
|---|---|
| m ≤ 1/3 | El primer escalón viene de que más postulantes ponen QF primera. **Apoya al mandato** |
| m ≥ 1/2 | El primer escalón es sobre todo omisión de quienes la ponían de respaldo. **Apoya a la rival** |
| Entre 1/3 y 1/2 | **Mixto** |

Si B sube y A sube más, m es negativo y se lee como apoyo al mandato.

## Secundarios, todos reportados; ninguno reemplaza al principal

1. **Las series de A y de B de QF, 2007-2019**, en conteo y por cada 1.000 postulantes.
2. **La misma descomposición para el segundo escalón** (2015-2016 frente a 2018-2019).
3. **Postulantes con admisión probable.** Es la comparación que pide el referí: la fracción entre quienes tienen un
   puntaje ponderado en el programa de QF que listan igual o mayor que el corte de ese programa el año anterior. Para
   ellos la probabilidad de admisión no depende del alza del corte.
   - Se calcula para QF y para las otras 17 carreras con la misma regla, desde 2008, porque requiere el corte del año
     anterior.
   - Se aplica el SDID con tratamiento desde 2015 y el placebo de siempre.
   - Se lee con la regla de 1bi: QF se distingue si queda 1 o 2 de 18 por |ATT| con ajuste previo fuera del tercio
     peor.
4. **La descomposición para las otras 17 carreras.** La parte del denominador en cada una, para ver si la omisión mueve
   también sus fracciones.

## Guardas

- La fracción A / (A + B) de QF reproduce la serie (b) del script 84 en los 13 años.
- A de QF en 2013 y 2019 coincide con 645 y 1.092.

## Límites

- La regla del secundario 3 depende de que el corte del año anterior sea la referencia que usa el postulante. Es una
  aproximación de su probabilidad de admisión, no la probabilidad misma.
- Que B caiga no prueba omisión estratégica; también puede ser que menos postulantes quieran QF de respaldo. Por eso la
  lectura se fija sobre la parte del denominador, que es lo que la rival necesita para explicar el alza.

## Desviación declarada antes de ver el secundario 3 (2026-10-06)

La primera corrida se detuvo en una guarda del secundario 3, antes de estimar su SDID. En la admisión 2012 el DEMRE pasó
de códigos de programa de cuatro dígitos a cinco: ningún código de 2012 aparece en 2011, así que nadie de 2012 tenía corte
del año anterior. El código nuevo intercala un cero: el programa ABCD pasa a AB0CD (Química y Farmacia de la Universidad
de Chile, 1137 a 11037; de la Católica, 1255 a 12055; las siete universidades del conjunto siguen la regla). Para 2012 el
corte del año anterior se toma del código de 2011 traducido con esa regla. Nada más cambia. Para entonces ya se conocían
la prueba principal y los secundarios 1, 2 y 4, que no usan cortes.
