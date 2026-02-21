# --- DAY 2: CLEAN AND MERGE ---
# 1. Setup (tools)
if(!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, haven, sf)

# 2. Pointing to the files 
child_path <- "data_raw/KEKR8CFL.DTA"
gps_path   <- "data_raw/KEGE8AFL.shp"

# 3. Loading them agaain
print("Loading data from hard drive...")
dhs_raw <- read_dta(child_path)
gps_raw <- read_sf(gps_path)

# --- CLEANING STARTS HERE ---
print("Cleaning Health Data...")

# Select only the 6 variables that we need
kids_clean <- dhs_raw %>%
  select(
    cluster_id = v001,       # The Linker
    child_id   = caseid,
    age_months = b5,
    sex        = b4,
    weight     = hw71,       # Weight-for-Age
    height     = hw70,       # Height-for-Age
    wasting    = hw72        # Weight-for-Height
  ) %>%
  mutate(
    # Convert impossible ones (9996/9998) to NA (Missing)
    height = ifelse(height > 9000, NA, height),
    weight = ifelse(weight > 9000, NA, weight),
    wasting = ifelse(wasting > 9000, NA, wasting),
    # Convert to Z-scores (Divide by 100)
    height_z = height / 100,
    weight_z = weight / 100
  ) %>%
  mutate(
    # Create Binary Outcome: 1 = Stunted (<-2 SD), 0 = Normal
    is_stunted = ifelse(height_z < -2, 1, 0)
  )

print("Cleaning GPS Data...")
gps_clean <- gps_raw %>%
  select(cluster_id = DHSCLUST, lat = LATNUM, long = LONGNUM, geometry) %>%
  filter(lat != 0 & long != 0) # Remove missing GPS

# --- THE GRAND MERGE ---
print("Merging Kids to Map...")
final_spatial <- inner_join(kids_clean, gps_clean, by = "cluster_id") %>%
  st_as_sf() # Make sure R knows it's a map

# --- PLOT THE RESULTS ---
ggplot(data = final_spatial) +
  geom_sf(aes(color = as.factor(is_stunted)), size = 0.5, alpha = 0.6) +
  scale_color_manual(values = c("skyblue", "red"), labels = c("Healthy", "Stunted")) +
  labs(title = "Child Stunting in Kenya (2022)") +
  theme_minimal()

# --- SAVE FOR NEXT DAY ---
if(!dir.exists("data_processed")) dir.create("data_processed")
saveRDS(final_spatial, "data_processed/kenya_child_health_spatial.rds")
print("SUCCESS: Data saved for Day 3.")


