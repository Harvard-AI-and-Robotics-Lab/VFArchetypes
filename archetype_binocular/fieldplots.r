## Spatial layout of the integrated 24-2 visual field.
## Coordinates are in visual space, with rows from superior to inferior.
ivf_indices <- function() {
  ij <- monocular_indices()
  mask <- matrix(FALSE, nrow = 8, ncol = 10)
  mask[ij] <- TRUE
  mask[cbind(ij[, 1], 11L - ij[, 2])] <- TRUE
  # Return positions in row-major order, not R's usual column-major order.
  pos <- which(t(mask), arr.ind = TRUE)
  cbind(pos[, 2], pos[, 1])
}

plotfield_ivf <- function(td, title = "", zlim = 38) {
  stopifnot(length(td) == 56)
  ij <- ivf_indices()
  m <- matrix(NA_real_, nrow = 10, ncol = 8)
  m[cbind(ij[, 2], 9 - ij[, 1])] <- td
  image(1:10, 1:8, m, zlim = c(-zlim, zlim),
        col = colorRampPalette(c("red", "white", "blue"), space = "Lab")(256),
        axes = FALSE, xlab = "", ylab = "", asp = 1)
  title(main = title, cex.main = 0.9)
}

plot_field_panels <- function(fields, titles, ncols = 5, zlim = 38) {
  n <- nrow(fields)
  nrows <- ceiling(n / ncols)
  layout(rbind(matrix(c(seq_len(n), rep(0, nrows * ncols - n)), ncol = ncols,
                      byrow = TRUE), rep(n + 1L, ncols)),
         heights = c(rep(1, nrows), 0.25))
  par(mar = c(0.7, 0.5, 1.6, 0.5))
  for (i in seq_len(n)) plotfield_ivf(fields[i, ], titles[i], zlim)
  par(mar = c(2, 3, 0.3, 3))
  plot.new()
  plot.window(xlim = c(-zlim, zlim), ylim = c(0, 1), xaxs = "i", yaxs = "i")
  pal <- colorRampPalette(c("red", "white", "blue"), space = "Lab")(256)
  edges <- seq(-zlim, zlim, length.out = 257)
  rect(edges[-257], 0.3, edges[-1], 1, col = pal, border = NA)
  axis(1, at = c(-zlim, 0, zlim), labels = paste(c(-zlim, 0, zlim), "dB"))
}
