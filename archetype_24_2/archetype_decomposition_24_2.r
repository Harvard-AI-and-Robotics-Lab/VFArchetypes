## Archetype decomposition of 24-2 visual fields (VFs)
##   (1) archetype decomposition of the saved test sample of 3 24-2 VFs
##       (superior peripheral defect, inferonasal step, near total loss), taken from the
##       paper's TD dataset (all_sample_24_2_vf.csv, row = source_row)
##   (2) PDF plots of the sample VFs and of archetypes AT 1-16 (AT 17 is unspecific and
##       not used), using fieldplots.with.10.2.r
##
## Archetypes as in: Elze T, Pasquale LR, Shen LQ, Chen TC, Wiggs JL, Bex PJ. Patterns of
## functional vision loss in glaucoma determined with archetypal analysis.
## J R Soc Interface 2015;12(103):20141118.
##
## Input VFs: 52 total deviation (TD) values per 24-2 field (the 54 locations without the two
## next to the blind spot, 26 and 35), in right-eye orientation (left eyes mirrored),
## ordered from top left to bottom right, as in the training data.

# Folder of this script: all inputs are read from and all outputs written to it,
# so the script runs from any working directory
# (Rscript path/to/archetype_decomposition_24_2.r, or source("path/to/...") in R).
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

model_file  = in_dir("archetype_24_2.RData")             # contains archetype_24_2
sample_file = in_dir("test_sample_24_2_vf.RData")        # contains test_sample (3 VFs)


## ---- Archetype model ------------------------------------------------------------

load(model_file)

# The archetypes are numbered as in the paper, which sorts them by total weight
# (most common first), so the model's column order is already the paper order.
weight_sums = colSums(archetype_24_2$alphas)
percentages = 100 * weight_sums / sum(weight_sums)

# archetype names (lab naming convention)
at_names = c("Normal VF",                            # AT 1
             "Superior Peripheral Defect",           # AT 2
             "Superonasal Step",                     # AT 3
             "Temporal Wedge",                       # AT 4
             "Inferonasal Step",                     # AT 5
             "Near Total Loss",                      # AT 6
             "Central Scotoma",                      # AT 7
             "Superior Altitudinal Defect",          # AT 8
             "Inferotemporal Defect",                # AT 9
             "Inferonasal Defect",                   # AT 10
             "Concentric Peripheral Defect",         # AT 11
             "Temporal Hemianopia",                  # AT 12
             "Inferior Altitudinal Defect",          # AT 13
             "Superior Paracentral Defect",          # AT 14
             "Nasal Hemianopia",                     # AT 15
             "Inferior Paracentral Defect",          # AT 16
             "Unspecific")                           # AT 17: unspecific, usually not used
names(at_names) = paste0("AT", 1:17)
at_used = 1:16                                       # archetypes that are plotted (AT 17 dropped)


## ---- (1) Archetype decomposition of the test sample -------------------------------

load(sample_file)                                             # test_sample
vf_td = test_sample[, grep("^td[0-9]", colnames(test_sample))]  # 52 TD values per VF

vf_decomposition = predict(archetype_24_2, vf_td)
colnames(vf_decomposition) = names(at_names)
print(round(vf_decomposition, 3))


## ---- (2) Plots ----------------------------------------------------------------

# Panels drawn with plotfield.normalized() from fieldplots.with.10.2.r,
# with one shared color bar at the bottom.
plot_field_panels <- function(fields, titles, zlim, plot_ncols) {
  n = ncol(fields)
  nrows = ceiling(n / plot_ncols)
  par(oma = c(0, 0, 1.2, 0))                           # room for the top row's two-line titles
  layout(
    rbind(matrix(c(1:n, rep(0, nrows * plot_ncols - n)), ncol = plot_ncols, byrow = TRUE),
          rep(n + 1, plot_ncols)),
    heights = c(rep(1, nrows), 0.25))
  color_pal = colorRampPalette(c("red", "white", "blue"), space = "Lab")(256)
  for (i in 1:n) {
    # same margins as plotfield.normalized() uses, so the title below is placed relative to the field
    par(mar = c(2, 2, 2, 2) + 0.1)
    plotfield.normalized(fields, i, main.title = "",
                         zmin = -zlim, zmax = zlim, color.pal = color_pal,
                         show.colorbar = FALSE, labelcex = 1.2)
    # title above the field; lines separated by "\n" are stacked upward
    title_lines = rev(strsplit(titles[i], "\n")[[1]])
    for (k in seq_along(title_lines))
      mtext(title_lines[k], side = 3, line = 0.1 + 1.1 * (k - 1), font = 2, cex = 0.9)
  }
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
sample_titles = sprintf("VF %d: main AT %d (%.0f%%)\n%s",
                        1:n_vf, main_at,
                        100 * vf_decomposition[cbind(1:n_vf, main_at)], at_names[main_at])

pdf(file = in_dir("test_sample_24_2_vf.pdf"), width = 10, height = 4.4)
par(family = "Times")
plot_field_panels(sample_fields, sample_titles, zlim, plot_ncols = 3)
dev.off()

# archetypes AT 1-16 (paper order = weight order; AT 17 is unspecific and not used)
at_titles = sprintf("AT %d (%.1f%%)\n%s", at_used, percentages[at_used], at_names[at_used])

pdf(file = in_dir("archetypes_24_2.pdf"), width = 10, height = 11)
par(family = "Times")
plot_field_panels(t(archetype_24_2$archetypes)[, at_used], at_titles, zlim, plot_ncols = 4)
dev.off()
