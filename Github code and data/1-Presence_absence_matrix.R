library(Matrix)
library(tidyverse)

# 第一步：读取数据
df <- read_csv("cell_native_region_species_list.csv")
# df: cell_id, lon, lat, species_list （species_list 是 ";" 分隔的物种名字符串）

# STEP 1.1：拆分为长表格（每行是一个 cell-species 对）
df_long <- df %>%
  mutate(species_list = str_split(species_list, ";")) %>%
  unnest(species_list) %>%
  mutate(species_list = str_trim(species_list))

# STEP 1.2：给每个 species 和 cell 分配唯一编码（行列索引）
species_levels <- unique(df_long$species_list)
cell_levels <- unique(df_long$cell_id)
head(species_levels)

df_long <- df_long %>%
  mutate(
    species_id = match(species_list, species_levels),
    cell_idx = match(cell_id, cell_levels)
  )

# STEP 1.3：创建稀疏矩阵（cell × species）
# i = row index (cell), j = column index (species), x = 1
sparse_pa <- sparseMatrix(
  i = df_long$cell_idx,
  j = df_long$species_id,
  x = 1,
  dims = c(length(cell_levels), length(species_levels)),
  dimnames = list(cell_id = cell_levels, species = species_levels)
)

# STEP 1.4：计算 richness（每个 cell 的物种数）
richness <- Matrix::rowSums(sparse_pa)

# STEP 1.5：筛选 richness ≥ 10 的 cell 保留分析，低于 10 的设为 NA
richness_cutoff <- 10
valid_cells <- which(richness >= richness_cutoff)
excluded_cells <- which(richness < richness_cutoff)

# 输出信息
cat("Total cells:", length(cell_levels), "\n")
cat("Cells retained for analysis (richness ≥ 10):", length(valid_cells), "\n")
cat("Cells excluded:", length(excluded_cells), "\n")

# STEP 1.6：保存结果
# 稀疏矩阵（用于后续分析）
sparse_pa_valid <- sparse_pa[valid_cells, ]

# 保存 richness 和空间位置
cell_info <- df %>%
  distinct(cell_id, lon, lat) %>%
  mutate(
    richness = richness[match(cell_id, rownames(sparse_pa))],
    keep = ifelse(richness >= richness_cutoff, TRUE, FALSE)
  )

# 可选：保存到文件
write_csv(cell_info, "1-global_cell_metadata.csv")
saveRDS(sparse_pa_valid, "1-sparse_pa_valid.rds")
