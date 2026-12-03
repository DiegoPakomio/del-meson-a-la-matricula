# ==============================================================================
# 80_placebo_universo_carreras.R
# Inferencia placebo del SDID de matrícula sobre el UNIVERSO de carreras genéricas del
# sistema, en vez de las 17 donantes. La estimación de QF no cambia (+0,239 con el pool
# congelado de 17); cambia la distribución de referencia contra la que se la compara.
# Responde a la debilidad de fondo del paper: con 18 unidades el p placebo tiene piso en
# 1/18 = 0,056 y QF queda segunda (p = 0,111). Precedente: Abadie, Diamond y Hainmueller
# (2010), placebo sobre 38 estados; Abadie (2021) separa el pool de estimación (unidades
# comparables) de la lectura inferencial. Consulta 23.
#
# CRITERIO FIJADO ANTES DE CORRER (2026-09-30). Este encabezado se commitea sin código.
# Lo único mirado antes es la ESTRUCTURA del universo (nombres de las carreras genéricas y
# su tamaño mínimo), anotada abajo. Ningún ATT de las carreras nuevas se ha calculado. El
# código no puede cambiar nada de lo que sigue; si algo resulta inaplicable, se documenta
# como desviación con fecha.
#
# Advertencia que se declara de antemano: ampliar la distribución de referencia después de
# haber visto p = 0,111 se puede leer como búsqueda de especificación. Por eso (1) el
# universo se define por una regla mecánica y no por elección de carreras, (2) el resultado
# se reporta cualquiera sea, con la misma prominencia que el del pool de 18, y (3) el
# resultado del pool de 18 no se retira del paper.
#
# ------------------------------------------------------------------------------
# 0. LO QUE SE SABE DEL UNIVERSO ANTES DE FIJAR EL CRITERIO (diagnóstico 2026-09-30)
# ------------------------------------------------------------------------------
#   Fuente: microdatos de matrícula del MINEDUC 2007-2019 (data/raw/mineduc), columna
#   "area_carrera_generica" (clasificación del propio ministerio). Filtros idénticos al panel
#   del paper (script 10): nivel_global "Pregrado"; nivel_carrera_1 "Profesional Con
#   Licenciatura" o "Profesional Sin Licenciatura"; primer año (anio_ing_carr_ori = año);
#   todos los tipos de institución.
#   - 163 carreras genéricas; 102 con al menos 100 matriculados de primer año en CADA año
#     2007-2019; 117 con al menos 50; 84 con al menos 200.
#   - La serie genérica de "Química y Farmacia" es IDÉNTICA a la del panel del paper en los
#     13 años (687 ... 1.539). Las de los donantes difieren del mapeo manual de glosas del
#     paper entre 6% (Enfermería) y 23% (Ingeniería en Construcción).
#
# ------------------------------------------------------------------------------
# 1. UNIVERSO DE PLACEBOS (regla mecánica)
# ------------------------------------------------------------------------------
#   Entran las carreras genéricas con al menos 100 matriculados de primer año en cada año
#   2007-2019, con los filtros de arriba, MENOS:
#   (a) Química y Farmacia (la tratada).
#   (b) Educación, con shock propio (Ley 20.903 de carrera docente, 2016, que fijó
#       requisitos de ingreso a las pedagogías): toda genérica que empieza con "Pedagogía",
#       "Programas de Formación Pedagógica" y "Otros Profesionales de Educación".
#       Psicopedagogía NO se excluye (no es pedagogía ni está en esa ley).
#   (c) Sustitutos cercanos de QF, por riesgo de contagio (postulantes que se mueven entre
#       ellas): Bioquímica; "Química, Licenciado en Química"; Analista Químico; Ingeniería
#       Civil Química; Ingeniería en Química; Ingeniería Civil Bioquímica.
#   (d) Categorías residuales o de ingreso común, cuya composición cambia por
#       reclasificación: "Ingeniería Civil, plan común y licenciatura en Ciencias de la
#       Ingeniería", "Otras Ingenierías", "Otras Ingenierías Civiles", "Otros Profesionales
#       de Tecnología", "Otros Profesionales de Ciencias Sociales".
#   Las 17 donantes del paper entran al universo con SU serie del panel del paper (mapeo
#   manual de glosas, igual que en el script 19), no con la genérica, para que su placebo
#   sea idéntico al ya reportado. Correspondencia por nombre: Medicina, Odontología,
#   Derecho, Ingeniería Comercial, Ingeniería Civil Industrial, Fonoaudiología, Terapia
#   Ocupacional, Medicina Veterinaria, Arquitectura, Enfermería, Kinesiología, Nutrición y
#   Dietética, Tecnología Médica, Obstetricia y Puericultura, Psicología, Contador Auditor,
#   Ingeniería en Construcción. Su versión genérica no se usa (sería un duplicado).
#   Tamaño esperado con esta regla: unas 80 carreras placebo más QF. El script imprime la
#   lista completa y el número exacto.
#
# ------------------------------------------------------------------------------
# 2. ESTIMACIÓN (igual al script 19)
# ------------------------------------------------------------------------------
#   Resultado: log de la matrícula de primer año. synthdid::synthdid_estimate con sus
#   opciones por defecto; tratamiento desde 2014; ventana primaria 2007-2019 (post
#   2014-2019); secundaria c(2007:2013, 2016:2019) (post 2016-2019), como en el paper.
#   PRIMARIO (A1): QF se estima con las 17 donantes (ATT = 0,239). Cada carrera placebo se
#   estima como tratada con el mismo pool de 17 donantes, sacando a la propia carrera si es
#   una de ellas (16 donantes en ese caso). QF nunca dona.
#   SECUNDARIO (A2): QF y cada placebo se estiman con TODO el universo como donantes (menos
#   la tratada y menos QF). Cambia el ATT de QF; se reporta al lado.
#
# ------------------------------------------------------------------------------
# 3. ESTADÍSTICOS Y p
# ------------------------------------------------------------------------------
#   PRIMARIO: |ATT|, dos colas, igual que el paper. p = rango de QF / número de unidades
#   (QF + placebos), con empates contados en contra de QF.
#   Secundarios, todos reportados:
#   - Cociente de RMSPE post/pre (Abadie et al., 2010).
#   - Una cola positiva.
#   - Exclusión por mal ajuste previo, como Abadie et al. (2010): se repite el primario
#     dejando fuera los placebos con MSPE previo mayor que 20, 5 y 2 veces el de QF.
#   - Umbral de tamaño 50 y 200 en lugar de 100.
#   - Ajuste por tamaño (inspirado en Ferman y Pinto, 2019): se regresa log(ATT^2) de los
#     placebos sobre log de su matrícula media 2007-2013; cada ATT, el de QF incluido, se
#     divide por la desviación predicha para su tamaño, y se rankea el valor absoluto.
#   - Intervalo a la Conley y Taber (2011): [ATT_QF − q97,5; ATT_QF − q2,5] de la
#     distribución de ATT placebo del primario, y el análogo al 90%.
#   Se reporta además la lista de carreras que quedan por encima de QF, con su ATT.
#
# ------------------------------------------------------------------------------
# 4. LECTURA (fijada ahora)
# ------------------------------------------------------------------------------
#   p primario <= 0,05: el +27% se distingue del movimiento del sistema de carreras.
#   0,05 < p <= 0,10: sugestivo, con una distribución de referencia cinco veces más fina.
#   p > 0,10: no se distingue del movimiento del sistema. Se reporta y el paper lo dice.
#   En los tres casos el resultado entra al paper junto al del pool de 18, que no se retira.
#   Las secundarias se reportan todas y ninguna reemplaza al primario.
#
# ------------------------------------------------------------------------------
# 5. GUARDAS (el script se detiene si no se cumplen)
# ------------------------------------------------------------------------------
#   - ATT de QF con el pool de 17 = 0,2387 (a 4 decimales).
#   - Placebo del pool de 18 reproducido: QF en rango 2 de 18 por |ATT| (p = 0,111).
#   - Serie genérica de QF idéntica a la del panel en 2007-2019.
#   - Ninguna carrera del universo con matrícula cero en 2007-2019 (el umbral lo asegura).
# ==============================================================================

