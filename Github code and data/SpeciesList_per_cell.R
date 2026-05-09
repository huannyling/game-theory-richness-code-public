# ==== Step 0: Load required packages ====
library(terra)
library(dplyr)
library(readr)

# ==== Step 1: Define input paths ====
# 请根据你的电脑实际位置修改
nc_file_path <- "range_data_raw.nc"
metadata_file_path <- "./metadata_raw.csv"  # metadata文件（同目录或改路径）

# ==== Step 2: Load data ====
cat("Loading .nc file...\n")
nc_data <- rast(nc_file_path)
cat("Loading metadata...\n")
meta <- read_csv(metadata_file_path)

# ==== Step 3: Extract Model 2 section ====
n_species <- 47675  # 每个物种5层
model2_start <- n_species + 1
model2_end <- 2 * n_species
model2_layers <- nc_data[[model2_start:model2_end]]  # Model 2 全体

cat("Extracted Model 2 layers:", nlyr(model2_layers), "\n")  # 应该是47675层

# ==== Step 4: Match metadata to raster ====
# 取Model 2的metadata
meta_model2 <- meta %>% filter(model == "Model 2")

# speciesID是关键，图层名字里面包含speciesID
layer_names <- names(model2_layers)  # 形如"Model 2_SpeciesID=1234"

# 提取speciesID
species_id_in_layers <- as.numeric(gsub("Model 2_SpeciesID=", "", layer_names))

# 按speciesID匹配metadata
idx_match <- match(meta_model2$speciesID, species_id_in_layers)

# 提取成功匹配的raster
model2_matched_rasters <- model2_layers[[idx_match]]

# 同步物种名字、threshold
species_names_model2 <- meta_model2$scientificname
thresholds_model2 <- meta_model2$cutoff.kappa

cat("Matched", length(species_names_model2), "species with Model 2 layers.\n")

# ==== Step 5: Identify presence for each species ====
cat("Identifying presences per species...\n")
cell_species_list <- vector("list", ncell(model2_matched_rasters[[1]]))

for (i in seq_along(species_names_model2)) {
  sp_raster <- model2_matched_rasters[[i]]
  sp_threshold <- thresholds_model2[i]
  
  if (is.na(sp_threshold)) {
    sp_threshold <- 0.2
  }
  
  present_cells <- which(values(sp_raster) > sp_threshold)
  
  for (cell_id in present_cells) {
    cell_species_list[[cell_id]] <- c(cell_species_list[[cell_id]], species_names_model2[i])
  }
  
  if (i %% 500 == 0 || i == length(species_names_model2)) {
    cat(sprintf("Processed %d of %d species (%.1f%%)\n", i, length(species_names_model2), 100*i/length(species_names_model2)))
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

cell_coords <- xyFromCell(model2_matched_rasters[[1]], 1:ncell(model2_matched_rasters[[1]]))

output_df <- data.frame(
  cell_id = 1:ncell(model2_matched_rasters[[1]]),
  lon = cell_coords[,1],
  lat = cell_coords[,2],
  species_list = cell_species_string
)

output_df_clean <- output_df %>% filter(!is.na(species_list))
head(output_df_clean)
# ==== Step 7: Save ====
output_file_path <- "cell_species_list.csv"
write_csv(output_df_clean, output_file_path)

cat("✅ Done! Output saved to:", output_file_path, "\n")
