canopy <- function(...) {
  data.frame(
    site = c("a", "a", "b"),
    year = c("2021", "2021", "2022"),
    canopy_area_m2 = c(1200, 0, 800),
    canopy_tide_height_m = c(0.4, 1.1, 0.8),
    classified_area_m2 = c(5000, 5000, 3000),
    ...
  )
}

test_that("valid canopy maps pass silently and are returned", {
  expect_silent(kb_check_data_survey_canopy(canopy()))
  expect_identical(kb_check_data_survey_canopy(canopy()), canopy())
  expect_silent(kb_check_data_survey_canopy(transform(canopy(), year = 2021)))
  expect_silent(kb_check_data_survey_canopy(canopy(region = "north")))
})

test_that("the simulated canopy maps pass", {
  expect_silent(kb_check_data_survey_canopy(data_survey_canopy_sim_nereo))
  expect_silent(kb_check_data_survey_canopy(data_survey_canopy_sim_macro))
})

test_that("a canopy larger than its classified area errors", {
  maps <- transform(canopy(), canopy_area_m2 = 6000)
  expect_snapshot(kb_check_data_survey_canopy(maps), error = TRUE)
})

test_that("a missing or invalid column errors naming it", {
  for (col in c(
    "site",
    "year",
    "canopy_area_m2",
    "canopy_tide_height_m",
    "classified_area_m2"
  )) {
    expect_error(
      kb_check_data_survey_canopy(canopy()[setdiff(names(canopy()), col)]),
      col
    )
  }
  expect_error(
    kb_check_data_survey_canopy(transform(canopy(), canopy_area_m2 = -1)),
    "canopy_area_m2"
  )
  expect_error(
    kb_check_data_survey_canopy(transform(canopy(), canopy_tide_height_m = NA)),
    "canopy_tide_height_m"
  )
  expect_error(
    kb_check_data_survey_canopy(transform(canopy(), classified_area_m2 = 0)),
    "classified_area_m2"
  )
  expect_error(
    kb_check_data_survey_canopy(transform(canopy(), year = 2021.5)),
    "year"
  )
})

test_that("errors name the data", {
  maps <- transform(canopy(), canopy_area_m2 = 6000)
  expect_error(kb_check_data_survey_canopy(maps), "`maps`")
  expect_error(
    kb_check_data_survey_canopy(maps, x_name = "`canopy sheet`"),
    "canopy sheet"
  )
})

test_that("implausible units warn", {
  expect_warning(
    kb_check_data_survey_canopy(transform(
      canopy(),
      canopy_tide_height_m = c(40, 110, 80)
    )),
    "canopy_tide_height_m"
  )
})

test_that("maps of a site-year covering different areas warn", {
  maps <- transform(canopy(), classified_area_m2 = c(5000, 2000, 3000))
  expect_warning(kb_check_data_survey_canopy(maps), "a:2021")
})
