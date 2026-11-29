# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part2.R
# Descr:
# November 2026


#### 0. Workspace set up ####

library(ggplot2)
library(tidyverse)

#### 1. Loading the data ####

## community size J
J <- 100

## time series duration
duration <- 200

## speciation rate
v <- 0.1

## Initial condition 1: maximum initial species richness 
# (vector of 100 integers, starting 1 and ending at 100)
max_rich_comm <- 1:100

## Initial condition 2: minimum initial species richness
# (vector of 100 identical integers)
min_rich_comm <- rep(2, 100)
# note: here species ID is 2



########################################## TIME SERIES OF SPECIES RICHNESS #########################################


#################################################
## 1. Neutral community simulation for one generation
##################################################

## Function that simulates neutral community for one generation 
# and returns the result 
sim_one_generation <- function(community, v) {

  n <- length(community)

  # Repeat the turnover process of one generation (n/2 steps)
  for (i in 1:(n/2)) {

    # Randomly select the individual that will die
    dead <- sample(seq_along(community), 1)

    # Determining species ID of dead individual
    dead_species <- community[dead]

    #Removing the dead individual from the community 
    community <- community[-dead]

    # Determining parent of the replacement
    parent <- sample(which(community != dead_species), 1)

    # Determining whether speciation occurs

    if (runif(1) < v) { # if speciation occurs, 

        # create a new species ID
        offspring <- max(community) +1

    } else { #if speciation doesn't happen,

        offspring <- community[parent] # offspring gets the same species ID has parent
    }

    # Adding the offspring to the community  
    community <- c(community, offspring)
  }

return(community)
}

## Testing the function 

# On max_rich_comm
new_max_rich_comm <- sim_one_generation(max_rich_comm, 0.1)
new_max_rich_comm

# Checking if each death was followed by a replacement
length(new_max_rich_comm) 
# note: length of 100 (same as initial length), meaning that each death was followed by a replacement
# some species ID

# Checking if speciation occured
new_species <- setdiff(unique(new_max_rich_comm), unique(max_rich_comm))
new_species
# note: species IDs 101, 103, 104, and 105 were present in the new generaiton.
# speciation of species ID 102 probably occured during the x/2 time steps but the species must have gone extinct already 


#################################################
## 2. Turning community vector into species abundance octaves
##################################################

## Function that takes community vector and transforms it to species abundance octave vector
community_to_octave <- function(community) {

  # Counting how many individuals there are for each species ID
  abundance <- as.numeric(table(community))


  # Determining the number of octaves
  max_octave <- ceiling(log2(max(abundance))) + 1

  # Creating an empty vector to store the octave counts
  octaves <- numeric(max_octave)

  # Calculating the number of species in each octave

  for (n in 1:max_octave) {

    # Count the amount of species whose abundance falls within the octave rANGE
    octaves[n] <- sum(abundance >= 2^(n-1) & abundance < 2^n)
  }

  # Return the octave vector
  return(octaves)
}

## Testing the function

# With only one species

community <- rep(1,10)
community_to_octave(community)

# expect to have 0 for each octave except for fourth octave as abundance of the species is 10
# which falls between 2^3 and 2^4 (between 2^n-1 and 2^n)
# output:  [1] 0 0 0 1 0, as expected 

# With 10 different species
community <- 1:10
vector_to_octave(community)

# expect to have 10 for first octave and nothing for the others as abundance of each species (there are 10 of them) 
# is 1, which falls within the first octave
# output: [1] 10,  as expected

# Test that total number of species is correct 
community <- sample(1:20, 100, replace = TRUE)

octaves <- vector_to_octave(community)

sum(octaves)
length(unique(community))
# expect to have both be the same length (20), as they both represent 
# species richness (each species falls within one octave)
# output: [1] 20, as expected
