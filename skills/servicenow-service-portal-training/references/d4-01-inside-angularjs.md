# Dia 4 · 6.1 Inside AngularJS

## 3. Inside Angularjs

## AngularJS: Model & Scope

- **Model-View-Controller Framework**
  - **Model**: The application data
  - **View**: Displays the Model's data to the user
  - **Controller**: Accepts user input from the View and passes data to the Model
- **Scope**
  - Provides the **data binding** between a View *(HTML Template)* and the Controller *(Client Script)*
  - An **object** with available properties and methods
  - Only available to the View and the Controller, not the server
  - In a Widget, the current scope is referenced using the **$scope** object

> 📷 Imagem: Diagrama "MVC Pattern": Model → (Updates) → View (HTML) → (Sees) → User → (Updates) → Controller (Client Script) → (Manipulates) → Model.

AngularJS is a Model-View-Controller (MVC) framework, therefore the Scope object becomes the Model

Scope is a collection of data available to both the View and the Controller.

Visit docs.angularjs.org/guide/scope or github.com/angular/angular.js/wiki/Understanding-Scopes if you are interested in learning more about AngularJS Scopes.

## AngularJS: "ControllerAs" Notation

- Service Portal uses AngularJS' **ControllerAs** syntax
- Hides $scope and allows you to control what the Controller exposes to the View
- Best practice
  - **DO NOT assign** properties directly to the $scope object
  - **DO assign** properties to the Controller alias (default: c)

Não recomendado (marcado com X vermelho):

```javascript
function($scope) {
  /* widget controller */
  $scope.msg1='Hello';
  $scope.msg2='World';
}
```

Recomendado (marcado com check verde):

```javascript
function() {
  /* widget controller */
  var c = this;
  c.msg1='Hello';
  c.msg2='World';
}
```

- First line of the Controller begins with `var c = this;`
  - You do NOT have "c" /* [ilegível] — o texto do slide está cortado nesta região; restam apenas fragmentos: "…ipt, the component called **this** is the object that owns the current code. It is NOT a" / "NOT recommended" / "t is a keyword, which means you cannot change the value of **this**." */

**ControllerAs** allows you to work without scope and forces you to think more component-oriented. You expose just what you want to the View from the Controller when you set `var c = this;`.

## AngularJS: Data Binding

- There is automatic synchronization between the Model and the View
- AngularJS provides two-way data binding
  - Changes made to the Model are reflected immediately in the View
  - Changes made by the user in the View are reflected immediately in the Model
- The **$scope** and **c** objects are both available to the View and the Controller, therefore the HTML has access to any of their variables/objects/methods

> 📷 Imagem: Diagrama com caixas "Model" e "View" ligadas por setas circulares nos dois sentidos (two-way binding).

AngularJS Data Binding does not bind the Server script to the Model.

## The data Object: Model/View

- The **data** object exists on the Controller alias (c) as soon as it is received from the server
- Access the **data** object using **c.data**
- **Properties** can be defined on the **data** object of the Controller alias
- **Methods** can be defined directly to the Controller alias
- Synchronization between Model and View occurs automatically

> 📷 Imagem: Diagrama Server → (seta "data") → Controller → (seta "Two way binding") → View (HTML).

Examples of adding properties and methods to the Controller:

**Property**

```javascript
c.data.totalCost = 0;
```

**Method**

```javascript
c.addToBasket = function(price) {
  c.data.totalCost += price
}
```

## Pontos-chave para code review (pt-BR)

- Não atribuir propriedades diretamente ao `$scope`; usar o alias do Controller (`var c = this;`, padrão `c`).
- A primeira linha do client controller deve ser `var c = this;` (o slide indica que o nome "c" não é obrigatório).
- Propriedades de dados ficam em `c.data`; métodos são definidos diretamente no alias (`c.metodo = function() {...}`).
- O data binding do AngularJS é bidirecional entre Model e View, mas não vincula o Server Script ao Model (sincronização com o servidor é manual).
- `$scope` existe apenas para View e Controller, nunca no servidor.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); `platform-user-interface/service-portal/properties-service-portal.md` (2026-11-19); `platform-user-interface/service-portal/angular-providers.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/embeddables-service-portal.md` (2026-09-23). AngularJS: https://docs.angularjs.org/guide/scope · https://docs.angularjs.org/guide/controller · https://docs.angularjs.org/api/ng/type/$rootScope.Scope · https://docs.angularjs.org/guide/component · https://docs.angularjs.org/misc/version-support-status (lidos via GitHub `angular/angular.js`, master).

