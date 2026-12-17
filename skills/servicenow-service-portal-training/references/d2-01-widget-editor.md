# Dia 2 · 2.1 The Widget Editor

## The Widget Editor

- Select the **Widget Editor** tile or the **Widgets** menu on the */sp_config* homepage
- Interceptor first asks how to proceed
  - **Learn about** Widgets by reviewing the *Hello World Example*
  - **Create a new** Widget
  - **Edit an existing** Widget

> 📷 Imagem: página inicial do Widget Editor (barra servicenow com Branding Editor, Designer, Portals, Pages, Widgets [destacado], Portal Tables, Tours). Lista "Recently Updated" (My Surveys, breadcrumbs, Barcode, Count, Subscribed Questions) e opções: "Check out the Hello World Example", "Create a new widget", "Edit an existing widget" (seletor "Select a widget"). Tile "Widget Editor: Create widgets from scratch or customize an existing one. Write HTML, CSS, and JavaScript with real-time preview".

Select **Widget Editor** from the */sp_config* homepage to launch the feature. Use the **Recently Updated** list on the left to quickly locate recently visited Widgets.

Widgets are extensible and re-usable. When developing, ask yourself: *"can this be used on another page?"*

Create Widgets with reuse in mind, thus making future Page development faster.

## Anatomy of the Widget Editor

- Single page IDE *(Integrated Development Environment)*
- Access all your scripts in one view

> 📷 Imagem: Widget Editor com widget "Hello World 3" e painéis HTML Template, CSS - SCSS, Client Script e Server Script. Rótulos em vermelho: "Widget selector" (seletor de widget), "Show/Hide text editors" (checkboxes HTML Template, CSS - SCSS, Client Script, Server Script, Link Function, Demo Data (JSON)), "Keymap Information" (botão i), "Widget preview" (botão olho), "Context menu" (botão ≡) e botão Save (⌘ + s). Aviso: "This widget is read only and cannot be edited except for the Public checkbox. You can clone this widget by clicking the ≡ button in the top right corner of the editor". Menu de contexto aberto com: Public Widget (checkbox), Create New Widget, Clone "Hello World 3", Open in platform.

It is considered best practice to use the Widget Editor to develop/modify Service Portal Widgets. It lets you choose what parts of a Widget you want to edit and hides the rest. Select the **Widget Editor** tile or the **Widgets** menu in the */sp_config* homepage to launch the Page.

**Widget selector** – switch between Widget templates.
**Show** – show/hide the text editors. Editors include syntax highlighting and inline documentation.
**Keymap information** – provides a list of keyboard shortcuts for the current browser and OS.
**Widget preview** – preview how the Widget will look on a Page.
**Save** – preserves changes.
**Context menu**

- **Public Widget** – Widget is public facing; user does not have to be logged in to view it.
- **Enable Preview** – provides a view of how the Widget will look in real-time.
- **Edit option schema** – create Options for the individual configuration of a Widget Instance.
- **Create New Widget** – prompts for the *widget_name* and *widget_id* before text editors display.
- **Clone "Widget name"** – behaves like the *Insert & Stay* command in the platform. Makes a copy of the current Widget. You will be prompted for a new *widget_name* and *widget_id* here as well before blank text editors display.
- **Open in platform** – view the full Widget record. Opens in a new browser tab.

> **TIP:**
> - On the Page Designer, select the pencil icon to the right of the Widget's name on the Element selector to quickly open that Widget in the Widget Editor.
> - The following keyboard commands can be used to quickly format code *(can be used in all scripting fields across the platform)*.
>   - **Ctrl-A/Cmd-A** *(Select all)*
>   - **Shift-Tab** *(Format code)*

## Enable Syntax Editor Macros in the Widget Editor

- Syntax Editor Macros DO NOT work in the Widget Editor in the base system
- You can create a **UI Script** to enable the feature
- Add the script as a dependency to the **Widget Edit Panel** Widget

> 📷 Imagem: formulário UI Script (API Name: widgetMacros; Application: Global; Global: desmarcado; Active: marcado) com campo Script contendo código JavaScript em letra muito pequena. Trechos legíveis (parcial):

