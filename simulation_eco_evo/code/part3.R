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
r <- 4.91

# Attack rate of predators on prey
a <- 0.753

# Conversion efficiency of prey into predator offspring
b <- 0.0022

# Mortality rate of predators
m <- 0.089

# from Kay and Knowlton (2015)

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
J <- round(N_eq)# (predator) community size (P)
P <- round(P_eq)

# Predation mortality rate 
predation_rate <- a * P

# Time interval per replacement event
dt <- 2/J  

# Predation probability
predation_probability <- 1 - exp(-predation_rate* dt)

print(predation_probability)

#######################
#### 4. Treatments ####
#######################

#### 4.1 Initial conditions for the community ####

# Low initial richness: 5 species
low_rich_comm <- rep(1:4, length.out = J)

# Intermediate initial richness: 25 species
intermediate_rich_comm <- rep(1:14, length.out = J)

# High initial richness: 100 species
high_rich_comm <- rep(1:28, length.out = J)

# Storing initial conditions
initial_conditions <- list(
    Low = low_rich_comm,
    Intermediate = intermediate_rich_comm,
    High = high_rich_comm)

#### 4.2 Predation treatments ####
predation_treatments <- c(
  Control = 0,
  Intermediate = predation_probability,
  High = 2 * predation_probability)

###################################################################
#### 5. Introducing predation to sim_one_generation() function ####
###################################################################
sim_one_generation <- function(
    community,
    ancestral_id,
    nu,
    predation_probability # add predation_probability as an argument
) {

    n <- length(community)
    steps <- round(n / 2)

    for (i in seq_len(steps)) {

      # Recording the random death that occurs at each time step 
      random_death <- sample((1:n), 1)
      dead<- random_death

      # Check if predation occurs 
      predation <- runif(1) < predation_probability
      
      if (predation) {
            # Randomly select an individual to be predated upon, that is different than the individual that dies randomly
            predation_death <- sample(setdiff(1:n, random_death), 1)

            # Adding the death due to predation to the list of deaths for that time step
            dead <- c(dead, predation_death)
        }

        # Determine surviving individuals
        survivors <- setdiff(seq_len(n), dead)

        for (dead_individual in dead) {
            parent <- sample(survivors, 1) # assigning a parent(from survivors) for each dead individual
            
            # Determine whether speciation occurs
            if (runif(1) < nu) {
                offspring <- max(community) + 1
            } else {
                offspring <- community[parent]
            }

            # Replace the dead individual
            community[dead_individual] <- offspring

            # Offspring inherits ancestral ID from parent
            ancestral_id[dead_individual] <- ancestral_id[parent]
        }
    
    }
    return(list(
        community = community,
        ancestral_id = ancestral_id
    ))
}