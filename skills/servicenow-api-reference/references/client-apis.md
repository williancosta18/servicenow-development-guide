# APIs client-side e Service Portal

## Formulário (Platform UI) — `g_form` (GlideForm)
`getValue/setValue(f,v,[displayValue])` · `getReference(f,cb)` (**evitar**) · `setMandatory/setReadOnly/setDisabled/setVisible/setDisplay` · `showFieldMsg/hideFieldMsg` · `addInfoMessage/addErrorMessage/clearMessages` · `showErrorBox` · `addOption/clearOptions/removeOption` · `isMandatory/isNewRecord` · `getTableName/getUniqueValue/getSysId` · `submit/save` · `getBooleanValue/getDecimalValue/getIntValue` · `setLabelOf/getLabelOf` · `addDecoration/removeDecoration` · `flash` · `getFormElement` (**DOM**, evitar) · `getControl` (**DOM**, evitar) · `hasField` · `isLiveUpdating` · `getDisplayBox` (DOM).
Assinatura de client script: `onLoad()`, `onChange(control, oldValue, newValue, isLoading, isTemplate)`, `onSubmit()`, `onCellEdit(sysIDs, table, oldValues, newValue, callback)`.

## Outros (client)
| API | Uso | Obs. de review |
|---|---|---|
| `g_user` (GlideUser client) | id/nome/roles | usar para UX, **não** como controle de segurança |
| `GlideAjax` | chamada ao Script Include client-callable | `getXML(cb)` assíncrono; `getXMLWait` ✖ |
| `GlideRecord` (client) | consulta no cliente | síncrono/pesado — evitar; ✖ no Service Portal/Mobile para vários casos |
| `g_scratchpad` | dados via display BR | preferido p/ dados conhecidos no load |
| `g_list` / `GlideList2` / `GlideListV3` | listas | — |
| `g_navigation` / `GlideNavigation` | navegação | — |
| `GlideDialogWindow` / `GlideModal(V3)` | diálogos/modais | evitar DOM; preferir `GlideModal` |
| `GlideMenu` / `GlideURL` / `GlideGuid` | menus/URL/GUID | — |
| `GlideUIScripts` (`g_ui_scripts`) | UI Scripts em validação SP | UI Script com `Global=false`, UI Type All/Mobile-SP |
| `ScriptLoader` | carregar JS dinamicamente | — |
| `g_service_catalog` / Catalog client | catálogo | UI Type **All** p/ rodar no portal |
| `GlideForm` (NX / Workspace) | `GlideFormAPINX` | Workspace/UI Builder |

## Service Portal — client
| API | Uso |
|---|---|
| `spUtil` | `addErrorMessage/addInfoMessage/addTrivialMessage`, `get(widgetId, params)`, `getHost`, `format`, `refresh($scope)`, `update($scope)`, `recordWatch($scope,table,filter,cb)`, `scrollTo`, `setBreadCrumb`, `setSearchPage`, `getAccelerators`, `getPreference` |
| `spModal` | `alert`, `confirm`, `prompt`, `open` |
| `spAriaUtil` | `sendLiveMessage` |
| `spContextManager` | contexto de página |
| `$http`, `$location`, `$rootScope`, `$scope`, `$timeout`, `$q`, `$window` (Angular 1.x) | padrão Angular |
| `c.server.get/update/refresh` | chamar server script do widget (Promise) |
| `c.data` / `c.options` | dados do server / opções |

## Service Portal — server (`$sp`, GlideSPScriptable)
`getRecord`, `getValue`, `getDisplayValue`, `getParameter`, `getRecordValues`, `getRecordDisplayValues`, `getWidget`, `getMenuHREF`, `canReadRecord`, `getListColumns`, `getKBCount`, `getPortalRecord`, `getField`, `getFields`, `log` (grava em `sp_log`). **A CONFIRMAR** (vieram do treinamento e não constam em `c_GlideSPScriptableScopedAPI.md` da release Brazil): `getRelatedList`, `logStat`, `logSearch`. `getCatalogItem(sysId)` de 1 parâmetro é deprecated → `getCatalogItem(sysId, isOrdering)`. Lista oficial e assinaturas: `c_GlideSPScriptableScopedAPI.md`. Globais do widget: `data`, `input`, `options`.
Também: `GlideSPUtil`, `GlideSPSearchAnalytics`, `SPScriptedFacet`, `SPWidgetAccessControl`.

## Mobile / Workspace / UI Builder
- Mobile (scoped client-like APIs): `MobileGlide*` (Date/DateTime/Element/Record/System/Time/User).
- Agent Workspace: `GlideAgentWorkspaceAPI`; UI Builder: `ui-builder-api-reference/`.
