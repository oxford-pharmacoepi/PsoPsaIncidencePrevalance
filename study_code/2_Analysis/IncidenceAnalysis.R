
# general population denominator  -----
cdm <- generateDenominatorCohortSet(
  cdm = cdm, name = "denominator",
  cohortDateRange = study_period,
  ageGroup =list(
    c(18, 150),
    c(18, 24),
    c(25, 34),
    c(35, 44),
    c(45, 54),
    c(55, 64),
    c(65, 150)
  ),
  sex = c("Both", "Male", "Female"),
  daysPriorObservation = 365
)

results[["inc"]] <- estimateIncidence(
  cdm = cdm,
  denominatorTable = "denominator",
  outcomeTable = "study_cohorts",
  interval = c("years", "overall"),
  outcomeWashout = Inf,
  repeatedEvents = FALSE
)

results[["period_prev"]] <- estimatePeriodPrevalence(
  cdm = cdm,
  denominatorTable = "denominator",
  outcomeTable = "study_cohorts",
  interval = c("years"),
  completeDatabaseIntervals = TRUE
)

results[["point_prev"]] <- estimatePointPrevalence(
  cdm = cdm,
  denominatorTable = "denominator",
  outcomeTable = "study_cohorts",
  interval = c("years"),
)

##AV age standardisation - code from Ellen - to check with Ellen on Wednesday

#1

cdm <- generateDenominatorCohortSet(
  cdm = cdm,
  name = "denominator",
  cohortDateRange = as.Date(c("2008-01-01", "2020-01-01")),
  ageGroup = list(c(18, 44), c(45, 64), c(65, 150), c(0, 150)),
  sex = c("Male", "Female"),
  daysPriorObservation = 0
)

inc <- estimateIncidence(
  cdm = cdm,
  denominatorTable = "denominator",
  outcomeTable = "outcome",
  interval = c("years", "overall"),
  outcomeWashout = 0,
  repeatedEvents = FALSE
)

inc |> glimpse()

#2
incidenceTidy <- inc |>
  filterSettings(denominator_age_group %in% c("0 to 19", "20 to 64", "65 to 150")) |>
  asIncidenceResult()

incidenceTidy |> glimpse()

#3
standardPop <- mergeAgeGroups(
  standardPopulation("Europe"),
  newGroups = c("0 to 19", "20 to 64", "65 to 150")
) |>
  rename("denominator_age_group" = "age_group")
standardPop |> glimpse()

#4
standardInc <- directlyStandardisedRates(
  data = incidenceTidy,
  refdata = standardPop,
  event = "outcome_count",
  denominator = "person_years",
  age = "denominator_age_group",
  pop = "pop",
  strata = c("incidence_start_date", "denominator_sex", "analysis_interval", "outcome_cohort_name")
)
standardInc |> glimpse()

####5


ageGroups <- standardPopulation(region = "Europe") 

ageGroups |>
  pull(age_group)

#>  [1] "0 to 4"    "5 to 9"    "10 to 14"  "15 to 19"  "20 to 24"  "25 to 29" 
#>  [7] "30 to 34"  "35 to 39"  "40 to 44"  "45 to 49"  "50 to 54"  "55 to 59" 
#> [13] "60 to 64"  "65 to 69"  "70 to 74"  "75 to 79"  "80 to 84"  "85 to 89" 
#> [19] "90 to 150"
#> 
#> 

