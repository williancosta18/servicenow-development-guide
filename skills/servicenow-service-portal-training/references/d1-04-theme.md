# Dia 1 · 1.4 Theme

## Theme

### Theme

- Personalizes the look and feel of a Service Portal
- Applies the organization's branding and style
- Defines the Header and Footer to display

> 📷 Imagem: "Same Page, Different Theme" — a mesma página de Knowledge Base (Applications) exibida com o Theme "La Jolla" (cabeçalho verde-escuro) e com o Theme "Consumer Service Portal" (cabeçalho preto, destaques em vermelho).

Themes serve to provide consistente branding across an entire Service Portal. The Header and Footer instructions are included in a **Theme** record.

The images on this page, ilustrate how the same Portal Page looks when different Themes are applied.

More Themes are avaliable if additional Service Portal plugins are actived or created new.

## Pontos-chave para code review (pt-BR)

Conteúdo conceitual/de configuração; sem regra de código direta.

- O Theme concentra o branding do portal e define Header e Footer exibidos; a mesma página muda de aparência conforme o Theme aplicado.
- Themes adicionais ficam disponíveis com plugins extras do Service Portal ou podem ser criados.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_CustomCSS.md` (last_updated 2026-09-10); `.../portal-css.md` (2026-09-10); `.../c_BrandingEditor.md` (2026-09-10); `.../enable-la-jolla-brand-update.md` (2026-09-10); `.../create-theme-variant.md` (2026-10-27); `.../enable-dark-theme.md` (2026-09-10); `.../configure-header-menu.md` (2026-11-19); `.../header-widget.md` (2026-09-10); `.../sample-footer-widget.md` (2026-09-10); `.../theme-preview-widget.md` (2026-09-10); `.../configure-theme-mapping-embeddables.md` (2026-09-24); `.../font-icons-dependency.md` (2026-09-10); `.../properties-service-portal.md` (2026-11-19); AngularJS: https://raw.githubusercontent.com/angular/angular.js/master/src/ng/directive/ngCloak.js e .../ngClass.js

### ✅ Confirmado / atualizado na documentação oficial
- Theme = registro em **Service Portal > Themes** (`sp_theme`); define o estilo/branding do portal e é "o nível mais baixo de configuração de estilo": alterações do Branding Editor ou de componentes (CSS de widget/container) o sobrescrevem (create-a-portal, configuring-service-portal).
- **Header e Footer** vêm da tabela `sp_header_footer` e "são widgets, configuráveis da mesma forma"; associam-se ao tema nos campos **Header** e **Footer** (c_CustomCSS). Também existem **Fixed header** / **Fixed footer** (fixam no topo/rodapé ao rolar).
- Campos do tema: **Name**, **Turn off SCSS compilation**, **Application**, **Header**, **Footer**, **Fixed header**, **Fixed footer**, **CSS variables** (ex.: `$sp-logo-margin-x: 15px !default;`, `$navbar-inverse-bg: #3a3f51 !default;`).
- Related lists: **CSS Include** (Source = *Style Sheet* em `sp_css` ou *URL*; **Lazy Load** assíncrono; **RTL CSS file URL**) e **JS Include** (Source = *UI Script* em `sys_ui_script` ou *URL*). Lazy Load deve ter o **mesmo valor em todos os CSS Includes do tema** e não é recomendado se houver *flash* de conteúdo sem estilo.
- Hierarquia de CSS (menor → maior): Bootstrap 3.3.6 → Branding Editor/CSS variables do portal → CSS variables do **Theme** → Page CSS → Widget CSS → Widget instance CSS (portal-css). "Use o Theme CSS o máximo possível". Estilos padrão de acessibilidade podem sobrescrever o CSS do portal.
- **Branding Editor** (Quick Setup + Theme Colors): cores de **Navbar**, **Brand** e **Text**, gravadas no campo **CSS variables** do portal; preview em tempo real via **Theme Preview widget** (c_BrandingEditor, theme-preview-widget).
- Header menu = Theme com header + Main menu do portal; "até que um tema com header seja associado ao portal, o menu do header não aparece" (configure-header-menu).
- **Header menu widget**: não é arrastado para a página; configurado via portal/tema; **clonar não é suportado** (KB0697352). **Sample Footer widget** é exemplo clonável; footer é adicionado pelo Theme (header-widget, sample-footer-widget).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide mostra "La Jolla" e "Consumer Service Portal" como exemplos × doc Brazil: o branding **La Jolla** é aplicado pelo plugin `com.glide.service-portal.themes.la-jolla` (WCAG-AA de contraste; ativo por padrão em instâncias novas, **precisa ser ativado em instâncias atualizadas**; aplica-se a `/sp` e `/sp_config` somente se o portal não foi modificado) (enable-la-jolla-brand-update). O tema atual de referência é o **Coral**, com *theme variants* (ex.: **Coral Dark**) (create-theme-variant). "Consumer Service Portal" não aparece nos docs lidos (A CONFIRMAR).
- Slide: "Themes adicionais por plugins" × doc: o La Jolla Brand exige **subscrição** em produção (avaliação gratuita em sub-produção) (enable-la-jolla-brand-update).
- Slide não cita que Theme **não é só visual**: inclui **JS Includes**, CSS Includes e SCSS compilado (ver `glide.sp.theme.parse_scss`).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - **Theme variants** (role admin): em **Service Portal > Themes > Coral > Theme Variant Mappings > New** informar *Name*, *Theme variant* (ex.: Coral Dark), CSS variables/descrição/logo, *Matching Next Experience Theme Variant* e *Virtual Agent branding* (opcionais conforme disponibilidade) (create-theme-variant).
  - **Dark mode**: usuário escolhe em **User Profile > Theme Variants > Dark mode** (guest: menu **Theme**); refresh do portal (enable-dark-theme).
  - **Embeddables**: no tema, seção CSS variables, campo **Matching NOW experience theme** aponta o tema do UI Builder; sem seleção, usa o tema UI Builder padrão (configure-theme-mapping-embeddables).
  - `glide.sp.theme.parse_scss` (padrão `true`): CSS compilado é entregue como link (melhor cache em visitas repetidas); `false` embute inline (properties-service-portal).
  - **Font icons**: criar `sp_css` com `@font-face` (anexo `.iix`), associar a uma **Dependency** via CSS Includes; "CSS como dependência não é escopado" (font-icons-dependency).
  - Boas práticas: logo máx. 46 × 200 px no Branding Editor; texto redimensionável até 200% (Enable text resize) e suporte RTL via **Support right-to-left languages** no portal.
