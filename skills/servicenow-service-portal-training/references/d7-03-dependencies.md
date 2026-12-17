# Dia 7 · Cap. 12 — Dependencies

## 11. Dependencies

## Dependencies

- Collection of JavaScript and CSS files that link Widgets to 3rd party
  - Libraries
  - Style sheets
  - AngularJS modules
- Manage internal/external resources

> 📷 Imagem: Diagrama: Widget ← Widget Dependency ← (JS Includes ← UI Script) e (CSS Includes ← Style Sheet).

Dependencies are loaded asynchronously from the server when needed by the Widget.

Consider creating Widget Dependency records in the **Global** scope so it can be accessed by any Widget in the platform.

> **TIP:** Keep the list of Dependencies per Widget as small as possible for more efficient load times. The more Dependencies you add, the more content it must download to render on the Page.

## Dependencies

- **Angular module name** is important if you are adding an AngularJS module
  - Value MUST match the name of the module you are bringing in
- **JS Includes** and **CSS Includes** records identify internal or external scripts
  - If there are multiple records, use the **Order** field to identify the order of operation

> 📷 Imagem: Formulário "Widget Dependency" (bootstrap-slider): Name = bootstrap-slider; Application = Global; Include on page load (desmarcado); Angular module name = ui.bootstrap-slider (destacado por seta vermelha). Abas relacionadas destacadas: "JS Includes (2)" e "CSS Includes (1)". Lista JS Includes (filtro Dependency = bootstrap-slider) com 2 registros, Order 100: /scripts/libs/bootstrap-slider/bootstrap-slider.min.js e /scripts/libs/bootstrap-slider/directive.slider.js; colunas Order, JS Include, JS file URL, UI script ((empty)).

1. Open the Widget that will depend on the scripts, select **New** on the *Dependencies* Related List.
2. Complete Widget Dependency form as required:

| Campo | Descrição |
|---|---|
| **Name** | name of the record. |
| **Include on page load** | `true` if the dependency should be loaded during the initial page load, `false` if the dependency should load only when the linked Widget is loaded. |
| **Angular module name** *(optional)* | provide the name of the module exactly as it is defined in the module you are bringing in. |

3. Save and remain on the form.
4. Attach the script(s) using the Related Lists.
   - **JS Includes**
     - **Display name** – name of the record.
     - **Source** – if **URL** is selected, use the **JS file URL** field to identify the external (online) path, if **UI Script** is selected, use the **UI script** field to identify the internal record.
   - **CSS Includes**
     - **Name** – name of the record.
     - **Source** – if **URL** is selected, use the **CSS file URL** field to identify the external (online) path, if **Style Sheet** is selected, use the **Style sheet** field to identify the internal record.

> **TIP:** If you modify a UI Script that is part of a Widget Dependency, you *may* need to clear your browser cache for the changes to display in the Widget Instance on a Portal Page.

## Bring 3rd Party Directives Into the Platform

- Paste code from a
  - JavaScript (.js) file into a **UI Script** record
  - Cascading Style Sheet (.css) files in **Style Sheet** record
- **UI Scripts** provide a way to package JavaScript into a reusable form
- **Style Sheets** are internally stored Cascading Style Sheets (CSS)

UI Scripts can be called from Client Scripts, other client-side script objects, and from HTML code.

## Example

> 📷 Imagem: Widget "SC Catalog Item", aba "Dependencies (3)" (outras abas: Angular Providers (2), Angular ng-templates, Included in Pages (2), Instances (2), Versions). Lista de dependências (filtro Widget = SC Catalog Item): dialog-polyfill, sp_codemirror_includes, HeisenbergRetinaIcons. Uma seta aponta de sp_codemirror_includes para o formulário Widget Dependency: Name = sp_codemirror_includes; Application = Global; Include on page load (desmarcado); Angular module name (vazio). Abas "JS Includes (1)" e "CSS Includes (1)"; JS Includes (filtro Dependency = sp_codemirror_includes) com 1 registro: Order 100, JS Include /scripts/libs/sp_codemirror_includes.js, JS file URL /scripts/libs/sp_codemirror_includes.js, UI script (empty).

This example details the **SC Catalog Item** Widget has three Dependencies.

