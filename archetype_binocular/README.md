# Archetype decomposition of binocular visual fields

Decomposes integrated binocular 24-2 visual fields (IVFs; 56 total deviation
locations) into 17 binocular visual field archetypes from:

> Song L, Zha L, Lokhande A, Baek JS, Wang J, Wang M. Atlas of Quality of Life
> in Binocular Visual Field Loss: A Comprehensive Study. *medRxiv*. 2026.
> [doi:10.64898/2026.06.02.26354170](https://doi.org/10.64898/2026.06.02.26354170) (preprint).

## Files

| File | Contents |
|---|---|
| `archetype_decomposition_binocular.r` | Inference and demonstration; paired-eye IVF calculation |
| `archetype_binocular.RData` | Fitted 17-pattern model `archetype_binocular` |
| `fieldplots.r` | IVF visualisation functions |
| `test_sample_binocular_vf.csv` | Three synthetic IVFs (not patient data) |
| `test_sample_binocular_eyes.csv` | Synthetic paired left/right monocular inputs used to construct those IVFs |
| `test_sample_binocular_weights.csv` | Example decomposition, in paper numbering |
| `test_sample_binocular_vf.pdf`, `archetypes_binocular.pdf` | Example fields and fitted archetypes |

The compact model contains the fitted archetype matrix, per-location scaling means
and standard deviations, and a single aggregate row of average training
coefficients for the original model's ordering. It retains the standard
`archetypes` prediction interface; no individual training fields, per-field
coefficients, residuals or fitting history are included. All parameters are
derived from the existing fitted GRN 17-pattern model, without retraining.

## Requirements

Tested with R 4.5.1 and `archetypes` 2.2-0.2:

```r
install.packages("archetypes")
```

## Input format

For an existing IVF, each row must contain 56 finite TD values in dB, using the
columns `td1` to `td56`. These positions are in physical binocular visual space,
ordered from superior to inferior and left to right within each row. They are
not the 52 monocular 24-2 points; they represent the union of both eye grids.
The order, for an 8-row by 10-column grid viewed in visual space, is:

```text
                01 02 03 04
             05 06 07 08 09 10
          11 12 13 14 15 16 17 18
       19 20 21 22 23 24 25 26 27 28
       29 30 31 32 33 34 35 36 37 38
          39 40 41 42 43 44 45 46
             47 48 49 50 51 52
                53 54 55 56
```

The numbers are the suffixes of the `td` column names, not data values.

For two paired monocular 24-2 fields, use 52 TD values per eye, ordered from top
left to bottom right, **both in right-eye orientation** as in the other
subfolders. A left eye in native left-eye orientation must first be mirrored
to the lab's right-eye representation. The 24-2 positions are `td1` to `td54`
excluding `td26` and `td35`. The two matrices must have corresponding rows
and no missing or non-finite values.

`integrate_binocular_vf()` restores the left eye to its physical orientation,
aligns the grids and takes the larger TD at each corresponding location. A point
sampled by only one eye retains that eye's TD. The result is the 56-location IVF
used by the fitted model.

## Archetype order

The 17 patterns are numbered by decreasing aggregate training coefficient,
as in the paper's Figure 2. The percentages below are calculated from the
fitted model, not from the illustrative sample fields.

| Pattern | Weight | Pattern | Weight |
|---|---:|---|---:|
| AT1 | 42.06% | AT10 | 2.87% |
| AT2 | 6.63% | AT11 | 2.75% |
| AT3 | 6.08% | AT12 | 2.67% |
| AT4 | 5.83% | AT13 | 2.45% |
| AT5 | 5.51% | AT14 | 2.32% |
| AT6 | 5.36% | AT15 | 2.01% |
| AT7 | 4.33% | AT16 | 1.61% |
| AT8 | 3.25% | AT17 | 1.21% |
| AT9 | 3.05% | | |

See `archetypes_binocular.pdf` for the corresponding spatial patterns.

## Usage

From this folder:

```r
source("archetype_decomposition_binocular.r")
sample = read.csv("test_sample_binocular_vf.csv")
vf_td = sample[, paste0("td", 1:56)]
weights = decompose_binocular(vf_td)   # rows = VFs; columns = AT1 to AT17
```

Or from paired monocular fields:

```r
eyes = read.csv("test_sample_binocular_eyes.csv")
td_names = paste0("td", (1:54)[-c(26, 35)])
left_td = eyes[, paste0("L_", td_names)]
right_td = eyes[, paste0("R_", td_names)]
colnames(left_td) = colnames(right_td) = td_names
vf_td = integrate_binocular_vf(left_td, right_td)
weights = decompose_binocular(vf_td)
```

The underlying R model can also be loaded directly with `library(archetypes)`
and `load("archetype_binocular.RData")`. Direct `predict(archetype_binocular,
vf_td)` returns columns in the original model order; the inference function
reorders them by descending average training coefficient, as in Figure 2 of
the paper. AT1 is the most common pattern; the 17 coefficients sum to
approximately one (the fitting method uses a soft sum constraint).

Run the example (from repository root, or any working directory with an
appropriate script path):

```bash
Rscript archetype_binocular/archetype_decomposition_binocular.r
```

It writes example weights and PDF figures to the script folder. The code does
not fit a new model or use a patient dataset.

## License

The code is released under the repository's [MIT License](../LICENSE).
