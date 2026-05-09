library(Matrix)
library(tidyverse)

# === Step 2.1: 加载稀疏 presence–absence 矩阵（保存于上一步）
sparse_pa <- readRDS("1-sparse_pa_valid.rds")

# === Step 2.2: 计算 observed 共现次数矩阵 O
# 每个元素 O[i,j] 表示 species i 与 j 共存于多少个 cell
O_mat <- t(sparse_pa) %*% sparse_pa  # 得到一个 species × species 的矩阵（稀疏）

# === Step 2.3: 计算每个物种出现的次数（用于计算 E）
species_occurrence <- Matrix::colSums(sparse_pa)
num_cells <- nrow(sparse_pa)

# === Step 2.4: 计算期望共现次数矩阵 E（假设独立分布）
# E_ij = (n_i * n_j) / N
E_mat <- outer(species_occurrence, species_occurrence, FUN = function(ni, nj) (ni * nj) / num_cells)

# === Step 2.5: 计算 payoff 矩阵（log-ratio，共现偏好）
# 注意：加1避免 log(0)，对稀疏矩阵只计算非零项
O_dense <- as.matrix(O_mat)
payoff_mat <- log((O_dense + 1) / (E_mat + 1))  # 得到对称的全矩阵
head(payoff_mat)

# === Step 2.6: 过滤低共现频物种对（可选）
# 比如只保留共现次数 ≥ 5 的物种对
cooccur_threshold <- 5
payoff_mat[O_dense < cooccur_threshold] <- NA  # 太稀的物种对设为 NA

# === Step 2.7: 保存 payoff 矩阵
saveRDS(payoff_mat, "2-global_payoff_matrix.rds")

# 可选：转为 data.frame 存 CSV
payoff_df <- as.data.frame(payoff_mat)







# 查看哪些物种名是 NA
which_na <- which(is.na(colnames(sparse_pa)))

# 打印索引和内容
cat("NA species index:", which_na, "\n")
# 移除物种名为 NA 的列（及对应的行）
if (length(which_na) > 0) {
  sparse_pa <- sparse_pa[, -which_na]  # 删除列
  payoff_mat <- payoff_mat[-which_na, -which_na]  # 删除对应的行和列
}
species_names <- colnames(sparse_pa)

rownames(payoff_mat) <- species_names
colnames(payoff_mat) <- species_names

payoff_df <- as.data.frame(payoff_mat)
payoff_df <- tibble::rownames_to_column(payoff_df, var = "species")
head(payoff_df)

write_csv(payoff_df, "2-global_payoff_matrix.csv")
dim(payoff_df)         # 查看行列数（应约等于物种数 × 物种数）
summary(payoff_df[,-1])  # 查看数值列的基本统计信息（忽略第一列 species 名称）

# 也可以直接检查 matrix 本体
dim(payoff_mat)        # e.g., 16000 × 16000
sum(is.na(payoff_mat)) # 有多少 NA（过少或过多都要注意）
range(payoff_mat, na.rm = TRUE) # 值域是否合理，通常在 -5 到 5 之间


