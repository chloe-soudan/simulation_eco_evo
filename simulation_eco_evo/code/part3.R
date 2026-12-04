# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_neutral_model.R
# Descr: Intrudcing predaiton to the neutral model
# December 2026

#############################
#### 0. Workspace setup ####
#############################
rm(list = ls())

library(ggplot2)
library(tidyverse)
library(patchwork)

n_replicates <- 1
LT <- 2000 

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
#### 3. Derived predation parameters ####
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

#### 4.1 Initial communities ####

# Low initial richness: 4 species
low_rich_comm <- rep(1:4, length.out = J)

# Storing initial conditions
initial_conditions <- list(
    Low = low_rich_comm)

#### 4.2 Predation treatments ####
predation_treatments <- c(
  Control = 0,
  Intermediate = predation_probability,
  High = 2 * predation_probability)

#### 4.3 Prey-switching strengths ####
switching_strengths <- c(
    Random = 1,
    Intermediate = 2,
    Strong = 3
)

#### 4.4 Immigration treatments ####

# Single immigration rate
immigration_treatments <- c(
    Immigration = 0.1
)

###########################################################################################
##### 5. Simulating the metacommunity to generate the regional pool ####
###########################################################################################

## 5.1 Metacommunity parameters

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


### 5.2 Metacommunity simulation function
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

### 5.3 Running the metacommunity to burn-in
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

###############################
#### 6. Initializing ancestral lineages ####
################################
community <- initial_conditions[[1]]

# assigning unique local ancestral IDs
initial_ancestral_id <- seq_along(community)

###################################################################
#### 7. Local community simulation function ####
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
                immigrant <- sample.int(length(regional_community), size = 1)

                offspring <- regional_community[immigrant]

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
#### 8. Running treatment simulations ####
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
                            regional_community = regional_community,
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
######### 9. Plotting richness results #############
###############################################

print(length(richness_results))
print(names(richness_results))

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
####### 10. Summarizing species richness ########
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
      levels = c("Random", "Intermediate", "Strong")
    ),
    treatment = factor(
      treatment,
      levels = c("Control", "Intermediate", "High")
    )
  ) %>%
  arrange(switching, treatment)

print(richness_means)

#######################################################
#### 11. Species abundance distributions (octaves) ####
#######################################################

## 11.1 Community to octave function 
community_to_octave <- function(community) {

    # Count individuals per species
    abundance <- as.numeric(table(community))

    # Determine number of octaves
    max_octave <- floor(log2(max(abundance))) + 1

    # Initialise octave vector
    octaves <- numeric(max_octave)

    # Count species within each abundance octave
    for (n in seq_len(max_octave)) {

        octaves[n] <- sum(
            abundance >= 2^(n - 1) &
            abundance < 2^n
        )
    }

    return(octaves)
}

## 11.2 Finding maximum burn-in generation across the prey-switching treatments 
# Combine burn-in results into a dataframe

burnin_df <- data.frame(
    simulation = names(burnin_results),
    burnin = unlist(burnin_results)
) %>%
    separate(
        simulation,
        into = c(
            "condition",
            "treatment",
            "immigration",
            "switching",
            "rep"
        ),
        sep = "_"
    )

# Calculate maximum burn-in for each switching strength
switching_burnin <- burnin_df %>%
    filter(!is.na(burnin)) %>%
    group_by(switching) %>%
    summarise(
        Max_burnin = max(burnin),
        .groups = "drop"
    )

print(switching_burnin)

## 11.3 Average octaves after burn in 
# Create empty list for octave results
octave_results <- list()

# Loop through all simulations
for (simulation in names(community_results)) {

    # Extract simulation information
    sim_info <- strsplit(simulation, "_")[[1]]

    condition <- sim_info[1]
    treatment <- sim_info[2]
    immigration <- sim_info[3]
    switching <- sim_info[4]
    rep <- sim_info[5]

    # Get burn-in for this simulation
    sim_burnin <- burnin_results[[simulation]]

    # Skip simulations that did not reach burn-in
    if (is.na(sim_burnin)) {
        next
    }

    # Find maximum burn-in for this switching strength
    burn_in <- switching_burnin$Max_burnin[
        switching_burnin$switching == switching
    ]

    # Determine sampling duration
    sampling_duration <- LT - burn_in

    if (sampling_duration <= 0) {
        stop("No post-burn-in generations available for ", switching)
    }

    # Extract communities after maximum burn-in
    sampled_communities <- community_results[[simulation]][
        (burn_in + 2):(LT + 1)
    ]

    # Calculate abundance octaves for every sampled generation
    for (i in seq_along(sampled_communities)) {

        octaves <- community_to_octave(sampled_communities[[i]])

        # Store octave results
        octave_results[[length(octave_results) + 1]] <- data.frame(
            simulation = simulation,
            condition = condition,
            treatment = treatment,
            immigration = immigration,
            switching = switching,
            rep = rep,
            generation = burn_in + i,
            Octave = seq_along(octaves),
            Abundance = octaves
        )
    }
}

