# STA 244 Regression Project

A multiple linear regression model that predicts the asking price of a second hand car in rand
from its advert, written for an online marketplace that wants to suggest a price when a seller
lists a car and flag adverts that look over or under priced. Statistics 244 project, Stellenbosch
University, 2026. It came first in the class prediction competition, one of three groups out of 84
to reach the maximum score.

**[Read the report (PDF)](https://github.com/rupertjvv/stats-project-comp/blob/main/S244_Regression_Project_2026.pdf)**.
GitHub's inline PDF viewer is unreliable, so if it does not load there is a
[direct download](https://raw.githubusercontent.com/rupertjvv/stats-project-comp/main/S244_Regression_Project_2026.pdf).

## Competition result

The test prices were never released. Each group submitted predictions for the same 300 test cars,
the lecturer scored them on RMSE scaled to 0 to 100 between fixed bounds, and each group kept its
best of three rounds. We were Group 80, and placed 2nd of 77 in round 1, then 1st of 72 and 1st of
67 in rounds 2 and 3. The overall standings:

| Overall rank | Group | Best score |
|---|---|---|
| 1 | **Group 80 (us)** | **100.00** |
| 1 | Group 15 | 100.00 |
| 1 | Group 55 | 100.00 |
| 4 | Group 1 | 99.66 |
| 5 | Group 21 | 98.73 |

## How the model was built

 - price is modelled on the log scale, which beat the rest of the Box-Cox grid on validation RMSE
   and is the only choice where the residuals pass a normality test
 - backward stepwise selection drops colour and warranty under both AIC and BIC, and BIC also
   drops province; warranty comes back once the age curves are in
 - each segment gets its own age curve, plus a log age term that reshapes the curve in the first years
 - province comes back as flags rather than eight dummies: Free State and Limpopo are cheaper, and
   mainstream makes are dearer in Gauteng and the Western Cape
 - from the age curves on, every comparison uses rand RMSE on the same 30 random 80/20 splits,
   so a close call is judged on the paired difference rather than one noisy split

The validation splits chose the model, so its validation RMSE is an estimate rather than an
untouched test. The 15% holdout was also looked at during development and is only a sanity check.

## Running it

Needs R 4.6 or later with `dplyr`, `ggplot2`, `ggpubr`, `scales`, `car` and `nortest`. Knit the Rmd
in RStudio, or:

```r
rmarkdown::render("S244_Regression_Project_2026.Rmd")
```

Knitting also writes `Group_80.txt`, the test set predictions for the class competition. Plots use
`dev = "png"` because R's default pdf device leaves the axis labels blank in viewers that cannot
substitute Helvetica.

## Files

| File | What it is |
|---|---|
| `S244_Regression_Project_2026.Rmd` | The full analysis, from the data split to the predictions |
| `S244_Regression_Project_2026.pdf` | The knitted report, within the six page limit |
| `Group_80.txt` | Test set predictions, one column, written on knit |
| `resources/` | The brief, the train and test data, and the course material |

Rupert van Vuuren. Stellenbosch University, 2026.
