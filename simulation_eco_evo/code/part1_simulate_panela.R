# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part1_simulate_panela.R
# Descr: deterministic and stochastic simulation for panel A
# Course: Scientific computing and simulation for ecology and evolution


#############################
#### 0. Workspace set up ####

library(ggplot2)

# Checking the working directory
getwd()

# Cleaning the workspace
rm(list=ls())

# Turning of the graphics
graphics.off()

# Sourcing the demohraphic.r script to be able to use its functions
source("code/demographic.R")

#############################
#### 1. Loading the data ####

## Growth Matrix 
growth_matrix <- matrix(c(0.1, 0.0, 0.0, 0.0,
                          0.5, 0.4, 0.0, 0.0,
                          0.0, 0.4, 0.7, 0.0,
                          0.0, 0.0, 0.25, 0.4),
                        nrow = 4, ncol = 4, byrow = T)

## Reproduction matrix
reproduction_matrix <- matrix(c(0.0, 0.0, 0.0, 2.6,
                                0.0, 0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0, 0.0),
                              nrow = 4, ncol = 4, byrow = T)

## Projection matrix
projection_matrix = reproduction_matrix + growth_matrix

## Cltuch distribution
clutch_distribution <- c(0.06,0.08,0.13,0.15,0.16,0.18,0.15,0.06,0.03)

#####################################
#### 2. Initial population sizes ####
initial_pop_sizes <- c(10,100) #setting the four adult pop sizes we want to investigate

####################################
#### 3. Deterministic modelling ####

det_results <- list()

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i) 
  det_results[[as.character(i)]] <- # assigning the results for each simulation
      deterministic_simulation(state, projection_matrix,24) # running the simulation for 120 time steps
  }

#################################
#### 4. Stochastic modelling ####
stoch_results <- list() 

for (i in initial_pop_sizes) { # looping through each adult pop size
  state <- c(0,0,0,i)
  stoch_results[[as.character(i)]]<- list() 
  
  for (j in 1:5) {
  stoch_results[[as.character(i)]][[j]] <- # assigning the results for each simulation
    stochastic_simulation(state, growth_matrix,reproduction_matrix,
                             clutch_distribution,24) # running the simulation for 120 time steps
  }
}

###############################
#### 5. Saving the results ####

# Creating the data folder if it doesn't already exist
if (!dir.exists("data")) {
  dir.create("data")
}

# Saving the results to a .RDA file
save(det_results, stoch_results,
     file = "data/panelA_results.RDA")


#### 5. Plotting
p <- ggplot()

# Deterministic lines
p <- p +
  geom_line(
    aes(x = 0:24, y = log(det_results[["10"]]),
        colour = "10", linetype = "Deterministic"),
    linewidth = 1
  ) +
  geom_line(
    aes(x = 0:24, y = log(det_results[["100"]]),
        colour = "100", linetype = "Deterministic"),
    linewidth = 1
  )

# Stochastic lines
for (j in 1:5) {
  
  p <- p +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop10 = log(stoch_results[["10"]][[j]])
      ),
      aes(x = Time, y = Pop10,
          colour = "10", linetype = "Stochastic"),
      alpha = 0.3
    ) +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop100 = log(stoch_results[["100"]][[j]])
      ),
      aes(x = Time, y = Pop100,
          colour = "100", linetype = "Stochastic"),
      alpha = 0.3
    )
}

# Legends and formatting
p +
  scale_colour_manual(
    name = "Initial adult population size",
    values = c("10" = "blue", "100" = "red")
  ) +
  scale_linetype_manual(
    name = "Model type",
    values = c(
      "Deterministic" = "solid",
      "Stochastic" = "dashed"
    )
  ) +
  labs(
    x = "Time steps",
    y = "Population size (log scale)",
    title = "XXX"
  ) +
  theme_classic() +
  theme(legend.position = "right")
