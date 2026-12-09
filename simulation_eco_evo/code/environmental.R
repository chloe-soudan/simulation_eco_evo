# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: environmental.R
# Descr: Functions to simulate both demographic and environmental stochasticity in population growth rate
# Course: Scientific computing and simulation for ecology and evolution

#########################################################################
#### 1. Generating environmental variation in population growth rate ####
environmental_conditions <- function(environmental_sd = 0.15) { # setting environmental condition standard deviation to 0.15 as default 

  multiplier <- exp( # making the environmental multiplier lognormally distributed to ensure that it is always positive
    rnorm( 
      n = 1,
      mean = 0,
      sd = environmental_sd
    ) - (environmental_sd^2 / 2) 
  )

  return(multiplier)
}

##############################################################################
#### 2, Adjusting growth and recruitment based on environmental variation ####

environmental_growth <- function(growth_matrix, environmental_multiplier) {

  new_growth_matrix <- growth_matrix 

  for (i in 1:ncol(growth_matrix)) {

    original_total <- sum(growth_matrix[, i])

    # multiplying the original growth matrix by the environmental multiplier and ensuring that it does not exceed 1
    new_total <- min(
      1,
      original_total * environmental_multiplier 
    )

    if (original_total > 0) {

      new_growth_matrix[, i] <-
        growth_matrix[, i] * (new_total / original_total)

    }
  }

  return(new_growth_matrix)
}

############################################################################
#### 3. Adjusting reproductive success based on environmental variation ####

environmental_recruitment <- function(recruitment_probability, environmental_multiplier) {
  
  adjusted_recruitment_probability <-
    recruitment_probability * environmental_multiplier

  adjusted_recruitment_probability <- min(
    1,
    adjusted_recruitment_probability
  )

  return(adjusted_recruitment_probability)
}


##############################################################################################################
#### 4. Simulating population dynamics with both demographic and environmental stochasticity for one step ####
environmental_stochastic_step <- function(
    state,
    growth_matrix,
    reproduction_matrix,
    clutch_distribution,
    recruitment_probability,
    environmental_sd) {

  # Generating the environmental conditions for this time step
  environmental_multiplier <- environmental_conditions(environmental_sd)

  # Adjustinging survival and maturation probabilities (environmental stochasticity)
  adjusted_growth_matrix <- environmental_growth(
    growth_matrix,
    environmental_multiplier
  )

  # Adjusting reproductive success (environmental stochasticity)
  adjusted_recruitment_probability <- environmental_recruitment(
    recruitment_probability,
    environmental_multiplier
  )

  # Simulating survival and maturation (demographic stochasticity)
  new_state <- survival_maturation(
    state,
    adjusted_growth_matrix
  )

  # Simulating reproduction (demographic stochasticity)
  total_offspring <- offspring_calc(
    state,
    clutch_distribution,
    adjusted_recruitment_probability
  )

  # 3. Add offspring to the new population state
  new_state[1] <- new_state[1] + total_offspring

  return(new_state)
}

####################################################################################################################
#### 5. Simulating population dynamics with both demographic and environmental stochasticity for multiple steps ####
environmental_stochastic_simulation <- function(
    initial_state,
    growth_matrix,
    reproduction_matrix,
    clutch_distribution,
    simulation_length,
    environmental_sd = 0.15) {

  
  population_size <- numeric(simulation_length + 1)

  # Recording initial population size
  population_size[1] <- sum(initial_state)

  # Calculating recruitment probability
  recruitment_probability <- stochastic_recruitment(
    reproduction_matrix,
    clutch_distribution
  )

  # Running the simulations
  for (i in 1:simulation_length) {

    new_state <- environmental_stochastic_step(
      initial_state,
      growth_matrix,
      reproduction_matrix,
      clutch_distribution,
      recruitment_probability,
      environmental_sd
    )

    # Recording the population size
    population_size[i + 1] <- sum(new_state)

    # Stopping if population goes extinct (i.e., population size = 0)
    if (sum(new_state) == 0) {
      break
    }

    # Updating population state
    initial_state <- new_state
  }

  return(population_size)
}
