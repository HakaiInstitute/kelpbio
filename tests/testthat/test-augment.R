test_that("augment appends fitted and residual columns matching the methods", {
  a <- augment(weight_nereo_fit)
  expect_true(all(c("fitted", "residual") %in% names(a)))
  expect_false(any(c("lower", "upper") %in% names(a)))
  expect_equal(nrow(a), nrow(weight_nereo_fit$data))
  # The deviance residual, not weight - fitted.
  expect_equal(a$fitted, fitted(weight_nereo_fit))
  expect_equal(a$residual, residuals(weight_nereo_fit))
})

test_that("augment output matches its snapshot", {
  expect_snapshot_data(
    augment(cover_calibration_nereo_fit),
    "cover-calibration-nereo"
  )
})

test_that("augment of a zero-row fit errors naming augment()", {
  fit0 <- weight_nereo_fit
  fit0$data <- fit0$data[0, ]
  expect_snapshot(error = TRUE, augment(fit0))
})
