# Dia 5 · 9.1 Baseline SP Data Tables

## Baseline SP Data Tables

**ServiceNow Instance of/with Data Tables - Paris Release**

Colunas (tabelas): Instance [sp_instance]; Instance of Carousel [sp_instance_carousel] (extends Instance); Instance with Link [sp_instance_link] (extends Instance); Instance with Menu [sp_instance_menu] (extends Instance); Instance with Table [sp_instance_table] (extends Instance); Instance of Simple List [sp_instance_vlist] (extends Instance with Table).

| Fields | Instance [sp_instance] | Instance of Carousel [sp_instance_carousel] | Instance with Link [sp_instance_link] | Instance with Menu [sp_instance_menu] | Instance with Table [sp_instance_table] | Instance of Simple List [sp_instance_vlist] |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Active | x | x | x | x | x | x |
| Additional options, JSON format | x | x | x | x | x | x |
| Bootstrap class name | x | x | x | x | x | x |
| Bootstrap color | x | x | x | x | x | x |
| Bootstrap size | x | x | x | x | x | x |
| Catalog category | | | **x** | | | |
| Catalog item | | | **x** | | | |
| Column | x | x | x | x | x | x |
| CSS | x | x | x | x | x | x |
| Display field | | | | | **x** | **x** |
| Fields | | | | | **x** | **x** |
| Filter | | | | | **x** | **x** |
| Glyph | x | x | x | x | x | x |
| HREF / URL | x | x | x | x | x | x |
| ID | x | x | x | x | x | x |
| Interval | | **x** | | | | |
| KB article | | | **x** | | | |
| KB category | | | **x** | | | |
| KB topic | | | **x** | | | |
| Link to this page | | | | | **x** | **x** |
| Maximum entries | | | | | **x** | **x** |
| Order | x | x | x | x | x | x |
| Order by | | | | | **x** | **x** |
| Order direction | | | | | **x** | **x** |
| Page | | | **x** | | | |
| Roles | x | x | x | x | x | x |
| Short description | x | x | x | x | x | x |
| Sys ID | x | x | x | x | x | x |
| Table | | | | | **x** | **x** |
| Title | x | x | x | x | x | x |
| Type | | | **x** | | | |
| Widget | x | x | x | x | x | x |

## Pontos-chave para code review (pt-BR)

Conteúdo conceitual/de configuração; sem regra de código direta.

