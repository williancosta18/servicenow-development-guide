# Dia 9 · Complementos de AngularJS 1.x para revisores de widgets

Guia de consulta com os fundamentos de AngularJS que o treinamento (d1–d8) **não cobre**, orientado a **code review** de widgets do Service Portal. Termos técnicos e código em inglês; texto em pt-BR.

**Convenções**
- `[SN:x]` = doc ServiceNow (release **brazil**), caminho e `last_updated` na seção *Fontes*. `[NG:x]` = doc/código oficial do AngularJS (branch master, série 1.8), URL na seção *Fontes*.
- `(A CONFIRMAR)` = não encontrado na doc lida; validar na instância/projeto antes de afirmar em um review.
- Severidade usa a escala do orquestrador: 🔴 Blocker · 🟠 Major · 🟡 Minor · 🔵 Info.
- Código em ES5 (convenção dos widgets do treinamento). Sobre ES6+ no client, ver §8.

---

## 1. Status do AngularJS, versão no SP e alternativas

### 1.1 Fim de vida
| Fato | Fonte |
|---|---|
| "AngularJS support has officially ended as of January 2022." O código segue acessível (GitHub arquivado, npm, release archive); o site de docs permanece. | `[NG:version-support-status]` |
| A página aponta suporte estendido de terceiros (ex.: HeroDevs "NES"). Não há patches oficiais novos. | `[NG:version-support-status]` |
| O dia exato (01/01/2022) **não consta** na página lida — só "January 2022". | (A CONFIRMAR dia exato em `https://goo.gle/angularjs-end-of-life`) |
| Última série no repositório: `branchVersion ^1.8.0` (1.8.x). | `[NG:package.json]` |

### 1.2 Implicações para o review
- **Segurança:** o guia oficial manda "usar o AngularJS mais recente possível" e acompanhar o CHANGELOG para patches `[NG:security]`. Sem suporte, vulnerabilidades novas não têm correção upstream → o risco recai sobre **não introduzir** superfícies de XSS (ver §7) e **não carregar libs/módulos AngularJS de terceiros** sem necessidade (D1/D6).
- **Expression injection:** se um atacante controla templates/expressões, há XSS **em qualquer versão**; o sandbox foi removido na 1.6 `[NG:security]`.
- **Longo prazo:** código novo deve ser **mínimo e isolado** (providers/serviços pequenos, pouca dependência de internals do AngularJS) para facilitar migração futura.

### 1.3 Qual versão o Service Portal usa?
- **A doc oficial não informa; verificar na instância (`angular.version` no console).** Nenhum dos docs lidos cita versão do AngularJS. (A CONFIRMAR)
- Efeito prático: vários comportamentos mudam por versão (ver tabela abaixo). Ao revisar, **não assuma** a 1.8; valide a versão antes de apontar achado dependente dela.

| Comportamento | Onde importa | Observação |
|---|---|---|
| `$http().success/.error` removidos (1.6) | `CS8` | usar `.then(ok, fail)` — funciona em todas as versões `[NG:migration]` |
| Bindings não pré-atribuídos no construtor do controller (1.6; `preAssignBindingsEnabled` removido) | directives/components | usar `$onInit` `[NG:migration]` |
| "Possibly unhandled rejection" em `$q` (1.6; `errorOnUnhandledRejections`) | promises | sempre tratar rejeição `[NG:q.js]` |
| `ng-model-options` só herda com `"$inherit"` (na master) | forms | versão do SP: (A CONFIRMAR) `[NG:ngModelOptions.js]` |
| `trustedResourceUrlList` / `bannedResourceUrlList` (nome atual; antes `resourceUrlWhitelist/Blacklist`) | `$sce` | (A CONFIRMAR) nome na versão do SP `[NG:sce.js]` |
| `.component()` e bindings `<` (1.5+) | components | (A CONFIRMAR) se a versão do SP ≥ 1.5 `[NG:component]` |

### 1.4 O que a doc ServiceNow diz sobre o AngularJS e o futuro
- Widgets são desenvolvidos "using AngularJS, Bootstrap, and the ServiceNow API"; o dev precisa de experiência em AngularJS `[SN:dev-guide]`.
- Do ponto de vista do AngularJS, widgets são "essentially a superset of an Angular directive" `[SN:what-to-know]`; o framework é composto de "APIs, Angular services, directives, and tools" `[SN:core]`.
- **Embeddables**: componentes do **UI Builder** embutíveis em páginas do Service Portal, "without requiring an AngularJS rebuild"; widgets chamam o serviço AngularJS `spEmbeddables` `[SN:embeddables]`. É a única alternativa moderna que a doc lida cita **dentro** do SP.
- A doc lida **não** declara EOL/depreciação do Service Portal nem a versão do AngularJS. (A CONFIRMAR roadmap com o time ServiceNow/Now Support.)
- Bootstrap do portal: 3.3.6 por padrão `[SN:css]` (coerente com H10).

---

## 2. Fundamentos que o treinamento não traz

### 2.1 Scope e herança prototípica (regra do ponto)
Scopes filhos herdam **prototipicamente** do pai `[NG:scope]`. Leitura sobe a cadeia; **escrita de primitivo cria cópia no filho**.

Criam scope filho: `ng-repeat`, `ng-if`, `ng-switch`, `ng-include`, `ng-controller`; diretivas com `scope: true`. Diretivas com `scope: {...}` criam scope **isolado** (sem herança) `[NG:directive]`.

```html
<!-- ERRADO: primitivo; o ng-if cria scope filho e "query" fica lá -->
<div ng-if="c.showFilter"><input ng-model="query"></div>
<p>{{query}}</p> <!-- continua vazio -->

<!-- CERTO: sempre "ponto" (objeto do controllerAs) -->
<div ng-if="c.showFilter"><input ng-model="c.ui.query"></div>
<p>{{c.ui.query}}</p>
```
No SP o `c` (controllerAs) já impõe a regra do ponto — por isso `H1`/`CS2` exigem `c.data.x` e proíbem `$scope.x`.

### 2.2 Digest cycle
- `$digest` percorre **todos** os watchers do scope e filhos, repetindo até estabilizar (**TTL = 10** iterações; excedeu → erro `infdig`) `[NG:rootScope.js]`.
- `$apply(fn)` executa `fn` e dispara `$digest` **a partir do `$rootScope`**; é o que `ng-click`, `$http`, `$timeout` fazem por baixo `[NG:scope]`.
- Código que muda o model **fora** do AngularJS (jQuery, `setTimeout`, `addEventListener`, callbacks de plugin) precisa avisar o ciclo.

