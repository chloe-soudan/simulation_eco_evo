# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part2_test.R
# Descr: Testing script for Part 2
# Course: Scientific computing and simulation for ecology and evolution

#### 0. Workspace setup ####

rm(list = ls())
graphics.off()
# Sourcingg the part2.R script to be able to use its functions
source("code/part2.R")

# Setting a seed for reproducibility
set.seed(123)

# Function to check whether tests pass and prints a message accordingly
check_test <- function(condition, message) {
  if (!isTRUE(condition)) {
    stop(paste("TEST FAILED:", message))
  }
  cat("TEST PASSED:", message, "\n")
}

############################################
#### 1. Testing sim_one_generation() #######
############################################

cat("\n--- Testing sim_one_generation() ---\n")

## 1.1 No speciation (nu = 0)

set.seed(234)
no_speciation <- sim_one_generation(max_rich_comm, ancestral_id, nu = 0)

# Checking that the output dimensions match the input dimensions
check_test(
  length(no_speciation$community) == length(max_rich_comm) &&
    length(no_speciation$ancestral_id) == length(ancestral_id),
  "Community and ancestry lengths remain unchanged after one generation"
)

# Checking that no new species IDs are created when speciation is disabled
check_test(
  all(unique(no_speciation$community) %in% unique(max_rich_comm)),
  "No new species are created when the speciation rate is zero"
)

# Checking that no new ancestral IDs are created
check_test(
  all(unique(no_speciation$ancestral_id) %in% unique(ancestral_id)),
  "Ancestral IDs remain inherited from the initial community"
)

## 1.2 Certain speciation (nu = 1)

# Setting a different seed to ensure reproducibility 
set.seed(235)
certain_speciation <- sim_one_generation(
  max_rich_comm,
  ancestral_id,
  nu = 1
)

# Checking that the output dimensions match the input dimensions
check_test(
  length(certain_speciation$community) == length(max_rich_comm) &&
    length(certain_speciation$ancestral_id) == length(ancestral_id),
  "Community and ancestry lengths remain unchanged with certain speciation"
)

# Checking that new species IDs are higher than the initial species IDs
species_ids_before <- unique(max_rich_comm)
species_ids_after <- unique(certain_speciation$community)
species_ids_created <- setdiff(species_ids_after, species_ids_before)
check_test(
  length(species_ids_created) > 0L &&
    all(species_ids_created > max(species_ids_before)),
  "New species IDs are created above the initial species IDs"
)

# Checking that speciation does not create new ancestral IDs
check_test(
  all(unique(certain_speciation$ancestral_id) %in% unique(ancestral_id)),
  "Ancestral IDs remain inherited from the initial community"
)

############################################
#### 2. Testing simulate_coalescent_burnin() #
############################################

cat("\n--- Testing simulate_coalescent_burnin() ---\n")

## 2.1 Edge case: population size of 1
check_test(
  identical(simulate_coalescent_burnin(1L, 1L, 10L), 0L),
  "A one-individual population has MRCA time zero"
)

## 2.2 Edge case: population size of 2
check_test(
  identical(simulate_coalescent_burnin(2L, 1L, 10L), 1L),
  "Two lineages coalesce after one replacement event"
)

### 2.3 Edge case: insufficient time to reach MRCA
check_test(
  is.na(simulate_coalescent_burnin(
    population_size = 10L,
    steps_per_generation = 5L,
    max_generations = 1L
  )),
  "Returns NA when the MRCA is not reached within the generation limit"
)

## 2.4 Invalid inputs
invalid_coalescent_inputs <- list(
  c(0L, 1L, 10L),
  c(10L, 0L, 10L),
  c(10L, 5L, 0L)
)
invalid_inputs_error <- vapply(invalid_coalescent_inputs, function(input) {
  inherits(try(
    do.call(simulate_coalescent_burnin, as.list(input)),
    silent = TRUE
  ), "try-error")
}, logical(1))
check_test(
  all(invalid_inputs_error),
  "Invalid coalescent inputs are rejected"
)


############################################
#### 3. Testing community_to_octave() ######
############################################

cat("\n--- Testing community_to_octave() ---\n")

known_community <- c(
  1L,
  2L, 2L,
  3L, 3L,
  4L, 4L, 4L, 4L,
  5L, 5L, 5L, 5L, 5L
)

known_octaves <- community_to_octave(known_community)

# Checking that octave counts match the expected values
check_test(
  identical(known_octaves, c(1, 2, 2)),
  "Species are assigned to the expected abundance octaves"
)

# Checking that every species is included in an octave
check_test(
  sum(known_octaves) == length(unique(known_community)),
  "Octave counts account for every species"
)

