# Curated examples: 12B.6C

The catalogue selects three teaching use cases for each of the 166 exports. `case_catalog.csv` records the exact manual call, source topic and line, its nearby interpretation, guards and intended outcome. The readable `EXAMPLE_INDEX.md` is an index, not a substitute for the full Rd source. Topic scripts preserve setup and order, with instrumentation around the selected calls. Zero-argument functions have distinct downstream use cases, not artificially varied signatures. A single case selector reruns the entire associated topic in its own R process; it is not a minimal standalone dependency slice. Cases in a topic are not independent Monte Carlo replicates.

## Windows 11 or other supported R platform

1. Extract the matching snapshot to a directory, e.g. `C:/CCAflow-validation/CCAflow`. Install that exact source with the library profile from `inst/environment` and confirm `packageVersion("CCAflow")`. Do not install external engines merely to satisfy a check; use the explicit profile probes first.
2. From PowerShell, with the actual Rscript on PATH, run:

```powershell
Rscript --vanilla C:/CCAflow-validation/CCAflow/inst/examples/12B6C/run_examples.R C:/CCAflow-validation/CCAflow C:/CCAflow-validation/examples-run-01 --timeout=1800
```

3. To repeat a single topic or case in a fresh process (new output folder every time):

```powershell
Rscript --vanilla C:/CCAflow-validation/CCAflow/inst/examples/12B6C/run_examples.R C:/CCAflow-validation/CCAflow C:/CCAflow-validation/examples-case-01 --case=cca_bootstrap_grouped-03
```

4. After separately validating optional engines, repeat with `--include-dontrun`. For CCA-Zoo set `RETICULATE_PYTHON` to the probed interpreter first. Stan smoke cases use short chains solely for plumbing, not posterior convergence. Optional `requireNamespace` guards remain; missing or unreached cases are not passes. Do not assume the requested case is independent of earlier setup or optional calls in the same topic.
5. Inspect `case_execution_ledger.csv`, `topic_execution_ledger.csv`, stdout/stderr and session information. A returned call is not numerical or pedagogical certification. `EXPECTED_ERROR_OBSERVED` requires the intended message; `EXPECTED_SUPPRESSION_OBSERVED` checks the corresponding output. A returned call with warnings requires review. A topic failure can block later calls, which remain in the denominator. Separate full `tools::Rd2ex` / `R CMD check` is still required, including nonselected examples and S3 methods. The runner records selected calls, not the success of each downstream expression individually; the topic exit is also retained.

All 498 selected cases are `NOT_RUN` at delivery. The catalogue does not assert correctness of optional engines, nominal bootstrap coverage, inference on observational examples, or external transfer. No actual execution or benchmark result has been fabricated.
