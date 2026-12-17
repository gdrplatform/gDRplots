# Copy columns of drug 2 into the columns of drug 1

A curve of drug 2 alone, or of a diluted drug 2, is drawn like a curve
of drug 1: along the concentration column, with the unit of its drug.
The columns are changed by reference, and a column that `dt_series` does
not have is left out (a table without unit columns has none).

## Usage

``` r
.copy_drug_2_to_drug_1(dt_series, id_cols, what)
```

## Arguments

- dt_series:

  data.table with the columns of both drugs; changed by reference

- id_cols:

  named list with the identifier columns `drug_name`, `drug_name_2`,
  `conc` and `conc_2`

- what:

  character vector with the columns to copy, from `"drug_name"` (the
  name), `"conc"` (the concentration) and `"unit"` (the unit and its
  source,
  [`gDRutils::get_unit_columns()`](https://gdrplatform.github.io/gDRutils/reference/get_unit_columns.html))

## Value

`dt_series`, invisibly
