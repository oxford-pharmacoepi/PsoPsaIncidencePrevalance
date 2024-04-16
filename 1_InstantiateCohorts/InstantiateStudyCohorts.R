# instantiate outcome cohorts
info(logger, "- getting outcome definitions")
outcome_cohorts <- readCohortSet(here(
  "1_InstantiateCohorts",
  "OutcomeCohorts"
))
info(logger, "- getting outcomes")
cdm <- generateCohortSet(cdm, outcome_cohorts,
                         name = outcome_table_name,
                         computeAttrition = TRUE,
                         overwrite = TRUE
)
info(logger, "- got outcomes")

