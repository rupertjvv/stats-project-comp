# STA 244 Regression Project

A multiple linear regression model that predicts the asking price of a second hand car in rand
from its advert, written for an online marketplace that wants to suggest a price when a seller
lists a car and flag adverts that look over or under priced. Statistics 244 project, Stellenbosch
University, 2026.

**[Read the report (PDF)](https://github.com/rupertjvv/stats-project-comp/blob/main/S244_Regression_Project_2026.pdf)**.
GitHub's inline PDF viewer is unreliable, so if it does not load there is a
[direct download](https://raw.githubusercontent.com/rupertjvv/stats-project-comp/main/S244_Regression_Project_2026.pdf).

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

## Competition result

Each group had three rounds to submit predictions for the same 300 test cars, scored on RMSE and
scaled to 0 to 100 between bounds the lecturer set. Our predictions came first in rounds 2 and 3
with the maximum score of 100, out of 72 and 67 groups, after finishing second in round 1.

![Every group's score in the three competition rounds, with Group 80 highlighted](competition/rankings.png)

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
| `competition/` | The posted scores for all three rounds and the script that plots them |
| `resources/` | The brief, the train and test data, and the course material |

Rupert van Vuuren. Stellenbosch University, 2026.
