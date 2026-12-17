# Dia 5 · Cap. 7 — Style the Widget

## 4. Style the Widget

## Style a Widget

- Use the **CSS – SCSS** editor to create specific styles for the Widget
- **Bootstrap** and **Font Awesome** are installed in the platform and can be referenced in HTML

> 📷 Imagem: editor "CSS - SCSS" com o código abaixo.

```css
.btn-form-menu {
  vertical-align: inherit;
  padding: inherit;
  background: none;
}

.panel-title {
  word-wrap: break-word;
}
```

**Code from the Simple List Widget**

```html
<div class="panel panel-{{::c.options.color}}">
```

> 📷 Imagem: widget Simple List "My Open Incidents" com cabeçalho laranja e lista de incidentes (ex.: "Rain is leaking on main DNS Server" INC0000016 • 4mo ago; "JavaScript error on hiring page of corporate website" INC0000040 • 4mo ago; "Can't launch 64-bit Windows 7 virtual machine" INC0000019 • 4mo ago; "Sales forecast spreadsheet is READ ONLY" INC0000018 • 4mo ago).

**Code from the Approvals Widget**

```html
<a><i class="fa fa-arrow-left m-r-sm" aria-hidden="true"></i>Previous</a>
```

> 📷 Imagem: botão "Previous" com ícone de seta à esquerda (circulado em vermelho).

## Custom CSS

- Recall from the *Service Portal Fundamentals* class, you learned external CSS can also be brought in by copying-and-pasting the code into a Style Sheet record and then attaching it to a Theme record using the CSS Includes Related List. Once created, a Style Sheet can be attached to any Theme record.

## Bootstrap

- **CSS**: visit getbootstrap.com/docs/3.3/css/ if you are interested in learning more about Bootstrap's CSS Classes.
- **Components**: visit getbootstrap.com/docs/3.3/components/ if you are interested in learning more about the reusable components Bootstrap offers.
- Ensure you are set to learn about version **3.3.6** as this is the version loaded in ServiceNow.

## Font Awesome

- Visit fontawesome.com/icons to see the list of the most current icons and examples on how to use them in HTML.
- Service Portal developers do their best to include the most current release of Font Awesome with every new ServiceNow release.

## Hierarchy of Applying Style

> 📷 Imagem: diagrama em degraus com seta "CSS Hierarchy" descendente; da camada mais geral à mais específica: Bootstrap defaults → Branding Editor/Portal CSS → Theme CSS → Page Specific CSS → Container / Row / Column CSS → Widget CSS → Widget Instance CSS.

It is important to understand the hierarchy of the styles applied in your Service Portal and what CSS will be overwritten by which component.

## Pontos-chave para code review (pt-BR)

