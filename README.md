# NAEP-subscales-study

Data and code for the article

> Briggs, D. C., Shepard, L. A., & Buchbinder, N. (in press). Using NAEP mathematics subscale trends to evaluate Common Core effects. *AERA Open*.

The authors are at the University of Colorado Boulder.

The repository holds the public data extracts the article uses, the script that turns the extracts into analysis files, and one Quarto document that produces every table and figure in the article and its online supplement.

## Folder layout

| Path | Contents |
|---|---|
| `data/raw/` | Extracts from the NAEP Data Explorer and the TIMSS International Data Explorer. `data/raw/README.md` lists every file and how it was obtained. |
| `data/clean/` | The five analysis files that the tables and figures are computed from. |
| `code/01_build_clean_data.R` | Builds the files in `data/clean/` from the files in `data/raw/`. |
| `code/02_tables_and_figures.qmd` | Produces every table and figure from the files in `data/clean/`. |
| `code/02_tables_and_figures.html` | The rendered document, with all tables, figures, and code. |
| `output/tables/` | One CSV file for each table. |
| `output/figures/` | One PNG file for each figure. |

## The analysis files

| File | Contents |
|---|---|
| `NAEP_states_long.rds` | NAEP mathematics, Grades 4 and 8, 1996 to 2022: average scale score, 10th and 90th percentiles, and standard deviation for the composite and the five subscales, for the nation and each jurisdiction, with the percentages of assessed students in several groups. |
| `NAEP_states_reading_long.rds` | NAEP reading, Grades 4 and 8, 1998 to 2022: average scale score and standard deviation for the composite and the subscales. |
| `NAEP_states_siglongtrends_long.rds` | Results of the NAEP Data Explorer significance tests of the change in each jurisdiction's average mathematics score from 2003 to 2011 and from 2011 to 2019. |
| `TIMMS_long.rds` | TIMSS Grade 4 mathematics averages and standard errors by content domain, 2007 to 2019, for the United States and comparison jurisdictions. |
| `TIMMS_g8_long.rds` | The same for TIMSS Grade 8. |

## How to run

The code was run with R 4.5.2, Quarto 1.10.18, and these package versions: dplyr 1.1.4, tidyr 1.3.2, purrr 1.2.1, readr 2.2.0, lme4 2.0.1, fixest 0.14.2, ggplot2 4.0.1, ggrepel 0.9.7, knitr 1.51. The build script also uses tidyverse 2.0.0 and readxl 1.4.5.

Run both commands from the top folder of the repository.

To rebuild the analysis files from the extracts:

```bash
Rscript code/01_build_clean_data.R
```

The build script prints one warning, "NAs introduced by coercion". It is expected: a cell that holds a footnote marker in place of a number becomes a missing value.

To produce the tables and figures:

```bash
quarto render code/02_tables_and_figures.qmd
```

The files in `data/clean/` were written by the first command, so the second command does not depend on running the first. It takes less than a minute. It writes the tables to `output/tables/`, the figures to `output/figures/`, and the rendered document to `code/02_tables_and_figures.html`.

## Where each table and figure comes from

Section names are the headings in `code/02_tables_and_figures.qmd`.

### Article

| Item | Output file | Section of the document |
|---|---|---|
| Table 1 | `output/tables/Table1_changes_by_window.csv` | Table 1. Change in national scores over four windows |
| Table 2 | `output/tables/Table2_90_10_gaps.csv` | Table 2. Difference between the 90th and 10th percentiles, 2011 and 2019 |
| Table 3 | `output/tables/Table3_ITS_slope_changes.csv` | Table 3. Interrupted time series estimates of the change in slope |
| Table 4 | `output/tables/Table4_stacked_DiD.csv` | Table 4. Stacked subscale difference-in-differences |
| Table 5 | `output/tables/Table5_subscale_weights.csv` | Table 5. NAEP and Smarter Balanced subscale weights |
| Figure 1 | `output/figures/Figure1_national_subscale_trends.png` | Figure 1. National subscale and composite trends |
| Figure 2 | `output/figures/Figure2_percentiles_Grade4.png` | Figures 2 and 3. Trends at the 90th and 10th percentiles |
| Figure 3 | `output/figures/Figure3_percentiles_Grade8.png` | Figures 2 and 3. Trends at the 90th and 10th percentiles |
| Figure 4 | `output/figures/Figure4_event_study.png` | Figure 4. Event-study estimates |
| Figure 5 | `output/figures/Figure5_reading_Grade4.png` | Figures 5 and 6. NAEP reading trends by subscale |
| Figure 6 | `output/figures/Figure6_reading_Grade8.png` | Figures 5 and 6. NAEP reading trends by subscale |
| Figure 7 | `output/figures/Figure7_reweighted_Grade4.png` | Figures 7 and 8. Reported and reweighted national composite |
| Figure 8 | `output/figures/Figure8_reweighted_Grade8.png` | Figures 7 and 8. Reported and reweighted national composite |

