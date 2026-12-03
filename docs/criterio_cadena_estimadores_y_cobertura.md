# Criterio fijado antes de correr: la cadena con otro estimador y sin cada carrera, y la cobertura del shock con la matrícula desde 2018

**Estado:** aprobado por Diego el 2026-10-07 ("dale, súbelo y córrelo"), antes de correr. **Scripts:** 115 (parte A) y 116 (parte B). **Hallazgos:** desde
1cj. **Origen:** antes de reescribir el manuscrito con la cadena como método, faltan dos cosas: saber si la cadena depende
del estimador o de alguna carrera de comparación, y la cuenta de cobertura del shock con la matrícula fechada en 2018. La
robustez se pide a la cadena, no a la matrícula sola.

## Lo que no cambia

Los eslabones, sus medidas y sus fechas: ingreso (cambio de 1t, 17 carreras), "plan A" desde 2015, programas (carrera ×
institución × región de la sede, al menos cinco estudiantes; 1ch) y matrícula desde 2018. El pool congelado de 18, con QF
fuera de los donantes de cada placebo (a cada carrera se le arma su propio sintético con las demás, ajustado con los años
anteriores a la fecha del eslabón). Orden con signo, empates en contra de QF. **Regla de 1cd:** la cadena se cumple si QF
queda 1 o 2 en cada eslabón con ajuste previo fuera del tercio peor.

## Parte A. ¿Depende la cadena del estimador o de alguna carrera?

1. **Control sintético con intercepto** (λ = 1/T0, como en 1bv y 1ca) en lugar del SDID, en los tres eslabones con serie
   anual; el ingreso no cambia. Se informan el efecto de QF, su lugar, el ajuste, el p de la cadena y el eslabón más débil.
   **Lectura:** con este estimador la cadena se cumple o no, por la regla de 1cd.
2. **Sin cada carrera:** se saca una de las 17 carreras de comparación a la vez y se repite toda la prueba con las 17
   restantes (QF y 16), placebos incluidos. Se informan el rango del efecto de QF en cada eslabón y en cuántas de las 17
   versiones se cumple la cadena (QF 1 o 2 de 17 en cada eslabón). **Lectura:** la cadena no depende de una sola carrera si
   se cumple en las 17 versiones; si falla en alguna, se informa cuál carrera la sostiene.
3. **Tendencias previas, con la medida de programas:** el cociente del efecto sobre el error previo de cada carrera y la
   exclusión de los placebos cuyo error previo cuadrático supera cinco veces el de QF (Abadie, Diamond y Hainmueller, 2010).
   En 1cd se corrieron con instituciones; acá se repiten con programas, la medida que usará el paper.

No se usa diferencias en diferencias: supone que sin la ley QF habría seguido al promedio de las 17, y eso falla de entrada
porque QF es la carrera más chica del pool y varias carreras traen tendencias propias.

## Parte B. Cobertura del shock y costo, con la matrícula desde 2018

Igual que 1cc y la Sección VII.F, cambiando solo las brechas:

- **Matrícula adicional:** cohortes 2018 y 2019, dM = M × (1 − e^(−brecha)), con las brechas del SDID fechado en 2018 (1cd).
  Las cohortes 2015-2017 no suman: son años previos de este eslabón.
- **Profesionales:** con las curvas de titulación del script 55 (todas y baja selectividad), hacia 2026 y a catorce años del
  ingreso.
- **Techo del shock:** locales × (horas × 7 − 56) / 45, con 10, 12 y 14 horas y parques de 2.110 y 2.952 locales.
  **Cobertura** = profesionales / techo, en todo el rango, con doce horas como valor central.
- **Costo:** arancel de 2019 por cinco años, y con deserción según las curvas (como 1cc).
- **Magnitud de 2019:** contrafactual con el efecto de 2018-2019 y con la brecha de 2019.
- **Lectura, la de VII.F:** si la formación que atrajo la ley alcanza o no a reponer el shock, en cada horario.

## Lo que se sabe antes de fijar esto

- Con SDID la cadena se cumple en el pool (1 de 18 en los cuatro con programas, 1ch) y en el universo (1ch). Con el control
  sintético común la matrícula queda 3 de 18 y la cadena no se cumple (1cd). Con instituciones, el cociente y la exclusión
  dejaban a QF primera en los cuatro (1cd).
- Con la matrícula sola y fechas 2014 o 2015, el control sintético con intercepto dejaba a QF 4 de 18, con Terapia
  Ocupacional y Obstetricia arriba con ajustes en el tercio peor (1bv, 1ca). Puede volver a pasar en la matrícula.
- Brechas de la matrícula con fecha 2018: +0,272 en 2018 y +0,383 en 2019 (1cd). Con la fecha 2015 la matrícula adicional
  sumaba 878 (1cc); con 2018 debería quedar algo bajo esa cifra.

## Guardas

- Con SDID, el script reproduce los lugares de 1ch en el pool (1, 1, 1 y 1).
- Con la fecha 2015, el control sintético con intercepto reproduce la matrícula de 1ca (0,257, 4 de 18).
- La parte B reproduce primero las cifras de 1cc con las brechas de 2015 (878 estudiantes; 517 a 575 profesionales a catorce
  años).

## Qué cambia en el manuscrito, fijado ahora

La parte A reemplaza al Cuadro A2 (hoy la matrícula con otros estimadores y grupos): pasa a ser la cadena con otro
estimador, sin cada carrera y frente a las tendencias previas. La parte B reemplaza las cifras de cobertura y costo de VII.F
y la conclusión. Si la cadena falla con el otro estimador o sin alguna carrera, el texto lo dice así; no se agregan pruebas
para recuperarla.
