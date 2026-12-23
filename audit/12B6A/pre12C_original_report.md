# Verificação pré-12C do CCAflow

Snapshot: 0.9.3.9011 (12B.5). Auditoria estática, sem modificar o pacote. R e Rscript ausentes no PATH.

## Integridade e estado

- 1.206 entradas SHA-256 conferidas por `sha256sum -c`, sem divergências; nenhum arquivo faltante ou não listado, exceto o próprio manifesto.
- 56 arquivos R de testes e 155 ocorrências de `test_that()`, não executadas nesta auditoria.
- 18 achados históricos: 8 corrigidos em fonte e aguardando execução, 5 abertos, 5 parciais. Três observações adicionais de integração (PRE01 a PRE03), sem reclassificar o registro histórico.
- Gates: 11 parciais, 3 bloqueados (G07, G13, G14). Roadmap: 36 entregas estáticas, 21 parciais, 3 planejadas.

## Correções recomendadas antes de 12C

1. PRE01: corrigir versão fixa no diagnóstico `inst/environment/probe_environment.R:8`; o script rejeitaria o pacote atual antes dos testes.
2. PRE02: revisar exemplos e testes com B=15 ou 19 frente ao mínimo padrão 20. Separar testes de supressão de testes de resumos disponíveis e verificar advertências esperadas.
3. F14: retirar ramo de reajuste estruturado inacessível e comentário contraditório em `R/000-utils.R:285-299`; a guarda em `R/experimental.R:51-56` deve ser preservada.
4. F06: tornar explícito o escopo exploratório dos intervalos; o piloto 10C registrou cobertura zero para cinco raízes nulas e 41,5% para primeira raiz repetida. Não declarar cobertura nominal nem assumir que BCa resolve a não regularidade. Calibrar procedimentos que se pretenda publicar como inferenciais.
5. F11/F18: definir três contextos realmente distintos por função e classificação individual dos resultados (passou, falhou, advertência esperada, advertência não resolvida, não executado/omitido). A rotina em `audit/11A/validate_examples.R` trabalha por exportação/tópico e não prova execução de cada contexto.
6. PRE03: consolidar os avisos da versão no README; preservar documentos históricos separadamente.

## O que deve ocorrer em 12C

Validar instalação, R CMD build/check, testes, exemplos e vinhetas em ambiente isolado; testar motores externos e previsão, convergência, paridade, gráficos e exportações; registrar dependências e versões realmente utilizadas. Verificar correções F02–F05 e F07–F10. Não promover casos omitidos a aprovados. F17 exige testes de dependência declarada, sem alegar detecção de dependência não registrada.

## O que permanece para publicação

Rever 24 referências herdadas ainda não verificadas externamente (F13), ampliar benchmarks (F16) e definir escopo de recursos ainda não implementados. Dados agrícolas externos independentes e Shiny completo não foram entregues; só podem ser adiados se retirados das promessas da versão. Manter restrições de modelos complexos, importância condicional, inferência estruturada, projeção de repetições ajustadas, grades irregulares e diagnósticos bayesianos.

## Decisão

Recomenda-se uma complementação curta 12B.6 (pré-validação), sem alterar as 60 subfases do plano. Em seguida, executar a preparação do protocolo 12C. A validação local é necessária para confirmar as correções; a liberação 1.0.0 permanece bloqueada. Não houve alteração de fonte nem execução R nesta verificação.
