# ==============================================================================
# 61_google_trends_interes_carrera.R
# ¿Sube el interés público por estudiar Química y Farmacia justo después de la ley, antes de
# cualquier estadística oficial de mejora?
#
# POR QUÉ: el eslabón más débil de la cadena es el paso del retorno a los postulantes. La
# primera preferencia sube en las admisiones 2015 y 2016, antes de que se publicara ninguna
# estadística oficial de mejora (empleabilidad en diciembre de 2016, ingreso en noviembre de
# 2017). El paper atribuye esa primera fase a señales del mercado laboral "que estos datos no
# registran". Google Trends es una medida de interés que no depende del sistema de admisión
# (cupos, universidades que entran al DEMRE, puntajes) y que se observa mes a mes.
#
# QUÉ PUEDE MOSTRAR Y QUÉ NO: puede mostrar que el interés por la carrera se movió en el primer
# año después de la ley, antes de las estadísticas oficiales, y más que en carreras
# comparables. NO puede mostrar el motivo (sueldo, empleabilidad, noticias de la ley): una
# búsqueda no dice por qué se hizo. Tampoco son postulaciones: busca cualquiera.
#
# DATOS (script 60, data/raw/google_trends/): interés de búsqueda mensual en Chile, enero de
# 2009 a diciembre de 2019, cada término en su propia consulta. Google expresa cada serie
# como fracción de todas las búsquedas de Chile en ese mes, escalada a 100 en su máximo. Como
# el cambio se mide en logaritmo dentro de cada término, la escala de cada consulta se
# cancela.
#
# AÑO DE ADMISIÓN: el mes m del año y pertenece a la admisión y+1 si m >= febrero, y a la
# admisión y si m = enero. Así la admisión t reúne los doce meses de febrero de t-1 a enero
# de t, que es cuando se decide postular a t. La ley se publicó el 14 de febrero de 2014: la
# admisión 2014 (febrero 2013 a enero 2014) es entera anterior, y la admisión 2015 (febrero
# 2014 a enero 2015) es el primer año posterior.
#
# MEDIDA, para cada término: S(t) = promedio mensual del año de admisión t, y
#   cambio      = log( promedio S(2015, 2016) / promedio S(2012, 2013, 2014) )
#   cambio_pre  = log( promedio S(2012, 2013, 2014) / promedio S(2010, 2011) )
# Los puntos medios (2010,5; 2013; 2015,5) quedan a igual distancia, así que los dos cambios
# son comparables como ritmos. 2012-2014 es el piso de demanda que usa el paper; 2015-2016
# es la fase 1, anterior a toda estadística oficial de mejora.
#
# TÉRMINOS PRINCIPALES (grupo carrera_principal del script 60): Química y Farmacia y las ocho
# carreras del pool cuyo nombre, como búsqueda, es sobre todo el nombre de una carrera:
# Ingeniería Comercial, Ingeniería Civil Industrial, Ingeniería en Construcción, Contador
# Auditor, Tecnología Médica, Nutrición y Dietética, Obstetricia y Puericultura y Medicina
# Veterinaria. Quedan fuera del principal las que también son un servicio de salud, una
# disciplina o una palabra común (Medicina, Derecho, Arquitectura, Psicología, Enfermería,
# Odontología, Kinesiología, Fonoaudiología, Terapia Ocupacional); entran en el chequeo (i).
#
# FACTIBILIDAD (se aplica antes de todo lo demás): un término es utilizable si, en los 120
# meses de las admisiones 2010 a 2019, a lo sumo 10% de los meses valen 0. Los que no pasan
# se excluyen y se reporta cuáles.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE DESCARGAR (2026-09-18):
#   - NO INFORMATIVO si Química y Farmacia no es utilizable o si quedan menos de 6 carreras
#     de comparación utilizables en el grupo principal.
#   - NO SE SOSTIENE si el cambio de QF es <= 0.
#   - SE SOSTIENE si el cambio de QF es > 0, queda en el tercio alto de los términos
#     utilizables del grupo principal (rango <= ceiling(n/3)) y no prolonga una tendencia
#     previa: si cambio_pre de QF es > 0, el cambio tiene que superarlo.
#   - NO CONCLUYENTE en cualquier otro caso. No existe "parcialmente confirmado".
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO:
#   (i)   pool completo: los 18 nombres de carrera (principal + ambiguos utilizables);
#   (ii)  temporada de postulación en vez de año completo: noviembre y diciembre de t-1 y
#         enero de t;
#   (iii) año por año: log S(t) - log S(2014) de cada término; diferencia entre QF y la
#         mediana de las comparaciones y rango de QF en cada admisión de 2010 a 2019;
#   (iv)  visibilidad de la profesión: el mismo cambio para "químico farmacéutico" frente a
#         diez nombres de profesión (grupo profesion);
#   (v)   "sueldo químico farmacéutico": factibilidad y, si es utilizable, sus dos cambios;
#   (vi)  muestreo de Google: el cambio de QF calculado con la consulta conjunta (QF con
#         Contador Auditor) frente al de la consulta individual, y lo mismo para Contador
#         Auditor. Mide cuánto se mueve el resultado solo por la muestra.
#   Además se reporta, descriptivo, la fase 2 (admisiones 2017-2019, ya con estadísticas
#   publicadas): cambio log(S(2017-2019) / S(2012-2014)) y rango de QF.
#
# QUÉ SE HACE CON EL RESULTADO: se propone reportarlo en el paper cualquiera sea el
# veredicto (la decisión es de Diego). Si SE SOSTIENE, la Sección VII ("Momento de la
# respuesta") puede decir que el interés de búsqueda por la carrera sube desde el primer año
# posterior a la ley, antes de las estadísticas oficiales, más que en las carreras
# comparables, sin atribuirle un motivo. Si no, queda como límite y la redacción actual se
# mantiene.
#
# DECLARACIÓN DE HONESTIDAD: antes de commitear este script y el 60 no se había mirado
# ningún dato de Google Trends de estos términos, en ningún período (el proyecto no había
# usado Google Trends; la tubería se probó con "futbol" en 2021-2022). Lo que sí se conocía
# es la serie DEMRE de primeras preferencias, que sube desde la admisión 2015: la hipótesis
# de este script no es ciega a eso, y por eso vale como medida independiente del mismo
# hecho, no como un hecho nuevo sobre el momento.
#
# MODOS: --solo-lectura imprime el manifiesto y la factibilidad de cada término, sin
# cambios ni veredicto. --falso reemplaza todas las series por valores al azar (semilla
# fija) para verificar que la tubería corre y que el veredicto reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2); library(jsonlite)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args
DIR <- if (any(grepl("^--dir=", args))) sub("^--dir=", "", grep("^--dir=", args, value = TRUE)[1]) else "data/raw/google_trends"
QF <- "qf"

