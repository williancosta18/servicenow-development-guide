# Dia 7 · 11.1 Embedding Widgets - Structure

## Embedding Widgets: HTML

- Use `<widget></widget>` tags in the HTML
- Pass in the ID of the widget you want to embed as the parameter
- Define Widget Instance Options in JSON format *(optional)*
- Examples:

```html
<widget id="widget-cool-clock"></widget>
```

```html
<widget id="widget-cool-clock" options='{"zone": "America/Los_Angeles","title": "San Diego, CA"}'></widget>
```

- ✓ Select this strategy if there are **no** or **very few** Widget Options as you do not need the Controller or the Server

Alternatively, you can define options in the Widget's Server Script.

**HTML Template**

```html
<widget id="widget-login" options='data.showPanel'></widget>
```

**Server Script**

```javascript
(function() {
    data.showPanel = {"show_panel":"true"};
})();
```

## Embedding Widgets: Client Scripts

- Use `<sp-widget></sp-widget>` tags in the HTML
- Then use the **spUtil.get()** method in the Controller to call the other Widget
- The callback function returns the full Widget model
- Example:

**Client Script**

```javascript
spUtil.get("widget-cool-clock").then(function(response) {
    c.myClockWidget = response;
});
```

**HTML**

```html
<sp-widget widget="c.myClockWidget"></sp-widget>
```

- ✓ Select this strategy if the Widget should be called based on user behavior
  - User selects an element
  - User inputs data

When using the spUtil class in a widget client script, you MUST inject the class into the client script function.

## Embedding Widgets: Server Scripts

- Use `<sp-widget></sp-widget>` tags in the HTML
- Then use the **$sp.getWidget()** method to call another Widget from the Server Script
- Example

**Server Script**

```javascript
var coolClockOptions = {"zone": "America/Los_Angeles", "title": "San Diego, CA"};
data.coolClockWidget = $sp.getWidget('widget-cool-clock', coolClockOptions);
```

**HTML**

```html
<sp-widget widget="data.coolClockWidget"></sp-widget>
```

- ✓ Select this strategy if there are 3+ items in your JSON object, initialize the data object server side

When a Widget is embedded server-side, its Options are known from the start.

## Embedding Widgets: Example

> 📷 Imagem: Widget Editor do widget "Homepage Search" (somente leitura; aviso: "This widget is read only and cannot be edited except for the Public checkbox. You can clone this widget by clicking the ≡ button in the top right corner of the editor"). Painéis exibidos: HTML Template e Server Script. Destaques em vermelho: a linha 5 do HTML e a linha 1 do Server Script.

HTML Template (Homepage Search):

```html
<div id="homepage-search" class="hidden-xs wrapper-xl">
  <div class="wrapper-xl">
    <h2 class="text-center text-4x m-b-lg sp-tagline-color" ng-bind="options.title"></h2>
    /* [ilegível] linha 4: <div ng-if="options.short_description" class="text-center h4 m-b-lg sp-tagline-color" ... */
    <sp-widget widget="data.typeAheadSearch" />
  </div>
</div>
```

Server Script (Homepage Search):

```javascript
data.typeAheadSearch = $sp.getWidget('typeahead-search', options.typeahead_search);
```

## Pontos-chave para code review (pt-BR)

- Embedding em HTML usa `<widget id="...">` com `options` em JSON; indicado quando há nenhuma ou pouquíssimas opções, sem precisar de Controller/Server.
- Embedding no Client Script usa `spUtil.get(id).then(...)` com `<sp-widget widget="c.xxx">`; indicado quando o widget depende do comportamento do usuário. É obrigatório injetar `spUtil` na função do client script.
- Embedding no Server Script usa `$sp.getWidget(id, options)` com `<sp-widget widget="data.xxx">`; indicado com 3+ itens no objeto JSON, inicializando o `data` no servidor (opções conhecidas desde o início).
- Opções também podem ser definidas no Server Script do widget (ex.: `data.showPanel`) e passadas via `options='data.showPanel'`.
- Reaproveitar widgets embutidos em vez de recriar código (reuso, menor complexidade, opções dinâmicas).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_NestedWidgets.md` (last_updated 2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/embeddables-service-portal.md` (2026-09-23); AngularJS: https://docs.angularjs.org/api/ng/service/$q, https://docs.angularjs.org/guide/component, https://docs.angularjs.org/misc/version-support-status

