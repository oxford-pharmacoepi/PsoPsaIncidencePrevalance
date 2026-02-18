
#Attrition: When patients have been excluded
summary_attrition <- summariseCohortAttrition(cdm$charact_cohorts)
plotCohortAttrition(summary_attrition)

summariseCohortOverlap(cdm$study_cohorts_char)

results[["chars"]] <- summariseCharacteristics(cdm$study_cohorts_char)


#AV cohort characteristics (aka table 1)

# table one for comorbidities
tableOneCom <-
  cdm$charact_cohorts |> # cdm[[charact_cohorts]] |>
  CohortCharacteristics::summariseCharacteristics(
    ageGroup = list(
      "18-44" = c(18, 44),
      "45-64" = c(45, 64),
      "65+" = c(65, 150)
    ),
    cohortIntersectFlag = list(
      "comorbidities (anytime prior)" = list(targetCohortTable = com_cohort, #com_cohort = instanciated tables with your comorbidities
                                             window = list(c(-Inf, 0)),
                                             targetEndDate = NULL),
      "comorbidities (0 to 30 days prior)" = list(targetCohortTable = com_cohort,
                                                  window = list(c(-30, 0)),
                                                  targetEndDate = NULL)
    )
  )
#AV cohort timeframe from pso to psa



#AV


#Survival - time to event: From patients with PsO, who had PsA diagnosed and when.

survivalResult <- estimateSingleEventSurvival(
                      cdm,
                      targetCohortTable = "psoriasis",
                      outcomeCohortTable = "psa_specific",
                      outcomeDateVariable = "cohort_start_date",
                      #strata = NULL,
                      #restrictedMeanFollowUp = NULL,
                      minimumSurvivalDays = 0 #1 = at least they are diagnosed the next day.//0= If you also want to see same day of diagniosis use 0.
                    )

plotSurvival(survivalResult)

tableSurvival(x = survivalResult, times = c(365, 365*5, 3650))

riskTable(survivalResult)

#Export survivalResult