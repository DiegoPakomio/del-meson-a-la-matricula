# Criterio fijado antes de correr: vacantes del SIES frente a la expansión general de las instituciones

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 101. **Origen:** mapa de rivales,
prueba 8 (eslabón de la oferta, rival: la expansión general de las privadas); pasa el filtro de alcance de
`docs/decisiones.md` §14.

## Por qué

El eslabón (v) dice que las universidades ampliaron la oferta de QF porque subió la demanda por la carrera. La rival:
las instituciones que dictan QF estaban creciendo en todo, y QF creció con ellas. Las dos predicen que las vacantes de
QF suben. Discrepan en la proporción:
- **Expansión general:** QF mantiene su peso en la oferta de esas instituciones.
- **Mandato:** QF gana peso en la oferta de esas mismas instituciones después de la ley, y lo gana más que las otras
  carreras en las suyas.

Lo que ya existe mide aperturas con la matrícula (1ak, y 1an con rango 3 de 18). Las vacantes miden directamente la
decisión de la institución, en todo el sistema (también fuera del DEMRE) y en los dos márgenes: programas nuevos y
ampliación de los que existían.

## Qué se miró antes de fijar esto

Solo estructura del archivo `Oferta_Academica_2010_al_2025_SIES_02_06_2025_WEB_E.csv`:
- 16 procesos (2010 a 2025) y 67 columnas.
- La clasificación de carrera genérica del SIES trae las 18 carreras del pool con el mismo nombre que la de la
  matrícula.
- Bajo la genérica de QF solo hay dos nombres de programa: "QUIMICA Y FARMACIA" y el nombre viejo de la U. de Chile.
- El glosario dice que la institución informa su oferta entre octubre y diciembre del año anterior. El proceso 2014 se
  informó antes de la ley (14 de febrero de 2014) y el 2015 es el primero informado después.
- **Hay una falla de reporte.** Entre los programas vigentes con estudiantes nuevos, una parte informa cero vacantes.
  En las 18 carreras, en universidades, son 27% en 2011 y 15% en 2016, y entre 3% y 14% los demás años. En 2011 buena
  parte viene de instituciones que no informan vacantes en ningún programa. En QF son 5,4% de los programas en
  2010-2014 y 0% en 2015-2019, así que sin corregirla la falla inflaría el crecimiento de QF.
- En Contador Auditor e Ingeniería en Construcción, entre un tercio y la mitad de los programas están fuera de las
  universidades; en QF, ninguno.

Ninguna suma de vacantes por carrera se ha calculado. Lo que ya se conoce de antes y se declara: las vacantes de QF en
el DEMRE casi se duplicaron entre 2013 y 2019 (+82%), ocho de diez programas preexistentes redujeron cupos (1ba), y el
aumento de vacantes en el DEMRE viene de los programas nuevos.

## Definiciones

- **Programas:** pregrado, nivel "Profesional Con Licenciatura" o "Profesional Sin Licenciatura" (los mismos niveles de
  la matrícula del paper), "Plan Regular", vigentes con estudiantes nuevos, de todos los tipos de institución. La
  carrera es la genérica del SIES.
- **Vacantes de un programa:** semestre uno más semestre dos.
- **Corrección de la falla de reporte:** si un programa vigente con estudiantes nuevos informa cero, se le asigna el
  promedio de sus vacantes en el año informado más cercano antes y el más cercano después, dentro de 2010-2019. Si solo
  existe uno de los dos, se usa ese. El programa se identifica por su código único. Un programa que nunca informa
  vacantes en 2010-2019 queda fuera, y se reporta cuántos son por carrera.
- **Las instituciones de una carrera, I(c):** las que tienen algún programa de la carrera c en algún año de 2010-2019.
  El conjunto es fijo en todos los años, así que una institución que abre c en 2018 está en el conjunto desde 2010.
- **Medida:** log de la razón entre las vacantes de la carrera c y las vacantes de todos los demás programas
  profesionales de las instituciones de I(c). Mide el peso de c en la oferta de las instituciones que la dictan. Si
  esas instituciones crecen en todo por igual, la medida no se mueve.
- **Ventana:** 2010-2019, con tratamiento desde 2015, el primer proceso informado después de la ley. La ventana termina
  en 2019, como el paper.

