# Dia 4 · 6.2 AngularJS Directives

## Angularjs Directives

## AngularJS: Directives

- Attach behavior to an element
- AngularJS provides a set of **built-in** Directives
  - Begin with the prefix **ng-**
  - Example: *ng-click, ng-mouseover, ng-hide, ng-show*

```html
<p ng-show="registration.select_event.$invalid">Information is required.</p>
```

- Consider beginning each new AngularJS directive on a separate line
  - Eliminates scrolling right to create/maintain many directives
  - Example:

```html
Enter your name: <input type="text"
   ng-model="c.data.sometext"
   ng-model-options="{debounce: 50}"
   ng-change="c.display()"/>
```

Just like visiting our Developer site to stay informed on ServiceNow's most current APIs and their methods, visit docs.angularjs.org/api/ng/directive to stay informed on the most current AngularJS directives.

## AngularJS Directives: ng-model

- Binds a form control *(e.g. input, select, textarea)* on the View to a property on the Model
- Input from an ng-model *(when user changes the value inside an input field)* overrides values initially set through the Client Script

HTML Template:

```html
<div>
  <input type="text" ng-model="c.data.msg1"/>
  <p>
    {{ c.data.msg1 }}
  </p>
  <p>
    {{ c.data.msg2 }}
  </p>
</div>
```

Client Script:

```javascript
function() {
  /* widget controller */
  var c = this;
  c.data.msg1='Hello';
  c.data.msg2='World';

  c.doSomething=function(){
    //do something...
  }
}
```

> 📷 Imagem: Setas vermelhas ligando `ng-model="c.data.msg1"` ao `c.data.msg1='Hello';` do Client Script, e `{{ c.data.msg1 }}` / `{{ c.data.msg2 }}` do HTML aos valores `c.data.msg1='Hello';` e `c.data.msg2='World';`.

ng-model can:

- Provide validation behavior (i.e. required, number, email, URL).
- Keep the state of the control (valid/invalid, dirty/pristine, touched/untouched, validation errors).
- Set related CSS classes on the element (ng-valid, ng-invalid, ng-dirty, ng-pristine, ng-touched, ng-untouched, ng-empty, ng-not-empty) including animations.
- Register the control with its parent form.

## AngularJS Directives: ng-click

- Use to specify custom behavior when an element is selected
- Usually used to execute a method from the Model
- Parameters can be passed to the method from the View

HTML Template:

```html
<div>
  <input type="text" ng-model="c.data.msg1"/>
  <input type="text" ng-model="c.data.msg2"/>
  <button ng-click="c.doSomething()">
    Combine!
  </button>
  <p>
    Combined message: {{ c.data.fullMsg }}
  </p>
</div>
```

Client Script:

```javascript
function() {
  /* widget controller */
  var c = this;

  c.data.msg1='Hello';
  c.data.msg2='World';

  c.doSomething=function(){
    c.data.fullMsg = c.data.msg1 + ' ' + c.data.msg2
  }
}
```

> 📷 Imagem: Seta vermelha ligando `ng-click="c.doSomething()"` do botão ao método `c.doSomething=function(){ ... }` no Client Script.

Another example:

```html
<button ng-click="count = count + 10">Increase by 10</button>
```

## AngularJS Directives: ng-hide/ng-show

- **ng-hide** hides its element when its expression evaluates as `true` or shows its element when its expression evaluates to `false`
- **ng-show** shows its element when its expression evaluates as `true` or hides its element when its expression evaluates to `false`

HTML Template:

```html
<div>
  <input type="text" ng-model="c.data.msg1"/>
  <input type="text" ng-model="c.data.msg2"/>
  <button ng-click="c.doSomething()">
    Combine!
  </button>
  <p ng-show="c.data.showMsg">
    Combined message: {{c.data.fullMsg}}
  </p>
</div>
```

Client Script:

