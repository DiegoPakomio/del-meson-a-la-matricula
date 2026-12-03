# 01. Mercado laboral de químicos farmacéuticos por región

**Estado:** corrido el 2026-09-30 (script 79, hallazgo 1bc). Positivo según la regla fijada, pero el gradiente ya subía desde 2010 y Odontología da casi lo mismo: no rompe el N = 1.
**Fecha del diagnóstico:** 2026-09-23.
**Qué atacaría:** el eslabón más débil del paper y su limitación de fondo, las dos a la vez.

## El problema

La cadena del paper tiene tres afirmaciones que cargan peso:

| | Afirmación | Cómo está hoy |
|---|---|---|
| 1 | La ley creó un shock de demanda de químicos farmacéuticos | **Cuenta de servilleta.** 1.310 a 1.840 profesionales inferidos de un parque de 2.952 farmacias. Nunca medido |
| 2 | Subió lo que paga el título | Descriptivo: ingreso relativo al primer año, rango 1 de 17 |
| 3 | Los postulantes respondieron | SDID +27%, rango 2 de 18 |

El eslabón 1 es el más débil y sostiene todo lo demás. Y la Sección VII le dio munición al
escéptico al citar los artículos 41 y 42: una farmacia podía cumplir **recortando horario** en vez
de contratando. Si alguien plantea eso, hoy no hay con qué contestar.

Al mismo tiempo, la limitación de fondo del diseño es tener **una sola unidad tratada**. De ahí
salen el piso mecánico del p-value en 1/18, la imposibilidad de usar errores agrupados y la
dependencia de la inferencia por rangos.

Este diseño ataca las dos cosas con la misma medición.

## Lo que hay en el repositorio y nadie miró

`data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx` tiene **1.034.076 filas y veinte
columnas**. El script 05 lee dos de ellas. Entre las dieciocho restantes está **"Región de
Trabajo"**.

Eso convierte el archivo en un panel administrativo de la fuerza laboral de salud:

- **17.139 farmacéuticos y químicos farmacéuticos**, con región y año
- Once profesiones de control del mismo registro: Médicos 105.893, Enfermeros 99.149, Psicólogos
  107.921, Kinesiólogos 50.474, Dentistas 37.629, Nutricionistas 31.829, Tecnólogos Médicos 29.168,
  Fonoaudiólogos 25.656, Matronas 25.103, Terapeutas Ocupacionales 22.310, Bioquímicos 5.250
- **Cobertura regional parcial** (corregido el 2026-09-30): hay 15 o 16 regiones todos los años, pero el 65,5% de los QF figura como "No Informada"; región informativa en 54% a 62% de las inscripciones de 2015-2019 y cae bajo 20% desde 2024. Con 300 a 500 inscripciones
  nuevas de QF por año

La exposición se arma con el registro del ISP, que trae región, comuna y coordenadas: **2.711
farmacias privadas abiertas hasta 2013**, de 1.221 en Metropolitana a 9 en Aysén. Cruzado con los
**1.997 QF que ya declaraban región de trabajo en 2013**, da farmacias por químico farmacéutico en
cada región antes de la reforma, que es exactamente la mordida local del mandato.

Es la medida que la consulta 19 preguntaba si existía. Existe.

## El diseño

$$\log N_{prt} = \alpha_{pr} + \gamma_{pt} + \delta_{rt} + \beta\,(\text{QF}_p \times \text{Exposición}_r \times \text{Post}_t) + \varepsilon_{prt}$$

con $p$ profesión, $r$ región, $t$ año. Qué hace cada término:

- $\gamma_{pt}$, profesión × año: **absorbe toda la trayectoria nacional de cada profesión**. Ahí se
  va entero el "auge de salud", que es la explicación rival más molesta y la que el test conjunto
  volvió visible a través de Medicina Veterinaria.
- $\delta_{rt}$, región × año: absorbe gratuidad, economía local, población.
- $\alpha_{pr}$: absorbe la geografía de base de cada profesión.
- $\beta$ pregunta una sola cosa: ¿la fuerza laboral de QF creció más donde había más farmacias por
  químico farmacéutico?

Unas 2.100 celdas. Errores agrupados por región, con wild bootstrap porque son dieciséis clusters.

## Lo que compra

1. **Mide el eslabón 1 en vez de asumirlo.** Pasa de "calculé que se necesitaban 1.310" a "la
   fuerza laboral creció donde el mandato mordía".
2. **Rompe el N = 1.** Dieciséis unidades con intensidad continua, inferencia convencional,
   intervalos de confianza de verdad, sin piso mecánico.
3. **Es fuente independiente.** MINEDUC y la Superintendencia son sistemas administrativos
   distintos. Que la historia cierre en los dos vale mucho ante un referí.
4. **Mata el auge sectorial por construcción**, no por argumento.

## Los riesgos, declarados

**El período previo son dos años.** La serie de inscripciones tiene 4.074 QF en 2009 (volcado de
creación del registro, que el script 05 ya había detectado), y 326 y 175 en 2010 y 2011, que es
rampa de cobertura. Usable desde 2012: quedan **2012 y 2013 como previos**. Con dos puntos no se
pueden testear tendencias paralelas, que es lo que le da credibilidad a un diseño de diferencias en
diferencias. Es la objeción que levantaría un referí.

**Inscribirse no es trabajar en una farmacia.** El registro mide el stock habilitado con región de
trabajo declarada. Un QF puede estar en un hospital, en la industria o inactivo.

**La región es autodeclarada al inscribirse** y probablemente nadie la actualiza después.

**Hay más volcados administrativos.** Médicos Cirujanos salta a 14.982 en 2018, y el script 05 ya lo
documentó como volcado de un solo día. Hay que auditar profesión por profesión antes de confiar en
cualquier serie.

## Lectura honesta

Es evidencia fuerte, no identificación limpia. Pero mide algo que hoy no está medido, y **un nulo
también informaría**, porque diría que el mandato no se cumplió contratando, que es justamente la
pregunta abierta que dejan los artículos 41 y 42.

## Si se retoma

Criterio a fijar y commitear antes de correr, como siempre:

1. Qué profesiones entran como control y con qué auditoría de volcados.
2. Cuál es la medida de exposición: farmacias por habitante, farmacias por QF residente, o
   farmacias ponderadas por algo.
3. Si el resultado es stock o flujo de inscripciones.
4. Cómo se trata la rampa de cobertura 2009-2011.
5. Qué cuenta como fracaso, declarado de antemano.
