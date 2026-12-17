# Dia 1 · 1.7 Widgets

## Widgets

- Display content on Pages
- Performs one function
- Reusable component that can be individually customized to
  - Present data
  - Perform an action
  - Access a service
- Same Widget can be added multiple times on a Page
- Can have a different configuration every time it is used

> 📷 Imagem: exemplos de widgets: banner "iPhone 6S", lista "Popular Items" (Apple iPad 3), relógio analógico, jogo de blocos (Score/Lives) e widget "My Approvals" (CHG0000037 - A failed RAID controller card needs to be replaced on PSORA1; Requestor System Administrator; Start 2018-11-28 02:30:00; End 2018-11-28 06:30:00; botões Reject e Approve).

More than 190 Widgets are provided in the base system. They are:

- Reusable
- Self-contained
- Secure
- Practical
  - Search
  - Requests
  - Forms
  - Lists
  - Connect
  - And more!

> **TIP:** Additional Widgets are available for free on the ServiceNow Developer Share site. Navigate to https://developer.servicenow.com and select **Connect > Share** from the menu. Filter projects by selecting the **Service Portal Widgets** Category on the left. Consider sharing any Widgets you create in the future here too!

## Widget Instances

- The individual use of a Widget on a Page
- A Widget Instance record is created on the **Instance [sp_instance]** table when a Widget is dropped onto a Page
- Stores the properties of the Widget's individual use *(page location, data, CSS)*

> 📷 Imagem: Service Portal Designer (portal "sp", página "Service Portal") com busca "icon" na lista de widgets (Icon Link, Icon Menu List, Single Icon Menu); setas tracejadas vermelhas do widget "Icon Link" para três instâncias no canvas: "Request Something", "Knowledge Base" e "Get Help", abaixo do banner "How can we help?".

In the example shown, the **Icon Link** Widget is dragged onto the canvas three separate times. Each time this activity is performed, a **Widget Instance** record is automatically created by the system to document the unique use of the Widget. Each Widget Instance is then configured to look and behave as required.

The properties for the left-most Widget Instance are:

- Title: **Request Something**
- Short description: **Browse the catalog for services and items you need**
- Type: **Page**
- Page: **sc_home**

The properties for the middle Widget Instance are:

- Title: **Knowledge Base**
- Short description: **Browse and search for articles, rate or submit feedback**
- Type: **Page**
- Page: **kb_view2**

## Widget Instances: Options

- Select the Widget Instance's **edit** icon
- Available Options are based on the Widget type

> 📷 Imagem: dois exemplos com a legenda "Widget Type" apontando para o tipo do widget e o ícone de edição (lápis) da instância. À esquerda, widget "Icon Link" ("Request Something") cujo formulário de opções tem as seções Data (Type: Page, Page: sc_home), Presentation (Title, Short description, Bootstrap color, Bootstrap class name, Glyph, Template: Circle icon). À direita, widget "Simple List" ("My Open Incidents", INC0000016 "Rain is leaking on main DNS Server") cujo formulário tem Data (Table: incident [incident], Filter, Display field: Short description, Secondary fields: number, sys_updated_on, List page), Behavior (Link to this page: ticket, Show even when empty, View) e Presentation (Glyph, Bootstrap color, Bootstrap size, Maximum entries, List body height, Image field, Rounded images, Hide Footer); botão Save em ambos.

Set properties such as:

- Bootstrap color
- Display and secondary fields
- Filter
- Glyph
- Short description
- Table
- Title

Widget Instances get their logic from the base Widget template, client scripts, server scripts, HTML, and CSS.

## Pontos-chave para code review (pt-BR)

