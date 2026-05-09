# 加载库
library(tidyverse)
library(MASS)
library(ggthemes)
library(ggplot2)
library(RColorBrewer)

# 1. 读取并建模
df_now <- read_csv("cell_env_meanpayoff_richness_54climate.csv") %>%
  filter(!is.na(richness), !is.na(mean_payoff), !is.na(lat))

# 提取气候变量名
exclude_vars <- c("cell_id", "lon", "lat", "mean_payoff", "richness")
climate_vars <- setdiff(names(df_now), exclude_vars)

# Stepwise 回归模型
full_model <- lm(richness ~ mean_payoff + lat + ., data = df_now[, c("richness", "mean_payoff", "lat", climate_vars)])
step_model <- stepAIC(full_model, direction = "both", trace = FALSE)

# 保存模型
saveRDS(step_model, "stepwise_richness_model.rds")

# 2. 读取未来气候数据
ssp126_df <- read_csv("cell_climate_ssp126_2080s.csv")
ssp585_df <- read_csv("cell_climate_ssp585_2080s.csv")


# 预测未来 richness
ssp126_df$pred_richness <- predict(step_model, newdata = ssp126_df)
ssp126_df$pred_richness <- ifelse(is.na(ssp126_df$pred_richness), ssp126_df$richness, ssp126_df$pred_richness)

ssp585_df$pred_richness <- predict(step_model, newdata = ssp585_df)
ssp585_df$pred_richness <- ifelse(is.na(ssp585_df$pred_richness), ssp585_df$richness, ssp585_df$pred_richness)


library(tidyverse)

# Step 1: 预测 SSP126
ssp126_df$pred_richness <- predict(step_model, newdata = ssp126_df)

# Step 2: 保留原始 richness 对于缺失预测值的 cell
ssp126_df$pred_richness <- ifelse(is.na(ssp126_df$pred_richness), 
                                  ssp126_df$richness, 
                                  ssp126_df$pred_richness)

# Step 3: 保存预测结果
write_csv(ssp126_df, "cell_climate_ssp126_2080s_predicted_richness.csv")


# Step 4: 预测 SSP585
ssp585_df$pred_richness <- predict(step_model, newdata = ssp585_df)

# Step 5: 保留原始 richness 对于缺失预测值的 cell
ssp585_df$pred_richness <- ifelse(is.na(ssp585_df$pred_richness), 
                                  ssp585_df$richness, 
                                  ssp585_df$pred_richness)

# Step 6: 保存预测结果
write_csv(ssp585_df, "cell_climate_ssp585_2080s_predicted_richness.csv")






library(tidyverse)
library(terra)
library(sf)
library(ggplot2)

# 1. 读取未来的预测值
library(tidyverse)  # 确保加载了 dplyr 和 ggplot2 等

# 修正写法：
future_df <- read_csv("cell_climate_ssp126_2080s_predicted_richness.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, pred_richness)


# 2. 读取全局元数据（当前 richness ）
meta_df <- read_csv("1-global_cell_metadata.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, richness) %>%
  dplyr::rename(richness_now = richness)


# 3. 找出没有未来预测值的 cell_id
missing_ids <- setdiff(meta_df$cell_id, future_df$cell_id)

# 4. 从 meta_df 取出缺失的行，并赋值原始 richness_now 为 pred_richness
fallback_df <- meta_df %>%
  filter(cell_id %in% missing_ids) %>%
  mutate(pred_richness = richness_now) %>%
  dplyr::select(cell_id, lat, lon, pred_richness)

# 5. 合并完整的未来预测值表格
full_future_df <- bind_rows(future_df, fallback_df)

# 6. 如果仍有 NA 或负值，设置为当前 richness
final_df <- left_join(full_future_df, meta_df, by = c("cell_id", "lat", "lon")) %>%
  mutate(pred_richness = ifelse(is.na(pred_richness) | pred_richness < 0, richness_now, pred_richness))

# 7. 保存新的完整预测表格
write_csv(final_df, "cell_climate_ssp126_2080s_predicted_richness_filled.csv")

# 8. 绘图（加入国家边界）
# 世界边界
library(tidyverse)
library(ggplot2)
library(viridis)
library(sf)
library(rnaturalearth)
library(rnaturalearthdata)

# 1. 读取国家边界
world <- ne_countries(scale = "medium", returnclass = "sf")

# 2. 绘图
p <- ggplot() +
  geom_tile(data = final_df %>% drop_na(pred_richness), 
            aes(x = lon, y = lat, fill = pred_richness)) +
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
  labs(title = "Projected Species Richness (SSP126, 2080s)")

# 3. 显示图像
print(p)

# 4. 保存高质量图片
ggsave("ssp126_projected_richness_map_clean.jpg", plot = p, width = 10, height = 5.5, dpi = 300)







# 2. 读取 SSP585 数据（你之前生成的）
df_ssp585 <- read_csv("cell_climate_ssp585_2080s_predicted_richness.csv", show_col_types = FALSE)

# 3. 提取需要的列
df_ssp585 <- df_ssp585 %>%
  dplyr::select(cell_id, lat, lon, pred_richness)

# 4. 补齐缺失：读取当前完整元数据
meta <- read_csv("1-global_cell_metadata.csv", show_col_types = FALSE) %>%
  dplyr::select(cell_id, lat, lon, richness)

# 5. 合并，补齐未来预测缺失的 richness
df_ssp585_full <- full_join(meta, df_ssp585, by = "cell_id") %>%
  mutate(
    lat = coalesce(lat.y, lat.x),
    lon = coalesce(lon.y, lon.x),
    pred_richness = ifelse(is.na(pred_richness) | pred_richness < 0, richness, pred_richness)
  ) %>%
  dplyr::select(cell_id, lon, lat, pred_richness)

# 6. 绘图
p2 <- ggplot() +
  geom_tile(data = df_ssp585_full %>% drop_na(pred_richness), 
            aes(x = lon, y = lat, fill = pred_richness)) +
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
  labs(title = "Projected Species Richness (SSP585, 2080s)")

# 7. 显示图像
print(p2)

# 8. 保存图像
ggsave("ssp585_projected_richness_map_clean.jpg", plot = p2, width = 10, height = 5.5, dpi = 300)