# Combine all results into one dataframe
octave_distr_df <- bind_rows(octave_results)

## 11.4 Summarising SAD results

# Complete missing octaves with zero
max_octave <- max(octave_distr_df$Octave)

octave_distr_df <- octave_distr_df %>%
    group_by(simulation, generation) %>%
    complete(
        Octave = seq_len(max_octave),
        fill = list(Abundance = 0)
    ) %>%
    ungroup()

octave_distr_df <- octave_distr_df %>%
    select(-condition, -treatment, -immigration, -switching, -rep) %>%
    separate(
        simulation,
        into = c(
            "condition",
            "treatment",
            "immigration",
            "switching",
            "rep"
        ),
        sep = "_",
        remove = FALSE
    )

# Calculate mean and SD for each treatment
octave_summary <- octave_distr_df %>%
    group_by(switching, treatment, Octave) %>%
    summarise(
        Mean_Abundance = mean(Abundance),
        SD_Abundance = sd(Abundance),
        SE_Abundance = sd(Abundance) / sqrt(n()),
        .groups = "drop"
    ) %>%
    mutate(
        Abundance_Range = sapply(Octave, function(n) {
            if (n == 1) {
                "1"
            } else {
                paste0(2^(n-1), "-", 2^n - 1)
            }
        })
    )


# Set factor ordering
octave_summary$switching <- factor(
    octave_summary$switching,
    levels = c("Random", "Intermediate", "Strong")
)

octave_summary$treatment <- factor(
    octave_summary$treatment,
    levels = c("Control", "Intermediate", "High")
)


## 11.5 Plotting average octaves

panel_sad <- ggplot(
    octave_summary,
    aes(
        x = factor(
            Abundance_Range,
            levels = unique(Abundance_Range)
        ),
        y = Mean_Abundance,
        fill = treatment
    )
) +

    ## Bar plot

    geom_col(
        position = position_dodge(width = 0.8),
        width = 0.7
    ) +

    ## Error bars showing standard deviation

    geom_errorbar(
        aes(
            ymin = pmax(0, Mean_Abundance - SD_Abundance),
            ymax = Mean_Abundance + SD_Abundance
        ),
        position = position_dodge(width = 0.8),
        width = 0.2
    ) +

    ## Colours

    scale_fill_manual(
        values = c(
            "Control" = "grey60",
            "Intermediate" = "orange",
            "High" = "red"
        )
    ) +

    scale_y_continuous(
        expand = expansion(mult = c(0, 0.05))
    ) +

    ## Three panels for switching strength

    facet_wrap(
        ~ switching,
        nrow = 1
    ) +

    ## Labels

    labs(
        x = "Species abundance (individuals)",
        y = "Mean number of species",
        title = "Species abundance distributions at dynamic equilibrium",
        fill = "Predation treatment"
    ) +

    theme_classic(base_size = 12) +

    theme(
        axis.text.x = element_text(
            margin = margin(t = 5)
        ),
        axis.text.y = element_text(
            margin = margin(r = 5)
        ),
        plot.title = element_text(
            face = "bold",
            size = 12
        ),
        axis.title = element_text(size = 12),
        axis.text = element_text(size = 12),
        legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        panel.grid = element_blank()
    )

print(panel_sad)

#########################################################
#### 12. Hill numbers ####
#######################################################

## 12. 1 Creating a function that calculates Hill numbers
community_to_hill_numbers <- function(community) {

    # Count individuals per species
    abundance <- as.numeric(table(community))

    # Total number of individuals
    N <- sum(abundance)

    # Relative abundances
    p <- abundance / N

    # Hill number q = 0: Species richness
    D0 <- length(abundance)

    # Hill number q = 1: Exponential Shannon
    H <- -sum(p * log(p))
    D1 <- exp(H)

    # Hill number q = 2: Inverse Simpson
    D2 <- 1 / sum(p^2)

    return(c(
        q0 = D0,
        q1 = D1,
        q2 = D2
    ))
}

## 12.2 Calculating Hill numbers for each simulation after burn-in

hill_results <- list()

