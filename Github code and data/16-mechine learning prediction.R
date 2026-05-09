# ======== 1. 加载包 ========
library(tidyverse)
library(randomForest)
library(ggplot2)
library(sf)
library(viridis)
library(rnaturalearth)
library(rnaturalearthdata)

# ======== 2. 读取当前训练数据（删除含NA行） ========
df_now_raw <- read_csv("cell_env_meanpayoff_richness_54climate.csv") 

# 只用于训练模型的完整数据（无NA）
df_train <- df_now_raw %>%
  filter(!is.na(richness), !is.na(mean_payoff), !is.na(lat)) %>%
  drop_na()  # 删除含NA的行（气候变量）

# 提取 climate variables
exclude_vars <- c("cell_id", "lon", "lat", "richness")
climate_vars <- setdiff(names(df_train), c(exclude_vars, "mean_payoff"))

# 建模用的自变量
X <- df_train %>% dplyr::select(mean_payoff, lat, all_of(climate_vars))

# ======== 3. 训练 Random Forest 模型 ========
set.seed(123)
rf_model <- randomForest(x = X, y = df_train$richness, ntree = 500, importance = TRUE)
saveRDS(rf_model, "rf_model_richness.rds")

# ======== 4. 加载训练好的模型（如已存在可直接加载） ========
# rf_model <- readRDS("rf_model_richness.rds")  # 如果重启后要加载

# ======== 5. 用完整的原始数据进行预测 ========
df_now_all <- read_csv("cell_env_meanpayoff_richness_54climate.csv", show_col_types = FALSE)

# 只选择可用于预测（没有 NA 的 predictor）
df_predictable <- df_now_all %>%
  filter(!is.na(mean_payoff), !is.na(lat)) %>%
  drop_na(all_of(climate_vars))  # 预测变量不能有 NA

# 预测自变量
X_pred <- df_predictable %>% dplyr::select(mean_payoff, lat, all_of(climate_vars))

# 进行预测
df_predictable$pred_richness <- predict(rf_model, newdata = X_pred)

# 保存预测结果
write_csv(df_predictable %>% dplyr::select(cell_id, lon, lat, richness, pred_richness),
          "rf_predicted_richness_RF.csv")

# ======== 6. 计算预测误差 ========
df_predictable <- df_predictable %>%
  mutate(pred_error = pred_richness - richness)

# 保存误差结果
write_csv(df_predictable %>% dplyr::select(cell_id, lon, lat, richness, pred_richness, pred_error),
          "rf_prediction_error_RF.csv")



library(tidyverse)
library(ggplot2)
library(viridis)
library(sf)
library(rnaturalearth)
library(rnaturalearthdata)

# === 1. 读取预测结果和元数据 ===
future_df <- read_csv("rf_predicted_richness_RF.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, pred_richness)

meta_df <- read_csv("1-global_cell_metadata.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, richness) %>%
  rename(richness_now = richness)

# === 2. 找出没有预测值的 cell ===
missing_ids <- setdiff(meta_df$cell_id, future_df$cell_id)

# === 3. 用原始 richness 补齐缺失的预测值 ===
fallback_df <- meta_df %>%
  filter(cell_id %in% missing_ids) %>%
  mutate(pred_richness = richness_now) %>%
  dplyr::select(cell_id, lat, lon, pred_richness)

# === 4. 合并，生成完整预测数据框 ===
full_future_df <- bind_rows(future_df, fallback_df)

# === 5. 如仍有 NA 或负值，用原始 richness 补齐 ===
final_df <- left_join(full_future_df, meta_df, by = c("cell_id", "lat", "lon")) %>%
  mutate(pred_richness = ifelse(is.na(pred_richness) | pred_richness < 0, richness_now, pred_richness))

# === 6. 保存完整预测表格 ===
write_csv(final_df, "rf_predicted_richness_filled.csv")


# 1. 读取国家边界数据
world <- ne_countries(scale = "medium", returnclass = "sf")

# 2. 绘图
p_full <- ggplot() +
  geom_tile(data = final_df, aes(x = lon, y = lat, fill = pred_richness)) +
  scale_fill_viridis(
    option = "magma", direction = -1,
    name = "Predicted\nRichness"
  ) +
  geom_sf(data = world, fill = NA, color = "black", linewidth = 0.3) +
  coord_sf(expand = FALSE) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_blank(),
    axis.text = element_blank(),
    legend.title = element_text(size = 14, face = "bold"),
    legend.text = element_text(size = 12),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  ) +
  labs(title = "Predicted Species Richness (Current Climate)")
p_full
# 3. 保存图片
ggsave("rf_predicted_richness_filled_map.jpg", plot = p_full, width = 10, height = 5.5, dpi = 300)








# === 1. 读取预测值（只包含有预测的 cell）===
future_df <- read_csv("rf_predicted_richness_RF.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, pred_richness)

# === 2. 读取真实 richness 数据 ===
meta_df <- read_csv("1-global_cell_metadata.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, richness) %>%
  rename(richness_now = richness)
# === 3. 合并并计算 residual ===
residual_df <- left_join(future_df, meta_df, by = "cell_id") %>%
  mutate(residual = richness_now - pred_richness)

# 读取世界国家边界
world <- ne_countries(scale = "medium", returnclass = "sf")

# 绘图
p_residual <- ggplot() +
  geom_tile(data = residual_df, aes(x = lon, y = lat, fill = residual)) +
  scale_fill_gradient2(
    name = "Residual",
    low = "yellow", mid = "lightblue", high = "red",
    midpoint = 0
  ) +
  geom_sf(data = world, fill = NA, color = "black", linewidth = 0.3) +
  coord_sf(expand = FALSE) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_blank(),
    axis.text = element_blank(),
    legend.title = element_text(size = 14, face = "bold"),
    legend.text = element_text(size = 12),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  ) +
  labs(title = "Residual Map: Observed - Predicted Richness")

# 显示图像
print(p_residual)

# 保存图像
ggsave("rf_predicted_richness_residual_map.jpg", plot = p_residual, width = 10, height = 5.5, dpi = 300)
