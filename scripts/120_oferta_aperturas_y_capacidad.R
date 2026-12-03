# ==============================================================================
# 120_oferta_aperturas_y_capacidad.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_oferta_aperturas_y_capacidad.md (2026-10-07).
# Responde al R1.2 del referato simulado de la octava corrida: el eslabón de la oferta separa a QF solo con el
# logaritmo del número de programas, y QF es la carrera más chica del pool.
#
# Parte A. Aperturas contadas sin logaritmo: para cada carrera, la cola binomial P(Bin(N, pi) >= O_post), con O_post
#   las aperturas de 2018-2019, N las de 2008-2019 y pi la fracción de las aperturas de las demás carreras (sin la
#   carrera ni QF) que cae en 2018-2019. Lugar de QF por p, de menor a mayor, empates en contra. Pool: 1 o 2 de 18;
#   universo: 5 de 50 o mejor. Sensibilidades: posterior 2016-2019 y 2014-2019.
# Parte B. Capacidad de las aperturas: A(c, t) = 100 x matrícula de primer año en t en programas abiertos en t-1 o t /
#   matrícula de primer año de la carrera en t, 2009-2019; SDID desde 2018 con las reglas de la cadena.
# Parte C. Descriptivo: matrícula y cupos de QF, Terapia Ocupacional, Obstetricia y Psicología en 2017 y en 2018-2019,
#   entre programas activos en 2017 y programas abiertos en 2018-2019.
#
# Programa = carrera x institución x región de la sede, activo con al menos 5 estudiantes de primer año (1ak, 1ch).
# Apertura en t = activo en t y en ningún año entre 2007 y t-1.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})

anios <- 2007:2019; qf <- "QUIMICA Y FARMACIA"; qf_g <- "Química y Farmacia"
pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
corto <- function(x) substr(x, 1, 26)

# --- SDID con la convención de la cadena (119) ------------------------------------------------------------------
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
efectos <- function(dat, unidades, foco, inicio) {
  dat <- dat |> filter(carrera %in% unidades); otras <- setdiff(unidades, foco)
  r <- c(setNames(list(sdid(dat, foco, otras, inicio)), foco),
         setNames(lapply(otras, function(d) sdid(dat, d, setdiff(otras, d), inicio)), otras))
  data.frame(carrera = names(r), ef = sapply(r, `[[`, "att"), pre = sapply(r, `[[`, "pre"), row.names = NULL) |>
    mutate(r = vapply(ef, function(v) sum(ef >= v), numeric(1)), fit = vapply(pre, function(v) sum(pre <= v), numeric(1)), n = n())
}

# ==============================================================================================================
# 1. Programas y aperturas
# ==============================================================================================================
raw <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds")
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)
progs <- function(d) d |> group_by(carrera, cod_inst, region, anio) |> summarise(n = sum(n), .groups = "drop")
rawP <- raw |> left_join(mapa, by = "nomb_carrera") |> filter(carrera %in% pool) |> mutate(carrera = unname(carrera))
pP <- progs(rawP)
pU <- progs(raw |> filter(generica %in% U) |> mutate(carrera = generica))
primer_anio <- function(p) p |> filter(n >= 5) |> group_by(carrera, cod_inst, region) |> summarise(f = min(anio), .groups = "drop")
fP <- primer_anio(pP); fU <- primer_anio(pU)
aperturas <- function(f, unidades) f |> filter(f >= 2008) |> count(carrera, anio = f, name = "o") |>
  complete(carrera = unidades, anio = 2008:2019, fill = list(o = 0L))
oP <- aperturas(fP, pool); oU <- aperturas(fU, U)

# Guardas.
progQF <- pP |> filter(carrera == qf, n >= 5) |> count(anio)
stopifnot(all(progQF$n[progQF$anio %in% 2013:2019] == c(12, 12, 12, 13, 14, 19, 20)))
ref_p <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
chk_p <- pP |> filter(n >= 5) |> count(carrera, anio, name = "prog") |> inner_join(ref_p |> select(carrera, anio, prog_ref = prog), by = c("carrera", "anio"))
stopifnot(nrow(chk_p) == 18 * 13, all(chk_p$prog == chk_p$prog_ref))
ap66 <- readRDS("data/processed/aperturas_por_carrera.rds")$res_sis
v66 <- oP |> mutate(v = ifelse(anio <= 2013, "antes", "despues")) |> group_by(carrera, v) |> summarise(o = sum(o), .groups = "drop") |>
  pivot_wider(names_from = v, values_from = o) |> inner_join(ap66 |> select(carrera, aperturas_antes, aperturas_despues), by = "carrera")
