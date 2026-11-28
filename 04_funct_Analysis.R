
# plot_diagnostics()
# Purpose: Two plots to check the assumptions of a linear model or ANOVA:
#          (1) residuals vs. fitted values: points should be spread evenly
#              around 0, with no funnel shape (constant variance);
#          (2) normal Q-Q plot: points should follow the line if the
#              residuals are normally distributed.
# Input:   model - a model fitted with lm() or aov()
#          title - text added to both plot titles
# Output:  none (draws two plots side by side)
plot_diagnostics <- function(model, title) {
  par(mfrow = c(1, 2))
  
  plot(fitted(model), residuals(model),
       main = paste("Residuals vs. fitted:", title),
       xlab = "Fitted values", ylab = "Residuals",
       col = "#2a78d6", pch = 16, cex = 0.6)
  abline(h = 0, lty = 2, lwd = 2)
  
  qqnorm(residuals(model), main = paste("Normal Q-Q:", title),
         col = "#2a78d6", pch = 16, cex = 0.6)
  qqline(residuals(model), lwd = 2)
  
  par(mfrow = c(1, 1))
}


# mean_gap()
# Purpose: The gap between the highest and the lowest group mean. For points
#          per game this is the gap between point guards and centers.
# Input:   values - a numeric vector (e.g. points per game)
#          pos    - the position factor, same length as values
# Output:  one number: largest group mean minus smallest group mean
mean_gap <- function(values, pos) {
  positions <- levels(pos)
  means <- rep(0, length(positions))
  for (i in 1:length(positions)) {
    means[i] <- mean(values[pos == positions[i]])
  }
  return(max(means) - min(means))
}


# permutation_test()
# Purpose: Test whether the gap between position means is larger than chance,
#          without assuming normality. If position has no effect, the
#          position labels are interchangeable, so we shuffle them many times
#          and see how often a shuffled gap is at least as large as the real
#          one. That proportion is the p-value.
# Input:   values - a numeric vector (e.g. points per game)
#          pos    - the position factor, same length as values
#          n_perm - number of shuffles (e.g. 5000)
# Output:  a list with
#            observed   - the real gap between position means
#            perm_gaps  - the gaps from all the shuffles
#            p_value    - proportion of shuffled gaps >= the real gap
# Note:    call set.seed() before this function so the result is the same
#          every time the file is knit.
permutation_test <- function(values, pos, n_perm) {
  observed  <- mean_gap(values, pos)
  perm_gaps <- rep(0, n_perm)
  
  for (i in 1:n_perm) {
    shuffled_pos <- sample(pos)            # shuffle the position labels
    perm_gaps[i] <- mean_gap(values, shuffled_pos)
  }
  
  p_value <- sum(perm_gaps >= observed) / n_perm
  return(list(observed = observed, perm_gaps = perm_gaps, p_value = p_value))
}


# cv_rmse()
# Purpose: Estimate how well a linear model predicts NEW players, using
#          k-fold cross-validation. The players are split into k groups
#          (folds). Each fold is left out once: the model is fitted on the
#          other folds and used to predict the left-out players.
# Input:   df      - data frame with the variables in the formula
#          formula - model formula, e.g. pts ~ minutes + pos
#          folds   - a vector giving each row's fold number (1 to k);
#                    create it once and reuse it, so every model is tested
#                    on exactly the same splits
# Output:  root mean squared prediction error (RMSE), in the units of the
#          response (points per game). Smaller is better.
cv_rmse <- function(df, formula, folds) {
  squared_errors <- rep(0, nrow(df))
  
  for (k in unique(folds)) {
    train <- df[folds != k, ]
    test  <- df[folds == k, ]
    model <- lm(formula, data = train)
    predictions <- predict(model, newdata = test)
    squared_errors[folds == k] <- (test$pts - predictions)^2
  }
  
  return(sqrt(mean(squared_errors)))
}


# nearest_centroid_classify()
# Purpose: Predict each player's position from his statistics, and check how
#          often the prediction is right. Each statistic is first
#          standardized (mean 0, SD 1) so that all statistics count equally.
#          Then, one player at a time ("leave-one-out"):
#            1. leave the player out;
#            2. compute the average statistics (the "centroid") of each
#               position from the remaining players;
#            3. predict the position whose centroid is closest to the player.
#             Leaving the player out means he is never used to predict himself.
# Input:   features - data frame of numeric statistics (one column each)
#          pos      - the true position factor, one value per row
# Output:  a factor of predicted positions, with the same levels as pos
nearest_centroid_classify <- function(features, pos) {
  z <- scale(features)                     # standardize every column
  positions <- levels(pos)
  n <- nrow(z)
  predicted <- rep("", n)
  
  for (i in 1:n) {
    best_distance <- Inf
    for (p in positions) {
      in_group <- pos == p
      in_group[i] <- FALSE                 # leave player i out
      centroid <- colMeans(z[in_group, , drop = FALSE])
      distance <- sum((z[i, ] - centroid)^2)
      if (distance < best_distance) {
        best_distance <- distance
        predicted[i]  <- p
      }
    }
  }
  
  return(factor(predicted, levels = positions))
}