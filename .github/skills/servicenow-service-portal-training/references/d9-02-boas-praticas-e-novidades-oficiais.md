# D9-02 — Boas práticas e novidades oficiais (Service Portal, release Brazil)

Guia consolidado para **revisores de código** do que a documentação oficial (ServiceNowDocs, branch `brazil`, consulta em 16/12/2026) diz hoje sobre desenvolvimento e governança de Service Portal (SP). Foco no que os slides do treinamento (AngularJS 1.5 / Bootstrap 3.3.6, defasados) **não cobrem**. Em conflito, a doc oficial vence o treinamento.

**Convenção de citação:** `[CHAVE]` remete à tabela **Fontes** (final do arquivo), que traz o caminho e o `last_updated` de cada doc. Quando uma regra depende de data específica, ela é repetida inline. `(A CONFIRMAR)` = não sustentado com clareza pelos docs lidos. Não há dados de cliente neste arquivo.

---

## 1. Posicionamento do Service Portal na release Brazil

### 1.1 SP × Employee Center × UI Builder/Next Experience × Workspaces × Lux

| Experiência | O que a doc diz | Fonte |
|---|---|---|
| **Service Portal** | "Alternative presentation layer for the platform"; nem todo recurso da plataforma é estendido ao SP — avaliar o conjunto da aplicação antes de investimentos relevantes. Usa AngularJS, server-side JavaScript, HTML e CSS (Bootstrap 3.3.6 como default). Configurável no Service Portal Designer / `sp_config`; exige `admin` ou `sp_admin`. | [UF], [CMS], [WTK], [PCSS] |
| **Employee Center (EC)** | Portal construído **sobre o framework do SP**: app `sn_ex_sp` instala `sn_hr_sp` ("portal framework"), taxonomia e Employee Experience Foundation. Widgets base "podem ser usados como estão ou clonados". | [ECA], [ECW] |
| **UI Builder (UIB) / Next Experience** | UIB monta páginas para workspaces (App Engine Studio) e experiências web custom com componentes Next Experience. **Nota oficial:** UIB "isn't yet capable of building or configuring base system service portals, such as the Employee Center" — para portais continuar usando o Service Portal Designer. | [UIB] |
| **Embeddables** (ponte SP ↔ UIB) | Componentes UIB embutidos em páginas SP, sites externos etc., "without requiring an AngularJS rebuild"; o SP carrega o framework Seismic + APIs quando habilitado e os widgets chamam o serviço Angular `spEmbeddables`. | [EMB], [EAPI] |
| **Workspaces** | Citados como destino das páginas UIB; **não há** doc lida que compare ou recomende migrar SP → Workspace. | [UIB] — critério de escolha (A CONFIRMAR) |
| **Lux (`/aiux/<basename>/<rota>`)** | Framework para "widget-based UI experiences" com **Lit**, SSR e `AIUXElement`; apps escopados implantados via Now SDK; é possível *estender* experiências de outro app sem alterar o repositório do host. "Widgets" de Lux ≠ widgets SP (AngularJS). | [LUX], [EXT] |
| **EmployeeWorks Web App** | Descrito como portal "AI-first" (chat + busca + tarefas). Relação com EC/SP (substituição ou coexistência) não consta nos docs lidos. | [EWK] — posicionamento (A CONFIRMAR) |
| **CMS** | SP é alternativa ao CMS; "ServiceNow continues to support CMS in current and upcoming releases"; CMS e SP são aplicações separadas. Jelly não funciona no SP. | [CMS], [CMSM] |

**Uso em review:** código novo em SP continua legítimo (EC e portais custom dependem dele), mas confirme se o requisito exige recursos não suportados (§1.2) e se um embeddable/UIB evitaria reescrita em AngularJS. Não proponha "migrar tudo para UIB/Lux" sem decisão de arquitetura (A CONFIRMAR).

### 1.2 Recursos não suportados / com restrição no SP

| Recurso | Situação oficial | Ação no review | Fonte |
|---|---|---|---|
| Domain separation níveis 1–3 | "Not currently supported"; só nível **Data only**. Outra página classifica "Support level: No support" (settings, portais, páginas e widgets **não** são domain-separated). | Exigir portais/URLs separados por domínio; **discrepância entre os dois docs (A CONFIRMAR)** | [UF], [DS] |
| UI Macros, Formatters | "No plans to support" (usam Jelly) | Trocar por widget; para catálogo, variável tipo **Macro** + widget | [UF], [UCS], [UIM] |
| UI Actions marcadas **Client** | Não suportadas; form widget as ignora. UI Actions server: ok, mas `setRedirectURL()` é **ignorado** | Remover `setRedirectURL`; não marcar Client | [UF], [CSR], [CMSM] |
| @Mentions, click-through/pop-ups, HTML embutido fora de campos HTML, embedded lists, container variables aninhadas, survey wizards, OpenFrame | "No plans to support" | Sinalizar requisito inviável antes de implementar | [UF] |
| Catalog/Validation/UI Scripts com **UI Type = Desktop** | Não rodam; exigem `All` ou `Mobile / Service Portal` e só APIs de ambiente mobile | Checar UI Type e APIs (§3.4) | [CSR], [UCS], [VAL] |
| Globais `$`, `$$`, `$j`, `angular`, `control`, `document`, `jQuery`, `window` | **Indisponíveis em client scripts/catalog client scripts** (form/catálogo). Em **widget client controller** (Angular completo) podem ser usados | Distinguir "client script de catálogo" de "client controller de widget" | [UCS] |
| `g_form` global | **Não** pode ser usado em widget client controller nem UI script; `variables.var_name` não suportado | Em widget embutido via variável Macro: `$scope.page.g_form()` / `$scope.page.field` | [WA], [CSR], [UCS] |
| `GlideAjax` | Não em widget client controller; sem `getXMLWait()` (síncrono); usar `getXML`/`getXMLAnswer` | Reprovar `getXMLWait` | [CSR], [CMSM] |
| UI Policies | Suportadas, só **declarativas** (script apenas se inevitável) | Reprovar script desnecessário | [CSR] |
| Formulários de catálogo | Layout de **2 colunas**; formulários complexos podem não renderizar como esperado | Simplificar containers/variable sets | [UF], [CMS] |
| `id=list` / `id=form` | Páginas-alvo "not customizable" (ver `$sp.mapUrlToSPUrl`) | Não customizar essas páginas | [GSS] |

---

## 2. Diretrizes oficiais de desenvolvimento de widgets

### 2.1 Resumo acionável ([GG], [WD])

