# Dia 1 · 1.6 Page

## Page

> 📷 Imagem: screenshot de uma página do portal (organize cloud labs) com menu Home, My actions, Knowledge Base, Tours, System Administrator; título "Executive Desktop" (Dell Precision 690), imagem de um computador, opções CPU Speed, Memory, Operating System, Special Requirements e botões Add attachments, Cancel, Order Now.

- A single page of content
- Private URL
- Usable in many portals
- Styled by a CSS Theme
- Displays content and informations via Widgets
- Widgets come to life on a Page
- Column-built containers

The parent-element of a Page is a Portal. While Portals change the appearance and behavior of Pages, there is no parent-child relationship between Portals and Pages. The system can apply any Portal settings to any Page.

## Page: Layout

> 📷 Imagem: painel "Layouts" com opções de layout: Container, 12, 6+6, 3+9, 9+3, 3+6+3, 4+4+4, 3+3+3+3, 2+2+2+2+2+2.

- The structure of the Service Portal is built with the Bootstrap framework
- Grid System
- Structure:
  - Containers
  - Rows
  - Columns (12 per row)

Bootstrap is a free and open-source front-end web framework with a mobile-first approach that is used to design web sites, pages, and applications. It contains HTML and CSS based design templates for typography, forms, buttons, navigation, and other interface components. It also includes optional JavaScript extensions. Bootstrap only concerns itself with front-end development.

> 📷 Imagem: área de canvas vazia com o texto "Drag and drop a set of columns from the Left pane or use the plus [+] button - then drag and drop widgets inside" e um botão azul [+].

## Page: Containers

- First element to add to the Page are **Containers**
- Divides the Page into sections
  - First container automatically placed on the canvas when a Page is created

> 📷 Imagem: container vazio no canvas com o texto "Drag and drop a set of columns from the Left pane or use the plus [+] button - then drag and drop widgets inside" e botão [+].

- Two ways to add additional Containers to the Page
  1. Drag a Container element to the canvas
  2. Select the Add (+) icon on the canvas header

> 📷 Imagem: Page Designer com abas Widgets/Pages e filtro "Filter Widget"; (1) elemento "Container" da seção Layouts sendo arrastado para o canvas; (2) botão Add (+) destacado no cabeçalho do canvas ao lado de "Container".

Service Portal designs typically have very specific content placements. The Page layout must first be configured to ensure these elements appear in the right position.

When a *Container* is added to the Page, a record is inserted on the **Container [sp_container]** table to manage the individual properties of that container *(e.g. Name, Order, Screen reader title, etc..)*.

## Page: Rows and Columns

- Containers are divided into **Rows** and **Columns**
- Controls how content is displayed on the Page

> 📷 Imagem: Page Designer com aba Widgets, seção Layouts (Container, 12, 6+6); o layout "6 | 6" destacado é arrastado para dentro do container no canvas.

- More than one row can be added to a container

> 📷 Imagem: container com duas linhas (uma linha de coluna única e outra com três colunas), indicado por seta vermelha com a legenda "Two rows in one container" e ícone de laptop "Demo".

When a *Row* is added to a Container, a new record is inserted on the **Row [sp_row]** table to manage the individual properties of that row.

When a *Column* is added to a Row, a new record is inserted on the **Column [sp_column]** table to manage the individual properties of that column.

You learned in **Service Portal Fundamentals** that the alignment of content on a Page is a very important. Nothing in your design should look like it is randomly placed. Everything on the Page should be connected visually by an invisible line. The Page framework you configure should create strong lines to ensure viewer focus and to make sure the Page looks clean and sophisticated.

## Pontos-chave para code review (pt-BR)

