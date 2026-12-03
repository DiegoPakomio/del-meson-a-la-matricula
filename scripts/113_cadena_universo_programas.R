# ==============================================================================
# 113_cadena_universo_programas.R
# La cadena con calendario con la oferta medida en programas (parte 1 del criterio).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_universo_programas.md (commit 13fa372).
# DECLARADO POSTERIOR a 1ce (la versión con instituciones no se cumple en el universo).
#
# Programa = carrera genérica x institución x región de la sede (definición de 1ak); activo si tiene al menos
# cinco estudiantes de primer año. Serie: log del número de programas activos. MINEDUC 2007-2019, embudo del
# script 92. Universo: las 50 carreras de 1bo; demanda (plan A) desde 2015, programas y matrícula desde 2018;
# SDID con las otras carreras del universo como donantes (QF fuera de los placebos); orden con signo. Se cumple
# si QF queda entre las cinco primeras de 50 en los tres eslabones con ajuste fuera del tercio peor (34 o peor).
# Secundarios: fuerza y conteo; el pool de 18 con programas (regla de 1cd); sensibilidades (umbral 1, comuna,
# cupos del DEMRE); descriptivo de las carreras que quedan sobre QF en programas.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})

anios <- 2007:2019; qf_g <- "Química y Farmacia"; qf <- "QUIMICA Y FARMACIA"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
ascii <- function(x) toupper(iconv(x, to = "ASCII//TRANSLIT"))

# --- Panel de programas desde los crudos (caché) ------------------------------------------------
cache <- "data/processed/mineduc_primer_anio_programas_2007_2019.rds"
cols <- c("cat_periodo", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1", "cod_inst", "nomb_inst",
          "region_sede", "comuna_sede", "nomb_carrera", "area_carrera_generica")
if (file.exists(cache)) raw <- readRDS(cache) else {
  raw <- bind_rows(lapply(anios, function(y) {
    cat("MINEDUC", y, "\n")
    f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN[.]csv$"), full.names = TRUE)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) |>
      filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos,
             as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) |>
      count(anio = as.integer(cat_periodo), generica = area_carrera_generica, nomb_carrera, cod_inst, nomb_inst,
            region = region_sede, comuna = comuna_sede, name = "n")
  }))
  saveRDS(raw, cache)
}

# Guarda 1: sumando regiones, reproduce el caché del script 92 (carrera genérica x institución x año).
mi <- readRDS("data/processed/mineduc_primer_anio_generica_inst_2007_2019.rds")
g1 <- raw |> group_by(anio, generica, cod_inst) |> summarise(n = sum(n), .groups = "drop") |>
  full_join(mi, by = c("anio", "generica", "cod_inst"), suffix = c("", "_92"))
stopifnot(!anyNA(g1$n), !anyNA(g1$n_92), all(g1$n == g1$n_92))
cat("Guarda 1: el panel de programas reproduce el caché del script 92 (", nrow(g1), "celdas)\n")

# Guarda 2: con las glosas del paper, el pool reproduce el panel carrera-año.
pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
controles <- pool[-1]
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
rawp <- raw |> left_join(mapa, by = "nomb_carrera") |> filter(carrera %in% pool) |> mutate(carrera = unname(carrera))
ref <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera %in% pool, anio %in% anios)
g2 <- rawp |> group_by(carrera, anio) |> summarise(n = sum(n), .groups = "drop") |> full_join(ref, by = c("carrera", "anio"))
stopifnot(!anyNA(g2$n), all(g2$n == g2$n_matricula_nueva))
cat("Guarda 2: el pool por glosas reproduce el panel carrera-año (", nrow(g2), "celdas)\n")

