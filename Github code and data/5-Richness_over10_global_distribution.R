library(ncdf4)      # 读取 NetCDF 文件
library(raster)     # 处理栅格数据
library(dplyr)      # 数据操作
library(ggplot2)     # 绘图
library(sf)          # 处理矢量边界数据
library(rnaturalearth)  # 加载国家边界
library(viridis)
library(dplyr)
library(sf)             # 空间数据操作
library(rnaturalearth)  # 获取全球陆地数据
library(terra)    

#### 物种多度 ####
richness_df<-read.csv("1-global_cell_metadata.csv")

# 下载并加载全球国家边界
world <- ne_countries(scale = "medium", returnclass = "sf")
# 将 raster 数据中的无效区域设置为 NA
richness_df$richness[is.na(richness_df$richness) | richness_df$richness < 10] <- NA
# 绘制物种丰富度与国家边界
F1<-ggplot() +
  # Plot species richness
  geom_raster(data = richness_df, aes(x = lon, y = lat, fill = richness)) +
  # Use a custom color gradient
  scale_fill_gradientn(
    colors = c("lightblue", "yellow", "orange", "red"),
    name = "Species Richness",
    na.value = "#D6F5F5",  # Light blue for missing data (ocean)
    limits = c(10, max(richness_df$richness, na.rm = TRUE)),  # 设置legend最小值为10
    breaks = seq(10, max(richness_df$richness, na.rm = TRUE), by = 500),  # 每隔10一个tick
    guide = guide_colorbar(
      title.position = "top",
      barwidth = 20,
      barheight = 0.8
    )
  )+
  # Add country boundaries
  geom_sf(data = world, fill = NA, color = "black", linewidth = 0.5) +
  # Set global view and limits
  coord_sf(xlim = c(-180, 180), ylim = c(-90, 90), expand = FALSE) +
  # Add axis labels
  labs(
    x = "Longitude",
    y = "Latitude"
  ) +
  # Theme and style adjustments
  theme_minimal() +
  theme(
    panel.grid.major = element_line(color = "white", linewidth = 0.3), # Adjust grid line width
    panel.grid.minor = element_blank(),                               # Remove minor grid lines
    axis.title = element_text(size = 16),                             # Axis title size
    axis.text = element_text(size = 14),                              # Axis text size
    legend.title = element_text(size = 16, face = "bold"),            # Legend title size
    legend.text = element_text(size = 14),                            # Legend text size
    legend.position = "bottom",                                       # Position legend at bottom
    legend.key.width = unit(5, "npc"),                                # Stretch legend bar width
    panel.background = element_rect(fill = NA, color = NA)            # Keep background transparent
  )

F1

output_file <- "species_richness_over10_native.jpg"  # 输出文件名

# 使用 ggsave 保存绘图
ggsave(
  filename = output_file,
  plot = last_plot(),       # 保存最后一个绘图对象
  width = 6,               # 图宽（英寸）
  height = 4,               # 图高（英寸）
  dpi = 300,                # 分辨率 (DPI)
  units = "in"              # 单位（英寸）
)



# 加载必要的包
library(tidyverse)
library(ggplot2)
library(sf)
library(rnaturalearth)
library(rnaturalearthdata)

# 1. 读取数据
payoff_df <- read_csv("cell_richness_mean_payoff.csv")
cell_meta <- read_csv("1-global_cell_metadata.csv")

# 2. 合并数据：按 cell_id join
map_df <- left_join(cell_meta, payoff_df, by = "cell_id")

# 3. 读取世界地图数据
world <- ne_countries(scale = "medium", returnclass = "sf")

# 4. 绘制全球分布图（以 mean_payoff 为颜色）
ggplot() +
  # 绘制 raster map（均值为空的不绘制）
  geom_raster(data = map_df %>% filter(!is.na(mean_payoff)),
              aes(x = lon, y = lat, fill = mean_payoff)) +
  # 设置填色渐变（你可以根据需要自定义颜色）
  scale_fill_gradientn(
    colors = c("blue", "lightgreen", "yellow", "orange", "red"),
    name = "Mean Payoff",
    na.value = "#D6F5F5",  # 海洋区域设为淡蓝
    guide = guide_colorbar(
      title.position = "top",
      barwidth = 20,
      barheight = 0.8
    )
  ) +
  # 添加国家边界
  geom_sf(data = world, fill = NA, color = "black", linewidth = 0.4) +
  coord_sf(xlim = c(-180, 180), ylim = c(-90, 90), expand = FALSE) +
  labs(x = "Longitude", y = "Latitude") +
  theme_minimal() +
  theme(
    panel.grid.major = element_line(color = "white", linewidth = 0.3),
    panel.grid.minor = element_blank(),
    axis.title = element_text(size = 14),
    axis.text = element_text(size = 12),
    legend.title = element_text(size = 14, face = "bold"),
    legend.text = element_text(size = 12),
    legend.position = "bottom"
  )