| # | Diretriz oficial | Como verificar em review |
|---|---|---|
| 1 | **Estado default / vazio** explicativo e **demo data** (preview no editor; não aparece no designer) | Widget sem options não pode renderizar em branco |
| 2 | **Embutir em vez de clonar** (passando parâmetros) | Procurar clones sem justificativa |
| 3 | **Evitar grandes volumes**: isolar widgets pesados em páginas próprias; sem *scripted menu items* pesados (afetam todas as páginas); sem anexos/fontes grandes de `sys_attachment`; sem auto-refresh; sem `recordWatch` sem filtro; `GlideRecord` **sempre** com `setLimit` | `gr.setLimit(options.limit \|\| 100)` — limite ligado a option |
| 4 | **Directive em vez de embutir widget complexo** (embutir devolve *todos* os scripts do widget): compartilhar escopo, subseção leve, UI comum (lista/avatar) | Widget embutido só para reaproveitar um trecho de UI |
| 5 | **Service/factory** para persistir estado e compartilhar dados entre widgets | Estado duplicado/chamadas repetidas ao servidor |
| 6 | **Publish/subscribe** em vez de `$broadcast` (caro, usa `$rootScope`) | `$rootScope.$broadcast` em widgets |
| 7 | `server.update()` devolve o **widget inteiro**: server script monta o estado inicial; updates seguintes via **REST scriptado → Script Include** ou `server.get` + `input.action` | Muitos caminhos divergentes em um único server script |
| 8 | **Localização, acessibilidade e UI**: pensar em mobile (sem mouse-over), variáveis SCSS, **nomes de variáveis para cores**, strings em APIs de i18n | Cores hex soltas; texto fixo |
| 9 | **Remover Angular Providers não usados** da injeção do client script | Injeções órfãs |
| 10 | **Evitar `<script>` em HTML template**: criar registro **Angular ng-template** relacionado | Template inline com `<script type="text/ng-template">` |

```js
// Server — limite parametrizável (GG)
var gr = new GlideRecord('incident');
gr.setLimit(options.limit || 100);
```

Outros pontos oficiais: widget novo → apagar a **test page** após o desenvolvimento ([NEW]); modo **ECMAScript 2021 (ES12)** pode ser ativado para server scripts de apps em ES5/Compatibility ([WD], [CLN], [NEW]); providers: preferir **service** a factory para facilitar migração a ES6+ ([PRV]); armazenar options em **tabela extensão de `sp_instance`** só quando houver opções complexas/pesquisáveis — senão usar o option schema ([OPT]).

### 2.2 Troubleshooting oficial ([TS])

| Técnica | Detalhe oficial |
|---|---|
| Reduzir complexidade | Desativar (`active=false`) widgets não relacionados na página |
| Console do navegador | Procurar erros, muitas requisições HTTP ou lentas (KB0744521 citado pela doc) |
| Escopo da lentidão | Portal inteiro lento → ver *scripted menu items* do header e temas com fontes/imagens grandes; página específica → console. Avisos de **JSON grande** em `syslog` indicam widget com dados demais (KB0634588 citado) |
| Menu de contexto | CTRL + botão direito no widget (opções de configuração, escopo e `data` no console) |
| Logging | `console.log` (client/server), `$sp.log()` (server → `sp_log`, exige `sp_admin`/`admin`), `gs.log/warn/error` (→ `syslog`; `gs.log` em excesso prejudica performance), `gs.addInfoMessage/addErrorMessage`, `spUtil.addErrorMessage/addInfoMessage/addTrivialMessage`, `debugger`, `{{data\|json}}` no HTML |
| Segurança | Falha de exibição costuma ser **ACL/user criteria**: usar ACL debugger; item de catálogo oculto do SP gera "You are either not authorized or record is not valid" |
| Providers | Remover providers padrão de widget base (ex.: `scToggleData`, `scBindHtmlCompile` no SC Catalog Item) causa comportamento inesperado |
| Escopo no console | `var scopeRef = angular.element($0).scope(); scopeRef.data.prop1 = 'x'; scopeRef.$apply(); scopeRef.server.refresh();` |

---

## 3. API de widget atualizada

### 3.1 Globais e objetos de server script ([WA], [WD], [GSS])

| Objeto | Descrição oficial | Observação para review |
|---|---|---|
| `data` | Propriedades definidas no servidor; vai ao cliente como JSON (`c.data`). Inicia vazio | Só o necessário; sobrescrito pelo `data` do servidor após `server.update()` |
| `input` | Propriedades de `c.data` enviadas pelo cliente; **`undefined` até** `c.server.update()` (`get`/`refresh`) | Carga inicial ⇒ `input` indefinido; validar `input` |
| `options` | Propriedades do option schema/instância; no cliente `c.options` é **somente leitura** | Defaults: `options.x = options.x \|\| 'default'` |
| `$sp` | Instância de `GlideSPScriptable` (global) | Tabela abaixo |

**`$sp` (GlideSPScriptable — Scoped) — métodos documentados:** `canReadRecord(gr)` / `canReadRecord(table, sysId)` (para `kb_knowledge`, `sc_cat_item`, `sc_category` verifica *view* do item); `canSeePage(pageID)` (roles **e** user criteria); `getCatalogItem(sysId, isOrdering)` (a versão de 1 parâmetro está **deprecated**); `getDisplayValue`, `getValue`, `getValues`, `getParameter`; `getField`, `getFields`, `getFieldsObject`; `getForm(table, sysId)` (aplica **cross-scope**); `getKBCategoryArticles`, `getKBCategoryArticleSummaries` (preferir *summaries* — a doc alerta performance em categorias grandes/imagens inline), `getKBCount`; `getListColumns`; `getMenuItems`, `getMenuHREF`; `getPortalRecord`; `getRecord(table, sysId)` (sem args = registro da URL; **null** se o widget está embutido); `getRecordValues/DisplayValues/Elements`; `getRecordVariables`, `getRecordVariablesArray`, `getVariablesArray`; `getStream(table, sysId)` (tabelas que estendem `task`); `getWidget(sysIdOrId, options)`; `getUserInitials()`; `isRTLEnabled()`; `isUserCriteriaEnabled()`; `log(msg)` (→ `sp_log`, exige `sp_admin`/`admin`); `mapUrlToSPUrl(url)`; `userCanSeeSearchSourceByCriteria(id)`.

> **Atenção:** `getRelatedList()`, `logStat()` e `logSearch()` (citados no checklist atual `SS7`) **não aparecem** na doc de `GlideSPScriptable` lida (A CONFIRMAR antes de mantê-los no checklist). A doc de `getRecord` não declara se aplica ACL (A CONFIRMAR) — por isso `SS6` (ACL explícita) continua válido.

**Outras classes server de widget ([WA]):** `GlideSPSearchAnalytics` (analytics de widgets de busca custom), `SPScriptedFacet` e `SPScriptedFacetService` (facets), `SPSEOUtilsSNC` (Global — URLs legíveis), `SPWidgetAccessControl` (Global — §4), `GlideSPUtil` (Global — `getHumanReadableUrl(...)`, `getPageRecordWithPageRoute(...)`; variáveis em `sp_page_title_variable`) ([GSU]).

```js
// Server — embutir widget com options (primeira execução) [NW][GSS]
data.clock = $sp.getWidget('widget-cool-clock', {zone: 'America/Denver', title: 'Denver'});
// HTML: <sp-widget widget="data.clock"></sp-widget>
```
`options` passadas a `$sp.getWidget` só existem na **primeira execução** do server script do embutido; chamadas posteriores não as recebem ([GSS]).

