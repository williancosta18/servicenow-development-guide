# Dia 1 · 1.1 Portal Configuration

## Portal Configuration

### The /sp_config Homepage

> 📷 Imagem: menu lateral do Application Navigator em "Service Portal" com os itens Service Portal Home, Service Portal Configuration (destacado em vermelho), Portals, Announcements, Themes, Page Route Maps, Pages, Widget Instances, Widgets, CSS, Log Entries, Menus, Headers & Footers, Dependencies, Angular Providers, Properties, Usage Overview.

> 📷 Imagem: página inicial /sp_config ("Service Portal — Create rich, engaging and modern experiences to help your business run better. Select one of the options below to continue") com a barra superior (Branding Editor, Designer, Portals, Pages, Widgets, Portal Tables, Tours) e tiles:

| Tile | Descrição |
|---|---|
| Branding Editor | Customize your portal's title, logo and theme colors. Preview changes as you make them |
| Designer | Create and layout pages with drag-and-drop functionality. Preview pages as you make changes |
| Page Editor | Configure the properties of pages, containers and widgets from a map view |
| Widget Editor | Create widgets from scratch or customize an existing one. Write HTML, CSS, and JavaScript with real-time preview |
| New Portal | Create a new Service Portal |
| Get Help | Browse guides, tutorials and videos to learn how to set up, configure and customize your portals |

- Provides access to the resources needed to design, develop, and maintain Service Portal components
- Select a **tile** or a **menu** to access a specific Portal configuration Page

The */sp_config* homepage provides access to all of your Service Portal components. Select a tile in the middle of the Page or a Menu Item to access a specific Portal configuration Page.

Two ways to access the */sp_config* homepage:

1. Navigate to **Service Portal > Service Portal Configuration** on the Application Navigator *(the /sp_config homepage opens in a new browser window)*.
2. Append **/sp_config** to the end of the instance URL *(e.g. instance_name.service-now.com/sp_config)*.

> **TIP:** Select the ServiceNow logo on any configuration Page to be return the /sp_config homepage.

## Pontos-chave para code review (pt-BR)

Conteúdo conceitual/de configuração; sem regra de código direta.

- `/sp_config` é o ponto de acesso central para Branding Editor, Designer, Page Editor, Widget Editor e criação de portais.
- Acesso via Application Navigator (Service Portal > Service Portal Configuration) ou anexando `/sp_config` à URL da instância.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/service-portal-configuration-page.md` (last_updated 2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../configuring-service-portal.md` (2026-09-10); `.../sp-config-widgets.md` (2026-09-10); `.../navigate-by-portal-url.md` (2026-09-10); `.../c_BrandingEditor.md` (2026-09-10); `.../service-portal-roles.md` (2026-09-10); `.../enable-la-jolla-brand-update.md` (2026-09-10); `.../configure-header-menu.md` (2026-11-19); `.../properties-service-portal.md` (2026-11-19)

