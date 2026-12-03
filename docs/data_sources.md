# Manifiesto de fuentes de datos

Inputs del proyecto: origen, cobertura, acceso y estado. Los datos crudos no se
versionan (`data/raw/**` está en `.gitignore`); los objetos procesados en
`data/processed/` son conteos agregados anónimos. Este manifiesto reemplaza la idea de
un script de descarga automática, porque los endpoints públicos no siempre son estables.

## Inputs públicos (descarga directa)

| Fuente | Contenido | Cobertura | Acceso | Ruta local (raw) | Estado |
|---|---|---|---|---|---|
| **MINEDUC — Matrícula Ed. Superior** | Matrícula por estudiante-programa-año | 2007-2025 | datosabiertos.mineduc.cl (bases "Matrícula en Educación Superior") | `data/raw/mineduc/` | Descargado |
| **MINEDUC — Titulados Ed. Superior** | Titulados por programa-año | 2007-2024 (versión 20250718); 2024-2025 (versión 20260817) | datosabiertos.mineduc.cl (bases "Titulados") | `data/raw/mineduc/`; versión nueva en `data/raw/mineduc/version_20260907/` | Descargado |
| **DEMRE — Postulación y selección** | Microdatos de admisión centralizada (Archivo D) + oferta académica (vacantes, ponderaciones) | 2007-2019 (usado) | Portal Datos Abiertos DEMRE → portal-transparencia.demre.cl/portal-base-datos (Tipo "Postulación") | `data/raw/demre/AAAA/` | Descargado (contiene datos personales; solo se versionan conteos) |
| **SIES — Oferta Académica 2010-2025** (`Oferta_Academica_2010_al_2025_SIES_02_06_2025_WEB_E.zip`, 13,4 MB; CSV de 241 MB adentro, Latin-1, `;`) | Un registro por programa, sede, jornada y año: vacantes del semestre uno y dos, carrera genérica, tipo de plan, vigencia, código DEMRE, aranceles | Procesos 2010 a 2025 (cada proceso se informa entre octubre y diciembre del año anterior) | mifuturo.cl/bases-de-datos-de-oferta-academica/; glosario en `Glosario_Oferta_Academica_2010_al_2026_SIES_WEB_EE-1.pdf` | `data/raw/sies_oferta/` | Descargado el 2026-10-05. Falla de reporte: programas vigentes con estudiantes nuevos con cero vacantes (27% en las carreras del pool en 2011, 15% en 2016); ver `docs/criterio_vacantes_oferta.md` |
| **Mineduc — Pruebas de admisión, PAES 2024 a 2026** (archivo C de postulaciones, por MRUN, y oferta definitiva) | Una fila por preferencia | 2024-2026 | datosabiertos.mineduc.cl/pruebas-de-admision-a-la-educacion-superior/ | `data/raw/demre_mineduc/` (enlaces duros al repo conjunto) | Descargado el 2026-10-11 en el repo conjunto; enlazado el 2026-12-01 (script 144). Datos personales |
| **CNED — INDICES, base de matrícula 2005-2026** | Un registro por programa y año, con vacantes y matrícula | 2005-2026 | cned.cl/institucional/bases-de-datos/ | `data/raw/cned/` (enlace duro al repo conjunto) | Bajado el 2026-10-20 en el repo conjunto; enlazado el 2026-12-01. Script 144 |
| **BCN — Historia de la Ley 20.724** | PDF de la historia de la ley (~1093 pp.) | 2010-2014 | bcn.cl (Historia de la Ley) | `data/raw/bcn_historia_ley/` | Descargado |
| **Literatura internacional** | PDFs comparados (PGEU, WHO Europe, Kleiner et al.) | — | Descarga directa | `data/raw/internacional/` | Descargado |
| **mifuturo — Bases del Buscador de Empleabilidad e Ingresos** | Empleabilidad, ingreso al 4° año (en tramos), retención y duración real, por carrera-institución | 9 ediciones, 2018 a 2025-2026 (ingresos de 2014-2016 a 2022-2024) | www.mifuturo.cl/mi-futuro-buscadores/ | `data/raw/mifuturo/` | Descargado 2026-09-11 |
| **mifuturo — Buscador de Empleabilidad e Ingresos, ediciones 2012-2013 a 2016-2017** | Lo mismo por programa (empleabilidad al 1er año, ingreso al 4° año en tramos, deserción o retención, duración real, arancel); sin ingreso al 1er año, que está en "Estadísticas por Carrera" (llegó del SIES el 2026-11-04, ver abajo). Carrera genérica solo desde 2015-2016; la 2012-2013 sin tipo de institución | 5 ediciones; ingresos de 2009-2011 a 2013-2015 (verificada la 2015-2016; las demás por corrimiento, a confirmar) | Copias enviadas por Paola Bordón el 2026-10-07; son las ediciones que el ministerio retiró de la web y que pide el amparo C13336-26. Otros siete archivos del envío son idénticos a los de `data/raw/mifuturo/` | `data/raw/mifuturo_buscador_2013_2017/` (huellas en `sha256.txt`) | Recibido 2026-10-07; uso fijado en `docs/criterio_ingreso_4to_anio_ediciones_previas.md` antes de abrir los valores; usado en 1cr (script 123) |
| **mifuturo — Estadísticas por Carrera** (compilación RECONSTRUIDA, sin verificar) | Ingreso y empleabilidad por carrera genérica y tipo de institución; incluye ingreso al 4° año POR COHORTE dentro de cada edición y, en la edición 2019-2020, la trayectoria de ingresos de la cohorte 2008 del 1er al 10° año, que es el único dato de ingresos anterior a 2014 hallado hasta ahora | 7 ediciones entre 2017-2018 y 2025-2026 (faltan 2018-2019 y 2024-2025) | Un tercero (GPT) la reconstruyó a pedido de Diego a partir de mifuturo.cl; NO es una entrega oficial | `data/raw/Empleabilidad e ingresos rescatado/` | NO USAR sin re-verificar. Ver nota abajo | `;`-separado, decimal `,`, encoding Latin1 (`read.csv2`).
| **mifuturo — Estadísticas por Carrera, ediciones 2015-2016 y 2016-2017** (fichas del sitio viejo, Wayback Machine) | Ingreso al 1er a 5° año, empleabilidad, titulados y trayectoria de las cohortes 2000-2001, por carrera genérica y tipo de institución. Valores exactos (llamadas JavaScript) | 2015-2016: ingresos 2012-2014, 6 del pool (sin QF). 2016-2017: ingresos 2013-2015, 12 del pool (con QF) | web.archive.org, `mifuturo.cl/index.php/component/tbusca/?view=futurolaboral&layout=detail&ID='NNN'` | `data/raw/mifuturo_fichas_wayback/` | Descargado 2026-09-16. Las fichas no traen nombre: se identifican por su trayectoria contra la edición 2017-2018 (quinto barrido) |
| **SIES — Informe "Empleabilidad e ingresos en carreras de Educación"** (Reporte N°6, 2016) | Ingreso al 1er y 5° año de las pedagogías (PDF de imagen) | Ninguna carrera del universo | bibliotecadigital.mineduc.cl, handle 4620 | `data/raw/sies_reportes/descarga_n6/` | Descargado 2026-10-07 para medir la cobertura del universo (1cs); no aporta. Los informes N°1 a N°4 del mismo lote son de otros temas (acceso, estudiantes extranjeros) |
| **SIES — Informes "Empleabilidad e ingresos en carreras de Salud / Tecnología"** (Reportes N°5 y N°7, 2016) | Ingreso promedio al 1er y 5° año por carrera genérica, de la base 2015-2016 (ingresos 2012-2014) | Salud: 10 del pool, con QF. Tecnología: Ing. Civil Industrial e Ing. en Construcción | bibliotecadigital.mineduc.cl, handles 4619 y 4626 | `data/raw/sies_reportes/` | Transcritos 2026-09-16 y verificados contra la variación impresa. Misma base que las fichas (coinciden al peso). Con las fichas, la edición 2015-2016 cubre las 17 carreras del pool |
| **Prensa 2013-2017 sobre publicaciones de mifuturo** (Emol, BioBío, 24horas, Universia; más un anuncio de la U. Autónoma y la fiscalización de 2014) | Rankings de ingreso al 1er y 4° año y de empleabilidad por carrera genérica, tal como se publicaron; notas sobre QF y la Ley de Fármacos | Ediciones 2013-2014 a 2017-2018. Ingreso al 1er año en texto solo desde la 2015-2016 | web.archive.org (índices CDX de 15 medios) y sitios vivos | `data/raw/prensa_mifuturo/` (artículos, `cifras_prensa_qf.csv`, `indices_cdx/`) | Séptimo barrido, 2026-09-16. Uso: validación de lo reconstruido (13 de 17 coinciden al peso en la 2015-2016), empleabilidad previa de QF (96,3% y 95,9%) y fechas de visibilidad pública. No reemplaza a las fuentes oficiales |
| **Futuro Laboral — actualización de diciembre de 2010** (fichas y sección "44 carreras", Wayback Machine) | Ingreso promedio al 1er, 2°, 3er y 4° año de titulación por carrera genérica y tipo de institución (pesos de octubre de 2010); por institución, empleabilidad, matrícula, retención y PSU | Ingresos de 2009: 1er año = cohorte 2008, 4° año = cohorte 2005. Las 17 carreras del pool más Derecho | web.archive.org, `futurolaboral.cl/php_sies/grafico1.php?carrID=N` (capturas de mayo a octubre de 2011) y `futurolaboral.cl/fies/40detalleInstitucion.php?siesid=N` | `data/raw/futurolaboral_wayback/edicion_dic2010/` | Octavo barrido, 2026-09-17. Fichas y sección institucional coinciden al peso en las 15 carreras que están en ambas. El archivo de datos original (`futuro_laboral_diciembre_2010.xls`) no está archivado |
| **mifuturo — rastro de las ediciones 2012 a 2014** (páginas, índices y copias de terceros, Wayback Machine) | NO contiene ingresos: son las páginas "Bases de datos > Mi Futuro" que enlazaban las planillas hoy perdidas, la nota metodológica de 2012 (cohortes 2000, 2001 y 2005-2009), índices CDX del dominio, la imagen de empleabilidad de 2012 y fichas de terceros (universitarios.cl 2014, UNAB 2011-2012, USS 2012) | Capturas de 2012 a 2018 | web.archive.org | `data/raw/mifuturo_ediciones_2012_2014/` | Noveno barrido, 2026-09-17. Sirve como prueba de que las planillas existieron y de que no están archivadas |
| **Google Trends — interés de búsqueda en Chile** | Índice mensual de búsquedas web (0-100, relativo a todas las búsquedas de Chile y al máximo de cada serie) para 31 términos: nombres de carrera del pool, nombres de profesión, "sueldo químico farmacéutico" y una consulta conjunta de control | Enero 2009 a diciembre 2019 | trends.google.com, API explore + widgetdata/multiline (script 60), cada término en su propia consulta | `data/raw/google_trends/` (un .json por término, `manifiesto.csv`) | Descargado 2026-09-18. Google trabaja sobre una muestra: otra descarga puede diferir algo, por eso el análisis lee estos archivos. Obstetricia y Puericultura y "sueldo químico farmacéutico" no pasan la factibilidad (demasiados meses en 0) |
| **Prensa 2013-2016 sobre la Ley de Fármacos y el QF** (ruta B, Internet Archive) | Notas de 14 medios nacionales con "farmac" o "quimic" en la dirección: copias archivadas, frases que nombran al QF y clasificación por categoría | Enero 2013 a enero 2016 (863 notas distintas; 1.109 copias bajadas) | web.archive.org, índices CDX por medio y año (scripts 62 y 63) | `data/raw/prensa_ley_farmacos/` (índices, `html/`, `frases_qf.tsv`); clasificación en `data/processed/prensa_ley_farmacos_clasificacion.tsv` | Barrido 2026-09-18 con protocolo previo (`docs/busqueda_prensa_ley_farmacos.md`). Uso: fecha y existencia de la señal pública de la exigencia; no mide lectores |
| **SII — Estadísticas de Empresas por actividad económica** | Número de empresas, ventas, trabajadores dependientes (personas y ponderados por meses), renta neta informada en UF, por año comercial y actividad (CIIU4.CL del SII, aplicada a toda la serie); también por tramo de trabajadores | 2005-2024 | sii.cl/sobre_el_sii/estadisticas_de_empresas.html, `EMPRESAS.zip` (formato abierto, versión del 25-11-2025) | `data/raw/sii_empresas/` | Descargado 2026-09-18. Farmacias = 477201. En `PUB_ACT.txt` el punto separa miles; en `PUB_ACT_TRTRAB.txt` es decimal. La serie de farmacias la mueven pocos empleadores grandes que entran y salen del código (hallazgo 1aj): no sirve para medir contratación de QF |
Formato DEMRE Archivo D: CSV `;`-separado; el esquema cambia entre años (8 vs 10
preferencias; nombres de columna) — el parser de `scripts/24` lo maneja por patrón.

