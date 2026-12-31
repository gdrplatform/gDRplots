context("Helpers of the annotated heatmaps")

# Matrix of a heatmap: cell lines in rows, drugs or drug combinations in columns;
# the values 0.1, 0.5, 0.2, 0.7, 0.3, 0.9 are repeated column by column.
hm_mat <- function(rows = c("cl_A", "cl_B", "cl_C"),
                   cols = c("drug_1", "drug_2")) {
  values <- c(0.1, 0.5, 0.2, 0.7, 0.3, 0.9)
  matrix(rep_len(values, length(rows) * length(cols)),
         nrow = length(rows),
         dimnames = list(rows, cols))
}

# Heatmap matrix with `n_rows` cell lines and `n_cols` drugs.
hm_mat_of_size <- function(n_rows,
                           n_cols) {
  hm_mat(rows = paste0("cl_", seq_len(n_rows)),
         cols = paste0("drug_", seq_len(n_cols)))
}

hm_color_palette <- c("white", "grey90", "darkblue") # the last color is dark
hm_breaks <- seq(0, 1, length.out = 4)
long_cl <- "cl_C_with_a_long_name"
long_drug <- "drug_with_a_long_name"

test_that(".prep_pheatmap_annotation completes, orders and trims the annotation", {
  mat <- hm_mat(rows = c("cl_A", "cl_B", long_cl))
  anno <- data.table::data.table(CellLineName = c("cl_B", "cl_A"),
                                 Tissue = c("lung", "breast"))

  res_1 <- .prep_pheatmap_annotation(anno, mat,
                                     mat_raw = mat * 10,
                                     anno_var = "CellLineName",
                                     max_hm_lbl_length = 10)
  # the missing cell line is added with "NA", last
  expect_equal(res_1$anno_output,
               data.table::data.table(CellLineName = c("cl_A", "cl_B", long_cl),
                                      Tissue = c("breast", "lung", "NA")))
  # rows of both matrices in the order of the annotation; only the shown matrix is trimmed
  expect_equal(rownames(res_1$mat), c("cl_A", "cl_B", "cl_C_wi..."))
  expect_equal(rownames(res_1$mat_raw), c("cl_A", "cl_B", long_cl))
  expect_equal(unname(res_1$mat_raw), unname(mat * 10))
  expect_equal(names(res_1$anno), "Tissue")
  expect_equal(rownames(res_1$anno), c("cl_A", "cl_B", "cl_C_wi..."))

  # drug names are matched to the columns; no trimming with Inf; no mat_raw
  anno_row <- data.table::data.table(DrugName = c("drug_2", "drug_1"), moa = c("moa_A", "moa_B"))
  res_2 <- .prep_pheatmap_annotation(anno_row, mat, mat_raw = NULL, anno_var = "DrugName",
                                     max_hm_lbl_length = Inf)
  expect_equal(colnames(res_2$mat), c("drug_2", "drug_1"))
  expect_null(res_2$mat_raw)
  expect_equal(rownames(res_2$mat), rownames(mat))

  expect_error(.prep_pheatmap_annotation(anno, mat, NULL, "CellLineName", 2), "max_hm_lbl_length")
})

test_that(".get_hm_combo_key builds the combination keys", {
  dt <- data.table::data.table(DrugName = "drug_1", DrugName_2 = "drug_2", ratio = 0.5)
  expect_equal(.get_hm_combo_key(dt, c("DrugName", "DrugName_2")), "drug_1 x drug_2")
  expect_equal(.get_hm_combo_key(dt, c("DrugName", "DrugName_2", "ratio")), "drug_1 x drug_2__0.5")
  expect_error(.get_hm_combo_key(dt, "DrugName"), "anno_vars")
})

