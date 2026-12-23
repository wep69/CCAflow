#!/usr/bin/env python3
"""CCAflow 0.9.3.9018 programmatic cheatsheet (exact reference, 166/166 exports).

Source of truth: ../../facts.md section 6 (signature = \\usage in man/*.Rd,
panel assignment) + section 5 panel themes; coverage asserted against
../../../repo/NAMESPACE. Palette D 'manguezal'.
Outputs: CCAflow_cheatsheets_0.9.3.9018.pdf + coverage_map.csv here, and a
copy at ../inst/cheatsheets/CCAflow-cheatsheet.pdf.
"""
import csv, re, shutil, textwrap
from collections import Counter, OrderedDict
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle, FancyBboxPatch

HERE = Path(__file__).resolve().parent
FACTS = HERE.parents[1] / "facts.md"                 # infographics-en/facts.md
NAMESPACE = HERE.parents[2] / "repo" / "NAMESPACE"   # CCAflow/repo/NAMESPACE
PDF_OUT = HERE / "CCAflow_cheatsheets_0.9.3.9018.pdf"
PDF_COPY = HERE.parent / "inst" / "cheatsheets" / "CCAflow-cheatsheet.pdf"
MAP_OUT = HERE / "coverage_map.csv"
VERSION = "0.9.3.9018"

# Palette D — manguezal
DARK, GREEN, LIGHT, CREAM, TERRA = "#10251f", "#256d4f", "#8fbf6f", "#f0ead2", "#b5542d"
INK = "#1c2b26"