## Inputs por Ley de Transparencia (acceso gestionado)

| Fuente | Contenido | Estado |
|---|---|---|
| **SIES — Empleabilidad e ingresos por carrera** | Serie histórica con pre-período | Solicitada 2026-08-16 (folio AJ025T0003577). **Respondida sin entrega el 2026-09-28** (Carta DAI/964): niega la base con n y remite a mifuturo, que parte en 2017-2018. **Amparo presentado el 2026-09-29, rol C13336-26**, acotado a las bases de las ediciones 2012 a 2016-2017; ver `docs/solicitud_transparencia_sies.md`. **Entregado el 2026-11-04, salvo la edición 2012:** `data/raw/AJ025T0003577.zip`, diez planillas (Estadísticas por Carrera y Buscador, ediciones 2012-2013 a 2016-2017); detalle abajo, en "SIES — entrega del 2026-11-04" |
| **ISP — Registro de establecimientos farmacéuticos** | 8.551 registros: tipo, empresa/RUT, dirección, comuna, región, estado actual, nº y fecha de resolución de apertura, lat/long | Solicitado 2026-08-18, **recibido 2026-09-10** en `data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx`. Procesado en el script 40 (hallazgo 1m). Usa espacios no-separables U+00A0 en encabezados y valores |
| **Superintendencia de Salud — Registro de Prestadores** | Inscripción individual QF + control | Recibido y procesado; **descartado como outcome causal** (validez de medición) |