- Conteúdo conceitual/de configuração; sem regra de código direta.
- Widget = componente reutilizável que executa uma função; o mesmo widget pode ser usado várias vezes na página com configurações diferentes.
- Cada uso gera um registro em `sp_instance`, que guarda propriedades do uso individual (posição na página, dados, CSS); as opções disponíveis dependem do tipo de widget.
- A lógica da instância vem do widget base (template, client script, server script, HTML e CSS): variações por instância devem ser feitas via opções, não duplicando o widget.
- Existem mais de 190 widgets base (reutilizáveis, autocontidos, seguros), e widgets extras podem ser obtidos no Developer Share.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/service-portal-widgets.md` (last_updated 2026-09-10); `.../widget-showcase.md` (2026-09-10); `.../c_ConfigureWidgetInstances.md` (2026-09-10); `.../c_WidgetInstanceOptions.md` (2026-09-10); `.../icon-link-widget.md` (2026-09-10); `.../simple-list-widget.md` (2026-09-10); `.../sp-diagnostic-tool.md` (2026-09-10); `.../compare-widget-versions.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../widget-user-criteria.md` (2026-09-10); `.../configure-widget-loading-order.md` (2026-09-10); `.../general-guidelines-developing-widgets.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10); `.../embeddables-service-portal.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/expression, https://docs.angularjs.org/guide/providers e https://docs.angularjs.org/misc/version-support-status.

### ✅ Confirmado / atualizado na documentação oficial
- Instância: "referência a um widget que contém localização, propriedades e CSS específicos da instância"; adicionar o mesmo widget várias vezes cria várias instâncias. Registro em **`sp_instance`** com referência ao widget, referência à coluna e config (campos + **Additional options, JSON format**).
- Widgets base são **somente leitura** ("para se beneficiar de atualizações futuras"); clones são *custom* e **não recebem** atualizações do original (service-portal-widgets, widget-showcase).
- Registros de widget: **All > Service Portal > Widgets** (`sp_widget`). Instance options: Designer → ícone de edição da instância, ou CTRL+right-click → *Instance options*.
- Opções do **Icon Link** (doc): *Title, Glyph, Bootstrap class name, Type* (Page, URL, Catalog category, Catalog item, KB topic, KB article, KB category), *Page, Bootstrap color, Template* (Top icon, Circle icon, Color box).
- Opções do **Simple List** (doc): *Table, Filter, Display field, Secondary fields, List page, Link to this page, Show even when empty, View, Glyph, Bootstrap color, Bootstrap size, Maximum entries, List body height, Image field, Rounded images, Hide footer* — além das citadas abaixo em Complementos.
- A Widget Library lista categorias: Example, Service Catalog, Knowledge Management, Service Status, Service Portal configuration, List and form e Search widgets.

### ⚠️ Divergências, defasagens ou erros do treinamento
- **"More than 190 widgets"**: a doc Brazil não informa quantidade e diz que a Widget Library "não é uma lista definitiva" devido ao número variável de widgets. Não citar o número como fato atual.
- **Developer Share ("Connect > Share")**: não há menção nos docs lidos; não foi possível confirmar o caminho/existência atual do site. (A CONFIRMAR — e widgets de terceiros exigem code review antes de uso.)
- O slide trata "Widget" como "performs one function … secure": a doc não garante segurança por padrão; **a segurança do widget é configurada por você** (Public/Roles/tabelas permitidas — ver Complementos).
- Slide diz que a instância guarda "page location, data, CSS": a doc confirma localização, propriedades e CSS, e especifica que a *location* é uma **referência à coluna** (não coordenadas).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** **Simple List** — *Enforce field-level Read ACLs on Filter query terms* (e a propriedade `glide.service_portal.enable_acls_for_encoded_query_in_list = true` força isso sempre) e *Disable record watcher* (desliga atualização automática da lista).
- **ServiceNow:** **Widget context menu** (CTRL+right-click, requer `admin`/`sp_admin`): *Widget performance, Instance options, Instance in Page Editor, Show Widget Customizations, Widget Options Schema, Widget in Form Modal, Widget in Editor, Log to console: $scope.data / $scope*.
- **ServiceNow:** **Widget diagnostics** — *Show Widget Customizations* colore: verde = Base, amarelo = Cloned, azul = New, vermelho = Customized. "Customized" = widget base alterado (código, option schema, dependencies, ng-templates ou Angular Providers). *Compare with previous version* só existe para widgets customizados alterados diretamente (não para new/cloned/base).
- **ServiceNow:** **Option schema** guarda opções em JSON na instância; tipos: String, Boolean, Integer, Reference, Choice, Field_list, Field_name, Glide_list. Para tipos fora dessa lista usar tabela de extensão (mais difícil de manter). Valores indefinidos até a instância ser salva: definir defaults no server script (`options.x = options.x || ...`).
- **ServiceNow:** instâncias podem ter **User criteria** (Who Can View/Cannot View), **defer load** (Viewport/Parallel, placeholder) configurados por widget.
- **ServiceNow:** widgets "sem informação por padrão" ficam em branco até configurar a instância; guideline oficial: dar **estado padrão/demo data** (demo data aparece no Widget Editor, não no Designer).
- **AngularJS 1.x:** cada instância executa uma instância própria do controller (`c`), então estado local fica isolado; para compartilhar entre instâncias usar service/factory (singleton). Expressões de baixo custo: `{{::c.options.title}}` (one-time binding, https://docs.angularjs.org/guide/expression) para opções que não mudam após o carregamento da instância.
- **AngularJS 1.x:** AngularJS está EOL desde 01/2022; novos widgets continuam sendo AngularJS no Service Portal, e a doc oferece **Embeddables** (UI Builder) como caminho sem reconstrução AngularJS.

### 🔎 Impacto no code review
- **O/SS:** variação por instância via option schema + defaults no server script; widget sem estado padrão (fica em branco) → Minor/Info (diretriz oficial).
- **SS:** widgets com opção `table` (ex.: Simple List clonado) devem respeitar ACL (`GlideRecordSecure` — conhecimento geral, A CONFIRMAR) e, se **Public**, validar tabela com `SPWidgetAccessControl().hasPublicAccess(...)` antes de `GlideRecord(options.table)` (configure-widget-security). (Blocker/Major quando público sem controle.)
- **SS:** list-widgets sem `setLimit` → usar `options.limit`/`Maximum entries` (guideline: `gr.setLimit(options.limit || 100)`). (Major em tabelas grandes)
- **CS:** `recordWatch` sem filtro e auto-refresh via `server.update()/spUtil.update()` em loop são anti-padrões documentados (Major).
- Clone de widget base para mudanças que cabem em opções/CSS de instância é desnecessário: perde upgrades (Minor/Info). Preferir *embed* ou instance options.
- Ao revisar update sets, conferir se o widget "Customized" (vermelho) é intencional e se há *Compare with previous version* aplicável.
