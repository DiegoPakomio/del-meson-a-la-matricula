# Criterio fijado antes de correr: año de quiebre de "de plan B a plan A"

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 87. **Origen:** mapa de rivales
(`docs/mapa_rivales_cadena.md`, prueba 2).

## Pregunta

¿En qué año cambia de nivel la serie de QF? Cada explicación predice un año distinto, porque cada episodio llega a
una admisión distinta:

| Año de quiebre | Explicación que lo predice |
|---|---|
| 2010 a 2012 | Ninguno de los episodios estudiados |
| 2013 o 2014 | Saliencia del caso de colusión (fallo del Tribunal de Defensa de la Libre Competencia en 2012; mayor cobertura del juicio penal en 2013). Las listas de la admisión 2014 se cerraron en enero de 2014, antes de la ley |
| **2015** | **Ley 20.724** (publicada en febrero de 2014; la admisión 2015 es la primera posterior) |
| 2016 | Gratuidad |
| 2017 o 2018 | Aperturas de programas, publicación del ingreso al primer año (noviembre de 2017) y Decreto N°17 (diciembre de 2017) |

## Método

- **Serie principal:** "de plan B a plan A" de QF menos el promedio de las 17 carreras del pool, cada año de 2007 a
  2019 (datos del script 84). Restar el promedio del pool quita lo que le pasa a todo el sistema en un año dado.
- **Modelo:** un solo cambio de nivel, con un promedio antes y otro después del año k. Años candidatos: 2010 a 2018
  (al menos tres años antes y dos después).
- **Año estimado:** el que deja el menor error cuadrático.
- **Peso de cada año:** probabilidad relativa de cada año candidato dada la serie, proporcional a SSR(k)^(−(n−2)/2)
  con n = 13 (verosimilitud de un cambio de nivel con varianza desconocida y prior plano sobre los años). Se reporta
  para todos los candidatos.

## Secundarios

- La misma estimación sobre la serie de QF sin restar el pool.
- La misma estimación para cada una de las 17 carreras del pool (su serie menos el promedio de las otras 16): cuántas
  tienen su quiebre en 2015 y en qué lugar queda el salto de QF entre los saltos de las 18, cada una en su año
  estimado. Esto dice si un quiebre en 2015 es común en el sistema.

## Lectura, fijada antes

- **Apoya a la ley** si el año estimado es 2015 y su peso supera tanto la suma de 2013 y 2014 (colusión) como el peso
  de 2016 (gratuidad).
- **Apunta a un rival** si el año estimado es 2013 o 2014 (colusión), 2016 (gratuidad) o 2017-2018 (episodios de fines
  de 2017).
- **Ambiguo** si el año estimado es 2015 pero su peso no supera alguno de esos dos.
- Con 13 años y un solo cambio de nivel, esto ubica el momento del cambio. No mide su tamaño frente a otras carreras,
  que ya midieron las pruebas anteriores.
