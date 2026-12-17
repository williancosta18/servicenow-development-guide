# Automação e eventos — roteamento server-side

## Propósito do roteamento

Use este checklist para automações executadas pelo motor server-side. Primeiro valide os checks comuns de **performance (`P-*`)**, **contratos/erros (`E-*`)** e **segurança (`S-*`)**; abaixo ficam apenas riscos específicos do artefato.

> **Nota:** a documentação nem sempre define transação, rollback, concorrência ou reprocessamento. Marque como `[confirmar na instância]`; não trate inferência como hard rule.

## Matriz de cobertura

| Artefato | Fluxo de entrada | Contexto / globals | Controles específicos |
|---|---|---|---|
| Business Rule before | insert/update/delete/query | `current`, `previous`, `gs` | condição, ordem, abort, sem update recursivo |
| Business Rule after | após gravação | `current`, `previous`, `gs` | reentrada, consistência e custo assíncrono |
| Business Rule async | fila/job após transação | `current`, `gs`; não `previous` | ordenação não garantida, stale update, evento alternativo |
| Business Rule display | abertura do form | `g_scratchpad`, `current`, `previous`, `gs` | não transportar segredo; carga curta |
| Business Rule query | antes da consulta | `current` segundo motor; `gs` | ACL/domínio, before-query como camada suplementar |
| Script Include | classe, on-demand, AJAX, mobile, cross-scope | variáveis definidas pelo caller | contrato, visibilidade, ACL do endpoint e escopo |
| Script Action | evento de `sysevent` | `event`, `current` quando disponível, `gs`; `event.parm1/2` | condição, ordem, idempotência/reprocessamento |
| Scheduled Job | trigger `sysauto` | `gs`; domínio/run-as do job | frequência, timezone, guard, lote, estado Error |
| Flow / Workflow Studio | JavaScript/custom action | `(inputs, outputs)`, runtime e domínio acionadores | tipos string, erro, runtime, saídas previstas |
| Legacy Workflow Run Script | activity no workflow version | `current`, `workflow`, `activity` conforme versão | persistência automática de `current` |
| UI Action server-side | request de form/lista | `current`, `action`; redirect APIs | reenvio, condição/role server-side, redirect |
| Background Script | execução administrativa | APIs server-side; sandbox opcional | rollback, timeout, acesso, dupla checagem |
| Custom Processor legado | `/<path>.do` | `g_request`, `g_response`, `g_processor` | CSRF, parâmetro, método, depreciação |

## Business Rules

### Execução e globals

| Ponto | Regra de revisão |
|---|---|
| Disparo | Confirmar que a operação usa `GlideRecord`; `setWorkflow(false)` e transform com “Run business rules” desativado podem suprimir o fluxo. |
| Ordem | Não presumir ordem global: before `<1000`, engines, before `>=1000`, gravação, after `<1000`, engines/notificações e after `>=1000`. Async executa depois. |
| Compartilhamento | `current`, `previous` e `g_scratchpad` são compartilhados entre regras; evitar variável global e declarar função/IIFE. |
| Before | Mudanças em `current` são persistidas ao final das before rules; `current.update()` causa reentrada. |
| Async | `previous`, `changes()`, `changesTo()` e `changesFrom()` não são fontes confiáveis no script async. Condições podem diferir da execução. |
| ACL | Não assumir que Business Rules aplicam ACL. Quando a regra manipula dados de usuário, decidir explicitamente `GlideRecordSecure`/`canRead()`/`canWrite()`. |

### Regras de alto risco

