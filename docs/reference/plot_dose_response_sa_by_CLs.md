# Plot drug response curves for single-agent data for selected call lines and drugs

Plot drug response curves for single-agent data for selected call lines
and drugs

## Usage

``` r
plot_dose_response_sa_by_CLs(
  dt_metrics,
  dt_average,
  cellline_name_vec = NULL,
  drug_name_vec = NULL,
  normalization_type = "GR",
  colors_vec = NULL,
  plot_averaged_flag = TRUE,
  plot_fit_flag = TRUE,
  fit_source = "gDR",
  experiment_type = NULL
)
```

## Arguments

- dt_metrics:

  data.table representing data from the `Metrics` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)`
  and single-agent `SummarizedExperiment`

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)`
  and single-agent `SummarizedExperiment`

- cellline_name_vec:

  character vector with cell line names to be plotted (Cell Line Name)

- drug_name_vec:

  character vector with drug names to be plotted (Drug Name)

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

- colors_vec:

  character vector of colors (name or hex value), matched to
  `group_names` by position, or by name if fully named. Invalid,
  missing, or extra entries fall back to the default palette
  ([`get_qual_colors`](https://gdrplatform.github.io/gDRplots/reference/get_qual_colors.md));
  nothing is recycled.

- plot_averaged_flag:

  logical flag whether plot points with average values

- plot_fit_flag:

  logical flag whether plot points with fitted values

- fit_source:

  string source name for metrics

- experiment_type:

  string with the name or the key of an experiment type registered in
  gDRutils (for example `"single-agent"` or `"sa"`;
  [`gDRutils::get_supported_experiments()`](https://gdrplatform.github.io/gDRutils/reference/get_supported_experiments.html)
  lists the built-in types), to label the response axis with the label
  that the type declares for `normalization_type`
  ([`gDRutils::get_experiment_type`](https://gdrplatform.github.io/gDRutils/reference/get_experiment_type.html));
  `NULL` (default) labels it with `normalization_type`. A type that does
  not declare the normalization type gives `normalization_type`, and a
  type that is not registered gives a warning and the same label.

## Value

list of `ggplot objects` containing plots of dose-response curves

## Concentration unit

The concentration axis shows the unit of the concentrations that are
drawn. The unit is read from the unit columns of the tables
(`gDRutils::get_unit_columns("concentration")`), which
`gDRutils::convert_se_assay_to_dt(se, assay_name, include_units = TRUE)`
adds from the units that are stored with `se`
([`gDRutils::set_drug_units()`](https://gdrplatform.github.io/gDRutils/reference/drug_units.html)),
so the unit is the one of the object that the numbers come from. The
numbers are not converted. A curve has one unit. The curves of drugs
with different units keep their own concentrations, and the axis lists
the units once each; a drug without data is not drawn, so its unit is
not listed. A table without the unit columns is plotted as micromolar
([`gDRutils::get_default_concentration_unit()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)),
with one warning of class `gDRplots_units_assumed` per R session. The
unit is assumed in the same way when only one of the two tables that are
drawn, the metrics table and the averaged table, has the unit columns,
so both are made with `include_units = TRUE`. A unit with the source
`assumed` is drawn as it is: the warning about it is the one of
[`gDRutils::get_drug_units()`](https://gdrplatform.github.io/gDRutils/reference/drug_units.html),
given when the table is made. The unit is written with the micro sign by
[`gDRutils::format_unit()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html).

## Errors

A curve with more than one unit is an error of class
`gDRplots_mixed_units` (also of classes `error` and `condition`), with a
message that asks for a conversion
([`gDRutils::convert_concentration()`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)).
A caller can handle this case with
`tryCatch(..., gDRplots_mixed_units = function(e) ...)`; any other error
is not of this class.

## Examples

``` r
mae <- gDRutils::get_synthetic_data("small")
se <- mae[[gDRutils::get_supported_experiments("sa")]]
drugs <- unique(SummarizedExperiment::rowData(se)[["Gnumber"]])
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
cellline_name_vec <- unique(dt_metrics[["CellLineName"]])[2:5]
drug_name_vec <- unique(dt_metrics[["DrugName"]])[5:7]

plot_dose_response_sa_by_CLs(dt_metrics = dt_metrics,
                             dt_average = dt_average,
                             cellline_name_vec = cellline_name_vec,
                             drug_name_vec = drug_name_vec,
                             normalization_type = "RV",
                             colors_vec = c("#00008B", "#FF6347", "#4CBB17"))
#> $drug_006

#> 
#> $drug_007

#> 
#> $drug_008

#> 

plot_dose_response_sa_by_CLs(dt_metrics = dt_metrics,
                             dt_average = dt_average,
                             cellline_name_vec = cellline_name_vec,
                             drug_name_vec = drug_name_vec,
                             normalization_type = "RV")
#> $drug_006

#> 
#> $drug_007

#> 
#> $drug_008

#> 

```