# One-line purpose per export (derived from name, signature, help-page title
# and panel theme in facts.md; guardrails from facts.md section 4 kept).
PURPOSE = {
 # 01 Start here
 "cca_prepare": "Prepare paired X/Y blocks: centering, scaling, missing-value handling.",
 "cca_audit": "Audit paired blocks: dimensions, missingness, near-duplicate variables (near_cor).",
 "cca_recommend": "Recommend a CCA route from data features (nonlinear / mixed / functional / multiblock / outliers).",
 "cca_set_metadata": "Attach ids, groups and supplementary metadata to a CCAflow object.",
 "cca_version_info": "Report package version and which optional engines are detected.",
 "cca_capabilities": "Inspect the capability registry for a method/procedure in a given context.",
 "cca_object_schema": "Inspect the structural schema/version of a CCAflow object.",
 "cca_upgrade_object": "Migrate a CCAflow object to the current structural schema.",
 # 02 Core
 "cca_fit": "Dispatcher: fit two-block CCA by named method; extra arguments passed on.",
 "cca_classic": "Classical full-rank canonical correlation analysis of X and Y.",
 "cca_ridge": "Ridge-regularized CCA with separate X/Y penalties (lambda_x, lambda_y).",
 "cca_shrinkage": "Shrinkage CCA (internal or corpcor engine; marginal or joint scope).",
 "cca_fit_prepared": "Fit a method to explicitly prepared paired data.",
 "cca_refit": "Refit an existing model specification on new prepared data, with overrides.",
 "cca_canonical_metrics": "Inspect canonical association and optimization metrics of a fit.",
 "cca_diagnose": "Run fit diagnostics against a cutoff (default 0.975).",
 # 03 Sparse / robust
 "cca_sparse": "Sparse CCA (internal alternating-threshold engine, or PMA).",
 "cca_elastic": "Elastic-net CCA: alternating penalized least squares, L1+L2; not globally optimal.",
 "cca_group_sparse": "Group-sparse CCA with declared X/Y variable groups.",
 "cca_sparse_support": "Report sparse direction support vs effective input-coefficient support.",
 "cca_project_structured": "Project structured new observations with the training representation.",
 "cca_robust": "Robust CCA (winsorized, robustbase or MASS engine).",
 "cca_mcd": "Minimum-covariance-determinant robust CCA.",
 "cca_robust_sparse": "Robust preprocessing followed by sparse CCA.",
 "cca_robust_kernel": "Robust preprocessing followed by kernel CCA.",
 "cca_robust_compare": "Compare robust CCA routes on the same X/Y.",
 # 04 Nonlinear / latent
 "cca_rank": "Rank-transformed CCA for monotone association.",
 "cca_copula": "Gaussian-copula (normal-score) CCA for monotone association.",
 "cca_nonlinear": "Dispatcher for nonlinear CCA: kernel, rank, copula or deep.",
 "cca_kernel": "Kernel CCA (RBF / linear / polynomial); large gamma drives training r to the ceiling.",
 "cca_probabilistic": "Probabilistic (latent-variable) CCA.",
 "cca_bayes": "Bayesian CCA via Stan — did not converge in validation; not for posterior inference.",
 "cca_deep": "Deep CCA adapter via user callbacks (model/fit/transform); no built-in trained network.",
 "cca_zoo": "CCA-Zoo Python adapter (reticulate); probed only in pinned env, CCA-Zoo 4.x blocked.",
 "cca_mixed": "Mixed-data CCA for continuous/categorical blocks.",
 # 05 Structured / multiblock
 "cca_functional": "Functional CCA on spline bases over time grids.",
 "cca_dynamic": "Lagged / dynamic CCA between blocks.",
 "cca_repeated": "Repeated-measures CCA from long data (id, time, x_vars, y_vars).",
 "cca_multiway": "Multiway / tensor-helper CCA route.",
 "cca_gcca": "Generalized CCA for more than two blocks (connection matrix, scheme).",
 "cca_rgcca": "Regularized GCCA via RGCCA route (tau, sparsity).",
 "cca_sgcca": "Sparse generalized CCA.",
 "cca_tgcca": "Tensor GCCA — unavailable in RGCCA 3.0.3; blocked by the capability guard.",
 "cca_kernel_gcca": "Kernel or functional GCCA for multiblock data.",
 "cca_maxvar": "Common-score MAXVAR GCCA and observed multiblock associations.",
 # 06 Inference
 "cca_infer": "Sequential Wilks lambda / Bartlett inference — classical full-rank fit only (optional Rao).",
 "cca_permutation": "Permutation test of canonical dimensions; requires justified exchangeability.",
 "cca_permutation_time": "Time-respecting cyclic-shift permutation; requires cyclic invariance.",
 "cca_permutation_sequential": "Sequential rank permutation (Roy/Wilks), closed testing; not intervals for magnitudes.",
 "cca_select_components": "Select number of components by Wilks, permutation or cross-validation.",
 "cca_bootstrap_ci": "Exploratory percentile/basic bootstrap bounds — coverage NOT established, not calibrated 95% CI.",
 # 07 Bootstrap / stability
 "cca_bootstrap": "Pairs bootstrap of a fit (iid sampling units assumed); bounds exploratory (F06).",
 "cca_bootstrap_grouped": "Grouped bootstrap resampling whole groups.",
 "cca_stability": "Bootstrap stability of weights, loadings and correlations.",
 "cca_resampling_plan": "Build a paired resampling plan (pairs/stratified/cluster/hierarchical/block schemes).",
 "cca_bootstrap_design": "Apply a resampling plan: design-aware bootstrap refits.",
 "cca_align": "Align candidate components to a reference (global matching, gap/similarity guards).",
 "cca_subspace": "Compare canonical loading subspaces (principal-angle geometry).",
 "cca_align_bootstrap": "Align bootstrap draws to the reference fit.",
 "cca_ellipsoid": "Empirical ellipsoid region for aligned refit draws; not coverage-calibrated.",
 "cca_score_uncertainty": "Empirical uncertainty region for scores/centroid of selected rows.",
 "cca_subspace_stability": "Empirical loading-subspace stability — not a confidence set for the population subspace.",
 "cca_loading_uncertainty": "Empirical uncertainty region for a variable loading / cross-loading.",
 # 08 Validation
 "cca_validate": "Repeated k-fold CV: held-out canonical correlations plus split success/failure ledger.",
 "cca_validate_time": "Rolling-origin time-series validation.",
 "cca_validate_grouped": "Grouped CV keeping whole groups intact across folds.",
 "cca_nested_cv": "Nested CV: inner tuning, outer honest generalization estimate.",
 "cca_tune": "Tune hyperparameters by CV over a grid (use nested CV for an unbiased estimate).",
 "cca_compare": "Compare CCA methods, optionally by cross-validation.",
 "cca_validation_audit": "Audit attempted validation splits, successes and failures.",
 "cca_external_validate": "Validate fixed training directions on external X/Y (conditional holdout target).",
 "cca_multiblock_tune": "Tune multiblock tau / sparsity / ncomp (RGCCA or multiCCA engines).",
 "cca_multiblock_cv": "Multiblock cross-validation for response prediction (k-fold / LOO).",
 "cca_multiblock_stability": "Bootstrap/stability assessment of a multiblock fit.",
 "cca_multiblock_metrics": "Observed multiblock association metrics for a fit.",
 # 09 Design
 "cca_prepare_design": "Design-aware paired preparation: id pairing, roles, metadata; training-only transforms.",
 "cca_apply_recipe": "Apply the training preparation recipe to new X/Y without leakage.",
 "cca_means": "Treatment/cell means of prepared paired data.",
 "cca_experimental": "Experimental CCA at individual or treatment-mean level.",
 "cca_project_experimental": "Project new experimental units through a fitted experimental CCA.",
 "cca_weighted_means": "Weighted paired treatment means.",
 "cca_adjusted_means": "Fixed-effect covariate-adjusted paired treatment means.",
 # 10 Partial / multilevel
 "cca_partial": "Partial CCA adjusting both blocks for nuisance covariates (training-only).",
 "cca_project_partial": "Project new prepared data through a partial CCA fit.",
 "cca_decompose_effects": "Decompose paired data into declared experimental effects.",
 "cca_multilevel": "Multilevel (between/within unit) decomposition of paired data.",
 "cca_fit_effect": "Fit CCA to one effect from a decomposition.",
 "cca_decompose_strata": "Decompose nested experimental strata.",
 "cca_mixed_means": "Random-intercept (mixed-model) adjusted paired means.",
 # 11 Structure
 "cca_structure": "Structure coefficients (loadings/cross-loadings) and verified standardized weights.",
 "cca_structure_plot": "Plot loadings / cross-loadings / weights (dot, lollipop, bar, heatmap).",
 "cca_contribution": "Variable contributions to the canonical variates.",
 "cca_redundancy": "Redundancy and variance extracted by projection (joint projection if nonorthogonal).",
 "cca_weight_diagnostics": "Weight diagnostics: suppressor/bipolar patterns and weight-inflation flags.",
 # 12 Importance
 "cca_importance": "Aggregated variable importance across components.",
 "cca_importance_plot": "Plot aggregated variable-importance metrics.",
 "cca_importance_permutation": "External permutation importance on held-out data.",
 "cca_importance_dropout": "External dropout (leave-one-variable-out) importance.",
 "cca_importance_group": "Group-level aggregated variable importance.",
 "cca_compare_importance": "Compare variable importance across fitted models.",
 "cca_importance_group_plot": "Plot group/block importance shares.",
 "cca_bootstrap_importance": "Bootstrap variable importance and descriptive rank stability.",
 "cca_bootstrap_importance_plot": "Plot bootstrap importance / ranks / top-k / consensus / selection.",
 "cca_importance_distribution_plot": "Plot bootstrap importance, rank and consensus distributions.",
 # 13 Selection / ranking
 "cca_selection_criteria": "List the descriptive variable-selection rules/criteria.",
 "cca_select_variables": "Select variables by combining rules (all / any / at least k).",
 "cca_sensitivity": "Threshold-sensitivity of variable selection over a threshold grid.",
 "cca_sensitivity_plot": "Plot selection sensitivity (curve or heatmap).",
 "cca_rank_variables": "Rank variables by canonical metrics (component or aggregate level).",
 "cca_rank_consensus": "Consensus ranking (mean / median / Borda / weighted / Pareto).",
 "cca_rank_compare": "Compare rankings and their descriptive agreement.",
 "cca_rank_table": "Rank results as a long or wide table.",
 "cca_selection_table": "Selection results as a long or summary table.",
 "cca_rank_plot": "Plot variable ranks (heatmap, bump or consensus).",
 "cca_selection_plot": "Plot variable selection (heatmap or counts).",
 # 14 Clustering I
 "cca_cluster": "Cluster individual canonical scores (k-means / Ward.D2 / average / complete).",
 "cca_cluster_plot": "Plot canonical-score clusters on chosen axes.",
 "cca_cluster_means": "Cluster treatment means, with supplementary replications.",
 "cca_cluster_means_plot": "Plot treatment-mean clusters, optionally showing replicates.",
 "cca_cluster_extended": "Extended clustering engines (PAM / DBSCAN / HDBSCAN / spectral + core methods).",
 "cca_cluster_compare": "Compare clustering methods on canonical scores.",
 "cca_cluster_soft": "Soft partitions: Gaussian-mixture or fuzzy clustering.",
 # 15 Clustering II
 "cca_coassociation": "Coassociation matrix from a set of partitions.",
 "cca_cluster_consensus": "Consensus partition from multiple partitions.",
 "cca_cluster_bootstrap": "Fixed-reference bootstrap clustering.",
 "cca_cluster_validate": "Internal descriptive cluster-validation indices.",
 "cca_partition_agreement": "Agreement between two partitions.",
 "cca_cluster_validation_plot": "Plot cluster-validation results.",
 "cca_cluster_stability": "Stability of a partition against a reference partition.",
 "cca_cluster_3d": "Interactive 3D display of canonical-score clusters.",
 # 16 Geometry / visualization
 "cca_scores_2d": "2D canonical scores for one block on chosen axes.",
 "cca_vectors_2d": "2D variable vectors for the canonical axes.",
 "cca_biplot_panels": "Biplot panels with separate score and vector scales.",
 "cca_scores_3d": "Interactive 3D canonical scores.",
 "cca_vectors_3d": "Interactive 3D variable vectors.",
 "cca_uncertainty_geometry": "Geometry of an empirical bootstrap uncertainty region.",
 "cca_uncertainty_plot": "Plot an empirical uncertainty region, optionally with draws.",
 "cca_selection_stability_plot": "Plot selection / top-k / sign-stability frequencies.",
 "cca_rank_probability_plot": "Plot rank probabilities (attempted vs valid denominator).",
 # 17 Simulation
 "cca_agri_data": "Generate the agronomy teaching dataset (paired blocks; no bundled data).",
 "cca_simulate": "Simulate paired blocks under 15 named scenarios.",
 "cca_simulation_catalog": "List the 30 controlled benchmark scenario families.",
 "cca_simulation_case": "Generate one controlled simulation case.",
 "cca_benchmark": "Controlled two-block Gaussian benchmark across methods and replicates.",
 "cca_calibrate": "Monte Carlo calibration of classical CCA inference.",
 "cca_learning_curve": "Learning curves: external vs training association as n grows.",
 "cca_learning_plot": "Plot learning-curve metrics by component.",
 # 18 Tours I
 "cca_teach": "Canonical Correlation Learning Lab (intro / intermediate / advanced).",
 "cca_tour": "Projection tour of the canonical space (optional spinifex renderer).",
 "cca_grand_tour": "Grand tour: random projection path through the canonical space.",
 "cca_guided_tour": "Guided tour toward an objective projection.",
 "cca_basis_tour": "Tour interpolating from a start basis to a target basis.",
 "cca_compare_tour": "Compare projection tours of two fits.",
 "cca_outlier_tour": "Outlier-focused projection tour with a robust engine.",
 # 19 Tours II
 "cca_tour_keyframes": "Extract keyframes from a tour (even or objective strategy).",
 "cca_tour_render": "Render a tour frame/animation (spinifex/static; plotly/gganimate).",
 "cca_explorer": "Explorer of the top variables for a component (optionally interactive).",
 "cca_tour_frames": "Validated tour frame data for rendering and export.",
 "cca_tour_animation": "Interactive tour animation object.",
 # 20 Publication
 "cca_plot": "Main plot dispatcher (scree and other types; optionally interactive).",
 "theme_cca_publication": "Publication ggplot2 theme for CCAflow plots.",
 "cca_palette": "CCAflow colour palette (n colours, optional grayscale).",
 "cca_export": "Export a plot at a journal preset size and DPI.",
 "cca_table": "Standardized results table (data.frame / markdown / LaTeX / HTML / CSV / Word).",
 "cca_report": "Reproducible report (markdown / HTML / Word) with figures.",
 "cca_export_figure": "Editorial figure export at a set size and DPI.",
}

