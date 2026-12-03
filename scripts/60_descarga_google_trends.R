# ==============================================================================
# 60_descarga_google_trends.R
# Descarga de Google Trends para el script 61. Solo baja y guarda: no calcula nada y no
# imprime valores, para que el criterio del script 61 se fije sin haber visto los datos.
#
# QUÉ BAJA: interés de búsqueda mensual en Chile (geo = CL, búsqueda web, todas las
# categorías), enero de 2009 a diciembre de 2019. Cada término se pide SOLO, en su propia
# consulta, de modo que Google lo normaliza contra su propio máximo (= 100). Así el
# redondeo a enteros pesa poco y los cambios en logaritmo dentro de un término no dependen
# de con qué otro término se compare.
#
# LOS TÉRMINOS (fijados antes de descargar, 2026-09-18). La variante sin tildes se suma con
# el operador "+" de Google Trends, que junta ambas escrituras.
#   carrera_principal: Química y Farmacia y las carreras del pool cuyo nombre, como búsqueda,
#     es sobre todo el nombre de una carrera (no un servicio ni una palabra común).
#   carrera_ambigua: el resto del pool, cuyo nombre también es un servicio de salud, una
#     disciplina o una palabra común (Medicina, Derecho, Kinesiología...). Solo para el
#     chequeo con el pool completo.
#   profesion: el nombre de la profesión (químico farmacéutico, tecnólogo médico...), para
#     el chequeo de visibilidad de la profesión.
#   sueldo: "sueldo químico farmacéutico", descriptivo.
#   muestreo: Química y Farmacia pedida JUNTO con Contador Auditor, para medir cuánto cambia
#     la muestra de Google entre dos consultas.
#
# DÓNDE QUEDA: data/raw/google_trends/ (ignorado por git): un .json por término con la
# respuesta de la serie tal como llega, y manifiesto.csv con término, fecha y hora de
# descarga y estado. Google Trends trabaja sobre una muestra de búsquedas: una descarga en
# otra fecha puede dar valores algo distintos. Por eso el análisis lee estos archivos y no
# vuelve a descargar.
#
# MODOS: --prueba baja un término neutro ("futbol", 2021-2022) a una carpeta temporal para
# verificar la tubería sin tocar los términos del estudio.
# ==============================================================================

suppressMessages({library(curl); library(jsonlite)})

args <- commandArgs(trailingOnly = TRUE)
PRUEBA <- "--prueba" %in% args
DIR <- if (PRUEBA) file.path(tempdir(), "gt_prueba") else "data/raw/google_trends"
VENTANA <- if (PRUEBA) "2021-01-01 2022-12-31" else "2009-01-01 2019-12-31"
dir.create(DIR, recursive = TRUE, showWarnings = FALSE)

QF_T <- "química y farmacia + quimica y farmacia"
TERMINOS <- if (PRUEBA) {
  data.frame(id = c("prueba_futbol", "prueba_par"), grupo = "prueba",
             termino = c("futbol + fútbol", "futbol + fútbol|tenis"))
} else {
  rbind(
    data.frame(grupo = "carrera_principal", id = c(
      "qf", "ing_comercial", "ing_civil_industrial", "ing_construccion", "contador_auditor",
      "tecnologia_medica", "nutricion", "obstetricia", "medicina_veterinaria"), termino = c(
      QF_T,
      "ingeniería comercial + ingenieria comercial",
      "ingeniería civil industrial + ingenieria civil industrial",
      "ingeniería en construcción + ingenieria en construccion",
      "contador auditor",
      "tecnología médica + tecnologia medica",
      "nutrición y dietética + nutricion y dietetica",
      "obstetricia y puericultura",
      "medicina veterinaria")),
    data.frame(grupo = "carrera_ambigua", id = c(
      "medicina", "odontologia", "derecho", "enfermeria", "kinesiologia", "fonoaudiologia",
      "terapia_ocupacional", "arquitectura", "psicologia"), termino = c(
      "medicina",
      "odontología + odontologia",
      "derecho",
      "enfermería + enfermeria",
      "kinesiología + kinesiologia",
      "fonoaudiología + fonoaudiologia",
      "terapia ocupacional",
      "arquitectura",
      "psicología + psicologia")),
    data.frame(grupo = "profesion", id = c(
      "p_quimico_farmaceutico", "p_ingeniero_comercial", "p_ingeniero_civil_industrial",
      "p_ingeniero_constructor", "p_tecnologo_medico", "p_nutricionista", "p_matrona",
      "p_medico_veterinario", "p_kinesiologo", "p_fonoaudiologo", "p_terapeuta_ocupacional"),
      termino = c(
      "químico farmacéutico + quimico farmaceutico",
      "ingeniero comercial",
      "ingeniero civil industrial",
      "ingeniero constructor",
      "tecnólogo médico + tecnologo medico",
      "nutricionista",
      "matrona",
      "médico veterinario + medico veterinario",
      "kinesiólogo + kinesiologo",
      "fonoaudiólogo + fonoaudiologo",
      "terapeuta ocupacional")),
    data.frame(grupo = "sueldo", id = "sueldo_qf",
               termino = "sueldo químico farmacéutico + sueldo quimico farmaceutico"),
    data.frame(grupo = "muestreo", id = "muestreo_qf_contador",
               termino = paste0(QF_T, "|contador auditor"))
  )
}
stopifnot(!anyDuplicated(TERMINOS$id))

