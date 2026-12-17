# Dia 4 · 6.4 User Input - Services

## User Input - Services

## AngularJS Services: $location

- This Service has methods that return information about the location of the current webpage
- Parses the browser URL and makes it available as an object in your Widget
- Changes to the URL are reflected into $location services and changes to $location are reflected into the browser address bar

| | window.location (❌) | $location (✅) |
|---|---|---|
| API | Exposes 'raw' objects that can be directly manipulated | Exposes jQuery-style getters and setters |
| AngularJS integration | None | Full integration with Angular watchers, lifecycle, etc... |
| HTML5 API integration | None | Full support with legacy fallback |

It is important to go into a bit more detail on the AngularJS $location service. While $location makes use of the standard browser window.location, you should always use the $location service in your Widgets rather than the browser default.

## Pontos-chave para code review (pt-BR)

- Em widgets, sempre usar o serviço `$location` do AngularJS em vez de `window.location` diretamente.
- `$location` oferece getters/setters estilo jQuery, integração total com watchers/ciclo de vida do Angular e suporte à HTML5 API com fallback; `window.location` não tem integração com AngularJS.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `api-reference/spUtilAPI.md` (last_updated 2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); AngularJS: https://docs.angularjs.org/guide/$location, https://docs.angularjs.org/api/ng/service/$location, /$window, /$http, /$q, https://docs.angularjs.org/misc/version-support-status (lidos via ngdoc em raw.githubusercontent.com/angular/angular.js/master). A doc ServiceNow Brazil consultada **não menciona `$location`** diretamente.

### ✅ Confirmado / atualizado na documentação oficial
- A tabela do slide reproduz o guia oficial do AngularJS "Comparing `$location` to `window.location`": `window.location` expõe objeto "raw" com propriedades modificáveis; `$location` expõe getters/setters estilo jQuery, integra-se ao ciclo de vida/`$watch` e à HTML5 API (com fallback p/ browsers legados).
- O guia acrescenta uma 5ª linha que o slide omitiu: `$location` é **ciente do docroot/contexto** de onde a app foi carregada (`$location.path()` retorna `/actual/path`; `window.location.pathname` retorna `/docroot/actual/path`).
- `$location` **não** causa recarga de página ao mudar a URL; para recarregar use `$window.location.href`.
- No servidor, a doc ServiceNow documenta `$sp.getParameter(name)` (GlideSPScriptable): valor da query string/post body; retorna `null` se não houver request, JSON request ou widget. Exemplo oficial: `var sys_id = $sp.getParameter("sys_id")`.
- No cliente, `spUtil.getURL()` retorna a URL atual do portal (String) e `spUtil.getHost()` o domínio completo do host.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Nenhuma divergência identificada quanto ao conteúdo do slide (continua válido segundo o guia AngularJS).
- Observação de escopo: o slide chama `$location` de "Service" sem mostrar uso; a doc ServiceNow não traz exemplo de `$location` em widgets, então qualquer padrão específico do Service Portal (ex.: `$location.search().id`) é (conhecimento geral — A CONFIRMAR).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** para ler parâmetros de URL **no servidor**, preferir `$sp.getParameter()`/`input` em vez de ler a URL no cliente e reenviar — evita chamada extra e mantém regra no Server Script.
- **ServiceNow:** guidelines — "use REST calls ou `server.get` para buscar dados": `server.update()` devolve o widget inteiro; para atualizações subsequentes usar Scripted REST APIs que chamam Script Includes (separa lógica de negócio da UI) ou `server.get()` + `input.action`.
- **ServiceNow:** `spUtil.getHeaders()` ("todos os headers a usar em chamadas de API") — relevante ao chamar REST do cliente via `$http`; o uso exato (token/headers) em chamadas Table API/Scripted REST: (conhecimento geral — A CONFIRMAR).
- **AngularJS 1.x — `$location` (API):** getters `absUrl()`, `url()`, `protocol()`, `host()`, `port()`, `path()`, `search()`, `hash()`; setters retornam o próprio `$location` (encadeamento): `$location.path('/x').search({a: 1})`. Mutações são **agrupadas e aplicadas ao `window.location` no `$digest`**, não imediatamente. `$location.replace()` troca a entrada do histórico em vez de criar nova.
```javascript
function($location, $window) {
  var c = this;
  c.page = $location.search().id;            // leitura
  c.goBack = function() { $window.history.back(); };
}
```
- **AngularJS 1.x — modos:** *Hashbang* (default) × *HTML5 mode* (`$locationProvider.html5Mode(true)`, exige `<base>` se `requireBase: true`; `rewriteLinks` controla reescrita de `<a>`). Em widgets do Service Portal não é possível configurar o `$locationProvider` (config do app) — (conhecimento geral — A CONFIRMAR).
- **AngularJS 1.x — `$window`:** referência ao `window` do browser, substituível/mockável em testes; use `$window` em vez de `window` global (mesma lógica de `$location`).
- **AngularJS 1.x — `$http`/`$q`:** `$http` retorna promise `$q`: `$http.get(url, config).then(successCb, errorCb)`; `response` traz `data`, `status`, `headers`, `config`. Padrões: `$q.all([...])` para paralelizar, `$q.resolve(v)`/`$q.when(v)` para valores imediatos, `$q.defer()` para envolver callbacks. Promises `$q` disparam `$digest` automaticamente (não precisa de `$scope.$apply()`); `setTimeout`/jQuery AJAX fora do Angular exigem `$scope.$apply()` (guia `scope`) — prefira `$timeout`/`$http`.
- **AngularJS 1.x — `$timeout`/`$interval`:** (conhecimento geral AngularJS — A CONFIRMAR) substituem `setTimeout`/`setInterval`; cancelar `$interval` em `$scope.$on('$destroy', ...)` para não vazar.
- **AngularJS 1.x — EOL:** suporte oficial encerrado em jan/2022; a doc ServiceNow Brazil não informa a versão do AngularJS do Service Portal. Os métodos `.success()/.error()` do `$http` foram removidos em versões mais novas (≥1.6) — (conhecimento geral AngularJS — A CONFIRMAR); use sempre `.then()`.

### 🔎 Impacto no code review
- **CS · Major:** `window.location`/`document.location` para navegar ou ler URL em client controller → `$location` (ler/alterar URL sem reload) ou `$window.location.href` (reload deliberado); para links, preferir `href` de página do portal.
- **SS · Info:** parâmetros de URL lidos com `$sp.getParameter()` no servidor; validar/sanitizar antes de usar em query (`GlideRecord`), nunca concatenar direto.
- **CS · Minor:** `setTimeout`/`setInterval`/jQuery `$.ajax` alterando `c.*` sem `$apply` → `$timeout`/`$http`/`server.get`.
- **CS · Minor:** muitos `c.server.update()` para buscar dados incrementais → `server.get` + `input.action` ou Scripted REST (guideline oficial).
- **AP · Info:** lógica de navegação/estado compartilhada entre widgets deve ir para Angular Provider (service), não replicada em cada controller.
