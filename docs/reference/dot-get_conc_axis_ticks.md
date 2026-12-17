# Get the ticks of the log10 concentration axis

The ticks are the decades from 1e-5 to 100 and the decades beyond them
that the range of the data reaches, as the concentrations of a unit
smaller than micromolar do. A range of more than `max_ticks` decades has
every n-th decade, counted back from the last decade, so that the axis
stays readable and ends on the highest decade of the range. The labels
have one scheme: the decades from 0.001 to 100 are written as decimal
numbers and all the others as powers of ten (`1e-5`, `1e3`).

## Usage

``` r
.get_conc_axis_ticks(view, max_ticks = 15L)
```

## Arguments

- view:

  numeric vector of length two, with the finite range of the axis in
  log10 units

- max_ticks:

  integer, the largest number of ticks

## Value

list with `breaks` (the decades) and `labels` (their text)

## Examples

``` r
# \donttest{
gDRplots:::.get_conc_axis_ticks(c(-3.5, 2.5))
#> $breaks
#> [1] -5 -4 -3 -2 -1  0  1  2
#> 
#> $labels
#> [1] "1e-5"  "1e-4"  "0.001" "0.01"  "0.1"   "1"     "10"    "100"  
#> 
gDRplots:::.get_conc_axis_ticks(c(-0.5, 4.5))
#> $breaks
#>  [1] -5 -4 -3 -2 -1  0  1  2  3  4
#> 
#> $labels
#>  [1] "1e-5"  "1e-4"  "0.001" "0.01"  "0.1"   "1"     "10"    "100"   "1e3"  
#> [10] "1e4"  
#> 
# }
```
