

#library(here)
#read.csv(here("/home/AD_NDORMS/araniv/PsoPsaIncidencePrevalance/study_code/1_InstantiateCohorts/Comorbidites"))
#read.csv(here("/home/AD_NDORMS/araniv/PsoPsaIncidencePrevalance/study_code/1_InstantiateCohorts/Medications"))


##Code to add the psa_general cohort to the characterisation

codes <- importCodelist(here::here("1_InstantiateCohorts", "OutcomeCohorts"), "csv")

codes_inc = codes[names(codes) != "psa_general"]



#Incidence/Prevalence cohorts
cdm$incprev_cohorts <- conceptCohort(cdm, conceptSet =codes_inc,
                                   name = "incprev_cohorts") |>
  requireAge(ageRange = c(18, 150)) |>
  exitAtObservationEnd()


#Incident users (for Characterisation cohorts, survival etc).
cdm$charact_cohorts <- conceptCohort(cdm, conceptSet = codes,
                                   name = "charact_cohorts") |>
  requireIsFirstEntry() |>
  requireAge(ageRange = c(18, 150)) |>
  requirePriorObservation(indexDate = "cohort_start_date",
                          minPriorObservation = 365) |>
  exitAtObservationEnd() |>
  requireInDateRange(dateRange = study_period)





#Comorbidities cohorts
como_codes =  importCodelist(here::here("1_InstantiateCohorts", "Comorbidites"), "csv")

cdm$com_cohort <- conceptCohort(cdm, conceptSet = como_codes,
                                     name = "com_cohort")

###add logic co-morbs here
# ---- CHD cohort (Coronary Heart Disease composite) ---------------------------
#' Create a CHD cohort by combining CAD NOS, myocardial infarction,
#' stable angina (broad), and unstable angina into a single union cohort.
#'
#' @param cdm CDM reference object
#' @return Updated CDM with cdm$chd cohort
createChdCohort <- function(cdm) {
  cad_ids    <- readConceptIds(here("cohorts_complex", "chd", "cad_nos.csv"))
  mi_ids     <- readConceptIds(here("cohorts_complex", "chd", "myocardial infarction.csv"))
  ua_ids     <- readConceptIds(here("cohorts_complex", "chd", "unstable angina.csv"))
  sa_b_ids   <- readConceptIds(here("cohorts_complex", "chd", "stable angina_broad.csv"))

  all_ids <- unique(c(cad_ids, mi_ids, ua_ids, sa_b_ids))

  cdm$chd <- conceptCohort(
    cdm = cdm,
    conceptSet = list("chd" = all_ids),
    name = "chd",
    exit = "event_start_date"
  )
  return(cdm)
}


# ---- Hypercholesterolaemia cohort --------------------------------------------
#' Create a Hypercholesterolaemia cohort:
#'   Condition codes OR total cholesterol >= 240 mg/dL (>= 6.2 mmol/L) OR
#'   LDL cholesterol >= 160 mg/dL (>= 4.14 mmol/L)
#'
#' @param cdm CDM reference object
#' @return Updated CDM with cdm$hypercholesterolaemia cohort
createHypercholesterolemiaCohort <- function(cdm) {
  cond_ids <- readConceptIds(here("cohorts_complex", "dyslipidemia", "hypercholesterolemia_condition.csv"))
  tc_ids   <- readConceptIds(here("cohorts_complex", "dyslipidemia", "total cholesterol.csv"))
  ldl_ids  <- readConceptIds(here("cohorts_complex", "dyslipidemia", "ldl cholesterol.csv"))

  # Condition-based
  cdm$hyperchol_cond <- conceptCohort(
    cdm = cdm,
    conceptSet = list("hypercholesterolaemia_cond" = cond_ids),
    name = "hyperchol_cond",
    exit = "event_start_date"
  )

  # Total cholesterol >= 240 mg/dL (unit 8840) or >= 6.2 mmol/L (unit 8753)
  cdm$hyperchol_tc <- measurementCohort(
    cdm = cdm,
    conceptSet = list("hyperchol_tc" = tc_ids),
    valueAsNumber = list("hyperchol_tc" = list("8840" = c(240, Inf), "8753" = c(6.2, Inf))),
    name = "hyperchol_tc"
  )

  # LDL cholesterol >= 160 mg/dL (unit 8840) or >= 4.14 mmol/L (unit 8753)
  cdm$hyperchol_ldl <- measurementCohort(
    cdm = cdm,
    conceptSet = list("hyperchol_ldl" = ldl_ids),
    valueAsNumber = list("hyperchol_ldl" = list("8840" = c(160, Inf), "8753" = c(4.14, Inf))),
    name = "hyperchol_ldl"
  )

  # Union all three
  cdm <- omopgenerics::bind(
    cdm$hyperchol_cond, cdm$hyperchol_tc, cdm$hyperchol_ldl,
    name = "hypercholesterolaemia_tmp"
  )
  cdm$hypercholesterolaemia <- cdm$hypercholesterolaemia_tmp |>
    unionCohorts(
      cohortName = "hypercholesterolaemia",
      name = "hypercholesterolaemia",
      keepOriginalCohorts = FALSE
    )

  return(cdm)
}

