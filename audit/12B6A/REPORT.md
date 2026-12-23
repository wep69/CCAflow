# CCAflow 0.9.3.9012 | 12B.6A

Corrigidos em fonte PRE01, PRE02, PRE03 e F14. O diagnóstico deriva a versão esperada do DESCRIPTION da árvore-fonte, ou exige `--expected-version=VERSION` em uso avulso; divergência interrompe a execução. A identidade de versão e caminho é registrada, não substitui SHA-256. O fallback de reajuste estruturado inacessível foi removido, com preservação integral da guarda. Nenhum estimador foi alterado.

Foram atualizadas 18 chamadas positivas de bootstrap/estabilidade no manual para B=99; três chamadas de testes de gráficos usam B=49, com cenário sintético de raiz dominante, e exigem dados finitos não vazios. Um exemplo explícito B=19 verifica supressão; os testes negativos prévios foram preservados. Os avisos esperados de independência e cobertura são inspecionados nos testes novos/alterados; outros avisos não são suprimidos pelo helper. O mínimo de 20 válidas e 90% não mudou. B=99 e B=49 são configurações didáticas/de teste, não recomendação de inferência. As três novas unidades test_that aguardam execução.

README atual consolidado; versão anterior arquivada. Portal indica que HTML/PDF foram renderizados em 12B.5; não foram reconstruídos nesta correção de integração. A revisão integral das advertências em exemplos, a cobertura estatística (F06), a contrastividade dos exemplos, as vinhetas e a bibliografia permanecem para 12B.6B–F. Não houve execução R, instalação, build, check, motores externos ou Scientific Package Builder integral. O protocolo de validação é preliminar; 12C permanece não iniciada. Liberação bloqueada.

15 verificações de integração estáticas aprovadas; o script de auditoria lexical do snapshot também deve ser executado após extração. Ver `integration_results.json` e `findings.csv`.