man <- read.csv(file.path(DIR, "manifiesto.csv"), encoding = "UTF-8")
stopifnot(nrow(man) == 31, all(man$resolucion == "MONTH"), all(man$puntos == 132))

# ---- 1. Lectura ---------------------------------------------------------------
leer <- function(id) {
  x <- fromJSON(file.path(DIR, paste0(id, ".json")), simplifyVector = FALSE)$default$timelineData
  fecha <- as.Date(as.POSIXct(as.numeric(vapply(x, function(e) e$time, "")), origin = "1970-01-01", tz = "UTC"))
  v <- do.call(rbind, lapply(x, function(e) as.numeric(unlist(e$value))))
  data.frame(fecha = fecha, v)
}
largo <- bind_rows(lapply(setdiff(man$id, "muestreo_qf_contador"), function(id) {
  d <- leer(id); tibble(id = id, fecha = d$fecha, valor = d[[2]])
}))
conj <- leer("muestreo_qf_contador")
largo <- bind_rows(largo,
                   tibble(id = "muestreo_qf", fecha = conj$fecha, valor = conj[[2]]),
                   tibble(id = "muestreo_contador", fecha = conj$fecha, valor = conj[[3]]))

if (FALSO) {
  set.seed(20260918)
  largo$valor <- round(runif(nrow(largo), 5, 100))
  cat("MODO FALSO: todas las series se reemplazaron por valores al azar\n\n")
}

largo <- largo |>
  mutate(anio = as.integer(format(fecha, "%Y")), mes = as.integer(format(fecha, "%m")),
         adm = anio + (mes >= 2L),
         adm_temp = case_when(mes %in% 11:12 ~ anio + 1L, mes == 1L ~ anio, TRUE ~ NA_integer_))
grupo <- c(setNames(man$grupo, man$id), muestreo_qf = "muestreo", muestreo_contador = "muestreo")

# ---- 2. Factibilidad ----------------------------------------------------------
fact <- largo |> filter(adm %in% 2010:2019) |> group_by(id) |>
  summarise(meses = n(), ceros = sum(valor == 0), .groups = "drop") |>
  mutate(utilizable = ceros / meses <= 0.10, grupo = unname(grupo[id]))