| API | Uso | Revisão |
|---|---|---|
| `$scope.$apply(fn)` | Entra no ciclo agora; lança `inprog` se já houver `$digest`/`$apply` em andamento `[NG:rootScope.js]` | 🟡/🟠 só em callbacks **fora** do Angular; nunca dentro de handler Angular |
| `$scope.$digest()` | Digest só deste scope + filhos | evitar (deixa outros scopes desatualizados) |
| `$scope.$evalAsync(fn)` | Agenda `fn` para o digest corrente ou agenda um novo se não houver | **preferido** para "garantir digest" sem risco de `inprog` |
| `$scope.$applyAsync(fn)` | Agrupa vários `$apply` em um só digest (útil em rajadas de eventos) | bom p/ eventos de alta frequência |
| `$timeout(fn)` | `setTimeout` + `$apply`; `$timeout(fn, 0, false)` pula o digest `[NG:timeout.js]` | alternativa comum; limpar (§6) |
| `$rootScope.$$phase` | Flag **privada** (prefixo `$$`) usada para "if (!$$phase) $apply()" | 🟡 anti-padrão: indica que o dev não sabe em que contexto roda; usar `$evalAsync`/`$timeout` |

```js
// callback de plugin externo (fora do digest)
plugin.on('change', function (val) {
  $scope.$evalAsync(function () { c.ui.value = val; });
});
```
> Nota sobre o treinamento (d3-02, d4-01): "chamar `$apply()` na link function" é só **parte** da verdade. O ciclo precisa ser avisado quando a mudança vem de **evento DOM/lib externa**; em handlers `ng-*` e promises do Angular isso já é automático. Se o código da link function roda dentro de um digest no SP (A CONFIRMAR), `$apply` direto lançaria `inprog` — por isso `$evalAsync`.

### 2.3 Watchers: `$watch`, `$watchGroup`, `$watchCollection`
| API | Compara | Custo |
|---|---|---|
| `$watch(exp, fn)` | referência (`===`) | baixo |
| `$watch(exp, fn, true)` | **deep** (`angular.equals` + `angular.copy` a cada digest) | alto em objetos grandes |
| `$watchCollection(exp, fn)` | 1º nível de array/objeto (itens adicionados/removidos/trocados) | médio |
| `$watchGroup([e1,e2], fn)` | várias expressões, **um** callback por digest | menor que N `$watch` com callback repetido |

```js
var off = $scope.$watch('c.data.filter', function (n, o) {
  if (n === o) { return; }          // chamada inicial
  c.reload();
});
// watchers do próprio $scope morrem com o scope; de $rootScope NÃO:
$scope.$on('$destroy', off);
```
Revisão: `$watch` para reagir a ação do usuário → prefira `ng-change`/handler explícito (`CS5`, `CS11`). Expressão de `$watch` vinda de entrada do usuário = XSS `[NG:security]`.

### 2.4 Data binding, interpolation e one-time
- Expressões AngularJS são "forgiving" (`undefined`/`null` não lançam) e **não** são JavaScript completo (sem `if/for/throw`, sem `new`, sem RegExp literal) `[NG:expression]`.
- `{{ }}` e `ng-bind` criam watcher por binding. `{{x}}` em texto inicial pode "piscar"; `ng-bind`/`ng-cloak` evitam `[NG:interpolation]`.
- **One-time `::`**: o watcher é removido quando o valor estabiliza (≠ `undefined`) `[NG:expression]`.

```html
<h2>{{::c.options.title}}</h2>
<li ng-repeat="r in ::c.data.rows track by r.sys_id">{{::r.number}}</li>
```
Use em `options.*`, labels, ids e linhas que não mudam (`H2`). Cuidado: com `::` + dado que muda depois, a tela **não** atualiza.

### 2.5 `ng-model-options`
```html
<input ng-model="c.ui.q" ng-model-options="{ debounce: 300 }">
<input ng-model="c.ui.q" ng-model-options="{ updateOn: 'blur' }">
<input ng-model="c.ui.q" ng-model-options="{ updateOn: 'default blur', debounce: { default: 300, blur: 0 } }">
<input ng-model="c.name" ng-model-options="{ getterSetter: true }"> <!-- c.name(value?) -->
```
| Opção | Efeito |
|---|---|
| `debounce` | atrasa a escrita no model (ms) — evita server call a cada tecla (`CS11`) |
| `updateOn` | eventos que atualizam o model (`blur`, `default`) |
| `getterSetter` | `ng-model` aponta para função getter/setter |
| `allowInvalid` | grava no model mesmo inválido (default `false`) |
| `$inherit` | herda opções do pai (na master, só assim) `[NG:ngModelOptions.js]` |

### 2.6 Filtros
- Em templates, filtros que recebem **primitivos** só reavaliam quando a entrada muda; filtros com **objeto/array** como entrada rodam em **todo digest**; filtros `$stateful` também `[NG:filter]`. Logo `ng-repeat="x in c.list | filter:c.q | orderBy:'name'"` reexecuta a cada digest (`H5`).
- Doc recomenda chamar o filtro no **controller** (`<name>Filter`/`$filter`) só quando os dados/critério mudam `[NG:filter]`:
```js
function ($filter) {
  var c = this;
  c.apply = function () {
    c.view = $filter('filter')(c.data.rows, c.ui.q);   // roda sob demanda
  };
}
```
- Filtro custom (módulo AngularJS genérico) — deve ser **puro** (sem `$stateful`):
```js
angular.module('x').filter('truncate', function () {
  return function (input, len) {
    len = len || 50;
    return (typeof input === 'string' && input.length > len) ? input.slice(0, len) + '…' : input;
  };
});
```
- No SP, os tipos de Angular Provider documentados são **Directive, Factory, Service** `[SN:providers]`; um tipo "filter" no record (e `AP1` o cita) → (A CONFIRMAR na instância).

### 2.7 Forms e validação
```html
<form name="c.form" novalidate ng-submit="c.form.$valid && c.save()">
  <input name="email" type="email" ng-model="c.ui.email" required>
  <div ng-if="c.form.$submitted || c.form.email.$touched">
    <span ng-if="c.form.email.$error.required">${Required}</span>
    <span ng-if="c.form.email.$error.email">${Invalid email}</span>
  </div>
  <button class="btn btn-primary" ng-disabled="c.form.$invalid">${Save}</button>
</form>
```
- Estados: `$pristine/$dirty`, `$touched/$untouched`, `$valid/$invalid`, `$submitted`; erros em `$error.<regra>` `[NG:forms]`. `novalidate` desliga a validação nativa do browser `[NG:forms]`.
- **Validação no cliente é conveniência**; a regra deve ser repetida no **server script** (`SS2`, `SS13`).
- Mensagens fixas via `${}` (i18n, `I1`).
- `ngMessages` é módulo **separado** (`angular-messages`); no SP só seria possível como **Dependency** com *Angular module name* `[SN:deps]` — disponibilidade nativa (A CONFIRMAR).

