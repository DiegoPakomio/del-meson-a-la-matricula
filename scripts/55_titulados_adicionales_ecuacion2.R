# ==============================================================================
# 55_titulados_adicionales_ecuacion2.R
# Cálculo con la ecuación (2) del marco: cuántos químicos farmacéuticos adicionales forma la
# matrícula que atrajo la reforma, y qué parte del shock laboral cubren.
#
# POR QUÉ: el referato simulado (R3.1) observó que la ecuación (2) no se usa para ningún número.
# Diego decidió (2026-09-16) mantenerla solo si se usa. Este cálculo une los dos extremos de la
# cadena: el shock de demanda de trabajo (1.310 a 1.840 QF a jornada completa, hallazgo 1m) y la
# matrícula adicional identificada por el SDID (script 18).
#
# NO ES UNA PRUEBA NI UN OUTCOME. Es una proyección de órdenes de magnitud con parámetros medidos
# en cohortes ANTERIORES a la reforma. No usa titulados observados después de 2014, de modo que
# titulados no vuelve a ser resultado del paper (decisión de Diego, 2026-09-10).
#
# ECUACIÓN (2): G_t = phi * M_{t-d}. En lugar de un d fijo se usa la curva acumulada de
# titulación F(k): fracción de una cohorte de primer año que se titula en QF dentro de k años.
# F(k) resume a la vez phi (su valor de largo plazo) y el rezago d.
#
# INGREDIENTES (fijados antes de calcular):
#   1. Matrícula adicional por cohorte c = 2014..2019:
#        dM_c = M_c * (1 - exp(-brecha_c)),
#      con M_c la matrícula de primer año de QF (panel del script 18) y brecha_c la brecha SDID
#      anual (scm_paso3_sdid.rds). Dos versiones:
#        (base)    brechas tal cual;
#        (decreto) restando 0,147 a las brechas de 2018 y 2019, el salto de Bioquímica (script 49),
#                  la misma corrección que da el ATT de +21% en la Sección VI.
#      Solo cohortes 2014-2019: la ventana causal. Las posteriores no entran.
#   2. Curva F(k), k = 0..14, medida en las cohortes de primer año 2007-2010, que se observan al
#      menos 14 años (titulados hasta 2024). Entrante de la cohorte c: mrun en la matrícula de
#      primer año de QF del año c (matricula_microdatos_2007_2024.rds, ya filtrada a primer año y
#      con la glosa de U. de Chile normalizada); si un mrun entra en más de una cohorte se asigna
#      a la primera. Se titula en el año a: primer registro de ese mrun en titulados de QF
#      (nomb_carrera contiene "QUIMICA Y FARMACIA", cualquier institución). Rezago k = a - c.
#      Dos grupos:
#        (todas)  entrantes de todas las universidades;
#        (baja)   entrantes de la Universidad Andrés Bello y la Universidad San Sebastián, las
#                 privadas de baja selectividad que ya dictaban la carrera y donde se concentra el
#                 alza de 2014-2019. Captura que los estudiantes adicionales probablemente se
#                 titulan menos que el promedio.
#   3. Horizontes:
#        (2026)   cada cohorte c con F(2026 - c): 2014 con 12 años ... 2019 con 7;
#        (14 años) cada cohorte con F(14), cuando todas las cohortes 2014-2019 ya cumplieron 14
#                 años (2033).
#   Titulados adicionales = suma sobre c de dM_c * F(k_c).
#
# REFERENCIAS FIJAS: shock 1.310 y 1.840 (hallazgo 1m); titulación anual de QF en 2013-2015,
# 497 (Sección VII). Se reporta cada total como % de 1.310 y de 1.840 y en años de titulación.
#
# QUEDA FUERA Y SE DECLARA: salidas de la profesión (delta ~ 0 en este horizonte); QF extranjeros
# (regla de no compararlos en magnitud con el shock); cambios en la tasa de titulación
# posteriores a 2010, como la gratuidad de 2016; que no todo titulado vaya a farmacias.
#
# CONDICIÓN DE VALIDEZ, FIJADA ANTES: el enlace por mrun debe funcionar. Entre los titulados de QF
# con anio_ing_carr_ori en 2007-2010, al menos 85% debe aparecer como entrante de primer año de QF
# en 2007-2010. Si no, el script se detiene y se consulta a Diego; no se cambia de método en
# silencio. Se reporta además cuántos entrantes tiene el grupo (baja); si son menos de 150, el
# grupo se reporta marcado como poco preciso.
#
# LECTURA PARA EL PAPER (fijada antes, 2026-09-16, acordada con Diego). Se reportan las ocho cifras
# (2 versiones x 2 grupos x 2 horizontes). Para cada horizonte, el paper da el rango (mínimo y
# máximo de las cuatro cifras) y una sola frase según dónde cae frente al shock [1.310; 1.840]:
#   (A) máximo < 1.310: la matrícula adicional atribuible no alcanza a reponer el shock en ese
#       horizonte; el marco predice que el premio de entrada persiste.
#   (B) mínimo > 1.840: la supera; el marco predice que el premio se disipa o se revierte.
#   (C) otro caso: es del orden del shock.
# Se escribe como comparación de órdenes de magnitud, no como cuenta exacta: el shock es un techo
# en jornadas completas.
#
# MODOS: --solo-lectura revisa insumos y el enlace sin calcular F(k) ni totales. --falso reemplaza
# la titulación real por una simulada al azar para verificar el código.
#
# DECLARACIÓN DE HONESTIDAD: la prueba en seco imprimió, para el chequeo de enlace, los entrantes
# por cohorte (2.851 en 2007-2010) y los titulados con ingreso en esas cohortes (1.854; enlace
# 94,9%), de los que se deduce una fracción titulada aproximada. La matrícula adicional atribuible
# (unos 1.500 en 2014-2019) ya se había mencionado. Ningún ingrediente ni regla cambió después de
# ver esas cifras. El código se verificó con titulación simulada (modo --falso) y a mano.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
MODO_FALSO <- "--falso" %in% args