### Online supplement

| Item | Output file | Section of the document |
|---|---|---|
| Table S-1 | `output/tables/TableS1_ITS_Grade4.csv` | Tables S-1 and S-2. ITS fixed-effects coefficients, 2000/2011 specification |
| Table S-2 | `output/tables/TableS2_ITS_Grade8.csv` | Tables S-1 and S-2. ITS fixed-effects coefficients, 2000/2011 specification |
| Table S-3 | `output/tables/TableS3_CITS_Grade4.csv` | Tables S-3 and S-4. Comparative interrupted time series |
| Table S-4 | `output/tables/TableS4_CITS_Grade8.csv` | Tables S-3 and S-4. Comparative interrupted time series |
| Table S-5 | `output/tables/TableS5_ITS_sensitivity.csv` | Table S-5. Sensitivity of the ITS change in slope to covariates and state fixed effects |
| Table S-6 | `output/tables/TableS6_ITS_all_specifications.csv` | Table S-6. ITS change in slope and t-values, all four specifications |
| Table S-7 | `output/tables/TableS7_subscale_correlations.csv` | Table S-7. Correlations among state mean subscale scores |
| Table S-8 | `output/tables/TableS8_event_study.csv` | Table S-8. Event-study coefficients |
| Table S-9 | `output/tables/TableS9_state_counts.csv` | Table S-9. Number of states with significant changes in mean scores |
| Table S-10 | `output/tables/TableS10_classification_sensitivity.csv` | Table S-10. Sensitivity to the classification of Grade 4 measurement, and a continuous measure of emphasis |
| Table S-11 | `output/tables/TableS11_TIMSS_contrasts.csv` | Tables S-11 and S-12. U.S. TIMSS contrasts, and the same contrasts beside the NAEP contrasts |
| Table S-12 | `output/tables/TableS12_TIMSS_and_NAEP_contrasts_SD_units.csv` | Tables S-11 and S-12. U.S. TIMSS contrasts, and the same contrasts beside the NAEP contrasts |
| Figure S-1 | `output/figures/FigureS1_TIMSS_Grade4.png` | Figures S-1 and S-2. TIMSS trends for the United States and comparison countries |
| Figure S-2 | `output/figures/FigureS2_TIMSS_Grade8.png` | Figures S-1 and S-2. TIMSS trends for the United States and comparison countries |

The last part of the document, "Other numbers quoted in the text", computes the numbers that the article states in its text but that are not in a table.

## Notes on the tables and figures

- The CSV files hold the same values as the published tables. Row and column labels are written in plain text, so a label such as "delta 3" stands for the Greek letter in the published table.
- Table 5 is not computed from data. The weights are entered in the document as they are printed in the article, whose note to Table 5 gives their source (Daro et al., 2020).

## Data sources

- NAEP mathematics and reading results: NAEP Data Explorer, National Center for Education Statistics.
- TIMSS results: TIMSS International Data Explorer, National Center for Education Statistics.
- Subscale weights in Table 5: see the note to Table 5 in the article.

All of the data are public and contain no information about individual students.

## License

The code is released under the MIT License (see `LICENSE`). The data are public extracts from the NAEP Data Explorer and the TIMSS International Data Explorer.

## Contact

Derek C. Briggs, University of Colorado Boulder.
