# Get the concentration units of the drugs on one axis

Reads the unit of the concentrations from the unit columns of the rows
that are drawn
([`gDRutils::get_unit_columns`](https://gdrplatform.github.io/gDRutils/reference/get_unit_columns.html),
added to a table by
`gDRutils::convert_se_assay_to_dt(..., include_units = TRUE)`). The rows
of a drug that is not drawn are not in `dt_drawn`, so its unit is not on
the axis. A row without a drug in the slot of a role has a missing unit,
which gives no unit. The source columns are not read: a unit with the
source `assumed` is drawn as it is, and the warning about it is the one
that
[`gDRutils::get_drug_units`](https://gdrplatform.github.io/gDRutils/reference/drug_units.html)
gives when the table is made.

## Usage

``` r
.get_axis_units(dt_drawn, roles = "concentration", by = NULL)
```

## Arguments

- dt_drawn:

  data.table, or a list of data.tables (`NULL` elements are skipped;
  `NULL` is a list without tables), with the rows that are drawn on the
  axis

- roles:

  character vector with the identifier roles of the concentrations that
  are on the axis, one or more of `"concentration"`, `"concentration2"`
  and `"concentration3"` (the drug slots of the table)

- by:

  character vector with the names of the columns that tell the curves,
  or the axes, apart; `NULL` (default) for one group

## Value

character vector with the canonical units of the groups, each once, in
alphabetical order (so that the label does not depend on the order of
the rows); the default unit when no row has a unit

## Details

The columns are named after the concentration identifiers that are
active when the function is called, as the concentration columns of the
table are. A table made from an object with other identifiers is plotted
under the identifiers of that object
([`gDRutils::with_SE_identifiers`](https://gdrplatform.github.io/gDRutils/reference/local_identifiers.html));
a table without the columns that the active identifiers name has no
unit, which is the case below.

The units are written in their canonical spelling by
[`gDRutils::normalize_unit`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html);
an unknown unit is an error.

The rows are in groups, one for each combination of the values of `by`
(all the rows are one group when `by` is `NULL`). A group is one curve,
or one axis, so it has one unit: a group with two units is an error,
since the numbers of its concentrations are not of one scale. The units
of different groups are listed once each, because each curve keeps its
own concentrations.

A table without the unit columns is plotted in the default unit
([`gDRutils::get_default_concentration_unit`](https://gdrplatform.github.io/gDRutils/reference/concentration_units.html)),
with one warning of class `gDRplots_units_assumed` (also of class
`gDR_units_assumed`) per R session. When nothing is drawn, the unit is
the default unit.

## Errors

A group with more than one unit is an error of class
`gDRplots_mixed_units` (also of classes `error` and `condition`). The
plot functions of the package that draw concentrations pass it on, so
that a caller can handle this case with
`tryCatch(..., gDRplots_mixed_units = function(e) ...)` and let any
other error stop.

## Examples

``` r
# \donttest{
se <- gDRutils::get_synthetic_data("small")[[gDRutils::get_supported_experiments("sa")]]
drugs <- unique(SummarizedExperiment::rowData(se)[["Gnumber"]])
se <- gDRutils::set_drug_units(se, stats::setNames(rep("nM", length(drugs)), drugs))
dt_metrics <- gDRutils::convert_se_assay_to_dt(se, "Metrics", include_units = TRUE)
gDRplots:::.get_axis_units(dt_metrics, by = "DrugName")
#> [1] "nM"
# }
```
