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
  ncol = 3L,
  experiment_type = NULL
)
```

## Arguments

- dt_metrics:

  data.table representing data from the `Metrics` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)`
  and combination `SummarizedExperiment`

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)`
  and combination `SummarizedExperiment`

- drug1_name:

  string with the name of drug 1 of the pair (identifier `DrugName`)

- drug2_name:

  string with the name of drug 2 of the pair (identifier `DrugName_2`)

- cellline_name_vec:

  character vector with the cell lines to plot, one panel each

- layout:

  string with the layout of the pair, `"codilution"` or `"cotreatment"`
  (see
  [`gDRutils::get_combo_layout`](https://gdrplatform.github.io/gDRutils/reference/get_combo_layout.html))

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

- experiment_type:

  string with the name or the key of an experiment type registered in
  gDRutils (for example `"combination"` or `"combo"`), to label the
  response axis with the label that the type declares for
  `normalization_type`; see
  [`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md)

## Value

`patchwork` object with one panel per cell line

## Concentration unit

The units are read from the unit columns of `dt_metrics` and
`dt_average`
(`gDRutils::get_unit_columns(c("concentration", "concentration2"))`),
which
`gDRutils::convert_se_assay_to_dt(se, assay_name, include_units = TRUE)`
adds from the units that are stored with `se`. The label of the
concentration axis has the unit of the drug that is diluted: the diluted
drug of a co-treatment, and each drug alone of a co-dilution. The title
of the legend of a co-treatment has the unit of the fixed drug. A
co-dilution pair is drawn along the sum of both concentrations, which
needs one unit: a pair whose drugs have different units is an error that
asks for a conversion
([`gDRutils::convert_concentration()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)).
The numbers are not converted. A table without the unit columns is
plotted as micromolar, with one warning per R session; see
[`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md).
The unit is assumed in the same way when only one of `dt_metrics` and
`dt_average` has the unit columns.

## Errors

A co-dilution pair whose concentrations are in more than one unit, as
when its drugs have different units, is an error of class
`gDRplots_mixed_units` (also of classes `error` and `condition`), with a
message that asks for a conversion
([`gDRutils::convert_concentration()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)).
A caller can handle this case with
`tryCatch(..., gDRplots_mixed_units = function(e) ...)`; any other error
is not of this class.

## Examples

``` r
se <- gDRutils::get_synthetic_data("combo_2dose_nonoise")[[gDRutils::get_supported_experiments("combo")]]
rd <- SummarizedExperiment::rowData(se)
drugs <- unique(c(rd[["Gnumber"]], rd[["Gnumber_2"]]))
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
plot_dose_response_combo_series(dt_metrics,
                                dt_average,
                                drug1_name = "drug_002",
                                drug2_name = "drug_026",
                                cellline_name_vec = unique(dt_metrics[["CellLineName"]]),
                                layout = "cotreatment",
                                normalization_type = "RV")


se <- gDRutils::get_synthetic_data("combo_matrix_small")[[gDRutils::get_supported_experiments("combo")]]
rd <- SummarizedExperiment::rowData(se)
drugs <- unique(c(rd[["Gnumber"]], rd[["Gnumber_2"]]))
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
plot_dose_response_combo_series(dt_metrics,
                                dt_average,
                                drug1_name = "drug_004",
                                drug2_name = "drug_021",
                                cellline_name_vec = unique(dt_metrics[["CellLineName"]]),
                                layout = "codilution",
                                ratio = 1,
                                normalization_type = "RV")

```
