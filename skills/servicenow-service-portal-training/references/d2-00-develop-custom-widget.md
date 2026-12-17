# Dia 2 · Cap. 2 — Develop Custom Widgets

## 2. Develop Custom Widget

## What is a Widget REALLY?

- A Widget is *technically* an AngularJS Directive
- Consists of 4 main parts
  - HTML (View)
  - CSS-SCSS (specific to the Widget)
  - Client Script (Controller)
  - Server Script (e.g. GlideRecord, GlideSystem, REST Messages)

AngularJS:

```javascript
angular.module('myWidget', [])
.controller('myWidgetController', ['$scope', '$http', function($scope, $http) {
    $scope.incidentList=[];
    $http.get('/dataSource').then(function successCallback(response) {
        $scope.incidentList=response;
    });
}])
.directive('myWidget', function() {
    return {
        restrict: 'E',
        templateUrl: 'my-widget-html.html'
    };
});
```

Original HTML:

```html
<!--Original HTML-->
<div ng-app="myWidget">
  <div ng-controller="myWidgetController as c">
    <my-widget></my-widget>
  </div>
</div>
```

> 📷 Imagem: código AngularJS (module/controller/directive) com seta vermelha "AngularJS" e, sobreposto, o "Original HTML" com `ng-app` e `ng-controller`.

A Service Portal Widget is tightly coupled to a Server Script (through a wrapper of the above $http service), this makes communication required between Client/Server simpler. It also allows you to utilize the full power of server-side data and ServiceNow APIs without the requirement of GlideAjax.

## Before Developing a Custom Widget

- Review the **Widget Library** on Docs to see if a Widget already exists
- Base system Widgets are **read-only** to benefit from future updates
- Create a custom Widget when base system Widgets do not meet your needs
  - **Clone** an existing Widget and give it a new name and id
  - **Create** a new Widget to begin from scratch
  - **Embed** an existing Widget so your new Widget benefits from any future upgrades to the base system Widget

> 📷 Imagem: página "Widget library" da documentação, com nota de que widgets base são somente leitura (widgets clonados são considerados custom e não recebem atualizações futuras) e listas de widgets: Example widgets (Announcements, Approvals, Approval Info, Approval Record, Breadcrumbs, Breakout Game, Calculator, Carousel, Cool Clock, Header menu, Hello World, HTML, Icon Link, Icon menu list...), Service Catalog widgets (Catalog Content, Catalog Homepage Search, Recent & Popular Items, Request Fields, Requested Items, Requests and Approvals, SC Catalog Item, SC Categories, SC Category Page, SC Order Guide, SC Popular Items, SC Save Bundles, SC Saved Carts, SC Scroll to top...) e Knowledge Management widgets (KB also in Category, KB Article Comments, KB Article Page, KB Categories, KB Category Page, KB Knowledge Bases, KB Most Viewed, KB News, KB Search, KB Top Rated, KB View, KB View 2).

It is considered best practice to use a base system Widget wherever possible. When a new Widget is created, a record is created in the **sp_widget** table.

There are two options for cloning a Widget:

1. Open an existing Widget in the *Widget Editor* and select **Clone "widget_name"** on the Context menu.
2. Open an existing Widget from the *Widgets* Module on the Application Navigator and select the **Clone Widget** button.

## Pontos-chave para code review (pt-BR)

