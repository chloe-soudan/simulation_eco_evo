 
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