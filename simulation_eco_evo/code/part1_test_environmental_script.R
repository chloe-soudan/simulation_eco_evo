# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part1_test_environmental_script.R
# Descr: Testing script for environmental stochasticity functions (environemntal.R)
# Course: Scientific computing and simulation for ecology and evolution

#### 0. Workspace setup ####

rm(list = ls())
graphics.off()

# Load the functions
source("code/environmental.R")
source("code/demographic.R")

# Set seed for reproducibility
set.seed(123)

# Function to check whether tests pass
check_test <- function(condition, message) {
  if (!isTRUE(condition)) {
    stop(paste("TEST FAILED:", message))
  } else {
    cat("TEST PASSED:", message, "\n")
  }
}


############################################
#### 1. Defining test data #################
############################################

growth_matrix <- matrix(c(
  0.1, 0.0, 0.0, 0.0,
  0.5, 0.4, 0.0, 0.0,
  0.0, 0.4, 0.7, 0.0,
  0.0, 0.0, 0.25, 0.4
), nrow = 4, ncol = 4, byrow = TRUE)

reproduction_matrix <- matrix(c(
  0.0, 0.0, 0.0, 2.6,
  0.0, 0.0, 0.0, 0.0,
  0.0, 0.0, 0.0, 0.0,
  0.0, 0.0, 0.0, 0.0
), nrow = 4, ncol = 4, byrow = TRUE)

clutch_distribution <- c(
  0.06, 0.08, 0.13, 0.15, 0.16,
  0.18, 0.15, 0.06, 0.03
)

initial_state <- c(0, 0, 0, 100)


############################################
#### 2. Testing environmental_conditions() #
############################################

cat("\n--- Testing environmental_conditions() ---\n")

# Generate 10,000 environmental multipliers
multipliers <- replicate(
  10000,
  environmental_conditions(environmental_sd = 0.15)
)

# Test that all multipliers are positive
check_test(
  all(multipliers > 0),
  "Environmental multipliers are always positive"
)

# Test that all multipliers are finite
check_test(
  all(is.finite(multipliers)),
  "Environmental multipliers are finite"
)

# Test that the mean is approximately 1
check_test(
  abs(mean(multipliers) - 1) < 0.03,
  "Mean environmental multiplier is approximately 1"
)

# Test zero environmental variation
zero_variation <- environmental_conditions(environmental_sd = 0)

check_test(
  zero_variation == 1,
  "Zero environmental variation produces a multiplier of 1"
)

############################################
#### 3. Testing environmental_growth() #####
############################################

cat("\n--- Testing environmental_growth() ---\n")

# Test with multiplier = 1
unchanged_growth <- environmental_growth(
  growth_matrix,
  environmental_multiplier = 1
)

check_test(
  isTRUE(all.equal(unchanged_growth, growth_matrix)),
  "Multiplier of 1 leaves the growth matrix unchanged"
)

# Test with multiplier = 0.5
reduced_growth <- environmental_growth(
  growth_matrix,
  environmental_multiplier = 0.5
)

check_test(
  isTRUE(all.equal(reduced_growth, growth_matrix * 0.5)),
  "Multiplier of 0.5 reduces growth probabilities by half"
)

# Test that column sums never exceed 1
increased_growth <- environmental_growth(
  growth_matrix,
  environmental_multiplier = 2
)

check_test(
  all(colSums(increased_growth) <= 1),
  "Column sums of the adjusted growth matrix never exceed 1"
)

# Test that probabilities remain non-negative
check_test(
  all(increased_growth >= 0),
  "Adjusted growth probabilities are non-negative"
)


# Test that the original matrix is not modified
check_test(
  isTRUE(all.equal(
    growth_matrix,
    matrix(c(
      0.1, 0.0, 0.0, 0.0,
      0.5, 0.4, 0.0, 0.0,
      0.0, 0.4, 0.7, 0.0,
      0.0, 0.0, 0.25, 0.4
    ), nrow = 4, byrow = TRUE)
  )),
  "Original growth matrix remains unchanged"
)


############################################
#### 4. Testing environmental_recruitment() #
############################################

cat("\n--- Testing environmental_recruitment() ---\n")

# Test multiplier = 1
unchanged_recruitment <- environmental_recruitment(
  recruitment_probability = 0.5,
  environmental_multiplier = 1
)

check_test(
  unchanged_recruitment == 0.5,
  "Multiplier of 1 leaves recruitment probability unchanged"
)

# Test multiplier = 0.5
reduced_recruitment <- environmental_recruitment(
  recruitment_probability = 0.6,
  environmental_multiplier = 0.5
)

check_test(
  reduced_recruitment == 0.3,
  "Multiplier of 0.5 reduces recruitment probability by half"
)

# Test that probability cannot exceed 1
increased_recruitment <- environmental_recruitment(
  recruitment_probability = 0.8,
  environmental_multiplier = 2
)

check_test(
  increased_recruitment == 1,
  "Adjusted recruitment probability never exceeds 1"
)

# Test that probability remains within bounds
check_test(
  increased_recruitment >= 0 &&
    increased_recruitment <= 1,
  "Adjusted recruitment probability remains between 0 and 1"
)

# Test zero recruitment probability
zero_recruitment <- environmental_recruitment(
  recruitment_probability = 0,
  environmental_multiplier = 2
)

check_test(
  zero_recruitment == 0,
  "Zero recruitment probability remains zero"
)