# Código escrito el 2026-09-30, en el commit siguiente al del criterio (177be96).

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

anios_prim <- 2007:2019
anios_sec  <- c(2007:2013, 2016:2019)
ventanas   <- list(prim = anios_prim, sec = anios_sec)

# ------------------------------------------------------------------------------
# 1. Matrícula de primer año por carrera genérica, con los filtros del script 10
# ------------------------------------------------------------------------------
cache_gen <- "data/processed/matricula_genericas_2007_2019.rds"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
cols <- c("cat_periodo", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1",
          "area_carrera_generica")

leer_anio <- function(y) {
  f <- list.files("data/raw/mineduc",
                  pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN\\.csv$"),
                  full.names = TRUE)
  stopifnot(length(f) == 1)
  hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
  stopifnot(all(cols %in% hdr))
  d <- read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"),
                 encoding = "UTF-8", check.names = FALSE)
  stopifnot(all(as.integer(d$cat_periodo) == y))
  d %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos,
           as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) %>%
    count(generica = area_carrera_generica, name = "n") %>%
    mutate(anio = y)
}

if (file.exists(cache_gen)) {
  gen <- readRDS(cache_gen)
} else {
  gen <- bind_rows(lapply(anios_prim, function(y) { cat("leyendo", y, "\n"); leer_anio(y) }))
  saveRDS(gen, cache_gen)
}
gen <- gen %>% complete(generica, anio = anios_prim, fill = list(n = 0L))
min_gen <- gen %>% group_by(generica) %>% summarise(min_n = min(n), .groups = "drop")
cat(sprintf("Carreras genéricas: %d\n", nrow(min_gen)))

