# ==============================================================================
# 73_aleatorizacion_fe_univ_anio.R
# Inferencia por aleatorización para la especificación de universidad por año.
#
# POR QUÉ: el referato simulado del 2026-09-20 (tercera corrida, R1.3) objeta que el
# resumen del paper afirma que el efecto se mantiene "al comparar con las demás carreras de
# cada universidad", y que esa estimación (+14,5% y +17,0%, script 39) se reporta sin
# ninguna medida de incertidumbre. La objeción es correcta: el script 39 entrega errores
# agrupados, pero con una sola carrera tratada esos errores no tienen cobertura, igual que
# en el SDID. Lo que corresponde es el mismo tipo de inferencia que usa el resto del paper,
# reasignar la etiqueta de tratada.
#
# QUÉ HACE: repite la especificación B del script 39 (efectos fijos de programa y de
# universidad por año, sobre los universidad-años que contienen un programa de la carrera
# tratada) tratando por turno a cada una de las dieciocho carreras del pool, y ubica a
# Química y Farmacia en esa distribución.
#
# ESTADÍSTICO: el promedio de los coeficientes de 2014 a 2019 de la carrera tratada.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CALCULAR (2026-09-20). La métrica primaria es el
# valor absoluto del promedio, a dos colas, la misma que el paper usa como primaria en el
# placebo del SDID. Con dieciocho unidades:
#   - SE DISTINGUE si QF queda en el rango 1 o 2 de 18 (p <= 0,111);
#   - NO SE DISTINGUE si queda en el rango 7 o más abajo (p >= 0,389);
#   - INTERMEDIO entre medio, y el texto lo dice así.
# Se reporta además el rango a una cola (promedio positivo) y el promedio de cada carrera.
# El veredicto no cambia el ATT del paper: califica cuánto pesa esta robustez.
#
# MODO: --rapido corre solo QF y tres carreras, para verificar la tubería.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr)})

args <- commandArgs(trailingOnly = TRUE)
RAPIDO <- "--rapido" %in% args

QF <- "QUIMICA Y FARMACIA"
BASE <- 2013
ANIOS <- 2007:2019
POST <- 2014:2019

pp0 <- readRDS("data/processed/panel_matricula_programa_pool18.rds") %>%
  mutate(carrera = unname(carrera)) %>%
  filter(anio %in% ANIOS) %>%
  mutate(programa = paste(carrera, cod_inst, sep = "@"),
         uxa = paste(cod_inst, anio, sep = "@"),
         y = log(n_matricula_nueva))

carreras <- sort(unique(pp0$carrera))
if (RAPIDO) carreras <- c(QF, setdiff(carreras, QF)[1:3])
cat("Carreras a estimar:", length(carreras), "\n")

estimar <- function(tratada) {
  d <- pp0 %>% mutate(es = as.integer(carrera == tratada))
  uxa_con <- unique(d$uxa[d$es == 1])
  d <- d %>% filter(uxa %in% uxa_con)
  dn <- paste0("d", setdiff(ANIOS, BASE))
  for (a in setdiff(ANIOS, BASE)) d[[paste0("d", a)]] <- d$es * (d$anio == a)
  # un año sin variación (la carrera no está ese año en la muestra) da columna nula
  usar <- dn[vapply(dn, function(k) sum(d[[k]]) > 0, TRUE)]
  f <- as.formula(paste("y ~", paste(usar, collapse = " + "), "+ factor(programa) + factor(uxa)"))
  m <- lm(f, data = d)
  b <- coef(m)[usar]
  post <- b[paste0("d", POST)[paste0("d", POST) %in% usar]]
  tibble(carrera = tratada, prom_post = mean(post, na.rm = TRUE),
         n_obs = nobs(m), n_prog = n_distinct(d$programa), n_anios_post = length(post))
}

res <- map_dfr(carreras, function(cc) { cat("  ", cc, "\n"); estimar(cc) })
res <- res %>% mutate(rango_abs = rank(-abs(prom_post), ties.method = "min"),
                      rango_pos = rank(-prom_post, ties.method = "min")) %>%
  arrange(desc(abs(prom_post)))

cat("\n=== Promedio de los coeficientes 2014-2019 por carrera tratada ===\n")
print(as.data.frame(res %>% transmute(carrera, prom_post = round(prom_post, 4),
                                      pct = round(100 * (exp(prom_post) - 1), 1),
                                      rango_abs, rango_pos, n_obs, n_prog)), row.names = FALSE)

q <- res %>% filter(carrera == QF)
n <- nrow(res)
veredicto <- if (q$rango_abs <= 2) "SE DISTINGUE" else if (q$rango_abs >= 7) "NO SE DISTINGUE" else "INTERMEDIO"
cat(sprintf("\nQF: promedio %+.4f (%+.1f%%), rango %d de %d por valor absoluto (p = %.3f) y %d a una cola (p = %.3f)\n",
            q$prom_post, 100 * (exp(q$prom_post) - 1), q$rango_abs, n, q$rango_abs / n,
            q$rango_pos, q$rango_pos / n))
cat("VEREDICTO (criterio fijado antes):", veredicto, "\n")

if (!RAPIDO) {
  saveRDS(list(resultados = res, qf = q, veredicto = veredicto),
          "data/processed/aleatorizacion_fe_univ_anio.rds")
  cat("\nGuardado data/processed/aleatorizacion_fe_univ_anio.rds\n")
}