- As tabelas "Instance of/with" estendem Instance [sp_instance]; Instance of Simple List [sp_instance_vlist] estende Instance with Table, e todas herdam os campos comuns (Active, Bootstrap class/color/size, CSS, Roles, Title, Widget etc.).
- Campos específicos: Carousel (Interval), Link (Catalog category/item, KB article/category/topic, Page, Type), Table e Simple List (Table, Fields, Filter, Display field, Order by/direction, Maximum entries, Link to this page).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_WidgetInstanceOptions.md` (last_updated 2026-09-10); `.../data-table-widget.md` (2026-09-10); `.../data-table-url-widget.md` (2026-09-10); `.../simple-list-widget.md` (2026-09-10); `.../carousel-widget.md` (2026-09-10); `.../add-slides-carousel-widget.md` (2026-11-19); `.../icon-link-widget.md` (2026-09-10); `.../icon-menu-list-widget.md` (2026-09-10); `.../link-button-widget.md` (2026-09-10).

### ✅ Confirmado / atualizado na documentação oficial
- A doc oficial só nomeia, como tabelas-base para estender, **Instance [sp_instance]** e **Instance with Table [sp_instance_table]** (esta com "fields to display table data such as Table and Filter") — c_WidgetInstanceOptions.
- **Table + Filter + Fields + Maximum entries + Order by + Order direction + Link to this page** são, de fato, opções do widget *Data table from instance definition* (data-table-widget) — coerente com a coluna `sp_instance_table` do slide.
- **Carousel:** os slides ficam numa related list **Carousel Slides** da *instância* do carousel (Widgets > Carousel > Instances > abrir instância > Carousel Slides > New). Campos do slide: Name, Order, HREF/URL, Background (imagem **1022x300 px**), Application, Carousel. A instância **precisa ter um nome** para ser selecionável em Carousel (add-slides-carousel-widget).
- **Icon Link:** Type = Page, URL, Catalog category, Catalog item, KB topic, KB article, KB category; mais Title, Glyph, Bootstrap class name, Bootstrap color e Template (Top icon, Circle icon, Color box) — coerente com a coluna "Instance with Link" do slide (que lista Catalog category/item, KB article/category/topic, Page, Type; a doc acrescenta **URL**).
- **Icon Menu List:** itens ficam na related list **Menu Items** da instância: Label, Parent Menu, Order, Parent menu Item, Page, Type, Condition, Glyph — coerente com "Instance with Menu" (icon-menu-list-widget).
- Campos comuns que aparecem nas instance options documentadas: Title, Glyph, Bootstrap color (data-table, simple-list, icon-link, link-button), Bootstrap class name (icon-link) e Bootstrap size (simple-list) — coerente com os campos herdados de `sp_instance` no slide (Active, Roles, Order, ID etc. não são descritos nos docs lidos).

### ⚠️ Divergências, defasagens ou erros do treinamento
- O slide é rotulado **"Paris Release"**; a matriz de campos não foi confirmada para Brazil: a doc oficial não publica a lista de colunas das tabelas `sp_instance_carousel`, `sp_instance_link`, `sp_instance_menu` e `sp_instance_vlist` (nem os nomes das tabelas aparecem nos docs lidos) → tratar a matriz como histórica (conhecimento do treinamento — A CONFIRMAR em `sys_db_object`/`sys_dictionary` da instância).
- **Simple List (Brazil):** as instance options documentadas são Table, Filter, Display field, **Secondary fields**, List page, Enforce field-level Read ACLs…, Link to this page, Show even when empty, View, Disable record watcher, Glyph, Bootstrap color/size, Maximum entries, List body height, Image field, Rounded images, Hide footer. **Não há** Order by / Order direction / Fields na doc — divergem da coluna `sp_instance_vlist` do slide, e **Secondary fields**, List page, View, List body height, Image field etc. **não existem no slide**.
- **Carousel:** "Interval" (slide) não aparece em carousel-widget/add-slides-carousel-widget; a doc só descreve slides e nota que, no **Employee Center Pro**, deve-se usar o widget **Content Experiences** em vez do carousel (carousel-widget). Interval → A CONFIRMAR.
- Data Table from URL definition (não presente no slide) **não suporta Maximum entries**, ao contrário de Table/Simple List (data-table-url-widget).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** o **Link Button** é um widget para aninhar em outros: Bootstrap color, **Link for button** (`?id=<page_name>`), **Contents of button** (link-button-widget).
- **ServiceNow:** *Data Table from URL definition* usa Title/Use Instance Title, Glyph, Bootstrap color, Link to this page, Fields, **Enable Filter** (condition builder só no desktop) — data-table-url-widget.
- **ServiceNow:** **Disable record watcher** (Simple List) desliga o auto-refresh por `recordWatch`, útil para listas grandes (simple-list-widget; ver diretriz de record watcher não filtrado em general-guidelines).
- **ServiceNow:** guest access exige **Public** no widget Data Table e no *Data table from instance definition* (data-table-widget).
- **AngularJS 1.x:** sem complemento específico — tema de configuração de dados. Registre apenas que os campos de `sp_instance*` chegam como dados simples via `options`/`c.options` (read-only no client).

### 🔎 Impacto no code review
- **O/Info:** não assumir nomes/colunas de `sp_instance_*` a partir do slide; conferir na instância antes de referenciar campos em script (`$sp.getValue('<campo>')`).
- **O:** ao revisar clone do Simple List, comparar com as options atuais (Secondary fields, View, Disable record watcher, Enforce ACLs) — evitar clones defasados; preferir configurar o widget baseline (Info).
- **SS:** se um widget clonado de lista aceitar `table` por parâmetro e for público, aplicar Public Table Allow List + `SPWidgetAccessControl` (ver d5-04).
- **Info:** Carousel — instância sem nome não aceita slides; em Employee Center Pro avaliar Content Experiences.