# ------------------------------------------------------------------------------
# 2. Universo por regla (sección 1 del criterio)
# ------------------------------------------------------------------------------
generica_qf <- "Química y Farmacia"
excl_educ   <- c("Programas de Formación Pedagógica", "Otros Profesionales de Educación")
excl_sust   <- c("Bioquímica", "Química, Licenciado en Química", "Analista Químico",
                 "Ingeniería Civil Química", "Ingeniería en Química", "Ingeniería Civil Bioquímica")
excl_resid  <- c("Ingeniería Civil, plan común y licenciatura en Ciencias de la Ingeniería",
                 "Otras Ingenierías", "Otras Ingenierías Civiles",
                 "Otros Profesionales de Tecnología", "Otros Profesionales de Ciencias Sociales")
donantes_gen <- c(
  "Medicina" = "MEDICINA", "Odontología" = "ODONTOLOGIA", "Derecho" = "DERECHO",
  "Ingeniería Comercial" = "INGENIERIA COMERCIAL",
  "Ingeniería Civil Industrial" = "INGENIERIA CIVIL INDUSTRIAL",
  "Fonoaudiología" = "FONOAUDIOLOGIA", "Terapia Ocupacional" = "TERAPIA OCUPACIONAL",
  "Medicina Veterinaria" = "MEDICINA VETERINARIA", "Arquitectura" = "ARQUITECTURA",
  "Enfermería" = "ENFERMERIA", "Kinesiología" = "KINESIOLOGIA",
  "Nutrición y Dietética" = "NUTRICION Y DIETETICA", "Tecnología Médica" = "TECNOLOGIA MEDICA",
  "Obstetricia y Puericultura" = "OBSTETRICIA Y PUERICULTURA", "Psicología" = "PSICOLOGIA",
  "Contador Auditor" = "CONTADOR AUDITOR", "Ingeniería en Construcción" = "INGENIERIA EN CONSTRUCCION")

