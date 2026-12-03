# ==============================================================================
# 82_casen_estructura.R
# Estructura de la CASEN 2009-2017 para medir el primer eslabón (consulta 24), corrida el 2026-09-30
# ANTES de fijar un criterio. Imprime solo tamaños de muestra sin ponderar por ocupación (CIUO-88 a 4
# dígitos) y dentro de la rama 5231 (venta al por menor de productos farmacéuticos).
#
# Resultado (hallazgo 1bf): la CASEN no sirve para el primer eslabón.
#   - 2009 codifica la rama con la CIIU rev. 2, que no separa las farmacias del comercio minorista.
#   - La codificación de ocupaciones no es estable entre rondas: en 2015 los farmacéuticos caen a 16
#     en todo el país, los técnicos farmacéuticos dentro de las farmacias pasan de 8 a 29 y "otros
#     profesionales de la salud" (2229) salta de 28 a 158 para volver a 22 en 2017.
#   - Las muestras son de 15 a 43 farmacéuticos por ronda.
# Declaración: este conteo mostró los números crudos del resultado que iba a ser primario
# (farmacéuticos dentro de la rama 5231). Por eso no se fijó un criterio después de verlo.
#
# Datos: data/raw/casen/casen_AAAA.RData, bajados el 2026-09-30 del Observatorio Social.
# ==============================================================================

setwd("D:/Diego/Desktop/piso-demanda-regulacion-farmaceutica")
horas <- c(`2009` = "o16", `2011` = "o10", `2013` = "o10", `2015` = "o10", `2017` = "o10")
occ <- c("2224", "2221", "2222", "2223", "2229", "2230", "3228")
for (y in c(2009, 2011, 2013, 2015, 2017)) {
  e <- new.env(); obj <- load(sprintf("data/raw/casen/casen_%d.RData", y), envir = e); d <- get(obj[1], envir = e)
  of <- sprintf("%04d", as.integer(as.numeric(d$oficio4_88)))
  h <- as.numeric(d[[horas[as.character(y)]]]); inc <- as.numeric(d$yoprcor); ed <- as.numeric(d$edad)
  ok <- as.numeric(d$activ) == 1 & !is.na(inc) & inc > 0 & !is.na(h) & h >= 1 & h <= 100 & ed >= 23 & ed <= 65
  cat(sprintf("\n===== %d  (sexo: %s)\n", y, paste(intersect(c("sexo", "sex"), names(d)), collapse = ",")))
  cat("Ocupados 23-65 con ingreso y horas válidas, por ocupación:\n")
  print(sapply(occ, function(o) c(total = sum(of == o, na.rm = TRUE), validos = sum(of == o & ok, na.rm = TRUE))))
  if ("rama4_rev3" %in% names(d)) {
    r <- sprintf("%04d", as.integer(as.numeric(d$rama4_rev3)))
    en <- r == "5231" & as.numeric(d$activ) == 1
    cat(sprintf("Ocupados en 5231: %d; de ellos 2224 = %d, 3228 = %d, otras = %d\n", sum(en, na.rm = TRUE),
                sum(en & of == "2224", na.rm = TRUE), sum(en & of == "3228", na.rm = TRUE), sum(en & !of %in% c("2224", "3228"), na.rm = TRUE)))
    cat(sprintf("varunit presente: %s; conglomerados distintos entre ocupados en 5231: %d\n", "varunit" %in% names(d),
                if ("varunit" %in% names(d)) length(unique(d$varunit[which(en)])) else NA))
  }
  rm(d, e); gc()
}
