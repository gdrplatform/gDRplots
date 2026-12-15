# Warn when no row has the requested fit source

The plotting functions keep the rows of the requested normalization
types and fit source. When the table has rows of the normalization types
but none of the fit source, this helper raises a warning that names the
requested fit source and the fit sources of the table. It does nothing
for a `NULL` fit source, for a table without a `normalization_type` or
`fit_source` column (for example the `Averaged` assay), and for a table
without rows of the normalization types.

## Usage

``` r
.warn_no_fit_source(dt, normalization_type, fit_source)
```

## Arguments

- dt:

  data.table with the rows to be filtered

- normalization_type:

  character vector with the normalization types to be kept

- fit_source:

  string with the fit source to be kept, or `NULL`

## Value

`NULL`, invisibly; the function is called for the warning.

## Examples

``` r
dt <- data.table::data.table(
  normalization_type = c("RV", "RV", "GR"),
  fit_source = c("gDR", "alt", "gDR")
)
# a fit source of the table: no warning
gDRplots:::.warn_no_fit_source(dt, "RV", "alt")
# a fit source without rows: a warning that names the fit sources of the table
tryCatch(
  gDRplots:::.warn_no_fit_source(dt, "RV", "other"),
  warning = function(w) conditionMessage(w)
)
#> [1] "No rows with fit_source 'other' for normalization type 'RV'; the fit sources of the data are: 'gDR', 'alt'"
```
