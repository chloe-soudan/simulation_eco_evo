#!/usr/bin/env Rscript
# Tests for the Part 2 coalescent-stretch simulation.

set.seed(123)
script_path <- normalizePath("code/part2_stretch.R")
stopifnot(file.exists(script_path))

## Source the simulation in isolation so tests do not overwrite this workspace.
source_stretch <- function(J, nu, T, LT) {
  test_dir <- tempfile("part2-test-")
  dir.create(test_dir)

  test_env <- new.env(parent = globalenv())
  test_env$J <- J
  test_env$nu <- nu
  test_env$T <- T
  test_env$LT <- LT

  previous_devices <- grDevices::dev.list()
  old_wd <- setwd(test_dir)
  on.exit({
    current_devices <- grDevices::dev.list()
    if (!is.null(current_devices)) {
      new_devices <- setdiff(current_devices, previous_devices)
      for (device in new_devices) {
        grDevices::dev.off(which = device)
      }
    }
    setwd(old_wd)
    unlink(test_dir, recursive = TRUE)
  }, add = TRUE)

  sys.source(script_path, envir = test_env)
  pdf_path <- file.path(test_dir, "results", "part2_plot.pdf")
  test_env$output_pdf_exists <- file.exists(pdf_path)
  test_env$output_pdf_size <- if (test_env$output_pdf_exists) {
    file.info(pdf_path)$size
  } else {
    0
  }
  test_env
}

expect_script_error <- function(J, nu, T, LT) {
  result <- try(source_stretch(J, nu, T, LT), silent = TRUE)
  stopifnot(inherits(result, "try-error"))
}

## Direct tests for sim_one_generation().
generation_env <- source_stretch(J = 10L, nu = 0, T = 5L, LT = 200L)
no_speciation <- generation_env$sim_one_generation(
  community = c(1L, 2L),
  ancestral_id = c(10L, 20L),
  nu = 0
)
stopifnot(
  identical(names(no_speciation), c("community", "ancestral_id")),
  length(no_speciation$community) == 2L,
  length(no_speciation$ancestral_id) == 2L,
  all(no_speciation$community %in% c(1L, 2L)),
  length(unique(no_speciation$community)) == 1L,
  length(unique(no_speciation$ancestral_id)) == 1L,
  all(no_speciation$ancestral_id %in% c(10L, 20L))
)

new_speciation <- generation_env$sim_one_generation(
  community = c(1L, 2L),
  ancestral_id = c(10L, 20L),
  nu = 1
)
stopifnot(
  length(new_speciation$community) == 2L,
  length(new_speciation$ancestral_id) == 2L,
  max(new_speciation$community) == 3L,
  length(unique(new_speciation$ancestral_id)) == 1L,
  all(new_speciation$ancestral_id %in% c(10L, 20L))
)

## Direct tests for simulate_coalescent_burnin().
stopifnot(identical(
  generation_env$simulate_coalescent_burnin(1L, 1L, 10L),
  0L
))

set.seed(456)
small_mrca <- generation_env$simulate_coalescent_burnin(
  population_size = 2L,
  steps_per_generation = 1L,
  max_generations = 100L
)
stopifnot(
  is.integer(small_mrca),
  length(small_mrca) == 1L,
  small_mrca >= 1L,
  small_mrca <= 100L
)

## A generation cannot merge ten lineages when only five replacement events occur.
stopifnot(is.na(generation_env$simulate_coalescent_burnin(
  population_size = 10L,
  steps_per_generation = 5L,
  max_generations = 1L
)))
for (invalid_coalescent_input in list(
  c(0L, 1L, 10L),
  c(10L, 0L, 10L),
  c(10L, 5L, 0L)
)) {
  stopifnot(inherits(try(
    do.call(
      generation_env$simulate_coalescent_burnin,
      as.list(invalid_coalescent_input)
    ),
    silent = TRUE
  ), "try-error"))
}

## Direct tests for community_to_octave().
known_abundances <- c(1L, 2L, 2L, 3L, 3L, 3L, 4L, 4L, 4L, 4L, 5L, 5L, 5L, 5L, 5L)
known_octaves <- generation_env$community_to_octave(known_abundances)
stopifnot(
  identical(known_octaves, c(1, 2, 2)),
  sum(known_octaves) == length(unique(known_abundances))
)
stopifnot(identical(
  generation_env$community_to_octave(rep(7L, 8L)),
  c(0, 0, 0, 1)
))

