# Dia 2 · 2.4 Widget Structure

## HTML

- There are free form builders available online
- Design your form, then copy/paste the code into the **HTML template**

> 📷 Imagem: demo de form builder ("Drag & Drop components" / "Your Form" – "Rate the Indiana Jones Movies"). Setas indicam "Drag and drop" de componentes (abas Input, Radios / Checkboxes, Select, Buttons, View HTML, About) e "Right-click to customize" (ID / Name: movie, Label Text, Options, Values, Input Size: Large, Save/Cancel). À direita, aba "View HTML" com "Rendered source of your form:" mostrando HTML Bootstrap (`<form class="form-horizontal">`, `<fieldset>`, `<legend>Rate the Indiana Jones Movies</legend>`, `<select id="movie" name="movie" class="form-control">` com options "IJ and the Raiders of the Lost Ark", "IJ and the Temple of Doom", "IJ and the Last Crusade", "IJ and the Kingdom of the Crystal Skull"). Ícone "Demo".

There are quite a few free online form builders available online *(e.g. bootsnipp.com/forms and formden.com/form-builder/)*.

## Bootstrap Components

- Bootstrap offers their own prebuilt components and glyphicons
- Navigate to getbootstrap.com/docs/3.3/components/
- Select an item on the right-navbar to learn how to use the item
- Copy/paste/modify the code into the HTML Template

> 📷 Imagem: site Bootstrap, página "Components" (menu Getting started, CSS, Components [destacado], JavaScript, Customize) com seção Glyphicons ("Available glyphs") e navbar lateral direita destacando "Dropdowns" (Example, Alignment, Headers, Divider, Disabled menu items), além de Button groups, Button dropdowns, Input groups, Navs, Navbar, Breadcrumbs, Pagination, Labels, Badges, Jumbotron. Ícone "Demo".

Prebuilt Bootstrap components provide commonly used interface elements that can be brought into your code instead of creating the element from scratch. The components are implemented as CSS classes, which must be applied to HTML elements.

## AngularJS

- Once the HTML is written, AngularJS brings it to life
- AngularJS is
  - A framework
  - Extends HTML with new attributes called **Directives**
    - Script an element's behavior
  - Binds data to HTML with **Expressions**
  - Client-side
  - Compatible with both desktop and mobile browsers
- AngularJS v1.5 is the currently loaded version in the platform

> 📷 Imagem: logotipo AngularJS by Google.

HTML is a language that creates static documents. AngularJS allows you to make HTML dynamic.

AngularJS is already loaded in ServiceNow.

## Pontos-chave para code review (pt-BR)

- O HTML do widget pode ser montado a partir de form builders online e de componentes Bootstrap (classes CSS aplicadas a elementos HTML) em vez de criar elementos do zero.
- Bootstrap 3.3 (docs 3.3/components) é a referência para componentes e glyphicons.
- AngularJS torna o HTML dinâmico via Directives (comportamento de elementos) e Expressions (binding de dados).
- AngularJS v1.5 é a versão carregada na plataforma; não é necessário carregá-lo novamente.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `portal-css.md` (2026-09-10); `c_CoreConcepts.md` (2026-09-10); `unsupported_client_scripts.md` (2026-09-10); `general-guidelines-developing-widgets.md` (2026-09-10); `widget-dependencies.md` (2026-09-10); `adv-widget-tutorial.md` (2026-09-10); `angular-providers.md` (2026-09-10); `c_WidgetLocalization.md` (2026-09-10); `c_NestedWidgets.md` (2026-09-10); `widget-troubleshooting-guide.md` (2026-09-10). AngularJS (ngdoc/código-fonte no GitHub angular/angular.js): https://docs.angularjs.org/misc/version-support-status; https://docs.angularjs.org/guide/directive; https://docs.angularjs.org/guide/expression; https://docs.angularjs.org/guide/security; https://docs.angularjs.org/api/ng/directive/ngBind.