### 2.8 `$q` e promises
- `c.server.get/update/refresh` e `spUtil.get` retornam **Promise** `[SN:api-ref]`. Se é `$q` (ciclo de digest automático): (A CONFIRMAR).
```js
$q.all([a(), b()])
  .then(function (res) { c.ui.a = res[0]; c.ui.b = res[1]; })
  .catch(function (err) { spUtil.addErrorMessage('${Failed}'); })
  .finally(function () { c.ui.loading = false; });
```
- `.then(ok, fail)` **não** captura erro lançado em `ok`; `.catch` no fim da cadeia sim. Rejeição sem tratamento gera "Possibly unhandled rejection" (1.6+) `[NG:q.js]`.
- Anti-padrão: "deferred anti-pattern" (`$q.defer()` envolvendo algo que já devolve promise) → retorne a promise.
- Sem `async/await` em ES5 (§8).

### 2.9 `$http`
- Use `.then(ok, fail)`; `.success/.error` foram removidos na 1.6 `[NG:migration]`. Sempre trate erro (`CS8`).
- **Cancelamento**: `timeout` aceita **promise**; resolvê-la aborta a requisição `[NG:http.js]`.
```js
var canceler = $q.defer();
$http.get(url, { timeout: canceler.promise }).then(ok, fail);
canceler.resolve();                       // aborta
$scope.$on('$destroy', canceler.resolve); // ao sair do widget
```
- **Interceptors** (`$httpProvider.interceptors`) são **globais** ao app: registrados via `config`, o que exige módulo próprio; um Angular Provider do SP (Directive/Factory/Service) não tem bloco `config` documentado → (A CONFIRMAR). Interceptor que afeta todas as chamadas do portal = 🟠 Major.
- `$http.jsonp` entrega RCE a quem controla a URL `[NG:security]` → 🔴.
- `$httpProvider.useApplyAsync` agrupa digests de respostas simultâneas `[NG:http.js]` (config global; não mexer em widget).
- Para dados do ServiceNow prefira `c.server.get` / Scripted REST (guideline: `server.update()` devolve o widget inteiro) `[SN:guidelines]`; cabeçalhos de API via `spUtil.getHeaders()` `[SN:spUtil]`.

### 2.10 `$timeout` / `$interval`
- `$timeout.cancel(promise)`, `$interval.cancel(promise)` `[NG:timeout.js][NG:interval.js]`.
- **`$interval` NÃO é destruído sozinho** quando scope/elemento são destruídos `[NG:interval.js]`; cancele em `$destroy` (`CS9`).
```js
var tick = $interval(function () { c.refreshStatus(); }, 30000);
$scope.$on('$destroy', function () { $interval.cancel(tick); });
```
- Polling em widget = "auto-refreshing widget" que a doc manda evitar (cada `server.update/refresh` reexecuta o server script) `[SN:guidelines]`; prefira `recordWatch` filtrado.

### 2.11 `$location` e `$window`
- `$location.search()`/`.search('k', v)` para estado em URL e compartilhamento entre widgets (`CS7`, d4-04); não use `window.location` (quebra navegação SPA e testes).
- `$window` em vez do global `window`/`document` em services/directives (testável) `[NG:unit-testing]`. Em *widgets* do SP, `window` aparece em exemplos da doc; use `$window` quando possível.
- Comportamento de `$location` em modo HTML5/hashbang no SP: (A CONFIRMAR).

### 2.12 `$sce`, `$sanitize`, `$sceDelegate`
- **SCE** exige que bindings em contextos sensíveis (HTML, URLs de recurso) recebam valor "trusted" `[NG:security]`.
- `ng-bind-html` **não renderiza** conteúdo não marcado como seguro; o módulo `ngSanitize` (`$sanitize`) limpa o conteúdo e o marca seguro `[NG:security]`. Presença de `ngSanitize` no SP: (A CONFIRMAR).
- `$sce.trustAsHtml(x)` com dado não confiável = XSS `[NG:security]` → 🔴 Blocker (`H12`).
- `$sceDelegateProvider.trustedResourceUrlList/bannedResourceUrlList` controlam URLs de recurso (ng-include, templateUrl, iframes) `[NG:sce.js]`.
```js
// seguro: sanitiza no servidor ou usa $sanitize (se disponível) antes do bind
c.html = $sanitize(c.data.description);    // requer ngSanitize (A CONFIRMAR)
```
```html
<div ng-bind-html="c.html"></div>
```

### 2.13 `$compile` e `$templateCache`
- `$compile(html)(scope)` transforma string em DOM vivo com bindings: **nunca** com conteúdo vindo de usuário/registro editável (expression injection `[NG:security]`). O provider baseline `scBindHtmlCompile` do widget SC Catalog Item existe e **não deve ser removido** `[SN:troubleshoot]` — mas código novo não deve replicá-lo sem necessidade.
- `$templateCache.put('x.html', '...')` guarda templates; no SP a doc manda criar **ng-template** relacionado ao widget e **evitar `<script type="text/ng-template">` no HTML** `[SN:guidelines]` (tabela `sp_ng_template` `[SN:view-related]`). Clonar widget com ng-template exige clonar o template e renomear a referência.

---

## 3. Serviços, DI e módulos

### 3.1 Receitas (recipes)
Todos os serviços são **singletons** e criados sob demanda `[NG:providers]`. Value, Factory, Service e Constant são açúcar sobre Provider.

| Receita | Retorna | Injetável em `config`? | Uso típico |
|---|---|---|---|
| `value(n, v)` | valor fixo | não | config simples (mutável) |
| `constant(n, v)` | valor fixo | **sim** | URLs/chaves fixas |
| `factory(n, fn)` | retorno da fn (objeto/função) | não | API de serviço (padrão mais comum) |
| `service(n, Ctor)` | `new Ctor()` | não | classe/`this` (ES6 `class` no futuro) |
| `provider(n, obj)` | `$get` + config pré-bootstrap | **sim** (`nProvider`) | serviço configurável |
| `decorator(n, fn)` | envolve serviço existente | — | **alterar serviço de terceiros/core** (evitar) |