# Todo nombre del criterio debe existir tal cual en la clasificación del MINEDUC
nombres_criterio <- c(generica_qf, excl_educ, excl_sust, excl_resid, names(donantes_gen))
faltan <- setdiff(nombres_criterio, min_gen$generica)
if (length(faltan) > 0) stop("Nombres del criterio ausentes en los datos: ", paste(faltan, collapse = "; "))
# Las 17 donantes superan el umbral más exigente (200), así que están en los tres universos
stopifnot(all(min_gen$min_n[match(names(donantes_gen), min_gen$generica)] >= 200))

universo <- function(umbral) {
  g <- min_gen$generica[min_gen$min_n >= umbral]
  motivo <- case_when(
    g == generica_qf ~ "(a) tratada",
    startsWith(g, "Pedagogía") | g %in% excl_educ ~ "(b) educación",
    g %in% excl_sust ~ "(c) sustituto de QF",
    g %in% excl_resid ~ "(d) residual",
    g %in% names(donantes_gen) ~ "donante (serie del panel)",
    TRUE ~ "nueva")
  list(umbral = umbral, tabla = tibble(generica = g, motivo = motivo),
       nuevas = sort(g[motivo == "nueva"]))
}
U <- list(u100 = universo(100), u50 = universo(50), u200 = universo(200))

cat("\n=== Universo primario (umbral 100) ===\n")
print(count(U$u100$tabla, motivo))
cat("\nExcluidas:\n")
with(filter(U$u100$tabla, !motivo %in% c("nueva", "donante (serie del panel)")),
     writeLines(sprintf("  %-22s %s", motivo, generica)))
cat("\nNuevas (umbral 100):\n"); writeLines(paste0("  ", U$u100$nuevas))

# ------------------------------------------------------------------------------
# 3. Panel combinado: QF y 17 donantes con la serie del paper; nuevas con la genérica
# ------------------------------------------------------------------------------
qf <- "QUIMICA Y FARMACIA"
controles <- unname(donantes_gen)
panel_paper <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  filter(carrera %in% c(qf, controles), anio %in% anios_prim) %>%
  transmute(carrera = unname(carrera), anio, n_matricula_nueva)
stopifnot(n_distinct(panel_paper$carrera) == 18, nrow(panel_paper) == 18 * 13)

# Guarda: serie genérica de QF idéntica a la del panel
qf_gen <- gen %>% filter(generica == generica_qf) %>% arrange(anio) %>% pull(n)
qf_pan <- panel_paper %>% filter(carrera == qf) %>% arrange(anio) %>% pull(n_matricula_nueva)
if (!identical(as.numeric(qf_gen), as.numeric(qf_pan))) stop("GUARDA: la serie genérica de QF difiere del panel")
cat("\nGUARDA OK: serie genérica de QF idéntica al panel 2007-2019.\n")

panel_u <- bind_rows(
  panel_paper,
  gen %>% filter(generica %in% U$u50$nuevas) %>%
    transmute(carrera = generica, anio, n_matricula_nueva = n))
if (any(panel_u$n_matricula_nueva <= 0)) stop("GUARDA: hay matrícula cero en el universo")
cat("GUARDA OK: ninguna carrera del universo con matrícula cero.\n")

tamano <- panel_u %>% filter(anio <= 2013) %>% group_by(carrera) %>%
  summarise(media_pre = mean(n_matricula_nueva), .groups = "drop")

# ------------------------------------------------------------------------------
# 4. SDID (funciones idénticas al script 19)
# ------------------------------------------------------------------------------
sdid_gap <- function(est, S) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; Ntot <- nrow(Y)
  ctrl <- 1:N0; trt <- Ntot
  sc <- as.numeric(om %*% Y[ctrl, , drop = FALSE])
  offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
  gap <- Y[trt, ] - (sc + offset)
  yr <- as.integer(colnames(Y)); names(gap) <- yr
  list(gap = gap,
       pre_rmspe  = sqrt(mean(gap[yr <= 2013]^2)),
       post_rmspe = sqrt(mean(gap[yr >= 2014]^2)))
}

fit_att <- function(anios, treated, donors) {
  df <- panel_u %>%
    filter(carrera %in% c(treated, donors), anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == treated & anio >= 2014))
  stopifnot(all(is.finite(df$logm)), n_distinct(df$carrera) == length(donors) + 1)
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  g <- sdid_gap(est, S)
  list(att = as.numeric(est), ratio = g$post_rmspe / g$pre_rmspe,
       pre_mspe = g$pre_rmspe^2, gap = g$gap)
}