################################################
#### 5. Testing environmental_stochastic_step() #
################################################

cat("\n--- Testing environmental_stochastic_step() ---\n")

# Calculate recruitment probability
recruitment_probability <- stochastic_recruitment(
  reproduction_matrix,
  clutch_distribution
)

# Run one simulation step
set.seed(123)

new_state <- environmental_stochastic_step(
  state = initial_state,
  growth_matrix = growth_matrix,
  reproduction_matrix = reproduction_matrix,
  clutch_distribution = clutch_distribution,
  recruitment_probability = recruitment_probability,
  environmental_sd = 0.15
)

# Test dimensions
check_test(
  length(new_state) == length(initial_state),
  "New population state has the same number of age/stage classes"
)

# Test non-negative population counts
check_test(
  all(new_state >= 0),
  "New population counts are non-negative"
)

# Test finite values
check_test(
  all(is.finite(new_state)),
  "New population counts are finite"
)

# Test integer population counts
check_test(
  all(new_state == round(new_state)),
  "New population counts are integers"
)

# Test that the function returns a population state
check_test(
  is.numeric(new_state),
  "Function returns a numeric population state"
)


########################################################
#### 6. Testing environmental_stochastic_simulation() #
########################################################

cat("\n--- Testing environmental_stochastic_simulation() ---\n")

# Run a simulation over 24 time steps
set.seed(123)

simulation_results <- environmental_stochastic_simulation(
  initial_state = initial_state,
  growth_matrix = growth_matrix,
  reproduction_matrix = reproduction_matrix,
  clutch_distribution = clutch_distribution,
  simulation_length = 24,
  environmental_sd = 0.15
)

# Test simulation length
check_test(
  length(simulation_results) == 25,
  "Simulation returns 25 population sizes (initial state + 24 time steps)"
)

# Test initial population size
check_test(
  simulation_results[1] == sum(initial_state),
  "First population size corresponds to the initial population"
)

# Test non-negative population sizes
check_test(
  all(simulation_results >= 0),
  "All simulated population sizes are non-negative"
)

# Test finite population sizes
check_test(
  all(is.finite(simulation_results)),
  "All simulated population sizes are finite"
)

# Test integer population sizes
check_test(
  all(simulation_results == round(simulation_results)),
  "All simulated population sizes are integers"
)


################################################
#### 7. Testing extinction handling ############
################################################

cat("\n--- Testing extinction handling ---\n")

# Create a model with no survival, maturation or reproduction
zero_growth_matrix <- matrix(0, nrow = 4, ncol = 4)
zero_reproduction_matrix <- matrix(0, nrow = 4, ncol = 4)

# Run simulation
extinction_results <- environmental_stochastic_simulation(
  initial_state = initial_state,
  growth_matrix = zero_growth_matrix,
  reproduction_matrix = zero_reproduction_matrix,
  clutch_distribution = clutch_distribution,
  simulation_length = 24,
  environmental_sd = 0.15
)

# Test that extinction occurs
check_test(
  extinction_results[2] == 0,
  "Population goes extinct when survival and reproduction are zero"
)

# Test that remaining generations are set to zero
check_test(
  all(extinction_results[2:25] == 0),
  "Population remains at zero after extinction"
)

# Test that the initial population is retained
check_test(
  extinction_results[1] == 100,
  "Initial population size is recorded correctly before extinction"
)


############################################
#### 8. Testing extreme parameters #########
############################################

cat("\n--- Testing extreme parameters ---\n")

# 8.1 Zero environmental variation
set.seed(123)

zero_sd_results <- environmental_stochastic_simulation(
  initial_state = initial_state,
  growth_matrix = growth_matrix,
  reproduction_matrix = reproduction_matrix,
  clutch_distribution = clutch_distribution,
  simulation_length = 24,
  environmental_sd = 0
)

check_test(
  length(zero_sd_results) == 25,
  "Simulation runs successfully with zero environmental variation"
)

check_test(
  all(is.finite(zero_sd_results)),
  "Zero environmental variation produces finite results"
)


# 8.2 High environmental variation
set.seed(123)

high_sd_results <- environmental_stochastic_simulation(
  initial_state = initial_state,
  growth_matrix = growth_matrix,
  reproduction_matrix = reproduction_matrix,
  clutch_distribution = clutch_distribution,
  simulation_length = 24,
  environmental_sd = 1
)

check_test(
  length(high_sd_results) == 25,
  "Simulation runs successfully with high environmental variation"
)

check_test(
  all(high_sd_results >= 0) &&
    all(is.finite(high_sd_results)),
  "High environmental variation produces valid population sizes"
)


# 8.3 Zero initial population
set.seed(123)

zero_initial_results <- environmental_stochastic_simulation(
  initial_state = c(0, 0, 0, 0),
  growth_matrix = growth_matrix,
  reproduction_matrix = reproduction_matrix,
  clutch_distribution = clutch_distribution,
  simulation_length = 24,
  environmental_sd = 0.15
)

check_test(
  all(zero_initial_results == 0),
  "Population remains extinct when initial population size is zero"
)

check_test(
  length(zero_initial_results) == 25,
  "Simulation returns the correct length for an initially extinct population"
)


############################################
#### 9. Final test summary #################
############################################

cat("\n########################################\n")
cat("ALL ENVIRONMENTAL STOCHASTICITY TESTS PASSED\n")
cat("########################################\n")
