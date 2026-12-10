# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part2.R
# Descr:
# November 2026

#############################
#### 0. Workspace set up ####
#############################
rm(list = ls())

library(ggplot2)
library(tidyverse)
library(patchwork)


## Setting random seed for reproducibility
set.seed(123)

#############################
#### 1. Loading the data ####
#############################


## 1.1 Setting simulation parameters
# only accept parameters if they haven't been supplied (for running the script from testPart2.R)

# Speciation rate (nu)
nu <- 0.1

# Community size (J)
J <- 100

# Sampling duration for time series  (T)
T <- 200

# Total sampling duration (long-term simulation)    
LT <- 22000


## 1.2 Defining intial conditions for the community

# Initial condition 1: maximum initial species richness 
# (vector of 100 integers, starting 1 and ending at 100)
max_rich_comm <- 1:J

# Initial condition 2: minimum initial species richness
# (vector of 100 identical integers)
min_rich_comm <- rep(2, J)
# note: here species ID is 2

## 1.3 Assigning ancestral IDs to each individual in the community
ancestral_id <- 1:J


############################################################
#### 2. Neutral community simulation for one generation ####
#############################################################

## sim_one_generation() function
# Descr: Function that simulates neutral community for one generation
sim_one_generation <- function(community, ancestral_id, nu) {

    n <- length(community)

    # Determining the number of steps
    steps <- round(n / 2)

    # Repeat the turnover process of one generation (n/2 steps)
    for (i in seq_len(steps)) {

        # Randomly select the individual that will die
        dead <- sample(1:n, 1)

        # Determine species ID of dead individual
        dead_species <- community[dead]

        # Determine parent of the replacement
        parent <- sample(setdiff(1:n, dead), 1)

        # Determine whether speciation occurs
        if (runif(1) < nu) {

            # If speciation occurs, create a new species ID
            offspring <- max(community) + 1

        } else {

            # If speciation does not occur, offspring inherits parent's species ID
            offspring <- community[parent]
        }

        # Replace the dead individual with offspring
        community[dead] <- offspring

        # Offspring inherits ancestral ID from parent
        ancestral_id[dead] <- ancestral_id[parent]
    }

    return(list(
        community = community,
        ancestral_id = ancestral_id
    ))
}

## Trace a full community sample backward until one ancestral lineage remains.
simulate_coalescent_burnin <- function(
    population_size,
    steps_per_generation,
    max_generations
) {
    if (population_size < 1 ||
        steps_per_generation < 1 ||
        max_generations < 1) {
        stop(
            "Population size, steps per generation, and maximum generations ",
            "must be positive."
        )
    }

    if (population_size == 1) {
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
            population_size - 1,
            steps_per_generation,
            replace = TRUE
        )
        parent_slots[] <- parent_slots + (parent_slots >= dead_slots)

        for (event in seq.int(steps_per_generation, 1)) {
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

        if (sum(lineage_at_slot) == 1) {
            return(as.integer(generation))
        }
    }

    NA_integer_
}

############################################################
############################################################
#### 3. Simulating richness and tracking ancestry ##########
############################################################

## 3.1 Making a list with the two initial conditions
initial_conditions <- list(
    max_rich_comm = max_rich_comm,
    min_rich_comm = min_rich_comm
)

## 3.2 Creating empty lists to store simulation results
richness_results <- list()
ancestry_results <- list()
mrca_results <- list()
community_results <- list()

## 3.3 Run simulation for each initial condition

for (condition in names(initial_conditions)) {

    community <- initial_conditions[[condition]]

    # Estimate this simulation's burn-in independently using its coalescent.
    mrca_generation <- simulate_coalescent_burnin(
        population_size = length(community),
        steps_per_generation = round(length(community) / 2),
        max_generations = LT
    )

    if (is.na(mrca_generation)) {
        stop(
            "Coalescent MRCA was not reached within LT generations for ",
            condition,
            "."
        )
    }

    # Assign unique ancestral IDs
    ancestral_id <- 1:J

    # Store results
    richness <- numeric(LT + 1)
    lineages <- numeric(LT + 1)

    # Store community composition at every generation
    communities <- vector("list", LT + 1)

    richness[1] <- length(unique(community))
    lineages[1] <- length(unique(ancestral_id))

    communities[[1]] <- community

    for (i in 1:LT) {

        results <- sim_one_generation(
            community,
            ancestral_id,
            nu
        )

        community <- results$community
        ancestral_id <- results$ancestral_id

        # Record species richness
        richness[i + 1] <- length(unique(community))

        # Record ancestral lineages
        lineages[i + 1] <- length(unique(ancestral_id))

        # Save community composition
        communities[[i + 1]] <- community
    }

    # Save results
    richness_results[[condition]] <- richness
    ancestry_results[[condition]] <- lineages
    mrca_results[[condition]] <- mrca_generation
    community_results[[condition]] <- communities
}


