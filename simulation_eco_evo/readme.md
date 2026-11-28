 
#### SIMULATION ECO EVO  ###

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

> Finding population distribution of next generation based on survival and maturation rates obtained from the growth matrix. I will use the deterministic_step() function from demographic.r but will name it 'deterministic_survival_maturation' as it computes the population distribution of the next generation based on the growth matrix and that I want my deterministic_step() function to also take into account offspring produced (see below).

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