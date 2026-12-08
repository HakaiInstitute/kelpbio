## Why

Cover calibration curves from `kb_predict_cover_calibration()` with `kb_new_data()` run over tide-corrected plot cover, `cover`, but the fit's data do not hold that column.
To overlay the observed surveys on the curves, as the Get started article does for the weight model, users have to rebuild the tide correction themselves: the posterior tide slope, the division by one minus the slope times the tide height, the cap at the plot area, and zero cover for zero canopy.
That is easy to get wrong, and it is the only fit whose predictor is not a column of its data.

## What Changes

- A cover calibration fit's stored data gain a `cover` column: each survey's tide-corrected plot cover, a proportion of the plot (0 to 1), computed with the posterior median tide slope, the same correction and cap as the model.
- The `kb_plot_predictions()` example and the Get started article's cover calibration section overlay the observed surveys on the calibration curve from the fit's data.
- The bundled cover calibration pre-fits are rebuilt so their data carry the column.
- `augment()` of a cover calibration fit, which returns the fit's data, gains the `cover` column. Predictions at the observed surveys, `kb_predict_cover_calibration(fit)`, do not, so their default plot is unchanged.

## Non-goals

- A change to the cover calibration model, its priors, or any prediction.
- Carrying the tide slope's uncertainty into the stored cover: it is a point value for plotting, while the model corrects each draw.
- A separate helper to compute cover for arbitrary rows, or observed values in the output of `kb_predict_cover_calibration()`: the stored column follows the pattern of the weight fits, whose predictor is a column of the stored data.
- Storing the derived response of the wet/dry, carbon, or nitrogen fits (dry:wet ratio, carbon or nitrogen fraction), which is fixed arithmetic on their data and has no curve to overlay.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `fitting`: "Input data" states that the cover calibration fit stores each survey's tide-corrected `cover` alongside the mean and SD of its biomass.

## Impact

- `R/fit_cover_calibration_model.R` (the stored data), the roxygen of `kb_fit_cover_calibration_nereo()` and `kb_fit_cover_calibration_macro()` (the returned `data`), and the `kb_plot_predictions()` example.
- `vignettes/kelpbio.Rmd` (cover calibration section).
- Bundled pre-fits `fit_cover_calibration_sim_nereo` and `fit_cover_calibration_sim_macro` and test fixtures, rebuilt with `--fits=cover_calibration`; snapshots that print a calibration fit's data.
- kelpbiodata's cover calibration reference fits carry the column only once refitted; kelpbioshiny can then overlay observed surveys on its calibration figure.
