 
#### SIMULATION ECO EVO  #### Part 1 – Population dynamics and extinction probability
# Part 1 – Population dynamics and extinction probability

## Project overview

Part 1 investigates how demographic and environmental stochasticity affect population dynamics and extinction probability. It compares deterministic and stochastic population models using different initial population sizes.

The analysis consists of:

- **Panel A:** Population trajectories over 24 time steps under deterministic conditions, demographic stochasticity, and combined demographic and environmental stochasticity.
- **Panel B:** Probability of extinction within 120 time steps across four initial population sizes (3, 10, 30 and 100 adults), under demographic stochasticity and combined demographic and environmental stochasticity.

The simulations are performed in R, with high-performance computing (HPC) used to run the large number of stochastic simulations required for Panel B.

## Software and packages

The project requires:

- R (version 4.4.1 or later)
- `ggplot2`
- `dplyr`
- `patchwork`
- `stringr`

## Project structure

| Directory | Contents |
|---|---|
| `code/` | R scripts, model functions, testing script and HPC submission script |
| `data/` | Saved simulation results |
| `data/part1b_simulation_results/` | Results from the 20 HPC jobs |
| `results/` | Final figures and HPC output files |

## Scripts

All R scripts should be run from the project root directory.

| Script | Description | Input files | Output files | How to run |
|---|---|---|---|---|
| `demographic.R` | Contains functions for deterministic and demographic stochastic population simulations. | None (functions are sourced by other scripts). | None. | Sourced automatically by other scripts. |
| `environmental.R` | Contains functions for generating environmental variation, adjusting survival and recruitment probabilities, and simulating population dynamics with both demographic and environmental stochasticity. | None (functions are sourced by other scripts). | None. | Sourced automatically by other scripts. |
| `part1_test_environmental.R` | Tests the functions defined in `environmental.R`, including environmental variation generation, adjustments to growth and recruitment probabilities, and environmental stochastic population simulations. Checks that the functions produce valid outputs. | `demographic.R`, `environmental.R` | Test results printed in the R console. | `source("code/part1_test_environmental.R")` |
| `part1_simulate_panela.R` | Runs deterministic, demographic stochastic and combined demographic and environmental stochastic simulations over 24 time steps, for initial population sizes of 10 and 100 adults. Runs five stochastic simulations per population size and model type. | `demographic.R`, `environmental.R` | `data/part1a_simulation_results.RDA` | `source("code/part1_simulate_panela.R")` |
| `part1_simulate_panelb.R` | Runs 40 demographic stochastic and 40 combined demographic and environmental stochastic simulations for each of four initial population sizes (3, 10, 30 and 100 adults), over 120 time steps. Designed to run as an HPC job. | `demographic.R`, `environmental.R` | One `.RDA` file per HPC job. | Submitted through `part1_run_hpc.sh` on the HPC cluster. |
| `part1_run_hpc.sh` | Submits and manages the HPC simulations using a PBS job array consisting of 20 jobs. Each job runs `part1_simulate_panelb.R` with a different random seed. | `part1_simulate_panelb.R`, `demographic.R`, `environmental.R` | 20 simulation result files. | `qsub code/part1_run_hpc.sh` |
| `part1_plot.R` | Processes the simulation results, calculates extinction probabilities and their standard errors, generates both figure panels, combines them and saves the final figure. | `data/part1a_simulation_results.RDA`, 20 HPC result files in `data/part1b_simulation_results/` | `results/part1_plot.png` | `source("code/part1_plot.R")` |

## Input data

Population model parameters:

| Input | Description |
|---|---|
| Growth matrix | Describes survival and transitions between the four age/stage classes. |
| Reproduction matrix | Describes reproductive output, with reproduction occurring in the oldest age/stage class. |
| Clutch distribution | Probability distribution of clutch sizes. |
| Initial population sizes | 10 and 100 adults for Panel A; 3, 10, 30 and 100 adults for Panel B. |
| Environmental standard deviation | Set to 0.15 for simulations incorporating environmental stochasticity. |

Note: Model parameters are defined within the R scripts. No external input data files are required to run the initial simulations.

## Simulation workflow

1. Run `part1_test_environmental.R` to check that the environmental stochasticity functions work as expected.
2. Run `part1_simulate_panela.R` to generate the population trajectories for Panel A.
3. Submit `part1_run_hpc.sh` to the HPC cluster to run the stochastic simulations for Panel B.
4. Retrieve the 20 resulting `.RDA` files from the HPC cluster using SFTP and SSH.
5. Extract the simulation results into `data/part1b_simulation_results/`.
6. Run `part1_plot.R` from the project root to calculate extinction probabilities and generate the final two-panel figure.

## Retrieving HPC simulation results

The Panel B simulations were run on the HPC cluster using a PBS job array. Once all jobs had finished, the simulation results were retrieved and transferred to the local project directory using SFTP and SSH.

### 1. Retrieving HPC job output using SFTP

```bash
# Navigate to the HPC results directory
cd results

# Download the HPC job output file
get panelb.0142026.10
```

### 2. Compressing simulation results using SSH

```bash
# Compress all simulation result files into one archive
tar -czvf part1b_simulation_results.tar.gz part1b_simulation_results*.RDA
```

### 3. Downloading the compressed results using SFTP

```bash
# Navigate to the local project data directory
cd data

# Download the compressed archive from the HPC cluster
get part1b_simulation_results.tar.gz
```

*Note*: a similar workflow was used to retrieve .o files from the HPC cluster onto the local computer

## Results

The final figure is saved as:

`results/part1_plot.png`

The figure contains:

- **Panel A:** Population trajectories under deterministic conditions, demographic stochasticity, and combined demographic and environmental stochasticity.
- **Panel B:** Estimated extinction probabilities across initial population sizes, with error bars representing ±1 standard error based on 800 simulations per initial population size and model type.

# Part 3 – Effects of predation on community diversity

## Overview

Part 3 investigates how predation pressure and prey-switching strength affect species diversity in a neutral ecological community.

Predation is introduced as an additional source of mortality into the neutral model developed in Part 2. The simulations investigate three levels of predation pressure (Control, Intermediate and High) and three levels of prey-switching strength (Random, Intermediate and Strong).

Community diversity is assessed using Hill numbers:
- **q = 0:** Species richness.
- **q = 1:** Exponential Shannon diversity.
- **q = 2:** Inverse Simpson diversity.

## Scripts

| Script | Description |
|---|---|
| `part3_simulate_results.R` | Runs the simulations, including metacommunity generation, predation and immigration. Calculates burn-in and Hill diversity. |
| `part3_run_hpc.sh` | Submits the simulation jobs to the HPC cluster using a PBS job array. |
| `part3_plot.R` | Processes simulation results, calculates summary statistics, generates tables and plots Hill diversity across treatments. |

## Running the simulations

Submit the HPC job array using:

```bash
qsub part3_run_hpc.sh
```



In ssh
``` tar -cvf simulation_results_hpc.tar *simulation_results_hpc*
```
then connect to sftp 
cd to folder with results simulation_results

navigate t data in lcd data (local computer)
```
get simulation_results_hpc.tar
```

[cms26@login-b ~]$ ls *.o133311* | sort | head -3 > filelist.txt
[cms26@login-b ~]$ cat filelist.txt
predator_prey.o133311.1
predator_prey.o133311.10
predator_prey.o133311.100
[cms26@login-b ~]$ tar -cvf predator_prey_133311.tar -T filelist.txt
predator_prey.o133311.1
predator_prey.o133311.10
predator_prey.o133311.100
[cms26@login-b ~]$ tar -tf predator_prey_133311.tar | wc -l
3
## Results

Simulation results are saved as individual `.RData` files in `~/simulation_results/`.

The plotting script generates:
- Hill diversity summary statistics across treatments.
- Formatted diversity summary tables.
- A plot comparing Hill diversity across predation and prey-switching treatments.

## Requirements

- R version 4.4.1
- `tidyverse`
- `ggplot2`
- `patchwork`
- `dplyr`
- `scales`


## Part 1 

**Aims**: comparing stochastic and deterministic models 

