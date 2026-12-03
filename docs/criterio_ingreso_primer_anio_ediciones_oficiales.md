# Criterio: el ingreso al primer año con las ediciones oficiales anteriores a la ley

**Estado:** aprobado por Diego el 2026-11-04 ("Apruebo así"), con las tres decisiones de abajo en su recomendación,
antes de correr. Al aprobarlo no se había abierto ningún valor de ingreso ni de empleabilidad de las ediciones nuevas.
La precisión de cobertura de abajo (Derecho sí tiene dato en la 2017-2018) se anotó antes de correr y Diego la aprobó el
mismo día ("Apruebo, córrelo"), también sin valores abiertos. **Script:** 143. **Hallazgo:** 1dh. **Origen:** el SIES entregó el 2026-11-04, por el amparo
C13336-26, las bases "Estadísticas por Carrera" de las ediciones 2012-2013 a 2016-2017 (`docs/data_sources.md`, "SIES —
entrega del 2026-11-04"; `docs/pendientes.md` §2).

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). El ingreso es el único eslabón de la cadena sin
período previo ajustado: se mide como el cambio de la razón entre una edición previa y las tres posteriores (1t), y por
eso no lleva la regla de ajuste (nota del Cuadro 1). Contra él siguen en pie dos rivales. La primera es que no se conoce
la trayectoria previa de QF: el punto previo es uno solo, está reconstruido e incluye los ingresos de 2014, y los otros
dos (2006-2007 y 2006-2009) vienen de Futuro Laboral, otra fuente (1t, 1af, 1cw). La segunda, en el universo, es que 16
de las 50 carreras no tienen punto previo (1cs). Las ediciones oficiales traen tres ventanas enteras antes de 2014 para
casi todas las carreras.

## Decisiones fijadas al aprobar (Diego, 2026-11-04: las tres en su recomendación)

1. **Qué mide el eslabón en la cadena principal.** Decidido: el SDID por ediciones de la parte A reemplaza al cambio
   de 1t, y 1t pasa al Cuadro A2 como versión anterior. Es lo que pidió Paola (cada eslabón con su período previo, sus
   efectos año a año y su gráfico), y fijarlo antes de abrir los valores es lo que permite usar la medida nueva sea cual
   sea el resultado. La alternativa es dejar 1t como principal y la parte A como robustez.
2. **Las ventanas que incluyen 2014** (2012-2014 y 2013-2015). Decidido: fuera del panel principal, como en 1cr, y en
   dos sensibilidades.
3. **El cuarto año (parte D).** Decidido: se corre con la base oficial. El criterio de 1cr dejó fijado que, si
   llegaba "Estadísticas por Carrera", su ingreso al cuarto año reemplazaría a la reconstrucción.

## Precisión antes de correr (2026-11-04)

Al escribir el script se vio que la cobertura de arriba tenía un error de normalización: en la edición 2017-2018
Derecho aparece como "Derecho (*)", y la revisión de cobertura no quitaba el "(*)". Con la normalización del script 124
Derecho tiene dato en las seis ediciones, y las tres posteriores tienen 49 de las 50 carreras (falta solo Biología). La
regla ya preveía el caso ("los umbrales se recalculan con la misma fórmula"); lo que cambia es esto, sin haber abierto
ningún valor:

- **Panel:** el pool queda con las 18 del pool congelado, Derecho incluida, y el universo con 45 (las seis de la lista
  de abajo menos Derecho). Las dos cifras se fijaron mirando solo qué carreras tienen dato.
- **Umbrales:** en el pool, primera o segunda de 18 (p ≤ 0,111) con el ajuste fuera del tercio peor (13 o peor de 18);
  en el universo, cuarta o mejor de 45 (p ≤ 0,089) con el ajuste fuera del tercio peor (31 o peor de 45). En la parte B,
  sexta o mejor de 18. Con el ingreso primero o segundo de 18, el p de la cadena del pool sigue en 0,111.
- **Sensibilidad:** "Con Derecho, sin la edición 2017-2018" deja de tener objeto y se reemplaza por "Sin Derecho": las
  17 de la comparación de 1t.