## Estimación

SDID sobre la medida, con las 18 carreras del pool. Placebo in-space: cada una de las otras 17 se estima como tratada
con las 16 restantes de donantes, sin QF (la convención del script 19). Se reportan |ATT|, ajuste previo y cociente de
RMSPE de cada carrera.

## Lectura, fijada antes

Se decide por |ATT|, como el paper. El cociente de RMSPE va al lado, como secundario (decisión de cierre 1,
`docs/decisiones.md` §14).

- **Apoya al mandato:** QF queda 1 o 2 de 18 por |ATT|, con ATT positivo y ajuste previo fuera del tercio peor (rango 13
  a 18 de ajuste). QF ganó peso en la oferta de sus propias instituciones más que cualquier otra carrera, o que todas
  menos una. La expansión general no lo explica.
- **No apoya:** el ATT de QF es negativo o cero. QF no ganó peso en la oferta de sus instituciones, y la expansión
  general basta para explicar las vacantes nuevas.
- **No distingue:** el ATT es positivo pero QF queda 3 de 18 o más abajo. QF ganó peso, pero otras carreras también
  lo ganaron en sus instituciones. El eslabón queda como está (1an, rango 3 de 18).
- **No concluyente:** el ajuste previo de QF cae en el tercio peor.

## Secundarios, todos reportados; ninguno reemplaza al primario

1. **Sin normalizar por las instituciones:** SDID sobre el log de las vacantes de la carrera en todo el sistema. Dice si
   la capacidad de QF creció más que la de las otras carreras, sin restar el crecimiento de sus instituciones.
2. **Sin corregir la falla de reporte:** las mismas cuentas con los ceros como vienen.
3. **Todos los tipos de plan:** incluye "Plan Especial" y "Plan Regular de Continuidad".
4. **Solo universidades:** I(c) se restringe a universidades. Para QF no cambia nada; cambia a Contador Auditor e
   Ingeniería en Construcción.
5. **Tratamiento desde 2014,** como la matrícula del paper.
6. **Diferencia de promedios:** el cambio de la medida entre 2010-2014 y 2015-2019, con su rango entre 18. No corrige
   tendencias previas; se reporta porque es la versión más simple.

## Guardas (el script se detiene si no se cumplen)

- Las 18 carreras tienen vacantes positivas en todos los años de 2010-2019 después de la corrección.
- El número de instituciones con QF vigente con estudiantes nuevos en el proceso 2019 se reporta y se compara con las
  14 universidades del DEMRE y del MINEDUC. Si difiere, se revisa a mano antes de leer el resultado.
- Ninguna carrera queda con más de 10% de sus programas excluidos por no informar nunca vacantes.

## Límites

- Las vacantes las declara la institución. Fuera del DEMRE no se usan para seleccionar y pueden no limitar la
  matrícula. Miden cuánto planea recibir la institución, no cuánto recibe.
- El período previo tiene cinco años, frente a los siete del paper.
- La corrección de la falla de reporte supone que un programa activo mantiene sus vacantes entre dos años informados.
- El resultado de 1an (rango 3 de 18 con aperturas medidas por matrícula) no se retira: este se reporta al lado,
  cualquiera sea.

## Desviación declarada antes de ver resultados (2026-10-05)

La primera corrida se detuvo en la guarda de exclusiones, antes de calcular cualquier estimación: Ingeniería Civil
Industrial excluía 25 de sus 235 programas (10,6%, umbral 10%). Las demás carreras quedaban entre 0% y 9,3%, y QF en 0
de 20. Doce de esos 25 son menciones de la Pontificia Universidad Católica ("Ingeniería Civil de Industrias, Diploma en
…"), a las que el estudiante llega desde el plan común de ingeniería. No admiten estudiantes directamente, así que su
cero de vacantes es real y no una falla de reporte; excluirlas es correcto. Sin ellas, Ingeniería Civil Industrial
excluye 13 de 223 programas (5,8%).

Cambio: la guarda no cuenta los programas cuyo nombre contiene "DIPLOMA EN" (menciones dentro de un plan común, sin
vacantes propias). La medida, la estimación y la lectura no cambian.