**Tasks**:
- Run multiple stochastic simulations in parallel using HPC
- Figure of time series of the (log scaled) total population size comparing initial condition of 100 adult individuals (red lines) and 10 adult individuals (blue lines) with a deterministic version (solid line) and several example stochastic versions (dahsed line)
- probability of population extinction against initial population size under the stochastic model

## Diary entry 1: 18/11/2026 - 16:30

**Aims**

Running a deterministic and a stochastic model on a test data set to familiarise myself with the funtions function from demographic.r file. Here, I will use a small test data set that I generated myself (Step 1) to test and organise the code. 


**Step 1: Creating a test data set** 
- growth_matrix <- 5 by 5 matrix where sum of values in each column add up to 1 or less 

```r
growth_matrix <- matrix(c(
  0.4, 0.0, 0.0, 0.0, 0.0,
  0.2, 0.2, 0.2, 0.1, 0.1,
  0.1, 0.2, 0.2, 0.2, 0.1,
  0.1, 0.1, 0.2, 0.2, 0.1,
  0.1, 0.1, 0.1, 0.2, 0.1
), nrow = 5, byrow = TRUE)
```
- state <- 5 by 1 matrix with random values (between 1 and 100) representing the population size at each age/stage

```r
state<- matrix(
  sample(1:100, 5, replace = TRUE),
  nrow = 5,
  ncol = 1)
```
- reproduction_matrix <- 5 by 5 matrix where top right corner value indicates the average amount of offspring an adult at the oldest age/stage has

```r
reproduction_matrix <- matrix(c(
  0, 0, 0, 0, 5,
  0, 0, 0, 0, 0,
  0, 0, 0, 0, 0,
  0, 0, 0, 0, 0,
  0, 0, 0, 0, 0
), nrow = 5, byrow = TRUE)
```
- clutch_distribution <- numeric vector with probabilities of having clutch sizes of 1,2,3,...
```r
clutch_distribution <- c(0.1, 0.3, 0.4, 0.2)
```


**Step 2: Deterministic modelling - test data set**
Running deterministic modelling to simulate the population distribution and size over the next n (here 10) generations of the test data set (taking into account survival, maturation, and offspring produced). To do so I need to compute:

a) The next generation's population distribution (based on survival and maturation)

> Finding population distribution of next generation based on survival and maturation rates obtained from the growth matrix. I will use to deterministic_step() function from demographic.r but will name it 'deterministic_survival_maturation' as it computes the population distribution of the next generation based on the growth matrix and that I want my deterministic_step() function to also take into account offspring produced (see below).

> Inputs: (state, growth_matrix)  
> Expected outputs: 5 by 1 matrix with the population distribution (new_state) of the next generation 

b) The probability of recruitment 

> Finding the probability that an individual at the oldest/latest age/stage produces offspring (recruitment). I will use the stochastic_recruitment() function from demographic.r but will rename it to 'deterministic_recruitment'. I will assign the obtained probability to be stored as 'recruitment_probability' (```recruitment_probability <- deterministic_recruitment(reproduction_matrix, clutch_distribution) ```) to be able to use it in future steps.

> Inputs: (reproduction_matrix, clutch_distribution)  
> Expected outputs: a single probability value

c) The amount of offspring produced in a generation 
    
> Calculating the total number of offspring produced during a generation. I will use the offspring_calc() function from demographic.r BUT will remove the lines that are adding the random variation (stochastic modelling) and will replace them by lines adapted for deterministic modelling:

> - Instead of randomly determining the number of recruiting adults (```number_clutch = rbinom(1,  recruitment_probability) ```), I will set x to be the number of recruiting adutls
> - Instead of randomly drawing a clutch size (`clutch = random_draw(clutch_distribution)`), I will multiply clutch size probability by clutch size (```expected_clutch_size <- sum(
    c   lutch_distribution * (1:length(clutch_distribution)))```)
> - I will remove the 'if' statement and the 'for' loop
> - I will calculate the amount of offspring to be the number of recruiting adults(x) * the recruitment probability (from previous substep) * expected_clutch_size
  
> Adapted code:

```r
deterministic_offspring_calc  <- function(state, clutch_distribution, recruitment_probability) {
  offspring = 0 
  x = state[length(state)] # number of adults
  
  expected_clutch_size <- sum(
    clutch_distribution * (1:length(clutch_distribution))
  )
  
  offspring <- x * recruitment_probability * expected_clutch_size

  return(offspring) # total number of offspring
}
```

> Inputs: (state, clutch_distribution, recruitment_probability)   
> Excpected outputs: one single integer representing the sum of offspring produced in the generation

d) The next generation's population distribution based not only on survival, maturation BUT ALSO on offspring production

> Finding the population distribution of the next generation, taking into account survival, maturation, and offspring. I will use the stochastic_step() function from demographic.r and rename it 'deterministic_step'. !! I also need to make sure that all the function calls within the function refer to the deterministic modelling step (and not stochastic modelling).

> Inputs: (state, growth_matrix, reproduction_matrix, clutch_distribution, recruitment_probability)  
> Expected outputs: 5 by 1 matrix showing the computed poulation distribution (state) of the next generation

I will then put these substeps together and compute the population sizes of the next n-1 (here n = 10) generations (based on survival, maturation, and offspring production)

> Putting everything together and finding the population sizes of the next n generations, taking into account survival, maturation, and offspring. I will use the stochastic_simulation() function from demographic.r and rename it 'deterministic_simulation'.  However, the last lines from this function, which, when the population reaches extinction, is supposed to set the next population sizes and distribtution with 0s is wrong. I will thus replace it by:

```r
if (sum(population_size) == 0) {  the following gen with 0s
    population_size[(i + 2):(simulation_length + 1)] <- 0 }
```
> !! I also need to make sure that all the function calls within the function refer to the deterministic modelling step (and not stochastic modelling).

> Inputs: (state, growth_matrix, reproduction_matrix, clutch_distribution, n)  
> Expected outputs: n values, representing the simulated population sizes of the current population and the next n-1 generations

**Step 3: Stochastic modelling - test data set** 

Running stochastic modelling (incorporating random variation) to simulate the population distribution and size over the next n (here 10) generations of the test data set, taking into account survival, maturation, and offspring produced. 

Here, I will use similar functions as in Step 2, HOWEVER, I will add random variation (stochastic modelling). To do so I need to run a function that (1) checks that the sum of probabilities I am using is within bounds (not greater than 1) and (2) randomly distributes individuals across all ages/stages according to their respective probabilities and accounting for probability of death. This function comes from demographic.r (multinomial()).

Then, following Step 2 workflow, I found need to compute:

a) The next generation's population distribution (based on survival and maturation)

> Here, I will use the survival_maturation() function from demographic.r and rename it 'stochastic_survival_maturation'. However this function calls for another function (sum_vect()), which hasn't been defined yet. I thus will first define sum_vect as a function that sums up two imput vectors (```sum_vect <- function(x, y) {
  return(x + y)
}```
)

> Inputs: (state, growth_matrix)  
> Expected outputs: 5 by 1 matrix with the population distribution (new_state) of the next generation 

b) The probability of recruitment. 

> Here I will use the stochastic_recruitment() function from demographic.r. As in Step 2, I will set the outcome from this function to be named 'recruitment_probability'.  However, I first need to define the random_draw() function (from demogrpahic.r) that gets called in the stochastic_recruitment() function. This is a function that adds random variation to the model by randomly drawing an outcome from the input. 
> Note: there was an error in random_draw(): size was 11 but should be 1 here 

> Inputs for random_draw(): a numeric vector  
> Expected outputs from random_draw(): one single value from the input vector

> Inputs for stochastic_recruitment(): (reproduction_matrix, clutch_distribution)  
> Expected outputs from stochastic_recruitment(): a single probability value


c) The amount of offspring produced in a generation

> Here I will use the offspring_calc() function from demographic.r and rename it 'stochastic_offspring_calc'. The stochastic elements of this function are the following:
-  Number of reproducing adults is determined by using binomial distribution based on recruitment_probability
- Clutch size is determined by random draw (random_draw())of a clutch size of clutch_distribution.

> Inputs: (state, clutch_distribution, recruitment_probability)  
> Excpected outputs: one single integer representing the sum of offspring produced in the generation

d) The next generation's population distribution based not only on survival, maturation BUT ALSO on offspring production

> Here, I will use the stochastic_step() from demographic.r (same formula as deterministic_step)

> Inputs: (state, growth_matrix, reproduction_matrix, clutch_distribution, recruitment_probability)  
> Expected outputs: 5 by 1 matrix showing the computed poulation distribution (state) of the next generation

I can then put these substeps together and compute the population sizes of the next n (here n = 10) generations (based on survival, maturation, and offspring production). For this, I will use the stochastic_simulation() function from demographic.r. However, the last lines from this function, which, when the population reaches extinction, are supposed to set the next population sizes and distribtution to 0s was wrong. I thus will replace it by:
```r
if (sum(population_size) == 0) {  the following gen with 0s
    population_size[(i + 2):(simulation_length + 1)] <- 0 }
