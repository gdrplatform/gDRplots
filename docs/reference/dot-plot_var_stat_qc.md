# Lollipop plot for a metric of the fits of one cell line

Lollipop plot for a metric of the fits of one cell line

## Usage

``` r
.plot_var_stat_qc(
  dt_assay,
  cl_name,
  cl_clid,
  metric,
  normalization_type,
  with_table
)
```

## Arguments

- dt_assay:

  data.table with the rows of the `Metrics` assay of one normalization
  type and one fit source

- cl_name:

  string cell line name to be plotted (Cell Line Name)

- cl_clid:

  cell line identifier of `cl_name`, for the title

- metric:

  string with variable name to be plotted; it has to be in `dt_assay`

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- with_table:

  logical whether table with metric values should be shown next to the
  plot

## Value

`ggplot` object, see
[`plot_var_stat_qc`](https://gdrplatform.github.io/gDRplots/reference/plot_var_stat_qc.md)
