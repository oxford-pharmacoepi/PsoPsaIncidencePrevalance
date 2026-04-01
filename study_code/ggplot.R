


#results <- omopgenerics::importSummarisedResult(here::here("results"))

# plot using inc prev
results %>%
  dplyr::filter(stringr::str_detect(cdm_name, "gold")) %>%
  omopgenerics::filterSettings(standardised_incidence == FALSE) %>%
  omopgenerics::filterGroup(outcome_cohort_name == "psoriasis") %>%
  IncidencePrevalence::plotIncidence(line = TRUE,
                                     facet = c("cdm_name",
                                               "denominator_age_group",
                                               "outcome_cohort_name"),
                                     colour = "denominator_sex") +
  ggplot2::theme_bw()

results %>%
  dplyr::filter(stringr::str_detect(cdm_name, "gold")) %>%
  omopgenerics::filterSettings(standardised_incidence == FALSE) %>%
  omopgenerics::filterGroup(outcome_cohort_name == "psoriasis") %>%
  IncidencePrevalence::plotIncidencePopulation(
                                     facet = c("cdm_name",
                                               "denominator_age_group",
                                               "outcome_cohort_name"),
                                     colour = "denominator_sex") +
  ggplot2::theme_bw()

tbl <- results %>%
  dplyr::filter(stringr::str_detect(cdm_name, "gold")) %>%
  omopgenerics::filterSettings(standardised_incidence == FALSE) %>%
  omopgenerics::filterGroup(outcome_cohort_name == "psoriasis") %>%
  IncidencePrevalence::tableIncidence()
gt::gtsave(tbl, "ir.docx")

ggplot2::ggsave("ir.png", width = 12, height = 10)