# --- Series de programas ------------------------------------------------------------------------
programas <- function(d, clave, umbral = 5, nivel = "region") {
  d |> group_by(across(all_of(c(clave, "anio", "cod_inst", nivel)))) |> summarise(n = sum(n), .groups = "drop") |>
    filter(n >= umbral) |> count(across(all_of(c(clave, "anio"))), name = "prog")
}
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera))
stopifnot(length(U) == 50)
rawU <- raw |> filter(generica %in% U)
serie_prog <- function(umbral = 5, nivel = "region") {
  s <- programas(rawU, "generica", umbral, nivel) |> complete(generica = U, anio = anios, fill = list(prog = 0L))
  if (any(s$prog == 0)) stop("Hay carreras con cero programas en algún año: ", paste(unique(s$generica[s$prog == 0]), collapse = ", "))
  s |> transmute(carrera = generica, anio, valor = log(prog), prog)
}
P5 <- serie_prog()

# Guarda 3: los cinco programas nuevos de QF en 2018.
pq <- rawU |> filter(generica == qf_g) |> group_by(anio, cod_inst, nomb_inst, region) |> summarise(n = sum(n), .groups = "drop") |> filter(n >= 5)
nuevos18 <- pq |> filter(anio == 2018) |> anti_join(pq |> filter(anio == 2017), by = c("cod_inst", "region"))
cat("\nProgramas de QF activos por año:", paste(sprintf("%d %d", anios, P5$prog[P5$carrera == qf_g]), collapse = " | "), "\n")
cat("Programas nuevos de QF en 2018 (activos en 2018 y no en 2017):\n"); print(as.data.frame(nuevos18 |> mutate(nomb_inst = substr(nomb_inst, 1, 40))), row.names = FALSE)
ni <- ascii(nuevos18$nomb_inst); nr <- ascii(nuevos18$region)
esperados <- c(any(grepl("AUTONOMA", ni) & grepl("METROPOLITANA", nr)), any(grepl("AUTONOMA", ni) & grepl("MAULE", nr)),
               any(grepl("AUTONOMA", ni) & grepl("ARAUCANIA", nr)), any(grepl("ANDRES BELLO", ni) & grepl("BIO", nr)),
               any(grepl("SAN SEBASTIAN", ni) & grepl("LAGOS", nr)))
stopifnot(all(esperados)); cat("Guarda 3: los cinco programas nuevos de 2018 están.\n")

# --- SDID y prueba ------------------------------------------------------------------------------
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
lugar <- function(x, u) sum(x >= x[[u]])
eslabon <- function(dat, unidades, foco, inicio, top, peor) {
  otras <- setdiff(unidades, foco)
  r <- c(setNames(list(sdid(dat, foco, otras, inicio)), foco),
         setNames(lapply(otras, function(d) sdid(dat, d, setdiff(otras, d), inicio)), otras))
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); l <- lugar(ef, foco); fit <- sum(pre <= pre[[foco]])
  list(ef = ef, pre = pre, lugar = l, n = length(ef), p = l / length(ef), fit = fit, pasa = l <= top && fit < peor, r = r)
}
imprime <- function(E, foco, titulo) {
  cat("\n===", titulo, "===\n")
  print(bind_rows(lapply(names(E), function(k) { e <- E[[k]]; o <- sort(e$ef[!is.na(e$ef)], decreasing = TRUE)
    data.frame(eslabon = k, efecto = round(e$ef[[foco]], 3), lugar = paste0(e$lugar, "/", e$n), p = round(e$p, 3),
               ajuste = ifelse(is.na(e$fit), "-", as.character(e$fit)), pasa = e$pasa,
               primeras = paste(sprintf("%s %.3f", substr(names(o)[1:5], 1, 22), o[1:5]), collapse = "; ")) })), row.names = FALSE)
  p <- sapply(E, `[[`, "p"); pasa <- sapply(E, `[[`, "pasa")
  cat(sprintf("p de la cadena = %.3f (más débil: %s). LA CADENA %s%s\n", max(p), names(which.max(p)), ifelse(all(pasa), "SE CUMPLE", "NO SE CUMPLE"),
              ifelse(all(pasa), "", paste0(" (fallan: ", paste(names(pasa)[!pasa], collapse = ", "), ")"))))
  invisible(list(p = max(p), se_cumple = all(pasa)))
}

