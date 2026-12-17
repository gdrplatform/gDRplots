# Get the curves of a co-dilution drug pair

Builds single-agent style tables with three curves, each under its own
drug name: drug 1 alone, drug 2 alone and the pair at one dose ratio
along the total concentration of both drugs. The unit columns of drug 2
alone are those of drug 2, in the columns of drug 1, like its
concentrations. The pair has the unit of drug 1, which is the unit of
drug 2: the total concentration needs one unit, which
`plot_dose_response_combo_series` checks.

## Usage

``` r
.get_codilution_series(
  pair_tables,
  drug1_name,
  drug2_name,
  target_ratio,
  id_cols
)
```

## Arguments

- pair_tables:

  list with the `metrics` and `averaged` rows of the pair, from
  `.get_pair_tables`

- drug1_name:

  string with the name of drug 1 of the pair

- drug2_name:

  string with the name of drug 2 of the pair

- target_ratio:

  numeric dose ratio (drug 2 / drug 1) of the co-dilution, or `NULL`
  when the pair has one ratio

- id_cols:

  named list with the identifier columns `drug_name`, `drug_name_2`,
  `conc` and `conc_2`

## Value

list with

- `metrics`: the fits of the three curves, with the curve label as drug
  name;

- `averaged`: the averaged values of the three curves, the pair at the
  total concentration of both drugs;

- `labels`: the curve labels, the legend entries in plotting order;

- `colors`: `NULL`, so the curves take the default palette;

- `legend_title`: `NULL`, the legend has no title.
