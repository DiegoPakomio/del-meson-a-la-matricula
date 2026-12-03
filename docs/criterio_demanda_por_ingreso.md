# Criterio fijado antes de correr: "de plan B a plan A" por ingreso familiar (Archivo B)

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 100. **Origen:** punto 1 de Bordón
(las postulaciones del 60% más pobre); mapa de rivales, prueba 6 (rival: la gratuidad de 2016).

## Por qué

La gratuidad (2016) cubre a los estudiantes de menores ingresos en las universidades adscritas. Si el alza de la demanda
por QF fuera efecto de la gratuidad, tendría que concentrarse en los postulantes de menores ingresos y partir en 2016.
El mandato predice un alza desde 2015 también entre quienes nunca fueron elegibles para la gratuidad.

## Qué se miró antes de fijar esto

Solo estructura: el Archivo B está disponible para 2008-2019 (el portal no ofrece 2007); los 12 años traen `ID_aux` e
ingreso bruto familiar; en 2008, 2013, 2015 y 2018 el 100% de los postulantes del Archivo D aparece en el B, y el ingreso
falta en 0% a 3,6%. Los tramos de ingreso cambian de definición: 8 tramos en 2008-2010, 12 tramos nominales fijos en
2011-2016 y 10 deciles nacionales desde 2017. Ningún resultado por ingreso se ha calculado.

## Definiciones

- **Grupos de ingreso, dentro de cada año:** se ordenan los inscritos con ingreso válido por tramo; un tramo es "bajo"
  si la proporción acumulada de inscritos hasta la mitad del tramo es como mucho 0,60. **Bajo** = 60% de menores
  ingresos entre los inscritos (aproximado al tramo); **alto** = el resto. Se reporta la proporción efectiva de cada año.
- **Medida:** "de plan B a plan A" igual que en 1bi (script 84): entre quienes listan algún programa de la carrera de las
  universidades que la tienen en el DEMRE todos los años, en las primeras 8 posiciones, fracción que la pone primera.
  Se calcula por carrera, año y grupo, para las 18 carreras del pool, 2008-2019.
- **Estimación:** el SDID de 1bi (tratamiento desde 2015, pool de 18, placebo in-space), por separado en cada grupo.

## Lectura, fijada antes

QF se distingue en un grupo si queda 1 o 2 de 18 por |ATT| con ajuste previo fuera del tercio peor.

- **Se distingue en el grupo alto:** el alza aparece en quienes casi no son elegibles para la gratuidad. **No depende
  de la gratuidad; apoya al mandato.**
- **Se distingue solo en el grupo bajo:** el alza se concentra en el 60% de menores ingresos, como predice la gratuidad.
  Se mira el calendario: si el alza del grupo bajo parte en 2016, **apoya al rival**; si parte en 2015, **mixto**.
- **No se distingue en ninguno:** no concluyente (la división por grupo puede quitar precisión).

## Secundarios, descriptivos

1. La serie de "plan A" de QF por grupo, 2008-2019, y el salto de 2015 frente a 2012-2014 en cada uno.
2. El grupo alto definido como el 30% de mayores ingresos entre los inscritos (más lejos del umbral de la gratuidad).
3. La proporción de postulantes del grupo bajo entre quienes ponen QF primera, por año: si la gratuidad moviera la
   demanda, esa proporción saltaría en 2016.
4. La misma prueba con la dependencia del colegio (municipal y subvencionado frente a particular pagado), que se define
   igual todos los años.

## Límites

- Los inscritos tienen más ingreso que la población, y la gratuidad se define por deciles de la población: el grupo alto
  no coincide exactamente con los no elegibles. El secundario 2 lo acota.
- La ventana parte en 2008, no en 2007 como 1bi.
- Dividir por ingreso reduce el número de postulantes por carrera; el ajuste previo puede empeorar.
