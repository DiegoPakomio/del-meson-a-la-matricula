# ==============================================================================
# 62_prensa_ley_farmacos.R
# Ruta B: prensa sobre la Ley de Fármacos y el químico farmacéutico, 2013 a enero de 2016.
# Protocolo fijado antes de buscar en docs/busqueda_prensa_ley_farmacos.md (commit fe7cf0e).
#
# QUÉ HACE: no estima nada. Toma las URL que devolvió el barrido de índices del Internet
# Archive (data/raw/prensa_ley_farmacos/cdx_hits_w*.tsv: dirección con "farmac" o "quimic",
# 19 prefijos de 14 medios, 2013 a enero de 2016; las corridas w0-w5 fueron parciales, mes a
# mes, y la w6 pide un año por consulta y cubre todo), se queda con las que pueden
# tratar de la ley, de las farmacias o de la profesión, baja la copia archivada más antigua
# de cada una y extrae del texto las frases que nombran al químico farmacéutico o la
# exigencia. La clasificación A-E del protocolo se hace leyendo esas frases y se registra en
# el documento del protocolo.
#
# UNIVERSO (reglas sobre la dirección, fijadas al ver solo los títulos de la primera parte
# del barrido y antes de leer ningún texto):
#   - entra si la dirección contiene "farmac" (farmacia, farmacias, fármacos, farmacéutico)
#     o "quimico-farmaceutico" / "quimicos-farmaceuticos";
#   - sale si además trata de delitos, accidentes o emergencias químicas, drogas o
#     incautaciones, el juicio penal por la colusión de 2008 ("caso farmacias", "colusión")
#     o armas químicas. La lista exacta de palabras está en EXCLUIR.
#   Las notas de la ley que no hablen del químico farmacéutico quedan dentro, como "ley sin
#   QF": sirven de denominador.
#
# SALIDA: data/raw/prensa_ley_farmacos/html/ (copias archivadas) y
# data/raw/prensa_ley_farmacos/frases_qf.tsv (una fila por nota: medio, fecha, dirección,
# título, si nombra al QF, si nombra la exigencia y las frases).
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(curl)})

DIR <- "data/raw/prensa_ley_farmacos"
SIN_DESCARGA <- "--sin-descarga" %in% commandArgs(trailingOnly = TRUE)   # usa solo las copias ya bajadas
dir.create(file.path(DIR, "html"), showWarnings = FALSE)

EXCLUIR <- paste0("robo|roba|asalt|delincuen|detien|detenid|incaut|droga|marihuana|emergencia|",
                  "intoxic|derrame|armas|suicid|camion|vuelc|bombero|colusion|caso-farmacias|",
                  "juicio|formaliz|soquimich|hongos|adelgaz|disfraz|herid|balead|muert|homicid|",
                  "accidente|quimica-|quimicos-en|escape|estanque|cisterna|explosi")

hits <- do.call(rbind, lapply(list.files(DIR, "^cdx_hits_w[0-9]+[.]tsv$", full.names = TRUE), function(f) read.delim(f, header = FALSE, col.names = c("consulta", "ts", "url"),
                   colClasses = "character")))
notas <- hits |>
  mutate(url_n = str_remove(str_replace(url, "^https?://", ""), ":80(?=/)"),
         url_n = str_remove(url_n, "[?#].*$"), url_n = str_remove(url_n, "/$"),
         slug = tolower(url_n)) |>
  filter(str_detect(slug, "farmac|quimicos?-farmaceuticos?"), !str_detect(slug, EXCLUIR),
         str_detect(slug, "[a-z]+-[a-z]+-[a-z]+")) |>          # descarta portadas y etiquetas
  group_by(url_n) |> summarise(ts = min(ts), url = url[which.min(ts)], .groups = "drop") |>
  mutate(medio = str_match(url_n, "^(?:www\\.)?([^./]+)")[, 2],
         fecha = coalesce(str_match(url_n, "/(20[0-9]{2})/([01][0-9])/([0-3][0-9])/") |>
                            (\(m) ifelse(is.na(m[, 1]), NA, paste(m[, 2], m[, 3], m[, 4], sep = "-")))(),
                          str_match(url_n, "(20[0-9]{2}-[01][0-9]-[0-3][0-9])")[, 2],
                          paste0(substr(ts, 1, 4), "-", substr(ts, 5, 6), "-", substr(ts, 7, 8), " (captura)")))
# notas truncadas: si una dirección es prefijo de otra, se queda la larga
notas <- notas |> filter(!sapply(url_n, function(u) any(startsWith(notas$url_n, u) & notas$url_n != u)))
cat(sprintf("Notas en el universo: %d (de %d direcciones con farmac/quimic)\n", nrow(notas),
            n_distinct(hits$url)))

