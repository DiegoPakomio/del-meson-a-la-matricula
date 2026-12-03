# Criterio fijado antes de correr: la cadena en el universo con programas, y cada eslabón como dependiente del anterior

**Estado:** aprobado por Diego el 2026-10-06 ("corre los 2"), antes de correr.
**Scripts:** 113 en adelante. **Hallazgos:** desde 1ch. **Origen:** 1ce (la cadena con calendario no se cumple en el
universo de 50 porque el eslabón de oferta, medido con instituciones, queda 7 de 50). Diego pidió (2026-10-06): (1) rehacer
el universo con una medida de oferta que no sesgue contra QF, declarada posterior, y (2) medir la cadena con cada eslabón
como dependiente del anterior, en el mismo universo.

**Declarado posterior.** Se diseña después de ver que la versión con instituciones falla (1ce), igual que la oferta en
logaritmos se diseñó después de 1bl (1bm). Pesa menos que una prueba fijada a ciegas; se informan las dos.

## Parte 1. La cadena en el universo, con la oferta medida en programas

### Por qué la medida de instituciones sesga contra QF

- **No ve las sedes.** El eslabón dice que las universidades abren programas, y el marco (Sección III, implicación v)
  predice que la expansión ocurre "sobre todo en programas y sedes nuevas". Contar instituciones pierde las sedes nuevas
  de universidades que ya dictaban la carrera. En QF eso es la mayor parte de la expansión: en 2018 la Autónoma abre en
  Providencia, Talca y Temuco (una institución, tres programas), la Andrés Bello en Concepción y la San Sebastián en Puerto
  Montt (cero instituciones nuevas). 244 de los 341 estudiantes adicionales de 2018 entraron por programas o sedes nuevas
  (1ae), mientras el número de instituciones de QF sube en una.
- **La escala.** QF tiene entre 9 y 14 instituciones; muchas carreras del universo tienen decenas. Con pocas unidades el
  logaritmo salta por pasos y una carrera chica que se expande por sedes queda subestimada.
- **Otras razones por las que las demás carreras suman instituciones,** que la cadena no predice para ellas: universidades
  que entran al sistema con muchas carreras a la vez o que cambian de nombre o código. Se revisan en el descriptivo, sin
  cambiar la regla.

### Medida nueva de la oferta

**Programa = carrera genérica × institución × región de la sede**, la definición de 1ak (script 66): la región y no la
comuna, porque una sede que cambia de comuna dentro de la misma ciudad fabricaría una apertura falsa. Un programa está
activo en un año si tiene al menos cinco estudiantes de primer año. **Serie: log del número de programas activos.** Mismos
datos del MINEDUC y mismo embudo del script 92 (pregrado, profesional con o sin licenciatura, primer año), con la región de
la sede.

### Prueba

Igual que 1ce, cambiando solo la medida de oferta: las 50 carreras de 1bo; demanda ("plan A") desde 2015; programas y
matrícula desde 2018; SDID con las otras carreras del universo como donantes (QF fuera de los placebos); orden con signo,
empates en contra de QF.

**Lectura:** la cadena se cumple en el universo si QF queda entre las cinco primeras de 50 (p ≤ 0,10) en los tres eslabones,
con ajuste previo fuera del tercio peor (34 o peor).

### Secundarios

1. Fuerza (suma de los tres efectos estandarizados) y conteo de eslabones entre los cinco primeros, como en 1ce.
2. **El pool de 18 con programas**, con la regla de 1cd (los cuatro eslabones, ingreso incluido).
3. Sensibilidades del eslabón de programas: umbral de un estudiante; programa por comuna; y los cupos del DEMRE (log de los
   cupos de todos los programas de la carrera en el sistema centralizado), que es la decisión de capacidad de la universidad.
4. **Descriptivo:** para cada carrera que quede sobre QF en programas, qué instituciones y regiones explican su aumento en
   2018-2019 frente a 2017.

## Parte 2. Cada eslabón como dependiente del anterior

Un modelo de la cadena estimado con las otras 49 carreras del universo, 2007-2019, para preguntar dos cosas: cuánto tarda
el sistema en abrir programas cuando sube la demanda, y si los programas de QF son los que su demanda predice. La fecha de
2018 se eligió conociendo el salto de QF; aquí el rezago sale de las otras carreras.

**Variables:** D = "plan A" (pp); P = log del número de programas (la medida de la parte 1); M = log de la matrícula de
primer año.

**Ecuación de la oferta (los programas responden a la demanda de años anteriores):**

