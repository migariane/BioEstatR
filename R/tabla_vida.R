#' @title Tabla de vida (actuarial)
#' @description Construccion de la tabla de vida actuarial para datos de
#'   supervivencia con censura por intervalos. Para cada intervalo calcula el
#'   numero de sujetos en riesgo, las censuras, las defunciones (eventos), la
#'   probabilidad condicional de evento, la supervivencia acumulada con su error
#'   estandar (Greenwood) y la tasa de incidencia (hazard) del intervalo.
#' @param time vector numerico: tiempo de seguimiento (o tiempo hasta el evento).
#' @param event vector numerico binario: indicador de evento (1 = evento, 0 = censurado).
#' @param intervalo valor real positivo: amplitud de los intervalos de tiempo.
#'   Si es NULL se elige una amplitud que produce alrededor de 10 intervalos.
#' @param grf valor logico: si grf=TRUE se incluye el grafico de la funcion de
#'   supervivencia acumulada. Por defecto = TRUE.
#' @param alfa valor real < 1: error alfa (alternativa al nivel de confianza, en
#'   tanto por uno). Por defecto = .05.
#' @param conf valor real < 1: nivel de confianza para el error estandar de la
#'   supervivencia. Por defecto = 1-alfa.
#' @param decs valor entero: precision decimal para la salida. Por defecto = 3.
#' @return Informe con la tabla de vida actuarial (intervalos, sujetos en
#'   riesgo, eventos, censuras, probabilidad condicional de evento, supervivencia
#'   acumulada, error estandar de Greenwood y tasa de incidencia). Devuelve de
#'   forma invisible un data.frame con la tabla completa.
#' @importFrom stats qnorm
#' @importFrom ggplot2 ggplot aes geom_step labs theme_classic
#' @export tabla_vida
#' @seealso \code{\link{kaplan_meier}}, \code{\link{rcox}}
#' @references
#' Cutler, S. J., & Ederer, F. (1958). Maximum utilization of the life table
#' method in analyzing survival. Journal of Chronic Diseases, 8(6), 699-712.
#'
#' Chiang, C. L. (1968). Introduction to Stochastic Processes in Biostatistics.
#' Wiley.
#'
#' Lee, E. T., & Wang, J. W. (2003). Statistical Methods for Survival Data
#' Analysis (3rd ed.). Wiley.
#'
#' Klein, J. P., & Moeschberger, M. L. (2003). Survival Analysis: Techniques for
#' Censored and Truncated Data (2nd ed.). Springer.
#' @examples
#' data(osteo)
#' tabla_vida(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#'
#' # Con intervalos de 5 anos
#' tabla_vida(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
#'            intervalo = 5, grf = FALSE)

