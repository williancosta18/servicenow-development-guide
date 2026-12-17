# Dia 2 · 2.2 Objects in Widget

## Global Objects in Widgets

When a Widget loads on a Page

- The **Server Script** executes first
- An empty **data** object is initialized
- An empty **input** object is initialized in preparation to receive data from the Client Script
- An **options** object is initialized and populated with Widget Instance Options
- The populated data object is automatically sent to the Client Script *(Controller)*

Server Script:

```javascript
(function() {

  /* Step 1. Load initial data from the server */
  /* populate the 'data' object */
  /* e.g., data.table = $sp.getValue('table'); */

  if(!input) {

  }
```

A Widget has access to three global objects when it loads on a Page.

- **data** – object of property/value pairs sent to the from the server to the client.
- **input** – object sent from the client to the server.
- **options** – a read-only object that contains the Widget Instance Options values.

## Populate the data Object

- Server-side scripts populate the data object *(e.g. GlideRecord, GlideAggregate)*
- Can also use Service Portal's **GlideSPScriptable** API
- Access methods using the **$sp** object

| Método | Descrição |
|---|---|
| `$sp.getRecord()` | gets a GlideRecord for the current record |
| `$sp.getValue(fieldName)` | gets the value for the field from the sp_instance or (if not found) sp_portal record |
| `$sp.canReadRecord(gr)` | can the logged in user view the record. *If the record type is kb_knowledge, sc_cat_item, or sc_category also checks if the user can view that item (User Criteria)* |
| `$sp.getParameter(name)` | gets the value of the provided key from a GET or POST parameter |
| `$sp.logStat(type, table, sys_id, comments)` | creates a record in the sp_log table that includes the table, sys_id of the record found, and a comment string |
| `$sp.logSearch(table, searchText, searchTableCount)` | creates a record in the sp_log table that includes the table, search text used and count returned from the search |

- Complete class and method details available on developer.servicenow.com

Lots of great utilities for use on the server side.

- Many things can be done with GlideRecord API, but **getRecord()**, **getRecordValues()**, or **getRecordDisplayValues()** provide a quick and clean way to put values into an object to return to the client.
- **getValue()** is helpful to get values from an instance record, but many of these can be found with Options.
- **canReadRecord()** is very handy, particularly for records with User Criteria – but be careful about doing this for every record in a while() loop, as it can add significant processing time.
- **logStat()** is useful for tracking article views, or search terms.
- **logSearch()** is useful for tracking the searches and how many results were returned

Visit ServiceNow's Developer site for the complete list of **GlideSPScriptable** methods.

## Pontos-chave para code review (pt-BR)

- O Server Script executa primeiro; `data` e `input` iniciam vazios e `options` vem preenchido com as opções da instância do widget (somente leitura).
- `data` é enviado automaticamente do servidor ao Client Script (controller); `input` vai do cliente ao servidor.
- Popular `data` com GlideRecord/GlideAggregate ou com a API GlideSPScriptable (`$sp`).
- `$sp.getRecord()`, `getRecordValues()` e `getRecordDisplayValues()` são formas rápidas e limpas de colocar valores em um objeto para o cliente.
- Cuidado ao chamar `$sp.canReadRecord()` para cada registro dentro de um `while()`: pode adicionar tempo de processamento significativo.
- `$sp.logStat()` e `$sp.logSearch()` servem para rastrear visualizações/buscas (registros em `sp_log`).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `widget-api-reference.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `c_WidgetInstanceOptions.md` (2026-09-10); `general-guidelines-developing-widgets.md` (2026-09-10); `adv-widget-tutorial.md` (2026-09-10); `c_NestedWidgets.md` (2026-09-10); `configure-widget-security.md` (2026-09-10); `widget-troubleshooting-guide.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/expression (one-time binding) e https://docs.angularjs.org/guide/scope (via ngdoc no GitHub angular/angular.js).

### ✅ Confirmado / atualizado na documentação oficial
- Globals do server script (widget-api-reference): `input` ("object containing client-side properties set under `c.data`"), `data` ("properties set during server-side execution") e `options` ("schema option properties").
- Fluxo (widget-dev-guide): server script roda primeiro → inicializa `data` vazio → recebe `input` (do client controller) e `options` → envia `data` ao client como JSON. No client: `c.data`, `c.options` (read-only) e `c.server.update()` / `c.server.get([Object])` / `c.server.refresh()` (todos retornam `Promise`).
- Após `server.update()` o `data` do client é **automaticamente sobrescrito** pelo `data` do server script.
- `$sp` = GlideSPScriptable (doc "GlideSPScriptable - Scoped"). Métodos documentados e confirmados:
  - `canReadRecord(GlideRecord)` e `canReadRecord(String table, String sysId)` → Boolean; para `kb_knowledge`, `sc_cat_item`, `sc_category` verifica também se o usuário pode ver o item.
  - `getParameter(String name)` → Object; chave da query string ou post body; `null` se não há request/JSON request/widget.
  - `getValue(String name)` → Object; valor nomeado do JSON request, **instance (`sp_instance`) ou portal (`sp_portal`)**; `null` se inexistente. `getDisplayValue(fieldName)` idem para display value. `getValues(data, names)` copia valores do request/instance para `data`.
  - `getRecord([table, sys_id])` → GlideRecord: com parâmetros, o registro indicado; **sem parâmetros, o registro da URL atual**; retorna `null` se o widget estiver **embedded** em outro widget ou o registro não existir.
  - `getRecordValues(data, from, names)`, `getRecordDisplayValues(data, from, names)`, `getRecordElements(data, from, names)` → `void`: copiam campos (CSV em `names`) do GlideRecord para o objeto `data` passado.
  - `log(Object message)` → grava em **Service Portal Log Entries [`sp_log`]**; o usuário logado precisa de `sp_admin` ou `admin`.
