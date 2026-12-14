# Preprocesamiento con pipelines: pobreza en hogares de Puno (ENAHO 2025)

Proyecto del curso **Ciencia de Datos**: Ingeniería Estadística e Informática, Universidad Nacional del Altiplano de Puno (UNAP).
**Tema:** Preprocesamiento con pipelines
**Autora:** Lizbeth Estefany Caceres Tacora
**Lenguaje / IDE:** R, Positron
**Video:** [https://youtu.be/ZTvC_DASfIY](https://youtu.be/ZTvC_DASfIY)

---

## Objetivo

Mostrar cómo un **pipeline de preprocesamiento** organiza la imputación, la normalización y la codificación de variables junto con el modelo. En R se construye con `recipes` + `workflows` de **tidymodels**. El pipeline también **evita la fuga de datos (data leakage)**. El caso aplicado es la predicción de si un hogar del departamento de **Puno** es **pobre o no pobre**, con datos reales de la **ENAHO 2025** del INEI.

## Datos

| Módulo ENAHO | Archivo | Uso |
|---|---|---|
| 01: Características de la vivienda y del hogar | `Enaho01-2025-100.csv` | Material de vivienda, agua, desagüe, electricidad, combustible, telefonía, internet |
| 03: Educación | `Enaho01A-2025-300.csv` | Sexo, edad y nivel educativo del jefe de hogar |
| 34: Sumaria (variables calculadas) | `Sumaria-2025.csv` | Variable objetivo `pobreza`, número de miembros y perceptores, estrato |

- **Unidad de análisis:** hogar.
- **Ámbito:** departamento de Puno (`ubigeo` que empieza con `21`).
- **Tamaño:** 1 079 hogares. 30.8 % son pobres.
- **Variable objetivo:** `pobre` = 1 si el hogar es pobre extremo o pobre no extremo.
- Las variables de **gasto e ingreso se excluyen a propósito**. La pobreza monetaria se define a partir del gasto, así que usarlas como predictoras sería una fuga de información.

> Los archivos originales del INEI **no se incluyen en el repositorio**: el módulo 300 pesa más de 100 MB.
> Sí se incluye la base ya procesada `data/processed/enaho_puno_2025.csv`.

## Estructura del repositorio

```
pipelines-pobreza-puno/
├── data/
│   ├── raw/                      # CSV originales del INEI (no versionados)
│   └── processed/                # base de Puno a nivel de hogar
├── R/
│   ├── 00_instalar_paquetes.R
│   └── 01_preparar_datos.R
├── notebooks/                    # análisis en Quarto (.qmd)
├── results/                      # gráficos y tablas generadas
└── README.md
```

## Cómo reproducirlo

### 1. Clonar el repositorio

```bash
git clone https://github.com/estefany24/pipelines-pobreza-puno.git
```

Abrir la carpeta en **Positron** (*File → Open Folder*).

### 2. Instalar paquetes (una sola vez)

En la consola de R:

```r
source("R/00_instalar_paquetes.R")
```

### 3. Descargar los datos del INEI (opcional)

> Si solo quieres correr el modelo, salta este paso: la base procesada ya está en `data/processed/`.

1. Ingresar a <https://proyectos.inei.gob.pe/microdatos/>.
2. **Consulta por Encuestas**, luego **ENAHO Metodología ACTUALIZADA**, luego **Condiciones de Vida y Pobreza – ENAHO**.
3. Año **2025**, periodo **Anual (Ene–Dic)**.
4. Descargar en formato **CSV** los módulos **01**, **03** y **34**.
5. Descomprimir y copiar estos tres archivos en `data/raw/`:
   - `Enaho01-2025-100.csv`
   - `Enaho01A-2025-300.csv`
   - `Sumaria-2025.csv`
6. Generar la base de Puno:

```r
source("R/01_preparar_datos.R")
```

Salida: `data/processed/enaho_puno_2025.csv` (1 079 hogares × 25 variables).

### 4. Ejecutar el análisis

Abrir el archivo `.qmd` de la carpeta `notebooks/` en Positron y ejecutarlo (o usar **Preview** para generar el reporte HTML).

## Metodología

El análisis sigue, paso a paso, las diapositivas del curso *Preprocesamiento con pipelines*, aplicadas a hogares de Puno:

1. **Datos reales con problemas:** faltantes, variables categóricas y escalas distintas.
2. **Mecanismo de faltantes** (MCAR, MAR, MNAR) e imputación con **indicador de faltante** (`step_indicate_na`).
3. **Pipeline tipo ColumnTransformer** con `recipe()`: rama numérica (mediana + estandarización) y rama categórica (moda + one-hot).
4. **fit aprende, transform aplica:** `prep()` aprende solo con entrenamiento y `bake()` aplica.
5. **Escalar mejora el KNN:** KNN con y sin estandarización, con validación cruzada de 5 pliegues y la receta reajustada en cada pliegue.
6. **Búsqueda en todo el pipeline:** malla de umbral de categorías raras (receta) × número de vecinos *k* (modelo).
7. **Comparación** con una regresión logística (`workflow()` + `fit_resamples()`).
8. **Fuga de información:** preprocesar toda la base y *target encoding* con toda la base frente a hacerlo dentro del pipeline.
9. **Evaluación final** del mejor pipeline, una sola vez, en el conjunto de prueba.

## Resultados

_Se completará al finalizar el análisis._

## Herramientas

R, tidyverse, tidymodels (recipes, workflows, parsnip, rsample, yardstick), class (KNN), here, Quarto, Positron.

## Fuente

Instituto Nacional de Estadística e Informática (INEI). *Encuesta Nacional de Hogares sobre Condiciones de Vida y Pobreza – ENAHO 2025*. Microdatos: <https://proyectos.inei.gob.pe/microdatos/>
