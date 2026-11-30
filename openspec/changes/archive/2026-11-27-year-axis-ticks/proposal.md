## Why

`kb_plot_predictions()` draws `year` on a discrete axis, so every year gets a tick label.
Across the 7 to 11 years of the Hakai Institute data, the labels overlap in narrow facet panels and cannot be read, and the same happens to site names when 15 or more sites share the x-axis.

## What Changes

- A year x-axis whose years are all whole numbers SHALL be continuous, with whole-number ticks and no thousands separator, so years without predictions show as gaps; tick labels that would overlap in a narrow panel are dropped.
- A year x-axis that is not all whole numbers, such as one with a new level `"unknown"`, SHALL stay discrete and drop overlapping tick labels.
- Any other non-numeric x-axis, such as site, SHALL keep every tick label on two staggered rows, since a dropped site label cannot be inferred from its neighbours.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `predictions`: the `Plot predictions` requirement.

## Non-goals

- No change to the predictions table: `year` stays a factor there.
- No angled labels or theme settings: the plot still sets no theme.
- `site` and other grouping columns are never converted to numbers, even when their labels are whole numbers.

## Impact

- `R/kb_plot_predictions.R` and its tests; the `vdiffr` snapshots with year on the x-axis change.
