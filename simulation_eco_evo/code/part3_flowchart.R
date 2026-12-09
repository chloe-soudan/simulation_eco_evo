# !/usr/bin/env Rscript
# chloe.soudan26@imperial.ac.uk
# Script: part3_flowchart.R
# Descr: A4 portrait base R flowchart of the part 3 microproject
# December 2026

draw_box <- function(x, y, label, width, height,
                     fill = "#F5F7FA", border = "#334155") {
  rect(
    x - width / 2, y - height / 2,
    x + width / 2, y + height / 2,
    col = fill, border = border, lwd = 1.1
  )
  text(x, y, labels = label, cex = 1, col = "#172033")
}

draw_arrow <- function(x0, y0, x1, y1) {
  arrows(
    x0, y0, x1, y1,
    length = 0.08, angle = 20, lwd = 1,
    col = "#64748B"
  )
}

draw_flowchart <- function() {
  par(
    mai = rep(0.18, 4), ps = 12, cex = 1,
    family = "sans", xaxs = "i", yaxs = "i"
  )
  plot.new()
  plot.window(
    xlim = c(0, 7.91), ylim = c(0, 11.33),
    xaxs = "i", yaxs = "i", asp = 1
  )

  center <- 3.955

  # Independent Lotka-Volterra and metacommunity paths converge on the model.
  draw_arrow(1.95, 10.10, 1.95, 9.79)
  draw_arrow(5.96, 10.10, 5.96, 9.79)
  draw_box(1.95, 10.35, "Lotka-Volterra model", 3.45, 0.5,
           fill = "#E8F1FA")
  draw_box(
    1.95, 9.45,
    "Estimate equilibrium prey size (J)\nand predation probability",
    3.45, 0.65, fill = "#E8F1FA"
  )
  draw_box(5.96, 10.35, "Neutral metacommunity", 3.45, 0.5,
           fill = "#EDF4E8")
  draw_box(5.96, 9.45, "Fixed regional species pool", 3.45, 0.65,
           fill = "#EDF4E8")

  segments(1.95, 9.12, 1.95, 8.88, col = "#64748B")
  segments(1.95, 8.88, center, 8.88, col = "#64748B")
  segments(5.96, 9.12, 5.96, 8.88, col = "#64748B")
  segments(5.96, 8.88, center, 8.88, col = "#64748B")
  draw_arrow(center, 8.88, center, 8.44)
  draw_box(center, 8.13, "Neutral local community model", 5.8, 0.58,
           fill = "#F2F4F7")

  # Treatment choices and time step.
  draw_arrow(center, 7.84, center, 7.62)
  draw_box(
    center, 7.28,
    "Predation pressure\nControl / Intermediate / High",
    5.8, 0.64, fill = "#FFF3D6"
  )
  draw_arrow(center, 6.96, center, 6.74)
  draw_box(
    center, 6.40,
    "Prey switching\nRandom / Intermediate / Strong",
    5.8, 0.64, fill = "#FFF3D6"
  )
  draw_arrow(center, 6.08, center, 5.90)
  draw_box(center, 5.65, "Time steps", 3.0, 0.5,
           fill = "#FFF3D6")

  # Community dynamics, with the replacement-to-time-step feedback loop.
  rect(0.48, 2.36, 7.43, 5.25, border = "#94A3B8", lwd = 1.1)
  text(0.65, 5.02, "Community dynamics", adj = c(0, 0.5),
       font = 2, cex = 0.9)

  # Time steps enter the dynamics, which then feed back to the next time step.
  draw_arrow(center, 5.40, center, 4.95)
  segments(6.905, 2.75, 7.12, 2.75, col = "#64748B")
  segments(7.12, 2.75, 7.12, 5.65, col = "#64748B")
  draw_arrow(7.12, 5.65, 5.48, 5.65)

  # Route HPC from the lower-left of Time steps, apart from the right-side loop.
  segments(2.455, 5.43, 0.20, 5.43, col = "#64748B")
  segments(0.20, 5.43, 0.20, 2.05, col = "#64748B")
  draw_arrow(0.20, 2.05, 0.455, 2.05)

  draw_box(center, 4.75, "Background mortality",
           5.9, 0.36, fill = "#F1ECF8")
  draw_arrow(center, 4.57, center, 4.31)
  draw_box(
    center, 4.10,
    "Additional predation mortality\nDepending on predation pressure",
    5.9, 0.42, fill = "#F1ECF8"
  )
  draw_arrow(center, 3.89, center, 3.66)
  draw_box(
    center, 3.45,
    "Prey selection\nBased on switching strength",
    5.9, 0.42, fill = "#F1ECF8"
  )
  draw_arrow(center, 3.24, center, 3.01)
  draw_box(
    center, 2.80,
    "Replacement\nImmigration or reproduction",
    5.9, 0.42, fill = "#F1ECF8"
  )

  # Simulation and diversity analysis.
  draw_box(
    center, 2.05,
    "HPC simulations (100 jobs x 10 replicates)\n9 treatments per replicate; 22,000 generations",
    7.0, 0.5, fill = "#E8F4F3"
  )
  draw_arrow(center, 1.80, center, 1.72)
  draw_box(center, 1.52, "Exclude burn-in period",
           5.4, 0.42, fill = "#E8F4F3")
  draw_arrow(center, 1.31, center, 1.20)
  draw_box(center, 0.98, "Hill numbers (every 10 generations)",
           6.0, 0.44, fill = "#E8F4F3")
  draw_arrow(center, 0.76, center, 0.65)
  draw_box(
    center, 0.32,
    "Compare diversity across predation\nand switching treatments",
    6.5, 0.58, fill = "#E8F4F3"
  )
}


write_a4_png <- function(path) {
  grDevices::png(
    filename = path,
    width = 8.27, height = 11.69, units = "in", res = 1200,
    pointsize = 12, bg = "white", type = "cairo",
    antialias = "gray"
  )
  on.exit(grDevices::dev.off(), add = TRUE)
  draw_flowchart()
}

output_dir <- "results"
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

pdf_path <- file.path(output_dir, "part3_flowchart.pdf")
svg_path <- file.path(output_dir, "part3_flowchart.svg")
png_path <- file.path(output_dir, "part3_flowchart.png")
if (interactive()) {
  draw_flowchart()
}

write_a4_png(png_path)