- `[SN:providers]`: tipos de Angular Provider no SP = **Directive, Factory, Service**; "To facilitate migration to ECMAScript 6 or later, consider using services over factories." Value/constant/provider/decorator/`config`/`run` não têm tipo documentado → (A CONFIRMAR).
- Exemplo da doc (factory; o nome do record é o nome injetável):
```js
function formatterFactory() {
  return {
    format: function (val) { return '$' + Number(val).toFixed(2); }
  };
}
// client script do widget:
function (formatterFactory) { var c = this; c.price = formatterFactory.format(300); }
```
- Estado compartilhado e sincronização entre widgets: use serviço/factory `[SN:guidelines]`, `[SN:providers]`. Revisão (`AP4`): serviço **sem** `$scope`, sem DOM, sem estado oculto perigoso; limpar dados sensíveis no logout.

### 3.2 DI e minificação
Formas de anotação `[NG:di]`:
```js
// 1) array annotation
angular.module('m').controller('Ctrl', ['$scope', 'spUtil', function ($scope, spUtil) {}]);
// 2) $inject
Ctrl.$inject = ['$scope', 'spUtil'];
// 3) implícita (pelo nome do parâmetro) — quebra se minificar
function Ctrl($scope, spUtil) {}
```
- `ng-strict-di` / `strictDi: true` lança erro se algo não estiver anotado explicitamente e melhora a performance `[NG:production]`.
- **No SP o client script usa injeção implícita**: o nome do parâmetro **deve** ser o da injeção (`[SN:providers]` exemplo `function(formatterFactory)`; d3-02). Se o SP roda em strict DI ou minifica o client script: (A CONFIRMAR). Em **Angular Providers** (`AP6`) com `$inject`/array quando o código for reutilizado fora do SP.
- Erros típicos: nome de provider digitado diferente → `Unknown provider`; injeção circular (`AP3`); provider não associado ao widget (related list *Angular Providers*) `[SN:providers]`.
- Remova providers injetados e não usados (guideline) `[SN:guidelines]`.

### 3.3 Ciclo de vida de módulos
1. `angular.module('m', [deps])` **cria**; `angular.module('m')` **obtém** (omitir o array recria/zera → erro clássico).
2. **config blocks** rodam primeiro (só providers/constants); depois **run blocks** (após o injector pronto) `[NG:module]`.
3. Serviços são instanciados **lazy**, na primeira injeção `[NG:providers]`.
4. No SP, **Dependency** com *Angular module name* injeta o módulo "into the Service Portal Angular application"; *Include on page load* carrega em todas as páginas, senão só com o widget `[SN:deps]` (`D4`, `D5`).

### 3.4 Como isso aparece no SP
| Peça SP | Equivale a | Observação de review |
|---|---|---|
| Client script do widget | `controller` (controllerAs `c`) | injeção por nome `[SN:dev-guide]` |
| Angular Provider (Directive/Factory/Service) | `.directive/.factory/.service` | nome do record = nome injetável `[SN:providers]` |
| Dependency (JS/CSS) com módulo | `angular.module` de terceiros | versão fixa (`D6`) |
| `spUtil`, `spModal`, `spAriaUtil`, `spContextManager` | serviços AngularJS do SP | `[SN:api-ref]` |
| `spEmbeddables` | serviço AngularJS | `[SN:embeddables]` |
| Link function | função `link` de directive | `(scope, element, attrs, controller)` |

---

## 4. Directives e components

### 4.1 Directive Definition Object (DDO)
| Campo | Significado | Atenção no review |
|---|---|---|
| `restrict` | `'E'`, `'A'`, `'C'`, `'M'` (default `'EA'`) | evitar `C`/`M` (compilação mais lenta `[NG:production]`) |
| `scope` | `false` (herda), `true` (filho), `{}` (**isolado**) | preferir isolado em UI reutilizável `[SN:guidelines]` |
| `bindToController` + `controllerAs` | bindings no controller | evita `$scope` solto |
| `controller` | lógica/API da directive | sem DOM |
| `link` / `compile` | DOM e eventos (pré/pós) | cleanup em `$destroy` (`LF4`) |
| `require` | controllers de outras directives (`^`, `^^`, `?`) | `'^?form'` etc. |
| `transclude` | conteúdo do usuário injetado (`ng-transclude`) | scope do conteúdo é o do **pai** |
| `template/templateUrl` | `templateUrl` externo passa pelo `$sce` `[NG:sce.js]` | origem confiável |

Bindings de scope isolado `[NG:directive]`:
| Sintaxe | Tipo | Direção |
|---|---|---|
| `@` | string interpolada | pai → filho |
| `=` | expressão | **bidirecional** (watcher extra pai↔filho; evitar) |
| `<` | expressão (1.5+) | **unidirecional** (preferir) |
| `&` | callback/expressão | filho chama o pai |
| `?` (`=?`, `<?`) | opcional | — |

```js
function spBadge() {
  return {
    restrict: 'E',
    scope: { label: '@', value: '<', onPick: '&' },
    bindToController: true,
    controllerAs: 'vm',
    controller: function () {
      var vm = this;
      vm.pick = function () { vm.onPick({ value: vm.value }); };
    },
    template: '<button class="btn btn-default" ng-click="vm.pick()">{{::vm.label}}: {{vm.value}}</button>'
  };
}
```
```html
<sp-badge label="Prio" value="c.data.priority" on-pick="c.select(value)"></sp-badge>
```
(O formato exato do código no record Directive do SP — função que devolve o DDO — é consistente com o exemplo da doc para factory, mas a doc só exemplifica factory: (A CONFIRMAR).)

### 4.2 `compile`, pre-link e post-link
- `compile` roda **uma vez por template** (manipula o DOM do template; retorna `{ pre, post }`).
- **pre-link**: antes dos filhos serem linkados; **post-link** (o `link` simples) roda **depois** dos filhos — é onde se mexe no DOM com segurança `[NG:directive][NG:compiler]`.
- Em `ng-repeat`, o `link` roda por item → trabalho caro aqui multiplica por N.
- Link function do widget SP = post-link do widget `(scope, element, attrs, controller)` `[SN:dev-guide]` (`LF1`).

```js
// link function de widget (SP)
function (scope, element) {
  var $input = element.find('input');           // LF5: sob element
  function onFocus() { scope.$evalAsync(function () { scope.c.ui.focused = true; }); }
  $input.on('focus', onFocus);
  scope.$on('$destroy', function () { $input.off('focus', onFocus); }); // LF4
}
```

### 4.3 `.component()` e lifecycle hooks
`.component()` (1.5+) é uma directive simplificada: scope sempre isolado, `controllerAs: '$ctrl'` default, `bindings` unidirecionais preferidos `[NG:component]`.

