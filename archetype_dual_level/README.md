# Dual-level archetype decomposition of 24-2 visual fields

Decomposes monocular 24-2 visual fields (52 total deviation locations) into
the 17 trunk patterns and 169 branch patterns of the published pattern tree:

> Song L, Shen LQ, Pasquale LR, et al. Dual-Level Pattern Tree for Visual
> Field Improves Glaucoma Progression and Polygenic Risk Prediction.
> *Transl Vis Sci Technol.* 2025;14(12):11.
> [doi:10.1167/tvst.14.12.11](https://doi.org/10.1167/tvst.14.12.11).

## Files

| File | Contents |
|---|---|
| `archetype_decomposition_dual_level.r` | Inference and example decomposition |
| `archetype_dual_level.RData` | Fitted model `archetype_trunk` and list `archetype_branches` |
| `fieldplots.r` | Visual field plotting functions |
| `test_sample_dual_level_vf.csv` | Three synthetic 24-2 fields (not patient data) |
| `test_sample_dual_level_trunk_weights.csv` | Example 17 trunk coefficients |
| `test_sample_dual_level_branch_weights.csv` | Example 169 branch coefficients (within each trunk) |
| `test_sample_dual_level_trunk_branch_weights.csv` | Example 169 trunk–branch products |
| `test_sample_dual_level_vf.pdf`, `archetypes_dual_level.pdf` | Example fields and fitted trunk/branch patterns |

The compact models contain the fitted archetype matrices, per-location
scaling means and standard deviations, and average training coefficients for
numbering. No training data, per-field coefficients, residuals or fitting
history are included. The models are from the original fitted trunk model
and the branch model selected at the second change point, as described
in the paper's methods. They are not refitted models.

## Requirements

Tested with R 4.5.1 and `archetypes` 2.2-0.2:

```r
install.packages("archetypes")
```

## Input format

Each row contains 52 finite TD values in dB: the 54 positions of a 24-2 field
excluding blind-spot positions 26 and 35, ordered spatially from top left to
bottom right. Input columns are `td1` to `td54`, excluding `td26` and `td35`.
All fields must be in **right-eye orientation** (mirror left-eye fields
first), as in the training data and the original 24-2 subfolder.

## Trunk and branch patterns

The numbering and the pattern count follow the published tree. The weight
column gives the average trunk coefficient in the original fit (rounded).

| Trunk | Pattern description | Weight | Number of branches |
|---|---|---:|---:|
| T1 | Normal field | 35.7% | 10 |
| T2 | Superior peripheral loss | 8.5% | 8 |
| T3 | Nasal loss | 7.3% | 15 |
| T4 | Central loss | 6.1% | 12 |
| T5 | Superotemporal loss | 5.2% | 9 |
| T6 | Temporal loss | 4.1% | 11 |
| T7 | Total field loss | 4.0% | 10 |
| T8 | Superior hemifield loss, paracentral region spared | 4.0% | 8 |
| T9 | Inferonasal loss | 3.5% | 10 |
| T10 | Superior hemifield loss | 3.1% | 9 |
| T11 | Temporal hemifield loss | 3.0% | 9 |
| T12 | Inferior peripheral loss | 2.9% | 10 |
| T13 | Inferior hemifield loss | 2.9% | 9 |
| T14 | Peripheral ring loss | 2.8% | 10 |
| T15 | Nasal hemifield loss | 2.8% | 9 |
| T16 | Superior paracentral loss | 2.1% | 10 |
| T17 | Inferior paracentral loss | 2.0% | 10 |
| **Total** | | | **169** |

See `archetypes_dual_level.pdf` for all fitted trunk and branch fields.

## Usage

From this folder:

```r
source("archetype_decomposition_dual_level.r")
sample = read.csv("test_sample_dual_level_vf.csv")
vf_td = sample[, paste0("td", (1:54)[-c(26, 35)])]
result = decompose_dual_level(vf_td)
result$trunk_weights         # VFs x 17, T1...T17
result$branch_weights        # VFs x 169, T1-B1, T1-B2, ...
result$trunk_branch_weights  # VFs x 169, trunk coefficient * branch coefficient
result$dominant_trunk        # highest-weight trunk for each field
```

The release follows the pattern numbering in Figure 2: trunks are sorted by
their average training coefficient, and each trunk's branches are likewise
sorted independently. The list of fitted branch models is keyed by that
ranked trunk number. The branch counts are listed above.

For each VF, the 17 trunk coefficients sum to approximately one, as do
the coefficients **within each branch model**. Following the paper, the final
trunk–branch coefficient for every pair is the product of the corresponding
trunk and branch coefficients. This gives a 169-column representation whose
row sum is approximately one; it is not restricted to the dominant trunk.
Small departures from one reflect the soft constraint in the original fit.
Coefficients are not renormalised, so the result preserves the original R
model predictions.

Run the example (from the repository root, or any working directory with an
appropriate script path):

```bash
Rscript archetype_dual_level/archetype_decomposition_dual_level.r
```

It writes CSV decompositions and PDF field plots to the script folder.
This is VF pattern decomposition only, not glaucoma progression or
polygenic risk prediction.

## License

The code is released under the repository's [MIT License](../LICENSE).