### 3.2 Objetos de client script ([WD], [WA], [SPU], [SPM], [SPA], [SPC])

| API | Métodos/uso documentado | Observação |
|---|---|---|
| `c.data` / `c.options` | `c.data` = `data` do servidor; `c.options` = somente leitura | `c` é o default de `controllerAs` (pode ser renomeado) |
| `c.server.get([obj])` | Chama o servidor enviando `input` custom; **Promise** | Alternativa a `update` com `input.action` |
| `c.server.update()` | Posta `this.data` ao server script; **Promise**; `data` do cliente é sobrescrito | Devolve o widget inteiro |
| `c.server.refresh()` | Recarrega e **substitui** options e data; **Promise** | Idem |
| `spUtil` | `addErrorMessage`, `addInfoMessage`, `addTrivialMessage`, `createUid`, `format(template, data)`, `get(widgetId, data)`, `getHeaders`, `getHost`, `getPreference(pref, cb)`, `getURL`, `isMobile`, `parseAttributes`, `recordWatch($scope, table, filter, cb)`, `refresh($scope)`, `scrollTo(selector, ms)`, `setBreadCrumb($scope, arr)`, `setPreference(pref, value)`, `setSearchPage`, `update($scope)` | `recordWatch`: injetar `$scope`; `update/refresh` = `server.update/refresh` com `$scope` explícito |
| `spModal` | `alert(msg)`, `confirm(msg)` → Promise Boolean; `prompt(msg, default)` → Promise String; `open(options)`: `backdrop` (`true`/`false`/`'static'`), `buttons`, `input`, `keyboard`, `message`, `noDismiss`, `shared`, `size` (`'sm'`/`'lg'`), `title`, `value`, `widget`, `widgetInput` | Wrapper de `$uibModal`; `message`/`title` aceitam HTML |
| `spAriaUtil` | `sendLiveMessage(message)` — região `aria-live` **assertive** | Uso excessivo irrita; injetar `spAriaUtil` |
| `spContextManager` | `addContext(key, ctx)`, `getContext()` (pode afetar performance), `getContextForKey(key, returnPromise)`, `updateContextForKey(key, ctx)`; chaves únicas **por página**; chave disponível: `agent-chat` | Se a chave já existe usar `updateContextForKey` |
| `spEmbeddables` | `init()` (automático), `getEmbeddables(tagNames)`, `setEvents(el, events)`, `setProperties(el, props)` | Só com embeddables habilitados no portal [EAPI] |

```js
// Client — spContextManager [SPC]
function($scope, spContextManager) {
  spContextManager.getContextForKey('agent-chat', true).then(function(ctx) {
    ctx = ctx || {};
    ctx.approval_count = 5;
    spContextManager.updateContextForKey('agent-chat', ctx);
  });
}
```
```js
// Client — recordWatch filtrado, só atualiza se 'state' mudou [SPU] (A CONFIRMAR assinatura do callback)
spUtil.recordWatch($scope, 'incident', 'priority=1^active=true^EQ', function(event, data) {
  if (data.changes.includes('state')) spUtil.update($scope);
});
```
A mesma doc exibe outro exemplo com `function(response)` + `response.data` — a assinatura do callback é inconsistente entre exemplos (A CONFIRMAR).

### 3.3 Embutir widgets ([NW])

`<widget id="x" options='{...}'>` (HTML); `spUtil.get(id, data).then(r => c.w = r)` + `<sp-widget widget="c.w">` (client); `$sp.getWidget(id, options)` (server). O *widget model* tem `client_script`, `css`, `data`, `dependencies`, `options`, `template`.

### 3.4 Client scripts de formulário/catálogo — APIs suportadas ([CSR])

`g_form` (lista fechada, ex.: `addDecoration`, `getValue`, `setValue`, `setMandatory`, `setReadOnly`, `setVisible`, `showFieldMsg`, `hideFieldMsg`, `save`, `submit`, `getReference(field, cb)`), `g_list` (`get`, `addItem`, `removeItem`, `reset`, `setQuery`, `setDefaultOperator`, `getDefaultOperator`), `g_service_catalog.isOrderGuide()`, `GlideAjax` (assíncrono), `GlideRecord` (cliente; `query(callback)`, `setLimit`…), `i18NV3.getMessage(key, cb)`. Checagem de runtime: `if (window === null)` ⇒ mobile/SP ([UCS]). UI script chamado de validation script: `g_ui_scripts`, com **Global = false** e UI Type `All`/`Mobile / Service Portal` ([CSR]).

### 3.5 O que é novo/diferente vs. slides do treinamento

| Item | Situação |
|---|---|
| `spContextManager`, `spEmbeddables` | Ausentes nos slides (embeddables: [EMB] 2026-09-23, [EAPI] 2026-09-25) |
| `spModal.open`: `backdrop`, `keyboard`, `noDismiss`, `widgetInput` (camelCase) | Slides listam menos opções |
| `getCatalogItem(sysId)` deprecated; `getStream`, `getUserInitials`, `isRTLEnabled`, `isUserCriteriaEnabled`, `userCanSeeSearchSourceByCriteria`, `canSeePage` | Acréscimos/avisos de depreciação na doc atual [GSS] |
| `SPWidgetAccessControl` + *Public Table Allow List* | Segurança de widget público [WSEC], [SPWAC] |
| Widget loading order, defer de AIS, Performance Analyzer, Portal Analyzer, widget diagnostics | Ferramentas §5/§8 |
| Theme variants (Coral), dark mode, RTL, text resize | §6 |
| ES12 em server script | [WD] |

---

## 4. Segurança

### 4.1 Widget security ([WSEC])

| Objetivo | Configuração oficial |
|---|---|
| Só autenticados | Desmarcar **Public**, deixar **Roles** vazio |
| Só certos roles | Desmarcar **Public** e informar **Roles** |
| Widget público para guest | Marcar **Public** (⚠ "accessible by any user even if the Roles list contains roles"); listar tabelas em **Public Table Allow List** (vale para widgets que aceitam o parâmetro `table`) |
| Server script | Chamar `SPWidgetAccessControl` **antes** de `GlideRecord(options.table)` / `GlideRecordSecure(options.table)`, com os **mesmos parâmetros** |

```js
// Server — widget público [WSEC][SPWAC]
if (!new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)) {
  gs.warn('Deny access to table which is not public: ' + options.table);
  data.isValid = false;
  return;
}
```
`hasPublicAccess(tableName, $sp, options, input)` retorna `Boolean` (default `false`); allow list em `m2m_sp_public_widget_allow_table`. Configure também a página que contém o widget ([PGSEC]).

### 4.2 Page security ([PGSEC], [PSEC])

| Controle | Regra oficial |
|---|---|
| **Public** | Sem login; "If you select Public and add a list of roles, the page is still accessible by any user" |
| Roles (lista) | Quem não tem o role pode ver links, mas abrir a página dá "page not found" |
| **Draft** | Só `admin` vê; demais veem "page not found" |
| Páginas OOB públicas | Várias páginas instaladas são `Public`; filtrar `Public [is] true` e desmarcar o que não deve ser público |
| Outros controles | Autenticação/SSO, MFA, identifier-first login (precede IdP/login local), *early redirection* (se o Login widget é custom, replicar a lógica no UI macro `sp_sso_early_redirection`), e-signature, auto-registro, PIV/CAC |