| ID | Sev. | Sinal | Comportamento esperado / correção |
|---|---|---|---|
| AE-BR-01 | Crítica | `current.update()` em before | Alterar `current` sem chamar `update()`: `current.state = '2';` Se o caso realmente exige novo update, isolar e justificar `setWorkflow(false)`/guarda. |
| AE-BR-02 | Alta | Before sem condição ou com trabalho amplo | Condição seletiva na UI do artefato; mover carga não transacional para evento/async apenas quando eventual consistency for aceitável. |
| AE-BR-03 | Alta | After atualiza o próprio `current` sem guarda | Preferir before para mutação pré-gravação; para registro diferente, proteger por condição de mudança e usar chave idempotente. |
| AE-BR-04 | Alta | Async depende de `previous`/`changes*()` | Capturar valor necessário antes do async, por exemplo `gs.eventQueue('x.event', current, old, next);`; no handler, validar `parm1/2`. |
| AE-BR-05 | Alta | Várias async rules conflitam no mesmo registro | Consolidar ou usar After/Evento; ordenar é inadequado, pois quick updates podem concluir fora de ordem. |
| AE-BR-06 | Alta | Globals vazam entre regras | Envolver em `(function run() { var state = {}; ... })();` e testar `current` antes do uso. |
| AE-BR-07 | Alta | Query rule usada como substituto de domínio/ACL | Manter domain separation/ACL como primários; query rule apenas restrição suplementar comprovável. |
| AE-BR-08 | Média | Regra em tabela global de scoped app | Evitar; justificar compatibilidade, restrições de escopo e comportamento de update no app. `[confirmar na release]` |
| AE-BR-09 | Crítica | Regra aborta transação sem feedback | Usar `setAbortAction(true)` com mensagem clara conforme UX e sem dados sensíveis; manter ordem/efeito conhecidos. |

Não repetir `P-*` (queries/volume), `E-*` (try/catch/contrato) ou `S-*` (injeção/ACL/segredos); anexar a evidência destes IDs no relatório.

## Script Includes

| ID | Sev. | Regra de revisão |
|---|---|---|
| AE-SI-01 | Alta | `Class.create()`: `Name` deve corresponder à classe, `initialize`/prototype e `type`. |
| AE-SI-02 | Alta | On-demand/classless: função principal e `Name` devem corresponder; retorno determinístico, sem dependência de globals do form. |
| AE-SI-03 | Crítica | AJAX-enabled deve ter ACL no Access Controls related list, `isPublic()` explícito quando aplicável e validação de cada parâmetro. |
| AE-SI-04 | Alta | Não confiar no default de `glide.script.ccsi.ispublic`: documentação do hardening diverge quanto ao default; confirmar valor e reinicialização. |
| AE-SI-05 | Alta | AJAX que consulta dados de usuário usa `GlideRecordSecure`; a flag `glide.script.secure.ajaxgliderecord` deve permanecer verdadeira. |
| AE-SI-06 | Média | Reduzir `Accessible from`, Mobile callable e Sandbox ao mínimo. Protection Policy e API Name devem refletir o contrato cross-scope. |

Exemplo seguro de fronteira:

```javascript
getById: function (sysId) {
  if (!/^[0-9a-f]{32}$/i.test(sysId || '')) {
    throw new Error('Invalid identifier');
  }
  var gr = new GlideRecordSecure('x_app_item');
  return gr.get(sysId) && gr.canRead() ? gr.getValue('name') : '';
}
```

## Script Actions, eventos e jobs

| ID | Sev. | Regra de revisão / comportamento esperado |
|---|---|---|
| AE-EV-01 | Crítica | Tratar `event.parm1/2` como input não confiável; validar antes de query/update. |
| AE-EV-02 | Alta | Script Action precisa de Condition seletiva. A fila é consumida por jobs, portanto não é garantia de ordem imediata. |
| AE-EV-03 | Crítica | Reprocessar evento não pode duplicar efeito. Usar chave natural/ledger: se já processado, retornar sem alterar. |
| AE-EV-04 | Alta | `gs.eventQueue('x.event', current, oldValue, newValue)` deve carregar dados mínimos; buscar estado atual no handler, não depender só do snapshot. |
| AE-JOB-01 | Alta | Job tem run-as/domínio/timezone explícitos e condição booleana como última expressão do campo Conditional. |
| AE-JOB-02 | Alta | `Ready/Running/Queued/Error` é monitorado; erro persistente não é “sucesso silencioso”. Usar Dashboard de System Events/Jobs. |
| AE-JOB-03 | Média | Não supor execução síncrona/assíncrona sem confirmar o `sys_trigger` e a release. |
| AE-JOB-04 | Alta | Condições de scheduled report/PA podem rodar em sandbox e rejeitar APIs/funções após upgrade. Confirmar na instância/release. |
| AE-JOB-05 | Alta | Jobs devem ser retentáveis, limitados por lote e seguros após reinício. Concurrency/locking é gap documental: testar em duas execuções concorrentes. |