# A1: QF con las 17 donantes; cada placebo con las 17 menos sí misma. Se estima sobre el
# universo de umbral 50, que contiene a los de 100 y 200 (el ATT de cada carrera no depende
# del umbral en A1, porque el pool de donantes es siempre el mismo).
unidades_a1 <- c(controles, U$u50$nuevas)
A1 <- lapply(names(ventanas), function(v) {
  anios <- ventanas[[v]]
  cat(sprintf("\nA1, ventana %s: %d placebos...\n", v, length(unidades_a1)))
  qf_fit <- fit_att(anios, qf, controles)
  pl <- lapply(unidades_a1, function(u) fit_att(anios, u, setdiff(controles, u)))
  names(pl) <- unidades_a1
  list(qf = qf_fit, pl = pl)
})
names(A1) <- names(ventanas)

# Guarda: ATT de QF con el pool de 17
if (round(A1$prim$qf$att, 4) != 0.2387) stop(sprintf("GUARDA: ATT de QF = %.4f, no 0,2387", A1$prim$qf$att))
cat(sprintf("\nGUARDA OK: ATT de QF con el pool de 17 = %.4f.\n", A1$prim$qf$att))

# Guarda: el placebo del pool de 18 se reproduce (rango 2 de 18)
att_ctrl <- sapply(A1$prim$pl[controles], `[[`, "att")
r18 <- 1 + sum(abs(att_ctrl) >= abs(A1$prim$qf$att))
if (r18 != 2) stop(sprintf("GUARDA: rango en el pool de 18 = %d, no 2", r18))
cat(sprintf("GUARDA OK: placebo del pool de 18 reproducido, rango %d de 18 (p = %.3f).\n", r18, r18 / 18))

# A2: todo el universo de umbral 100 como donantes (sin QF)
unidades_a2 <- c(controles, U$u100$nuevas)
A2 <- lapply(names(ventanas), function(v) {
  anios <- ventanas[[v]]
  cat(sprintf("\nA2, ventana %s: %d placebos con %d donantes cada uno...\n", v,
              length(unidades_a2), length(unidades_a2) - 1))
  qf_fit <- fit_att(anios, qf, unidades_a2)
  pl <- lapply(unidades_a2, function(u) fit_att(anios, u, setdiff(unidades_a2, u)))
  names(pl) <- unidades_a2
  list(qf = qf_fit, pl = pl)
})
names(A2) <- names(ventanas)

# ------------------------------------------------------------------------------
# 5. Estadísticos (sección 3 del criterio)
# ------------------------------------------------------------------------------
# Rango con empates en contra de QF; p = rango / (1 + placebos)
rango <- function(s_qf, s_pl) 1 + sum(s_pl >= s_qf)
resumen_rangos <- function(qf_fit, pl, etiqueta) {
  att <- sapply(pl, `[[`, "att"); ratio <- sapply(pl, `[[`, "ratio")
  n <- length(pl) + 1
  r_abs <- rango(abs(qf_fit$att), abs(att))
  r_pos <- rango(qf_fit$att, att)
  r_rat <- rango(qf_fit$ratio, ratio)
  tibble(variante = etiqueta, att_qf = qf_fit$att, n_unidades = n,
         rango_abs = r_abs, p_abs = r_abs / n,
         rango_pos = r_pos, p_pos = r_pos / n,
         rango_ratio = r_rat, p_ratio = r_rat / n)
}

