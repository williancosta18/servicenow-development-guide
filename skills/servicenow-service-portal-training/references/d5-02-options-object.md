# Dia 5 · 8.1 The Options Object

## 5. The Options Schema

## The options Object

- Stores the Widget Instance Options' values
- Sent to the Client controller by the server when the Widget loads on a Page
- The object is read-only

> 📷 Imagem: à esquerda, Widget Editor com a janela "Widget Options Schema - Simple List Demo (simple_list_demo)" aberta (campos Label, Name, Type, Hint, Default value, Form section) a partir do item "Edit option schema" do menu de contexto do widget; à direita, o Designer com a configuração das opções da instância do widget "My Open Incidents" (Data: Table, Filter, Display field, Secondary fields; Behavior: List page, Link to this page, Show even when empty). Legendas: "Create Options using the Options Schema in the Widget Editor" e "Configure Widget Instance Options in the Designer".

Open the **Widget Options Schema** window by selecting the item on the Widget's *Context menu*, or *ctrl+right-click* on a live Widget Instance. Select the plus icon (+) to create a new Option. Configure the record and select **Save**.

| Campo | Descrição |
|---|---|
| **Label** | user friendly name of the Option. |
| **Name** | platform name of the Option *(use snakecase, like_this)*. |
| **Type** | select the field type of the Option. *(Depending on the Type you select, you may be prompted to complete additional fields)*. |
| **Hint** | helpful suggestion to configure the Option properly. |
| **Default value** | provide users with guidance on how to properly fill out this field. |
| **Form section** | identifies a section on the Widget Options Schema form. Can select from **Behavior**, **Data**, **Presentation**, or **Other options** *(default)*. |

> **IMPORTANT:** There is a limited selection of Option field types.

## The options Object (referência de sintaxe)

Reference the object variables using the following syntax:

- **c.options.my_option** (client-side)
- **options.my_option** (server-side)

> 📷 Imagem: diagrama do ciclo Server Script ↔ Client Script, com `c.server.update();` voltando do cliente para o servidor.
>
> - Server Script (caixa azul):
>   - **data**: object of property/value pairs sent to the client
>   - **input**: modified 'data' object sent from the client
>   - **options**: read-only object of Widget instance Options property/value pairs sent to the client
> - Client Script (caixa verde):
>   - **data**: serialized data object received from the server script
>   - **options**: read-only object of Widget instance Options property/value pairs received from the client

Examples:

**HTML template**

```html
<h2>{{::options.title}}</h2>
```

**Client script**

```javascript
function() {
  var c = this;
  console.log(c.options.text_color)
}
```

**Server script**

```javascript
(function() {
  $sp.log(options.text_color)
})();
```

## Pontos-chave para code review (pt-BR)

- O objeto `options` guarda os valores das opções da instância do widget, é enviado pelo servidor ao client controller no carregamento da página e é **somente leitura**.
- Sintaxe de acesso: `c.options.my_option` no client script e `options.my_option` no server script; no HTML template, `{{::options.title}}`.
- Opções são criadas no Widget Options Schema (Label, Name, Type, Hint, Default value, Form section) e configuradas por instância no Designer.
- O Name da opção deve usar snake_case (ex.: `like_this`); há uma seleção limitada de tipos de campo para Options.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_WidgetInstanceOptions.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/c_ConfigureWidgetInstances.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/widget-api-reference.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); AngularJS: https://docs.angularjs.org/guide/expression (one-time binding), https://docs.angularjs.org/api/ng/directive/ngIf (lidos via raw.githubusercontent.com/angular/angular.js/master).

### ✅ Confirmado / atualizado na documentação oficial
- Acesso: `options.optionName` no server script e `c.options.optionName` no client script (exemplos oficiais com `text_color`; `$sp.log(options.text_color)` registra em `sp_log`, conforme troubleshooting).
- Tipos disponíveis no option schema (lista oficial): **String, Boolean, Integer, Reference, Choice, Field_list** (depende de table), **Field_name** (depende de table) e **Glide_list**.
- Armazenamento: o **schema** fica em JSON no campo **Option schema** de `sp_widget`; os **valores por instância** ficam em JSON no campo **Additional options, JSON format** de `sp_instance`.
- Criação: *Service Portal Configuration > Widget Editor* → menu do widget → **Edit option schema** → **+** → Label, Name, Type, Hint, Form section (+ campos conforme o Type) → **Save**. Papel: `admin` ou `sp_admin`. Se nenhuma Form section for escolhida, o default é **Other options**.
- Configuração por instância: *Service Portal Designer* → ícone de edição da instância (ou CTRL+right-click no widget); vários instances do mesmo widget permanecem independentes. Cada widget adicionado a uma página cria um registro em `sp_instance`.
- `c.options` é **somente leitura** (`widget-dev-guide`) e representa "os valores usados para invocar o widget no servidor".

