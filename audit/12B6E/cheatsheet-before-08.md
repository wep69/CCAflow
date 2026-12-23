# Selection and consensus ranking

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Selection criteria and threshold sensitivity

Choose metric and threshold → Apply three-state rule → Inspect threshold persistence

**API:** cca_agri_data, cca_ridge, cca_select_variables, cca_selection_table, cca_sensitivity

**Guardrail:** Threshold persistence is not bootstrap selection probability.

Source: `29-threshold-selection.Rmd`

## Individual and consensus ranking

Rank a fixed variable universe → Aggregate positions or Pareto → Compare agreement

**API:** cca_agri_data, cca_ridge, cca_rank_variables, cca_rank_consensus, cca_rank_compare, cca_rank_plot

**Guardrail:** Ties and missing criteria must remain explicit.

Source: `30-ranking-consensus.Rmd`
