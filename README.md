# STA 244 - AF Regression Project 2026

Multiple linear regression model that predicts second-hand vehicle **price** (ZAR)
from a vehicle's characteristics, for an online marketplace's automated pricing tool.

**[View the report (PDF)](https://github.com/rupertjvv/stats-project-comp/blob/main/S244_Regression_Project_2026.pdf)**.
If the inline preview doesn't load, use the
[raw download](https://raw.githubusercontent.com/rupertjvv/stats-project-comp/main/S244_Regression_Project_2026.pdf).

## Contents

| File | Description |
|------|-------------|
| `S244_Regression_Project_2026.Rmd` | Full analysis (EDA → model building → diagnostics → interpretation → predictions). Knit to PDF. |
| `S244_Regression_Project_2026.pdf` | Knitted submission (6 pages). |
| `<Group_name>.txt` | Competition predictions, written on knit. Set `group_name` in the `predict` chunk first: it names both the column and the file. |
| `resources/` | Project brief, train/test data, and the Statistics 244 lecture slides and practical scripts. |

## Approach

Everything in the report is restricted to methods actually covered in Statistics 244
(Chapters 1 to 4 and 7), which is what the brief requires.

- **Response transformation.** Box-Cox over the course's grid
  $\lambda \in \{2, 1, 0.5, 0, -1\}$, evaluated with the Lilliefors test, adjusted $R^2$
  and validation RMSE. $\lambda = 0$ (log) wins on all three.
- **Variables dropped.** `listing_id` (identifier), `model_year` (mirrors `vehicle_age`),
  then `colour` + `warranty_months` (both AIC and BIC) and `province` (BIC).
- **Selection.** Backward `step()` under AIC and BIC, compared on the validation set.
  Stepwise rather than all-subsets so that each factor is added/removed as a whole block.
- **Refinement.** Quadratic `vehicle_age` and `mileage`, plus `segment ×` both age terms
  so the depreciation curve can differ by segment. `make:segment` was tested and rejected
  as overfitting (training RMSE drops, validation RMSE jumps).
- **Validation.** 80/20 split, `set.seed(244)`, RMSE in rand as the primary metric.
- **Diagnostics.** Residual and Q-Q plots, Lilliefors (p = 0.085, normality not rejected),
  VIF (max 4.37), leverage $h_{ii} > 2(p+1)/n$ and standardised residuals $|r_i| > 2$.
- Validation RMSE ≈ **R34,068** (median price ≈ R141,500); final model refit on all 2,119 cars.

## Reproducing

Requires R (≥ 4.6) with `dplyr`, `ggplot2`, `ggpubr`, `scales`, `car`, `nortest`.
Open in RStudio and **Knit**, or:

```r
rmarkdown::render("S244_Regression_Project_2026.Rmd")
```

> Note: plots are rendered with `dev = "png"` rather than the default `pdf` device.
> R's `pdf()` device references Helvetica without embedding it, which leaves the plot
> axis labels blank in viewers that can't substitute the font.
