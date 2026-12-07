# Build the analysis files in data/clean/ from the extracts in data/raw/.
#
# Run from the repository root:  Rscript code/01_build_clean_data.R
#
# Input (see data/raw/README.md for how each extract was obtained):
#   data/raw/naep_math_means_percentiles/   NAEP mathematics means and percentiles, one file per grade and scale
#   data/raw/naep_math_sd/                  NAEP mathematics means and standard deviations, one file per grade and scale
#   data/raw/naep_demographics/<group>/     percentages of assessed students by group, one file per grade
#   data/raw/naep_reading/                  NAEP reading means and standard deviations, one file per grade and scale
#   data/raw/naep_math_significance/        NAEP Data Explorer significance tests between years, one file per grade and scale
#   data/raw/timss/                         TIMSS International Data Explorer extracts, one file per grade
#
# Output:
#   data/clean/NAEP_states_long.rds
#   data/clean/NAEP_states_reading_long.rds
#   data/clean/NAEP_states_siglongtrends_long.rds
#   data/clean/TIMMS_long.rds
#   data/clean/TIMMS_g8_long.rds
#
# Grade and scale are read from the file names, so the extracts must keep the names
# they were given by the NAEP Data Explorer. In the mathematics files a name with no
# suffix after "All students" is the composite; " - 2" is algebra, " - 3" data,
# " - 4" geometry, " - 5" measurement, and " - 6" number. In the reading files
# " - 2" is gain information, " - 3" literary experience, and " - 4" perform a task.

suppressPackageStartupMessages({
  library(tidyverse)
  library(readxl)
})

root  <- if (dir.exists("data/raw")) "." else ".."
raw   <- function(...) file.path(root, "data", "raw", ...)
clean <- function(f) file.path(root, "data", "clean", f)
dir.create(file.path(root, "data", "clean"), showWarnings = FALSE, recursive = TRUE)

xlsx_files <- function(dir) list.files(dir, pattern = "[.]xlsx$", full.names = TRUE)

# Assessment years kept. Rows of an extract whose Year value is not exactly one of
# these (earlier years, and any year printed with a footnote marker) are dropped.
math_years    <- c("2022", "2019", "2017", "2015", "2013", "2011", "2009", "2007", "2005", "2003", "2000", "1996")
reading_years <- c("2022", "2019", "2017", "2015", "2013", "2011", "2009", "2007", "2005", "2003", "2000", "1998")

# Turn the file name of a mathematics extract into grade and scale
math_grade_scale <- function(df) {
  df |>
    separate_wider_delim(scale, delim = ",", names = c("domain", "grade", "other")) |>
    separate_wider_delim(other, delim = "_", names = c("scale", "other")) |>
    select(!domain) |> select(!other) |>
    mutate(scale = str_replace(scale, " All students - 2", "Algebra")) |>
    mutate(scale = str_replace(scale, " All students - 3", "Data")) |>
    mutate(scale = str_replace(scale, " All students - 4", "Geometry")) |>
    mutate(scale = str_replace(scale, " All students - 5", "Measurement")) |>
    mutate(scale = str_replace(scale, " All students - 6", "Number")) |>
    mutate(scale = str_replace(scale, " All students", "Composite")) |>
    mutate(grade = str_sub(grade, 2, 8))
}

