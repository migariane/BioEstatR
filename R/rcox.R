#' @title Regresion de riesgos proporcionales de Cox
#' @description Ajuste del modelo semiparametrico de riesgos proporcionales de
#'   Cox para el analisis de supervivencia con ajuste multivariable. Devuelve las
#'   razones de riesgos (hazard ratios) con sus intervalos de confianza, los
#'   contrastes globales (razon de verosimilitudes, Wald y score), la
#'   concordancia (C-index), el AIC y el contraste de la hipotesis de riesgos
#'   proporcionales (residuos de Schoenfeld).
#' @param f formula: especificacion del modelo con respuesta de supervivencia,
#'   ej. \code{survival::Surv(tiempo, evento) ~ x1 + x2}.
#' @param data data.frame: tabla de datos.
#' @param pred data.frame: valores de los regresores para representar las curvas
#'   de supervivencia ajustadas por el modelo (opcional). Si es NULL se
#'   representa la supervivencia basal.
#' @param plot cadena: tipo de grafico de supervivencia. \code{"overall"} para la
#'   supervivencia global (Kaplan-Meier, sin ajustar), \code{"adjusted"} para la
#'   supervivencia ajustada por el modelo de Cox, o \code{"both"} para ambas.
#'   Por defecto = "adjusted".
#' @param grf valor logico: si grf=TRUE se incluye el grafico de la funcion de
#'   supervivencia. Por defecto = TRUE.
#' @param alfa valor real < 1: error alfa (alternativa al nivel de confianza, en
#'   tanto por uno). Por defecto = .05.
#' @param conf valor real < 1: nivel de confianza para los intervalos de las
#'   razones de riesgos. Por defecto = 1-alfa.
#' @param decs valor entero: precision decimal para la salida. Por defecto = 3.
#' @return Informe con las razones de riesgos (hazard ratios) ajustadas, los
#'   contrastes globales del modelo, la concordancia, el AIC y el diagnostico de
#'   riesgos proporcionales. Devuelve de forma invisible el objeto `coxph` de la
#'   libreria `survival`.
#' @importFrom stats confint qnorm AIC
#' @importFrom survival Surv coxph cox.zph survfit
#' @importFrom ggplot2 ggplot aes geom_step labs theme_classic
#' @export rcox
#' @seealso \code{\link{kaplan_meier}}, \code{\link{tabla_vida}}
#' @references
#' Cox, D. R. (1972). Regression models and life-tables. Journal of the Royal
#' Statistical Society: Series B, 34(2), 187-202.
#'
#' Cox, D. R. (1975). Partial likelihood. Biometrika, 62(2), 269-276.
#'
#' Therneau, T. M., & Grambsch, P. M. (2000). Modeling Survival Data: Extending
#' the Cox Model. Springer.
#'
#' Kleinbaum, D. G., & Klein, M. (2012). Survival Analysis: A Self-Learning Text
#' (3rd ed.). Springer.
#' @examples
#' data(osteo)
#' # Ajuste multivariable: edad e IMC
#' rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc, data = osteo,
#'      grf = FALSE)
#'
#' # Curvas de supervivencia global y ajustada para dos perfiles de paciente
#' perfiles <- data.frame(edad = c(25, 50), imc = c(22, 30))
#' \dontrun{
#' rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc, data = osteo,
#'      pred = perfiles, plot = "both")
#' }