```javascript
(function(){
  //object to store macros in
  var macrosObj={
  };

  var fn = function(e){
    var keyCode = e.keyCode || e.which;

    //check if key pressed is TAB
    if (keyCode == 9) {

      //get DOM element for active pane
      var cmEl = jQuery(document.activeElement).parents('.CodeMirror')[0];

      //get CodeMirror object for active pane. CodeMirror is the Syntax Editor library used in the Widget Editor
      var cmObj = cmEl.CodeMirror;

      //get position of cursor and end of line
      var tmpCursor=cmObj.getCursor();
      var eol=cmObj.getLine(tmpCursor.line).length;

      //do nothing if cursor is not at end of line
      //this allows users to continue using TAB key for formatting/indentation
      if(tmpCursor.ch < eol){
        return true;
      }
      /* [ilegível] */
```

## The Widget Development 5-Step Strategy

> 📷 Imagem: Widget Editor com widget "Widget Demo" mostrando HTML Template, Client Script e Server Script com comentários destacados em amarelo indicando os 5 passos (reconstruído abaixo).

HTML Template:

```html
<form>

  <!-- Step 2. Display initial data from the server -->


  <!-- Step 5. Display customized content based on user i[nput] -->


</form>
```

Client Script:

```javascript
api.controller=function() {
  /* widget controller */
  var c = this;

  /* Step 3. Accept user input */

};
```

Server Script:

```javascript
(function() {

  /* Step 1. Load initial data from the server */
  /* populate the 'data' object */
  /* e.g., data.table = $sp.getValue('table'); */

  if(!input) {

  }


  /* Step 4. Process user input */

  if(input) {

  }

})();
```

## Pontos-chave para code review (pt-BR)

