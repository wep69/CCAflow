# CCAflow 0.2.0.9001 | Subfase 01A

Data: 05/12/2026. Origem: CCAflow-main.zip, versão 0.2.0, SHA-256 registrado em original_zip.sha256. Snapshot de desenvolvimento, não resultado de R CMD build.

## Resultado

- 57 arquivos originais congelados; 55 entradas no manifesto original, 42 correspondentes e 13 divergentes. Arquivos não listados: .gitignore, MANIFEST.sha256. As divergências não demonstram corrupção; não há histórico autenticado para determinar sua causa.
- 71 exports, 32 registros S3, 11 módulos R, 9 páginas Rd, 8 arquivos de testes com 33 blocos test_that detectados, 6 vinhetas, 44 blocos originais.
- Preservação byte a byte de R/, NAMESPACE, man/, tests/, inst/ e vignettes/. Alterações restritas à versão/data DESCRIPTION, NEWS, .Rbuildignore e manifesto regenerado; diretório de auditoria excluído do build R.
- O manifesto original e hashes completos da entrada permanecem no diretório audit/01A.

## Prioridades científicas

A01–A13 em findings.csv distinguem evidências estáticas de hipóteses para validação. Prioridade: alinhamento global e subespaços, permutação sequencial e contabilização de falhas, bootstrap por unidade, redundância/comunalidade para escores não ortogonais, e consistência do dispatcher. O ranking multicritério e 3D não são implementados nesta subfase.

## Evidências e testes

As 20 verificações estáticas do roteiro passaram. Os resultados JSON acompanham a entrega externamente para evitar autorreferência no manifesto.

api_inventory.csv registra cada export e S3 com definição e documentação; original_44_blocks.csv mantém a classificação histórica, sem promover a validado. gates.csv e gates.json registram os 14 gates operacionais da proposta, não uma execução do skill integral. verify_static.py verifica preservação, inventário, delimitadores por heurística e manifesto atual; executar `python audit/01A/verify_static.py .` a partir da raiz extraída. test_runtime.R é um roteiro não executado que verifica a API instalada, CCA clássica contra cancor, identidade das cargas cruzadas e smoke test bootstrap, seguido da suíte original.

## Validação local (Windows 11)

1. Extraia o TAR.GZ para uma pasta de trabalho com a subpasta CCAflow. No PowerShell, entre na pasta CCAflow. Rode `python audit/01A/verify_static.py .` (Python 3.9+).
2. Com R/Rtools adequados e no PATH, execute `Rscript -e "install.packages('testthat')"`, se necessário. Instale as demais dependências de acordo com DESCRIPTION e LOCAL_VALIDATION.md; o último é histórico e cita 0.1.0.
3. A partir da pasta pai, execute `R CMD INSTALL CCAflow` e `Rscript CCAflow/audit/01A/test_runtime.R CCAflow`. Não execute devtools::document(): NAMESPACE e Rd são manuais.
4. Execute `R CMD build CCAflow` e `R CMD check --as-cran CCAflow_0.2.0.9001.tar.gz`. Guarde logs, versões e evidências. Teste os motores opcionais separadamente. Não confunda o snapshot desta entrega com o tarball gerado pelo R.

## Limitações e próxima fase

R e Rscript não disponíveis; testes R, compilação Stan, renderização e R CMD check não executados. Skill integral não foi executado. Relatos de validação anterior no README não constituem evidência de validação desta versão. Os testes estáticos não certificam correção matemática. A subfase 01B deve atualizar a revisão bibliográfica e comparar estimadores, inferência, seleção e estabilidade. Progresso: 1/60 subfases; gates permanecem abertos.
