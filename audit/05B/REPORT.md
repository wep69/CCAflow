# CCAflow 05B | 0.6.0.9002

Sensibilidade a limiares, persistência contínua exata e em grade, curvas e heatmaps de classificação.

## Funções novas

- `cca_sensitivity()`
- `cca_sensitivity_plot()`

## Delimitação metodológica

For absolute or signed greater-or-equal selection, continuous persistence is the fraction of the threshold interval below the transformed metric; for less-or-equal it is the fraction above it. Endpoints are inclusive in the evaluated grid but have zero length in the continuous interval. The grid fraction depends on spacing, while continuous persistence assumes uniform threshold length and is invariant to the interior grid. Undefined values stay NA and unknown counts are shown separately. Curves summarize evaluated thresholds, not sampling confidence; the shaded region is the range of possible selected counts given undefined metrics. The heatmap uses discrete thresholds. This is a deterministic single-criterion analysis, not a bootstrap inclusion probability or a simultaneous inferential procedure.

## Evidências

- 7/7 verificações matemáticas independentes em Python; não executam o código R.
- 3 blocos de testes testthat adicionados, não executados.
- Documentação Rd em inglês; sem novas dependências obrigatórias.
- Preservação dos arquivos R anteriores e do registro de API.
- 03E e 04D continuam parcialmente concluídas; esta entrega não resolve essas pendências.
- R/Rscript e skill integral indisponíveis; R CMD build/check e renderização pendentes. Snapshot cumulativo, não pacote certificado.

## Reprodução

Executar `python audit/05B/reference_checks.py 05B` e `python audit/05B/verify_static.py CCAflow <parent.tar.gz> 05B` a partir do local apropriado; o segundo comando deve apontar para a pasta extraída. Em Windows, executar `Rscript audit/05B/validate_windows.R <pasta CCAflow extraída>` com testthat e dependências opcionais instaladas conforme escopo.
