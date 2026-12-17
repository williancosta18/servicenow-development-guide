# Dia 4 · 6.3 User Input

## User Input & Output

## Client-side Service Portal APIs

- Script the Widget's business logic using client-side Service Portal APIs
  - **spAriaUtil**
    - Show messages on a screen reader
    - Access methods using the **spAriaUtil** object
  - **spModal**
    - Alternative way to show alerts, prompts, and confirmation dialogs
    - Lightweight wrapper for UI Bootstrap's $uibModal Directive
    - Access methods using the **spModal** object
  - **spUtil**
    - Perform common ServiceNow functions
    - Access methods using the **spUtil** object
- Complete class and method information available on the Developer site: developer.servicenow.com

> 📷 Imagem: Balão azul com o texto "It is considered best practice for the Client Controller to only contain business logic".

Stay current on new and updated APIs by reviewing the Service Portal release notes published with every release in our Product Documentation.

A full list of Service Portal supported client-scripting APIs can be found by searching for **Supported client script types and APIs** in Product Documentation.

## Service Portal APIs: spModal

- Provides a way to show alerts, prompts, confirmation, and modal dialogs
- Client-side API
- Available methods:
  - **alert("String message").then(fn)** displays an alert message in a dialog
  - **confirm("").then(fn)** displays a confirmation message in a dialog
  - **open(Object options).then(fn)** opens a modal dialog using the specified Options
  - **prompt("String message").then(fn)** prompts the user for input in a dialog

> 📷 Imagem: Ilustração decorativa "API" com um robô.

The spModal.open() method offers the following options (properties):

- **title** – a string (can be HTML) that goes in the header. The default is empty.
- **message** – a string (can be HTML) that goes in the body. The default is empty.
- **buttons** – an array containing the buttons to show on the dialog. The default is Cancel and OK.
- **input** – a Boolean. When set to `true`, shows an input field on the dialog. The default is `false`.
- **value** – a string containing the value of the input field. The default is empty.
- **widget** – a string that identifies the widget ID or sys_id to embed in the dialog. The default is empty.
- **widgetinput** – an object to send the embedded widget as input. The default is null.
- **shared** – a client-side object to share data with the embedded widget client script.
- **size** – a string indicating the size of the window. Can be 'sm' or 'lg'. The default is empty.

Visit ServiceNow's Developer site to see examples of how the **spModal** methods are used in Service Portal Client Scripts.

## Service Portal APIs: spUtil

- Provides common client-side methods for Widgets
- Access spUtil methods using the **spUtil** object
- Examples
  - **spUtil.addErrorMessage/addInfoMessage/addTrivialMessage(string message)** – displays a message
  - **spUtil.get(WidgetID)** – gets a Widget, returns a Promise
  - **spUtil.format(message, Object)** – replaces {something} in message with value from Object
  - **spUtil.refresh($scope)** – same as `c.server.refresh()`, but passes a custom $scope
  - **spUtil.update($scope)** – same as `c.server.update()`, but passes a custom $scope

> 📷 Imagem: Ilustração decorativa "API" com um robô.

**spUtil** provides some excellent utilities for use in your Client scripts.

**spUtil.update($scope)** behaves in the same way the same as server.update(). The main difference with passing a $scope is that the $scope determines which Widget to update, so you could use the **spUtil.update()** method to update a different Widget.

Visit ServiceNow's Developer documentation for the complete list of **spUtil** methods.

> **TIP:** What is a **Promise**? A Promise is a type of object, the return value of a callback function, that lets you specify what to do with the result of an asynchronous task. The states of a Promise can be:
>
> - **Fulfilled** - The action relating to the promise succeeded
> - **Rejected** - The action relating to the promise failed
> - **Pending** - Hasn't been Fulfilled or Rejected yet

## spUtil: recordWatch()

