start<-Sys.time()

# start log ----
log_file <- paste0(output.folder, "/log.txt")
logger <- create.logger()
logfile(logger) <- log_file
level(logger) <- "INFO"

# output files ----
if (!file.exists(output.folder)){
  dir.create(output.folder, recursive = TRUE)}

if (run_deno == TRUE){
  # general population (Get Denominator population) -----
  print(paste0("- Getting denominator: general population"))
  info(logger, "- Getting denominator: general population")
  cdm <- generateDenominatorCohortSet(
    cdm,
    name = deno,
    cohortDateRange = as.Date(c("2000-01-01", NA)), #"2019-12-31"
    ageGroup =list(
      c(18, 150),
      c(18, 24),
      c(25, 34),
      c(35, 44),
      c(45, 54),
      c(55, 64),
      c(65, 150)
    ),
    sex = c("Male", "Female", "Both"),
    daysPriorObservation = c(0, 365),
    requirementInteractions = TRUE
  )
  print(paste0("- Got denominator: general population"))
  info(logger, "- Got denominator: general population")
}

#add estimating incidence
if(run_inc == T){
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
    minCellCount = 5
  )
  
  print(paste0("- Got incidence: study population"))
  info(logger, "- Got incidence: study population")
  
  #save inc
  write_csv(inc, here(output.folder, paste0(
    "inc_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
}

#add estimating prevalence
if(run_prev == T){
  # study population  -----
  print(paste0("- Getting period prevalence: study population"))
  info(logger, "- Getting period prevalence: study population")
  
  prev <- estimatePeriodPrevalence(
    cdm = cdm,
    denominatorTable = deno,
    outcomeTable = outcome_table_name,
    interval = "years",
    completeDatabaseIntervals = TRUE,
    includeOverallStrata = TRUE,
    minCellCount = 5,
    returnParticipants = FALSE
  )
  
  print(paste0("- Got period prevalence: study population"))
  info(logger, "- Got period prevalence: study population")
  
  #save prev
  write_csv(prev, here(output.folder, paste0(
    "period_prev_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
  
  print(paste0("- Getting point prevalence: study population"))
  info(logger, "- Getting point prevalence: study population")
  
  pprev <- estimatePointPrevalence(
    cdm = cdm,
    denominatorTable = deno,
    outcomeTable = outcome_table_name,
    interval = "years",
    timePoint = "start",
    includeOverallStrata = TRUE,
    minCellCount = 5,
    returnParticipants = FALSE
  )
  
  print(paste0("- Got point prevalence: study population"))
  info(logger, "- Got point prevalence: study population")
  
  #save prev
  write_csv(pprev, here(output.folder, paste0(
    "point_prev_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
  
}

print("Done!")
print("-- If all has worked, there should now be a zip folder with your results in the output folder to share")
print("-- Thank you for running the study!")
Sys.time()-start
# readLines(log_file)