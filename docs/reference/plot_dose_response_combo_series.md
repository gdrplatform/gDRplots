# Plot dose-response curves of a co-dilution or co-treatment drug pair

Draws one panel per cell line with the curves of one drug pair of a
combination experiment:

- `layout = "codilution"`: the pair at one dose ratio, along the total
  concentration of both drugs, next to each drug alone;

- `layout = "cotreatment"`: the diluted drug alone and at each fixed
  concentration of the other drug.

A curve has the same colour in every panel and the panels share one
legend. A cell line without data for the pair is left out with a
warning. The argument names follow
[`plot_dose_response_combo`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_combo.md).

## Usage

``` r
plot_dose_response_combo_series(
  dt_metrics,
  dt_average,
  drug1_name,
  drug2_name,
  cellline_name_vec,
  layout = "codilution",
  ratio = NULL,
  fixed_drug = "drug_2",
  normalization_type = "GR",
  colors_vec = NULL,
  fit_source = "gDR",
  ncol = 3L
)
```

## Arguments

- dt_metrics:

  data.table representing data from the `Metrics` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Metrics")` and combination
  `SummarizedExperiment`

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged")` and combination
  `SummarizedExperiment`

- drug1_name:

  string with the name of drug 1 of the pair (identifier `DrugName`)

- drug2_name:

  string with the name of drug 2 of the pair (identifier `DrugName_2`)

- cellline_name_vec:

  character vector with the cell lines to plot, one panel each

- layout:

  string with the layout of the pair, `"codilution"` or `"cotreatment"`
  (see
  [`gDRutils::get_combo_layout`](https://gdrplatform.github.io/gDRstyle/reference/get_combo_layout.html))

- ratio:

  numeric dose ratio (drug 2 / drug 1) of a co-dilution; can be `NULL`
  when the pair has one ratio. Ratios are compared after the rounding of
  the co-dilution fits,
  `gDRutils::round_concentration(ratio, ndigit = 1)`. Used only with
  `layout = "codilution"`.

- fixed_drug:

  string with the drug held at fixed concentrations in a co-treatment,
  `"drug_2"` (default) or `"drug_1"`. Used only with
  `layout = "cotreatment"`.

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- colors_vec:

  character vector of colors (name or hex value), matched to the curves
  by position, or by name if fully named; missing entries fall back to
  the default palette. By default the co-dilution curves take the
  default palette
  ([`get_qual_colors`](https://gdrplatform.github.io/gDRplots/reference/get_qual_colors.md))
  and the co-treatment curves the palette of the co-treatment curves of
  [`plot_dose_response_combo`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_combo.md),
  from dark (the diluted drug alone) to light (the highest fixed
  concentration).

- fit_source:

  string source name for metrics

- ncol:

  integer number of columns of panels

## Value

`patchwork` object with one panel per cell line

## Examples

``` r
se <- gDRutils::get_synthetic_data("combo_2dose_nonoise")[[gDRutils::get_supported_experiments("combo")]]
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics")
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged")
plot_dose_response_combo_series(dt_metrics,
                                dt_average,
                                drug1_name = "drug_002",
                                drug2_name = "drug_026",
                                cellline_name_vec = unique(dt_metrics[["CellLineName"]]),
                                layout = "cotreatment",
                                normalization_type = "RV")


se <- gDRutils::get_synthetic_data("combo_matrix_small")[[gDRutils::get_supported_experiments("combo")]]
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics")
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged")
plot_dose_response_combo_series(dt_metrics,
                                dt_average,
                                drug1_name = "drug_004",
                                drug2_name = "drug_021",
                                cellline_name_vec = unique(dt_metrics[["CellLineName"]]),
                                layout = "codilution",
                                ratio = 1,
                                normalization_type = "RV")

```
