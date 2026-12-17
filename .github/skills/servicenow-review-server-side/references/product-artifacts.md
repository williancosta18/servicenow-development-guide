# Artefatos de produto — roteamento server-side

## Propósito do roteamento

Use este checklist quando o script estiver embutido em um produto/plataforma (Catalog, UI, email, ACL, CMDB/Decision Table ou helpers). Aplique antes os checks comuns de **performance (`P-*`)**, **contratos/erros (`E-*`)** e **segurança (`S-*`)**; este arquivo cobre semântica e execução próprias do produto.

> **Nota:** APIs, plugins, globals, transação e rollback podem variar por release. Marque `[confirmar na instância]` quando a documentação não for conclusiva; não eleve inferência a hard rule.

## Matriz de cobertura

| Artefato | Fase | Entradas / contexto | Saída / risco |
|---|---|---|---|
| Catalog Item | order/submit/workflow | `producer`/variables, `current`, item helpers conforme release | request/req item, aprovação e actions |
| Record Producer | produção do registro | `current` alvo, `producer.VARIABLE`, `RP`, redirect | registro produzido e redirect |
| Catalog Flow/Action | execução pós-submit | flow inputs/outputs, variável de catalog | idempotência de order/retry |
| UI Page processing | submit server-side | request/Jelly form e globals disponibilizados | redirect/processamento; out of scope HTML |
| Notification/Mail Script | renderização de email | `template`, `event`, `email_action`, `email` | corpo/headers HTML |
| Inbound Email Action | ingestão assíncrona | `current`, `event`, `email`, `logger` | registro criado/alterado e processado |
| ACL Script | avaliação de acesso | `current`, role/operation/field; contexto do ACL | booleano e efeitos colaterais |
| CMDB server API | CI/relationship/config | API/objeto e role do produto | CI, relationship, query e mutation |
| Decision Table API | avaliação/CRUD | `sn_dt.DecisionTableAPI`, inputs tipados | answer/output |
| Server helper | execução no host | objeto helper aprovado e escopo | valor derivado/side effect |

## Catalog Item e Record Producer

> Para Record Producer que cria `sys_data_source`, recebe arquivo por anexo e
> inicia Import Set, aplique também
> [record-producer-file-import.md](./record-producer-file-import.md). Essa
> referência cobre a separação entre submissão, carga e transformação.

| ID | Sev. | Regra específica / resultado esperado |
|---|---|---|
| PA-CP-01 | Alta | Validar tipo, limite e opção de toda variável no servidor; valor de cliente, `producer.*` e variável multi-row não são confiáveis. |
| PA-CP-02 | Crítica | Em Record Producer, `current` é o registro alvo: não chamar `current.update()`, `setAbortAction()` nem alterar `sys_class_name` no script. |
| PA-CP-03 | Alta | Abortamento intencional deve usar o mecanismo suportado pelo produtor; script abortado não gera `sc_item_produced_record`. |
| PA-CP-04 | Alta | Record Producer é para registro task-based; não criar Requested Item pelo script. |
| PA-CP-05 | Média | `producer.redirect` atende plataforma UI; `producer.portal_redirect` atende Service Portal. Não usar um para o outro sem teste. |
| PA-CP-06 | Alta | Redirect aceitar apenas rota permitida pela aplicação; URL derivada do usuário não pode virar open redirect. |
| PA-CP-07 | Média | `RP.getParameterValue` lê URL/render parameter; não o confundir com `producer`/variável e não usá-lo como autorização. |
| PA-CP-08 | Crítica | Catálogo flow/action e execução pós-submit devem tolerar retry. Chave de negócio/ledger deve impedir request ou aprovação duplicada. |
| PA-CP-09 | Alta | Variáveis sensíveis não devem ir para log, output, nome/descrição de task nem email. Aplicar `S-*` antes de expor dados. |
| PA-CP-10 | Alta | Se o código cria registros relacionados, definir compensação se uma etapa posterior falhar; o motor pode não oferecer rollback uniforme. `[confirmar na instância]` |

Exemplo de copy mínima do Record Producer:

```javascript
(function produce() {
  var owner = producer.owner;
  if (!owner) {
    return; // o Catalog variable/mandatory rule deve impedir a submissão antes
  }
  current.assignment_group = owner;
  // não chamar current.update()
})();
```

Validação obrigatória deve ocorrer na configuration/variable ou no mecanismo suportado pelo artifact; o producer script não deve tentar alterar o ciclo com `current.setAbortAction()`.

Redirect permitido:

```javascript
producer.redirect = 'x_app_item.do?sys_id=' +
  encodeURIComponent(current.getUniqueValue());
producer.portal_redirect = '?id=x_app_item&sys_id=' +
  encodeURIComponent(current.getUniqueValue());
```

