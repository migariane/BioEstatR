
#' @title Analisis de supervivencia de Kaplan-Meier (con Nelson-Aalen)
#' @description Estimacion no parametrica de la funcion de supervivencia por el
#'   metodo de Kaplan-Meier y de la incidencia acumulada a partir del riesgo
#'   acumulado de Nelson-Aalen. Incluye la mediana de supervivencia, los
#'   intervalos de confianza (Greenwood) y, si se indica un factor de
#'   agrupacion, el contraste de rangos logaritmicos (log-rank).
#' @param time vector numerico: tiempo de seguimiento (o tiempo hasta el evento).
#' @param event vector numerico binario: indicador de evento (1 = evento, 0 = censurado).
#' @param group factor o vector: variable de agrupacion (opcional). Si se indica,
#'   se estima una curva de supervivencia por grupo y se calcula el log-rank.
#' @param grf valor logico: si grf=TRUE se incluyen los graficos de la funcion
#'   de supervivencia y de la incidencia acumulada. Por defecto = TRUE.
#' @param alfa valor real < 1: error alfa (alternativa al nivel de confianza, en
#'   tanto por uno). Por defecto = .05.
#' @param conf valor real < 1: nivel de confianza para los intervalos. Por
#'   defecto = 1-alfa.
#' @param decs valor entero: precision decimal para la salida. Por defecto = 3.
#' @return Informe con la tabla de supervivencia (tiempo, riesgo, eventos,
#'   funcion de supervivencia de Kaplan-Meier, error estandar de Greenwood,
#'   riesgo acumulado de Nelson-Aalen e incidencia acumulada), la mediana de
#'   supervivencia y, si procede, el contraste log-rank. Devuelve de forma
#'   invisible el objeto `survfit` de la libreria `survival`.
#' @importFrom stats pchisq
#' @importFrom survival Surv survfit survdiff
#' @importFrom ggplot2 ggplot aes geom_step labs theme_classic scale_y_continuous
#' @export kaplan_meier
#' @seealso \code{\link{tabla_vida}}, \code{\link{rcox}}
#' @references
#' Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from incomplete
#' observations. Journal of the American Statistical Association, 53(282),
#' 457-481.
#'
#' Nelson, W. (1969). Hazard plotting for incomplete failure data. Journal of
#' Quality Technology, 1(1), 27-52.
#'
#' Aalen, O. (1978). Nonparametric inference for a family of counting processes.
#' The Annals of Statistics, 6(4), 701-726.
#'
#' Greenwood, M. (1926). The natural duration of cancer. Reports on Public
#' Health and Medical Subjects, 33, 1-26.
#'
#' Mantel, N. (1966). Evaluation of survival data and two new rank order
#' statistics arising in its consideration. Cancer Chemotherapy Reports, 50(3),
#' 163-170.
#' @examples
#' data(osteo)
#' # Kaplan-Meier global (supervivencia e incidencia acumulada)
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#'
#' # Comparacion de curvas por sexo (log-rank)
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
#'              group = osteo$sexo)

