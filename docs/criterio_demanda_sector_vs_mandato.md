# Criterio fijado antes de correr: cuánta demanda de QF crea el crecimiento del sector frente al mandato

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 96. **Origen:** mapa de rivales,
fila "Auge del sector farmacia", parte (c) del bloque del técnico como termómetro del sector; punto 4 de Bordón
(titulados como cobertura).

## Por qué

El rival dice que la demanda de químicos farmacéuticos creció porque crecieron las farmacias, no por el mandato. Cada
farmacia nueva necesita un químico farmacéutico aun con la regla anterior, así que un auge del sector crea demanda de QF
por su cuenta. La pregunta es cuánta, comparada con la que crea el mandato sobre el parque existente, medidas las dos
con el mismo registro y la misma fórmula de la Sección VII.A.

## Qué se sabe antes de fijar esto (no es una prueba a ciegas)

Los insumos están en el manuscrito: aperturas de farmacias privadas de 198 por año en 2007-2013 y 245 en 2014-2019
(1.386 y 1.469 en total), 170 municipales en 2015-2019, parque de 2014 entre 2.110 y 2.952 farmacias y shock del mandato
entre 1.310 y 1.840 puestos. Al diseñar el criterio se hizo una cuenta aproximada con esas cifras: la parte del sector
queda entre 0,2 y 0,3 de la demanda nueva. Por eso esto es una contabilidad con definiciones fijadas antes, no una prueba
cuyo resultado se ignora. Su valor es dejar la comparación en un número, con los mismos supuestos de cierre para los dos
lados.

## Definiciones

Registro de establecimientos del ISP (script 40), farmacias privadas y municipales, por año de resolución de apertura.

- **Ritmo previo:** promedio anual de aperturas de farmacias privadas 2007-2013.
- **Auge del sector:** aperturas privadas 2014-2019 por sobre seis años al ritmo previo, más todas las municipales
  2014-2019 (antes no existían). El ritmo previo ya existía antes de la ley y no movió a QF (1i, 1bi), así que el auge
  es el exceso.
- **Demanda del sector (S):** auge × 56 / 45, es decir, cada farmacia del auge con un químico farmacéutico ocho horas
  diarias los siete días (la regla anterior), en jornadas de 45 horas.
- **Demanda del mandato (M):** parque de 2014 × 28 / 45, la fórmula de la Sección VII.A (de 8 a 12 horas diarias, siete
  días). No incluye el mandato sobre las farmacias abiertas después de 2014, así que M es conservador.
- **Dos escenarios de cierre, con el mismo supuesto para S y M:**
  - techo: todas las resoluciones (parque de 2.952 y todas las aperturas);
  - piso: solo las que siguen habilitadas hoy (parque de 2.110 y las aperturas habilitadas, privadas y municipales).
- **Parte del sector:** s = S / (S + M), en cada escenario.

## Lectura, fijada antes

- **s < 1/3 en los dos escenarios:** el mandato explica la mayor parte de la demanda nueva de QF; el crecimiento del
  sector no alcanza. Apoya al mandato.
- **s > 2/3 en los dos:** el crecimiento del sector explica la mayor parte. Apoya al rival.
- **Otro caso:** mixto.

## Secundarios, descriptivos

1. **El rival sin descontar el ritmo previo:** S con todas las aperturas de 2014-2019. Junto, la misma cuenta para las
   aperturas de 2007-2013, que crearon demanda de QF sin que su matrícula ni su demanda se movieran.
2. **M completo:** sumando el mandato sobre las farmacias abiertas desde 2014 (28 horas semanales cada una).
3. **Cobertura con titulados (punto 4 de Bordón):** titulados de QF por año 2010-2024 (MINEDUC, archivos en UTF-8), con
   S y M expresados en cohortes anuales de titulación. Guarda: el promedio de 2013-2015 debe reproducir los 497 del
   manuscrito (±5); si no, se reporta la diferencia y su causa antes de usarlo.

## Límites, declarados antes

- **Horas legalmente exigidas, no empleo**, en los dos lados, como en la Sección VII.A.
- **El registro no trae cierres** y es una foto actual que cubre peor las cohortes antiguas, lo que infla las aperturas
  recientes frente a las previas. Eso agranda el auge y favorece al rival.
- **Supuestos de horario de la Sección VII.A** (12 horas diarias con el mandato, 8 con la regla anterior, siete días).
- **No cuenta otras fuentes de demanda de QF** (hospitales, industria, distribución), ni del sector ni del mandato.
