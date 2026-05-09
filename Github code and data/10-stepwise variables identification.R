library(tidyverse)
library(MASS)      # stepAIC for stepwise regression
library(car)       # for Anova
library(ggplot2)
library(broom)

# 1. 读取数据
df <- read_csv("cell_env_meanpayoff_richness_54climate.csv")

# 2. 去除缺失值（只保留完整数据）
df_clean <- df %>%
  filter(!is.na(richness), !is.na(mean_payoff), !is.na(lat)) %>%
  drop_na()  # 去除所有列的 NA（包括气候变量）

# 3. 提取变量
# 选取气候变量（假设气候变量是除掉前5列之外的列）
predictors <- names(df_clean)[!names(df_clean) %in% c("cell_id", "lon", "lat", "mean_payoff", "richness")]

# 初始公式
full_formula <- as.formula(paste("richness ~ mean_payoff + lat +", paste(predictors, collapse = " + ")))

# 4. Stepwise 回归：逐步AIC筛选
full_model <- lm(full_formula, data = df_clean)
step_model <- stepAIC(full_model, direction = "both", trace = FALSE)

# 5. 输出保留变量、R²、p 值
summary_model <- summary(step_model)
final_vars <- names(coef(step_model))[-1]
r2 <- summary_model$r.squared
f_p <- pf(summary_model$fstatistic[1], summary_model$fstatistic[2], summary_model$fstatistic[3], lower.tail = FALSE)

cat("✅ Final selected variables:\n")
print(final_vars)
cat("\n✅ R² =", round(r2, 4), "\n")
cat("✅ Overall model p-value:", format.pval(f_p, digits = 3), "\n")

# 6. 计算每个变量的贡献率（标准化回归系数平方作为 proxy）
# 标准化变量
df_std <- df_clean %>%
  mutate(across(all_of(c(final_vars, "richness")), scale))  # 标准化 selected variables + y

std_formula <- as.formula(paste("richness ~", paste(final_vars, collapse = " + ")))
std_model <- lm(std_formula, data = df_std)
summary(std_model)
# 提取标准化系数
coeffs <- summary(std_model)$coefficients[-1, 1]  # remove intercept
contributions <- coeffs^2 / sum(coeffs^2) * 100

# 7. 绘制贡献率图
contrib_df <- data.frame(
  variable = names(contributions),
  contribution = contributions
)

p <- ggplot(contrib_df, aes(x = reorder(variable, contribution), y = contribution)) +
  geom_bar(stat = "identity", fill = "#4daf4a") +
  coord_flip() +
  labs(
    title = "Relative Contribution to Species Richness",
    x = "Variable",
    y = "Contribution (%)"
  ) +
  theme_minimal(base_size = 14)

print(p)

# 保存图像
ggsave("variable_contributions_richness.jpg", plot = p, width = 8, height = 10, dpi = 300)