mean_payoff <- "species_richness_mean_payoff.jpg"  # 输出文件名

# 使用 ggsave 保存绘图
ggsave(
  filename = mean_payoff,
  plot = last_plot(),       # 保存最后一个绘图对象
  width = 6,               # 图宽（英寸）
  height = 4,               # 图高（英寸）
  dpi = 300,                # 分辨率 (DPI)
  units = "in"              # 单位（英寸）
)















library(ggplot2)
library(rnaturalearth)
library(sf)

# 定义颜色梯度和范围
color_gradient <- c("grey", "lightblue", "yellow", "orange", "red")
color_limits <- c(0, 6000)  # 固定的色带范围

# 下载并加载全球国家边界
world <- ne_countries(scale = "medium", returnclass = "sf")

scenario <- scenarios[[2]];scenario
data_file<-scenario$file;data_file
output_file <- scenario$output;output_file
title <- scenario$title; title

# 定义函数绘制单个场景地图
plot_richness_map <- function(data_file, title, output_file) {
  # 读取数据
  richness_df <- read.csv(data_file)
  
  # 将无效区域设置为 NA
  richness_df$richness[is.na(richness_df$richness) | richness_df$richness == 0] <- NA
  # 确保 richness 是数值型
  richness_df$richness <- as.numeric(richness_df$richness)
  
  # 检查数据类型
  str(richness_df)
  
  # 绘制地图
  p <- ggplot() +
    # 绘制物种丰富度栅格
    geom_tile(data = richness_df, aes(x = lon, y = lat, fill = richness)) +
    # 使用固定的颜色梯度
    scale_fill_gradientn(
      colors = color_gradient,
      limits = color_limits,
      name = "Species Richness",
      na.value = "white",  # 白色表示无效区域
      guide = guide_colorbar(
        title.position = "top",  # 图例标题在顶部
        barwidth = 20,          # 图例宽度
        barheight = 0.8         # 图例高度
      )
    ) +
    # 添加国家边界
    geom_sf(data = world, fill = NA, color = "black", linewidth = 0.5) +
    # 设置全球视角
    coord_sf(xlim = c(-180, 180), ylim = c(-90, 90), expand = FALSE) +
    # 添加标题和轴标签
    labs(
      x = "Longitude",
      y = "Latitude",
      titie = title
    ) +
    # 主题和样式调整
    theme_minimal() +
    theme(
      panel.grid.major = element_line(color = "white", linewidth = 0.3), # 调整网格线宽度
      panel.grid.minor = element_blank(),                               # 移除次要网格线
      axis.title = element_text(size = 16),                             # 坐标轴标题大小
      axis.text = element_text(size = 14),                              # 坐标轴文字大小
      legend.title = element_text(size = 16, face = "bold"),            # 图例标题大小
      legend.text = element_text(size = 14),                            # 图例文字大小
      legend.position = "bottom",                                       # 图例位置在底部
      panel.background = element_rect(fill = NA, color = NA)            # 保持背景透明
    )
  
  p
  # 保存地图
  ggsave(output_file, p, width = 10, height = 6,  dpi = 500, units = "in" )
  return(p)
}

# 定义不同场景的输入和输出文件
scenarios <- list(
  #list(file = "Richness_clm_ssp245_2041-2070SY_plot.csv", title = "Scenario: SSP245 2041-2070", output = "SSP245_2041-2070_map.jpg"),
  #list(file = "Richness_clm_ssp245_2071-2100SY_plot.csv", title = "Scenario: SSP245 2071-2100", output = "SSP245_2071-2100_map.jpg"),
  #list(file = "Richness_clm_ssp370_2041-2070SY_plot.csv", title = "Scenario: SSP370 2041-2070", output = "SSP370_2041-2070_map.jpg"),
  list(file = "Richness_clm_ssp370_2071-2100SY_plot.csv", title = "Scenario: SSP370 2071-2100", output = "SSP370_2071-2100_map.jpg"),
  #list(file = "Richness_clm_ssp585_2041-2070SY_plot.csv", title = "Scenario: SSP585 2041-2070", output = "SSP585_2041-2070_map.jpg"),
  list(file = "Richness_clm_ssp585_2071-2100SY_plot.csv", title = "Scenario: SSP585 2071-2100", output = "SSP585_2071-2100_map.jpg")
)

# 遍历场景绘制地图

for (scenario in scenarios) {
  plot_richness_map(scenario$file, scenario$title, scenario$output)
}