A closer examination of the **sp_codemirror_includes** Dependency record details this collection is made up of one **JS Includes** record and one **CSS Includes** record.

## Pontos-chave para code review (pt-BR)

- Manter a lista de Dependencies por widget a menor possível (mais conteúdo a baixar = renderização mais lenta da página).
- Considerar criar Widget Dependency no escopo **Global** para reuso por qualquer widget da plataforma.
- `Angular module name` deve corresponder exatamente ao nome do módulo AngularJS importado.
- Com vários JS/CSS Includes, usar o campo **Order** para definir a ordem de carga; `Include on page load` = true carrega no load inicial, false apenas quando o widget vinculado é carregado.
- Bibliotecas de terceiros entram via UI Script (JS) e Style Sheet (CSS) internos, ou via URL externa; alterações em UI Script podem exigir limpar o cache do navegador.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dependencies.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/font-icons-dependency.md` (2026-09-10); `platform-user-interface/service-portal/angular-providers.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/client-script-reference.md` (2026-09-10); `platform-user-interface/service-portal/c_NestedWidgets.md` (2026-09-10); `platform-user-interface/service-portal/configure-widget-loading-order.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); AngularJS: https://docs.angularjs.org/guide/module, https://docs.angularjs.org/guide/di, https://docs.angularjs.org/api/ng/provider/$sceDelegateProvider, https://docs.angularjs.org/api/ng/service/$templateRequest, https://docs.angularjs.org/api/ng/service/$templateCache, https://docs.angularjs.org/misc/version-support-status

### ✅ Confirmado / atualizado na documentação oficial
- Papel: "link JavaScript and CSS files to widgets to create dependencies between widgets and third-party libraries, external style sheets, and angular modules". Dependencies "are loaded asynchronously from the server when needed". Quanto mais dependências, mais conteúdo a baixar: manter a lista mínima. Papel exigido: `sp_admin` ou `admin`.
- Fluxo oficial: (1) **Service Portal > Dependencies** → criar o *dependency package*; (2) salvar e adicionar arquivos nas related lists **JS Includes** / **CSS Includes**; (3) em **Service Portal > Widgets**, related list **Dependencies** → **Edit** (slushbucket) para associar ao widget.
- Campos do Dependency: **Name**, **Application** (escopo do registro), **Include on page load** (marcado = carrega no *initial page load* do Service Portal; desmarcado = só quando o widget vinculado é carregado) e **Angular module name** (opcional; "nome do módulo Angular carregado, para que possa ser **injetado na aplicação Angular do Service Portal**").
- JS/CSS Include: **Display name** + **Source**. JS: `URL` ou `UI script` (campo UI Script → **System UI > UI Scripts**). CSS: `URL` ou `Style Sheet` (registro da tabela `sp_css`, **Service Portal > CSS**).
- O modelo de widget embutido possui `dependencies` ("third-party libraries to load before the widget executes"); a doc de Widget dev guide define Dependencies como "external resource used by your widget such as JavaScript or CSS files".
- No Widget Editor, o menu **Show > Dependencies** lista Angular Providers associados e recursos externos do widget (angular-providers).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Consider creating Widget Dependency records in the **Global** scope". A doc só define o campo Application ("application scope for the dependency record") e **não** recomenda Global; é heurística do instrutor.
- Slide mostra coluna/campo **Order** para ordenar JS Includes. Os campos documentados nas related lists são apenas Display name e Source; **Order** não aparece na doc lida (não contradiz; manter, mas — A CONFIRMAR).
- Slide: "UI Scripts can be called from Client Scripts, other client-side script objects, and from HTML". Para uso no Service Portal, a doc exige que o **UI Type** do UI Script seja **All** ou **Mobile / Service Portal** (scripts "Desktop" usam APIs legadas não suportadas) e que `g_form` global **não** pode ser usado em UI Script nem em client controller; em Validation scripts usa-se `g_ui_scripts` e o UI Script deve ter Global = false.
- Slide: "Paste code from a .css file into a Style Sheet record" sem ressalva. Doc: **CSS incluído como dependency "is not scoped and can disrupt other CSS on a page"**.
- Slide: "Include on page load" sem contexto de custo; a doc só diz que marcado carrega no load inicial — implica custo para todas as páginas do portal (inferência).
- Slide mostra o exemplo como "New na related list Dependencies"; o fluxo atual documentado é criar o pacote em **Service Portal > Dependencies** e associá-lo ao widget via **Edit**.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Ícones de fonte: criar `sp_css` com `@font-face`, anexar a fonte e usar o sys_id do anexo em `src: url('/<sys_id>.iix')`; depois incluir o CSS em uma dependency (font-icons-dependency). Alternativa para um único widget: incluir o font icon no próprio widget.
  - **Defer load** de widgets de página (Service Portal Designer > Widgets > form): *In which order* = **Viewport** (carrega quando entra na tela) ou **Parallel** (logo após o load), por device type, com `Placeholder dimensions` JSON (`mobile/desktop/tablet` com `height`/`width`), "Limit widget size to placeholder" (evita layout shift) e Placeholder Template (skeleton). Complementa dependências na performance de página.
  - Preferir **Angular Provider** (Directive/Factory/Service) para código AngularJS próprio; usar Dependency para bibliotecas/módulos de terceiros. Para templates: registro **Angular ng-template** em vez de `<script type="text/ng-template">` inline.
  - Escopo de segurança/performance: evitar arquivos grandes (fontes/mídia de `sys_attachment`) em dependências globais (general-guidelines: "avoid large files and attachments").
