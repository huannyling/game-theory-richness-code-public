library(tidyverse)
library(ggpubr)

# 1. 读取数据
df <- read_csv("cell_env_meanpayoff_richness_54climate.csv") %>%
  filter(!is.na(mean_payoff), !is.na(richness))

# 2. payoff 分组（每 0.5 为单位，最多到 3.5）
df <- df %>%
  mutate(payoff_cut = ifelse(mean_payoff > 3.5, 3.5, floor(mean_payoff / 0.5) * 0.5 + 0.25)) %>%
  mutate(payoff_cut = factor(payoff_cut))

# 3. summary 表（用于 scatter trendline）
summary_df <- df %>%
  group_by(payoff_cut) %>%
  summarise(
    n_cells = n(),
    payoff_mean = mean(mean_payoff, na.rm = TRUE),
    richness_mean = mean(richness, na.rm = TRUE),
    richness_se = sd(richness, na.rm = TRUE) / sqrt(n()),
    richness_lower = richness_mean - 1.96 * richness_se,
    richness_upper = richness_mean + 1.96 * richness_se
  ) %>%
  ungroup()

# ========= 图一：Boxplot（分组 payoff_cut） =========
p_box <- ggplot(df, aes(x = payoff_cut, y = richness)) +
  geom_boxplot(fill = "white", color = "black", width = 0.6, outlier.size = 0.5) +
  labs(
    title = "",
    x = "Mean Payoff (Binned, per cell)",
    y = "Species Richness"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    axis.title = element_text(size = 16, face = "bold"),
    axis.text = element_text(size = 13),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  )
p_box
ggsave("figure_boxplot_richness_by_payoff_cut.jpg", plot = p_box, width = 8, height = 6, dpi = 300)

# ========= 图二：Scatter Plot + Trendlines =========

# 拟合趋势线（基于 summary_df）
# 抛物线
quad_model <- lm(richness_mean ~ poly(payoff_mean, 2, raw = TRUE), data = summary_df)
q_coef <- coef(quad_model)
q_r2 <- signif(summary(quad_model)$r.squared, 3)
q_p <- summary(quad_model)$coefficients[3, 4]
q_p_label <- ifelse(q_p < 0.01, "p < 0.01", paste0("p = ", signif(q_p, 2)))
q_label <- paste0("Quad: y = ", signif(q_coef[3], 3), "*x² + ",
                  signif(q_coef[2], 3), "*x + ", signif(q_coef[1], 3),
                  "\nR² = ", q_r2, ", ", q_p_label)



# 绘图
p_trend <- ggplot(summary_df, aes(x = payoff_mean, y = richness_mean)) +
  geom_point(size = 3, color = "#377eb8") +
  geom_errorbar(aes(ymin = richness_lower, ymax = richness_upper), width = 0.2, color = "gray40") +
  geom_smooth(method = "lm", formula = y ~ poly(x, 2, raw = TRUE),
              se = FALSE, color = "#e41a1c", linewidth = 1.2) +
  annotate("text", x = min(summary_df$payoff_mean), y = max(summary_df$richness_mean)*0.95,
           label = q_label, hjust = 0, size = 5) +

  labs(
    title = "",
    x = "Mean Payoff (per group)",
    y = "Mean Species Richness"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.title = element_text(size = 16, face = "bold"),
    axis.text = element_text(size = 13),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5)
  )
p_trend 
ggsave("figure_scatter_meanpayoff_vs_richness.jpg", plot = p_trend, width = 8, height = 6, dpi = 300)


### -------- 图二：Richness 每 50 一组 --------

# 1. 分组
df2 <- read_csv("cell_env_meanpayoff_richness_54climate.csv") %>%
  filter(!is.na(mean_payoff), !is.na(richness)) %>%
  mutate(richness_bin = cut(richness,
                            breaks = seq(0, max(richness, na.rm = TRUE) + 50, by = 50),
                            include.lowest = TRUE,
                            right = FALSE))

# 2. 聚合
agg_df <- df2 %>%
  group_by(richness_bin) %>%
  summarise(
    mean_richness = mean(richness, na.rm = TRUE),
    mean_payoff = mean(mean_payoff, na.rm = TRUE),
    n = n()
  ) %>%
  ungroup()

# 3. 绘图
p2 <- ggplot(agg_df, aes(x = mean_payoff, y = mean_richness)) +
  geom_point(size = 3, color = "#377eb8") +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, color = "#e41a1c") +
  labs(
    x = "Mean Payoff (per richness group)",
    y = "Mean Species Richness"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    panel.background = element_blank(),
    plot.background = element_blank(),
    axis.title = element_text(size = 16, face = "bold"),
    axis.text = element_text(size = 13)
  )
p2
# 4. 保存图像
ggsave("plot2_scatter_richness_bin50_clean.jpg", plot = p2, width = 8, height = 6, dpi = 300)
