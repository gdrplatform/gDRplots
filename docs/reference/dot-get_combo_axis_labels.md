# Get the labels of the axes of a combination heatmap

Drug 2 is on the x-axis and drug 1 on the y-axis; `swap_axes` exchanges
them. Each label has the name of the drug and the unit of its
concentrations, read from the rows of `dt_excess` (see
`.get_axis_units`); the unit follows the drug when the axes are swapped.
The concentrations of a drug on one axis have one unit.

## Usage

``` r
.get_combo_axis_labels(dt_excess, drug1_name, drug2_name, swap_axes)
```

## Arguments

- dt_excess:

  data.table with the rows of one drug pair that the heatmap draws, with
  the drug name columns and the unit columns of both drugs

- drug1_name:

  string with the name of drug 1

- drug2_name:

  string with the name of drug 2

- swap_axes:

  logical flag whether the axes with drugs are swapped

## Value

list with the strings `x` and `y`, the labels of the axes

## Errors

The concentrations of a drug in more than one unit are an error of class
`gDRplots_mixed_units`, raised by `.get_axis_units`.