## Descartados

| Fuente | Motivo |
|---|---|
| INE — Encuesta Nacional de Empleo (ENE) | Ocupación agregada a 1 dígito (CIUO-08); no aísla "farmacéutico" |
| mifuturo/SIES — buscador público de ingresos | Solo 2018-2025, sin pre-período (por eso la solicitud por Transparencia) |

## Candidatas verificadas, no descargadas (2026-09-30, `consultas_profe/24`)

| Fuente | Contenido | Para qué | Acceso |
|---|---|---|---|
| MINEDUC — Ranking NEM y percentiles, base pública con MRUN | Egresados de enseñanza media por año (unos 190.000 por año desde 2007) con MRUN, RBD, año de egreso y NEM | Reemplazada por "Notas y Egresados de Enseñanza Media", que ya trae la comuna | datosabiertos.mineduc.cl |

**Descargado 2026-09-30: MINEDUC — Notas y Egresados de Enseñanza Media** (datosabiertos.mineduc.cl,
`Egresados_EM_2005.rar` a `Egresados_EM_2018.rar`, unos 8,5 MB cada uno, versión del 27-03-2026) en
`data/raw/mineduc_egresados_em/`. Todos los estudiantes de enseñanza media de cada año, con MRUN, RBD, región,
provincia y comuna del colegio, y la marca de egreso; entre 226.000 y 250.000 egresados por año. Usa la
geografía actual (Ñuble como región 16). Contiene la máscara MRUN: los cruces a nivel de persona quedan en
`data/raw/mineduc_derivados/`. Usado en el script 81.
| DEMRE — Archivo B (inscritos) y base de matrícula | Inscritos con comuna de domicilio; matriculados por carrera. Se cruzan con el Archivo D por `ID_aux` (guía de datos abiertos del DEMRE, 2024) | Demanda y matrícula por comuna de origen | Portal del DEMRE, procesos 2008 en adelante, con reCAPTCHA: descarga manual (Proceso = "Proceso de Admisión AAAA", Tipo = "Inscripción"). **Descargado para 2008-2019 el 2026-10-05** (`data/raw/demre/AAAA/ArchivoB_AAAA.csv` y `Codigos_ArchivoB_AAAA.xlsx`; los `.rar` en `data/raw/demre/_rar/`). El portal no ofrece 2007. Trae ingreso bruto familiar (8 tramos en 2008-2010, 12 tramos nominales en 2011-2016, 10 deciles nacionales desde 2017), dependencia del colegio (desde 2019 con Servicio Local de Educación), sexo, comuna y `ID_aux`, que cruza con el Archivo D del mismo año en 100%. Usado en el script 100 (1bw). El Archivo C (puntajes de cada prueba) está en el mismo portal y no se ha descargado |
| CASEN 2009-2017 | Ocupación y rama a 4 dígitos, horas e ingresos | Descargada y descartada (hallazgo 1bf) | observatorio.ministeriodesarrollosocial.gob.cl |
| INE — Proyecciones de población por comuna | Población por edad | Denominador de la exposición | ine.gob.cl |
| INE — IPC, serie histórica empalmada (diciembre de 2009 a la fecha) | Índice mensual | Pesos constantes del ingreso al primer año (script 129, hallazgo 1cu) | ine.gob.cl, Precios > IPC > Cuadros estadísticos > Series empalmadas; CSV descargado el 2026-10-10 en `data/raw/ine_ipc/` |

