# Escape a name for use as markdown text

Drug, cell-line and other data names end up in report headers that are
passed to [`knitr::knit()`](https://rdrr.io/pkg/knitr/man/knit.html) and
then to pandoc. Backticks there would run as inline R code, a newline
could open a new code chunk, and braces, brackets or HTML would be read
as markup. The function turns control characters (newlines included)
into spaces and replaces the characters with a meaning in markdown, HTML
or knitr by HTML entities, which pandoc renders as the original
characters. Quotes are encoded too, so pandoc does not curl them (a
prime in a chemical name stays a prime). Common punctuation such as `-`,
`_`, `.` and parentheses is kept.

## Usage

``` r
.escape_md_text(x)
```

## Arguments

- x:

  character (or coercible) vector

## Value

character vector of the same length, safe to paste into markdown text
