# Get the curves of a co-treatment drug pair

Builds single-agent style tables with one curve of the diluted drug per
fixed concentration of the other drug (including the diluted drug
alone), each under its own drug name. The point of a curve at
concentration 0 of the diluted drug is the fixed drug alone at that
concentration, so each curve starts at the effect of the fixed drug.

## Usage

``` r
.get_cotreatment_series(
  pair_tables,
  drug1_name,
  drug2_name,
  fixed_drug,
  id_cols,
  fixed_unit = gDRutils::get_default_concentration_unit()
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

- fixed_drug:

  string with the drug held at fixed concentrations, `"drug_1"` or
  `"drug_2"`

- id_cols:

  named list with the identifier columns `drug_name`, `drug_name_2`,
  `conc` and `conc_2`

- fixed_unit:

  string with the unit of the fixed drug, for the legend title; the
  default unit by default

## Value

list with

- `metrics`: the fits of the curves, with the curve label as drug name;

- `averaged`: the averaged values of the curves, along the concentration
  of the diluted drug;

- `labels`: the curve labels, the legend entries in plotting order (the
  diluted drug alone first, then the fixed concentrations from low to
  high);

- `colors`: one colour per curve, from the palette of the co-treatment
  curves;

- `legend_title`: the legend title, with the unit of the fixed
  concentrations.
