test_that("rcox devuelve un coxph y coincide con survival::coxph", {
  data(osteo)
  res <- rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc,
              data = osteo, grf = FALSE)
  expect_s3_class(res, "coxph")
  ref <- survival::coxph(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc,
                         data = osteo)
  expect_equal(stats::coef(res), stats::coef(ref))
})

test_that("rcox informa hazard ratios y el test de proporcionalidad", {
  data(osteo)
  out <- capture.output(rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ imc,
                             data = osteo, grf = FALSE))
  expect_true(any(grepl("HR", out)))
  expect_true(any(grepl("Schoenfeld|proporcionales", out)))
  expect_true(any(grepl("C-index", out)))
})

test_that("rcox admite graficos con perfiles de prediccion", {
  data(osteo)
  perfiles <- data.frame(edad = c(25, 50), imc = c(22, 30))
  expect_error(
    capture.output(rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc,
                        data = osteo, pred = perfiles, grf = FALSE)),
    NA)
})

test_that("rcox valida la entrada", {
  expect_error(rcox(imc ~ edad))
  expect_error(rcox("no es una formula"))
})

test_that("rcox admite los tipos de grafico overall/ajustado/ambos", {
  data(osteo)
  for (pt in c("overall", "adjusted", "both")) {
    expect_error(
      capture.output(rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc,
                          data = osteo, plot = pt, grf = FALSE)),
      NA)
  }
})
