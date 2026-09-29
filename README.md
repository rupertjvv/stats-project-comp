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
held out set rather than in sample fit. 15% is set aside first and only scored at the end, and
what is left splits 80/20 into training and validation, all on a fixed seed. Adjusted R squared
is reported alongside as a sanity check.

**Price is modelled on the log scale.** Price is heavily right skewed, and its relationships
with age and mileage both curve rather than run straight. Rather than guess at a fix, we fitted
the same mean function under a Box-Cox transformation across the grid the course uses, lambda in
{2, 1, 0.5, 0, -1}, and compared them on the Lilliefors test and validation RMSE in rand, since
adjusted R squared does not compare across response scales. The log wins on both, and it is the
only one where normality is not rejected. It also
straightens the age and mileage curves, evens out the error spread, and stops the model
predicting a negative price.

**Variables dropped.** `listing_id` is an advert number. `model_year` is a perfect mirror
of `vehicle_age`, since the two always sum to 2026, so keeping both is collinearity for nothing.
Backward stepwise then drops `colour` and `warranty_months` under both AIC and BIC, which agrees
with the flat colour boxplot, and BIC drops `province` on top of that. Losing `colour` is worth
something to the business too: it can stop recording it without hurting the estimates.

**`warranty_months` earns its way back.** Selection ran before the curvature and interaction
terms went in, and the leftover noise hid it. Asked again with the structure in place, it is
worth about R260 averaged over thirty validation splits, so it goes back in. Once it is there `mileage^2` stops
paying for itself, since age and mileage correlate at 0.68 and the mileage curve was mostly age
showing through.

**`province` comes back as two flags instead of eight dummies.** All nine levels together make
the rand error worse, even though the partial F test for them is emphatic, because eight
coefficients estimated off as few as 43 cars add variance to the expensive cars that dominate the
metric. Bonferroni adjusted pairwise comparisons separate only three of the thirty six province
pairs, and each one puts Gauteng or the Western Cape above Free State or Limpopo, so the signal is
two dear provinces and two cheap ones. One flag marks Free State and Limpopo, which Northern Cape
joined later. The other marks
Gauteng and the Western Cape, but only for the mainstream makes: on every car it makes the error
worse, because pushing Audi, BMW and Mercedes-Benz up in the metros moves exactly the cars that
dominate the metric. The repeated splits flatter both flags, since they reuse the training cars
that picked the provinces, and on the validation set the pair is within noise of leaving province
out, so they stay on their F tests. Which provinces they name is the shakiest part of the model.

**The final model** is the BIC model plus `warranty_months`, the two province flags, a quadratic
term in age, and `segment` interacted with both age terms, with the log normal
correction applied on the back transform. Luxury cars depreciate differently to budget ones,
which is what the interaction is there for. Nothing goes beyond a second-order term, which is as
far as the project allows.

**Four refinements came after the first competition upload.** Northern Cape joins the cheap
provinces, the metro premium drops from about 6% to about 2% while a car is still under warranty, a log age term
gives the first years a steeper drop, and an accident costs a luxury car more. They came out of a
wider search on the same cars, so their p-values are only exploratory, but together they win 20
of the 30 splits and save R834 on the validation set.

Holdout RMSE is about R27,400 against a median price near R141,500. Earlier drafts were scored on
that 15% too, so it is a final check rather than an untouched test.

## What was checked, and what was left alone

The residuals show no leftover curve on the log scale. The Q-Q plot is close to the line and a
Lilliefors test does not reject normality at the 5% level, where on the raw price scale it was
rejected outright, so that is down to the log transform. The spread is not quite even: luxury
cars scatter about 29% wider than the rest, so a prediction interval on one pooled sigma runs a
little narrow for them. The p-values come after a lot of selection on the same cars, so we treat
them as exploratory. The worst variance inflation factor is 4.29, for engine size, just over the
4 where the course's guideline says to look closer and well short of 10.

Of the points that are both high leverage and outlying, three are twenty year old luxury cars with
over 330,000 km on them and one is a young luxury car with a reported accident.
We checked them one by one and they are plausible adverts rather than data entry errors, so they
stay. The model is meant to be able to price cars like that, and dropping them would only
flatter the fit.

We also tried collapsing the twelve makes into a premium and mainstream grouping, since grouping
the levels of a busy factor is often worth doing. It cost accuracy on the validation set, and
every make has at least 81 cars anyway, so `make` was left as it is. The same idea applied to
`province` went the other way, which is the point: whether grouping helps depends on how thin
the levels are, not on the fact that there are a lot of them.

## Contents

| File | What it is |
|---|---|
| `S244_Regression_Project_2026.Rmd` | The full analysis: EDA, model building, diagnostics, interpretation, predictions. Knits to PDF. |
| `S244_Regression_Project_2026.pdf` | The knitted submission, within the 6 page limit. |
| `Group_80.txt` | Test set predictions for the class competition, written out on knit. |
| `resources/` | The project brief, the train and test data, and the course slides and practical scripts. |

## Reproducing it

Needs R 4.6 or later with `dplyr`, `ggplot2`, `ggpubr`, `scales`, `car` and `nortest`.
Open in RStudio and knit, or:

```r
rmarkdown::render("S244_Regression_Project_2026.Rmd")
```

Plots are rendered with `dev = "png"` rather than R's default `pdf` device, which references
Helvetica without embedding it and leaves the axis labels blank in viewers that cannot
substitute the font.

Rupert van Vuuren. Stellenbosch University, 2026.
