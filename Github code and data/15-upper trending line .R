# 加载包
library(tidyverse)
library(quantreg)

# 读取数据
df <- read_csv("cell_env_meanpayoff_richness_54climate.csv") %>%
  filter(!is.na(mean_payoff), !is.na(richness))

# 拟合 95% 分位的抛物线模型
qr_poly <- rq(richness ~ poly(mean_payoff, 2, raw = TRUE), tau = 0.95, data = df)
summary(qr_poly)

# 预测值
x_vals <- seq(min(df$mean_payoff), max(df$mean_payoff), length.out = 200)
pred_poly <- predict(qr_poly, newdata = data.frame(mean_payoff = x_vals))

# 提取系数并构建方程文本
coef_poly <- coef(qr_poly)
eq_poly <- paste0("y = ", round(coef_poly[3], 2), "·x² + ",
                  round(coef_poly[2], 2), "·x + ",
                  round(coef_poly[1], 2))

# 构建预测数据框
df_poly <- tibble(mean_payoff = x_vals, richness = pred_poly)

# 绘图
p1 <- ggplot(df, aes(x = mean_payoff, y = richness)) +
  geom_point(alpha = 0.4, color = "steelblue") +
  geom_line(data = df_poly, aes(x = mean_payoff, y = richness),
            color = "darkred", size = 1.3) +
  annotate("text", x = min(x_vals), y = max(df$richness, na.rm = TRUE) * 0.95,
           label = paste("95% Quantile Polynomial:\n", eq_poly),
           hjust = 0, size = 5, color = "darkred") +
  labs(
    title = "Upper Envelope (Polynomial Fit)",
    x = "Mean Payoff (per cell)",
    y = "Species Richness"
  ) +
  theme_minimal(base_size = 14) +
  theme(panel.grid = element_blank())
p1
# 保存图
ggsave("richness_upper_envelope_polynomial.jpg", plot = p1, width = 8, height = 6, dpi = 300)