## Direct tests for average_octaves(), including burn-in and sampling boundaries.
known_communities <- list(
  c(1L, 2L, 3L, 4L),
  c(1L, 1L, 1L, 1L),
  c(1L, 2L, 2L, 3L),
  c(1L, 1L, 1L, 2L),
  c(1L, 1L, 1L, 1L)
)
average_sad <- generation_env$average_octaves(
  communities = known_communities,
  burn_in = 1L,
  sampling_duration = 2L
)
stopifnot(
  identical(average_sad$Octave, 1:2),
  identical(average_sad$Abundance_Range, c("1", "2-3")),
  isTRUE(all.equal(average_sad$Mean_Abundance, c(1.5, 1))),
  isTRUE(all.equal(average_sad$SD_Abundance, c(sqrt(0.5), 0)))
)

## Full-script integration and robustness checks for both starting conditions.
check_full_run <- function(J, nu, T, LT) {
  test_env <- source_stretch(J, nu, T, LT)
  conditions <- names(test_env$initial_conditions)

  stopifnot(
    file.exists(file.path("results", "part2_plot.pdf")) ||
      file.exists(file.path(dirname(test_env$script_path), "results", "part2_plot.pdf")),
    identical(conditions, c("max_rich_comm", "min_rich_comm")),
    setequal(names(test_env$richness_results), conditions),
    setequal(names(test_env$ancestry_results), conditions),
    setequal(names(test_env$mrca_results), conditions),
    setequal(names(test_env$community_results), conditions),
    setequal(names(test_env$octave_results), conditions),
    test_env$burn_in == max(unlist(test_env$mrca_results)),
    test_env$burn_in < LT,
    test_env$sampling_duration == LT - test_env$burn_in,
    nrow(test_env$richness_df) == T + 1L,
    identical(test_env$richness_df$Generation, 0:T),
    nrow(test_env$richness_long) == 2L * (T + 1L),
    length(test_env$richness_results_200$max_rich_comm) == T + 1L,
    length(test_env$richness_results_200$min_rich_comm) == T + 1L,
    test_env$richness_results_200$max_rich_comm[1] == J,
    test_env$richness_results_200$min_rich_comm[1] == 1L,
    inherits(test_env$panela, "ggplot"),
    inherits(test_env$panelb, "ggplot"),
    inherits(test_env$final_figure, "patchwork"),
    test_env$output_pdf_exists,
    is.finite(test_env$output_pdf_size),
    test_env$output_pdf_size > 0
  )

  for (condition in conditions) {
    communities <- test_env$community_results[[condition]]
    richness <- test_env$richness_results[[condition]]
    ancestry <- test_env$ancestry_results[[condition]]
    mrca <- test_env$mrca_results[[condition]]

    stopifnot(
      length(richness) == LT + 1L,
      length(ancestry) == LT + 1L,
      length(communities) == LT + 1L,
      all(vapply(communities, length, integer(1)) == J),
      identical(
        as.integer(richness),
        vapply(communities, function(x) length(unique(x)), integer(1))
      ),
      ancestry[1] == J,
      all(diff(ancestry) <= 0),
      is.integer(mrca),
      length(mrca) == 1L,
      mrca < LT,
      nrow(test_env$octave_results[[condition]]) >= 1L,
      all(is.finite(test_env$octave_results[[condition]]$Mean_Abundance)),
      all(test_env$octave_results[[condition]]$SD_Abundance >= 0)
    )
  }

  test_env
}

set.seed(789)
zero_speciation <- check_full_run(J = 10L, nu = 0, T = 5L, LT = 200L)
stopifnot(
  zero_speciation$J == 10L,
  zero_speciation$nu == 0,
  zero_speciation$T == 5L,
  zero_speciation$LT == 200L
)

set.seed(790)
certain_speciation <- check_full_run(J = 16L, nu = 1, T = 12L, LT = 300L)
stopifnot(
  certain_speciation$J == 16L,
  certain_speciation$nu == 1,
  certain_speciation$T == 12L,
  certain_speciation$LT == 300L
)

## Script parameter guards and the unreachable-MRCA failure path.
expect_script_error(J = 1L, nu = 0.1, T = 5L, LT = 200L)
expect_script_error(J = 10L, nu = -0.1, T = 5L, LT = 200L)
expect_script_error(J = 10L, nu = 0.1, T = 0L, LT = 200L)
expect_script_error(J = 10L, nu = 0.1, T = 20L, LT = 10L)
expect_script_error(J = 10L, nu = 0.1, T = 1L, LT = 1L)

cat("All Part 2 function, integration, and robustness tests passed.\n")