for (simulation in names(community_results)) {

    # Extract simulation information
    sim_info <- strsplit(simulation, "_")[[1]]

    condition <- sim_info[1]
    treatment <- sim_info[2]
    immigration <- sim_info[3]
    switching <- sim_info[4]
    rep <- sim_info[5]

    # Find maximum burn-in for this switching strength
    burn_in <- switching_burnin$Max_burnin[
        switching_burnin$switching == switching
    ]

    # Determine sampling duration
    sampling_duration <- LT - burn_in

    # Extract communities after burn-in
    sampled_communities <- community_results[[simulation]][
        (burn_in + 2):(LT + 1)
    ]

    # Calculate Hill numbers for each generation
    for (i in seq_along(sampled_communities)) {

        hill_values <- community_to_hill_numbers(
            sampled_communities[[i]]
        )

        hill_results[[length(hill_results) + 1]] <- data.frame(

            simulation = simulation,
            condition = condition,
            treatment = treatment,
            immigration = immigration,
            switching = switching,
            rep = rep,
            generation = burn_in + i,

            q0 = hill_values["q0"],
            q1 = hill_values["q1"],
            q2 = hill_values["q2"]
        )
    }
}

# Combine results
hill_df <- bind_rows(hill_results)

## 12.3 Summarising Hill numbers
hill_summary <- hill_df %>%

    group_by(switching, treatment) %>%

    summarise(

        Mean_q0 = mean(q0),
        SD_q0 = sd(q0),

        Mean_q1 = mean(q1),
        SD_q1 = sd(q1),

        Mean_q2 = mean(q2),
        SD_q2 = sd(q2),

        .groups = "drop"
    )


## 12.4 Creating a Hill numbers summary table 

hill_table <- hill_summary %>%

    mutate(

        q0 = paste0(
            round(Mean_q0, 2), " ± ", round(SD_q0, 2)
        ),

        q1 = paste0(
            round(Mean_q1, 2), " ± ", round(SD_q1, 2)
        ),

        q2 = paste0(
            round(Mean_q2, 2), " ± ", round(SD_q2, 2)
        )

    ) %>%

    select(
        switching,
        treatment,
        q0,
        q1,
        q2
    ) %>%

    arrange(
        factor(switching,
               levels = c("Random", "Intermediate", "Strong")),
        factor(treatment,
               levels = c("Control", "Intermediate", "High"))
    )

print(hill_table)


## 12.5 Plotting the Hill numbers results 


hill_plot_df <- hill_summary %>%

    pivot_longer(
        cols = c(
            Mean_q0, Mean_q1, Mean_q2,
            SD_q0, SD_q1, SD_q2
        ),
        names_to = c(".value", "Hill_number"),
        names_pattern = "(Mean|SD)_q(\\d)"
    ) %>%

    mutate(

        Hill_number = factor(
            Hill_number,
            levels = c("0", "1", "2"),
            labels = c(
                "q = 0 (Species richness)",
                "q = 1 (Shannon)",
                "q = 2 (Simpson)"
            )
        ),

        switching = factor(
            switching,
            levels = c("Random", "Intermediate", "Strong")
        ),

        treatment = factor(
            treatment,
            levels = c("Control", "Intermediate", "High")
        )
    )


############################################################
#### 12.6 Creating the Hill numbers plot ###################
############################################################

panel_hill <- ggplot(

    hill_plot_df,

    aes(
        x = switching,
        y = Mean,
        fill = treatment
    )

) +

    # Bar plots
    geom_col(
        position = position_dodge(width = 0.8),
        width = 0.7
    ) +

    # Standard deviation error bars
    geom_errorbar(
        aes(
            ymin = pmax(0, Mean - SD),
            ymax = Mean + SD
        ),
        position = position_dodge(width = 0.8),
        width = 0.2
    ) +

    # Predation colours
    scale_fill_manual(
        values = c(
            "Control" = "grey60",
            "Intermediate" = "orange",
            "High" = "red"
        )
    ) +

    # Three panels, one for each Hill number
    facet_wrap(
        ~ Hill_number,
        nrow = 1,
        scales = "free_y"
    ) +

    scale_y_continuous(
        expand = expansion(mult = c(0, 0.05))
    ) +

    # Labels
    labs(
        x = "Prey-switching strength",
        y = "Effective number of species",
        fill = "Predation treatment",
        title = "Effects of predation and prey switching on Hill diversity"
    ) +

    theme_classic(base_size = 12) +

    theme(
        plot.title = element_text(face = "bold", size = 13),
        strip.text = element_text(face = "bold"),
        axis.title = element_text(size = 12),
        axis.text = element_text(size = 11),
        legend.position = "bottom",
        panel.grid = element_blank()
    )

print(panel_hill)
