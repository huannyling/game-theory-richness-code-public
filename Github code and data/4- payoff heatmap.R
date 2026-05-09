# 安装并加载热图包
library(pheatmap)


# 读取 payoff 矩阵
payoff_df <- read_csv("2-sample-payoff_matrix.csv") %>%
  column_to_rownames("species")
payoff_mat <- as.matrix(payoff_df)
# 使用之前生成的 payoff_mat（matrix 格式）
# 注意：你可先截取前 50–100 个物种做展示
sub_mat <- payoff_mat[1:50, 1:50]  # 如果物种太多可限制前 N 个

# 保存图像为 PNG 文件，避免名字被裁切
pheatmap(
  sub_mat,
  color = colorRampPalette(c("blue", "white", "red"))(100),
  main = "Species Pairwise Payoff Matrix",
  cluster_rows = TRUE,
  cluster_cols = TRUE,
  show_rownames = TRUE,
  show_colnames = TRUE,
  fontsize_row = 8,
  fontsize_col = 7,
  angle_col = 45,
  cellwidth = 10,
  cellheight = 10,
  filename = "Species_Payoff_Heatmap.jpg", # 保存文件
  width = 12,
  height = 12
)


dev.off()
