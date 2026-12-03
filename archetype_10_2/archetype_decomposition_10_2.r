## Archetype decomposition of 10-2 visual fields (VFs)
##   (1) archetype decomposition of the saved test sample of 3 10-2 VFs
##       (superior loss, central defect, inferior loss)
##   (2) PDF plots of the sample VFs and of the archetypes (paper order and weight order),
##       using fieldplots.with.10.2.r
##
## Archetypes as in: Wang M, Shen LQ, Pasquale LR, et al. Artificial intelligence
## classification of central visual field patterns in glaucoma.
## Ophthalmology 2020;127(6):731-738.
##
## Input VFs: 68 total deviation (TD) values per 10-2 field, in right-eye orientation
## (left eyes mirrored), ordered from top left to bottom right, as in the training data.

# Folder of this script: all inputs are read from and all outputs written to it,
# so the script runs from any working directory
# (Rscript path/to/archetype_decomposition_10_2.r, or source("path/to/...") in R).
get_script_dir <- function() {
  file_arg = grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0)                                   # run with Rscript
    return(dirname(normalizePath(sub("^--file=", "", file_arg[1]))))
  for (i in rev(seq_len(sys.nframe())))                       # run with source()
    if (!is.null(sys.frame(i)$ofile))
      return(dirname(normalizePath(sys.frame(i)$ofile)))
  getwd()                                                     # otherwise: current folder
}
script_dir = get_script_dir()
in_dir = function(file) file.path(script_dir, file)

library(archetypes)
source(in_dir("fieldplots.with.10.2.r"))

model_file  = in_dir("archetype_10_2.RData")             # contains archetype_10_2
sample_file = in_dir("test_sample_10_2_vf.RData")        # contains test_sample (3 VFs)


## ---- Archetype model ------------------------------------------------------------

load(model_file)

# Archetype numbering:
#   "paper"  = order and names of the figure in Wang et al., Ophthalmology 2020
#   "weight" = ordered by total weight (most common first)
# at_naming sets the numbering of the decomposition;
# the archetypes are plotted in both orders.
at_naming = "paper"

weight_sums     = colSums(archetype_10_2$alphas)
percentages_all = 100 * weight_sums / sum(weight_sums)       # model's original column order

# columns of the fitted model, ordered by total weight (most common first)
at_orders = list(weight = order(-percentages_all))
# paper AT 1..17 = these weight ranks (e.g. paper AT 1 = 3rd most common archetype)
at_orders$paper = at_orders$weight[c(3, 7, 8, 12,       # AT 1-4:   superior loss
                                     10, 11, 14, 17,    # AT 5-8:   inferior loss
                                     5, 6, 9, 13, 15,   # AT 9-13:  diffuse loss with various patterns
                                     1, 2, 4, 16)]      # AT 14-17: intact field, total loss, central defect, temporal loss
at_names_list = list(
  weight = rep("", 17),
  paper  = c(rep("Superior Loss", 4), rep("Inferior Loss", 4), rep("Diffuse Loss", 5),
             "Intact Field", "Total Loss", "Central Defect", "Temporal Loss"))

at_order = at_orders[[at_naming]]


## ---- (1) Archetype decomposition of the test sample -------------------------------

load(sample_file)                                             # test_sample
vf_td = test_sample[, grep("^td[0-9]", colnames(test_sample))]  # 68 TD values per VF

vf_decomposition = predict(archetype_10_2, vf_td)[, at_order]
colnames(vf_decomposition) = paste0("AT", seq_len(ncol(vf_decomposition)))
print(round(vf_decomposition, 3))


## ---- (2) Plots ----------------------------------------------------------------

# Panels drawn with plotfield.normalized() from fieldplots.with.10.2.r,
# with one shared color bar at the bottom.
plot_field_panels <- function(fields, titles, zlim, plot_ncols) {
  n = ncol(fields)
  nrows = ceiling(n / plot_ncols)
  layout(
    rbind(matrix(c(1:n, rep(0, nrows * plot_ncols - n)), ncol = plot_ncols, byrow = TRUE),
          rep(n + 1, plot_ncols)),
    heights = c(rep(1, nrows), 0.25))
  color_pal = colorRampPalette(c("red", "white", "blue"), space = "Lab")(256)
  for (i in 1:n)
    plotfield.normalized(fields, i, main.title = titles[i],
                         zmin = -zlim, zmax = zlim, color.pal = color_pal,
                         show.colorbar = FALSE, labelcex = 1.2)
  op = par(mar = c(3, 4, 0.5, 4))
  plot(c(0, 1), c(0, 1), type = "n", axes = FALSE, xlab = "", ylab = "")
  for (k in 1:256)
    rect((k - 1) / 256, 0.2, k / 256, 1, col = color_pal[k], border = NA)
  axis(1, at = c(0, 0.5, 1), labels = paste(c(-zlim, 0, zlim), "dB"))
  par(op)
}

zlim = 38   # color range -38 to 38 dB

# sample VFs (TD values)
n_vf = nrow(vf_td)
sample_fields = t(as.matrix(vf_td))
main_at = apply(vf_decomposition, 1, which.max)
sample_titles = sprintf("VF %d: MD %.1f dB, main AT %d (%.0f%%)",
                        1:n_vf, test_sample$md, main_at,
                        100 * vf_decomposition[cbind(1:n_vf, main_at)])

pdf(file = in_dir("test_sample_10_2_vf.pdf"), width = 10, height = 4)
par(family = "Times")
plot_field_panels(sample_fields, sample_titles, zlim, plot_ncols = 3)
dev.off()

# archetypes, in both orders (one PDF each)
all_archetypes  = t(archetype_10_2$archetypes)                       # model's original column order
paper_of_weight = match(at_orders$weight, at_orders$paper)            # paper AT number of each weight rank

for (ordering in c("paper", "weight")) {
  idx = at_orders[[ordering]]
  pct = percentages_all[idx]
  if (ordering == "paper")
    titles = sprintf("AT %d %s (%.1f%%)", 1:17, at_names_list$paper, pct)
  else
    titles = sprintf("AT %d (%.1f%%) = paper AT %d", 1:17, pct, paper_of_weight)

  pdf(file = in_dir(sprintf("archetypes_10_2_%s_order.pdf", ordering)), width = 10, height = 9)
  par(family = "Times")
  plot_field_panels(all_archetypes[, idx], titles, zlim, plot_ncols = 5)
  dev.off()
}
