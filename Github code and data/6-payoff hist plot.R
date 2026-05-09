# 加载必要的包
library(tidyverse)
library(ggplot2)
library(e1071)   # 用于计算偏度 (skewness)

# 读取数据
payoff_df <- read_csv("cell_richness_mean_payoff.csv")

# 去除 NA
payoff_clean <- payoff_df %>% filter(!is.na(mean_payoff))

# 计算偏度（skewness）
sk <- skewness(payoff_clean$mean_payoff)

# 打印偏度数值和解释
cat("Skewness =", sk, "\n")
if (sk > 0) {
  cat("→ Positively skewed: Payoff values tend to be higher (cooperation/mutualism dominant)\n")
} else if (sk < 0) {
  cat("→ Negatively skewed: Payoff values tend to be lower (competition dominant)\n")
} else {
  cat("→ Symmetric distribution: No strong directional bias\n")
}

p <- ggplot(payoff_clean, aes(x = mean_payoff)) +
  geom_histogram(binwidth = 0.1, fill = "steelblue", color = "black") +
  geom_vline(xintercept = mean(payoff_clean$mean_payoff),
             color = "red", linetype = "dashed", linewidth = 1) +
  labs(
    title = "",
    subtitle = paste0("Skewness = ", round(sk, 2)),
    x = "Mean Payoff",
    y = "Frequency"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),         # 去除所有网格线
    panel.background = element_blank(),   # 背景透明
    plot.background = element_blank()
  )

# 显示图形
print(p)

# 保存为 300 dpi 的 JPG
ggsave("mean_payoff_histogram.jpg", plot = p, width = 6, height = 4, dpi = 300)
