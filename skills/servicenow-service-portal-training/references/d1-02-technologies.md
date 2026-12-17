# Dia 1 · 1.2 Technologies

## Technologies

### Technologies Used With Service Portal

| Coluna 1 | Coluna 2 |
|---|---|
| ServiceNow's APIs | Javascript |
| Angular JS | — Lodash/Underscore (JS Library) |
| — Version 1.5 | CSS + Sass = SCSS |
| Bootstrap | HTML |
| — UI Bootstrap (JS Library) | Font Awesome |
| — Version 3.3.6 | |

- **AngularJS** – originally written by Google developers, it is a library written in JavaScript that extends HTML with new attributes called 'Directives'.
- **Bootstrap** – originally written by Twitter developers, it is a collection of tools for creating websites with a mobile-first approach. Client-side web framework containing HTML- and CSS-based design templates for typography, forms, buttons, navigation components, as well as optional JavaScript extensions.
- **JavaScript** – popular programming language used to affect the behavior of a webpage.
- **CSS** – *Cascading Style Sheets* is a style sheet language used for describing the presentation of a document written in a markup language. CSS saves a lot of work as style definitions can be applied to multiple web pages.
- **CSS-Sass** – *Syntactically Awesome Stylesheets* is an extension of CSS that allows the use of variables, nested rules, mixins, inline imports, and more. Syntax differs from CSS in that it adheres to a strict indentation strategy vs. the use of braces and semi-colons to separate the style definitions.
- **CSS-SCSS** – *Sass CSS* builds on existing CSS syntax. Braces and semi-colons are used, it does not care about indentation, and includes all of the added Sass features. In other words, SCSS is Sass minus the strict syntax.
- **HTML** – *Hyper Text Markup Language* is the standard markup language used to create web pages. In combination with CSS and JavaScript, HTML is a cornerstone technology not only to create web pages, but to create user interfaces for mobile and web applications as well.

> 📷 Imagem: logotipos de AngularJS, Bootstrap, JavaScript, CSS3, Sass, SCSS e HTML5 ao lado de cada descrição.

## Pontos-chave para code review (pt-BR)

- Stack do Service Portal: APIs ServiceNow, AngularJS 1.5, Bootstrap 3.3.6 (UI Bootstrap), JavaScript (Lodash/Underscore), HTML, CSS/SCSS e Font Awesome.
- AngularJS estende o HTML com atributos chamados "Directives"; widgets devem seguir esse modelo (AngularJS 1.x, não versões modernas).
- Estilos usam SCSS (sintaxe com chaves e ponto e vírgula, sem indentação estrita), com variáveis, regras aninhadas, mixins e imports.
- Bootstrap segue abordagem mobile-first (templates para tipografia, formulários, botões e navegação).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/portal-css.md` (last_updated 2026-09-10); `.../c_CMSAndSP.md` (2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../c_CoreConcepts.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../unsupported_client_scripts.md`; `.../scss-primer.md` (2026-09-10); `.../c_CustomCSS.md` (2026-09-10); `.../properties-service-portal.md` (2026-11-19); `.../font-icons-dependency.md` (2026-09-10); AngularJS: https://raw.githubusercontent.com/angular/angular.js/master/README.md, .../CHANGELOG.md, .../docs/content/guide/introduction.ngdoc, .../docs/content/guide/directive.ngdoc, .../docs/content/guide/production.ngdoc, .../docs/content/guide/security.ngdoc, .../src/ng/compile.js

### ✅ Confirmado / atualizado na documentação oficial
- **Bootstrap 3.3.6 confirmado**: "se nenhum outro CSS for definido, todos os elementos usam os defaults do Bootstrap **versão 3.3.6**" (portal-css). Classes helper/responsive do BS3 (`visible-lg`, `hidden-md`) podem ser usadas em qualquer campo de CSS do portal para mostrar/ocultar containers.
- Stack declarada pela doc: widgets são desenvolvidos com "AngularJS, Bootstrap e a ServiceNow API" (widget-dev-guide); o framework é um conjunto de APIs, Angular services, directives e ferramentas (c_CoreConcepts); recursos de apoio: Twitter Bootstrap, CSS3 Flexbox e AngularJS (sp-what-to-know).
- Widgets são "essencialmente um superset de uma Angular directive" (sp-what-to-know); client controllers de widget são **controllers Angular completos** e não estão sujeitos à lista de globals não suportados dos client scripts de formulário (`angular`, `jQuery` etc.): "Use jQuery and Angular as needed" (unsupported_client_scripts).
- SCSS: "todo CSS válido é SCSS válido"; variáveis `$`, nesting, operadores (`+ - * / %`), mixins (`@mixin`/`@include`) e funções custom (`@function`) são suportados no compilador do portal, **mas nem todas as funções Sass existem** (ex.: `complement`, `invert`, `opacify`, `fade-in/out`, `transparentize`, `change-color`, `str-*`, `to-upper-case`, `random` estão como *Availability: No*) (scss-primer).
- Tema: campo **Turn off SCSS compilation** envia CSS puro ao cliente; **CSS variables** do tema aceita apenas variáveis (ex.: `$sp-logo-margin-x: 15px !default;`); regras CSS vão em **CSS Includes**, onde "desde Madrid, Sass e LESS podem ser usados" (c_CustomCSS).
- Propriedade `glide.sp.theme.parse_scss` (padrão `true`): carrega SCSS compilado como links para melhorar page views repetidos; `false` incorpora inline (properties-service-portal).
- A documentação ServiceNow ainda referencia AngularJS (`docs.angularjs.org/guide`) como referência de aprendizado (sp-what-to-know, c_CMSAndSP).