### ✅ Confirmado / atualizado na documentação oficial
- `widget-dev-guide.md`: "By default, widgets use the **c** variable to represent the controller instance using `controller as` syntax. You can change this variable when creating or cloning widgets." Confirma o alias `c` (padrão, não obrigatório).
- Fluxo server↔client (`widget-dev-guide.md`): o Server Script executa primeiro com `input`, `options` e `data` (`input` indefinido na 1ª execução); o `data` volta ao cliente como JSON e é acessado por `c.data`; `c.options` é **somente leitura**; após `server.update()` o `data` do cliente é **sobrescrito** pelo `data` do servidor.
- `widget-api-reference.md` (client script): `this.server.get([Object])` envia `input` customizado; `this.server.update()` posta `this.data` ao Server Script; `this.server.refresh()` substitui `options` e `data` pela resposta. **Todos retornam `Promise`** (AngularJS `$q`). Server Script: `input` = propriedades de `c.data` enviadas pelo cliente; `data`; `options`.
- Confirma que não há binding automático server↔model: sincronização é explícita via `server.get/update/refresh` (ou `spUtil.update($scope)` / `spUtil.refresh($scope)`).
- AngularJS (guia de scope): scope é "the glue between application controller and the view" e "refers to the application model" — o model são os dados referenciados pelo scope.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "DO NOT assign to `$scope`; não injete `$scope`" apresentado como regra absoluta. A doc oficial **não proíbe** `$scope`; ao contrário, várias APIs oficiais **exigem** `$scope` injetado: `spUtil.recordWatch(Object $scope, table, filter, callback)`, `spUtil.refresh($scope)`, `spUtil.update($scope)`, `spUtil.setBreadCrumb($scope, breadcrumbs)` (`spUtilAPI.md`). Uso legítimo de `$scope`: essas APIs, `$scope.$on/$watch/$evalAsync` e `$scope.$on('$destroy', …)`. O que deve ser evitado é **publicar dados/métodos no `$scope`** em vez de `c`.
- Slide: "Scope becomes the Model". Impreciso: scope referencia o model (dados); o guia o descreve como "glue" entre controller e view. Em widgets, o model efetivo é `c.data`/`c.*`.
- Versão: o treinamento é baseado em AngularJS 1.5 / Bootstrap 3.3.6. Nenhum dos docs ServiceNow lidos (release Brazil) declara versão de AngularJS ou Bootstrap — `widget-dev-guide.md` diz apenas "Develop custom widgets for portals using AngularJS, Bootstrap, and the ServiceNow API". **A versão atual do AngularJS do SP não é confirmável pelos docs lidos** (A CONFIRMAR na instância: `angular.version.full` no console).
- Defasagem de plataforma: AngularJS está **sem suporte desde jan/2022** (`version-support-status`); o ServiceNow, em paralelo, oferece **Embeddables** (componentes do UI Builder embutidos em páginas do SP "without requiring an AngularJS rebuild"; o widget acessa-os pelo serviço AngularJS `spEmbeddables`) — `embeddables-service-portal.md`.
- O slide diz que `c.data` "exists … as soon as it is received"; a doc detalha que **toda** chamada `server.update()` sobrescreve `c.data` — alterações locais não enviadas em `input` são perdidas.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Padrão de promise: `c.server.update().then(function (resp) { /* c.data já atualizado */ })`; `c.server.get({action: 'x'}).then(function (resp) { c.data.result = resp.data.result; })` (formato de `resp.data` — conhecimento geral — A CONFIRMAR; parte do Server Script: `if (input && input.action == 'x') { … }`) — `general-guidelines-developing-widgets.md` recomenda `server.get` + `input.action` em vez de vários `server.update()` (que devolvem o widget inteiro) e REST/Script Include para atualizações subsequentes.
  - `general-guidelines-developing-widgets.md`: usar **service/factory** (Angular Provider) para compartilhar dados e persistir estado entre widgets; evitar `$broadcast` no DOM/`$rootScope` e preferir publish/subscribe; evitar `server.update/refresh` e `recordWatch` sem filtro (auto-refresh).
  - `angular-providers.md`: tipos de Angular Provider suportados no formulário: **Directive, Factory, Service**; "consider using services over factories" para facilitar migração a ECMAScript 6+. (Não há tipo "Component" listado.)
  - `properties-service-portal.md`: **`glide.sp.debug`** ("Enable debug runtime information", default `false`) controla `$compileProvider.debugInfoEnabled`; sem ele, segundo a doc do jqLite (`scope()` "requires Debug Data to be enabled"), `angular.element($0).scope()` (usado em `widget-troubleshooting-guide.md`) pode não retornar o escopo; `{{data|json}}` no HTML é a alternativa citada para inspecionar `data`.
