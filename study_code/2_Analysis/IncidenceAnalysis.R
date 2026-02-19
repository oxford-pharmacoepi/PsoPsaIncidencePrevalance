# general population demonination
# demoninator for incidence analysis
cdm <- generateDenominatorCohortSet(
  cdm = cdm, name = "denominator_inc",
  cohortDateRange = study_period,
  ageGroup =list(
    c(18, 150),
    c(20, 29),
    c(30, 39),
    c(40, 49),
    c(50, 59),
    c(60, 69),
    c(70, 79),
    c(80, 89),
    c(90, 150)
  ),
  sex = c("Both", "Male", "Female"),
  daysPriorObservation = 365
)

results[["inc"]] <- estimateIncidence(
  cdm = cdm,
  denominatorTable = "denominator_inc",
  outcomeTable = "incprev_cohorts",
  interval = c("years", "overall"),
  outcomeWashout = Inf,
  repeatedEvents = FALSE
)



# demoninator for prevalence analysis
cdm <- generateDenominatorCohortSet(
  cdm = cdm, name = "denominator_prev",
  cohortDateRange = study_period,
  ageGroup =list(
    c(18, 150),
    c(20, 29),
    c(30, 39),
    c(40, 49),
    c(50, 59),
    c(60, 69),
    c(70, 79),
    c(80, 89),
    c(90, 150)
  ),
  sex = c("Both", "Male", "Female"),
  daysPriorObservation = 0
)

results[["period_prev"]] <- estimatePeriodPrevalence(
  cdm = cdm,
  denominatorTable = "denominator_prev",
  outcomeTable = "incprev_cohorts",
  interval = c("years", "overall"),
  completeDatabaseIntervals = TRUE
)

results[["point_prev"]] <- estimatePointPrevalence(
  cdm = cdm,
  denominatorTable = "denominator_prev",
  outcomeTable = "incprev_cohorts",
  interval = c("years"),
)

##Here is where age standardisation starts - code from Elin
set <- omopgenerics::settings(results[["inc"]]) |>
  dplyr::mutate(standardised_incidence = "FALSE")

results[["inc"]]  <- omopgenerics::newSummarisedResult(results[["inc"]], settings = set)


incidenceTidy <- results[["inc"]] |>
  filterSettings(result_type == "incidence",
    denominator_age_group %in% c("20 to 29",
                                              "30 to 39",
                                              "40 to 49",
                                              "50 to 59",
                                              "60 to 69",
                                              "70 to 79",
                                              "80 to 89",
                                              "90 to 150"))

standard <- standardPopulation("Europe") |>
  dplyr::filter(!age_group %in% c("0 to 4", "5 to 9", "10 to 14", "15 to 19"))

standard_adj <- mergeAgeGroups(standard,
                               newGroups = c("20 to 29",
                                             "30 to 39",
                                             "40 to 49",
                                             "50 to 59",
                                             "60 to 69",
                                             "70 to 79",
                                             "80 to 89",
                                             "90 to 150")) |>
  rename("denominator_age_group" = "age_group")

##

standardInc <- directlyStandardiseRates(
  data = incidenceTidy |> asIncidenceResult(),
  refdata = standard_adj,
  event = "outcome_count",
  denominator = "person_years",
  age = "denominator_age_group",
  pop = "pop",
  strata = c(
    "cdm_name", "outcome_cohort_name",
    "incidence_start_date", "incidence_end_date", "analysis_interval",
    "analysis_censor_cohort_name", "analysis_complete_database_intervals",
    "analysis_outcome_washout", "analysis_repeated_events",
    "denominator_days_prior_observation",
    "denominator_end_date", "denominator_requirements_at_entry",
    "denominator_sex", "denominator_start_date",
    "denominator_target_cohort_name", "denominator_time_at_risk")
)

results[["standardised_incidence"]] <- standardInc |>
  dplyr::rename(
    "incidence_100000_pys" = "standardised_rate",
    "incidence_100000_pys_95CI_lower" = "standardised_rate_95CI_lower",
    "incidence_100000_pys_95CI_upper" = "standardised_rate_95CI_upper"
  ) |>
  dplyr::select(!c("crude_rate", "crude_rate_95CI_lower", "crude_rate_95CI_upper")) |>
  dplyr::mutate(
    result_type = "incidence",
    standardised_incidence = "TRUE",
    denominator_age_group = "20 to 150",
    denominator_cohort_name = "denominator_standardised_population"
  ) |>
  omopgenerics::transformToSummarisedResult(
    group = incidenceTidy|> omopgenerics::groupColumns(),
    strata = incidenceTidy |> omopgenerics::strataColumns(),
    additional = incidenceTidy |> omopgenerics::additionalColumns(),
    estimates = c("outcome_count", "person_years", "incidence_100000_pys", "incidence_100000_pys_95CI_lower", "incidence_100000_pys_95CI_upper"),
    settings = c(
      "analysis_censor_cohort_name", "analysis_complete_database_intervals",
      "analysis_outcome_washout", "analysis_repeated_events",
      "denominator_days_prior_observation", "standardised_incidence",
      "denominator_end_date", "denominator_requirements_at_entry",
      "denominator_sex", "denominator_start_date", "result_type",
      "denominator_target_cohort_name", "denominator_time_at_risk",
      "denominator_age_group"
    )
  ) |>
  dplyr::mutate(
    variable_name = dplyr::if_else(.data$estimate_name == "person_years", "Denominator", "Outcome"),
    variable_level = NA_character_
  )



