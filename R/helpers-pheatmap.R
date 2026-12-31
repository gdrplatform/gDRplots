#' Prepare an annotation keyed by one column for pheatmap::pheatmap
#'
#' Completes the annotation with the missing rows or columns of the matrix, orders the matrix
#' by the annotation and trims the too long labels.
#' Cell lines are matched to the rows of the matrix, other keys (drug names) to its columns.
#'
#' @param dt_anno \code{data.table} with the annotation, as given in \code{annotation_col}
#'   or \code{annotation_row}: the key column \code{anno_var} and one column per annotation
#' @param mat numeric matrix shown in the heatmap, with named rows and columns
#' @param mat_raw numeric matrix exported in the output, with the same names as \code{mat},
#'   or \code{NULL}
#' @param anno_var string name of the key column: the cell line name or the drug name
#' @param max_hm_lbl_length numeric maximum number of characters of a label;
#'   \code{Inf} for no trimming
#'
#' @return list with:
#' \itemize{
#'   \item \code{anno_output} the complete annotation, untrimmed, with \code{anno_var}
#'   \item \code{anno} the annotation for pheatmap::pheatmap: trimmed, without \code{anno_var},
#'     with row names
#'   \item \code{mat} \code{mat} ordered by the annotation, with trimmed names
#'   \item \code{mat_raw} \code{mat_raw} ordered by the annotation, or \code{NULL}
#' }
#'
#' @examples
#' \donttest{
#' mat <- matrix(1:4, ncol = 2, dimnames = list(c("cl_A", "cl_B"), c("drug_1", "drug_2")))
#' anno <- data.table::data.table(CellLineName = "cl_B", Tissue = "lung")
#' gDRplots:::.prep_pheatmap_annotation(anno, mat,
#'                                      mat_raw = NULL,
#'                                      anno_var = "CellLineName",
#'                                      max_hm_lbl_length = Inf)
#' }
#'
#' @keywords internal
.prep_pheatmap_annotation <- function(dt_anno,
                                      mat,
                                      mat_raw,
                                      anno_var,
                                      max_hm_lbl_length) {
  checkmate::assert_data_table(dt_anno)
  checkmate::assert_matrix(mat, row.names = "unique", col.names = "unique")
  checkmate::assert_matrix(mat_raw, null.ok = TRUE)
  checkmate::assert_string(anno_var)
  checkmate::assert_number(max_hm_lbl_length, lower = 5)

  by_row <- anno_var == gDRutils::get_env_identifiers("cellline_name")

  # check completeness of annotation
  dt_anno <- .fill_pheatmap_annotation(dt_anno = dt_anno,
                                       mat_with_metric = mat,
                                       anno_var = anno_var)
  anno_output <- dt_anno

  rownames(dt_anno) <- dt_anno[[anno_var]] # required by pheatmap::pheatmap
  # order matrix
  if (by_row) {
    mat <- mat[rownames(dt_anno), , drop = FALSE]
    if (!is.null(mat_raw)) {
      mat_raw <- mat_raw[rownames(dt_anno), , drop = FALSE]
    }
  } else {
    mat <- mat[, rownames(dt_anno), drop = FALSE]
    if (!is.null(mat_raw)) {
      mat_raw <- mat_raw[, rownames(dt_anno), drop = FALSE]
    }
  }

  # trim annotation
  if (is.finite(max_hm_lbl_length)) {
    ls_too_long_lbl <-
      vapply(names(dt_anno), function(nm) any(nchar(dt_anno[[nm]]) > max_hm_lbl_length), logical(1))
    if (any(ls_too_long_lbl)) {
      ls_col <- names(dt_anno)[ls_too_long_lbl]
      dt_anno[, (ls_col) := lapply(.SD, .trim_labels, max_lbl_length = max_hm_lbl_length),
              .SDcols = ls_col]

      rownames(dt_anno) <- dt_anno[[anno_var]]
      if (by_row) {
        rownames(mat) <- dt_anno[[anno_var]]
      } else {
        colnames(mat) <- dt_anno[[anno_var]]
      }
    }
  }
  dt_anno <- dt_anno[, .SD, .SDcol = -anno_var] # required by pheatmap::pheatmap

  list(anno_output = anno_output, anno = dt_anno, mat = mat, mat_raw = mat_raw)
}

