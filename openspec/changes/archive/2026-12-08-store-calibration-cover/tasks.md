## 1. Stored cover

- [x] 1.1 In `R/fit_cover_calibration_model.R`, after sampling, add `cover` to the stored data: each survey's tide-corrected canopy at the posterior median tide slope, capped at its plot area and zero for zero canopy, over its plot area, reusing the model's tide correction rather than a second formula
- [x] 1.2 Keep `cover` out of predictions at the observed surveys (`kb_predict_cover_calibration(fit)`), so their default plot is unchanged, and out of the `new_data` range check
- [x] 1.3 Document the returned `data` columns (`biomass_kg_m2`, `biomass_sd_kg_m2`, `cover`) in the roxygen of `kb_fit_cover_calibration_nereo()` and `kb_fit_cover_calibration_macro()`, saying `cover` is a point value for plotting
- [x] 1.4 Rebuild the pre-fits and fixtures by running `data-raw/fit_cover_calibration_sim_*.R` and `tests/testthat/fixtures/make-fixtures.R cover_calibration` before `scripts/build.R` (its install knits the vignettes, which need the new column, before `--fits` rebuilds the pre-fits)

## 2. Tests

- [x] 2.1 Test that a fitted calibration's data have `cover` in 0 to 1, equal to the correction at the posterior median slope, capped at full cover, and zero for a survey with no canopy
- [x] 2.2 Run `Rscript scripts/build.R`; report the snapshot diffs that print a calibration fit's data and leave the `.new` files for review (`_snaps/augment/cover-calibration-nereo.new.csv` gains `cover`; `fitted` and `residual` unchanged)
- [ ] 2.3 Accept the `augment` snapshot after review

## 3. Reader docs

- [x] 3.1 `kb_plot_predictions()` example: overlay `fit$data` (`cover`, `biomass_kg_m2`) on the cover calibration curve
- [x] 3.2 `vignettes/kelpbio.Rmd`, Cover calibration section: keep the general curve, then add an example of the curves by site with the observed surveys as a layer, with one sentence that the fit's data hold each survey's tide-corrected cover, linking to the Methods article's cover calibration formula

## 4. Close

- [x] 4.1 `openspec validate store-calibration-cover --strict`
- [ ] 4.2 Archive with `openspec archive store-calibration-cover --yes` before review of the `dev` to `main` pull request
- [ ] 4.3 Note for kelpbiodata: refit its cover calibration reference fits so their data carry `cover`
