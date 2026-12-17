# Dia 6 · 10.2 $scope.broadcast() vs. $scope.emit()

## $scope.broadcast() vs. $scope.emit()

- The **$broadcast()** method sends an event **downward** to its **child** scopes notifying registered listeners
- The **$emit()** method sends an event **upwards** to its **parent** scopes notifying registered listeners

> 📷 Imagem: árvore de scopes com `$rootScope` (hexágono) no topo e vários `$scope`. Setas `$broadcast` (roxas) partem de um `$scope` pai para seus `$scope` filhos (descendo até o nível mais baixo); setas `$emit` (vermelhas) partem de um `$scope` no nível mais baixo, sobem pelos `$scope` pais e chegam até `$rootScope`.

## Examples

### Listening

> 📷 Imagem: Widget Editor, widget "breadcrumbs", aba Client Script, com seta vermelha apontando para a linha `$rootScope.$on(...)`.

```javascript
function($scope, $rootScope, spUtil) {
  var c = this;
  c.expanded = !spUtil.isMobile();
  c.expand = function() {
    c.expanded = true;
  };

  var deregister = $rootScope.$on("sp.update.breadcrumbs", function(e, list) {
    c.breadcrumbs = list;
  });

  $scope.$on('$destroy', function(){
    deregister();
  });

}
```

### Transmitting

> 📷 Imagem: Widget Editor, widget "KB Article Page", aba Client Script, com seta vermelha apontando para `$rootScope.$broadcast(...)`.

```javascript
function ($scope, spUtil, $sce, $rootScope, $timeout) {
  spUtil.setSearchPage('kb');
  $scope.data.text = $sce.trustAsHtml($scope.data.text);
  $timeout(function() {
    $rootScope.$broadcast('sp.update.breadcrumbs', $scope.data.breadcrumbs);
  });
}
```

> 📷 Imagem: Widget Editor, widget "SC Order Guide", aba Client Script (linhas 65–80), com seta vermelha apontando para `$scope.$emit(...)`.

```javascript
// Breadcrumbs
if ($scope.data.sc_cat_item) {
  $scope.data.categories.unshift({label: $scope.data.sc_catalog || $scope.page.title, url: /* [ilegível] */
  $scope.data.categories.push({label: $scope.data.sc_cat_item.name, url: '#'});

  $timeout(function() {
    $scope.$emit('sp.update.breadcrumbs', $scope.data.categories);
  });
  spUtil.setSearchPage('sc');
} else {
  var notFoundBC = [{label: $scope.page.title, url: '?id=' + $scope.data.sc_catalog_page}];
  $timeout(function() {
    $scope.$emit('sp.update.breadcrumbs', notFoundBC);
  });
  spUtil.setSearchPage('sc');
}
```

Built-in functionality exists baseline that allows you to overwrite Portal breadcrumbs. Notice the **breadcrumbs** Widget is always listening for the **sp.update.breadcrumbs** event with the statement. If it hears it, the callback function executes.

```javascript
var deregister = $rootscope.$on("sp.update.breadcrumbs", function(e, list) {
  c.breadcrumbs = list;
});
```

Note that if $rootScope.$on is used, it will need to be "destroyed" or it will continue to listen even when a user navigates away from the page and the widget isn't there anymore.

In this example, the **KB Article Page** Widget transmits the event using the $broadcast() method. And the **SC Order Guide** Widget transmits the event using the $emit method.

## Pontos-chave para code review (pt-BR)