#' Key of a drug combination in a heatmap
#'
#' @param dt_anno \code{data.table} with \code{anno_vars}
#' @param anno_vars character vector with the drug name columns, and for co-dilution data
#'   the series column
#'
#' @return character vector: \code{"<drug> x <drug_2>"}, or
#'   \code{"<drug> x <drug_2>__<series>"} for three key columns
#'
#' @examples
#' \donttest{
#' dt <- data.table::data.table(DrugName = c("drug_1", "drug_1"),
#'                              DrugName_2 = c("drug_2", "drug_3"),
#'                              ratio = c(0.1, 0.5))
#' gDRplots:::.get_hm_combo_key(dt, c("DrugName", "DrugName_2"))
#' gDRplots:::.get_hm_combo_key(dt, c("DrugName", "DrugName_2", "ratio"))
#' }
#'
#' @keywords internal
.get_hm_combo_key <- function(dt_anno,
                              anno_vars) {
  checkmate::assert_data_table(dt_anno)
  checkmate::assert_character(anno_vars, any.missing = FALSE, min.len = 2, max.len = 3)

  if (length(anno_vars) == 3) {
    # codilution
    paste(dt_anno[[anno_vars[1]]], "x", paste0(dt_anno[[anno_vars[2]]], "__", dt_anno[[anno_vars[3]]]))
  } else {
    # combo
    paste(dt_anno[[anno_vars[1]]], "x", dt_anno[[anno_vars[2]]])
  }
}

#' Prepare the drug combination annotation (rows) for pheatmap::pheatmap
#'
#' Completes the annotation with the missing columns of the matrix, orders the matrix
#' by the annotation and trims the too long labels.
#' The columns of the matrix are named by \code{\link{.get_hm_combo_key}}.
#'
#' @param dt_anno \code{data.table} with the annotation, as given in \code{annotation_row}:
#'   the key columns \code{anno_vars} and one column per annotation
#' @param mat numeric matrix shown in the heatmap: cell lines in rows, drug combinations
#'   in columns
#' @param mat_raw numeric matrix exported in the output, with the same names as \code{mat},
#'   or \code{NULL}
#' @param anno_vars character vector with the drug name columns, and for co-dilution data
#'   the series column
#' @param max_hm_lbl_length numeric maximum number of characters of a label;
#'   \code{Inf} for no trimming
#'
#' @return list with \code{anno_output}, \code{anno}, \code{mat} and \code{mat_raw},
#'   as \code{\link{.prep_pheatmap_annotation}}
#'
#' @examples
#' \donttest{
#' mat <- matrix(1:4, ncol = 2,
#'               dimnames = list(c("cl_A", "cl_B"), c("drug_1 x drug_2", "drug_1 x drug_3")))
#' anno <- data.table::data.table(DrugName = "drug_1", DrugName_2 = "drug_2", moa = "moa_A")
#' gDRplots:::.prep_pheatmap_annotation_combo(anno, mat,
#'                                            mat_raw = NULL,
#'                                            anno_vars = c("DrugName", "DrugName_2"),
#'                                            max_hm_lbl_length = Inf)
#' }
#'
#' @keywords internal
.prep_pheatmap_annotation_combo <- function(dt_anno,
                                            mat,
                                            mat_raw,
                                            anno_vars,
                                            max_hm_lbl_length) {
  checkmate::assert_data_table(dt_anno)
  checkmate::assert_matrix(mat, col.names = "unique")
  checkmate::assert_matrix(mat_raw, null.ok = TRUE)
  checkmate::assert_character(anno_vars, any.missing = FALSE, min.len = 2, max.len = 3)
  checkmate::assert_number(max_hm_lbl_length, lower = 5)

  dt_anno$DrugCombination <- .get_hm_combo_key(dt_anno, anno_vars)

  if (!all(colnames(mat) %in% dt_anno[["DrugCombination"]])) {
    tab_missing_ann <- data.table::data.table(
      missing = colnames(mat)[!colnames(mat) %in% dt_anno[["DrugCombination"]]]
    )
    data.table::setnames(tab_missing_ann, "missing", "DrugCombination")
    tab_missing_ann[, (anno_vars[c(1, 2)]) :=
                      data.table::tstrsplit(DrugCombination, " x ", fixed = TRUE)]
    if (length(anno_vars) == 3) {
      tab_missing_ann[, (anno_vars[c(2, 3)]) :=
                        data.table::tstrsplit(get(anno_vars[2]), "__", fixed = TRUE)]
      tab_missing_ann[[anno_vars[3]]] <- as.numeric(tab_missing_ann[[anno_vars[3]]])
    }

    dt_anno <- data.table::rbindlist(list(dt_anno, tab_missing_ann), fill = TRUE)
  }
  # data.table::nafill does not support character
  cols <- names(dt_anno)[!names(dt_anno) %in% c(anno_vars, "DrugCombination")]
  data.table::setorderv(dt_anno, cols = cols, na.last = TRUE)
  dt_anno[, (cols) := lapply(.SD, change_NA_into_char, "NA"), .SDcols = cols, drop = FALSE]
  # select annotation acc to matrix
  dt_anno <- dt_anno[DrugCombination %in% colnames(mat), ]
  anno_output <- dt_anno[, !c("DrugCombination"), with = FALSE]

  rownames(dt_anno) <- dt_anno[["DrugCombination"]] # required by pheatmap::pheatmap
  # order matrix
  mat <- mat[, rownames(dt_anno), drop = FALSE]
  if (!is.null(mat_raw)) {
    mat_raw <- mat_raw[, rownames(dt_anno), drop = FALSE]
  }

  # trim annotation
  if (is.finite(max_hm_lbl_length)) {
    ls_too_long_lbl <-
      vapply(names(dt_anno), function(nm) any(nchar(dt_anno[[nm]]) > max_hm_lbl_length), logical(1))
    if (any(ls_too_long_lbl)) {
      ls_col <- names(dt_anno)[ls_too_long_lbl]
      dt_anno[, (ls_col) := lapply(.SD, .trim_labels, max_lbl_length = max_hm_lbl_length),
              .SDcols = ls_col]

      if (any(ls_col %in% anno_vars)) {
        dt_anno$DrugCombination <- .get_hm_combo_key(dt_anno, anno_vars)
      }

      rownames(dt_anno) <- dt_anno[["DrugCombination"]]
      colnames(mat) <- dt_anno[["DrugCombination"]]
    }
  }

  # required by pheatmap::pheatmap
  dt_anno <- dt_anno[, .SD, .SDcol = -c(anno_vars, "DrugCombination")]

  list(anno_output = anno_output, anno = dt_anno, mat = mat, mat_raw = mat_raw)
}

