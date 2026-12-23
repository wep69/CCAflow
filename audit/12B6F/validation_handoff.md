# Handoff 12C: frozen testing snapshot 0.9.3.9017

This is a source snapshot for controlled local validation, not an R-built release or a certified scientific package. Use the exact tar.gz and accompanying SHA-256. The 12C protocol must work on a new extracted copy, an isolated R library, and separate output directories. Never rewrite the frozen archive. Any correction after testing requires a successor version and rerun of affected checks.

## Order and evidence

Follow `validation_tasks.csv`: identity, parse/install/API, regression, numerical parity, optional engines, inference and external validation, examples and vignettes, capability guards, build/check, then release decision. Preserve stdout/stderr, exit codes, test/skipped ledgers, actual numerical outputs, sessionInfo, dependency versions, toolchain, input hashes, seeds and R/OS details. Existing environment preparation is in `inst/environment/README.md`; selected examples in `inst/examples/12B6C/README.md`. The Python candidate and Stan compilation must be tested in separate explicit profiles. No installation or dependency upgrades should occur silently. Full execution orchestration and acceptance scripts belong to 12C.

Run only against the exact source version. Archive SHA-256 identifies bytes; version alone does not. R CMD build may exclude `audit/` and `MANIFEST.sha256` by design; retain the original source and evidence outside the built archive. A built archive has its own digest.

## Scope

`release_scope.csv` classifies all 870 combinations; source presence is distinct from scientific policy and actual runtime. None is certified. Exploratory root bounds are not validated confidence intervals; no BCa/simultaneous/nuisance procedures or generic structured inference are promised. F01 and F06 remain release blockers as tracked; F15 blocks certification of unverified engines. Any narrowed public scope must be explicitly approved, not silently inferred. Absent optional engines, guards, missing or skipped cases are not successes. A successful R CMD check is necessary but not sufficient for scientific certification.

The reading edition remains 0.9.3.9016 (40 HTML chapters and 137-page PDF), with six legacy sources and earlier reference atlas. R code in these documents has not been executed. No claim is made for actual Windows compatibility.
