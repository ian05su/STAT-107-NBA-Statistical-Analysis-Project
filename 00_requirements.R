# STAT 107 - NBA Statistical Analysis Project
# 00_requirements.R
#
# Installs (only if missing) and loads every package used in the project.
# Run this file first. Every .Rmd file also runs it in its first chunk.
#
# Packages:
#   knitr     - knits the .Rmd files
#   rmarkdown - turns the .Rmd files into HTML / PDF
#
# All analysis (aov, kruskal.test, lm, anova, plots) uses base R, so nothing
# else needs to be installed.

# require() returns FALSE if the package is not installed yet.
# repos = ... picks a CRAN mirror so R does not stop to ask for one.

if (!require("knitr")) {
  install.packages("knitr", repos = "https://cloud.r-project.org")
}
library(knitr)

if (!require("rmarkdown")) {
  install.packages("rmarkdown", repos = "https://cloud.r-project.org")
}
library(rmarkdown)