- Conteúdo conceitual/de configuração; sem regra de código direta.
- A estrutura da página usa Bootstrap (grid de 12 colunas por linha): Container → Row → Column; cada elemento gera registro em `sp_container`, `sp_row` e `sp_column`.
- Portais não são "pais" de páginas: a mesma página pode ser usada em vários portais e é estilizada por um CSS Theme.
- O alinhamento do conteúdo deve ser planejado via layout da página (nada posicionado aleatoriamente).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_Pages.md` (last_updated 2026-09-10); `.../t_ConfigureAPage.md` (2026-09-10); `.../portal-css.md` (2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../configure-page-security.md` (2026-09-10); `.../configure-main-tag-on-page.md` (2026-09-10); `.../analyze-page-performance.md` (2026-09-10); `.../configure-widget-loading-order.md` (2026-09-10); `.../reroute-page.md` (2026-09-10); `.../create-a-portal.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10).

### ✅ Confirmado / atualizado na documentação oficial
- Hierarquia: página → **container** → linhas/colunas → widgets. Páginas são referenciadas por **page ID**, "podem ser referenciadas em mais de um portal" e as páginas base servem como modelo (c_Pages).
- O layout "alinha-se ao grid do Bootstrap e **sempre soma 12**" (t_ConfigureAPage). Caminho: **Service Portal > Service Portal Configuration > Designer** (o "Page Designer" do slide é o *Service Portal Designer*; a árvore de nós fica no *Page Editor*).
- Tabelas confirmadas: **Pages `[sp_page]`** e **Containers `[sp_container]`**. Campos de `sp_page`: *Title, ID, Application, Public, Draft, Roles, Short description, Page Specific CSS, Dynamic page title, Clone Page, Use SEO script, SEO script, Human readable URL structure*. O **ID** define a URL (`.../<suffix>/?id=<page_id>`).
- Campos de `sp_container`: *Name, Order* (menor número aparece acima), *Page, Screen reader title, Semantic tag* (None, Main, Header, Nav, Section, Article, Details, Summary, Time, Fig caption), *Application, Width* (**Fixed** | **Fluid**), *Parent class, CSS class, Background color / image / style* (Default, Cover, Contain, Repeating), *Bootstrap alternative, Move to header*.
- **Move to header** faz o container "grudar" no header (subheader, sem scroll). Colunas têm campos **Size - xs / sm / md / lg**.
- **Draft**: só `admin` vê; os demais recebem 404. **Public** vence **Roles** ("se Public e roles, a página continua acessível a qualquer um"). Usuário sem a role vê o link no menu, mas abrir a página dá "page not found" (configure-page-security).
- Sem CSS definido, todos os elementos usam **Bootstrap 3.3.6** (portal-css) — ou seja, a versão do treinamento ainda é a documentada no Brazil. Helpers de visibilidade (`visible-lg`, `hidden-md`) são citados para mostrar/ocultar containers.
- Precedência de CSS documentada (portal-css): Bootstrap defaults → Branding Editor/Portal CSS → **Theme CSS** → **Page Specific CSS** → CSS classes → **Widget CSS** (sobrescreve container/coluna/linha) → **Widget instance CSS** (sobrescreve tudo).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "The parent-element of a Page is a Portal" seguido de "no parent-child relationship" — contraditório. Doc: páginas "não têm relação definida com registros de portal" (sp-what-to-know) e podem estar em vários portais.
- "Private URL": na prática a URL da página é definida pelo **page ID** (`?id=`), e a página pode ser **Public**; não é "privada" por padrão.
- Os nomes de tabela **`sp_row`** e **`sp_column`** não aparecem nos docs lidos (só `sp_container`, `sp_page`, `sp_instance`). (A CONFIRMAR — manter como no slide.)
- Slide cita só Name/Order/Screen reader title; a doc inclui campos que influenciam review: **Semantic tag, Width, Bootstrap alternative, Move to header**.
- Inconsistência interna da doc (não do treinamento): create-a-portal diz que o tema é o "nível mais baixo" e que Branding Editor o sobrescreve; portal-css diz que o tema sobrescreve o Branding/Portal CSS. Verificar na instância antes de decidir onde colocar estilos.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** **Bootstrap alternative** desativa o grid Bootstrap no container: ignora *Width*, a classe Bootstrap da linha e os *Size - xs/sm/md/lg* das colunas — só usar com CSS próprio para container/row/column.
- **ServiceNow:** **Semantic tag = Main** (apenas **um** elemento por página; pode ser container, row ou column, **não widget**) melhora SEO/acessibilidade; com "None", tudo entre header e footer fica em `<main>`.
- **ServiceNow:** **Dynamic page title**, **Human readable URL structure** e **SEO script** (script include padrão `SPSEOHeaderTags`) para SEO; **Clone Page** de página base cria nova instância de cada widget.
- **ServiceNow:** **Page Route Map** (`sp_page_route_map`) redireciona referências de widgets a um page ID sem clonar widgets base.
- **ServiceNow:** Font icons por página: anexar o arquivo à página e declarar `@font-face` em *Page Specific CSS* com `src: url('/<sys_id do anexo>.iix')`.
- **ServiceNow:** **Performance Analyzer** (propriedade `sp_allow_perf_debug_option_for_portals`, lista de suffixes) mede *Widget Load Time*, *ACL Execution time*, *DB Call Execution Time*, *Business Rule Execution Time*, *Ajax Calls Time*; **defer load** de widgets (Viewport/Parallel) reduz o custo de página.
- **ServiceNow:** user criteria também pode ser aplicado à **página** (Who Can View / Cannot View), além de roles.
- **Bootstrap 3 / front-end:** os helpers de visibilidade Bootstrap só escondem via CSS: o widget oculto continua sendo carregado/executado (conhecimento geral — A CONFIRMAR); usar *defer load* ou separar widgets pesados em outra página (diretriz de general-guidelines).

### 🔎 Impacto no code review
- **H/C:** não criar grid manual (`<div class="row">`/`col-*`) quando o layout de página resolve; se usar, soma de colunas = 12 por linha. Evitar `Bootstrap alternative` sem CSS próprio. (Minor)
- **C:** estilos devem seguir a precedência (theme/page antes de widget/instance CSS); evitar `!important` e CSS global dentro de widget que vaze para outros widgets. (Minor)
- Page `Public`/`Draft`/`Roles` coerentes com a segurança do widget (configure-widget-security exige configurar página e widget juntos) — item de segurança/acesso. (Major se página pública expõe widget sem controle de tabela)
- Acessibilidade: container com *Screen reader title* e um único `Main` por página (Info).
- Layout de página não gera código; revisar apenas campos de CSS/Classe e referência a page IDs fixos nos widgets (preferir Page Route Map a clonar).
