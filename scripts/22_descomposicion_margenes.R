# ==============================================================================
# 22_descomposicion_margenes.R
# DESCOMPOSICIÓN MARGEN INTENSIVO vs. EXTENSIVO de la matrícula de QF.
#
# Motivo: responde a la crítica de "¿el alza es solo apertura de programas nuevos
# (oferta) o también crecen los preexistentes?". Separa el cambio de matrícula de
# primer año de QF entre:
#   - INTENSIVO: programas (carrera×institución) que YA ofrecían QF antes de 2014.
#   - EXTENSIVO: programas que abrieron QF en 2014 o después.
#
# Granularidad: "programa" = carrera × institución (nomb_inst). El microdato no
# trae sede ni código de programa, pero para QF esto alcanza.
#
# CHEQUEO CLAVE: se imprime la matriz institución×año para detectar RENOMBRES
# (una institución que "aparece" en 2014+ podría ser una vieja recodificada, lo
# que inflaría falsamente el margen extensivo). Verificado limpio a 2019.
# ==============================================================================

library(dplyr)
library(tidyr)
library(ggplot2)

qf <- "QUIMICA Y FARMACIA"

# --- Microdatos de matrícula (ya sin datos personales, nivel institución) ------
md  <- readRDS("data/processed/matricula_microdatos_2007_2024.rds")
qfm <- md %>% filter(nomb_carrera == qf)

# --- Conteo institución × año, completado con ceros ----------------------------
inst_anio <- qfm %>% count(nomb_inst, anio, name = "n") %>%
  complete(nomb_inst, anio = full_seq(qfm$anio, 1), fill = list(n = 0))

# --- Clasificación incumbente / entrante ---------------------------------------
# incumbente = ofreció QF en algún año <= 2013 ; entrante = primer QF en 2014+
primer_anio <- inst_anio %>% filter(n > 0) %>%
  group_by(nomb_inst) %>% summarise(primer_anio = min(anio), .groups = "drop") %>%
  arrange(primer_anio)
incumbentes <- primer_anio$nomb_inst[primer_anio$primer_anio <= 2013]
entrantes   <- primer_anio$nomb_inst[primer_anio$primer_anio >= 2014]

cat("== Primer año de matrícula QF por institución ==\n")
print(as.data.frame(primer_anio), row.names = FALSE)
cat(sprintf("\nIncumbentes (QF pre-2014): %d | Entrantes (QF 2014+): %d\n",
            length(incumbentes), length(entrantes)))

# --- Chequeo de renombres: matriz institución × año (2007-2019) ----------------
mat <- inst_anio %>% filter(anio %in% 2007:2019) %>%
  pivot_wider(names_from = anio, values_from = n) %>%
  arrange(match(nomb_inst, primer_anio$nomb_inst))
cat("\n== MATRIZ QF institución × año (2007-2019) — eyeball de renombres ==\n")
print(as.data.frame(mat), row.names = FALSE)

# --- Serie por margen ----------------------------------------------------------
serie <- inst_anio %>%
  mutate(margen = if_else(nomb_inst %in% incumbentes, "intensivo", "extensivo")) %>%
  group_by(anio, margen) %>% summarise(n = sum(n), .groups = "drop") %>%
  pivot_wider(names_from = margen, values_from = n, values_fill = 0) %>%
  mutate(total = intensivo + extensivo) %>% arrange(anio)
cat("\n== Matrícula QF por margen y año ==\n")
print(as.data.frame(serie), row.names = FALSE)

# --- Descomposición del cambio desde 2013 --------------------------------------
descomponer <- function(y0, y1) {
  s0 <- serie[serie$anio == y0, ]; s1 <- serie[serie$anio == y1, ]
  d_int <- s1$intensivo - s0$intensivo
  d_ext <- s1$extensivo - s0$extensivo
  d_tot <- s1$total - s0$total
  data.frame(
    ventana        = sprintf("%d-%d", y0, y1),
    total_ini      = s0$total, total_fin = s1$total,
    crec_total_pct = round(100 * d_tot / s0$total),
    aporte_int     = d_int, share_int_pct = round(100 * d_int / d_tot),
    aporte_ext     = d_ext, share_ext_pct = round(100 * d_ext / d_tot),
    crec_incumb_pct = round(100 * d_int / s0$intensivo))
}
desc <- bind_rows(descomponer(2013, 2018), descomponer(2013, 2019))
cat("\n== DESCOMPOSICIÓN DEL ALZA (desde 2013) ==\n")
print(desc, row.names = FALSE)

# --- Figura: matrícula QF apilada por margen -----------------------------------
df_fig <- serie %>% filter(anio <= 2019) %>%
  select(anio, intensivo, extensivo) %>%
  pivot_longer(-anio, names_to = "margen", values_to = "n") %>%
  mutate(margen = factor(margen, levels = c("extensivo", "intensivo"),
                         labels = c("Extensivo (programas nuevos)",
                                    "Intensivo (programas preexistentes)")))
p <- ggplot(df_fig, aes(anio, n, fill = margen)) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_area(alpha = 0.9) +
  scale_fill_manual(values = c("Intensivo (programas preexistentes)" = "#B22222",
                               "Extensivo (programas nuevos)" = "grey70")) +
  labs(title = "Matrícula de primer año de QF por margen",
       subtitle = "El margen intensivo (programas preexistentes) aporta ~53% del alza 2013-2019",
       x = NULL, y = "Matrícula de primer año", fill = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("output/figuras/descomposicion_margenes.png", p, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/descomposicion_margenes.png\n")

# --- Guardar -------------------------------------------------------------------
saveRDS(list(serie = serie, descomposicion = desc,
             incumbentes = incumbentes, entrantes = entrantes,
             primer_anio = primer_anio),
        "data/processed/descomposicion_margenes.rds")
cat("[guardado] data/processed/descomposicion_margenes.rds\n")