### ✅ Confirmado / atualizado na documentação oficial
- Os três modos de embedding continuam documentados em "Embedded widgets": `<widget id="...">` (HTML), `spUtil.get()` + `<sp-widget widget="c.x">` (Client Script) e `$sp.getWidget()` + `<sp-widget widget="data.x">` (Server Script).
- HTML: `options='{"zone":"America/Los_Angeles","title":"San Diego, CA"}'` só faz sentido "se o widget tiver option schema"; alternativa documentada: `data.clockOptions` no Server Script + `options='data.clockOptions'`.
- `spUtil.get(String widgetId, Object data)`: `widgetId` aceita **Widget ID ou sys_id**; `data` é opcional (pares nome/valor repassados ao modelo); retorna o modelo completo do widget embutido. Exemplo oficial com parâmetro: `spUtil.get("widget-sc-cat-item", {sys_id: "..."}).then(...)`.
- `$sp.getWidget(String sysID, Object options)`: aceita widget_id ou sys_id, **executa o Server Script do widget embutido** com as `options` informadas e devolve o modelo para `sp-widget`.
- A doc confirma que é preciso injetar `spUtil` na função do client script: `function(spUtil) { var c = this; spUtil.get(...).then(function(response){ c.myClockWidget = response; }); }`.
- Propriedades do **widget model** (nova tabela na doc): `client_script`, `css` (SASS compilado), `data` (resultado do server script), `dependencies` (libs de terceiros carregadas antes do widget executar), `options`, `template`. HTML template, client script e link function do embutido carregam como no registro `sp_widget`.
- Exemplo oficial de múltiplas instâncias: loop no Server Script `data.clocks.push($sp.getWidget("widget-cool-clock", options[i]))` + `ng-repeat="myClock in c.data.clocks"` com `<sp-widget widget="myClock"></sp-widget>`.
- Guideline oficial: "Embed a widget rather than clone when possible".

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "When a Widget is embedded server-side, its Options are known from the start". Doc (`getWidget`, Note): as options passadas só estão disponíveis no server script do embutido **na primeira execução**; chamadas posteriores (`server.get/update/refresh` do widget embutido) **não** trazem as propriedades passadas. Se o embutido precisa delas depois, deve copiá-las para `data` na 1ª execução (inferência da Note).
- Slide: "Select this strategy if there are 3+ items in your JSON object". Esse limiar não existe na doc oficial; é heurística do instrutor. A doc só diferencia pelo local do código (HTML/Client/Server).
- Slide (exemplo Homepage Search): `<sp-widget widget="data.typeAheadSearch" />` autofechado. Todos os exemplos oficiais usam `<sp-widget ...></sp-widget>`; elemento customizado autofechado não é válido em HTML e pode engolir o restante do markup (conhecimento geral HTML — A CONFIRMAR).
- Slide menciona apenas `spUtil.get(id)`; a doc atual mostra o 2º parâmetro `data` e o uso de sys_id.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Alternativa nova: **Embeddables** (componentes UI Builder embutidos em páginas do Service Portal, sites externos etc.), sem "AngularJS rebuild"; widgets chamam o serviço AngularJS `spEmbeddables`. Exige plugins e habilitar no registro do portal (docs `enable-embeddables.md`, não lidos aqui).
  - Cada `$sp.getWidget()` roda o server script do embutido: embutir em loop multiplica execuções no servidor. Guidelines: limitar volume (`setLimit`), evitar auto-refresh (`server.update()`, `spUtil.update()`, `server.refresh()`, `spUtil.refresh()` reexecutam o server script) e isolar widgets pesados em páginas próprias.
  - Guideline: embutir widget **completo** traz todos os scripts dele; para reaproveitar só um trecho de UI, usar **directive** via Angular Provider.
  - Eventos entre widgets: evitar `$broadcast` em `$rootScope`; usar serviço publish/subscribe (Angular Provider).
  - `g_form` global não pode ser usado em client controller de widget nem em UI Script.
  - Debug: Ctrl+botão direito no widget mostra scope/`data`; `{{data|json}}` no HTML imprime o objeto `data`.
- **AngularJS 1.x:**
  - `spUtil.get()` devolve promise `$q`: sempre tratar rejeição (`.then(ok, fail)` ou `.catch`). Desde AngularJS 1.6 `$q` registra "Possibly unhandled rejection" quando não há handler (`$qProvider.errorOnUnhandledRejections`, padrão `true`).
  - Renderize o embutido só após o modelo existir: `<sp-widget ng-if="c.model" widget="c.model"></sp-widget>` (padrão AngularJS; comportamento de `sp-widget` com modelo `undefined` não documentado — A CONFIRMAR).
  - Se for criar directive/component em vez de embutir: `bindings: {item: '<', onSave: '&'}` (one-way `<` e `@` para entradas, `&` para saídas; evitar `=`), componentes têm isolate scope sempre (guide/component, desde 1.5).
  - AngularJS está em **EOL desde jan/2022** (docs.angularjs.org/misc/version-support-status). A doc ServiceNow Brazil lida só diz "AngularJS" (sem número de versão) para o Service Portal; o treinamento cita 1.5 (não confirmado).

### 🔎 Impacto no code review
- CS: `spUtil` injetado na função e `.then` com tratamento de erro; não usar `g_form` (Minor).
- SS: `$sp.getWidget` em loop sem limite de iterações → risco de performance (guideline oficial; Minor/Major conforme volume). Embutido que usa `options` fora da 1ª execução → bug funcional (Major).
- H: `<sp-widget></sp-widget>` com fechamento explícito; `widget="..."` apontando para variável existente (Minor).
- Preferir embed a clone; para fatia pequena de UI, preferir directive em Angular Provider (AP, Info).
- Eventos entre widgets: sinalizar `$rootScope.$broadcast` e sugerir serviço pub/sub (Minor — guideline oficial).
- Novo desenvolvimento: avaliar Embeddables/UI Builder dado o EOL do AngularJS (Info).
