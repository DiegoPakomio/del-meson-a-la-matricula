# Criterio fijado antes de correr: batería de robustez de la matrícula

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 99. **Origen:** `docs/pendientes.md`
§1, punto 5; punto 6 de Bordón (muchas pruebas de robustez).

## Qué ya existe (1f, 1i)

SDID +0,239 (2 de 18), DiD +0,208, control sintético sin intercepto −0,426 (casco convexo roto), sacar un donante a la
vez (+0,218 a +0,265), placebo en el tiempo con fecha falsa en 2011 (−0,06), event-study y HonestDiD.

## Lo nuevo

1. **Placebos en el tiempo en cada año previo.** Con datos 2007-2013 solamente, se finge la ley en 2009, 2010, 2011,
   2012 y 2013 (el período posterior falso va del año fingido a 2013) y se estima el SDID de QF con las 17 donantes.
2. **Control sintético con intercepto** (Doudchenko e Imbens, 2016; Ferman y Pinto, 2021): `synthdid_estimate` sin pesos
   de tiempo (λ = 0), con intercepto en ω y regularización mínima. Corrige el problema del control sintético sin
   intercepto, que no puede reproducir el nivel de QF.
3. **Rango de los tres estimadores entre las 18 carreras** (SDID, DiD y control sintético con intercepto), cada una como
   tratada con las otras 16 de donantes, sin QF: |ATT|, ajuste previo y cociente de RMSPE.

Todo con log de la matrícula de primer año del panel del paper, ventana 2007-2019 y tratamiento desde 2014.

**Desviación declarada antes de correr (2026-10-05, mismo día de la aprobación).** El punto 2 decía "sin pesos de
tiempo (λ = 0)". Con λ = 0, `synthdid_estimate` calcula el efecto como la diferencia de medias posteriores entre QF y su
sintético, sin restar la diferencia previa: el intercepto solo entra al ajustar ω y el estimador vuelve a tener el
problema de nivel que se quería corregir. El control sintético con intercepto de Doudchenko e Imbens (2016) y Ferman y
Pinto (2021) resta la media previa, lo que equivale a pesos de tiempo uniformes (λ = 1/T0). Esa versión es la que entra
a la lectura; la de λ = 0 se reporta al lado, como estaba escrita.

## Lectura, fijada antes

- **Placebos en el tiempo:** pasa si el |ATT| de los cinco años falsos es menor que el ATT verdadero (+0,239).
- **Estimadores:** QF se sostiene en un estimador si queda 1 o 2 de 18 por |ATT| con ajuste previo fuera del tercio
  peor.
- **Se sostiene:** pasa los placebos en el tiempo y se sostiene con los dos estimadores nuevos (DiD y control sintético
  con intercepto). **Parcial:** pasa los placebos pero no se sostiene en alguno. **No se sostiene:** falla algún placebo
  en el tiempo.

## Límites

Con fecha falsa en 2012 o 2013 el período posterior falso tiene dos o un año, y el previo se acorta. El control
sintético aumentado (Ben-Michael, Feller y Rothstein, 2021) no se corre porque su paquete no está instalado y el ajuste
previo del SDID ya es casi perfecto (1f).
