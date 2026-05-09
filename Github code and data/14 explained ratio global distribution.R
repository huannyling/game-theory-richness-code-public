# ==== Step 1. 加载包 ====
library(tidyverse)
library(ggplot2)
library(viridis)
library(sf)
library(rnaturalearth)
library(rnaturalearthdata)

# ==== Step 2. 读取数据 ====
df <- read_csv("cell_env_meanpayoff_richness_54climate.csv")

# ==== Step 3. 数据清理与准备 ====
df_clean <- df %>%
  dplyr::select(cell_id, richness, mean_payoff, lon, lat) %>%
  filter(!is.na(richness), !is.na(mean_payoff), richness > 0) %>%
  mutate(
    predicted = 46.2 * mean_payoff^2 - 114 * mean_payoff + 89.9,
    explained_ratio = pmin(predicted / richness, 1),  # cap at 1
    lon_round = round(lon, 1),
    lat_round = round(lat, 1)
  )

# ==== Step 4. 加载国家边界 ====
world <- ne_countries(scale = "medium", returnclass = "sf")

# ==== Step 5. 绘图 ====
p <- ggplot() +
  geom_tile(data = df_clean, 
            aes(x = lon_round, y = lat_round, fill = explained_ratio)) +
  scale_fill_viridis(name = "Explained\nRatio", option = "C", limits = c(0, 1)) +
  geom_sf(data = world, fill = NA, color = "black", linewidth = 0.3) +
  coord_sf(expand = FALSE) +
  labs(
    title = "Game-Theory Explained Richness (per cell)",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.text = element_blank(),
    axis.title = element_blank(),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
    legend.title = element_text(size = 13, face = "bold"),
    legend.text = element_text(size = 11)
  )

# ==== Step 6. 显示并保存 ====
print(p)
ggsave("explained_richness_ratio_map.jpg", plot = p, width = 10, height = 5.5, dpi = 300)
