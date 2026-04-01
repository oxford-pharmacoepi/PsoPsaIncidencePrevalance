
study_period <- c(as.Date("2012-01-01"), as.Date("2026-12-31"))
if (db_name == "THIN_be"){
  study_period <- c(as.Date("2012-01-01"), as.Date("2022-12-31"))
}
if (db_name == "THIN_uk"){
  study_period <- c(as.Date("2012-01-01"), as.Date("2022-12-31"))
}
if (db_name == "THIN_es"){
  study_period <- c(as.Date("2014-01-01"), as.Date("2022-12-31"))
}
if (db_name == "THIN_it"){
  study_period <- c(as.Date("2012-01-01"), as.Date("2022-12-31"))
}
if (db_name == "THIN_ro"){
  study_period <- c(as.Date("2013-01-01"), as.Date("2022-12-31"))
}
if (db_name == "cdm_gold_202507"){
  study_period <- c(as.Date("2012-01-01"), as.Date("2024-12-31"))
}

# instantiate study cohorts ----
cli::cli_inform("INSTANTIATING STUDY COHORTS")
source(here("1_InstantiateCohorts","InstantiateStudyCohorts.R"))
cli::cli_inform("GOT STUDY COHORTS")

# general results ----
results <- list()
results[["snapshot"]] <- summariseOmopSnapshot(cdm)
results[["code_use"]] <- summariseCohortCodeUse(cdm,
                                                cohortTable = "charact_cohorts")



# Run incidence rate analysis ----
cli::cli_inform('RUNNING INCIDENCE RATE AND PREVALENCE')
source(here("2_Analysis","IncidenceAnalysis.R"))
cli::cli_inform('FINISHED INCIDENCE RATE AND PREVALENCE')


# Run characterisation  ----
cli::cli_inform('RUNNING CHARACTERISATION')
source(here("2_Analysis","Characterisation.R"))
cli::cli_inform('FINISHED CHARACTERISATION')


# Combine and export results ----
cli::cli_inform('EXPORTING RESULS')
exportSummarisedResult(results, minCellCount = 5,
                       path = here("results"))
cli::cli_inform('STUDY FINISHED - CSV IN RESULTS FOLDER')

