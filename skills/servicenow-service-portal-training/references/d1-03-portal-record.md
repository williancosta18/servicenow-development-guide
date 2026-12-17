# Dia 1 · 1.3 Portal Record

## Portal Record

### The Portal Record

- Behaves like a **configuration record**
- Identifies the
  - URL suffix
  - Theme
  - Main Menu
  - Default pages
    - Homepage
    - 404
    - KB home page
    - Catalog home page
    - Login
  - Logo / Icon
  - Search Sources
  - Knowledge bases
  - Catalogs
  - CSS variables

> 📷 Imagem: formulário do registro Service Portal (campo URL suffix destacado em vermelho com valor "sp"; Title "Service Portal"; Homepage "index"; KB home page "kb_view2"; Login page "landing"; Logo; Icon; Application "Global"; 404 page "404"; Catalog home page; Main menu "SP Header Menu"; Theme "La Jolla"; Default marcado; Quick start config com JSON) e, abaixo, as related lists Search Sources (2), Knowledge Bases (1), Catalogs (1), com Order 100 Knowledge Bases e 300 Catalogs. Ao lado, o tile "New Portal — Create a new Service Portal".

## Service Portal form fields:

| Campo | Descrição |
|---|---|
| **Title** | the text to appear in the browser's tab. |
| **URL suffix** | the text string at the end of the instance URL used to access the Portal. Must be unique. (e.g. cloudd.service-now.com/cdsp) IMPORTANT: Do NOT give your Service Portal the URL suffix of an existing CMS Portal or the name "Portal". |
| **Homepage** | the Portal's homepage. Also loads when a link anywhere in the Portal is not specified. |
| **KB homepage** | identifies the page to display when the Knowledge Base is launched. |
| **Login Page** | page to display for users to login. |
| **Logo** | logo to display in the Portal's navigation bar. |
| **Icon** | image to display on the mobile homepage and browser tab. |
| **Application** | identifies the scope of the Service Portal. |
| **404 Page** | page to load when a specified Page is not found. |
| **Catalog homepage** | identifies the page to display when the Catalog is launched. |
| **Main Menu** | identifies the menu to use for Portal navigation. |
| **Theme** | identifies collection of elements used to style pages and widgets. |
| **Quick start config** | contains a JSON value to define fields and records to be configured within the Branding Editor options for this Portal. |
| **CSS variables** | identifies Portal-specific Sass variables. Overwrites Theme-level style definitions for this Portal only. |

> **IMPORTANT:** Do NOT give your Service Portal the URL suffix of an existing CMS Portal or the name "Portal".

## Related Lists:

| Lista | Descrição |
|---|---|
| **Search Sources** | select which search sources will be used when a search is performed within the portal. |
| **Knowledge Bases** | select which knowledge bases appear on the Knowledge Base Page and when searching. |
| **Catalogs** | select the catalogs to use within the portal. |

## Pontos-chave para code review (pt-BR)

