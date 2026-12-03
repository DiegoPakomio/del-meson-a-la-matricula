# Avances potenciales y caminos ya explorados

Carpeta de respaldo para cuando alguien pregunte **"¿y por qué no hiciste X?"**.

Cada fila dice qué se intentó, qué salió con su número, y dónde está la evidencia. Sirve para una
reunión con la profesora, para contestarle a un compañero, o para no volver a gastar días en algo
que ya se descartó con criterio.

No es parte del manuscrito. La evidencia completa vive en `docs/hallazgos.md`; el triage de las
revisiones externas, en `docs/decisiones.md`. Acá está el índice navegable.

---

## A. Ya se probó y no funcionó

Cosas que se corrieron con criterio fijado de antemano y salieron negativas. El valor de tenerlas
escritas es que la respuesta deja de ser "no se me ocurrió" y pasa a ser "lo corrí y esto salió".

| Si te preguntan | Respuesta corta | Evidencia |
|---|---|---|
| ¿Por qué no un SDID o event-study sobre postulaciones de primera preferencia? | Se corrió. ATT +0,197, magnitud parecida a matrícula, pero **pre-RMSPE 0,153 contra 0,039** de matrícula. El sintético reproduce una caída de 26,5% frente a la observada de 39,6%. QF tiene el **segundo peor ajuste previo de las 18**. No hay contrafactual válido para esa variable | hallazgo 1j, script 37 |
| ¿Por qué el efecto de 2014-2017 no se presenta como el resultado limpio? | Porque **no se distingue de los placebos**: +13%, rango 7/18, p = 0,389 | hallazgo 1ac, script 56 |
| ¿No responden los postulantes al ingreso que publica el Estado? | Cuatro estimaciones, todas nulas: matrícula +0,02 y +0,15, postulaciones +0,20 y +0,19, con intervalos que incluyen cero. Verificado además con permutación falsa | hallazgos 1ap y 1aq, scripts 70 y 71 |
| ¿Y Google Trends, no muestra el salto de interés? | El salto **no sobrevive el placebo in-time**: repitiendo el cálculo centrado en cada una de las 150 semanas, QF queda 1ª o 2ª en el **41% de ellas**. El criterio original no incluía placebo y por eso "pasaba" | hallazgo 1ar, script 72 |
| ¿Y si usás el nombre de la **profesión** en vez del de la carrera, que es menos ambiguo? | Se corrió con los diez términos de profesión y placebo in-time desde el criterio. QF queda **rango 1 de 10** con el corte de 2014, pero también en el **85,7% de las 84 fechas candidatas** (100% con ventana de 36 meses). El test mide "quién creció en la década", no "quién saltó en 2014". Lateral llamativo: el término de profesión se acelera y el de carrera se desacelera (rango 8 de 9) | hallazgo 1bb, script 77 |
| ¿Entonces Google Trends sirve o no? | **No, y son tres diseños distintos.** Eventos de publicación (script 72), niveles por carrera (script 61) y aceleración por profesión con placebo (script 77). La vía está cerrada | hallazgos 1ar y 1bb |
| ¿Controlaste por shocks de universidad, como la gratuidad? | Sí, efectos fijos universidad × año: +14,5%. Pero la aleatorización posterior **no distingue a QF de los placebos**, rango 8/18 | hallazgo 1as, script 73 |
| ¿Se cerraron farmacias por el mandato? | No se puede medir: el campo de estado del registro del ISP **no data cierres**, y la proporción de inhabilitadas por cohorte de apertura no se comporta como supervivencia. Además el parque no se contrajo: aperturas de 198 por año antes y **245 por año después** | hallazgos 1au y 1at, script 74 |
| ¿Un GMM combinando todas las proxies? | Como estimador no aplica: no hay regresor endógeno y con N = 18 la ponderación óptima es ruido. La sobreidentificación sí aplica y se corrió: la cadena exige una elasticidad de 1,07 a 1,96 y ninguna de las cuatro estimaciones directas se superpone, aunque por poco (0,064) | hallazgo 1az, script 76 |
| ¿Un scatter de selectividad base contra crecimiento de matrícula? | Se corrió. Por programa, la correlación del corte de 2013 con el cambio de cupos es **+0,70**: fuerte y de signo **contrario** al esperado, porque los preexistentes de baja selectividad recortaron cupos. Con preferencias, +0,20. Además el diseño falla porque los programas que absorben el crecimiento abrieron después de 2014 y no tienen corte en 2013. (La primera versión, +0,11, estaba mal calculada por universidad) | hallazgo 1ba, script 78, `consultas_profe/21` |
| ¿Por qué no un diseño regional del mercado laboral para salir de una sola unidad tratada? | Se corrió con criterio fijado antes del código: los QF inscritos crecen más donde había más farmacias por QF, +0,25 por desviación estándar, p = 0,015. Pero ese gradiente **ya subía desde 2010** y, proyectado, no deja quiebre en 2014; **Odontología da casi lo mismo** (+0,248). No rompe el N = 1 ([detalle](01_mercado_laboral_regional.md)) | hallazgo 1bc, script 79, `consultas_profe/19` |
| ¿Se ve el shock en el empleo de las farmacias con datos del SII? | Los datos del SII no sirven y está medido por qué | `consultas_profe/15`, script 65 |

