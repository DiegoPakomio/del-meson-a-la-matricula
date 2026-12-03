# Mapa de explicaciones rivales, eslabón por eslabón

**Fecha:** 2026-10-05. **Origen:** segunda conversación sobre la reunión con Paola Bordón. Su principio: no se va a
identificar todo, pero los datos tienen que permitir inferir la hipótesis. La forma de hacerlo es buscar, para cada
eslabón, una predicción en que el mandato y su explicación rival discrepen, y mirar cuál se cumple.

Cada prueba nueva lleva su criterio fijado antes de correr. Las pruebas usan el mismo procedimiento para QF y para
las carreras de comparación.

**Filtro (Bordón, vía Diego, 2026-10-05; `docs/decisiones.md` §14):** una prueba entra al mapa solo si enfrenta a un
eslabón con una rival que sigue en pie. Las preguntas que no distinguen a la ley de ninguna rival quedan fuera aunque
los datos permitan responderlas: diferencias entre hombres y mujeres, composición por ingreso de los admitidos y el
logit anidado de la primera preferencia.

## Eslabón por eslabón

| Eslabón | Explicación rival | Qué predice distinto del mandato | Evidencia que ya existe | Prueba nueva |
|---|---|---|---|---|
| (i) Shock laboral | La ley no se cumplió, o las farmacias ya tenían QF todo el día | Sin shock no hay alza de ingreso ni de demanda | Techo de 1.310 a 1.840 puestos con el registro del ISP; fiscalización de 2014 en prensa | Ninguna factible con datos públicos (CASEN y SII descartadas, 1bf y 1aj) |
| (ii) Retorno | Auge salarial de toda la salud; reversión del ingreso | El ingreso de las otras carreras de salud sube igual; QF solo recupera lo perdido | Rango 1 de 17 en ingreso relativo; la reversión típica no lo explica (1x a 1z) | Ingreso de Bioquímica como comparación cercana (ya en 1u: sube 43% de lo que sube QF) |
| (iii) Demanda | Auge de las carreras de salud o de ciencias | Bioquímica, Química y las carreras de salud suben igual que QF | Pool con nueve carreras de salud | **Control negativo: "de plan B a plan A" en Bioquímica y Química**, que no tienen mandato |
| (iii) Demanda | Reversión del ciclo (QF venía de caer) | La medida que sube es la que antes cayó | "De plan B a plan A" no cayó antes: estaba plana de 2007 a 2014 (1bi) | No hace falta |
| (iii) Demanda | Saliencia del caso de colusión (cobertura máxima en 2013) | La demanda sube con la admisión 2014, cuyas listas se cerraron después de esa cobertura | Event-study de "plan A": 2014 igual al período previo, sube en 2015 (1bh) | Año de quiebre estimado de la serie |
| (iii) Demanda | Gratuidad (2016), que favorece a los deciles bajos | El alza parte en 2016 y se concentra en el 60% más pobre | "Plan A" sube en 2015, antes de la gratuidad | ~~Archivo B~~ hecho: el alza es mayor en el 40% de mayores ingresos (QF 1 de 18) y parte en 2015; la gratuidad queda descartada (1bw) |
| (iii) Demanda | Más programas en el sistema crean demanda mecánicamente | La demanda sube solo donde se abren programas | Medidas en las mismas siete universidades | No hace falta |
| (iii) Demanda | La fracción que pone QF primera sube porque cae el denominador: al subir el corte, quienes la tenían de respaldo dejan de listarla (omisión estratégica, Larroucau y Ríos 2020) | El alza de la fracción viene de B (la listan de respaldo), no de A (la ponen primera); entre quienes superan el corte la fracción no sube | Nada: lo levantó el referato simulado del 2026-10-06 (R2.1) | ~~Descomponer la fracción en A y B~~ hecho: el primer escalón viene de A (m = 0,27); entre los de admisión probable, QF 1 de 18 (1by). El segundo escalón es casi la mitad B, como ya se sabía (1bl) |
| (iv) Cupos y corte | El corte sube porque bajaron los cupos, no porque subió la demanda | El alza del corte se explica por la caída de cupos | Ocho de diez programas redujeron cupos (1ba) | ~~Descomponer el alza del corte~~ Hecho: 43,5 de los 47,2 puntos son demanda; con la demanda de 2013, el recorte no habría movido el corte (1bp) |
| (v) Oferta | Expansión general de las privadas | Las mismas universidades abren de todo | Contraste simétrico, rango 3 de 18 (1an) | ~~Vacantes del SIES de todo el sistema~~ hecho: QF gana peso en la oferta de sus instituciones (1,5% a 2,5%), pero no se distingue (9 de 18; 3 de 18 sin normalizar; 1bx) |
| Matrícula | Movimiento del sistema (23 de 81) | Carreras de tamaño y régimen parecidos suben igual | SDID 2 de 18; programas preexistentes | ~~Control por magnitud~~ hecho: no se sostiene por \|ATT\| (3 y 6 de 18), con el mejor ajuste y cociente 1 de 18 en los dos pools (1bt) |
| Matrícula y retorno | Auge del sector farmacia, no del mandato | El técnico en farmacia, que trabaja para los mismos empleadores bajo supervisión del QF y no depende del 129 A, sube igual (ingreso y cantidades) | Aperturas de farmacias de 198 a 245 por año (1at). La matrícula de primer año del técnico pasa de 153 en 2013 a 844 en 2019 (1bq, contexto) | Bloque del técnico como termómetro del sector: (a) ~~ingreso~~ hecho: no acompaña a QF, θ = 0,03, intermedio por la regla (1bq); (b) ~~cantidades~~ hecho: la matrícula del técnico crece más que la de los técnicos de salud (1 de 9), pero desde 2010, antes de la ley, sin que QF se moviera entonces (1br); (c) ~~demanda del sector frente al mandato~~ hecho: el sector explica 23% a 28% de la demanda nueva de QF (1bs) |
| Cadena completa | Coincidencia de movimientos independientes | El perfil de QF no es raro entre carreras | Test conjunto: QF 1 de 17, p = 0,059 (1ay), fuera del paper | ~~Actualizarlo con "plan A"~~ hecho: QF 1 de 17, margen 7 (1bu); se propone para el paper |
| Matrícula | Un alza previa a la ley entra al efecto: la cohorte de 2014 eligió antes de la ley y ya estaba 0,11 sobre su contrafactual | El efecto con la ley en 2015 es menor y no se distingue | Referato del 2026-10-06b, R1.1 | ~~Pasar todos los SDID de matrícula a 2015~~ hecho (1bz a 1cc): el promedio de 2015-2019 no se distingue (5 de 18), falla la ley fingida en 2013 y la batería no lo sostiene; el bloque 2018-2019 queda 2 de 18 (+42%), pero 23 de 81 en el universo. La cadena sale mejor: test conjunto 1 de 17 y control sintético común 2 de 18. Cerrado en 1cg: con la matrícula fechada en 2018, HonestDiD con base 2017 resiste (varianza agrupada) y la extrapolación de 2012-2014 choca con la meseta de 2014-2017 |
| Cadena con calendario | La cadena no tiene el calendario de la ley: los eslabones se mueven a la vez, la oferta antes que la demanda, o la expansión es la de 2013-2014 o la del Decreto N°17 | Movimientos simultáneos o en otro orden; la ley fingida encuentra el mismo patrón; Bioquímica, que recibió el decreto, sigue el mismo calendario | Orden de los quiebres (1bl, 1bm, 1bo) | ~~Cada eslabón con su SDID desde su fecha~~ hecho (1cd a 1cg): en el pool se cumple (1, 1, 2 y 1 de 18; única con los cuatro); pasan la ley fingida y los controles negativos (Bioquímica solo tiene la parte tardía); en el universo de 50 falla por las instituciones (7 de 50), con demanda y matrícula 2 de 50. Con la oferta en programas (posterior, 1ch) se cumple en el universo (2, 2 y 2 de 50, la única); el sistema abre programas unos cuatro años después de la demanda, y QF abre más de lo que su demanda predice (1ci) |

