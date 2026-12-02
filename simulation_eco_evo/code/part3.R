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


## Model parameters

# Intrinsic growth rate of prey
r <- 4.91

# Attack rate of predators on prey
a <- 0.753

# Conversion efficiency of prey into predator offspring
b <- 0.0022

# Mortality rate of predators
m <- 0.089

# from 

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
J <- N_eq
# (predator) community size (P)
P <- P_eq

# Predation mortality rate 
predation_rate <- a * P

# Time interval per replacement event
dt <- 2/J  

# Predation probability
predation_probability <- 1 - exp(-predation_rate* dt)

print(predation_probability)