# NAEP mathematics: means and percentiles ---------------------------------
# The table starts after 7 header rows. A dash marks a missing value and the
# double dagger marks an estimate that did not meet reporting standards.
data <- xlsx_files(raw("naep_math_means_percentiles")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 7) |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    all_students = `All students`,
    avg_scale_score = `Average scale score`,
    pct_10 = `10th percentile`,
    pct_25 = `25th percentile`,
    pct_50 = `50th percentile`,
    pct_75 = `75th percentile`,
    pct_90 = `90th percentile`
  )) |>
  map(\(df) df |> mutate(
    avg_scale_score = parse_number(if_else(avg_scale_score == "‡", "", avg_scale_score)),
    pct_10 = parse_number(if_else(pct_10 == "‡", "", pct_10)),
    pct_25 = parse_number(if_else(pct_25 == "‡", "", pct_25)),
    pct_50 = parse_number(if_else(pct_50 == "‡", "", pct_50)),
    pct_75 = parse_number(if_else(pct_75 == "‡", "", pct_75)),
    pct_90 = parse_number(if_else(pct_90 == "‡", "", pct_90))
  )) |>
  map(\(df) df |> mutate(diff_90_10 = pct_90 - pct_10)) |>
  map(\(df) df |> select(c(year, state, avg_scale_score, diff_90_10, pct_10, pct_90))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  math_grade_scale() |>
  mutate(year = as.numeric(year))

# NAEP mathematics: standard deviations -----------------------------------
data_sd <- xlsx_files(raw("naep_math_sd")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 7) |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    all_students = `All students`,
    avg_scale_score = `Average scale score`,
    sd = `Standard deviation`
  )) |>
  map(\(df) df |> mutate(
    avg_scale_score = parse_number(if_else(avg_scale_score == "‡", "", avg_scale_score)),
    sd = parse_number(if_else(sd == "‡", "", sd))
  )) |>
  map(\(df) df |> select(c(year, state, sd))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  math_grade_scale() |>
  mutate(year = as.numeric(year))

data_full <- full_join(data, data_sd, by = c("grade", "scale", "year", "state"))

# NAEP mathematics: percentages of assessed students by group -------------
# Each indicator has its own table layout, so each is read separately. These
# tables start after 9 header rows. "#" marks a percentage that rounds to zero.

# Turn the file name of a demographic extract into grade
demographic_grade <- function(df, parts = c("domain", "grade", "other")) {
  df |>
    separate_wider_delim(scale, delim = ",", names = parts) |>
    select(!any_of(c("domain", "other", "number"))) |>
    mutate(grade = str_sub(grade, 2, 8)) |>
    mutate(year = as.numeric(year))
}

## Students with disabilities, including those with a 504 plan
data_dis_with504 <- xlsx_files(raw("naep_demographics", "disabilities_with504")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    dis_with504 = Percentage...3,
    nondis_with504 = Percentage...4
  )) |>
  map(\(df) df |> mutate(
    dis_with504 = if_else(dis_with504 == "‡", "", dis_with504),
    nondis_with504 = if_else(nondis_with504 == "‡", "", nondis_with504)
  )) |>
  map(\(df) df |> select(c(year, state, dis_with504))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade() |>
  mutate(dis_with504 = as.numeric(dis_with504))

## Students with disabilities, excluding those with a 504 plan
data_dis_without504 <- xlsx_files(raw("naep_demographics", "disabilities_without504")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    dis_without504 = Percentage...3,
    nondis_without504 = Percentage...4
  )) |>
  map(\(df) df |> select(c(year, state, dis_without504))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade() |>
  mutate(dis_without504 = as.numeric(dis_without504))

## English learners (the file name has one more comma than the others)
data_ell <- xlsx_files(raw("naep_demographics", "ell")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    ell = Percentage...3,
    notell = Percentage...4
  )) |>
  map(\(df) df |> select(c(year, state, ell))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade(parts = c("domain", "grade", "other", "number")) |>
  mutate(ell = as.numeric(ell))

## Race and ethnicity
data_race <- xlsx_files(raw("naep_demographics", "race_ethnicity")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    white = Percentage...3,
    black = Percentage...4,
    hispanic = Percentage...5,
    asian = Percentage...6,
    native = Percentage...7,
    two_or_more = Percentage...8
  )) |>
  map(\(df) df |> mutate(
    white = if_else(white == "#", "0", white),
    black = if_else(black == "#", "0", black),
    hispanic = if_else(hispanic == "#", "0", hispanic),
    asian = if_else(asian == "#", "0", asian),
    native = if_else(native == "#", "0", native),
    two_or_more = if_else(two_or_more == "#", "0", two_or_more),
    white = if_else(white == "‡", "", white),
    black = if_else(black == "‡", "", black),
    hispanic = if_else(hispanic == "‡", "", hispanic),
    asian = if_else(asian == "‡", "", asian),
    native = if_else(native == "‡", "", native),
    two_or_more = if_else(two_or_more == "‡", "", two_or_more)
  )) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade() |>
  mutate(white = as.numeric(white),
         black = as.numeric(black),
         hispanic = as.numeric(hispanic),
         asian = as.numeric(asian),
         native = as.numeric(native),
         two_or_more = as.numeric(two_or_more))

## Eligibility for the National School Lunch Program
data_frpl <- xlsx_files(raw("naep_demographics", "frpl")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    frpl = Percentage...3,
    non_frpl = Percentage...4,
    noinfo = Percentage...5
  )) |>
  map(\(df) df |> select(c(year, state, frpl))) |>
  map(\(df) df |> mutate(
    frpl = if_else(frpl == "#", "0", frpl),
    frpl = if_else(frpl == "‡", "", frpl)
  )) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade() |>
  mutate(frpl = as.numeric(frpl))