en_u100 <- c(controles, U$u100$nuevas)
filas <- list()
for (v in names(ventanas)) {
  a1 <- A1[[v]]
  for (u in names(U)) {
    en_u <- c(controles, U[[u]]$nuevas)
    filas[[length(filas) + 1]] <- resumen_rangos(a1$qf, a1$pl[en_u],
      sprintf("A1 umbral %d, ventana %s", U[[u]]$umbral, v))
  }
  # Exclusión por mal ajuste previo (Abadie et al., 2010), sobre el universo primario
  for (k in c(20, 5, 2)) {
    keep <- en_u100[sapply(a1$pl[en_u100], `[[`, "pre_mspe") <= k * a1$qf$pre_mspe]
    filas[[length(filas) + 1]] <- resumen_rangos(a1$qf, a1$pl[keep],
      sprintf("A1 umbral 100, MSPE previo <= %dx QF, ventana %s", k, v))
  }
  filas[[length(filas) + 1]] <- resumen_rangos(A2[[v]]$qf, A2[[v]]$pl,
    sprintf("A2 universo como donantes, ventana %s", v))
}
tab_rangos <- bind_rows(filas)

# Ajuste por tamaño (A1, universo primario)
ajuste_tamano <- function(v) {
  d <- tibble(carrera = c(qf, en_u100),
              att = c(A1[[v]]$qf$att, sapply(A1[[v]]$pl[en_u100], `[[`, "att"))) %>%
    left_join(tamano, by = "carrera")
  m <- lm(log(att^2) ~ log(media_pre), data = d[-1, ])
  d$z <- d$att / exp(predict(m, newdata = d) / 2)
  r <- rango(abs(d$z[1]), abs(d$z[-1]))
  list(pendiente = unname(coef(m)[2]), ee = summary(m)$coef[2, 2],
       rango = r, n = nrow(d), p = r / nrow(d), datos = d)
}
AT <- lapply(names(ventanas), ajuste_tamano); names(AT) <- names(ventanas)

# Intervalo a la Conley-Taber (A1, universo primario)
conley_taber <- function(v) {
  att_pl <- sapply(A1[[v]]$pl[en_u100], `[[`, "att"); a <- A1[[v]]$qf$att
  q <- quantile(att_pl, c(0.025, 0.975, 0.05, 0.95), names = FALSE)
  c(ic95_inf = a - q[2], ic95_sup = a - q[1], ic90_inf = a - q[4], ic90_sup = a - q[3])
}
CT <- lapply(names(ventanas), conley_taber); names(CT) <- names(ventanas)

# ------------------------------------------------------------------------------
# 6. Reporte
# ------------------------------------------------------------------------------
pct <- function(x) (exp(x) - 1) * 100
lectura <- function(p) if (p <= 0.05) "se distingue del movimiento del sistema" else
  if (p <= 0.10) "sugestivo" else "no se distingue del movimiento del sistema"

prim <- tab_rangos %>% filter(variante == "A1 umbral 100, ventana prim")
cat("\n==================== RESULTADO PRIMARIO ====================\n")
cat(sprintf("ATT de QF (pool de 17, 2014-2019) = %+.4f (%+.1f%%)\n", prim$att_qf, pct(prim$att_qf)))
cat(sprintf("Rango por |ATT|: %d de %d  ->  p = %.3f  ->  %s\n",
            prim$rango_abs, prim$n_unidades, prim$p_abs, lectura(prim$p_abs)))

cat("\n==================== TODAS LAS VARIANTES ====================\n")
print(as.data.frame(tab_rangos %>% mutate(across(c(att_qf, p_abs, p_pos, p_ratio), ~ round(.x, 3)))),
      row.names = FALSE)

for (v in names(ventanas)) {
  cat(sprintf("\nAjuste por tamaño, ventana %s: pendiente de log(ATT^2) sobre log(tamaño) = %.3f (ee %.3f); rango %d de %d, p = %.3f\n",
              v, AT[[v]]$pendiente, AT[[v]]$ee, AT[[v]]$rango, AT[[v]]$n, AT[[v]]$p))
  cat(sprintf("Conley-Taber, ventana %s: IC95 [%+.3f; %+.3f]  IC90 [%+.3f; %+.3f]\n",
              v, CT[[v]]["ic95_inf"], CT[[v]]["ic95_sup"], CT[[v]]["ic90_inf"], CT[[v]]["ic90_sup"]))
}

