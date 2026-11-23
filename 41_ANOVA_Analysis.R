# STAT 107 Final Project
# One-Way ANOVA: NBA Position and Scoring

# Load processed NBA data
load("22_DataSaving.RData")

# Fit one-way ANOVA
anova_model <- aov(pts ~ pos, data = nba_model)

# Display results
summary(anova_model)

# Kruskal-Wallis Test
# Compare scoring distributions across NBA positions

kruskal_result <- kruskal.test(pts ~ pos, data = nba_model)

# Display results
print(kruskal_result)