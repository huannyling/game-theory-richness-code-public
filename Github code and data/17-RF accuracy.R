# ======= 1. 加载包 =======
library(randomForest)
library(tidyverse)
library(pdp)           # Partial Dependence Plot
library(ggthemes)
library(viridis)

# ======= 2. 加载模型 =======
rf_model <- readRDS("rf_model_richness.rds")

# ======= 3. 提取前 20 个变量的重要性并画图 =======
importance_df <- importance(rf_model, type = 1) %>%  # %IncMSE
  as.data.frame() %>%
  rownames_to_column("variable") %>%
  arrange(desc(`%IncMSE`)) %>%
  slice(1:20)

ggplot(importance_df %>% arrange(desc(`%IncMSE`)) %>% head(20), 
       aes(x = reorder(variable, `%IncMSE`), y = `%IncMSE`)) +
  geom_col(fill = "#336699", width = 0.7) +
  coord_flip() +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 14, face = "bold"),
    axis.title.y = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12, face = "bold"),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  ) +
  labs(
    title = "Top 20 Variable Importance",
    x = NULL,
    y = "% Increase in MSE"
  )
ggsave("top20_RF_variable_importance.jpg", width = 8, height = 6, dpi = 600)

# ======= 4. 模型拟合评估 =======
# 拟合值
train_preds <- predict(rf_model)
train_obs <- rf_model$y

# R² 和 RMSE
r_squared <- 1 - sum((train_obs - train_preds)^2) / sum((train_obs - mean(train_obs))^2)
rmse <- sqrt(mean((train_obs - train_preds)^2))

cat("R² (OOB):", round(r_squared, 3), "\n")
cat("RMSE:", round(rmse, 3), "\n")

# 拟合散点图
# === 1. 准备数据 ===
data_eval <- data.frame(
  Observed = train_obs,
  Predicted = train_preds
)

# === 2. 计算 R² 和 RMSE ===
r2_val <- 1 - sum((data_eval$Observed - data_eval$Predicted)^2) / sum((data_eval$Observed - mean(data_eval$Observed))^2)
rmse_val <- sqrt(mean((data_eval$Observed - data_eval$Predicted)^2))

# === 3. 绘图 ===
library(ggplot2)

ggplot(data_eval, aes(x = Observed, y = Predicted)) +
  geom_point(alpha = 0.3, size = 1.3, color = "#984EA3") +  # 使用暗紫色区分
  geom_smooth(method = "lm", se = FALSE, color = "red", linewidth = 1) +
  annotate("text", 
           x = min(data_eval$Observed), 
           y = max(data_eval$Predicted), 
           hjust = 0, vjust = 1,
           label = paste0("R² = ", round(r2_val, 3), 
                          "\nRMSE = ", round(rmse_val, 2)),
           size = 5, fontface = "bold") +
  coord_equal() +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 13),
    plot.title = element_text(size = 17, face = "bold", hjust = 0.5)
  ) +
  labs(
    title = "With mean payoff in model",
    x = "Observed Richness",
    y = "Predicted Richness"
  )

# === 4. 保存高分辨率图像 ===
ggsave("obs_vs_pred_richness_payoff.jpg", width = 6.5, height = 6.5, dpi = 600)






# ======= 6. 评估 mean_payoff 的贡献 =======
# （1）原模型 R²（已计算）

# （2）删除 mean_payoff 后重新建模
exclude_vars <- c("cell_id", "lon", "lat", "richness", "mean_payoff")
climate_vars <- setdiff(names(df_train), exclude_vars)

X_reduced <- df_train %>% dplyr::select(lat, all_of(climate_vars))
rf_model_no_payoff <- randomForest(x = X_reduced, y = df_train$richness, ntree = 500)

# 新模型预测
preds_no_payoff <- predict(rf_model_no_payoff)
r2_no_payoff <- 1 - sum((df_train$richness - preds_no_payoff)^2) / sum((df_train$richness - mean(df_train$richness))^2)

cat("R² without mean_payoff:", round(r2_no_payoff, 3), "\n")
cat("R² improvement by adding mean_payoff:", round(r_squared - r2_no_payoff, 3), "\n")



# ===== 保存新模型 =====
saveRDS(rf_model_no_payoff, "rf_model_no_meanpayoff.rds")

# ===== 计算新模型 RMSE =====
rmse_no_payoff <- sqrt(mean((df_train$richness - preds_no_payoff)^2))

# ===== 输出比较 =====
cat("Old Model RMSE (with mean_payoff): 54.271\n")
cat("New Model RMSE (without mean_payoff):", round(rmse_no_payoff, 3), "\n")
cat("Δ RMSE (new - old):", round(rmse_no_payoff - 54.271, 3), "\n")
cat("Δ R² (old - new):", round(r_squared - r2_no_payoff, 3), "\n")

# ======== 1. 获取预测值与真实值 ========
preds_no_payoff <- predict(rf_model_no_payoff)
observed <- df_train$richness

# ======== 2. 计算 R² 和 RMSE ========
r2_val <- 1 - sum((observed - preds_no_payoff)^2) / sum((observed - mean(observed))^2)
rmse_val <- sqrt(mean((observed - preds_no_payoff)^2))

# ======== 3. 整理数据用于绘图 ========
plot_df <- data.frame(
  Observed = observed,
  Predicted = preds_no_payoff
)

# ======== 4. 绘图 ========
library(ggplot2)

ggplot(plot_df, aes(x = Observed, y = Predicted)) +
  geom_point(alpha = 0.3, color = "#377EB8", size = 1) +
  geom_smooth(method = "lm", se = FALSE, color = "red", linewidth = 1) +
  annotate("text", x = min(observed), y = max(preds_no_payoff), 
           label = paste0("R² = ", round(r2_val, 3), 
                          "\nRMSE = ", round(rmse_val, 2)),
           hjust = 0, vjust = 1, size = 5, fontface = "bold") +
  coord_equal() +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  ) +
  labs(
    title = "Without mean payoff in model",
    x = "Observed Richness",
    y = "Predicted Richness"
  )
ggsave("obs_vs_pred_no_payoff_rf.jpg", width = 6.5, height = 5.5, dpi = 600)





# ======= 5. Partial Dependence Plot for mean_payoff =======
# 你需要提供训练时的数据（去除 NA 的 df_train）
df_now_raw <- read_csv("cell_env_meanpayoff_richness_54climate.csv")
df_train <- df_now_raw %>%
  filter(!is.na(richness), !is.na(mean_payoff), !is.na(lat)) %>%
  drop_na()

# Partial dependence plot
pdp_obj <- partial(rf_model, pred.var = "mean_payoff", train = df_train, type = "regression", plot = FALSE)

# 绘图
ggplot(pdp_obj, aes(x = mean_payoff, y = yhat)) +
  geom_line(size = 1.5, color = "#E64B35FF") +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  ) +
  labs(
    title = "Partial Dependence Analysis",
    x = "Mean Payoff",
    y = "Predicted Richness"
  )
ggsave("pdp_mean_payoff.jpg", width = 6.5, height = 5.5, dpi = 600)