#' Prepare the annotation colors for pheatmap::pheatmap
#'
#' Trims the too long names of the colors and fills the colors of the missing annotation values.
#'
#' @param annotation_colors named list of named color vectors, or \code{NULL}
#' @param annotation_col,annotation_row \code{data.table} with the annotation for
#'   pheatmap::pheatmap (without the key columns), or \code{NULL}
#' @param max_hm_lbl_length numeric maximum number of characters of a label;
#'   \code{Inf} for no trimming
#'
#' @return the list of colors, or \code{NULL} for \code{annotation_colors = NULL}
#'
#' @examples
#' \donttest{
#' anno <- data.table::data.table(Tissue = c("lung", NA))
#' gDRplots:::.prep_ann_color_map(list(Tissue = c(lung = "red")),
#'                                annotation_col = anno,
#'                                annotation_row = NULL,
#'                                max_hm_lbl_length = Inf)
#' }
#'
#' @keywords internal
.prep_ann_color_map <- function(annotation_colors,
                                annotation_col,
                                annotation_row,
                                max_hm_lbl_length) {
  checkmate::assert_list(annotation_colors, null.ok = TRUE)
  checkmate::assert_data_table(annotation_col, null.ok = TRUE)
  checkmate::assert_data_table(annotation_row, null.ok = TRUE)
  checkmate::assert_number(max_hm_lbl_length, lower = 5)

  if (is.null(annotation_colors)) {
    return(NULL)
  }

  # trim annotation
  if (is.finite(max_hm_lbl_length)) {
    ls_too_long_lbl <-
      vapply(names(annotation_colors), function(nm) {
        any(nchar(names(annotation_colors[[nm]])) > max_hm_lbl_length) }, logical(1))
    if (any(ls_too_long_lbl)) {
      for (nm in names(annotation_colors)[ls_too_long_lbl]) {
        names(annotation_colors[[nm]]) <-
          .trim_labels(lbls_vec = names(annotation_colors[[nm]]),
                       max_lbl_length = max_hm_lbl_length)
      }
    }
  }

  # filling missing values
  if (!is.null(annotation_col)) {
    annotation_colors <- fill_ann_color_map(dt_ann = annotation_col,
                                            map_ann = annotation_colors)
  }
  if (!is.null(annotation_row)) {
    annotation_colors <- fill_ann_color_map(dt_ann = annotation_row,
                                            map_ann = annotation_colors)
  }
  annotation_colors
}

