# Plot panel with drug response curves for single-agent data to control quality of the data

Plot panel with drug response curves for single-agent data to control
quality of the data

## Usage

``` r
plot_dose_response_sa_qc_panel(
  dt_metrics,
  dt_average,
  cl_name,
  d_names = NULL,
  normalization_type = "GR",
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

- cl_name:

  string cell line name to be plotted (Cell Line Name)

- d_names:

  character vector with drug names to be plotted (Drug Name); if NULL -
  all available drugs will be plotted

- normalization_type:

  string with normalization_types to be selected one of: "GR"
  ("GRvalue") or "RV" ("RelativeViability")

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

`ggplot` object with panel with plots of dose-response curves for
selected cell line by drugs (observed and fitted values)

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
se <- mae[[1]]
drugs <- unique(SummarizedExperiment::rowData(se)[["Gnumber"]])
se <- gDRutils::set_drug_units(se, stats::setNames(rep("uM", length(drugs)), drugs))

dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
cl_name <- dt_metrics[["CellLineName"]][1]
d_names <- unique(dt_metrics[["DrugName"]])[1:5]

plot_dose_response_sa_qc_panel(dt_metrics = dt_metrics,
                               dt_average = dt_average,
                               cl_name = cl_name)


plot_dose_response_sa_qc_panel(dt_metrics = dt_metrics,
                               dt_average = dt_average,
                               cl_name = cl_name,
                               d_names = d_names)

```
