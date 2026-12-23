# Applied case studies

Run each script in a fresh R session. Only iris and mtcars are observed public R datasets; the other ten are synthetic teaching analogues, not field data. No script was executed in R here.

- `01-soil-plant.R`: **Soil fertility and plant traits**. Synthetic agronomy data; paired plots; descriptive association, not nutrient causation.
- `02-iris.R`: **Morphology across organ blocks**. Observed iris measurements; species composition can induce association; no causal interpretation.
- `03-motor-traits.R`: **Vehicle design and performance**. Observed mtcars; small observational sample, no population inference.
- `04-blocked-factorial.R`: **Fertilizer by irrigation in blocks**. Simulated factorial design; sequential effects depend on term order; no design-specific p-values.
- `05-split-plot.R`: **Whole plots and subplots**. Synthetic whole plots; decomposition is descriptive, not a mixed-model error test.
- `06-confounding.R`: **Environmental covariate adjustment**. Simulated shared driver; partial linear association is not causal identification.
- `07-lagged.R`: **Climate and delayed crop response**. Simulated ordered series; fixed lag is known here, not selected from observed associations.
- `08-functional.R`: **Seasonal curves**. Synthetic curves on a common grid; basis coefficients are the fitted representation.
- `09-repeated.R`: **Repeated plant measurements**. Simulated repeated subject observations; wide representation, no repeated-measures inference.
- `10-multiblock.R`: **Soil, plant and environment**. Synthetic aligned blocks; MAXVAR objective differs from pairwise canonical roots.
- `11-contamination.R`: **Sensitivity to extreme observations**. Synthetic contamination; compare observed and resistant scatter estimands, do not delete rows.
- `12-validation.R`: **Independent holdout and stability**. Synthetic iid rows; disjoint IDs, fixed validation, no tuning on holdout.
