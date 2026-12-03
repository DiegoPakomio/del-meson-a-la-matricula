# ==============================================================================
# 72_trends_semanal_publicaciones.R
# ¿Salta el interés de búsqueda por una carrera cuando se publican sus estadísticas?
#
# POR QUÉ: los scripts 70 y 71 no encuentran respuesta anual de la matrícula ni de las
# postulaciones al ingreso publicado. Queda la pregunta de si la publicación siquiera se
# nota, que es lo más cerca que estos datos llegan a "la gente vio la señal". El molde es
# Hurwitz y Smith (2018), que usan la fecha exacta de publicación del College Scorecard y
# una conducta medida a alta frecuencia. Acá la conducta es el interés de búsqueda semanal.
#
# EVENTOS, con fecha exacta y ya citados en el manuscrito:
#   2016-12-06: el portal actualiza sus buscadores para la admisión 2017 (empleabilidad).
#   2017-11-22: publica ingreso y empleabilidad nuevos, la edición donde sube el ingreso de
#               Química y Farmacia.
#
# DATOS: Google Trends, Chile, búsqueda web, ventana 2016-01-01 a 2018-12-31, que Google
# entrega en resolución SEMANAL. Los términos son los nueve del grupo "carrera_principal"
# del script 60, es decir los nombres de carrera que como búsqueda designan sobre todo a la
# carrera. Cada término se pide solo, con el operador "+" para las variantes con y sin
# tilde, igual que en el script 60.
#
# ESTADÍSTICO. Para cada término y evento: el cambio en logaritmo entre el promedio de las
# cuatro semanas posteriores a la semana de la publicación y el de las cuatro anteriores.
# Como la publicación es nacional y cae en plena temporada de postulación, todas las
# carreras suben: lo que importa es la posición relativa, así que se reporta el rango de
# Química y Farmacia entre las nueve en cada evento.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE BAJAR LOS DATOS (2026-09-20):
#   - HAY SALTO si QF queda en el primer o segundo lugar de las nueve en los dos eventos.
#   - NO HAY SALTO si queda quinta o más abajo en los dos.
#   - MIXTO en cualquier otro caso, y entonces no se usa como evidencia.
# SE REPORTA ADEMÁS, sin que cambie el veredicto: la relación entre el salto de cada carrera
# y el cambio de su ingreso publicado en esa edición (nueve puntos, descriptivo), y el mismo
# cálculo con ventanas de dos y seis semanas.
#
# LÍMITES QUE SE DECLARAN: nueve series y dos eventos son poca potencia; el término de QF
# tiene volumen bajo, de modo que la serie semanal es ruidosa; y la publicación coincide con
# el período de postulación, cuando el interés sube por razones ajenas a ella.
#
# MODOS: --sin-descarga usa los JSON ya bajados en data/raw/google_trends_semanal/.
# ==============================================================================

suppressMessages({library(curl); library(jsonlite); library(dplyr)})

args <- commandArgs(trailingOnly = TRUE)
SIN_DESCARGA <- "--sin-descarga" %in% args
DIR <- "data/raw/google_trends_semanal"
VENTANA <- "2016-01-01 2018-12-31"
EVENTOS <- as.Date(c("2016-12-06", "2017-11-22"))
QF <- "qf"
dir.create(DIR, recursive = TRUE, showWarnings = FALSE)

TERMINOS <- data.frame(
  id = c("qf", "ing_comercial", "ing_civil_industrial", "ing_construccion", "contador_auditor",
         "tecnologia_medica", "nutricion", "obstetricia", "medicina_veterinaria"),
  termino = c("química y farmacia + quimica y farmacia",
              "ingeniería comercial + ingenieria comercial",
              "ingeniería civil industrial + ingenieria civil industrial",
              "ingeniería en construcción + ingenieria en construccion",
              "contador auditor",
              "tecnología médica + tecnologia medica",
              "nutrición y dietética + nutricion y dietetica",
              "obstetricia y puericultura",
              "medicina veterinaria"), stringsAsFactors = FALSE)

# ---- Descarga (misma tubería del script 60) -------------------------------------
if (!SIN_DESCARGA) {
  h <- new_handle()
  handle_setheaders(h,
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36",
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
    ex <- fromJSON(sin_prefijo(pedir(paste0(
      "https://trends.google.com/trends/api/explore?hl=es&tz=180&req=",
      curl_escape(toJSON(req, auto_unbox = TRUE))))), simplifyVector = FALSE)
    w <- Filter(function(x) identical(x$id, "TIMESERIES"), ex$widgets)[[1]]
    Sys.sleep(runif(1, 3, 6))
    txt <- sin_prefijo(pedir(paste0(
      "https://trends.google.com/trends/api/widgetdata/multiline?hl=es&tz=180&req=",
      curl_escape(toJSON(w$request, auto_unbox = TRUE, null = "null")), "&token=", w$token)))
    writeLines(txt, file.path(DIR, paste0(id, ".json")), useBytes = TRUE)
    w$request$resolution
  }
  for (i in seq_len(nrow(TERMINOS))) {
    res <- bajar(TERMINOS$id[i], TERMINOS$termino[i])
    cat(sprintf("  %-24s resolución %s\n", TERMINOS$id[i], res))
    Sys.sleep(runif(1, 6, 12))
  }
}

