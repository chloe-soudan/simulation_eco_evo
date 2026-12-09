# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_plot.R
# Descr: Calculating and lotting the results of the simulations
# December 2026

############################
#### 0. Workspace setup ####
############################

rm(list = ls())

library(tidyverse)
library(ggplot2)
library(patchwork)
library(dplyr)


################################################
#### 1. Loading HPC simulation results #########
################################################
results_dir <- "data/simulation_results_hpc"

result_files <- list.files(
    results_dir,
    pattern = "^simulation_results_hpc_iter[0-9]+\\.RData$",
    full.names = TRUE
)

if (length(result_files) == 0) {
    stop("No HPC result files found. Check results_dir.")
}


# Initialise result lists

hill_results <- list()
richness_results <- list()
ancestry_results <- list()
initial_ancestry_results <- list()

# Load individual replicate files

for (file in result_files) {

    replicate_id <- as.integer(
        sub(
            "simulation_results_hpc_iter([0-9]+)\\.RData",
            "\\1",
            basename(file)
        )
    )

    env <- new.env()

    load(file, envir = env)


    # Rename replicate IDs

    rename_results <- function(x, replicate_id) {

        names(x) <- sub(
            "_rep[0-9]+$",
            paste0("_rep", replicate_id),
            names(x)
        )

        x
    }


    # Combine results

    hill_results <- c(
        hill_results,
        rename_results(env$hill_results, replicate_id)
    )

    richness_results <- c(
        richness_results,
        rename_results(env$richness_results, replicate_id)
    )

    ancestry_results <- c(
        ancestry_results,
        rename_results(env$ancestry_results, replicate_id)
    )

    initial_ancestry_results <- c(
        initial_ancestry_results,
        rename_results(env$initial_ancestry_results, replicate_id)
    )

}

# Check number of loaded replicates
if (length(result_files) == 1000) {
  cat("SUCCESS: Exactly 1000 replicates loaded.\n")
} else {
  cat("ERROR: Expected 1000 replicates, but found",
      length(result_files), "\n")
}

# Check number of treatment combinations
if (length(hill_results) == 9000) {
  cat("SUCCESS: Exactly 9000 treatment combinations loaded.\n")
} else {
  cat("ERROR: Expected 9000 treatment combinations, but found",
      length(hill_results), "\n")
}

################################################
#### 2. Combining Hill diversity results #######
################################################

hill_df <- bind_rows(
    hill_results,
    .id = "simulation"
) %>%

    separate(
        simulation,
        into = c(
            "condition",
            "treatment",
            "immigration",
            "switching",
            "rep"
        ),
        sep = "_"
    )

################################################
#### 3. Temporal averages per replicate ########
################################################

hill_replicate_summary <- hill_df %>%

    group_by(
        condition,
        treatment,
        immigration,
        switching,
        rep
    ) %>%

    summarise(

        Mean_q0 = mean(q0),
        Mean_q1 = mean(q1),
        Mean_q2 = mean(q2),

        .groups = "drop"
    )


################################################
#### 4. Summarising across replicates ###########
################################################

hill_summary <- hill_replicate_summary %>%

    group_by(
        switching,
        treatment
    ) %>%

    summarise(

        n_replicates = n(),

        SD_q0 = sd(Mean_q0),
        SE_q0 = SD_q0 / sqrt(n_replicates),
        Mean_q0 = mean(Mean_q0),

        SD_q1 = sd(Mean_q1),
        SE_q1 = SD_q1 / sqrt(n_replicates),
        Mean_q1 = mean(Mean_q1),

        SD_q2 = sd(Mean_q2),
        SE_q2 = SD_q2 / sqrt(n_replicates),
        Mean_q2 = mean(Mean_q2),

        .groups = "drop"
    )


print(hill_summary)

################################################
#### 5. Publication-ready results table ########
################################################

library(dplyr)

publication_table <- hill_summary %>%

    mutate(

        q0 = sprintf(
            "%.2f ± %.2f",
            Mean_q0,
            SD_q0
        ),

        q1 = sprintf(
            "%.2f ± %.2f",
            Mean_q1,
            SD_q1
        ),

        q2 = sprintf(
            "%.2f ± %.2f",
            Mean_q2,
            SD_q2
        )

    ) %>%

    select(
        switching,
        treatment,
        n_replicates,
        q0,
        q1,
        q2
    ) %>%

    arrange(

        factor(
            switching,
            levels = c(
                "Random",
                "Intermediate",
                "Strong"
            )
        ),

        factor(
            treatment,
            levels = c(
                "Control",
                "Intermediate",
                "High"
            )
        )
    ) %>%

    rename(

        `Prey-switching strength` = switching,

        `Predation treatment` = treatment,

        `Number of replicates` = n_replicates,

        `Hill diversity (q = 0)` = q0,

        `Hill diversity (q = 1)` = q1,

        `Hill diversity (q = 2)` = q2
    )