# Checking that a single species with abundance eight is assigned to octave four
check_test(
  identical(community_to_octave(rep(7L, 8L)), c(0, 0, 0, 1)),
  "A single species with abundance eight is assigned to octave four"
)

############################################
#### 4. Testing average_octaves() ##########
############################################

cat("\n--- Testing average_octaves() ---\n")

known_communities <- list(
  c(1L, 2L, 3L, 4L),
  c(1L, 1L, 1L, 1L),
  c(1L, 2L, 2L, 3L),
  c(1L, 1L, 1L, 2L),
  c(1L, 1L, 1L, 1L)
)

average_sad <- average_octaves(
  communities = known_communities,
  burn_in = 1L,
  sampling_duration = 2L
)

# Checking that octave indices and abundance ranges are correct
check_test(
  identical(average_sad$Octave, 1:2) &&
    identical(average_sad$Abundance_Range, c("1", "2-3")),
  "Average SAD output labels octave abundance ranges correctly"
)

# Checking mean species counts across communities 3 and 4 only
check_test(
  isTRUE(all.equal(average_sad$Mean_Abundance, c(1.5, 1))),
  "Average SAD means use only the post-burn-in sampling window"
)

# Checking that the standard deviations are calculated correctly
check_test(
  isTRUE(all.equal(average_sad$SD_Abundance, c(sqrt(0.5), 0))),
  "Average SAD standard deviations are calculated correctly"
)

############################################
#### 5. Testing full script integration ####
############################################

cat("\n--- Testing full script integration ---\n")

conditions <- names(initial_conditions)

## 5.1 Checking that both initial conditions are included
check_test(
  identical(conditions, c("max_rich_comm", "min_rich_comm")),
  "Both initial conditions are included"
)

### 5.2 Checking that all expected results are present for both conditions
check_test(
  all(vapply(
    list(
      richness_results,
      ancestry_results,
      mrca_results,
      community_results,
      octave_results
    ),
    function(results) setequal(names(results), conditions),
    logical(1)
  )),
  "Simulation and diversity results exist for both conditions"
)

### 5.3 Checking that the burn-in and sampling duration are consistent with the MRCA results
check_test(
  burn_in == max(unlist(mrca_results)) &&
    burn_in < LT &&
    sampling_duration == LT - burn_in,
  "Shared burn-in is the maximum MRCA time with sampling remaining"
)

### 5.4 Checking that the richness data frames have the expected dimensions
check_test(
  nrow(richness_df) == T + 1L &&
    identical(richness_df$Generation, 0:T) &&
    nrow(richness_long) == 2L * (T + 1L),
  "Richness plotting data cover generations zero through T"
)

### 5.5 Checking that Panel B displays octave abundance ranges
panelb_x_expression <- rlang::expr_text(rlang::quo_get_expr(panelb$mapping$x))
check_test(
  grepl("Abundance_Range", panelb_x_expression, fixed = TRUE) &&
    all(c("1", "2-3", "4-7") %in% octave_distr_df$Abundance_Range),
  "Panel B labels each octave with its abundance range"
)



## 5.6 Checking that the results have the expected lengths and values

for (condition in conditions) {
  communities <- community_results[[condition]]
  richness <- richness_results[[condition]]
  ancestry <- ancestry_results[[condition]]
  mrca <- mrca_results[[condition]]
  octave_summary <- octave_results[[condition]]

  check_test(
    length(richness) == LT + 1L &&
      length(ancestry) == LT + 1L &&
      length(communities) == LT + 1L,
    paste(condition, "results include every generation")
  )

## 5.7 Checking that the community sizes remain constant
  check_test(
    all(vapply(communities, length, integer(1)) == J),
    paste(condition, "community size remains constant")
  )

## 5.8 Checking that the recorded richness matches the saved communities
  check_test(
    identical(
      as.integer(richness),
      vapply(communities, function(x) length(unique(x)), integer(1))
    ),
    paste(condition, "recorded richness matches saved communities")
  )

## 5.9 Checking that the ancestry counts are non-increasing and start at J
  check_test(
    ancestry[1] == J && all(diff(ancestry) <= 0),
    paste(condition, "ancestral lineage count starts at J and never increases")
  )

## 5.10 Checking that the MRCA is a single integer less than LT
  check_test(
    is.integer(mrca) && length(mrca) == 1L && mrca < LT,
    paste(condition, "has a valid coalescent MRCA before LT")
  )

## 5.11 Checking the octave summary has finite means and non-negative SDs
  check_test(
    nrow(octave_summary) > 0L &&
      all(is.finite(octave_summary$Mean_Abundance)) &&
      all(is.finite(octave_summary$SD_Abundance)) &&
      all(octave_summary$SD_Abundance >= 0),
    paste(condition, "average SAD contains finite means and SDs")
  )
}

cat("\nAll Part 2 tests passed.\n")
