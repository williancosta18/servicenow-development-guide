# Dia 3 · Cap. 4 — Link Function

## 10. Link Function

## Document Object Model – The DOM

- When an HTML document is loaded in a web browser, it becomes a **Document object**
  - A tree structure where each **node** is an object representing a part of the document
- Scripts can dynamically access and update the document
  - Content
  - Structure
  - Style

> 📷 Imagem: árvore DOM: document → Root Element `<html>` → Element `<head>` (→ Element `<title>`) e Element `<body>` (→ Element `<h1>` → Text: Heading; Element `<a>` → Attribute: href e Text: `{{ link_text }}`).

If you are familiar with using the popular jQuery JavaScript library to traverse and manipulate the DOM, know that AngularJS does it a bit differently.

- **jQuery –** retrieves something from the DOM and modifies it. You have a View, and then you need to make that View dynamic.
- **AngularJS –** uses a subset of **jQuery (**called "jQuery lite" or "jqLite"**)** and **JavaScript**, but gives you two-way data binding, templating, and a pre and post rendering MVC-based framework. You have a View, which is already dynamic due to the two-way data binding. You can build a single page web application with AngularJS. AngularJS adds REST API, MVC pattern support, templating, 2-way data binding, dependency management, deep link routing, form validation, localization, and more.

To summarize, jQuery is a library whereas AngularJS is a framework.

## Link Function

- Use the **Link Function** to **manipulate the DOM** *(such as a change of style based on user input)*
- Runs client-side after the client controller
- Has access to the $scope of the Widget
- Example: set the max-height of a chat window
  - Ensures it displays on the screen regardless of window size
  - Does not get too big when in full screen mode

> 📷 Imagem: tela mobile de um perfil ("Joselyn Mawson", Senior Maintenance Engineer) com janela de chat aberta (destacada em vermelho) e botão de chat; seta aponta do exemplo para a janela.

Recall, it is considered Best Practice for the Client Controller to only contain business logic. Use the Link function for DOM manipulation and interactivity.

There is more code to the Link function for this Chat window example, but here is a snippet to show you how the max-height of the chat window was achieved:

```javascript
function(scope) {
   var $window = $injector.get('$window');
   scope.chatExpanded = true;

   var messageList;
   var appWindow = angular.element($window);

   function setMaxHeight () {
      if (appWindow.height() < 900) {
         if(appWindow.height() > 500) {
            messageList.css('max-height', appWindow.height() - 360);
         }
      } else {
         messagesList.css('max-gheight','');
      }
   }

   appWindow.bind('resize', setMaxHeight);

}
```

> **NOTE:** o slide traz `messagesList` e `'max-gheight'` exatamente como transcrito acima (divergem de `messageList` e `'max-height'` usados na linha anterior).

## View the Link Function Editor

- Set the **Link Function** field to **true**
- Editor displays as a separate panel in the Widget Editor

> 📷 Imagem: Widget Editor com o widget "Cool Clock" (somente leitura), com "Show" marcando Client Script e Link Function (seta vermelha na opção Link Function). Painéis lado a lado "Client Script" e "Link Function"; código em letra muito pequena, reconstrução parcial abaixo.

Client Script:

```javascript
function ($timeout) {
  var c = this;
  c.darkness = "";
  if (!c.options.c_color || !c.options.c_color.length)
    c.options.c_color = 'red';

  var z = c.options.zone || "America/Los_Angeles"
  c.date = moment().tz(z);
  c.majors = new Array(12);
  c.minors = new Array(60);
  (function tick() {
    c.date = moment().tz(z);
    var t = c.date.hours();
    c.darkness = "";
    if (t > 17)
      c.darkness = "evening";
    if (t > 19)
      c.darkness = "night";
    if (t < 5)
      c.darkness = "night";

    $timeout(tick, 1000);
  })();
}
```

Link Function:

```javascript
function (scope, $element, attrs) {
  var element = $element[0];
  cacheElementSize(scope, element);
  $(window).on('resize', onWindowResize);
  // run after layout
  setTimeout(onWindowResize, 5);

  function cacheElementSize(scope, element) {
    var elem = scope.elem = {};
    elem.w = element.offsetWidth;
    elem.h = element.offsetHeight;
    return elem;
  }

  function onWindowResize() {
    var elem = scope.elem;
    var isSizeChanged = elem.w != element.offsetWidth || elem.h != element.offsetHeight;
    if (isSizeChanged) {
      elem = cacheElementSize(scope, element);
      // to stay square, the child width has to be
      // min of height, width
      var w = Math.min(elem.h, elem.w);
      var clock = element.firstChild;
      clock.style.width = w + "px";
    }
  }
}
```

You can also access the field in the platform view of the Widget record.

## Client Controller vs. the Link Function

**Client Controller**

- Inject the needed AngularJS directives/services in any order
- Correct name(s) must be used

```javascript
function ($scope, spUtil, $http) {
   var c = this;
   //client controller code here
}
```

**Link Function**

- Has three defined parameters
- Must be specified in the correct order
- Can be given any name

