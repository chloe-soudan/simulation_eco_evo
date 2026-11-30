# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part2.R
# Descr:
# November 2026

#############################
#### 0. Workspace set up ####
#############################

library(ggplot2)
library(tidyverse)
library(patchwork)


## Setting random seed for reproducibility
set.seed(123)


#############################
#### 1. Loading the data ####
#############################


## 1.1 Setting simulation parameters

# Community size (J)
J <- 100

# Time series duration (T)
T <- 200


# Speciation rate (nu)
nu <- 0.1

# Burn-in period (burn_in)
burn_in <- 100

# Sampling duration (sampling_duration) after burn-in period
sampling_duration <- 200    

## 1.2 Checking parameter values

stopifnot(J >= 2)
stopifnot(T >= 1)
stopifnot(nu >= 0 & nu <= 1)
stopifnot(burn_in >= 0)
stopifnot(sampling_duration >= 1)

## 1.3 Defining intial conditions for the community

# Initial condition 1: maximum initial species richness 
# (vector of 100 integers, starting 1 and ending at 100)
max_rich_comm <- 1:J

# Initial condition 2: minimum initial species richness
# (vector of 100 identical integers)
min_rich_comm <- rep(2, J)
# note: here species ID is 2


############################################################
#### 2. Neutral community simulation for one generation ####
#############################################################

## 2.1  sim_one_generation() function
# Descr: Function that simulates neutral community for one generation
sim_one_generation <- function(community, nu) {

  n <- length(community)

  # Determning the number of steps
  steps <- round(n/2)

  # Repeat the turnover process of one generation (n/2 steps)
  for (i in seq_len(steps)) {

    # Randomly select the individual that will die
    dead <- sample(1:n, 1)

    # Determining species ID of dead individual
    dead_species <- community[dead]

    # Determining parent of the replacement
    parent <- sample(setdiff(1:n, dead), 1)

    # Determining whether speciation occurs
    if (runif(1) < nu) { # if speciation occurs, 

        # create a new species ID
        offspring <- max(community) +1

    } else { #if speciation doesn't happen,

        offspring <- community[parent] # offspring gets the same species ID has parent
    }

    # Replacing the dead individual with offspring 
    community[dead] <- offspring
  }

return(community)
}

## 2.2 Testing the function
## Testing the function 

# On max_rich_comm
new_max_rich_comm <- sim_one_generation(max_rich_comm, 0.1)
new_max_rich_comm

# Checking if each death was followed by a replacement
length(new_max_rich_comm) 
# note: length of 100 (same as initial length), meaning that each death was followed by a replacement
# some species ID

# Checking if speciation occured
new_species <- setdiff(unique(new_max_rich_comm), unique(max_rich_comm))
new_species
# note: species IDs 101, 103, 104, and 105 were present in the new generaiton.
# speciation of species ID 102 probably occured during the x/2 time steps but the species must have gone extinct already 


##################################################################################################
## 3. Simulating changes in species richness over T generations under different initial conditions 
###################################################################################################

## 3.1 Making a list of the initial conditions
# so that the list can loop through them 
initial_conditions <- list(max_rich_comm = max_rich_comm,
                          min_rich_comm = min_rich_comm)


## 3.2 Creating an empty list to store the simulation results in 
richness_results <- list()

## 3.3 Creating a loop to iterate over each initial condition for T generations
# Iterarting over each initial condition
for (condition in names(initial_conditions)) {

    # Select the initial community
    community <- initial_conditions[[condition]]
    
    # Store initial species richness
    
    richness <- numeric(T + 1) # creating empty numeric vector that will store species richness for each generation
    richness[1] <- length(unique(community))

    # Simulate for the amount of generations set in the duration object
    for (i in 1:T) {
        
        community <- sim_one_generation(community, nu)

        richness[i +1] <- length(unique(community))
    }

    # Storing the results
    richness_results[[condition]] <- richness
}

##  3.4 Inspecting the results
richness_results$max_rich_comm
richness_results$min_rich_comm

## 3.5 Testing the loop

# Test 1: initial species richness 

richness_results$max_rich_comm[1] 
# expect 100, as there are 100 different species in the initial condition
# output: [1] 100, as expected

richness_results$min_rich_comm[1] 
# expect 1, as there is
# output: [1] 1, as expected

