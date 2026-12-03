# Criterio fijado antes de correr: el SDID de matrícula con controles elegidos por magnitud

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 97. **Origen:** punto 3 de Bordón
(`docs/decisiones.md` §14): "un grupo de control elegido por magnitud: carreras con una razón de postulaciones por cupo
parecida, o con un número de postulaciones parecido". Mapa de rivales, prueba 5 (fila "Matrícula | Movimiento del
sistema").

## Por qué

El SDID del paper compara a QF con 17 carreras elegidas por comparabilidad con el proyecto previo y por ser carreras
de salud o profesionales con oferta elástica (`docs/pool_control_hagemann_preespecificado.md`): QF queda 2 de 18
(+27%). Un evaluador puede decir que esas
carreras no se parecen a QF en lo que importa para la cadena: cuánta demanda tenían frente a sus cupos antes de la ley.
QF llegó a 2013 con exceso de oferta (menos primeras preferencias que cupos). Si las carreras con esa misma holgura
también crecen después, el alza de QF sería la de cualquier carrera con cupos libres.

## Qué se miró antes de fijar esto

Nada nuevo: ninguna magnitud ni serie de las carreras candidatas. Se conocen el universo de 50 carreras con al menos
tres universidades en el DEMRE los 13 años (script 91), la razón demanda/oferta de QF del mercado completo en 2013 (0,80,
`CLAUDE.md`) y los resultados previos de matrícula (1f, 1bd).

## Definiciones

- **Candidatas:** las otras 49 carreras de ese universo (todas están en el universo de 81 del script 80, que ya excluye
  educación, sustitutos de QF y residuales).
- **Magnitud previa a la ley,** promedio 2011-2013, con todos los programas del DEMRE asignados a cada carrera (script 91):
  - (i) **razón:** primeras preferencias / cupos;
  - (ii) **volumen:** número de primeras preferencias.
  Se usan primeras preferencias porque el total de postulaciones salta en 2012, cuando el sistema pasa de 8 a 10
  preferencias.
- **Dos pools:** las 17 candidatas más cercanas a QF en |log magnitud − log magnitud de QF|, una vez por razón y otra por
  volumen. Con QF son 18 unidades, como el pool del paper.
- **Resultado:** log de la matrícula de primer año 2007-2019, clasificación genérica del MINEDUC para todas (la serie de QF
  es idéntica a la del panel del paper; script 80).
- **Estimación:** `synthdid_estimate` con sus opciones por defecto, tratamiento desde 2014, ventana 2007-2019, como el
  paper. Placebo in-space: cada carrera del pool como tratada con las otras 16 de donantes, sin QF.

## Lectura, fijada antes (la regla de 1bi)

En cada pool, QF se distingue si queda **1 o 2 de 18 por |ATT|** (p ≤ 0,111, como el pool del paper) y su ajuste previo
(RMSPE) no está en el tercio peor (rango 13 o peor = no concluyente).

- **Se sostiene:** QF se distingue en los dos pools.
- **Mixto:** se distingue en uno.
- **No se sostiene:** no se distingue en ninguno.

Se reporta el ATT de QF en cada pool junto al +0,239 del paper.

## Secundarios, descriptivos

1. Las listas de las 17 carreras de cada pool, con su magnitud, y cuántas comparten con el pool del paper.
2. Pools de 10 y de 25 carreras más cercanas, con la misma regla.
3. El pool congelado del paper con la clasificación genérica, para separar el efecto del pool del efecto de la
   clasificación.
4. Cociente de RMSPE post/pre en cada pool.

## Límites, declarados antes

- **La magnitud se mide solo en el DEMRE**, que no cubre a las instituciones fuera del sistema centralizado. Por eso las
  candidatas se restringen a carreras con presencia sostenida en él.
- **Con 18 unidades el p mínimo es 0,056.** Como en el paper, es un orden, no una significancia.
- **La clasificación genérica difiere del mapeo de glosas del paper** entre 6% y 23% en las donantes (script 80); el
  secundario 3 mide cuánto pesa eso.