```
> Inputs: (state, growth_matrix, reproduction_matrix, clutch_distribution, n)  
> Expected outputs: n values, representing the simulated population sizes of the current population and the next n-1 generations

**Step 4: Comparing results from determinisitc and stochastic modelling**

I will store the results from both simulation functions (here I will simulate 10 generations) as 'deterministic_results' and 'stochastic_results' by running:

```r

# Deterministic simulation
deterministic_results <- deterministic_simulation(
  state,growth_matrix,reproduction_matrix,clutch_distribution, 10)

# Stochastic simulation
stochastic_results <- stochastic_simulation(state, growth_matrix,
  reproduction_matrix,clutch_distribution,10)
  ```
  
**Step 5: plotting the results**

I will use basic R plotting commands to plot the deterministic results againt the stochastic results, and will thus obtain a graph showing the results of both modelling approaches.

## Diary entry 2: 27/11/2026 - 18:30

**Aims:**

- Cleaning and adapting the code from the previous entry to the provided data set
- Simulating population dynamics over the next 24 generations for the different initial population sizes and comparing stochastical and deterministic model outputs by plotting population size (log scale) over the next 24 generations
- Running stochastic simulation on the HOC cluster 
- Using the simulation outputs generated by the HPC lcuster to calculate the probability of extinction for the four different initial population sizes over the next 120 generations  

### Step1: creating the R scripts**

LIBRARIES: ggplot2, dplyr 

#### Script for Panel A (part1_panela.R)**
**Script** code/part1_panel.R
**Workflow**

Script that will be used to do deterministic and stochastic (set to 5 simulations here) modelling over 24 generations, and plot the results into one figure. 

- create a new R script and name it 'part1_panelA'
- Clear the workspace (```rm(list=ls())```)
- Turn off grahics (```graphics.off()```)
- Source the demographic.r file (```source("code/demographic.R")```)
- Adapt the deterministic code from diary entry 1 
> I had adapted to deterministic functions for demographic.R to take into account survival, maturation, and offspring when computing population distribution of the next generation(s) in a similar way as for thes stochastic model. However, I could simply use the functions provided in demographic.R and apply them to projection_matrix (which sums up the reproduction and the growth matrix). Thus, I will be doing this ratrher than using the adapted codes from my first diary entry.
- Load the data (growth_matrix, reproduction_matrix, clutch_distribution) and calculate projection_matrix
- Set initial adult population size (3, 10, 30, 100)
- Create and run a deterministic modelling loop that runs the deterministic modelling on each of the population distributions with the different initial adult population sizes (```for (i in initial_pop_sizes) {}```) and stores the results in ```det_results``` list.
- Create and run a stochastic modelling loop that runs the stochastic modelling on each of the population distributions with the different initial adult population sizes (```for (i in initial_pop_sizes) {}```) and stores the results in ```stoch_results``` list.
- Saving the results in results folder
- Create a plot comparing the results of stochastic and deterministic modelling for initial adult population sizes of 10 and 100. 


#### Scripts for Panel B (part1_panelb.R)**
**Scripts** code/part1_panelb.R and code/run_stoch_sim_hpc.sh
**Workflow for part1_panelb.R**

Script the will be ran in the cluster for stochastic modelling over many generations, simulations, and iterations.

- Set up the workspace as in Panel A script but add PBS array index (```Sys.getenv("PBS_ARRAY_INDEX")``)
- Load the data
- Add line that read the iteration job number from the cluster
- Set random seed according to job number
- Run the stochastic model adapting it so that it runs 40 simulations
- Write a line that writes the results in the cluster home directory  and saves them 

**Workflow for run_stoch_sim_hpc.sh**

Script used to run part1_panelb.R in the cluster.

- Use example script as baseline
- Adapt it so that it loads R not from anaconda
- Add start and completion messages

#### Running the HPC

**Workflow**
- Set the stochastic modelling to 3 simulations per job and 1 cluster job at first to test scripts on small task
- Connect to sftp to upload my local files to the remote computer
- Connect to ssh and run the ```run_stoch_sim_hpc.sh``` script
- Move the results from remote computer home directory to my local computer results folder (folder within the project root)
- Inspect the results
- Repeat but for 40 simulations per job and 20 cluster jobs 

Note: used AI to turn stochastic_simulation into loop 

#### Calculating and plotting the extinction probabilities 
**Script**: code/part1_plot.R

- Set up the workspace
- Load the .rda files and load each file into a separate environment so that their results don't overwrite each other
- Set the initial population sizes and create a data frame that will store the extinction probability analysis results
- Create a function that:
  -  loops through  initial population size of each file (cluster)
  - finds the amount of simulations that led to extinction (population size of 0) 
  - calculates the probability of extinction by dividing the amount of simulations that led to extinction by the total amount of simulations (40)
  - returns the extinction results data frame listing the computed extinction probabilities and their respective initial population sizes
  ```
  for job in data {
    for pop_size in intial_population_sizes {
    find how many of the simulations had extinction happen divided by 40}}
  ```
  - Based on the extinction results, calculate the mean extinction probability and standard deviation in mean extinction probabilities for each initial population size (```group_by```) 
  - Saving the results in results folder 
  - plotting the results with ggplot

#### Next steps:
creating the final plot by (combining panel A and B):
- Recreating both plott using the saved results and previous plotting codes (```part1_panela.R``` and ```part1_panelb.R```)
- Changing the layouts (text sixe, font, ...) of the plots to harmonise them
- Combining the plots and changing the final layout

## Diary entry 3: 28/11/2026 - 22:30

### Aims
- reconsidering calculation of extinction probability for panel b
- creating the final plot

### Extinction probability calcution for panel b

**Script: part1_plot.R**

**Workflow**  
Rather than considering the 20 clusters as independent, I will consider the 800 simulations (20 clusters x 40 iterations) as 800 replicates (treat is as a binomial distribtuion across 800 simulations):
- for each of the 800 simulations, determine whether extinction occured 
- calculate mean extinction probability 
- calculate standard error across the 800 simulations (better suited than standard deviation here to show the measure of uncertainty) 

**Expectations**  
Smaller populations sizes will have higher chances of extinction compared to larger ones

**Results**  
Smaller populations indeed had higher chances of extinction, compared to larger ones. They also had a higher amount of uncertaininty tied to their mean extinction probability estimation.

Note: issue was that I didn't capture the uncertainity accurately previously as I was grouping the simulations in 20 independent clusters, while actually the clusters were just created for computational puproses. Asked AI to help me understnd how to tackle this data set and how to represent uncertainty.

### Creating the final plot  

**Script**: part1_plot.R

**Workflow**  

Here, I will use ggplot2 and patchwork libraries to:
- put panel A and B together
- logt the scale of the population size axis but write the actual population sizes on the ticks
- format the figure the be the size of an A4 page, with text showing in font size 12 (approximately)
- name each panel
- create a figure description

Note: asked AI for help with designing my plot so that it fits an A4 page, the text is in right font size, for sizing my legend, and for saving my plot in the correct format. 

**Expectations**    
Plots showing that (A) populations with different inital sizes have similar population size trajectories under given conditions and (B)smaller populations sizes will have higher chances of extinction compared to larger ones.

