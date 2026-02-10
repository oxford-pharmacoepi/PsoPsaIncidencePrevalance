#load med and conditiosn table  [[CDMConnector]]
conditions_table = "conditions_pso"

if (runGenerateChar) {
    cohort_set3 <- read_cohort_set(here("1_InstantiateCohorts/Conditions"))
  cdm <-   generateCohortSet(cdm, 
                             cohort_set3,
                             name = conditions_table,
                             computeAttrition = TRUE,
                             overwrite = TRUE)
}
toc(log = TRUE)

if (runT1) { 
#Add age and sex
cdm[[outcome_table_name]] <- cdm[[outcome_table_name]] %>% addAge(
  ageGroup = list(c(18, 150)),
) %>%
  addSex()

#Table 1 [[PatientProfiles]]
#info(logger, "table one summary")
table_one_summary <- cdm[[outcome_table_name]] %>%  
  filter(age_group== "18 to 150" & cohort_start_date== as.Date(start_date)) %>% 
   summariseCharacteristics(
     strata = list("sex"),
     cohortIntersectFlag = list(
            "Conditions" = list(
        targetCohortTable = cdm[[conditions_table]], window = c(-Inf, -1) #conditions table 
      )
    ),
    #minCellCount = minimum_counts
  )

write_csv(table_one_summary, here(output.folder, paste0(
  "tableOne_",outcome_table_name, cdmName(cdm),format(Sys.time(), "_%Y_%m_%d"), ".csv"
)))
}

if(runlsc) {
# Large scale charact [[PatientProfiles]]
large_scale_char <- summariseLargeScaleCharacteristics(
  cohort=cdm[[outcome_table_name]],
  window = list(c(-Inf, 0), c(-365, 0)),
  eventInWindow = c("condition_occurrence",
                    "observation"), 
  episodeInWindow = c("drug_era"),
  #includeSource = TRUE,
  # minCellCount = 5,
  minimumFrequency = 0.005
)
write_csv(large_scale_char, here(output.folder, paste0(
  "lsc_",outcome_table_name, cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv"
)))
}
