# Criterio fijado antes de correr: el ingreso del técnico en farmacia como termómetro del sector

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 94. **Origen:** mapa de rivales,
fila "Auge del sector farmacia"; pedido de Bordón de medir a los técnicos, los titulados y un posible auge del sector
(`docs/decisiones.md` §14, agregado del 2026-10-05).

## Por qué

Todas las comparaciones del paper son entre carreras universitarias. Descartan un auge de la salud o de la educación
superior, pero no uno propio de las farmacias: más locales, cadenas que se expanden o farmacias municipales suben la
demanda de químicos farmacéuticos igual que el mandato. El técnico en farmacia trabaja en las mismas farmacias, para los
mismos empleadores, como personal de apoyo bajo la supervisión del químico farmacéutico, y el Art. 129 A no cambia su
demanda. Un auge del sector le sube el ingreso a los dos; el mandato, solo al químico farmacéutico.

## Qué se miró antes de fijar esto (factibilidad)

- **No hay un punto confiable previo a la ley para el técnico.** Futuro Laboral 2010 trae su ingreso al primer año de
  las cohortes 2005-2006 ($247.057 de 2009), pero la carrera tuvo 8 titulados en 2007. El informe SIES N°5 de 2016
  (ingresos 2012-2014) trae seis técnicos de salud de centros de formación técnica, sin farmacia, y entre las 147
  fichas archivadas del sitio viejo de mifuturo no hay técnicos de salud. La CASEN se descartó en 1bf.
- **Después de la ley sí hay datos:** las tres ediciones sin pandemia que usa 1t (2017-2018, 2019-2020 y 2020-2021)
  traen a Técnico en Farmacia de centros de formación técnica, con 87 a 96 carreras técnicas en cada una.
- **Valores ya vistos:** el ingreso nominal del técnico en esas tres ediciones ($587.753, $616.727 y $618.167) y la
  razón de QF de 1t (1,42, 1,54 y 1,61). No se calculó la razón del técnico frente a las otras carreras.

## Diseño

La razón de QF sube dentro del período posterior a la ley, y su alza aparece con 2016 (1t). Un auge del sector con ese
calendario tiene que verse también en el ingreso del técnico en las mismas ediciones.

- **Ediciones y ventanas** (las de 1t): 2017-2018 (ingresos 2014-2016), 2019-2020 (2016-2018) y 2020-2021 (2017-2019).
- **Variable:** ingreso promedio bruto mensual al primer año de titulación (la columna que usa el script 48).
- **QF:** universidades; razón contra la mediana de las otras 16 carreras del pool en la misma edición, como 1t. Guarda:
  las tres razones deben reproducir las de 1t con diferencia menor a 0,005; si no, el script se detiene.
- **Técnico en Farmacia:** centros de formación técnica; razón contra la mediana de las demás carreras de centros de
  formación técnica que tienen ingreso al primer año en las tres ediciones (conjunto balanceado).
- **Cambio:** Δ = log(razón 2020-2021) − log(razón 2017-2018), para cada uno.
- **Estadístico primario:** θ = Δ del técnico / Δ de QF.

## Lectura, fijada antes

- **θ ≥ 0,5:** el ingreso del técnico acompaña al del químico farmacéutico. Apoya al rival (auge del sector).
- **0 < θ < 0,5:** intermedio; el técnico sube menos de la mitad que QF.
- **θ ≤ 0:** el ingreso del técnico no sube frente a los otros técnicos mientras el de QF sí. Apoya al mandato.

## Secundarios, descriptivos

1. El mismo cálculo con los técnicos de salud de centros de formación técnica como comparación (área Salud).
2. Dónde queda el Δ del técnico entre los Δ de todas las carreras de centros de formación técnica del conjunto
   balanceado (rango y percentil), para saber si su movimiento es grande frente al ruido normal entre ediciones.
3. Las ediciones con pandemia (2021-2022 a 2025-2026), como en 1t.
4. El punto de Futuro Laboral (cohortes 2005-2006), con la razón del técnico frente a las carreras técnicas de esa base
   y la advertencia de los 8 titulados. No entra a la lectura.

## Límites, declarados antes

- **No prueba el salto de 2014-2015**, solo el movimiento dentro del período posterior. Un auge que hubiera ocurrido
  entero antes de la primera ventana no se vería.
- **La oferta de técnicos crece mucho** (la matrícula de primer año pasa de 153 en 2013 a 844 en 2019). Más técnicos
  titulados bajan su ingreso aunque el sector crezca. La mayor parte de esos matriculados se titula después de 2019,
  fuera de las ventanas, pero si el efecto existe, sesga hacia "apoya al mandato".
- **Comparación entre mercados distintos:** el ingreso de QF se mide frente a carreras universitarias, y el del técnico
  frente a carreras técnicas. Cada uno se compara con su propio mercado.
- **Sin inferencia:** son dos carreras y tres ediciones.
