test_that("testfriedman works", {
  t0 <- c(10, 12, 9, 11, 13, 8, 14, 10, 9, 12)
  t1 <- c(12, 13, 10, 12, 14, 9, 16, 11, 10, 14)
  t2 <- c(15, 16, 12, 15, 17, 11, 18, 13, 12, 16)
  res <- testfriedman(t0, t1, t2, grf = FALSE)
  expect_s3_class(res$friedman, "htest")
  expect_true(res$w_kendall >= 0 && res$w_kendall <= 1)
})
