# ==============================================================================
# 96_demanda_sector_vs_mandato.R
# Contabilidad: cuánta demanda de químicos farmacéuticos crea el crecimiento del
# sector (farmacias abiertas por sobre el ritmo previo a la ley) frente a la que
# crea el mandato sobre el parque de 2014, con el mismo registro (ISP) y la misma
# fórmula de la Sección VII.A. Parte (c) del bloque del sector; punto 4 de Bordón.
#
# Criterio fijado y subido antes de correr:
# docs/criterio_demanda_sector_vs_mandato.md (commit 82d876d). Es una contabilidad
# con insumos ya publicados en el manuscrito; la cuenta aproximada (s entre 0,2 y
# 0,3) se conocía al fijar el criterio.
#
# S = auge x 56/45 (regla anterior: 8 h diarias, 7 días); M = parque 2014 x 28/45.
# s = S / (S + M) en dos escenarios de cierre (techo: todas las resoluciones; piso:
# solo las habilitadas hoy). s < 1/3 en ambos = apoya al mandato; > 2/3 = al rival.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(ggplot2)})

JORNADA <- 45; H_ANT <- 56; H_EXTRA <- 28   # 8 h x 7 días; de 8 a 12 h x 7 días
TITULACION <- 497                              # manuscrito, titulados QF 2013-2015

# --- Registro del ISP (lectura del script 40) ------------------------------------------
nb <- function(x) trimws(gsub(" ", " ", x))   # espacios no separables (U+00A0) del archivo
d <- suppressMessages(read_excel("data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx", sheet = 1, col_types = "text"))
names(d) <- nb(names(d)); d <- d |> mutate(across(everything(), nb)) |> distinct() |>
  mutate(fecha = as.Date(`Fecha Res.`, format = "%d/%m/%Y"), anio = as.integer(format(fecha, "%Y")),
         anio = ifelse(!is.na(anio) & (anio < 1900 | anio > 2026), NA_integer_, anio))
far <- d |> filter(Tipo %in% c("FARMACIA PRIVADA", "FARMACIA MUNICIPAL"), !is.na(anio))

escenario <- function(solo_habilitadas) {
  f <- if (solo_habilitadas) far |> filter(Estado == "HABILITADA") else far
  priv <- f |> filter(Tipo == "FARMACIA PRIVADA") |> count(anio) |> complete(anio = 2007:2019, fill = list(n = 0))
  muni <- f |> filter(Tipo == "FARMACIA MUNICIPAL") |> count(anio) |> complete(anio = 2007:2019, fill = list(n = 0))
  parque <- sum(f$anio <= 2014)
  ritmo  <- mean(priv$n[priv$anio %in% 2007:2013])
  priv_post <- sum(priv$n[priv$anio %in% 2014:2019]); muni_post <- sum(muni$n[muni$anio %in% 2014:2019])
  muni_pre  <- sum(muni$n[muni$anio %in% 2007:2013])
  exceso <- priv_post - 6 * ritmo
  auge <- exceso + muni_post
  S <- auge * H_ANT / JORNADA; M <- parque * H_EXTRA / JORNADA
  tibble(escenario = ifelse(solo_habilitadas, "piso (habilitadas hoy)", "techo (todas las resoluciones)"),
         parque_2014 = parque, ritmo_previo = ritmo, privadas_2014_2019 = priv_post, exceso_privadas = exceso,
         municipales_2014_2019 = muni_post, municipales_2007_2013 = muni_pre, auge = auge, S = S, M = M, s = S / (S + M),
         # secundarios
         S_bruto = (priv_post + muni_post) * H_ANT / JORNADA,
         S_previo = (sum(priv$n[priv$anio %in% 2007:2013]) + muni_pre) * H_ANT / JORNADA,
         M_completo = M + (priv_post + muni_post) * H_EXTRA / JORNADA)
}
r <- bind_rows(escenario(FALSE), escenario(TRUE))

# Guardas: el parque y el shock de la Sección VII.A
stopifnot(r$parque_2014[1] == 2952, r$parque_2014[2] == 2110)
cat(sprintf("Guarda: M techo %.0f, M piso %.0f (manuscrito: 1.840 y 1.310)\n", r$M[1], r$M[2]))
stopifnot(abs(r$M[1] - 1840) < 5, abs(r$M[2] - 1310) < 5)

