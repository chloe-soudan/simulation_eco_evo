# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_simulate_results2.R
# Descr: Intrudcing predaiton to the neutral model
# December 2026

#############################
#### 0. Workspace setup ####
#############################

rm(list = ls())

############################################################
#### 1. HPC ARGUMENTS ######################################
############################################################

job_id <- as.integer(Sys.getenv("PBS_ARRAY_INDEX"))

if (is.na(job_id)) {
    stop("PBS_ARRAY_INDEX was not provided.")
}

# Maximum number of HPC array jobs
max_jobs <- 100

# Number of simulation replicates per job
n_replicates_per_job <- 10

# Total number of simulation replicates
total_replicates <- max_jobs * n_replicates_per_job

# Check job ID
if (job_id < 1 || job_id > max_jobs) {
    stop("Invalid HPC job ID.")
}

# Calculate replicate IDs assigned to this job
first_replicate <- (job_id - 1) * n_replicates_per_job + 1

last_replicate <- min(
    job_id * n_replicates_per_job,
    total_replicates
)

cat("Starting HPC job:", job_id, "\n")

cat("Replicates:", first_replicate, "-", last_replicate, "\n")


# Create output directory
results_dir <- file.path(
    Sys.getenv("HOME"),
    "simulation_results"
)

dir.create(
    results_dir,
    recursive = TRUE,
    showWarnings = FALSE
)


######################################
#### 2. PARAMETERS ###################
######################################

## 2.1 General

LT <- 22000

# Calculate Hill numbers every 10 generations after burn-in
hill_sampling_interval <- 10

## 2.2 Metacommunity

J_meta <- 100

nu <- 0.1

max_generations <- 100000

steps_per_generation <- round(J_meta / 2)

# Initial regional community
initial_regional_pool <- rep(1:10, length.out = J_meta)


## 2.3 Local community

immigration_rate <- 0.1

# Intrinsic growth rate of prey
r <- 4.91

# Attack rate of predators on prey
a <- 0.753

# Conversion efficiency of prey into predator offspring
b <- 0.0022

# Mortality rate of predators
m <- 0.089


##########################################
#### 3. EQUILIBRIUM POPULATION SIZES #####
##########################################

N_eq <- m / (b * a)

P_eq <- r / a

print(N_eq)

print(P_eq)


#####################################################
#### 4. DERIVED PREDATION PARAMETERS ################
#####################################################

# Prey community size
J <- round(N_eq)

# Predator community size
P <- round(P_eq)

# Predation mortality rate
predation_rate <- a * P

# Time interval per replacement event
dt <- 2 / J

# Predation probability
predation_probability <- 1 - exp(-predation_rate * dt)

print(predation_probability)


#######################
#### 5. TREATMENTS ####
#######################

## 5.1 Initial community

initial_community <- rep(1:4, length.out = J)

initial_conditions <- list(
    Low = initial_community
)


## 5.2 Predation treatments

predation_treatments <- c(
    Control = 0,
    Intermediate = predation_probability,
    High = min(1, 2 * predation_probability))

## 5.3 Prey-switching strengths

switching_strengths <- c(
    Random = 1,
    Intermediate = 2,
    Strong = 3
)


## 5.4 Immigration treatments

immigration_treatments <- c(
    Immigration = immigration_rate
)

############################################################
#### 6. HILL DIVERSITY FUNCTION ############################
############################################################

community_to_hill_numbers <- function(community) {

    # Identify species
    species_ids <- unique(community)

    # Calculate species abundances
    abundance <- tabulate(
        match(community, species_ids)
    )

    # Relative abundances
    p <- abundance / length(community)

    # Hill number q = 0
    D0 <- length(species_ids)

    # Hill number q = 1
    D1 <- exp(-sum(p * log(p)))

    # Hill number q = 2
    D2 <- 1 / sum(p^2)

    return(c(
        q0 = D0,
        q1 = D1,
        q2 = D2
    ))
}


