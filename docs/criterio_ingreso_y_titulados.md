# Criterio: el ingreso relativo frente a la oferta de titulados de cada carrera

Propuesto y aprobado por Diego el 2026-10-10 ("dale"). Responde a R2.1 del referato de la undécima corrida (`feedback/referato_simulado_2026-10-10.md`,
triage en `docs/decisiones.md` §1o). Script 133, hallazgo 1cy. Se sube aprobado y antes de correr.

## La rival

En pesos constantes, el ingreso al primer año de QF casi no cambia entre 2012-2014 y 2014-2019 (+1,8%) y la mediana de las
demás carreras del pool cae 14,3% (1cu). Una explicación sin mandato es la oferta de titulados: si las demás carreras titulan
cohortes cada vez más grandes y QF no, su ingreso de entrada cae y la razón de QF sube, aunque la demanda por químicos
farmacéuticos no cambie. La predicción es la misma para cualquier carrera cuya oferta de titulados esté quieta.

## Datos

Titulados de pregrado profesional en universidades, por carrera genérica del MINEDUC (`area_generica`, la clasificación que
usa mifuturo para el ingreso), de los archivos de titulados 2007-2024 (`data/raw/mineduc/`, versión 20250718).

**Las cohortes de cada edición del ingreso**, con la correspondencia de los scripts 48 y 124 (el ingreso al primer año de la
cohorte c se percibe en c + 1):
- la edición 2015-2016 (ingresos 2012-2014) promedia las cohortes 2011 a 2013;
- las tres posteriores (ingresos 2014-2016, 2016-2018 y 2017-2019), las cohortes 2013-2015, 2015-2017 y 2016-2018.

**El cambio de la oferta** de cada carrera es el log del promedio de los titulados de las cohortes de las tres ediciones
posteriores (promedio de los tres promedios) sobre el promedio de las cohortes 2011 a 2013.

**Guarda:** los titulados de QF en 2013-2015 quedan a menos de 5% de los 497 por año que informa el apéndice (1cl). Si no,
se usa la regla de glosas del script 117 para todas las carreras y se informa.

## La prueba

Es la de la reversión (1ag, script 58), con la oferta en lugar de la caída:
- la variable es el cambio del ingreso de 1t (log de la razón contra la mediana de las demás, de 2012-2014 a 2014-2019);
- en las diecisiete carreras del pool, para cada carrera se ajusta por MCO el cambio del ingreso sobre el cambio de su oferta
  con las otras dieciséis;
- de cada carrera se calcula el residuo: el cambio observado menos el que predice su oferta;
- se ordenan los residuos, con los empates en contra de QF.

**Se informa además:**
- la pendiente y el R² de la recta;
- el cambio de la oferta de QF y su lugar entre las diecisiete;
- la mediana del cambio de las demás.

## Lectura fijada

- **Primera o segunda** (la regla del ingreso en el pool): la rival no explica el alza. VII.B dice cuánto predice la oferta de
  QF y que, descontada, QF queda en ese lugar. El Cuadro A3 suma la fila.
- **Entre la tercera y la sexta**: VII.B dice que el alza de QF supera la que predice su oferta, con su lugar, sin "la mayor".
- **Séptima o más abajo, o con residuo negativo**: la rival sigue en pie. VII.B lo dice con los números, y I y VIII dicen que el
  alza relativa del ingreso es la que predice una oferta de titulados quieta frente a carreras que crecen.

El eslabón del ingreso del Cuadro 2 no cambia de medida en ningún caso.

## Sensibilidades, sin lectura

- El universo de 34 carreras con el ingreso al primer año (1cs), misma prueba.
- La variante con QF fuera de las rectas de los placebos, como en 1cn.
- El cambio del propio ingreso en pesos constantes (B3 de 1cu) como variable, en lugar de la razón.

## Lo que ya se sabe

- En el panel de titulados de seis carreras (`data/processed/panel_titulados_2007_2024.rds`), entre 2011-2013 y 2013-2018
  las cinco distintas de QF titulan entre 31% y 60% más por año y QF, 7% (verificación del referato de la undécima).
- No se conocen los titulados de las otras once carreras del pool, la recta, los residuos ni los lugares.