## Gender
data_gender <- xlsx_files(raw("naep_demographics", "gender")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 9, .name_repair = "unique_quiet") |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    male = Percentage...3,
    female = Percentage...4
  )) |>
  map(\(df) df |> mutate(
    male = if_else(male == "‡", "", male),
    female = if_else(female == "‡", "", female)
  )) |>
  map(\(df) df |> select(c(year, state, female))) |>
  map(\(df) df |> filter(year %in% math_years)) |>
  list_rbind(names_to = "scale") |>
  demographic_grade() |>
  mutate(female = as.numeric(female))

# Merge achievement and demographics, and save ----------------------------
data_demographics <- data_dis_with504 |>
  full_join(data_dis_without504, by = c("grade", "year", "state")) |>
  full_join(data_ell, by = c("grade", "year", "state")) |>
  full_join(data_frpl, by = c("grade", "year", "state")) |>
  full_join(data_gender, by = c("grade", "year", "state")) |>
  full_join(data_race, by = c("grade", "year", "state"))

data_full <- data_full |>
  full_join(data_demographics, by = c("grade", "year", "state"))

write_rds(data_full, clean("NAEP_states_long.rds"))

# NAEP reading ------------------------------------------------------------
data_reading <- xlsx_files(raw("naep_reading")) |>
  set_names(basename) |>
  map(readxl::read_excel, na = c("—", ""), skip = 7) |>
  map(\(df) df |> rename(
    year = Year,
    state = Jurisdiction,
    all_students = `All students`,
    avg_scale_score = `Average scale score`,
    sd = `Standard deviation`
  )) |>
  map(\(df) df |> mutate(
    avg_scale_score = parse_number(if_else(avg_scale_score == "‡", "", avg_scale_score)),
    sd = parse_number(if_else(sd == "‡", "", sd))
  )) |>
  map(\(df) df |> select(c(year, state, avg_scale_score, sd))) |>
  map(\(df) df |> filter(year %in% reading_years)) |>
  list_rbind(names_to = "scale") |>
  separate_wider_delim(scale, delim = ",", names = c("domain", "grade", "other")) |>
  separate_wider_delim(other, delim = "_", names = c("scale", "other")) |>
  select(!domain) |> select(!other) |>
  mutate(scale = str_replace(scale, " All students - 2", "Gain information")) |>
  mutate(scale = str_replace(scale, " All students - 3", "Literary experience")) |>
  mutate(scale = str_replace(scale, " All students - 4", "Perform a task")) |>
  mutate(scale = str_replace(scale, " All students", "Composite")) |>
  mutate(grade = str_sub(grade, 2, 8)) |>
  mutate(year = as.numeric(year))

write_rds(data_reading, clean("NAEP_states_reading_long.rds"))

# TIMSS -------------------------------------------------------------------
# Each sheet of an extract holds one content domain, with year, jurisdiction,
# average, and standard error in a fixed cell range.

## Grade 4
path <- raw("timss", "IDEExcelExport-Jan092024-0513PM.xlsx")

timss <- path |>
  excel_sheets() |>
  set_names() |>
  map_df(~ read_excel(path = path, sheet = .x, range = "B12:E60"), .id = "sheet")

timss <- timss |>
  fill(Year) |>
  filter(Jurisdiction == "United States" | Jurisdiction == "Florida-USA" |
           Jurisdiction == "Australia" | Jurisdiction == "England-GBR" |
           Jurisdiction == "Germany" | Jurisdiction == "Japan" |
           Jurisdiction == "Netherlands") |>
  rename(scale = sheet,
         year = Year,
         jurisdiction = Jurisdiction,
         score = Average,
         se = `Standard Error`) |>
  mutate(jurisdiction = if_else(jurisdiction == "Florida-USA", "Florida", jurisdiction),
         score = if_else(score == "—", NA, score),
         se = if_else(se == "†", NA, se)) |>
  mutate(scale = case_when(
    scale == "Report 1- Table" ~ "Math",
    scale == "Report 2- Table" ~ "Data",
    scale == "Report 3- Table" ~ "Geom & Meas",
    scale == "Report 4- Table" ~ "Number"
  ))

write_rds(timss, clean("TIMMS_long.rds"))

## Grade 8
path <- raw("timss", "IDEExcelExport-Jan172024-0603PM.xlsx")