# Test 2: results length
length(richness_results$max_rich_comm)
# expect 201, as the duration is set to 200 and we are storing the initial richness as well
# output: [1] 201, as expected

length(richness_results$min_rich_comm)
# expect 201, as the duration is set to 200 and we are storing the initial richness as well
# output: [1] 201, as expected

#######################################################
### 4. Plotting species richness simulation results
#######################################################

## 4.1 Converting the results into a data frame for plotting
richness_df <- data.frame(
  Generation = 0:T,
  Max_Richness = richness_results$max_rich_comm,
  Min_Richness = richness_results$min_rich_comm
)

## 4.2 Converting the data frame to long format for ggplot
richness_long <- richness_df %>%
  pivot_longer(cols = c(Max_Richness, Min_Richness),
               names_to = "Initial_Condition",
               values_to = "Species_Richness")  

## 4.3 Plotting the results
ggplot (richness_long, aes(x = Generation, y = Species_Richness, color = Initial_Condition)) +
  geom_line(size = 1) +
  labs(title = "Species Richness Over Generations",
       x = "Generation",
       y = "Species Richness") +
  theme_minimal() +
  scale_color_manual(values = c("Max_Richness" = "blue", "Min_Richness" = "red"),
                     labels = c("Maximum Initial Richness", "Minimum Initial Richness")) +
  theme(legend.title = element_blank() )

##############################################################
### 5. Turning community vector into species abundance octaves
###############################################################

## 5.1 community_to_octave() function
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

## 5.2 Testing the function

# Test1: only one species

community <- rep(1,10)
community_to_octave(community)

# expect to have 0 for each octave except for fourth octave as abundance of the species is 10
# which falls between 2^3 and 2^4 (between 2^n-1 and 2^n)
# output:  [1] 0 0 0 1 0, as expected 

# Test2: 10 different species
community <- 1:10
community_to_octave(community)

# expect to have 10 for first octave and nothing for the others as abundance of each species (there are 10 of them) 
# is 1, which falls within the first octave
# output: [1] 10,  as expected

# Test3: checking number of species with random community 
community <- sample(1:20, 100, replace = TRUE)

octaves <- community_to_octave(community)

sum(octaves)
length(unique(community))
# expect to have both be the same length (20), as they both represent 
# species richness (each species falls within one octave)
# output: [1] 20, as expected


#######################################
#### 6. Calculating burn-in period ####
#######################################

## 6.1 Setting the generation group size for calculating mean richness and fluctuations
generation_group <- 20

## 6.2 Creating a function for calculating mean richness and fluctuations in generation groups
calculate_richness_stats <- function(richness, generation_group) {

    # Creating generation numbers
    generations <- 0:(length(richness) - 1)

    # Assigning each generation to a group
    group <- ceiling((generations + 1) / generation_group)

    # Creating a data frame to store the results
    stats_df <- data.frame(
        Generations = generations,
        Richness = richness,
        Group = group
    )

    # Calculating mean richness and fluctuations for each group
    stats <- stats_df %>%
        group_by(Group) %>% #grouping by generation groups
        summarise(
            Start_generation = min(Generations),
            End_generation = max(Generations),
            Mean_Richness = mean(Richness),
            SD_Richness = sd(Richness), # calculating standard deviation of richness within each group
            CV_percent = (sd(Richness) / mean(Richness)) * 100, # calculating coefficient of variation (CV) as a percentage
            .groups = "drop" 
        )

    return(stats)
}
## 6.3 Running the function on both initial conditions

richness_stats <- list() # creating an empty list to store the results

# Loop to iterate over each initial condition and calculate the richness stats
for (condition in names(richness_results)) {

    richness_stats[[condition]] <- calculate_richness_stats(
        richness_results[[condition]],
        generation_group
    )

}

## 6.4 Inspecting the results

richness_stats$max_rich_comm
# note: CV_percent starts very high, steeply drops and already stabilises for the second group (CV percent around 10%)
richness_stats$min_rich_comm
# note: CV_percent starts very high, steeply drops  for the second group and then stabilises for the third group (CV percent around 15%)


##  6.5 Calculating percentage change in mean richness between groups

richness_stability <- list()