print(
    publication_table,
    n = Inf,
    width = Inf
)


################################################
#### 6. Creating Hill diversity summary table ###
################################################

hill_table <- hill_summary %>%

    mutate(

        q0 = paste0(
            round(Mean_q0, 2),
            " ± ",
            round(SD_q0, 2)
        ),

        q1 = paste0(
            round(Mean_q1, 2),
            " ± ",
            round(SD_q1, 2)
        ),

        q2 = paste0(
            round(Mean_q2, 2),
            " ± ",
            round(SD_q2, 2)
        )

    ) %>%

    select(
        switching,
        treatment,
        n_replicates,
        q0,
        q1,
        q2
    ) %>%

    arrange(

        factor(
            switching,
            levels = c(
                "Random",
                "Intermediate",
                "Strong"
            )
        ),

        factor(
            treatment,
            levels = c(
                "Control",
                "Intermediate",
                "High"
            )
        )
    )


print(hill_table)


################################################
#### 7. Preparing data for plotting ############

hill_plot_df <- hill_summary %>%

    pivot_longer(

        cols = c(
            Mean_q0, Mean_q1, Mean_q2,
            SE_q0, SE_q1, SE_q2,
            SD_q0, SD_q1, SD_q2
        ),

        names_to = c(".value", "Hill_number"),

        names_pattern = "(Mean|SE|SD)_(q[012])"

    ) %>%

    mutate(

        Hill_number = factor(
            Hill_number,
            levels = c("q0", "q1", "q2"),
            labels = c("q0: Species richness",
                       "q1: Shannon diversity",
                       "q2: Simpson diversity")
        ),

        switching = factor(
            switching,
            levels = c("Random", "Intermediate", "Strong")
        ),

        treatment = factor(
            treatment,
            levels = c("Control", "Intermediate", "High")
        ),

        # Labels displayed above bars
        label = sprintf("%.2f\n± %.2f", Mean, SE)

    )

################################################
#### 8. Plotting Hill diversity #################
################################################

y_max <- ceiling(
    max(
        hill_plot_df$Mean + hill_plot_df$SE,
        na.rm = TRUE
    ) * 1.15
)

panel_hill <- ggplot(
    hill_plot_df,
    aes(
        x = switching,
        y = Mean,
        fill = treatment
    )
) +

    geom_col(
        position = position_dodge(width = 0.8),
        width = 0.7
    ) +

    geom_errorbar(
        aes(
            ymin = pmax(0, Mean - SE),
            ymax = Mean + SE
        ),
        position = position_dodge(width = 0.8),
        width = 0.2
    ) +

    scale_fill_manual(
        values = c(
            "Control" = "#8C9DAA",
            "Intermediate" = "#79B7B0",
            "High" = "#D69A76"
        )
    ) +

    facet_wrap(
        ~ Hill_number,
        nrow = 1,
        scales = "fixed"
    ) +

    scale_y_continuous(
        limits = c(0, y_max),
        breaks = scales::pretty_breaks(n = 6),
        expand = expansion(mult = c(0, 0.02))
    ) +

    labs(
        x = "Prey-switching strength",
        y = "Effective number of species",
        fill = "Predation treatment"
    ) +

    theme_classic(base_size = 12) +

    theme(
        strip.text = element_text(face = "bold", size = 12),
        axis.title = element_text(size = 12),
        axis.title.x = element_text(
            size = 12,
            margin = margin(t = 5)
        ),
        axis.text = element_text(size = 12),

        plot.margin = margin(t = 5, r = 15, b = 5, l = 5),

        legend.position = "bottom",
        legend.direction = "horizontal",
        legend.title = element_text(size = 12),
        legend.text = element_text(size = 12),
        legend.key.height = unit(0.5, "cm"),
        legend.key.width = unit(0.8, "cm"),
        legend.spacing.y = unit(2, "pt"),

        legend.background = element_rect(
            fill = "white",
            colour = NA
        ),

        legend.key = element_blank(),

        axis.text.x = element_text(
            size = 11,
            margin = margin(t = 5)
        ),

        axis.text.y = element_text(
            size = 12,
            margin = margin(r = 5)
        ),

        panel.grid = element_blank()
    )


print(panel_hill)


################################################
#### 9. Saving results and figures ############
################################################

results_dir <- "results"

dir.create(
    results_dir,
    showWarnings = FALSE,
    recursive = TRUE
)

ggsave(
    filename = file.path(
        results_dir,
        "part3_plot.pdf"
    ),
    plot = panel_hill,
    width = 21,
    height = 14.85,
    units = "cm",
    device = grDevices::cairo_pdf
)
