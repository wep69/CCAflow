# Environment preparation (Windows 11) | 12B.6F handoff

This is a candidate environment protocol, not a tested version lock. R >= 4.2.0 and testthat >= 3.0.0 are the only explicit version minima in DESCRIPTION. Other R dependencies require verification with the selected R release. Prefer 64-bit R and matching Python architecture. Use an isolated library and do not mix existing Rtools toolchains. CRAN binaries may reduce compilation needs. CCAflow contains no required compiled extension; optional RStan compilation still requires a compatible compiler.

## Profiles

| Profile | Purpose |
|---|---|
| core | R and six recommended/base imports; classical and internal estimators |
| test | testthat, vdiffr |
| engines | PMA, covariance engines, mixedCCA, RGCCA, multiCCA, lme4 and other declared tools |
| cluster | cluster, dbscan, mclust |
| graphics | ggplot2, plotly, static and interactive rendering, tours |
| reports | rmarkdown, knitr, flextable, officer; Pandoc separately |
| stan | rstan, posterior; compile and sampling separately |
| python | reticulate; external virtual environment separately |

`all` selects all declared suggested packages. A missing optional engine must be recorded as not tested, never silently considered validated. `cca_version_info()` is passive: `available` means metadata found and minimum satisfied; the Python row is always NA in this passive report; explicit probe results are recorded separately. It does not import Python or load the optional R namespaces.

## R setup in PowerShell

Extract the cumulative tar.gz into a writable directory. In the following commands, substitute actual paths, including the path to the R bin folder if Rscript is not on PATH. Start a fresh PowerShell, use a new isolated library, and avoid administrator privileges.

```powershell
$root = 'C:\CCAflow-validation\CCAflow'
$env:R_LIBS_USER = 'C:\CCAflow-validation\R-library'
New-Item -ItemType Directory -Force $env:R_LIBS_USER | Out-Null
Rscript --version
Rscript "$root\inst\environment\install_profile.R" $root test
Rscript "$root\inst\environment\install_profile.R" $root test --install
R.exe CMD INSTALL --no-multiarch $root
Rscript "$root\inst\environment\probe_environment.R" core C:\CCAflow-validation\core
Rscript "$root\inst\environment\probe_environment.R" test C:\CCAflow-validation\test
```

The probe reads the expected version from the extracted source DESCRIPTION and rejects a mismatched installed version. To run a copy of the probe outside the source tree, keep `probe_version.R` alongside it and pass `--expected-version=0.9.3.9017` explicitly. Version equality is not a file-integrity proof; verify the source manifest before installation. Archive `snapshot_identity.csv`.

Repeat the installation and probe for selected profiles. `--install` explicitly authorizes installation; no installation is performed by CCAflow or the default preview. Review warnings/errors and inspect installed versions, not just the exit code. Do not infer runtime validation from a successful namespace load. Use the subsequent 12C package test protocol for full regression, examples, build and check.

## CCA-Zoo and deep models

The existing adapter uses `latent_dimensions`; CCA-Zoo 4.0 changed this argument to `n_components` and its API is not covered. Version 2.5.0 is a proposed initial candidate based on the documented interface, **not a verified compatible dependency**. Versions 2.x and 3.x may pass the source generation guard but still require fit/predict tests. The deep interface accepts user-provided model/callbacks; no universal Torch/Lightning requirement is asserted.

```powershell
py -3.11 -m venv C:\CCAflow-validation\python-zoo
$py = 'C:\CCAflow-validation\python-zoo\Scripts\python.exe'
& $py -m pip install -r "$root\inst\environment\requirements-zoo-candidate.txt"
& $py -m pip check
& $py -m pip freeze | Set-Content C:\CCAflow-validation\python-freeze.txt
& $py "$root\inst\environment\probe_python.py" --smoke --output C:\CCAflow-validation\python-probe.json
$env:RETICULATE_PYTHON = $py
Rscript "$root\inst\environment\install_profile.R" $root python --install
Rscript "$root\inst\environment\probe_environment.R" python C:\CCAflow-validation\bridge --zoo-smoke
```

Stop if dependency resolution or `pip check` fails. Do not install arbitrary older NumPy/scikit-learn versions without checking distribution requirements. A direct Python pass is not an R bridge pass. Restart R before changing Python interpreters. The package rejects mismatched explicit interpreter paths rather than attempting to switch an initialized session. The candidate dependency file is not a complete lockfile; preserve `pip freeze`, pip check output, Python version and platform. The local resolver may need adjustments; document all changes.

## Stan and documentation

Install the Rtools release matching the R installation from CRAN, then install the `stan` profile. Run `Rscript "$root\inst\environment\probe_environment.R" stan C:\CCAflow-validation\stan --stan-compile`. This compiles the package's pCCA Stan model, but does not run sampling or establish posterior diagnostics. The adapter uses RStan, not CmdStan; installation of CmdStan is not required. Use a separate R session and later test actual sampling, divergences, R-hat and ESS. Record RStan and transitive headers/compiler versions. For reports install the `graphics` and `reports` profiles. Test Pandoc discovery (including RStudio's bundled Pandoc), static export, HTML widgets, and PDF vignette rendering separately. TeX is optional for PDF vignette construction, not required for PDF graphics device output.

## Evidence to archive

Keep `version_inventory.csv`, `probe_ledger.csv`, `environment.txt`, `session_before.txt`, `session_after.txt`, `installed_R_packages.csv`, Python configuration and freeze when applicable, installation logs, compiler/Stan logs and all test failures. A reproducibility lock may be created after a successful validation on the target system. No lock is supplied as if already validated. Do not use local paths or environment logs in publications without checking for personal information.

## External documentation (checked 2026-12-06)

- Rtools: https://cran.r-project.org/bin/windows/Rtools/
- reticulate lazy initialization: https://rstudio.github.io/reticulate/reference/py_available.html and https://rstudio.github.io/reticulate/reference/use_python.html
- Stan installation: https://mc-stan.org/install/
- CCA-Zoo 2.5 documentation: https://cca-zoo.readthedocs.io/en/latest/getting_started.html
- CCA-Zoo 4.0 API changes: https://jameschapman19.github.io/cca_zoo/release-notes/4.0/
- mixedCCA: https://cran.r-project.org/package=mixedCCA
- multiCCA: https://cran.r-project.org/package=multiCCA
