# Load packages ------

# to install latest version of IncidencePrevalence
# remotes::install_github("darwin-eu/IncidencePrevalence")

# load r packages
library(SqlRender)
library(CirceR)
library(IncidencePrevalence)
library(here)
library(DBI)
library(dbplyr)
library(dplyr)
library(readr)
library(log4r)
library(stringr)
library(CDMConnector)

# database metadata and connection details -----
# The name/ acronym for the database
db.name<-"thin_belgium"
#Add "TRUE" or "FALSE" (or T or F)
  run_first_time = T #TRUE when you have run this code once. False for first time run into a DB. (MPM: only FALSE when running P+ for 1st time)
  inst = T           #Do you want to instantiate your cohorts?  
  run_deno = T       #Do you want to run create denominator population? 
  run_inc = T        #Do you want to run incidence analysis?
  run_prev = T       #Do you want to run prevalence analysis?
  
# Set output folder location -----
# the path to a folder where the results from this analysis will be saved
# to set the location within the project with folder called "ouput, we can use: here("output")
# but this file path could be set to somewhere else
output.folder<-here("Results", db.name)

# Specify databaseConnector connection details -----
# database connection details
# connect to database
user<-Sys.getenv("DB_USER")
port<-Sys.getenv("DB_PORT") 
host<-Sys.getenv("DB_HOST") 
#server_dbi <-Sys.getenv("DB_SERVER_DBI_gold202307")
##THIN
server_dbi <-Sys.getenv("DBI_THIN_be")
#server_dbi <-Sys.getenv("DBI_THIN_es")
#server_dbi <-Sys.getenv("DBI_THIN_it")
#server_dbi <-Sys.getenv("DBI_THIN_ro")
#server_dbi <-Sys.getenv("DBI_THIN_uk")
#server_dbi <-Sys.getenv("DBI_THIN_fr")
#server_dbi <-Sys.getenv("DBI_pharmetrics202203")


# Specify cdm_reference via DBI connection details -----
# In this study we also use the DBI package to connect to the database
# set up the dbConnect details below (see https://dbi.r-dbi.org/articles/dbi for more details)
# you may need to install another package for this (although RPostgres is included with renv in case you are using postgres)
db <- dbConnect(RPostgres::Postgres(),
                dbname = server_dbi,
                port = port,
                host = host, 
                user = user, 
                password =  Sys.getenv("DB_PASSWORD"))

# eg for postgres 
# db <- dbConnect(RPostgres::Postgres(), dbname = server_dbi, port = port, host = host, user = user,
#                 password = password)


# Set database details -----
# The name of the schema that contains the OMOP CDM with patient-level data
cdm_database_schema<-"public"

# The name of the schema that contains the vocabularies 
# (often this will be the same as cdm_database_schema)
vocabulary_database_schema<-cdm_database_schema

# The name of the schema where results tables will be created 
results_database_schema<-"results"

# Name of outcome table in the result table where the outcome cohorts will be stored
# Note, if there is an existing table in your results schema with the same names
# it will be overwritten 
outcome_table_name<-paste0("pso_psa_inc_",db.name)

# Name of the denominator table
deno=paste0("deno_",db.name)

# create cdm reference ----
if(run_first_time == TRUE){
cdm <- CDMConnector::cdm_from_con(con = db, 
                                  cdm_schema = cdm_database_schema,
                                  write_schema = results_database_schema,
                                  cdm_name = db.name)
}
# create cdm reference loading tables already saved  ----
if(run_first_time == FALSE ){
cdm <- CDMConnector::cdm_from_con(con = db, 
                                  cdm_schema = cdm_database_schema,
                                  write_schema = results_database_schema, 
                                  cohort_tables =  c(outcome_table_name,deno),
                                  cdm_name = db.name )
}


# to check whether the DBI connection is correct, 
# running the next line should give you a count of your person table
#    cdm$person %>% 
#      tally()

# Run the study ------
source(here("RunStudy.R"))
# after the study is run you should have a zip folder in your output folder to share


