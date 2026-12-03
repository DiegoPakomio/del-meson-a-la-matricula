# Criterio fijado antes de correr: la matrícula con tratamiento desde 2015

**Estado:** aprobado por Diego el 2026-10-06, antes de correr. **Scripts:** 104 en adelante. **Hallazgos:** desde
1bz. **Origen:** referato simulado del 2026-10-06, sexta corrida, comentario R1.1
(`feedback/referato_simulado_2026-10-06b.md`). **Decisión de Diego (2026-10-06), tomada antes de ver ningún resultado
con el año nuevo:** todos los SDID de matrícula pasan a tratamiento desde 2015, y la especificación con 2014 queda como
robustez. Reemplaza un borrador anterior que solo agregaba la versión desde 2015 al lado de la principal.

Pasa el filtro de alcance (`docs/decisiones.md` §14): defiende el único eslabón identificado frente a una rival en pie.

## Por qué se cambia

La matrícula de 2014 se cerró en enero, con las listas de postulación cerradas desde diciembre de 2013, y la ley se
publicó el 14 de febrero de 2014. Antes de la publicación ninguna nota de prensa sobre la ley mencionó la exigencia
(apéndice), así que tampoco hay anticipación visible. La cadena, además, no alcanza a operar en ese plazo: la demanda se
mueve desde la admisión 2015 y las universidades solo veían la demanda hasta 2013 (argumento de Diego). La cohorte de
2014 no pudo responder a la ley.

El preregistro del SDID (`docs/preregistro_scm_matricula.md`, §5) fijó 2014 como primer año tratado con un argumento
explícito: se esperaba un efecto cercano a cero en 2014-2015, de modo que incluirlos "diluye el efecto a la baja". Los
datos no cumplen esa premisa. En 2014 QF ya está 0,113 sobre su contrafactual, casi lo mismo que en 2015-2017, así que
incluir 2014 le atribuye a la ley un nivel que existía antes de que pudiera actuar. Con el cambio, todo el paper usa el
mismo primer año: las medidas de demanda ya parten en la admisión 2015.

La razón es sustantiva y no depende del resultado. Por eso se decide antes de correr, y la versión con 2014 se sigue
reportando.

## Qué se sabe antes de fijar esto

- **Brechas anuales de la versión con 2014** (script 18; vistas el 2026-10-06 al preparar el referato): 0,113 en 2014,
  0,120 en 2015, 0,130 en 2016, 0,121 en 2017, 0,409 en 2018 y 0,539 en 2019. ATT 0,239, RMSPE previo 0,039, rango 2 de 18
  por |ATT| (1f).
- **2014-2017 no se distingue de los placebos:** rango 7 de 18 (1ac).
- **Placebos en el tiempo** (1bv): −0,155, −0,105, −0,061, +0,049 y +0,103 con la ley fingida en 2009 a 2013.
- **Matrícula de primer año de QF:** 735 en 2012, 792 en 2013, 868 en 2014, 884 en 2015, 958 en 2016, 997 en 2017, 1.338
  en 2018 y 1.539 en 2019.
- **Expectativa gruesa, declarada.** Si el SDID se ancla en 2014, su ATT de 2015-2019 queda cerca del promedio de las
  brechas de 2015-2019 menos la de 2014: unos 0,15. El salto de 2018-2019 queda en unos 0,30 y 0,43 sobre ese nivel. No se
  conoce el lugar de QF entre las 18 en ninguno de los análisis, porque los placebos también se reestiman.

## Lo que no cambia

El pool congelado de 18, el logaritmo de la matrícula de primer año, la ventana 2007-2019 y el estimador. Tampoco la
convención de los placebos: QF queda fuera de los donantes en cada reasignación. Cada análisis conserva su regla de
lectura ya fijada. Las medidas de demanda, el ingreso, el shock, la descomposición del corte, las vacantes y los años de
quiebre no se tocan.

## La especificación nueva

- **Tratamiento:** QF desde 2015. El período previo es 2007-2014 (ocho años) y el posterior, 2015-2019.
- **Estimandos:** el primario es el ATT de 2015-2019. El secundario sigue siendo el de 2016-2019, la primera ola de
  aperturas, como en el preregistro. Se agregan, fijados ahora antes de correr (Diego, 2026-10-06):
  - **el efecto de cada año, 2015 a 2019,** con el lugar de QF entre las 18 ese año, por |brecha| y con la brecha de
    cada placebo calculada con el mismo procedimiento;
  - **el bloque 2018-2019,** con su propio lugar entre los placebos. Se justifica por el mecanismo y no por el
    resultado: es cuando entran en operación los programas abiertos después de la ley (244 de las 341 matrículas
    adicionales de 2018 están en programas que no existían el año anterior), y el paper ya ubica ahí la separación
    frente a los placebos y el test de Hagemann.
- **Cómo se presentan:** el resumen, la introducción y la conclusión encabezan con la trayectoria (los años 2015-2017
  y el bloque 2018-2019, cada uno con su número), y el promedio de 2015-2019 va después. El promedio sigue siendo el que
  entra a la cuenta de cobertura, porque esa cuenta suma todas las cohortes.
- **Inferencia:** placebo in-space con el mismo año de tratamiento. El primario es el rango por |ATT| entre 18; el
  secundario, el cociente de RMSPE. Se informa también el intervalo con la varianza placebo del SDID.
- **Event-study (Figura 1):** año base 2014 en lugar de 2013.
- **HonestDiD:** sobre los coeficientes de 2018 y 2019 con base 2014, con el mayor cambio anual previo medido hasta 2014.
- **Test de Hagemann:** la ventana de normalización pasa de 2010-2013 a 2011-2014, los cuatro años anteriores al
  tratamiento.

