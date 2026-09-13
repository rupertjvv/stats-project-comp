# STA 244 Regression Project

A multiple linear regression model that predicts the price of a second hand car in rand from
the vehicle's characteristics, written for an online marketplace that wants to suggest an
asking price when a seller lists a car and flag adverts that look over or under priced.

Statistics 244 project, Stellenbosch University, 2026.

**[Read the report (PDF)](https://github.com/rupertjvv/stats-project-comp/blob/main/S244_Regression_Project_2026.pdf)**.
GitHub's inline PDF viewer is unreliable, so if it does not load there is a
[direct download](https://raw.githubusercontent.com/rupertjvv/stats-project-comp/main/S244_Regression_Project_2026.pdf).

## Approach

The model is judged on cars it has not seen, so the yardstick is root mean square error on a
held out set rather than in sample fit. An 80/20 split with a fixed seed, and adjusted R squared
reported alongside it as a sanity check.

**Price is modelled on the log scale.** Price is heavily right skewed, and its relationships
with age and mileage both curve rather than run straight. A Box-Cox analysis puts the estimated
power at about 0.06 with a confidence interval covering zero, so the log is the transformation
the data actually support rather than the one that looked right on the histogram. It also
straightens the age and mileage curves, evens out the error spread, and stops the model
predicting a negative price.

**Four variables dropped.** `listing_id` is an advert number. `model_year` is a perfect mirror
of `vehicle_age`, since the two always sum to 2026, so keeping both is collinearity for nothing.
`colour` and `warranty_months` come out around p = 0.5 on both the F tests and stepwise AIC,
which agrees with the flat colour boxplot. Dropping those two is also worth something to the
business: it can stop recording them without hurting the estimates.

**The final model** is the reduced additive one plus quadratic terms in age and mileage, plus a
segment by age interaction, with the log normal correction applied on the back transform. Each
step lowers the validation error. Luxury cars depreciate differently to budget ones, which is
what the interaction is there for.

Validation RMSE is about R33,800 against a median price near R141,500.

## What was checked, and what was left alone

The residuals scatter evenly with no leftover curve, so linearity and constant variance hold on
the log scale. The Q-Q plot is close to straight with mildly heavy tails, and an Anderson-Darling
test does reject perfect normality at p = 0.003, but with this many observations the coefficient
estimates and their tests are reliable regardless. No variance inflation factor is above about
4.5.

The most influential points are expensive, low mileage luxury cars. I checked them one by one
and they are plausible adverts rather than data entry errors, so they stay. The model is meant
to be able to price cars like that, and dropping them would only flatter the fit.

I also tried collapsing rare categories into an "Other" group. Every level of `make` and
`province` is well populated, the smallest at 81 cars, and jointly significant, so grouping
would have thrown information away for nothing.

## Contents

| File | What it is |
|---|---|
| `S244_Regression_Project_2026.Rmd` | The full analysis: EDA, model building, diagnostics, interpretation, predictions. Knits to PDF. |
| `S244_Regression_Project_2026.pdf` | The knitted submission, within the 6 page limit. |
| `competition_predictions.csv` | Test set predictions for the class competition. |
| `Assignment Information and Data sets-20260907/` | The project brief and the train and test data, as supplied. |

## Reproducing it

Needs R 4.6 or later with `dplyr`, `ggplot2`, `ggpubr`, `scales`, `car`, `nortest` and `leaps`.
Open in RStudio and knit, or:

```r
rmarkdown::render("S244_Regression_Project_2026.Rmd")
```

Rupert van Vuuren. BEng Electrical and Electronic Engineering, Stellenbosch University.
