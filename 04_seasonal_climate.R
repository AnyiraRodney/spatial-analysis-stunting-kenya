# --- DAY 4: THE SEASONAL PIVOT ---
# 1. Setup Tools
if(!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, sf, terra, viridis)

# 2. Load the Master Data (from yesterday, day 3)
print("Loading master dataset...")
final_spatial <- readRDS("data_processed/kenya_health_climate_merged.rds")

# --- STEP 1: LOAD THE 3D MAP ---
print("Loading 12-month rainfall data...")
# This file contains 12 layers of data, one for each month
monthly_precip <- rast("data_raw/climate/KEN_wc2.1_30s_prec.tif")

# Rename the 12 layers to Month names so i don't go insane and i remember them easily
names(monthly_precip) <- month.abb 

# --- STEP 2: ISOLATE THE LONG RAINS ---
print("Drilling into April (Peak Planting Season)...")
# We rip out just the April layer
april_map <- monthly_precip[["Apr"]]

# Drill through the map for all 19,530 kids
rain_april <- terra::extract(april_map, final_spatial)

# Add the new April column to our dataset
final_spatial$april_rain_mm <- rain_april$Apr

# --- STEP 3: THE MOMENT OF TRUTH ---
print("Calculating seasonal impact on stunting...")
summary_stats_april <- final_spatial %>%
  st_drop_geometry() %>%
  filter(!is.na(is_stunted)) %>% # Remove the weird NA kids
  group_by(is_stunted) %>%
  summarise(
    count = n(),
    avg_annual = mean(annual_rain, na.rm = TRUE),
    avg_april  = mean(april_rain_mm, na.rm = TRUE)
  )

print("--- RESULTS: APRIL RAINFALL VS STUNTING ---")
print(summary_stats_april)

# --- STEP 4: SAVE THE UPGRADED DATA ---
saveRDS(final_spatial, "data_processed/kenya_health_climate_merged_v2.rds")
print("SUCCESS: V2 dataset saved.")