rcox <- function(f, data = NULL, pred = NULL, plot = "adjusted", grf = TRUE,
                 alfa = 0.05, conf = 1 - alfa, decs = 3) {

  # --- Validacion de entrada ------------------------------------------------
  if (missing(f)) stop("Debe especificar una formula para el modelo.")
  if (!inherits(f, "formula")) {
    stop("El primer argumento debe ser una formula, ej. Surv(tiempo, evento) ~ x1 + x2.")
  }
  plot <- match.arg(tolower(plot), c("overall", "adjusted", "both"))

  # --- Coherencia alfa / conf ----------------------------------------------
  par_alfa <- epairsget(p = alfa, q = conf, pmin = 0.0001, pdefault = 0.05)
  if (par_alfa[[1]][1]) {
    alfa <- par_alfa[[2]][1]
    conf <- par_alfa[[2]][2]
  } else {
    stop("valor de alfa o de conf incongruente")
  }

  # --- Ajuste del modelo ----------------------------------------------------
  # x = TRUE y model = TRUE almacenan la matriz de diseno y el model frame para
  # que cox.zph y survfit puedan trabajar sin reevaluar la llamada a coxph
  # (necesario cuando 'data' se recibe como argumento de la funcion).
  modelo <- survival::coxph(f, data = data, x = TRUE, model = TRUE)
  su <- summary(modelo)

  n_total  <- modelo$n
  n_evento <- modelo$nevent
  n_cens   <- n_total - n_evento

  # --- Tabla de coeficientes y razones de riesgos --------------------------
  coefs <- su$coefficients
  hr <- exp(coefs[, 1])
  ci <- tryCatch(stats::confint(modelo, level = conf), error = function(e) NULL)
  if (is.null(ci)) {
    z <- stats::qnorm(1 - alfa / 2)
    ci <- cbind(coefs[, 1] - z * coefs[, 3], coefs[, 1] + z * coefs[, 3])
  }
  hr_inf <- exp(ci[, 1])
  hr_sup <- exp(ci[, 2])

  tabla_coefs <- data.frame(
    Termino   = rownames(coefs),
    Coeficiente = round(coefs[, 1], decs),
    HR        = round(hr, decs),
    HR_inf    = round(hr_inf, decs),
    HR_sup    = round(hr_sup, decs),
    Error_Std = round(coefs[, 3], decs),
    z         = round(coefs[, 4], decs),
    sig       = sapply(coefs[, 5], function(p) ptxt(p, decs = decs, eq = 1)),
    stringsAsFactors = FALSE, check.names = FALSE
  )
  rownames(tabla_coefs) <- NULL

  # --- Contrastes globales --------------------------------------------------
  gtest <- data.frame(
    Contraste = c(get_msg("cox_lr"), get_msg("cox_wald"), get_msg("cox_score")),
    Chi_cuadrado = round(c(su$logtest[1], su$waldtest[1], su$sctest[1]), decs),
    gl = c(su$logtest[2], su$waldtest[2], su$sctest[2]),
    p = sapply(c(su$logtest[3], su$waldtest[3], su$sctest[3]),
               function(p) ptxt(p, decs = decs, eq = 1)),
    stringsAsFactors = FALSE
  )
  rownames(gtest) <- NULL

  conc <- su$concordance
  aic <- stats::AIC(modelo)

  # --- Diagnostico de riesgos proporcionales --------------------------------
  ph <- tryCatch(survival::cox.zph(modelo), error = function(e) NULL)

  # --- Salida por consola --------------------------------------------------
  cat("\n")
  cat(get_msg("cox_title"), "\n")
  cat("----------------------------------------------------------------\n")
  cat(get_msg("info_muestral"), "\n\n")
  cat("  N total: ", n_total, "\n")
  cat("  Eventos: ", n_evento, "\n")
  cat("  Censurados: ", n_cens, "\n")
  cat("  Modelo: ", deparse(f), "\n\n", sep = "")

  cat(get_msg("coeficientes"), " (", get_msg("cox_hr"), ")\n", sep = "")
  print(tabla_coefs, row.names = FALSE)
  cat("\n")

  cat(get_msg("cox_global"), "\n")
  print(gtest, row.names = FALSE)
  cat("\n")

  cat(get_msg("cox_conc"), "\n")
  cat("  C-index = ", round(conc[1], decs), " (se = ", round(conc[2], decs), ")\n", sep = "")
  cat("  AIC = ", round(aic, decs), "\n\n", sep = "")

  if (!is.null(ph)) {
    cat(get_msg("ph_test"), "\n")
    ph_tabla <- as.data.frame(ph$table)
    ph_salida <- data.frame(
      Termino = rownames(ph_tabla),
      Chi_cuadrado = round(as.numeric(ph_tabla[, "chisq"]), decs),
      gl = as.numeric(ph_tabla[, "df"]),
      p = sapply(as.numeric(ph_tabla[, "p"]), function(p) ptxt(p, decs = decs, eq = 1)),
      stringsAsFactors = FALSE
    )
    print(ph_salida, row.names = FALSE)
    cat("\n")
  }

  # --- Grafico de la funcion de supervivencia ------------------------------
  if (grf) {
    .plot_cox(modelo, pred, plot)
  }

  invisible(modelo)
}

# -----------------------------------------------------------------------------
# Grafico de la funcion de supervivencia (global y/o ajustada) para un Cox
# -----------------------------------------------------------------------------
.plot_cox <- function(modelo, pred = NULL, plot = "adjusted") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(invisible(NULL))

  # Curvas a representar
  curvas <- list()

  # (1) Supervivencia global (Kaplan-Meier, sin ajustar)
  if (plot %in% c("overall", "both")) {
    s0 <- summary(survival::survfit(modelo$y ~ 1))
    curvas[["overall"]] <- data.frame(
      tiempo = s0$time,
      superv = s0$surv,
      grupo  = get_msg("cox_label_overall")
    )
  }

  # (2) Supervivencia ajustada (Cox)
  if (plot %in% c("adjusted", "both")) {
    hay_pred <- !is.null(pred)
    if (hay_pred) {
      if (!is.data.frame(pred)) pred <- as.data.frame(pred)
      sfit <- survival::survfit(modelo, newdata = pred)
      etiquetas <- apply(pred, 1, function(r) {
        paste(names(r), r, sep = " = ", collapse = ", ")
      })
    } else {
      sfit <- survival::survfit(modelo)
      etiquetas <- get_msg("cox_plot_basal")
    }

    s <- summary(sfit)
    surv_vals <- s$surv

    if (is.matrix(surv_vals)) {
      k <- ncol(surv_vals)
      for (j in seq_len(k)) {
        curvas[[paste0("adj", j)]] <- data.frame(
          tiempo = s$time,
          superv = as.numeric(surv_vals[, j]),
          grupo  = if (hay_pred) etiquetas[min(j, length(etiquetas))] else paste0(get_msg("cox_plot_basal"), " ", j)
        )
      }
    } else {
      curvas[["adj1"]] <- data.frame(
        tiempo = s$time,
        superv = as.numeric(surv_vals),
        grupo  = if (hay_pred) etiquetas[1] else get_msg("cox_plot_basal")
      )
    }
  }

  d <- do.call(rbind, curvas)
  d$grupo <- as.factor(d$grupo)

  if (plot == "both") {
    titulo <- get_msg("cox_plot_both")
  } else if (plot == "overall") {
    titulo <- get_msg("cox_plot_overall")
  } else {
    titulo <- if (!is.null(pred)) get_msg("cox_plot_ajustada") else get_msg("cox_plot_basal")
  }

  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$tiempo, y = .data$superv, color = .data$grupo)) +
    ggplot2::geom_step(size = 1) +
    ggplot2::labs(title = titulo,
                  x = get_msg("km_xlab"), y = get_msg("km_ylab_superv"),
                  color = "Curva") +
    ggplot2::theme_classic()

  suppressMessages(print(p))
  invisible(NULL)
}