## 3.4 Saving the results for the first 200 generations (T = 200) for Panel A 
richness_results_200 <- lapply(
    richness_results,
    function(x) x[1:(T+ 1)]
)


#######################################################
### 4. Plotting species richness simulation results
#######################################################

## 4.1 Converting the results into a data frame for plotting
richness_df <- data.frame(
  Generation = 0:T,
  Max_Richness = richness_results_200$max_rich_comm,
  Min_Richness = richness_results_200$min_rich_comm
)

## 4.2 Converting the data frame to long format for ggplot
richness_long <- richness_df %>%
  pivot_longer(cols = c(Max_Richness, Min_Richness),
               names_to = "Initial_Condition",
               values_to = "Species_Richness")  

## 4.3 Plotting the results
panela <- ggplot(
    richness_long,
    aes(
        x = Generation,
        y = Species_Richness,
        colour = Initial_Condition)) +

    geom_line(linewidth = 1) +

    scale_colour_manual(
        values = c(
            "Max_Richness" = "blue",
            "Min_Richness" = "red"
        ),
        labels = c(
            "Max_Richness" = "Maximum initial richness",
            "Min_Richness" = "Minimum initial richness")
    ) +

    scale_x_continuous(
    expand = expansion(mult = 0, add = 0)
    ) +

    scale_y_continuous(
    limits = c(0, max(richness_long$Species_Richness)),
    expand = c(0, 0) 
    ) +

    labs(
        x = "Generation",
        y = "Species richness",
        title = "A. Time series of species richness under different initial conditions") + 
    theme_classic(base_size = 12) +
    theme(
    plot.title = element_text(face = "bold", size = 12),
    axis.title = element_text(size = 12),
    axis.text = element_text(size = 12),
    plot.margin = margin(t =5, r =15, b =5, l =5),

    ## Legend inside graph
    legend.position = c(0.25, 0.90),
    legend.direction = "vertical",
    legend.title = element_blank(),
    ## Axis ticks and text
    axis.text.x = element_text(margin = margin(t = 5)),
    axis.text.y = element_text(margin = margin(r = 5)),
    ## Increasing legend size
    legend.text = element_text(size = 10.5),
    legend.key.height = unit(0.5, "cm"),
    legend.key.width = unit(0.8, "cm"),
    legend.spacing.y = unit(2, "pt"),

    legend.background = element_rect(
        fill = "white",
        colour = NA
    ),
    legend.key = element_blank(),

    panel.grid = element_blank()
)

print(panela)

##############################################################
### 5. Turning community vector into species abundance octaves
###############################################################

## community_to_octave() function
# Descr:  Function that takes community vector and transforms it to species abundance octave vector
community_to_octave <- function(community) {

  # Counting how many individuals there are for each species ID
  abundance <- as.numeric(table(community))


  # Determining the number of octaves
  max_octave <- floor(log2(max(abundance))) + 1

  # Creating an empty vector to store the octave counts
  octaves <- numeric(max_octave)

  # Calculating the number of species in each octave

  for (n in 1:max_octave) {

    # Count the amount of species whose abundance falls within the octave rANGE
    octaves[n] <- sum(abundance >= 2^(n-1) & abundance < 2^n)
  }

  # Return the octave vector
  return(octaves)
}


################################################################################
#### 6. Determining burn-in period MRCA results #####################
##################################################################

## 6.1 Record each simulation's independently estimated coalescent burn-in
mrca_summary <- data.frame(
    Initial_Condition = names(mrca_results),
    MRCA_generation = unname(unlist(mrca_results))
)
mrca_summary

if (anyNA(mrca_summary$MRCA_generation)) {
    stop("A coalescent MRCA was not reached for every simulation.")
}

# Use the longest coalescent burn-in across conditions for all downstream
# sampling, matching the original Part 2 approach.
burn_in <- max(mrca_summary$MRCA_generation)
cat("Shared burn-in (maximum across conditions):", burn_in, "generations\n")


