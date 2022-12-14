# add code for getting denominator and estimating incidence below

# general population  -----
print(paste0("- Getting denominator: general population"))
info(logger, "- Getting denominator: general population")
cdm$denominator <- generateDenominatorCohortSet(
  cdm = cdm,
  startDate = as.Date("2000-01-01"),
  endDate = as.Date("2019-12-31"),
  ageGroups =list(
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


# add code for getting denominator and estimating incidence below

# general population  -----
print(paste0("- Getting denominator: general population"))
info(logger, "- Getting denominator: general population")
cdm$denominator <- generateDenominatorCohortSet(
  cdm = cdm,
  startDate = as.Date("2000-01-01"),
  endDate = as.Date("2019-12-31"),
  ageGroups =list(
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