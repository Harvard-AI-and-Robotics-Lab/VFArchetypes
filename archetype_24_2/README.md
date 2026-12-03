# Archetype decomposition of 24-2 visual fields

Decomposes 24-2 visual fields (total deviation, 52 locations) into the 17 archetypes of glaucomatous
visual field loss from:

> Elze T, Pasquale LR, Shen LQ, Chen TC, Wiggs JL, Bex PJ. Patterns of functional vision loss in
> glaucoma determined with archetypal analysis. *Journal of the Royal Society Interface*.
> 2015;12(103):20141118. doi:10.1098/rsif.2014.1118

The archetype model and the TD dataset are taken from that paper's electronic supplementary material
(© 2014 The Author(s), published by the Royal Society).

## Files

| File | Contents |
|---|---|
| `archetype_decomposition_24_2.r` | Main script: decomposes the test sample and makes the plots |
| `fieldplots.with.10.2.r` | Visual field plotting functions (`plotfield.normalized()`; handles 24-2 and 10-2) |
| `archetype_24_2.RData` | Fitted archetype model `archetype_24_2` (R package `archetypes`) |
| `all_sample_24_2_vf.csv` | The paper's dataset: TD values of 13,231 24-2 VFs (right-eye format; columns `peritd1`–`peritd54` without 26 and 35), unchanged from the supplement (`totaldeviations.csv`) |
| `test_sample_24_2_vf.RData`, `.csv` | 3 sample VFs from that dataset (superior peripheral defect, inferonasal step, near total loss): row in `all_sample_24_2_vf.csv` (`source_row`), 52 TD values and archetype weights |
| `test_sample_24_2_vf.pdf` | Plot of the 3 sample VFs |
| `archetypes_24_2.pdf` | Archetypes AT 1–16, numbered and named as below |

The model file contains the 17 archetypes, the location means and standard deviations used for
scaling, and the average weight of each archetype in the training data. Per-field training data are
not included.

## Archetypes

The archetypes are numbered by their total weight in the data (most common first), which is the
column order of the model:

| AT | Name | AT | Name |
|---|---|---|---|
| 1 | Normal VF | 10 | Inferonasal Defect |
| 2 | Superior Peripheral Defect | 11 | Concentric Peripheral Defect |
| 3 | Superonasal Step | 12 | Temporal Hemianopia |
| 4 | Temporal Wedge | 13 | Inferior Altitudinal Defect |
| 5 | Inferonasal Step | 14 | Superior Paracentral Defect |
| 6 | Near Total Loss | 15 | Nasal Hemianopia |
| 7 | Central Scotoma | 16 | Inferior Paracentral Defect |
| 8 | Superior Altitudinal Defect | 17 | Unspecific |
| 9 | Inferotemporal Defect | | |

AT 17 is unspecific and is usually not used; it is left out of `archetypes_24_2.pdf`. The
decomposition still returns all 17 weights.

## Requirements

Tested with R 4.1.2 and the `archetypes` package 2.2.0.2:

```r
install.packages("archetypes")
```

## Input format

Each visual field is a row of 52 total deviation (TD) values in dB: the 54 locations of the 24-2
pattern without the two next to the blind spot (locations 26 and 35), ordered from top left to
bottom right, in **right-eye orientation**: left-eye fields must be mirrored left to right first,
as in the training data. The plotting functions do not flip eyes.

The VFs saved in this repository (`all_sample_24_2_vf.csv` and the test sample) are already in
right-eye format.

## Usage

```r
library(archetypes)
load("archetype_24_2.RData")                          # archetype_24_2
vf_td = as.matrix(read.csv("all_sample_24_2_vf.csv"))
weights = predict(archetype_24_2, vf_td)              # VFs x 17 archetype weights
```

Each row of `weights` sums to 1 (up to about 0.002, from the fitting method), and its columns are AT 1 to AT 17.

The script runs on the files in this folder only: it decomposes the saved test sample and plots it
together with the archetypes. It finds its own folder, so it can be run from any working directory:

```bash
Rscript path/to/VFArchetypes/archetype_24_2/archetype_decomposition_24_2.r
```

or in R with `source("path/to/VFArchetypes/archetype_24_2/archetype_decomposition_24_2.r")`. The PDFs are written
to the script's folder.

## License

The code is released under the [MIT License](LICENSE).