```javascript
function() {
  /* widget controller */
  var c = this;

  c.data.msg1='Hello';
  c.data.msg2='World';
  c.data.showMsg=false;

  c.doSomething=function(){
    c.data.fullMsg = c.data.msg1 + ' ' + c.data.msg2;
    c.data.showMsg=true;
  }
}
```

> 📷 Imagem: Setas vermelhas ligando `ng-show="c.data.showMsg"` a `c.data.showMsg=false;` e `c.data.showMsg=true;` no Client Script.

Both Directives accept an expression that evaluates to `true/false`.

## AngularJS Directives: ng-if

- Removes the HTML element if the expression evaluates to false
- Syntax: **ng-if="expression"**

HTML Template (exemplo de breadcrumbs; captura em fonte muito pequena, reconstrução best-effort):

```html
<ul class="nav nav-pills nav-sm" aria-label="${Navigation breadcrumbs}">
  <li>
    <span><a ng-href="?id={{portal.homepage_dv}}">${Home}</a>
      <i aria-hidden="true" class="fa fa-chevron-right"></i></span>
  </li>
  <li ng-if="!c.expanded &amp;&amp; c.breadcrumbs &amp;&amp; c.breadcrumbs.length > 2">
    <span><a ng-click="c.expand()"><i class="fa fa-ellipsis-h" aria-hidden="true"></i></a>
      <i aria-hidden="true" class="fa fa-chevron-right"></i></span>
  </li>
  <li ng-if="!c.breadcrumbs"><span><a style="display: inline;" href/* [ilegível] */>{{page.title}}</a></span></li>
  <li ng-if="c.expanded || ((c.breadcrumbs.length > 2 &amp;&amp; $index > c.breadcrumbs.length-3) || (c.breadcrumbs.length <= 2))" ng-repeat="item in c.breadcrumbs track by $index">
    <span><a ng-if="!$last" ng-href="{{item.url}}">{{item.label}}</a>
      <a class="a-disabled" ng-if="$last" ng-href="{{item.url}}">{{item.label}}</a>
      <i aria-hidden="true" ng-if="!$last" class="fa fa-chevron-right"></i></span>
  </li>
</ul>
```

> 📷 Imagem: Seta vermelha apontando para o `ng-if="!c.expanded && c.breadcrumbs && c.breadcrumbs.length > 2"` com a anotação "Removes the element completely if these conditions are not met".

Different from ng-hide as it completely removes the element vs. changing its visibility.

## AngularJS Directives: ng-repeat

- Repeat a block of HTML a set number of times
- The set of HTML will be repeated once for each item in a Collection of data
  - The Collection must be an array or object

HTML Template:

```html
<div>
  <!-- your widget template -->
  <h2>
    Pending Expenses
  </h2>
  <div ng-repeat="exp in c.data.expenses">
    <p>
      Amount: {{exp.amount}}
      <br/>
      Approved: {{exp.approved}}
    </p>
  </div>
</div>
```

Client Script:

```javascript
function() {
  /* widget controller */
  var c = this;
  c.data.expenses=[
    { amount: 299, approved: true },
    { amount: 1001, approved: false },
    { amount: 750, approved: true },
    { amount: 400, approved: true }
  ]
}
```

> 📷 Imagem: Preview "Pending Expenses" listando 4 itens: Amount 299 / Approved true; Amount 1001 / Approved false; Amount 750 / Approved true; Amount 400 / Approved true.

You can also iterate over object properties using this syntax:

```html
ng-repeat="(key,value) in myObj"
```

There are a few limitations with this strategy however:

- JavaScript specification does not determine the order of keys returned. AngularJS relies on the order returned by the browser when running for key in myObj. Browsers generally follow the strategy of providing keys in the order they are defined.
- ng-repeat ignores object keys that begin with $.
- *orderBy* and *filter* do not work with objects and will throw errors if used with one.

If you encounter any of these limitations, the recommendation is to convert the object to an array that is sorted into your preferred order before providing it to ng-repeat.

