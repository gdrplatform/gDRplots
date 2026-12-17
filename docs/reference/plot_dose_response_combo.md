# Plot drug response curves for combo data

Plot drug response curves for combo data

## Usage

``` r
plot_dose_response_combo(
  dt_average,
  drug1_name,
  drug2_name,
  cl_name,
  normalization_type = "GR",
  colors_vec = NULL,
  split_by_conc = FALSE,
  experiment_type = NULL
)
```

## Arguments

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)`
  and combo `SummarizedExperiment`

- drug1_name:

  string with drug name to be plotted (identifiers `DrugName`)

- drug2_name:

  string with co-drug name to be plotted (identifiers `DrugName_2`)

- cl_name:

  string with cell line name to be plotted (identifiers `CellLineName`)

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- colors_vec:

  character vector with colors for `Concentration_2` - name or hex value
  note that the first color will be assigned to the min value of
  `Concentration_2`, and the last one - to the max of `Concentration_2`;
  the default is the orange-black palette

- split_by_conc:

  split_by_conc logical flag indicating whether curves for
  `Concentration_2` should be plotted on a single plot or separately

- experiment_type:

  string with the name or the key of an experiment type registered in
  gDRutils (for example `"combination"` or `"combo"`), to label the
  response axis with the label that the type declares for
  `normalization_type`; see
  [`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md)

## Value

`ggplot` object containing plot with dose-response curves for combo data

## Concentration unit

The label of the x-axis has the unit of the drug on the x-axis and the
title of the legend has the unit of the other drug. Both are read from
the unit columns of `dt_average`
(`gDRutils::get_unit_columns(c("concentration", "concentration2"))`),
which
`gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)`
adds from the units that are stored with `se`. The two drugs of a pair
can have different units. The unit follows its drug when the drug with
more dose levels is moved to the x-axis. The numbers are not converted.
A table without the unit columns is plotted as micromolar, with one
warning per R session; see
[`plot_dose_response_sa`](https://gdrplatform.github.io/gDRplots/reference/plot_dose_response_sa.md).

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

cl_name <- "cellline_BC"
drug1_name <- "drug_011"
drug2_name <- "drug_021"

plot_dose_response_combo(dt_average = dt_average,
                         drug1_name = drug1_name,
                         drug2_name = drug2_name,
                         cl_name = cl_name)


plot_dose_response_combo(dt_average = dt_average,
                         drug1_name = drug1_name,
                         drug2_name = drug2_name,
                         cl_name = cl_name,
                         split_by_conc = TRUE)


plot_dose_response_combo(dt_average = dt_average,
                         drug1_name = drug1_name,
                         drug2_name = drug2_name,
                         cl_name = cl_name,
                         normalization_type = "RV",
                         colors_vec = c("lightblue", "darkblue"))


# the label of the normalization type
plot_dose_response_combo(dt_average = dt_average,
                         drug1_name = drug1_name,
                         drug2_name = drug2_name,
                         cl_name = cl_name,
                         experiment_type = gDRutils::get_supported_experiments("combo"))

```
