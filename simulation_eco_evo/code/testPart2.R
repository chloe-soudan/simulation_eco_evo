


#############################
#### 0. Workspace set up ####
#############################
rm(list = ls())

library(ggplot2)
library(tidyverse)
library(patchwork)


## Setting random seed for reproducibility
set.seed(123)

## sourcing the part2.R script
source("code/part2.R")

#############################
#### 1. Loading the data ####
#############################

## 1.1 Setting simulation parameters

# Community size (J)
J <- 100

# Speciation rate (nu)
nu <- 0.1

# Sampling duration for time series  (T)
T <- 200
 
# Total sampling duration (long-term simulation)
LT <- 22000   

## 1.2 Defining intial conditions for the community

# Initial condition 1: maximum initial species richness 
# (vector of 100 integers, starting 1 and ending at 100)
max_rich_comm <- 1:J

# Initial condition 2: minimum initial species richness
# (vector of 100 identical integers)
min_rich_comm <- rep(2, J)
# note: here species ID is 2

## 1.3 Assigning ancestral IDs to each individual in the community
ancestral_id <- 1:J


#########################################
#### 2. Testing the parameter values ####
##########################################

stopifnot(J > 0) # Community size must be greater than 0
stopifnot(nu >= 0 & nu <= 1) # Speciation rate must be between 0 and 1
stopifnot(T >= 1) # Time series duration must be greater than or equal to 1
stopifnot(LT >= 1) # Total sampling duration must be greater than or equal to 1
stopifnot(LT >= T) # Total sampling duration must be greater than or equal to time series duration


######################################################
#### 3. Testing the sim_one_generation() function ####
######################################################

## Run the function with the maximum richness community and check the output
# Run function
result <- sim_one_generation(
    max_rich_comm,
    ancestral_id,
    nu
)   


## Check output dimensions 
stopifnot(length(result$community) == length(community))
stopifnot(length(result$ancestral_id) == length(ancestral_id))
# output lengths should be the same as the input lengths, meaning that each death was followed by a replacement



## Check speciation events (species IDs)

new_species <- setdiff(
    unique(result$community),
    unique(community)
)

stopifnot(length(new_species) > 0) # Check that new species IDs have been created
stopifnot(all(new_species > max(community))) # Check that new species IDs are greater

## Check that no new ancestral IDs have been created
new_ancestral_ids <- setdiff(
    unique(result$ancestral_id),
    unique(ancestral_id)
)
stopifnot(length(new_ancestral_ids) == 0) # Check that no new


#########################################################################
#### 3. Checking the main simulation loop (.3 of the part2.R script) ####
#########################################################################

## Check that all result objects are created 
stopifnot(
    all(names(initial_conditions) %in% names(richness_results)),
    all(names(initial_conditions) %in% names(ancestry_results)),
    all(names(initial_conditions) %in% names(mrca_results)),
    all(names(initial_conditions) %in% names(community_results))
)

## Check the length of the output vecotrs 
for (condition in names(initial_conditions)) {

    stopifnot(length(richness_results[[condition]]) == LT + 1)
    stopifnot(length(ancestry_results[[condition]]) == LT + 1)
    stopifnot(length(community_results[[condition]]) == LT + 1)

}

## Check that species richness is caculated correctly
for (condition in names(initial_conditions)) {
    for (i in 1:(LT + 1)) {
        stopifnot(richness_results[[condition]][i] == length(unique(community_results[[condition]][[i]])))
    }
}   

## Check that most recent common ancestor (MRCA) is identified correctly
for (condition in names(initial_conditions)) {
    mrca_generation <- mrca_results[[condition]]
    if (!is.na(mrca_generation)) {
        stopifnot(length(unique(ancestry_results[[condition]][[mrca_generation]])) == 1)
    }
}   

## Check that community size remains constant throughout the simulation
for (condition in names(initial_conditions)) {
    for (i in 1:(LT + 1)) {
        stopifnot(length(community_results[[condition]][[i]]) == 
        length(initial_conditions[[condition]]))
    }
}

## Test intial species richness 

stopifnot(richness_results_200$max_rich_comm[1] == 100)
stopifnot(richness_results_200$min_rich_comm[1] == 1)

## Check that MRCA was reached in both simulations
stopifnot(all(!is.na(mrca_summary$MRCA_generation)))

## Check that there are generations remaining after burn-in
stopifnot(burn_in < LT)

########################################################
#### 4. Checking the community_to_octave function #####
########################################################

## Testing for community with know species abundances
test_community <- c(1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 5)

results <- community_to_octave(test_community)

# expect 1 species in octave 1,, 2 species in octave 2,
# and 2 species in octave 3

## Testing octave results
stopifnot(identical(results, c(1, 2, 2)))

## Testing that all species are represented
stopifnot(sum(results) == length(unique(test_community)))


########################################################################
#### 5. Testing the average_species_abundance_distribution function ####
#########################################################################

## Testing for a community with known species abundances

communities1 <- list(
    c(1, 1, 1, 1),  
    c(1, 2, 2, 3, 3, 3, 4, 4, 4, 4),
    c(1, 1, 2, 2, 3, 3, 3, 4, 4, 4),
    c(1, 1, 1, 2, 2, 3, 3, 3, 4, 4)
)

burn_in <- 0
sampling_duration <- 3

results <- average_octaves(communities1,
    burn_in,
    sampling_duration
)

## Testing octave assignment

stopifnot(identical(results$Octave, c(1:3)))

## Test abundance ranges
stopifnot(
    identical(results$Abundance_Range, c("1", "2-3", "4-7"))
)

