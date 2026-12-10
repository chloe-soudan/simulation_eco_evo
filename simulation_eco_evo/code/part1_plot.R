# !/bin/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part1_plot.R
# Descr: plotting panel A and B from the simulation results
# Course: Scientific computing and simulation for ecology and evolution

#############################
#### 0. Workspace set up ####

# Checking the working directory
getwd()

# Cleaning the workspace
rm(list=ls())
graphics.off()


# Loading the requited libraries
library(dplyr)
library(ggplot2)
library(patchwork)


cat("\n--- BEFORE LOADING ---\n")
print(ls())

load("data/panela_results.RDA")

cat("\n--- AFTER LOADING ---\n")
print(ls())

cat("\n--- CHECKING RESULTS ---\n")
print(exists("demographic_results"))



##############################
#### 1. Loading the data ####

## 1.1 Panel A simulation results

load("data/part1a_simulation_results.RDA")

## 1.2 Panel B simulation results
rda_files <- list.files(
  "data/part1b_simulation_results",
  pattern = "\\.RDA$",
  full.names = TRUE
)

# Checking that all 20 jobs were completed (should have 20 files)
if (length(rda_files) != 20) {
  stop("Expected 20 HPC result files. Check your simulation jobs.")
}

# Loading each file into a separate environment
hpc_data <- lapply(rda_files,function(f) {
    env <- new.env()
    load(f, envir = env)
    as.list(env)
})

#################################
#### 2. Calculation for panel b ####

## 2.1 Setting the initial population size 
initial_pop_sizes <- c(3,10,30,100)
initial_pop_sizes <- c(3, 10, 30, 100)

demographic_extinction_results <- data.frame()
demo_env_extinction_results <- data.frame()


## 2.2 Function to calculate extinction probabilities

for (i in seq_along(hpc_data)) {

  ## Demographic stochasticity
  job <- hpc_data[[i]]$demographic_results

  ## Demographic + environmental stochasticity
  env_job <- hpc_data[[i]]$environmental_results

  for (pop_size in initial_pop_sizes) {

    # Demographic stochasticity
    simulations <- job[[as.character(pop_size)]]

    extinct <- vapply(simulations, function(sim) {
      any(sim == 0)
    }, logical(1))

    demographic_extinction_results <- rbind(
      demographic_extinction_results,
      data.frame(
        Initial_population_size = pop_size,
        Extinct = extinct
      )
    )


    # Demographic + environmental stochasticity
    simulations <- env_job[[as.character(pop_size)]]

    extinct <- vapply(simulations, function(sim) {
      any(sim == 0)
    }, logical(1))

    demo_env_extinction_results <- rbind(
      demo_env_extinction_results,
      data.frame(
        Initial_population_size = pop_size,
        Extinct = extinct
      )
    )
  }
}
## 2.3 Calculating mean extinction probability and SE for each initial population size

# Demographic stochasticity

mean_extinction_prob <- demographic_extinction_results %>%
  group_by(Initial_population_size) %>%
  summarise(
    total_simulations = n(),
    total_extinctions = sum(Extinct),
    extinction_probability = total_extinctions / total_simulations,
    SE = sqrt(
      extinction_probability * (1 - extinction_probability) /
        total_simulations
    )
  )

# Demographic + environmental stochasticity

mean_demo_env_extinction_prob <- demo_env_extinction_results %>%
  group_by(Initial_population_size) %>%
  summarise(
    total_simulations = n(),
    total_extinctions = sum(Extinct),
    extinction_probability = total_extinctions / total_simulations,
    SE = sqrt(
      extinction_probability * (1 - extinction_probability) /
        total_simulations
    )
  )

############################################
#### 3. Plotting panel A ###################
############################################

panela <- ggplot()


# 1. Deterministic lines
panela <- panela +
  geom_line(
    aes(
      x = 0:24,
      y = log(det_results[["10"]]),
      colour = "10",
      linetype = "Deterministic"
    ),
    linewidth = 1.2
  ) +
  geom_line(
    aes(
      x = 0:24,
      y = log(det_results[["100"]]),
      colour = "100",
      linetype = "Deterministic"
    ),
    linewidth = 1.2
  )