# ---- Dyslipidemia cohort -----------------------------------------------------
#' Create a Dyslipidemia cohort:
#'   Condition codes (dyslipidemia OR hypercholesterolaemia) OR
#'   total cholesterol >= 240 mg/dL (>= 6.2 mmol/L) OR
#'   LDL >= 160 mg/dL (>= 4.14 mmol/L) OR
#'   triglycerides >= 200 mg/dL (>= 2.3 mmol/L) OR
#'   HDL < 40 mg/dL (< 1.03 mmol/L)
#'
#' @param cdm CDM reference object
#' @return Updated CDM with cdm$dyslipidemia cohort
createDyslipidemiaCohort <- function(cdm) {
  dyslip_ids    <- readConceptIds(here("cohorts_complex", "dyslipidemia", "dyslipidemia.csv"))
  hyperchol_ids <- readConceptIds(here("cohorts_complex", "dyslipidemia", "hypercholesterolemia_condition.csv"))
  tc_ids        <- readConceptIds(here("cohorts_complex", "dyslipidemia", "total cholesterol.csv"))
  ldl_ids       <- readConceptIds(here("cohorts_complex", "dyslipidemia", "ldl cholesterol.csv"))
  trig_ids      <- readConceptIds(here("cohorts_complex", "dyslipidemia", "triglyceride.csv"))
  hdl_ids       <- readConceptIds(here("cohorts_complex", "dyslipidemia", "hdl cholesterol.csv"))

  cond_ids <- unique(c(dyslip_ids, hyperchol_ids))

  # Condition-based
  cdm$dyslip_cond <- conceptCohort(
    cdm = cdm,
    conceptSet = list("dyslip_cond" = cond_ids),
    name = "dyslip_cond",
    exit = "event_start_date"
  )

  # Total cholesterol >= 240 mg/dL or >= 6.2 mmol/L
  cdm$dyslip_tc <- measurementCohort(
    cdm = cdm,
    conceptSet = list("dyslip_tc" = tc_ids),
    valueAsNumber = list("dyslip_tc" = list("8840" = c(240, Inf), "8753" = c(6.2, Inf))),
    name = "dyslip_tc"
  )

  # LDL >= 160 mg/dL or >= 4.14 mmol/L
  cdm$dyslip_ldl <- measurementCohort(
    cdm = cdm,
    conceptSet = list("dyslip_ldl" = ldl_ids),
    valueAsNumber = list("dyslip_ldl" = list("8840" = c(160, Inf), "8753" = c(4.14, Inf))),
    name = "dyslip_ldl"
  )

  # Triglycerides >= 200 mg/dL or >= 2.3 mmol/L
  cdm$dyslip_trig <- measurementCohort(
    cdm = cdm,
    conceptSet = list("dyslip_trig" = trig_ids),
    valueAsNumber = list("dyslip_trig" = list("8840" = c(200, Inf), "8753" = c(2.3, Inf))),
    name = "dyslip_trig"
  )

  # HDL < 40 mg/dL or < 1.03 mmol/L
  cdm$dyslip_hdl <- measurementCohort(
    cdm = cdm,
    conceptSet = list("dyslip_hdl" = hdl_ids),
    valueAsNumber = list("dyslip_hdl" = list("8840" = c(0, 39.99), "8753" = c(0, 1.0299))),
    name = "dyslip_hdl"
  )

  # Union all
  cdm <- omopgenerics::bind(
    cdm$dyslip_cond, cdm$dyslip_tc, cdm$dyslip_ldl, cdm$dyslip_trig, cdm$dyslip_hdl,
    name = "dyslipidemia_tmp"
  )
  cdm$dyslipidemia <- cdm$dyslipidemia_tmp |>
    unionCohorts(
      cohortName = "dyslipidemia",
      name = "dyslipidemia",
      keepOriginalCohorts = FALSE
    )

  return(cdm)
}


# ---- Obesity cohort ----------------------------------------------------------
#' Generates an obesity cohort based on disease codes.
#' This cohort contains all entries of obesity disease codes (start date == end_date)
#' for a subject.
#'
#' @param cdm cdm
#' @param tblName name of the table to write the obesity cohort
#'
#' @return cdm
getObesityCohortDiseaseCodesAllEntries <- function(cdm, tblName) {
  cond_ids <- readConceptIds(here("cohorts_complex", "obesity", "obesity_condition.csv"))

  cdm[[tblName]] <- conceptCohort(
    cdm = cdm,
    conceptSet = list("obesity_condition" = cond_ids),
    name = tblName,
    exit = "event_start_date"
  )
  return(cdm)
}

