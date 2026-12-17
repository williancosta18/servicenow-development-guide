# Dia 6 · 10.1 AngularJS Service: $rootScope

## AngularJS Service: $rootScope

> 📷 Imagem: diagrama com `$rootScope` no topo e três widgets (ícones de janela com `{}`):
> - `$rootScope.$broadcast` — seta descendente de `$rootScope` ("Event, data")
> - `$scope.$emit` — seta ascendente para `$rootScope` ("Event, data")
> - `$scope.$on` — seta descendente de `$rootScope` ("Event, data")

**$broadcast** – sends an event **downward** to all of its **child** scopes notifying the registered listeners. Cannot be cancelled.

**$emit** – sends an event **upwards** to all of its **parent** scopes notifying the registered listeners.

**$on** – listens for events.

Baseline example:

- **SC Catalog Item** Widget: uses $emit to send the "sp.update.breadcrumbs" event to $rootScope.
- **Breadcrumb** Widget: listens for the "sp.update.breadcrumbs" event.

Visit docs.angularjs.org/api/ng/type/$rootScope.Scope if you are interested in learning about more $rootScope methods.

## Pontos-chave para code review (pt-BR)

- `$broadcast` envia o evento para baixo (scopes filhos) e não pode ser cancelado; `$emit` envia para cima (scopes pais); `$on` registra o listener do evento.
- Exemplo baseline: o widget SC Catalog Item usa `$emit` para enviar "sp.update.breadcrumbs" ao `$rootScope`, e o widget Breadcrumb escuta esse evento.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (last_updated 2026-09-10); `.../angular-providers.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `.../breadcrumbs-widget.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10). AngularJS: https://docs.angularjs.org/api/ng/type/$rootScope.Scope (ngdoc de `src/ng/rootScope.js`), https://docs.angularjs.org/guide/scope (`docs/content/guide/scope.ngdoc`), https://github.com/angular/angular.js/blob/master/CHANGELOG.md (EOL).