| Hook | Quando | Uso |
|---|---|---|
| `$onInit()` | após todos controllers do elemento construídos | ler bindings; setup |
| `$onChanges(chg)` | quando binding `<`/`@` muda | reagir sem `$watch` |
| `$doCheck()` | todo digest | detectar mutações que `$onChanges` não vê (custo!) |
| `$onDestroy()` | scope destruído | liberar listeners/timers |
| `$postLink()` | elemento e filhos linkados | DOM, como post-link |

Fonte dos hooks: `[NG:component]`.
```js
angular.module('m').component('spCounter', {
  bindings: { count: '<', onChange: '&' },
  template: '<button ng-click="$ctrl.inc()">{{$ctrl.count}}</button>',
  controller: function () {
    var $ctrl = this;
    $ctrl.$onInit = function () { $ctrl.step = 1; };
    $ctrl.inc = function () { $ctrl.onChange({ count: $ctrl.count + $ctrl.step }); };
  }
});
```
**O que o SP suporta:** a doc lida lista apenas Directive/Factory/Service como tipos de Angular Provider `[SN:providers]` e não menciona `.component()` nem a versão do AngularJS. **Component no SP: (A CONFIRMAR)** (testar em instância; checar `angular.version` ≥ 1.5). Módulo de terceiros (via Dependency) pode registrar components se a versão permitir. (A CONFIRMAR)

### 4.4 Directive × widget embutido
Doc `[SN:guidelines]`: quando só precisa de **parte** de um widget (lista, avatar, comportamento), crie **directive**; embutir widget completo devolve todos os scripts dele. Widgets complexos com server+client continuam widgets (`H8`, `AP2`).

---

## 5. Performance

| Tema | Regra | ID SP |
|---|---|---|
| Nº de watchers | Cada `{{}}`, `ng-bind`, `ng-if/show/class`, `ng-repeat` etc. = watcher; meta: poucas centenas por página (valor empírico, A CONFIRMAR) | H3, H5 |
| `track by` | `ng-repeat="r in c.rows track by r.sys_id"` evita recriar DOM; sem `track by`, objetos novos recriam tudo `[NG:ngRepeat.js]`; `track by $index` quebra com reordenação | H3 |
| `ng-if` × `ng-show` | `ng-if` remove DOM e watchers do bloco (alternância rara/pesado); `ng-show` mantém DOM+watchers (alternância frequente/leve) | H4 |
| Função em expressão | `{{c.total()}}` e `ng-repeat="x in c.getList()"` reexecutam a cada digest; novo array a cada chamada → `infdig` | H6 |
| Bind-once | `::` em dados estáticos | H2 |
| Debounce | `ng-model-options` + `ng-change` | CS11 |
| Paginar/virtualizar | `setLimit` no servidor + paginação; nunca 1000+ linhas no DOM `[SN:guidelines]` | SS5, H3 |
| `$applyAsync` | agrupa digests em rajada de eventos (scroll/WebSocket) | — |
| `ng-repeat` aninhado | O(n×m) watchers → achatar/pré-computar | H3 |
| Deep watch | `$watch(..., true)` em objeto grande → `$watchCollection`/campo específico | CS13 |
| Server calls | `server.update()` devolve o widget inteiro; use `server.get` + `input.action` ou REST `[SN:guidelines]` | CS4 |
| `recordWatch` | só com filtro; refresh seletivo no callback `[SN:guidelines]` | CS10 |
| Debug info | `$compileProvider.debugInfoEnabled(false)` em prod `[NG:production]`; o SP expõe `glide.sp.debug` (default **false**) `[SN:props]` | — |

### 5.1 Medir watchers
`.scope()`/`.isolateScope()` e as classes `ng-scope`/`ng-isolate-scope` **só existem com debug info ligada** `[NG:production]`. O SP tem `glide.sp.debug` (default `false`) `[SN:props]`; o guia de troubleshooting usa `angular.element($0).scope()` com `$0` no elemento `widget=widget` `[SN:troubleshoot]` — com o default `false`, isso pode devolver `undefined`; ligar a property em **não-produção** ou `angular.reloadWithDebugInfo()` (console) `[NG:production]`. (Inferência a confirmar na instância.) A doc SP também descreve CTRL+clique direito no widget para enviar scope/`data` ao console `[SN:troubleshoot]`.

Snippet **só para console** (usa `$$watchers`, API **privada**; contagem aproximada):
```js
(function () {
  var seen = {}, total = 0;
  Array.prototype.forEach.call(
    document.querySelectorAll('.ng-scope, .ng-isolate-scope'),
    function (node) {
      var el = angular.element(node);
      var s = el.isolateScope() || el.scope();
      if (s && !seen[s.$id]) { seen[s.$id] = true; total += (s.$$watchers || []).length; }
    });
  console.log('watchers ~', total);
})();
```
Nunca deixar `$$watchers`/`$$phase`/`$$watchersCount` em código de widget.

---

## 6. Memory leaks e limpeza

Regra: **tudo que o widget registra fora do seu scope precisa ser desfeito em `$destroy`** (widgets são criados/removidos ao navegar no portal).

| Origem | Risco | Limpeza |
|---|---|---|
| `$rootScope.$on(...)` | continua ouvindo após sair da página (d6-02) | guardar o retorno e chamar em `$destroy` |
| `$rootScope.$watch(...)` | idem | idem |
| `$interval` | **não** é auto-cancelado `[NG:interval.js]` | `$interval.cancel` |
| `$timeout` pendente | roda após destruir; escreve em scope morto | `$timeout.cancel` |
| `element.on` / `$(window).on` / `document.on` | handler retém closure e DOM | `.off(...)` com a **mesma referência** |
| Plugin jQuery em elemento | instância fica viva | método `destroy` do plugin |
| `spUtil.recordWatch` | subscrição no servidor/cliente | usar com `$scope` (doc: assina com `$scope`) `[SN:spUtil]`; filtrar |
| Referências em serviço singleton | `scope`/`element` guardados em factory nunca liberam | não guardar scope em serviço |
| `$http` pendente | resposta atualiza widget destruído | `timeout` com promise cancelável |

