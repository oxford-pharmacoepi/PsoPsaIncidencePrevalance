# output files ----
if (!file.exists(output.folder)){
  dir.create(output.folder, recursive = TRUE)}

start<-Sys.time()

# start log ----
log_file <- paste0(output.folder, "/log.txt")
logger <- create.logger()
logfile(logger) <- log_file
level(logger) <- "INFO"

if (run_first_time == TRUE) {
  # instantiate study cohorts ----
  info(logger, 'INSTANTIATING STUDY COHORTS')
  source(here("1_InstantiateCohorts","InstantiateStudyCohorts.R"))
  info(logger, 'GOT STUDY COHORTS')
}

# Run incidence and prevalence analysis ----
info(logger, 'RUNNING INCIDENCE RATE ANALYSIS')
source(here("2_Analysis","IncidenceAnalysis.R"))
info(logger, 'INCIDENCE RATE ANALYSIS RAN')

# Run incidence and prevalence analysis ----
info(logger, 'RUNNING CHARACTERISTICS')
source(here("2_Analysis","Table_1.R"))
info(logger, 'TABLE 1 RUN')


#Save Snapshot
info(logger, 'SAVE Snapshot')
snap = CDMConnector::snapshot(cdm )
write_csv(snap, here(output.folder, paste0(
  "cdm_snapshot", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))

#count cohorts
info(logger, 'SAVE COHORT COUNTS')
count_cohort <- cohort_count(cdm[[outcome_table_name]])
write_csv(count_cohort, here(output.folder, paste0(
  "count_cohorts", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))


# zip results to export
#info(logger, 'Zip results')
#info(logger, 'Zip completed')

print("Done!")
print("-- If all has worked, there should now be a zip folder with your results in the output folder to share")
print("-- Thank you for running the study!")
Sys.time()-start
# readLines(log_file)

dbDisconnect(db)