### ✅ Confirmado / atualizado na documentação oficial
- Widgets são desenvolvidos "using AngularJS, Bootstrap, and the ServiceNow API"; o **HTML template é componente obrigatório** e exige conhecimento de AngularJS para exibir e coletar dados, ligar variáveis do client script ao markup (`c.data...`) e coletar input do usuário (widget-dev-guide). Usar componentes Bootstrap é **opcional** ("Optionally, you can build on the Bootstrap template…").
- **Bootstrap 3.3.6**: "If no other CSS is defined, all elements use Bootstrap version 3.3.6 defaults" (portal-css). Helpers de visibilidade como `visible-lg`/`hidden-md` são citados para containers do portal. Logo, a referência `getbootstrap.com/docs/3.3/` do slide continua coerente (Bootstrap 3, glyphicons).
- Service Portal = framework (APIs, **Angular services, directives**, ferramentas) + portal (páginas) (c_CoreConcepts).
- Client controller do widget é um **controller Angular completo**: `angular`, `jQuery`, `document`, `window` etc. (bloqueados em client scripts de formulário/catálogo) **podem ser usados** no widget (unsupported_client_scripts).
- Dependências externas (JS/CSS/módulos Angular de terceiros) entram via registro **Dependencies** (campo `Angular module name` quando o JS é um módulo Angular; opção `Include on page load`); são carregadas assincronamente; quanto mais dependências, mais o widget baixa (widget-dependencies). O próprio AngularJS **não** precisa de dependency.
- Diretivas customizadas/serviços/factories vão em **Angular Providers** (código "anonymous, without being appended to a specific module") — não em `<script>` no HTML; a doc manda **evitar `<script>` inline** e usar o registro **Angular ng-template** (general-guidelines, adv-widget-tutorial).
- Internacionalização no HTML: `${texto}` (equivale a `${gs.getMessage("texto")}`), mensagens em `sys_ui_message` (c_WidgetLocalization).
- Embed de widget no HTML: `<widget id="widget-cool-clock" options='{"zone":"..."}'></widget>` (c_NestedWidgets).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "AngularJS v1.5 is the currently loaded version". **A documentação oficial lida (Brazil, 2026-09-10) não declara a versão do AngularJS** usada pelo Service Portal; apenas cita "AngularJS" genericamente e links para docs.angularjs.org. Não afirmar "1.5" em review sem checar na instância (`angular.version` no console) — (conhecimento geral AngularJS — A CONFIRMAR).
- Slide: AngularJS "é um framework ... compatível com desktop e mobile" — válido, porém omite que **AngularJS está em EOL desde 01/01/2022** ("AngularJS support has officially ended as of January 2022", version-support-status). A própria ServiceNow aponta **Embeddables** (componentes UI Builder reutilizáveis em páginas Service Portal) como forma de reaproveitar componentes "without requiring an AngularJS rebuild" (widget-dev-guide).
- Slide: Bootstrap 3.3.6 confirmado, mas Bootstrap 3 também é uma versão fora de suporte upstream (conhecimento geral — A CONFIRMAR); novas telas devem evitar depender de recursos além do 3.x.
- Slide: copiar HTML de form builders externos (bootsnipp/formden): o HTML gerado usa `name`/`id` e `<form class="form-horizontal">` sem `ng-model`/`ng-submit`; é preciso adaptar (`ng-model="c.data.campo"`, `ng-click`/`ng-submit="c.fn()"`), senão nada chega ao controller (conhecimento geral AngularJS — A CONFIRMAR). Também não são fontes oficiais e podem trazer CSS/JS externos.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** preferir **diretiva** (via Angular Provider) a embutir widget complexo quando só se precisa de um trecho de UI; preferir embed a clonar (general-guidelines).
- **ServiceNow:** a doc de troubleshooting alerta que remover os Angular Providers padrão de um widget base (ex.: `scToggleData`, `scBindHtmlCompile` no SC Catalog Item) causa comportamento inesperado.
- **ServiceNow:** acessibilidade/mobile: evitar eventos de mouse-over; usar variáveis SCSS e nomes de variáveis para cores; envolver strings com `${}` (general-guidelines).
- **AngularJS 1.x:** normalização de diretivas — `x-`/`data-` são removidos, `:`/`-`/`_` viram camelCase; **boa prática: usar forma com traço** (`ng-bind`) e preferir diretivas por **elemento/atributo** a comment/class (guide/directive). Prefixe diretivas próprias para evitar colisão (ex.: `acmeCategoryIcon`).
- **AngularJS 1.x:** expressões **não têm controle de fluxo nem acesso a `window`/`document`**; use funções do controller (`$window` etc.) e `ng-if`/`ng-repeat` no template (guide/expression). `ng-bind` (ou `ng-cloak`) evita o flash de `{{ }}` cru (ngBind).
- **AngularJS 1.x:** `ng-bind-html` sanitiza via `$sanitize` (requer ngSanitize) ou valor confiável via `$sce.trustAsHtml` (ngBind); o guia de segurança alerta contra **gerar templates AngularJS no servidor com conteúdo do usuário** — risco de template/expression injection (guide/security).
- **AngularJS 1.x:** com `controller as`, os bindings sempre têm ponto (`c.data.x`), evitando mascaramento por herança de scope (doc `ngController`).

### 🔎 Impacto no code review
- **Minor (H):** HTML colado de form builder sem `ng-model`/handlers ou com `<script>` inline → usar ng-template/Provider (doc sustenta o "evitar `<script>`").
- **Minor (D/H):** carregar AngularJS/jQuery/Bootstrap via dependency sem necessidade (já presentes; Bootstrap 3.3.6 por padrão).
- **Info (H):** não declarar versão do AngularJS em comentários/PRs sem validar; registrar a dívida técnica do AngularJS EOL ao propor novas telas (considerar Embeddables).
- **Major (SS/H):** conteúdo vindo do usuário injetado em HTML compilado pelo Angular (`ng-bind-html` com `$sce.trustAsHtml`) sem sanitização — baseado em guide/security do AngularJS (severidade = julgamento do revisor, a doc ServiceNow não gradua).
- **Info (C/H):** conferir se classes Bootstrap usadas existem no 3.3.6 (glyphicons, `visible-*`/`hidden-*`).
