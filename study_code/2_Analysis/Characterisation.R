
#Attrition: When patients have been excluded
results[["attrition"]] <- summariseCohortAttrition(cdm$charact_cohorts)
plotCohortAttrition(results[["attrition"]])


results[["overlap"]] <- summariseCohortOverlap(cdm$charact_cohorts)

results[["chars"]] <- summariseCharacteristics(cdm$charact_cohorts)


#AV cohort characteristics (aka table 1)

# table one for comorbidities
results[["tableone"]] <-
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

results[["timing"]]<-summariseCohortTiming <- summariseCohortTiming(
  cohort = "charact_cohorts" ,
  cohortId = c("psoriasis", "psa_specific"),
  strata = list(),
  restrictToFirstEntry = TRUE,
  estimates = c("min", "q25", "median", "q75", "max", "density"),
  density = lifecycle::deprecated()
)

results[["survival"]] <- estimateSingleEventSurvival(
                      cdm,
                      targetCohortTable = "charact_cohorts",
                      outomeCohortId = "charact_cohorts",
                      targetCohortId = "psoriasis",
                      outcomeCohortId  = "psa_specific",
                      outcomeDateVariable = "cohort_start_date",
                      #strata = NULL,
                      #restrictedMeanFollowUp = NULL,
                      minimumSurvivalDays = 0 #1 = at least they are diagnosed the next day.//0= If you also want to see same day of diagniosis use 0.
                    )

plotSurvival(results[["survival"]])

tableSurvival(x = results[["survival"]], times = c(365, 365*5, 3650))

riskTable(results[["survival"]])

#Export survivalResult