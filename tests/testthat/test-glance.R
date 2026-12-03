test_that("glance returns a one-row summary with the reportable core columns", {
  g <- glance(weight_nereo_fit)
  expect_equal(nrow(g), 1L)
  expect_named(
    g,
    c(
      "n",
      "K",
      "nchains",
      "niters",
      "nthin",
      "ess_bulk",
      "ess_tail",
      "rhat",
      "perc_divergent",
      "converged"
    )
  )
  expect_type(g$converged, "logical")
  expect_equal(g$n, nobs(weight_nereo_fit))
  expect_equal(g$K, nrow(tidy(weight_nereo_fit)))
})

test_that("glance's converged column agrees with kb_converged()", {
  # Guard against tibble() data-masking the rhat/ess thresholds to the columns.
  expect_equal(
    glance(weight_nereo_fit)$converged,
    kb_converged(weight_nereo_fit)
  )
  expect_equal(
    glance(weight_nereo_fit, rhat = 1.001, ess = 1e6)$converged,
    kb_converged(weight_nereo_fit, rhat = 1.001, ess = 1e6)
  )
  # Only the divergence gate fails, so agreement needs the threshold forwarded.
  fit <- weight_nereo_fit
  fit$diagnostics$perc_divergent <- 0.5
  expect_false(
    glance(fit, rhat = Inf, ess = 0, max_perc_divergent = 0.1)$converged
  )
  expect_true(
    glance(fit, rhat = Inf, ess = 0, max_perc_divergent = 1)$converged
  )
})

test_that("glance reports NA rather than -Inf when no diagnostic is finite", {
  fit <- weight_nereo_fit
  fit$diagnostics$summary$rhat <- NA_real_
  fit$diagnostics$summary$ess_bulk <- NA_real_
  fit$diagnostics$summary$ess_tail <- NA_real_
  g <- expect_no_warning(glance(fit))
  expect_true(is.na(g$rhat))
  expect_true(is.na(g$ess_bulk))
  expect_true(is.na(g$ess_tail))
})

test_that("argument errors name glance()", {
  err <- expect_error(glance(weight_nereo_fit, rhat = "a"))
  expect_identical(err$call[[1]], quote(glance))
  err <- expect_error(glance(weight_nereo_fit, rhat = 0.5))
  expect_identical(err$call[[1]], quote(glance))
})

test_that("glance output matches its snapshot for every model", {
  for (name in names(fixture_fits)) {
    expect_snapshot_data(glance(fixture_fits[[name]]), name)
  }
})