# ---- Descarga de la copia archivada y extracción de frases ----------------------------
h <- new_handle(); handle_setopt(h, timeout = 90)
archivo_html <- function(i) file.path(DIR, "html", paste0(substr(gsub("[^A-Za-z0-9]+", "_", notas$url_n[i]), 1, 150), ".html"))
ENT <- c(aacute = "á", eacute = "é", iacute = "í", oacute = "ó", uacute = "ú", ntilde = "ñ", uuml = "ü",
         Aacute = "Á", Eacute = "É", Iacute = "Í", Oacute = "Ó", Uacute = "Ú", Ntilde = "Ñ", nbsp = " ",
         quot = "\"", amp = "&", lt = "<", gt = ">", laquo = "«", raquo = "»", ldquo = "“",
         rdquo = "”", lsquo = "‘", rsquo = "’", ndash = "-", mdash = "-", iexcl = "¡",
         iquest = "¿", ordm = "º", ordf = "ª", deg = "°")
decodificar <- function(x) {
  for (k in names(ENT)) x <- gsub(paste0("&", k, ";"), ENT[[k]], x, fixed = TRUE)
  m <- gregexpr("&#[0-9]+;", x)
  regmatches(x, m) <- lapply(regmatches(x, m), function(v)
    vapply(as.integer(gsub("[&#;]", "", v)), intToUtf8, ""))
  gsub("&[a-zA-Z]+;", " ", x)
}
texto_de <- function(html) {
  html <- gsub("(?s)<script.*?</script>|<style.*?</style>", " ", html, perl = TRUE)
  str_squish(decodificar(gsub("<[^>]+>", " ", html)))
}
bajar <- function(u) {
  for (k in 1:3) {
    r <- tryCatch(curl_fetch_memory(u, handle = h), error = function(e) NULL)
    if (!is.null(r) && r$status_code == 200) return(r$content)
    if (!is.null(r) && r$status_code == 404) return(NULL)
    Sys.sleep(20 * k)
  }
  NULL
}
res <- vector("list", nrow(notas))
for (i in seq_len(nrow(notas))) {
  f <- archivo_html(i)
  if (i %% 25 == 0) cat(sprintf("  %d de %d\n", i, nrow(notas)))
  if (!file.exists(f) && !SIN_DESCARGA) {
    u <- sprintf("http://web.archive.org/web/%sid_/%s", notas$ts[i], notas$url[i])
    contenido <- bajar(u)
    if (!is.null(contenido)) writeBin(contenido, f)
    Sys.sleep(4)
  }
  if (!file.exists(f)) { res[[i]] <- tibble(bajada = FALSE); next }
  raw <- readBin(f, "raw", file.info(f)$size)
  html <- iconv(rawToChar(raw[raw != as.raw(0)]), from = ifelse(any(grepl("charset=[\"']?utf-8", rawToChar(raw[1:min(4000, length(raw))]), ignore.case = TRUE)), "UTF-8", "latin1"), to = "UTF-8", sub = " ")
  titulo <- str_squish(decodificar(gsub("<[^>]+>", "", str_match(html, "(?is)<title>(.*?)</title>")[, 2])))
  t <- texto_de(html)
  frases <- unlist(str_split(t, "(?<=[.!?])\\s+"))
  # frases que nombran al químico farmacéutico (no "industria farmacéutica" ni "cadena farmacéutica")
  qf <- frases[str_detect(frases, regex("qu[ií]mic[oa]s?[ -]+farmac[eé]utic|farmac[eé]utic[oa]s? (presente|responsable|permanente)",
                                        ignore_case = TRUE)) & nchar(frases) < 600]
  # frases que pueden describir la exigencia: horario o permanencia, junto a farmacia o químico
  ex <- frases[str_detect(frases, regex("todo el horario|horario de funcionamiento|en forma permanente|permanentemente|mes[oó]n",
                                        ignore_case = TRUE)) &
               str_detect(frases, regex("farmac|qu[ií]mico", ignore_case = TRUE)) & nchar(frases) < 600]
  sobre_ley <- str_detect(t, regex("ley (nacional )?de (f[aá]rmacos|medicamentos)|ley (n[°º.]* *)?20[.]?724",
                                   ignore_case = TRUE))
  res[[i]] <- tibble(bajada = TRUE, titulo = titulo, sobre_ley = sobre_ley,
                     nombra_qf = length(qf) > 0, nombra_exigencia = length(ex) > 0,
                     frases = paste(unique(qf), collapse = " || "), frases_exigencia = paste(unique(ex), collapse = " || "))
}
salida <- bind_cols(notas |> select(medio, fecha, url_n, ts), bind_rows(res)) |> arrange(fecha)
write.table(salida, file.path(DIR, "frases_qf.tsv"), sep = "\t", row.names = FALSE, quote = FALSE,
            fileEncoding = "UTF-8")
cat(sprintf("Bajadas: %d de %d | tratan de la ley: %d | nombran al QF: %d | nombran horario/permanente/mesón: %d\n",
            sum(salida$bajada), nrow(salida), sum(salida$sobre_ley, na.rm = TRUE),
            sum(salida$nombra_qf, na.rm = TRUE), sum(salida$nombra_exigencia, na.rm = TRUE)))