```javascript
function (scope, element, attrs) {
   //link function code here
}
```

The Link Function's three parameters can be given any name (e.g. **$scope** will work just as well as **scope**) so long as they are in the correct order.

- **scope** is the same as the AngularJS $scope object in the Client Controller.
- **element** is the jqLite-wrapped parent element of the Widget.
- **attrs** gives us access to the attributes of the element.

To learn about addition link function parameters, visit https://docs.angularjs.org/guide/directive.

Another difference between these two functions, is the lack of two-way data binding that exists between the HTML Template and the controller $scope. You may notice if you change a $scope value in the Link Function, it is not reflected in the HTML Template. A way around this is to call the $apply() method from the Link Function.

An article entitled **Using the Link Function in Service Portal Widgets** was created in Community by one of ServiceNow's leading Widget experts and provides even more details and examples on how to develop Link Functions. If you are interested in learning even more about this feature, search the title or use the following link to access it:

https://community.servicenow.com/community?id=community_article&sys_id=29188f2cdb2b57c08e7c2926ca961983.

## Pontos-chave para code review (pt-BR)

- O Client Controller deve conter apenas lógica de negócio; manipulação do DOM e interatividade pertencem à Link Function (melhor prática).
- A Link Function roda no cliente após o controller e tem acesso ao `$scope` do widget; habilita-se pondo o campo Link Function como `true`.
- Parâmetros da Link Function (`scope`, `element`, `attrs`) são posicionais: a ordem é obrigatória, o nome é livre; `element` é o elemento pai do widget envolto em jqLite.
- No Client Controller, os serviços AngularJS são injetados em qualquer ordem, mas com os nomes corretos.
- Não há two-way binding entre `$scope` alterado na Link Function e o HTML Template; é preciso chamar `$apply()`.
- AngularJS usa jqLite (subconjunto de jQuery) e binding bidirecional, em vez de buscar/modificar o DOM como no jQuery.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/unsupported-features-sp.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); `platform-user-interface/service-portal/properties-service-portal.md` (2026-11-19); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/directive · https://docs.angularjs.org/api/ng/service/$compile · https://docs.angularjs.org/guide/scope · https://docs.angularjs.org/api/ng/function/angular.element (jqLite) · https://docs.angularjs.org/guide/controller · https://docs.angularjs.org/misc/version-support-status (lidos via código-fonte/ngdoc no GitHub `angular/angular.js`, branch master).

### ✅ Confirmado / atualizado na documentação oficial
- `widget-dev-guide.md`: a **Link function** é componente **opcional** do widget; "requires knowledge of AngularJS. Use a link function to directly manipulate the DOM". Confirma a divisão do slide (controller = lógica; link = DOM).
- `widget-dev-guide.md` / `general-guidelines-developing-widgets.md` não descrevem o campo "Link Function" nem a assinatura da função; a assinatura vem da doc do AngularJS: `function link(scope, element, attrs, controller, transcludeFn)`. `scope` = escopo do AngularJS; `element` = elemento **jqLite-wrapped** em que a diretiva foi aplicada; `attrs` = hash de atributos **normalizados**; `controller` = controller(s) requeridos (ou o próprio); `transcludeFn` = função de transclusão. Os 3 primeiros parâmetros do slide estão corretos; existem mais 2 (o slide remete ao guia).
- AngularJS: a link function é executada **depois que o template foi clonado**; o controller já foi construído e, no ciclo, `$onInit` roda antes dos pre/post link. A frase do slide "roda depois do client controller" está correta.
- `unsupported-features-sp.md`: "Widget client controllers are full Angular controllers … Use jQuery and Angular as needed." Ou seja, jQuery é permitido no código de cliente do widget.
- `general-guidelines-developing-widgets.md`: evitar eventos `mouse-over` que não existem em mobile; remover Angular Providers injetados e não usados no client script (vale também para parâmetros não usados).
- AngularJS (controller guide): "Do not use controllers to manipulate DOM — controllers should contain only business logic"; confirma o "Best Practice" do slide.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Another difference… lack of two-way data binding… call `$apply()`". Impreciso: o `scope` da link function **é o mesmo** do controller; mudanças feitas **sincronamente durante o link** são refletidas no digest seguinte. `$apply` só é necessário quando a mudança ocorre em callback **fora do contexto AngularJS** (jQuery `.on('resize')`, `setTimeout`, bibliotecas de terceiros) — conforme o guia de scope. Chamar `$apply()` dentro de um digest em andamento lança erro `$rootScope:inprog` (código-fonte `$rootScope`); prefira `$timeout(fn)` / `scope.$evalAsync(fn)`.
- Snippet do chat: usa `appWindow.height()` — `height()` **não existe no jqLite** (lista de métodos em `angular.element`); só funciona porque jQuery está carregado (`angular.element` vira alias de jQuery quando jQuery é carregado antes do angular.js). Também usa `.bind('resize', …)`: `bind()` está marcado **deprecated** no jqLite (usar `on()`). Além dos typos já anotados (`messagesList`, `max-gheight`), `$injector` não é parâmetro da assinatura do slide `function(scope)` (de onde vem? — conhecimento geral — A CONFIRMAR).
- Cool Clock / chat: registram `$(window).on('resize', …)` e `setTimeout` **sem remover** o listener. O guia AngularJS ("Directives should clean up after themselves") exige `element.on('$destroy', …)` ou `scope.$on('$destroy', …)`; listeners em `window`/`document` **não** são limpos automaticamente (só os registrados no elemento/escopo). O slide não trata o ciclo de vida.
- Slide: "`element` is the jqLite-wrapped parent element of the Widget" — a doc AngularJS diz "the element that this directive matches" (o elemento da diretiva do widget), e será jQuery (não jqLite) quando jQuery estiver carregado.
- Slide: "AngularJS adds REST API… deep link routing, form validation…" — simplificação: roteamento (`ngRoute`) e outros são módulos opcionais, não do core; no Service Portal a navegação é por `?id=<page>` (não `ngRoute`) (conhecimento geral — A CONFIRMAR).
- Link da Community (`community.servicenow.com`) não verificável nos docs oficiais; não usar como fonte normativa.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - `widget-troubleshooting-guide.md`: Ctrl+botão direito no widget abre o menu com opções para exibir `scope` e `data` no console; `angular.element($0).scope()` funciona, mas o jqLite doc diz que `scope()` **requer Debug Data habilitado**, e `properties-service-portal.md` mostra **"Enable debug runtime information" = `glide.sp.debug`** (liga `$compileProvider.debugInfoEnabled`, **default false** por performance). Em produção, deixe `false`; habilite só em dev/test para depurar link functions.
  - `general-guidelines-developing-widgets.md`: para lógica de UI reutilizável entre widgets, "Create a directive instead of embedding a complex widget" (Angular Provider do tipo Directive) — alternativa à link function duplicada em vários widgets.
  - `general-guidelines-developing-widgets.md`: evitar `<script>` no HTML template; criar o registro **Angular ng-template** relacionado ao widget.
