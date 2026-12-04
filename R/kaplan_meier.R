#' @title Analisis de supervivencia no parametrico (Kaplan-Meier o Aalen-Nelson)
#' @description Estimacion no parametrica de la funcion de supervivencia y de la
#'   incidencia acumulada para datos de tiempo hasta el evento con censura.
#'   Admite dos estimadores, seleccionables con el argumento \code{metodo}:
#'   \itemize{
#'     \item \code{"km"} (Kaplan-Meier): estima la funcion de supervivencia S(t)
#'       y la incidencia acumulada F(t) = 1 - S(t).
#'     \item \code{"na"} (Aalen-Nelson): estima el riesgo acumulado H(t) y la
#'       incidencia acumulada F(t) = 1 - exp(-H(t)).
#'   }
#'   Incluye la mediana de supervivencia, los intervalos de confianza y, si se
#'   indica un factor de agrupacion, el contraste de rangos logaritmicos
#'   (log-rank).
#' @param time vector numerico: tiempo de seguimiento (o tiempo hasta el evento).
#' @param event vector numerico binario: indicador de evento (1 = evento, 0 = censurado).
#' @param group factor o vector: variable de agrupacion (opcional). Si se indica,
#'   se estima una curva por grupo y se calcula el log-rank.
#' @param metodo cadena: estimador no parametrico. \code{"km"} para Kaplan-Meier
#'   (supervivencia e incidencia acumulada) o \code{"na"} para Aalen-Nelson
#'   (incidencia acumulada). Por defecto = "km".
#' @param figura cadena: que representa el grafico para Kaplan-Meier.
#'   \code{"supervivencia"} para la funcion de supervivencia S(t) o
#'   \code{"incidencia"} para la incidencia acumulada F(t) = 1 - S(t).
#'   Solo afecta a \code{metodo = "km"}. Por defecto = "supervivencia".
#' @param grf valor logico: si grf=TRUE se incluyen los graficos. Por defecto = TRUE.
#' @param alfa valor real < 1: error alfa (alternativa al nivel de confianza, en
#'   tanto por uno). Por defecto = .05.
#' @param conf valor real < 1: nivel de confianza para los intervalos. Por
#'   defecto = 1-alfa.
#' @param decs valor entero: precision decimal para la salida. Por defecto = 3.
#' @return Informe con la tabla de supervivencia o de incidencia acumulada, la
#'   mediana de supervivencia y, si procede, el contraste log-rank. Devuelve de
#'   forma invisible el objeto `survfit` de la libreria `survival`.
#' @importFrom stats pchisq qnorm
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
#' # Estimador de Kaplan-Meier (supervivencia e incidencia acumulada)
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#'
#' # Estimador de Aalen-Nelson (incidencia acumulada)
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
#'              metodo = "na", grf = FALSE)
#'
#' # Comparacion de curvas por sexo (log-rank)
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
#'              group = osteo$sexo, grf = FALSE)

kaplan_meier <- function(time, event, group = NULL, metodo = "km",
                         figura = "supervivencia", grf = TRUE,
                         alfa = 0.05, conf = 1 - alfa, decs = 3) {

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
  metodo <- match.arg(tolower(metodo), c("km", "na"))
  if (!metodo %in% c("km", "na")) {
    stop("'metodo' debe ser 'km' (Kaplan-Meier) o 'na' (Aalen-Nelson).")
  }
  figura <- match.arg(tolower(figura), c("supervivencia", "incidencia"))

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

  # --- Tabla segun el estimador --------------------------------------------
  if (metodo == "km") {
    d <- data.frame(
      tiempo   = s$time,
      riesgo   = s$n.risk,
      eventos  = s$n.event,
      censuras = s$n.censor,
      superv   = s$surv,
      ee       = s$std.err,
      ic_inf   = s$lower,
      ic_sup   = s$upper,
      inc_acum = 1 - s$surv
    )
  } else {
    # Aalen-Nelson: riesgo acumulado H(t) e incidencia acumulada F(t) = 1-exp(-H)
    z <- stats::qnorm(1 - alfa / 2)
    h_lo <- pmax(0, s$cumhaz - z * s$std.chaz)
    h_up <- s$cumhaz + z * s$std.chaz
    d <- data.frame(
      tiempo       = s$time,
      riesgo       = s$n.risk,
      eventos      = s$n.event,
      censuras     = s$n.censor,
      riesgo_acum  = s$cumhaz,
      ee           = s$std.chaz,
      ic_inf       = h_lo,
      ic_sup       = h_up,
      inc_acum     = 1 - exp(-s$cumhaz)
    )
  }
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

  # --- Contraste log-rank (si hay agrupacion) ------------------------------
  lr <- NULL
  if (grupo) {
    lr <- survival::survdiff(survival::Surv(time, event) ~ group)
    lr$gl  <- length(levels(group)) - 1
    lr$pval <- stats::pchisq(lr$chisq, df = lr$gl, lower.tail = FALSE)
  }

  # --- Salida por consola --------------------------------------------------
  cat("\n")
  if (metodo == "km") {
    cat(get_msg("km_title"), "\n")
  } else {
    cat(get_msg("na_title"), "\n")
  }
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
    cat("  Chi-cuadrado = ", round(lr$chisq, decs),
        ", gl = ", lr$gl,
        ", ", ptxt(lr$pval, decs = decs, eq = 2), "\n\n", sep = "")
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

  if (metodo == "km") {
    cat(get_msg("km_tabla"), "\n")
  } else {
    cat(get_msg("na_tabla"), "\n")
  }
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
    .plot_km(d, grupo = grupo, metodo = metodo, figura = figura, lr = lr, decs = decs)
  }

  invisible(fit)
}

# -----------------------------------------------------------------------------
# Grafico de supervivencia / incidencia acumulada
# -----------------------------------------------------------------------------
.plot_km <- function(d, grupo = FALSE, metodo = "km", figura = "supervivencia",
                     lr = NULL, decs = 3) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(invisible(NULL))

  subtitulo <- NULL
  if (!is.null(lr)) {
    subtitulo <- paste0(get_msg("logrank_short"), " ",
                        ptxt(lr$pval, decs = decs, eq = 2))
  }

  # Que variable se representa en el eje vertical
  if (metodo == "km" && figura == "incidencia") {
    d$valor <- d$inc_acum
    titulo <- get_msg("km_plot_inc")
    ylbl <- get_msg("km_ylab_inc")
  } else if (metodo == "km") {
    d$valor <- d$superv
    titulo <- get_msg("km_plot_superv")
    ylbl <- get_msg("km_ylab_superv")
  } else {
    # Aalen-Nelson: incidencia acumulada F(t) = 1 - exp(-H(t))
    d$valor <- d$inc_acum
    titulo <- get_msg("na_plot_inc")
    ylbl <- get_msg("km_ylab_inc")
  }

  mapeo <- if (grupo) ggplot2::aes(x = .data$tiempo, y = .data$valor, color = .data$grupo)
           else ggplot2::aes(x = .data$tiempo, y = .data$valor)

  p <- ggplot2::ggplot(d, mapeo) +
    ggplot2::geom_step(size = 1) +
    ggplot2::labs(title = titulo, subtitle = subtitulo,
                  x = get_msg("km_xlab"), y = ylbl) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
    ggplot2::theme_classic()

  suppressMessages(print(p))
  invisible(NULL)
}
