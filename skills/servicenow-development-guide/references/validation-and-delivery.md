# Validação e entrega

## Gates de implementação

| Gate | Evidência mínima |
|---|---|
| Requisito | Critérios de aceite cobrem comportamento principal e exceções |
| Reuso | Componentes existentes e alternativas foram pesquisados |
| Contrato | Inputs/outputs, erros, autorização e compatibilidade definidos |
| Segurança | ACL/autorização no servidor, dados externos validados, segredos fora do código |
| Performance | Limites, índices/filtros, volume, lote, debounce/payload considerados |
| Erro e operação | Timeout, retry, idempotência, logs, correlação e ownership definidos quando aplicável |
| Compatibilidade | Escopo, release e APIs confirmados |
| Testes | Happy path, autorização, input inválido, volume e falha de dependência cobertos |
| Entrega | Pacote, ordem de promoção, configuração pós-import e rollback descritos |

## Matriz mínima de testes

| Caso | Resultado esperado |
|---|---|
| Fluxo principal | Resultado de negócio correto com menor quantidade de dados necessária |
| Entrada vazia/inválida | Rejeição segura ou default documentado, sem efeito colateral |
| Usuário sem permissão | Negação no servidor; nenhuma informação sensível exposta |
| Limite/volume | Resultado, tempo e memória dentro do esperado |
| Reprocessamento/duplicidade | Comportamento idempotente ou rejeição explícita |
| Dependência indisponível | Timeout, erro tratável, retry ou rollback conforme contrato |
| Dados e logs | Sem segredo, token, PII ou payload desnecessário |
| Concorrência | Sem dupla execução, race condition ou lock incorreto |

Inclua ATF, testes unitários, Instance Scan, Performance Analyzer ou testes de integração somente quando estiverem disponíveis. Não afirme que foram executados sem saída/evidência.

## Self-review antes do handoff

1. Identifique os artefatos criados.
2. Chame o especialista correspondente para revisar:
   - portal/widget → `servicenow-review-service-portal`;
   - server-side → `servicenow-review-server-side`;
   - UI Page → `servicenow-review-ui-pages`.
3. Use `servicenow-api-reference` para APIs com dúvida de escopo ou assinatura.
4. Use `servicenow-review-project-standards` para reuso e convenções.
5. Aplique `servicenow-code-review` apenas para consolidar severidades e relatório do self-review.
6. Corrija os blockers/majors antes da entrega. Registre dependências e riscos restantes.

## Entregáveis

Para cada artefato:

- tipo/tabela e nome;
- escopo;
- responsabilidade única;
- contrato de entrada/saída;
- código ou instrução de configuração;
- teste esperado/evidência;
- dependências e ordem de implantação;
- configuração de ambiente necessária, sem segredo;
- rollback.

Use placeholders como `{{property_name}}` ou referência à System Property/Credential Alias. Não coloque URL de instância, credencial, token ou sys_id real.

## Critérios para parar

A entrega está pronta quando:

- os critérios de aceite têm implementação correspondente;
- não há blocker/major conhecido sem decisão explícita;
- as APIs e o comportamento de release foram confirmados;
- o plano de teste distingue executado de recomendado;
- a promoção e o rollback são compreensíveis;
- premissas e lacunas foram declaradas.

