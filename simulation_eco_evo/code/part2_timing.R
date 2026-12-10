# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part2_timing.R
# Descr: Estimating number of generations (LT) that can be run in one minute for Part 2
# December 2026

## Match the parameters and model functions in part2_stretch.R.
J <- 100
nu <- 0.1
runtime_limit_seconds <- 60
non_simulation_reserve_seconds <- 10
safety_fraction <- 0.85
benchmark_lengths <- c(500, 1000, 2000)
benchmark_repeats <- 2

max_rich_comm <- 1:J
min_rich_comm <- rep(2, J)

initial_conditions <- list(
    max_rich_comm = max_rich_comm,
    min_rich_comm = min_rich_comm
)


sim_one_generation <- function(community, ancestral_id, nu) {
  n <- length(community)
  steps <- round(n / 2)

  for (i in seq_len(steps)) {
    dead <- sample(1:n, 1)
    parent <- sample(setdiff(1:n, dead), 1)

    if (runif(1) < nu) {
      offspring <- max(community) + 1
    } else {
      offspring <- community[parent]
    }

    community[dead] <- offspring
    ancestral_id[dead] <- ancestral_id[parent]
  }

  list(community = community, ancestral_id = ancestral_id)
}

simulate_coalescent_burnin <- function(
    population_size,
    steps_per_generation,
    max_generations
) {
  if (population_size < 1L ||
      steps_per_generation < 1L ||
      max_generations < 1L) {
    stop("Population size, steps per generation, and max_generations must be positive.")
  }

  if (population_size == 1L) {
    return(0L)
  }

  lineage_at_slot <- rep(TRUE, population_size)
  dead_slots <- integer(steps_per_generation)
  parent_slots <- integer(steps_per_generation)

  for (generation in seq_len(max_generations)) {
    dead_slots[] <- sample.int(
      population_size,
      steps_per_generation,
      replace = TRUE
    )
    parent_slots[] <- sample.int(
      population_size - 1L,
      steps_per_generation,
      replace = TRUE
    )
    parent_slots[] <- parent_slots + (parent_slots >= dead_slots)

    for (event in seq.int(steps_per_generation, 1L)) {
      dead <- dead_slots[event]
      parent <- parent_slots[event]

      if (lineage_at_slot[dead]) {
        if (lineage_at_slot[parent]) {
          lineage_at_slot[dead] <- FALSE
        } else {
          lineage_at_slot[parent] <- TRUE
          lineage_at_slot[dead] <- FALSE
        }
      }
    }

    if (sum(lineage_at_slot) == 1L) {
      return(as.integer(generation))
    }
  }

  NA_integer_
}

community_to_octave <- function(community) {
  abundance <- as.numeric(table(community))
  max_octave <- floor(log2(max(abundance))) + 1L
  vapply(seq_len(max_octave), function(octave) {
    sum(abundance >= 2^(octave - 1L) & abundance < 2^octave)
  }, numeric(1))
}

run_part2_computation <- function(LT) {
  mrca_results <- integer(length(initial_conditions))
  names(mrca_results) <- names(initial_conditions)

  for (condition in names(initial_conditions)) {
    community <- initial_conditions[[condition]]
    mrca_results[[condition]] <- simulate_coalescent_burnin(
      population_size = length(community),
      steps_per_generation = round(length(community) / 2),
      max_generations = LT
    )
  }

  if (anyNA(mrca_results)) {
    stop("A coalescent MRCA was not reached within this benchmark LT.")
  }

  burn_in <- max(mrca_results)
  sampling_duration <- LT - burn_in
  if (sampling_duration < 2L) {
    stop("Benchmark LT must exceed the shared coalescent burn-in.")
  }

  community_results <- vector("list", length(initial_conditions))
  names(community_results) <- names(initial_conditions)

  for (condition in names(initial_conditions)) {
    community <- initial_conditions[[condition]]
    ancestral_id <- seq_len(J)
    richness <- numeric(LT + 1L)
    lineages <- numeric(LT + 1L)
    communities <- vector("list", LT + 1L)

    richness[1L] <- length(unique(community))
    lineages[1L] <- length(unique(ancestral_id))
    communities[[1L]] <- community

    for (generation in seq_len(LT)) {
      result <- sim_one_generation(community, ancestral_id, nu)
      community <- result$community
      ancestral_id <- result$ancestral_id

      richness[generation + 1L] <- length(unique(community))
      lineages[generation + 1L] <- length(unique(ancestral_id))
      communities[[generation + 1L]] <- community
    }

    invisible(richness)
    invisible(lineages)
    community_results[[condition]] <- communities
  }

  ## Include the post-burn-in octave summaries from part2_stretch.R.
  for (condition in names(initial_conditions)) {
    sampled_communities <- community_results[[condition]][
      (burn_in + 2L):(burn_in + sampling_duration + 1L)
    ]
    octave_results <- lapply(sampled_communities, community_to_octave)
    max_octaves <- max(lengths(octave_results))
    octave_matrix <- matrix(
      0,
      nrow = sampling_duration,
      ncol = max_octaves
    )
    for (i in seq_len(sampling_duration)) {
      octave_matrix[i, seq_along(octave_results[[i]])] <-
        octave_results[[i]]
    }
    colMeans(octave_matrix)
    apply(octave_matrix, 2, sd)
  }

  invisible(list(
    mrca_results = mrca_results,
    burn_in = burn_in,
    sampling_duration = sampling_duration
  ))
}

if (any(benchmark_lengths < 2L) ||
    benchmark_repeats < 1L ||
    runtime_limit_seconds <= non_simulation_reserve_seconds ||
    safety_fraction <= 0 ||
    safety_fraction > 1) {
  stop("Timing settings are invalid.")
}

timings <- data.frame(
  LT = rep(benchmark_lengths, each = benchmark_repeats),
  elapsed_seconds = NA_real_
)

for (i in seq_len(nrow(timings))) {
  set.seed(1000 + i)
  timings$elapsed_seconds[i] <- unname(system.time(
    run_part2_computation(timings$LT[i])
  )[["elapsed"]])
  cat(
    "Benchmark", i, "of", nrow(timings),
    "- LT =", timings$LT[i],
    "- elapsed =", round(timings$elapsed_seconds[i], 2), "seconds\n"
  )
}

timing_summary <- aggregate(
  elapsed_seconds ~ LT,
  data = timings,
  FUN = median
)
print(timing_summary)

## Estimate seconds per generation from the measured medians, allowing a
## fixed setup cost. Reserve time for package loading, plotting, and file output.
timing_model <- lm(elapsed_seconds ~ LT, data = timing_summary)
seconds_per_generation <- unname(coef(timing_model)[["LT"]])
usable_seconds <- (
  runtime_limit_seconds - non_simulation_reserve_seconds
) * safety_fraction

if (!is.finite(seconds_per_generation) || seconds_per_generation <= 0) {
  stop("Could not estimate a positive runtime per generation.")
}

recommended_LT <- max(
  2L,
  floor(usable_seconds / seconds_per_generation)
)

cat("\nEstimated computation time:", round(seconds_per_generation, 6),
    "seconds per LT generation\n")
cat("Runtime limit:", runtime_limit_seconds, "seconds\n")
cat("Reserved for startup, plotting, and output:",
    non_simulation_reserve_seconds, "seconds\n")
cat("Safety-adjusted computation budget:", round(usable_seconds, 1),
    "seconds\n")
cat("Recommended LT:", recommended_LT, "generations per condition\n")
cat(
  "Set LT <-", recommended_LT,
  "in part2_stretch.R, then time a complete run on your machine.\n"
)