If you have an collection of objects, the ng-repeat directive is perfect for making a HTML table, displaying one table row for each object, and one table column for each object property. You will have the opportunity to practice this in an upcoming lab.

## Pontos-chave para code review (pt-BR)

- Diretivas built-in começam com `ng-`; recomenda-se iniciar cada diretiva em linha separada para facilitar leitura e manutenção.
- `ng-model` liga controle de formulário a propriedade do Model; o valor digitado pelo usuário sobrescreve valores definidos no Client Script.
- `ng-click` deve executar métodos do Controller (ex.: `c.doSomething()`), podendo receber parâmetros da View.
- `ng-hide`/`ng-show` só alteram a visibilidade; `ng-if` remove o elemento do DOM quando a expressão é falsa.
- `ng-repeat` aceita array ou objeto; com objetos (`(key,value) in obj`) a ordem das chaves não é garantida, chaves iniciadas por `$` são ignoradas e `orderBy`/`filter` geram erro — converter para array ordenado antes.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/angular-providers.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); `platform-user-interface/service-portal/c_NestedWidgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-dependencies.md` (2026-09-10). AngularJS (via GitHub `angular/angular.js`, master): https://docs.angularjs.org/api/ng/directive/ngRepeat · /ngIf · /ngShow · /ngModel · /ngModelOptions · /ngBind · /ngBindHtml · /ngSwitch · /ngInclude · /ngClass · https://docs.angularjs.org/guide/directive · https://docs.angularjs.org/guide/component · https://docs.angularjs.org/guide/filter · https://docs.angularjs.org/guide/expression · https://docs.angularjs.org/guide/scope · https://docs.angularjs.org/guide/security · https://docs.angularjs.org/misc/version-support-status.