### 4.3 User criteria ([UC], [WUC], [PROP])

- Aplica-se a **páginas, widgets, widget instances, announcements e search sources** (related lists **Who Can View / Who Cannot View**). Pré-requisitos: plugin `com.glide.service-portal.user-criteria` **e** `glide.service_portal.user_criteria_enabled = true` (default `true`).
- Ao ativar a property, roles existentes em páginas/widgets/search sources são **convertidos** em user criteria; `false` volta ao modelo por roles.
- `glide.sp.entitlement.override` (default `admin`): roles que **ignoram** user criteria — revisar se não foi ampliado.
- Após mudar user criteria pode ser preciso **logout/login**. Server-side: `$sp.canSeePage()`, `$sp.isUserCriteriaEnabled()`, `$sp.userCanSeeSearchSourceByCriteria()`.

### 4.4 ACL e dados no server script

- Avaliar ACLs, business rules e processamento "take time" ([GG]); `canReadRecord` verifica *view* de `kb_knowledge`/`sc_cat_item`/`sc_category` ([GSS]).
- `getForm`/`getCatalogItem` aplicam cross-scope e roles de *create/write* conforme `isOrdering` ([GSS]).
- Properties: `glide.service_portal.enable_acls_for_encoded_query_in_list` (default `true` — força ACL de leitura nos filtros do Simple List) e `glide.service_portal.enforce_cross_scope_check_in_form` (default `true`) ([PROP]).
- Roles do SP: `sp_admin` contém `evam_admin`, `taxonomy_admin`, `search_application_admin`, `announcement_admin`; "avoid granting an admin role when more specialized roles are available" ([ROLES]). `portal_analytics_admin/viewer` para Usage Insights.
- SEO: o campo de tabela usado em meta tags dinâmicas deve ser **público** (ACL) ([SEOT]).

---

## 5. Performance

| Ferramenta/recurso | Como usar | Fonte |
|---|---|---|
| **Performance Analyzer** (ícone na página, roles `sp_admin`/`admin`) | Habilitar por portal via `sp_allow_perf_debug_option_for_portals` (lista de suffixes; default `sp`). Abre em outra aba; informar benchmarks e **Validate**; resultados destacam widgets acima do limite (detalhes de ACL, BR, DB; *Show preview*) | [PERF], [PROP] |
| Benchmarks | Widget Load Time (ms), ACL Execution time (ms), DB Call Execution Time (ms), Business Rule Execution Time (ms), Ajax Calls Time (ms), Ajax Waiting Time (s) | [PERF] |
| **Portal Analyzer** | Scheduled Job *Portal Analyzer* (**Execute Now**) → lista em `sp_portal_analyzer.list`: widget × página, **nível de customização**, views e visitas; exportável (CSV/Excel/XML/JSON/PDF) para planejar upgrade/redesenho | [PAN] |
| **Widget diagnostics** | *Show Widget Customizations*, ícone de info, ver registro/related records, comparar versões | [DIAG] |
| **Widget loading order** | Designer › Widgets › ícone Form › "defer load": ordem **Viewport** (ao entrar na tela) ou **Parallel** (logo após a página); tipo de dispositivo; dimensões do placeholder em JSON; *Limit widget size to placeholder* (evita *layout shift*); *Placeholder Template* (skeleton) | [LOAD] |
| Defer do AI Search | `glide.service_portal.ais_defer_load_enable.list` (suffixes; default habilitado no SP); **não** adia se *web embeddable* estiver ligado | [AISD] |
| Tema | `glide.sp.theme.parse_scss` (default `true`: SCSS compilado como link → melhor repeat view); CSS Include **Lazy Load** igual para todos os includes do tema; evitar com *flash of unstyled content* | [PROP], [CCSS] |
| Dependências | Carregadas sob demanda; **Include on page load** afeta toda página; manter pequenas | [DEP] |
| Embeddables | O SP pode **pré-carregar** componentes embutidos | [EMB] |
| EC (portais baseados em SP) | Opção **Asynchronous** nas instâncias de widgets EC; *Performance details* (clock) com **Server time** por widget; *hotspots* em widget custom via `sn_cd.cd_Utils().postInstanceHotspot` (A CONFIRMAR uso fora de EC); skeleton loaders **não** se aplicam a widgets customizados; defer no nível do portal **sobrepõe** o da instância | [ECP], [ECM], [ECH], [ECO], [ECD] |

```json
{ "mobile":  {"height": "100%",  "width": "100%"},
  "desktop": {"height": "100px", "width": "100%"},
  "tablet":  {"height": "100%",  "width": "100%"} }
```
*(formato de "Placeholder dimensions" — [LOAD])*

**Como usar em review:** (1) peça o resultado do Performance Analyzer da página alterada (benchmarks acordados com o time) e anexe-o; (2) widget acima do limite → inspecionar server script (ACL/DB/BR) e chamadas Ajax; (3) conferir `setLimit`, `recordWatch` filtrado e ausência de `refresh` em loop ([GG]); (4) widgets não essenciais abaixo da dobra → defer Viewport com placeholder dimensionado; (5) `glide.sp.debug` deve ficar `false` ([PROP]).

---

## 6. Theming, CSS e acessibilidade

### 6.1 Hierarquia de estilos ([PCSS])

Bootstrap 3.3.6 (default) → **Branding Editor / Portal CSS** (`sp_portal`, campo CSS variables) → **Theme** (`sp_theme`, "use o Theme CSS o máximo possível") → **Page** (`sp_page`, Page Specific CSS) → classes CSS → **Widget** (`sp_widget`) → **Widget instance** (`sp_instance`, vence tudo). "In some cases, default styles for accessibility might overwrite the CSS defined for a portal."

### 6.2 Theme, variants e dark mode

| Tema | Regra oficial | Fonte |
|---|---|---|
| Theme custom | Campo **CSS variables** só para variáveis (`$sp-logo-margin-x: 15px !default;`); regras vão em **CSS Includes** (Sass/LESS suportados desde Madrid); *Turn off SCSS compilation*; JS Includes por UI Script ou URL; header/footer são widgets; Application do theme = escopo do header | [CCSS] |
| **Theme variant** (Coral) | *Service Portal › Themes › Coral › Theme Variant Mappings › New*: baseia-se em outro variant (ex.: Coral Dark), edita CSS variables/logo, pode casar com variant do Next Experience e com branding do Virtual Agent (`last_updated` **2026-10-27**) | [TV] |
| **Dark mode** | Usuário: *Service Portal › Home › User Profile › Theme Variants › Dark mode*; guest: menu **Theme › Dark mode** | [DK] |
| SCSS | Variáveis (`$x`), nesting, operadores, mixins e funções do compilador do SP. **Indisponíveis** (marcadas "No"): `complement`, `invert`, `opacify/fade-in`, `transparentize/fade-out`, `change-color`, `ie-hex-str`, `str-length/insert/index/slice`, `to-upper-case/to-lower-case`, `random` | [SCSS] |
| AI Search | Override de tema: criar `sp_css`, `sp_css_include` e relacionar ao tema em `m2m_sp_theme_css_include` (campo **Order**); a doc usa CSS variables como `--now-color--divider-tertiary` | [AISC] |
| Fontes de ícone | Via dependency + `sp_css`; "CSS included as a widget dependency is **not scoped**" | [FONT] |