QF <- "QUIMICA Y FARMACIA"
COHORTES_BASE <- 2007:2010
COHORTES_POST <- 2014:2019
K_MAX <- 14
HORIZONTE <- 2026
AJUSTE_DECRETO <- 0.147
SHOCK <- c(bajo = 1310, alto = 1840)
TITULACION_ANUAL <- 497
BAJA <- c("UNIVERSIDAD ANDRES BELLO", "UNIVERSIDAD SAN SEBASTIAN")

# --- 1. Matrícula adicional por cohorte ----------------------------------------------------
sdid <- readRDS("data/processed/scm_paso3_sdid.rds")
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")
M <- panel %>% filter(carrera == QF, anio %in% COHORTES_POST) %>% arrange(anio)
stopifnot(nrow(M) == length(COHORTES_POST))
brecha <- sdid$gap[as.character(COHORTES_POST)]
stopifnot(all(is.finite(brecha)))
adic <- tibble(cohorte = COHORTES_POST, M = M$n_matricula_nueva, brecha_base = as.numeric(brecha)) %>%
  mutate(brecha_decreto = brecha_base - if_else(cohorte %in% 2018:2019, AJUSTE_DECRETO, 0),
         dM_base = M * (1 - exp(-brecha_base)),
         dM_decreto = M * (1 - exp(-brecha_decreto)))
cat("== Insumo 1: matrícula de QF y brechas SDID, 2014-2019 ==\n")
print(as.data.frame(adic %>% select(cohorte, M, brecha_base, brecha_decreto) %>%
                      mutate(across(starts_with("brecha"), ~ round(.x, 3)))), row.names = FALSE)
cat(sprintf("ATT implícito, base: %.3f | decreto: %.3f (Sección VI: 0,239 y 0,190)\n",
            mean(adic$brecha_base), mean(adic$brecha_decreto)))

# --- 2. Entrantes de las cohortes 2007-2010 y enlace con titulados ------------------------
mat <- readRDS("data/processed/matricula_microdatos_2007_2024.rds")
ent <- mat %>%
  filter(nomb_carrera == QF, anio %in% COHORTES_BASE, !is.na(mrun), mrun != "") %>%
  arrange(anio) %>% distinct(mrun, .keep_all = TRUE) %>%
  transmute(mrun, cohorte = anio, baja = nomb_inst %in% BAJA)
tit <- readRDS("data/processed/titulados_microdatos_2007_2024.rds") %>%
  filter(grepl(QF, toupper(nomb_carrera)), !is.na(mrun), mrun != "")
cat("\n== Insumo 2: entrantes de primer año de QF por cohorte y grupo ==\n")
print(as.data.frame(ent %>% count(cohorte, baja) %>%
                      pivot_wider(names_from = baja, values_from = n, names_prefix = "baja_")), row.names = FALSE)
