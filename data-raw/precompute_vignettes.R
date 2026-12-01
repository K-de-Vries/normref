devtools::load_all()
library(gamlss.dist); library(gamlss.tr)

out_dir <- "inst/extdata/precomputed"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
save_pre <- function(x, name) {
  attr(x, "normref_version") <- as.character(utils::packageVersion("normref"))
  saveRDS(x, file.path(out_dir, paste0(name, ".rds")), compress = "xz")
}

data(ids_data); data(ids_rel_data); data(ids_kn_data)

## ---------- Intro vignette ----------
mydata_BCPE_y14 <- shape_data(ids_data, age_name = "age", score_name = "y14", family = "BCPE")
mod_BCPE_y14 <- fb_select(mydata_BCPE_y14, age_name = "age", score_name = "shaped_score",
                          family = "BCPE", selcrit = "BIC")

mydata_BCPE_y7 <- shape_data(ids_data, age_name = "age", score_name = "y7", family = "BCPE")
mod_BCPE_y7 <- fb_select(mydata_BCPE_y7, age_name = "age", score_name = "shaped_score",
                         family = "BCPE", selcrit = "BIC")

norm_mod_BCPE_y14 <- normtable_create(mod_BCPE_y14, data = mydata_BCPE_y14, age_name = "age",
                                      score_name = "shaped_score", datarel = ids_rel_data,
                                      normtype = "IQ")

norm_mod_BCPE_newdata <- normtable_create(mod_BCPE_y14, newdata = ids_data[1:5, c("age", "y14")],
                                          age_name = "age", score_name = "y14",
                                          datarel = ids_rel_data)

# truncated model + reliability CIs
gamlss.tr::gen.trun(par = c(0, 34), family = "NO", name = "tr34", type = "both")
mydata_NOtr34 <- shape_data(ids_kn_data, age_name = "age_years", score_name = "rawscore",
                            family = "NOtr34")
mod_NOtr34_KN <- fb_select(mydata_NOtr34, age_name = "age_years", score_name = "shaped_score",
                           family = "NOtr34")
item_variables_kn <- which(substr(colnames(ids_kn_data), 1, 2) == "KN")
rel_est <- reliability_window(ids_kn_data, age_name = "age_years",
                              item_variables = item_variables_kn, window_width = 2)
norm_mod_BCPEtr34_KN <- normtable_create(mod_NOtr34_KN, data = mydata_NOtr34,
                                         age_name = "age_years", score_name = "shaped_score",
                                         datarel = rel_est, normtype = "IQ")

# sample_size_poly

res1 <- sample_size_poly(n_groups = 5, poly_degree = 3, n0 = 400)

d <- ids_data
d$age_group <- cut(d$age, breaks = seq(6, 18, by = 1))
v <- tapply(d$y7, d$age_group, var, na.rm = TRUE)
res2 <- sample_size_poly(n_groups = length(v), poly_degree = 2, n0 = 300, variances = v)

save_pre(list(mod_BCPE_y14 = mod_BCPE_y14,
              mod_BCPE_y7 = mod_BCPE_y7,
              norm_mod_BCPE_y14 = norm_mod_BCPE_y14,
              norm_mod_BCPE_newdata = norm_mod_BCPE_newdata,
              norm_mod_BCPEtr34_KN = norm_mod_BCPEtr34_KN,
              res1 = res1, 
              res2 = res2),
         "intro_vignette")

## ---------- Bootstrap vignette ----------
# Copy the model-fitting code of the vignette 

# Case 1
gamlss.tr::gen.trun(par = c(34), family = "BCCG", name = 'tr34', type = "right")

mydata.BCCGtr34 <- shape_data(
  ids_data,
  age_name = "age",
  score_name = "y7",
  family = "BCCGtr34"
)

mod.BCCGtr34 <- fb_select(
  data = mydata.BCCGtr34,
  age_name = "age",
  score_name = "shaped_score",
  family = "BCCGtr34",
  selcrit = "BIC"
)

