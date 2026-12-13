# ==============================================================================
# 00_instalar_paquetes.R
# Instala los paquetes necesarios para reproducir el proyecto.
# Ejecutar una sola vez:  source("R/00_instalar_paquetes.R")
# ==============================================================================

paquetes <- c(
  "tidyverse",   # dplyr, readr, stringr, ggplot2...
  "tidymodels",  # recipes, workflows, parsnip, rsample, tune, yardstick
  "ranger",      # motor de random forest
  "here",        # rutas relativas al proyecto
  "knitr"        # tablas en el reporte
)

faltan <- paquetes[!paquetes %in% rownames(installed.packages())]
if (length(faltan) > 0) install.packages(faltan)

invisible(lapply(paquetes, library, character.only = TRUE))
cat("Paquetes listos:", paste(paquetes, collapse = ", "), "\n")