P(c,t) = a(c) + g(t) + b1·D(c,t−1) + b2·D(c,t−2) + b3·D(c,t−3) + b4·D(c,t−4) + e

con t de 2011 a 2019, efectos fijos de carrera y de año, estimada con las 49 carreras sin QF y errores agrupados por carrera.

**Ecuación de la matrícula (la matrícula responde a los programas y a la demanda):**

M(c,t) = a(c) + g(t) + d·P(c,t) + h0·D(c,t) + h1·D(c,t−1) + h2·D(c,t−2) + e

con t de 2009 a 2019, mismas 49 carreras.

**Qué se calcula:**
1. **El rezago del sistema:** b1 a b4 con sus intervalos, y la suma b2 + b3 + b4.
2. **QF fuera de la muestra:** con los coeficientes de las 49, el cambio de P de QF que predice su propia demanda entre
   2011-2014 y 2018-2019 (neto de los efectos de año), frente al cambio observado. Lo mismo para M.
3. **Todas las carreras:** para cada una, los coeficientes estimados sin ella (y sin QF), el cambio de P predicho por su
   demanda y el observado, y la diferencia (residuo). Se ordena a las 50 por el residuo.

**Lectura, fijada ahora:**
- **El rezago:** apoya la fecha de la cadena si b2 + b3 + b4 es positiva con p < 0,10 y b1 no es el mayor de los cuatro;
  contradice la fecha si b1 es el mayor y significativo al 10%; si ningún coeficiente ni la suma es significativo, **no
  informa**.
- **QF:** sus programas son los que su demanda predice si su residuo no está entre los cinco mayores ni los cinco menores de
  50. Entre los cinco mayores: QF abrió más de lo que su demanda predice. Entre los cinco menores: abrió menos.
- **La pregunta de Diego,** descriptiva: para las carreras que quedan sobre QF en programas en la parte 1, qué fracción de su
  aumento explica su propia demanda.

**Sensibilidad:** demanda medida como log de las primeras preferencias en las universidades con la carrera los 13 años
(como el script 85), y rezagos de uno a tres años.

## Lo que se sabe antes de fijar esto

- 1ce: plan A 2 de 50 y matrícula 2 de 50 desde 2018; instituciones 7 de 50 (sobre QF: Biología, Ingeniería en Control de
  Gestión, Ingeniería Civil Ambiental, Administración Pública, Ingeniería Civil Mecánica e Ingeniería Civil Eléctrica). Ninguna carrera queda entre
  las cinco primeras en los tres eslabones.
- En el pool, la concentración de aperturas por programa (institución × región) dejaba a QF primera en el cambio frente a
  2008-2013 en el sistema y segunda en el aporte, detrás de Obstetricia (1ak, 1an).
- El número de programas de QF en el universo nunca se ha calculado; tampoco el de las otras 49 carreras.
- El modelo de dependencia nunca se ha estimado. La versión con el ingreso (1az) no cerró.

## Guardas

- Sumando las regiones, el número de estudiantes por carrera, institución y año reproduce el caché del script 92.
- Las series de plan A y matrícula de QF son las de 1ce.
- Los cinco programas nuevos de QF de 2018 (Autónoma en tres regiones, Andrés Bello en Biobío y San Sebastián en Los Lagos)
  aparecen en 2018 y no en 2017.
- Los coeficientes de la ecuación de la oferta se estiman sin QF; el script lo verifica.

## Límites

- **Declarado posterior** a 1ce: la medida se elige después de ver que la anterior falla, por una razón que se puede
  documentar (las sedes), pero el lector debe saberlo.
- **El modelo de dependencia muestra asociación entre carreras, no causalidad:** shocks comunes a una carrera pueden mover
  su demanda y sus programas a la vez, y abrir programas también crea demanda. Los rezagos ayudan a ordenar, no a
  identificar.
- **El ingreso no entra** al modelo: tiene solo dos momentos.
- **"Plan A" puede no ser la señal que miran las universidades;** por eso la sensibilidad con primeras preferencias.

## Qué cambia en el manuscrito según el resultado (fijado ahora)

- Si con programas la cadena se cumple en el universo, el paper informa las dos versiones: con instituciones (fijada, no
  se cumple) y con programas (posterior, se cumple), y explica por qué la segunda mide mejor el eslabón.
- Si tampoco se cumple, el paper dice que frente al sistema completo la cadena de QF no es única.
- El rezago del sistema entra a la Sección V como respaldo de la fecha de 2018 si la apoya, y como límite si no.