timss <- path |>
  excel_sheets() |>
  set_names() |>
  map_df(~ read_excel(path = path, sheet = .x, range = "B12:E40"), .id = "sheet")

timss <- timss |>
  fill(Year) |>
  filter(Jurisdiction == "United States" | Jurisdiction == "Korea, Rep. of" |
           Jurisdiction == "Australia" | Jurisdiction == "England-GBR" |
           Jurisdiction == "Norway (8)" | Jurisdiction == "Japan" |
           Jurisdiction == "Sweden") |>
  rename(scale = sheet,
         year = Year,
         jurisdiction = Jurisdiction,
         score = Average,
         se = `Standard Error`) |>
  mutate(jurisdiction = if_else(jurisdiction == "Korea, Rep. of", "Korea", jurisdiction),
         jurisdiction = if_else(jurisdiction == "Norway (8)", "Norway", jurisdiction),
         score = if_else(score == "—", NA, score),
         se = if_else(se == "†", NA, se)) |>
  mutate(scale = case_when(
    scale == "Report 1- Table" ~ "Math",
    scale == "Report 2- Table" ~ "Algebra",
    scale == "Report 3- Table" ~ "Data",
    scale == "Report 4- Table" ~ "Geometry",
    scale == "Report 5- Table" ~ "Number"
  ))

write_rds(timss, clean("TIMMS_g8_long.rds"))

# NAEP mathematics: significance of changes, 2003 to 2011 and 2011 to 2019 ----
# Each extract is a matrix of significance tests between pairs of years for
# every jurisdiction. A cell begins with "<", ">", or "x". These are coded
# -1 (significant decrease), 1 (significant increase), and 0 (no significant
# change). Two columns are kept: the test of 2019 against 2011 and the test of
# 2011 against 2003. Jurisdictions are numbered in the order in which they
# appear in the extract; number 1 is the nation.

first_character <- function(x) substring(x, 1, 1)
sign_of_change  <- function(x) case_when(x == "<" ~ -1, x == "x" ~ 0, x == ">" ~ 1)

data_long_term <- xlsx_files(raw("naep_math_significance")) |>
  set_names(basename) |>
  map(readxl::read_excel, sheet = "SIGNIFICANCE TEST 1", skip = 11, .name_repair = "unique_quiet") |>
  map(\(df) df |> select(National, ...7, ...11)) |>
  map(\(df) df |> rename(
    year = National,
    trend_2011_2019 = ...7,
    trend_2003_2011 = ...11
  )) |>
  map(\(df) df |> mutate(year = case_match(year, c("2011", "2019") ~ year))) |>
  map(\(df) df |> filter(!is.na(year))) |>
  map(\(df) df |> filter(year == 2011 | year == 2019)) |>
  map(\(df) df |> mutate(across(matches("trend"), first_character))) |>
  map(\(df) df |> mutate(across(matches("trend"), sign_of_change))) |>
  map(\(df) df |> group_by(year)) |>
  map(\(df) df |> mutate(
    trend_2011_2019 = case_when(year == 2019 ~ trend_2011_2019),
    trend_2003_2011 = case_when(year == 2011 ~ trend_2003_2011)
  )) |>
  map(\(df) df |> mutate(state = row_number())) |>
  map(\(df) df |> group_by(state)) |>
  map(\(df) df |> summarize(
    trend_2011_2019 = mean(trend_2011_2019, na.rm = TRUE),
    trend_2003_2011 = mean(trend_2003_2011, na.rm = TRUE)
  )) |>
  list_rbind(names_to = "scale") |>
  separate_wider_delim(scale, delim = ",", names = c("domain", "grade", "other")) |>
  separate_wider_delim(other, delim = "_", names = c("scale", "other")) |>
  select(!domain) |> select(!other) |>
  mutate(scale = str_replace(scale, " All students - 2", "algebra")) |>
  mutate(scale = str_replace(scale, " All students - 3", "data")) |>
  mutate(scale = str_replace(scale, " All students - 4", "geometry")) |>
  mutate(scale = str_replace(scale, " All students - 5", "measurement")) |>
  mutate(scale = str_replace(scale, " All students - 6", "numbers")) |>
  mutate(scale = str_replace(scale, " All students", "composite")) |>
  mutate(grade = str_sub(grade, 2, 8))

write_rds(data_long_term, clean("NAEP_states_siglongtrends_long.rds"))

message("Wrote five files to ", file.path(root, "data", "clean"))
