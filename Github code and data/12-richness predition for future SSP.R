make_tif_filenames_lowercase <- function(folder_path) {
  tif_files <- list.files(folder_path, pattern = "\\.tif$", full.names = TRUE)
  
  for (f in tif_files) {
    # 原始文件路径
    original_path <- f
    original_name <- basename(f)
    
    # 目标小写名称
    new_name <- tolower(original_name)
    new_path <- file.path(folder_path, new_name)
    
    # 如果文件名没有变化（即已经是小写），跳过
    if (original_name == new_name) next
    
    # 使用中间文件名规避 macOS 大小写问题
    temp_path <- file.path(folder_path, paste0("temp_", new_name))
    success1 <- file.rename(original_path, temp_path)
    success2 <- file.rename(temp_path, new_path)
    
    # 输出操作结果
    if (success1 && success2) {
      message("Renamed: ", original_name, " → ", new_name)
    } else {
      warning("Failed to rename: ", original_name)
    }
  }
}

# 应用于两个文件夹
make_tif_filenames_lowercase("/Users/wenhuan/Documents/Range Size Project/global_climate_ssp126_2080s")
make_tif_filenames_lowercase("/Users/wenhuan/Documents/Range Size Project/global_climate_ssp585_2080s")
list.files("/Users/wenhuan/Documents/Range Size Project/global_climate_ssp126_2080s", pattern = "\\.tif$", full.names = FALSE)





library(tidyverse)
library(terra)

# 路径设置
ssp126_dir <- "/Users/wenhuan/Documents/Range Size Project/global_climate_ssp126_2080s"
ssp585_dir <- "/Users/wenhuan/Documents/Range Size Project/global_climate_ssp585_2080s"

# 读取54个气候变量名（小写）
clm_var_54 <- read_csv("clm_var_54.csv", col_names = FALSE) %>% pull(1) %>% tolower()

# 读取cell信息（含lat, lon, richness, payoff等）
cell_df <- read_csv("cell_env_meanpayoff_richness_54climate.csv") %>%
  filter(!is.na(lat), !is.na(lon))

# 转换为spatial对象
cell_points <- vect(cell_df[, c("lon", "lat")], geom = c("lon", "lat"), crs = "EPSG:4326")

# 定义提取函数
extract_climate_values <- function(folder_path, var_names, cell_points, meta_df) {
  # 读取所有tif文件
  tif_files <- list.files(folder_path, pattern = "\\.tif$", full.names = TRUE)
  tif_names <- tools::file_path_sans_ext(basename(tif_files)) %>% tolower()
  
  # 匹配需要的气候变量
  matched_files <- tif_files[tif_names %in% var_names]
  matched_names <- tif_names[tif_names %in% var_names]
  
  # 按变量顺序排序
  matched_df <- tibble(name = matched_names, path = matched_files) %>%
    slice(match(var_names, name)) %>%
    drop_na()
  
  # 构建 raster stack
  climate_stack <- rast(matched_df$path)
  names(climate_stack) <- matched_df$name
  
  # 提取气候数据
  values <- extract(climate_stack, cell_points)[, -1]  # 去掉 ID 列
  bind_cols(meta_df, values)
}

# 提取并保存 ssp126
ssp126_df <- extract_climate_values(ssp126_dir, clm_var_54, cell_points, cell_df)
write_csv(ssp126_df, "cell_climate_ssp126_2080s.csv")

# 提取并保存 ssp585
ssp585_df <- extract_climate_values(ssp585_dir, clm_var_54, cell_points, cell_df)
write_csv(ssp585_df, "cell_climate_ssp585_2080s.csv")