#' Trim the row and column names of a heatmap matrix
#'
#' @param mat matrix with named rows and columns
#' @param max_hm_lbl_length numeric maximum number of characters of a label;
#'   \code{Inf} for no trimming
#' @param split_col_drugs logical flag; \code{TRUE} trims each drug of the column names
#'   \code{"<drug> x <drug_2>"}, \code{FALSE} trims the column names as a whole
#'
#' @return \code{mat} with trimmed names
#'
#' @examples
#' \donttest{
#' mat <- matrix(1:2, ncol = 2,
#'               dimnames = list("cl_A", c("drug_with_a_long_name x drug_2",
#'                                         "drug_1 x drug_2")))
#' gDRplots:::.trim_hm_dimnames(mat,
#'                              max_hm_lbl_length = 10)
#' gDRplots:::.trim_hm_dimnames(mat,
#'                              max_hm_lbl_length = 10,
#'                              split_col_drugs = TRUE)
#' }
#'
#' @keywords internal
.trim_hm_dimnames <- function(mat,
                              max_hm_lbl_length,
                              split_col_drugs = FALSE) {
  checkmate::assert_matrix(mat)
  checkmate::assert_number(max_hm_lbl_length, lower = 5)
  checkmate::assert_flag(split_col_drugs)

  if (!is.finite(max_hm_lbl_length)) {
    return(mat)
  }

  if (any(nchar(colnames(mat)) > max_hm_lbl_length)) {
    if (split_col_drugs) {
      dt_lbls <- data.table::data.table(src = colnames(mat))
      drug_1 <- drug_2 <- trimmed <- NULL
      dt_lbls[, c("drug_1", "drug_2") := data.table::tstrsplit(src, " x ", fixed = TRUE)]
      dt_lbls[, c("drug_1", "drug_2") :=
                lapply(.SD, .trim_labels, max_lbl_length = max_hm_lbl_length),
              .SDcols = c("drug_1", "drug_2")]
      dt_lbls[, trimmed := paste(drug_1, drug_2, sep = " x ")]
      colnames(mat) <- dt_lbls[["trimmed"]]
    } else {
      colnames(mat) <- .trim_labels(lbls_vec = colnames(mat),
                                    max_lbl_length = max_hm_lbl_length)
    }
  }
  if (any(nchar(rownames(mat)) > max_hm_lbl_length)) {
    rownames(mat) <- .trim_labels(lbls_vec = rownames(mat),
                                  max_lbl_length = max_hm_lbl_length)
  }
  mat
}

#' Color palette of a heatmap
#'
#' @param colors_vec character vector of colors, or \code{NULL}
#' @param no_breaks integer number of colors
#' @param default_fun function returning \code{no_breaks} colors, used when \code{colors_vec}
#'   is \code{NULL} or has an invalid color; \code{.get_smooth_palette} by default
#'
#' @return character vector with \code{no_breaks} colors
#'
#' @examples
#' \donttest{
#' gDRplots:::.get_hm_palette(c("darkred", "orange"), 5)
#' gDRplots:::.get_hm_palette(NULL, 5)
#' gDRplots:::.get_hm_palette(NULL, 5, default_fun = gDRplots:::.get_excess_palette)
#' }
#'
#' @keywords internal
.get_hm_palette <- function(colors_vec,
                            no_breaks,
                            default_fun = .get_smooth_palette) {
  checkmate::assert_character(colors_vec, null.ok = TRUE)
  checkmate::assert_number(no_breaks)
  checkmate::assert_function(default_fun)

  if (is.null(colors_vec) || !all(vapply(colors_vec, is_valid_color, logical(1)))) {
    default_fun(no_breaks)
  } else {
    grDevices::colorRampPalette(colors_vec)(no_breaks)
  }
}