for (condition in names(richness_stats)) {

    richness_stability[[condition]] <- richness_stats[[condition]] %>%
        mutate(
            Percentage_change = abs(
                (Mean_Richness - lag(Mean_Richness)) /
                lag(Mean_Richness)
            ) * 100
        )
}

##  6.6 Inspecting the results
View(richness_stability$max_rich_comm)
View(richness_stability$min_rich_comm)

# note: for both results, the percentage change in mean richness between groups is very high for the first group (as expected) 
# and then drops steeply and stabilisises for the second group and stabilises 


################################################################################
#### 7.Average species abundance distribtution (SAD) at dynamic equilibrium ####
################################################################################

## 7.1 average_octaves() function
# Descr: Function that takes a community vector and calculates the average
# SAD over a specified number (sampling_duration) of generations after a burn-in period

average_octaves <- function(community, burn_in, sampling_duration, nu) {

    ## Burn-in period (no return of octaves)
    for (i in 1:burn_in) {
        community <- sim_one_generation(community, nu)
    } # no return 

    ## Store octaves for T generations after burn-in period
    octave_results <- vector("list", sampling_duration)

    ## Simulation for T generations after burn-in period
    for (i in 1:sampling_duration) {

        community <- sim_one_generation(community, nu)
        octave_results[[i]] <- community_to_octave(community)
    } 

    ## Determining the maximum number of octaves across all generations
    max_octaves <- max(lengths(octave_results))

    ## Creating a matrix to store the octave distribution for each generation
    octave_matrix <- matrix(
        0,
        nrow = sampling_duration,
        ncol = max_octaves)

    ## Store octave distributions in the matrix 
    
    for (i in 1:sampling_duration) {
        octave_matrix[i, seq_along(octave_results[[i]])] <- octave_results[[i]]
    }

    ## Calculating the mean octave distribution across generations
    mean_octaves <- colMeans(octave_matrix)

    ## Calculating the standard deviation of octave distribution across generations
    sd_octaves <- apply(octave_matrix, 2, sd)

    ## Sabing results into a dataframe
    octave_distr_results <- data.frame(
        Octave = 1:max_octaves,
        Mean_Abundance = mean_octaves,
        SD_Abundance = sd_octaves  
    )
    return (octave_distr_results)

}

## 7.2 Testing the function 

# XXX

## 7.3 Looping through initial conditions to calculate average species abundance distribution at dynamic equilibrium
octave_results <- list()

for (condition in names(initial_conditions)) {

    community <- initial_conditions[[condition]]

    octave_distr_results <- average_octaves(community, burn_in, sampling_duration, nu)

    # Saving the results into a list
    octave_results[[condition]] <- octave_distr_results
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
panelb <- ggplot(octave_distr_df,
 aes(x = factor(Octave), y = Mean_Abundance, color = Initial_Condition)) +
 
 ## Bar plot
    geom_col(
        position = position_dodge(width = 0.8),
        width = 0.7
    ) +

    ## Error bars showing standard deviation
    geom_errorbar(
        aes(
            ymin = Mean_Abundance - SD_Abundance,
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

    ## Labels
    labs(
        title = "(b) Average species abundance distribution",
        x = "Abundance octave",
        y = "Mean number of species",
        fill = "Initial condition"
    ) +

    theme_classic() +

    theme(
        plot.title = element_text(face = "bold"),
        legend.position = "bottom"
    )

panelb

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

## 9.2 Two-panel figure 

# Figure caption

figure_caption <- stringr::str_wrap(
    paste("Figure 2. Neutral model simulation of species richness dynamics and average species abundance distribution under different initial conditions.",
  "(A) Plot showing the species richness (y-axis) over 200 generations (x-axis) for communities with maximum (blue) and minimum (red) initial species richness,",
   "(B) Bar plot showing the average species abundance distribution (SAD) at dynamic equilibrium under both initial conditions. Abundance octaves represent species abundance classes (x-axis), while the y-axis represents the mean number of species per octave. Error bars represent ±1 standard deviation across the 200 sampled generations following a burn=in period. Both simulations had a community size of J = 100 and a speciation rate of nu = 0.1.")”

    width = 120
)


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
                size = 11,
                hjust = 0.5,
                face = "italic",
                margin = margin(b = 10)
            ),

            plot.caption = element_text(
                size = 10.5,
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

