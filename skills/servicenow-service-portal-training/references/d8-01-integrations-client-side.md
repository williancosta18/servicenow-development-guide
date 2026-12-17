# Dia 8 · Integrations: Client-side

## 8. Integrations - Client Side

## Integrations: Client-side

- Use the AngularJS **$http** Service
- Makes a request to HTTP servers and returns a response *(Promise)*
  - Function that takes a **single configuration** parameter
  - Syntax: `$http(config);`
- Example

```javascript
$http({
  method: 'GET',
  url: '/UrlGoesHere'
}).then(function successCallback(response) {
  // this callback is called asynchronously when the response
  //from the server is available
}, function errorCallback(response) {
  // called asynchronously if an error occurs
  // or server returns response with an error status
});
```

The **configuration parameter** is an object describing the request to be made and how it should be processed. Must be in quotes and has following **properties**:

| | | | |
|---|---|---|---|
| method | url | params | data |
| Headers | eventHandlers | uploadEventHandlers | xsrfHeaderName |
| xsrfCookieName | transformRequest | transformResponse | paramSerializer |
| cache | timeout | withCredentials | responseType |

Available **$http methods**:

| | |
|---|---|
| delete() | get() |
| head() | jsonp() |
| patch() | post() |
| put() | |

/* [ilegível] — no slide há uma linha parcialmente sobreposta/cortada: "A **Promise** allows you to run functions **asynchronously** then use the returned values (or exceptions) ..." */

- ✓ Visit docs.angularjs.org/api/ng/service/$http if you are interested in learning more about the AngularJS **$http** service.

## The Instance's URL

- If you are communicating with the instance's server
  - You can use the **REST API Explorer** to determine how to assign the $http's **url** property
- Provides information about the current instance to help build REST requests
- Set the **API Name** setting to **Table API** to see the URL for a record in a table

> 📷 Imagem: REST API Explorer: Namespace = now; API Name = Table API; API Version = latest; método selecionado "Retrieve a record (GET)". Mostra "GET https://<instância>.service-now.com/api/now/table/{tableName}/{sys_id}" com a parte "/api/now/table/{tableName}/{sys_id}" destacada em vermelho. Seção "Prepare request": Path parameters tableName (Incident (incident)) e sys_id; Query parameters (sysparm_display_value, sysparm_exclude_reference_link).

If you are communicating with an external HTTP server, you would include the entire URL. If you are communicating with the current instance's server, you only need to provide the portion of the URL after .com. Paste the portion of the URL you require into any text editor so you can easily use it in your script.

Navigate to **System Web Services > REST API Explorer**. Provide a Namespace, API Name, API Version, and select a method. Review the URL in the Retrieve a record section.

## Example

```javascript
function(record) {
  $http({
    method: 'GET',
    url: 'api/now/table/' + c.data.name + '/' + record.sys_id
  }).then(function successCallback(response) {
    // script logic…
  }, function errorCallback(response) {
    // script logic…
  });
}
```

> 📷 Imagem: Janela de editor de texto ("Untitled — Edited") contendo `/api/now/table/{tableName}/{sys_id}`, com seta vermelha ligando-a à linha `url:` do código (`'api/now/table/' + c.data.name + '/' + record.sys_id`, em negrito).

In this example there are three parts of the URL you must manage:

1. Paste the portion of the URL after .com (**/api/now/table/{tableName}/{sys_id}**) into a text editor so you can use it later in your code.
2. You must know the **tableName** of your table of interest {tableName}.
3. You must know the **sys_id** of your record of interest {sys_id}.

Armed with this information you can then write the $http request in your Widget's Client Script. Keep in mind the value you assign to the url property must be one string. You must concatenate strings and objects if you are not hard-coding tableNames and record sys_id's.

## Pontos-chave para code review (pt-BR)

- No client-side, integrações usam o serviço AngularJS `$http(config)`, que retorna uma Promise; tratar sempre `successCallback` e `errorCallback`.
- A configuração do `$http` é um objeto com propriedades como `method`, `url`, `params`, `data`, `headers`, `timeout`, `withCredentials`, `responseType` etc.; também há atalhos `get()`, `post()`, `put()`, `patch()`, `delete()`, `head()`, `jsonp()`.
- Para a própria instância, usar apenas a parte da URL após `.com` (ex.: `/api/now/table/{tableName}/{sys_id}`), obtida no REST API Explorer (System Web Services > REST API Explorer); para servidor HTTP externo, usar a URL completa.
- O valor de `url` deve ser uma única string; concatenar `tableName` e `sys_id` quando não forem fixos no código.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `api-reference/rest-api-explorer/c_RESTAPI.md` (last_updated 2026-09-10); `api-reference/rest-apis/c_TableAPI.md` (2026-09-10); `api-reference/rest-api-explorer/explore-rest-api-for-table.md` (2026-09-10); `api-reference/rest-api-explorer/t_DefineACORSRule.md` (2026-09-10); `api-reference/rest-api-explorer/r_CORSDomainRequirements.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/client-script-reference.md` (2026-09-10); AngularJS: https://docs.angularjs.org/api/ng/service/$http, https://docs.angularjs.org/api/ng/service/$q, https://docs.angularjs.org/api/ng/provider/$sceDelegateProvider, https://docs.angularjs.org/api/ngResource/service/$resource, https://docs.angularjs.org/misc/version-support-status