lista_arriba <- function(v) {
  a1 <- A1[[v]]
  tibble(carrera = en_u100, att = sapply(a1$pl[en_u100], `[[`, "att"),
         pre_mspe_rel = sapply(a1$pl[en_u100], `[[`, "pre_mspe") / a1$qf$pre_mspe,
         donante = en_u100 %in% controles) %>%
    filter(abs(att) >= abs(a1$qf$att)) %>% arrange(desc(abs(att))) %>%
    left_join(tamano, by = "carrera")
}
for (v in names(ventanas)) {
  cat(sprintf("\nCarreras con |ATT| >= QF (%.3f), ventana %s:\n", A1[[v]]$qf$att, v))
  print(as.data.frame(lista_arriba(v) %>%
          mutate(pct = round(pct(att), 1), att = round(att, 3),
                 pre_mspe_rel = round(pre_mspe_rel, 1), media_pre = round(media_pre))),
        row.names = FALSE)
}

# ------------------------------------------------------------------------------
# 7. Figuras y guardado
# ------------------------------------------------------------------------------
d_att <- tibble(carrera = c(qf, en_u100),
                att = c(A1$prim$qf$att, sapply(A1$prim$pl[en_u100], `[[`, "att")),
                tipo = c("Química y Farmacia",
                         ifelse(en_u100 %in% controles, "Donante del paper", "Resto del universo"))) %>%
  arrange(att) %>% mutate(orden = row_number())
fig_att <- ggplot(d_att, aes(orden, att, fill = tipo)) +
  geom_col(width = 0.85) +
  geom_hline(yintercept = 0, color = "grey40") +
  scale_fill_manual(values = c("Química y Farmacia" = "#B22222", "Donante del paper" = "grey45",
                               "Resto del universo" = "grey75"), name = NULL) +
  labs(title = "ATT placebo de cada carrera tratada en 2014, con el pool de 17 donantes",
       subtitle = sprintf("SDID, log de la matrícula de primer año, 2007-2019. QF: rango %d de %d por |ATT| (p = %.3f)",
                          prim$rango_abs, prim$n_unidades, prim$p_abs),
       x = "Carreras ordenadas por ATT", y = "ATT (log-puntos)") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_blank(), panel.grid.major.x = element_blank(),
        legend.position = "bottom")
ggsave("output/figuras/placebo_universo_carreras_att.png", fig_att, width = 8, height = 4.8, dpi = 150)

d_gap <- bind_rows(lapply(c(qf, en_u100), function(u) {
  f <- if (u == qf) A1$prim$qf else A1$prim$pl[[u]]
  tibble(carrera = u, anio = as.integer(names(f$gap)), gap = as.numeric(f$gap))
})) %>% mutate(es_qf = carrera == qf)
fig_gap <- ggplot() +
  geom_hline(yintercept = 0, color = "grey60") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_line(data = filter(d_gap, !es_qf), aes(anio, gap, group = carrera),
            color = "grey70", linewidth = 0.35) +
  geom_line(data = filter(d_gap, es_qf), aes(anio, gap), color = "#B22222", linewidth = 1.1) +
  labs(title = "Brecha entre cada carrera y su contrafactual SDID",
       subtitle = sprintf("QF en rojo; %d carreras placebo en gris, cada una tratada en 2014 con el pool de 17",
                          length(en_u100)),
       x = NULL, y = "Brecha (log-puntos)") +
  theme_minimal(base_size = 11)
ggsave("output/figuras/placebo_universo_carreras_brechas.png", fig_gap, width = 8, height = 4.8, dpi = 150)
cat("\n[figuras] output/figuras/placebo_universo_carreras_{att,brechas}.png\n")

saveRDS(list(universos = U, tamano = tamano, A1 = A1, A2 = A2, tab_rangos = tab_rangos,
             ajuste_tamano = AT, conley_taber = CT,
             arriba = lapply(setNames(names(ventanas), names(ventanas)), lista_arriba)),
        "data/processed/placebo_universo_carreras.rds")
cat("[guardado] data/processed/placebo_universo_carreras.rds\n")