#' Generates an obesity cohort based on BMI entries that satisfy pre-defined thresholds.
#' This cohort contains all entries of such BMI entries (start date == end_date)
#' for a subject.
#'
#' @param cdm cdm
#' @param tblName name of the table to write the obesity cohort
#'
#' @return cdm
getObesityCohortsBMIAllEntries <- function(cdm, tblName) {
  tblFilteredM <- "tbl_meas_filt"
  tblBMICohort <- "tbl_bmi_cohort"
  tblThres <- "tbl_thresholds"
  # read csv with age, sex, bmi thresholds
  thresPath <- here("extras", "BMI_cutoff.csv")
  thresholds <- readr::read_csv(thresPath, show_col_types = FALSE)

  cdm <- omopgenerics::insertTable(cdm, tblThres, thresholds, overwrite = TRUE)

  # create BMI cohort from measurement concept IDs
  measurementConceptIds <- readConceptIds(
    here("cohorts_complex", "obesity", "obesity_measurement.csv")
  )

  cdm[[tblBMICohort]] <- conceptCohort(
    cdm = cdm,
    conceptSet = list("bmi" = measurementConceptIds),
    name = tblBMICohort,
    exit = "event_start_date"
  )

  numRecords <- cdm[[tblBMICohort]] %>%
    dplyr::tally() %>%
    dplyr::pull(n)

  # Subset measurements table to BMI measurements
  cdm[[tblFilteredM]] <- cdm$measurement %>%
    dplyr::filter(
      measurement_concept_id %in% measurementConceptIds,
      !is.na(value_as_number)
    ) %>%
    dplyr::compute(name = tblFilteredM)

  # inner join with BMI cohort
  cdm[[tblBMICohort]] <- cdm[[tblBMICohort]] %>%
    dplyr::inner_join(
      cdm[[tblFilteredM]] |>
        select("subject_id" = "person_id","cohort_start_date" = "measurement_date", "value_as_number"),
      by = c("subject_id", "cohort_start_date")
    ) %>%
    dplyr::compute(name = tblBMICohort)

  # Add age and sex
  cdm[[tblBMICohort]] <- cdm[[tblBMICohort]] %>%
    PatientProfiles::addDemographics(
      age = TRUE,
      sex = TRUE,
      priorObservation = FALSE,
      futureObservation = FALSE,
      name = tblBMICohort
    )

  # Add BMI threshold
  cdm[[tblBMICohort]] <- cdm[[tblBMICohort]] %>%
    dplyr::mutate(age_for_join = if_else(age >= 19, 19L, age)) %>%
    dplyr::left_join(cdm[[tblThres]], by = c("age_for_join" = "year")) %>%
    dplyr::mutate(
      bmi_obese_threshold = dplyr::case_when(
        sex == "Male" ~ male_bmi_limit,
        sex == "Female" ~ female_bmi_limit,
        TRUE ~ NA_real_
      )
    ) %>%
    dplyr::compute(name = tblBMICohort)

  # classify patients given the growth curves (z-score)
  cdm[[tblBMICohort]] <- cdm[[tblBMICohort]] %>%
    dplyr::mutate(
      is_obese = dplyr::case_when(
        value_as_number >= bmi_obese_threshold ~ TRUE,
        TRUE ~ FALSE
      )
    ) %>%
    dplyr::compute(name = tblBMICohort)

  # keep only BMI measurements classified as obese
  cdm[[tblName]] <- cdm[[tblBMICohort]] %>%
    dplyr::filter(is_obese == TRUE) %>%
    select("cohort_definition_id", "subject_id", "cohort_start_date", "cohort_end_date") |>
    distinct() |>
    dplyr::compute(name = tblName) |>
    omopgenerics::recordCohortAttrition("Add BMI values and filter out non-obese BMI entries")

  return(cdm)
}

#' Wrapper: creates the full obesity cohort by combining disease codes + BMI
#' measurement entries, then unions into a single "obesity" cohort.
#'
#' @param cdm CDM reference object
#' @return Updated CDM with cdm$obesity cohort
createObesityCohort <- function(cdm) {
  logMessage("   - Obesity: disease codes cohort")
  cdm <- getObesityCohortDiseaseCodesAllEntries(cdm, "obesity_cond")

  logMessage("   - Obesity: BMI measurement cohort")
  cdm <- getObesityCohortsBMIAllEntries(cdm, "obesity_meas")

  # Combine into single obesity cohort
  cdm <- omopgenerics::bind(cdm$obesity_cond, cdm$obesity_meas, name = "obesity_combined")
  cdm$obesity <- cdm$obesity_combined |>
    unionCohorts(
      cohortName = "obesity",
      name = "obesity",
      keepOriginalCohorts = FALSE
    )

  return(cdm)
}






#Medication cohorts
medication_codes <- importCodelist(here::here("1_InstantiateCohorts", "Medications"), "json")

cdm$med_cohort <- conceptCohort(
  cdm,
  conceptSet = medication_codes,
  name = "med_cohort"
)

#individuals were required to have at least 365 days of continuous registration prior to cohort entry