## B. No es factible con los datos que existen

Medido, no supuesto. Cada uno tiene el número que lo cierra.

| Si te preguntan | Por qué no se puede | Evidencia |
|---|---|---|
| ¿Por qué no un event-study de ingresos sobre el pool, mostrando pre-tendencias planas? | El período previo tiene **dos observaciones**: "Futuro Laboral 2009" (ingresos ~2006) y la edición 2015-2016 (ingresos 2012-2014), separadas por seis años y de series distintas. El panel anual consistente empieza en 2018, todo post-reforma. Las ediciones de 2013 y 2014, que traerían dos ventanas previas, se piden en el amparo contra el SIES (2026-09-28) | verificado 2026-09-23; `docs/solicitud_transparencia_sies.md` |
| ¿Por qué no usás la ENE para medir empleo de químicos farmacéuticos? | Los archivos públicos de la ENE traen los códigos a **un solo dígito**: ocupación 1 a 10 y actividad económica 1 a 21. No se puede aislar ni farmacéuticos ni farmacias, solo "profesionales" y "comercio". Haría falta una solicitud de microdatos al INE | verificado 2026-09-23 |
| ¿Por qué no un diseño de exposición regional sobre matrícula? | QF se dicta en **seis regiones antes de 2014**, y Metropolitana es el 57% de la matrícula. Las tres regiones que entran después (La Araucanía, Maule, Los Lagos) aportan el 38% del crecimiento y son ceros en el período previo, así que ni siquiera se puede tomar logaritmo | verificado 2026-09-23, cierra `consultas_profe/19` |
| ¿Y por la comuna de origen del estudiante, en vez de la sede? | El cruce funciona (MRUN con la base de egresados de enseñanza media), pero **no hay potencia**: las farmacias por egresado varían poco entre regiones (CV 0,23), y el efecto mínimo detectable (0,18 a 0,26 log-puntos por desviación estándar) es de dos a cinco veces el gradiente de una respuesta enteramente local. Se paró antes de correr, según la regla fijada | hallazgo 1be, script 81, `consultas_profe/24` |
| ¿Y la CASEN, que trae la ocupación a 4 dígitos, para medir el empleo de QF en farmacias? | Muestras de 15 a 43 farmacéuticos por ronda; 2009 no separa las farmacias del comercio; y la codificación de ocupaciones cambia entre rondas (en 2015 los farmacéuticos caen a 16 y "otros profesionales de la salud" salta de 28 a 158) | hallazgo 1bf, script 82 |
| ¿Subió el sueldo por hora o solo la jornada? | No se puede separar. El ingreso de mifuturo sale de la renta anual declarada al SII, sin horas; la ENE pública trae la ocupación a un dígito. Para el postulante da lo mismo, porque el retorno del título es el ingreso mensual; para leer el alza como precio, no | review del 2026-09-26, `decisiones` §1h |
| ¿Por qué el pool es de 18 carreras y no todas las que existen? | Hay 2.795 glosas distintas en MINEDUC; 343 cubren 2007-2019 completo y 152 superan las 100 matrículas por año. Pero son glosas, no carreras: una carrera se reparte en varias (Contador Auditor tiene unas ocho). El trabajo de mapeo a mano es la restricción, y la única vez que se verificó apareció un quiebre de 5% a 11% justo en 2013-2014 en las cinco carreras control originales. Además hay que excluir pedagogías (shock propio) y sustitutos cercanos (SUTVA) | `docs/pool_control_hagemann_preespecificado.md`, verificado 2026-09-23 |