```js
function ($scope, $rootScope, $timeout, $interval) {
  var c = this;
  var offBc = $rootScope.$on('sp.update.breadcrumbs', function () { /* ... */ });
  var t = $timeout(function () { c.ui.ready = true; }, 500);
  var i = $interval(function () { c.poll(); }, 60000);
  $scope.$on('$destroy', function () {
    offBc();
    $timeout.cancel(t);
    $interval.cancel(i);
  });
}
```
- Eventos: a doc SP manda evitar `$broadcast` pelo `$rootScope` (custo: percorre todos os scopes filhos) e usar serviço **publish/subscribe** `[SN:guidelines]`. `$scope.$on` no próprio scope é limpo automaticamente com o scope.
- jqLite remove os handlers quando o elemento é removido com `.remove()`/`$destroy` do jqLite; listeners em `window`/`document` **não** — remova manualmente. (jqLite/jQuery: d3-02; globais jQuery/angular **estão** disponíveis no client controller do widget `[SN:unsupported-cs]`.)

---

## 7. Segurança

| Tema | Regra |
|---|---|
| Expression injection | Nunca gerar template/expressão com dado de usuário; não passar dado de usuário a `$eval/$watch/$compile/$parse/$interpolate/orderBy` `[NG:security]`. Não misturar template de servidor com conteúdo do usuário (ex.: injetar `data.x` do server dentro de HTML que o Angular compila). Se for inevitável, `ng-non-bindable` `[NG:security]`. |
| `ng-bind-html` | Só com conteúdo sanitizado (`$sanitize`/servidor); `trustAsHtml` de dado de usuário = XSS (`H12`) `[NG:security]`. |
| Preferir texto | `{{ }}`/`ng-bind` escapam; `ng-bind-html` não. |
| Interpolação em atributos | URLs: `ng-href`/`ng-src` (evita requisição com `{{}}` literal); `href="{{x}}"` com `javascript:` é risco → validar esquema (`http/https/mailto`). Interpolação em atributos de evento (`onclick="{{x}}"`) é rejeitada pelo compilador (`nodomevents`) `[NG:compile.js]` — usar `ng-click`. |
| `ng-include`/`templateUrl` | URL passa por `$sce`; mesma origem por padrão; externa só via `trustedResourceUrlList` ou `trustAsResourceUrl` `[NG:ngInclude.js][NG:sce.js]`. **Nunca** `ng-include` de URL montada com input do usuário. No SP, templates via **ng-template** `[SN:guidelines]`. |
| Allowlist | Se precisar de URL externa, lista restrita e específica (domínio+caminho), nunca `'**'`. `$sceDelegateProvider` é config global (Angular Provider do SP: A CONFIRMAR). |
| CSRF/XSRF | `$http` lê o cookie `XSRF-TOKEN` e envia `X-XSRF-TOKEN` (double-submit); o **servidor** precisa cooperar `[NG:http.js][NG:security]`. No SP, `spUtil.getHeaders()` fornece os headers para chamadas de API `[SN:spUtil]`; o mecanismo exato de CSRF do SP (token `X-UserToken`) **não** consta nos docs lidos (A CONFIRMAR). |
| `$http.jsonp` | Executa script remoto → proibir `[NG:security]`. |
| JSON hijacking | AngularJS remove o prefixo `")]}',\n"` se o servidor o enviar `[NG:security]`. |
| Cache local | `$templateCache`/`localStorage`/`sessionStorage` guardam dados lidos por quem tiver acesso local; não guardar dado sensível `[NG:security]`. |
| Lógica de permissão | Esconder com `ng-if`/`ng-show` **não** é controle de acesso; validar no servidor (ACL, `SS6`, `SS13`). |
| CSP | `ngCsp` pode ajudar, mas "não confie só em CSP" `[NG:security]`; origem de dependências em `D2`. |
| `<script>` em template | evitar no HTML do widget `[SN:guidelines]` |

---

## 8. Testabilidade e boas práticas

- **controllerAs `c`**, nada em `$scope` direto (`CS2`); métodos em `c.fn`, estado de UI em `c.ui`, dados do servidor em `c.data` (`CS5`).
- **Sem lógica no template**: sem chamadas pesadas, ternários encadeados, regras de negócio; mover para controller/serviço (`H1`, `H6`).
- **Serviços para estado compartilhado/reuso** em vez de `$rootScope`/globais `[SN:guidelines]` (`AP2`, `CS14`).
- **Injetar** `$window`, `$document`, `$timeout`, `$location` em vez de globais `[NG:unit-testing]`; serviço sem DOM → testável com `ngMock` fora do SP (AngularJS: `angular-mocks`, Karma/Jasmine `[NG:unit-testing]`). Teste automatizado de widgets no SP: não há tooling nos docs lidos → (A CONFIRMAR); o realista é o **ATF** (fora do escopo deste arquivo).
- **Clean code**: `var c = this;` na 1ª linha (d4-01); funções pequenas; nomes claros; `'use strict'` não é imposto pelo editor (A CONFIRMAR).
- **ES5 × ES6+**: a doc lida diz que, para **server scripts**, é possível ligar o modo **ECMAScript 2021 (ES12)** quando o app está em ES5 Standards/Compatibility `[SN:dev-guide][SN:create-widget]`. **A doc não diz nada sobre o client script/Link function/Angular Provider** (engine = o browser do usuário). Portanto: client script com `let/const`, arrow functions, `class`, `async/await` → **(A CONFIRMAR)** compatibilidade (browsers suportados, minificação/transpile do SP). Padrão do repositório: **ES5 no client**.
- **Migração futura**: a doc sugere preferir `service` a `factory` para facilitar ES6+ `[SN:providers]`.
- **Globais**: client scripts de *catalog/UI policy* **não** têm `angular`, `window`, `document`, `jQuery` ou `$`; **client controllers de widget** são "full Angular controllers" e podem usá-los `[SN:unsupported-cs]`. Não confundir os dois contextos.
- **Logging**: `console.log` não deve ir para produção; use `spUtil.addErrorMessage/addInfoMessage` para o usuário `[SN:troubleshoot]`.

---

## 9. Checklist de anti-padrões para review (`NG1..NG35`)

Severidade: 🔴 Blocker · 🟠 Major · 🟡 Minor · 🔵 Info. A coluna "Relaciona" liga ao checklist do SP (SS/CS/LF/H/C/I/AP/D/O).