################################################################################
##### 7. METACOMMUNITY SIMULATION FUNCTIONS ####################################
################################################################################


## 7.1 Forward metacommunity simulation function

sim_one_metacommunity_generation <- function(
    regional_community,
    nu
) {

    n <- length(regional_community)

    steps <- round(n / 2)

    # Store maximum species ID
    max_species_id <- max(regional_community)

    for (i in seq_len(steps)) {

        # Randomly select individual to die
        dead <- sample.int(n, 1)

        # Select parent (excluding dead individual)
        parent <- sample.int(n - 1, 1)

        parent <- parent + (parent >= dead)

        # Determine whether speciation occurs
        if (runif(1) < nu) {

            max_species_id <- max_species_id + 1

            offspring <- max_species_id

        } else {

            offspring <- regional_community[parent]
        }

        # Replace dead individual
        regional_community[dead] <- offspring
    }

    return(regional_community)
}


## 7.2 Backward coalescent function

simulate_coalescent_burnin <- function(
    population_size,
    steps_per_generation,
    max_generations
) {

    # Initially, every individual is a separate lineage
    lineage_at_slot <- rep(TRUE, population_size)

    # Preallocate replacement event vectors
    dead_slots <- integer(steps_per_generation)

    parent_slots <- integer(steps_per_generation)

    for (generation in seq_len(max_generations)) {

        # Record replacement events
        dead_slots[] <- sample.int(
            population_size,
            steps_per_generation,
            replace = TRUE
        )

        parent_slots[] <- sample.int(
            population_size - 1,
            steps_per_generation,
            replace = TRUE
        )

        # Ensure parents are different from dead individuals
        parent_slots[] <- parent_slots +
            (parent_slots >= dead_slots)

        # Reverse replacement events
        for (event in seq.int(steps_per_generation, 1)) {

            dead <- dead_slots[event]

            parent <- parent_slots[event]

            if (lineage_at_slot[dead]) {

                if (lineage_at_slot[parent]) {

                    # Two lineages coalesce
                    lineage_at_slot[dead] <- FALSE

                } else {

                    # Move lineage to parent
                    lineage_at_slot[parent] <- TRUE

                    lineage_at_slot[dead] <- FALSE
                }
            }
        }

        # Stop when one lineage remains
        if (sum(lineage_at_slot) == 1) {

            return(generation)
        }
    }

    return(NA_integer_)
}

###################################################################
#### 8. LOCAL COMMUNITY SIMULATION FUNCTION #######################
###################################################################

sim_one_generation <- function(
    community,
    ancestral_id,
    immigration_rate,
    predation_probability,
    regional_community,
    regional_ancestral_id,
    switching_strength
) {

    n <- length(community)

    steps <- round(n / 2)

    for (i in seq_len(steps)) {

        # Background mortality
        random_death <- sample.int(n, 1)

        dead <- random_death


        # Predation may cause a second death
        predation <- runif(1) < predation_probability

        if (predation) {

            # Identify species
            species_ids <- unique(community)

            # Calculate species abundances
            species_abundance <- tabulate(
                match(community, species_ids)
            )

            # Calculate prey selection probabilities
            prey_selection_abilities <-
                species_abundance^switching_strength

            prey_probabilities <-
                prey_selection_abilities /
                sum(prey_selection_abilities)

            # Select prey species
            selected_species_index <- sample.int(
                length(species_ids),
                size = 1,
                prob = prey_probabilities
            )

            selected_prey_species <-
                species_ids[selected_species_index]

            # Identify individuals belonging to selected species
            prey_individuals <- which(
                community == selected_prey_species
            )

            # Select individual to be consumed
            predation_death <- prey_individuals[
                sample.int(length(prey_individuals), 1)
            ]

            # Avoid counting the same individual twice
            if (predation_death != random_death) {

                dead <- c(dead, predation_death)
            }
        }


        # Identify surviving individuals
        survivors <- setdiff(seq_len(n), dead)


        # Replace dead individuals
        for (dead_individual in dead) {

            # Immigration
            if (runif(1) < immigration_rate) {

                # Sample individual from metacommunity
                immigrant <- sample.int(
                    length(regional_community),
                    size = 1
                )

                offspring <- regional_community[immigrant]

                # Inherit ancestral ID from metacommunity
                ancestral_id[dead_individual] <-
                    regional_ancestral_id[immigrant]

            } else {

                # Local recruitment
                parent <- survivors[
                    sample.int(length(survivors), size = 1)
                ]

                offspring <- community[parent]

                ancestral_id[dead_individual] <-
                    ancestral_id[parent]
            }

            community[dead_individual] <- offspring
        }
    }

    return(list(
        community = community,
        ancestral_id = ancestral_id
    ))
}

