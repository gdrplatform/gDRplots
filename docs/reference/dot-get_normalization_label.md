# Get the label of a normalization type

The label is the one that the record of the experiment type declares for
the normalization type
([`gDRutils::get_experiment_type`](https://gdrplatform.github.io/gDRutils/reference/get_experiment_type.html)).
`fallback` is returned when no experiment type is given, or when the
type does not declare the id. A type that is not registered gives a
warning and `fallback`; any other error of the registry is not caught.

## Usage

``` r
.get_normalization_label(
  normalization_type,
  experiment_type = NULL,
  fallback = normalization_type
)
```

## Arguments

- normalization_type:

  string with the id of the normalization type, for example `"GR"`

- experiment_type:

  string with the name or the key of an experiment type registered in
  gDRutils (the built-in types are listed by
  [`gDRutils::get_supported_experiments`](https://gdrplatform.github.io/gDRutils/reference/get_supported_experiments.html)),
  or `NULL`

- fallback:

  string returned when there is no label, the id by default

## Value

string with the label

## Details

The label is plain text. A Markdown header that shows it has to escape
it, which the plot axes do not need.

## Examples

``` r
# \donttest{
gDRplots:::.get_normalization_label("GR")
#> [1] "GR"
gDRplots:::.get_normalization_label("GR", gDRutils::get_supported_experiments("sa"))
#> [1] "GR value"
# }
```