################################################################################
#### 7.Average species abundance distribtution (SAD) at dynamic equilibrium ####
################################################################################

## 7.1 average_octaves() function
# Descr: Function that takes a community vector and calculates the average
# SAD over a specified number (sampling_duration) of generations after a burn-in period

sampling_duration <- LT - burn_in

average_octaves <- function(communities, burn_in, sampling_duration) {

    ## Extract saved communities after burn-in
    sampled_communities <- communities[
        (burn_in + 2):(burn_in + sampling_duration + 1)
    ]

    ## Convert each community into abundance octaves
    octave_results <- lapply(
        sampled_communities,
        community_to_octave
    )

    ## Determine maximum number of octaves
    max_octaves <- max(lengths(octave_results))

    ## Create matrix to store octave distributions
    octave_matrix <- matrix(
        0,
        nrow = sampling_duration,
        ncol = max_octaves
    )

    ## Store octave distributions
    for (i in 1:sampling_duration) {

        octave_matrix[i, seq_along(octave_results[[i]])] <-
            octave_results[[i]]
    }

    ## Calculate mean abundance
    mean_octaves <- colMeans(octave_matrix)

    ## Calculate standard deviation
    sd_octaves <- apply(octave_matrix, 2, sd)

    ## Save results in dataframe
    octave_distr_results <- data.frame(
    Octave = 1:max_octaves,
    Abundance_Range = sapply(1:max_octaves, function(n) {
        if (n == 1) {
            "1"
        } else {
            paste0(2^(n-1), "-", 2^n - 1)
        }
    }),
    Mean_Abundance = mean_octaves,
    SD_Abundance = sd_octaves
)

    return(octave_distr_results)
}



## 7.2 Looping through initial conditions to calculate average species abundance distribution at dynamic equilibrium
octave_results <- list()

for (condition in names(initial_conditions)) {

    octave_results[[condition]] <- average_octaves(
        communities = community_results[[condition]],
        burn_in = burn_in,
        sampling_duration = sampling_duration
    )
}

################################################
#### 8. Plotting SAD at dynamic equilibrium ####
################################################

## 8.1 Combining the results into a single data frame for plotting
octave_distr_df <- bind_rows(
    lapply(names(octave_results), function(condition) {
        octave_results[[condition]] %>%
            mutate(Initial_Condition = condition)                   
    }))


## 8.2 Plotting the results 

panelb <- ggplot(
    octave_distr_df,
    aes(
    x = factor(
    Abundance_Range,
    levels = unique(Abundance_Range)
    ),
    y = Mean_Abundance,
    fill = Initial_Condition)) +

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
            "max_rich_comm" = "blue",
            "min_rich_comm" = "red"
        ),
        labels = c(
            "max_rich_comm" = "Maximum initial richness",
            "min_rich_comm" = "Minimum initial richness"
        )
    ) +
    scale_y_continuous(
    expand = expansion(mult = c(0, 0.05))
    ) +


    ## Labels

    labs(
        x = "Species abundance (individuals)",
        y = "Mean number of species",
        title = "B. Average species abundance distribution under different initial conditions"
    ) +

    guides(fill = "none") + # suppressing the legend so that I can have one legend for the final plot 
    theme_classic(base_size = 12) +

    theme(
        axis.text.x = element_text(margin = margin(t = 5)),
        axis.text.y = element_text(margin = margin(r = 5)),
        plot.title = element_text(face = "bold", size = 12),
        axis.title = element_text(size = 12),
        axis.text = element_text(size = 12),
        legend.position = "bottom",
        panel.grid = element_blank()
    )

print(panelb)

#############################################
#### 9. Plot of the two panels together #####
##############################################

