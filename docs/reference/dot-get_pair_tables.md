# Get the fits and averaged values of one drug pair

Get the fits and averaged values of one drug pair

## Usage

``` r
.get_pair_tables(dt_metrics, dt_average, drug1_name, drug2_name, id_cols)
```

## Arguments

- dt_metrics:

  data.table with the `Metrics` assay of a combination experiment

- dt_average:

  data.table with the `Averaged` assay of a combination experiment

- drug1_name:

  string with the name of drug 1 of the pair

- drug2_name:

  string with the name of drug 2 of the pair

- id_cols:

  named list with the identifier columns `drug_name`, `drug_name_2`,
  `conc` and `conc_2`

## Value

list with `metrics` and `averaged`, the rows of the two tables for the
pair
