
# pca_variance_table()
# Purpose: Summarize how much of the total variation each principal component
#          (PC) captures.
# Input:   pca - the result of prcomp()
# Output:  a data frame with one row per component: the percent of variance it
#          explains and the cumulative percent
pca_variance_table <- function(pca) {
  percent <- 100 * pca$sdev^2 / sum(pca$sdev^2)
  return(data.frame(component = paste0("PC", 1:length(percent)),
                    variance_percent   = round(percent, 1),
                    cumulative_percent = round(cumsum(percent), 1)))
}


# plot_pca_by_position()
# Purpose: Scatterplot of two principal components, with each player colored
#          by listed position. If positions are different roles, the colors
#          should separate along at least one component.
# Input:   pca  - the result of prcomp()
#          pos  - the position factor, one value per player (same order as
#                 the rows given to prcomp())
#          pc_x - which component goes on the x axis (default 1)
#          pc_y - which component goes on the y axis (default 2)
# Output:  none (draws one plot)
plot_pca_by_position <- function(pca, pos, pc_x = 1, pc_y = 2) {
  colors  <- c("#2a78d6", "#eda100", "#1a9850", "#d73027", "#7b3294")
  percent <- 100 * pca$sdev^2 / sum(pca$sdev^2)

  plot(pca$x[, pc_x], pca$x[, pc_y],
       col = colors[as.integer(pos)], pch = 16, cex = 0.8,
       xlab = paste0("PC", pc_x, " (", round(percent[pc_x], 1), "% of variance)"),
       ylab = paste0("PC", pc_y, " (", round(percent[pc_y], 1), "% of variance)"),
       main = "Players on the first two principal components")
  abline(h = 0, v = 0, lty = 2, col = "gray60")
  legend("topright", legend = levels(pos), col = colors[1:length(levels(pos))],
         pch = 16, bty = "n")
}