### ✅ Confirmado / atualizado na documentação oficial
- **ng-repeat (AngularJS):** as 3 limitações para `(key, value) in obj` do slide estão **exatamente** na doc oficial (ordem do `for…in` do browser; chaves iniciadas por `$` ignoradas em silêncio; `orderBy`/`filter` lançam erro com objetos); o workaround oficial é converter para array ordenado. ✔
- **ng-if:** remove/recria o DOM; "its scope is destroyed and a new scope is created when the element is restored" (herda prototipicamente do pai). **ng-show/ng-hide:** adicionam/removem a classe `.ng-hide` (`display: none !important`). ✔ com o slide.
- **ng-model:** mantém estado/CSS (`ng-valid/invalid`, `ng-dirty/pristine`, `ng-touched/untouched`, `ng-empty`, `ng-not-empty`) ✔. **ng-model-options** (default no código): `updateOn: ''`, `debounce: 0`, `getterSetter: false`, `allowInvalid: false`; aceita `"$inherit"` para herdar do pai. `{debounce: 50}` do slide é válido (ms).
- **Diretivas em widgets:** `angular-providers.md` — o tipo **Directive** é um dos 3 tipos de Angular Provider (Directive, Factory, Service); "If defining a directive, use the directive in the widget HTML template". `general-guidelines-developing-widgets.md`: "Create a directive instead of embedding a complex widget" para compartilhar UI leve (lista, avatar), escopo ou aumentar o comportamento do widget.
- `general-guidelines-developing-widgets.md`: evitar `<script type="text/ng-template">` no HTML template; criar o registro **Angular ng-template** relacionado ao widget.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide `ng-click="count = count + 10"` (sem `c.`): contradiz o padrão `controllerAs` do próprio treinamento (d4-01). Dentro de `ng-if`/`ng-repeat` (escopo filho), a atribuição **sombreia** a variável do pai (doc `ngIf`); use `c.count = c.count + 10` ou `c.add(10)`.
- Slide d4-02 ("`ng-repeat` repete… set number of times"): na verdade repete **uma vez por item** da coleção; sem `track by`, o Angular adiciona `$$hashKey` aos objetos (tracking padrão `$id(item)`) e **lança erro com duplicatas** (`Duplicates in a repeater are not allowed. Use 'track by'…`), por exemplo array de primitivos repetidos — omissão do slide.
- Breadcrumb do slide combina `ng-if` e `ng-repeat` no **mesmo** `<li>`: funciona porque `ngRepeat` tem `priority 1000` e `ngIf` `600` (a condição é avaliada por item), mas dificulta leitura; use `ng-repeat` num `li` e condição via filtro/`ng-if` interno. Também há `ng-href` + `href` sem valor (ilegível no slide).
- Slide: "input do ng-model sobrescreve valores iniciais do Client Script". Sequência real: o valor do model preenche a view e, depois, a edição do usuário atualiza o model; porém `c.server.update()` **substitui `c.data`** pelo retorno do servidor (`widget-dev-guide.md`), descartando edições não enviadas em `input`.
- O slide recomenda só ng-model/click/show/hide/if/repeat; **não cobre** `track by`, `ng-class`, `ng-switch`, `ng-bind-html`, `ng-include`, filtros, one-time binding (ver complementos) nem a criação de diretivas custom.
- Versão: nenhum doc ServiceNow lido informa a versão do AngularJS do SP (A CONFIRMAR). Atributos/diretivas listados na doc do AngularJS master (1.8.x, última linha; **EOL jan/2022**) podem não existir na versão efetiva da instância; testar comportamento específico de versão (ex.: opções de `ng-model-options` em 1.5 × 1.6+) — conhecimento geral AngularJS — A CONFIRMAR.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - **Angular Provider "Directive"**: criado em *Service Portal Configuration › Portal Tables › Widget Angular Provider*, associado ao widget pela related list **Angular Providers**; o nome do registro é o nome usado para injeção/uso (`angular-providers.md`). Só 3 tipos (sem "Component"); a doc recomenda **service sobre factory** para migração futura a ES6+. Remover providers não usados.
  - `widget-troubleshooting-guide.md`: remover os providers padrão de widgets OOB (ex.: `scToggleData`, `scBindHtmlCompile` do SC Catalog Item) causa comportamento inesperado — não remover providers OOB ao clonar.
  - `general-guidelines-developing-widgets.md`: preferir **directive** ao embed de widget complexo (embed traz todos os scripts do widget); `c_NestedWidgets.md` descreve embed de widget no HTML/server/client script.
  - `widget-dependencies.md`: módulos Angular de terceiros entram como **dependency** com o campo **Angular module name** (nome do módulo injetado no app do Service Portal).