## Flow / Workflow, UI Actions e scripts administrativos

| ID | Sev. | Regra específica |
|---|---|---|
| AE-FL-01 | Alta | JavaScript step usa exatamente `(function execute(inputs, outputs) { ... })(inputs, outputs);`; declarar runtime Instance/MID/Vanilla somente após validar plugin/licença. |
| AE-FL-02 | Alta | `inputs`/`outputs` são convertidos em strings. JSON deve ser serializado/deserializado e nomes reservados (`sys_id`, `sys_created_*`, `sys_updated_*`, `sys_mod_count`) não devem ser usados. |
| AE-FL-03 | Alta | Definir “If this step fails”: continuar versus error evaluation; output de erro deve ser estável para correção/retry. |
| AE-FL-04 | Alta | Legacy Workflow Run Script não chama `current.update()`; mudanças em `current` são persistidas ao final do activity. |
| AE-UA-01 | Crítica | UI Action valida condição/role no servidor; cliente é só conveniência. `glide.security.strict.actions` deve permanecer true salvo exceção aprovada. |
| AE-UA-02 | Alta | Considerar double-submit; usar estado/chave idempotente antes de criar registro ou relação. |
| AE-UA-03 | Média | Redirect: `action.setRedirectURL(...)` ou `action.setReturnURL(...)` usa URL permitida/configurada; não aceita destino aberto vindo do request. |
| AE-BG-01 | Crítica | Background Script de produção exige review, acesso restrito e “Record for rollback?” deliberado; sandbox bloqueia insert/update/delete. |
| AE-BG-02 | Alta | Validar registro-alvo e amostra antes do lote; o timeout default “Cancel after 4 hours” não substitui checkpoint. `[confirmar na release]` |
| AE-BG-03 | Crítica | Não rodar free-form script de manutenção sem autorização. `glide.script_processor.admin` é hardening safe-harbor/não reversível. |
| AE-PR-01 | Crítica | Não criar Processor novo: padrão deprecated; usar Scripted REST API. |
| AE-PR-02 | Crítica | Processor legado exige CSRF, allowlist de método/ação e validação de `g_request`; não confiar em papel do endpoint. |
| AE-PR-03 | Alta | Evitar nomes de parâmetros `id`, `table`, `sys_id` e similares quando colidirem com plataforma/Service Portal. |

## Gaps obrigatórios de review

- Registrar explicitamente: **ACL semantics**, fronteira de transação/commit, locking/concurrency, rollback e retry.
- Para evento/job/async, demonstrar idempotência em reexecução e em duas invocações concorrentes.
- Confirmar na instância: permissões e default das propriedades de hardening, runtime/licença do Flow, sandbox, scheduled job e `Run business rules`.

## Fontes oficiais — raw ServiceNowDocs (`brazil`)

Base: `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/`

- `build-workflows/business-rules-classic/c_BusinessRules.md`
- `build-workflows/business-rules-classic/c_BusinessRulesInScopedApps.md`
- `build-workflows/business-rules-classic/c_UsingPredefinedGlobalVariables.md`
- `api-reference/scripts/r_ExecutionOrderScriptsAndEngines.md`
- `application-development/business-rules-and-script-includes.md`
- `platform-security/bp-before-query-business-rules.md`
- `api-reference/scripts/c_ScriptIncludes.md`
- `platform-security/instance-security-hardening-settings/sc-privacy-on-client-callable-script-includes.md`
- `build-workflows/system-events/r_ScriptActions.md`
- `build-workflows/system-events/events.md`
- `platform-administration/time-configuration/t_ScheduleAScriptExecution.md`
- `platform-administration/time-configuration/c_ScheduledJobs.md`
- `platform-administration/time-configuration/advanced-options-for-scheduled-jobs.md`
- `platform-administration/c_UIActions.md`
- `table-administration-and-data-management/r_UIActions.md`
- `build-workflows/workflow-activities/r_RunScriptActivity.md`
- `build-workflows/workflow-studio/javascript-step-action-designer.md`
- `build-workflows/workflow-studio/run-script-action.md`
- `build-workflows/workflow-studio/create-custom-action-throw-error.md`
- `api-reference/scripts/c_Processors.md`
- `api-reference/scripts/c_ScriptsBackground.md`
