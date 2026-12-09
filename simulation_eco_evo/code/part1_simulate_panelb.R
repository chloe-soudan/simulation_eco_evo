# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part1_simulate_panelb.R
# Descr: Stochastic simulation for panel B
# Course: Scientific computing and simulation for ecology and evolution

#############################
#### 0. Workspace set up ####

Sys.getenv("PBS_ARRAY_INDEX")

# Checking the working directory
getwd()

# Cleaning the workspace
rm(list=ls())

# Turning of the graphics
graphics.off()

# Sourcing the demohraphic.r script to be able to use its functions
source("demographic.R")

#  Sourcing the environmental.r script to be able to use its functions
source("environmental.R")

# note: no folder path needed because this scripts and demographic.R 
# are in the same directory on the HPC cluster

#############################
#### 1. Loading the data ####

## Growth Matrix 
growth_matrix <- matrix(c(0.1, 0.0, 0.0, 0.0,
                          0.5, 0.4, 0.0, 0.0,
                          0.0, 0.4, 0.7, 0.0,
                          0.0, 0.0, 0.25, 0.4),
                        nrow = 4, ncol = 4, byrow = T)

## Reproduction matrix
reproduction_matrix <- matrix(c(0.0, 0.0, 0.0, 2.6,
                          0.0, 0.0, 0.0, 0.0,
                          0.0, 0.0, 0.0, 0.0,
                          0.0, 0.0, 0.0, 0.0),
                        nrow = 4, ncol = 4, byrow = T)

## Projection matrix
projection_matrix = reproduction_matrix + growth_matrix

## Cltuch distribution
clutch_distribution <- c(0.06,0.08,0.13,0.15,0.16,0.18,0.15,0.06,0.03)


## Reading in the job number from the cluster
iter <- as.numeric(Sys.getenv("PBS_ARRAY_INDEX"))

##  Adding a check to ensure that each job uses a different random seed
if (is.na(iter)) {
  stop("PBS_ARRAY_INDEX is missing or invalid")
}

## Setting random seed according to job number

set.seed(iter)

##########################################
#### 2. Initial adult population sizes ####
initial_pop_sizes <- c(3, 10, 30, 100) #setting the four adult pop sizes we want to investigate

##############################################################
##### 3. Stochastic modelling - demographic stochasticity ####

demographic_results <- list() # creating an empty list to store the results in 

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i) 
  demographic_results[[as.character(i)]] <- list() # creating a list for each adult pop size
for (j in 1:40) { # running 40 simulations
  demographic_results[[as.character(i)]] [[j]] <- # assigning the results for each simulation
    stochastic_simulation(state, growth_matrix,reproduction_matrix,
                          clutch_distribution,120) # running the simulation for 120 time steps
  }
}

# Expected outputs: a recruitment probability value stored as 'recruitment_probability'


# code used when testing code  (storing resuls in sandbox directiory of project root)
#filename <- paste0("sandbox/stoch_sim120_hpc_iter", iter, ".RDA")


##############################################################################
#### 4. Stochastic modelling - demographic and environmental stochasticity ####

environmental_results <- list() # creating an empty list to store the results in 

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i) 
  environmental_results[[as.character(i)]] <- list() # creating a list for each adult pop size
for (j in 1:40) { # running 40 simulations
  environmental_results[[as.character(i)]] [[j]] <- # assigning the results for each simulation
    environmental_stochastic_simulation(state, growth_matrix,reproduction_matrix,
                          clutch_distribution,120, environmental_sd = 0.15) # running the simulation for 120 time steps
  }
}

############################
#### 5. Saving results ####


## Saving results in cluster home directory and creating file name using cluster job number
filename <- file.path(
  Sys.getenv("HOME"),
  paste0("part1b_simulation_results", iter, ".RDA"))

## Save results
save(demographic_results, environmental_results, file = filename)