## C. Posible, no hecho

Lo que sí se podría correr, con su costo y su riesgo declarado. Esto es lo que va a una reunión.

| Idea | Qué atacaría | Costo | Riesgo |
|---|---|---|---|
| **PC Isla del SIES** ([consulta 22](../consultas_profe/22_pc_isla_del_sies.md)) | Serie anual de ingreso al primer año con número de casos: el event-study de ingresos con tendencia previa | Formulario, aprobación y trabajo presencial; semanas o meses | Pide un investigador a cargo; no se sabe si los datos del SII se pueden cargar |
| **Rezago entre titularse e inscribirse en el registro** | Si la licencia se volvió más valiosa, el rezago debería acortarse contra las otras profesiones. Es una diferencia dentro de cada persona, robusta a los artefactos del registro | 1 día | Confundible con cambios administrativos del propio registro |
| ~~Declarar los límites estructurales como defensa preventiva~~ | **Aplicado** (2026-09-23, `70e0aea`) | | |
| ~~Dar protagonismo al contraste de cupos vinculantes~~ | **Aplicado** (2026-09-23) y **corregido** (2026-09-24): los diez programas del sistema en 2013 subieron el corte, mediana +46 puntos, mientras sus cupos bajaban de 1.021 a 966 | | |

## D. Se probó y fortalece

| Qué | Resultado | Evidencia |
|---|---|---|
| Test conjunto de rangos sobre los cuatro eslabones | QF **primera de 17**, suma de rangos 5 sobre un mínimo posible de 4, con margen de seis puestos sobre la segunda. Y muestra por qué Terapia Ocupacional no compite: le gana en matrícula pero queda 16 de 17 en demanda y 17 de 17 en aperturas | hallazgo 1ay, script 75 |
| SDID con el pool partido en salud y no-salud | Aguanta en las dos mitades: +34% con las nueve de salud (1 de 10) y +31% con las ocho de otras áreas (1 de 9) | hallazgo 1n, script 41 |
| Concentración de aperturas | Las aperturas de 2014-2019 son las que más se aceleran de todo el sistema, aunque con el matiz del contraste simétrico: rango 3 de 18 | hallazgos 1ak y 1an, scripts 66 y 67 |

---

## Regla de higiene

Las dos rondas de revisión asistida por IA trajeron cifras mal leídas: una confundió "el sintético cae
26,5% frente a una caída observada de 39,6%" con "capta el 26% de la varianza", y otra parafraseó las
51 prohibiciones de funcionamiento de la fiscalización de 2014 como "cierre de 51 locales". Y la
verificación propia también falló: la respuesta a esa ronda acusó de inventada una cifra que está en el
paper, y calculó por universidad cifras que presentó por programa (ambas corregidas el 2026-09-24).

**Toda cifra, venga de una revisión externa o de un cálculo propio sin script, se verifica contra
`docs/hallazgos.md` y contra el manuscrito antes de entrar a él o a una respuesta.**