tabla_vida <- function(time, event, intervalo = NULL, grf = TRUE, alfa = 0.05,
                       conf = 1 - alfa, decs = 3) {

  # --- Validacion de entrada ------------------------------------------------
  if (missing(time) || missing(event)) {
    stop("Debe especificar los vectores 'time' y 'event'.")
  }
  if (!is.numeric(time) || !is.numeric(event)) {
    stop("'time' y 'event' deben ser vectores numericos.")
  }
  if (length(time) != length(event)) {
    stop("'time' y 'event' deben tener la misma longitud.")
  }
  if (any(is.na(time)) || any(is.na(event))) {
    stop("'time' y 'event' no pueden contener valores faltantes.")
  }
  ev <- unique(event)
  if (!all(ev %in% c(0, 1))) {
    stop("'event' debe codificarse como 1 (evento) y 0 (censurado).")
  }
  if (any(time < 0)) {
    stop("'time' no puede contener valores negativos.")
  }
  if (!is.null(intervalo)) {
    if (!is.numeric(intervalo) || length(intervalo) != 1 || intervalo <= 0) {
      stop("'intervalo' debe ser un unico valor real positivo.")
    }
  }

  # --- Coherencia alfa / conf ----------------------------------------------
  par_alfa <- epairsget(p = alfa, q = conf, pmin = 0.0001, pdefault = 0.05)
  if (par_alfa[[1]][1]) {
    alfa <- par_alfa[[2]][1]
    conf <- par_alfa[[2]][2]
  } else {
    stop("valor de alfa o de conf incongruente")
  }

  # --- Construccion de los intervalos --------------------------------------
  tmax <- max(time)
  if (is.null(intervalo)) {
    intervalo <- max(1, ceiling(tmax / 10))
  }
  n_interv <- max(1, ceiling(tmax / intervalo))
  limites <- seq(0, n_interv * intervalo, by = intervalo)

  n_total  <- length(time)
  n_evento <- sum(event == 1)
  n_cens   <- sum(event == 0)

  # --- Calculo de la tabla de vida -----------------------------------------
  # columnas acumulativas
  li <- vector("numeric", n_interv)
  ls <- vector("numeric", n_interv)
  n_inicial <- vector("numeric", n_interv)
  censuras   <- vector("numeric", n_interv)
  eventos    <- vector("numeric", n_interv)
  n_riesgo   <- vector("numeric", n_interv)
  q_i        <- vector("numeric", n_interv)
  p_i        <- vector("numeric", n_interv)
  superv     <- vector("numeric", n_interv)
  se_superv  <- vector("numeric", n_interv)
  incidencia <- vector("numeric", n_interv)

  for (i in seq_len(n_interv)) {
    li[i] <- limites[i]
    ls[i] <- limites[i + 1]

    en_riesgo <- time >= li[i]
    n_inicial[i] <- sum(en_riesgo)

    en_intervalo <- time >= li[i] & time < ls[i]
    eventos[i]  <- sum(event == 1 & en_intervalo)
    censuras[i] <- sum(event == 0 & en_intervalo)

    n_riesgo[i] <- n_inicial[i] - censuras[i] / 2

    if (n_riesgo[i] > 0) {
      q_i[i] <- eventos[i] / n_riesgo[i]
    } else {
      q_i[i] <- 0
    }
    p_i[i] <- 1 - q_i[i]

    superv[i] <- prod(p_i[1:i])

    # error estandar de Greenwood
    if (superv[i] > 0) {
      sumando <- sum(ifelse(n_riesgo[1:i] > 0,
                            q_i[1:i] / (n_riesgo[1:i] * ifelse(p_i[1:i] > 0, p_i[1:i], 1)),
                            0))
      se_superv[i] <- superv[i] * sqrt(sumando)
    } else {
      se_superv[i] <- 0
    }

    # tasa de incidencia (hazard) del intervalo: eventos / personas-tiempo
    person_time <- n_riesgo[i] * intervalo
    incidencia[i] <- ifelse(person_time > 0, eventos[i] / person_time, 0)
  }

  # Intervalo de confianza para la supervivencia acumulada
  z <- stats::qnorm(1 - alfa / 2)
  ic_inf <- pmax(0, superv - z * se_superv)
  ic_sup <- pmin(1, superv + z * se_superv)

  tabla <- data.frame(
    intervalo = paste0("[", roundf(li, decs), ", ", roundf(ls, decs), ")"),
    n_inicial = n_inicial,
    censuras  = censuras,
    eventos   = eventos,
    n_riesgo  = round(n_riesgo, decs),
    q         = round(q_i, decs),
    p         = round(p_i, decs),
    superv    = round(superv, decs),
    se        = round(se_superv, decs),
    ic_inf    = round(ic_inf, decs),
    ic_sup    = round(ic_sup, decs),
    hazard    = round(incidencia, decs),
    stringsAsFactors = FALSE
  )

  # --- Salida por consola --------------------------------------------------
  cat("\n")
  cat(get_msg("lt_title"), "\n")
  cat("----------------------------------------------------------------\n")
  cat(get_msg("info_muestral"), "\n\n")
  cat("  N total: ", n_total, "\n")
  cat("  Eventos: ", n_evento, "\n")
  cat("  Censurados: ", n_cens, "\n")
  cat("  Amplitud del intervalo: ", intervalo, " (", n_interv, " intervalos)\n\n", sep = "")

  cat(get_msg("lt_tabla"), "\n")
  print(tabla, row.names = FALSE)
  cat("\n")
  cat(get_msg("lt_nota"), "\n")

  # --- Grafico -------------------------------------------------------------
  if (grf) {
    .plot_tabla_vida(limites, superv, n_interv)
  }

  invisible(tabla)
}

# -----------------------------------------------------------------------------
# Grafico de la funcion de supervivencia acumulada (tabla de vida)
# -----------------------------------------------------------------------------
.plot_tabla_vida <- function(limites, superv, n_interv) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(invisible(NULL))

  # puntos medios de cada intervalo
  puntos <- (limites[-length(limites)] + limites[-1]) / 2
  d <- data.frame(tiempo = puntos, superv = superv)

  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$tiempo, y = .data$superv)) +
    ggplot2::geom_step(size = 1, direction = "hv") +
    ggplot2::labs(
      title = get_msg("lt_plot"),
      x = get_msg("km_xlab"),
      y = get_msg("km_ylab_superv")) +
    ggplot2::theme_classic()

  suppressMessages(print(p))
  invisible(NULL)
}
