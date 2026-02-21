# --- DAY 5: SPATIAL HOTSPOTS (KERNEL DENSITY ESTIMATION) ---

# 1. Setup Tools
if(!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, sf, viridis)

# 2. Load the Master Data (V2)
print("Loading V2 master dataset...")
final_spatial <- readRDS("data_processed/kenya_health_climate_merged_v2.rds")

# 3. Isolate the "Red Dots" which is the Stunted Children
print("Filtering for stunted children...")
stunted_kids <- final_spatial %>%
  filter(is_stunted == 1)

# 4. Extract GPS Coordinates safely for the Heatmap
#  Tge ggplot needs raw Longitude and Latitude numbers for density mapping
print("Extracting coordinates...")
stunted_coords <- stunted_kids %>%
  mutate(
    lon = st_coordinates(geometry)[,1],
    lat = st_coordinates(geometry)[,2]
  ) %>%
  st_drop_geometry() # Drop the heavy map data for the math

# 5. Build the Hotspot Engine (The Risk Map)
print("Calculating Spatial Density (Risk Zones)...")
hotspot_map <- ggplot(data = stunted_coords, aes(x = lon, y = lat)) +
  # stat_density_2d runs the KDE math to create the "Heatmap"
  stat_density_2d(aes(fill = ..level.., alpha = ..level..), 
                  geom = "polygon", bins = 15) +
  # Use the 'inferno' color palette (Black -> Purple -> Orange -> Bright Yellow)
  scale_fill_viridis(option = "inferno", name = "Risk Level") +
  scale_alpha(guide = "none") + # Hide the messy alpha legend
  labs(
    title = "The Malnutrition Red Zones",
    subtitle = "Kernel Density Estimation of Child Stunting in Kenya (2022)",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme_minimal()

# 6. Reveal the Map
print("SUCCESS: Generating Map...")
print(hotspot_map)