- Estilos específicos do widget ficam no editor CSS - SCSS do widget; Bootstrap (3.3.6) e Font Awesome já estão disponíveis na plataforma e podem ser referenciados no HTML.
- CSS externo deve ser trazido via registro Style Sheet associado ao Theme (CSS Includes Related List), reutilizável em qualquer Theme.
- Hierarquia de precedência (do mais geral ao mais específico): Bootstrap defaults → Branding Editor/Portal CSS → Theme CSS → Page Specific CSS → Container/Row/Column CSS → Widget CSS → Widget Instance CSS; o mais específico sobrescreve o anterior.
- Ao consultar documentação de Bootstrap, usar a versão 3.3.6 (a carregada no ServiceNow).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/portal-css.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/c_CustomCSS.md` (2026-09-10); `platform-user-interface/service-portal/scss-primer.md` (2026-09-10); `platform-user-interface/service-portal/font-icons-dependency.md` (2026-09-10); `platform-user-interface/service-portal/widget-dependencies.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/styling-right-to-left-languages.md` (2026-09-10); `platform-user-interface/service-portal/enable-text-resize.md` (2026-09-10); `platform-user-interface/service-portal/enable-dark-theme.md` (2026-09-10); `platform-user-interface/service-portal/create-theme-variant.md` (2026-10-27); `api-reference/SPModal-API.md` (2026-09-10); AngularJS: https://docs.angularjs.org/api/ng/directive/ngClass, /ngStyle, /ngShow, /ngIf, /ngCloak, https://docs.angularjs.org/guide/forms, https://docs.angularjs.org/guide/expression (lidos via raw.githubusercontent.com/angular/angular.js/master).

### ✅ Confirmado / atualizado na documentação oficial
- `portal-css` (Brazil) confirma **Bootstrap 3.3.6** como default quando nenhum outro CSS é definido; permite Bootstrap CSS Helper Classes em qualquer campo de portal que aceite CSS e classes de *responsive utilities* (`visible-lg`, `hidden-md`) para mostrar/ocultar containers.
- Ordem de precedência oficial (do mais geral ao mais específico): **Bootstrap defaults → Branding Editor theme colors/Portal CSS** (campo CSS variables em `sp_portal`) **→ Theme CSS** (campo CSS variables em `sp_theme`) **→ Page CSS** (*Page Specific CSS* em `sp_page`) **→ CSS classes** (containers/rows/columns) **→ Widget CSS** (campo CSS em `sp_widget`, sobrescreve container/column/row) **→ Widget instance CSS** (campo CSS em `sp_instance`, sobrescreve todos).
- Doc recomenda usar **Theme CSS "o máximo possível"** para evolução flexível do portal.
- Criação de tema (`c_CustomCSS`): campos do `sp_theme` incluem **Turn off SCSS compilation**, **CSS variables** (somente variáveis; regras CSS vão em CSS Includes), **Header/Footer**, **Fixed header/footer**. Em **CSS Include** (related list): **Source** = *Style Sheet* (tabela `sp_css`) ou *URL*; **Lazy Load**; **RTL CSS file URL**. Sass e LESS são aceitos em CSS Includes desde Madrid.
- `scss-primer`: SCSS é superset do CSS (todo CSS válido é SCSS válido); variáveis `$`, nesting, operadores, mixins e funções do compilador do Service Portal.
- Font Awesome: o exemplo oficial do `SPModal-API` usa `<i class="fa fa-warning" aria-hidden="true"></i>` — o prefixo `fa fa-*` e `aria-hidden="true"` (ícone decorativo) estão alinhados ao slide.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Bootstrap e Font Awesome instalados". **Bootstrap 3.3.6 confirmado**; a doc consultada **não informa a versão do Font Awesome** — slide ("mais recente a cada release") não é verificável: (conhecimento geral — A CONFIRMAR).
- Slide manda ler `getbootstrap.com/docs/3.3`. Bootstrap 3 já não é mantido pelo upstream — (conhecimento geral — A CONFIRMAR); na prática a referência válida continua sendo 3.3.x porque é o que o portal carrega.
- Hierarquia do slide agrupa "Container/Row/Column" e omite o nível **"CSS classes"**; a doc diz também que "em alguns casos, estilos default de **acessibilidade** podem sobrescrever o CSS definido no portal".
- Slide: CSS externo "via copiar/colar em Style Sheet e anexar ao Theme" — a doc acrescenta a opção **Source = URL** (CSS externo sem copiar) e o flag **Lazy Load** (carrega o CSS Include de forma assíncrona; deve ter o mesmo valor em todos os CSS Includes do tema e **não** é recomendado em portais com *flash* de conteúdo sem estilo).
- Slide **não** informa que `Theme CSS variables` aceita apenas variáveis (ex.: `$navbar-inverse-bg: #3a3f51 !default;`) — regras de seletor ali são erro de uso.

