# Archetype decomposition of 10-2 visual fields

Decomposes 10-2 visual fields (total deviation, 68 locations) into the 17 archetypes of central
visual field patterns from:

> Wang M, Shen LQ, Pasquale LR, Boland MV, Wellik SR, De Moraes CG, Myers JS, Nguyen TD, Ritch R,
> Ramulu P, Wang H, Tichelaar J, Li D, Bex PJ, Elze T. Artificial intelligence classification of
> central visual field patterns in glaucoma. *Ophthalmology*. 2020;127(6):731-738.
> doi:10.1016/j.ophtha.2019.12.004

## Files

| File | Contents |
|---|---|
| `archetype_decomposition_10_2.r` | Main script: decomposes the test sample and makes the plots |
| `fieldplots.with.10.2.r` | Visual field plotting functions (`plotfield.normalized()`) |
| `archetype_10_2.RData` | Fitted archetype model `archetype_10_2` (R package `archetypes`) |
| `test_sample_10_2_vf.RData`, `.csv` | 3 sample 10-2 VFs (superior loss, central defect, inferior loss): eye (`righteye`), MD, 68 TD values (right-eye format) and archetype weights (paper numbering) |
| `test_sample_10_2_vf.pdf` | Plot of the 3 sample VFs |
| `archetypes_10_2_paper_order.pdf` | The 17 archetypes, numbered and named as in the paper |
| `archetypes_10_2_weight_order.pdf` | The 17 archetypes, ordered by weight (with the paper number) |

The model file contains the 17 archetypes, the location means and standard deviations used for
scaling, and the average weight of each archetype in the training data. Per-field training data are
not included.

## Requirements

Tested with R 4.1.2 and the `archetypes` package 2.2.0.2:

```r
install.packages("archetypes")
```

## Input format

Each visual field is a row of 68 total deviation (TD) values in dB, ordered from top left to bottom
right, in **right-eye orientation**: left-eye fields must be mirrored left to right first, as in the
training data. The plotting functions do not flip eyes.

The VFs saved in this repository (`test_sample_10_2_vf.RData`, `.csv`) are already in right-eye
format, including the left eye (`righteye = 0`); `righteye` only records which eye was tested.

## Usage

```r
library(archetypes)
load("archetype_10_2.RData")                    # archetype_10_2
weights = predict(archetype_10_2, vf_td)        # vf_td: VFs x 68 TD values
```

Each row of `weights` sums to 1 (up to about 0.002, from the fitting method). The columns are in the model's original order;
`archetype_decomposition_10_2.r` shows how to reorder them to the paper's numbering
(`at_orders$paper`).

The script runs on the files in this folder only: it decomposes the saved test sample and plots it
together with the archetypes. It finds its own folder, so it can be run from any working directory:

```bash
Rscript path/to/VFArchetypes/archetype_10_2/archetype_decomposition_10_2.r
```

or in R with `source("path/to/VFArchetypes/archetype_10_2/archetype_decomposition_10_2.r")`. The PDFs are written
to the script's folder.

## License

The code is released under the [MIT License](LICENSE).