## 9.1 Panel A
panela <- ggplot(
    richness_long,
    aes(
        x = Generation,
        y = Species_Richness,
        colour = Initial_Condition)) +

    geom_line(linewidth = 1) +

    scale_colour_manual(
        values = c(
            "Max_Richness" = "blue",
            "Min_Richness" = "red"
        ),
        labels = c(
            "Max_Richness" = "Maximum initial richness",
            "Min_Richness" = "Minimum initial richness")
    ) +

    scale_x_continuous(
    expand = expansion(mult = 0, add = 0)
    ) +

    scale_y_continuous(
    limits = c(0, max(richness_long$Species_Richness)),
    expand = c(0, 0) 
    ) +

    labs(
        x = "Generation",
        y = "Species richness",
        title = "A. Time series of species richness under different initial conditions") + 
    theme_classic(base_size = 12) +
    theme(
    plot.title = element_text(face = "bold", size = 12),
    axis.title = element_text(size = 12),
    axis.text = element_text(size = 12),
    plot.margin = margin(t =5, r =15, b =5, l =5),

    ## Legend inside graph
    legend.position = c(0.25, 0.90),
    legend.direction = "vertical",
    legend.title = element_blank(),
    ## Axis ticks and text
    axis.text.x = element_text(margin = margin(t = 5)),
    axis.text.y = element_text(margin = margin(r = 5)),
    ## Increasing legend size
    legend.text = element_text(size = 10.5),
    legend.key.height = unit(0.5, "cm"),
    legend.key.width = unit(0.8, "cm"),
    legend.spacing.y = unit(2, "pt"),

    legend.background = element_rect(
        fill = "white",
        colour = NA
    ),
    legend.key = element_blank(),

    panel.grid = element_blank()
)

print(panela)

## 9.2  Panel B 

panelb <- ggplot(
    octave_distr_df,
    aes(
    x = factor(Octave),
    y = Mean_Abundance,
    fill = Initial_Condition)) +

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
            "max_rich_comm" = "blue",
            "min_rich_comm" = "red"
        ),
        labels = c(
            "max_rich_comm" = "Maximum initial richness",
            "min_rich_comm" = "Minimum initial richness"
        )
    ) +
    scale_y_continuous(
    expand = expansion(mult = c(0, 0.05))
    ) +


    ## Labels

    labs(
        x = "Abundance octave",
        y = "Mean number of species",
        title = "B. Average species abundance distribution under different initial conditions",
        fill = NULL
    ) +

    guides(fill = "none") + # suppressing the legend so that I can have one legend for the final plot 
    theme_classic(base_size = 12) +

    theme(
        axis.text.x = element_text(margin = margin(t = 5)),
        axis.text.y = element_text(margin = margin(r = 5)),
        plot.title = element_text(face = "bold", size = 12),
        axis.title = element_text(size = 12),
        axis.text = element_text(size = 12),
        legend.position = "bottom",
        panel.grid = element_blank()
    )

print(panelb)

## 9.3 Two-panel figure 

# Figure caption
figure_caption <- stringr::str_wrap(paste(
    "Figure 2. Neutral model simulation of species richness dynamics and average species abundance distribution under different initial conditions.",
    "(A) Species richness over 200 generations for communities with maximum (blue) and minimum (red) initial species richness.",
    "(B) Average species abundance distribution (SAD) at dynamic equilibrium under both initial conditions. Abundance octaves represent species abundance classes, with the y-axis showing the mean number of species per octave.",
    "Error bars represent ±1 standard deviation across sampled generations following the burn-in period.",
    "Both simulations had a community size of J = 100 and a speciation rate of nu = 0.1."
), width = 120)


# Combining panels and adding caption
parameter_text <- paste0(
    "Community size: J = ", J,
    "     Speciation rate: nu= ", nu
)

final_figure <- (panela / panelb) +

    plot_layout(
        heights = c(1, 1),
        guides = "collect"
    ) +

    plot_annotation(
        subtitle = parameter_text,
        caption = figure_caption,

        theme = theme(
            plot.subtitle = element_text(
                size = 12,
                hjust = 0.5,
                face = "italic",
                margin = margin(b = 10)
            ),

            plot.caption = element_text(
                size = 12,
                hjust = 0,
                lineheight = 1.2,
                margin = margin(t = 15)
            ),

            plot.caption.position = "plot"
        )
    ) &

    theme(
        legend.position = "bottom",
        legend.direction = "horizontal",
        legend.box = "horizontal"
    )


# Displaying the final figure
dev.new(width = 8.27, height = 11.69)

print(final_figure)

#############################################
#### 10. Saving the final figure as PDF ######
#############################################

# Create results directory if it does not exist
if (!dir.exists("results")) {
    dir.create("results")
}

# Save figure as A4 PDF
ggsave(
    filename = "results/Figure_2_Neutral_Model.pdf",
    plot = final_figure,
    device = "pdf",
    width = 8.27,
    height = 11.69,
    units = "in",
    dpi = 300
)

# Display figure
print(final_figure)