su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
datU <- function(esl) su |> filter(eslabon == esl) |> select(carrera, anio, valor)
cat("\nCorriendo el universo...\n")
EU <- list(demanda = eslabon(datU("demanda"), U, qf_g, 2015, 5, 34),
           programas = eslabon(P5 |> select(carrera, anio, valor), U, qf_g, 2018, 5, 34),
           matricula = eslabon(datU("matricula"), U, qf_g, 2018, 5, 34))
u1 <- readRDS("data/processed/cadena_calendario_universo.rds")
stopifnot(abs(EU$demanda$ef[[qf_g]] - u1$E$demanda$ef[[qf_g]]) < 1e-10, abs(EU$matricula$ef[[qf_g]] - u1$E$matricula$ef[[qf_g]]) < 1e-10)
RU <- imprime(EU, qf_g, "PRINCIPAL: universo de 50 con programas (demanda 2015; programas y matrícula 2018)")
cat("Brecha de programas de QF:", paste(sprintf("%d %+.3f", anios, EU$programas$r[[qf_g]]$gap), collapse = " "), "\n")
Z <- sapply(EU, function(e) e$ef / sd(e$ef[names(e$ef) != qf_g])); S <- rowSums(Z); o <- sort(S, decreasing = TRUE)
cat(sprintf("Fuerza: QF %.2f, lugar %d de 50; siguen %s\n", S[[qf_g]], lugar(S, qf_g),
            paste(sprintf("%s %.2f", names(o)[names(o) != qf_g][1:4], o[names(o) != qf_g][1:4]), collapse = "; ")))
cuenta <- sapply(U, function(cc) sum(sapply(EU, function(e) lugar(e$ef, cc) <= 5)))
cat(sprintf("Eslabones entre los cinco primeros: QF %d de 3; carreras con 3: %s; con 2 o más: %d\n", cuenta[[qf_g]],
            paste(names(cuenta)[cuenta == 3], collapse = ", "), sum(cuenta >= 2)))

# --- Secundario 2: el pool de 18 con programas (regla de 1cd) ---------------------------------------
p109 <- readRDS("data/processed/cadena_calendario_pool.rds")
Pp <- programas(rawp, "carrera") |> complete(carrera = pool, anio = anios, fill = list(prog = 0L))
stopifnot(all(Pp$prog > 0))
EP <- list(ingreso = p109$E$ingreso, demanda = p109$E$demanda,
           programas = eslabon(Pp |> transmute(carrera, anio, valor = log(prog)), pool, qf, 2018, 2, 13),
           matricula = p109$E$matricula)
RP <- imprime(EP, qf, "Secundario: pool de 18 con programas (ingreso, demanda, programas, matrícula)")

# --- Secundario 3: sensibilidades del eslabón de programas en el universo -----------------------------
P1 <- serie_prog(umbral = 1); Pc <- serie_prog(nivel = "comuna")
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds"); mp <- readRDS("data/processed/mapeo_demre_genericas.rds")$mapeo
cup <- dp |> select(anio, cod, cupos) |> inner_join(mp |> distinct(anio, cod, generica), by = c("anio", "cod")) |>
  filter(generica %in% U) |> group_by(carrera = generica, anio) |> summarise(c = sum(cupos, na.rm = TRUE), .groups = "drop") |>
  complete(carrera = U, anio = anios, fill = list(c = 0))