## Análisis que se rehacen, cada uno con su regla ya fijada

| Análisis | Qué cambia | Lectura (la ya fijada) |
|---|---|---|
| SDID principal: ATT, placebo, leave-one-out, ventana 2016-2019, intervalo (1f) | Tratamiento desde 2015 | Rango por \|ATT\| entre 18; con la regla de 1bi, se distingue con 1 o 2 de 18 y el ajuste fuera del tercio peor |
| Placebos en el tiempo (1bv) | Datos 2007-2014; ley fingida en 2009 a 2014 (seis) | Pasa si el \|ATT\| de los seis años falsos es menor que el ATT nuevo |
| DiD y control sintético con intercepto (1bv) | Tratamiento desde 2015 | Sostiene a QF con 1 o 2 de 18 y el ajuste fuera del tercio peor |
| Ventana previa corta (Cuadro A2) | 2011-2014 en lugar de 2010-2013 | Se informa el rango |
| Carreras genéricas y pools por primeras preferencias (1bt) | Tratamiento desde 2015; los donantes se eligen igual que antes, con 2011-2013 | Regla de 1bi en cada pool |
| Pools de salud, otras áreas y salud amplio (Cuadro A3) | Tratamiento desde 2015 | Se informa el rango |
| Universo de 81 carreras (1bd) | Tratamiento desde 2015 para cada carrera | Rango por \|ATT\| primario; cociente secundario |
| Programas preexistentes (Figura 4) | Tratamiento desde 2015 | Se informa el rango |
| Comparación dentro de cada universidad | Promedio de 2015-2019 con base 2014 | Rango entre 18, como antes |
| Años sin aperturas frente a los placebos (1ac) | Ventana 2015-2017 en lugar de 2014-2017 | Rango por \|ATT\| |
| Test conjunto de la cadena (1bu) | El componente de matrícula usa el ATT nuevo de cada carrera | Su regla: suma de rangos y margen con la segunda |
| Control sintético común (1bn) | La matrícula se mide desde 2015 | Su regla: índice, 1 o 2 de 18 con ajuste fuera del tercio peor |
| Magnitud de 2019 (Sección VI) | Contrafactual con el ATT nuevo y con la brecha nueva de 2019 | Se informan las dos, como antes |
| Cobertura del shock y costo (VII.F) | Cohortes 2015-2019 con las brechas nuevas | Se informan en todo el rango de horarios de VII.A (10, 12 y 14 horas; parques de 2.110 y 2.952 locales), con doce horas como valor central |

**Agregado el 2026-10-06, después de correr el núcleo (script 104, hallazgo 1bz) y antes de correr el resto de la
batería (Diego, "sigamos").** Como el encabezado es la trayectoria, cada análisis de la tabla que estima brechas por año
informa además el lugar de QF en el bloque 2018-2019, calculado con el mismo procedimiento que su estimando. Es un dato
adicional: la lectura de cada análisis sigue siendo la regla ya fijada sobre su estimando, y el bloque no la reemplaza.
Se agrega sabiendo que en el núcleo el bloque quedó 2 de 18 y el promedio 5 de 18.

## Secundarios nuevos

1. **¿Es rara la brecha de 2014?** Cada una de las 18 carreras se trata en 2014 con datos de 2007 a 2014, y QF se ordena
   por |brecha de 2014|.
   - QF 1 o 2 de 18: el alza de 2014 es propia de QF y anterior a la ley.
   - QF 3 de 18 o peor: el alza está dentro de la variación de un año del pool.
   - Se compara además con los placebos en el tiempo de QF, como descripción.
2. **¿Qué programas suben en 2013 y 2014?** Matrícula de primer año de QF por institución, 2011 a 2015, desde los
   microdatos. Descriptivo.
3. **Pesos de unidad y de tiempo de la versión nueva,** y su brecha año a año.

## Qué cambia en el manuscrito, fijado ahora

- **La Sección V** fecha el tratamiento en 2015, con la razón, y declara una vez el cambio respecto del preregistro.
- **Todas las cifras de matrícula** del resumen, la introducción, las Secciones VI a VIII, los cuadros y las figuras
  pasan a la versión desde 2015. El +27% deja de ser la cifra central; lo reemplaza el ATT nuevo, sea cual sea.
- **La versión con 2014 queda como una fila del Cuadro A2**, rotulada como la especificación preregistrada.
- **Si un análisis cambia de lectura,** por ejemplo si QF deja de distinguirse en el principal, el texto lo dice así. No
  se agregan pruebas nuevas para recuperar el lugar de QF.

## Guardas

- Cada análisis reproduce primero su resultado con 2014 antes de pasar a 2015. El principal debe dar ATT 0,239, RMSPE
  previo 0,039, brecha de 2014 de 0,113 y QF 2 de 18.
- Panel balanceado de 18 carreras por 13 años, sin ceros.
- Los resultados nuevos se guardan con sufijo `_2015` y no sobrescriben los originales.
- En el secundario 2, la suma por institución reproduce la matrícula de QF del panel en 2011 a 2015; si difiere, se
  informa la diferencia y no se usa.

## Límites

- **Posible anticipación.** Con 2014 en el período previo, el contrafactual se ancla en un año que ya incluye el alza
  previa a la ley. Si una parte de esa alza fuera anticipación, la versión nueva la descuenta de más. La prensa no la
  muestra, pero tampoco la descarta del todo.
- **El cambio es posterior al preregistro.** Se decide antes de ver los resultados con 2015, pero con las brechas anuales
  ya conocidas, que permiten anticipar más o menos la magnitud. El lugar de QF no se conoce.
- **El secundario 1 es ruidoso,** porque tiene un solo año posterior por carrera.