# 2. Demographic stochastic trajectories
for (j in 1:5) {

  panela <- panela +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop10 = log(demographic_results[["10"]][[j]])
      ),
      aes(
        x = Time,
        y = Pop10,
        colour = "10",
        linetype = "Demographic"
      ),
      alpha = 0.3,
      linewidth = 0.6
    ) +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop100 = log(demographic_results[["100"]][[j]])
      ),
      aes(
        x = Time,
        y = Pop100,
        colour = "100",
        linetype = "Demographic"
      ),
      alpha = 0.3,
      linewidth = 0.6
    )
}


# 3. Demographic + environmental stochastic trajectories
for (j in 1:5) {

  panela <- panela +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop10 = log(environmental_results[["10"]][[j]])
      ),
      aes(
        x = Time,
        y = Pop10,
        colour = "10",
        linetype = "Demographic + environmental"
      ),
      alpha = 0.8,
      linewidth = 0.9
    ) +
    geom_line(
      data = data.frame(
        Time = 0:24,
        Pop100 = log(environmental_results[["100"]][[j]])
      ),
      aes(
        x = Time,
        y = Pop100,
        colour = "100",
        linetype = "Demographic + environmental"
      ),
      alpha = 0.8,
      linewidth = 0.9
    )
}


# 4. Formatting
panela <- panela +

  # Population size colours
  scale_colour_manual(
    name = "Initial population size",
    values = c(
      "10" = "blue",
      "100" = "red"
    ),
    labels = c(
      "10" = "10 adults",
      "100" = "100 adults"
    )
  ) +

  # Model type line styles
  # Explicit legend order
  scale_linetype_manual(
    name = "Model type",

    breaks = c(
      "Deterministic",
      "Demographic",
      "Demographic + environmental"
    ),

    values = c(
      "Deterministic" = "solid",
      "Demographic" = "dashed",
      "Demographic + environmental" = "dotdash"
    ),

    labels = c(
      "Deterministic" = "Deterministic",
      "Demographic" = "Demographic stochasticity",
      "Demographic + environmental" =
        "Demographic + environmental stochasticity"
    )
  ) +

  # X axis
  scale_x_continuous(
    breaks = seq(0, 24, by = 4),
    limits = c(0, 24),
    expand = c(0, 0)
  ) +

  # Y axis
  scale_y_continuous(
    breaks = log(c(5, 10, 20, 50, 100, 200, 400)),
    labels = c("5", "10", "20", "50", "100", "200", "400")
  ) +

  # Axis labels and title
  labs(
    x = "Time steps",
    y = "Population size (log scale)",
    title = "A. Population trajectories across different population sizes"
  ) +

  # Legend arrangement
  guides(
    colour = guide_legend(
      order = 1,
      ncol = 1,
      byrow = TRUE,
      title.position = "top",
      title.hjust = 0
    ),

    linetype = guide_legend(
      order = 2,
      ncol = 1,
      byrow = TRUE,
      title.position = "top",
      title.hjust = 0,
      title.theme = element_text(
        size = 11,
        margin = margin(t = 10)
      )
    )
  ) +

  # Theme
  theme_classic(base_size = 12) +

  theme(

    # Legend
    legend.position = c(0.35, 1.07),
    legend.direction = "horizontal",
    legend.box = "horizontal",
    legend.box.just = "left",

    # Legend font size
    legend.text = element_text(size = 11),
    legend.title = element_text(size = 11),

    legend.spacing.x = unit(12, "pt"),
    legend.spacing.y = unit(1, "pt"),
    legend.key.height = unit(0.35, "cm"),
    legend.key.width = unit(0.7, "cm"),
    legend.margin = margin(2, 2, 2, 2),

    # Transparent legend background
    legend.background = element_rect(
      fill = "transparent",
      colour = NA
    ),

    legend.key = element_rect(
      fill = "transparent",
      colour = NA
    ),

    # Plot title
    plot.title = element_text(
      face = "bold",
      size = 12,
      margin = margin(b = 45)
    ),

    # Axis text
    axis.title = element_text(size = 12),
    axis.text = element_text(size = 12),

    # Background
    panel.background = element_rect(
      fill = "white",
      colour = NA
    ),

    plot.background = element_rect(
      fill = "white",
      colour = NA
    ),

    panel.grid = element_blank()
  )


