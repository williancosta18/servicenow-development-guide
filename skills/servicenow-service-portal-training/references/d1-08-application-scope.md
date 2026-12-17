# Dia 1 · 1.8 Application Scope

## Application Scope

- You can create a Service Portal for a **Scoped Application**
- Immediately test a Widget if you clone it from the Global Scope
- Some API methods do not have scoped equivalents

> 📷 Imagem: laptop com a tela se estilhaçando e ícones de aplicativos coloridos (FAQ, YOU, etc.) saindo dela.

Modifications to Service Portal components in another scope are not possible. You may experience odd behaviors such as blank Pages, Widget Instances not appearing after being dropped onto a Page, etc. If this occurs, use the application picker in the platform view to quickly confirm you are in the same scope as the component you are trying to modify.

## Pontos-chave para code review (pt-BR)

- É possível criar um Service Portal para uma Scoped Application.
- Widget clonado do escopo Global deve ser testado imediatamente: alguns métodos de API não têm equivalente scoped.
- Componentes do Service Portal em outro escopo não podem ser modificados; sintomas como páginas em branco ou instâncias de widget que não aparecem indicam escopo incorreto (conferir no application picker).

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/create-a-portal.md` (last_updated 2026-09-10); `.../t_ConfigureAPage.md` (2026-09-10); `.../configure-header-menu.md` (2026-11-19); `.../widget-dependencies.md` (2026-09-10); `.../t_CloneAndEditAWidget.md` (2026-09-10); `.../create-new-widget.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10); `.../associate-portal-knowledge.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `api-reference/server-api-reference/SPWidgetAccessControlGlobalAPI.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/providers.

### ✅ Confirmado / atualizado na documentação oficial
- Os registros do Service Portal têm campo **Application** (escopo): portal (`sp_portal`: "uneditável e **Global** por padrão"), página (`sp_page`: "The application scope"), container, header menu e dependency ("Application scope for the dependency record").
- **Header menu**: "o registro do header menu e a tabela de origem devem ter o **mesmo escopo**" (configure-header-menu).
- A API de widget server-side tem classes marcadas por escopo: `GlideSPScriptable` (**Scoped**, via `$sp`), `SPScriptedFacet`/`SPScriptedFacetService` (**Scoped**), `SPSEOUtilsSNC` e `SPWidgetAccessControl` (**Global**). Para usar a classe Global a partir de um widget a doc mostra o prefixo explícito: `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)`.
- `$sp.getForm(table, sysId)` "**enforces cross-scope access privileges**" para a tabela/registro (GlideSPScriptable).
- A doc de application picker aparece como orientação de troubleshooting: "se você não vê a opção **Edit**, confirme que o escopo correto está selecionado no application picker" (associate-portal-knowledge) — mesma ideia do slide.
- Clone de widget e *Create a new widget* (Widget Editor) geram widget novo (clone é "custom", sem upgrades); o **widget ID** é criado automaticamente a partir do nome, com opção *Create test page*.
- Server scripts de widget podem usar o modo **ECMAScript 2021 (ES12)**: está disponível para aplicações em *ES5 Standards mode* ou *Compatibility mode* e é padrão em aplicações com JavaScript mode = ES12 (create-new-widget / t_CloneAndEditAWidget).

### ⚠️ Divergências, defasagens ou erros do treinamento
- "You can create a Service Portal for a Scoped Application": a doc lida mostra o campo **Application do portal como uneditável e Global por padrão**; como o escopo é definido no ato da criação (application picker), validar o fluxo na instância. (A CONFIRMAR — a doc não descreve a criação de portal em app scoped.)
- "Immediately test a Widget if you clone it from the Global Scope": a doc lida **não** descreve o comportamento ao clonar entre escopos nem lista quais métodos não têm equivalente scoped; o conselho é válido por prudência, mas o detalhe vem do treinamento. (A CONFIRMAR)
- "Modifications to Service Portal components in another scope are not possible … blank Pages": consistente com a necessidade de escopo igual (header menu/tabela), mas a doc não lista esses sintomas. (A CONFIRMAR)
- O slide ignora o modo de JavaScript do app (ES5/Compatibility/ES12) que impacta a sintaxe permitida no server script do widget.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** ao revisar server scripts em app scoped, usar as variantes *Scoped* das APIs (ex.: `GlideRecord` scoped — conhecimento geral, A CONFIRMAR; consultar a skill `servicenow-api-reference`) e acessar classes Global somente com `global.<Classe>` quando a doc as expõe como Global (ex.: `SPWidgetAccessControl`).
- **ServiceNow:** `$sp.getWidget()`, `$sp.getForm()`, `$sp.getRecord()` etc. pertencem a `GlideSPScriptable - Scoped` e respeitam privilégios cross-scope onde indicado.
- **ServiceNow:** dependencies/Angular Providers também têm escopo (campo *Application*); um widget de um escopo que referencia dependency de outro escopo pode falhar por permissão (inferência a partir do campo Application — A CONFIRMAR).
- **ServiceNow:** `g_form` não pode ser usado em controller de widget (widget-api-reference); para form/catálogo em scoped apps use os widgets Form/SC Catalog Item e client scripts com UI Type *Mobile / Service Portal* ou *All* (unsupported-features-sp).
- **AngularJS 1.x:** escopo ServiceNow ≠ `$scope` Angular — evitar confusão em reviews. No AngularJS, services são singletons por injector (https://docs.angularjs.org/guide/providers); um Angular Provider compartilhado mantém uma única instância de estado no app Angular do portal.

### 🔎 Impacto no code review
- **SS:** em app scoped, sinalizar API Global/legada sem equivalente scoped (verificar na doc/`servicenow-api-reference`; conhecimento geral — A CONFIRMAR para exemplos específicos); severidade conforme impacto (Major se quebra em runtime, Minor se legado).
- **SS:** `new global.SPWidgetAccessControl().hasPublicAccess(...)` antes de `GlideRecord(options.table)` em widgets públicos (padrão documentado).
- Conferir que widget, instância, dependency, provider e header menu/tabela de origem estão no **mesmo escopo** esperado; divergência é causa documentada de menus/páginas não funcionarem (header menu).
- Confirmar o JavaScript mode do app antes de sinalizar sintaxe ES6+ no server script (ES12 só em modo habilitado).
