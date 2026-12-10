# Escape a value for use inside a double-quoted HTML attribute

Keeps the value the browser sees unchanged (a link still points to the
same file), while a quote cannot close the attribute and a backtick or
newline cannot be read by
[`knitr::knit()`](https://rdrr.io/pkg/knitr/man/knit.html) as inline
code or a code chunk.

## Usage

``` r
.escape_html_attr(x)
```

## Arguments

- x:

  character (or coercible) vector

## Value

character vector of the same length
