# CCAflow 05E | 0.6.0

Tabelas longas e amplas, heatmaps, bump charts, posições consensuais e contagens de seleção.

## Implementação
`cca_rank_table()`, `cca_selection_table()`, `cca_rank_plot()`, `cca_selection_plot()`. Preservação aditiva das APIs anteriores; sem alteração dos estimadores.

## Decisões e limites
Ranks por bloco e dimensão ou agregado; critério incompleto implica posições indefinidas em todo seu universo. Empates usam posição média e posição mínima para Top-k. Borda normalizado é equivalente à média de ranks no universo fixo. Pareto retorna frentes, não uma ordenação total. Frequências entre critérios não são probabilidades amostrais. Concordância é descritiva, sem testes de significância. Métodos multibloco e integração de bootstrap permanecem pendentes. 03E e 04D continuam parciais.

## Verificação
4/4 verificações matemáticas independentes em Python; não são execução do código R. R/Rscript indisponíveis; testes testthat, renderização e R CMD check pendentes. Skill integral indisponível. O snapshot não é distribuição certificada.

## Validação local
Extraia o TAR.GZ, instale testthat e ggplot2 e execute Rscript audit/05E/validate_windows.R CAMINHO/CCAflow. Para verificação estática, use Python audit/05E/verify_static.py CAMINHO/CCAflow TAR_GZ_ANTERIOR 05E. A referência Python exige NumPy e SciPy.