sens <- list()
for (nm in c("Umbral de un estudiante", "Programa por comuna", "Cupos del DEMRE")) {
  dat <- switch(nm, "Umbral de un estudiante" = P1 |> select(carrera, anio, valor), "Programa por comuna" = Pc |> select(carrera, anio, valor),
                "Cupos del DEMRE" = { if (any(cup$c == 0)) cat("Cupos en cero (se excluyen esas carreras):", paste(unique(cup$carrera[cup$c == 0]), collapse = ", "), "\n")
                  ok <- setdiff(U, unique(cup$carrera[cup$c == 0])); cup |> filter(carrera %in% ok) |> transmute(carrera, anio, valor = log(c)) })
  uu <- sort(unique(dat$carrera))
  e <- eslabon(dat, uu, qf_g, 2018, 5, ceiling(2 * length(uu) / 3) + 1)
  others <- lapply(EU[c("demanda", "matricula")], function(x) { x$ef <- x$ef[uu]; x$pre <- x$pre[uu]; x$lugar <- lugar(x$ef, qf_g); x$n <- length(uu)
    x$p <- x$lugar / x$n; x$fit <- sum(x$pre <= x$pre[[qf_g]]); x$pasa <- x$lugar <= 5 && x$fit < ceiling(2 * length(uu) / 3) + 1; x })
  pp <- c(others$demanda$p, e$p, others$matricula$p); pa <- c(others$demanda$pasa, e$pasa, others$matricula$pasa)
  sens[[nm]] <- data.frame(version = nm, n = length(uu), efecto_QF = round(e$ef[[qf_g]], 3), lugar_programas = e$lugar, ajuste = e$fit,
                           lugares = paste(others$demanda$lugar, e$lugar, others$matricula$lugar, sep = " | "), p_cadena = round(max(pp), 3), se_cumple = all(pa))
}
cat("\n=== Sensibilidades (lugares: demanda | oferta | matrícula) ===\n"); print(bind_rows(sens), row.names = FALSE)

# --- Secundario 4: qué explica el alza de programas de las carreras sobre QF -------------------------
sobre <- names(sort(EU$programas$ef, decreasing = TRUE))
sobre <- sobre[seq_len(which(sobre == qf_g) - 1)]
cat("\n=== Carreras sobre QF en programas: programas nuevos en 2018-2019 (activos y no en 2017) ===\n")
act <- rawU |> group_by(generica, anio, cod_inst, nomb_inst, region) |> summarise(n = sum(n), .groups = "drop") |> filter(n >= 5)
desc <- bind_rows(lapply(c(sobre, qf_g), function(k) {
  a17 <- act |> filter(generica == k, anio == 2017); a1819 <- act |> filter(generica == k, anio %in% 2018:2019) |> distinct(cod_inst, nomb_inst, region)
  nu <- a1819 |> anti_join(a17, by = c("cod_inst", "region")); ce <- a17 |> anti_join(a1819, by = c("cod_inst", "region"))
  data.frame(carrera = k, efecto = round(EU$programas$ef[[k]], 3), activos_2017 = nrow(a17), nuevos_1819 = nrow(nu), cerrados = nrow(ce),
             instituciones_nuevas = paste(unique(substr(ascii(nu$nomb_inst), 1, 30)), collapse = "; "))
}))
print(desc, row.names = FALSE)
cat("\nProgramas activos 2007-2019 de esas carreras:\n")
print(as.data.frame(P5 |> filter(carrera %in% c(sobre, qf_g)) |> select(carrera, anio, prog) |> pivot_wider(names_from = anio, values_from = prog)), row.names = FALSE)

saveRDS(list(series_programas = P5, EU = lapply(EU, function(e) e[c("ef", "pre", "lugar", "p", "fit", "pasa")]),
             gaps_programas = lapply(EU$programas$r, `[[`, "gap"), resultado_universo = RU, fuerza = S, cuenta = cuenta,
             pool = lapply(EP, function(e) e[intersect(names(e), c("ef", "pre", "lugar", "p", "fit", "pasa"))]), resultado_pool = RP,
             sensibilidades = bind_rows(sens), descriptivo = desc, series_programas_pool = Pp),
        "data/processed/cadena_universo_programas.rds")
cat("\n[guardado] data/processed/cadena_universo_programas.rds\n")