### ✅ Confirmado / atualizado na documentação oficial
- `$http(config)` e os atalhos `get/delete/head/jsonp/post/put/patch` continuam válidos; a doc ServiceNow referencia explicitamente `$q`/promises do AngularJS (widget-api-reference). `c.server.get(obj)`, `c.server.update()` e `c.server.refresh()` também retornam `Promise`.
- Doc AngularJS `$http`: propriedades do config = `method, url, params, data, headers, eventHandlers, uploadEventHandlers, xsrfHeaderName, xsrfCookieName, transformRequest, transformResponse, paramSerializer, cache, timeout, withCredentials, responseType`. Sucesso = status 200–299; fora disso cai no callback de erro. O objeto de resposta tem `data, status, headers, config, statusText, xhrStatus`.
- REST API Explorer: o link **Explore REST API** (a partir da configuração da tabela) abre o Table API da tabela; papéis exigidos pela doc: `itil`, `personalize_dictionary`, `rest_api_explorer`.
- REST ServiceNow: versionamento opcional — `/api/now/v1/table/{tableName}` fixa a versão; sem versão (`/api/now/table/...`) usa o endpoint mais recente da instância.
- Headers: POST/PUT/PATCH/DELETE exigem **Accept** e **Content-Type**; GET/HEAD exigem só **Accept**; ausência → `400 Bad Request`. Valores usuais: `application/json`, `application/xml`.
- Parâmetros úteis do Table API/REST: `sysparm_limit` (padrão 10000; aplicado **antes** da avaliação de ACL), `sysparm_offset`, `sysparm_fields`, `sysparm_query`, `sysparm_display_value`, `sysparm_exclude_reference_link`, `sysparm_input_display_value`. Resposta no envelope `{"result": ...}`.
- Segurança da REST API: o usuário da chamada "is subject to access control in the same way as an interactive user"; as APIs também aceitam **cookies de sessão existente**; campos sem permissão por ACL não retornam. `spUtil.getHeaders()` — "retrieves all headers to use for API calls"; `spUtil.getHost()`/`getURL()` também existem.
- CORS: regras em **System Web Services > REST > CORS Rules** (role `cors_rule_admin`, `web_service_admin` ou `admin`): campos Name, REST API, Domain (um único `*`, começando por `http://`/`https://`), Max age (0 = sempre preflight), aba HTTP Methods e HTTP Headers (`Access-Control-Allow-Credentials`, `-Allow-Headers`, `-Expose-Headers`). Com Allow-Credentials ativo **não** pode usar wildcard em Domain. Propriedade `glide.rest.cors.enabled` (padrão true). CORS vale só para REST (não SOAP).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: config "Must be in quotes". Não é exigido: o config é um objeto JavaScript comum; a doc AngularJS usa chaves sem aspas. (Aspas só em strings de valores.)
- Slide lista `Headers` com H maiúsculo; a propriedade correta é `headers` (minúscula).
- Slide: usar "apenas a parte da URL após .com". Correto como URL relativa, mas o exemplo do slide usa `'api/now/table/...'` **sem barra inicial**, que é relativa ao caminho da página (pode quebrar em páginas com subcaminho). Use `/api/now/...` (conhecimento geral de resolução de URL — A CONFIRMAR no portal).
- Slide usa `/api/now/table/...` sem versão; a doc explica que sem versão o endpoint muda com upgrades da instância. Considerar `/api/now/v1/table/...` para estabilidade.
- Slide não menciona que **ACLs/roles do usuário logado** governam o resultado, nem que o Table API exige a tabela liberada para web services: "Allow access to this table via web services" e que "Can read/Can create" do application access **não** se aplicam a web services (c_RESTAPI). As ACLs "Table API", "Aggregate API", "Import Set API" e "Attachment API" vêm **desativadas por padrão** na base — risco de acesso mais amplo que o esperado.
- Slide: `jsonp()` listado sem ressalva. A doc atual do `$http.jsonp` exige URL marcada como confiável (`$sce.trustAsResourceUrl`) e não aceita mais o placeholder `JSON_CALLBACK` (usa `jsonpCallbackParam`). JSONP também não usa CORS e executa script de terceiro — evitar.
- Slide só mostra `.then(success, error)`; faltam `.catch/.finally` e tratamento de `status` (0/-1 = abortado/timeout).
- A doc oficial de widgets recomenda **server script + `server.get`/scripted REST** para buscar dados; chamar o Table API direto do client é a exceção (ver Complementos).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Guideline oficial: use o server script para o estado inicial; para atualizações posteriores, `server.get({action: ...})` + `input.action` no server script, ou **Scripted REST** que chama Script Include. `server.update()` devolve o widget inteiro (pesado). Isso separa lógica de negócio da UI e centraliza código.
  - `GlideAjax` **não** pode ser usado no client controller de widget (client-script-reference); `getXMLWait()` não funciona no SP. `g_form` global idem.
  - Table API pelo client expõe nome de tabela/campos ao usuário e depende só de ACL; no server script use `GlideRecordSecure` e limite campos/linhas (`setLimit(options.limit || 100)`).
  - Para Table API de outra instância ou domínio: o navegador exige **regra CORS** no destino; para endpoint externo qualquer, o servidor externo precisa responder CORS (ver d8-03 para o proxy server-side).
  - `sysparm_fields` reduz payload; paginar com `sysparm_limit`/`sysparm_offset`; "unusually large" `sysparm_limit` afeta performance.
