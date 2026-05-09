library(sf)
library(ggplot2)
library(rnaturalearth)

setwd("/Users/wenhuan/Documents/Range Size Project/Game theory richness project/Github code and data/level4/")
# 读取 level 4 shapefile
wgsrpd_l4 <- st_read("level4.shp")

# 世界地图底图
world <- ne_countries(scale = "medium", returnclass = "sf")

# 绘图
ggplot() +
  geom_sf(data = wgsrpd_l4, fill = "lightblue", color = "gray40", size = 0.2) +
  geom_sf(data = world, fill = NA, color = "black", size = 0.3) +
  theme_minimal() +
  theme(panel.grid = element_blank()) +
  labs(title = "WGSRPD Level 4 Regions",
       caption = "Source: TDWG (https://github.com/tdwg/wgsrpd)")
