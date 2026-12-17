# Plot heatmaps of fitted values for combination metrics data

Plot heatmaps of fitted values for combination metrics data

## Usage

``` r
heatmap_combo_metrics(
  dt_excess,
  dt_isobolograms = NULL,
  drug1_name,
  drug2_name,
  cl_name,
  metric = "smooth",
  normalization_type = "GR",
  iso_levels = c("0.25", "0.5", "0.75"),
  colors_vec_smooth = NULL,
  colors_vec_excess = NULL,
  limit = NULL,
  no_breaks = 50,
  swap_axes = FALSE,
  show_values = FALSE,
  scale_type = NULL
)
```

## Arguments

- dt_excess:

  data.table representing data from the `excess` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "excess", include_units = TRUE)`
  and combo `SummarizedExperiment`

- dt_isobolograms:

  data.table representing data from the `isobolograms` assay, outputted
  by `gDRutils::convert_se_assay_to_dt(se, "isobolograms")` and combo
  `SummarizedExperiment`

- drug1_name:

  string with drug name to be plotted (identifiers `DrugName`)

- drug2_name:

  string with co-drug name to be plotted (identifiers `DrugName_2`)

- cl_name:

  string with cell line to be plotted (identifiers `CellLineName`)

- metric:

  string name of combo metric, any numeric column of `dt_excess`; e.g.
  "smooth"("Smooth GR" or "Smooth RV" - respectively depending on
  `normalization_type`), "hsa_excess"("Bliss Excess GR" or "Bliss Excess
  RV"), "bliss_excess" ("Bliss Excess GR" or "Bliss Excess RV") or a
  column written by a custom fit, such as a fitted MuSyC surface

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- iso_levels:

  character vector with isobologram levels to be selected

- colors_vec_smooth:

  character vector of colors (valid names or hex codes) used in the
  heatmap for smooth values; the default is the dark purple-light grey
  palette

- colors_vec_excess:

  character vector of colors (valid name or hex codes) used in the
  heatmap for excess values; the default is the blue-light grey-red
  color scale

- limit:

  numeric vector of length two providing limits of the scale. Use NA to
  refer to the existing minimum or maximum

- no_breaks:

  numeric number of breaks on scale

- swap_axes:

  logical flag indicating whether to swap the axes with drugs of the
  heatmap

- show_values:

  logical flag indicating whether to show values of the metric on the
  heatmap

- scale_type:

  string, `"smooth"` for the response palette and limits or `"excess"`
  for the palette and symmetric limits of a difference; only `"smooth"`
  caps values at 1.1; `NULL` (default) picks the scale for "smooth",
  "hsa_excess" and "bliss_excess" and is an error for any other `metric`

## Value

`ggplot` object containing heatmap with the values for the selected
combo metric for selected drugs and cell line with selected isoline
(when chosen)

## Concentration unit

Each axis shows the unit of its drug, read from the unit columns of
`dt_excess`
(`gDRutils::get_unit_columns(c("concentration", "concentration2"))`),
which
`gDRutils::convert_se_assay_to_dt(se, "excess", include_units = TRUE)`
adds from the units that are stored with `se`
([`gDRutils::set_drug_units()`](https://gdrplatform.github.io/gDRutils/reference/drug_units.html)),
so the unit is the one of the object that the numbers come from. The two
drugs can have different units, and the unit follows its drug when
`swap_axes` is `TRUE`. The concentrations of a drug on one axis have one
unit; two units for one drug are an error that asks for a conversion
([`gDRutils::convert_concentration()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)).
The numbers are not converted. A table without the unit columns is
plotted as micromolar, with one warning of class
`gDRplots_units_assumed` per R session. The unit is written with the
micro sign by
[`gDRutils::format_unit()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html).

## Errors

The concentrations of a drug on one axis with more than one unit are an
error of class `gDRplots_mixed_units` (also of classes `error` and
`condition`), with a message that asks for a conversion
([`gDRutils::convert_concentration()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)).
A caller can handle this case with
`tryCatch(..., gDRplots_mixed_units = function(e) ...)`; any other error
is not of this class.

## Examples

``` r
cl_name <- "cellline_BC"
drug1_name <- "drug_001"
drug2_name <- "drug_026"

mae <- gDRutils::get_synthetic_data("combo_matrix")
se <- mae[[gDRutils::get_supported_experiments("combo")]]
rd <- SummarizedExperiment::rowData(se)
drugs <- unique(c(rd[["Gnumber"]], rd[["Gnumber_2"]]))
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))
dt_excess <- gDRutils::convert_se_assay_to_dt(se, "excess", include_units = TRUE)
dt_isobolograms <- gDRutils::convert_se_assay_to_dt(se, "isobolograms")

heatmap_combo_metrics(dt_excess,
                      dt_isobolograms,
                      drug1_name, drug2_name,
                      cl_name,
                      normalization_type = "GR")


heatmap_combo_metrics(dt_excess,
                      dt_isobolograms,
                      drug1_name, drug2_name,
                      cl_name,
                      normalization_type = "GR",
                      swap_axes = TRUE)


heatmap_combo_metrics(dt_excess,
                      dt_isobolograms,
                      drug1_name, drug2_name,
                      cl_name,
                      metric = "hsa_excess",
                      normalization_type = "GR",
                      limit = c(NA, 0.1))


cl_name <- "cellline_JE"
drug1_name <- "drug_011"
drug2_name <- "drug_026"

heatmap_combo_metrics(dt_excess,
                      dt_isobolograms,
                      drug1_name, drug2_name,
                      cl_name,
                      metric = "bliss_excess",
                      normalization_type = "RV",
                      iso_levels = "0.5")


heatmap_combo_metrics(dt_excess,
                      dt_isobolograms,
                      drug1_name, drug2_name,
                      cl_name,
                      metric = "bliss_excess",
                      normalization_type = "RV",
                      iso_levels = NULL)

```
