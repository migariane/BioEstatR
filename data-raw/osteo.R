# =============================================================================
# BioEstatR - Generacion de datos: osteo
# -----------------------------------------------------------------------------
# Anade a la base de datos `osteo` (94 pacientes diabeticos de medicina interna,
# 27 variables, fuente original: Universidad de Granada, area de Bioestadistica)
# dos variables de tiempo hasta el evento para el analisis de supervivencia:
#
#   * tiempo_osteo : tiempo de seguimiento (en anos) hasta el desarrollo de
#                    osteoporosis en el cuello del femur o hasta la censura.
#   * evento_osteo : indicador de evento (1 = osteoporosis desarrollada,
#                    0 = censurado).
#
# Las variables de supervivencia se SIMULAN con fines docentes y son
# reproducibles (semilla fija). El estado del evento es coherente con el
# indicador prevalente `osteo_cue` (presencia de osteoporosis en el cuello del
# femur). El tiempo hasta el evento se genera de modo que el riesgo de
# desarrollar osteoporosis aumente con la edad y la HbA1c y disminuya con el
# T-score del cuello del femur (`szcue`), una estructura compatible con el
# modelo de riesgos proporcionales de Cox.
#
# Uso: source("data-raw/osteo.R")
# =============================================================================

# 1. Cargar la base original (27 variables, 94 casos) -------------------------
load("data/osteo.RData")   # data.frame `osteo`

n <- nrow(osteo)

# 2. Evento: desarrollo de osteoporosis en el cuello del femur ---------------
# Alineado con el indicador prevalente osteo_cue (niveles: "No", "Sí").
evento_osteo <- as.integer(osteo$osteo_cue == "S\u00ed")

# 3. Tiempo de seguimiento (anos), simulado y reproducible -------------------
set.seed(20261204)

tiempo_osteo <- rep(NA_real_, n)

idx_ev   <- which(evento_osteo == 1)
idx_cens <- which(evento_osteo == 0)

# 3a. Sujetos censurados: seguimiento administrativo entre 8 y 30 anos.
tiempo_osteo[idx_cens] <- round(stats::runif(length(idx_cens), min = 8, max = 30), 1)

# 3b. Sujetos con evento: tiempo hasta el evento entre 1 y 25 anos.
#     Riesgo base con estructura exponencial (hazard proporcional):
#     la tasa aumenta con la edad y la HbA1c y disminuye con el T-score.
lp <- 0.06 * (osteo$edad[idx_ev] - 30) +
      0.20 * (osteo$hba1c[idx_ev] - 8) -
      0.80 * (osteo$szcue[idx_ev] + 1)
tasa <- exp(lp) / 12
tiempo_osteo[idx_ev] <- round(
  pmin(pmax(stats::rexp(length(idx_ev), rate = tasa), 1.0), 25.0), 1)

# 4. Incorporar las nuevas columnas (27 + 2 = 29 variables) ------------------
osteo$tiempo_osteo <- tiempo_osteo
osteo$evento_osteo <- evento_osteo

# 5. Guardar -----------------------------------------------------------------
save(osteo, file = "data/osteo.RData", compress = "bzip2")

message("Base `osteo` actualizada: ", n, " casos, ", ncol(osteo), " variables.")
message("  Eventos de osteoporosis en cuello de femur: ", sum(evento_osteo),
        "  |  Censurados: ", sum(evento_osteo == 0))