stopifnot(nrow(v66) == 18, all(v66$antes == v66$aperturas_antes), all(v66$despues == v66$aperturas_despues),
          sum(v66$antes) == 438, sum(v66$despues) == 126, v66$antes[v66$carrera == qf] == 3, v66$despues[v66$carrera == qf] == 8)
nuevos18 <- pP |> filter(carrera == qf, anio == 2018) |> inner_join(fP |> filter(carrera == qf, f == 2018), by = c("carrera", "cod_inst", "region"))
totQF <- pP |> filter(carrera == qf) |> group_by(anio) |> summarise(n = sum(n))
stopifnot(sum(nuevos18$n) == 244, totQF$n[totQF$anio == 2018] == 1338, totQF$n[totQF$anio == 2019] == 1539)
cat("Guardas: programas de QF 12-12-12-13-14-19-20; series del pool iguales a 1ch; aperturas del 66 carrera por carrera (pool 438 y 126,",
    "QF 3 y 8); 244 estudiantes en los programas nuevos de QF en 2018; matrícula 1.338 y 1.539\n")
sP <- readRDS("data/processed/cadena_placebos_afinados.rds")
prog_check <- efectos(ref_p |> transmute(carrera, anio, valor = log(prog)), pool, qf, 2018)
stopifnot(round(prog_check$ef[prog_check$carrera == qf], 3) == 0.319, prog_check$r[prog_check$carrera == qf] == 1)
cat("Guarda: SDID de programas del pool, QF +0,319, 1 de 18\n")

# Lugares de los demás eslabones (119): ingreso 1t, "plan A" y matrícula 2018.
tp <- sP$tablas_pool; tu <- sP$tablas_universo
l_ing <- tp$ingreso$`1t`$r[tp$ingreso$`1t`$carrera == qf] / 17
l_dem <- with(tp$demanda$b, r[carrera == qf] / 18); f_dem <- with(tp$demanda$b, fit[carrera == qf])
l_mat <- with(tp$matricula$`2018`, r[carrera == qf] / 18); f_mat <- with(tp$matricula$`2018`, fit[carrera == qf])
lu_dem <- with(tu$demanda$b, r[carrera == qf_g] / 50); fu_dem <- with(tu$demanda$b, fit[carrera == qf_g])
lu_mat <- with(tu$matricula$`2018`, r[carrera == qf_g] / 50); fu_mat <- with(tu$matricula$`2018`, fit[carrera == qf_g])
stopifnot(l_ing == 1 / 17, l_dem == 1 / 18, f_dem == 8, l_mat == 1 / 18, f_mat == 8, lu_dem == 2 / 50, fu_dem == 27, lu_mat == 2 / 50, fu_mat == 2)

# ==============================================================================================================
# 2. Parte A: aperturas contadas
# ==============================================================================================================
cola <- function(o, foco, unidades, post) {
  tot <- o |> group_by(carrera) |> summarise(N = sum(o), O = sum(o[anio %in% post]), .groups = "drop")
  bind_rows(lapply(unidades, function(c) {
    otras <- setdiff(unidades, if (c == foco) foco else c(c, foco))
    pi <- sum(tot$O[tot$carrera %in% otras]) / sum(tot$N[tot$carrera %in% otras])
    N <- tot$N[tot$carrera == c]; O <- tot$O[tot$carrera == c]
    data.frame(carrera = c, antes = N - O, despues = O, pi = pi, p = if (N == 0 || O == 0) 1 else pbinom(O - 1, N, pi, lower.tail = FALSE))
  })) |> mutate(lugar = vapply(p, function(v) sum(p <= v), numeric(1))) |> arrange(p, desc(despues))
}
ventanas <- list(`2018-2019 (principal)` = 2018:2019, `2016-2019` = 2016:2019, `2014-2019` = 2014:2019)
RA <- list(); RAU <- list()
for (w in names(ventanas)) {
  RA[[w]] <- cola(oP, qf, pool, ventanas[[w]]); RAU[[w]] <- cola(oU, qf_g, U, ventanas[[w]])
  a <- RA[[w]]; au <- RAU[[w]]
  cat(sprintf("\n=== PARTE A, posterior %s ===\nPool: QF lugar %d de 18 (p binomial %.2g; %d aperturas antes y %d después; pi = %.3f)\n", w,
              a$lugar[a$carrera == qf], a$p[a$carrera == qf], a$antes[a$carrera == qf], a$despues[a$carrera == qf], a$pi[a$carrera == qf]))
  print(as.data.frame(head(a, 6) |> mutate(carrera = corto(carrera), pi = round(pi, 3), p = signif(p, 3))), row.names = FALSE)
  cat(sprintf("Universo: QF lugar %d de 50 (p %.2g; %d y %d)\n", au$lugar[au$carrera == qf_g], au$p[au$carrera == qf_g],
              au$antes[au$carrera == qf_g], au$despues[au$carrera == qf_g]))
  print(as.data.frame(head(au, 8) |> mutate(carrera = corto(carrera), pi = round(pi, 3), p = signif(p, 3))), row.names = FALSE)
}
lA <- RA[[1]]$lugar[RA[[1]]$carrera == qf]; luA <- RAU[[1]]$lugar[RAU[[1]]$carrera == qf_g]
pA_pool <- max(l_ing, l_dem, lA / 18, l_mat); pA_univ <- max(lu_dem, luA / 50, lu_mat)
pasaA <- lA <= 2; pasaAU <- luA <= 5
cat(sprintf("\nPARTE A (principal): pool QF %d de 18 -> %s; cadena con aperturas en lugar de programas: p = %.3f\n", lA, ifelse(pasaA, "SE CUMPLE", "NO SE CUMPLE"), pA_pool))
cat(sprintf("                     universo QF %d de 50 -> %s; cadena: p = %.3f\n", luA, ifelse(pasaAU, "SE CUMPLE", "NO SE CUMPLE"), pA_univ))