- **El menú afinado:** sus seis medidas del ingreso usan las 17 sin Derecho, así que la parte A y la parte D entran al
  menú estimadas con esas 17, como entró el cuarto año de 1cr. En el universo entran con sus 45 carreras.
- **La búsqueda de ventanas:** el efecto del ingreso en cada una de sus tres ventanas es el promedio de las brechas de
  esas ediciones en el mismo SDID, como hace la búsqueda con las series anuales de los otros eslabones (script 138).
- **Una guarda más:** la razón oficial de QF al cuarto año en las tres ediciones posteriores reproduce la de la
  validación de 1cr.

## Lo que se miró antes de fijar esto

La estructura de los diez archivos (hojas, encabezados, número de filas y la hoja de definiciones de la edición
2012-2013) y qué carreras tienen dato en cada edición, sin abrir los valores. En las ediciones posteriores 2017-2018,
2019-2020 y 2020-2021, que ya se usan en 1t, solo qué carreras tienen dato.

## Lo que se sabe

| Qué | Lo que ya se sabe | Fuente |
|---|---|---|
| Primer año, pool | Razón de QF contra la mediana de las demás: 1,370 en 2006-2007, 1,456 en 2006-2009, 1,282 en 2012-2014 y 1,525 después (1,42, 1,54 y 1,61). Cambio +0,174, 1 de 17 | 1t, 1af, 1cw |
| La ventana 2013-2015 | Con las 12 carreras que tienen ficha: 1,219 en 2012-2014, 1,220 en 2013-2015 y 1,351 en 2014-2016 | 1t |
| Reversión | Residuo de QF +0,162, 1 de 17 | 1ag |
| Primer año, universo | QF +0,093, 3 de 34, con el punto de 2012-2014 | 1cs |
| Cuarto año, buscador | SDID con estas mismas tres ventanas previas: 2 de 18 (ajuste 4) y 2 de 45 (ajuste 2); antes de la ley QF subía un poco (6 de 18). La reconstrucción exagera el alza posterior de QF frente al promedio oficial (+0,147 frente a +0,087 en logaritmo) | 1cr |

No se sabe dónde cae, dentro de 2009-2013, la baja de QF entre 2006-2009 y 2012-2014. Si cae en las ventanas previas,
será difícil ajustar a QF antes de la ley, y la regla de ajuste puede dejar el eslabón sin cumplirse.

## Datos

Antes de correr, el zip se descomprime en `data/raw/mifuturo_estadisticas_2013_2017/` con sus huellas en `sha256.txt`;
el zip queda como está.

| Edición | Ingresos al primer año | Uso |
|---|---|---|
| 2012-2013 | 2009-2011 (hoja de definiciones del archivo: titulados 2008, 2009 y 2010) | Previa |
| 2013-2014 | 2010-2012 | Previa |
| 2014-2015 | 2011-2013 | Previa |
| 2015-2016 | 2012-2014 (nota metodológica de la edición) | Incluye 2014: fuera |
| 2016-2017 | 2013-2015 | Incluye 2014: fuera |
| 2017-2018, 2019-2020 y 2020-2021 | 2014-2016, 2016-2018 y 2017-2019 (1t) | Posteriores |
| 2018-2019 | 2015-2017 | Su base no está en el repo ni archivada |
| 2021-2022 en adelante | Desde 2018-2020 | Pandemia: fuera |

Las ventanas de 2013-2014, 2014-2015 y 2016-2017 salen del corrimiento: sus metodologías no están archivadas (1cr), y
el año de los titulados de sus encabezados avanza uno por edición.

## Medida

- **Carrera:** la carrera genérica del archivo, en la fila de universidades, con el nombre normalizado como en el script
  124 (sin tildes ni "(*)").
- **Ingreso:** el ingreso promedio al primer año de titulación de esa fila, en pesos de cada edición.
- **Variable:** el logaritmo de la razón entre el ingreso de la carrera y la mediana de las demás carreras de la misma
  comparación en la misma edición, la de 1t. No depende del deflactor de cada edición.
