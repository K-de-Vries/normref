# normref
 
[![CRAN version](https://www.r-pkg.org/badges/version/normref)](https://CRAN.R-project.org/package=normref)
[![License: GPL (>= 3)](https://img.shields.io/badge/License-GPL%20%28%3E%3D%203%29-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24745248.svg)](https://doi.org/10.5281/zenodo.24745249)
 
**Continuous norming of psychological and educational tests in R.**
 
`normref` estimates normed scores as a continuous function of age or another norm predictor, using regression-based norming with Generalized Additive Models for Location, Scale, and Shape (GAMLSS).
 
## Features
 
- **Model selection:** free order selection of GAMLSS models
- **Norm tables:** z-scores, IQ scores and other norm types, also for new samples
- **Reliability:** age-dependent reliability estimation from item-level data
- **Measurement error:** confidence intervals for normed scores, based on estimated or user-supplied reliability
- **Sampling error:** nonparametric bootstrap estimates of normed score sampling error
- **Composite scores:** normed scores for combinations of subtests
- **Visualization:** norm curves, reliability across age and normed score precision

## Installation
 
Install the released version from CRAN:
 
```r
install.packages("normref")
```
 
Or install from GitHub:
 
```r
# install.packages("remotes")
remotes::install_github("K-de-Vries/normref")
```
 
## Quick start
 
This toy example computes age-dependent IQ-scale norms for Test 14 in `ids_data`, an anonymized and perturbed version of IDS data that is included in the package.
 
```r
library(normref)
 
data("ids_data")
 
# 1. Prepare the scores for the chosen distribution
mydata <- shape_data(
  data = ids_data,
  age_name = "age",
  score_name = "y14",
  family = "BB"
)
 
# 2. Select the polynomial degrees using the BIC
mod <- fb_select(
  data = mydata,
  age_name = "age",
  score_name = "shaped_score",
  family = "BB",
  selcrit = "BIC"
)
 
# 3. Create the norm table
norms <- normtable_create(
  model = mod,
  data = mydata,
  age_name = "age",
  score_name = "shaped_score",
  normtype = "IQ"
)
 
# 4. Plot the norm curves
plot_normtable(normtable = norms)
```
 
In your own analyses, compare candidate distributions and check model fit before using the norms. The introductory vignette shows how.
 
## Documentation
 
- [Introduction to normref](https://CRAN.R-project.org/package=normref/vignettes/intro_to_normref.html): model comparison and diagnostics, confidence intervals, reliability estimation, composite scores, new samples and truncated distributions
- [Visualizing Normed Score Precision with normref](https://cran.r-project.org/web/packages/normref/vignettes/normed_score_precision_bootstrap.html): nonparametric bootstrap estimates of normed score sampling error and visualization of normed score precision

To see the vignettes for your installed version:
 
```r
browseVignettes("normref")
```
 
## Citation
 
To cite the package, run:
 
```r
citation("normref")
```
 
For the methodology, see:

- **Regression-based norming tutorial:** Timmerman, M. E., Voncken, L., & Albers, C. J. (2021). A tutorial on regression-based norming of psychological tests with GAMLSS. *Psychological Methods, 26*(3), 357–373. <https://doi.org/10.1037/met0000348>
- **Free order model selection:** Voncken, L., Albers, C. J., & Timmerman, M. E. (2019). Model selection in continuous test norming with GAMLSS. *Assessment, 26*(7), 1329–1346. <https://doi.org/10.1177/1073191117715113>
- **GAMLSS:** Rigby, R. A., & Stasinopoulos, D. M. (2005). Generalized additive models for location, scale and shape. *Journal of the Royal Statistical Society: Series C (Applied Statistics), 54*(3), 507–554. <https://doi.org/10.1111/j.1467-9876.2005.00510.x>

## Questions and bug reports
 
Please [open an issue](https://github.com/K-de-Vries/normref/issues). Include a minimal reproducible example if possible, without confidential data.
 