############################################
#### 4. Plotting panel B ###################
############################################

ymax <- max(
  mean_extinction_prob$extinction_probability +
    mean_extinction_prob$SE,

  mean_demo_env_extinction_prob$extinction_probability +
    mean_demo_env_extinction_prob$SE
) * 1.1


panelb <- ggplot(
  mean_extinction_prob,
  aes(
    x = Initial_population_size,
    y = extinction_probability
  )
) +

  # Demographic stochasticity
  geom_line(
    aes(
      colour = "Demographic stochasticity",
      linetype = "Demographic stochasticity"
    ),
    linewidth = 1
  ) +

  geom_point(
    aes(
      colour = "Demographic stochasticity"
    ),
    size = 3
  ) +

  geom_errorbar(
    aes(
      ymin = pmax(0, extinction_probability - SE),
      ymax = pmin(1, extinction_probability + SE)
    ),
    width = 0.07,
    colour = "black"
  ) +

  # Demographic + environmental stochasticity
  geom_line(
    data = mean_demo_env_extinction_prob,
    aes(
      x = Initial_population_size,
      y = extinction_probability,
      colour = "Demographic + environmental stochasticity",
      linetype = "Demographic + environmental stochasticity"
    ),
    linewidth = 1
  ) +

  geom_point(
    data = mean_demo_env_extinction_prob,
    aes(
      x = Initial_population_size,
      y = extinction_probability,
      colour = "Demographic + environmental stochasticity"
    ),
    size = 3
  ) +

  geom_errorbar(
    data = mean_demo_env_extinction_prob,
    aes(
      x = Initial_population_size,
      ymin = pmax(0, extinction_probability - SE),
      ymax = pmin(1, extinction_probability + SE)
    ),
    width = 0.07,
    colour = "#18b918"
  ) +

  # Colours
  scale_colour_manual(
    values = c(
      "Demographic stochasticity" = "black",
      "Demographic + environmental stochasticity" = "#18b918"
    )
  ) +

  # Line types
  scale_linetype_manual(
    values = c(
      "Demographic stochasticity" = "solid",
      "Demographic + environmental stochasticity" = "dotdash"
    )
  ) +

  # X axis
  scale_x_log10(
    breaks = c(3, 10, 30, 100),
    labels = c("3", "10", "30", "100")
  ) +

  # Y axis
  scale_y_continuous(
    limits = c(0, ymax),
    breaks = seq(0, 1, 0.2)
  ) +

  # Axis labels and title
  labs(
    x = "Initial population size (log scale)",
    y = "Probability of extinction",
    title = "B. Probability of extinction across different initial population sizes"
  ) +

  # Legend
  guides(
    colour = guide_legend(
      override.aes = list(
        linetype = c("solid", "dotdash"),
        shape = c(16, 16)
      )
    ),
    linetype = "none"
  ) +

  theme_classic(base_size = 12) +

  theme(

    # Plot title
    plot.title = element_text(
      face = "bold",
      size = 12
    ),

    # Axis text
    axis.title = element_text(size = 12),
    axis.text = element_text(size = 12),

    # Legend font size
    legend.text = element_text(size = 11),

    # Remove legend title
    legend.title = element_blank(),

    # Background
    panel.background = element_rect(
      fill = "white",
      colour = NA
    ),

    plot.background = element_rect(
      fill = "white",
      colour = NA
    ),

    panel.grid = element_blank(),

    # Legend position
    legend.position = "bottom"
  )


############################################
#### 5. Combine panels #####################
############################################

figure_caption <- stringr::str_wrap(
  paste(""),
  width = 125
)


# Combine panels
final_figure <- (panela / panelb) +

  plot_layout(
    heights = c(1.2, 1)
  ) +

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


##################################
#### 6. Saving the final plot ####

# Creating the data folder if it doesn't already exist
if (!dir.exists("results")) {
  dir.create("results")
}


# Saving the figure as PNG
ggsave(
  filename = "results/part1_plot.png",
  plot = final_figure,
  width = 8.27,
  height = 11.69,
  units = "in",
  device = "png"
)

# Saving the figure as PDF
ggsave(
  filename = "results/part1_plot.pdf",
  plot = final_figure,
  width = 8.27,
  height = 11.69,
  units = "in",
  device = "pdf"
)

