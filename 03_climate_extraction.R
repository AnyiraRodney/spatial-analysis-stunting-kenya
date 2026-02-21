# --- DAY 3: THE CLIMATE ENGINE (ROBUST VERSION) ---

# 1. TIMEOUT FIX (TAKES TIME TO DOWNLOAD COZ OF THE SLOW INTERNET)
# Set download patience to 10 minutes
options(timeout = 600)

# 2. Setup Tools
if(!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, sf, terra, geodata, viridis)

# 3. Load Day 2 Data
print("Loading saved health data...")
final_spatial <- readRDS("data_processed/kenya_child_health_spatial.rds")

# --- STEP 1: SMART DOWNLOAD ---
print("Attempting to load or download Climate Data...")

climate_rasters <- tryCatch({
  worldclim_country(country = "Kenya", var = "bio", path = "data_raw")
}, error = function(e) {
  print("Download interrupted. Searching local drive for the file...")
  return(NULL)
})

# --- PLAN B: FIND THE PARTIAL/SAVED FILE ---
if(is.null(climate_rasters)) {
  # Inside the data_raw folder looking for the WorldClim TIFF file
  expected_file <- list.files("data_raw", pattern = "KEN_wc2.1_30s_bio.tif", recursive = TRUE, full.names = TRUE)
  
  if(length(expected_file) > 0) {
    print(paste("File found locally! Loading:", expected_file[1]))
    climate_rasters <- rast(expected_file[1])
  } else {
    stop("ERROR: Download failed completely and file is not on disk. We may need to download manually.")
  }
}

# --- STEP 2: ISOLATE PRECIPITATION ---
print("SUCCESS: Climate Map Loaded!")
# Extract Layer 12 (Annual Precipitation)
precip_map <- climate_rasters[[12]]
names(precip_map) <- "annual_precip_mm"

# --- STEP 3: SPATIAL EXTRACTION (THE MERGE) ---
print("Drilling through the map to extract rainfall for each village...")
rain_values <- terra::extract(precip_map, final_spatial)
final_spatial$annual_rain <- rain_values$annual_precip_mm

# --- STEP 4: THE SCIENTIFIC PROOF ---
summary_stats <- final_spatial %>%
  st_drop_geometry() %>%
  group_by(is_stunted) %>%
  summarise(
    count = n(),
    avg_rain_mm = mean(annual_rain, na.rm = TRUE)
  )

print("--- RESULTS: RAINFALL VS STUNTING ---")
print(summary_stats)

# --- STEP 5: SAVE & PLOT ---
saveRDS(final_spatial, "data_processed/kenya_health_climate_merged.rds")
print("SUCCESS: Master dataset saved.")

plot(precip_map, main = "Kenya Annual Rainfall (mm)", col = viridis(100))
plot(st_geometry(final_spatial), add = TRUE, col = "red", pch = 20, cex = 0.2)