### ⚠️ Divergências, defasagens ou erros do treinamento
- **"The object is read-only"**: vale para o client (`c.options`). No server script a doc oficial **atribui** valores a `options` para definir defaults (`options.text_color = options.text_color || "blue"`); portanto "read-only" não é regra absoluta no servidor — não gravar nada em `options` esperando persistência (a doc não indica que a mudança seja salva na instância — inferência, A CONFIRMAR).
- **"Default value"** do slide ("guidance de preenchimento") — a doc diz que defaults ajudam a entender cada opção, **mas** "antes de o valor ser definido numa instância, a variável aparece como **undefined**" e manda **definir defaults no server script**. Não assumir que o *Default value* do schema popula `options`.
- Diagrama do slide: no Client Script, `options: ... received from the client` — o correto é **recebido do servidor** (o servidor envia `options` e `data` ao client).
- Slide: "snake_case" para Name — é convenção coerente com os exemplos (`text_color`, `maximum_entry_count`), mas **não é regra imposta** pela doc consultada.
- Slide lista só os campos do formulário do schema; **não menciona** a alternativa oficial de **armazenar options em tabela** (ver Complementos).
- Template HTML: slide usa `{{::options.title}}`; a doc só documenta `options` em client/server scripts. O padrão controller-as `c.options.title` é o seguro; `options` direto no escopo do template: (conhecimento geral — A CONFIRMAR) — o troubleshooting oficial confirma que `data` e `server` existem no `$scope` do widget, mas não `options`.

### ➕ Complementos (não cobertos no material)
- **ServiceNow — options em tabela:** para tipos fora da lista (ou filtros, busca/consulta de options), criar tabela que **estende `sp_instance`** (campos base) ou **`sp_instance_table`** (inclui *Table* e *Filter*), definir campos, ajustar *Form Layout*, e no widget preencher **Data table** + slushbucket **Fields**. Doc avisa: mais difícil de manter e adiciona chamadas ao servidor — usar só para options complexas/pesquisáveis.
- **ServiceNow — defaults:** padrão oficial no server script:
```javascript
(function() {
  options.text_color = options.text_color || "blue";
  options.maximum_entry_count = options.maximum_entry_count || 5;
})();
```
- **ServiceNow — estado vazio:** "widget sem options aparece em branco"; garantir **estado default** que explique a configuração necessária (e/ou *Demo data*, que só aparece no Widget Editor, não no Designer). Widgets sem informação por padrão só aparecem após configurar a instância.
- **ServiceNow — limites:** o guideline oficial sugere amarrar limites a uma option: `gr.setLimit(options.limit || 100)`; evitar queries sem `setLimit`. Definir options de `table`/`filter` aumenta a superfície de dados: a API **SPWidgetAccessControl** (Global) verifica se a tabela fornecida tem acesso concedido ao widget (doc: "Check whether a provided table is granted access to a widget") — avaliar para widgets genéricos tipo "Simple List".
- **ServiceNow — embedded widgets:** opções podem ser passadas ao embutir: `$sp.getWidget('widget-cool-clock', options)` (exemplo oficial em `c_NestedWidgets`); reuse (embed) em vez de clonar (`general-guidelines`).
- **AngularJS 1.x — one-time binding `::`:** `{{::c.options.title}}`/`ng-bind="::c.options.title"` fica estável após o primeiro valor definido e remove watchers — adequado a options (imutáveis no client). Cuidado: se o valor ainda for `undefined` no primeiro digest, o watcher continua até ser definido; depois congela.
- **AngularJS 1.x — `ng-if`/`ng-show` por option:** `ng-if="c.options.show_footer"` remove/recria o DOM e **o scope** (cria scope filho; `ng-model` de primitivos dentro dele precisa de objeto: `c.form.x`); `ng-show` apenas oculta (classe `.ng-hide`).
- **AngularJS 1.x — `ng-class` com options:** `ng-class="'panel-' + c.options.color"` / `class="panel panel-{{::c.options.color}}"`; validar valor default no server script para não gerar `panel-undefined`.
- **AngularJS 1.x — EOL:** suporte encerrado em jan/2022 (docs.angularjs.org "Version Support Status"); a doc ServiceNow Brazil não declara a versão do AngularJS do Service Portal. A doc de widgets afirma que o desenvolvimento usa "AngularJS, Bootstrap e a ServiceNow API".

### 🔎 Impacto no code review
- **O · Major:** option lida sem default no server script (a doc: aparece `undefined` antes de configurada) → widget em branco/erro; exigir defaults e estado vazio (O/SS).
- **SS · Major:** option usada diretamente em `GlideRecord`/`addEncodedQuery` (table/filter) sem `setLimit`, sem validação e sem controle de acesso (considerar `GlideRecordSecure`/SPWidgetAccessControl) (O/SS).
- **O · Minor:** tipo de option inadequado (ex.: String para algo que cabe em Choice/Boolean/Reference/Field_name); campos fora dos tipos suportados → options em tabela (`sp_instance`/`sp_instance_table`) só quando necessário.
- **O · Minor:** `Name` fora de snake_case/sem `Hint`/sem Form section (cai em *Other options*) — convenção, não regra oficial.
- **CS · Minor:** tentar alterar `c.options` esperando persistência (é read-only; usar `c.data`/`server.update()`).
- **H · Minor:** `options.x` solto no template — preferir `c.options.x` (ver divergência) e `::` para valores estáticos.
- **SS · Info:** `$sp.log(options...)` e `console.log` de debug devem ser removidos antes de promover (boa prática geral — a doc de troubleshooting apenas descreve esses métodos como ferramentas de depuração).