# ==============================================================================================================
# 3. Parte B: capacidad de las aperturas
# ==============================================================================================================
serieA <- function(p, f, unidades) {
  tot <- p |> group_by(carrera, anio) |> summarise(tot = sum(n), .groups = "drop")
  nue <- p |> inner_join(f, by = c("carrera", "cod_inst", "region")) |> filter(f >= 2008, (anio - f) %in% 0:1) |>
    group_by(carrera, anio) |> summarise(nuevo = sum(n), .groups = "drop")
  tot |> filter(carrera %in% unidades, anio %in% 2009:2019) |> left_join(nue, by = c("carrera", "anio")) |>
    mutate(nuevo = coalesce(nuevo, 0L), valor = 100 * nuevo / tot) |> complete(carrera = unidades, anio = 2009:2019)
}
AP <- serieA(pP, fP, pool); AU <- serieA(pU, fU, U)
stopifnot(!anyNA(AP$valor), !anyNA(AU$valor), nrow(AP) == 18 * 11, nrow(AU) == 50 * 11)
cat("\nSerie A de QF (% de la matrícula de primer año en programas de a lo sumo dos años):\n")
print(round(setNames(AP$valor[AP$carrera == qf], 2009:2019), 1))
EB <- efectos(AP, pool, qf, 2018) |> arrange(r); EBU <- efectos(AU, U, qf_g, 2018) |> arrange(r)
lB <- EB$r[EB$carrera == qf]; fB <- EB$fit[EB$carrera == qf]; luB <- EBU$r[EBU$carrera == qf_g]; fuB <- EBU$fit[EBU$carrera == qf_g]
pasaB <- lB <= 2 && fB <= 12; pasaBU <- luB <= 5 && fuB <= 33
pB_pool <- if (pasaB) max(l_ing, l_dem, lB / 18, l_mat) else NA; pB_univ <- if (pasaBU) max(lu_dem, luB / 50, lu_mat) else NA
cat(sprintf("\n=== PARTE B ===\nPool: QF %+.2f pp, lugar %d de 18, ajuste %d -> %s; p de la cadena con este eslabón: %s\n", EB$ef[EB$carrera == qf], lB, fB,
            ifelse(pasaB, "SE CUMPLE", "NO SE CUMPLE"), ifelse(is.na(pB_pool), "no se cumple", sprintf("%.3f", pB_pool))))
print(as.data.frame(head(EB, 6) |> mutate(carrera = corto(carrera), ef = round(ef, 2), pre = round(pre, 2))), row.names = FALSE)
cat(sprintf("Universo: QF %+.2f pp, lugar %d de 50, ajuste %d -> %s; p de la cadena: %s\n", EBU$ef[EBU$carrera == qf_g], luB, fuB,
            ifelse(pasaBU, "SE CUMPLE", "NO SE CUMPLE"), ifelse(is.na(pB_univ), "no se cumple", sprintf("%.3f", pB_univ))))
print(as.data.frame(head(EBU, 8) |> mutate(carrera = corto(carrera), ef = round(ef, 2), pre = round(pre, 2))), row.names = FALSE)