boot.BCCGtr34 <- boot_subtest(mod.BCCGtr34, age_name = "age", normtype = "IQ", B = 1000,
                              min_age = 5, max_age = 20, parallel = TRUE, seed = 1)
boot.BCCGtr34.reselect <- boot_subtest(mod.BCCGtr34, age_name = "age", normtype = "Z", B = 2000,
                                       min_age = 5, max_age = 20, parallel = TRUE, reselect = TRUE,
                                       fb_control = list(method = "RS(30)"), seed = 2)

# Case 2
mydata1 <- shape_data(ids_data, age_name = "age", score_name = "y7",  family = "BCCGtr34")
mod1 <- fb_select(mydata1, age_name = "age", score_name = "shaped_score", family = "BCCGtr34")
mydata2 <- shape_data(ids_data, age_name = "age", score_name = "y14", family = "BCCGtr34")
mod2 <- fb_select(mydata2, age_name = "age", score_name = "shaped_score", family = "BCCGtr34")

normtable1 <- normtable_create(mod1, mydata1, age_name = "age", score_name = "shaped_score", trim = Inf)
normtable2 <- normtable_create(mod2, mydata2, age_name = "age", score_name = "shaped_score", trim = Inf)
comp_data <- composite_shape(list(y7 = normtable1, y14 = normtable2))
comp_model <- fb_select(comp_data, age_name = "age", score_name = "z_sum", family = "NO")


boot_comp <- boot_composite(list(y7 = mod1, y14 = mod2), composite_model = comp_model,
                            age_name = "age", composite_score_name = "z_sum", normtype = "Z",
                            step_size_score = 0.1, B = 1000, parallel = TRUE, seed = 3)

# Case 3
frame_uniform <- function(n) {
  runif(n, min = 5, max = 20)
}

frame_boundary_enriched <- function(n) {
  n_mid <- round(n * 0.80)
  n_low <- round(n * 0.10)
  n_high <- n - n_mid - n_low
  c(
    runif(n_mid, min = 5, max = 20),
    runif(n_low, min = 5, max = 8),
    runif(n_high, min = 17, max = 20)
  )
}

# 2. Simulate Plan 1: Uniform N = 500
plan_unif_500 <- boot_subtest(
  model = mod.BCCGtr34,
  age_name = "age",
  score_name = "y7",
  boot_type = "parametric",
  n_sim = 500,
  age_sampling_frame = frame_uniform,
  normtype = "Z",
  min_age = 5,
  max_age = 20,
  B = 1000,
  parallel = TRUE,
  seed = 123
)

# 4. Simulate Plan 2: Uniform N = 1000
plan_unif_1000 <- boot_subtest(
  model = mod.BCCGtr34,
  age_name = "age",
  score_name = "y7",
  boot_type = "parametric",
  n_sim = 1000,
  age_sampling_frame = frame_uniform,
  normtype = "Z",
  min_age = 5,
  max_age = 20,
  B = 1000,
  parallel = TRUE,
  seed = 123
)

# 3. Simulate Plan 3: Boundary-Enriched N = 1000
plan_boundary_1000 <- boot_subtest(
  model = mod.BCCGtr34,
  age_name = "age",
  score_name = "y7",
  boot_type = "parametric",
  n_sim = 1000,
  age_sampling_frame = frame_boundary_enriched,
  normtype = "Z",
  min_age = 5,
  max_age = 20,
  B = 1000,
  parallel = TRUE,
  seed = 123
)

# Save results

save_pre(list(boot.BCCGtr34 = boot.BCCGtr34,
              boot.BCCGtr34.reselect = boot.BCCGtr34.reselect,
              boot_comp = boot_comp,
              plan_unif_500 = plan_unif_500,
              plan_unif_1000 = plan_unif_1000,
              plan_boundary_1000 = plan_boundary_1000),
         "bootstrap_vignette")