library(tidyverse)
library(broom)

# 读取数据
df <- read_csv("cell_richness_mean_payoff.csv") %>%
  filter(!is.na(mean_payoff), !is.na(richness), richness > 0)

# 抛物线模型：二次多项式
quad_model <- lm(richness ~ poly(mean_payoff, 2, raw = TRUE), data = df)
quad_r2 <- signif(summary(quad_model)$r.squared, 3)
quad_p <- summary(quad_model)$coefficients[3, 4]
quad_p_label <- ifelse(quad_p < 0.01, "p < 0.01", paste0("p = ", signif(quad_p, 2)))
quad_coef <- coef(quad_model)
b0 <- signif(quad_coef[1], 3)
b1 <- signif(quad_coef[2], 3)
b2 <- signif(quad_coef[3], 3)

# 幂函数模型：log-log 回归 => y = a * x^b <=> log(y) = log(a) + b * log(x)
power_model <- lm(log(richness) ~ log(mean_payoff), data = df)
power_r2 <- signif(summary(power_model)$r.squared, 3)
power_p <- summary(power_model)$coefficients[2, 4]
power_p_label <- ifelse(power_p < 0.01, "p < 0.01", paste0("p = ", signif(power_p, 2)))
power_coef <- coef(power_model)
a <- signif(exp(power_coef[1]), 3)
b <- signif(power_coef[2], 3)

# 绘图
ggplot(df, aes(x = mean_payoff, y = richness)) +
  geom_point(alpha = 0.5, color = "#377eb8", size = 1.5) +
  
  # 拟合线1：抛物线
  stat_smooth(method = "lm", formula = y ~ poly(x, 2, raw = TRUE),
              se = FALSE, color = "#e41a1c", linewidth = 1.2) +
  
  # 拟合线2：幂函数
  stat_smooth(method = "lm", formula = y ~ I(exp(power_coef[1]) * x^power_coef[2]),
              se = FALSE, color = "#4daf4a", linewidth = 1.2) +
  
  # 添加公式标签（手动注释）
  annotate("text", x = 0.5, y = max(df$richness)*0.95,
           label = paste0("Quadratic: y = ", b2, "*x² + ", b1, "*x + ", b0,
                          "\nR² = ", quad_r2, ", ", quad_p_label),
           hjust = 0, vjust = 1.2, size = 5) +
  
  annotate("text", x = 0.5, y = max(df$richness)*0.78,
           label = paste0("Power: y = ", a, "*x^", b,
                          "\nR² = ", power_r2, ", ", power_p_label),
           hjust = 0, vjust = 1.2, size = 5, color = "#4daf4a") +
  
  labs(
    x = "Mean Payoff (per cell)",
    y = "Species Richness"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    plot.title = element_blank()
  )
ggsave("Figure4_payoff_vs_richness.jpg", dpi = 300, width = 6, height = 4)
