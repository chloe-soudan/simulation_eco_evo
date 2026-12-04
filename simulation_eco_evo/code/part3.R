# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_neutral_model.R
# Descr: Intrudcing predaiton to the neutral model
# December 2026

#############################
#### 0. Workspace set up ####
#############################
rm(list = ls())

library(ggplot2)
library(tidyverse)
library(patchwork)


## Setting random seed for reproducibility
set.seed(123)

######################################     
#### 1. Lotka-Volterra parameters ####
######################################

# Intrinsic growth rate of prey
r <- 4.91

# Attack rate of predators on prey
a <- 0.753

# Conversion efficiency of prey into predator offspring
b <- 0.0022

# Mortality rate of predators
m <- 0.089

# from Kay and Knowlton (2015)

##########################################
#### 2. Equilibrium population sizes ####
##########################################

# Equilibrium prey population size 
N_eq <- m / (b*a)

# Equilibrium predator population size
P_eq <- r / a

N_eq
P_eq

#####################################################
#### 3. Parameters from the Lotka-Volterra model ####
#####################################################

# (prey) community size (J)
J <- round(N_eq)# (predator) community size (P)
P <- round(P_eq)

# Predation mortality rate 
predation_rate <- a * P

# Time interval per replacement event
dt <- 2/J  

# Predation probability
predation_probability <- 1 - exp(-predation_rate* dt)

print(predation_probability)


#######################
#### 4. Treatments ####
#######################

#### 4.1 Initial conditions for the community ####

# Low initial richness: 4 species
low_rich_comm <- rep(1:4, length.out = J)

# Intermediate initial richness: 14 species
intermediate_rich_comm <- rep(1:14, length.out = J)

# High initial richness: 28 species
high_rich_comm <- rep(1:28, length.out = J)

# Storing initial conditions
initial_conditions <- list(
    Low = low_rich_comm)

#### 4.2 Predation treatments ####
predation_treatments <- c(
  Control = 0,
  Intermediate = predation_probability,
  High = 2 * predation_probability)

#### 4.3 Prey-switching strengths
switching_strengths <- c(
    Weak = 1.5,
    Intermediate = 2,
    Strong = 3
)

#### 4.4 Immmigration rates ####
# Regional species pool
regional_pool <- 1:100

# Single immigration rate
immigration_treatments <- c(
    Immigration = 0.1
)

###############################
#### 5. Ancestral lineages ####
################################
community <- initial_conditions[[1]]

# assigning unique local ancestral IDs
initial_ancestral_id <- seq_along(community)

#  Initializing metacommunity 
regional_community <- regional_pool

# Assign unique metacommunity ancestral IDs
regional_ancestral_id <- seq(
    length(community) + 1,
    length(community) + length(regional_community)
)

###########################################################################################
##### 6. Simulating the metacommunity until burn-in to find regional pool distribution ####
###########################################################################################

## 6.0 Parameters for the metacommunity simulation

# Speciation rate
nu <- 0.1

# Metacommunity size
J_meta <- 500

# Initial regional community
initial_regional_pool <- rep(1:10, length.out = J_meta)

# Assign unique ancestral IDs
regional_ancestral_id <- seq_len(J_meta)

# Store initial ancestral IDs
initial_regional_ancestral_id <- regional_ancestral_id

# Species ID counter
next_species_id <- max(initial_regional_pool) + 1


### 6.1 Neutral metacommunity simulation function
sim_one_metacommunity_generation <- function(
    regional_community,
    regional_ancestral_id,
    nu
) {

    n <- length(regional_community)

    # Determine number of replacement events
    steps <- round(n / 2)

    for (i in seq_len(steps)) {

        # Randomly select individual to die
        dead <- sample(1:n, 1)

        # Select parent
        parent <- sample(setdiff(1:n, dead), 1)

        # Determine whether speciation occurs
        if (runif(1) < nu) {

            # Create new species ID
            offspring <- max(regional_community) + 1

        } else {

            # Inherit parent's species ID
            offspring <- regional_community[parent]
        }

        # Replace dead individual
        regional_community[dead] <- offspring

        # Inherit parent's ancestral ID
        regional_ancestral_id[dead] <-
            regional_ancestral_id[parent]
    }

    return(list(
        regional_community = regional_community,
        regional_ancestral_id = regional_ancestral_id
    ))
}

