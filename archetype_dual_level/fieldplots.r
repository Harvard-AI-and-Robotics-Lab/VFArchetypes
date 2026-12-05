## Spatial layout of a 24-2 field (52 TD locations, right-eye orientation).
vf_indices <- function() {
  rbind(cbind(1, 4:7), cbind(2, 3:8), cbind(3, 2:9),
        cbind(4, 1:9), cbind(5, 1:9), cbind(6, 2:9),
        cbind(7, 3:8), cbind(8, 4:7))[-c(26, 35), , drop = FALSE]
}

plotfield_24_2 <- function(td, title = "", zlim = 38) {
  stopifnot(length(td) == 52)
  ij <- vf_indices()
  m <- matrix(NA_real_, nrow = 9, ncol = 8)
  m[cbind(ij[, 2], 9 - ij[, 1])] <- td
  image(1:9, 1:8, m, zlim = c(-zlim, zlim),
        col = colorRampPalette(c("red", "white", "blue"), space = "Lab")(256),
        axes = FALSE, xlab = "", ylab = "", asp = 1)
  rect(7.5, 3.5, 8.5, 5.5, col = "grey80", border = NA)
  title(main = title, cex.main = 0.9)
}

plot_field_panels <- function(fields, titles, ncols = 5, zlim = 38) {
  n <- nrow(fields)
  nrows <- ceiling(n / ncols)
  layout(rbind(matrix(c(seq_len(n), rep(0, nrows * ncols - n)), ncol = ncols,
                      byrow = TRUE), rep(n + 1L, ncols)),
         heights = c(rep(1, nrows), 0.25))
  par(mar = c(0.7, 0.5, 1.6, 0.5))
  for (i in seq_len(n)) plotfield_24_2(fields[i, ], titles[i], zlim)
  par(mar = c(2, 3, 0.3, 3))
  plot.new()
  plot.window(xlim = c(-zlim, zlim), ylim = c(0, 1), xaxs = "i", yaxs = "i")
  pal <- colorRampPalette(c("red", "white", "blue"), space = "Lab")(256)
  edges <- seq(-zlim, zlim, length.out = 257)
  rect(edges[-257], 0.3, edges[-1], 1, col = pal, border = NA)
  axis(1, at = c(-zlim, 0, zlim), labels = paste(c(-zlim, 0, zlim), "dB"))
}
