# ==============================================================================
# 116_cobertura_matricula_desde_2018.R
# Parte B del criterio docs/criterio_cadena_estimadores_y_cobertura.md (commit acec7dd).
#
# La cuenta de VII.F (1cc, script 107) con la matrícula fechada en 2018, el último eslabón de la cadena:
# matrícula adicional de las cohortes 2018 y 2019 con las brechas del SDID desde 2018 (1cd); las cohortes
# 2015-2017 no suman. Profesionales con las curvas de titulación del script 55, hacia 2026 y a catorce años;
# techo del shock con 10, 12 y 14 horas y parques de 2.110 y 2.952 locales; costo con el arancel de 2019;
# magnitud de 2019. Guarda: con las brechas de 2015 (script 104) reproduce 878 estudiantes y 517 a 575
# profesionales a catorce años (1cc).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})
qf <- "QUIMICA Y FARMACIA"
t55 <- readRDS("data/processed/titulados_adicionales_ecuacion2.rds")
ar19 <- readRDS("data/processed/costo_matricula_adicional.rds")$arancel_2019
M <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera == qf, anio %in% 2015:2019) |>
  arrange(anio) |> (\(d) setNames(d$n_matricula_nueva, d$anio))()
K_MAX <- 14; HOR <- 2026

cuenta <- function(cohortes, brechas) {
  adic <- tibble(cohorte = cohortes, M = M[as.character(cohortes)], brecha = brechas) |> mutate(dM = M * (1 - exp(-brecha)))
  prof <- function(Fk, horizonte) { k <- if (horizonte == "2026") pmin(HOR - adic$cohorte, K_MAX) else rep(K_MAX, nrow(adic))
    sum(adic$dM * Fk$F[match(k, Fk$k)]) }
  P <- expand_grid(grupo = c("todas", "baja"), horizonte = c("2026", "14 años")) |> rowwise() |>
    mutate(profesionales = prof(if (grupo == "todas") t55$curva_todas else t55$curva_baja, horizonte)) |> ungroup()
  techo <- expand_grid(horas = c(10, 12, 14), locales = c(2110, 2952)) |> mutate(techo = locales * (horas * 7 - 56) / 45)
  cob <- techo |> group_by(horas) |> summarise(techo_min = min(techo), techo_max = max(techo), .groups = "drop") |>
    cross_join(P |> group_by(horizonte) |> summarise(p_min = min(profesionales), p_max = max(profesionales), .groups = "drop")) |>
    mutate(cobertura_min = 100 * p_min / techo_max, cobertura_max = 100 * p_max / techo_min)
  total <- sum(adic$dM)
  costo <- c(cinco_anios = total * ar19 * 5, titula_42 = total * ar19 * (0.4244 * 5 + 0.5756 * 2),
             titula_35 = total * ar19 * (0.3478 * 5 + 0.6522 * 2)) / 1e9
  list(adic = adic, total = total, P = P, techo = techo, cob = cob, costo = costo)
}

# --- Guarda: la cuenta de 1cc con las brechas desde 2015 ------------------------------------------------
nuc <- readRDS("data/processed/matricula_desde_2015_nucleo.rds")
g <- cuenta(2015:2019, as.numeric(nuc$qf$gap[as.character(2015:2019)]))
p14 <- range(g$P$profesionales[g$P$horizonte == "14 años"])
cat(sprintf("Guarda (1cc): %.0f estudiantes; %.0f a %.0f profesionales a catorce años\n", g$total, p14[1], p14[2]))
stopifnot(round(g$total) == 878, round(p14[1]) == 517, round(p14[2]) == 575)

# --- La cuenta con la matrícula desde 2018 ---------------------------------------------------------------
p109 <- readRDS("data/processed/cadena_calendario_pool.rds")
br <- p109$E$matricula$r[[qf]]$gap[c("2018", "2019")]; att <- p109$E$matricula$ef[[qf]]
cat(sprintf("Brechas desde 2018 (1cd): 2018 %+.3f, 2019 %+.3f; efecto 2018-2019 %+.3f\n", br[1], br[2], att))
stopifnot(round(br[["2018"]], 3) == 0.272, round(br[["2019"]], 3) == 0.383)
r <- cuenta(2018:2019, as.numeric(br))
cat("\n=== Matrícula adicional por cohorte ===\n"); print(as.data.frame(r$adic |> mutate(across(c(brecha, dM), ~ round(.x, 3)))), row.names = FALSE)
cat(sprintf("Total 2018-2019: %.0f (con la fecha 2015: 878)\n", r$total))
cat("\n=== Profesionales adicionales ===\n"); print(as.data.frame(r$P |> mutate(profesionales = round(profesionales))), row.names = FALSE)
cat(sprintf("Equivalen a entre %.1f y %.1f años de la titulación anual previa (497) a catorce años\n",
            min(r$P$profesionales[r$P$horizonte == "14 años"]) / 497, max(r$P$profesionales[r$P$horizonte == "14 años"]) / 497))
cat("\n=== Techo del shock y cobertura (%) ===\n"); print(as.data.frame(r$techo |> mutate(techo = round(techo))), row.names = FALSE)
print(as.data.frame(r$cob |> mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)
alcanza <- r$cob |> filter(horizonte == "14 años") |> transmute(horas, repone = ifelse(cobertura_max >= 100, "puede reponerlo", "no alcanza"))
cat("Lectura de VII.F (a catorce años):", paste(alcanza$horas, "horas:", alcanza$repone, collapse = " | "), "\n")
cat(sprintf("\n=== Costo (arancel 2019, $%.2f millones anuales) ===\nCinco años todos: %.1f mil millones | con deserción: %.1f y %.1f\n",
            ar19 / 1e6, r$costo[1], r$costo[2], r$costo[3]))
M19 <- M[["2019"]]
mag <- data.frame(base = c("Efecto 2018-2019", "Brecha de 2019"), efecto = c(att, br[["2019"]]),
                  contrafactual = round(M19 / exp(c(att, br[["2019"]]))), brecha = round(M19 - M19 / exp(c(att, br[["2019"]]))))
cat("\n=== Magnitud de 2019 ===\n"); print(mag, row.names = FALSE)

saveRDS(c(r, list(magnitud = mag, brechas = br, efecto = att)), "data/processed/cobertura_matricula_desde_2018.rds")
cat("\n[guardado] data/processed/cobertura_matricula_desde_2018.rds\n")