### ✅ Confirmado / atualizado na documentação oficial
- Acesso confirmado: **Service Portal > Service Portal configuration** (abre em **nova aba**) ou anexar `sp_config` à URL: `https://<instance name>.service-now.com/sp_config` (service-portal-configuration-page).
- A doc descreve a página com tiles **Branding Editor, Designer, Page Editor, Widget Editor e Help** (alt text da imagem oficial) — o tile "New Portal" do slide não é citado na doc atual; a criação oficial é por **Service Portal > Portals > New** (create-a-portal, ver d1-03).
- A página de configuração é uma camada visual com preview em tempo real sobre as mesmas tabelas da plataforma: "tudo que você cria na página de configuração também aparece em uma tabela na UI da plataforma" (sp-what-to-know).
- Os próprios editores são **widgets** (Service Portal Config Overview na homepage `sp_config`, Portal Config no Branding Editor, SP Page Map no Page Editor, SP Portal Map, Theme Preview, Widget Edit Panel). São **internos e não podem ser estendidos**; vêm do plugin `com.glide.service-portal.config`, ativado automaticamente com o `com.glide.service-portal.esm` (sp-config-widgets).
- Papel exigido: **admin** ou **sp_admin** (sp-what-to-know). Em portais de tabelas, o menu "Portal Tables" da barra superior dá acesso a Themes, Instance with Menu etc. (configure-header-menu).
- Fluxo oficial recomendado: (1) upgrade do Service Portal → (2) criar/atualizar portal → (3) Branding Editor → (4) páginas e widgets → (5) busca → (6) controle de acesso (configuring-service-portal).
- Estrutura de URL de portal/página: `https://<instance>/<portal suffix>/<guest language>/<keywords>?id=<page id>&lang=<language>&<page parameters>`; `?id=index` identifica a página (navigate-by-portal-url).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: tiles "Designer / Page Editor / Widget Editor / New Portal / Get Help" e barra com "Tours" × doc atual lista apenas Branding Editor, Designer, Page Editor, Widget Editor e Help; "Tours" e "New Portal" não aparecem na doc lida (interface pode variar por versão do plugin; tratar o slide como ilustrativo).
- Slide: Application Navigator com itens "Service Portal Home", "Usage Overview", "Announcements" etc. × a doc atual cita **Service Portal > Service Portal Configuration, Portals, Themes, Pages, Properties, CSS, Dependencies, Widgets**; "Usage Overview" provavelmente corresponde hoje a **Usage Insights / Analytics Dashboard** (roles `portal_analytics_admin`/`portal_analytics_viewer`) (A CONFIRMAR — a doc lida não mapeia o nome antigo). A lista exata de itens do menu não consta integralmente na doc.
- Slide: dica "clique no logo ServiceNow para voltar à /sp_config" — não confirmada em nenhuma doc lida (conhecimento da UI — A CONFIRMAR).
- O slide não menciona o **role requerido**: sem `admin`/`sp_admin` o acesso à configuração falha.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - O plugin **Service Portal La Jolla Brand** `[com.glide.service-portal.themes.la-jolla]` atualiza os portais `/sp` e `/sp_config` com a marca La Jolla (logo, favicon, background de login, hero banner, theme e instance options) **se o registro do portal não foi modificado**; ativo por padrão em instâncias novas, mas deve ser ativado em instâncias atualizadas (enable-la-jolla-brand-update). Ou seja, `/sp_config` é ele próprio um portal brandable.
  - Propriedades úteis em **Service Portal > Properties**: `glide.sp.debug` (liga `$compileProvider.debugInfoEnabled`, padrão `false`), `glide.sp.show_console_error` (mostra a admins erros de browser nas páginas, padrão `true`), `glide.service_portal.default_404_page` (padrão `404`) e `sp_allow_perf_debug_option_for_portals` (habilita o Performance Analyzer para `sp_admin`/`admin` nos portais listados; padrão `sp`) (properties-service-portal).
  - URLs aceitam `lang=<idioma>` e keywords amigáveis para SEO (`glide.service_portal.enable_human_readable_urls`, padrão `true`). Parâmetros de página são lidos nos widgets por `$sp.getParameter`; se faltarem, ocorre "You are either not authorized or record is not valid" (navigate-by-portal-url).
  - Modos de configuração: o Branding Editor tem abas **Quick Setup** e **Theme Colors**; cores ficam no campo **CSS variables** do portal (c_BrandingEditor).
- **AngularJS 1.x:** não há conceito Angular central neste capítulo; os editores são widgets Angular. Referência: o modelo "widget = directive + controller" fica em d1-02 (https://raw.githubusercontent.com/angular/angular.js/master/docs/content/guide/directive.ngdoc).

### 🔎 Impacto no code review
- Sem regra de código direta. Ao revisar update sets, lembrar que alterações feitas pelo Branding Editor/Designer geram registros nas tabelas normais (`sp_portal`, `sp_page`, `sp_instance`, `sp_container` etc.); revisá-los como configuração versionável (Info).
- Não customizar nem clonar widgets de `sp_config` (internos, não extensíveis) (Info/Minor).
- `glide.sp.debug=true` em produção degrada performance (a doc afirma que está desligado por padrão "para melhorar performance") — apontar como Minor se um fix script/update set o ligar.
