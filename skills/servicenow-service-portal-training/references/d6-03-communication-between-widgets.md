# Dia 6 · 10.3 Communication Between Widgets / Event Handling

## 7. Communication Between Widgets

## Communication Between Widgets

- Widgets are separate directives with their own Scope (`$scope`)
  - As such they **cannot directly communicate with one another**
- However, every Widget on a Page shares the same parent Scope (`$rootScope`)
- In AngularJS
  - Widgets on the same Page can communicate by **dispatching Events** to $rootScope
  - Events dispatched to $rootScope **propagate to all child Scopes**, allowing listeners in other Widgets to receive the broadcast message

> 📷 Imagem: ícone decorativo de sinal sem fio (wifi).

All Widgets also have access to the browser URL so it is possible for some basic data transfer between Widgets using AngularJS' $location Service.

Some baseline Widgets display details based on URL parameters, for example the Form Widget uses the **table** and **sys_id** URL parameters from the browser URL.

## Pontos-chave para code review (pt-BR)

- Widgets têm `$scope` próprio e não se comunicam diretamente; a comunicação na mesma página é feita despachando eventos no `$rootScope`, que se propagam a todos os scopes filhos.
- Também é possível uma transferência básica de dados entre widgets via URL do navegador, usando o serviço `$location` do AngularJS (ex.: o widget Form usa os parâmetros de URL `table` e `sys_id`).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (last_updated 2026-09-10); `.../angular-providers.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `.../c_NestedWidgets.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10). AngularJS: https://docs.angularjs.org/api/ng/type/$rootScope.Scope (`src/ng/rootScope.js`), https://docs.angularjs.org/guide/scope (`docs/content/guide/scope.ngdoc`), https://docs.angularjs.org/api/ng/service/$location (`src/ng/location.js`), https://github.com/angular/angular.js/blob/master/CHANGELOG.md (EOL).

### ✅ Confirmado / atualizado na documentação oficial
- Todos os scopes de uma aplicação AngularJS descendem de **um único `$rootScope`** (guide/scope), o que torna `$rootScope` o ponto comum de eventos entre widgets — premissa do slide válida.
- ServiceNow lista **três mecanismos oficiais** de compartilhamento entre widgets (general-guidelines / angular-providers / widget-dev-guide):
  1. **Angular Provider (service/factory)** para "share data between widgets", "keep widgets synchronized when changing records or filters" e "maintain and persist state" sem novas chamadas ao servidor;
  2. **Publish/subscribe service** para eventos (em vez de `$broadcast`);
  3. **Directive** para compartilhar scope/comportamento/UI leve em vez de embutir um widget complexo.