- **Panel:** balanceado, con las seis ediciones. Texto aprobado: "En el pool quedan QF y 16 de control: Derecho está en
  las cinco ediciones nuevas pero no tiene dato en la 2017-2018, así que queda fuera, como hoy. En el universo se esperan
  44: faltan Biología (sin dato posterior), Derecho, Ingeniería Civil Ambiental, Ingeniería en Control de Gestión,
  Ingeniería Civil Mecánica e Ingeniería en Matemática y Estadística." Corregido en la precisión de arriba: Derecho sí
  tiene dato, y quedan 18 y 45.

## Parte A. El SDID del ingreso al primer año

**Estimador.** El de la cadena (`synthdid::synthdid_estimate`, sin covariables), con las tres ediciones previas como
período de ajuste y las tres posteriores como período posterior. Cada carrera de control se trata por turno con las
demás de control como donantes y QF fuera. El efecto es el promedio de las brechas de las tres ediciones posteriores,
el mismo después que usa 1t.

**Qué se informa.** La brecha de cada edición (las dos que incluyen 2014, como descriptivo con los mismos pesos), el
efecto, el lugar con signo y los empates en contra, el error de ajuste previo (RMSPE de las tres ventanas) y los pesos de
unidad y de tiempo. Una figura con la brecha de QF por ventana sobre la de cada placebo, como las de la Figura 2.

**Regla, la del Cuadro 1.** En el pool, el eslabón se cumple si QF queda primera o segunda de 17 (p ≤ 0,118) y su ajuste
previo no está en el tercio peor (12 o peor de 17). En el universo, si queda en el 10% superior (cuarta o mejor de 44) y
su ajuste no está en el tercio peor (30 o peor de 44). Si el panel deja otro número de carreras, los umbrales se
recalculan con la misma fórmula (con 18 y 45, en la precisión de arriba).

## Parte B. Si QF ya venía subiendo

Descriptivo: el cambio de la variable de QF entre 2009-2011 y 2011-2013 y su lugar entre las carreras del pool y del
universo. Si QF queda en el tercio de mayor alza del pool (sexta o mejor de 17), la rival "ya venía subiendo" sigue en
pie para el primer año, sea cual sea el resultado de la parte A. Si no, la frase del manuscrito de que el ingreso de QF
"venía bajando" se fecha con estas ventanas.

## Parte C. La cadena con el eslabón nuevo

Con la decisión 1, la cadena se evalúa con la parte A como eslabón del ingreso y los otros tres como en el Cuadro 2 (los
resultados del script 134), en el pool y en el universo. El p de la cadena sigue siendo el mayor de los cuatro: si el
ingreso queda 2 de 17, sube a 0,118. Se informa qué carreras de control completan su cadena.

La búsqueda de ventanas con el ingreso (1dd y 1de) se repite dándole al ingreso las ventanas de al menos dos ediciones
posteriores seguidas (tres), con 3.000 especificaciones; la prueba principal de la búsqueda, con los tres eslabones de
series anuales, no cambia. En el menú afinado del apéndice (1cv) la parte A y la parte D se suman como dos formas más de
medir el ingreso: 14.112 especificaciones en el pool y 10.584 en el universo. Se informa el p afinado de cada una.

## Parte D. El cuarto año con la base oficial

El mismo panel y el mismo estimador con el ingreso promedio al cuarto año de "Estadísticas por Carrera" (universidades),
en lugar de la reconstrucción desde el buscador por programa de 1cr. El período posterior tiene tres ediciones, porque
falta la base 2018-2019 (1cr tenía cuatro con el buscador). La regla y la parte B son las de 1cr. Como lo fijó ese
criterio, esta medida reemplaza a la reconstrucción en el manuscrito y 1cr pasa a sensibilidad.

## Sensibilidades, sin lectura

- Las dos ventanas que incluyen 2014 como previas (la convención de 1t) y como posteriores.
- El promedio de las demás en lugar de la mediana.
- Con las ediciones de pandemia del repo: hasta la 2025-2026 en el primer año y hasta la 2023-2024 en el cuarto, porque la
  2025-2026 informa el quinto año como cuarto (1o).
