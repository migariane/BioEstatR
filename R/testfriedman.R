#' @title Test no parametrico de Friedman para mas de dos muestras relacionadas (medidas repetidas)
#' @description Contraste no parametrico para comparar tres o mas condiciones u ocasiones de
#'   medida sobre los mismos sujetos (medidas repetidas / bloques completos aleatorizados). Informa
#'   el estadistico de Friedman, el W de Kendall como tamano del efecto y, si se solicita, las
#'   comparaciones por pares (Wilcoxon apareado con correccion de Bonferroni). (Omision deliberada
#'   de tildes por compatibilidad)
#' @param ... vectores numericos de igual longitud, uno por condicion/ocasion de medida (al menos
#'   tres). El nombre del argumento, o la expresion pasada, se usa como etiqueta de la condicion.
#' @param postxh valor logico: si postxh=TRUE anade las comparaciones por pares. Por defecto = FALSE.
#' @param grf valor logico: si grf=TRUE anade un diagrama de cajas por condicion. Por defecto = TRUE.
#' @param alfa valor real < 1: error alfa. Por defecto = 0.05.
#' @param decs valor entero: precision decimal para la salida de resultados. Por defecto = 3.
#' @return Informe con estadisticos de orden por condicion, el resultado del test de Friedman, el
#'   W de Kendall y, opcionalmente, las comparaciones por pares.
#' @references Friedman, M. (1937). The use of ranks to avoid the assumption of normality implicit
#'   in the analysis of variance. Journal of the American Statistical Association, 32(200), 675-701.
#' @references Kendall, M. G., & Babington Smith, B. (1939). The problem of m rankings. Annals of
#'   Mathematical Statistics, 10(3), 275-287.
#' @importFrom stats friedman.test complete.cases wilcox.test p.adjust median quantile
#' @importFrom ggplot2 aes ggplot geom_boxplot labs
#' @export testfriedman
#' @examples
#' t0 <- c(10, 12, 9, 11, 13, 8, 14, 10, 9, 12)
#' t1 <- c(12, 13, 10, 12, 14, 9, 16, 11, 10, 14)
#' t2 <- c(15, 16, 12, 15, 17, 11, 18, 13, 12, 16)
#' testfriedman(t0, t1, t2)
#' testfriedman(t0, t1, t2, postxh = TRUE, grf = FALSE)
testfriedman <- function(..., postxh = FALSE, grf = TRUE, alfa = 0.05, decs = 3) {

  datos_lista <- list(...)
  etiquetas <- vapply(substitute(list(...))[-1], deparse, character(1))
  if (!is.null(names(datos_lista))) {
    con_nombre <- names(datos_lista) != ""
    etiquetas[con_nombre] <- names(datos_lista)[con_nombre]
  }

  k <- length(datos_lista)
  if (k < 3) stop("Se necesitan al menos tres condiciones/ocasiones de medida")
  n_obs <- vapply(datos_lista, length, integer(1))
  if (length(unique(n_obs)) != 1) {
    stop("Todos los vectores deben tener la misma longitud (mismos sujetos)")
  }

  mat <- do.call(cbind, datos_lista)
  colnames(mat) <- etiquetas
  completos <- complete.cases(mat)
  n_ini <- nrow(mat)
  mat <- mat[completos, , drop = FALSE]
  n <- nrow(mat)
  if (n < 3) stop("Se necesitan al menos tres sujetos con datos completos en todas las condiciones")

  ft <- friedman.test(mat)
  ft$data.name <- paste(etiquetas, collapse = ", ")

  # W de Kendall: W = chi2 / (n*(k-1))
  w_kendall <- unname(ft$statistic / (n * (k - 1)))

  resumen_df <- data.frame(
    Condicion = etiquetas,
    n = n,
    Mediana = roundf(apply(mat, 2, median), decs),
    Q1 = roundf(apply(mat, 2, quantile, 0.25), decs),
    Q3 = roundf(apply(mat, 2, quantile, 0.75), decs)
  )

  ptxt <- ifelse(ft$p.value < 0.001, "< 0.001", paste0("= ", roundf(ft$p.value, decs)))

  cat("\n")
  cat("Test de Friedman para", k, "muestras relacionadas (medidas repetidas) \n")
  cat("--------------------------------------------------------------------\n")
  cat("# Informacion muestral ---\n\n")
  print(resumen_df, row.names = FALSE)
  if (n < n_ini) cat("\n", "Sujetos completos: ", n, " de ", n_ini, "\n", sep = "")
  cat("\n")
  cat("# Test ---\n\n")
  cat("  chi2 = ", roundf(unname(ft$statistic), decs), "; df = ", ft$parameter,
      "; p ", ptxt, "\n", sep = "")
  cat("\n")
  cat("# Tamano del efecto ---\n\n")
  cat("  W de Kendall = ", roundf(w_kendall, decs),
      "  (criterio: 0.1 pequeno; 0.3 mediano; >0.5 grande)\n", sep = "")

  if (postxh) {
    cat("\n")
    cat("# Comparaciones por pares (Wilcoxon apareado, Bonferroni) ---\n\n")
    pares <- combn(k, 2)
    pvals <- apply(pares, 2, function(ix) {
      wilcox.test(mat[, ix[1]], mat[, ix[2]], paired = TRUE)$p.value
    })
    pvals_adj <- p.adjust(pvals, method = "bonferroni")
    comp_df <- data.frame(
      Comparacion = apply(pares, 2, function(ix) paste(etiquetas[ix[1]], "vs", etiquetas[ix[2]])),
      p_ajustado = roundf(pvals_adj, decs)
    )
    print(comp_df, row.names = FALSE)
  }

  if (grf) {
    df_largo <- data.frame(
      valor = as.vector(mat),
      condicion = factor(rep(etiquetas, each = n), levels = etiquetas)
    )
    gg <- ggplot(df_largo, aes(x = condicion, y = valor)) +
      geom_boxplot() +
      labs(x = "Condicion", y = "Valor")
    suppressMessages(print(gg))
  }

  invisible(list(friedman = ft, w_kendall = w_kendall, resumen = resumen_df))
}