#' Dendrograms of a heatmap
#'
#' No dendrogram when both dimensions of the matrix reach \code{MAX_DIM_MATRIX_CLUSTER}
#' from \code{settings.json}.
#'
#' @param mat numeric matrix shown in the heatmap, with named rows and columns
#' @param cluster_rows,cluster_cols logical flags whether rows and columns should be clustered;
#'   not checked here
#' @param distfun function used to compute the distance between rows and columns
#' @param na_rows_last logical flag; \code{TRUE} joins the rows with only NAs at the top
#'   of the tree, see \code{\link{.get_pheatmap_cluster_param}}
#'
#' @return list with \code{rows} and \code{cols}: an \code{hclust} dendrogram, or \code{FALSE}
#'   when not clustered (turned off, matrix too big, less than 2 rows or \code{distfun} failed)
#'
#' @examples
#' \donttest{
#' mat <- matrix(c(1, 5, 2, 7, 3, 9), ncol = 2, dimnames = list(letters[1:3], LETTERS[1:2]))
#' gDRplots:::.get_pheatmap_dendrograms(mat,
#'                                      cluster_rows = TRUE,
#'                                      cluster_cols = FALSE,
#'                                      distfun = compute_distances)
#' gDRplots:::.get_pheatmap_dendrograms(mat,
#'                                      cluster_rows = TRUE,
#'                                      cluster_cols = FALSE,
#'                                      distfun = stats::dist)
#' }
#'
#' @keywords internal
.get_pheatmap_dendrograms <- function(mat,
                                      cluster_rows,
                                      cluster_cols,
                                      distfun,
                                      na_rows_last = FALSE) {
  checkmate::assert_matrix(mat)
  checkmate::assert_function(distfun)
  checkmate::assert_flag(na_rows_last)

  gDR_cluster_condition <- any(dim(mat) < .get_setting("MAX_DIM_MATRIX_CLUSTER")) # gDR standard
  rows <- if (cluster_rows) {
    .get_pheatmap_cluster_param(mat_to_cluster = mat,
                                distfun = distfun,
                                additional_condition = gDR_cluster_condition,
                                na_rows_last = na_rows_last)
  } else {
    FALSE
  }
  cols <- if (cluster_cols) {
    .get_pheatmap_cluster_param(mat_to_cluster = t(mat),
                                distfun = distfun,
                                additional_condition = gDR_cluster_condition,
                                na_rows_last = na_rows_last)
  } else {
    FALSE
  }
  list(rows = rows, cols = cols)
}

#' Whether the numbers of a heatmap can be displayed
#'
#' The numbers are displayed only when no dimension of the matrix is greater than
#' \code{max_hm_dim_numbers}.
#'
#' @param mat matrix shown in the heatmap
#' @param max_hm_dim_numbers integer maximum number of rows and of columns;
#'   \code{MAX_HM_DIM_NUMBERS} from \code{settings.json} by default
#'
#' @return logical flag
#'
#' @examples
#' \donttest{
#' gDRplots:::.is_hm_numbers_displayable(matrix(0, nrow = 3, ncol = 20))
#' gDRplots:::.is_hm_numbers_displayable(matrix(0, nrow = 3, ncol = 20), max_hm_dim_numbers = 20)
#' }
#'
#' @keywords internal
.is_hm_numbers_displayable <- function(mat,
                                       max_hm_dim_numbers = .get_setting("MAX_HM_DIM_NUMBERS")) {
  checkmate::assert_matrix(mat)
  checkmate::assert_count(max_hm_dim_numbers)
  !any(dim(mat) > max_hm_dim_numbers)
}