### 6.3 Acessibilidade, resize e RTL

| Tema | Regra | Fonte |
|---|---|---|
| Text resize (até 200%) | Property `glide.service_portal.resize_text.<suffix>.enable_rem_conversion = true`; base: `glide.service_portal.resize_text.<suffix>.base_font`; CSS custom em **px → rem** (o texto cita Rome; default atual (A CONFIRMAR)) | [TXT] |
| Notificações | `glide.service-portal.notification_timeout.seconds` (default 5; `0` = não some); críticas com classe `sn-sticky-notification`; com `glide.ui.accessibility` as mensagens não somem | [PROP] |
| Leitor de tela | `spAriaUtil.sendLiveMessage` (assertive; não abusar) | [SPA] |
| Semântica | **Semantic tag = Main** em um container/row/column por página (não em widget) — SEO e acessibilidade | [MAIN] |
| Contraste | Branding La Jolla traz conformidade **WCAG-AA** (plugin ativo por padrão só em instâncias novas) | [PCSS] |
| RTL | Marcar **Support right-to-left languages** no portal; SCSS de theme/page/widget/instance é convertido (RTLCSS); **não** converte CSS puro de dependencies/Includes, CSS interno e inline | [RTL1], [RTL3] |
| RTL em widget custom | Inline style do template → mover para o CSS do widget; usar `[dir="rtl"]`/`.rtl`; server `$sp.isRTLEnabled()`, client `g_portal_isrtl`; diretivas só via interpolação Sass | [RTL2] |

```scss
.fl { transform: rotate(45deg) translateY(5px) #{"/*rtl:ignore*/"}; }
```
Diretivas: `/*rtl:ignore*/`, `/*rtl:prepend:10px*/`, `/*rtl:append:3rem*/`, `/*rtl:replace:30px*/`, `/*rtl:insert:25px*/` ([RTL2]).

---

## 7. i18n, domain separation, SEO e analytics

### 7.1 Localização ([LOC], [SPM])

- `${Texto}` ≡ `${gs.getMessage("Texto")}`; consulta `sys_ui_message`. Vale em HTML template, client script e server script.
- Aspas na tradução quebram `${}` no client script: **traduzir no server** (`data.msg = gs.getMessage(...)`) e fazer bind. Server também traduz options (`gs.getMessage(options.title)`).
- `spModal` aceita `${}` em labels de botão (`'✔ ${Yes}'`). Seletor de idioma: `glide.sp.portals.language_selector_enabled` (lista de sys_ids de portais) ([PROP]).

### 7.2 Domain separation ([UF], [DS])

Itens do SP (settings, portais, páginas, widgets) **não** são separados por domínio; só dados dos widgets respeitam o domínio. Para experiências distintas: **portais separados** com URLs próprias. Discrepância de nível entre os dois docs (A CONFIRMAR).

### 7.3 SEO ([SEO], [SEOT], [SEOH], [MAIN], [PROP])

Somente páginas **Public** são indexadas. Recursos: human readable keywords (`glide.service_portal.enable_human_readable_urls`, default `true`; `GlideSPUtil.getHumanReadableUrl`), meta tags (`ROBOTS` com `INDEX/NOINDEX, FOLLOW/NOFOLLOW`; variáveis `%nome` + *Content variables*), títulos dinâmicos, `<main>`, **hreflang** por *Use SEO script* (default script include `SPSEOHeaderTags`; sobrescrever `generateCanonicalURL` / `generateCustomTagsForSEO`), Sitemap Generator.

### 7.4 Analytics / Usage Insights ([AN], [ANE], [ANP], [ROLES])

Tracking habilitado por padrão em todos os portais. Eventos automáticos: Submit Catalog Request, Order Catalog Item, Submit Record Producer Request, View Knowledge Article, Initiate Search, Search Result Selected, Successful Login, `PortalPageLoad` (páginas e idiomas), SP File Attach. Properties: `glide.analytics.tracking.restricted.portals` (desliga tracking) e `glide.analytics.tracking.force_allowed.portals` (desliga pop-up de consentimento) — listas de sys_ids sem espaço. Rastrear não autenticados pode exigir **privacy notice** (announcement). Mudar o sys_id do portal quebra a continuidade do dashboard.

---

## 8. Upgrade e ciclo de vida

### 8.1 Níveis de customização e ferramentas ([DIAG], [CMP], [CMPV], [CMPR])

| Nível | Definição | Cor (*Show Widget Customizations*) |
|---|---|---|
| Base | Widget OOB sem modificação (instâncias com options são ok) | Verde |
| Cloned | Clonado de widget base (clone de clone compara com o base) | Amarelo |
| New | Criado por você | Azul |
| Customized | Base **alterado** (código, **option schema**, dependencies, ng-templates ou Angular Providers) | Vermelho |

- *Compare with base widget*: lado a lado (esquerda = base). *Compare with previous version*: **só** para customized editados diretamente (não para new/cloned/base nem alteração apenas de dependencies/providers/ng-templates). Related records: comparar Angular Provider/ng-template (não há para Dependency nem para registros criados por você).
- Limites: não edita/reverte pela tela; some ao navegar; usa cor (acessibilidade); lista só dependências de 1º nível.
- **Customized widgets "aren't supported in system upgrades"** → prioridade máxima; mesmo sem falha atual, "revert" para evitar problemas futuros. Clonado **antes** de um upgrade não recebe o código novo → **clonar de novo** e reaplicar a customização. Base com problema: remover da página e readicionar sem options.
- **Skipped changes (Upgrade Center):** objeto customizado tem versão em `sys_update_xml`; o upgrade **pula** mudanças desses objetos e gera *skip log*. Resolução: *Reviewed and Retained*, *Resolve Conflicts → Merge*, *Revert to Base System* (cria Customer Update; *Reapply Changes* desfaz), *Reviewed*, *Not Reviewed*; documentar no **Comment**; testar após o upgrade; ficar no escopo do item para cair no update set certo ([UC1], [UC2]). Aplicação específica a registros `sp_widget`/`sp_angular_provider` é inferência (A CONFIRMAR).
- Pós-upgrade no SP: ativar a página *Knowledge Article View* (route map) e a versão **Mobile / Service Portal** dos validation scripts (XML, Script, Script (Plain), Email, Version) em instâncias atualizadas; para `All`, apagar a versão Desktop (com backup) ([UPG], [VAL]).

### 8.2 Clonar × estender × embutir