- Sin Obstetricia (A3).
- Con Derecho, sin la edición 2017-2018 (reemplazada por "Sin Derecho" en la precisión de arriba).
- Las carreras fuera del panel que tienen al menos una ventana previa y dato posterior, entre ellas Ingeniería en Control
  de Gestión: el cambio de 1t desde su última ventana previa, como descriptivo.

## Guardas

El script se detiene si alguna falla, y se informa antes de seguir.

- **El zip** tiene la huella anotada en `docs/data_sources.md`.
- **Reproducción:** con el punto reconstruido, QF +0,174, 1 de 17 (1t); los lugares de los otros tres eslabones del Cuadro
  2, en el pool y en el universo.
- **La reconstrucción contra la base oficial:** en las 34 carreras con punto reconstruido, el ingreso al primer año de la
  edición oficial 2015-2016 difiere en menos de un peso del de los informes y las fichas; lo mismo en la 2016-2017 contra
  sus fichas. El script compara sin imprimir valores. Si no coinciden, el punto previo de 1t y de 1cs está mal y se
  informa antes que todo lo demás.
- **Ventanas:** la hoja de definiciones de la 2012-2013 dice titulados 2008 a 2010, y el año de los titulados de los
  encabezados avanza uno por edición.
- **Cobertura:** QF y las 16 del pool tienen dato en las seis ediciones; el panel del universo tiene las 44 de arriba, y si
  no, se listan las que difieren (con la precisión, las 18 del pool y 45 en el universo).

## Lectura, fijada ahora

- **La parte A se cumple en el pool:** el eslabón del ingreso pasa con un ajuste previo aceptable, y con la decisión 1 la
  cadena se evalúa con él.
- **No se cumple** (tercera o peor, o ajuste en el tercio peor): con la decisión 1, la cadena del pool no se cumple en su
  versión principal y el paper lo dice; 1t va al Cuadro A2 con su resultado. No se agregan pruebas para recuperarla.
- **El universo** se informa sea cual sea el resultado. Si el pool y el universo difieren, se dice.
- **Las partes B y D**, con las lecturas de arriba.

## Qué cambia en el manuscrito según el resultado

- **En todos los casos:** IV describe las cinco ediciones oficiales como fuente, citadas al ministerio, y la reconstrucción
  de 2015-2016 pasa al apéndice como validación. V mide el ingreso con el SDID y sus tres ventanas previas, la nota del
  Cuadro 1 deja de eximirlo de la regla de ajuste, y la declaración de lo diseñado después de ver datos suma esta medida
  (fijada conociendo 1t, 1af, 1cs y 1cr, antes de abrir los valores oficiales). Cambian el Cuadro 2, VI, la Figura 2 (un
  panel del ingreso, si Diego lo aprueba al integrar), el Cuadro A2 (1t como versión anterior), la búsqueda (V, VI y
  Cuadro A3) y el menú del apéndice, con sus números nuevos. El resumen, la introducción y la conclusión dicen el lugar que
  resulte.
- **El cuarto año (parte D):** VII.B y la frase de que el ingreso al cuarto año "se separa desde 2014" se reescriben con el
  resultado oficial.
- Las cinco ediciones entran a `papers/references.bib`. La redacción la aprueba Diego.

## Límites

- Las ventanas se superponen (cada una comparte dos años con la siguiente), así que la serie es suave y ajustar tres
  puntos es más fácil que ajustar años sueltos. El ajuste previo se informa siempre.
- Tres de las ventanas salen del corrimiento, sin metodología archivada.
- Falta la edición 2018-2019 (ingresos 2015-2017), y en el universo faltan seis carreras, entre ellas Biología e Ingeniería
  en Control de Gestión, que superan a QF en otro eslabón.
- La razón no depende del deflactor, pero los niveles en pesos no se comparan entre ediciones.
- El tratamiento es el paquete regulatorio de la Ley 20.724, como en el resto de la cadena.