# ---- HTTP -----------------------------------------------------------------------
h <- new_handle()
handle_setheaders(h, "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)",
                  "Accept-Language" = "es-CL,es;q=0.9")
invisible(curl_fetch_memory("https://trends.google.com/trends/?geo=CL", handle = h))

pedir <- function(url) {
  for (intento in 1:4) {
    r <- curl_fetch_memory(url, handle = h)
    if (r$status_code == 200) return(rawToChar(r$content))
    cat(sprintf("    estado %d, espera %d s\n", r$status_code, 60 * intento))
    Sys.sleep(60 * intento)
  }
  stop("Google Trends no respondió después de cuatro intentos")
}
sin_prefijo <- function(txt) substring(txt, regexpr("\\{", txt))

bajar <- function(id, termino) {
  palabras <- strsplit(termino, "|", fixed = TRUE)[[1]]
  req <- list(comparisonItem = lapply(palabras, function(k) list(keyword = k, geo = "CL", time = VENTANA)),
              category = 0, property = "")
  u1 <- paste0("https://trends.google.com/trends/api/explore?hl=es&tz=180&req=",
               curl_escape(toJSON(req, auto_unbox = TRUE)))
  ex <- fromJSON(sin_prefijo(pedir(u1)), simplifyVector = FALSE)
  w <- Filter(function(x) identical(x$id, "TIMESERIES"), ex$widgets)[[1]]
  Sys.sleep(runif(1, 3, 6))
  u2 <- paste0("https://trends.google.com/trends/api/widgetdata/multiline?hl=es&tz=180&req=",
               curl_escape(toJSON(w$request, auto_unbox = TRUE, null = "null")),
               "&token=", w$token)
  txt <- sin_prefijo(pedir(u2))
  n <- length(fromJSON(txt, simplifyVector = FALSE)$default$timelineData)
  writeLines(txt, file.path(DIR, paste0(id, ".json")), useBytes = TRUE)
  # las palabras tal como Google las interpretó (para verificar tildes y el operador "+")
  recibidas <- vapply(w$request$comparisonItem, function(ci)
    paste(vapply(ci$complexKeywordsRestriction$keyword, function(k) k$value, ""), collapse = " OR "), "")
  data.frame(id = id, termino = termino, recibido = paste(recibidas, collapse = " | "),
             ventana = VENTANA, resolucion = w$request$resolution,
             puntos = n, descargado = format(Sys.time(), "%Y-%m-%d %H:%M:%S %z"))
}

man <- list()
for (i in seq_len(nrow(TERMINOS))) {
  man[[i]] <- bajar(TERMINOS$id[i], TERMINOS$termino[i])
  cat(sprintf("  %-30s %s, %d puntos\n", TERMINOS$id[i], man[[i]]$resolucion, man[[i]]$puntos))
  Sys.sleep(runif(1, 6, 12))
}
man <- merge(TERMINOS, do.call(rbind, man), by = c("id", "termino"))
write.csv(man, file.path(DIR, "manifiesto.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat(sprintf("\n[guardado] %d series en %s\n", nrow(man), DIR))
print(man[, c("id", "recibido", "resolucion", "puntos")])
