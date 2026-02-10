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
    cohortDateRange = as.Date(c(start_date, "2024-01-01")), 
    ageGroup =list(
      c(18, 150),
      c(18, 24),
      c(25, 34),
      c(35, 44),
      c(45, 54),
      c(55, 64),
      c(65, 150)
    ),
    sex = c("Both", "Male", "Female"),
    daysPriorObservation = c(0, 365),
    requirementInteractions = TRUE
  )
  print(paste0("- Got denominator: general population"))
  info(logger, "- Got denominator: general population")
}

##ADD OVERALL INCIDENCE
if(run_inc_all == T){
  # study population  -----
  print(paste0("- Getting incidence: study population"))
  info(logger, "- Getting incidence: study population")
  inc_all <- estimateIncidence(
    cdm = cdm,
    denominatorTable = deno,
    outcomeTable = outcome_table_name,
    interval = "overall",
    outcomeWashout = Inf,
    repeatedEvents = FALSE,
    minCellCount = 5
  )
  print(paste0("- Got incidence: study population"))
  info(logger, "- Got incidence: study population")
  #save inc
  write_csv(inc_all, here(output.folder, paste0(
    "inc_overall_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
  #Save attrition
  info(logger, "output inc attrition")
  inc_all_att <- attributes(inc_all)$attrition
  write_csv(inc_all_att, here(output.folder, paste0(
    "attrition_inc_overall_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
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
  #Save attrition
  info(logger, "output inc attrition")
  inc_att <- attributes(inc)$attrition
  write_csv(inc_att, here(output.folder, paste0(
    "attrition_inc_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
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
  #Save attrition
  info(logger, "output prev attrition")
  prev_att <- attributes(prev)$attrition
  write_csv(prev_att, here(output.folder, paste0(
    "attrition_prev_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
  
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
  #save pprev
  write_csv(pprev, here(output.folder, paste0(
    "point_prev_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
  #Save attrition
  info(logger, "output pprev attrition")
  pprev_att <- attributes(pprev)$attrition
  write_csv(pprev_att, here(output.folder, paste0(
    "attrition_pprev_psa_pso", cdmName(cdm), "_" ,format(Sys.time(), "_%Y_%m_%d"), ".csv")))
}

print("Done!")
print("-- If all has worked, there should now be a zip folder with your results in the output folder to share")
print("-- Thank you for running the study!")
Sys.time()-start
# readLines(log_file)