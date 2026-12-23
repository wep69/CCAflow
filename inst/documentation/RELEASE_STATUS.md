# CCAflow 0.9.3.9018: validation candidate (12E)

**Technical validation candidate; scientific release blocked.** This candidate derives from the frozen 0.9.3.9017 snapshot and applies only the minimal corrections recorded in `NEWS.md`. Local Windows 11 / R 4.6.2 tests, numerical parity, optional-engine probes, examples, vignette parsing and `R CMD build`/`check` were executed for this candidate; the evidence and limitations are recorded in the accompanying external validation report. No CRAN publication, calibrated nominal coverage or per-engine scientific certification is claimed.

- Permutation: explicit scientifically justified exchangeability or cyclic invariance required for p-values.
- Bootstrap: minimum 20 valid draws and 90% valid by default; exploratory uncertainty. Earlier simulations found zero coverage for null roots and poor coverage for tied roots.
- Weights: original-input coefficients require verified affine score reconstruction. Nonorthogonal axes require joint projection for explained variation.
- Capabilities: 29 methods, 30 procedures; source exposure is separate from scientific conditions and runtime.
- Dependency inventory: 40 direct declarations; CCA-Zoo 2.5.0 is a candidate; 4.x blocked.
- Structured refits: generic guard remains; unreachable fallback removed in source (F14), regression pending.
- Atlas and conceptual infographics retain earlier reference data; 40 numbered HTMLs and combined PDF from 12B.5 were source-only conversions (superseded by 12B.6E); six legacy vignettes remain for local review.
- Three-call counts do not certify three contrasting executable examples.

- Environment probe checks source DESCRIPTION or explicit expected version; positive bootstrap examples use sufficient attempted draws, without changing the minimum-valid policy. Runtime status is recorded in the external 12E validation report.

**12B.6B:** See `inst/documentation/INFERENCE_POLICY.md` (source tree). Bootstrap bounds remain exploratory, with explicit unverified coverage and raw domain flags; the independent Gaussian reference study does not certify population-root intervals. R runtime validation pending.

**12B.6C:** The curated example catalogue contains three selected teaching contexts for each of the 166 public functions. See `inst/examples/12B6C/README.md` in the source tree, `case_catalog.csv` and the topic runner. Cases share setup; all runtime outcomes remain NOT_RUN. The previously rendered portal is not a new execution of the R examples.

**12B.6D:** The 40 numbered English vignette sources were expanded. The separate `preview-12B6D` HTML collection is a source-only reading edition. The 12B.5 portal and PDF were historical during 12B.6D; superseded by 12B.6E. The six legacy sources remain unchanged. No R execution or coverage certification.

**12B.6E:** Current documentation edition 0.9.3.9016: 40 numbered HTML chapters, combined PDF and 12 updated quick references. All 28 shared bibliography records have matched external identities; field-level review is selective. R execution remains pending. Prior preview and atlas remain historical reference materials.

**12B.6F:** Source snapshot frozen for testing, not publication. The rendered reading edition remains 0.9.3.9016 (12B.6E); no numerical code or rendered chapter was changed during the freeze. See `audit/12B6F/REPORT.md` in the source tree and `validation_handoff.md`. F01 and F06 remain release blockers.

**12E:** Candidate 0.9.3.9018. F06 (nominal root-interval coverage), F15 (method-specific parity/convergence and engine certification) and the explicit scientific scope decision remain open; passing technical checks does not resolve them. Previous 12B.6F findings are preserved in `audit/12B6F/`.