- Client-side: **spUtil.recordWatch($scope, table, filter, callback)**
- Monitors a table for changes to records
  - If no callback, will re-call the server code to generate an updated **data** object
  - Does NOT matter if record change happens from Service Portal or the Platform UI, current user or someone else
  - Dynamically updates lists, counts, etc = No Page Refresh Needed!!!
  - Use it sparingly!
    - Impacts performance if many Widgets on the Page are using the method at the same time

```javascript
if (c.options.table)
  spUtil.recordWatch($scope, c.options.table, c.options.filter);
```

*The **Simple List** Widget dynamically updates when an Incident is created - both the list and the count.*

> 📷 Imagem: Dois widgets "My Incidents" lado a lado (antes/depois); o da direita mostra um novo incidente "My printer is on fire" destacado no topo da lista e o rodapé muda de "First 5 of 6" para "First 5 of 7" (link "View all").

**spUtil.recordWatch()** allows updates to a particular record, or group of records, to be pushed to client without having to query for them.

When used in a Header (i.e. a Request counter) or a List, you can see real time updates to your records.

## The input Object

- Modified **data** object passed from the client to the server
  - The **c.data.myVar** object is accessed as **input.myVar** server-side
- Object can be used to determine when portions of server code should execute
  - Very useful for running portions of Server Script on load only

> 📷 Imagem: Diagrama Server Script / Client Script. Caixa azul (Server Script): "data: object of property/value pairs sent to the client" e "input: modified 'data' object sent from the client". Caixa verde (Client Script): "data: serialized data object received from the server script". Seta com `c.server.update();` do client de volta ao server.

The **input** object is undefined on first run.

Recall, the Server script executes first when a Widget Instance loads.

- Wrap code in an `if (input)` block if it should only execute when the **input** object is present. This will prevent code the from executing when the page loads.

```javascript
if(input) {
  //script logic here
}
```

- Wrap code in an `if (!input)` block so it only executes when the Page loads *(e.g. pre-load options for a select HTML element)*.

```javascript
if(!input) {
  //script logic here
}
```

## Pontos-chave para code review (pt-BR)

