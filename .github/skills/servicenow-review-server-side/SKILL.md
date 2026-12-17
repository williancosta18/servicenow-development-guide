---
name: servicenow-review-server-side
description: Revisão completa de qualquer código server-side ServiceNow - Business Rules, Script Includes, Script Actions/events, Scheduled Jobs, Flow/Workflow, Scripted REST/SOAP, Processors, UI Actions, UI Page processing, Catalog/Record Producer, ACL, Import Sets/Transform/RTE, parsers/attachments, email/mail/inbound actions, CMDB/Decision Table, JDBC/MID/ECC, Fix/Background Scripts, cross-scope, cache, properties, crypto, deploy e runtime. Avalia queries e volume, integrações, concorrência, idempotência, segurança, erros, operação, upgrade e Instance Scan.
---

# ServiceNow Review — Server-side

**Instance Scan é o validador primário.** Se houver findings, parta deles; depois complete com este checklist.

## Fluxo obrigatório

1. **Classificar a superfície**:

| Artefato | Checklist específico |
|---|---|
| Business Rule, Script Include, Script Action/event, Scheduled Job, Workflow/Flow script, UI Action server, Background Script, Processor | [automation-and-events.md](./references/automation-and-events.md) |
| Catalog, Record Producer, UI Page processing, Mail/Notification/Inbound Email, ACL, CMDB/Decision Table, helper de produto | [product-artifacts.md](./references/product-artifacts.md) |
| Import Set, Transform Map/RTE, data source, parser CSV/Excel/XML/JSON, stream, attachment/binário, remote table, bulk | [data-import-and-files.md](./references/data-import-and-files.md) |
| Record Producer que cria `sys_data_source` e inicia importação de arquivo | [record-producer-file-import.md](./references/record-producer-file-import.md) |
| REST/SOAP, Scripted REST, Table/Batch/Import API, MID/ECC, JDBC, OAuth/JWT/credential, webhook, inbound | [integrations-and-web-services.md](./references/integrations-and-web-services.md) |
| Retry, timeout, logs/correlation, observabilidade, health, concurrency/lease, idempotência, runbook, replay | [operations-and-observability.md](./references/operations-and-observability.md) |
| Scope/cross-scope, ACL runtime, protected record, cache/property, domain, KMF/crypto, sandbox, JS mode, Fix/Background Script, update set/rollback, ATF/Instance Scan | [runtime-security-and-delivery.md](./references/runtime-security-and-delivery.md) |
| Visão resumida por tipo (legado/índice rápido) | [script-types.md](./references/script-types.md) |

Um review pode percorrer vários checklists. Ex.: Transform Map + Script Include + REST = data + automation + integrations + operations.

2. **Aplicar os checks transversais a todo código**, nesta ordem:
   1. [performance-and-queries.md](./references/performance-and-queries.md) — queries, grandes volumes e execução assíncrona.
   2. [error-handling-and-contracts.md](./references/error-handling-and-contracts.md) — contratos, exceções, idempotência e saída.
   3. [security.md](./references/security.md) — ACL, injection, secrets, escopo, execução e dados sensíveis.
3. **Instance Scan primeiro quando disponível**: seguir [instance-scan-alignment.md](./references/instance-scan-alignment.md). Depois procurar riscos que o scan não cobre.
4. **Confirmar cada API** na skill `servicenow-api-reference` e na documentação da release alvo.
5. **Aplicar contexto do projeto** (`servicenow-review-project-standards`): classes reutilizáveis, logger, integração, propriedades, suites/limites de scan, run-as e rollback.
6. Reportar com o template do orquestrador (`servicenow-code-review`), citando IDs (`P/E/S`, `AE/PA/DI/INT/OPS/RS`).

## Sinais de reprovação rápida

1. `GlideRecord` / `getRowCount()` / `query()` **dentro de loop** (N+1).
2. Query sem `setLimit` / sem filtro indexado em tabela grande (`task`, `incident`, `sys_audit`, `syslog`, `cmdb_ci*`).
3. `current.update()` em Business Rule **before** (ou update recursivo em after sem guarda).
4. Contagem com `getRowCount()` em vez de `GlideAggregate` / `GlideQuery.count()`.
5. `sys_id`, nomes de usuário, URLs ou credenciais **hardcoded**.
6. Integração (RESTMessageV2, SOAP, GlideHTTPRequest) **sem try/catch, sem checar status code, sem timeout**.
7. Input do cliente concatenado em `addEncodedQuery` / `eval` / `GlideEvaluator` (injection).
8. Script Include **client callable** sem validar parâmetros nem checar permissão.
9. Dados do usuário final lidos sem ACL (usar `GlideRecordSecure`, `canRead()` ou `GlideQuery.withAcls()`).
10. `setWorkflow(false)` / `autoSysFields(false)` sem justificativa.
11. Business Rule sem condição executando em todo update; lógica pesada síncrona onde cabia `async`/evento.
12. Funções sem contrato: retorno inconsistente, sem JSDoc de `@param`/`@returns`/`@throws`.
13. Integração mutável com retry automático, mas sem idempotency key/estado/ledger.
14. Job/evento/Flow/inbound sem guarda contra reexecução ou execução concorrente.
15. Import/Transform fazendo query ou integração por linha, ou coalesce sem chave única.
16. Endpoint, schema ou redirect derivados de input externo sem allowlist/validação.
17. Script de produto (`Catalog`, `Record Producer`, `UI Page`, email) aceitando dados como autorização.
18. Fix/Background Script ou bulk `update/delete` sem dry-run, contagem, checkpoint e rollback.
19. Custom Processor novo, API deprecated ou `GlideEncrypter` usado em implementação nova.
20. Payload, token, cookie, PII ou corpo integral em log; ausência de correlation ID/owner/runbook em integração produtiva.

## Princípios

- **Menor dado possível**: filtre no banco, limite, agregue no banco.
- **Falhe de forma explícita**: valide entrada, capture exceção, logue com contexto, retorne contrato estável.
- **Idempotência e concorrência**: evento, job, Flow, import, webhook e retry devem ser seguros em reprocessamento e overlap.
- **Escopo**: confirme que a API existe no escopo (global vs scoped).
- **Não transforme recomendação em fato**: regras marcadas `[boas-práticas]`, `A CONFIRMAR` ou `[confirmar na instância]` exigem contexto/release do projeto.
- **Segurança e dados primeiro**: ACL, public input, credencial, segredo, CSRF/SSRF, MIME e isolamento de tenant devem ser evidenciados.
- **Operabilidade é parte do código**: timeout, backoff, checkpoint, lease, correlation ID, métricas, replay e rollback são critérios de review.
- **Documentação oficial da release alvo vence** qualquer regra desta skill em caso de divergência.
