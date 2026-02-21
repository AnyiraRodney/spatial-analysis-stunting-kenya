# --- DAY 6: THE FINAL PROOF (CLIMATE + HEALTH OVERLAY) ---

# 1. Setup Tools
if(!require(pacman)) install.packages("pacman")
# We add 'tidyterra' to safely plot raster satellite data inside ggplot
pacman::p_load(tidyverse, sf, terra, viridis, tidyterra)

# 2. Load the Master Data (V2) & Climate Data
print("Loading datasets...")
final_spatial <- readRDS("data_processed/kenya_health_climate_merged_v2.rds")

monthly_precip <- rast("data_raw/climate/KEN_wc2.1_30s_prec.tif")
names(monthly_precip) <- month.abb
april_map <- monthly_precip[["Apr"]]

# 3. Extract Stunted Kids Coordinates
print("Isolating stunting hotspots...")
stunted_coords <- final_spatial %>%
  filter(is_stunted == 1) %>%
  mutate(lon = st_coordinates(geometry)[,1],
         lat = st_coordinates(geometry)[,2]) %>%
  st_drop_geometry()

# 4. The Grand Overlay Map
print("Fusing Satellite Rain with Health Hotspots...")
ultimate_map <- ggplot() +
  # Layer 1: The Sky (April Rainfall Background)
  geom_spatraster(data = april_map) +
  # We reverse the colors: Yellow/Orange = Dry, Dark Blue/Purple = Wet
  scale_fill_viridis(option = "mako", direction = -1, na.value = "transparent", name = "April Rain (mm)") +
  
  # Layer 2: The Ground (Stunting Risk Contours)
  # We use Red contour lines to avoid clashing with the background colors
  geom_density_2d(data = stunted_coords, aes(x = lon, y = lat), color = "red", linewidth = 0.8, bins = 6) +
  
  labs(
    title = "Climate vs. Health: The Final Proof",
    subtitle = "Red Rings = Malnutrition Hotspots | Background = April Rainfall",
    x = "Longitude", y = "Latitude"
  ) +
  theme_minimal()

# 5. Reveal the Evidence
print("SUCCESS: Generating Ultimate Map...")
print(ultimate_map)