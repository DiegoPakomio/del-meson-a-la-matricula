# Criterio: test conjunto de la cadena con "plan A" como medida de demanda

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 98. **Origen:** mapa de rivales,
prueba 7; actualiza 1ay (script 75, criterio del commit a1fa32e).

## Qué cambia y qué no

Se repite el test de 1ay sin tocar nada salvo la medida de demanda: la aceleración de las primeras preferencias se
reemplaza por el ATT del SDID de "de plan B a plan A" de cada carrera (1bi, script 85, placebo in-space). Siguen igual:
ingreso al primer año (cambio log de la razón, 1t), flujo de aperturas (1an), ATT del SDID de matrícula; un lado; suma
de rangos; p = rango / n sobre las carreras con dato completo; QF fuera del pool donante en cada reasignación.

## No es una prueba a ciegas

Los cuatro componentes ya se conocen: QF es 1 de 17 en ingreso, 1 de 18 en "plan A", 2 de 18 en matrícula, y su lugar
en aperturas está en 1ay. El test original ya toca su piso (p = 1/17 = 0,059). Lo esperable es lo mismo. El objetivo es
dejar el número con la medida de demanda vigente, no ganar evidencia nueva. Se reporta igual que 1ay: suma de rangos de
QF, la de la segunda carrera y el margen entre ambas.