- Um widget é tecnicamente uma diretiva AngularJS composta por HTML, CSS/SCSS, Client Script (controller) e Server Script.
- O Client Script e o Server Script do widget são acoplados (wrapper do `$http`), dispensando GlideAjax para obter dados server-side.
- Antes de criar um widget custom, verificar a Widget Library: usar widget base sempre que possível (melhor prática).
- Widgets base são somente leitura; para customizar, clonar (perde atualizações futuras), criar do zero ou embutir (embed) o widget base para herdar upgrades.
- Widgets são armazenados na tabela `sp_widget`.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `.../general-guidelines-developing-widgets.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `.../t_CloneAndEditAWidget.md` (2026-09-10); `.../create-new-widget.md` (2026-09-10); `.../service-portal-widgets.md` (2026-09-10); `.../widget-showcase.md` (2026-09-10); `.../c_NestedWidgets.md` (2026-09-10); `.../angular-providers.md` (2026-09-10); `.../widget-dependencies.md` (2026-09-10); `.../c_WidgetInstanceOptions.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10); `.../widget-troubleshooting-guide.md` (2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../adv-widget-tutorial.md` (2026-09-10); `.../properties-service-portal.md` (2026-09-10); `.../client-script-reference.md` (2026-09-10); `.../sp-diagnostic-tool.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/directive, /guide/di, /guide/controller, /guide/bootstrap, /guide/production, /guide/expression, /api/ng/service/$http, /misc/version-support-status (fonte ngdoc em github.com/angular/angular.js).

### ✅ Confirmado / atualizado na documentação oficial
- Widgets "executam um comportamento dentro de uma página, como diretivas Angular"; "do ponto de vista do AngularJS, widgets são essencialmente um *superset* de uma diretiva" (widget-dev-guide, sp-what-to-know).
- Partes obrigatórias: **HTML template, Client script, Server script**. Opcionais: **Link function, Option schema, Angular Providers, Dependencies**. CSS/SCSS existe no registro (o modelo do widget expõe `css` = "saída compilada do campo SASS"), mas a doc não o lista como "parte" obrigatória.
- Globais: servidor → `input`, `options`, `data`; `input` é `undefined` até o client chamar `c.server.update()`; `data` vai ao client como JSON. Client → `c.data`, `c.options` (**somente leitura**), e `this.server.get([Object])`, `this.server.update()`, `this.server.refresh()` (todos retornam **Promise**). `c` é o nome padrão do *controller as* e pode ser alterado. Após `server.update()` o `data` do client é **sobrescrito** pelo do servidor.
- Antes de criar: usar widgets base; **base é read-only**; clone vira *custom* e perde upgrades; **embed** reaproveita funcionalidade sem duplicar código e permite passar parâmetros (guideline "Embed a widget rather than clone").
- Clonar: Widget Editor (Service Portal Configuration) → selecionar widget → menu da lista no header → **Clone "nome"**; o **widget ID** é gerado a partir do nome; *Create test page* cria página de teste; *Enable Preview* (ícone de olho) mostra preview.
- Novo widget: Widget Editor → **Create a new widget**; templates básicos de HTML/client/server vêm prontos. Editor: registro em **`sp_widget`**; é uma "aplicação em página inteira, tipo IDE".
- Embed (c_NestedWidgets): HTML `<widget id="widget-cool-clock" options='{...}'></widget>`; server `data.w = $sp.getWidget('widget-cool-clock', opts)` + `<sp-widget widget="data.w">`; client `spUtil.get('widget-cool-clock').then(...)` + `<sp-widget widget="c.myClockWidget">` (injetar `spUtil` na função do client script).
- A Widget Library tem categorias Example, Service Catalog, Knowledge Management, Service Status, Service Portal configuration, List and form e Search widgets e "não é uma lista definitiva".

### ⚠️ Divergências, defasagens ou erros do treinamento
- **"4 partes principais" (HTML, CSS-SCSS, Client, Server)**: a doc define 3 obrigatórias + 4 opcionais (Link function, Option schema, Angular Providers, Dependencies) — o slide omite as opcionais.
- **Código AngularJS do slide**: `$scope.incidentList = response;` está errado para `$http` — o objeto de resposta tem `data` (`response.data`); a doc do `$http` descreve o objeto de resposta com `data`, `status`, `headers`, `config`, `statusText`. Também `module/controller/directive` + `ng-app`/`ng-controller` **não** são escritos num widget: o Service Portal já é a aplicação Angular; o widget fornece HTML + client script (controller `c`) + server script. Dependências Angular extras entram via **Angular Provider/Dependency**, não por `angular.module(...)`.
- **"Wrapper do `$http`"**: a doc lida não afirma isso; diz apenas que `server.get/update/refresh` retornam Promise. (conhecimento do treinamento — A CONFIRMAR)
- **"Dispensa GlideAjax"**: correto para dados do widget, mas a diretriz oficial é usar `server.update()` **só quando necessário** (retorna o widget inteiro); para atualizações subsequentes usar `server.get` + `input.action` ou **Scripted REST** chamando script includes.
- **Opção de clone nº 2 ("Widgets module > Clone Widget button")**: não consta nos docs lidos (só o menu *Clone "nome"* no Widget Editor). (A CONFIRMAR)
- **Embed "beneficia de upgrades"**: válido, mas a doc ressalva que embutir traz **todos os scripts** do widget embutido; para só um trecho, criar **directive** (Angular Provider) em vez de embutir um widget complexo.
- A lista de widgets do slide (Hello World etc.) é só uma amostra: a Widget Library atual agrupa também *Service Status*, *Service Portal configuration*, *List and form* e *Search widgets* — não tratá-la como completa.

### ➕ Complementos (não cobertos no material)
- **ServiceNow — clone de widget com `ng-template`:** é preciso clonar manualmente o template e renomear a referência (ex.: header menu usa `menuTemplate`; o clone precisa de `menuTemplateCopy`).
- **ServiceNow — guidelines oficiais:** (1) estado padrão/demo data para widget sem opções; (2) limitar dados (`setLimit`, `options.limit || 100`); evitar anexos grandes, auto-refresh (`server.update()/spUtil.update()/server.refresh()/spUtil.refresh()` repetidos) e `recordWatch` sem filtro; (3) usar **service/factory** para compartilhar estado; (4) **publish/subscribe** em vez de `$broadcast`/`$rootScope`; (5) remover Angular Providers não usados da função do client; (6) **não usar `<script>` inline** no HTML — criar **ng-template** relacionado; (7) SCSS variables, mobile (evitar mouse-over), i18n com `${}`/`gs.getMessage()`.
- **ServiceNow — Angular Providers:** tipos **Directive, Factory, Service** (preferir *service* para facilitar migração para ES6+); associar o provider ao widget (related list *Angular Providers*) e injetar pelo nome na função do client script (`function(formatterFactory){ var c = this; ... }`).
- **ServiceNow — Dependencies:** pacote de JS/CSS Include; campos *Include on page load* e *Angular module name* (módulo injetado na app Angular do portal); carregadas de forma assíncrona; manter pequenas.
- **ServiceNow — segurança de widget:** *Public*, *Roles* e **Public Table Allow List**; chamar `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` antes de `GlideRecord(options.table)`/`GlideRecordSecure(options.table)`.
- **ServiceNow — APIs de widget:** client `spUtil`, `spModal`, `spAriaUtil`, `spContextManager`; server `GlideSPScriptable` (`$sp`), `GlideSPSearchAnalytics`, `SPScriptedFacet(Service)`, `SPSEOUtilsSNC`, `SPWidgetAccessControl`. `g_form` **não** pode ser usado no controller do widget.
- **ServiceNow — server script ES12:** habilitável (aplicações ES5 Standards/Compatibility) ou padrão com JavaScript mode ES12.
- **ServiceNow — depuração:** widget context menu (*Log to console: $scope.data / $scope*), `$sp.log()` (grava em `sp_log` para `admin`/`sp_admin`), campo `active=false` para isolar widgets, *Show Widget Customizations*; propriedade `glide.sp.debug` controla `$compileProvider.debugInfoEnabled` (padrão **false**).
- **AngularJS 1.x — diretiva:** `restrict` padrão é `EA`; `templateUrl` carrega o template; **isolate scope** (`scope: {}`) para componentes reutilizáveis. Exemplo mínimo e correto de directive para Angular Provider:
  ```js
  function myBadge() {
    return { restrict: 'E', scope: { label: '@' }, template: '<span class="label label-info">{{label}}</span>' };
  }
  ```
- **AngularJS 1.x — resposta `$http`:** use `response.data`; `.success()/.error()` não existem mais no código-fonte atual (apenas `.then/.catch`).
- **AngularJS 1.x — DI e minificação:** anotação inline array/`$inject` é a forma segura; "implicit annotation" por nome de parâmetro quebra ao minificar e `ng-strict-di` a proíbe. No widget, a função do client script recebe providers pelo **nome do parâmetro** (ex.: `function(spUtil, $timeout)`), o que a doc oficial do Service Portal exemplifica; evitar renomear.
- **AngularJS 1.x — performance:** `ng-model-options="{debounce: 250}"` com `ng-change="c.server.update()"` (tutorial oficial); `{{::c.data.x}}` (one-time binding) para valores estáticos; `$compileProvider.debugInfoEnabled(false)` em produção (o portal já expõe isso via `glide.sp.debug`).
- **AngularJS 1.x — controller:** não manipular DOM no controller (só lógica); DOM → *link function* ou directive (https://docs.angularjs.org/guide/controller).
- **AngularJS EOL:** suporte oficial **terminou em jan/2022** (https://docs.angularjs.org/misc/version-support-status). Os docs Brazil do Service Portal continuam descrevendo widgets com AngularJS e Bootstrap (3.3.6 em portal-css), sem declarar a versão do AngularJS; **Embeddables** (UI Builder) são citados como forma de reutilizar componentes "sem reconstrução em AngularJS".

### 🔎 Impacto no code review
- **CS:** `$http` direto no client script para dados do próprio widget (em vez de `server.get/update`) → Minor/Major conforme o caso; para dados de outros recursos, preferir Scripted REST + script include (diretriz oficial). Verificar uso de `response.data`.
- **CS:** `server.update()` em loops/auto-refresh/`ng-change` sem debounce → Major (diretriz oficial de performance).
- **CS/LF:** sem `ng-app`, `angular.module(...)` ou DOM no controller; DOM só em link function (LF).
- **H:** sem `<script>` inline; usar **ng-template** (Minor). Evitar `ng-app`/`ng-controller` no HTML do widget (conhecimento geral — A CONFIRMAR).
- **AP/D:** providers/dependencies não usados removidos; preferir *service* (Info); módulos Angular só via Dependency com *Angular module name*.
- **SS:** `setLimit`, `options` com defaults, `input.action` para ramificar; chamada a `SPWidgetAccessControl` quando widget público com `options.table` (Blocker/Major se público sem controle).
- **Clone vs embed:** clone de widget base só quando necessário; documentar por quê. Embed de widget complexo para reutilizar só um trecho → sugerir directive.
- **I:** strings via `${}`/`gs.getMessage()` (Minor).
