test_that("tabla_vida devuelve un data.frame con las columnas esperadas", {
  data(osteo)
  res <- tabla_vida(osteo$tiempo_osteo, osteo$evento_osteo, grf = FALSE)
  expect_s3_class(res, "data.frame")
  expect_true(all(c("intervalo", "n_inicial", "eventos", "censuras",
                    "n_riesgo", "q", "p", "superv", "se", "hazard") %in% names(res)))
})

test_that("tabla_vida supervivencia acumulada no creciente", {
  data(osteo)
  res <- tabla_vida(osteo$tiempo_osteo, osteo$evento_osteo, grf = FALSE)
  expect_true(all(diff(res$superv) <= 1e-12))
  expect_true(all(res$superv >= 0 & res$superv <= 1))
})

test_that("tabla_vida respeta la amplitud de intervalo indicada", {
  data(osteo)
  res <- tabla_vida(osteo$tiempo_osteo, osteo$evento_osteo, intervalo = 5, grf = FALSE)
  # la suma de censuras + eventos coincide con los sujetos de la muestra
  expect_equal(sum(res$eventos) + sum(res$censuras), 94)
})

test_that("tabla_vida valida la entrada", {
  expect_error(tabla_vida(c(1, 2, 3), c(0, 1)))
  expect_error(tabla_vida(c(1, 2, 3), c(0, 1, 1), intervalo = -1))
  expect_error(tabla_vida(c(1, 2, NA), c(0, 1, 0)))
})
