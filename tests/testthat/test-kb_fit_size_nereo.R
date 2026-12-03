test_that("kb_fit_size_nereo returns a correctly-structured object", {
  skip_on_cran()
  d <- droplevels(subset(
    data_size_sample_sim_nereo,
    as.integer(site) <= 2 & as.character(year) %in% c("2020", "2025")
  ))
  fit <- kb_fit_size_nereo(
    d,
    chains = 2,
    niters = 100,
    cores = 2,
    progress = "none",
    seed = 1
  )
  expect_s3_class(fit, c("kb_fit_size_nereo", "kb_fit_size", "kb_fit"))
  expect_named(fit, c("draws", "diagnostics", "data", "meta"))
  expect_setequal(
    posterior::variables(fit$draws),
    c(
      "intercept",
      "shape",
      "sd_site",
      "sd_year",
      "sd_site_year",
      "site_effect",
      "year_effect",
      "site_year_effect"
    )
  )
  expect_equal(niterations(fit), 100L)
})

test_that("the fit records the species, response, and no predictor", {
  local_fit_stan_stub(size_nereo_fit)
  fit <- kb_fit_size_nereo(size_nereo_fit$data, progress = "none")
  expect_identical(fit$meta$species, "nereocystis")
  expect_identical(fit$meta$response, "diameter_mm")
  expect_null(fit$meta[["predictor"]])
  expect_true(fit$meta$site_year_on)
  expect_true("sd_site_year" %in% fit$meta$terms$fixed)
})

test_that("single-year data fit the site:year effect with an aliasing warning", {
  local_fit_stan_stub(size_nereo_fit)
  d <- droplevels(subset(size_nereo_fit$data, as.character(year) == "2025"))
  expect_warning(
    fit <- kb_fit_size_nereo(d, progress = "none"),
    "cannot be separated from the site effect"
  )
  expect_true(fit$meta$site_year_on)
  expect_true("sd_site_year" %in% fit$meta$terms$fixed)
  expect_true("site_year_effect" %in% fit$meta$terms$random)
})

test_that("prior_only switches the likelihood off in the Stan data", {
  expect_identical(capture_stan_data(size_nereo_fit)$stan_data$prior_only, 0L)
  expect_identical(
    capture_stan_data(size_nereo_fit, prior_only = TRUE)$stan_data$prior_only,
    1L
  )
})

test_that("zero-row data is accepted under prior_only", {
  skip_on_cran()
  fit <- kb_fit_size_nereo(
    data_size_sample_sim_nereo[0, ],
    prior_only = TRUE,
    chains = 1,
    niters = 100,
    cores = 1,
    progress = "none",
    seed = 1
  )
  expect_s3_class(fit, "kb_fit_size_nereo")
})

test_that("data and prior errors name kb_fit_size_nereo()", {
  local_fit_stan_stub(size_nereo_fit)
  err <- expect_error(
    kb_fit_size_nereo(data.frame(site = "a", year = "2020"), progress = "none"),
    "diameter_mm"
  )
  expect_identical(err$call[[1]], quote(kb_fit_size_nereo))
  err <- expect_error(
    kb_fit_size_nereo(
      data_size_sample_sim_nereo,
      priors = list(nope = kb_prior_normal(0, 1)),
      progress = "none"
    ),
    "Unknown prior"
  )
  expect_identical(err$call[[1]], quote(kb_fit_size_nereo))
})
