# add code for getting denominator and estimating incidence below
deno=paste0("deno_",db.name)
# general population  -----
print(paste0("- Getting denominator: general population"))
info(logger, "- Getting denominator: general population")
cdm$denominator <- generateDenominatorCohortSet(
  cdm = cdm,
  name = deno,
  cohortDateRange = as.Date(c("2000-01-01", "2019-12-31")),
  ageGroup =list(
    c(0, 17),
    c(18, 24),
    c(25, 34),
    c(35, 44),
    c(45, 54),
    c(55, 64),
    c(65, 150),
  ),
  sex = c("Male", "Female", "Both"),
  daysPriorObservation = 365,
  requirementInteractions = TRUE
)
print(paste0("- Got denominator: general population"))
info(logger, "- Got denominator: general population")


#add estimating incidence

# study population  -----
print(paste0("- Getting incidence: study population"))
info(logger, "- Getting incidence: study population")

inc <- estimateIncidence(
  cdm = cdm,
  denominatorTable = deno,
  outcomeTable = outcome_table_name,
  interval = "years",
  outcomeWashout = Inf,
  repeatedEvents = FALSE,
  minCellCount = 5,
  #strata = list(),
  includeOverallStrata = TRUE,
  returnParticipants = FALSE
)


print(paste0("- Got incidence: study population"))
info(logger, "- Got incidence: study population")


# output files ----
if (!file.exists(output.folder)){
  dir.create(output.folder, recursive = TRUE)}

start<-Sys.time()

# start log ----
log_file <- paste0(output.folder, "/log.txt")
logger <- create.logger()
logfile(logger) <- log_file
level(logger) <- "INFO"

# instantiate study cohorts ----
info(logger, 'INSTANTIATING STUDY COHORTS')
source(here("1_InstantiateCohorts","InstantiateStudyCohorts.R"))
info(logger, 'GOT STUDY COHORTS')

# Run incidence rate analysis ----
info(logger, 'RUNNING INCIDENCE RATE ANALYSIS')
source(here("2_Analysis","IncidenceAnalysis.R"))
info(logger, 'INCIDENCE RATE ANALYSIS RAN')

# add code for combining and exporting results

print("Done!")
print("-- If all has worked, there should now be a zip folder with your results in the output folder to share")
print("-- Thank you for running the study!")
Sys.time()-start
# readLines(log_file)