## Detalle por fuente

- MINEDUC Titulados 2007-2024 (18 archivos CSV, `read.csv2`), versión 20250718. **Están en UTF-8** (verificado el 2026-10-05, script 95): leídos como Latin1, los valores con tilde no coinciden con los filtros; ver `docs/build.md`. MINEDUC republicó la serie completa el 2026-09-07 (versión 20260817), agregando 2025. De esa versión se bajaron solo 2024 y 2025. Cambios de esquema: sin `codigo_unico`; `nombre_titulo_obtenido` y `nombre_grado_obtenido` pasan a `nombre_titulo` y `nombre_grado`. La revisión de 2024 suma 1.997 filas (+0,66%), +428 en el pool de 18 (+0,75%) y +3 en QF (script 43).
- MINEDUC Matrícula 2007-2025 (19 archivos CSV, mismo formato)
- ENE INE 2010-2024: descartada como fuente de ingresos por ocupación — la
  variable pública `b1` (ocupación) solo llega a 1 dígito (10 categorías
  amplias) por secreto estadístico. No sirve para aislar "Farmacéutico" como
  ocupación específica. **Corrección (2026-09-30):** la frase decía "mismo problema en CASEN", y es falso
  desde 2009. Los libros de códigos de la CASEN 2009, 2011, 2013, 2015 y 2017 traen la ocupación CIUO-88 a 4
  dígitos (`oficio4_88` u `oficio4`; 2224 = Farmacéuticos, 3228 = Técnicos y asistentes farmacéuticos) y la
  rama CIIU rev. 3 a 4 dígitos (`rama4`; 5231 = venta al por menor de productos farmacéuticos). La CASEN 2006
  trae la ocupación a un dígito. Muestras chicas: 20 farmacéuticos en 2009, 19 en 2011, unos 43 en 2017; unos
  360 ocupados en farmacias en 2011. **Descargada el 2026-09-30** (`data/raw/casen/casen_AAAA.RData`, 2009 a
  2017, formato R del Observatorio Social) y **descartada para el primer eslabón**: 2009 no separa las
  farmacias del comercio (CIIU rev. 2) y la codificación de ocupaciones cambia entre rondas (hallazgo 1bf,
  script 82).
