# Criterio fijado antes de correr: descomposición del alza del corte (demanda frente a cupos)

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 93. **Origen:** mapa de rivales,
prueba 3 (`docs/mapa_rivales_cadena.md`, eslabón iv).

## Por qué

La Sección VII.D dice que en los diez programas de QF que estaban en el sistema centralizado en 2013 "la presión de
demanda salió por el corte": los diez subieron el corte (mediana +46 puntos) mientras sus cupos bajaban de 1.021 a 966
(1ba). La explicación rival es que el corte subió porque se recortaron cupos, sin que hiciera falta más demanda. Las
dos mueven el corte en la misma dirección, así que el alza sola no las separa. Con los microdatos de postulación se
puede calcular qué corte habría resultado si solo hubieran cambiado los cupos, y qué corte si solo hubiera cambiado la
demanda.

## Qué se miró antes de fijar esto

Solo factibilidad, sin calcular ningún corte contrafactual:

- Libro de códigos del Archivo D (2013 y 2019): estado 24 = lista de seleccionados, 25 = lista de espera, 26 =
  seleccionado en una preferencia anterior. Los demás estados son postulaciones que no cumplen un requisito (por
  ejemplo, 17 = puntaje ponderado mínimo; 36 = promedio bajo 450).
- Cuántos de los diez programas llenan sus cupos. En 2013 llenan seis: los cuatro de baja selectividad tenían cupos
  vacíos y nadie en lista de espera. En 2019 llenan nueve; el décimo (Andrés Bello, código 41058) selecciona uno menos
  que su cupo y tiene 84 en lista de espera.
- El puntaje ponderado mínimo que exige la oferta en los cuatro programas de baja selectividad es el mismo en 2013 y
  2019 (500, 475, 450 y 450).

## Definiciones

- **Programas:** los diez de 1ba (código del DEMRE presente en 2013 y en 2019; script 78).
- **Fila del programa en un año:** las postulaciones a ese programa con estado 24 o 25, con el puntaje ponderado de esa
  preferencia (escala normalizada como en el script 24), en todas las preferencias del archivo. Son quienes cumplen
  los requisitos y no quedaron en una opción que ponían antes: la demanda efectiva que enfrenta el programa.
- **Cupos:** `TOTAL_CUPOS` de la oferta del DEMRE de ese año.
- **Corte con la fila F y los cupos Q:** el puntaje del postulante en el lugar Q de F, ordenada de mayor a menor. Si F
  tiene Q postulantes o menos, el programa no llena y el corte es el puntaje más bajo de F.
- **Guarda:** el corte calculado con la fila y los cupos del mismo año se compara con el observado (script 24) y se
  reporta la diferencia de cada programa. Si el alza media calculada difiere de la observada en más de 2 puntos, el
  script se detiene y se reporta.

## Descomposición

Para cada programa, con F13 y Q13 la fila y los cupos de 2013, y F19 y Q19 los de 2019:

- Alza total = corte(F19, Q19) − corte(F13, Q13).
- Parte de los cupos = promedio de [corte(F13, Q19) − corte(F13, Q13)] y [corte(F19, Q19) − corte(F19, Q13)].
- Parte de la demanda = promedio de [corte(F19, Q13) − corte(F13, Q13)] y [corte(F19, Q19) − corte(F13, Q19)].

Las dos partes suman exactamente el alza total: es la descomposición de Shapley, que promedia los dos órdenes en que se
puede cambiar primero una cosa y después la otra. **Primario:** el promedio simple de los diez programas de cada parte,
y la fracción del alza que explican los cupos.

## Lectura, fijada antes

Sea s = parte de los cupos / alza total, con los promedios de los diez programas.

- **s < 1/3:** la demanda explica la mayor parte del alza y el recorte de cupos no la explica. Apoya al mandato.
- **1/3 ≤ s ≤ 2/3:** mixto; pesan las dos.
- **s > 2/3:** el recorte de cupos explica la mayor parte. Apoya al rival.

Se reporta también en cuántos de los diez programas la parte de la demanda supera a la de los cupos.

## Secundarios, descriptivos

1. **El contrafactual directo del rival:** con la fila de 2013 y los cupos de 2019, cuánto habría subido el corte de
   cada programa, corte(F13, Q19) − corte(F13, Q13).
2. **Año por año:** la misma descomposición de cada año 2014-2019 frente a 2013, para ver cuándo aparece la parte de la
   demanda.
3. **Frente a las otras 17 carreras del pool:** la misma descomposición 2013-2019 para sus programas presentes en el
   sistema los dos años (clasificación por nombre del script 25). Se ordenan las 18 por la parte media de la demanda.
   QF destaca solo si queda primera (p = 1/18 = 0,056).

## Límites, declarados antes

- **Equilibrio parcial.** El contrafactual cambia los cupos de un programa y deja fijo el resto del sistema. En la
  asignación real, más o menos cupos en un programa cambian las filas de otros; eso no se mide.
- **La fila de 2019 excluye a quien quedó en una opción que ponía antes**, incluidos los programas nuevos de 2016-2019.
  Si un programa nuevo absorbe postulantes, la fila del preexistente se achica: el sesgo va contra la parte de la
  demanda.
- **El puntaje ponderado no es la misma escala todos los años** (cambian las pruebas de cada año y las ponderaciones de
  cada programa). Se compara en puntos, como el manuscrito.
- **Sin inferencia:** es una contabilidad de diez programas.