- O registro de Portal funciona como registro de configuração: define URL suffix, Theme, Main Menu, páginas padrão (Homepage, 404, KB, Catalog, Login), Logo/Icon, Search Sources, Knowledge Bases, Catalogs e CSS variables.
- URL suffix deve ser único e não pode reutilizar o de um portal CMS existente nem o nome "Portal".
- "CSS variables" do portal sobrescrevem variáveis Sass do Theme apenas para aquele portal.
- O campo Application define o escopo do Service Portal.
- Quick start config é um JSON que define campos/registros configuráveis no Branding Editor.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/create-a-portal.md` (last_updated 2026-09-10); `.../assign-portal-homepage.md` (2026-09-10); `.../create-a-default-404-page.md` (2026-09-10); `.../deactivate-portal.md` (2026-09-10); `.../c_BrandingEditor.md` (2026-09-10); `.../configure-header-menu.md` (2026-11-19); `.../c_CoreConcepts.md` (2026-09-10); `.../navigate-by-portal-url.md` (2026-09-10); `.../portal-css.md` (2026-09-10); `.../properties-service-portal.md` (2026-11-19); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10)

### ✅ Confirmado / atualizado na documentação oficial
- Criação: **All > Service Portal > Portals > New**; role **admin** ou **sp_admin**; tabela do portal `sp_portal` (create-a-portal, portal-css).
- Campos confirmados: Title, URL suffix, Homepage, KB home page, Login page, Logo, Icon, Default, Application, 404 page, Catalog home page, Main menu, Theme, Quick start config, CSS variables.
- **Main menu** referencia a tabela *Instances with Menu* `[sp_instance_menu]`; **Theme** referencia `sp_theme`; **Catalogs** vêm de `sc_catalog` (create-a-portal). O header menu só aparece se o tema tiver um header associado (configure-header-menu).
- Related lists: **Knowledge Bases** (só categorias das KBs selecionadas aparecem no KB categories widget) e **Catalogs** (um ou mais). Por padrão o Service Portal está associado ao Service Catalog.
- **Quick start config** — exemplo oficial (os `sys_id` referem-se a registros da instância):
  ```json
  [{ "tagline": { "table": "sp_instance", "sys_id": "<sys_id>", "field": "title" },
     "hero_background": { "table": "sp_container", "sys_id": "<sys_id>", "field": "background_image" } }]
  ```
- **CSS variables** do portal: "use apenas para definir variáveis; regras CSS vão em CSS Includes (desde Madrid podem usar Sass/LESS)". O Branding Editor grava logo padding e cores neste campo (c_BrandingEditor).
- Precedência de CSS (menor → maior): Bootstrap 3.3.6 → Branding Editor/CSS variables do portal → CSS variables do Theme → Page CSS → Widget CSS → **Widget instance CSS**; "o Theme CSS deve ser usado ao máximo" (portal-css).
- Framework: o sufixo da URL escolhe o portal (tema e configurações) e carrega a homepage configurada, a menos que haja `id` na URL (c_CoreConcepts).

### ⚠️ Divergências, defasagens ou erros do treinamento
- **URL suffix**: slide proíbe o de um portal CMS existente e o nome "Portal" × doc: deve ser único e **evitar palavras reservadas como `portal` e `cms`** e termos protegidos de JavaScript (create-a-portal). Ampliar a regra.
- **Title**: slide "texto da aba do browser" × doc: aparece como `<Page Title> - <Portal Title>`; existe a opção **Hide portal name** para ocultá-lo.
- **Homepage**: slide "também carrega quando um link não especifica" × doc: "página que os usuários veem primeiro após o login"; o carregamento sem `id` está descrito em c_CoreConcepts.
- **Icon**: slide "tela inicial mobile e aba do browser" × doc: "ícone na barra de endereço"; cada portal pode ter um ícone distinto.
- **Application**: slide "identifica o escopo" × doc: campo **não editável, Global por padrão**.
- **404 page**: além do campo, doc cita a propriedade `glide.service_portal.default_404_page` (padrão `404`; deve coincidir exatamente com o nome/ID); sem página atribuída, usa-se a 404 padrão com o *breakout game widget* (create-a-default-404-page, properties-service-portal).
- **Logo**: o Branding Editor escala para máx. **46 px de altura × 200 px de largura** (c_BrandingEditor).
- **Campos ausentes no slide** (doc atual): *Catalog category home page*, **Inactive** (+ *Alternate portal*), **Hide portal name**, **Support right-to-left languages**, **Use portal-specific authentication**, **Enable local login**, **Portal Identity Providers** (Okta e Microsoft Azure), **Enable favorites** e, em *AI Search*, **Enable AIS**, **Search Application** e **Search Results Configuration**. O slide lista "Search Sources" como related list; a doc de criação lista apenas Knowledge Bases e Catalogs (Search Sources não confirmado na doc lida — A CONFIRMAR).
- Slide mostra portal "Default" marcado: doc diz que **Default** é "o portal a usar como principal"; o portal padrão **não pode ser desativado** (deactivate-portal).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - **Desativar portal**: marcar **Inactive** e opcionalmente **Alternate portal**; redirecionamento troca o suffix do portal inativo pelo do alternativo (use *page route maps* se as páginas diferirem). Usa **HTTP 302 temporário** para não desindexar páginas públicas. Não é possível desativar o portal default, portais usados como alternativos nem `/mesp`. Mensagens ficam em `sys_ui_message` (deactivate-portal).
  - **Propriedades**: `glide.service_portal.user_criteria_enabled` (padrão `true`; com User Criteria ativo define permissões de widgets, instâncias, páginas e search sources), `glide.sp.entitlement.override` (padrão `admin`), `glide.service_portal.sso.early_redirect.portals` (lista de suffixes para ir direto ao IdP SSO) (properties-service-portal).
  - **Autenticação por portal** (Okta/Azure) sem customizar login; **RTL**: gera CSS espelhado automaticamente (create-a-portal).
  - URL: `https://<instance>/<suffix>/<guest language>/<keywords>?id=<page id>&lang=<language>`; links dentro de widgets usam `<a href="?id=sc_home">` (navigate-by-portal-url).
  - Header menu = **Theme com header** + **Main menu** (`sp_instance_menu`) associado ao portal (configure-header-menu).
- **AngularJS 1.x:** navegação por `?id=` é resolvida pelo framework do portal; nos widgets, links em HTML usam `<a href="?id=sc_home">` (navigate-by-portal-url). Evitar `window.location` direto — preferir mecanismos do portal (conhecimento geral AngularJS — A CONFIRMAR; ver capítulos de navegação).

### 🔎 Impacto no code review
- Não hardcodar `sys_id` de portal, page, catálogo ou KB em widgets; `$sp.getPortalRecord()` retorna o GlideRecord do portal atual de `sp_portal` (c_GlideSPScriptableScopedAPI, last_updated 2026-09-10) e `$sp.getParameter()` lê parâmetros de URL. Os `sys_id` do Quick start config são instance-specific e não migram entre instâncias sem ajuste (conhecimento geral — A CONFIRMAR) (Minor).
- CSS de portal: validar que `CSS variables` contém **somente variáveis**; regras vão em CSS Includes (C — Minor, sustentado por create-a-portal/c_CustomCSS).
- Garantir que widgets não dependam de um suffix fixo (`/sp`); portais podem ter suffix diferente ou estar inativos com redirecionamento (SS/CS — Minor).
- Em update sets de portal verificar: URL suffix único e sem `portal`/`cms`; 404 definida; Main menu e Theme referenciados existirem no destino (Info).
