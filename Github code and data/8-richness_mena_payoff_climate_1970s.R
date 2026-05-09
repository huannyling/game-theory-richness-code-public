# 加载必要的包
library(tidyverse)
library(terra)

# 1. 设置路径
climate_dir <- "/Users/wenhuan/Documents/Range Size Project/global_climate_1970s"
climate_csv <- "clm_var_54.csv"
richness_file <- "cell_richness_mean_payoff.csv"
meta_file <- "1-global_cell_metadata.csv"

# 2. 读取数据
richness_df <- read_csv(richness_file)
meta_df <- read_csv(meta_file)
clm_names <- read_csv(climate_csv, col_names = FALSE) %>% tolower()

# 3. 合并 metadata，准备坐标数据
df <- left_join(richness_df, meta_df, by = "cell_id") %>%
  filter(!is.na(lon), !is.na(lat))

points <- vect(df[, c("lon", "lat")], geom = c("lon", "lat"), crs = "EPSG:4326")

# 4. 找出文件夹中所有 tif，并只保留需要的 54 个气候变量
all_tif_files <- list.files(climate_dir, pattern = "\\.tif$", full.names = TRUE)
all_tif_names <- tools::file_path_sans_ext(basename(all_tif_files)) %>% tolower()

# 保留匹配的 tif 文件
matched_files <- all_tif_files[tolower(all_tif_names) %in% clm_names]
matched_names <- all_tif_names[tolower(all_tif_names) %in% clm_names]

# 5. 读取并命名 raster stack
tif_stack <- rast(matched_files)
names(tif_stack) <- matched_names

# 6. 提取 climate 值
climate_values <- extract(tif_stack, points)
climate_values <- climate_values[, -1]  # 去掉 ID 列

# 7. 合并表格并保存
final_df <- bind_cols(df, climate_values)
write_csv(final_df, "cell_env_meanpayoff_richness_54climate.csv")