### ✅ Confirmado / atualizado na documentação oficial
- **AngularJS `$broadcast`**: despacha o evento *para baixo* a todos os scopes filhos (e seus filhos) notificando os listeners; "The event cannot be canceled". Os listeners do **próprio** scope em que foi chamado também são notificados.
- **AngularJS `$emit`**: despacha *para cima* a partir do scope de origem até o root; notifica o próprio scope e os ancestrais; **pode ser cancelado** pelos listeners (`event.stopPropagation()`).
- **`$on(name, listener)`** retorna uma **função de desregistro**. O listener recebe `function(event, args...)`; `event` tem `name`, `targetScope`, `currentScope` (vira `null` depois da propagação), `preventDefault()`, `defaultPrevented` e `stopPropagation()` **somente em eventos `$emit`**.
- Exceções dentro de listeners são encaminhadas ao `$exceptionHandler` (não interrompem os demais listeners).
- Há **um único root scope** por aplicação; scopes filhos herdam *prototipicamente* do pai e formam uma árvore paralela ao DOM (guide/scope). Scopes isolados (`scope: {}` em diretiva) **não** herdam, mas continuam recebendo `$broadcast`/propagando `$emit` pela árvore.
- ServiceNow (general-guidelines): **"Handle events with a publish/subscribe service"** — "Avoid using `$broadcast` in the DOM"; ele "dispatches the event name to all child scopes … can be an expensive call that requires the use of the `$rootScope` global object". Alternativa: serviço pub/sub com callbacks, que cria relação clara entre widgets.
- ServiceNow (general-guidelines + angular-providers): usar **Angular Provider (service/factory)** para compartilhar dados e persistir estado entre widgets, "keep widgets in sync when changing records or filters".
- `spUtil.setBreadCrumb(Object $scope, Array breadcrumbs)` — "Updates the header breadcrumbs" (spUtilAPI). Para personalizar o caminho do breadcrumb a doc remete ao KB0719179 (breadcrumbs-widget).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "$on – listens for events" e o diagrama sugere que um `$scope.$emit` num widget chega a outros widgets. **Não chega**: `$emit` só sobe pela cadeia de ancestrais (`$scope` → … → `$rootScope`); widgets irmãos só recebem se o listener estiver no `$rootScope` (`$rootScope.$on`) — exatamente o que o Breadcrumbs faz. `$rootScope.$emit` só alcança listeners do `$rootScope`.
- Slide trata `$broadcast`/`$emit` como padrão recomendado de comunicação; a doc oficial atual **recomenda evitar `$broadcast`** em favor de serviço pub/sub (general-guidelines). Os widgets baseline usam eventos, mas isso não é o padrão a replicar.
- O slide não menciona `stopPropagation`/`preventDefault`/`targetScope`; também não diferencia que `$broadcast` não é cancelável (apenas "Cannot be cancelled" no texto, sem consequência prática).
- AngularJS chegou ao **fim de vida (EOL) em 01/01/2022** ("AngularJS support has officially ended as of January 2022", CHANGELOG). Os docs Brazil lidos **não declaram a versão do AngularJS** usada pelo Service Portal (apenas referenciam docs.angularjs.org/guide/providers e /api/ng/service/$q); o "1.5" do treinamento permanece **A CONFIRMAR** (ex.: `angular.version.full` no console do portal).
- A doc de `spUtil.setBreadCrumb` descreve `breadcrumbs` como "Conditions used to create the breadcrumb filter" — texto aparentemente incorreto na doc; trate como array de itens de breadcrumb (formato `{label, url}` visto no baseline do d6-02 — A CONFIRMAR).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `spUtil.setBreadCrumb($scope, breadcrumbs)` é a API oficial para atualizar breadcrumbs; se internamente dispara `sp.update.breadcrumbs`, a doc não diz (conhecimento geral — A CONFIRMAR). Prefira-a a `$emit` manual.
- **ServiceNow:** `spUtil.recordWatch($scope, table, filter, callback)` é o canal oficial para sincronizar widgets por mudança de dados; exige injetar `$scope` e usar filtro para reduzir chamadas (general-guidelines/spUtilAPI).
- **AngularJS 1.x – ciclo de vida:** `scope.$destroy()` faz `$broadcast('$destroy')` antes de destruir; "it is the responsibility of the child scope creator" destruir scopes para liberar memória (guide/scope). Listeners em `$rootScope` **não** somem sozinhos com o scope do widget:
```javascript
var off = $rootScope.$on('evt', handler);
$scope.$on('$destroy', off);      // desregistra
```
- **AngularJS 1.x – `$watch` e custo:** três estratégias — por referência (`$watch(exp, fn)`, mais barata), por conteúdo de coleção (`$watchCollection`, shallow, copia o conteúdo) e por valor (`$watch(exp, fn, true)`, a mais cara: percorre e copia a estrutura inteira a cada digest). `$watchGroup([a,b], fn)` observa vários itens com um listener. `$watch*` também retornam função de desregistro. O digest repete até estabilizar e lança erro após **10 iterações** (`Maximum iteration limit exceeded`).
- **AngularJS 1.x – `$$`:** propriedades `$$…` (`$$listeners`, `$$watchers`, `$$childHead`) são privadas; não ler/escrever em código de widget.
- **AngularJS 1.x – `$timeout`/`$interval`:** `$timeout(fn, delay, invokeApply)` roda dentro de `$apply` (padrão) e devolve promise cancelável por `$timeout.cancel(p)`; `$interval` **não** é destruído automaticamente com o scope — cancele em `$destroy`.
- **AngularJS 1.x – pub/sub (exemplo mínimo; Angular Provider tipo Factory/Service):**
```javascript
function eventBus() {
  var subs = {};
  return {
    subscribe: function(evt, fn) {
      (subs[evt] = subs[evt] || []).push(fn);
      return function() { subs[evt] = subs[evt].filter(function(f) { return f !== fn; }); };
    },
    publish: function(evt, data) { (subs[evt] || []).slice().forEach(function(f) { f(data); }); }
  };
}
```

### 🔎 Impacto no code review
- **CS:** `$rootScope.$on(...)` sem guardar o retorno e chamar em `$scope.$on('$destroy', ...)` → leak/handler duplicado ao navegar (Major — a função de desregistro é o único meio de remoção).
- **CS:** `$rootScope.$broadcast` para comunicação entre widgets → sugerir Angular Provider com pub/sub ou `recordWatch` (Minor; sustentado por general-guidelines, que usa "Avoid").
- **CS:** `$emit` esperando que widgets irmãos recebam via `$scope.$on` → bug; listener deve estar no `$rootScope` (Major).
- **CS:** `$watch(..., true)` em objetos grandes, `$interval` sem cancelamento, `$timeout` sem `cancel` em `$destroy` → Minor/Major conforme escopo; remover providers não usados do `function(...)` do client (general-guidelines).
- **CS/AP:** quando o objetivo é só atualizar breadcrumbs, preferir `spUtil.setBreadCrumb`.
