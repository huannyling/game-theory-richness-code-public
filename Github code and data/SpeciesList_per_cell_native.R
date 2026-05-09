# ==== Step 0: Load required packages ====
library(terra)
library(dplyr)
library(readr)

# ==== Step 1: Define input paths ====
nc_file_path <- "range_data_raw.nc"
metadata_file_path <- "metadata_raw.csv"

# ==== Step 2: Load data ====
cat("Loading .nc file...\n")
nc_data <- rast(nc_file_path)
cat("Loading metadata...\n")
meta <- read_csv(metadata_file_path)
#unique(meta$model)

# ==== Step 3: Extract Native region section ====
n_species <- 47675  # 每个物种有5层（Model1, Model2, Model3, Presence, Native）
native_start <- 4 * n_species + 1
native_end <- 5 * n_species
native_layers <- nc_data[[native_start:native_end]]  # 提取 Native region 所有图层

cat("Extracted Native region layers:", nlyr(native_layers), "\n")  # 应为 47675 层

# ==== Step 4: Match metadata to raster ====
meta_native <- meta %>% filter(data == "Native region")

# 图层名应形如 "Native region_SpeciesID=1234"
layer_names <- names(native_layers)
species_id_in_layers <- as.numeric(gsub("Native region_SpeciesID=", "", layer_names))
idx_match <- match(meta_native$speciesID, species_id_in_layers)

native_matched_rasters <- native_layers[[idx_match]]
species_names_native <- meta_native$scientificname

cat("Matched", length(species_names_native), "species with Native region layers.\n")
#Matched 16769 species with Native region layers.

# ==== Step 5: Identify native region presence per species ====
cat("Identifying native region presence per species...\n")
cell_species_list <- vector("list", ncell(native_matched_rasters[[1]]))

for (i in seq_along(species_names_native)) {
  sp_raster <- native_matched_rasters[[i]]
  
  # 通常 native region 是 presence = 1，其他为 0 或 NA
  present_cells <- which(values(sp_raster) > 0)
  
  for (cell_id in present_cells) {
    cell_species_list[[cell_id]] <- c(cell_species_list[[cell_id]], species_names_native[i])
  }
  
  if (i %% 500 == 0 || i == length(species_names_native)) {
    cat(sprintf("Processed %d of %d species (%.1f%%)\n", i, length(species_names_native), 100*i/length(species_names_native)))
  }
}

# ==== Step 6: Organize output ====
cat("Formatting output...\n")
cell_species_string <- sapply(cell_species_list, function(x) {
  if (length(x) == 0) {
    return(NA)
  } else {
    return(paste(x, collapse = ";"))
  }
})

cell_coords <- xyFromCell(native_matched_rasters[[1]], 1:ncell(native_matched_rasters[[1]]))

output_df <- data.frame(
  cell_id = 1:ncell(native_matched_rasters[[1]]),
  lon = cell_coords[,1],
  lat = cell_coords[,2],
  species_list = cell_species_string
)

output_df_clean <- output_df %>% filter(!is.na(species_list))
head(output_df_clean)

# ==== Step 7: Save ====
output_file_path <- "cell_native_region_species_list.csv"
write_csv(output_df_clean, output_file_path)

cat("✅ Done! Output saved to:", output_file_path, "\n")