- **AngularJS 1.x:**
  - **ng-repeat**: preferir `item in items track by item.id` (doc: "Best Practice" — evita recriar DOM ao recarregar dados); `track by $index` permite duplicatas; `track by` deve ser a **última** parte (`item in items | filter:q as results track by item.id`). Variáveis especiais: `$index`, `$first`, `$middle`, `$last`, `$even`, `$odd`; `ng-repeat-start`/`ng-repeat-end` para repetir vários elementos irmãos. Elementos reaproveitados **não** recompilam diretivas e one-time bindings estabilizados não atualizam.
  - **ng-if × ng-show**: `ng-if` destrói o escopo e perde alterações de DOM feitas com jQuery (`addClass`) ao recriar; `ng-show` mantém o DOM e watchers ativos (custo de watch). Para blocos pesados/raramente exibidos → `ng-if`.
  - **ng-class**: aceita string, **objeto** `{'active': c.sel, 'disabled': !c.ok}` ou **array** (misturando string e objeto); `class="…"` estático + `ng-class` dinâmico.
  - **ng-switch** (`ng-switch-when`/`ng-switch-default`, priority 1200, cria escopo) para condicionais múltiplas e mutuamente exclusivas.
  - **ng-bind-html**: sanitiza com `$sanitize` (módulo `ngSanitize`) ou exige valor confiado via `$sce.trustAsHtml`; sem nenhum dos dois lança exceção. O guia de segurança alerta contra gerar templates no servidor com conteúdo do usuário. Se o SP disponibiliza `ngSanitize` por padrão — A CONFIRMAR.
  - **ng-include**: URL deve ser mesma origem ou confiada (`$sce`/trusted resource list); no SP prefira o registro **ng-template** + `ng-include="'nome.html'"` ou embed de widget (conhecimento geral AngularJS/SN — A CONFIRMAR o uso de `ng-include` com ng-template no SP).
  - **ng-bind × `{{ }}`**: `ng-bind` evita exibir o template cru antes da compilação (alternativa: `ng-cloak`) — doc `ngBind`.
  - **One-time binding**: `{{::c.data.label}}` / `ng-if="::c.ready"` reduzem watchers depois da estabilização (guia expressions).
  - **Filtros**: em templates executam só quando a entrada primitiva muda, mas filtros que recebem **objetos/arrays** executam a cada `$digest` (guia filter); filtre arrays grandes no controller (`$filter('filter')` injetado como `filterFilter`) ou no servidor. `orderBy`, `limitTo`, `date`, `json` (usado em `{{data|json}}` na troubleshooting).
  - **Custom directive (DDO)**: `restrict: 'E'|'A'`, `scope: {x: '=', y: '<', z: '@', cb: '&'}` (isolado — "Best Practice" para componentes reutilizáveis; `&` para expor comportamento), `link(scope, el, attrs)` (DOM/listeners), `controller` + `require` (API entre diretivas; "use `controller` … otherwise use `link`"), `transclude: true` só para wrappers, `template/templateUrl`, `priority`, `terminal`. Nomeie com prefixo próprio (ex.: `acmeStatusBadge`) para evitar colisão futura; HTML usa `acme-status-badge` (normalização `-`, `:`, `_`, `x-`/`data-`).
  - **Component** (`module.component`): API simplificada (escopo isolado sempre, `controllerAs: '$ctrl'`, bindings `<` e `@` para entrada, `&` para saída, hooks `$onInit/$onChanges/$onDestroy`). O formulário de Angular Provider do SN lista só Directive/Factory/Service; usar `.component()` num provider — A CONFIRMAR.
  - Diretivas com `ng-model` + `ng-model-options="{ updateOn: 'blur' }"` ou `{ debounce: 300 }` para campos de busca (menos digests/chamadas de servidor).
  - Ponto de segurança do AngularJS (guia security): desde a 1.6 não há sandbox de expressões; nunca injetar entrada do usuário em templates/expressões.

### 🔎 Impacto no code review
- **H — Major:** `ng-bind-html`/`$sce.trustAsHtml` com conteúdo vindo de usuário/registro sem sanitização (guia security do AngularJS); preferir texto (`{{ }}`/`ng-bind`).
- **H — Minor:** `ng-repeat` sobre coleções grandes sem `track by` estável; `ng-repeat` sobre objeto esperando ordem; `ng-repeat` + `ng-if` no mesmo elemento sem necessidade; filtros (`filter`/`orderBy`) em arrays grandes dentro do template (reavaliados a cada digest).
- **H — Minor:** `ng-model` sem `c.`/objeto (sombreamento sob `ng-if`/`ng-repeat`); expressões sem `c.` (ex.: `count = count + 10`).
- **H — Minor:** `ng-show` em blocos pesados/condicionais raros (watchers ativos) → `ng-if`; `ng-if` quando o DOM precisa ser preservado (estado de inputs/plugins jQuery) → `ng-show`.
- **H — Minor:** `<script type="text/ng-template">` no HTML do widget → criar registro **Angular ng-template** (`general-guidelines-developing-widgets.md`).
- **AP/H — Info:** UI repetida entre widgets → Angular Provider **Directive** em vez de clonar/embedar widget complexo; remover providers não usados; não remover providers OOB de widgets clonados.
- **H — Info:** busca com `ng-model` sem `ng-model-options` (debounce/`updateOn`) disparando `server.get/update` a cada tecla (`general-guidelines-developing-widgets.md` alerta para chamadas frequentes ao servidor que re-executam o Server Script).
