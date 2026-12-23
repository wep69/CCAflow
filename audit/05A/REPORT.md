# CCAflow 05A | 0.6.0.9001

Biblioteca de critérios de seleção por componente ou acumulada, seis operadores e consenso lógico com estados verdadeiros, falsos e desconhecidos.

## Funções novas

- `cca_selection_criteria()`
- `cca_select_variables()`

## Delimitação metodológica

Ten component and eight aggregated metrics are available, including signed and unsigned estimands. Operators abs_ge, ge and le use inclusive thresholds; top_k and abs_top_k use minimum rank with all ties included within block and component (or within block for aggregate). mean_ge compares a nonnegative metric with its block/component mean times a nonnegative multiplier. If any competitor is undefined, rank and mean rules are unknown for that group; simple thresholds retain variable-specific unknowns. Consensus is three-valued: TRUE if the required count is already met, FALSE if even all unknowns could not meet it, NA otherwise. Criteria are descriptive, not tests; no bootstrap frequencies, external dropout thresholds or sparse-selection inference are implemented here. Raw weights are scale dependent; threshold selection must be scientifically justified. Equal-sized ties can select more than k. Zero mean permits all equal zeros at the inclusive limit.

## Evidências

- 6/6 verificações matemáticas independentes em Python; não executam o código R.
- 3 blocos de testes testthat adicionados, não executados.
- Documentação Rd em inglês; sem novas dependências obrigatórias.
- Preservação dos arquivos R anteriores e do registro de API.
- 03E e 04D continuam parcialmente concluídas; esta entrega não resolve essas pendências.
- R/Rscript e skill integral indisponíveis; R CMD build/check e renderização pendentes. Snapshot cumulativo, não pacote certificado.

## Reprodução

Executar `python audit/05A/reference_checks.py 05A` e `python audit/05A/verify_static.py CCAflow <parent.tar.gz> 05A` a partir do local apropriado; o segundo comando deve apontar para a pasta extraída. Em Windows, executar `Rscript audit/05A/validate_windows.R <pasta CCAflow extraída>` com testthat e dependências opcionais instaladas conforme escopo.