#' Number color of a heatmap
#'
#' @param mat numeric matrix shown in the heatmap, with named rows and columns
#' @param hm_color_palette character vector of colors of the heatmap
#' @param breaks numeric vector of breaks, one longer than \code{hm_color_palette}
#' @param cluster_rows,cluster_cols \code{hclust} object or \code{FALSE}
#'
#' @return matrix of font colors in the order of the dendrograms, or \code{"black"} when
#'   \code{hm_color_palette} has no dark colors or the numbers are not shown
#'
#' @examples
#' \donttest{
#' mat <- matrix(1:4, ncol = 2, dimnames = list(letters[1:2], LETTERS[1:2]))
#' hm_color_palette <- c("white", "grey", "darkblue")
#' gDRplots:::.prep_pheatmap_number_color(mat, hm_color_palette, breaks = seq(1, 4, length.out = 4),
#'                                        cluster_rows = FALSE, cluster_cols = FALSE)
#' }
#'
#' @keywords internal
.prep_pheatmap_number_color <- function(mat,
                                        hm_color_palette,
                                        breaks,
                                        cluster_rows,
                                        cluster_cols) {
  checkmate::assert_matrix(mat)
  checkmate::assert_character(hm_color_palette)
  checkmate::assert_numeric(breaks)

  if (any(vapply(hm_color_palette, is_color_dark, logical(1))) && .is_hm_numbers_displayable(mat)) {
    mat_ <- .get_pheatmap_number_color(mat_with_metric = mat,
                                       colors_vec = hm_color_palette,
                                       breaks = breaks)
    if (inherits(cluster_rows, "hclust")) {
      mat_ <- mat_[cluster_rows$order, ]
    }
    if (inherits(cluster_cols, "hclust")) {
      mat_ <- mat_[, cluster_cols$order]
    }
    mat_
  } else {
    "black"
  }
}

#' Plot an annotated heatmap of pheatmap_with_anno_sa, _cd and _combo
#'
#' @param mat numeric matrix shown in the heatmap
#' @param hm_color_palette character vector of colors
#' @param breaks numeric vector of breaks, one longer than \code{hm_color_palette}
#' @param number_color string or matrix with the font colors of the numbers
#' @param hm_title string plot title, or \code{NA}
#' @param cluster_rows,cluster_cols \code{hclust} object or \code{FALSE}
#' @param annotation_row,annotation_col \code{data.table} with the annotation for
#'   pheatmap::pheatmap, or \code{NULL}
#' @param annotation_colors named list of colors, or \code{NULL}
#'
#' @return \code{pheatmap} object
#'
#' @examples
#' \donttest{
#' mat <- matrix(1:4, ncol = 2, dimnames = list(letters[1:2], LETTERS[1:2]))
#' hm_color_palette <- c("white", "grey", "darkblue")
#' hm <- gDRplots:::.plot_pheatmap_with_anno(mat, hm_color_palette, breaks = seq(1, 4, length.out = 4),
#'                                           number_color = "black", hm_title = "Title",
#'                                           cluster_rows = FALSE, cluster_cols = FALSE,
#'                                           annotation_row = NULL, annotation_col = NULL,
#'                                           annotation_colors = NULL)
#' }
#'
#' @keywords internal
.plot_pheatmap_with_anno <- function(mat,
                                     hm_color_palette,
                                     breaks,
                                     number_color,
                                     hm_title,
                                     cluster_rows,
                                     cluster_cols,
                                     annotation_row,
                                     annotation_col,
                                     annotation_colors) {
  checkmate::assert_matrix(mat)
  checkmate::assert_character(hm_color_palette)
  checkmate::assert_numeric(breaks)
  checkmate::assert_character(number_color)

  pheatmap::pheatmap(mat = mat,
                     scale = "none",
                     display_numbers = .is_hm_numbers_displayable(mat),
                     number_color = number_color,
                     fontsize_number = 8,
                     color = hm_color_palette,
                     breaks = breaks,
                     border_color = "lightgrey",
                     angle_col = 90,
                     main = hm_title,
                     fontsize = 8,
                     fontsize_col = .get_pheatmap_fontsize(mat, "col"),
                     na_col = "darkgray",
                     # dendrogram
                     cluster_rows = cluster_rows,
                     cluster_cols = cluster_cols,
                     treeheight_row = 25,
                     treeheight_col = 25,
                     # manual annotation
                     annotation_row = annotation_row,
                     annotation_col = annotation_col,
                     annotation_colors = annotation_colors,
                     silent = TRUE)
}