- Tutorial oficial usa o padrão: `setLimit(100)` + `$sp.canReadRecord(sc)` dentro do `while` + `$sp.getRecordDisplayValues(item, sc, 'name,price,sys_id')`.
- `options` sem valor definido aparece `undefined`; a doc manda definir defaults no server script (`options.text_color = options.text_color || "blue";`).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "an empty **input** object is initialized". Doc: `input` fica **`undefined`** até o client chamar `server.update()`/`server.get()`. Por isso o idiom `if (!input)` (carga inicial) / `if (input)` (processamento) funciona — não assumir `input = {}`.
- Slide: `options` "read-only". Doc: `c.options` no client é read-only; no server a própria doc atribui defaults (`options.x = options.x || ...`), portanto no server é mutável por request (não persiste na instância).
- Slide: `$sp.getRecord()` "gets a GlideRecord for the current record". Doc: sem parâmetros usa o registro da **URL**; aceita `(table, sys_id)`; **`null` se embedded**. Tratar `null`.
- Slide: `$sp.logStat(type, table, sys_id, comments)` e `$sp.logSearch(table, searchText, searchTableCount)`: **não constam** na página GlideSPScriptable (Brazil, 2026-09-10); o único método de log documentado é `$sp.log()`. Tratar como não documentados/internos (conhecimento do treinamento — A CONFIRMAR em instância).
- Slide: `getRecordValues/DisplayValues` "colocam valores em um objeto para retornar": na doc são `void` e **recebem o `data` destino como 1º parâmetro** (`$sp.getRecordValues(data.rec, gr, 'a,b')`).
- Slide cita "developer.servicenow.com" para a lista completa; hoje a referência está no Server API reference (GlideSPScriptable - Scoped).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `server.get(obj)` envia `obj` como `input` e é a forma indicada (com `input.action`) para executar só partes do server script; `server.update()` devolve o widget inteiro (general-guidelines).
- **ServiceNow:** `spUtil.get("widget-id", {sys_id: id})` / `$sp.getWidget(sysID, options)` / `<widget id="..." options='...'>` para embed; as options passadas viram `input`/`options` do widget embedded (adv-widget-tutorial, c_NestedWidgets).
- **ServiceNow:** `$sp.getPortalRecord()` retorna o registro de `sp_portal`; `$sp.canSeePage(pageID)`, `$sp.isUserCriteriaEnabled()`, `$sp.getRecordVariables*()`, `$sp.getFieldsObject()` existem no API ref.
- **ServiceNow:** performance — sempre `setLimit` (pode vir de option: `gr.setLimit(options.limit || 100)`); evitar auto-refresh (`server.update/refresh`, `spUtil.update/refresh`) e record watchers sem filtro; warnings de "large JSON objects" aparecem em `syslog` quando `data` é grande (troubleshooting guide).
- **ServiceNow:** widget público: validar tabela com `global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` antes de qualquer GlideRecord/GlideRecordSecure.
- **AngularJS 1.x:** o `data` vira modelo do scope; expressões `{{::c.data.x}}` (one-time binding, guide/expression) removem o watch quando o valor estabiliza (≠ `undefined`) — útil para dados estáticos vindos do server (a própria doc usa `{{::data.title}}`). Mudanças fora do ciclo Angular exigem `$scope.$apply()` (guide/scope); callbacks de `server.*` (promises `$q`) rodam dentro do digest (conhecimento geral AngularJS — A CONFIRMAR).

### 🔎 Impacto no code review
- **Minor (SS):** `canReadRecord` ausente ao devolver itens/KB/categorias ao cliente (a doc cita verificação específica para `kb_knowledge`, `sc_cat_item`, `sc_category`); cuidado com chamada em loop sem `setLimit`.
- **Major (SS):** GlideRecord sem `setLimit` / dataset grande em `data` (doc de guidelines).
- **Minor (SS):** assumir `input` objeto sem testar `if (input)`; usar `$sp.getRecord()` sem tratar `null` (embedded).
- **Minor (SS):** uso de `$sp.logStat/logSearch/getRelatedList` — não documentados; pedir validação em instância.
- **Info (SS):** defaults de `options` devem ser definidos no server script; logs de debug do server em `$sp.log()` ficam em `sp_log` (exige `sp_admin`/`admin`).
- **Minor (CS/H):** binding de dados estáticos sem `::` em listas grandes (impacto no digest).
