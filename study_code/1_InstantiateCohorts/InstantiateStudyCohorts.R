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
  exitAtObservationEnd()




cdm <- bind(cdm$study_cohorts, cdm$psa_general, name = "study_cohorts_char")


cdm$study_cohorts_char <- cdm$study_cohorts_char |> 
  requireInDateRange(dateRange = study_period)


#individuals were required to have at least 365 days of continuous registration prior to cohort entry





#cdm$cohort
#settings(cdm$cohort)
#attrition(cdm$cohort)
#cohortCount(cdm$cohort)
#attr(cdm$cohort, "cohort_codelist")