# ---- Lectura ---------------------------------------------------------------------
leer <- function(id) {
  j <- fromJSON(file.path(DIR, paste0(id, ".json")), simplifyVector = FALSE)$default$timelineData
  data.frame(id = id,
             fecha = as.Date(as.POSIXct(as.numeric(vapply(j, function(p) p$time, "")), origin = "1970-01-01", tz = "UTC")),
             valor = vapply(j, function(p) as.numeric(p$value[[1]]), 0))
}
serie <- do.call(rbind, lapply(TERMINOS$id, leer))
cat(sprintf("\nSeries: %d términos | %d puntos cada una | de %s a %s\n",
            n_distinct(serie$id), nrow(serie) / n_distinct(serie$id),
            min(serie$fecha), max(serie$fecha)))
espaciado <- as.numeric(diff(sort(unique(serie$fecha))))
cat("Resolución observada (días entre puntos, mediana):", median(espaciado), "\n")

# ---- Salto alrededor de cada publicación ------------------------------------------
salto <- function(k = 4) {
  do.call(rbind, lapply(seq_along(EVENTOS), function(e) {
    ev <- EVENTOS[e]
    do.call(rbind, lapply(TERMINOS$id, function(t) {
      s <- serie[serie$id == t, ]
      antes <- s$valor[s$fecha < ev & s$fecha >= ev - 7 * k]
      despues <- s$valor[s$fecha >= ev & s$fecha < ev + 7 * k]
      data.frame(evento = format(ev), id = t, k = k,
                 antes = mean(antes), despues = mean(despues),
                 cambio = log(mean(despues) + 1) - log(mean(antes) + 1))
    }))
  }))
}

for (k in c(4, 2, 6)) {
  r <- salto(k) %>% group_by(evento) %>% mutate(rango = rank(-cambio, ties.method = "min")) %>% ungroup()
  cat(sprintf("\n=== Ventana de %d semanas ===\n", k))
  print(as.data.frame(r %>% transmute(evento, id, antes = round(antes, 1), despues = round(despues, 1),
                                      cambio = round(cambio, 3), rango) %>%
                        arrange(evento, rango)), row.names = FALSE)
  if (k == 4) principal <- r
}

# ---- Placebo in-time: ¿queda QF arriba en cualquier semana? ------------------------
# El interés por QF viene subiendo en el período, así que el rango alto podría no tener
# nada que ver con la publicación. Se repite el mismo cálculo centrado en CADA semana de la
# ventana y se mira dónde caen las dos fechas de publicación en esa distribución.
semanas <- sort(unique(serie$fecha))
k <- 4
candidatas <- semanas[semanas >= min(semanas) + 7 * k & semanas <= max(semanas) - 7 * k]
rango_semana <- vapply(candidatas, function(ev) {
  cam <- vapply(TERMINOS$id, function(t) {
    s <- serie[serie$id == t, ]
    a <- mean(s$valor[s$fecha < ev & s$fecha >= ev - 7 * k])
    d <- mean(s$valor[s$fecha >= ev & s$fecha < ev + 7 * k])
    log(d + 1) - log(a + 1)
  }, 0)
  rank(-cam, ties.method = "min")[QF]
}, 0)
pl <- data.frame(fecha = candidatas, rango = rango_semana)
cat(sprintf("\n=== Placebo in-time: rango de QF en las %d semanas de la ventana ===\n", nrow(pl)))
print(table(rango = pl$rango))
cat(sprintf("QF queda 1a o 2a en %.0f%% de las semanas.\n", 100 * mean(pl$rango <= 2)))
for (ev in EVENTOS) {
  cerca <- pl$fecha[which.min(abs(as.numeric(pl$fecha - as.Date(ev, origin = "1970-01-01"))))]
  cat(sprintf("  semana más cercana a %s: %s, rango %d\n", format(as.Date(ev, origin = "1970-01-01")),
              format(cerca), pl$rango[pl$fecha == cerca]))
}

rq <- principal %>% filter(id == QF) %>% arrange(evento)
n <- nrow(TERMINOS)
veredicto <- if (all(rq$rango <= 2)) "HAY SALTO" else if (all(rq$rango >= 5)) "NO HAY SALTO" else "MIXTO"
cat(sprintf("\nQF: rango %s de %d en los eventos %s\n",
            paste(rq$rango, collapse = " y "), n, paste(rq$evento, collapse = " y ")))
cat("VEREDICTO (criterio fijado antes de bajar los datos):", veredicto, "\n")

saveRDS(list(serie = serie, principal = principal, veredicto = veredicto, eventos = EVENTOS),
        "data/processed/trends_semanal_publicaciones.rds")
cat("\nGuardado data/processed/trends_semanal_publicaciones.rds\n")