kaplan_meier <- function(time, event, group = NULL, grf = TRUE, alfa = 0.05,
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

  # --- Coherencia alfa / conf ----------------------------------------------
  par_alfa <- epairsget(p = alfa, q = conf, pmin = 0.0001, pdefault = 0.05)
  if (par_alfa[[1]][1]) {
    alfa <- par_alfa[[2]][1]
    conf <- par_alfa[[2]][2]
  } else {
    stop("valor de alfa o de conf incongruente")
  }

  # --- Ajuste del modelo no parametrico ------------------------------------
  grupo <- !is.null(group)
  if (grupo) {
    if (length(group) != length(time)) {
      stop("'group' debe tener la misma longitud que 'time'.")
    }
    group <- as.factor(group)
    fit <- survival::survfit(survival::Surv(time, event) ~ group)
  } else {
    fit <- survival::survfit(survival::Surv(time, event) ~ 1)
  }

  n_total  <- length(time)
  n_evento <- sum(event == 1)
  n_cens   <- sum(event == 0)

  s <- summary(fit)

  # --- Tabla de supervivencia ----------------------------------------------
  d <- data.frame(
    tiempo   = s$time,
    riesgo   = s$n.risk,
    eventos  = s$n.event,
    censuras = s$n.censor,
    superv   = s$surv,
    ee       = s$std.err,
    ic_inf   = s$lower,
    ic_sup   = s$upper,
    na_cum   = s$cumhaz,
    inc_acum = 1 - s$surv
  )
  if (!is.null(s$strata)) {
    if (is.factor(s$strata)) {
      labs <- sub("^.*=", "", levels(s$strata))
      d$grupo <- factor(sub("^.*=", "", as.character(s$strata)), levels = labs)
    } else {
      labs <- sub("^.*=", "", names(s$strata))
      d$grupo <- factor(rep(labs, s$strata), levels = labs)
    }
  }

  # --- Mediana de supervivencia --------------------------------------------
  tabla_med <- summary(fit)$table
  if (grupo) {
    mediana <- tabla_med[, "median"]
    mediana <- ifelse(is.na(mediana), Inf, mediana)
    names(mediana) <- sub("^.*=", "", rownames(tabla_med))
  } else {
    mediana <- tabla_med["median"]
    if (is.na(mediana)) mediana <- Inf
  }

  # --- Salida por consola --------------------------------------------------
  cat("\n")
  cat(get_msg("km_title"), "\n")
  cat("----------------------------------------------------------------\n")
  cat(get_msg("info_muestral"), "\n\n")
  cat("  N total: ", n_total, "\n")
  cat("  Eventos: ", n_evento, "\n")
  cat("  Censurados: ", n_cens, "\n\n")

  if (grupo) {
    cat(get_msg("km_estratos"), "\n")
    print(table(group))
    cat("\n")
    cat(get_msg("logrank"), "\n")
    lr <- survival::survdiff(survival::Surv(time, event) ~ group)
    p_lr <- stats::pchisq(lr$chisq, df = length(levels(group)) - 1, lower.tail = FALSE)
    cat("  Chi-cuadrado = ", round(lr$chisq, decs),
        ", gl = ", length(levels(group)) - 1,
        ", ", ptxt(p_lr, decs = decs, eq = 2), "\n\n", sep = "")
  }

  cat(get_msg("km_mediana"), "\n")
  if (grupo) {
    med_tabla <- data.frame(grupo = names(mediana),
                            mediana = ifelse(is.infinite(mediana), "No alcanzada", roundf(mediana, decs)),
                            row.names = NULL, check.names = FALSE)
    print(med_tabla, row.names = FALSE)
  } else {
    if (is.infinite(mediana)) {
      cat("  Mediana de supervivencia: No alcanzada\n")
    } else {
      cat("  Mediana de supervivencia: ", roundf(mediana, decs), " (anos)\n", sep = "")
    }
  }
  cat("\n")

  cat(get_msg("km_tabla"), "\n")
  t_salida <- d
  cols_num <- names(t_salida)[vapply(t_salida, is.numeric, logical(1))]
  cols_num <- setdiff(cols_num, c("tiempo", "riesgo", "eventos", "censuras"))
  for (cc in cols_num) {
    t_salida[[cc]] <- round(t_salida[[cc]], decs)
  }
  if (grupo) t_salida <- t_salida[order(t_salida$grupo, t_salida$tiempo), ]
  print(t_salida, row.names = FALSE)
  cat("\n")

  # --- Graficos ------------------------------------------------------------
  if (grf) {
    .plot_km(d, grupo = grupo)
  }

  invisible(fit)
}

# -----------------------------------------------------------------------------
# Grafico de la funcion de supervivencia y de la incidencia acumulada
# -----------------------------------------------------------------------------
.plot_km <- function(d, grupo = FALSE) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(invisible(NULL))

  mapeo <- if (grupo) ggplot2::aes(x = .data$tiempo, y = .data$superv, color = .data$grupo)
           else ggplot2::aes(x = .data$tiempo, y = .data$superv)

  p1 <- ggplot2::ggplot(d, mapeo) +
    ggplot2::geom_step(size = 1) +
    ggplot2::labs(
      title = get_msg("km_plot_superv"),
      x = get_msg("km_xlab"),
      y = get_msg("km_ylab_superv")) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
    ggplot2::theme_classic()

  mapeo2 <- if (grupo) ggplot2::aes(x = .data$tiempo, y = .data$inc_acum, color = .data$grupo)
            else ggplot2::aes(x = .data$tiempo, y = .data$inc_acum)

  p2 <- ggplot2::ggplot(d, mapeo2) +
    ggplot2::geom_step(size = 1) +
    ggplot2::labs(
      title = get_msg("km_plot_inc"),
      x = get_msg("km_xlab"),
      y = get_msg("km_ylab_inc")) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
    ggplot2::theme_classic()

  suppressMessages(print(p1))
  suppressMessages(print(p2))
  invisible(NULL)
}