stopifnot(all(fact$meses == 120))
cat("=== Factibilidad (meses en 0 de 120, admisiones 2010-2019) ===\n")
print(as.data.frame(fact |> arrange(grupo, id) |>
  left_join(man |> select(id, recibido), by = "id") |> select(grupo, id, ceros, utilizable, recibido)))
usa <- fact$id[fact$utilizable]

if (SOLO_LECTURA) {
  cat("\n=== MODO SOLO LECTURA: no se calculan cambios ni veredicto ===\n")
  quit(save = "no")
}

# ---- 3. Cambios -----------------------------------------------------------------
cambios <- function(d, var_adm = "adm", ids) {
  d |> filter(id %in% ids, !is.na(.data[[var_adm]])) |>
    group_by(id, t = .data[[var_adm]]) |> summarise(S = mean(valor), .groups = "drop") |>
    group_by(id) |>
    summarise(pre = mean(S[t %in% 2010:2011]), piso = mean(S[t %in% 2012:2014]),
              f1 = mean(S[t %in% 2015:2016]), f2 = mean(S[t %in% 2017:2019]), .groups = "drop") |>
    mutate(cambio = log(f1 / piso), cambio_pre = log(piso / pre), cambio_f2 = log(f2 / piso)) |>
    arrange(desc(cambio)) |> mutate(rango = row_number())
}
lee_qf <- function(cb, qf = QF) {
  q <- cb |> filter(id == qf)
  list(cambio = q$cambio, cambio_pre = q$cambio_pre, rango = q$rango, n = nrow(cb),
       cambio_f2 = q$cambio_f2, rango_f2 = rank(-cb$cambio_f2, ties.method = "min")[cb$id == qf])
}
muestra <- function(cb) as.data.frame(cb |> mutate(across(c(pre, piso, f1, f2), ~ round(.x, 1)),
                                                 across(starts_with("cambio"), ~ round(.x, 3))))

cat("\n=== PRUEBA PRINCIPAL: carreras con nombre inequívoco, año de admisión completo ===\n")
ids_p <- intersect(names(grupo)[grupo == "carrera_principal"], usa)
n_comp <- length(setdiff(ids_p, QF))
cat(sprintf("  términos utilizables: %d (QF %s; %d comparaciones)\n", length(ids_p),
            ifelse(QF %in% ids_p, "sí", "NO"), n_comp))
if (!(QF %in% ids_p) || n_comp < 6) {
  veredicto <- "NO INFORMATIVO"
  cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", veredicto))
  quit(save = "no")
}
P <- cambios(largo, "adm", ids_p)
print(muestra(P))
q <- lee_qf(P)
tercio <- ceiling(q$n / 3)
cond_pre <- q$cambio_pre <= 0 || q$cambio > q$cambio_pre
veredicto <- if (q$cambio <= 0) "NO SE SOSTIENE" else
  if (q$rango <= tercio && cond_pre) "SE SOSTIENE" else "NO CONCLUYENTE"
cat(sprintf("\n  QF: cambio %+.3f, rango %d de %d (tercio alto = rango <= %d); cambio previo %+.3f\n",
            q$cambio, q$rango, q$n, tercio, q$cambio_pre))
cat(sprintf("  ¿prolonga una tendencia previa? %s\n",
            ifelse(q$cambio_pre <= 0, "no venía subiendo",
                   ifelse(q$cambio > q$cambio_pre, "venía subiendo, pero el cambio lo supera",
                          "SÍ: venía subiendo al mismo ritmo o más"))))
cat(sprintf("  Fase 2 (admisiones 2017-2019, descriptivo): cambio %+.3f, rango %d de %d\n",
            q$cambio_f2, q$rango_f2, q$n))

# ---- 4. Chequeos ------------------------------------------------------------------
cat("\n=== CHEQUEO (i): pool completo (18 nombres de carrera) ===\n")
ids_c <- intersect(names(grupo)[grupo %in% c("carrera_principal", "carrera_ambigua")], usa)
Ci <- cambios(largo, "adm", ids_c); qi <- lee_qf(Ci)
print(muestra(Ci))
cat(sprintf("  QF: cambio %+.3f, rango %d de %d (tercio alto <= %d)\n", qi$cambio, qi$rango, qi$n,
            ceiling(qi$n / 3)))

