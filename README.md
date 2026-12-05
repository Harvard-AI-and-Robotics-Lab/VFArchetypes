# VFArchetypes

Archetype decomposition of visual fields (VFs) in glaucoma. Each VF, given as total deviation (TD)
values, is described as a weighted mix of archetypes: typical patterns of visual field loss. Four
sets of archetypes are included, one per folder:

| Folder | Test pattern | Archetypes |
|---|---|---|
| [`archetype_10_2/`](archetype_10_2/) | 10-2 (68 locations) | 17 archetypes of central VF loss (Wang et al., 2020) |
| [`archetype_24_2/`](archetype_24_2/) | 24-2 (52 locations) | 17 archetypes of glaucomatous VF loss (Elze et al., 2015) |
| [`archetype_binocular/`](archetype_binocular/) | Integrated binocular 24-2 (56 locations) | 17 binocular archetypes (Song et al., 2026) |
| [`archetype_dual_level/`](archetype_dual_level/) | 24-2 (52 locations) | 17 trunk and 169 branch archetypes (Song et al., 2025) |

All use R and the `archetypes` package (the 10-2 and 24-2 scripts were tested with R 4.1.2; the binocular and dual-level scripts were tested with R 4.5.1 and `archetypes` 2.2-0.2):

```r
install.packages("archetypes")
```

All monocular VFs must be in **right-eye orientation**: left-eye fields are mirrored left to right first, as
in the training data. Integrated binocular VFs use their native physical binocular grid; see the
binocular subfolder for details.

---

## 10-2 archetypes

> Wang M, Shen LQ, Pasquale LR, Boland MV, Wellik SR, De Moraes CG, Myers JS, Nguyen TD, Ritch R,
> Ramulu P, Wang H, Tichelaar J, Li D, Bex PJ, Elze T. Artificial intelligence classification of
> central visual field patterns in glaucoma. *Ophthalmology*. 2020;127(6):731-738.
> doi:10.1016/j.ophtha.2019.12.004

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

## Binocular archetypes

> Song L, Zha L, Lokhande A, Baek JS, Wang J, Wang M. Atlas of Quality of Life in Binocular Visual Field Loss: A Comprehensive Study. *medRxiv*. 2026. [doi:10.64898/2026.06.02.26354170](https://doi.org/10.64898/2026.06.02.26354170) (preprint).

Input: 56 integrated binocular TD values. The inference script also provides a function to construct
IVFs from paired 52-location monocular 24-2 fields.

```r
source("archetype_binocular/archetype_decomposition_binocular.r")
weights = decompose_binocular(vf_td) # VFs x 56 TD values -> VFs x 17 weights
```

See [the binocular README](archetype_binocular/README.md) for input conventions, model loading and examples.

---

## Dual-level archetypes

> Song L, Shen LQ, Pasquale LR, et al. Dual-Level Pattern Tree for Visual Field Improves Glaucoma Progression and Polygenic Risk Prediction. *Transl Vis Sci Technol.* 2025;14(12):11. [doi:10.1167/tvst.14.12.11](https://doi.org/10.1167/tvst.14.12.11).

Input: 52 monocular 24-2 TD locations in right-eye orientation. The inference script returns the
17 trunk weights, 169 within-trunk branch weights, and the 169 trunk–branch products in paper order.

```r
source("archetype_dual_level/archetype_decomposition_dual_level.r")
result = decompose_dual_level(vf_td) # VFs x 52 TD values
```

See [the dual-level README](archetype_dual_level/README.md). Both new subfolders contain compact fitted
models and synthetic example data; no individual training records are included.

---

## Running the scripts

Each script uses only the files in its own folder and can be run from any working directory:

```bash
Rscript archetype_10_2/archetype_decomposition_10_2.r
Rscript archetype_24_2/archetype_decomposition_24_2.r
Rscript archetype_binocular/archetype_decomposition_binocular.r
Rscript archetype_dual_level/archetype_decomposition_dual_level.r
```

The PDFs are written to the script's folder. Each single-level decomposition, including the
trunk and each within-trunk branch decomposition, has weights that sum to approximately 1.
Small departures from 1 reflect the original fitting method. The dual-level trunk–branch
products likewise sum to approximately 1.

## License

The code is released under the [MIT License](LICENSE).


## Citation

If you use this repository, please cite the paper for each set of archetypes you use:

```bibtex
@article{wang2020artificial,
  title   = {Artificial Intelligence Classification of Central Visual Field Patterns in Glaucoma},
  author  = {Wang, Mengyu and Shen, Lucy Q. and Pasquale, Louis R. and Boland, Michael V. and
             Wellik, Sarah R. and De Moraes, Carlos Gustavo and Myers, Jonathan S. and
             Nguyen, Thao D. and Ritch, Robert and Ramulu, Pradeep and Wang, Hui and
             Tichelaar, Jorryt and Li, Dian and Bex, Peter J. and Elze, Tobias},
  journal = {Ophthalmology},
  volume  = {127},
  number  = {6},
  pages   = {731--738},
  year    = {2020},
  doi     = {10.1016/j.ophtha.2019.12.004}
}

@article{elze2015patterns,
  title   = {Patterns of Functional Vision Loss in Glaucoma Determined with Archetypal Analysis},
  author  = {Elze, Tobias and Pasquale, Louis R. and Shen, Lucy Q. and Chen, Teresa C. and
             Wiggs, Janey L. and Bex, Peter J.},
  journal = {Journal of the Royal Society Interface},
  volume  = {12},
  number  = {103},
  pages   = {20141118},
  year    = {2015},
  doi     = {10.1098/rsif.2014.1118}
}

@article{song2026atlas,
  title   = {Atlas of Quality of Life in Binocular Visual Field Loss: A Comprehensive Study},
  author  = {Song, Luo and Zha, Lucy and Lokhande, Anagha and Baek, Julia Seungjoo and
             Wang, Jinghan and Wang, Mengyu},
  journal = {medRxiv},
  year    = {2026},
  note    = {Preprint},
  doi     = {10.64898/2026.06.02.26354170}
}

@article{song2025dual,
  title   = {Dual-Level Pattern Tree for Visual Field Improves Glaucoma Progression and
             Polygenic Risk Prediction},
  author  = {Song, Luo and Shen, Lucy Q. and Pasquale, Louis R. and Boland, Michael V. and
             Wellik, Sarah R. and De Moraes, Carlos Gustavo and Segre, Ayellet and
             Wiggs, Janey L. and Turman, Constance and Myers, Jonathan S. and Elze, Tobias and
             Zebardast, Nazlee and Friedman, David S. and Kang, Jae H. and Wang, Mengyu},
  journal = {Translational Vision Science \& Technology},
  volume  = {14},
  number  = {12},
  pages   = {11},
  year    = {2025},
  doi     = {10.1167/tvst.14.12.11}
}
```
