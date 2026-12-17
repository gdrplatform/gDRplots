# Plot panel with drug response curves for single-agent data to control quality of the data

Plot panel with drug response curves for single-agent data to control
quality of the data

## Usage

``` r
plot_dose_response_combo_panel(
  dt_average,
  cl_name,
  d_names = NULL,
  normalization_type = "GR",
  colors_vec = NULL,
  experiment_type = NULL
)
```

## Arguments

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)`
  and combo `SummarizedExperiment`

- cl_name:

  string with cell line name to be plotted (identifiers `CellLineName`)

- d_names:

  character vector with drug names to be plotted (Drug Name); if NULL -
  all available drugs will be plotted

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- colors_vec:

  character vector with colors for `Concentration_2` - name or hex value
  note that the first color will be assigned to the min value of
  `Concentration_2`, and the last one - to the max of `Concentration_2`;
  the default is the orange-black palette

- experiment_type:

  string with the name or the key of an experiment type registered in
  gDRutils (for example `"combination"` or `"combo"`), to label the
  response axis with the label that the type declares for
  `normalization_type`; see
  [`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md)

## Value

`ggplot` object containing panel with plot with dose-response curves for
selected cell line by drugs

## Concentration unit

The panels share the labels. The label of the concentration axis has the
units of the drugs on the x-axes of the panels and the title of the
legend has the units of the co-treatment drugs; they are read from the
unit columns of `dt_average` as for
[`plot_dose_response_combo`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_combo.md).
Where the drugs differ in unit, the label lists the units once each,
since each curve keeps its own concentrations.

## Errors

The concentrations of a drug on one axis with more than one unit are an
error of class `gDRplots_mixed_units`; see
[`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md).

## Examples

``` r
mae <- gDRutils::get_synthetic_data("combo_matrix")
se <- mae[[gDRutils::get_supported_experiments("combo")]]
rd <- SummarizedExperiment::rowData(se)
drugs <- unique(c(rd[["Gnumber"]], rd[["Gnumber_2"]]))
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)

cl_name <- "cellline_IB"

plot_dose_response_combo_panel(dt_average = dt_average,
                               cl_name = cl_name)


d_names <- c("drug_001", "drug_002")
plot_dose_response_combo_panel(dt_average = dt_average,
                               cl_name = cl_name,
                               d_names = d_names)

```
