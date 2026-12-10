# Replace characters by numeric HTML entities

Works character by character in a single pass, so the entities it
inserts are never escaped again.

## Usage

``` r
.encode_html_entities(x, chars)
```

## Arguments

- x:

  character vector

- chars:

  character vector of single characters to replace

## Value

character vector of the same length as `x`