- **AngularJS 1.x:**
  - `Angular module name` deve ser o nome passado em `angular.module('ui.bootstrap-slider', [...])` no arquivo da lib. Se o módulo declara dependências (`angular.module('a', ['b'])`), os módulos `b` precisam estar carregados antes: módulos requeridos carregam antes do requerente; provider → `config` → `run` (guide/module).
  - Libs minificadas/third-party devem usar anotação **inline array** ou `$inject`; anotação implícita pelo nome do parâmetro quebra sob minificação, e `ng-strict-di` faz o AngularJS lançar erro em anotação implícita (guide/di). Em widgets SP a doc mostra injeção por nome de parâmetro (`function(formatterFactory){...}`).
  - URLs externas em `ng-include`/templates/`$http` com recurso "trusted": o AngularJS usa **SCE** — por padrão `trustedResourceUrlList` é `['self']`; origens externas exigem `$sceDelegateProvider.trustedResourceUrlList(['self','https://cdn.exemplo.com/**'])` ou `$sce.trustAsResourceUrl(url)`; `$templateRequest` armazena templates em `$templateCache`. Em versões mais antigas do AngularJS o nome é `resourceUrlWhitelist` (hoje marcado `@deprecated` em favor de `trustedResourceUrlList`; a versão do AngularJS do SP não é informada na doc — A CONFIRMAR qual API está disponível).
  - AngularJS não tem lazy loading nativo de módulos (usa-se lib de terceiros como ocLazyLoad) (conhecimento geral AngularJS — A CONFIRMAR); no SP o equivalente é deixar **Include on page load** desmarcado.
  - Não adicionar AngularJS/jQuery/Bootstrap duplicados como dependência: o Service Portal já os carrega (conhecimento geral — A CONFIRMAR). AngularJS em EOL desde jan/2022: bibliotecas novas devem ser compatíveis com 1.x ou ser independentes de framework.

### 🔎 Impacto no code review
- D: Angular module name idêntico ao `angular.module('...')` da lib; sem módulo = vazio (Major se divergente: widget quebra).
- D: lista mínima por widget; evitar `Include on page load` marcado sem necessidade (Minor; doc: "keep dependencies as small as possible").
- D/C: CSS via dependency não é escopado → revisar seletores genéricos que afetam outros widgets/tema (Minor; nota oficial).
- D: UI Script com UI Type "Desktop" ou usando `g_form`/APIs legadas → não funciona no SP (Major; client-script-reference).
- D: fonte externa por URL: preferir HTTPS e origem confiável; avaliar copiar a lib para UI Script/Style Sheet versionados (conhecimento geral — A CONFIRMAR).
- AP vs D: código AngularJS próprio deve virar Angular Provider, não UI Script solto (Info).
- Cache de navegador ao alterar UI Script (já no slide) — considerar versionar nome do arquivo (conhecimento geral).
