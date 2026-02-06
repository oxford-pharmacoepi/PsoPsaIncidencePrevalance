

codes <- importCodelist(here::here("1_InstantiateCohorts", "OutcomeCohorts"), "csv")

cdm$study_cohorts <- conceptCohort(cdm, codes, "study_cohorts") |> 
  requireIsFirstEntry() |> 
  requireAge(ageRange = c(18, 150)) |> 
  exitAtObservationEnd() 

cdm$study_cohorts_char <- cdm$study_cohorts |> 
  requireInDateRange(dateRange = study_period,
                     name = "study_cohorts_char")