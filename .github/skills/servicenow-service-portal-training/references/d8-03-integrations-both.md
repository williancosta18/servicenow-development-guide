# Dia 8 · Integrations: Both

## Integrations - Both

## Integrations: Both

- Use **c.server.get()** or **$http** to call the server which uses **RestMessageV2** to call a remote resource
  - Benefits of RestMessageV2 setup
  - No worries about CORS
  - Asynchronous loading

> 📷 Imagem: Diagrama: Client → (c.server.get()/$http) → SN Server → (RestMessageV2, com "Optional MID Server" no meio) → Remote Server; setas de ida e volta entre cada par.

Integration examples:

- Get vulnerabilities from a public vulnerability database
- Google maps integration
- HR
- Expenses

## Pontos-chave para code review (pt-BR)

- Padrão combinado: o client chama o servidor via `c.server.get()` ou `$http`, e o servidor usa `RestMessageV2` para chamar o recurso remoto.
- Benefícios citados: sem preocupação com CORS e carregamento assíncrono.
- Um MID Server opcional pode ficar entre o servidor ServiceNow e o servidor remoto.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-api-reference.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `api-reference/rest-api-explorer/c_RESTAPI.md` (2026-09-10); `api-reference/rest-api-explorer/t_DefineACORSRule.md` (2026-09-10); `api-reference/rest-api-explorer/r_CORSDomainRequirements.md` (2026-09-10); `api-reference/rest-api-explorer/t_CreateAScriptedRESTService.md` (2026-09-10); `api-reference/server-api-reference/c_RESTMessageV2API.md` (2026-09-10); `api-reference/web-services/c_OutboundRESTAuth.md` (2026-09-10); `api-reference/web-services/c_OutboundRESTMIDServerSupport.md` (2026-09-10); `api-reference/web-services/r_RESTMessageV2MIDServerExample.md` (2026-09-10); AngularJS: https://docs.angularjs.org/api/ng/service/$http, https://docs.angularjs.org/api/ng/service/$q, https://docs.angularjs.org/misc/version-support-status

### ✅ Confirmado / atualizado na documentação oficial
- O padrão "client → servidor ServiceNow → RESTMessageV2 → remoto" é o caminho oficialmente recomendado para dados: *"use your server script to set up the initial state… For subsequent updates, use scripted REST APIs that call script includes… You can also use `server.get` to pass information to the server… along with `input.action` to execute specific parts of the server script"* (general-guidelines).
- API do widget: `this.server.get([Object])` — "Calls the server and sends custom `input`. Returns `Promise`"; `server.update()` posta `this.data` ao server script; `server.refresh()` troca `options` e `data` pela resposta. No server script, `input` é `undefined` até o client chamar `server.update()` (com `server.get(obj)` o `input` carrega o objeto enviado).
- Guideline: `server.update()` devolve o widget **inteiro**; chamadas repetidas com caminhos divergentes prejudicam performance. Evitar widgets com auto-refresh.
- Scripted REST API: **System Web Services > Scripted REST APIs** (role `web_service_admin`); **Default ACLs** aplicam a todos os recursos e podem ser sobrescritos por recurso.
- CORS aplica-se a REST/Scripted REST do lado da instância (regras em **System Web Services > REST > CORS Rules**); não vale para SOAP. A chamada ServiceNow → remoto é server-to-server (não envolve CORS do navegador).
- MID Server opcional: `setMIDServer('nome')` ou campo **Use MID Server** no método HTTP; requer MID ativo; **todas** as chamadas via MID são assíncronas (`executeAsync()` + `waitForResponse(secs)`); OAuth 2.0 e mutual auth **não** são suportados via MID (c_OutboundRESTAuth).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Asynchronous loading" como benefício. Só o lado **client** é assíncrono (promise do `server.get`/`$http`); dentro do server script, `RESTMessageV2.execute()` continua **bloqueando** aquela requisição até o remoto responder (ver d8-02). Via MID Server a chamada é assíncrona, mas exige `waitForResponse` ou processamento posterior.
- Slide: "No worries about CORS". Correto para a chamada ao servidor remoto (feita pelo servidor), mas **não** elimina CORS se o client chamar a instância a partir de **outra origem** (ex.: widget/web component hospedado fora do domínio da instância) — exige regra CORS (Domain com no máximo um `*`; com `Access-Control-Allow-Credentials` o wildcard é proibido).
- Slide cita `$http` como alternativa equivalente a `c.server.get()` para este padrão. A guideline oficial privilegia `server.get` + `input.action` (lógica no server script) ou **Scripted REST**; `$http` para a própria instância (Table API etc.) é permitido, mas é exceção (ver d8-01).
- Slide mostra "Optional MID Server" sem as restrições de autenticação (sem OAuth 2.0/mTLS via MID) nem o fato de ser sempre assíncrono.
- Nenhum erro factual no restante do slide; os exemplos (vulnerabilidades, Google Maps, HR, Expenses) são ilustrativos — não há doc oficial correspondente.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Segurança do proxy: o padrão mantém segredos (Basic/OAuth profile do REST Message) **no servidor**, fora do navegador; ao usar `$http` direto para API externa, qualquer chave vai para o client (inferência a partir de c_OutboundRESTAuth).
  - O server script recebe `input` do client (não confiável): valide `input.action` contra lista fixa, valide/limite parâmetros e **nunca** deixe o client definir endpoint/host do REST Message (risco de SSRF — conhecimento geral de segurança, A CONFIRMAR na doc). `setAllowedRedirectURIs([...])` limita redirects de saída.
  - Controle de acesso do **widget** (Public/Roles; tabela pública com `SPWidgetAccessControl`) e das ACLs do Scripted REST ainda se aplicam: o proxy não substitui autorização (configure-widget-security; REST API ACLs).
  - Observabilidade: **System Logs > Outbound HTTP Requests**; `$sp.log()` grava em `sp_log` (só para `sp_admin`/`admin`); evitar `gs.log` em excesso.
  - Atualização reativa em vez de polling: `spUtil.recordWatch($scope, table, filter, cb)` (com filtro) e `spUtil.update/refresh` reexecutam o server script — usar com moderação.