- `$broadcast()` envia o evento para baixo (scopes filhos); `$emit()` envia para cima (scopes pais); ambos notificam os listeners registrados.
- Quem usa `$rootScope.$on` deve "destruir" o listener (guardar o retorno em `deregister` e chamá-lo em `$scope.$on('$destroy', ...)`); caso contrário, ele continua escutando após o usuário sair da página e o widget deixar de existir.
- Exemplo baseline: o widget breadcrumbs escuta o evento `sp.update.breadcrumbs`; KB Article Page o transmite com `$rootScope.$broadcast` e SC Order Guide com `$scope.$emit`, ambos dentro de `$timeout`.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (last_updated 2026-09-10); `.../angular-providers.md` (2026-09-10); `.../breadcrumbs-widget.md` (2026-09-10); `.../knowledge-breadcrumbs.md` (2026-09-10); `.../kb-article-page-widget.md` (2026-09-10); `.../sc-order-guide-widget.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10). AngularJS: https://docs.angularjs.org/api/ng/type/$rootScope.Scope (`src/ng/rootScope.js`), https://docs.angularjs.org/api/ng/service/$timeout (`src/ng/timeout.js`), https://docs.angularjs.org/api/ng/service/$interval (`src/ng/interval.js`), https://docs.angularjs.org/guide/scope (`docs/content/guide/scope.ngdoc`).

### ✅ Confirmado / atualizado na documentação oficial
- Direções de propagação confirmadas (AngularJS): `$broadcast` desce a todos os scopes descendentes e **não pode ser cancelado**; `$emit` sobe até o root e **pode ser parado** com `event.stopPropagation()`. Ambos retornam o objeto `event` e aceitam `...args` extras (`$emit(name, args…)`).
- `$on` devolve a função de desregistro; o padrão `var deregister = $rootScope.$on(...)` + `$scope.$on('$destroy', deregister)` do slide está correto (AngularJS). O evento `$destroy` é transmitido (`$broadcast('$destroy')`) no scope **antes** de ele ser destruído, para limpeza.
- ServiceNow desencoraja `$broadcast` ("expensive call that requires the use of the `$rootScope`") e recomenda **serviço pub/sub** (Angular Provider) para eventos entre widgets (general-guidelines). Angular Providers: tipo **Directive, Factory ou Service**; a doc sugere preferir *Service* a *Factory* para facilitar migração a ECMAScript 6+ (angular-providers).
- `spUtil.setSearchPage(String)` ("Updates the search page") e `spUtil.setBreadCrumb($scope, breadcrumbs)` ("Updates the header breadcrumbs") existem na API client oficial (spUtilAPI), usadas nos exemplos do slide (`spUtil.setSearchPage('kb'|'sc')`).
- O widget **Breadcrumbs** baseline não tem instance options e pode ser customizado — a doc remete ao **KB0719179** (breadcrumbs-widget). Existe também o widget **Knowledge Breadcrumbs** (Show Search Box + opções de AI Search) para o contexto de KB (knowledge-breadcrumbs).
- `$timeout(fn, delay, invokeApply)`: wrapper de `setTimeout`; devolve **promise**; por padrão executa `fn` dentro de `$apply` (digest); `invokeApply=false` pula o dirty-checking; cancelável com `$timeout.cancel(promise)`.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Snippet do slide (explicação final): `$rootscope.$on(...)` com **`s` minúsculo** — JavaScript é case-sensitive; o correto é `$rootScope` (o código real do widget, mais acima, está certo). Erro de transcrição/slide, não copiar.
- Título do slide "`$scope.broadcast()` vs. `$scope.emit()`": os métodos reais são **`$broadcast`/`$emit`** (com `$`), e `$broadcast` num `$scope` só atinge **descendentes** desse scope, não os widgets irmãos (ex.: `$scope.$broadcast` dentro de um widget **não** chega ao Breadcrumbs). Só `$rootScope.$broadcast` alcança todos os widgets da página.
- "Built-in functionality exists… widget is always listening": a doc oficial não descreve o evento `sp.update.breadcrumbs` nem sua assinatura; trate-o como detalhe de implementação baseline sujeito a mudança entre releases (conhecimento do treinamento — A CONFIRMAR). A API oficial documentada é `spUtil.setBreadCrumb`.
- O SC Order Guide documentado hoje é o **`widget-sc-order-guide-v2`**; o código do slide (`$scope.data.sc_cat_item`, `$emit`) pode ser de versão anterior — verificar no widget atual antes de copiar (A CONFIRMAR).
- A justificativa do `$timeout` no slide não é dada; não vem dos docs lidos (ver Complementos).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** exemplo de pub/sub com Angular Provider (tipo Factory — registrar em *Widget Angular Provider* e associar ao widget pela related list **Angular Providers**; injetar o nome no `function(...)` do client):
```javascript
function eventBus() {
  var subs = {};
  return {
    subscribe: function(evt, fn) {
      (subs[evt] = subs[evt] || []).push(fn);
      return function unsubscribe() { subs[evt] = subs[evt].filter(function(f) { return f !== fn; }); };
    },
    publish: function(evt, data) { (subs[evt] || []).slice().forEach(function(f) { f(data); }); }
  };
}
// widget client
function($scope, eventBus) {
  var c = this;
  var off = eventBus.subscribe('crumbs', function(list) { c.breadcrumbs = list; });
  $scope.$on('$destroy', off);
}
```
  Remova providers não usados do `function(...)` do client e da related list (general-guidelines/angular-providers).
- **ServiceNow:** `server.update()`/`spUtil.update()`/`server.refresh()`/`spUtil.refresh()` devolvem o widget inteiro do servidor; evitar em eventos frequentes (general-guidelines). Em respostas a eventos, atualize só estado local.
- **AngularJS 1.x – `$timeout(fn)` em handlers de evento:** adia a emissão para o próximo ciclo do event loop, depois do `$apply`/render atual, e dispara um digest ao final (comportamento do `$timeout`). Uso típico no slide: garantir que listeners registrados na mesma passada já existam quando o evento sai (motivo exato no baseline: conhecimento geral — A CONFIRMAR).
- **AngularJS 1.x – callbacks fora do Angular:** handlers chamados por código fora do ciclo (ex.: `setTimeout`, libs de terceiros) precisam entrar no contexto Angular via `$scope.$apply`/`$timeout` (guide/scope: "Only model modifications which execute inside the `$apply` method will be properly accounted for"); `$scope.$applyAsync(fn)` também existe (conhecimento geral AngularJS — A CONFIRMAR).
- **AngularJS 1.x – `$interval`:** "must be explicitly destroyed" — não é cancelado ao destruir scope/elemento; use `$scope.$on('$destroy', function() { $interval.cancel(p); })`. Para `$timeout` pendente, `$timeout.cancel(p)` no `$destroy`.
- **AngularJS 1.x – evento `event.targetScope` / `currentScope`:** em um listener, `targetScope` = quem emitiu; `currentScope` = quem processa agora (útil para ignorar eventos do próprio emissor: `if (e.targetScope === $scope) return;`).
- **AngularJS 1.x – nomes de eventos:** use namespace (`sp.update.breadcrumbs`, `app.cart.changed`) e payload imutável/pequeno; eventos nativos do AngularJS usam prefixo `$` (`$destroy`, `$locationChangeSuccess`) — não reutilize.

### 🔎 Impacto no code review
- **CS:** `$rootScope.$on` exige `$scope.$on('$destroy', deregister)`; verificar nome `$rootScope` (case) e injeção de `$rootScope` no `function(...)` (Major se faltar o desregistro).
- **CS:** novo código de comunicação entre widgets → Angular Provider pub/sub (Minor, "avoid `$broadcast`" da doc); breadcrumbs → `spUtil.setBreadCrumb`.
- **CS:** `$emit` vs `$broadcast` — validar que o listener está no `$rootScope` quando o emissor é `$scope.$emit`.
- **CS:** `$interval`/`$timeout` criados no controller devem ser cancelados em `$destroy` (Minor/Major conforme impacto).
- **AP:** providers/serviços compartilhados não devem guardar referência a `$scope` de widget (leak) — desinscrever no `$destroy` (conhecimento geral AngularJS — A CONFIRMAR).