- `panel_h2_final.rds` y otros .rds del proyecto anterior (ingresos 2018-2025
  por carrera-institución, con z_selectividad) — reutilizados en
  data/raw/mineduc/. El *buscador público* de mifuturo/SIES no expone ediciones
  históricas descargables (Wayback Machine sin resultados). PERO la base linkeada
  MINEDUC×SII×Seguro de Cesantía que opera SIES internamente sí existe desde ~2009.
  ACCIÓN EN CURSO (2026-08-16): solicitud por Ley de Transparencia a la Subsecretaría
  de Educación Superior pidiendo la base agregada de empleabilidad e ingresos por
  carrera 2009-2025 (plazo legal ~20 días hábiles). Si llega con pre-período, habilita
  el outcome de mecanismo (empleabilidad/ingresos QF vs. controles) del framing de
  triangulación. Ver PRÓXIMO PASO arriba.
  [VERIFICADO 2026-08-20 — la Transparencia es NECESARIA, no solo cómoda] Búsqueda intensiva en
  abierto (ver archivo/docs/busqueda_datos_empleabilidad_publicos.md): NO existe público un panel
  carrera×año-calendario de empleabilidad/ingresos que llegue a 2009-2013. El buscador SIES/mifuturo
  parte en 2017 (post); las bases descargables de mifuturo son solo matrícula/titulación/personal/
  oferta; el registro por-carrera más antiguo es base 2015-2016 (informes SIES 2016 "Empleabilidad e
  ingresos en carreras de [área]", biblioteca digital MINEDUC — Salud = Reporte N°5). Panorama 2014
  no desglosa por carrera. Vía OCR extraje la línea base ~2015 del Reporte N°5: QF 2ª-3ª en ingresos
  y top en empleabilidad entre carreras de salud (corroboración descriptiva del piso, NO el
  pre-período). Tubería OCR (tesseract en lib aparte, no en renv) documentada en ese doc.
- Registro Nacional de Prestadores Individuales de Salud (Superintendencia de
  Salud), recibido vía Ley de Transparencia: `data/raw/superintendencia_salud/base.xlsx`
  (solo QF) y `data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx`
  (las 4 profesiones: QF + control). ~17.000 registros de "Farmacéuticos y
  Químico Farmacéuticos" con fecha de inscripción individual (2009-2026).
  Contiene datos personales (RUT, nombres) — YA PROCESADO a conteo agregado
  anónimo (excluye 2009: pico artefacto de creación del registro).
  El grupo control (Odontólogos, Enfermeras, Médicos Cirujanos) SÍ llegó y se
  procesó. Se corrió el event-study completo (scripts 05-07).
  DECISIÓN (sesión 2026-08-14): este registro se DESCARTÓ como outcome causal
  por un problema de validez de medición insalvable — ver sección "Registro de
  Superintendencia: descartado como outcome causal" más abajo. Los scripts y
  .rds se conservan, pero NO entran al diseño causal del paper.
- Historia de la Ley 20.724: `data/raw/bcn_historia_ley/historia_ley_20724.pdf`
  (1093 páginas). Cadena de redacción del tratamiento RESUELTA: el criterio pasó
  de "500 atenciones" a "todo el horario" en el Primer Informe de la Comisión de
  Salud del Senado (no en Cámara ni Comisión Mixta), a propuesta del Senador
  Arancibia y redactado por el Ejecutivo/MINSAL. Lineage 123→129 A, citas
  verbatim y lectura Stigler vs. interés público en
  `docs/historia_ley_citas_clave.md`. Ver también sección "Historia de la Ley".
- Literatura internacional y dictámenes DT ya descargados en sus carpetas.
- Informe gremial externo: "Empleabilidad-de-los-QQFF-julio-2025.pdf" (QF
  Antonio Morris Peralta, Academia de Ciencias Farmacéuticas) — usado para
  validación cruzada de los paneles de Diego (ver hallazgo del bug U. Chile
  abajo). Confirma independientemente el patrón de "dos olas" de apertura de
  programas.


### mifuturo — Estadísticas por Carrera (compilación reconstruida, 2026-09-12)

NO es una entrega oficial. Diego le pidió a un modelo externo (GPT) que reconstruyera una serie de
empleabilidad e ingresos; el resultado llegó como zip en
`data/raw/Empleabilidad e ingresos rescatado/`. Diego declaró la fuente como no fiable y pidió una
segunda vuelta con reglas más estrictas (archivos originales, SHA-256, sin imputar). NO USAR los CSV
procesados del paquete hasta entonces.

Lo que sí quedó verificado en esta sesión:

- Los 7 xlsx de `originales/` son la base "Estadísticas por Carrera" de mifuturo, DISTINTA del
  "Buscador de Empleabilidad e Ingresos" que usa el script 45 (esta agrega por carrera genérica, sin
  separar por institución). Sus huellas no coinciden con ninguno de los 9 archivos de `data/raw/mifuturo/`.
- `estadisticas_2023.xlsx` está CORRUPTO: cabecera de xlsx y el resto ceros, 37 KB contra ~170 KB de
  los demás, y su SHA-256 no coincide con el que declara el propio `fuentes.csv` del paquete. Hay que
  volver a bajarlo.
- Los valores de QF de los CSV procesados coinciden con los xlsx en las celdas que se revisaron.
- La edición 2019-2020 trae la trayectoria de ingresos de la cohorte 2008 del 1er al 10° año, en
  pesos de septiembre de 2019. Si el "1er año" es 2009, esa serie cruza 2014 y sería el ÚNICO dato
  de ingresos por carrera con período previo hallado hasta ahora. Falta confirmarlo en la metodología
  de esa edición, que el paquete no incluye.
- Las ediciones 2020-2021 en adelante traen ingreso al 4° año POR COHORTE con un solo deflactor por
  edición. Para QF ese ingreso REAL está plano entre 2015 y 2024 (por ejemplo, 1,64 a 1,61 millones
  en la edición 2020-2021). No contradice el hallazgo 1o, que es relativo al pool, pero obliga a
  verificar el pool antes de decir que el ingreso de QF "subió".
- La empleabilidad al 1er año por cohorte existe desde la cohorte 2014 y está en el techo (97% a
  99%): sin período previo y sin variación útil.
- El paquete incluye `solicitud_SIES.txt`, un borrador de solicitud por Transparencia que NO se envió
  y que NO debe enviarse: ya hay una solicitud en curso desde el 2026-08-16.

### SIES — entrega del 2026-11-04 (folio AJ025T0003577, amparo C13336-26)

`data/raw/AJ025T0003577.zip` (2,4 MB; SHA-256 `11087048df8886bd75e8dbef1a47904586b0e8d2c54630ee061ba4d8a09e4aa9`), con
el folio de la solicitud original y sin carta adentro. Responde a lo que pedía el amparo (las bases de mifuturo anteriores
a 2017-2018, por edición), salvo la edición 2012 de Futuro Laboral, que no vino. Quién lo mandó y con qué carta está en el
correo de Diego. Diez planillas, un par por edición (el prefijo del nombre es el año de publicación). Descomprimidas el
2026-11-04 en `data/raw/mifuturo_estadisticas_2013_2017/`, con sus huellas en `sha256.txt`; la de 2016-2017, con la tilde
mal codificada en el zip, quedó como `2017_Estadisticas por carrera_2017.xlsx`. Las usa el script 143 (1dh).

| Edición | Estadísticas por Carrera | Buscador de Empleabilidad e Ingresos | Ingreso al 1er año |
|---|---|---|---|
| 2012-2013 | `2013_buscador_estadisticas_por_carrera_2013_mifuturo.cl.xls` (206 filas) | `2013_buscador_empleabilidad_e_ingresos.xls` | 2009-2011, según la hoja de definiciones del archivo (titulados 2008, 2009 y 2010); pesos de octubre de 2012 |
| 2013-2014 | `2014_buscador_estadisticas_por_carrera_2014.xls` (222) | `2014_buscador_empleabilidad_e_ingresos_2014.xls` | 2010-2012, por corrimiento |
| 2014-2015 | `2015_Buscador_estadisticas por carrera 2015_mifuturo.cl.xlsx` (229) | `2015_Buscador_empleabilidad_e_ingresos_2015_mifuturo.cl.xlsx` | 2011-2013, por corrimiento |
| 2015-2016 | `2016_Buscador_estadisticas_por_carrera_2016_mifuturo.cl.xlsx` (255) | `2016_Buscador de empleabilidad e ingresos_2016_mifuturo.cl.xlsx` | 2012-2014, según la nota metodológica de esa edición; pesos de octubre de 2015 |
| 2016-2017 | `2017_Estadísticas por carrera_2017.xlsx` (252; la tilde viene mal codificada en el zip) | `2017_Buscador de empleabilidad e ingresos_2017.xlsx` | 2013-2015, por corrimiento; pesos de septiembre de 2016 |

"Por corrimiento": esas tres ediciones no traen definiciones ni metodología, y el año de los titulados y de la matrícula de
sus encabezados avanza uno por edición (titulados 2011 a 2015, matrícula 2012 a 2016).

**Estadísticas por Carrera.** Una fila por carrera genérica y tipo de institución (CFT, IP, universidad), 54 columnas:
ingreso promedio al 1er, 2°, 3er, 4° y 5° año de titulación; tramos (10% y 25% inferior, promedio, 25% y 10% superior)
al 1er y 5° año; empleabilidad al 1er y 2° año; evolución del ingreso del 1er al 10° año de las cohortes 2000 y 2001;
titulados, duración formal y real, matrícula de primer año y total, retención al 1er y 2° año, rangos de arancel y
colegio de origen. Es la misma base que hoy se reconstruye para 2015-2016 y 2016-2017 con las fichas del Internet Archive
y los informes SIES N°5 y N°7. En la 2016-2017 el tramo central se rotula "Percentil 50" y Derecho viene como "Derecho (*)", con
la nota "(*) Revisar metodología".

**Cobertura, contada sobre los nombres sin abrir los valores (2026-11-04).** Todas las filas de universidades traen el
ingreso al 1er año. Las 18 del pool (QF y las 17 de control) están en las cinco ediciones, Derecho incluida. Del universo
de 50, por coincidencia exacta del nombre: 47, 49, 48, 50 y 49 por edición; 45 están en las tres ediciones previas a la
ley y las 50 en al menos una. Faltan Biología, Ingeniería Civil Ambiental e Ingeniería en Control de Gestión en la
2012-2013; Control de Gestión en la 2013-2014; Ingeniería Civil Mecánica e Ingeniería en Matemática y Estadística en la
2014-2015; Biología en la 2016-2017.

**Buscador de Empleabilidad e Ingresos.** Mismo contenido que las copias de Paola en `data/raw/mifuturo_buscador_2013_2017/`
(1cr): en las columnas comunes, las filas coinciden como conjunto en las cinco ediciones; cambian el orden y la huella. Las
copias del SIES suman columnas: en la 2013-2014, "sd", "Tipo Inst", "Tipo Carrera" y "Retención de 1er año"; en la
2014-2015, "Nivel Carrera" y "Retención de 1er año", y entre las hojas auxiliares de una columna hay una más y otra
más corta. Las dos filas de más de la copia de Paola de 2013-2014
son las notas al pie.

### Futuro Laboral rescatado de la Wayback Machine (2026-09-12)

El portal antecesor de mifuturo publicaba una ficha por carrera en `php_sies/graficoN.php?carrID=`,
que dibujaba los ingresos con la API de gráficos de Google. Los valores viajan dentro de la URL de la
imagen (`chd=t:`), de modo que se recuperan como números exactos. Se guardaron las 181 fichas
archivadas (`fichas/`), el listado CDX del que salieron (`cdx_grafico1.txt`), la nota metodológica de
la edición 2015-2016 del buscador de mifuturo y el único snapshot del buscador viejo que contiene
programas de Química y Farmacia.

Límites: es una foto de 2009 con cohortes 2000-2006, agrupa Kinesiología con Terapia Ocupacional, y
separa Contador Auditor en universitario e IP.

**Corrección (2026-09-17, octavo barrido):** esas 181 fichas son las capturas de 2010. Las mismas URL
se recapturaron entre mayo y octubre de 2011 con OTRO contenido: la actualización de Futuro Laboral
de diciembre de 2010 (pesos de octubre de 2010), con ingreso al 1er, 2°, 3er y 4° año de titulación,
los IDs renumerados por orden alfabético. El 1er año es la cohorte titulada en 2008 y el 4° año la
cohorte 2005, es decir ingresos de 2009. Cubre las 17 carreras del pool más Derecho, con Kinesiología y
Terapia Ocupacional separadas. Guardado en `edicion_dic2010/` (fichas, sección "44 carreras" por
institución, índices CDX, tabla `ingresos_pool_edicion_dic2010.csv`). El hueco entre la foto de 2006-2007
y la edición 2015-2016 ya no es de ocho años: hay un punto en 2009.

### Por qué no existen ediciones descargables anteriores a 2017

Verificado en el archivo del sitio: la sección "bases de datos" del mifuturo antiguo publicaba solo
matrícula, titulados, oferta académica y personal académico. Empleabilidad e ingresos vivían dentro
del buscador web, cuya base de datos no se publicó nunca. De los 288 snapshots del buscador
anteriores a 2018, 61 conservan filas de resultados y solo uno contiene Química y Farmacia. La vía
para el pre-período es la solicitud al SIES, no la web.

### Calendario de publicación de mifuturo (verificado 2026-09-16)

Para saber qué información de ingresos podía ver cada cohorte de postulantes. Una edición publicada a
fines del año t-1 es la que está en línea durante la postulación de la admisión t (resultados PSU a
fines de diciembre, postulación a comienzos de enero). Fechas de los comunicados oficiales del
Mineduc (metadato `article:published_time` de cada página):

| Admisión | Edición vigente | Publicada | Ingresos al 1er año que muestra | Fuente de la fecha |
|---|---|---|---|---|
| 2014 | 2013-2014 | fines de 2013 (sin comunicado hallado) | anteriores a 2013 | — |
| 2015 | 2014-2015 | fines de 2014 (sin comunicado hallado) | 2011-2013 | — |
| 2016 | 2015-2016 | 17-11-2015 | 2012-2014 | mineduc.cl, "Portal MiFuturo.cl actualiza su información con miras al proceso de admisión 2016" |
| 2017 | 2016-2017 | 06-12-2016 | 2013-2015 | mineduc.cl, "Mifuturo.cl actualiza sus buscadores de cara al proceso de admisión 2017" |
| 2018 | 2017-2018 | 22-11-2017 | 2014-2016 | mineduc.cl, "Nuevos datos: Ingreso y Empleabilidad de las carreras" |
| 2019 | 2018-2019 | noviembre de 2018 | 2015-2017 | carpeta de subida de su metodología (`wp-content/uploads/2018/11/`); sin comunicado hallado |
| 2020 | 2019-2020 | 12-12-2019 | 2016-2018 | educacionsuperior.mineduc.cl, "Portal mifuturo.cl actualiza datos de ingreso y empleabilidad de las carreras" |
| 2021 | 2020-2021 | 26-11-2020 | 2017-2019 | educacionsuperior.mineduc.cl, "Nuevos datos: el panorama de la proyección laboral de las carreras en Chile" |

Consecuencia (hallazgo 1t, 12 carreras comunes): la razón de QF que vio la admisión 2016 era 1,22; la
2017, 1,22; la 2018, 1,35. **La primera publicación que muestra la mejora de QF es la del 22-11-2017,
para la admisión 2018.** El Decreto N°17 de 2017 se publicó el 29-12-2017, dentro de la misma ventana
de postulación (consulta 07). La prensa replica cada año estas publicaciones (observación de Diego):
conviene documentar qué indicador destacaba, porque los rankings de prensa suelen usar el ingreso al
4° año del buscador por institución o la empleabilidad, no el ingreso al 1er año.

**DEMRE, procesos 2020 en adelante (pendiente de descarga manual, 2026-09-20).** El portal
`portal-transparencia.demre.cl/portal-base-datos` pasó a exigir reCAPTCHA para listar y descargar, de modo que
la bajada no se automatiza: hay que hacerla a mano (filtro Proceso = "Proceso de Admisión AAAA", Tipo =
"Postulación", archivo "Archivo D") y dejar el CSV en `data/raw/demre/AAAA/ArchivoD_AAAA.csv`. Se necesitan los
procesos 2020 a 2024 para el script 71. Como los de 2007-2019, contienen datos personales: `data/raw` está en
el `.gitignore` y solo se versionan conteos.

**Crosswalk código DEMRE -> carrera genérica (verificado 2026-09-20).** El registro de matrícula de MINEDUC
trae `codigo_demre` y `area_carrera_generica`, así que el crosswalk se construye del propio año y no hay que
mantener equivalencias a mano. Cobertura de las primeras preferencias: 95,6% en 2019 y 94,5% en 2018.

**Actualización 2026-09-20:** los Archivos D de los procesos 2020 a 2025 ya están en `data/raw/demre/AAAA/`
(descarga manual de Diego, descomprimida con 7-Zip). Esquema: ancho hasta 2023, largo desde 2024.
