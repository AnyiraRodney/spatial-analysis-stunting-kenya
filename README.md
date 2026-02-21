# Spatial Analysis of Climate-Driven Child Malnutrition in Kenya (2022)

** Live Interactive Dashboard:** [Launch the Climate-Driven Malnutrition Predictor](https://discount-assignment-frzrvpbckezkdmet54w4le.streamlit.app/)
*(Built with Python, Scikit-Learn, and Streamlit based on the spatial data engineered in this repository).*

## Executive Summary
This repository contains an end-to-end geospatial data science pipeline that links high-resolution satellite climate data with demographic health surveys to identify stunting hotspots in Kenya. By shifting the analytical focus from national annual averages to localized seasonal deficits , this project mathematically isolates the environmental triggers of chronic malnutrition.

## The Data Gap
Traditional malnutrition research often relies on localized SMART surveys or generalized annual climate averages, which fail to capture the granular reality of rain-fed agricultural economies. 

To bridge this gap, this project utilizes **Geospatial Data Engineering** to fuse two massive, disparate data structures:  
1. **Vector Data:** The 2022 Kenya Demographic and Health Survey (DHS), capturing the anthropometric Z-scores (stunting metrics) of over 19,000 children
2. **Raster Data:** WorldClim (CHIRPS) 30-second resolution satellite imagery, providing pixel-level historical precipitation data

## Methodology & Architecture
The pipeline is entirely built in `R` using `sf` and `terra` for spatial extraction, bypassing standard tabular analysis to explicitly account for geographic dependencies. 
* **Cloud Deployment (Python Bridge):** The cleaned spatial matrices extracted from this R pipeline were ingested into a Python environment to train a Random Forest Classifier. The resulting AI model is hosted live via Streamlit Community Cloud to simulate real-time stunting risks based on localized climate inputs.

1. **Spatial Harmonization:** Extracted GPS coordinates from the DHS nested clusters and mapped 19,530 individual observations across the Kenyan landscape.
2. **The Seasonal Pivot:** Rather than relying on annual averages, the pipeline isolates precipitation data for the "Long Rains" (April) peak planting  season
3. **Hotspot Identification:** Deployed Kernel Density Estimation (KDE) to move beyond absolute volume and map the highest-density spatial clusters of stunted growth, heavily concentrated in the Western Rift and localized coastal pockets.
4. **Statistical Synthesis:** Executed a formal Logistic Regression model to quantify the exact risk variables.

## Key Findings & Statistical Proof
The Kernel Density Estimation (KDE) overlay visually confirms that peak malnutrition clusters are not randomly distributed; they are explicitly epicentered within the Western Rift and localized coastal pockets. Furthermore, these high-density 'Red Zones' perfectly intersect with the precise geographic coordinates experiencing severe precipitation deficits during the April 'Long Rains' planting season

The logistic regression model ($p < 0.001$) mathematically validates this visual, demonstrating an inverse relationship between peak seasonal rainfall and stunting risk. Specifically, the data proves that **for every 100mm deficit in peak April rainfall, the odds of a child suffering from chronic malnutrition increase by 13.2%.**

## Tech Stack
* **Language:** R
* **Geospatial Processing:** `sf`, `terra`, `tidyterra`
* **Data Wrangling & Modeling:** `tidyverse`, `haven`, `broom`
* **Visualization:** `ggplot2`, `viridis`
* **Machine Learning & Deployment:** Python, scikit-learn, Streamlit, joblib
