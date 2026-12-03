# VFArchetypes

Archetype decomposition of visual fields (VFs) in glaucoma. Each VF, given as total deviation (TD)
values, is described as a weighted mix of archetypes: typical patterns of visual field loss. Two
sets of archetypes are included, one per folder:

| Folder | Test pattern | Archetypes |
|---|---|---|
| [`archetype_10_2/`](archetype_10_2/) | 10-2 (68 locations) | 17 archetypes of central VF loss (Wang et al., 2020) |
| [`archetype_24_2/`](archetype_24_2/) | 24-2 (52 locations) | 17 archetypes of glaucomatous VF loss (Elze et al., 2015) |

Both use R and the `archetypes` package (tested with R 4.1.2 and `archetypes` 2.2.0.2):

```r
install.packages("archetypes")
```

All VFs must be in **right-eye orientation**: left-eye fields are mirrored left to right first, as
in the training data. The VFs saved in this repository are already in right-eye format.

---

## 10-2 archetypes

> Wang M, Shen LQ, Pasquale LR, Boland MV, Wellik SR, De Moraes CG, Myers JS, Nguyen TD, Ritch R,
> Ramulu P, Wang H. Artificial intelligence classification of central visual field patterns in
> glaucoma. *Ophthalmology*. 2020;127(6):731-738.

| File in `archetype_10_2/` | Contents |
|---|---|
| `archetype_decomposition_10_2.r` | Script: decomposes the test sample and makes the plots |
| `archetype_10_2.RData` | Fitted archetype model `archetype_10_2` |
| `test_sample_10_2_vf.RData`, `.csv`, `.pdf` | 3 sample 10-2 VFs (superior loss, central defect, inferior loss) |
| `archetypes_10_2_paper_order.pdf` | The 17 archetypes, numbered and named as in the paper |
| `archetypes_10_2_weight_order.pdf` | The 17 archetypes, ordered by weight (with the paper number) |
| `fieldplots.with.10.2.r` | VF plotting functions |

Input: 68 TD values per VF, ordered from top left to bottom right.

```r
library(archetypes)
load("archetype_10_2/archetype_10_2.RData")       # archetype_10_2
weights = predict(archetype_10_2, vf_td)           # vf_td: VFs x 68 TD values
```

The weight columns are in the model's original order; the script shows how to reorder them to the
paper's numbering. See [`archetype_10_2/README.md`](archetype_10_2/README.md) for details.

---

## 24-2 archetypes

> Elze T, Pasquale LR, Shen LQ, Chen TC, Wiggs JL, Bex PJ. Patterns of functional vision loss in
> glaucoma determined with archetypal analysis. *Journal of the Royal Society Interface*.
> 2015;12(103):20141118. doi:10.1098/rsif.2014.1118

The model and the TD dataset are taken from that paper's electronic supplementary material
(© 2014 The Author(s), published by the Royal Society).

| File in `archetype_24_2/` | Contents |
|---|---|
| `archetype_decomposition_24_2.r` | Script: decomposes the test sample and makes the plots |
| `archetype_24_2.RData` | Fitted archetype model `archetype_24_2` |
| `all_sample_24_2_vf.csv` | The paper's dataset: TD values of 13,231 24-2 VFs |
| `test_sample_24_2_vf.RData`, `.csv`, `.pdf` | 3 sample VFs from that dataset (superior peripheral defect, inferonasal step, near total loss) |
| `archetypes_24_2.pdf` | Archetypes AT 1–16, numbered and named |
| `fieldplots.with.10.2.r` | VF plotting functions (also draw 24-2 fields) |

Input: 52 TD values per VF (the 54 locations of 24-2 without the two next to the blind spot, 26 and
35), ordered from top left to bottom right. AT 17 is unspecific and usually not used.

```r
library(archetypes)
load("archetype_24_2/archetype_24_2.RData")                         # archetype_24_2
vf_td = as.matrix(read.csv("archetype_24_2/all_sample_24_2_vf.csv"))
weights = predict(archetype_24_2, vf_td)                             # VFs x 17 weights (AT 1-17)
```

See [`archetype_24_2/README.md`](archetype_24_2/README.md) for the archetype names and details.

---

## Running the scripts

Each script uses only the files in its own folder and can be run from any working directory:

```bash
Rscript archetype_10_2/archetype_decomposition_10_2.r
Rscript archetype_24_2/archetype_decomposition_24_2.r
```

The PDFs are written to the script's folder. Each VF's archetype weights sum to 1 (up to about
0.002, from the fitting method).

## License

The code is released under the [MIT License](LICENSE).
