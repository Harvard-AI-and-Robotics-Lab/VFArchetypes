## Dual-level pattern tree for visual fields (Song et al., TVST 2025).
## Inference only: 52 monocular 24-2 TD values -> 17 trunk coefficients and
## 169 trunk-branch coefficients (paper numbering).

get_script_dir <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    if (!is.null(sys.frame(i)$ofile))
      return(dirname(normalizePath(sys.frame(i)$ofile)))
  }
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0)
    return(dirname(normalizePath(sub("^--file=", "", file_arg[1]))))
  getwd()
}
dual_level_dir <- get_script_dir()
library(archetypes)

as_vf_matrix <- function(td) {
  if (is.numeric(td) && is.null(dim(td))) td <- matrix(td, nrow = 1)
  td <- as.matrix(td)
  if (!is.numeric(td) || ncol(td) != 52L || nrow(td) == 0L || any(!is.finite(td)))
    stop("Expected a nonempty numeric matrix of 52 finite TD values per VF.")
  names_expected <- paste0("td", (1:54)[-c(26, 35)])
  if (!is.null(colnames(td))) {
    if (!identical(sort(colnames(td)), sort(names_expected)))
      stop("Use columns td1...td54 excluding td26 and td35 (or an unnamed matrix in that order).")
    td <- td[, names_expected, drop = FALSE]
  }
  td
}

load_dual_level_models <- function(path = file.path(dual_level_dir, "archetype_dual_level.RData")) {
  e <- new.env(parent = emptyenv())
  load(path, envir = e)
  list(trunk = e$archetype_trunk, branches = e$archetype_branches)
}

at_order <- function(model) order(-colSums(model$alphas))

decompose_dual_level <- function(vf_td, models = load_dual_level_models()) {
  vf_td <- as_vf_matrix(vf_td)
  # Trunk AND branch labels follow descending training average coefficient.
  trunk <- predict(models$trunk, vf_td)[, at_order(models$trunk), drop = FALSE]
  colnames(trunk) <- paste0("T", seq_len(ncol(trunk)))
  # The saved branch list is already keyed by ranked trunk (T1...T17).
  stopifnot(identical(names(models$branches), colnames(trunk)))
  branch <- joint <- vector("list", ncol(trunk))
  for (i in seq_len(ncol(trunk))) {
    child <- models$branches[[i]]
    branch[[i]] <- predict(child, vf_td)[, at_order(child), drop = FALSE]
    colnames(branch[[i]]) <- paste0("T", i, "-B", seq_len(ncol(branch[[i]])))
    # Paper's trunk-branch coefficients: every trunk coefficient times its
    # corresponding branch coefficients. Do not hard-assign only to the top trunk.
    joint[[i]] <- sweep(branch[[i]], 1L, trunk[, i], "*")
  }
  names(branch) <- names(joint) <- colnames(trunk)
  list(trunk_weights = trunk,
       branch_weights = do.call(cbind, branch),
       trunk_branch_weights = do.call(cbind, joint),
       dominant_trunk = colnames(trunk)[max.col(trunk, ties.method = "first")])
}

# Demo: the example data are synthetic, not patient data.
run_dual_level_example <- function() {
  models <- load_dual_level_models()
  sample <- read.csv(file.path(dual_level_dir, "test_sample_dual_level_vf.csv"))
  vf_td <- sample[, paste0("td", (1:54)[-c(26, 35)])]
  result <- decompose_dual_level(vf_td, models)
  print(round(result$trunk_weights, 3))
  print(round(result$trunk_branch_weights, 3))
  for (key in c("trunk_weights", "branch_weights", "trunk_branch_weights")) {
    write.csv(cbind(sample_id = sample$sample_id, result[[key]]),
              file.path(dual_level_dir, paste0("test_sample_dual_level_", key, ".csv")),
              row.names = FALSE)
  }
  source(file.path(dual_level_dir, "fieldplots.r"), local = TRUE)
  main_at <- max.col(result$trunk_weights, ties.method = "first")
  pdf(file.path(dual_level_dir, "test_sample_dual_level_vf.pdf"), width = 10, height = 4)
  plot_field_panels(as.matrix(vf_td),
                    sprintf("VF %d: T%d (%.0f%%)", seq_len(nrow(vf_td)), main_at,
                            100 * result$trunk_weights[cbind(seq_len(nrow(vf_td)), main_at)]),
                    ncols = 3)
  dev.off()
  rank <- at_order(models$trunk)
  trunk_pct <- 100 * colSums(models$trunk$alphas) / sum(models$trunk$alphas)
  pdf(file.path(dual_level_dir, "archetypes_dual_level.pdf"), width = 12, height = 9)
  plot_field_panels(models$trunk$archetypes[rank, , drop = FALSE],
                    sprintf("T%d (%.1f%%)", seq_along(rank), trunk_pct[rank]))
  for (i in seq_along(models$branches)) {
    child <- models$branches[[i]]
    order <- at_order(child)
    pct <- 100 * colSums(child$alphas) / sum(child$alphas)
    plot_field_panels(rbind(models$trunk$archetypes[rank[i], , drop = FALSE],
                           child$archetypes[order, , drop = FALSE]),
                      c(sprintf("T%d (%.1f%%)", i, trunk_pct[rank[i]]),
                        sprintf("T%d-B%d (%.1f%%)", i, seq_along(order), pct[order])))
  }
  dev.off()
  invisible(result)
}
if (sys.nframe() == 0L) run_dual_level_example()