############################################################
#### 9. RUNNING SIMULATION REPLICATES ######################
############################################################

for (replicate_id in first_replicate:last_replicate) {

    # Set unique reproducible seed
    set.seed(1000 + replicate_id)

    cat("\n========================================\n")

    cat("Starting replicate:", replicate_id, "\n")

    cat("========================================\n")


    ################################################################################
    ##### 9.1 SIMULATING THE METACOMMUNITY #########################################
    ################################################################################

    cat("Calculating metacommunity coalescent burn-in...\n")

    ## Calculate coalescent burn-in

    regional_burnin <- simulate_coalescent_burnin(
        population_size = J_meta,
        steps_per_generation = steps_per_generation,
        max_generations = max_generations
    )

    if (is.na(regional_burnin)) {

        stop(
            "Metacommunity coalescent burn-in was not reached ",
            "for replicate ", replicate_id
        )
    }


    ## Generate regional species pool

    regional_community <- initial_regional_pool

    for (generation in seq_len(regional_burnin)) {

        regional_community <- sim_one_metacommunity_generation(
            regional_community = regional_community,
            nu = nu
        )
    }


    ## Assign unique ancestral IDs to the final regional pool

    # Local ancestral IDs occupy 1:J
    # Regional ancestral IDs start at J + 1

    regional_ancestral_id <- J + seq_len(J_meta)


    cat(
        "Metacommunity burn-in:",
        regional_burnin,
        "generations\n"
    )

    cat(
        "Regional species richness:",
        length(unique(regional_community)),
        "\n"
    )


    ###########################################################
    #### 9.2 RUNNING LOCAL COMMUNITY TREATMENTS ###############
    ###########################################################

    # Initialise result lists

    richness_results <- list()

    ancestry_results <- list()

    initial_ancestry_results <- list()

    burnin_results <- list()

    hill_results <- list()


    for (condition in names(initial_conditions)) {

        for (treatment in names(predation_treatments)) {

            for (immigration in names(immigration_treatments)) {

                for (switching in names(switching_strengths)) {


                    # Set initial community
                    community <- initial_conditions[[condition]]


                    # Assign unique ancestral IDs
                    ancestral_id <- seq_along(community)

                    initial_ancestral_id <- ancestral_id


                    # Set treatment parameters
                    current_predation <-
                        predation_treatments[[treatment]]

                    current_immigration <-
                        immigration_treatments[[immigration]]

                    current_switching <-
                        switching_strengths[[switching]]


                    # Initialise results
                    richness <- numeric(LT + 1)

                    lineages <- numeric(LT + 1)

                    initial_lineages <- numeric(LT + 1)


                    # Initialise burn-in
                    burnin_generation <- NA_integer_


                    # Initialise Hill diversity storage
                    hill_results_current <- list()


                    ################################################
                    #### Run simulation over generations ##########
                    ################################################

                    for (i in seq_len(LT)) {

                        results <- sim_one_generation(

                            community = community,

                            ancestral_id = ancestral_id,

                            immigration_rate = current_immigration,

                            predation_probability = current_predation,

                            regional_community = regional_community,

                            regional_ancestral_id = regional_ancestral_id,

                            switching_strength = current_switching
                        )


                        community <- results$community

                        ancestral_id <- results$ancestral_id


                        # Record species richness
                        richness[i + 1] <-
                            length(unique(community))


                        # Record total ancestral lineages
                        unique_ancestral_id <- unique(ancestral_id)

                        lineages[i + 1] <-
                            length(unique_ancestral_id)


                        # Record surviving initial ancestral lineages
                        # Initial IDs occupy 1:J
                        initial_lineages[i + 1] <-
                            sum(unique_ancestral_id <= J)


                        ################################################
                        #### Identify local burn-in ####################
                        ################################################

                        if (
                            initial_lineages[i + 1] <= 1 &&
                            is.na(burnin_generation)
                        ) {

                            burnin_generation <- i

                            cat(
                                "Burn-in reached:",
                                burnin_generation,
                                "generations\n"
                            )
                        }


                        ################################################
                        #### Calculate Hill numbers after burn-in ######
                        ################################################

                        if (
                            !is.na(burnin_generation) &&
                            i > burnin_generation &&
                            (i - burnin_generation) %%
                                hill_sampling_interval == 0
                        ) {

                            hill_values <- community_to_hill_numbers(
                                community
                            )

                            hill_results_current[[length(hill_results_current) + 1]] <-
                            data.frame(
                                    generation = i,
                                    q0 = as.numeric(hill_values["q0"]),
                                    q1 = as.numeric(hill_values["q1"]),
                                    q2 = as.numeric(hill_values["q2"])
                                )

                    }} # End generation loop


                    ################################################
                    #### Store simulation results #################
                    ################################################

                    # Create unique simulation name
                    result_name <- paste(
                        condition,
                        treatment,
                        immigration,
                        switching,
                        paste0("rep", replicate_id),
                        sep = "_"
                    )


                    # Store results
                    richness_results[[result_name]] <- richness

                    ancestry_results[[result_name]] <- lineages

                    initial_ancestry_results[[result_name]] <-
                        initial_lineages

                    burnin_results[[result_name]] <-
                        burnin_generation


                    # Combine Hill diversity results
                    if (length(hill_results_current) > 0) {

                        hill_results[[result_name]] <-
                            do.call(rbind, hill_results_current)

                    } else {

                        # Empty data frame if burn-in was not reached
                        # or no post-burn-in samples were available

                        hill_results[[result_name]] <- data.frame(

                            generation = integer(),

                            q0 = numeric(),

                            q1 = numeric(),

                            q2 = numeric()
                        )
                    }


                    cat(
                        "Completed:",
                        result_name,
                        "\n"
                    )

                    cat(
                        "Local burn-in:",
                        burnin_generation,
                        "\n"
                    )

                    cat(
                        "Hill diversity observations:",
                        nrow(hill_results[[result_name]]),
                        "\n"
                    )

                }
            }
        }
    }


    ############################################################
    #### 9.3 SAVE RESULTS ######################################
    ############################################################

    filename <- file.path(
        results_dir,
        paste0(
            "simulation_results_hpc_iter",
            replicate_id,
            ".RData"
        )
    )


    # Save to temporary file first
    temporary_filename <- paste0(filename, ".tmp")


    save(
        richness_results,
        ancestry_results,
        initial_ancestry_results,
        burnin_results,
        hill_results,
        regional_burnin,
        regional_community,
        regional_ancestral_id,
        file = temporary_filename
    )


    # Rename temporary file after successful save
    if (!file.rename(temporary_filename, filename)) {

        stop(
            "Could not finalise results file for replicate ",
            replicate_id
        )
    }


    cat(
        "Results saved:",
        filename,
        "\n"
    )


    cat(
        "Finished replicate:",
        replicate_id,
        "\n"
    )

}


cat("\n========================================\n")

cat("HPC job", job_id, "completed successfully.\n")

cat("========================================\n")