cat("\n=== Primario ===\n")
print(as.data.frame(r |> select(escenario, parque_2014, ritmo_previo, privadas_2014_2019, exceso_privadas,
                                municipales_2014_2019, municipales_2007_2013, S, M, s) |>
                      mutate(across(c(ritmo_previo, exceso_privadas, S, M), ~ round(.x, 1)), s = round(s, 3))), row.names = FALSE)
lectura <- if (all(r$s < 1/3)) "APOYA AL MANDATO" else if (all(r$s > 2/3)) "APOYA AL RIVAL" else "MIXTO"
cat(sprintf("\nParte del sector: techo %.3f | piso %.3f | LECTURA: %s\n", r$s[1], r$s[2], lectura))

cat("\n=== Secundario 1: el rival sin descontar el ritmo previo ===\n")
print(as.data.frame(r |> transmute(escenario, S_bruto = round(S_bruto), s_bruto = round(S_bruto / (S_bruto + M), 3),
                                   S_aperturas_2007_2013 = round(S_previo))), row.names = FALSE)

cat("\n=== Secundario 2: M con el mandato sobre las farmacias abiertas desde 2014 ===\n")
print(as.data.frame(r |> transmute(escenario, M_completo = round(M_completo), s_con_M_completo = round(S / (S + M_completo), 3))), row.names = FALSE)

# --- Secundario 3: cobertura con titulados ---------------------------------------------
tit <- readRDS("data/processed/titulados_pool18_event_study.rds")$panel |>
  filter(carrera == "QUIMICA Y FARMACIA") |> arrange(anio)
g_tit <- mean(tit$n_titulados[tit$anio %in% 2013:2015])
cat(sprintf("\n=== Secundario 3: cobertura con titulados (QF, script 30) ===\nGuarda: promedio 2013-2015 = %.1f (manuscrito: 497)\n", g_tit))
stopifnot(abs(g_tit - TITULACION) <= 5)
print(as.data.frame(tit |> filter(anio >= 2010) |> select(anio, n_titulados)), row.names = FALSE)
cat(sprintf("Titulados acumulados 2014-2019: %d | 2014-2024: %d\n",
            sum(tit$n_titulados[tit$anio %in% 2014:2019]), sum(tit$n_titulados[tit$anio %in% 2014:2024])))
print(as.data.frame(r |> transmute(escenario, S_cohortes = round(S / TITULACION, 2), M_cohortes = round(M / TITULACION, 2),
                                   total_cohortes = round((S + M) / TITULACION, 2))), row.names = FALSE)

# --- Figura -------------------------------------------------------------------------------
fig <- r |> select(escenario, `Mandato sobre el parque de 2014` = M, `Crecimiento del sector (aperturas sobre el ritmo previo)` = S) |>
  pivot_longer(-escenario, names_to = "fuente", values_to = "puestos") |>
  mutate(escenario = factor(escenario, c("techo (todas las resoluciones)", "piso (habilitadas hoy)")))
g <- ggplot(fig, aes(puestos, escenario, fill = fuente)) + geom_col(width = 0.55) +
  geom_vline(xintercept = TITULACION * 1:4, linetype = "dotted", color = "grey55") +
  annotate("text", x = TITULACION * 1:4, y = 2.45, label = paste(1:4, c("cohorte", "cohortes", "cohortes", "cohortes")),
           size = 3, color = "grey40", hjust = -0.05) +
  scale_fill_manual(values = c("Mandato sobre el parque de 2014" = "#B22222",
                               "Crecimiento del sector (aperturas sobre el ritmo previo)" = "grey65"), name = NULL) +
  labs(x = "Puestos de químico farmacéutico a jornada completa (horas exigidas por ley)", y = NULL,
       title = "Demanda nueva de químicos farmacéuticos: mandato frente a crecimiento del sector",
       subtitle = sprintf("Parte del sector: %.0f%% (techo) y %.0f%% (piso). Líneas punteadas: cohortes anuales de titulación (%d)",
                          100 * r$s[1], 100 * r$s[2], TITULACION)) +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/demanda_sector_vs_mandato.png", g, width = 9, height = 4.2, dpi = 150)
cat("\n[figura] output/figuras/demanda_sector_vs_mandato.png\n")

saveRDS(list(resultado = r, lectura = lectura, titulados = tit), "data/processed/demanda_sector_vs_mandato.rds")
cat("[guardado] data/processed/demanda_sector_vs_mandato.rds\n")
