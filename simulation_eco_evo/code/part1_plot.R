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

## 1.1 Panel A simulation results

load("data/panela_results.RDA")

## 1.2 Panel B simulation results
rda_files <- list.files(
  "data/RDA_results_cl20",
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
extinction_results <- data.frame()

## 2.2 Function to calculate extinction probabilities
for (i in seq_along(hpc_data)) {

    job <- hpc_data [[i]]$results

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

## 2.3 Calculating mean extinction probability and SE for each initial population size

mean_extinction_prob <- extinction_results %>%
    group_by(Initial_population_size) %>% # groups by pop initial population size
    summarise(
        total_simulations = n(), # finds the total amount of simulation for that group
        total_extinctions = sum(Extinct), # find the amount of simulations for that group that results in extinction 
        extinction_probability = total_extinctions / total_simulations, 
        SE = sqrt(
            extinction_probability * (1 - extinction_probability) /
            total_simulations))



###############################
#### 3. Plotting panel A ####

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


# 3. Environmental + demographic stochastic trajectories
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
        linetype = "Environmental + demographic"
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
        linetype = "Environmental + demographic"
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
  scale_linetype_manual(
    name = "Model type",
    values = c(
      "Deterministic" = "solid",
      "Demographic" = "dashed",
      "Environmental + demographic" = "dotdash"
    ),
    labels = c(
      "Deterministic" = "Deterministic",
      "Demographic" = "Demographic stochasticity",
      "Environmental + demographic" =
        "Environmental + demographic stochasticity"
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
        margin = margin(t = 10)
      )
    )
  )+

  # Theme
  theme_classic(base_size = 12) +

  theme(

    # Legend
    legend.position = c(0.30, 1.04),
    legend.direction = "horizontal",
    legend.box = "horizontal",
    legend.box.just = "left",

    legend.text = element_text(size = 9),
    legend.title = element_text(size = 9),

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
      margin = margin(b = 35)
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

#########################
#### 4. Plot panel B ####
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

#################################
#### 5. Plot panels together ####

figure_caption <- stringr::str_wrap(
  paste(
    "" ),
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

dev.new(width = 8.27, height = 11.69)
print(final_figure)


##################################
#### 6. Saving the final plot ####

# Creating the data folder if it doesn't already exist
if (!dir.exists("results")) {
  dir.create("results")
}


# Saving the figure
ggsave(
  filename = "results/part1_plot.pdf",
  plot = final_figure,
  width = 8.27,
  height = 11.69,
  units = "in",
  device = "pdf"
)


