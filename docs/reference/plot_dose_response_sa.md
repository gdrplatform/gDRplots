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
  keep_all_groups = FALSE
)
```

## Arguments

- dt_metrics:

  data.table representing data from the `Metrics` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Metrics")` and single-agent
  `SummarizedExperiment`

- dt_average:

  data.table representing data from the `Averaged` assay, outputted by
  `gDRutils::convert_se_assay_to_dt(se, "Averaged")` and single-agent
  `SummarizedExperiment`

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

## Value

`ggplot` object containing plot of dose-response curves

## Note

inspired by the `grob_SA` function written by Marc Hafner

## Examples

``` r
mae <- gDRutils::get_synthetic_data("small")
se <- mae[[gDRutils::get_supported_experiments("sa")]]
selected_drug <- "drug_002"
group_var <- "CellLineName"
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics")
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged")
celline_names <- unique(dt_metrics[[group_var]])[1:3]

plot_dose_response_sa(dt_metrics = dt_metrics,
                      dt_average = dt_average,
                      selection_name = selected_drug,
                      group_var = group_var,
                      group_names = celline_names)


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
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics")
dt_average <- gDRutils::convert_se_assay_to_dt(se, "Averaged")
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

```