| ID | Anti-padrão | Por quê | Correto | Sev. | Relaciona |
|---|---|---|---|---|---|
| NG1 | `ng-model="x"` (primitivo) dentro de `ng-if/ng-repeat/ng-include` | escrita fica no scope filho (herança prototípica) | `ng-model="c.ui.x"` | 🟠 | H1, CS2 |
| NG2 | Props em `$scope` direto em vez de `c` | perde regra do ponto; foge do padrão do widget | controllerAs `c` | 🟡 | CS2 |
| NG3 | `$scope.$apply()` dentro de handler Angular/promise | `inprog`; digest redundante | deixar o Angular; fora dele usar `$evalAsync`/`$timeout` | 🟠 | CS14, LF3 |
| NG4 | `if (!$rootScope.$$phase) $scope.$apply()` | usa API privada; mascara contexto errado | `$evalAsync`/`$timeout` | 🟡 | CS14 |
| NG5 | `$watch` deep (`true`) em objeto grande | `angular.equals`+`copy` a cada digest | `$watchCollection`, campo específico ou evento | 🟠 | CS13 |
| NG6 | `$watch` para reagir a input do usuário | watcher permanente e fluxo implícito | `ng-change` + `ng-model-options` debounce | 🟡 | CS11 |
| NG7 | Função/getter em expressão (`{{c.calc()}}`, `ng-repeat="x in c.get()"`) | roda todo digest; novo array → `infdig` | pré-computar no controller | 🟠 | H6 |
| NG8 | `\| filter`/`orderBy` em lista grande no template | reavaliado a cada digest (entrada array) `[NG:filter]` | `$filter` no controller sob demanda | 🟠 | H5 |
| NG9 | `ng-repeat` sem `track by` em lista grande | recria DOM | `track by r.sys_id` | 🟡 | H3 |
| NG10 | `track by $index` com lista reordenável/editável | estado do DOM errado | chave estável | 🟡 | H3 |
| NG11 | Lista grande inteira no DOM / `ng-repeat` aninhado | N×M watchers | paginar, `setLimit`, achatar | 🟠 | H3, SS5 |
| NG12 | `{{ }}` para dado que nunca muda | watcher desnecessário | `{{::x}}` / `ng-bind="::x"` | 🔵 | H2 |
| NG13 | `ng-show` em bloco pesado raramente exibido | watchers e DOM sempre ativos | `ng-if` | 🟡 | H4 |
| NG14 | `$interval`/`$timeout` sem cancelar em `$destroy` | vazamento; `$interval` não é auto-destruído `[NG:interval.js]` | `cancel` em `$destroy` | 🟠 | CS9 |
| NG15 | `$rootScope.$on/$watch` sem deregister | listener vive após sair da página | guardar retorno, chamar em `$destroy` | 🟠 | CS9 |
| NG16 | `element.on`/`$(window).on` sem `off` | vazamento de closure/DOM | `off` em `$destroy` com a mesma função | 🟠 | LF4 |
| NG17 | `$broadcast` via `$rootScope` para comunicação entre widgets | percorre todos os scopes `[SN:guidelines]` | serviço publish/subscribe | 🟡 | AP2 |
| NG18 | `ng-bind-html` com dado de usuário sem sanitizar | XSS | `$sanitize`/sanitizar no servidor; texto com `ng-bind` | 🔴 | H12 |
| NG19 | `$sce.trustAsHtml/trustAsResourceUrl` com dado não confiável | desliga o SCE `[NG:security]` | só valores estáticos/sanitizados | 🔴 | H12 |
| NG20 | Expressão/template montado com input (`$eval`, `$compile`, `$parse`, `$interpolate`, `$watch(str)`) | expression injection `[NG:security]` | expressões estáticas; `ng-non-bindable` | 🔴 | SS13 |
| NG21 | `ng-include`/`templateUrl` com URL externa ou dinâmica | SCE/same-origin; carga de código remoto | ng-template local; allowlist mínima | 🟠 | D2 |
| NG22 | `$http.jsonp` | RCE por quem controla a URL `[NG:security]` | REST/`server.get` | 🔴 | SS12 |
| NG23 | `$http` sem tratamento de erro; `.success/.error` | rejeição perdida; removidos na 1.6 `[NG:migration]` | `.then(ok, fail)` | 🟡 | CS8 |
| NG24 | Promise sem `.catch` / `$q.defer` desnecessário | "Possibly unhandled rejection" `[NG:q.js]` | encadear e tratar | 🟡 | CS8 |
| NG25 | `server.update()/refresh()` em loop, timer ou a cada tecla | reexecuta o server script e devolve o widget inteiro `[SN:guidelines]` | `server.get`+`input.action`, REST, debounce | 🟠 | CS4, CS11 |
| NG26 | Manipular DOM no controller (`$('#x')`, `document.querySelector`) | acoplamento; quebra com `ng-if`; difícil testar | link function / directive | 🟡 | LF2, LF5 |
| NG27 | Scope isolado com `=` onde `<` basta | bidirecional = watcher extra e efeitos colaterais | `<` + `&` (ou `$onChanges`) | 🟡 | AP4 |
| NG28 | Injeção desnecessária / providers não usados | ruído; doc manda remover `[SN:guidelines]` | injetar só o usado | 🔵 | CS3, AP6 |
| NG29 | Serviço/provider com `$scope`, DOM ou scope guardado em singleton | vazamento; não testável | serviço puro; passar dados | 🟠 | AP4, AP6 |
| NG30 | Interceptor/`decorator`/`config` global alterando comportamento do portal | afeta todos os widgets e upgrades | evitar; tratar no widget | 🟠 | AP5 |
| NG31 | `<script type="text/ng-template">` no HTML do widget | doc orienta usar ng-template `[SN:guidelines]` | record `sp_ng_template` | 🟡 | H1 |
| NG32 | Mutar `c.data` para estado só de UI; `$$watchers/$$phase` em código | mistura contrato servidor/UI; APIs privadas | `c.ui.*`; sem `$$` | 🔵 | CS5 |
| NG33 | `ng-model` + `ng-change` disparando chamada servidor sem debounce | tempestade de requisições | `ng-model-options="{debounce:300}"` | 🟠 | CS11 |
| NG34 | Controle de acesso só no template (`ng-if="c.isAdmin"`) | cliente é adulterável | validar no servidor (ACL) | 🔴 | SS6, SS13 |
| NG35 | Dependência AngularJS de terceiros sem versão/necessidade (lib parada) | sem patch upstream; superfície de ataque | lib mínima, versão fixa | 🟡 | D1, D6 |

---

## 10. Mapa AngularJS ↔ Service Portal

