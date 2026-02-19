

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


#Medication cohorts
medication_codes=  importCodelist(here::here("1_InstantiateCohorts", "Medications"), "json")

cdm$med_cohort <- conceptCohort(
  cdm, 
  conceptSet = medication_codes, 
  name = "med_cohort"
)

#individuals were required to have at least 365 days of continuous registration prior to cohort entry