### 6.2 Simulating metacommunity until burn-in
# Initialise metacommunity
regional_community <- initial_regional_pool

# Store initial ancestral IDs
initial_regional_ancestral_id <- regional_ancestral_id

# Maximum number of generations
max_generations <- 100000

# Initialise results
regional_richness <- numeric(max_generations + 1)
regional_lineages <- numeric(max_generations + 1)

regional_richness[1] <- length(unique(regional_community))
regional_lineages[1] <- length(unique(regional_ancestral_id))

# Initialise burn-in
regional_burnin <- NA

# Run simulation
for (i in seq_len(max_generations)) {

    results <- sim_one_metacommunity_generation(
        regional_community,
        regional_ancestral_id,
        nu
    )

    regional_community <- results$regional_community

    regional_ancestral_id <- results$regional_ancestral_id

    # Record species richness
    regional_richness[i + 1] <-
        length(unique(regional_community))

    # Record ancestral lineages
    regional_lineages[i + 1] <-
        length(unique(regional_ancestral_id))

    # Identify MRCA
    if (regional_lineages[i + 1] == 1 &&
        is.na(regional_burnin)) {

        regional_burnin <- i
        break
    }
}

# Check whether burn-in was reached
if (is.na(regional_burnin)) {
    stop("Metacommunity burn-in was not reached.")
}

###################################################################
#### 7. Introducing predation to sim_one_generation() function ####
###################################################################

sim_one_generation <- function(
    community,
    ancestral_id,
    immigration_rate,
    predation_probability,
    regional_pool,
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

            species_abundance <- table(community)
            species_ids <- as.numeric(names(species_abundance))

            prey_selection_abilities <- as.numeric(
                species_abundance^switching_strength
            )

            prey_probabilities <- prey_selection_abilities /
                sum(prey_selection_abilities)

            selected_prey_species <- species_ids[
                sample.int(
                    length(species_ids),
                    size = 1,
                    prob = prey_probabilities
                )
            ]

            prey_individuals <- which(
                community == selected_prey_species
            )

            predation_death <- prey_individuals[
                sample.int(length(prey_individuals), size = 1)
            ]

            # Avoid counting the same individual twice
            if (predation_death != random_death) {
                dead <- c(dead, predation_death)
            }
        }

        survivors <- setdiff(seq_len(n), dead)

        # Replace dead individuals
        for (dead_individual in dead) {

            # Immigration
            if (runif(1) < immigration_rate) {

                # Sampling individual from the metacommunity
                immigrant <- sample.int(length(regional_pool), size = 1)

                offspring <- regional_pool[immigrant]

                # Inherit the ancestral ID from the metacommunity
                ancestral_id[dead_individual] <- regional_ancestral_id[immigrant]

            
            } else {

                # Local recruitment
                parent <- survivors[
                    sample.int(length(survivors), size = 1)
                ]

                offspring <- community[parent]

                ancestral_id[dead_individual] <- ancestral_id[parent]
            }

            community[dead_individual] <- offspring
        }
    }

    return(list(
        community = community,
        ancestral_id = ancestral_id
    ))
}

###########################################################
#### 7. Running simulations for different treatments ####
###########################################################

# Creating empty lists
richness_results <- list()
ancestry_results <- list()
initial_ancestry_results <- list()
burnin_results <- list()
community_results <- list()
ancestral_communities <- list()


