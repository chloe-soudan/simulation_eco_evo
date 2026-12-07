############################################################
####### FORWARD AND BACKWARD BURN-IN COMPARISON ############
############################################################

## Metacommunity parameters
nu <- 0.1
J_meta <- 500
steps_per_generation <- round(J_meta / 2)
n_replicates <- 100
max_generations <- 100000

## Simulate one backward coalescent history
simulate_coalescent_burnin <- function(
    population_size,
    steps_per_generation,
    max_generations
) {
    if (population_size < 2) {
        stop("population_size must be at least 2.")
    }

    if (steps_per_generation < 1 || max_generations < 1) {
        stop("steps_per_generation and max_generations must be positive.")
    }

    # Each present-day individual starts as a separate ancestral lineage.
    lineage_at_slot <- rep(TRUE, population_size)

    for (generation in seq_len(max_generations)) {
        # Record the forward replacement events for this generation.
        dead_slots <- integer(steps_per_generation)
        parent_slots <- integer(steps_per_generation)

        for (event in seq_len(steps_per_generation)) {
            dead <- sample.int(population_size, 1)
            parent <- sample.int(population_size - 1, 1)

            # Map the sampled index onto a slot other than the dead one.
            if (parent >= dead) {
                parent <- parent + 1
            }

            dead_slots[event] <- dead
            parent_slots[event] <- parent
        }

        # Reverse the events to trace lineages to their parents.
        for (event in seq.int(steps_per_generation, 1)) {
            dead <- dead_slots[event]
            parent <- parent_slots[event]

            if (lineage_at_slot[dead]) {
                if (lineage_at_slot[parent]) {
                    # Both lineages share the parent and coalesce.
                    lineage_at_slot[dead] <- FALSE
                } else {
                    lineage_at_slot[parent] <- TRUE
                    lineage_at_slot[dead] <- FALSE
                }
            }
        }

        if (sum(lineage_at_slot) == 1) {
            return(generation)
        }
    }

    NA_integer_
}

## Simulate one forward metacommunity generation
sim_one_metacommunity_generation <- function(
    regional_community,
    regional_ancestral_id,
    nu,
    steps_per_generation
) {
    n <- length(regional_community)

    for (event in seq_len(steps_per_generation)) {
        dead <- sample.int(n, 1)
        possible_parents <- setdiff(seq_len(n), dead)
        parent <- possible_parents[sample.int(length(possible_parents), 1)]

        if (runif(1) < nu) {
            offspring <- max(regional_community) + 1
        } else {
            offspring <- regional_community[parent]
        }

        regional_community[dead] <- offspring
        regional_ancestral_id[dead] <- regional_ancestral_id[parent]
    }

    list(
        regional_community = regional_community,
        regional_ancestral_id = regional_ancestral_id
    )
}

## Simulate one forward history until all individuals share one ancestor
simulate_forward_burnin <- function(
    population_size,
    nu,
    steps_per_generation,
    max_generations
) {
    regional_community <- rep(1:10, length.out = population_size)
    regional_ancestral_id <- seq_len(population_size)

    for (generation in seq_len(max_generations)) {
        results <- sim_one_metacommunity_generation(
            regional_community = regional_community,
            regional_ancestral_id = regional_ancestral_id,
            nu = nu,
            steps_per_generation = steps_per_generation
        )

        regional_community <- results$regional_community
        regional_ancestral_id <- results$regional_ancestral_id

        if (length(unique(regional_ancestral_id)) == 1) {
            return(generation)
        }
    }

    NA_integer_
}

## Run both approaches with matching replicate counts and time limits
set.seed(123)
coalescent_burnin <- vapply(
    seq_len(n_replicates),
    function(replicate) {
        simulate_coalescent_burnin(
            population_size = J_meta,
            steps_per_generation = steps_per_generation,
            max_generations = max_generations
        )
    },
    integer(1)
)

set.seed(456)
forward_burnin <- vapply(
    seq_len(n_replicates),
    function(replicate) {
        simulate_forward_burnin(
            population_size = J_meta,
            nu = nu,
            steps_per_generation = steps_per_generation,
            max_generations = max_generations
        )
    },
    integer(1)
)

if (anyNA(coalescent_burnin)) {
    stop("Backward coalescence was not reached within max_generations.")
}

if (anyNA(forward_burnin)) {
    stop("Forward MRCA was not reached within max_generations.")
}

## Compare summary statistics and distributions
burnin_summary <- data.frame(
    method = c("Backward coalescence", "Forward MRCA"),
    mean = c(mean(coalescent_burnin), mean(forward_burnin)),
    median = c(median(coalescent_burnin), median(forward_burnin)),
    sd = c(sd(coalescent_burnin), sd(forward_burnin)),
    standard_error = c(
        sd(coalescent_burnin) / sqrt(n_replicates),
        sd(forward_burnin) / sqrt(n_replicates)
    ),
    quantile_05 = c(
        unname(quantile(coalescent_burnin, 0.05)),
        unname(quantile(forward_burnin, 0.05))
    ),
    quantile_95 = c(
        unname(quantile(coalescent_burnin, 0.95)),
        unname(quantile(forward_burnin, 0.95))
    )
)

mean_difference <- mean(coalescent_burnin) - mean(forward_burnin)
mean_difference_se <- sqrt(
    sd(coalescent_burnin)^2 / n_replicates +
        sd(forward_burnin)^2 / n_replicates
)

comparison_check <- data.frame(
    backward_minus_forward_mean = mean_difference,
    monte_carlo_standard_error = mean_difference_se,
    lower_95_percent = mean_difference - 1.96 * mean_difference_se,
    upper_95_percent = mean_difference + 1.96 * mean_difference_se
)

print(burnin_summary)
print(comparison_check)
