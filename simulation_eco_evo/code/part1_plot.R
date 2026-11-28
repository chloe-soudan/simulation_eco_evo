### !bin/Rscript
## chloe.soudan26@imperial.ac.uk
## Scientific computing and simulation for ecology and evolution
## Part one - full plot

library(dplyr)
library(ggplot2)

#### 0. Workspace set up ####
getwd()

#### 1. Loading the data ####

rda_files <- list.files(
  "data/RDA_results_cl20",
  pattern = "\\.RDA$",
  full.names = TRUE
)

# checking the number of files
length(rda_files)

# loading each file into a separata environment

data <- lapply(rda_files,function(f) {
    env <- new.env()
    load(f, envir = env)
    as.list(env)
})

names(data[[1]])

# Initial population size 
initial_pop_sizes <- c(3,10,30,100)
extinction_results <- data.frame()

for (i in seq_along(data)) {
    print(paste("Processing job", i, "of", length(data)))

    job <- data [[i]]$results

    for (pop_size in initial_pop_sizes) {

        simulations <- job[[as.character(pop_size)]]

        # sum of simulations that had extinction 
        extinct <- vapply(simulations, function(sim) {
            any(sim == 0)
        }, logical(1))
    
        # calculate extinction probability 
        extinction_prob <- sum(extinct)/40

        # store the results
        extinction_results <- rbind(
            extinction_results,
            data.frame(
                Initial_population_size = pop_size,
                Extinction_probability = extinction_prob
            )
        )
    }
}


# finding the mean probability 
mean_extinction_prob <- extinction_results %>%
    group_by(Initial_population_size) %>%
    summarise(
        mean = mean(Extinction_probability),
        sd = sd(Extinction_probability),
        n = n(),
        se = sd /sqrt(n)
    )


for job in data {
    for pop_size in intial_population_sizes {
    find how many of the simulations had extinction happen divided by 40
}}

- find average for each initial pop size
- create a data frame with each initial_pop_size and its average prob of extinction 

########### Plot panel b ###########

panelb <- ggplot(mean_extinction_prob,
              aes(x = Initial_population_size,
                  y = mean)) +

  geom_line(linewidth = 1, colour = "black") +

  geom_point(size = 3, colour = "black") +

  geom_errorbar(
    aes(ymin = pmax(0, mean - sd),
        ymax = pmin(1, mean + sd)),
    width = 2
  ) +

  scale_x_continuous(
    breaks = c(3, 10, 30, 100)
  ) +

  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2)
  ) +

  labs(
    x = "Initial population size",
    y = "Probability of extinction",
    title = "B. Stochastic model"
  ) +

  theme_classic()

print(panelb)

