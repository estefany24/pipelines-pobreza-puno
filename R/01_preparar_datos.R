# ==============================================================================
# 01_preparar_datos.R
# ------------------------------------------------------------------------------
# Une los módulos 100 (vivienda), 300 (educación) y 34 (Sumaria) de la
# ENAHO 2025, filtra el departamento de Puno (ubigeo 21xxxx) y genera una base
# a nivel de hogar.
#
# Uso (desde la raíz del proyecto, en Positron):
#   source("R/01_preparar_datos.R")
#
# Los CSV del INEI vienen separados por ';', en codificación latin-1 y con
# coma decimal (p. ej. factor07 = "87,28").
# ==============================================================================

library(dplyr)
library(readr)
library(stringr)

ruta_raw <- "data/raw"
ruta_out <- "data/processed/enaho_puno_2025.csv"
llaves   <- c("conglome", "vivienda", "hogar")

# --- Funciones auxiliares -----------------------------------------------------

leer_enaho <- function(archivo, columnas) {
  df <- read_delim(
    file.path(ruta_raw, archivo),
    delim = ";",
    locale = locale(encoding = "latin1", decimal_mark = ","),
    col_types = cols(.default = col_character()),
    show_col_types = FALSE
  )
  names(df) <- tolower(names(df))
  df |> select(all_of(columnas))
}

solo_puno <- function(df) {
  df |> filter(str_starts(str_pad(str_trim(ubigeo), 6, pad = "0"), "21"))
}

# Convierte texto a número: quita espacios, cambia coma decimal por punto
a_numero <- function(x) {
  x <- str_replace(str_trim(x), ",", ".")
  suppressWarnings(as.numeric(na_if(x, "")))
}

# --- Módulo 34: Sumaria (variable objetivo y composición del hogar) ----------
sumaria <- leer_enaho(
  "Sumaria-2025.csv",
  c(llaves, "ubigeo", "estrato", "pobreza", "mieperho", "percepho", "factor07")
) |> solo_puno()

# --- Módulo 100: características de la vivienda -------------------------------
vivienda <- leer_enaho(
  "Enaho01-2025-100.csv",
  c(llaves, "ubigeo", "p101", "p102", "p103", "p103a", "p104", "p110",
    "p111a", "p1121", "p113a", "p1141", "p1142", "p1144")
) |> solo_puno() |> select(-ubigeo)

# --- Módulo 300: educación del jefe de hogar (p203 == 1) ---------------------
jefe <- leer_enaho(
  "Enaho01A-2025-300.csv",
  c(llaves, "ubigeo", "codperso", "p203", "p207", "p208a", "p301a")
) |>
  solo_puno() |>
  filter(a_numero(p203) == 1) |>
  distinct(across(all_of(llaves)), .keep_all = TRUE) |>
  transmute(across(all_of(llaves)),
            sexo_jefe = p207, edad_jefe = p208a, educ_jefe = p301a)

# --- Unión a nivel de hogar ---------------------------------------------------
llaves_num <- function(df) df |> mutate(across(all_of(llaves), a_numero))

base <- sumaria |>
  llaves_num() |>
  left_join(llaves_num(vivienda), by = llaves) |>
  left_join(llaves_num(jefe),     by = llaves) |>
  mutate(across(-c(all_of(llaves), ubigeo), a_numero))

# --- Variables derivadas y nombres legibles -----------------------------------
base <- base |>
  mutate(
    ubigeo    = str_pad(str_trim(ubigeo), 6, pad = "0"),
    pobre     = as.integer(pobreza <= 2),                  # 1 = pobre (extremo o no extremo)
    area      = if_else(estrato <= 5, "urbano", "rural"),  # estratos 1-5 urbano, 6-8 rural
    provincia = str_sub(ubigeo, 1, 4)
  ) |>
  rename(
    tipo_vivienda      = p101,  material_paredes = p102, material_piso = p103,
    material_techo     = p103a, n_habitaciones   = p104, fuente_agua   = p110,
    desague            = p111a, electricidad     = p1121,
    combustible_cocina = p113a, telefono_fijo    = p1141, celular      = p1142,
    internet           = p1144, n_miembros       = mieperho,
    n_perceptores      = percepho
  ) |>
  select(-pobreza, -estrato)

# --- Guardar -----------------------------------------------------------------
dir.create(dirname(ruta_out), recursive = TRUE, showWarnings = FALSE)
write_csv(base, ruta_out)

cat(sprintf("Base guardada en %s: %d hogares x %d variables\n",
            ruta_out, nrow(base), ncol(base)))
cat(sprintf("Pobres: %d (%.1f%%)\n", sum(base$pobre), 100 * mean(base$pobre)))