- O Client Controller deve conter apenas lógica de negócio de cliente (best practice do material); usar as APIs client-side `spModal`, `spUtil` e `spAriaUtil`.
- `spUtil.recordWatch()` deve ser usado com parcimônia: impacta a performance se muitos widgets da página o utilizam ao mesmo tempo.
- `spUtil.update($scope)`/`refresh($scope)` equivalem a `c.server.update()`/`refresh()`, mas o `$scope` define qual widget é atualizado.
- No Server Script, `input` é o `data` modificado enviado pelo cliente e é `undefined` na primeira execução: usar `if (input)` para lógica pós-ação e `if (!input)` para lógica só de carga da página.
- `spModal.open()` aceita opções como `title`, `message`, `buttons`, `input`, `widget`, `widgetinput`, `shared` e `size` ('sm' ou 'lg').

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `api-reference/spUtilAPI.md` (last_updated 2026-09-10); `api-reference/SPModal-API.md` (2026-09-10); `api-reference/spAriaUtil-API.md` (2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/client-script-reference.md` (2026-09-10); AngularJS: https://docs.angularjs.org/api/ng/directive/ngModelOptions, /ngModel, /ngChange, /ngClick, /ngSubmit, /ngMessages, https://docs.angularjs.org/guide/forms, https://docs.angularjs.org/api/ng/service/$q (lidos via código-fonte/ngdoc em raw.githubusercontent.com/angular/angular.js/master).

### ✅ Confirmado / atualizado na documentação oficial
- APIs client-side de widget hoje listadas em `widget-api-reference`: **spAriaUtil**, **spContextManager** (novo no material: expõe dados do widget a outras aplicações/serviços da página, ex.: Agent Chat), **spUtil** e **spModal**.
- `spModal` continua sendo "lightweight wrapper" do `$uibModal` do Angular UI Bootstrap. `alert()`/`confirm()` retornam promise com **Boolean**; `prompt(message, default)` retorna **String** (o 2º parâmetro `default` é opcional).
- `spModal.open(options)`: `buttons` default Cancel/OK; `input` default `false`; `size` `'sm'` ou `'lg'`; `shared` = objeto client-side compartilhado com o client script do widget embutido.
- `spUtil.recordWatch($scope, table, filter, callback)`: `callback` é **opcional**; é preciso **injetar `$scope`** na função do client script (`function(spUtil, $scope) {...}`). Retorno documentado: Promise.
- `spUtil.refresh($scope)` "substitui `options` e `data`" com a resposta do servidor; `spUtil.update($scope)` atualiza o `data` no servidor para o `$scope` informado (similar a `server.update()`).
- `spUtil.get(widgetId, data)` embute o modelo de um widget (Promise); `data` (pares nome/valor) é opcional.
- `spAriaUtil.sendLiveMessage(message)` injeta texto numa região `aria-live` (default `assertive`, anuncia imediatamente); uso excessivo "incomoda e confunde" o usuário.
- `input` no Server Script: "indefinido até o client controller chamar `c.server.update()`" (`widget-api-reference`); `server.get([Object])` também envia `input` customizado.
- Boa prática oficial (client script): mapear dados do servidor, processar dados, passar dados ao template e devolver input ao servidor; lógica persistente/compartilhada vai para **Angular Providers**, não para o controller (`widget-dev-guide`).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide diz `widgetinput`; a doc oficial grafa **`widgetInput`** (camelCase, case-sensitive em JS). Usar `widgetinput` não passa o input ao widget embutido.
- Slide lista só 9 opções do `spModal.open()`; a doc inclui também **`backdrop`** (`true`/`false`/`'static'`), **`keyboard`** (ESC fecha; default `true`) e **`noDismiss`** (remove o cabeçalho com o ícone de fechar; default `false`).
- Slide: "Complete class and method information available on the Developer site". Hoje a referência está na doc de produto (Client API reference: `spUtil`, `spModal`, `spAriaUtil`).
- Slide manda procurar **Supported client script types and APIs**; essa página (`client-script-reference`) cobre client scripts de **formulário/catálogo** (`g_form`, `g_list`, `GlideAjax`, `GlideRecord`, `i18NV3`...) e avisa que **`g_form` e `GlideAjax` não podem ser usados no client controller do widget**. A lista correta para o controller é `widget-api-reference`.
- Slide: `spUtil.get(WidgetID)` — omite o 2º parâmetro `data`. `spUtil.recordWatch` descrito como "se sem callback, re-chama o servidor": a doc só diz que o callback é opcional; os exemplos oficiais de callback são inconsistentes entre si (`function(response)` com `response.data` × `function(event, data)` com `data.changes`) — validar a assinatura na instância.
- TIP "Promise é o retorno de uma callback": impreciso. A doc define promise como "resultado eventual de uma operação assíncrona" e remete a `$q` do AngularJS e a promisesaplus.com.
- Slide: "`input` undefined on first run" está correto, mas a doc só garante `input` definido após `server.update()`/`server.get()`; `if (!input)` é o guarda usual de carga inicial.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `recordWatch()` **sem filtro** é anti-padrão oficial: "adicione filtros por campos" para reduzir chamadas; refresh em resposta ao evento deve ser decidido no callback (ex.: `if (data.changes.includes("state")) spUtil.update($scope)`).
- **ServiceNow:** `general-guidelines` — evitar `<script>` inline no HTML template (usar registro **ng-template**), evitar `mouse-over` (mobile), remover Angular Providers injetados e não usados, usar *publish/subscribe* em vez de `$broadcast`/`$rootScope`.
- **ServiceNow:** demais métodos de `spUtil`: `addTrivialMessage` (some após pouco tempo), `createUid()` (ID de 32 caracteres), `getHeaders()`, `getHost()`, `getPreference(pref, cb)`/`setPreference(pref, value)`, `getURL()`, `isMobile()`, `parseAttributes()`, `scrollTo(selector, ms)`, `setBreadCrumb($scope, breadcrumbs)`, `setSearchPage()`.
- **ServiceNow:** `spModal` com botões custom: `buttons: [{label:'✘ ${No}', cancel: true}, {label:'✔ ${Yes}', primary: true}]`; `.then(ok, cancel)` — o 2º callback trata cancelamento. `${}` é a sintaxe de i18n.
- **AngularJS 1.x — `ng-model` + `ng-model-options`:** `ng-model-options="{ debounce: 300, updateOn: 'default blur' }"` reduz digests/chamadas ao servidor em campos de busca; opções: `updateOn`, `debounce` (número ou mapa por evento, `'*'` como catch-all), `getterSetter`, `allowInvalid`, `timezone`, e `"$inherit"` para herdar do elemento pai. `$rollbackViewValue()` cancela debounce pendente.
```html
<input ng-model="c.q" ng-model-options="{ debounce: { default: 300, blur: 0 } }" ng-change="c.search()">
```
- **AngularJS 1.x — `ng-change`:** executa só quando a mudança vem da **interação do usuário**, não quando o model muda por código. Combinar com `debounce` antes de chamar `c.server.get()`.
- **AngularJS 1.x — forms/validação:** nomear `<form name="f" novalidate>`; estados `f.$valid/$invalid/$pristine/$dirty/$touched/$submitted`; erros em `f.campo.$error.required` etc.; classes CSS automáticas `ng-valid`, `ng-invalid`, `ng-pristine`, `ng-dirty`, `ng-touched`, `ng-pending`.
- **AngularJS 1.x — `ng-submit`:** sem atributo `action`, o AngularJS previne o submit nativo; usar **só** `ng-submit` no `<form>` (ou só `ng-click` no botão) para não executar o handler duas vezes; `ng-click` roda **antes** de o model ser atualizado.
- **AngularJS 1.x — `ngMessages`:** módulo separado (`angular-messages`) com `ng-messages="f.campo.$error"` + `ng-message="required"`; mostra uma mensagem por vez (`ng-messages-multiple` para várias). No Service Portal teria de ser carregado como Dependency com **Angular module name** (`widget-dependencies`); se já vem por padrão: (conhecimento geral — A CONFIRMAR).
- **AngularJS 1.x — `ng-click`/`$event`:** `ng-click="c.onSelect(item, $event)"` expõe o evento DOM (`$event.stopPropagation()`); `ng-disabled="f.$invalid || c.busy"` para bloquear duplo clique enquanto a Promise não resolve.
- **AngularJS 1.x — EOL:** o suporte oficial ao AngularJS terminou em **jan/2022** (docs.angularjs.org "Version Support Status"). A doc ServiceNow Brazil consultada **não declara a versão** do AngularJS/UI Bootstrap usada pelo Service Portal; trate "1.5" do treinamento como (conhecimento geral — A CONFIRMAR) e não use APIs de 1.6+ sem validar na instância.

### 🔎 Impacto no code review
- **CS · Major:** `g_form`/`GlideAjax` no client controller não funcionam (doc oficial) → usar `c.server.get()` + `input.action` ou Scripted REST.
- **CS · Major:** `spUtil.recordWatch` sem filtro, ou com `$scope` não injetado, ou sem decidir o refresh no callback (`general-guidelines`).
- **CS · Minor:** `widgetinput` (minúsculo) em `spModal.open` → `widgetInput`; revisar `backdrop`/`keyboard`/`noDismiss` em modais críticos (confirmações destrutivas).
- **CS · Minor:** `spAriaUtil.sendLiveMessage` repetido em loop/digest (anúncio `assertive` excessivo).
- **H/CS · Minor:** campos com `ng-change` disparando `server.get/update` a cada tecla → `ng-model-options` com `debounce`.
- **SS · Info:** guarda `if (input)` / `if (!input)` correto; não depender de `input` definido na carga inicial.
