# --- DAY 1: RAW DATA INGESTION & CLEANING ---

# 1. Setup Tools
if(!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, haven)

# 2. Loading the Raw DHS Health Survey
print("Loading raw DHS child survey data...")
# Note: Raw .dta files i'll keep it locally and excluded from GitHub for privacy
dhs_raw <- read_dta("data_raw/KEKR8CFL.DTA")

# 3. Clean and Filter the Demographics
print("Filtering for viable anthropometric data...")
kids_clean <- dhs_raw %>%
  select(
    cluster_id = v001,
    household = v002,
    child_age_months = hw1,
    height_age_zscore = hw70
  ) %>%
  # Remove missing height records and extreme outliers that just look impossible (WHO flags)
  filter(height_age_zscore < 9990) %>%
  # Create the binary stunting variable (Z-score below -2.00 SD)
  mutate(
    z_score = height_age_zscore / 100,
    is_stunted = ifelse(z_score < -2, 1, 0)
  )

# 4. Save the Cleaned Subset
saveRDS(kids_clean, "data_processed/kids_clean.rds")
print("SUCCESS: Day 1 cleaned data saved.")