test_that(".prep_pheatmap_annotation_combo completes, orders and trims the combination annotation", {
  mat <- hm_mat(rows = c("cl_A", "cl_B"),
                cols = c("drug_1 x drug_2", "drug_1 x drug_3", paste(long_drug, "x drug_2")))
  anno <- data.table::data.table(DrugName = c("drug_1", long_drug),
                                 DrugName_2 = c("drug_3", "drug_2"),
                                 moa = c("moa_B", "moa_A"))

  res_1 <- .prep_pheatmap_annotation_combo(anno, mat, mat_raw = mat, anno_vars = c("DrugName", "DrugName_2"),
                                           max_hm_lbl_length = 10)
  # the missing combination is split back into its drugs, with "NA" annotation, last
  expect_equal(res_1$anno_output,
               data.table::data.table(DrugName = c(long_drug, "drug_1", "drug_1"),
                                      DrugName_2 = c("drug_2", "drug_3", "drug_2"),
                                      moa = c("moa_A", "moa_B", "NA")))
  expect_equal(colnames(res_1$mat_raw),
               c(paste(long_drug, "x drug_2"), "drug_1 x drug_3", "drug_1 x drug_2"))
  # a trimmed drug name gives a new key
  expect_equal(colnames(res_1$mat), c("drug_wi... x drug_2", "drug_1 x drug_3", "drug_1 x drug_2"))
  expect_equal(rownames(res_1$anno), colnames(res_1$mat))
  expect_equal(names(res_1$anno), "moa")

  # co-dilution keys: the series is split back as a number
  mat_cd <- hm_mat(rows = "cl_A", cols = c("drug_1 x drug_2__0.5", "drug_1 x drug_2__1"))
  anno_cd <- data.table::data.table(DrugName = "drug_1", DrugName_2 = "drug_2", ratio = 1, moa = "moa_A")
  res_2 <- .prep_pheatmap_annotation_combo(anno_cd, mat_cd, mat_raw = NULL,
                                           anno_vars = c("DrugName", "DrugName_2", "ratio"),
                                           max_hm_lbl_length = Inf)
  expect_equal(res_2$anno_output$ratio, c(1, 0.5))
  expect_equal(colnames(res_2$mat), c("drug_1 x drug_2__1", "drug_1 x drug_2__0.5"))
  expect_null(res_2$mat_raw)
})

test_that(".prep_ann_color_map trims the names and fills the missing values", {
  anno <- data.table::data.table(Tissue = c("lung_with_a_long_name", "NA"))
  colors <- list(Tissue = c(lung_with_a_long_name = "red"))
  expect_null(.prep_ann_color_map(NULL, anno, NULL, 10))
  expect_equal(.prep_ann_color_map(colors, NULL, NULL, Inf), colors)

  anno_trimmed <- data.table::data.table(Tissue = c("lung_wi...", "NA"))
  expect_equal(.prep_ann_color_map(colors, anno_trimmed, NULL, 10),
               list(Tissue = c(`lung_wi...` = "red", "NA" = "black")))
  # the rows are filled too
  expect_equal(.prep_ann_color_map(colors, NULL, anno, Inf),
               list(Tissue = c(lung_with_a_long_name = "red", "NA" = "black")))
})

test_that(".trim_hm_dimnames trims the names as a whole or by drug", {
  mat <- hm_mat(rows = long_cl, cols = c(paste(long_drug, "x drug_2"), "drug_1 x drug_2"))
  expect_identical(.trim_hm_dimnames(mat, Inf), mat)

  res_1 <- .trim_hm_dimnames(mat, 10)
  expect_equal(unname(colnames(res_1)), c("drug_wi...", "drug_1 ..."))
  expect_equal(unname(rownames(res_1)), "cl_C_wi...")

  res_2 <- .trim_hm_dimnames(mat, 10, split_col_drugs = TRUE)
  expect_equal(colnames(res_2), c("drug_wi... x drug_2", "drug_1 x drug_2"))
  expect_error(.trim_hm_dimnames(mat, 10, split_col_drugs = NA), "split_col_drugs")
})