## Orden propuesto

1. ~~Control negativo de la demanda: Bioquímica y Química.~~ Hecho: apoya al mandato (1bj).
2. ~~Año de quiebre de "plan A".~~ Hecho: 2015, apoya a la ley (1bk).
3. ~~Descomposición del alza del corte.~~ Hecho: apoya al mandato; el recorte de cupos explica menos de un décimo (1bp).
4. El técnico en farmacia como termómetro del sector. (a) ~~Ingreso~~ hecho: no acompaña a QF (1bq). (b) ~~Cantidades~~
   hecho: propio de farmacia, pero desde 2010 (1br). (c) ~~Demanda del sector frente al mandato~~ hecho: el sector
   explica 23% a 28% de la demanda nueva (1bs). Bloque cerrado: el auge del sector pierde sus tres apoyos.
5. ~~Control por magnitud.~~ Hecho: no se sostiene por |ATT| (3 y 6 de 18); mejor ajuste y cociente 1 de 18 (1bt).
6. ~~Archivo B: tramo de ingreso y gratuidad.~~ Hecho: no depende de la gratuidad (1bw).
7. ~~Test conjunto de la cadena actualizado.~~ Hecho: QF 1 de 17 con "plan A", margen 7 (1bu).
8. ~~Vacantes del SIES de todo el sistema.~~ Hecho: no distingue (1bx). QF gana peso en su oferta, pero otras carreras
   también lo hacen; el eslabón de la oferta queda como estaba.
9. ~~Denominador de la fracción que pone QF primera (referato R2.1).~~ Hecho: apoya al mandato, m = 0,27 (1by).
10. ~~La matrícula con la ley en 2015 (referato R1.1).~~ Hecho (1bz a 1cc): el efecto está en 2018-2019 y el promedio no
   se distingue; la cadena completa sale mejor. La cadena con calendario (idea de Diego, 2026-10-06) pasa a ser la prueba central.
11. ~~La cadena con calendario.~~ Hecho (1cd a 1cg): se cumple en el pool, pasa la falsificación y cierra el problema de
   HonestDiD; no se cumple en el universo de 50 por el número de instituciones.
12. ~~La cadena en el universo con programas y con eslabones dependientes~~ (posterior a 1ce). Hecho (1ch, 1ci): se cumple en
   el universo; el rezago del sistema respalda la fecha de 2018; la matrícula cierra sin residuo; QF abre más programas de
   los que su demanda predice. Queda abierta, con más evidencia, la flecha demanda → oferta (VII.H).