# ==============================================================================================================
# 4. Parte C: de dónde viene la capacidad (descriptivo)
# ==============================================================================================================
cuatro <- c(qf, "TERAPIA OCUPACIONAL", "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA")
act17 <- pP |> filter(anio == 2017, n >= 5) |> distinct(carrera, cod_inst, region) |> mutate(tipo = "activos en 2017")
nue1819 <- fP |> filter(f %in% 2018:2019) |> distinct(carrera, cod_inst, region) |> mutate(tipo2 = "abiertos en 2018-2019")
CM <- pP |> filter(carrera %in% cuatro, anio %in% 2017:2019) |> left_join(act17, by = c("carrera", "cod_inst", "region")) |>
  left_join(nue1819, by = c("carrera", "cod_inst", "region")) |>
  mutate(grupo = case_when(!is.na(tipo) ~ "activos en 2017", !is.na(tipo2) ~ "abiertos en 2018-2019", TRUE ~ "otros")) |>
  group_by(carrera, grupo, periodo = ifelse(anio == 2017, "2017", "2018-2019")) |> summarise(n = sum(n) / ifelse(periodo[1] == "2017", 1, 2), .groups = "drop") |>
  pivot_wider(names_from = periodo, values_from = n, values_fill = 0) |> mutate(cambio = `2018-2019` - `2017`)
cat("\n=== PARTE C: matrícula de primer año (MINEDUC), 2017 y promedio 2018-2019 ===\n")
print(as.data.frame(CM |> mutate(carrera = corto(carrera), across(where(is.numeric), round))), row.names = FALSE)

# Cupos del DEMRE por código de programa, con las reglas de nombre del 119.
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
normtxt <- function(x) { x <- toupper(iconv(x, to = "ASCII//TRANSLIT")); gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x))) }
reglas <- list(c("MEDICINA VETERINARIA", "MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA", "QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL", "INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL", "INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION", "INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA", "TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL", "TERAPIA OCUPACIONAL"), c("NUTRICION", "NUTRICION Y DIETETICA"),
  c("OBSTETRICIA", "OBSTETRICIA Y PUERICULTURA"), c("CONTADOR", "CONTADOR AUDITOR"),
  c("MEDICINA", "MEDICINA"), c("ODONTOLOGIA", "ODONTOLOGIA"), c("DERECHO", "DERECHO"),
  c("FONOAUDIOLOGIA", "FONOAUDIOLOGIA"), c("ARQUITECTURA", "ARQUITECTURA"),
  c("ENFERMERIA", "ENFERMERIA"), c("KINESIOLOGIA", "KINESIOLOGIA"), c("PSICOLOGIA", "PSICOLOGIA"))
dp$grupo <- unname(vapply(normtxt(dp$carrera), function(cn) { for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_ }, character(1)))
c17 <- dp |> filter(anio == 2017, grupo %in% cuatro) |> distinct(grupo, cod)
CC <- dp |> filter(grupo %in% cuatro, anio %in% 2017:2019) |> left_join(c17 |> mutate(en17 = TRUE), by = c("grupo", "cod")) |>
  mutate(tipo = ifelse(coalesce(en17, FALSE), "códigos de 2017", "códigos nuevos")) |>
  group_by(carrera = grupo, tipo, periodo = ifelse(anio == 2017, "2017", "2018-2019")) |> summarise(cupos = sum(cupos, na.rm = TRUE) / ifelse(periodo[1] == "2017", 1, 2), .groups = "drop") |>
  pivot_wider(names_from = periodo, values_from = cupos, values_fill = 0) |> mutate(cambio = `2018-2019` - `2017`)
cat("\n=== PARTE C: cupos del sistema centralizado (DEMRE), 2017 y promedio 2018-2019 ===\n")
print(as.data.frame(CC |> mutate(carrera = corto(carrera), across(where(is.numeric), round))), row.names = FALSE)

saveRDS(list(aperturas_pool = oP, aperturas_universo = oU, parteA = RA, parteA_universo = RAU, lugarA = c(pool = lA, universo = luA),
             pA_cadena = c(pool = pA_pool, universo = pA_univ), serieB_pool = AP, serieB_universo = AU, parteB = EB, parteB_universo = EBU,
             pB_cadena = c(pool = pB_pool, universo = pB_univ), parteC_matricula = CM, parteC_cupos = CC),
        "data/processed/oferta_aperturas_capacidad.rds")
cat("\n[guardado] data/processed/oferta_aperturas_capacidad.rds\n")