n_baja <- sum(ent$baja)
cat(sprintf("Entrantes del grupo de baja selectividad: %d%s\n", n_baja,
            if (n_baja < 150) "  <- MENOS DE 150: se reporta como poco preciso" else ""))

# Condición de validez: titulados con ingreso 2007-2010 que aparecen como entrantes.
tit_base <- tit %>% filter(anio_ing_carr_ori %in% COHORTES_BASE) %>% distinct(mrun)
enlace <- mean(tit_base$mrun %in% ent$mrun)
cat(sprintf("\nEnlace: %d titulados de QF con ingreso 2007-2010; %.1f%% aparecen como entrantes (umbral 85%%)\n",
            nrow(tit_base), 100 * enlace))
if (enlace < 0.85) stop("El enlace por mrun no cumple la condición de validez. Consultar a Diego.")

if (SOLO_LECTURA) {
  cat("\n*** SOLO LECTURA: insumos y enlace revisados; no se calcula F(k) ni los totales ***\n")
  quit(save = "no")
}

# --- 3. Curva de titulación F(k) ----------------------------------------------------------
primer_titulo <- tit %>% group_by(mrun) %>% summarise(anio_tit = min(anio), .groups = "drop")
base <- ent %>% left_join(primer_titulo, by = "mrun") %>% mutate(k = anio_tit - cohorte)

if (MODO_FALSO) {
  set.seed(55)
  base <- base %>% mutate(k = if_else(runif(n()) < 0.5, 5L + rpois(n(), 1.5), NA_integer_))
  cat("*** MODO FALSO: titulación reemplazada por una simulada (50%, rezago 5 + Poisson(1,5)) ***\n")
}
stopifnot(all(is.na(base$k) | base$k >= 0))

curva <- function(d) {
  tibble(k = 0:K_MAX, F = sapply(0:K_MAX, function(x) mean(!is.na(d$k) & d$k <= x)))
}
F_todas <- curva(base)
F_baja <- curva(filter(base, baja))
cat("\n== Curva de titulación F(k), cohortes 2007-2010 ==\n")
print(as.data.frame(F_todas %>% rename(F_todas = F) %>% left_join(rename(F_baja, F_baja = F), by = "k") %>%
                      mutate(across(starts_with("F_"), ~ round(.x, 3)))), row.names = FALSE)

# --- 4. Titulados adicionales -------------------------------------------------------------
titulados <- function(dM, Fk, horizonte) {
  k <- if (horizonte == "2026") pmin(HORIZONTE - adic$cohorte, K_MAX) else rep(K_MAX, nrow(adic))
  sum(dM * Fk$F[match(k, Fk$k)])
}
res <- expand_grid(version = c("base", "decreto"), grupo = c("todas", "baja"), horizonte = c("2026", "14 años")) %>%
  rowwise() %>%
  mutate(titulados_adicionales = titulados(if (version == "base") adic$dM_base else adic$dM_decreto,
                                           if (grupo == "todas") F_todas else F_baja, horizonte)) %>%
  ungroup() %>%
  mutate(pct_shock_bajo = 100 * titulados_adicionales / SHOCK["bajo"],
         pct_shock_alto = 100 * titulados_adicionales / SHOCK["alto"],
         anios_titulacion = titulados_adicionales / TITULACION_ANUAL)

cat("\n== Matrícula adicional atribuible, suma 2014-2019 ==\n")
cat(sprintf("base: %.0f | decreto: %.0f\n", sum(adic$dM_base), sum(adic$dM_decreto)))
cat("\n== Titulados adicionales (las ocho cifras) ==\n")
print(as.data.frame(res %>% mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)

cat("\n== Lectura por horizonte (regla fijada antes) ==\n")
for (h in c("2026", "14 años")) {
  r <- res %>% filter(horizonte == h)
  mn <- min(r$titulados_adicionales); mx <- max(r$titulados_adicionales)
  caso <- if (mx < SHOCK["bajo"]) "(A) no alcanza a reponer el shock" else
    if (mn > SHOCK["alto"]) "(B) supera el shock" else "(C) del orden del shock"
  cat(sprintf("Horizonte %s: rango %.0f a %.0f -> %s\n", h, mn, mx, caso))
}

if (!MODO_FALSO) {
  saveRDS(list(adicional = adic, curva_todas = F_todas, curva_baja = F_baja, resultados = res,
               enlace = enlace, n_baja = n_baja),
          "data/processed/titulados_adicionales_ecuacion2.rds")
  cat("\n[guardado] data/processed/titulados_adicionales_ecuacion2.rds\n")
}
