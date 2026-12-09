test_that("kaplan_meier devuelve un survfit y coincide con survival::survfit", {
  data(osteo)
  res <- kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo, grf = FALSE)
  expect_s3_class(res, "survfit")
  ref <- survival::survfit(survival::Surv(osteo$tiempo_osteo, osteo$evento_osteo) ~ 1)
  expect_equal(res$surv, ref$surv)
  expect_equal(res$cumhaz, ref$cumhaz)
})

test_that("kaplan_meier con grupo incluye el log-rank", {
  data(osteo)
  out <- capture.output(kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo,
                                     group = osteo$sexo, grf = FALSE))
  expect_true(any(grepl("log-rank", out)))
})

test_that("kaplan_meier muestra la incidencia acumulada de Nelson-Aalen", {
  data(osteo)
  out <- capture.output(kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo, grf = FALSE))
  expect_true(any(grepl("inc_acum|Incidencia|Nelson", out)))
})

test_that("kaplan_meier valida la entrada", {
  expect_error(kaplan_meier(1:5, c(0, 1, 0, 1)))
  expect_error(kaplan_meier(c(1, 2, NA), c(0, 1, 0)))
  expect_error(kaplan_meier(c(1, 2, 3), c(0, 2, 1)))
  expect_error(kaplan_meier(c(-1, 2, 3), c(0, 1, 1)))
})

test_that("kaplan_meier metodo Aalen-Nelson devuelve incidencia acumulada", {
  data(osteo)
  res <- kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo, metodo = "na", grf = FALSE)
  expect_s3_class(res, "survfit")
  out <- capture.output(kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo,
                                     metodo = "na", grf = FALSE))
  expect_true(any(grepl("Aalen|incidencia acumulada", out)))
  expect_error(kaplan_meier(osteo$tiempo_osteo, osteo$evento_osteo, metodo = "xx"))
})