- **AngularJS 1.x:**
  - Diretiva completa (DDO): `restrict` (default: só atributo e elemento, `EA`), `scope` (`false` default / `true` / objeto isolado), `link`, `compile`, `controller`, `controllerAs`, `require`, `transclude`, `priority`, `terminal`, `template(Url)`. O widget SN é essencialmente uma diretiva cujo `link` é o campo "Link Function".
  - `compile` × `link`: `compile(tElement, tAttrs)` transforma o **template** (uma vez); `link` registra listeners/watches por **instância**. Retornar `{pre, post}` separa **pre-link** (antes dos filhos; **não** é seguro mexer no DOM) de **post-link** (depois dos filhos; seguro). Post-link roda em ordem **inversa** de `priority`. A link function simples = post-link.
  - Ciclo de vida do escopo: criação → registro de watchers → mutação (dentro de `$apply`) → observação (`$digest`) → destruição (`$destroy`). `$watch` por referência é o mais barato; `$watchCollection` (raso) e `$watch(…, true)` (por valor) são mais caros; o guia alerta para **não acessar DOM dentro de função de watch**.
  - `$timeout` já executa `$apply` (arg `invokeApply=true`); `$timeout(fn, 0, false)` pula o digest. `$evalAsync` agenda para antes da renderização e garante ao menos um digest depois.
  - Padrão de cleanup correto:
    ```javascript
    function (scope, element) {
      var $win = angular.element(window);
      function onResize() { /* DOM only */ scope.$evalAsync(function () { scope.w = element[0].offsetWidth; }); }
      $win.on('resize', onResize);
      scope.$on('$destroy', function () { $win.off('resize', onResize); });
    }
    ```
  - AngularJS chegou ao **fim de suporte em jan/2022** (`version-support-status`). Os docs ServiceNow lidos **não informam a versão** do AngularJS do Service Portal (nenhum doc lido cita número de versão; `widget-dev-guide.md` apenas diz "AngularJS, Bootstrap"); a versão 1.5 do treinamento — A CONFIRMAR na instância (`angular.version.full` no console).

### 🔎 Impacto no code review
- **LF — Major:** listener em `window`/`document`/`$interval`/`setTimeout` recorrente sem limpeza em `scope.$on('$destroy')`/`element.on('$destroy')` (guia AngularJS; vazamento de memória em SPA).
- **LF — Major:** `scope.$apply()` direto dentro da link function/callbacks de digest (risco de `inprog`); preferir `$evalAsync`/`$timeout`.
- **LF — Minor:** `.bind()`/`.height()`/seletores CSS em `element.find()` assumindo jqLite; documentar dependência de jQuery ou usar `element[0]` / `getBoundingClientRect()`.
- **CS — Minor:** manipulação de DOM no client controller → mover para a link function (alinhado ao `widget-dev-guide.md` e ao guia de controller do AngularJS).
- **LF — Info:** verificar se `glide.sp.debug` foi deixado `true` em produção para fins de debug (doc: default `false` por performance).
- **LF — Info:** link function replicada em vários widgets → candidata a Angular Provider (Directive) conforme `general-guidelines-developing-widgets.md`.
