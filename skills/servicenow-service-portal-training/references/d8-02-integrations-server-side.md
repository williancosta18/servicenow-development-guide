# Dia 8 · Integrations: Server-side

## Integrations - Server Side

## Integrations: Server-side

- ServiceNow RestMessageV2
  - Set up Outbound REST Message under System Web Services, then use it in the Widget's Server Script
  - You could also use an Outbound SOAP Message
- Example:

```javascript
var r = new sn_ws.RESTMessageV2('Yahoo Finance ', 'get');
r.setStringParameterNoEscape('symbol', 'NOW');
var response = r.execute();
data.price = response.getBody();
```

A server-side integration provides the full power of ServiceNow's Web Service/Integration system. You can also use a MID server to reach internal servers.

> **IMPORTANT:**
> - ✓ It is considered best practice to use a server-to-server service account, not an individual user's service account.
> - ✓ The code in the Server Script executes before the Widget loads, which means a server-side REST call executes synchronously.

## Pontos-chave para code review (pt-BR)

- Integração server-side usa `sn_ws.RESTMessageV2` configurado previamente em Outbound REST Message (System Web Services); também é possível Outbound SOAP Message.
- Usar conta de serviço servidor-a-servidor, não a conta de serviço de um usuário individual.
- O Server Script executa antes do widget carregar: a chamada REST server-side é síncrona (impacta o tempo de carga do widget).
- Para alcançar servidores internos, pode-se usar MID Server.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `api-reference/server-api-reference/c_RESTMessageV2API.md` (last_updated 2026-09-10); `api-reference/server-api-reference/c_RESTResponseV2API.md` (2026-09-10); `api-reference/web-services/c_OutboundRESTWebService.md` (2026-09-10); `api-reference/web-services/c_OutboundRESTAuth.md` (2026-09-10); `api-reference/web-services/c_OutboundRESTMIDServerSupport.md` (2026-09-10); `api-reference/web-services/c_ScriptingOutboundREST.md` (2026-09-10); `api-reference/web-services/t_ConfiguringARESTMessage.md` (2026-09-10); `api-reference/web-services/t_ScriptingWithREST.md` (2026-09-10); `api-reference/web-services/c_VariableSubstitutionREST.md` (2026-09-10); `api-reference/web-services/r_DirectRESTMessageV2Example.md` (2026-09-10); `api-reference/web-services/r_RESTMessageV2MIDServerExample.md` (2026-09-10); `api-reference/web-services/r_RecordlessRESTMessageV2Example.md` (2026-09-10); `api-reference/web-services/outbound-web-services.md` (2026-09-10); `api-reference/web-services/outbound-request-logging.md` (2026-09-10); `api-reference/server-api-reference/GlideHTTPRequestAPI.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10)

### ✅ Confirmado / atualizado na documentação oficial
- `new sn_ws.RESTMessageV2(name, methodName)` continua a API oficial ("RESTMessageV2 - Scoped, Global", namespace `sn_ws`); `execute()` e `executeAsync()` retornam `RESTResponseV2`. Cadastro: **System Web Services > REST Message** (role `web_service_admin`); ao criar a mensagem já nasce um método GET.
- `${variavel}` pode ser usada em Endpoint, Header/Query Parameter Value e Content (POST/PUT); valores via `setStringParameter` / `setStringParameterNoEscape` (a variável **precisa existir** no registro). `NoEscape` = igual a `setStringParameter`, mas **não escapa caracteres reservados de XML**.
- Resposta (`RESTResponseV2`): `getBody()`, `getStatusCode()` (HTTP), `haveError()`, `getErrorMessage()`, `getErrorCode()` (código interno da plataforma, não HTTP), `getHeader(name)`, `getAllHeaders()`, `waitForResponse(secs)`.
- Exemplo oficial usa `try/catch/finally`, `setHttpTimeout(10000)` (ms), `response.haveError() ? getErrorMessage() : getBody()` e `getStatusCode()`.
- Autenticação suportada: **Basic**, **OAuth 2.0** (provider + profile) e **mutual auth**; o método HTTP herda do pai (*Inherit from parent*), pode ser *No authentication* ou sobrescrito. `setAuthenticationProfile('basic'|'oauth2', sys_id)` usa `sys_auth_profile_basic` / `oauth_entity_profile`.
- **MID Server**: campo **Use MID Server** no método HTTP ou `setMIDServer('nome')`; permite alcançar endpoints atrás de firewall/rede privada. A doc afirma: "**All REST messages sent through a MID Server are asynchronous**" (use `executeAsync()` + `waitForResponse(secs)`).
- Logging: **System Logs > Outbound HTTP Requests**; `setLogLevel()`; propriedades `glide.outbound_http.*`; o log cobre REST, SOAP e `GlideHTTPRequest/GlideHTTPClient`.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: `new sn_ws.RESTMessageV2('Yahoo Finance ', 'get')` — nome com **espaço no fim** (provável erro de transcrição); o nome deve bater exatamente com o registro (a doc usa "Yahoo Finance").
- Slide: `var response = r.execute(); data.price = response.getBody();` sem `try/catch`, sem `haveError()`/`getStatusCode()` e sem timeout. A doc oficial avisa que `new RESTMessageV2(...)` "might throw" (mensagem inexistente ou invisível por escopo) e que `execute()` pode lançar exceção por timeout/erro de envio; o exemplo oficial trata tudo isso.
- Slide: "You can also use a MID server to reach internal servers" omite que via MID **toda chamada é assíncrona**: `execute()` não é o modelo; o padrão é `executeAsync()` + `waitForResponse()`. A própria doc recomenda processar o retorno em Business Rule separada em vez de `waitForResponse` — não existe equivalente em server script de widget (bloqueia o carregamento).
- Slide: "executes synchronously" está correto para `execute()` direto; a doc ainda lista `executeAsync()` (não espera resposta do provedor), mas em widget quase nunca é útil porque o server script precisa do resultado para `data`.
- Slide usa `setStringParameterNoEscape('symbol', 'NOW')` com valor fixo (ok). Se o valor vier de `input`/`options`, `NoEscape` desliga o escape de XML → risco de injeção em payload XML/SOAP; prefira `setStringParameter` (inferência a partir da doc de escape).
- Slide: "server-to-server service account". Plausível, mas **não é documentado** nas páginas outbound lidas; o que a doc sustenta é que a credencial deve vir do **Authentication profile** (Basic/OAuth) do REST Message e não do script. Os exemplos oficiais usam `setBasicAuth("admin","admin")` apenas como ilustração — não copiar.
- Slide cita só `RestMessageV2`; a doc também mostra `new sn_ws.RESTMessageV2()` **recordless** (define método/endpoint no script) e `GlideHTTPRequest` (somente escopo **Global**; doc não o marca como deprecated, mas a doc outbound é toda centrada em RESTMessageV2).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Limitações do RESTMessageV2 (comparado ao **REST step** do IntegrationHub): sem mTLS via MID Server, sem multipart com anexos, sem autenticação customizada/AWS Sig V4, **sem retry policy nativa** (implementar no script). OAuth 2.0 **não** pode ir por MID Server; mutual auth só com Basic e não com MID.
  - `setAllowedRedirectURIs([...])` limita redirecionamentos de saída (proteção contra open redirect); `setHttpTimeout(ms)`; `waitForResponse(secs)` sobrescreve `glide.rest.outbound.ecc_response.timeout`; User-Agent padrão `ServiceNow/1.0` (propriedade `glide.http.user.agent`); `saveResponseBodyAsAttachment(...)` grava o corpo como anexo (nesse caso `getBody()` gera erro; em falha use `getErrorMessage()`).
  - Gere o script base em **Preview script usage** (HTTP Method > Related Links) em vez de escrever à mão.
  - Doc oficial cita a KB0694711 (execute vs executeAsync best practices) — consultar no Now Support.
  - Widgets: o server script roda antes de renderizar; chamadas lentas atrasam a página inteira. Troubleshooting oficial: avisos de "large JSON objects" no `syslog` indicam que o widget está enviando dados demais — não copie o body inteiro para `data`, selecione só os campos necessários.
  - Padrão recomendado (server script de widget):
    ```javascript
    (function() {
      try {
        var rm = new sn_ws.RESTMessageV2('Yahoo Finance', 'get');
        rm.setStringParameter('symbol', options.symbol || 'NOW');
        rm.setHttpTimeout(5000);
        var res = rm.execute();
        if (res.haveError() || res.getStatusCode() !== 200) {
          gs.warn('Outbound falhou: ' + res.getStatusCode() + ' ' + res.getErrorMessage());
          data.error = true;
          return;
        }
        data.price = JSON.parse(res.getBody()).price;
      } catch (e) {
        gs.error('Outbound exception: ' + e);
        data.error = true;
      }
    })();
    ```
- **AngularJS 1.x:**
  - Para não bloquear a renderização inicial, dispare a integração depois do load: no client `c.server.get({action: 'quote', symbol: 'NOW'}).then(...)` (promise `$q`) e trate no server script `if (input && input.action === 'quote') {...}`; mostre estado de loading no template com `ng-if`/`ng-show`.
  - Encadeie com `.then(...).catch(...).finally(...)`; `$q.all` para múltiplas chamadas em paralelo.

### 🔎 Impacto no code review
- SS: `RESTMessageV2` sem `try/catch`, sem `haveError()`/`getStatusCode()` e sem `setHttpTimeout` → Major (a doc oficial demonstra os três; chamada síncrona trava o widget).
- SS: credenciais (`setBasicAuth('user','senha')`, tokens, API keys) hard-coded → Blocker; usar Authentication profile do REST Message (Basic/OAuth) (c_OutboundRESTAuth).
- SS: valor vindo de `input`/`options` em `setStringParameterNoEscape` → Major (sem escape de XML); preferir `setStringParameter` e validar entrada.
- SS: integração via MID Server em server script de widget (`executeAsync` + `waitForResponse`) → Major; mover para Business Rule/Flow assíncrono ou cache.
- SS: copiar `getBody()` inteiro para `data` → Minor/Major (JSON grande); logar sem vazar dados sensíveis (`gs.info` do body).
- SS: nome do REST Message/método exato, existente e visível no escopo da app (doc: pode lançar exceção por escopo) (Minor).
- SS: evitar `GlideHTTPRequest` em código novo/scoped (é Global-only); usar RESTMessageV2 (Info).
- Retry e circuit breaker devem ser implementados em script (sem retry nativo) (Info).
