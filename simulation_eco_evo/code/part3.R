# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_neutral_model.R
# Descr: Intrudcing predaiton to the neutral model
# December 2026

#############################
#### 0. Workspace set up ####
#############################
rm(list = ls())

library(ggplot2)
library(tidyverse)
library(patchwork)


## Setting random seed for reproducibility
set.seed(123)

######################################     
#### 1. Lotka-Volterra parameters ####
######################################


## Model parameters

# Intrinsic growth rate of prey
r <- 5

# Attack rate of predators on prey
a <- 0.1

# Conversion efficiency of prey into predator offspring
b <- 0.001

# Mortality rate of predators
m <- 0.05

# from Socolar and Washburn (2015)

##########################################
#### 2. Equilibrium population sizes ####
##########################################

# Equilibrium prey population size 
N_eq <- m / (b*a)

# Equilibrium predator population size
P_eq <- r / a

N_eq
P_eq

#####################################################
#### 3. Parameters from the Lotka-Volterra model ####
#####################################################

# (prey) community size (J)
J <- N_eq
# (predator) community size (P)
P <- P_eq

# Predation mortality rate 
predation_rate <- a * P

# Time interval per replacement event
dt <- 2/J  # provisional: one LV time unit

# Predation probability
predation_probability <- 1 - exp(-predation_rate* dt)

print(predation_probability)


#################################
#### 4. Predation treatments ####
#################################

predation_levels <- c(0, 0.25, 0.5, 1)

predation_scenarios <- data.frame(
  Treatment = c(
    "Control",
    "Low",
    "Intermediate",
    "High"
  ),

  Relative_pressure = predation_levels
)

predation_scenarios$Predation_rate <-
  predation_rate * predation_scenarios$Relative_pressure

print(predation_scenarios)

#######################################
#### 4. Community richness ############
# Low initial richness: 5 species
low_rich_comm <- rep(1:5, each = J/5)

# Intermediate initial richness: 25 species
intermediate_rich_comm <- rep(1:25, each = J/25)

# High initial richness: 100 species
high_rich_comm <- rep(1:100, each = J/100)

# Store initial conditions
initial_conditions <- list(
    Low = low_rich_comm,
    Intermediate = intermediate_rich_comm,
    High = high_rich_comm
)

################################################
#### 5. Neutral model with non-selective predation
################################################

sim_one_generation <- function(
    community,
    ancestral_id,
    nu,
    predation_probability
) {

    n <- length(community)

    # Number of replacement events per generation
    steps <- round(n / 2)

    # Repeat turnover process
    for (i in seq_len(steps)) {

        # Determine whether mortality is caused by predation
        predation <- runif(1) < predation_probability

        # Select individual to die
        dead <- sample(1:n, 1)

        # Select parent for replacement
        parent <- sample(setdiff(1:n, dead), 1)

        # Determine whether speciation occurs
        if (runif(1) < nu) {

            offspring <- max(community) + 1

        } else {

            offspring <- community[parent]
        }

        # Replace dead individual
        community[dead] <- offspring

        # Inherit ancestral identity
        ancestral_id[dead] <- ancestral_id[parent]
    }

    return(list(
        community = community,
        ancestral_id = ancestral_id
    ))
}
