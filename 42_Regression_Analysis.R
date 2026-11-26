# STAT 107 Final Project
# Linear Regression Analysis
# NBA Position and Points Per Game

load("22_DataSaving.RData")

# Linear regression controlling for playing time
regression_model <- lm(pts ~ minutes + pos, data = nba_model)

# Display regression results
summary(regression_model)

# Regression model using playing time only
minutes_only <- lm(pts ~ minutes, data = nba_model)

# Compare models with and without position
anova(minutes_only, regression_model)

# Interaction model: minutes and NBA position
interaction_model <- lm(pts ~ minutes * pos, data = nba_model)

# Display interaction model results
summary(interaction_model)

# Compare models with and without interaction terms
anova(regression_model, interaction_model)