cat("\n=== CHEQUEO (ii): temporada de postulación (noviembre a enero) ===\n")
Cii <- cambios(largo, "adm_temp", ids_p); qii <- lee_qf(Cii)
cat(sprintf("  QF: cambio %+.3f, rango %d de %d; cambio previo %+.3f\n", qii$cambio, qii$rango, qii$n,
            qii$cambio_pre))

cat("\n=== CHEQUEO (iii): año por año, log S(t) - log S(2014) ===\n")
anual <- largo |> filter(id %in% ids_p, adm %in% 2010:2019) |>
  group_by(id, adm) |> summarise(S = mean(valor), .groups = "drop") |>
  group_by(id) |> mutate(g = log(S / S[adm == 2014])) |> ungroup()
tab_iii <- anual |> group_by(adm) |>
  summarise(qf = g[id == QF], mediana_comp = median(g[id != QF]),
            exceso = qf - mediana_comp, rango_qf = rank(-g, ties.method = "min")[id == QF],
            .groups = "drop")
print(as.data.frame(tab_iii |> mutate(across(c(qf, mediana_comp, exceso), ~ round(.x, 3)))))

cat("\n=== CHEQUEO (iv): visibilidad de la profesión ===\n")
ids_prof <- intersect(names(grupo)[grupo == "profesion"], usa)
if ("p_quimico_farmaceutico" %in% ids_prof && length(ids_prof) >= 4) {
  Civ <- cambios(largo, "adm", ids_prof); qiv <- lee_qf(Civ, "p_quimico_farmaceutico")
  print(muestra(Civ))
  cat(sprintf("  químico farmacéutico: cambio %+.3f, rango %d de %d; cambio previo %+.3f\n",
              qiv$cambio, qiv$rango, qiv$n, qiv$cambio_pre))
} else {
  Civ <- NULL
  cat("  no utilizable: químico farmacéutico no pasa la factibilidad o hay menos de 3 comparaciones\n")
}

cat("\n=== CHEQUEO (v): sueldo químico farmacéutico ===\n")
if ("sueldo_qf" %in% usa) {
  Cv <- cambios(largo, "adm", "sueldo_qf")
  cat(sprintf("  cambio %+.3f; cambio previo %+.3f\n", Cv$cambio, Cv$cambio_pre))
} else {
  Cv <- NULL
  cat(sprintf("  no utilizable: %d de 120 meses en 0\n", fact$ceros[fact$id == "sueldo_qf"]))
}

cat("\n=== CHEQUEO (vi): muestreo de Google (consulta individual vs conjunta) ===\n")
Cvi <- cambios(largo, "adm", c("qf", "muestreo_qf", "contador_auditor", "muestreo_contador"))
print(as.data.frame(Cvi |> select(id, cambio, cambio_pre) |> mutate(across(starts_with("cambio"), ~ round(.x, 3)))))
dif_qf <- Cvi$cambio[Cvi$id == "muestreo_qf"] - Cvi$cambio[Cvi$id == "qf"]
dif_ca <- Cvi$cambio[Cvi$id == "muestreo_contador"] - Cvi$cambio[Cvi$id == "contador_auditor"]
cat(sprintf("  diferencia en el cambio por la muestra: QF %+.3f, Contador Auditor %+.3f\n", dif_qf, dif_ca))

# ---- 5. Veredicto y guardado --------------------------------------------------------
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", veredicto))
cat(sprintf("  cambio de QF %+.3f, rango %d de %d, cambio previo %+.3f\n", q$cambio, q$rango, q$n, q$cambio_pre))

if (!FALSO) {
  saveRDS(list(factibilidad = fact, principal = P, veredicto = veredicto, chequeo_i = Ci,
               chequeo_ii = Cii, chequeo_iii = tab_iii, chequeo_iv = Civ, chequeo_v = Cv,
               chequeo_vi = Cvi, anual = anual),
          "data/processed/google_trends_interes_carrera.rds")
  p <- ggplot(anual, aes(adm, g, group = id)) +
    geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
    geom_vline(xintercept = 2014.5, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
    geom_line(data = ~ filter(.x, id != QF), colour = "grey70", linewidth = 0.5) +
    geom_line(data = ~ filter(.x, id == QF), colour = "#B22222", linewidth = 1) +
    geom_point(data = ~ filter(.x, id == QF), colour = "#B22222", size = 1.8) +
    scale_x_continuous(breaks = 2010:2019) +
    labs(x = "Año de admisión (febrero del año anterior a enero)",
         y = "Interés de búsqueda, log respecto de 2014") +
    theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank())
  ggsave("output/figuras/google_trends_interes_carrera.png", p, width = 7, height = 4, dpi = 300)
}