- **AngularJS 1.x:**
  - **Por que `controllerAs`/`c.`:** scopes filhos herdam **prototipicamente** do pai (guia de scope); `ng-if`, `ng-repeat`, `ng-switch`, `ng-include` criam escopo filho. Atribuir um primitivo a `name` num filho **sombreia** a propriedade do pai; com `c.name` (objeto) a escrita vai ao objeto compartilhado (regra "sempre ter um ponto no ng-model").
  - **Digest:** `$apply` executa a expressão e roda `$digest` a partir do root; `$digest` re-verifica os watchers até estabilizar (erro `Maximum iteration limit exceeded` após 10 iterações). `ng-click`, `$http`, `$timeout`, `$interval` já chamam `$apply`; callbacks de jQuery/`setTimeout`/libs de terceiros **não**.
  - **Performance de watchers:** `$watch` por referência (barato) × `$watchCollection` (raso) × `$watch(…, true)` (por valor, caro); watch functions não devem tocar o DOM. Dados estáticos → one-time `{{::c.data.x}}`.
  - **Controller guide:** "Do not use controllers to: manipulate DOM, format input, filter output, share code or state across controllers (use services)" — alinha com Angular Providers do SN.
  - **Ciclo de vida:** `scope.$on('$destroy', …)` para cancelar `$interval`/`$timeout`/listeners. O Cool Clock (d3-02) usa `$timeout(tick, 1000)` recursivo sem cancelamento.
  - Hooks de componente (`$onInit`, `$onDestroy`, `$postLink`) existem em controllers de diretivas/componentes do AngularJS; se o controller de widget do SN os invoca — A CONFIRMAR (a doc ServiceNow lida não menciona).

### 🔎 Impacto no code review
- **CS — Minor:** propriedades/métodos publicados em `$scope` (em vez de `c`) para a View; `$scope` injetado só quando necessário (`spUtil.recordWatch/update/refresh`, `$on`, `$watch`) e não usado → remover (doc: "Remove unused Angular Providers from client script").
- **CS — Major:** `c.server.update()`/`server.refresh()` em loop/auto-refresh ou `recordWatch` sem filtro (`general-guidelines-developing-widgets.md`); tratar `Promise` com `.then`, e não assumir `c.data` atualizado imediatamente após a chamada.
- **CS — Major:** `$timeout`/`$interval`/listeners criados no controller sem limpeza em `$destroy`.
- **CS/H — Minor:** `ng-model` em primitivo no `$scope` dentro de `ng-if`/`ng-repeat` (sombreamento); usar `c.data.x`.
- **SS/CS — Info:** não esperar binding server↔client; o `c.options` é read-only; alterar `data` no cliente sem enviar via `input` não persiste.
- **Info:** AngularJS EOL (jan/2022) — evitar novas dependências AngularJS de terceiros/módulos e avaliar Embeddables para componentes novos (`embeddables-service-portal.md`).