- **AngularJS 1.x:**
  - `ng-class` aplica classes dinamicamente a partir de expressão (string, array ou objeto), preferível a manipular `className`/`style` no DOM (ngClass.js):
    ```html
    <div ng-class="{'text-danger': c.data.late, 'bg-info': !c.data.late}"></div>
    ```
  - `ng-cloak` evita o *flash* do template Angular não compilado (usa a regra CSS `[ng-cloak], .ng-cloak { display:none !important }`) — útil quando CSS Lazy Load causa FOUC (ngCloak.js; relação com Lazy Load: conhecimento geral AngularJS — A CONFIRMAR).

### 🔎 Impacto no code review
- Estilo global → **Theme CSS variables/CSS Includes**, não CSS de widget/instância; evitar `!important` e seletores globais em CSS de widget/dependência pois "CSS de dependência não é escopado" (C/D — Minor).
- `CSS variables` do tema só aceita variáveis; regras vão em CSS Include (C — Minor).
- Lazy Load: valor consistente em todos os CSS Includes do tema (C — Minor, sustentado por c_CustomCSS).
- Não clonar o Header Menu widget (não suportado); customizar header via Theme/Header (H/AP — Minor).
- Respeitar contraste WCAG-AA do branding La Jolla ao sobrescrever cores (C — Info).
- Em update sets, incluir Theme, CSS/JS Includes, Header/Footer e Menu referenciados; theme variants e mapping dependem de plugins/branding existentes no destino (Info).
