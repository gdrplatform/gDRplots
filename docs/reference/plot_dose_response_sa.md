# Plot drug response curves for single-agent data

Plot drug response curves for single-agent data

## Usage

``` r
plot_dose_response_sa(
  dt_metrics,
  dt_average,
  selection_name,
  group_var,
  group_names = NULL,
  normalization_type = "GR",
  colors_vec = NULL,
  plot_averaged_flag = TRUE,
  plot_fit_flag = TRUE,
  fit_source = "gDR",
  keep_all_groups = FALSE,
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

- selection_name:

  string name of selected main variable - one value from column
  `"CellLineName"` or `"DrugName"`

- group_var:

  string name of group variable; one of: `"CellLineName"` or
  `"DrugName"`

- group_names:

  character vector with names to subset from se (the same dim as
  `group_var`); if `NULL` then all values will be plotted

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

- keep_all_groups:

  logical flag; if `TRUE`, the legend keeps every entry of `group_names`
  in the given order, also the ones without data in this plot, so that
  plots of the same groups have the same legend and colours; it has an
  effect only when `group_names` is given, and an empty plot (no data
  for `selection_name`) has no legend either way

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

`ggplot` object containing plot of dose-response curves

## Note

inspired by the `grob_SA` function written by Marc Hafner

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
selected_drug <- "drug_002"
group_var <- "CellLineName"
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
celline_names <- unique(dt_metrics[[group_var]])[1:3]

plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = dt_average,
                      selection_name = selected_drug,
                      group_var = group_var,
                      group_names = celline_names)


# the label of the normalization type
plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = dt_average,
                      selection_name = selected_drug,
                      group_var = group_var,
                      group_names = celline_names,
                      experiment_type = gDRutils::get_supported_experiments("sa"))


plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = NULL,
                      selection_name = selected_drug,
                      group_var = group_var,
                      group_names = celline_names)


plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = NULL,
                      selection_name = selected_drug,
                      group_var = group_var,
                      group_names = celline_names,
                      colors_vec = c("red", "blue"))


selected_cellline <- "cellline_HB"
group_var <- "DrugName"
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged", include_units = TRUE)
group_names <- unique(dt_metrics[[group_var]])[1:3]

plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = dt_average,
                      selection_name = selected_cellline,
                      group_var = group_var,
                      group_names = group_names)


plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = dt_average,
                      selection_name = selected_cellline,
                      group_var = group_var,
                      group_names = rev(group_names),
                      colors_vec = c("lightblue", "orange"))


my_colors <- c("drug_004" = "black")
my_widths <- c("drug_002" = 0.5, "drug_003" = 0.5, "drug_004" = 2)
suppressMessages(suppressWarnings(
  plot_dose_response_sa(dt_metrics = dt_metrics,
                        dt_average = dt_average,
                        selection_name = selected_cellline,
                        group_var = group_var,
                        group_names = group_names) +
    ggplot2::scale_color_manual(values = my_colors) +
    ggplot2::aes(linewidth = group_var) +
    ggplot2::scale_linewidth_manual(values = my_widths) +
    ggplot2::labs(color = "Drugs by color", linewidth = "Drugs by linewidth")
))


suppressMessages(suppressWarnings(print(
  plot_dose_response_sa(dt_metrics = dt_metrics,
                        dt_average = dt_average,
                        selection_name = selected_cellline,
                        group_var = group_var,
                        group_names = group_names,
                        colors_vec = "black") +
    ggplot2::aes(linetype = group_var, color = NULL)
)))


# tables without the unit columns are plotted as micromolar, with one warning per R session
plot_dose_response_sa(dt_metrics = gDRutils::convert_se_assay_to_dt(se, "Metrics"),
                      dt_average = gDRutils::convert_se_assay_to_dt(se, "Averaged"),
                      selection_name = selected_cellline,
                      group_var = group_var,
                      group_names = group_names)
#> Warning: the table has no concentration-unit column (Concentration_unit): the concentrations are plotted as uM, which is assumed and not read from the data. Make the table with gDRutils::convert_se_assay_to_dt(se, assay_name, include_units = TRUE) to plot the unit that the object stores. This warning is given once per R session.

```