| Conceito AngularJS | Como aparece no widget SP | Onde no treinamento |
|---|---|---|
| `$scope` / model | `c.data` (do server script), `c.options` (read-only) `[SN:dev-guide]` | d2-02, d2-03, d4-01 |
| controller + `controllerAs` | client script `function(...) { var c = this; }` | d3-01, d4-01 |
| Interpolation / bindings | `{{c.data.x}}`, `ng-bind`, `${}` para i18n | d4-01, d3-03 |
| Directives `ng-*` | `ng-model`, `ng-click`, `ng-if`, `ng-repeat`… no HTML | d4-02 |
| Link function (post-link) | campo *Link function* do widget | d3-02 |
| Directive custom | Angular Provider tipo **Directive** `[SN:providers]` | d7-03 (3rd-party directives), d2-04 |
| Service / Factory | Angular Provider tipo **Service/Factory** `[SN:providers]` | d6-01 ($rootScope), AP* |
| DI | parâmetros do client script (`$scope`, `spUtil`, `spModal`, `$http`, `$location`, `$timeout`) | d4-03, d4-04 |
| `$http` / `$q` | `$http` + promises de `c.server.get/update/refresh` `[SN:api-ref]` | d8-01, d4-05 |
| Eventos (`$emit/$broadcast/$on`) | `$rootScope`/`$scope` (ex. `sp.update.breadcrumbs`) | d6-01, d6-02, d6-03 |
| `$location` | navegação/URL params entre widgets | d4-04 |
| Módulos AngularJS 3rd-party | Dependency com *Angular module name* `[SN:deps]` | d7-03 |
| Templates / `$templateCache` | **ng-template** (`sp_ng_template`) `[SN:guidelines]` | d2-04 (HTML) |
| Embedding de componentes | `<widget>`/`<sp-widget>`, `spUtil.get` `[SN:spUtil]`; `spEmbeddables` `[SN:embeddables]` | d7-01, d7-02 |
| Estado compartilhado | Factory/Service (Angular Provider) `[SN:guidelines]` | d6-03, d7-03 |
| `$compileProvider.debugInfoEnabled` | property `glide.sp.debug` (default false) `[SN:props]` | — (novo) |
| Debug de scope | `angular.element($0).scope()`, `$apply()` `[SN:troubleshoot]` | — (novo) |
| `$sce`/`ng-bind-html` | `ng-bind-html` em widgets; provider `scBindHtmlCompile` (SC Catalog Item) `[SN:troubleshoot]` | H12 |
| Comunicação server ↔ client | `input`, `data`, `options`, `server.get/update/refresh` `[SN:api-ref]` | d2-02, d4-05 |

---

## Fontes

**ServiceNow (ServiceNowDocs, branch `brazil`, `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/...`)**

| Tag | Caminho | last_updated |
|---|---|---|
| `[SN:dev-guide]` | `platform-user-interface/service-portal/widget-dev-guide.md` | 2026-09-10 |
| `[SN:api-ref]` | `platform-user-interface/service-portal/widget-api-reference.md` | 2026-09-10 |
| `[SN:client-scripts]` | `platform-user-interface/service-portal/client-script-reference.md` | 2026-09-10 |
| `[SN:providers]` | `platform-user-interface/service-portal/angular-providers.md` | 2026-09-10 |
| `[SN:guidelines]` | `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` | 2026-09-10 |
| `[SN:unsupported]` | `platform-user-interface/service-portal/unsupported-features-sp.md` | 2026-09-10 |
| `[SN:unsupported-cs]` | `platform-user-interface/service-portal/unsupported_client_scripts.md` | 2026-09-10 |
| `[SN:troubleshoot]` | `platform-user-interface/service-portal/widget-troubleshooting-guide.md` | 2026-09-10 |
| `[SN:what-to-know]` | `platform-user-interface/service-portal/sp-what-to-know.md` | 2026-09-10 |
| `[SN:core]` | `platform-user-interface/service-portal/c_CoreConcepts.md` | 2026-09-10 |
| `[SN:deps]` | `platform-user-interface/service-portal/widget-dependencies.md` | 2026-09-10 |
| `[SN:props]` | `platform-user-interface/service-portal/properties-service-portal.md` | 2026-11-19 |
| `[SN:embeddables]` | `platform-user-interface/service-portal/embeddables-service-portal.md` | 2026-09-23 |
| `[SN:css]` | `platform-user-interface/service-portal/portal-css.md` | 2026-09-10 |
| `[SN:create-widget]` | `platform-user-interface/service-portal/create-new-widget.md` | 2026-09-10 |
| `[SN:view-related]` | `platform-user-interface/service-portal/view-related-records.md` (menção a `sp_ng_template`) | 2026-09-10 |
| `[SN:spUtil]` | `api-reference/spUtilAPI.md` (`getHeaders`, `recordWatch`, `get`) | 2026-09-10 |

**AngularJS (docs oficiais, `https://docs.angularjs.org/` e repositório `https://github.com/angular/angular.js`, branch master/1.8)**
- `[NG:version-support-status]` `docs/content/misc/version-support-status.ngdoc` · `[NG:package.json]` `package.json`
- `[NG:scope]` `guide/scope` · `[NG:expression]` `guide/expression` · `[NG:interpolation]` `guide/interpolation` · `[NG:filter]` `guide/filter` · `[NG:forms]` `guide/forms`
- `[NG:di]` `guide/di` · `[NG:providers]` `guide/providers` · `[NG:module]` `guide/module` · `[NG:directive]` `guide/directive` · `[NG:component]` `guide/component` · `[NG:compiler]` `guide/compiler`
- `[NG:production]` `guide/production` · `[NG:security]` `guide/security` · `[NG:unit-testing]` `guide/unit-testing` · `[NG:migration]` `guide/migration`
- Código-fonte `src/ng/`: `[NG:rootScope.js]`, `[NG:sce.js]`, `[NG:q.js]`, `[NG:http.js]`, `[NG:timeout.js]`, `[NG:interval.js]`, `[NG:ngModelOptions.js]` (`directive/ngModelOptions.js`), `[NG:ngRepeat.js]`, `[NG:ngInclude.js]`, `[NG:compile.js]`.
- Observação: o guia de produção cita a classe `ng-isolated-scope`, mas o código (`compile.js`) aplica `ng-isolate-scope`; o snippet de §5.1 usa a do código.

**Treinamento (esta skill):** `d3-02`, `d4-01`, `d4-02`, `d4-04`, `d6-02` (conferidos para alinhamento); checklists `servicenow-review-service-portal/references/*.md` (IDs SS/CS/LF/H/C/I/AP/D/O).

**Itens (A CONFIRMAR) neste arquivo:** versão do AngularJS no SP; dia exato do EOL; suporte a `.component()`/filter/value/constant/config/run em Angular Providers; strict DI/minificação do client script; `ngSanitize`/`ngMessages` disponíveis; ES6+ no client; mecanismo CSRF do SP; `$q` nas promises de `c.server.*`; link function dentro do digest; formato do record Directive; `$location` HTML5 mode; ferramentas de teste unitário para widgets; nomes `trustedResourceUrlList` na versão do SP; roadmap do SP/AngularJS.
