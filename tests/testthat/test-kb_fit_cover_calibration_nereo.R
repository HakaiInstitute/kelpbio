input <- function() calibration_input(cover_calibration_nereo_fit)

test_that("kb_fit_cover_calibration_nereo returns a correctly-structured object", {
  skip_on_cran()
  withr::local_seed(1)
  survey <- subset(data_survey_in_situ_sim_nereo, as.integer(site) <= 4)
  biomass <- kb_predict_biomass_in_situ(
    fit_weight_sim_nereo,
    fit_size_sim_nereo,
    survey,
    progress = "none"
  )
  fit <- kb_fit_cover_calibration_nereo(
    biomass,
    chains = 2,
    niters = 100,
    cores = 2,
    progress = "none",
    seed = 1
  )
  expect_s3_class(
    fit,
    c("kb_fit_cover_calibration_nereo", "kb_fit_cover_calibration", "kb_fit")
  )
  expect_named(fit, c("draws", "diagnostics", "data", "meta"))
  expect_setequal(
    posterior::variables(fit$draws),
    c(
      "cover_slope",
      "biomass_floor",
      "tide_height_slope",
      "cv_residual",
      if (fit$meta$presence_on) c("presence_intercept", "presence_cover_slope"),
      "sd_site",
      "sd_year",
      "site_effect",
      "year_effect"
    )
  )
  expect_equal(niterations(fit), 100L)
})

test_that("the fit records the species, response, predictor, and no site:year", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  fit <- kb_fit_cover_calibration_nereo(input(), progress = "none")
  expect_identical(fit$meta$species, "nereocystis")
  expect_identical(fit$meta$response, "biomass_kg_m2")
  # curves run over tide-corrected cover, which the stored data hold
  expect_identical(fit$meta[["predictor"]], "cover")
  expect_identical(fit$meta$predictor_range, c(0, 1))
  expect_identical(fit$meta$informative_priors, "tide_height_slope")
  expect_false(fit$meta$site_year_on)
  expect_identical(fit$meta$terms$random, c("site_effect", "year_effect"))
})

test_that("the stored data hold each survey's cover at the median tide slope", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  data <- input()
  data$canopy_area_m2[1] <- 0
  fit <- kb_fit_cover_calibration_nereo(data, progress = "none")
  slope <- stats::median(posterior::draws_of(fit$draws$tide_height_slope))
  expected <- pmin(
    fit$data$canopy_area_m2 / (1 - slope * fit$data$canopy_tide_height_m),
    fit$data$plot_area_m2
  ) /
    fit$data$plot_area_m2
  expect_equal(fit$data$cover, expected)
  expect_identical(fit$data$cover[1], 0)
  expect_true(all(fit$data$cover >= 0 & fit$data$cover <= 1))
})

test_that("surveys without plot cover are not fitted, with a message", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  data <- input()
  data[1, c("plot_area_m2", "canopy_area_m2", "canopy_tide_height_m")] <- NA
  expect_snapshot(fit <- kb_fit_cover_calibration_nereo(data))
  expect_equal(nobs(fit), nrow(data) - 1L)
  expect_no_message(kb_fit_cover_calibration_nereo(data, progress = "none"))
})

test_that("surveys with canopy above 2 m tide warn at fit time", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  data <- input()
  expect_no_warning(kb_fit_cover_calibration_nereo(data, progress = "none"))
  data$canopy_tide_height_m[1] <- 3.5
  expect_warning(
    kb_fit_cover_calibration_nereo(data, progress = "none"),
    "above 2 m"
  )
})

test_that("an empty survey switches the presence part on, for either species", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  data <- input()
  expect_true(any(posterior::draws_of(data$biomass_kg_m2) == 0))
  fit <- kb_fit_cover_calibration_nereo(data, progress = "none")
  expect_true(fit$meta$presence_on)
  expect_true(all(
    c("presence_intercept", "presence_cover_slope") %in% fit$meta$terms$fixed
  ))
  expect_identical(
    capture_stan_data(cover_calibration_nereo_fit)$stan_data$presence_on,
    1L
  )

  occupied <- data[colSums(posterior::draws_of(data$biomass_kg_m2)) > 0, ]
  fit <- kb_fit_cover_calibration_nereo(occupied, progress = "none")
  expect_false(fit$meta$presence_on)
  expect_false(any(
    c("presence_intercept", "presence_cover_slope") %in% fit$meta$terms$fixed
  ))
})

test_that("empty surveys all below the occupied surveys in cover warn", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  data <- input()
  empty <- colSums(posterior::draws_of(data$biomass_kg_m2)) == 0
  data$canopy_area_m2[empty] <- 0
  expect_warning(
    kb_fit_cover_calibration_nereo(data, progress = "none"),
    "presence_cover_slope"
  )
  data$canopy_area_m2[empty] <- data$plot_area_m2[empty]
  expect_no_warning(kb_fit_cover_calibration_nereo(data, progress = "none"))
})

test_that("prior_only switches the likelihood off in the Stan data", {
  expect_identical(
    capture_stan_data(cover_calibration_nereo_fit)$stan_data$prior_only,
    0L
  )
  expect_identical(
    capture_stan_data(
      cover_calibration_nereo_fit,
      prior_only = TRUE
    )$stan_data$prior_only,
    1L
  )
})

test_that("zero-row data is accepted under prior_only", {
  skip_on_cran()
  fit <- kb_fit_cover_calibration_nereo(
    input()[0, ],
    prior_only = TRUE,
    chains = 1,
    niters = 100,
    cores = 1,
    progress = "none",
    seed = 1
  )
  expect_s3_class(fit, "kb_fit_cover_calibration_nereo")
})

test_that("data and prior errors name kb_fit_cover_calibration_nereo()", {
  local_fit_stan_stub(cover_calibration_nereo_fit)
  err <- expect_error(
    kb_fit_cover_calibration_nereo(
      data.frame(site = "a", year = "2020"),
      progress = "none"
    ),
    "biomass_kg_m2"
  )
  expect_identical(err$call[[1]], quote(kb_fit_cover_calibration_nereo))
  err <- expect_error(
    kb_fit_cover_calibration_nereo(
      input(),
      priors = list(nope = kb_prior_normal(0, 1)),
      progress = "none"
    ),
    "Unknown prior"
  )
  expect_identical(err$call[[1]], quote(kb_fit_cover_calibration_nereo))
})