## UI Page processing e helpers server-side

| ID | Sev. | Regra específica |
|---|---|---|
| PA-UP-01 | Crítica | Processing script protege a ação no servidor; esconder botão ou validar Jelly/Angular/cliente não é ACL. |
| PA-UP-02 | Alta | Validar nome de ação, CSRF/mecanismo de request e cada parâmetro antes de ler/escrever. Não aceitar `table`/`sys_id` arbitrários. |
| PA-UP-03 | Alta | Usar `GlideRecordSecure` ou checagem explícita em fluxo de usuário. Helpers administrativos precisam role e autorização próprios. |
| PA-UP-04 | Alta | Redirect após POST usa rota conhecida; evitar valor de `g_request` sem allowlist. |
| PA-UP-05 | Média | Jelly/processing script pode não compartilhar globals entre releases. Revisar API do UI Page e confirmar acesso no scope. |
| PA-HLP-01 | Alta | Helpers de form/catalog server-side não substituem validação de Server Script, ACL e Catalog execution plan. |
| PA-HLP-02 | Alta | Não retornar objeto mutável global nem cachear valor por usuário sem chave de domínio, role e invalidation. |
| PA-HLP-03 | Média | `GlideSystem`/helpers devem ser usados apenas quando disponíveis no escopo; fallback não pode degradar para acesso privilegiado silencioso. |

Exemplo de allowlist:

```javascript
var actionName = g_request.getParameter('action_name');
var allowed = {approve: true, reject: true};
if (!allowed[actionName]) {
  g_response.setStatus(400);
  return;
}
```

## Email, notificações e inbound actions

| ID | Sev. | Regra específica / comportamento esperado |
|---|---|---|
| PA-EM-01 | Crítica | Não confundir conteúdo do corpo/subject com autorização. Revalidar usuário, record e operação antes de executar mail action. |
| PA-EM-02 | Alta | Mail script deve ser mantido em `sys_script_email` e referenciado por `${mail_script:name}`; inline é convertido e pode falhar no HTML editor. |
| PA-EM-03 | Alta | Sanitização HTML documentada está ligada ao formato `${{mail_script:...}}` conforme configuração. Confirmar sanitizer e sintaxe na instância, não assumir escape universal. |
| PA-EM-04 | Alta | Usar `template.print/space` para conteúdo; `email.setSubject/body/from/replyTo/addAddress` apenas com valores validados. |
| PA-EM-05 | Crítica | Input vindo de evento/registro pode conter HTML. Não permitir markup não sanitizado em `email.setBody()`. |
| PA-EM-06 | Alta | Notification Action deve ter ownership e tipo Scriptable/Flow Action/Virtual Agent comprovados; erro de ação não pode ser escondido pelo canal. |
| PA-IN-01 | Alta | Inbound action segue assinatura `(function runAction(current, event, email, logger) { ... })`; log via `logger`, com source `email.`. |
| PA-IN-02 | Alta | Condição, table/record matching, Order e Stop processing são deliberados. Stop processing encerra a cadeia e marca Processed. |
| PA-IN-03 | Crítica | Execução ocorre como sender correspondente ou Guest quando não há match/domínio não confiável. Required roles, domínio e trust precisam cobrir a ação. |
| PA-IN-04 | Crítica | Usuário sender arquivado/excluído remove parte da restrição de identidade; condition/record payload não pode ser a única barreira. |
| PA-IN-05 | Alta | Reply/forward matching depende de `glide.email.reply_subject_prefix`, case-sensitive. Confirmar propriedade e locale. |
| PA-IN-06 | Crítica | Reprocessamento/duplicate email deve ser idempotente; usar Message-ID, watermark ou chave persistida, conforme disponível. `[confirmar na instância]` |
| PA-IN-07 | Alta | Inbound Email Flows têm prioridade sobre Inbound Email Actions; documentar onde a decisão é aplicada. |

Exemplo:

```javascript
(function runAction(current, event, email, logger) {
  var messageId = email.headers ? email.headers.message_id : '';
  if (!messageId) {
    logger.logWarning('Missing Message-ID; message rejected');
    event.state = 'error';
    return;
  }
  if (Ledger.exists(messageId)) {
    logger.logInformation('Message already processed');
    return;
  }
  current.short_description = (email.subject || '').substring(0, 160);
  Ledger.add(messageId);
})(current, event, email, logger);
```

## Catalog Flows, ACLs e CMDB/Decision Table