- **AngularJS 1.x:**
  - Padrão correto (inclui cancelamento, erro, finally):
    ```javascript
    function($http, $q, spUtil) {
      var c = this, canceller = $q.defer();
      c.load = function(table, sysId) {
        c.loading = true;
        return $http.get('/api/now/v1/table/' + encodeURIComponent(table) + '/' + encodeURIComponent(sysId), {
          params: { sysparm_fields: 'sys_id,number,short_description' },
          headers: { Accept: 'application/json' },
          timeout: canceller.promise
        }).then(function(resp) {
          c.record = resp.data.result;
        }).catch(function(err) {
          if (err.xhrStatus !== 'abort') spUtil.addErrorMessage('Erro ' + err.status);
        }).finally(function() { c.loading = false; });
      };
      c.cancel = function() { canceller.resolve(); };
    }
    ```
    (`timeout` aceita número ou promise; promise resolvida → `xhrStatus: 'abort'`, número → `'timeout'`.)
  - **Interceptors** (`$httpProvider.interceptors` com `request/requestError/response/responseError`) para auth/erro global; registre em um Angular Provider/config só se o escopo for realmente global (em SP afeta todo o portal).
  - `transformRequest/transformResponse` **substituem** os defaults se informados — concatene com `$http.defaults.transformResponse`. `cache: true` só vale para GET/JSONP e a chave é a URL (headers não contam). `paramSerializer`: `$httpParamSerializer` (padrão) ou `$httpParamSerializerJQLike` para listas/objetos aninhados.
  - `withCredentials: true` só para chamadas cross-origin que precisam de cookies; o servidor precisa responder `Access-Control-Allow-Credentials` e origem explícita (sem `*`).
  - XSRF do AngularJS: cookie `XSRF-TOKEN` → header `X-XSRF-TOKEN`, **não** enviado a outros domínios por padrão (`$httpProvider.xsrfTrustedOrigins`). Como a instância ServiceNow protege chamadas REST na sessão do portal não está na doc lida — A CONFIRMAR (em geral é via token de sessão enviado em header; ver `spUtil.getHeaders()`).
  - `$q`: `$q.all([p1,p2])` (rejeita no primeiro erro; aceita array ou objeto), `$q.race`, `$q.defer()`; `$q.reject(reason)` para propagar erro num `.catch`; "Possibly unhandled rejection" se faltar handler (`errorOnUnhandledRejections`).
  - `$resource` (módulo `ngResource`, precisa ser carregado como dependência/módulo) é açúcar sobre `$http` com ações padrão e `cancellable`/`$cancelRequest()`; para o SP, `$http` direto é mais simples e não exige módulo extra.
  - Callbacks `.success()/.error()` foram removidos do `$http` (1.6+) — usar `.then/.catch` (conhecimento geral AngularJS — A CONFIRMAR). AngularJS EOL desde jan/2022; a doc ServiceNow lida não informa a versão do AngularJS no SP.

### 🔎 Impacto no code review
- CS: `$http` direto para Table API em widget → justificar; preferir `server.get` + `input.action` ou Scripted REST (Minor/Major conforme dado sensível; guideline oficial).
- CS: toda chamada `$http` com `.catch`/error callback e tratamento de loading/timeout (Minor).
- CS: URL com barra inicial, versionada, com `encodeURIComponent` nos segmentos dinâmicos e `sysparm_fields`/limites (Minor).
- CS: nunca usar `GlideAjax`/`g_form` no client controller (Major: não funciona).
- CS: `jsonp`, `withCredentials`, headers de autenticação/credenciais embutidos no client → sinalizar (Major se houver segredo no client; Blocker se credencial hard-coded).
- Revisar impacto de segurança: ACLs de Table API desativadas por padrão e tabelas liberadas para web services (c_RESTAPI) (Info/Major conforme o caso).
- Interceptors globais ou alteração de `$http.defaults` dentro de widget → afeta todo o portal (Major, inferência).
