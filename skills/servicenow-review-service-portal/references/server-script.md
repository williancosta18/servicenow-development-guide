# Server Script do widget

Globais: `data` (→ cliente), `input` (← cliente), `options` (instância, somente leitura), `$sp` (GlideSPScriptable), `gs`, `GlideRecord`, etc. Roda **primeiro** no load e a cada `server.update/get/refresh`.

| # | Verificar | Esperado |
|---|---|---|
| SS1 | Estrutura | `if (!input) { /* carga inicial */ }` e `if (input) { /* ações */ if (input.action === '...') ... }` |
| SS2 | Contrato de `input` | Validar `input.action` e campos (tipo, vazio, sys_id) antes de agir; ação desconhecida → ignorar/retornar erro em `data` |
| SS3 | Opções com default | `data.x = input.x \|\| $sp.getParameter('x') \|\| options.x \|\| 'default'` |
| SS4 | Dados mínimos | Enviar ao cliente só o necessário em `data` (tudo vira JSON); evitar objetos GlideRecord/GlideElement em `data` → usar `getValue()`/`$sp.getRecordValues()` |
| SS5 | Queries | `setLimit`, filtros indexados, `GlideAggregate` p/ contagem; nada de query em loop |
| SS6 | ACL | Dados de usuário final: `GlideRecordSecure`/`canRead()`; `$sp.canReadRecord(gr)` **evitar em loop grande** (também avalia User Criteria em `kb_knowledge`, `sc_cat_item`, `sc_category`) |
| SS7 | Funções do `$sp` | Conferir cada método em `c_GlideSPScriptableScopedAPI.md` (Brazil): `getRelatedList`, `logStat` e `logSearch` **não constam** nessa doc (A CONFIRMAR na instância); log oficial: `$sp.log()` (grava em `sp_log`); `getCatalogItem(sysId)` de 1 parâmetro é deprecated → `getCatalogItem(sysId, isOrdering)` |
| SS8 | Erros | try/catch em integração/lógica arriscada; devolver `data.error` (mensagem tratada) — não vazar stack |
| SS9 | Escopo | Confirmar APIs válidas em scoped (algumas globais não existem) |
| SS10 | Lógica de negócio | Mover lógica reutilizável para **Script Include**; widget só orquestra |
| SS11 | i18n | Mensagens via `gs.getMessage()` (tabela `sys_ui_message`), não texto fixo |
| SS12 | Integrações | `sn_ws.RESTMessageV2` com service account (não usuário individual), timeout, status code; roda síncrono antes do widget renderizar → considerar chamada assíncrona via cliente |
| SS13 | Segurança | Não confiar em `input` para identificar usuário/permissão; usar `gs.getUserID()`/ACL. Widget **Public** que usa `options.table`/`input.table` deve validar com `SPWidgetAccessControl().hasPublicAccess(...)` antes de consultar (ver `SPX1`) |
| SS14 | Widget embutido | `$sp.getWidget(id, options)` + `<sp-widget widget="data.x">` quando há 3+ options conhecidas no servidor |