| Necessidade | Escolha oficial | Cuidado |
|---|---|---|
| Mudar só configuração | **Instance options** / option schema do próprio widget | Editar o schema do widget OOB o torna *Customized* |
| Reaproveitar funcionalidade | **Embutir** (`<widget>`, `spUtil.get`, `$sp.getWidget`) | Embutir traz todos os scripts; para trecho leve, **directive** |
| Compartilhar lógica/estado | **Angular Provider** (service/factory/directive) | Remover providers não usados; **não** remover providers padrão de widget base |
| Alterar comportamento de widget OOB | **Clonar** (base é read-only) | Clone não recebe updates; clonar ng-template junto e renomear a referência (ex.: `menuTemplate`) |
| Alterar widget OOB in-place | **Evitar** | Vira *Customized*, pulado/conflitante no upgrade |
| Substituir UI Macro de catálogo | Widget + variável **Macro** | `$scope.page.g_form()` / `$scope.page.field` |
| Estilo | Theme/variant/CSS Include antes de CSS de widget | Hierarquia §6.1 |
| Legado CMS | Reescrever para widgets; simplificar formulários | Sem caminho de migração direto [CMS] |

**Quando NÃO customizar widget OOB:** se um *instance option*, embedding, directive/provider ou CSS Include resolve; se o widget é de app do cliente com upgrades frequentes (EC, catálogo, KB); se a mudança é só visual (usar tema/variant).

---

## 9. Propriedades de sistema relevantes ([PROP] 2026-11-19, salvo indicação)

| Propriedade | Efeito | Observação para review |
|---|---|---|
| `glide.service_portal.default_404_page` (default `404`) | Página padrão quando uma página não carrega | Nome deve bater exatamente com a página |
| `glide.sp.show_console_error` (`true`) | Mostra a admins erro de browser na página | Ruído em demos; não indica bug do widget |
| `glide.service_portal.stream_entry_limit` (`100`) | Máximo de entradas de stream/conversation | Widgets de stream custom devem respeitar |
| `glide.service-portal.notification_timeout.seconds` (`5`) | Auto-dismiss de mensagens (0 = não some) | Críticas: `sn-sticky-notification`; acessibilidade ignora o valor |
| `glide.service-portal.notification.threshold` (`5`) | Nº de notificações antes de "clear all" | — |
| `glide.service_portal.announcement.default_sort_order` | Ordem de banner announcements | — |
| `glide.sp.debug` (`false`) | Liga `$compileProvider.debugInfoEnabled` | Manter `false` em produção (performance) |
| `glide.service_portal.user_criteria_enabled` (`true`) | User criteria no lugar de Roles | Mudar converte roles; ver §4.3 |
| `glide.sp.entitlement.override` (`admin`) | Roles que ignoram user criteria | Revisar ampliações |
| `glide.service_portal.enable_acls_for_encoded_query_in_list` (`true`) | Força ACL de leitura nos filtros do Simple List | Não desligar sem justificativa |
| `glide.service_portal.enforce_cross_scope_check_in_form` (`true`) | Valida cross-scope no form widget | Idem |
| `glide.service_portal.enable_human_readable_urls` (`true`) | Habilita keywords nas URLs | SEO §7.3 |
| `glide.service_portal.sso.early_redirect.portals` | Redireciona ao IdP sem passar pelo login do portal | Login widget custom ⇒ atualizar UI macro `sp_sso_early_redirection` |
| `glide.sp.starting.page.ignore.list` (`login_with_sso,idp_disco`) | Ignora páginas intermediárias de SSO | — |
| `glide.sp.portals.language_selector_enabled` | Portais com seletor de idioma (sys_ids) | Default inclui portais KB/CSM |
| `glide.sp.theme.parse_scss` (`true`) | SCSS compilado carregado como link | Desligar piora repeat view |
| `sp_allow_perf_debug_option_for_portals` (`sp`) | Portais com Performance Analyzer | Incluir portais custom em dev/test |
| `glide.service_portal.resize_text.<suffix>.enable_rem_conversion` / `.base_font` | Text resize (rem) [TXT] | CSS custom em px |
| `glide.service_portal.ais_defer_load_enable.list` | Portais com defer do AI Search [AISD] | Embeddables desativam o defer |
| `glide.analytics.tracking.restricted.portals` / `.force_allowed.portals` | Desliga tracking / consentimento [ANP] | Conformidade/privacidade |

---

## 10. Regras novas/ajustadas para o checklist de review

Severidade: **Critical** (exposição de dado/quebra), **Major**, **Minor**, **Info**. Relação com os eixos de `servicenow-review-service-portal` (SS server, CS client, LF link, H html, C css, I i18n, AP providers, D dependencies, O options).

