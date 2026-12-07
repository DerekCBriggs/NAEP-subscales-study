# Raw data

This folder holds the extracts that `code/01_build_clean_data.R` reads.
All of them are public data. The NAEP files come from the NAEP Data Explorer and the TIMSS files from the TIMSS International Data Explorer, both maintained by the National Center for Education Statistics.

The build script reads the grade and the scale from each file name. Keep the file names as they are.

## How the NAEP extracts were obtained

1. Open the NAEP Data Explorer.
2. Select the subject (mathematics or reading) and the grade (4 or 8).
3. Select all scales (the composite and each subscale).
4. Select the jurisdictions: National, then all states.
5. Select the variable. "All students" is used for the score files. One student group variable is used for each demographic file.
6. Select the statistics (listed for each folder below).
7. Export the report to Excel. The Data Explorer saves one file for each grade and scale. Each export was saved in `.xlsx` format, which is the format the build script reads.

Results are those for samples in which accommodations were permitted.

For the significance-test files, two more steps follow step 6: after the report is built, choose "Show Reports" and then "Create significance test", and repeat for every scale. Puerto Rico and the Department of Defense Education Activity are excluded at this step, because the Data Explorer cannot run the tests when a jurisdiction has missing data. For many states the tests have no result for 2000.

In the mathematics file names, no suffix after "All students" is the composite, ` - 2` is algebra, ` - 3` is data analysis, statistics, and probability, ` - 4` is geometry, ` - 5` is measurement, and ` - 6` is number properties and operations.
In the reading file names, ` - 2` is gain information, ` - 3` is literary experience, and ` - 4` is perform a task.

## Files

### `naep_math_means_percentiles/`

Average scale scores and the 10th, 25th, 50th, 75th, and 90th percentiles, by jurisdiction and year. Twelve files.

- `NDECoreExcel_Mathematics, Grade 4, All students_20231208000516.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 2_20231208000847.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 3_20231208001228.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 4_20231208001554.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 5_20231208001900.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 6_20231208003107.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students_20231208003316.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 2_20231208003626.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 3_20231208004016.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 4_20231208004325.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 5_20231208004623.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 6_20231208005152.xlsx`

### `naep_math_sd/`

Average scale scores and standard deviations, by jurisdiction and year. Twelve files.

- `NDECoreExcel_Mathematics, Grade 4, All students_20240102175959.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 2_20240102180158.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 3_20240102180342.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 4_20240102180541.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 5_20240102180727.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 6_20240102180918.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students_20240111230948.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 2_20240111231219.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 3_20240111231245.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 4_20240112001852.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 5_20240112002051.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 6_20240112002246.xlsx`

### `naep_demographics/`

Percentages of assessed students in each group, by jurisdiction and year, from the mathematics assessment. Six subfolders with two files each (Grade 4 and Grade 8).

- `disabilities_with504/` (students with disabilities, counting students with a 504 plan)
  - `NDECoreExcel_Mathematics, Grade 4, Disability status of student_20240302021259.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, Disability status of student_20240305230348.xlsx`
- `disabilities_without504/` (students with disabilities, not counting students with a 504 plan)
  - `NDECoreExcel_Mathematics, Grade 4, Disability status of student_20240302021345.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, Disability status of student_20240305230418.xlsx`
- `ell/` (English learners)
  - `NDECoreExcel_Mathematics, Grade 4, Status as English learner, 2_20240302021421.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, Status as English learner, 2_20240305230452.xlsx`
- `frpl/` (eligibility for the National School Lunch Program)
  - `NDECoreExcel_Mathematics, Grade 4, National School Lunch Progra_20240302021219.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, National School Lunch Progra_20240305230314.xlsx`
- `gender/`
  - `NDECoreExcel_Mathematics, Grade 4, Gender_20240302020854.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, Gender_20240305230205.xlsx`
- `race_ethnicity/`
  - `NDECoreExcel_Mathematics, Grade 4, Race ethnicity used to repor_20240229201401.xlsx`
  - `NDECoreExcel_Mathematics, Grade 8, Race ethnicity used to repor_20240305230126.xlsx`

### `naep_reading/`

Reading average scale scores and standard deviations, by jurisdiction and year. Seven files.

- `NDECoreExcel_Reading, Grade 4, All students_20240119204521.xlsx`
- `NDECoreExcel_Reading, Grade 4, All students - 2_20240119204710.xlsx`
- `NDECoreExcel_Reading, Grade 4, All students - 3_20240119204909.xlsx`
- `NDECoreExcel_Reading, Grade 8, All students_20240119204955.xlsx`
- `NDECoreExcel_Reading, Grade 8, All students - 2_20240119205127.xlsx`
- `NDECoreExcel_Reading, Grade 8, All students - 3_20240119205316.xlsx`
- `NDECoreExcel_Reading, Grade 8, All students - 4_20240119205449.xlsx`

### `naep_math_significance/`

Significance tests of the difference in average scale scores between pairs of years, for each jurisdiction (sheet "SIGNIFICANCE TEST 1" of each file). Twelve files.

- `NDECoreExcel_Mathematics, Grade 4, All students_20231031212435.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 2_20231031212446.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 3_20231031212457.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 4_20231031212512.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 5_20231031212528.xlsx`
- `NDECoreExcel_Mathematics, Grade 4, All students - 6_20231031212549.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students_20231101002834.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 2_20231101002843.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 3_20231101002853.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 4_20231101002903.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 5_20231101002913.xlsx`
- `NDECoreExcel_Mathematics, Grade 8, All students - 6_20231101002924.xlsx`

### `timss/`

Average scores and standard errors by jurisdiction and year, 2007 to 2019, from the TIMSS International Data Explorer. Each sheet holds one content domain. Two files.

- `IDEExcelExport-Jan092024-0513PM.xlsx` (Grade 4: mathematics overall, data, geometry and measurement, number)
- `IDEExcelExport-Jan172024-0603PM.xlsx` (Grade 8: mathematics overall, algebra, data, geometry, number)
