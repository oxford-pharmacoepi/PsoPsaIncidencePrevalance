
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
  interval = c("years", "overall"),
  completeDatabaseIntervals = TRUE
)

results[["point_prev"]] <- estimatePointPrevalence(
  cdm = cdm,
  denominatorTable = "denominator",
  outcomeTable = "study_cohorts",
  interval = c("years", "overall"),
)
