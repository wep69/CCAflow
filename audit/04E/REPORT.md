# CCAflow 04E | 0.5.0.9005

Importância descritiva de grupos e blocos e comparação entre métodos de CCA emparelhada, preservando os denominadores e os espaços de representação.

## Funções novas

- `cca_importance_group()`
- `cca_compare_importance()`
- `cca_importance_group_plot()`

## Delimitação metodológica

Relative shares are summed within groups using the original block denominator; other metrics are arithmetic means over member variables. Undefined metrics remain NA for the entire group; per-metric defined counts and membership coverage are retained. Group sums are not unique or conditional group contributions and group means are not a joint multivariate projection. Comparison requires identical stored input matrices including row order, names and coordinate space, and common selected dimensions; it does not align axes or certify equality of subspaces, design or statistical inference. Different weighting by observed correlation may change the estimand across methods; equal weighting is the default for comparison. Actual multiblock adapters, grouped dropout, model-based conditional importance and uncertainty remain outside this implementation.

## Evidências

- 6/6 verificações matemáticas independentes em Python; não executam o código R.
- 3 blocos de testes testthat adicionados, não executados.
- Documentação Rd em inglês; sem novas dependências obrigatórias.
- Preservação dos arquivos R anteriores e do registro de API.
- 03E e 04D continuam parcialmente concluídas; esta entrega não resolve essas pendências.
- R/Rscript e skill integral indisponíveis; R CMD build/check e renderização pendentes. Snapshot cumulativo, não pacote certificado.

## Reprodução

Executar `python audit/04E/reference_checks.py 04E` e `python audit/04E/verify_static.py CCAflow <parent.tar.gz> 04E` a partir do local apropriado; o segundo comando deve apontar para a pasta extraída. Em Windows, executar `Rscript audit/04E/validate_windows.R <pasta CCAflow extraída>` com testthat e dependências opcionais instaladas conforme escopo.
