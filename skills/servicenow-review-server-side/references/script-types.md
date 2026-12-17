# Regras por tipo de script

Índice de compatibilidade para os casos clássicos. Para qualquer cenário abaixo, aplicar primeiro os checks comuns `P/E/S` e depois abrir o roteiro detalhado correspondente:

| Cenário | Roteiro detalhado |
|---|---|
| Evento, job, Flow/Workflow, UI Action, Background Script, Processor | [automation-and-events.md](./automation-and-events.md) |
| Catalog, Record Producer, UI Page processing, mail/e-mail, ACL, CMDB/Decision Table | [product-artifacts.md](./product-artifacts.md) |
| Import, Transform/RTE, parser, stream, attachment, remote table, bulk | [data-import-and-files.md](./data-import-and-files.md) |
| REST/SOAP, Scripted REST, MID/ECC, JDBC, webhook, inbound | [integrations-and-web-services.md](./integrations-and-web-services.md) |
| Retry, timeout, logs, health, concurrency, idempotência, replay | [operations-and-observability.md](./operations-and-observability.md) |
| Scope, ACL runtime, cache, KMF, sandbox, JS mode, Fix Script, delivery/rollback | [runtime-security-and-delivery.md](./runtime-security-and-delivery.md) |

## Business Rule
- **When** correto: `before` (validar/alterar `current` sem `update()`), `after` (efeitos em outros registros), `async` (pesado/integração), `display` (apenas `g_scratchpad`).
- Sem `current.update()` em before; em after/async, evitar recursão (condição `changes()` + guarda).
- Usar **Condition/Filter Conditions** em vez de `if` interno; `Advanced` só se necessário.
- Respeitar **Order**; não depender de ordem implícita entre BRs.
- Lógica reutilizável → **Script Include**; a BR apenas orquestra.
- `current.setAbortAction(true)` + `gs.addErrorMessage()` para erro de negócio.
- `previous` só em update.
- Scoped: conferir se a API existe no escopo (ver `servicenow-api-reference`).

## Script Include
- `Class.create()` + `prototype`; `initialize` leve (sem queries).
- Nome da classe = nome do registro.
- **Client callable** → estender `AbstractAjaxProcessor`; métodos públicos mínimos; privados com prefixo `_`.
- Contrato JSDoc em todo método público; sem estado global mutável.
- Antes de criar, procurar utilitário existente (`servicenow-review-project-standards`).

## Fix Script
- **Idempotente**; modo *dry-run* (flag que só loga); relatório do que será alterado.
- Lotes + `setLimit`; `updateMultiple` quando possível; logar totais.
- `setWorkflow(false)`/`autoSysFields(false)` só com comentário do motivo.
- Sem sys_ids hardcoded fora de lista de configuração documentada no topo.
- Cabeçalho: ticket, autor, data, ambiente, rollback.

## Scheduled Script Execution / Job
- Lote, tempo máximo, proteção contra sobreposição, log de início/fim e contagens, usuário de serviço adequado.

## Scripted REST API
- Validar `request.body.data`/`queryParams`; status HTTP corretos (`sn_ws_err.*`); não vazar exceção; ACL no recurso; versionamento.

## ACL script
- Definir `answer` explicitamente; sem queries pesadas; sem efeitos colaterais; preferir roles/condições declarativas.

## Transform Map / Import
- `onBefore/onAfter/onStart`: evitar GlideRecord por linha sem cache; `ignore = true` com log; coalesce correto.

## Catalog (server)
- Variáveis via `current.variables.<nome>`; Producer scripts validam `producer.*`; preferir Flow/BR a lógica excessiva no workflow.
- **Catalog Client Scripts**: UI Type = All (ou Mobile/Service Portal) para funcionar no portal; sem DOM; `GlideAjax` assíncrono; guarda `isLoading`; preferir **Catalog UI Policy**.

## Client Script (formulário)
- Código dentro de função; guarda `isLoading`/`newValue`; `GlideAjax` assíncrono (`getXML`) ou `g_scratchpad`; `setValue(field, id, displayValue)`; sem DOM; sem `GlideRecord` síncrono; evitar scripts em tabela *Global*; preferir **UI Policy**; controle em listas via `onCellEdit`/ACL/Data Policy.

## UI Action
- Server: `current.update()` só se necessário, seguido de `action.setRedirectURL(current)`. Client: função em *Onclick* + `gsftSubmit(...)` para executar a parte server.

## Flow Designer / Action script step
- Entradas/saídas declaradas; script step pequeno e idempotente; usar ação nativa quando existir.