- **AngularJS 1.x:**
  - Exemplo recomendado (client + server). O formato do objeto retornado por `server.get` (`response.data`) — A CONFIRMAR:
    ```javascript
    // Client Script
    function() {
      var c = this;
      c.loadQuote = function(symbol) {
        c.loading = true;
        return c.server.get({action: 'quote', symbol: symbol})
          .then(function(response) { c.quote = response.data.quote; })
          .catch(function() { c.error = true; })
          .finally(function() { c.loading = false; });
      };
    }
    // Server Script
    (function() {
      if (input && input.action === 'quote') {
        // validar input.symbol; chamar sn_ws.RESTMessageV2 com try/catch (ver d8-02)
        data.quote = {symbol: input.symbol /*, ... */};
      }
    })();
    ```
  - Várias integrações em paralelo: `$q.all({a: c.server.get({action:'a'}), b: c.server.get({action:'b'})})` (rejeita no primeiro erro); primeiro a responder: `$q.race([...])`. Promises de `server.get` são `$q`.
  - Para chamadas `$http` à própria instância não há CORS (mesma origem); o cancelamento (`timeout` com promise `$q.defer()`) evita respostas obsoletas ao digitar (typeahead).
  - Evite `$http.defaults`/interceptors globais para integração específica de um widget (afeta o portal inteiro).
  - AngularJS em EOL desde jan/2022; a doc ServiceNow lida não informa a versão do AngularJS usada pelo Service Portal.

### 🔎 Impacto no code review
- SS: o server script deve ramificar por `input.action` (lista fixa) e validar `input.*` antes de chamar o remoto (Major se parâmetro do client compõe URL/endpoint — risco SSRF/injeção, A CONFIRMAR).
- SS: chamada REST do server script só dentro da ação necessária — não no fluxo de carregamento inicial, para não bloquear a página (Minor/Major; doc: server script roda antes de o widget carregar).
- CS: `server.get` com `.catch`/`.finally` e estado de loading; evitar `server.update()` para operações pontuais (Minor; guideline oficial).
- CS: preferir proxy server-side a `$http` para API externa com credencial/chave (Blocker se segredo exposto no client).
- SS: MID Server em widget → Major (sempre assíncrono; exige espera).
- SS: não devolver o body completo do remoto em `data` (Minor).
- Registrar escolha arquitetural (client direto × proxy) no PR; considerar Scripted REST + Script Include para reuso entre widgets (Info).