- **Embedded widgets** (c_NestedWidgets): pai→filho por `options` — `<widget id="widget-cool-clock" options='data.clockOptions'>` — ou por client com `spUtil.get(widgetId, data).then(...)` + `<sp-widget widget="c.myWidget">`. Ao embutir pelo servidor, **todos os scripts do widget são retornados** — por isso a doc diz para usar **directive** quando só se precisa de uma parte.
- **Sincronização por dados:** `spUtil.recordWatch($scope, table, filter, callback)` ("respond to table updates in real-time"); exige injetar `$scope`; use filtro (general-guidelines: *unfiltered record watchers* prejudicam performance).
- **URL:** server script lê com `$sp.getParameter(name)` (query string ou post body; retorna `Object`/`null`); client obtém dados de URL via `spUtil.getURL()` ("Return the current service portal URL information") — spUtilAPI/GlideSPScriptable.
- **`spContextManager`** (client): "Makes data from a Service Portal widget available to other applications and services in a Service Portal page", ex.: passar dados do widget ao **Agent Chat** (widget-api-reference). Classes client oficiais: spAriaUtil, spContextManager, spUtil, spModal.
- `$location` (AngularJS): `$location.search()` lê/escreve parâmetros; mudanças disparam `$locationChangeStart` (cancelável via `preventDefault`) e `$locationChangeSuccess`, ambos **`$broadcast` em `$rootScope`**.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Events dispatched to $rootScope propagate to all child Scopes". Só vale para **`$rootScope.$broadcast`**; `$rootScope.$emit` não desce (só alcança listeners do próprio `$rootScope`) e `$scope.$emit` só sobe. A doc ServiceNow atual **desencoraja** `$broadcast` e recomenda pub/sub/Angular Provider como padrão de comunicação (general-guidelines).
- Slide: "widgets cannot directly communicate; each is a directive with its own `$scope`". Os docs Brazil lidos não detalham o modelo de scope do widget (A CONFIRMAR); porém a doc confirma que widgets **podem** compartilhar estado direto via **Angular Provider singleton** — o slide não apresenta essa opção.
- Slide sugere `$location` como transferência de dados. O Service Portal usa `?id=<page>&…` e a doc do portal expõe `$sp.getParameter`/`spUtil.getURL()` como APIs oficiais; o comportamento do `$location` em SP (hashbang/HTML5 mode, navegação entre páginas) **não é descrito** nos docs lidos (A CONFIRMAR). Preferir as APIs `$sp`/`spUtil`.
- O uso de `table`/`sys_id` pelo widget Form como parâmetros de URL é do baseline, **não descrito** nos docs lidos (A CONFIRMAR).
- AngularJS EOL desde **01/01/2022** (CHANGELOG); os docs Brazil lidos não afirmam a versão usada pelo SP (ver d6-01).
- Inconsistência **na própria doc** de `spUtil.recordWatch`: o exemplo principal usa callback `function(response)` com `response.data`, e o exemplo de `spUtil.update` usa `function(event, data)` com `data.changes`. Testar a assinatura na instância antes de padronizar (A CONFIRMAR).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `server.get()`, `server.update()` e `server.refresh()` retornam **Promise** (widget-api-reference); ao receber um evento, use `server.get({action: '...'})` + `input.action` no server script em vez de `server.update()` (que devolve o widget inteiro) — general-guidelines.
- **ServiceNow:** para dados persistidos/entre sessões/usuários, prefira REST (scripted REST API que chama script includes) em vez de `server.update()` repetido (general-guidelines).
- **ServiceNow:** o `recordWatch` do exemplo oficial só chama `spUtil.update($scope)` se `data.changes.includes("state")` — padrão para evitar refresh desnecessário.
- **AngularJS 1.x – serviço singleton (shared state):**
```javascript
// Angular Provider (Factory) "cartState"
function cartState() {
  var state = { count: 0 };
  return { state: state, add: function() { state.count++; } };
}
// Widget A:  function(cartState) { this.add = cartState.add; }
// Widget B:  function(cartState) { this.cart = cartState.state; }   // HTML: {{c.cart.count}}
```
  Mantenha o estado num **objeto** (referência estável); reatribuir a propriedade primitiva em outra cópia quebra a ligação. Services/factories são singletons por injetor (conhecimento geral AngularJS — A CONFIRMAR na doc `guide/providers`).
- **AngularJS 1.x – `$watch` em estado compartilhado:** observe a propriedade do serviço, não o scope do outro widget — `$scope.$watch(function() { return cartState.state.count; }, fn)`; prefira `$watch` por referência/`$watchGroup` e evite `$watch(..., true)` em objetos grandes (custo de cópia e comparação a cada digest — guide/scope). Desregistre/limpe com `$destroy`.
- **AngularJS 1.x – herança de scope:** child scopes herdam prototipicamente do pai (guide/scope); `ng-model` ligado a um primitivo herdado cria uma cópia no scope filho — use objeto/`controllerAs` (`c.prop`), como o SP faz (conhecimento geral AngularJS — A CONFIRMAR).
- **AngularJS 1.x – `$q`:** `$q.all([...])` agrega promises (ex.: vários `c.server.get()`); trate respostas tardias se o scope foi destruído (`$scope.$$destroyed` é privado — use uma flag própria setada em `$destroy`) (conhecimento geral AngularJS — A CONFIRMAR; doc do `$q` apontada em widget-api-reference: https://docs.angularjs.org/api/ng/service/$q).

### 🔎 Impacto no code review
- **CS:** comunicação entre widgets → avaliar Angular Provider singleton (estado) ou pub/sub (eventos) antes de aceitar `$rootScope.$broadcast` (Minor; general-guidelines).
- **CS/AP:** todo listener/subscriber/`$watch`/`$interval` criado deve ser desregistrado em `$scope.$on('$destroy', …)` (Major para `$rootScope.$on` sem desregistro; AngularJS retorna a função de desregistro).
- **SS:** parâmetros de URL lidos por `$sp.getParameter()` (ex.: `table`, `sys_id`) são entrada do usuário — validar e usar `GlideRecordSecure`/ACL; widget público: `SPWidgetAccessControl` (ver d5-03/d5-04).
- **H/LF:** para reuso leve entre widgets, preferir directive a embutir widget complexo (Info); `recordWatch` sempre com filtro e callback que decide quando chamar `spUtil.update` (Minor).
