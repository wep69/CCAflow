# CCAflow 0.9.3.9018: validation-candidate handoff

This is the 12E successor to frozen snapshot 0.9.3.9017. Minimal corrections are listed in `NEWS.md`. The detailed local validation report, stage evidence and hashes are stored outside the source tree under `E:\pacotes_validacao\CCAflow`; the 12C protocol remains in `00_entrada/kit_12C` there.

The environment preparation notes in `inst/environment/README.md` and the historical 12C guide remain applicable. Local checks were run in an isolated dedicated library with R 4.6.2, Rtools45, Pandoc and a dedicated Python 3.11 / CCA-Zoo 2.5.0 environment.

Scientific caveats remain: bootstrap bounds are exploratory (F06), per-engine parity/convergence is not certified by smoke tests (F15), and a narrowed release scope requires explicit approval. Passing technical tests does not promote those claims. Historic handoffs and findings are retained in `audit/12B6F/`.
