# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part1_simulate_panela.R
# Descr: deterministic and stochastic simulation for panel A
# Course: Scientific computing and simulation for ecology and evolution


#############################
#### 0. Workspace set up ####

# Checking the working directory
getwd()

# Cleaning the workspace
rm(list=ls())

# Turning of the graphics
graphics.off()

# Sourcing the demohraphic.r script to be able to use its functions
source("code/demographic.R")
source("code/environmental.R")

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

#####################################
#### 2. Initial population sizes ####
initial_pop_sizes <- c(10,100) #setting the four adult pop sizes we want to investigate


####################################
#### 3. Deterministic modelling ####

det_results <- list()

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i) 
  det_results[[as.character(i)]] <- # assigning the results for each simulation
      deterministic_simulation(state, projection_matrix,24) # running the simulation for 120 time steps
  }

##################################################################
#### 4. Stochastic modelling - only demographic stochasticity ####
set.seed(123)

demographic_results <- list() 

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i)
  demographic_results[[as.character(i)]]<- list() 
  
  for (j in 1:5) {
  demographic_results[[as.character(i)]][[j]] <- # assigning the results for each simulation
    stochastic_simulation(state, growth_matrix,reproduction_matrix,
                             clutch_distribution,24) # running the simulation for 120 time steps
  }
}

###############################################################################
#### 5. Stochastic modelling - demographic and environmental stochasticity ####
set.seed(456)

environmental_results <- list()

for (i in initial_pop_sizes) {

  state <- c(0, 0, 0, i)

  environmental_results[[as.character(i)]] <- list()

  for (j in 1:5) {

    environmental_results[[as.character(i)]][[j]] <-
      environmental_stochastic_simulation(
        state,
        growth_matrix,
        reproduction_matrix,
        clutch_distribution,
        24,
        environmental_sd = 0.15
      )
  }
}

###############################
#### 6. Saving the results ####

# Creating the data folder if it doesn't already exist
if (!dir.exists("data")) {
  dir.create("data")
}

if (file.exists("data/panelA_results.RDA")) { file.remove("data/panelA_results.RDA") }


# Save results, explicitly overwriting the previous file
save(
  det_results,
  demographic_results,
  environmental_results,
  file = "data/part1a_simulation_results.RDA"
)