test_that(".get_hm_palette uses the fallback palette for missing or invalid colors", {
  expect_equal(.get_hm_palette(NULL, 5), .get_smooth_palette(5))
  expect_equal(.get_hm_palette(c("red", "not_a_color"), 5, .get_excess_palette), .get_excess_palette(5))
  expect_equal(.get_hm_palette(c("darkblue", "grey90"), 5),
               grDevices::colorRampPalette(c("darkblue", "grey90"))(5))
})

test_that(".get_pheatmap_dendrograms clusters the rows and the columns", {
  mat <- hm_mat()
  res_1 <- .get_pheatmap_dendrograms(mat, cluster_rows = TRUE, cluster_cols = FALSE, distfun = stats::dist)
  expect_s3_class(res_1$rows, "hclust")
  expect_equal(res_1$rows$order, stats::hclust(stats::dist(mat))$order)
  expect_false(res_1$cols)

  res_2 <- .get_pheatmap_dendrograms(mat, cluster_rows = FALSE, cluster_cols = TRUE, distfun = stats::dist)
  expect_false(res_2$rows)
  expect_s3_class(res_2$cols, "hclust")

  # a row with NAs only joins at the top of the tree
  mat_na <- rbind(mat, cl_D = NA)
  res_3 <- .get_pheatmap_dendrograms(mat_na, TRUE, FALSE, stats::dist, na_rows_last = TRUE)
  expect_true(-4L %in% res_3$rows$merge[NROW(res_3$rows$merge), ])
})

test_that(".is_hm_numbers_displayable and .prep_pheatmap_number_color", {
  max_dim <- .get_setting("MAX_HM_DIM_NUMBERS")
  expect_true(.is_hm_numbers_displayable(hm_mat_of_size(max_dim, max_dim)))
  expect_false(.is_hm_numbers_displayable(hm_mat_of_size(3, max_dim + 1)))
  expect_false(.is_hm_numbers_displayable(hm_mat_of_size(max_dim + 1, 3)))
  expect_true(.is_hm_numbers_displayable(hm_mat_of_size(3, max_dim + 1), max_hm_dim_numbers = max_dim + 1))
  expect_error(.is_hm_numbers_displayable(hm_mat(), max_hm_dim_numbers = "a"), "max_hm_dim_numbers")

  mat <- hm_mat()
  expect_equal(.prep_pheatmap_number_color(mat, c("white", "grey90", "white"), hm_breaks, FALSE, FALSE),
               "black")
  num_col <- .prep_pheatmap_number_color(mat, hm_color_palette, hm_breaks, FALSE, FALSE)
  expect_equal(num_col, .get_pheatmap_number_color(mat, hm_color_palette, hm_breaks))
  expect_equal(unname(num_col[, 2]), c("white", "black", "white")) # 0.7, 0.3, 0.9: dark above 2/3
  # in the order of the dendrogram
  tree <- stats::hclust(stats::dist(mat))
  expect_equal(.prep_pheatmap_number_color(mat, hm_color_palette, hm_breaks, tree, FALSE), num_col[tree$order, ])
  # no numbers for big matrices
  big <- hm_mat_of_size(3, max_dim + 1)
  expect_equal(.prep_pheatmap_number_color(big, hm_color_palette, hm_breaks, FALSE, FALSE), "black")
})

test_that(".plot_pheatmap_with_anno plots the heatmap", {
  mat <- hm_mat()
  hm_1 <- .plot_pheatmap_with_anno(mat, hm_color_palette, breaks = hm_breaks, number_color = "black",
                                   hm_title = "Title", cluster_rows = FALSE, cluster_cols = FALSE,
                                   annotation_row = NULL, annotation_col = NULL, annotation_colors = NULL)
  expect_s3_class(hm_1, "pheatmap")
  expect_true("main" %in% hm_1$gtable$layout$name)
  expect_error(.plot_pheatmap_with_anno(mat, hm_color_palette, breaks = "a", number_color = "black",
                                        hm_title = NA, cluster_rows = FALSE, cluster_cols = FALSE,
                                        annotation_row = NULL, annotation_col = NULL,
                                        annotation_colors = NULL), "breaks")
})