**Results**   
(A) Populations with different inital sizes have similar population size trajectories under the given conditions. Both trajectories are approximately parallel, with populations starting at larger initial sizes maintaining higher populations sizes throughout the simulated time steps. Initially, populations increase in size rapidly until they reach a peak, which is followed by a decline (density-dependence?). At time step 5 (approximately)t they go back to growing and do so approximately linearly on the logarithmic scale, thus indicating exponential growth.
(B) Smaller populations have considerably higher crisk of extinction than larger ones. Extinction risk decreases steeply with increasing initial population size. Indeed, while populations with initial sizes of 1 and 10 have high extinction risks, the extinction risk for populations with initial sizes of 30 and 100 is nearly zero.

### Next steps:
writing up the results, cleaning scripts, and making small tweaks to the plot to improve it.

## Diary entry 4: 29/11/2026 - 23:00

Getting started on Part 2: neutral model of an ecological community 

**Script**: part2.R

### Aims and requirements

The main objectives are to:

- Write a reproducible neutral model simulation (in R), using lecture materials and clues, to characterise an ecological community 
- Compare two initial conditions
  - maximum initial species richness (every individual belongs to a different species)
  - minimum initial species richness (every individual belongs to the same species)
- Create a two-panel figure:
  - Panel A:  time series of species richness comparing the two initial conditions 
  - Panel B: species abundance distribution at dynamic equilibrium from both initial conditions as 'octaves' in a bar plot (average community structure rather than a single reading which is subject to fluctuation)

Final script must run by sourcing the R script from the project root, run without errors, take no longer than one minute to run, and produce a figure in PDF format in the results folder

### Default parameters
| Parameter | Value |
|---|---:|
| Community size (J) | 100 individuals |
| Time series duration (T) | 200 generations |
| Species rate (v) | 0.1 |

### Initial conditions
Initial communities will be stored as vectors where each entry represents one individual and its value (an integer) represents that individual's species identity.

| Initial condition | Description | Vector |
|---|---|---:|
| Maximum initial species richness| all individuals have different species identity  | vector of J integers going from 1 to J
| Minimum initial species richness | all individuals have the same species identity | vector of J integers with the same value

### Step 1 - simulate neutral community for one generation 
 
Here, I will:
- Set the default parameters and initial conditions
- Create a function (```sim_one_generation```) that simulates neutral community for one generation and returns the results (for x individuals, there are x/2 steps in a generation)
- Run the function on the data and plot the results

**Function: sim_one_generation** 

*Aims*  
Simulate neutral community for one generation and return the result (x individuals, x/2 individuals neutral steps correspond to complete generation)

*Inputs*  
- community: a vector of the current community (here will be max_rich_comm and min_rich_comm)
- v: the probability of speciation

