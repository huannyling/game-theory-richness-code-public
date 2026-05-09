library(Matrix)
library(tidyverse)
library(future.apply)

# ==== Step 3.1: 载入数据 ====
sparse_pa <- readRDS("1-sparse_pa_valid.rds")  # cell × species 32956 cells total
payoff_mat <- readRDS("2-global_payoff_matrix.rds")  # species × species 16775 species
metadata <- read_csv("1-global_cell_metadata.csv")  # cell_id, lon, lat, richness, keep

# ==== Step 3.2: 构建物种名称索引 ====
species_names <- colnames(sparse_pa)
rownames(payoff_mat) <- species_names
colnames(payoff_mat) <- species_names

# richness 向量：每个 cell 的物种数（非零个数）
#richness_vec <- Matrix::rowSums(sparse_pa)
# 查看中位数、均值、最大值等
#summary(richness_vec)
#   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#10.0    28.0    74.0   178.5   220.0  1634.0 
# 查看 richness 的 80%、90%、95%、99% 分位
#quantile(richness_vec, probs = c(0.80, 0.85, 0.90), na.rm = TRUE)
#80% 85% 90% 
#267 337 419



# ==== Step 3.3: 计算 mean pairwise payoff（并行） ====
# ==== 设置并行与参数 ====
plan(multisession, workers = 4)  # 自行调整
options(future.globals.maxSize = 4 * 1024^3)

# ==== 参数设置 ====
batch_size <- 2000        # 每批处理 cell 数
max_species <- 267        # 超过则只取前 267 个物种
output_dir <- "batch_results"  # 保存结果文件夹
dir.create(output_dir, showWarnings = FALSE)

# ==== 批处理函数 ====
process_batch <- function(batch_index) {
  start_idx <- (batch_index - 1) * batch_size + 1
  end_idx <- min(batch_index * batch_size, nrow(sparse_pa))
  cells_batch <- sparse_pa[start_idx:end_idx, , drop = FALSE]
  message("Processing cells: ", start_idx, " to ", end_idx)
  
  # 每个 cell 的 presence 物种索引
  species_idx_list <- apply(cells_batch, 1, function(row) which(row == 1))
  
  # 核心 payoff 计算（不并行）
  mean_payoffs <- sapply(species_idx_list, function(idx) {
    if (length(idx) < 2) return(NA_real_)
    if (length(idx) > max_species) idx <- idx[1:max_species]
    comb <- combn(idx, 2)
    mean(payoff_mat[comb[1, ], comb[2, ]], na.rm = TRUE)
  })
  
  # 返回带 cell_id 的表格
  tibble(
    cell_id = rownames(cells_batch),
    mean_payoff = mean_payoffs
  )
}

# ==== 循环执行每一批 ====
n_batch <- ceiling(nrow(sparse_pa) / batch_size)

for (i in 1:n_batch) {
  result <- process_batch(i)
  saveRDS(result, file.path(output_dir, paste0("mean_payoff_batch_", i, ".rds")))
  rm(result); gc()
}


library(tidyverse)

# 批次合并
file_list <- list.files("batch_results", pattern = "mean_payoff_batch_.*\\.rds", full.names = TRUE)
all_results <- map_dfr(file_list, readRDS)
head(all_results)

# 合并 metadata 并保存
results_valid <- metadata %>%
  filter(keep) %>%
  left_join(all_results, by = "cell_id")

write_csv(results_valid, "mean_payoff_all_cells.csv")






# ==== Step 3.5: 拟合模型并计算解释指数 ====
# 建议先训练好小样本模型并在此加载
model <- lm(mean_payoff ~ richness, data = results_valid)

results_valid <- results_valid %>%
  mutate(
    fitted = predict(model, newdata = .),
    explanation_index = (fitted - min(fitted, na.rm = TRUE)) / 
      (max(fitted, na.rm = TRUE) - min(fitted, na.rm = TRUE))
  )

# ==== Step 3.6: 合并 excluded cells 并设解释指数为 0 ====
results_final <- metadata %>%
  left_join(results_valid %>% select(cell_id, mean_payoff, fitted, explanation_index),
            by = "cell_id") %>%
  mutate(
    explanation_index = ifelse(is.na(explanation_index), 0, explanation_index)
  )

# ==== Step 3.7: 保存结果 ====
write_csv(results_final, "global_explanation_index_results.csv")

# ==== 可选：地图绘图 ====
library(ggplot2)
ggplot(results_final, aes(x = lon, y = lat, fill = explanation_index)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma", direction = -1, na.value = "grey90") +
  coord_equal() +
  labs(title = "Global Map of Game-Theory-Based Richness Explanation",
       fill = "Explanation Index (0–1)") +
  theme_minimal()
