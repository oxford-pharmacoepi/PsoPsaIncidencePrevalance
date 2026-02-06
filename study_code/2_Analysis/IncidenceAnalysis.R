# add code for getting denominator and estimating incidence below

# general population  -----
print(paste0("- Getting denominator: general population"))
info(logger, "- Getting denominator: general population")
cdm$denominator <- generateDenominatorCohortSet(
  cdm = cdm,
  startDate = as.Date("2000-01-01"),
  endDate = as.Date("2019-12-31"),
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
  daysPriorHistory = 365,
  verbose = TRUE
)
print(paste0("- Got denominator: general population"))
info(logger, "- Got denominator: general population")


# add code for getting denominator and estimating incidence below

# general population  -----
print(paste0("- Getting denominator: general population"))
info(logger, "- Getting denominator: general population")
cdm$denominator <- generateDenominatorCohortSet(
  cdm = cdm,
  startDate = as.Date("2000-01-01"),
  endDate = as.Date("2019-12-31"),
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
  daysPriorHistory = 365
)
print(paste0("- Got denominator: general population"))
info(logger, "- Got denominator: general population")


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