| ID | Regra | Fonte (doc · last_updated) | Sev. | Relação |
|---|---|---|---|---|
| SPX1 | Widget **Public** que usa `options.table`/`input` deve chamar `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` **antes** de `GlideRecord`/`GlideRecordSecure`, com os mesmos parâmetros | WSEC · 2026-09-10; SPWAC · 2026-09-10 | Critical | SS (ajusta SS6/SS13) |
| SPX2 | Public ignora **Roles**: não usar Roles como controle em widget Public; allow list mínima de tabelas | WSEC · 2026-09-10 | Major | SS, O |
| SPX3 | Página **Public** (mesmo com roles) é acessível a todos; auditar `Public [is] true` incluindo páginas OOB | PGSEC; PSEC · 2026-09-10 | Major | SS (portal) |
| SPX4 | **Draft** não substitui controle de acesso e não vai a produção como "escondido"; alinhar page security e widget security | PGSEC · 2026-09-10 | Minor | SS |
| SPX5 | Acesso por **user criteria** (page/widget/instance/search source) validado também no servidor (`canSeePage`, `userCanSeeSearchSourceByCriteria`); revisar `glide.sp.entitlement.override` | UC; WUC; PROP · 2026-11-19; GSS | Major | SS |
| SPX6 | Dados ao usuário final: `GlideRecordSecure`/`canReadRecord` (kb/catálogo/categoria); `getForm`/`getCatalogItem` conforme `isOrdering`; não assumir ACL em `$sp.getRecord` (A CONFIRMAR) | GSS · 2026-09-10; GG | Major | SS (SS6) |
| SPX7 | Todo `GlideRecord` do widget com `setLimit` (preferir ligado a option) e filtros; sem query em loop | GG · 2026-09-10 | Major | SS (SS5) |
| SPX8 | Sem auto-refresh: `server.update/refresh`, `spUtil.update/refresh` em loop/timer; `recordWatch` **sempre** com filtro e callback que decide atualizar | GG; SPU · 2026-09-10 | Major | CS (CS4/CS10) |
| SPX9 | Atualizações após a carga inicial: `server.get` + `input.action` ou REST scriptado → Script Include (não vários ramos no `server.update`) | GG · 2026-09-10 | Minor | CS, SS |
| SPX10 | Eventos entre widgets via serviço **publish/subscribe**; `$broadcast` apenas com justificativa | GG · 2026-09-10 | Minor | AP, CS |
| SPX11 | Proibir `<script>` (ng-template inline) no HTML template; usar registro **Angular ng-template** | GG · 2026-09-10 | Major | H |
| SPX12 | Remover Angular Providers não usados (injeção e related list); **não** remover providers padrão de widget base | GG; PRV; TS · 2026-09-10 | Minor/Major | AP |
| SPX13 | Embutir > clonar; **directive** para trecho leve em vez de embutir widget complexo; service/factory para estado compartilhado (preferir service) | GG; PRV · 2026-09-10 | Minor | AP, H |
| SPX14 | Catalog/Validation/UI scripts com UI Type `All`/`Mobile / Service Portal` e **apenas** APIs suportadas; sem globais `$`, `$$`, `$j`, `angular`, `control`, `document`, `jQuery`, `window` nesses scripts | CSR; UCS · 2026-09-10 | Major | CS |
| SPX15 | Sem `GlideAjax.getXMLWait()` (usar `getXML`/`getXMLAnswer`); `GlideAjax` e `g_form` global **não** em widget client controller; sem `variables.var_name` | CSR; UCS; WA · 2026-09-10 | Major | CS |
| SPX16 | UI Macro/Formatter/Jelly não suportados → widget + variável **Macro** (`$scope.page.g_form()`); UI Action Client e `setRedirectURL` ignorados; UI Policy declarativa | UF; UIM; CSR · 2026-09-10 | Major | CS, H |
| SPX17 | Requisitos fora do suporte (embedded lists, @mentions, survey wizard, container variables aninhadas, form de catálogo > 2 colunas) sinalizados antes de implementar | UF; CMS · 2026-09-10 | Info | H |
| SPX18 | Não editar widget OOB; mudar option schema/dependency/ng-template/provider de OOB também o torna *Customized*; preferir clone ou instance options; relatar no review o nível (Base/Cloned/New/Customized) | DIAG; CMP; CLN · 2026-09-10 | Major | O, D, AP |
| SPX19 | Clone de widget com ng-template: clonar o template e renomear a referência; clone anterior a upgrade → reclonar e reaplicar | CLN; DIAG · 2026-09-10 | Minor | H, AP |
| SPX20 | Plano de upgrade: Portal Analyzer (`sp_portal_analyzer`) para listar customizações; resolver *skipped changes* (retain/merge/revert) com Comment e teste pós-upgrade | PAN; UC1; UC2 · 2026-09-10 | Info | D, O |
| SPX21 | Dependências mínimas; *Include on page load* só se preciso; CSS de dependency **não é escopado**; módulo Angular com nome exato | DEP; FONT · 2026-09-10 | Minor | D (D4/D5) |
| SPX22 | Widgets não essenciais: *defer load* (Viewport/Parallel) com placeholder dimensionado e *Limit widget size to placeholder*; AI Search conforme `ais_defer_load_enable.list` | LOAD; AISD · 2026-09-10 | Info | H, C |
| SPX23 | Evidência de performance: Performance Analyzer com os 6 benchmarks para páginas alteradas; `glide.sp.debug=false`; `glide.sp.theme.parse_scss=true` | PERF; PROP · 2026-11-19 | Minor | SS, CS |
| SPX24 | i18n: `${}`/`gs.getMessage` em template/client/server; texto com aspas traduzido no servidor e ligado por binding; options de texto via `gs.getMessage(options.x)` | LOC · 2026-09-10 | Minor | I |
| SPX25 | CSS: variáveis SCSS/nomes de cor; só funções SCSS disponíveis no compilador do SP; *CSS variables* do theme só com variáveis (regras em CSS Include); lazy load homogêneo | SCSS; CCSS; GG · 2026-09-10 | Minor | C |
| SPX26 | Personalização de tema via **theme variant**/CSS Include (inclusive AI Search) em vez de editar tema OOB; testar dark mode | TV · 2026-10-27; DK; AISC · 2026-09-10 | Minor | C |
| SPX27 | Acessibilidade: unidades **rem** (text resize), `sn-sticky-notification` em mensagens críticas, `spAriaUtil` sem abuso, `<main>` único por página | TXT; PROP; SPA; MAIN · 2026-09-10 | Minor | C, H, CS |
| SPX28 | RTL: sem inline style no template; CSS puro/inline não é convertido; usar `[dir="rtl"]`/`.rtl`, `isRTLEnabled()`/`g_portal_isrtl` e diretivas `/*rtl:...*/` via interpolação | RTL1; RTL2; RTL3 · 2026-09-10 | Minor | C, H |
| SPX29 | Domain separation: não assumir isolamento de portais/páginas/widgets; separar por portal quando necessário | UF; DS · 2026-09-10 | Major | SS (portal) |
| SPX30 | SEO/Analytics: meta tag dinâmica exige campo **público**; páginas indexáveis só se Public; respeitar consentimento (`force_allowed`/`restricted`) e privacy notice | SEOT; SEOH; ANP; AN · 2026-09-10 | Minor | SS, H |
| SPX31 | `spContextManager`: chave única por página — `addContext` na 1ª vez, `updateContextForKey` depois; evitar `getContext()` sem necessidade | SPC · 2026-09-10 | Minor | CS |
| SPX32 | Embeddables: usar `spEmbeddables` (`getEmbeddables`, `setEvents`, `setProperties`) só com a feature habilitada no portal; defer do AIS não funciona com web embeddable | EMB · 2026-09-23; EAPI · 2026-09-25; AISD | Info | CS, D |
| SPX33 | Logging: `$sp.log` (sp_log, exige sp_admin/admin) para debug; `gs.log` em excesso degrada; remover `console.log`/`debugger` e `{{data\|json}}` antes de promover | TS; GSS · 2026-09-10 | Minor | SS, CS, H |
| SPX34 | `$sp.getWidget(id, options)`: options só na 1ª execução do servidor do embutido; `$sp.getRecord()` é `null` em widget embutido | GSS; NW · 2026-09-10 | Minor | SS (SS14) |
| SPX35 | Options: preferir option schema; tabela extensão de `sp_instance` só se opções complexas/pesquisáveis; defaults no server script; estado vazio/demo data | OPT; GG · 2026-09-10 | Minor | O (O4/O5) |
| SPX36 | `$sp.getCatalogItem(sysId)` de 1 parâmetro está **deprecated** → usar `getCatalogItem(sysId, isOrdering)`; preferir `getKBCategoryArticleSummaries` a `getKBCategoryArticles` em categorias grandes | GSS · 2026-09-10 | Minor | SS (SS7) |
| SPX37 | Server script em ES12 apenas se o app estiver em modo ES12; widgets novos: apagar test page | WD; NEW · 2026-09-10 | Info | SS |
| SPX38 | **Meta (checklist atual):** `getRelatedList`, `logStat`, `logSearch` em `SS7` sem sustentação na doc `GlideSPScriptable` — confirmar ou remover | GSS · 2026-09-10 | Info | SS7 (A CONFIRMAR) |

---

## Itens (A CONFIRMAR)

