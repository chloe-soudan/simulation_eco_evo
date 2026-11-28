### !bin/Rscript
## chloe.soudan26@imperial.ac.uk
## Scientific computing and simulation for ecology and evolution
## Part one - full plot

library(dplyr)
library(ggplot2)
library(patchwork)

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
        # store the results
        extinction_results <- rbind(
            extinction_results,
            data.frame(
                Initial_population_size = pop_size,
                Extinct = extinct
            )
        )
    }
}

# Calculate mean extintionc proability and SE 

mean_extinction_prob <- extinction_results %>%
    group_by(Initial_population_size) %>%
    summarise(
        total_simulations = n(),
        total_extinctions = sum(Extinct),
        extinction_probability = total_extinctions / total_simulations,
        SE = sqrt(
            extinction_probability * (1 - extinction_probability) /
            total_simulations))

########### Plot panel b ###########
panelb <- ggplot(mean_extinction_prob,
                 aes(x = Initial_population_size,
                     y = extinction_probability)) +

  geom_line(linewidth = 1, colour = "black") +

  geom_point(size = 3, colour = "black") +

  geom_errorbar(
    aes(ymin = pmax(0, extinction_probability - SE),
        ymax = pmin(1, extinction_probability + SE)),
    width = 0.1
  ) +

  scale_x_log10(
    breaks = c(3, 10, 30, 100),
    labels = c("3", "10", "30", "100")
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

  theme_classic(base_size = 12)

print(panelb)

##### Plotting ####

# Panel A
panela <- ggplot()

# Deterministic lines
panela <- panela +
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

  panela <- panela +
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

# Formatting
panela <- panela +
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

  scale_y_continuous(
    breaks = log(c(5, 10, 20, 50, 100, 200, 400)),
    labels = c("5", "10", "20", "50", "100", "200", "400")
  ) +

  labs(
    x = "Time steps",
    y = "Population size (log scale)",
    title = "A. Population trajectories across different population sizes"
  ) +
theme_classic(base_size = 12) +
theme(
  # Legend
  legend.position = c(0.30, 0.92),
  legend.direction = "vertical",
  legend.box = "horizontal",
  legend.text = element_text(size = 10),
  legend.title = element_text(size = 10),

  legend.spacing.x = unit(2, "pt"),
  legend.spacing.y = unit(1, "pt"),
  legend.key.height = unit(0.35, "cm"),
  legend.key.width = unit(0.6, "cm"),
  legend.margin = margin(2, 2, 2, 2),

  legend.background = element_rect(
    fill = "transparent",
    colour = NA
  ),
  legend.key = element_rect(
    fill = "transparent",
    colour = NA
  ),

  # Titles
  plot.title = element_text(
    face = "bold",
    size = 12
  ),

  # Axis text
  axis.title = element_text(size = 12),
  axis.text = element_text(size = 12),

  # Background
  panel.background = element_rect(fill = "white", colour = NA),
  plot.background = element_rect(fill = "white", colour = NA),
  panel.grid = element_blank()
)

print(panela)

# Panel B

ymax <- max(mean_extinction_prob$extinction_probability +
            mean_extinction_prob$SE)*1.1


panelb <- ggplot(mean_extinction_prob,
                 aes(x = Initial_population_size,
                     y = extinction_probability)) +

  geom_line(linewidth = 1, colour = "black") +

  geom_point(size = 3, colour = "black") +

  geom_errorbar(
    aes(ymin = pmax(0, extinction_probability - SE),
        ymax = pmin(1, extinction_probability + SE)),
    width = 0.1
  ) +

  scale_x_log10(
    breaks = c(3, 10, 30, 100),
    labels = c("3", "10", "30", "100")
  ) +

  scale_y_continuous(
    limits = c(0, ymax),
    breaks = seq(0, 1, 0.2)
  ) +

  labs(
    x = "Initial population size(log scale)",
    y = "Probability of extinction",
    title = "B. Probability of extinction across different initial population sizes"
  ) +

theme_classic(base_size = 12) +
theme(
  plot.title = element_text(
    face = "bold",
    size = 12
  ),
  axis.title = element_text(size = 12),
  axis.text = element_text(size = 12),
  panel.background = element_rect(fill = "white", colour = NA),
  plot.background = element_rect(fill = "white", colour = NA),
  panel.grid = element_blank()
)

print(panelb)

# Combined panels

figure_caption <- stringr::str_wrap(
  paste(
    "Figure 1. Population dynamics and extinction probability across different initial population sizes.",
    "(A) Population trajectories over 24 time steps under deterministic (solid lines) and stochastic (dashed lines) models, for populations with initial sizes of 10 (blue) and 100 (red) adults.",
    "(B) Probability of extinction within 120 time steps under the stochastic model, plotted against initial population size (logarithmic scale). Points represent extinction probabilities, and error bars indicate ±1 standard error, calculated from 800 simulations for each initial population size."
  ),
  width = 125
)


# Combine panels and add caption
final_figure <- (panela / panelb) +
  plot_layout(heights = c(1.2, 1)) +
plot_annotation(
  caption = figure_caption,
  theme = theme(
    plot.caption = element_text(
      size = 10.5,
      hjust = 0,
      lineheight = 1.2,
      margin = margin(t = 15)
    ),
    plot.caption.position = "plot"
  )
)


# Display the final figure in A4 format
dev.new(width = 8.27, height = 11.69)

print(final_figure)

# Saving the figure
ggsave(
  filename = "final_figure_A4.pdf",
  plot = final_figure,
  width = 8.27,
  height = 11.69,
  units = "in",
  device = "pdf"
)