*Requirements*  
- At each step, one individual must die and get replaced in the community by the offspring of another individual (can't be replaced by its own offspring)
- The offspring introduces  new species with probability v. Otherwise, it inherits the species identity of its parent 

*Pseudocode*  
Working code:

- Create a function ```sim_one_generation``` with inputs ```community``` and ```v``` where
- n corresponds to the number of individuals in the community 
- I will loop through n/2 steps and for each step, will
  - randomly sample the individual that will die
  - determine the species identity of the dead individual
  - determine the parent species identity of the new offspring
  - determine if speciation happens (probability of v)
    - if speciation happens, a new species identity gets created for the offspring
    - if speciation doesn't happen, the offspring gets its parent's species identity 
  - replace the dead individual by the offspring in the community vector
- return the community vector after the n/2 steps

*Outputs*  
 community vector after one generation 

*Function testing*  
Will test
- if the returned community vector has the same length as the input community
- if new species were created, and if they received unique identities

### Step 2 - turning community vector into species abundance `octaves`

Here I will create the function ```community_to_octave```.

**Function: community_to_octave**

*Aims* 
Converting a community vector to species abundance octaves

*Inputs*  
community: a vector of the current community (here I will be using min_rich_comm and max_rich_comm)

*Requirements*  
The first value in the octave vector should represent the number of species with an abundance of 1 and the nth values should represent how many species have an abundance greater than or equal to 2^n-1 but strictly less than 2^n (2^n−1 ≤ Ni < 2^n)

*Pseudocode*  
- Create an empty octave vector that will store the function's results
- Create a function ```vector_to_octave``` with as input a community vector where,
- the community vector will be converted to an abundance table, representing how many individuals there are of each species identity found in the community
- I will determine the number of octaves
- for each octave (range 1 to highest octave), I will
  - count the amount of species whose abundance is greater than or equl to 2^(n-1) but stictly less than 2^n (abundance >= 2^(n-1) & abundances < 2^n>)
  - store the count associated to each octave in an octave vector
- Return the octave vector

*Outputs*   
Octave vector of the community's species distribution

*Function testing*  
I will test for:
- community of individuals of the same species
- community of individuals that all have different species identity
- if the sum of octaves corresponds to the amount of unique species identities


*Notes*
Searched for background information on species distribution octaves using the following sources:

- Gray, J.S., Bjørgesæter, A., Ugland, Karl.I., 2006. On plotting species abundance distributions. Journal of Animal Ecology 75, 752–756. https://doi.org/10.1111/j.1365-2656.2006.01095.x
- Matthews, T.J., Whittaker, R.J., 2014. Neutral theory and the species abundance distribution: recent developments and prospects for unifying niche and neutral perspectives. Ecology and Evolution 4, 2263–2277. https://doi.org/10.1002/ece3.1092

Asked AI to show an example of how octaves work


### Step 3  - running the two functions

**sim_one_generation**

No simulation results yet, only testing results. 

*Testing expectations and results*

- Returned community vector will have the same length as the input community vector.
Results matched expectations: test passed.

- New species will get created, and thus also new species identities.
Results matched expectations: test passed.


**community_to_octave**

No simulation results yet, only testing.
*Testing expectations and results*
- For a community of individuals of the same species (here 10 individuals), only one octave will have a value associated to it and that value will be 1 (here 4th octave)
Results matched expectations: test passed.
- For community of individuals that all have different species identity, the first octave will have a value of x species (x is the total amount of unique species identities) associated to it, all other octaves will have a value of 0.
Results matched expectations: test passed.
- The sum of octaves will correspond to the amount of unique species identities.
Results matched expectations: test passed.


### Next steps:
- Create a loop to simulate the neutral community for 200 generations and for the two initial conditions
- Consider how to determine dynamic equilibrium for Panel B (consider grouping generations and comparing fluctuation around mean species richness for each group)
- Compute species abundance distribution at dynamic equilibrium from both initial conditions
- Plot the results of both analyses
- Group function testing commands to a separate script in which I will source main script

## Diary entry 5: 30/11 - 23:00

Continuing Part 2

**Script**: part2.R

### Aims and requirements

Today, I will aim to:

- Use coalescence approach (most recent common ancestor) to determine burn-in time
- run the simulation for as many generations as possible (within the 1min time frame)
- Harmonize the code so that both plots get their data from one main simulation 
- Create the final plot 
- Test the scripts' functions, run it with new (extreme) parameters, and place the tests in a new script (testPart2.R)
- Ensure that the code is reproducible and test run it using source

### Step 1 - determining the burn-in period 

I will use the most common recent ancestor approach to determine the burn-in period. This approach considers that the initial conditions no longer influence the community once all individuals descend from the same individual of the initial community. Thus, I will
- Give each individual in the initial communities a unique ID (value from 1 to 100)
- Modify the sim_one_generation() to track ancestral IDs, as well as species identities
- Ensure that whenever an individual dies, the replacement offspring's ID is inherited from the ancestral ID of its parent
- Record the generation at which all individuals share the same ancestral ID for each initial condition
- Use the larger  of the two MRCA generation values to determine the burn-in period of both simulations. This way, both communities are simulated for the same amount of generations for panel B (equal sampling).

### Step 2 - incorporating burn-in into the script

I will adapt the script so that now, the mainresults. 

*Testing expectations and results*

- Returned community vector will have the same length as the input community vector.
Results matched expectations: test passed.

- New species will get created, and thus also new species identities.
Results matched expectations: test passed.


**community_to_octave**

No simulation results yet, only testing.
*Testing expectations and results*
- For a community of individuals of the same species (here 10 individuals), only one octave will have a value associated to it and that value will be 1 (here 4th octave)
Results matched expectations: test passed.
- For community of individuals that all have different species identity, the first octave will have a value of x species (x is the total amount of unique species identities) associated to it, all other octaves will have a value of 0.
Results matched expectations: test passed.
- The sum of octaves will correspond to the amount of unique species identities.
Results matched expectations: test passed.


### Next steps:
- Create a loop to simulate the neutral community for 200 generations and for the two initial conditions
- Consider how to determine dynamic equilibrium for Panel B (consider grouping generations and comparing fluctuation around mean species richness for each group)
- Compute species abundance distribution at dynamic equilibrium from both initial conditions
- Plot the results of both analyses
- Group function testing commands to a separate script in which I will source main script

## Diary entry 5: 30/11 - 23:00

Continuing Part 2

**Script**: part2.R

### Aims and requirements

Today, I will aim to:

- Use coalescence approach (most recent common ancestor) to determine burn-in time
- run the simulation for as many generations as possible (within the 1min time frame)
- Harmonize the code so that both plots get their data from one main simulation 
- Create the final plot 
- Test the scripts' functions, run it with new (extreme) parameters, and place the tests in a new script (test_part2.R)
- Ensure that the code is reproducible and test run it using source

### Step 1 - determining the burn-in period 

We can consider the population at dynamic equilibrium when each individual in the population comes from the same ancestor from the initial condition (most recent common ancestor, MRCA). Thus, I will
- Give each individual in the initial communities a unique ID (value from 1 to 100)
- Alter the sim_one_generation() to track ancestral IDs, as wells as species identities
- Ensure that whenever an individual dies, the replacement offspring's ID is inherited from the ancestral ID of its parent
- Record the generation at which all individuals share the same ancestral ID for each initial condition
- Use the larger generation output of the two initial conditions the determine the burn-in period of both simulations. This way, both communities are simulated for the same amount of generations for panel B (equal sampling).

### Step 2 - incorporating burn-in into the script

I will adapt the script so that the main simulation provides the results needed for both panels. I will thus run the simulation for as many generations as possible (see step 3), extract the richness results of the 201 first generations (needed for Panel A), and extract the results for the whole simulation minus the burn-in period to further analyse them and compute the species abundance distributions (Panel B ).

**sim_one_generation() function**

I will modify the existing function to:
- Add ancestral_id as an input
- Update the ancestral_id of the replacement offspring to be that of its parent 
- Ask the function to return both the updated community and ancestral ID vectors

Note: here, species and ancestral ID are two different things. Speciation can happen, creating a new species ID, however no new ancestral lineages can get created.

**main simulation loop**
I will modify the existing main simulation loop to perform previous tasks but to also: 
- Run for LT generations (see step 3)
- Record not only species richness but also ancestral lineages at every generation 
- Record the generation at which only one ancestral lineage is left
- Store both species richness and ancestral lineages results

Thus, this loop will now provide results that can be used for panel A and panel B. Indeed, after completion, this loop should have as outputs:
- Community vectors for LT + 1 generations 
- Return the generation at which only one ancestral lineage is left for each initial condition, which can be used to determine the burn-in period
From these, I can extract the richness results of the 201 first generations (needed for Panel A), and extract the results for the whole simulation minus the burn-in period to further analyse them and compute the species abundance distributions (Panel B ).

**average_octaves() function**
Here, I won't modify the existing function. However, I will run it on the list of communities generated by the main simulation loop, accounting only for communities recorded after the burn-in period.

### Step 3 - calculating max number of simulations
In a separate script, I will increase the number of generations to be simulated to a maximum, given the alloted running time. To do so, I will set a maximum allotted time of 45 seconds for the main loop function to run and ask R to run simulations for that whole time period (maximum running time for whole script is 1 minute, I thus kept aside 15 seconds for the other smaller functions, tasks, and loops). I will then record the amount of generations R was able to run in  45 seconds, store it as LT (total sampling duration), and use it as an input in my main script. This will be the amount of simulations set to be run by my script. 

Maximising the amount of generations simulated will allow us to obtain more precise results for panel B (as it will take an average of more values)

**Outputs**

New default parameters 
| Parameter | Value |
|---|---:|
| Community size (J) | 100 individuals |
| Time series duration (T) | 200 generations |
| Total sampling duration (LT) | 22000 generations |
| Species rate (nu) | 0.1 |

### Step 4 - create the final plot

I will create the results plots for both analysis using the ggplot2 library:
- Panel A: Species richness over 200 generations, comparing maximum and minimum initial species richness 
  - Inputs: results from main simulation loop (extract of first 201 generations)
  - Plot type: line graph 
  - x-axis: Generations
  - y-axis: species richness
  - Line colour: initial conditions (blue = maximum richness, red = minimum richness)
- Panel B: Average species abundance distribution (as octaves) at dynamic equilibrium, comparing maximum and minimum initial species richness
  - Plot type: bar graph
  - x-axis: octaves
  - y-axis: mean number of species
  - Fill colour: initial conditions (blue = maximum richness, red = minimum richness)
  - Notes: I will change the octave labels to display the actual abundance ranges and add standard deviation error bars to represent fluctuations around dynamic equilibrium
  
I will then use the patchwork library to combine the two panels, format the figure to fit on an A4 page, size the title and legend font sizes to 12, and save the resulting figure in the results folder.

### Step 5 - create checks for the new functions

I will create a test file, testPart2.R, which will check the functions and loops and return an error message if expectations are not met.

**parameter values**
Tests:
- Community size must be greater than 0
- Speciation rate must be between 0 and 1
- Time series duration must be greater than or equal to 1
- Total sampling duration must be greater than or equal to 1
- Total sampling duration must be greater than or equal to time series duration 

**sim_one_generation() function**
Tests:
- New generation must have the same size as the initial one, as each death was followed by a replacement
- New species IDs must have been created (speciation)
- No new ancestral IDs must have been created

**main simulation loop**
Tests:
- All return objects must be created
- Length of output vectors must be the number of LT generations + 1(the initial community)
- Species richness must be calculated correctly
- Community size must remain constant throughout the simulations
- Test that the initial species richnesses are as expected (1 and 100)
- Check that MRCA was reached in both simulations

**community_to_octave() function**

Here, I will test for a community with known species abundances
- testing that octave results are as expected 
- testing that all species are represented

**average_octaves() function**

Here, I will test for a list of communities with known species abundances

- testing octave assignment
- testing abundance ranges

**the whole script with extreme parameters**
- no speciation 
- speciation probability of 1
- very short simulation
- very long simulation

ALL TESTS RAN WITHOUT ERRORS OR WARNINGS 

### Step 6 - make sure the code is reproducible

At the beginning of the script (### 0. Workspace setup), I will
- Empty the environment
- Make sure I call ```set.seed(123)```
- Define all parameters and communities required to run the simulation
- The results directory (where the figure will be stored) is created automatically if it doesn't already exist
- The final figure saves automatically to results folder in PDF format
- The script can be run from project root using  ```source("code/part2.R")```

### Next steps
Run the function, write the results for this section, and start part 3

## Diary entry 6: 01/12/2026 - 21:30

### AI use for diary entry 5 (forgot to add it to the entry)

Yesterday, I used AI to help me calculate the burn-in period based on ancestral lineages. I put my rationale into a chat and asked it to help me develop a code for it and explain the code to me. 
I also used the help of AI to format my plots, integrate the burn-in into my already my existing functions, and help me optimize my plots

## Aims

Today, I will
- Run the part2.R script
- Inspect the results 
- Write the results section for Part 2

I will then start Part 3. To do so, I will look into the literature to come up with a clear research question and start investigating the use of the Lotka-Volterra model to determine the parameters for the neutral model.


### Step 1 - running Part 2


**Expected results**

*Panel A*

- Minimum initial species richness: as initial species richness is at its minimum, I expect that species richness will rapidly increase, as new species are created through speciation, and will eventually reach dynamic equilibrium and fluctuate around a relatively stable mean.
- Maximum initial species richness: as initial species richness is at its maximum, I expect that species richness will rapidly decrease, as rare species are lost quite easily (through demographic stochasticity), and will eventually reach  dynamic equilibrium and fluctuate around a relatively stable mean.

As both communities are modelled under the neutral model, with identical parameters (community size and speciation probability), I expect them to converge towards the same dynamic equilibrium.

*Panel B*
As Panel B only considers generations following the burn-in period, both communities should have reached dynamic equilibrium in the results included in this plot. Additionally, as the SAD was averaged over a large number of generations, stochastic fluctuations around the equilibrium are smoothed out.  Thus, I  expect both communities to, on average, have very similar results (see above). I also expect the SAD to follow the general neutral theory pattern, with many rare species and relatively few common species. Thus, I expect the highest number of species to occur in the first few abundance octaves (represent the rare species), with progressively fewer species as octaves get higher (represent the common species).

*Ran part2 script from project root using ```source("code/part2.R")*

**Obtained results**
Results matched expectations

### Step 2 - mini literature review 

Reviewing some literature to develop a research questions for Part 3. My main idea so far is to look at how predation affects community structure (species richness and evenness) in neutral ecological community, so I will look at papers relating to this topic.

**Main sources**

1. Ge et al. (2026)
  
  Ge, Y. et al. (2026) “The Recovery of Predators Modulates Prey Community Organization Through Concomitant Changes in Aquatic Trophic Networks,” Diversity and Distributions, 32(6), p. e70221. Available at: https://doi.org/10.1111/ddi.70221.

  *Main takeaways:*
  - Predator recovery enhanced aquatic insect diversity at local and regional scales
  => predator-mediated competitive release 
  - Predator recovery can restrucutre prey biodiversity and trophic networds in ways that enhance ecological heterogeneity and potentially strengthen ecosystem resilience 

  *Potential questions:*
  - how does this look under neutral model, and how does predation affect SAD? 

2. Ryberg et al. (2012)

  Ryberg, W.A., Smith, K.G. and Chase, J.M. (2012) “Predators alter the scaling of diversity in prey metacommunities,” Oikos, 121(12), pp. 1995–2000. Available at: https://doi.org/10.1111/j.1600-0706.2012.19620.x.


  *Main takeaways:*
  - Generalist predators increase the relative importance of stochasticity in community assembly, which thend to increase beta-diversity among sites

  Note: may not use this paper for project

3. Fuller et al. (2005)
  
  Fuller, M.M., Romanuk, T.N. and Kolasa, J. (2005) “Effects of predation and variation in species relative abundance on the parameters of neutral models,” Community Ecology, 6(2), pp. 229–240. Available at: https://doi.org/10.1556/ComEc.6.2005.2.11.


  *Main takeaways*
  - Under neutral model, variation in species proportions and species richness comes from variation in community size and dispersal limitation
  - In their example, richness and evenness of community are greater in samples with high predator densities
  => "natural variation in predator den-
  sities, and the proportion of the metacommunity that
  supports high predator densities, can influence the com-
  munity and metacommunity species patterns of prey"
  => Hubbell’s algorithms are insuffi-
  cient to account for the assembly process in the natural
  system we studied

4. Socolar and Washburne, 2015

  Socolar, J. and Washburne, A. (2015) “Prey Carrying Capacity Modulates the Effect of Predation on Prey Diversity,” The American Naturalist, 186(3), pp. 333–347. Available at: https://doi.org/10.1086/682362.

  *Main takeaways:*
  - effect of prey-switching predation depends on predator's attack rate, degree of prey switching, prey-carrying capacity, prey metacommunity richness
  => together will determine whether a predation regime will increase or decrease the richness of a neutral prey community
  => Metacommunity richness and carrying capacity can reverse the effect of predation on species 

  *Potential questions:*
  - how does metacommunity richness affect predation effect on SAD?
  - how does speciation probability affect the effect of predation on species richness?

5. Azaele, S. et al. (2016) “Statistical mechanics of ecological systems: Neutral theory and beyond,” Reviews of Modern Physics, 88(3), p. 035003. Available at: https://doi.org/10.1103/RevModPhys.88.035003.

  Paper on why neutral models are good but should be adapted 

6. Karakoç, C., Clark, A.T. and Chatzinotas, A. (2020) “Diversity and coexistence are influenced by time‐dependent species interactions in a predator–prey system,” Ecology Letters. Edited by B. Blasius, 23(6), pp. 983–993. Available at: https://doi.org/10.1111/ele.13500.

*Main takeaways*
- Predators boost the number of causal interactions among community members, lead to reduced dynamic stability, but higher coexistence among prey species
- Main effect between communities in the absence and presence of predators were changes in total prey abundance and in species dynamics

**Other sources**
- Al Hammal, O. et al. (2015) “When Can Species Abundance Data Reveal Non-neutrality?,” PLOS Computational Biology. Edited by S. Allesina, 11(3), p. e1004134. Available at: https://doi.org/10.1371/journal.pcbi.1004134.


- Canard, E. et al. (2012) “Emergence of Structural Patterns in Neutral Trophic Networks,” PLoS ONE. Edited by T. Ravasi, 7(8), p. e38295. Available at: https://doi.org/10.1371/journal.pone.0038295.

- Haegeman, B. and Loreau, M. (2011) “A mathematical synthesis of niche and neutral theories in community ecology,” Journal of Theoretical Biology, 269(1), pp. 150–165. Available at: https://doi.org/10.1016/j.jtbi.2010.10.006.

- Morrow, K.H. (2024) “Neutral and niche theory in community ecology: a framework for comparing model realism,” Biology & Philosophy, 39(1), p. 4. Available at: https://doi.org/10.1007/s10539-024-09941-5.


### Step 3 - Potential research questions

Main aim: investigate how predation affects community structure (species richness and evenness) in neutral ecological community?


**Potential research questions**

- How does initial community richness affect predation effect on species abundance distribution?
- How do different levels of predation affect species richness and evenness in neutral communities
- How does speciation probability affect the effect of predation on species richness?

**Picking a question**

*Starting question:* 
"How does predation affect species richness and SAD in neutral ecological communities with low initial richness?"

*Possible expansions:*  
- "Does initial community richness affect the impact of predation on species abundance distribution and richnes in neutral ecological communities?"
- "How does predation affect species richness and evenness, derived from SAD, in neutral ecological communities with low initial richness?"


*Why?*
Most studies investigating the effect of predation on ecological communities mainly focus on the changes in species richness and not necessarily in SAD. However SAD provides valuable information on community structure. In their study, Fuller et al. (2005) found that predation does affect SAD, reflecting the effect of predation on abundances of previously dominant or rare species.  However,  Fuller et al. (2005) didn't examine how these effects differ with  different initial community richness. Indeed, I suspect that communities with different initial species richness may experience the effects of predation in different ways. Understanding these differences could provide further insights on how predator (re)introductions affect prey community structures, particularly in low-biodiversity communities. By investigating changes in both species richness and SAD, we could establish whether predation simply changes the number of species in the community, or if it also alters the balance of abundances within that community. This would further be useful for understanding how predator recovery may influence a community's biodiversity and sensitivity to environmental changes (Kvålseth, 2024; Sæther et al. 2024, pp. 9-20 )

*Sources:*
Sources from earlier and 

- Kvålseth, T.O., 2024. Diversity analysis: Richness versus evenness. Ecology and Evolution 14, e70275. https://doi.org/10.1002/ece3.70275
- Sæther, B., Engen, S. and Solbu, E.B. (2024) “Assessing the sensitivity and resistance of communities in a changing environment,” Journal of Animal Ecology, 93(1), pp. 8–20. Available at: https://doi.org/10.1111/1365-2656.14003.






### Step 4 - temptative workflow and flowchart

**Tentative workflow**

- Start with neutral model from part 2
- Use Lotka-Volterra model to determine biologically reasonable community sizes and predation parameters
-  Introduce predation into the neutral model (individual-based model)
- Establish different treatments
- Run the model under the different treatments 
- Investigate the results (species evenness and richness and SAD)
- Compare treatments and interpret the results 

For my research, I will consider the community assembly process to follow the steps of this flowchart 

*Tentative flowchart*
```mermaid
flowchart LR
    A[Initial community] --> B[Random death]
    A --> C[Predation]
    B --> D[Random replacement]
    C --> D
    D --> F{Speciation?}
    F -->|Yes| G[New species]
    F -->|No| H[Existing species]
    G --> I[New community]
    H --> I
    I --> J[Next iteration]
    J --> A
```
### AI use
- Once I picked out some main papers to read, I asked ID to help me identify more key papers to read that relate to my research topic. 

### Next steps
- Start building the Lotka-Volterra model
- Adapt the neutral model of part 2 for my research question

## Diary entry 7: 02/12/2026 - 22:15 

*Tentative workflow for the coming days*
```mermaid
flowchart TD
    A["Step 1: Select and justify ecological parameters (for the Lotka-Volterra model), using the literature <br/>(r, a, b, m)"]
    
    B["Step 2: Use the Lotka-Volterra model, determine a biologically reasonable community size (J) and predation probability"]
    
    C["Step 3: Introduce predation into the neutral model from part 2 and update the model (new parameters) "]
    
    D["Step 4: Investigate species richness, abundance distributions, and evenness"]

    A --> B --> C --> D

```

Today, I will start working on step 1 and 2 of the workflow. However, I will first do some background research on the Lotka-Volterra model.

### Step 0 - Lotka-Volterra model 

Classic Lotka-Volterra formula:
$$
\frac{dN}{dt} = rN - aNP
$$

$$
\frac{dP}{dt} = baNP - mP
$$

Where r is the intrinsic rate of increase, a is the attack rate, b is the conversion efficiency, and m is the per-capita mortality rate of the predators.

Thus, I will use previous studies to determine these parameters for my Lotka-Volterra model. 

In the model, the equilibrium formulas are the following:

(1) Prey population stops changing when $$ P = \frac{r}{a} $$
(2) Predator population stops changing when $$ N = \frac{m}{(ba)}$$

These are the formulas that I will use to determine community size (J).

Additionally, the formula for the per-capita mortality rate due to predation is $$ Predation pressure = aP $$

From here, we can derive the formula for the predation probability: $$ p_{\text{pred}} = 1 - e^{-aP\Delta t} $$

However, this formula requires an input for Δt (length of a single time step). Here, I will assume that one Lotka-Volterra time unit corresponds to one generation. As previously established, the neutral model considers that there are J/2 time steps per generation. Thus the length of a time step in the Lotka-Volterra model is $ \frac{1}{\frac{J}{2}}  = \frac{2}{J}$.
Doing this allows for the per-capita mortality rate (with continuous time scale) to be converted into a predation probability (with discrete time scale) for each time step in the neutral model.

*Sources*:
- https://rpubs.com/hankstevens/LVpredpreyIR

### Step 1 - finding ecological parameters for the LV model

Here, I will use the parameters from Kay and Knowlton (2015):

| Parameter | Value |
|---|---:|
| r| 4.92 |
| a | 0.753 |
| b | 0.0022 |
| m | 0.089 |


Note: paper only looks at one prey species, need to ask the instructor's opinion. 

### Step 2 - Setting up the Lotka-Volterra

I will set up the formulae from Step 0 in R and solve for them.

**Outputs**
- Prey population size = 53
- Predator population size = 7
- Predation probability = 0.167

Note: I need to decided whether community size J should be the prey population size and equilibirum or if I should add the predator population size at equilibrium to it too. 

### Next steps

Introduce predation to the neutral model from Part 2.per

### AI use
I asked AI to help me understand how to determine an appropriate time-step conversion between the continuous Lotka-Volterra model and the discrete time-step neutral model. It gave me the conversion by Wilson (2000).

### Sources

- Kay, S., Powell, J. and Knowlton, F. (2015) “Canid Social Structure and Density Dependence Improve Predator-Prey Models of Canis latrans and Lepus californicus in Curlew Valley, UT,” Open Journal of Ecology, 05(04), pp. 120–135. Available at: https://doi.org/10.4236/oje.2015.54011.
- Wilson, W. (2000) Simulating Ecological and Evolutionary Systems in C. 1st ed. Cambridge University Press. Available at: https://doi.org/10.1017/CBO9780511623424.

## Diary entry 8: 03/12/2026 - 23:00

Today, I will begin working on Step 3 and 4 of the flowchart, focusing on introducing predation into the neutral model and investigating its effects on species richness.

### Step 3 and 4

From Step 2, I have obtained the equilibrium population sizes of both prey and predators, under the Lotka-Volterra with parameters values obtained from the literature.

For the neutral model into which I will introduce predation, I will use the equilibrium prey population size as the community size (J), as this is the community of interest in this project. I will then incorporate predation as an additional source of mortality. However, I will explore the possibility that predation is non-random, with predators preferentially selecting more abundant prey species (prey switching). I will thus set three levels of prey-switching strength: random predation, moderate prey-switching, high prey-switching. Here, prey-switching refers to predators selecting prey based on their abundance (select for more abundant prey).

The predation probability calculated from the Lotka-Volterra model will represent the intermediate predation treatments, while the control treatment will have a predation probability of 0. I will also include a high predation treatment, which will be twice the intermediate predation probability.

Moreover, to increase the realism of the model, I will introduce immigration as the source of new species into the community, rather than speciation.

To include predation into the sim_one_generation() function, I will add a stochastic predation event at each time step. Background mortality will remain unchanged (one randomly selected individual will die each time step). Additionally, there will be a probability (predation probability) that an additional individual dies as a result of predation. 

I will keep the replacement mechanism consistent with the neutral model, regardless of the cause of death (neutral recruitment process)

Finally, I will run the simulation across all combinations of prey-switching strength  and predation pressure treatments.


### Step 4

For this step, I will initially focus on investigating species richness.

I will adapt the code that processes the simulation results into species richness metrics from Part 2 for the new data stcucture.
I will then do so for the plotting code too, and run them..

**Expected results**

- Increasing predation pressure will result in higher species richness
- Increasing predator switiching strength will also result in higher species richness

**Outputs**
Higher predation probability was indeed linked to higher species richness. However, this was only the case when predation was not random. Indeed, when predation was not selective, differences in species richness across predation pressure treatments were relatively small. As switching strength increased though, so did the effect of predation on species richness.


| Switching strength | Predation treatment | Mean richness | SD | SE |
|---|---|---:|---:|---:|
| Weak | Control | 13.2 | 2.61 | 0.0176 |
| Weak | Intermediate | 14.7 | 2.67 | 0.0180 |
| Weak | High | 15.6 | 2.65 | 0.0178 |
| Intermediate | Control | 13.0 | 2.67 | 0.0180 |
| Intermediate | Intermediate | 15.4 | 2.70 | 0.0182 |
| Intermediate | High | 16.8 | 2.63 | 0.0178 |
| Strong | Control | 13.2 | 2.69 | 0.0181 |
| Strong | Intermediate | 16.1 | 2.70 | 0.0182 |
| Strong | High | 18.0 | 2.69 | 0.0181 |

### Next steps
- Investigate SAD and species evenness
- Interpret the results 

## Diary entry 9: 04/12/2026 - 21:30

Today, I will start investigating SADs and species evenness (Step 4 of the flowchart)  of my simulation's results. However, to do so, I first need to adapt my method of calculating burn-in period.

### AI use of yesterday 

I explained my aims and the next steps of my project to AI and asked it to help me implement the different elements into my already existing code, while maintaining its structure.


### Step 4 - continued

#### Calculating burn-in period

In the neutral model from Part 2,  I defined burn-in as the generation at which all individuals descended from the same ancestor. To do so, I assigned unique ancestral IDs to each individual in the initial community, implemented that each offspring inherited its parent's ancestral ID, and tracked those across generations until only one ancestral ID was left in the community. However, as I will use immigration rather than speciation in the model here, new ancestral IDs will be introduced into the community through immigration. Thus, I can't rely on my previous burn-in calculation method here.

Therefore, I will define burn-in as the first generation at which no more than one ancestral lineage originating from the initial local community remains. Thus, individuals can either descend from this single initial ancestral lineage or from lineages introduced through immigration.

I will first design my code to determine burn-in this way and, if time allows, will alter this into a coalescence method.

Biggest adaptations I made:  
- added initial_lineages to track how many ancestral lineages from the initial community 
- added a condition where burn-in was reached when initial_lineages <= 1
- added initial_ancestry_results to store the number of surviving initial ancestral lineages throughout the simulation

#### Metacommunity model 

Rather than drawing individuals from a random metacommunity, I will create a metacommunity using the neutral model from Part 2.
However, I will only run the simulations up to the burn-in generation (using the burn-in calculation from above). I will then store the community composition at burn-in and use it as the metacommunity for Part 3.

However, in this step, I will have to ensure that newly created species during speciation events in the metacommunity do not receive IDs that overlap with those already present in the local community 

```next_species_id <- max(
    c(community, regional_community)
) + 1
```

Additionally, I will set the ancestral IDs for the metacommunity to be different than those of the local community (community of interest in Part 3).


*Note*: I should consider whether initial species in the local community are a sample from the species of the metacommunity, have some overlap but some unique species, or are completely different. 

#### Spatial abundance distributions

Having adapted my burn-in calculation method to the new model, I can now calculate the SADs once the communities (different treatments) have reached equilibrium. To do so, I will adapt the code from Part 2 to the current model.

*Note*: I will consider the burn-in for each prey-switching treatment to be the largest burn in of the three simulations (predation pressure treatments) of that prey-switching treatment.

#### Diversity measurements

The main aim of my research question was to look at measures of diversity of communities, and how adding predation alters these. I found that an optimised way to do so (in comparison to just looking at species richness and SADs) is to also calculate Hill numbers. Hill numbers provide a framework that unifies several biodiversity metrics into one expression (Broms et al., 2015):

**Hill q = 0, species richness**

$$
{}^0D = S
$$

**Hill q = 1, exponential Shannon diversity**

$$
{}^1D = \exp\left(-\sum_{i=1}^{S} p_i \ln(p_i)\right)
$$

**Hill q = 2, inverse Simpson diversity**

$$
{}^2D = \frac{1}{\sum_{i=1}^{S} p_i^2}
$$

Where:

- \(S\) = Number of species.
- \(p_i\) = Relative abundance of species \(i\).

I will, with the help of AI, create a code calculating these metrics for the different prey-switching and predator pressure treatments, and try to plot these results.

### Next steps:
- Look at the results from the SAD analysis and the Hill number analyses and interpret them
- Consider species ID attribution for the local community 
- Change burn-in period calculation to coalescence method
- Alter code to be run on HPC

### Sources:
Broms, K.M., Hooten, M.B. and Fitzpatrick, R.M. (2015) “Accounting for imperfect detection in Hill numbers for biodiversity studies,” Methods in Ecology and Evolution. Edited by R.B. O’Hara, 6(1), pp. 99–108. Available at: https://doi.org/10.1111/2041-210X.12296.

### AI Use 
Similarly to yesterday, I provided my aims and workflow to AI, and asked it to help me adapt my existing code accordingly.

## Diary entry 10: 07/12/2026 - 22:45

### Revisiting part 1

Here, I will revisit the Part 1 scripts, focusing on improving their organisation and naming, and ensuring that they can be run using source(). I will then start working on the stretch goal of Part 1.


**Stretch goal**

*Background* 

So far, the model has incorporated demographic stochasticity. However, another important source of stochasticity in population ecology is environmental variation. Indeed, environmental conditions can influence processes such as survival, growth, and reproduction. For instance, unfavourable environmental conditions may cause food resources to be limited. When this happens, individuals' fitness decreases, leading to lower survival, growth, and reproductive success.

*Implementation*

Thus, I will incorporate environmental stochasticity into the model, alongside the demographic stochasticity that was already implemented.

To do so, environmental conditions will be represented by an environmental multiplier. Here, I will set the default environmental standard deviation at 0.15, and the multiplier will be drawn from a lognormal distribution, ensuring that the multiplier is always positive. I will then use the multiplier to adjust the growth matrix and recruitment probability, representing the influence of environmental conditions.

I will create a separate script (environmental.R) that will contain the functions required to introduce the environmental stochasticity:

| Function | Purpose |
|---|---|
| `environmental_conditions()` | Generates a random environmental multiplier (from lognormal distribution), reflecting environmental conditions |
| `environmental_growth()` | Adjusts the growth matrix according to environmental conditions, capping total growth probability at 1 |
| `environmental_recruitment()` | Adjusts recruitment probability according to environmental conditions, also capping at 1 |
| `environmental_stochastic_step()` | Simulates one time step incorporating both demographic and environmental stochasticity |
| `environmental_stochastic_simulation()` | Runs the population simulation over multiple time steps. |

I will then:
- Source this script in part1_simulate_panela.R 
- Duplicate the existing stochastic simulation function and modify one version to incorporate environmetnal stochasticity
- Generate the population trajectories for the new model 
- Update the plotting script so that I can compare the deterministic model, the demographic stochasticity model, and the demographic + environmental stochasticity model trajectories


**Questions**

- How many stochastic trajectories should I include for panel A?
- Should I include environmental stochasiticty in panel B?

### AI use: 
For this part, I gave AI my existing functions for stochastic modelling, explained my reasoning and objectives, and worked through updating the functions and plotting to incorporate environmental stochasticity 


## Diary entry 11: 09/12/2026 

Today, I will focus on incorporating environmental stochasticity into panel B of part 1, writing up my results, and polishing my plots.

### Part 3

#### Flowchart

I created a flowchart of my model and workflow for Part 3 in Markdown. 

```mermaid
flowchart TD
    A["Lotka–Volterra model"]
    --> B["Estimate equilibrium prey size (J)<br/>and predation probability"]

    C["Neutral metacommunity"]
    --> D["Fixed regional species pool"]

    B --> E["Neutral local community model"]
    D --> E

    E --> F["Predation pressure<br/>Control / Intermediate / High"]
    F --> G["Prey switching<br/>Random / Intermediate / Strong"]
    G --> H["Time steps"]

    H --> I

    subgraph Dynamics["Community dynamics"]
        direction LR
        I["Background mortality"]
        --> J["Additional predation mortality<br/>Depending on predation pressure"]
        --> K["Prey selection<br/>Based on switching strength"]
        --> L["Replacement<br/>Immigration or reproduction"]
    end

    L --> H
    H --> M["HPC simulations<br/>100 jobs × 10 replicates<br/>9 treatments per replicate<br/>22,000 generations"]
    M --> N["Exclude burn-in period"]
    N --> O["Hill numbers (every 10 generations)"]
    O --> P["Compare diversity across<br/>predation and switching treatments"]
```
I then create a script ```part3_flowchart.R``` that uses base R to recreate this flowchart and save it as a PNG file. 

#### Plot
I also polished the final plot (```part3_plot.R```) by adjusting text font sizes, spacing, and the colour scheme (set it to be colour-blind friendly). 

### Part 1

#### Environmnetal stochasticity 

I added environmental stochasticity to Panel B simulations by incorporating it into the simulation script (```part1_simulate_panelb.R```), in a similar way as in ```part1_simulate_panela.R```. I then updated the script to simulate demographic stochasticity as well as combined demographic and environmental stochasticity. I then submitted the simulation script to the HPC cluster.

By adjusting the panel B part of the plotting script (```part1_plot.R```), I calculated the mean extinction probabilities and SEs for the new simulations, as well as the previous ones (just demographic stochasticity), plotted them, and compared extinction probabilities under the different stochasticity conditions.

As expected, adding environmental stochasticity increases extinction risk in smaller populations.


#### Environmental stocahsticity function testing

With the help of AI, I created a testing script for the functions defined in ```environmental.R```. Here, I tested 
- environmental multipliers 
- adjustment of the growth matrix 
- adjustment of recruitment probabilities
- combination of demographic and environmetnal stochasticity
- simulation of environmental stochasitcity under normal and extreme parameters and conditions

### AI Use
Here, I asked AI to help incorporate environmental stochasticity in the Panel B scripts in a similar way as for the Panel A scripts. I also asked it to adapt my functions, according to my needs. Lastly, I asked it to help me create a test script for the ```environmental.R``` functions.