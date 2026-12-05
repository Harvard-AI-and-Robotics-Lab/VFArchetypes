## Binocular visual field archetype decomposition (Song et al., medRxiv 2026).
## Inference only: 56 integrated 24-2 TD values -> 17 archetype coefficients.
## Both directly integrated fields and paired monocular 24-2 fields are supported.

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
binocular_dir <- get_script_dir()
library(archetypes)

# Matrix of complete, finite TD values. Named columns td1...tdN are ordered
# numerically; unnamed matrices must already use the documented position order.
as_td_matrix <- function(td, n_locations, names_expected = paste0("td", seq_len(n_locations))) {
  if (is.numeric(td) && is.null(dim(td))) td <- matrix(td, nrow = 1)
  td <- as.matrix(td)
  if (!is.numeric(td) || ncol(td) != n_locations || nrow(td) == 0L ||
      any(!is.finite(td)))
    stop(sprintf("Expected a nonempty numeric matrix of %d finite TD values per VF.", n_locations))
  if (!is.null(colnames(td))) {
    if (!identical(sort(colnames(td)), sort(names_expected)))
      stop("Use the documented TD column names (or an unnamed matrix in the documented order).")
    td <- td[, names_expected, drop = FALSE]
  }
  td
}

# The monocular input follows the lab's right-eye oriented 24-2 representation:
# 52 TD locations (td1...td54 excluding td26 and td35).
monocular_indices <- function() {
  rbind(cbind(1, 4:7), cbind(2, 3:8), cbind(3, 2:9),
        cbind(4, 1:9), cbind(5, 1:9), cbind(6, 2:9),
        cbind(7, 3:8), cbind(8, 4:7))[-c(26, 35), , drop = FALSE]
}

# The left eye is restored to physical left-eye orientation, then aligned
# with the right-eye grid. At each overlapping location use the larger TD.
# Output is the 56 TD values in row-major order, superior to inferior.
integrate_binocular_vf <- function(left_td, right_td) {
  monocular_names <- paste0("td", (1:54)[-c(26, 35)])
  left_td <- as_td_matrix(left_td, 52L, monocular_names)
  right_td <- as_td_matrix(right_td, 52L, monocular_names)
  if (nrow(left_td) != nrow(right_td)) stop("Left and right eye rows must be paired.")
  ij <- monocular_indices()
  r <- ij[, 1]
  c <- ij[, 2]
  # Position of each monocular point in the 8 x 10 binocular grid.
  left_pos <- cbind(r, 11L - c)
  right_pos <- cbind(r, c)
  grid_mask <- matrix(FALSE, nrow = 8, ncol = 10)
  grid_mask[left_pos] <- grid_mask[right_pos] <- TRUE
  stopifnot(sum(grid_mask) == 56L)
  out <- matrix(NA_real_, nrow(left_td), 56L)
  for (i in seq_len(nrow(left_td))) {
    l <- rr <- matrix(NA_real_, nrow = 8, ncol = 10)
    l[left_pos] <- left_td[i, ]
    rr[right_pos] <- right_td[i, ]
    combined <- pmax(l, rr, na.rm = TRUE)
    out[i, ] <- as.vector(t(combined))[as.vector(t(grid_mask))]
  }
  colnames(out) <- paste0("td", 1:56)
  out
}

load_binocular_model <- function(path = file.path(binocular_dir, "archetype_binocular.RData")) {
  e <- new.env(parent = emptyenv())
  load(path, envir = e)
  e$archetype_binocular
}

at_order <- function(model) order(-colSums(model$alphas))

# Return a matrix of coefficients AT1...AT17 in the paper's numbering.
decompose_binocular <- function(vf_td, model = load_binocular_model()) {
  vf_td <- as_td_matrix(vf_td, 56L)
  weights <- predict(model, vf_td)[, at_order(model), drop = FALSE]
  colnames(weights) <- paste0("AT", seq_len(ncol(weights)))
  weights
}

# Demo: run Rscript from any working directory; sourcing this file only defines
# the inference functions. The example data are synthetic, not patient data.
run_binocular_example <- function() {
  model <- load_binocular_model()
  sample <- read.csv(file.path(binocular_dir, "test_sample_binocular_vf.csv"))
  td <- sample[, paste0("td", 1:56)]
  weights <- decompose_binocular(td, model)
  print(round(weights, 3))
  write.csv(cbind(sample_id = sample$sample_id, weights),
            file.path(binocular_dir, "test_sample_binocular_weights.csv"), row.names = FALSE)
  source(file.path(binocular_dir, "fieldplots.r"), local = TRUE)
  main_at <- max.col(weights, ties.method = "first")
  pdf(file.path(binocular_dir, "test_sample_binocular_vf.pdf"), width = 10, height = 4)
  plot_field_panels(as.matrix(td), sprintf("VF %d: AT %d (%.0f%%)", seq_len(nrow(td)),
                   main_at, 100 * weights[cbind(seq_len(nrow(td)), main_at)]), ncols = 3)
  dev.off()
  order <- at_order(model)
  pct <- 100 * colSums(model$alphas) / sum(model$alphas)
  pdf(file.path(binocular_dir, "archetypes_binocular.pdf"), width = 10, height = 9)
  plot_field_panels(model$archetypes[order, , drop = FALSE],
                    sprintf("AT %d (%.1f%%)", seq_along(order), pct[order]))
  dev.off()
  invisible(weights)
}
if (sys.nframe() == 0L) run_binocular_example()