for (condition in names(initial_conditions)) {

    for (treatment in names(predation_treatments)) {

        for (immigration in names(immigration_treatments)) {

            for (switching in names(switching_strengths)) {

                for (rep in seq_len(n_replicates)) {

                    # Set initial community
                    community <- initial_conditions[[condition]]

                    # Assign unique ancestral IDs
                    ancestral_id <- seq_along(community)

                    # Store initial ancestral IDs
                    initial_ancestral_id <- ancestral_id

                    # Set initial ancestral community
                    ancestral_communities[[result_name]] <- community

                    # Set predation probability
                    current_predation <- predation_treatments[[treatment]]

                    # Set immigration rate
                    current_immigration <- immigration_treatments[[immigration]]

                    # Set switching strength
                    current_switching <- switching_strengths[[switching]]

                    # Initialise results
                    richness <- numeric(LT + 1)
                    lineages <- numeric(LT + 1)
                    initial_lineages <- numeric(LT + 1)

                    communities <- vector("list", LT + 1)
                    ancestral_ids <- vector("list", LT + 1)

                    richness[1] <- length(unique(community))
                    lineages[1] <- length(unique(ancestral_id))

                    initial_lineages[1] <- length(initial_ancestral_id)

                    communities[[1]] <- community
                    ancestral_ids[[1]] <- ancestral_id

                    # Initialise burn-in
                    burnin_generation <- NA

                    # Run simulation over generations
                    for (i in seq_len(LT)) {

                        results <- sim_one_generation(
                            community = community,
                            ancestral_id = ancestral_id,
                            immigration_rate = current_immigration,
                            predation_probability = current_predation,
                            regional_pool = regional_community,
                            regional_ancestral_id = regional_ancestral_id,
                            switching_strength = current_switching
                        )

                        community <- results$community
                        ancestral_id <- results$ancestral_id

                        # Record richness
                        richness[i + 1] <- length(unique(community))

                        # Record total ancestral lineages
                        lineages[i + 1] <- length(unique(ancestral_id))

                        # Record surviving initial ancestral lineages
                        initial_lineages[i + 1] <- length(
                            intersect(
                                unique(ancestral_id),
                                initial_ancestral_id
                            )
                        )

                        # Store community composition
                        communities[[i + 1]] <- community
                        ancestral_ids[[i + 1]] <- ancestral_id

                        # Identify burn-in
                        if (initial_lineages[i + 1] <= 1 &&
                            is.na(burnin_generation)) {

                            burnin_generation <- i
                        }
                    }

                    # Create unique simulation name
                    result_name <- paste(
                        condition,
                        treatment,
                        immigration,
                        switching,
                        paste0("rep", rep),
                        sep = "_"
                    )

                    # Store results
                    richness_results[[result_name]] <- richness

                    ancestry_results[[result_name]] <- lineages

                    initial_ancestry_results[[result_name]] <- initial_lineages

                    burnin_results[[result_name]] <- burnin_generation

                    community_results[[result_name]] <- communities

                    ancestral_communities[[result_name]] <- ancestral_ids

                    cat("Completed:", result_name, "\n")
                }
            }
        }
    }
}


##############################################
######### 8. Plotting the results #############
###############################################

richness_df <- bind_rows(
  lapply(names(richness_results), function(x) {

    data.frame(
      simulation = x,
      generation = 0:LT,
      richness = richness_results[[x]]
    )

  }))

richness_df <- richness_df %>%
  separate(
    simulation,
    into = c("condition", "treatment", "immigration",
             "switching", "rep"),
    sep = "_")

ggplot(richness_df,
       aes(x = generation,
           y = richness,
           colour = treatment)) +

  # Individual replicates
  geom_line(
    aes(group = interaction(treatment, rep)),
    alpha = 0.15
  ) +

  # Mean richness
  stat_summary(
    aes(group = treatment),
    fun = mean,
    geom = "line",
    linewidth = 1.2
  ) +

  # Separate panels
  facet_grid(switching ~ condition) +

  labs(
    title = "Effects of predation on species richness under immigration",
    subtitle = "Immigration rate = 0.1",
    x = "Generation",
    y = "Species richness",
    colour = "Predation treatment"
  ) +

  theme_classic() +

  theme(
    legend.position = "bottom",
    strip.text = element_text(face = "bold")
  )

#############################################################
####### 9. Creating a species richness summary table ########
#############################################################


richness_means <- richness_df %>%
  group_by(switching, treatment) %>%
  summarise(
    Mean_richness = mean(richness),
    SD = sd(richness),
    SE = sd(richness) / sqrt(n()),
    .groups = "drop"
  ) %>%
  mutate(
    switching = factor(
      switching,
      levels = c("Weak", "Intermediate", "Strong")
    ),
    treatment = factor(
      treatment,
      levels = c("Control", "Intermediate", "High")
    )
  ) %>%
  arrange(switching, treatment)

print(richness_means)