### ⚠️ Divergências, defasagens ou erros do treinamento
- **AngularJS 1.5**: a doc Brazil lida **não informa a versão** do AngularJS embarcado (apenas "AngularJS"). O número 1.5 do slide não pôde ser confirmado nem refutado (A CONFIRMAR — verificar em runtime com `angular.version.full` no console do portal).
- **Lodash/Underscore, UI Bootstrap e Font Awesome** citados no slide não aparecem nos docs lidos (A CONFIRMAR). Sobre Font Awesome, a doc só mostra como incluir *font icons* (ex.: Material Icons) via CSS em `sp_css` + Dependency, avisando que "CSS incluído como dependência de widget **não é escopado** e pode afetar outro CSS da página" (font-icons-dependency).
- **Bootstrap 3.3.6** foi confirmado, mas está em fim de vida na comunidade Bootstrap (conhecimento geral — A CONFIRMAR); não adotar classes de BS4/BS5 (ex.: `d-none`, `ml-2`) esperando que funcionem.
- **AngularJS está em EOL desde jan/2022** (README oficial); o slide não menciona. O CHANGELOG mostra 1.8.3 (2022-04-07) como última versão.
- Slide: "Sass: sintaxe com indentação estrita; SCSS: chaves" — correto, porém a doc do portal só documenta **SCSS**; não há doc lida sobre arquivos em sintaxe indentada.
- Slide cita só "APIs ServiceNow"; a doc inclui ainda server-side JavaScript como parte do modelo (c_CMSAndSP: "AngularJS, server-side JavaScript, HTML e CSS").

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - **Embeddables**: componentes UI Builder que podem ser embutidos em páginas do portal, sites externos e outras interfaces, reutilizando componentes "sem reconstrução em AngularJS" (widget-dev-guide) — caminho oficial para novas UIs fora do modelo AngularJS.
  - `glide.sp.debug` (padrão `false`) controla `$compileProvider.debugInfoEnabled`; mantê-lo desligado melhora a performance (properties-service-portal).
  - Widgets Angular Providers e Dependencies permitem incluir módulos Angular e JS/CSS de terceiros (widget-dev-guide); CSS de dependência não é escopado.
- **AngularJS 1.x:**
  - *Directives* ensinam sintaxe nova ao navegador: data binding `{{}}`, ng-repeat/ng-show/ng-if, forms/validação, eventos e componentes reutilizáveis (introduction.ngdoc).
  - **Normalização**: `data-` e `x-` são removidos e nomes com `-`, `:` ou `_` viram camelCase (`data-ng-bind` ≡ `ngBind`); boa prática: usar a forma com hífen e preferir diretivas por **tag e atributo**, não por comentário/classe (directive.ngdoc). `restrict` padrão é `'EA'` (compile.js).
  - Em produção, `$compileProvider.debugInfoEnabled(false)` remove dados de debug (`ng-scope`, `ng-binding`) com ganho de performance; `angular.reloadWithDebugInfo()` reativa no console. Também é possível `commentDirectivesEnabled(false)` e `cssClassDirectivesEnabled(false)` (production.ngdoc) — no Service Portal essas flags são controladas pela plataforma; não tente reconfigurá-las em widgets (conhecimento geral AngularJS — A CONFIRMAR).
  - Segurança: AngularJS faz *contextual escaping* via `$sce`; `$sce.trustAsHtml` com dado não confiável é perigoso, e `ngSanitize.$sanitize` limpa HTML (security.ngdoc).
  - Componentes: `module.component()` existe em `$compileProvider` e controllers têm hooks `$onInit`/`$onDestroy` (compile.js); que isso esteja disponível no runtime do portal depende da versão embarcada (conhecimento geral AngularJS — A CONFIRMAR).

### 🔎 Impacto no code review
- Estilos: preferir **variáveis SCSS do tema** e classes Bootstrap 3 (não BS4/5); evitar funções SCSS marcadas como não disponíveis no compilador do portal (C — Minor).
- Não assumir libs (Lodash/Font Awesome/UI Bootstrap) sem confirmar na instância; dependência nova deve entrar por **Dependency** (D) com atenção ao CSS não escopado (Minor).
- Para novas features avaliar embeddables/UI Builder em vez de aprofundar investimento em AngularJS EOL (Info).
- `ng-bind-html`/`$sce.trustAsHtml` com dados do servidor ou do usuário: sinalizar (H/CS — Major se o dado for não confiável; embasado em security.ngdoc).
