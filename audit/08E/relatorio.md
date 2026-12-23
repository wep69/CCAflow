# CCAflow 0.9.0 | 08E

Validated projection frames, fixed-scale Plotly animation and staged self-contained HTML / static PDF, SVG, PNG export.

Funções novas: `cca_tour_frames`, `cca_tour_animation`, `cca_export_figure`.

Validação da ortogonalidade e reconstrução de cada quadro e escala fixa. Animação 2D/3D em Plotly; reprodução 3D no navegador pendente. Exportação em HTML autocontido via Pandoc, PDF/SVG/PNG para ggplot. Sem GIF/MP4 ou captura vetorial de WebGL. A trajetória existente não é uma geodésica otimizada.

Verificações independentes em Python: 6/6. Não são execução do código R. Testes testthat incluídos: 3.

R/Rscript indisponíveis. R CMD build, R CMD check, renderização e exportação reais pendentes. Pendências anteriores 03E, 04D, 06A, 06C e 07B permanecem abertas.

Referências de interface consultadas: https://plotly.com/r/animations/ ; https://cran.r-project.org/web/packages/plotly/refman/plotly.html ; https://rdrr.io/cran/htmlwidgets/man/saveWidget.html .
