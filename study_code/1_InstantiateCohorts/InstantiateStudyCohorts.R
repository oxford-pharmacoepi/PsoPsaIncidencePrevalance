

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
como_codes =  importCodelist(here::here("1_InstantiateCohorts", "Comorbidites"), type = "csv")

cdm$com_cohort <- conceptCohort(cdm, conceptSet = como_codes,
                                     name = "com_cohort")

###add logic co-morbs here
# ---- CHD cohort (Coronary Heart Disease composite) ---------------------------
#' Create a CHD cohort by combining CAD NOS, myocardial infarction,
#' stable angina (broad), and unstable angina into a single union cohort.
chd_codelist <- importCodelist(path =here::here("1_InstantiateCohorts", "CHD"), type = "csv")
chd_codelist <- unionCodelists(chd_codelist)

cdm$chd <- conceptCohort(
    cdm = cdm,
    conceptSet = chd_codelist,
    name = "chd",
    exit = "event_start_date")


# ---- Hypercholesterolaemia cohort --------------------------------------------
#' Create a Hypercholesterolaemia cohort:
#'   Condition codes OR total cholesterol >= 240 mg/dL (>= 6.2 mmol/L) OR
#'   LDL cholesterol >= 160 mg/dL (>= 4.14 mmol/L)

hyp_codelist <- importCodelist(path = here::here("1_InstantiateCohorts", "Hypercholesterolaemia"), type = "csv")
cond_ids <-hyp_codelist["hypercholesterolemia_condition"]
tc_ids   <- hyp_codelist["total cholesterol"]
ldl_ids  <- hyp_codelist["ldl cholesterol"]

  # Condition-based
cdm$hyperchol_cond <- conceptCohort(
    cdm = cdm,
    conceptSet = cond_ids,
    name = "hyperchol_cond",
    exit = "event_start_date"
  )

  # Total cholesterol >= 240 mg/dL (unit 8840) or >= 6.2 mmol/L (unit 8753)
cdm$hyperchol_tc <- measurementCohort(
    cdm = cdm,
    conceptSet = tc_ids,
    valueAsNumber = list("hyperchol_tc" = list("8840" = c(240, Inf), "8753" = c(6.2, Inf))),
    name = "hyperchol_tc"
  )

  # LDL cholesterol >= 160 mg/dL (unit 8840) or >= 4.14 mmol/L (unit 8753)
cdm$hyperchol_ldl <- measurementCohort(
    cdm = cdm,
    conceptSet =  ldl_ids,
    valueAsNumber = list("hyperchol_ldl" = list("8840" = c(160, Inf), "8753" = c(4.14, Inf))),
    name = "hyperchol_ldl"
  )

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

# ---- Dyslipidemia cohort -----------------------------------------------------
#' Create a Dyslipidemia cohort:
#'   Condition codes (dyslipidemia OR hypercholesterolaemia) OR
#'   total cholesterol >= 240 mg/dL (>= 6.2 mmol/L) OR
#'   LDL >= 160 mg/dL (>= 4.14 mmol/L) OR
#'   triglycerides >= 200 mg/dL (>= 2.3 mmol/L) OR
#'   HDL < 40 mg/dL (< 1.03 mmol/L)
#'

dyslip_codelist <- importCodelist(path = here::here("1_InstantiateCohorts", "Dyslipidemia"), type = "csv")

  dyslip_ids    <- dyslip_codelist["dyslipidemia"]
  hyperchol_ids <- dyslip_codelist["hypercholesterolemia_condition"]
  tc_ids        <- dyslip_codelist["total cholesterol"]
  ldl_ids       <- dyslip_codelist["ldl cholesterol"]
  trig_ids      <- dyslip_codelist["triglyceride"]
  hdl_ids       <- dyslip_codelist["hdl cholesterol"]

  cond_ids <- unionCodelists(c(dyslip_ids, hyperchol_ids))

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
    conceptSet = ldl_ids,
    valueAsNumber = list("dyslip_ldl" = list("8840" = c(160, Inf), "8753" = c(4.14, Inf))),
    name = "dyslip_ldl"
  )

  # Triglycerides >= 200 mg/dL or >= 2.3 mmol/L
  cdm$dyslip_trig <- measurementCohort(
    cdm = cdm,
    conceptSet = trig_ids,
    valueAsNumber = list("dyslip_trig" = list("8840" = c(200, Inf), "8753" = c(2.3, Inf))),
    name = "dyslip_trig"
  )

  # HDL < 40 mg/dL or < 1.03 mmol/L
  cdm$dyslip_hdl <- measurementCohort(
    cdm = cdm,
    conceptSet = hdl_ids,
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



# ---- Obesity cohort ----------------------------------------------------------
#' Generates an obesity cohort based on disease codes.
#' This cohort contains all entries of obesity disease codes (start date == end_date)
#' for a subject.
#'
obesity_codelist <- importCodelist(path = here::here("1_InstantiateCohorts", "Obesity"), type = "csv")
cond_ids <- obesity_codelist["obesity_condition"]

cdm$obesity_cond <- conceptCohort(
    cdm = cdm,
    conceptSet = cond_ids,
    name = "obesity_cond",
    exit = "event_start_date"
  )

  # create BMI cohort from measurement concept IDs
measurementConceptIds <- obesity_codelist["obesity_measurement"]

cdm$bmi_cohort <- conceptCohort(
    cdm = cdm,
    conceptSet = list("bmi" = measurementConceptIds),
    name = "bmi_cohort",
    exit = "event_start_date"
  )

  numRecords <- cdm[[tblBMICohort]] %>%
    dplyr::tally() %>%
    dplyr::pull(n)

  # Subset measurements table to BMI measurements
  cdm$filtered_measurement <- cdm$measurement %>%
    dplyr::filter(
      measurement_concept_id %in% measurementConceptIds,
      !is.na(value_as_number)
    ) %>%
    dplyr::compute(name = "filtered_measurement")

  # inner join with BMI cohort
  cdm$bmi_cohort <- cdm$bmi_cohort %>%
    dplyr::inner_join(
      cdm$filtered_measurement |>
        select("subject_id" = "person_id","cohort_start_date" = "measurement_date", "value_as_number"),
      by = c("subject_id", "cohort_start_date")
    ) %>%
    dplyr::compute(name = "bmi_cohort")



cdm$bmi_cohort <- cdm$bmi_cohort %>%
  filter(value_as_number >= 30)|>
  select("cohort_definition_id", "subject_id", "cohort_start_date", "cohort_end_date") |>
  distinct() |>
  dplyr::compute(name = "bmi_cohort")

  # keep only BMI measurements classified as obese

  # Combine into single obesity cohort
  cdm <- omopgenerics::bind(cdm$obesity_cond, cdm$bmi_cohort, name = "obesity_combined")
  cdm$obesity <- cdm$obesity_combined |>
    unionCohorts(
      cohortName = "obesity",
      name = "obesity",
      keepOriginalCohorts = FALSE
    )


#Medication cohorts
medication_codes <- importCodelist(here::here("1_InstantiateCohorts", "Medications"), "json")

cdm$med_cohort <- conceptCohort(
  cdm,
  conceptSet = medication_codes,
  name = "med_cohort"
)

#individuals were required to have at least 365 days of continuous registration prior to cohort entry