### ➕ Complementos (não cobertos no material)
- **ServiceNow — SCSS no widget:** o compilador do Service Portal **não suporta todas** as funções Sass. Marcadas **No** em `scss-primer`: `complement()`, `invert()`, `opacify()/fade-in()`, `transparentize()/fade-out()`, `change-color()`, `ie-hex-str()`, todas `str-*` (`str-length`, `str-index`...), `to-upper-case/to-lower-case`, `random()`. Disponíveis (Yes): `lighten/darken/saturate/desaturate`, `rgba($color,$alpha)`, `mix`, `adjust-color`, `scale-color`, `percentage/round/ceil/floor/abs/min/max`, `unquote/quote`, funções de lista.
- **ServiceNow — guidelines:** usar **variáveis SCSS** para reuso e **nomes de variáveis para cores** (em vez de hex solto); considerar mobile (evitar eventos *mouse-over*); evitar `<script>` inline no template.
- **ServiceNow — dependências de CSS:** CSS incluído como Dependency **não é escopado** e pode quebrar outro CSS da página (`font-icons-dependency`); dependências carregam sob demanda (ou "Include on page load"); manter pequenas. Fontes de ícones (ex.: Material Icons) → anexar a um `sp_css` e criar **Dependency** (CSS Includes related list).
- **ServiceNow — RTL:** SCSS de tema/página/widget/instância é convertido automaticamente para RTL (propriedades direcionais suportadas pelo RTLCSS); **CSS puro** em dependências, CSS interno e inline **não** é convertido.
- **ServiceNow — acessibilidade:** propriedades `glide.service_portal.resize_text.{portal_url_suffix}.enable_rem_conversion` (e `...base_font`) habilitam redimensionar texto até 200%; para CSS Includes custom a doc manda **converter px → rem**.
- **ServiceNow — temas:** *Coral* com **Theme Variant Mappings** (ex.: Coral Dark) e **Dark mode** por usuário (User Profile > Theme Variants) → CSS de widget com cores fixas pode destoar no dark; usar variáveis do tema (inferência a partir das doc de variantes).
- **ServiceNow — escopo do CSS do widget:** a doc lida não descreve o escopo do CSS do widget (se prefixado por instância/widget); (conhecimento geral — A CONFIRMAR). Assuma que seletores genéricos (`.panel-title`, `.btn`) podem afetar outros widgets e use classe-raiz própria.
- **AngularJS 1.x — não há `::ng-deep`/encapsulamento:** `::ng-deep`, `:host` e *view encapsulation* são conceitos do Angular 2+; no AngularJS os estilos são globais (nenhum Shadow DOM) — (conhecimento geral AngularJS — A CONFIRMAR).
- **AngularJS 1.x — `ng-class`:** aceita string, objeto ou array: `ng-class="{'has-error': f.nome.$invalid && f.nome.$touched, active: c.sel === item}"`, `ng-class="[c.sizeCls, {disabled: c.busy}]"`. Preferir `ng-class` a `ng-style` (que injeta estilo inline e vence qualquer CSS, exceto `!important`).
- **AngularJS 1.x — classes automáticas do `ngModel`:** `ng-valid`, `ng-invalid`, `ng-pristine`, `ng-dirty`, `ng-touched`, `ng-pending` (+ `ng-valid-<key>`/`ng-invalid-<key>`) → estilize validação via CSS: `input.ng-invalid.ng-touched { border-color: #a94442; }` sem JS extra.
- **AngularJS 1.x — `ng-show` × `ng-if`:** `ng-show/hide` só alterna a classe `.ng-hide` (`display:none`), mantém no DOM e escopo; `ng-if` remove/recria o DOM e **destrói/recria o scope** (cuidado com `:first-child` e com `ng-model` primitivo). `ng-cloak` evita o *flash* de `{{ }}` não compilado.
- **AngularJS 1.x — one-time binding:** `{{::c.options.color}}` (usado no slide `panel-{{::c.options.color}}`) avalia uma vez e libera o watcher quando o valor fica definido — bom para classes derivadas de options estáticas.
- **AngularJS 1.x — EOL:** suporte encerrado em jan/2022; a doc ServiceNow Brazil não declara a versão do AngularJS usada no portal. "AngularJS 1.5 + Bootstrap 3.3.6" do treinamento: Bootstrap confirmado, AngularJS 1.5 (conhecimento geral — A CONFIRMAR).

### 🔎 Impacto no code review
- **C · Major:** CSS no widget com seletores globais/genéricos (`.btn`, `.panel-title`, `body`, `h1`) sem classe-raiz do widget → risco de regressão em outros widgets.
- **C · Minor:** cores/medidas hardcoded em vez de variáveis SCSS/de tema (guideline oficial); `px` em vez de `rem` quando o portal usa text resize.
- **C · Minor:** uso de funções SCSS marcadas "No" no `scss-primer` (falha de compilação ou ignoradas) — validar compilação no Widget Editor.
- **C · Minor:** `!important` e estilos inline/`ng-style` para contornar a hierarquia — preferir ajustar no nível certo (Theme CSS/variáveis; "Theme CSS o máximo possível").
- **D · Major:** CSS de terceiros como Dependency não escopado; verificar se quebra outros widgets; manter dependências pequenas.
- **C/I · Minor:** CSS puro (dependências/inline) com `left/right` hardcoded não é espelhado em RTL; usar SCSS ou **RTL CSS file URL**.
- **H · Minor:** ícones decorativos sem `aria-hidden="true"` (exemplo oficial usa).
- **H · Info:** `ng-show` vs `ng-if` coerente com a necessidade de manter/recriar scope.