def parse_facts():
    text = FACTS.read_text(encoding="utf-8")
    themes = {}
    for m in re.finditer(r"^\| (\d{2}) \| (.+?) \| (\d+) \|$", text, re.M):
        themes[int(m.group(1))] = (m.group(2).strip(), int(m.group(3)))
    sec6 = text.split("## 6.")[1].split("## 7.")[0]
    rows = []
    for line in sec6.splitlines():
        m = re.match(r"\| (\d+) \| `([^`]+)` \| (\d+) \| `([^`]+)` \| (.+?) \| `(.+)` \|$", line)
        if m:
            rows.append(dict(n=int(m.group(1)), name=m.group(2), panel=int(m.group(3)),
                             help=m.group(4), title=m.group(5).strip(), sig=m.group(6)))
    return themes, rows

def main():
    themes, rows = parse_facts()
    ns = re.findall(r"^export\(([^)]+)\)", NAMESPACE.read_text(), re.M)
    names = [r["name"] for r in rows]
    assert len(rows) == 166 and len(set(names)) == 166, len(rows)
    assert len(ns) == 166 and set(ns) == set(names), (set(ns) ^ set(names))
    assert set(PURPOSE) == set(names), set(names) ^ set(PURPOSE)
    counts = Counter(r["panel"] for r in rows)
    assert len(themes) == 20 and all(counts[p] == themes[p][1] for p in themes), counts
    for r in rows:
        assert r["sig"].startswith(r["name"] + "("), r
        r["purpose"] = PURPOSE[r["name"]]
        r["theme"] = themes[r["panel"]][0]
    # group by panel, inventory order inside panel
    ordered = [r for p in range(1, 21) for r in rows if r["panel"] == p]

    # ---- layout (A4 landscape, points) ----
    W, H = 841.89, 595.28
    ML, MR, MT, MB = 34, 34, 46, 30          # margins; MT leaves header room
    TW = W - ML - MR
    SIG_CHARS = 198                            # DejaVu Sans Mono 6.3pt in TW-14
    def entry_h(r):
        r["sig_lines"] = textwrap.wrap(r["sig"], SIG_CHARS, break_long_words=False,
                                       break_on_hyphens=False,
                                       subsequent_indent="    ")
        return 12.5 + 8.4 * len(r["sig_lines"]) + 5.5
    # paginate: page 1 = cover/index; entries from page 2
    pages, cur, y = [], [], H - MT
    panel_start_page = {}
    for r in ordered:
        h = entry_h(r)
        new_panel = (not cur) or cur[-1][0]["panel"] != r["panel"]
        head_h = 30 if new_panel else 0
        if y - head_h - h < MB and cur:
            pages.append(cur); cur, y = [], H - MT
            new_panel, head_h = True, 30
        if new_panel:
            panel_start_page.setdefault(r["panel"], len(pages) + 2)
        cur.append((r, new_panel)); y -= head_h + h
        r["page"] = len(pages) + 2
    if cur: pages.append(cur)
    total = len(pages) + 1

    def new_page(pdf, pageno):
        fig = plt.figure(figsize=(W / 72, H / 72))
        ax = fig.add_axes([0, 0, 1, 1]); ax.set_xlim(0, W); ax.set_ylim(0, H); ax.axis("off")
        ax.add_patch(Rectangle((0, 0), W, H, facecolor="white", zorder=0))
        ax.add_patch(Rectangle((0, H - 30), W, 30, facecolor=DARK, zorder=1))
        ax.text(ML, H - 20, f"CCAflow  {VERSION}", color=CREAM, fontsize=10.5,
                fontweight="bold", va="center", zorder=2)
        ax.text(ML + 128, H - 20, "Integrated Canonical Correlation and Multiview Association Workflows",
                color=LIGHT, fontsize=8, va="center", zorder=2)
        ax.text(W - MR, H - 20, "CHEATSHEET  ·  166/166 exports", color=CREAM,
                fontsize=8.5, fontweight="bold", ha="right", va="center", zorder=2)
        ax.add_patch(Rectangle((0, H - 33), W, 3, facecolor=TERRA, zorder=1))
        ax.text(ML, 16, "Validation candidate — not on CRAN, no CRAN submission made.  "
                        "Signatures are the \\usage of man/*.Rd (facts.md §6); coverage asserted vs NAMESPACE.",
                fontsize=6.3, color="#5a6b63", va="center")
        ax.text(W - MR, 16, f"{pageno} / {total}", fontsize=7.5, color=GREEN,
                fontweight="bold", ha="right", va="center")
        return fig, ax

    with PdfPages(PDF_OUT) as pdf:
        # ---------- cover / index ----------
        fig, ax = new_page(pdf, 1)
        y = H - 62
        ax.text(ML, y, "Exact reference: every exported function — signature, purpose, panel",
                fontsize=15, fontweight="bold", color=DARK, va="center"); y -= 20
        ax.text(ML, y, "MIT + file LICENSE  ·  R >= 4.2.0  ·  Imports (6, all ship with R): stats, utils, grDevices, grid, splines, tools  ·  "
                       "34 S3 methods  ·  51 help pages  ·  46 vignettes  ·  no bundled datasets",
                fontsize=7.6, color=INK, va="center"); y -= 16
        ax.add_patch(FancyBboxPatch((ML, y - 13), TW, 20, boxstyle="round,pad=2,rounding_size=4",
                                    facecolor=CREAM, edgecolor=LIGHT, zorder=1))
        ax.text(ML + 8, y - 3, 'Install (pinned):   remotes::install_github("wep69/CCAflow", ref = "v0.9.3.9018")'
                               '        then  cca_version_info()  reports version + detected optional engines.',
                fontsize=8, family="monospace", color=DARK, va="center", zorder=2); y -= 34
        # four questions + guardrails, two columns
        colw = (TW - 18) / 2
        ax.text(ML, y, "KEEP FOUR QUESTIONS SEPARATE", fontsize=8.5, fontweight="bold", color=GREEN)
        ax.text(ML + colw + 18, y, "DECLARED GUARDRAILS — DO NOT SOFTEN", fontsize=8.5,
                fontweight="bold", color=TERRA); y -= 13
        left = ["1  Fit — how strongly are fitted canonical variates associated in training data?",
                "2  Inference — do canonical dimensions carry cross-block association?",
                "3  Stability — are weights, loadings, correlations stable under resampling?",
                "4  Generalization — how much association remains out of sample?",
                "A large in-sample canonical correlation is not, by itself, evidence of a",
                "useful or generalizable model."]
        right = ["• Bootstrap percentile bounds are exploratory: coverage NOT established (F06);",
                "  nominal_coverage_verified is always FALSE — not calibrated 95% CIs.",
                "• Wilks/Bartlett inference is classical full-rank only; it does not extend to",
                "  regularized, sparse, kernel or robust fits.",
                "• cca_bayes() Stan model did not converge in validation — no posterior inference.",
                "• Optional engines load only when available and requested; never auto-installed."]
        for i, (a, b) in enumerate(zip(left, right)):
            ax.text(ML, y - 11 * i, a, fontsize=7.7, color=INK, va="center")
            ax.text(ML + colw + 18, y - 11 * i, b, fontsize=7.7, color=INK, va="center")
        y -= 11 * 6 + 14
        ax.text(ML, y, "PANEL INDEX  (group = dense-infographic panel; page = first page of the group)",
                fontsize=8.5, fontweight="bold", color=GREEN); y -= 8
        for i, p in enumerate(range(1, 21)):
            cx = ML + (i // 10) * colw + (18 if i >= 10 else 0)
            cy = y - 15.5 * (i % 10) - 12
            if i % 2 == 0:
                ax.add_patch(Rectangle((cx - 4, cy - 6.5), colw - 6, 14.5,
                                       facecolor=CREAM, alpha=0.55, zorder=0))
            ax.add_patch(Rectangle((cx, cy - 5), 24, 11, facecolor=GREEN, zorder=1))
            ax.text(cx + 12, cy + 0.5, f"{p:02d}", fontsize=7.5, fontweight="bold",
                    color="white", ha="center", va="center", zorder=2)
            ax.text(cx + 29, cy + 0.5, themes[p][0], fontsize=7.8, color=INK, va="center")
            ax.text(cx + colw - 14, cy + 0.5, f"{themes[p][1]} fn · p.{panel_start_page[p]}",
                    fontsize=7.5, color=GREEN, ha="right", va="center")
        y -= 15.5 * 10 + 22
        ax.text(ML, y, "How to read each entry:  name() — purpose   ·   help page at right   ·   exact signature below in monospace.   "
                       "S3 methods (34) are registered in NAMESPACE and listed in facts.md §7; they are not exports.",
                fontsize=7.4, style="italic", color="#5a6b63", va="center"); y -= 26
        ax.text(ML, y, "FIVE README WORKED EXAMPLES  (self-contained, base R + CCAflow; numbers as printed in README, facts.md §3)",
                fontsize=8.5, fontweight="bold", color=GREEN); y -= 8
        examples = [
            ("1  Classical + inference", "d <- cca_agri_data(n=120, seed=42); fit <- cca_classic(d\\$X, d\\$Y); cca_infer(fit)",
             "r = 0.921, 0.796, 0.244, 0.158, 0.034 — Wilks/Bartlett belong to the classical full-rank fit."),
            ("2  Ridge & shrinkage", 'cca_simulate(n=100, scenario="collinear", seed=7); cca_ridge(..., lambda_x=0.2, lambda_y=0.2); cca_shrinkage(...)',
             "training r ridge 0.921/0.840/0.307, shrinkage 0.927/0.840/0.308 — choose penalties by nested resampling."),
            ("3  Sparse, internal engine", 'cca_simulate(n=150, p=12, q=10, scenario="sparse", seed=4); cca_sparse(..., engine="internal")',
             "r = 0.653, 0.402; nonzero X 7,9 of 12, Y 5,9 of 10 — stability selection before trusting selected variables."),
            ("4  Rank & copula", 'cca_simulate(n=150, scenario="heavy_tail", seed=11); cca_classic() vs cca_rank() vs cca_copula()',
             "first two training r: classic 0.721/0.646, rank 0.753/0.745, copula 0.734/0.712 — descriptive, not significance."),
            ("5  Out-of-sample CV", 'cca_validate(..., method="classic", params=list(ncomp=2), folds=5, repeats=3, seed=2026)',
             "training 0.919/0.861; held-out 0.890 (SD 0.041) / 0.821 (SD 0.092), 15/15 splits — keep cv\\$results and cv\\$ledger."),
        ]
        for i, (t, code, note) in enumerate(examples):
            cy = y - 21 * i - 11
            if i % 2 == 0:
                ax.add_patch(Rectangle((ML - 4, cy - 9), TW + 8, 20, facecolor=CREAM, alpha=0.55, zorder=0))
            ax.text(ML, cy + 4, t, fontsize=7.9, fontweight="bold", color=DARK, va="center")
            ax.text(ML + 150, cy + 4, code, fontsize=7.2, family="monospace", color="#23483a", va="center")
            ax.text(ML + 150, cy - 5.5, note, fontsize=7.4, color=INK, va="center")
        pdf.savefig(fig); plt.close(fig)

        # ---------- entry pages ----------
        for pi, page in enumerate(pages, start=2):
            fig, ax = new_page(pdf, pi)
            y = H - MT
            for idx, (r, new_panel) in enumerate(page):
                if new_panel:
                    p = r["panel"]
                    cont = "" if panel_start_page[p] == pi else "  (continued)"
                    ax.add_patch(Rectangle((ML, y - 21), TW, 23, facecolor=GREEN, zorder=1))
                    ax.add_patch(Rectangle((ML, y - 21), 44, 23, facecolor=DARK, zorder=2))
                    ax.text(ML + 22, y - 9.5, f"{p:02d}", fontsize=11, fontweight="bold",
                            color=LIGHT, ha="center", va="center", zorder=3)
                    ax.text(ML + 52, y - 9.5, themes[p][0] + cont, fontsize=10,
                            fontweight="bold", color="white", va="center", zorder=3)
                    ax.text(W - MR - 6, y - 9.5, f"{themes[p][1]} functions", fontsize=8,
                            color=CREAM, ha="right", va="center", zorder=3)
                    y -= 30
                h = entry_h(r)
                if idx % 2 == 0:
                    ax.add_patch(Rectangle((ML, y - h + 4), TW, h - 2,
                                           facecolor=CREAM, alpha=0.5, zorder=0))
                ax.add_patch(Rectangle((ML, y - h + 4), 3, h - 2, facecolor=LIGHT, zorder=1))
                ax.text(ML + 9, y - 6, f"{r['name']}()", fontsize=8.6, fontweight="bold",
                        family="monospace", color=DARK, va="center")
                ax.text(ML + 212, y - 6, r["purpose"], fontsize=7.9, color=INK, va="center")
                ax.text(W - MR - 4, y - 6, r["help"].replace("man/", "?"), fontsize=6.4,
                        family="monospace", color=TERRA, ha="right", va="center")
                for j, ln in enumerate(r["sig_lines"]):
                    ax.text(ML + 14, y - 17.5 - 8.4 * j, ln, fontsize=6.3,
                            family="monospace", color="#23483a", va="center")
                y -= h
            pdf.savefig(fig); plt.close(fig)

    with open(MAP_OUT, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["n", "export", "panel", "panel_theme", "help_page", "help_title",
                    "purpose", "signature", "pdf_page"])
        for r in ordered:
            w.writerow([r["n"], r["name"], f"{r['panel']:02d}", r["theme"], r["help"],
                        r["title"], r["purpose"], r["sig"], r["page"]])
    PDF_COPY.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(PDF_OUT, PDF_COPY)
    print(f"coverage {len(ordered)}/166  panels {dict(sorted(counts.items()))}")
    print(f"pages {total} (cover/index + {len(pages)} entry pages)")
    print(PDF_OUT); print(PDF_COPY); print(MAP_OUT)

if __name__ == "__main__":
    main()