1. Critério oficial SP × Workspace × UIB × Lux × EmployeeWorks (docs lidos não comparam nem anunciam descontinuação).
2. Nível de suporte de domain separation: [UF] ("Not currently supported" + *Data only*) × [DS] ("No support").
3. Assinatura do callback de `spUtil.recordWatch` (exemplos divergentes em [SPU]).
4. `getRelatedList`/`logStat`/`logSearch` (checklist `SS7`) ausentes em [GSS]; ACL em `$sp.getRecord`.
5. `postInstanceHotspot` (`sn_cd.cd_Utils`) fora do Employee Center.
6. Aplicabilidade de *skipped changes* especificamente a registros do SP (doc genérica de Upgrade Center).
7. Default atual de text resize (texto de [TXT] referencia Rome).
8. Tipo do parâmetro `options` em `hasPublicAccess` (String no título × Object na tabela de [SPWAC]).

## Fontes

Caminhos relativos a `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/`; **SP/** = `platform-user-interface/service-portal/`. Todas as datas são `last_updated` do front matter. Lidos integralmente, salvo indicação.

| Chave | Caminho | last_updated |
|---|---|---|
| GG | SP/general-guidelines-developing-widgets.md | 2026-09-10 |
| WD | SP/widget-dev-guide.md | 2026-09-10 |
| WA | SP/widget-api-reference.md | 2026-09-10 |
| CSR | SP/client-script-reference.md | 2026-09-10 |
| TS | SP/widget-troubleshooting-guide.md | 2026-09-10 |
| DEP | SP/widget-dependencies.md | 2026-09-10 |
| PRV | SP/angular-providers.md | 2026-09-10 |
| NW | SP/c_NestedWidgets.md | 2026-09-10 |
| LOC | SP/c_WidgetLocalization.md | 2026-09-10 |
| OPT | SP/c_WidgetInstanceOptions.md | 2026-09-10 |
| WSEC | SP/configure-widget-security.md | 2026-09-10 |
| WUC | SP/widget-user-criteria.md | 2026-09-10 |
| UC | SP/user-criteria.md | 2026-09-10 |
| PSEC | SP/portal-security.md | 2026-09-10 |
| PGSEC | SP/configure-page-security.md | 2026-09-10 |
| UF | SP/unsupported-features-sp.md | 2026-09-10 |
| UCS | SP/unsupported_client_scripts.md | 2026-09-10 |
| PROP | SP/properties-service-portal.md | 2026-11-19 |
| PERF | SP/analyze-page-performance.md | 2026-09-10 |
| PAN | SP/portal-analyzer.md | 2026-09-10 |
| DIAG | SP/sp-diagnostic-tool.md | 2026-09-10 |
| LOAD | SP/configure-widget-loading-order.md | 2026-09-10 |
| AISD | SP/defer-loading-ais-sp.md | 2026-09-10 |
| CMP | SP/compare-with-base-system.md | 2026-09-10 |
| CMPV | SP/compare-widget-versions.md | 2026-09-10 |
| CMPR | SP/compare-related-record-changes.md | 2026-09-10 |
| UPG | SP/upgrading-service-portal.md | 2026-09-10 |
| VAL | SP/activate-sp-validation-scripts.md | 2026-09-10 |
| TV | SP/create-theme-variant.md | 2026-10-27 |
| DK | SP/enable-dark-theme.md | 2026-09-10 |
| SCSS | SP/scss-primer.md | 2026-09-10 |
| PCSS | SP/portal-css.md | 2026-09-10 |
| CCSS | SP/c_CustomCSS.md | 2026-09-10 |
| AISC | SP/css-override-ais-theming-sp.md | 2026-09-10 |
| TXT | SP/enable-text-resize.md | 2026-09-10 |
| RTL1 / RTL2 / RTL3 | SP/styling-right-to-left-languages.md / css-directives-right-to-left-languages.md / mirror-portal-direction-right-to-left-languages.md | 2026-09-10 |
| SEO / SEOT / SEOH / MAIN | SP/seo-sp.md / seo-tags.md / seo-header-tags.md / configure-main-tag-on-page.md | 2026-09-10 |
| AN / ANE / ANP | SP/sp-analytics.md / sp-analytics-events.md / sp-analytics-properties.md | 2026-09-10 |
| DS | SP/domain-separation-service-portal.md | 2026-09-10 |
| CMS / CMSM | SP/c_CMSAndSP.md / cms-sp-migrate.md (parcial: tabela inicial) | 2026-09-10 |
| WTK | SP/sp-what-to-know.md | 2026-09-10 |
| ROLES | SP/service-portal-roles.md | 2026-09-10 |
| EMB | SP/embeddables-service-portal.md | 2026-09-23 |
| EAPI | SP/embeddable-apis.md | 2026-09-25 |
| UIM / CLN / NEW / FONT | SP/ui-macro-widget.md / t_CloneAndEditAWidget.md / create-new-widget.md / font-icons-dependency.md | 2026-09-10 |
| Complementares | SP/c_Pages.md, c_BrandingEditor.md, enable-early-redirection.md, exploring-service-portal.md, c_CoreConcepts.md, c_ConfigureWidgetInstances.md | 2026-09-10 |
| Parciais (títulos/trechos) | SP/widget-showcase.md, t_ConfigureAPage.md, adv-widget-tutorial.md, ais-sp-css-vars.md (2026-09-10); SP/sp-example-widgets.md (2026-11-19) | — |
| Lido, sem relação | SP/access-management.md (2026-09-10) — trata de *Access Management Automation* (Okta/Entra/AD), **não** de segurança de portal | — |
| SPU / SPM / SPA / SPC | api-reference/spUtilAPI.md / SPModal-API.md / spAriaUtil-API.md / spContextManagerAPI.md | 2026-09-10 |
| GSS / GSU / SPWAC | api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md / GlideSPUtilAPI.md / SPWidgetAccessControlGlobalAPI.md | 2026-09-10 |
| UIB | application-development/ui-builder/ui-builder-overview.md | 2026-09-10 |
| LUX / EXT | application-development/exploring-lux.md / extend-existing-servicenow-experiences.md | 2026-09-29 |
| ECA / ECW | employee-service-management/employee-experience-foundation/activate-ec.md / employee-center-widgets-list.md | 2026-09-10 |
| ECP / ECM / ECH | …/employee-experience-foundation/optimize-performance-of-employee-center-home-page.md / view-widget-performance-metrics.md / add-hotspots-track-custom-widget-performance.md | 2026-09-10 |
| ECO / ECD | …/employee-experience-foundation/ec-load-experience-optimization.md / ec-load-expe-defer-load.md | 2026-09-10 |
| EWK | …/employee-experience-foundation/ec-and-ecpro-landing-page.md (título "EmployeeWorks") | 2026-10-29 |
| UC1 / UC2 | platform-administration/upgrade-center/uc-process-skipped-records.md / uc-resolve-skipped-update.md | 2026-09-10 |
| Citados, não lidos | KB0634588 e KB0744521 (Now Support, referenciados em [GG]/[TS]) | — |
