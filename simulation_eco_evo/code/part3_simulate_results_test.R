# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_simulate_results_test.R
# Descr: Testing script for Part 3 
# Course: Scientific computing and simulation for ecology and evolution

#### 0. Workspace setup ####

script_path <- "code/part3_simulate_results.R"
stopifnot(file.exists(script_path))
set.seed(123)

# Load the functions without starting the full HPC simulation.
script_expressions <- parse(file = script_path)
function_expressions <- Filter(function(expression) {
  is.call(expression) &&
    identical(expression[[1]], as.name("<-")) &&
    is.call(expression[[3]]) &&
    identical(expression[[3]][[1]], as.name("function"))
}, as.list(script_expressions))

test_env <- new.env(parent = globalenv())
for (expression in function_expressions) {
  eval(expression, envir = test_env)
}

# Function to check whether tests pass and prints a message accordingly
check_test <- function(condition, message) {
  if (!isTRUE(condition)) {
    stop(paste("TEST FAILED:", message))
  }
  cat("TEST PASSED:", message, "\n")
}

############################################
#### 1. Testing community_to_hill_numbers() #
############################################

cat("\n--- Testing community_to_hill_numbers() ---\n")

## 1.1 Checking that equal abundances produce equal Hill numbers
equal_community <- c(1L, 1L, 2L, 2L)
equal_hill_numbers <- test_env$community_to_hill_numbers(equal_community)
check_test(
  isTRUE(all.equal(
    unname(equal_hill_numbers),
    c(2, 2, 2)
  )),
  "Equal abundances produce equal Hill numbers"
)

## 1.2 Checking that unequal abundances produce the expected Hill numbers
unequal_community <- c(1L, 1L, 1L, 2L, 2L, 3L)
unequal_hill_numbers <- test_env$community_to_hill_numbers(unequal_community)
check_test(
  isTRUE(all.equal(
    unname(unequal_hill_numbers),
    c(3, exp(-sum(c(3, 2, 1) / 6 * log(c(3, 2, 1) / 6))), 36 / 14)
  )),
  "Unequal abundances produce the expected q0, q1, and q2 values"
)

############################################
#### 2. Testing sim_one_metacommunity_generation() #
############################################

cat("\n--- Testing sim_one_metacommunity_generation() ---\n")

# Creating a regional community with 4 species, each with 5 individuals
regional_community <- rep(1:4, each = 5)

# Setting a seed for reproducibility
set.seed(234)

## 2.2 No speciation (nu = 0)
no_speciation <- test_env$sim_one_metacommunity_generation(
  regional_community,
  nu = 0
)

# Checking that the output dimensions match the input dimensions
check_test(
  length(no_speciation) == length(regional_community),
  "Metacommunity size remains unchanged"
)

# Checking that no new species IDs are created 
check_test(
  all(unique(no_speciation) %in% unique(regional_community)),
  "With no speciation, no new species IDs are created"
)

## 2.3 Certain speciation (nu = 1)

set.seed(235)
certain_speciation <- test_env$sim_one_metacommunity_generation(
  regional_community,
  nu = 1
)
new_regional_species <- setdiff(
  unique(certain_speciation),
  unique(regional_community)
)

# Checking that the output dimensions match the input dimensions
check_test(
  length(certain_speciation) == length(regional_community),
  "Metacommunity size remains unchanged with certain speciation"
)

# Checking that new species IDs are created above the original IDs
check_test(
  length(new_regional_species) > 0L &&
    all(new_regional_species > max(regional_community)),
  "New regional species IDs are created above the original IDs"
)

############################################
#### 3. Testing simulate_coalescent_burnin() #
############################################
# Note: same tests as in part2_test.R

cat("\n--- Testing simulate_coalescent_burnin() ---\n")

check_test(
  identical(
    test_env$simulate_coalescent_burnin(
      population_size = 2L,
      steps_per_generation = 1L,
      max_generations = 10L
    ),
    1L
  ),
  "Two lineages coalesce in one generation"
)
check_test(
  is.na(test_env$simulate_coalescent_burnin(
    population_size = 10L,
    steps_per_generation = 5L,
    max_generations = 1L
  )),
  "Returns NA when the MRCA cannot be reached within the generation limit"
)

############################################
#### 4. Testing sim_one_generation() ########
############################################

cat("\n--- Testing sim_one_generation() ---\n")

local_community <- rep(1:5, each = 4)
local_ancestral_id <- seq_along(local_community)
regional_community <- c(101L, 101L, 102L, 102L)
regional_ancestral_id <- 21:24

# Setting a seed for reproducibility
set.seed(345)

## 4.1 Simulating one generation of reproduction with no predation or immigration
local_reproduction <- test_env$sim_one_generation(
  community = local_community,
  ancestral_id = local_ancestral_id,
  immigration_rate = 0,
  predation_probability = 0,
  regional_community = regional_community,
  regional_ancestral_id = regional_ancestral_id,
  switching_strength = 1
)

# Checking that the output dimensions match the input dimensions
check_test(
  length(local_reproduction$community) == length(local_community) &&
    length(local_reproduction$ancestral_id) == length(local_ancestral_id),
  "Local community and ancestry sizes remain unchanged"
)

# Checking that offspring inherit local species and ancestry
check_test(
  all(unique(local_reproduction$community) %in% unique(local_community)) &&
    all(unique(local_reproduction$ancestral_id) %in%
      unique(local_ancestral_id)),
  "Without predation or immigration, offspring inherit local species and ancestry"
)

## 4.2 Simulating one generation with immigration and no predation
set.seed(346)

immigration <- test_env$sim_one_generation(
  community = local_community,
  ancestral_id = local_ancestral_id,
  immigration_rate = 1,
  predation_probability = 0,
  regional_community = regional_community,
  regional_ancestral_id = regional_ancestral_id,
  switching_strength = 1
)

# Checking that the output dimensions match the input dimensions
check_test(
  any(immigration$community %in% regional_community) &&
    any(immigration$ancestral_id %in% regional_ancestral_id),
  "Immigrants bring regional species and ancestral IDs into the local community"
)

### 4.3 Simulating one generation with predation and no immigration
set.seed(347)
predation <- test_env$sim_one_generation(
  community = local_community,
  ancestral_id = local_ancestral_id,
  immigration_rate = 0,
  predation_probability = 1,
  regional_community = regional_community,
  regional_ancestral_id = regional_ancestral_id,
  switching_strength = 3
)

# Checking that the output dimensions match the input dimensions
check_test(
  length(predation$community) == length(local_community) &&
    length(predation$ancestral_id) == length(local_ancestral_id),
  "Predation with strong prey switching preserves community and ancestry sizes"
)

# Checking that the locally recruited offspring inherit a local ancestral ID
check_test(
  all(predation$ancestral_id %in% local_ancestral_id),
  "Locally recruited offspring inherit a local ancestral ID under predation"
)

cat("\nAll Part 3 function tests passed.\n")
