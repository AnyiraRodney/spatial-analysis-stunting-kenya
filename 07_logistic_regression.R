# --- DAY 7: THE MATHEMATICAL PROOF (LOGISTIC REGRESSION) ---

# 1. Setup Tools
if(!require(pacman)) install.packages("pacman")
# We add 'broom' to clean up messy statistical outputs
pacman::p_load(tidyverse, sf, broom)

# 2. Load the Master Data (V2)
print("Loading master dataset...")
final_spatial <- readRDS("data_processed/kenya_health_climate_merged_v2.rds")

# 3. Prepare Data for Biostatistics
# Drop the heavy map geometry and remove missing values so the math runs clean
model_data <- final_spatial %>%
  st_drop_geometry() %>%
  filter(!is.na(is_stunted), !is.na(april_rain_mm))

# 4. The Logistic Regression Model
print("Running the Logistic Regression Engine...")
# Formula: is_stunted depends on (~) april_rain_mm
stunting_model <- glm(is_stunted ~ april_rain_mm, 
                      data = model_data, 
                      family = "binomial")

# 5. The Raw Statistical Proof (P-Values)
print("--- MODEL SUMMARY ---")
print(summary(stunting_model))

# 6. Calculate the Odds Ratios
# We exponentiate them to get standard Odds Ratios.
print("--- ODDS RATIOS & CONFIDENCE INTERVALS ---")
# Suppress the waiting messages for confidence intervals
suppressMessages(
  odds_ratios <- exp(cbind(OR = coef(stunting_model), confint(stunting_model)))
)
print(odds_ratios)