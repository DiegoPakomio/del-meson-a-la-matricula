# ==============================================================================
# replicacion_statspai/04_contraste_fixest.R
# sp.feols corrió con backend = "native" porque pyfixest no está instalado, y la paridad certificada de StatsPAI con
# fixest es la del backend pyfixest. Este script estima los mismos modelos con fixest::feols (0.14.2, en el renv) para
# ver si el motor nativo da lo mismo que fixest, y si la diferencia frente a plm y sandwich es solo la corrección de
# muestra pequeña. Lee solo insumos/ de esta carpeta.
# ==============================================================================

suppressMessages({library(dplyr); library(fixest)})
dir <- "replicacion_statspai"
qf <- "QUIMICA Y FARMACIA"; anios <- setdiff(2007:2019, 2017)

es <- read.csv(file.path(dir, "insumos/panel_event_study.csv"), encoding = "UTF-8")
for (a in anios) es[[paste0("d", a)]] <- as.integer(es$carrera == qf & es$anio == a)
f <- as.formula(paste("logm ~", paste0("d", anios, collapse = " + "), "| carrera + anio"))
m_iid <- feols(f, es, vcov = "iid"); m_cl <- feols(f, es, vcov = ~carrera)
D <- data.frame(termino = paste0("d", anios), coef = coef(m_iid), se_iid = se(m_iid), se_CRV1 = se(m_cl),
                r2 = r2(m_iid, "r2"), r2_within = r2(m_iid, "wr2"), n = nobs(m_iid))

E <- bind_rows(lapply(c("matricula", "postulaciones"), function(nombre) {
  p <- read.csv(file.path(dir, sprintf("insumos/panel_%s.csv", nombre)), encoding = "UTF-8") |> arrange(generica, anio_t) |>
    group_by(generica) |> mutate(d_y = l_y - dplyr::lag(l_y), d_ing = l_ing - dplyr::lag(l_ing)) |> ungroup()
  fe <- feols(l_y ~ l_ing | generica + anio_t, p, vcov = ~generica)
  fd <- feols(d_y ~ d_ing | anio_t, p |> filter(!is.na(d_y)), vcov = ~generica)
  data.frame(estimacion = paste(nombre, c("efectos fijos", "primeras diferencias")),
             coef = c(coef(fe)[["l_ing"]], coef(fd)[["d_ing"]]), se_CRV1 = c(se(fe)[["l_ing"]], se(fd)[["d_ing"]]),
             r2 = c(r2(fe, "r2"), r2(fd, "r2")), n = c(nobs(fe), nobs(fd)))
}))
write.csv(D, file.path(dir, "resultados/D_event_study_fixest_R.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(E, file.path(dir, "resultados/E_elasticidades_fixest_R.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(D, digits = 10); print(E, digits = 10)
