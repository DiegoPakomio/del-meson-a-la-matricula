# ==============================================================================
# 63_prensa_clasificacion.R
# Ruta B: clasificación manual de las notas que nombran al químico farmacéutico (salida del
# script 62) y conteo por período. Protocolo en docs/busqueda_prensa_ley_farmacos.md.
#
# QUÉ SE CLASIFICÓ: los 169 registros (128 notas distintas) bajados, fechados entre 2013-01-01 y 2016-01-31, con al
# menos una frase que nombra al químico farmacéutico o una frase de horario/permanencia junto
# a "farmacia" o "químico". Se leyeron las frases extraídas (no los títulos) y se asignaron
# las categorías del protocolo. Operacionalización fijada al leer, antes de contar:
#   A  exigencia: la nota dice que la farmacia debe tener al QF PRESENTE (todo el horario,
#      permanentemente, siempre, en el local o recinto, "presencia"). "Deben contar con un
#      QF", sin presencia, no es A: va como R.
#   R  la nota describe un rol del QF en la ley (dispensar, fraccionar, dirección técnica) o
#      su obligación de contar con uno, sin decir que debe estar presente.
#   B1 mercado laboral de QF en farmacias o en la red pública de farmacias: contratación,
#      sueldos, condiciones de trabajo.
#   B2 conflicto de los QF del sector público de salud (Ley 19.664): paros y remuneraciones.
#   C  fiscalización: sumarios, prohibiciones o cierres por ausencia del QF.
#   D  carrera (interés por estudiar QF); E en contra. No hubo ninguna.
#   Las demás notas nombran al QF como fuente o como gremio y no entran en ninguna categoría.
# PERÍODOS: trámite (2013-01-01 a 2014-02-13, antes de la publicación) y fase 1
# (2014-02-14 a 2016-01-31).
# DUPLICADOS: el mismo medio publica a veces una nota en dos direcciones (BioBío con y sin
# "/noticias/", Cooperativa con variantes). Se cuenta una nota por medio, fecha y título.
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(tidyr)})

d <- read.delim("data/raw/prensa_ley_farmacos/frases_qf.tsv", quote = "", encoding = "UTF-8")
d <- d[d$bajada %in% TRUE, ]
d$dia <- substr(d$fecha, 1, 10)
d <- d[d$dia >= "2013-01-01" & d$dia <= "2016-01-31", ]
q <- d[d$nombra_qf %in% TRUE | d$nombra_exigencia %in% TRUE, ]
stopifnot(nrow(q) == 169)

# categorías por posición en el listado leído (orden por fecha del script 62)
cat_idx <- c(
  "9" = "C", "13" = "C", "14" = "C",
  "27" = "R", "32" = "R", "33" = "R", "34" = "R", "71" = "R",
  "36" = "A", "46" = "A", "47" = "A", "48" = "A;C", "79" = "A;C", "81" = "A;C", "82" = "A;C",
  "85" = "A;C", "93" = "A;B1", "127" = "A;C", "128" = "A", "133" = "A", "134" = "A", "136" = "A;C",
  "143" = "A;C", "155" = "A;C", "158" = "A;C", "159" = "A", "160" = "A;C", "166" = "A;C", "167" = "A;C",
  "37" = "C", "38" = "C", "50" = "C", "51" = "C", "52" = "C", "53" = "C", "54" = "C", "55" = "C",
  "56" = "C", "57" = "C", "58" = "C", "80" = "C", "83" = "C", "84" = "C", "89" = "C", "90" = "C",
  "144" = "C", "145" = "C", "146" = "C", "147" = "C", "148" = "C", "149" = "C", "153" = "C",
  "163" = "C", "164" = "C",
  "77" = "B1", "92" = "B1", "122" = "B1", "123" = "B1", "132" = "B1", "135" = "B1", "137" = "B1",
  "138" = "B1", "139" = "B1", "140" = "B1", "168" = "B1",
  setNames(rep("B2", 16), as.character(94:109)))
q$idx <- seq_len(nrow(q))
q$categorias <- unname(cat_idx[as.character(q$idx)])
q$categorias[is.na(q$categorias)] <- ""
q <- q |> mutate(periodo = ifelse(dia < "2014-02-14", "trámite (2013 a 13-02-2014)", "fase 1 (14-02-2014 a 01-2016)"),
                 titulo_n = str_squish(str_remove(tolower(titulo), "\\s*[-|].*$")))
write.table(q |> select(idx, dia, medio, categorias, titulo, url_n), "data/processed/prensa_ley_farmacos_clasificacion.tsv",
            sep = "\t", row.names = FALSE, quote = FALSE, fileEncoding = "UTF-8")

# una nota por medio, fecha y título
notas <- q |> group_by(medio, dia, titulo_n, periodo) |>
  summarise(categorias = paste(sort(unique(unlist(strsplit(categorias[categorias != ""], ";")))), collapse = ";"),
            .groups = "drop")
larga <- notas |> separate_rows(categorias, sep = ";") |> filter(categorias != "")
cat("=== Notas distintas con cada categoría, por período ===\n")
print(as.data.frame(larga |> count(periodo, categorias) |> pivot_wider(names_from = periodo, values_from = n, values_fill = 0)))

# denominador: notas del universo que tratan de la ley, por período (una por medio, fecha y título)
todas <- d |> mutate(periodo = ifelse(dia < "2014-02-14", "trámite (2013 a 13-02-2014)", "fase 1 (14-02-2014 a 01-2016)"),
                     titulo_n = str_squish(str_remove(tolower(titulo), "\\s*[-|].*$")),
                     ley_en_direccion = str_detect(tolower(url_n), "ley")) |>
  distinct(medio, dia, titulo_n, .keep_all = TRUE)
cat("\n=== Denominadores (notas distintas del universo) ===\n")
print(as.data.frame(todas |> group_by(periodo) |>
  summarise(notas = n(), ley_en_texto = sum(sobre_ley %in% TRUE), ley_en_direccion = sum(ley_en_direccion),
            nombran_qf = sum(nombra_qf %in% TRUE), .groups = "drop")))

cat("\n=== Notas A y C antes de la publicación, y primeras A después ===\n")
print(as.data.frame(notas |> filter(str_detect(categorias, "A|C|R"), dia < "2014-09-01") |>
                      select(dia, medio, categorias, titulo_n) |> arrange(dia) |> mutate(titulo_n = substr(titulo_n, 1, 90))))

cat("\n=== Notas A y C por semestre ===\n")
print(as.data.frame(larga |> filter(categorias %in% c("A", "C", "B1")) |>
  mutate(semestre = paste0(substr(dia, 1, 4), ifelse(as.integer(substr(dia, 6, 7)) <= 6, "-S1", "-S2"))) |>
  count(semestre, categorias) |> pivot_wider(names_from = categorias, values_from = n, values_fill = 0)))