- O Widget Editor é a forma recomendada (melhor prática) de desenvolver/modificar widgets do Service Portal.
- Desenvolver widgets pensando em reuso ("isso pode ser usado em outra página?").
- Widget base é somente leitura (exceto o checkbox Public); para alterar, clonar ("Clone") com novo `widget_name` e `widget_id`.
- Option schema (menu de contexto) serve para configuração individual de cada instância do widget.
- Estratégia de 5 passos: (1) carregar dados iniciais no Server Script (`data`), (2) exibir dados no HTML, (3) aceitar input do usuário no Client Script, (4) processar o input no Server Script (`if(input)`), (5) exibir conteúdo customizado conforme o input.
- "Public Widget" torna o widget acessível sem login.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `create-new-widget.md` (2026-09-10); `t_CloneAndEditAWidget.md` (2026-09-10); `view-widget-record.md` (2026-09-10); `edit-panel-widget.md` (2026-09-10); `hello-world-widget.md` (2026-09-10); `c_WidgetInstanceOptions.md` (2026-09-10); `configure-widget-security.md` (2026-09-10); `general-guidelines-developing-widgets.md` (2026-09-10); `angular-providers.md` (2026-09-10); `widget-dependencies.md` (2026-09-10); `widget-api-reference.md` (2026-09-10); `widget-troubleshooting-guide.md` (2026-09-10); `adv-widget-tutorial.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/controller e https://docs.angularjs.org/misc/version-support-status (via código-fonte ngdoc no GitHub angular/angular.js).

### ✅ Confirmado / atualizado na documentação oficial
- Caminho: **All > Service Portal > Service Portal Configuration > Widget Editor**; papel exigido para criar/clonar: `admin` ou `sp_admin`.
- O Widget Editor é descrito como "full page application similar to an IDE": mostra só as partes do widget que se quer editar e permite *preview* em tempo real. Ao criar um widget é criado um registro em `sp_widget`.
- **Create a new widget**: informa-se o nome; o **widget ID é gerado automaticamente a partir do nome**; opção **Create test page** cria uma página com o widget (doc recomenda **excluir a test page** ao terminar, para evitar acúmulo). Templates básicos de HTML/client/server já vêm preenchidos.
- **Clone**: menu da lista no header do widget → `Clone "<nome>"`; também pede nome (ID automático) e oferece **Create test page**. Widgets base são *read-only* para continuarem recebendo upgrades; o clone é "custom" e **não recebe mais updates** do original.
- **Enable Preview** (menu) habilita o ícone de olho para mostrar/ocultar o preview. **Edit option schema** só aparece para quem tem direito de editar o widget; o schema é gravado (JSON) no campo **Option schema** de `sp_widget`; valores de instância ficam em **Additional options, JSON format** de `sp_instance`.
- "Check out the Hello World Example": existem 3 widgets (HW1 = HTML ↔ client script; HW2 = + server script; HW3 = + link function).
- O menu **Show** inclui a lista **Dependencies**, onde aparecem os Angular Providers associados ao widget (editáveis no mesmo editor).
- Checkbox **Public** do registro do widget: widget público é acessível por qualquer usuário **mesmo que `Roles` esteja preenchido**; para guests, restringe-se tabelas via related list **Public Table Allow List** + chamada `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` antes de `GlideRecord(options.table)`/`GlideRecordSecure(options.table)`.
- Server script do widget pode usar **ECMAScript 2021 (ES12)** se o escopo/aplicação estiver em modo ES12 (ou habilitado por script a partir de ES5/Compatibility).
- **Ctrl+right-click** em um widget numa página abre o menu de contexto do widget: **Show Widget Customizations** (cores: Green = base, Yellow = cloned, Blue = new, Red = customized) e botão **Open widget in platform** (somente leitura; só aparece para customizados se houve alteração de dependencies, Angular Providers ou ng-templates).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Create New Widget / Clone prompts for *widget_name* **and** *widget_id*". Doc: pede apenas o **nome**; o ID é derivado automaticamente (create-new-widget.md, t_CloneAndEditAWidget.md).
- Slide: "melhor prática usar o Widget Editor". A doc apenas descreve o Editor como o ambiente de script ("you can use the Widget Editor … as your scripting environment"); não o classifica formalmente como *best practice* — tratar como recomendação de produtividade, não regra.
- Slide: *Syntax Editor Macros* via UI Script `widgetMacros` anexado como dependency do widget **Widget Edit Panel**. Nada disso consta nos docs lidos; o Edit Panel é widget base (read-only) — alterá-lo exige clonar, perdendo upgrades. Tratar como customização não suportada (conhecimento geral — A CONFIRMAR).
- Slide: o 5-step strategy usa `if(input)` no mesmo server script para tudo. A doc recomenda server script para o **estado inicial** e, para atualizações posteriores, `server.get` + `input.action` ou REST/Scripted REST, porque `server.update()` re-executa e retorna o widget inteiro (general-guidelines-developing-widgets.md).
- Slide mostra "Edit option schema" como itens fixos do menu; a doc diz que depende de permissão de edição sobre o widget. Menor.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `Demo Data` serve para preview no editor e **não é exibido no Designer**; widget deve ter um *default state* informativo quando faltam instance options (general-guidelines).
- **ServiceNow:** preferir **embed** de widget existente a clonar (evita duplicar código e perder upgrades); preferir diretiva/Provider a embutir widget complexo.
- **ServiceNow:** remover Angular Providers não usados da lista injetada no client script e da related list; remover test pages; evitar `<script>` inline no HTML (usar registro **Angular ng-template**). Se clonar widget que usa ng-template (ex.: `menuTemplate`), clonar também o template e renomear a referência.
- **ServiceNow:** debug: `{{data|json}}` no HTML, `$sp.log()` (grava em `sp_log`, requer `sp_admin`/`admin`), `console.log`, `spUtil.addInfoMessage/addErrorMessage/addTrivialMessage`, `debugger`; referência de escopo via `angular.element($0).scope()` + `scope.$apply()`.
- **AngularJS 1.x:** AngularJS está em **EOL desde jan/2022** (version-support-status). O widget é um controller com `controller as` (doc `guide/controller`: usar controllers só para estado/comportamento do view model, não para DOM, formatação, filtro ou compartilhar estado entre controllers — usar services).

### 🔎 Impacto no code review
- **Info/Minor:** clone sem necessidade (existia opção de embed/instance option) → sugerir embed ou option schema (O).
- **Major:** widget **Public** que lê `options.table`/`input` sem `SPWidgetAccessControl().hasPublicAccess(...)` (SS) — guests podem alcançar tabelas arbitrárias; doc sustenta a exigência.
- **Minor:** test page esquecida, Angular Provider não usado, `<script>` inline no HTML (H/AP).
- **Info:** não aceitar customização de widget base (Edit Panel) via UI Script sem justificativa; preferir clone.
- **Minor:** `server.update()` para tudo no 5-step → pedir `server.get`/`input.action` ou REST (CS/SS).