| ID | Sev. | Regra específica |
|---|---|---|
| PA-CF-01 | Alta | Catalog Flow deve validar inputs vindos de pills/variables; runtime/instância e escopo devem permitir a Action usada. |
| PA-CF-02 | Crítica | Retry/replay de Flow pode repetir side effects. Tornar create/update/external call idempotente ou compensável. |
| PA-CF-03 | Alta | Falha parcial deve produzir error output/estado auditável; não apenas encerrar subflow com saída vazia. |
| PA-ACL-01 | Crítica | ACL script retorna booleano; não inserir create/update/delete, evento, log sensível nem I/O. O script executa durante autorização. |
| PA-ACL-02 | Crítica | Condition/role e script são avaliados em contexto próprio; não assumir precedência `OR`/`AND` sem testar operation/role/advanced. `[ACL semantics: confirmar]` |
| PA-ACL-03 | Alta | ACL de campo/record não é automaticamente respeitada em server script. Escolher `GlideRecordSecure` quando dados do usuário forem lidos, ou documentar `canRead/canWrite`. |
| PA-ACL-04 | Alta | `glide.sys_reference_row_check` altera aplicação de scripted conditions em reference fields; default pode ser false. Confirmar e testar o efeito. |
| PA-ACL-05 | Alta | Proteger acesso por trás de ACL sem revelar existência: retornar vazio/403 conforme contrato, sem distinguir record oculto e inexistente ao usuário. |
| PA-CMDB-01 | Alta | Usar API CMDB disponível no escopo; `CMDBUtil` é global/version-sensitive e pode executar effects de relacionamento. Não inferir CRUD simples de seu nome. |
| PA-CMDB-02 | Crítica | Alteração de `cmdb_rel_ci` ou CI deve respeitar data model, class, relationship type, IRE/CMDB governance e dedup. `[confirmar no produto/plugin]` |
| PA-CMDB-03 | Alta | Operação CMDB deve ser reexecutável e preservar relationship pair/direction; concorrência pode produzir stale relationship. Exigir chave única/lock aprovado. |
| PA-DT-01 | Alta | `sn_dt.DecisionTableAPI` é scoped/global conforme API Name; CRUD exige `decision_table_crud_api`. Validar método/role antes do uso. |
| PA-DT-02 | Alta | Inputs `date/time` usam formato `yyyy-MM-dd HH:mm:ss`; comparação interna não aplica conversão de timezone conforme doc. Confirmar contrato de decision e release. |
| PA-DT-03 | Alta | Não assumir “first match” sem verificar configuração/ordering da tabela. Resultado default e ausência de match devem ser explicitados. |
| PA-DT-04 | Crítica | Evaluation/CRUD de Decision Table deve usar handles/IDs do próprio scope e validar output antes de side effect. `[métodos de avaliação: confirmar na release]` |

Exemplo ACL sem side effect:

```javascript
(function aclScript() {
  return !!current && current.isValidRecord() &&
    (gs.hasRole('x_app.manager') ||
      current.assigned_to == gs.getUserID());
})();
```

## Gaps obrigatórios de review

- Explicitar **ACL semantics**: operation, nível (table/field), roles, Advanced, reference field e ausência de permissão.
- Confirmar transação/rollback entre Catalog, Flow, email, CMDB e side effects externos.
- Demonstrar retry/replay e **idempotência**: mesmo evento/email/flow duas vezes não duplica resultado.
- Testar concorrência em request/relationship/update; locking e uniqueness não são definidos uniformemente pela documentação.
- Confirmar na instância: plugins/licença, sanitizer, domain, propriedade de email/reference, runtime, API scope e roles.

## Fontes oficiais — raw ServiceNowDocs (`brazil`)

Base: `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/`

- `servicenow-platform/service-catalog/c_RecordProducer.md`
- `servicenow-platform/service-catalog/c_PopulatingRecordData.md`
- `servicenow-platform/service-catalog/r_ServiceCatalogScriptingExtensn.md`
- `api-reference/scripts/r_UIPages.md` (precisar complementar processing script na release/instância)
- `platform-administration/c_ScriptingForEmailNotifications.md`
- `platform-administration/r_MailScriptAPI.md`
- `platform-administration/notification-action-script.md`
- `platform-administration/c_UseJavaScriptInEmails.md`
- `platform-administration/t_CreatingAnInboundEmailAction.md`
- `platform-administration/inbound-action-processing.md`
- `platform-administration/r_ImpUserRunInboundActions.md`
- `build-workflows/workflow-studio/javascript-step-action-designer.md`
- `build-workflows/workflow-studio/action-error-evaluation.md`
- `api-reference/server-api-reference/DecisionTableAPI.md`
- `api-reference/server-api-reference/c_CMDBUtilAPI.md`
- `platform-security/contextual-security/reference/r_ContScriptCondAppRefFld.md`
- `platform-security/access-control-rules/*` (selecionar página de ACL correspondente à release)

> Os caminhos marcados com contexto/release ou wildcard exigem confirmação no tree `ServiceNowDocs/brazil`; não foram tratados como documentação definitiva pela ausência de leitura completa.
