# Get the label of a concentration axis

The text of the label is "`name` \[`units`\]", with the units written by
[`gDRutils::format_unit`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)
(the micro sign for the prefix `u`). It is the label of the axes of the
curves and of the heatmaps and of the titles of the legends of the
concentrations.

## Usage

``` r
.get_conc_axis_label(name, units)
```

## Arguments

- name:

  string with the name on the axis: the concentration column, or the
  drug

- units:

  character vector with the units on the axis, from `.get_axis_units`;
  several units are listed

## Value

string with the label

## Examples

``` r
# \donttest{
gDRplots:::.get_conc_axis_label("Concentration", "uM")
#> [1] "Concentration [µM]"
gDRplots:::.get_conc_axis_label("drug_001", c("nM", "uM"))
#> [1] "drug_001 [nM, µM]"
# }
```
