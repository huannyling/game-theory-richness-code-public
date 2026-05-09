# 加载必要的包
library(dplyr)
library(ggplot2)
library(ggpmisc)

# 读取三个数据表格
data1 <- read.csv("Richness_clm_ssp585_2071-2100SY_plot.csv") %>% mutate(scenario = "ssp585")
data2 <- read.csv("Richness_clm_ssp370_2071-2100SY_plot.csv") %>% mutate(scenario = "ssp370")
data3 <- read.csv("sps_richness_native.csv") %>% mutate(scenario = "Reference")

# 合并三个数据集并排除 richness 为 0 的行
data_combined <- bind_rows(data1, data2, data3) %>%
  filter(richness > 0)

# 生成新表格，按纬度 (lat) 和情境 (scenario) 分组计算所需指标
result <- data_combined %>%
  group_by(lat, scenario) %>%
  summarise(
    mean_richness = mean(richness, na.rm = TRUE),
    error = sd(richness, na.rm = TRUE) / sqrt(n()),
    lower = mean_richness - (sd(richness, na.rm = TRUE) / sqrt(n())),
    upper = mean_richness + (sd(richness, na.rm = TRUE) / sqrt(n()))
  )

# 保存结果到新的CSV文件
write.csv(result, "latitude_richness_summary.csv", row.names = FALSE)







result <- read.csv("latitude_richness_summary.csv")

# 分割数据集
result_south <- result %>% filter(lat < 0)
result_north <- result %>% filter(lat >= 0)

# 设置颜色和点大小
custom_colors <- c("ssp585" = "red", "ssp370" = "purple", "Reference" = "green")
point_size <- 4

# 提取方程式和R方值函数
equations_and_r2 <- function(model, name) {
  coefficients <- round(coef(model), 1)
  equation <- switch(name,
                     "Linear" = sprintf("y = %.1f + %.1f * x", coefficients[1], coefficients[2]),
                     "Polynomial" = sprintf("y = %.1f + %.1f * x + %.1f * x^2", coefficients[1], coefficients[2], coefficients[3]))
  r_squared <- round(summary(model)$r.squared, 3)
  list(equation = equation, r_squared = sprintf("R^2 = %.3f", r_squared))
}

# 南半球模型
model_south_poly <- lm(mean_richness ~ poly(lat, 2), data = result_south %>% filter(scenario == "Reference"))
model_south_linear_ssp585 <- lm(mean_richness ~ lat, data = result_south %>% filter(scenario == "ssp585"))
model_south_linear_ssp370 <- lm(mean_richness ~ lat, data = result_south %>% filter(scenario == "ssp370"))

stats_south_poly_ref <- equations_and_r2(model_south_poly, "Polynomial")
stats_south_linear_ssp585 <- equations_and_r2(model_south_linear_ssp585, "Linear")
stats_south_linear_ssp370 <- equations_and_r2(model_south_linear_ssp370, "Linear")

# 北半球模型
model_north_poly_ref <- lm(mean_richness ~ poly(lat, 2), data = result_north %>% filter(scenario == "Reference"))
model_north_poly_ssp585 <- lm(mean_richness ~ poly(lat, 2), data = result_north %>% filter(scenario == "ssp585"))
model_north_poly_ssp370 <- lm(mean_richness ~ poly(lat, 2), data = result_north %>% filter(scenario == "ssp370"))

stats_north_poly_ref <- equations_and_r2(model_north_poly_ref, "Polynomial")
stats_north_poly_ssp585 <- equations_and_r2(model_north_poly_ssp585, "Polynomial")
stats_north_poly_ssp370 <- equations_and_r2(model_north_poly_ssp370, "Polynomial")

# 保存南半球散点图为500dpi JPG
jpeg("south_hemisphere_plot.jpg", width = 10, height = 8, units = "in", res = 500)
ggplot(result_south, aes(x = lat, y = mean_richness, color = scenario)) +
  geom_point(size = point_size) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 0.5) +
  geom_smooth(data = result_south %>% filter(scenario == "Reference"), method = "lm", formula = y ~ poly(x, 2), se = TRUE, size = 1) +
  geom_smooth(data = result_south %>% filter(scenario != "Reference"), method = "lm", formula = y ~ x, se = TRUE, size = 1) +
  annotate("text", x = min(result_south$lat), y = max(result_south$mean_richness), label = paste(stats_south_poly_ref$equation, stats_south_poly_ref$r_squared), color = "green", size = 5, hjust = 0) +
  annotate("text", x = min(result_south$lat), y = max(result_south$mean_richness) - 200, label = paste(stats_south_linear_ssp370$equation, stats_south_linear_ssp370$r_squared), color = "purple", size = 5, hjust = 0) +
  annotate("text", x = min(result_south$lat), y = max(result_south$mean_richness) - 400, label = paste(stats_south_linear_ssp585$equation, stats_south_linear_ssp585$r_squared), color = "red", size = 5, hjust = 0) +
  scale_color_manual(values = custom_colors) +
  labs(
    x = "Latitude",
    y = "Mean Species Richness",
    color = "Scenario"
  ) +
  theme_classic(base_size = 14) +
  theme(
    axis.text = element_text(face = "bold", size = 18),
    axis.title = element_text(face = "bold", size = 24),
    axis.title.y = element_text(margin = margin(r = 24)),
    axis.ticks = element_line(size = 1),
    legend.title = element_text(face = "bold", size = 20),
    legend.text = element_text(size = 15)
  )
dev.off()

# 保存北半球散点图为500dpi JPG
jpeg("north_hemisphere_plot.jpg", width = 10, height = 8, units = "in", res = 500)
ggplot(result_north, aes(x = lat, y = mean_richness, color = scenario)) +
  geom_point(size = point_size) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 0.5) +
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), se = TRUE, size = 1) +
  annotate("text", x = max(result_north$lat) - 10, y = max(result_north$mean_richness), label = paste(stats_north_poly_ref$equation, stats_north_poly_ref$r_squared), color = "green", size = 5, hjust = 1) +
  annotate("text", x = max(result_north$lat) - 10, y = max(result_north$mean_richness) - 200, label = paste(stats_north_poly_ssp370$equation, stats_north_poly_ssp370$r_squared), color = "purple", size = 5, hjust = 1) +
  annotate("text", x = max(result_north$lat) - 10, y = max(result_north$mean_richness) - 400, label = paste(stats_north_poly_ssp585$equation, stats_north_poly_ssp585$r_squared), color = "red", size = 5, hjust = 1) +
  scale_color_manual(values = custom_colors) +
  labs(
    x = "Latitude",
    y = "Mean Species Richness",
    color = "Scenario"
  ) +
  theme_classic(base_size = 14) +
  theme(
    axis.text = element_text(face = "bold", size = 18),
    axis.title = element_text(face = "bold", size = 24),
    axis.title.y = element_text(margin = margin(r = 24)),
    axis.ticks = element_line(size = 1),
    legend.title = element_text(face = "bold", size = 20),
    legend.text = element_text(size = 15)
  )
dev.off()
