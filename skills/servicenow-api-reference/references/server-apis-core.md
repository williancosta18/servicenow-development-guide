# APIs server-side núcleo (métodos mais usados em reviews)

> Confirme assinatura/escopo na doc da release alvo. ✔ = disponível, ✖ = indisponível/limitado.

## GlideRecord (Global ✔ / Scoped ✔)
`addQuery(f,[op],v)` · `addOrCondition` · `addEncodedQuery` · `addNullQuery` / `addNotNullQuery` · `addActiveQuery` · `addJoinQuery` · `orderBy` / `orderByDesc` · `setLimit(n)` · `chooseWindow(a,b)` · `query()` · `next()` / `_next()` · `hasNext()` · `get(id)` / `get(f,v)` · `getRowCount()` (**evitar p/ contar**) · `getValue(f)` / `setValue(f,v)` · `getDisplayValue(f)` · `getUniqueValue()` · `getTableName()` · `getElement(f)` · `isValid()` / `isValidField()` / `isValidRecord()` / `isNewRecord()` · `initialize()` · `newRecord()` · `insert()` · `update()` · `updateMultiple()` · `deleteRecord()` · `deleteMultiple()` · `setWorkflow(b)` · `autoSysFields(b)` · `setAbortAction(b)` · `canCreate/canRead/canWrite/canDelete()` · `hasAttachments()` · `operation()` · `setForceUpdate(b)` · `getEncodedQuery()` · `getLink()` · `getClassDisplayValue()` · `applyEncodedQuery` · `setNoCount()`.
Em Business Rules: `current`, `previous` (somente update), `g_scratchpad` (display).

## GlideRecordSecure (Global ✔ / Scoped ✔)
Mesma interface do GlideRecord, **aplicando ACLs** (queries/lê/escreve respeitando o usuário). Usar em saída para usuário (UI Page, portal, REST).

## GlideAggregate (Global ✔ / Scoped ✔)
`addAggregate('COUNT'|'SUM'|'AVG'|'MIN'|'MAX', [campo])` · `groupBy(f)` · `orderByAggregate` · `addHaving` · `getAggregate(tipo,[campo])` · `getValue(f)` · `query()/next()` · `setGroup`.

## GlideQuery (Global ✔ / Scoped ✔ via `global.GlideQuery`; plugin `com.sn_glidequery`)
Builder encadeado: `where / orWhere / whereNull / whereNotNull / orWhereNull / orWhereNotNull / withAcls / disableWorkflow / disableAutoSysFields / forceUpdate / orderBy / orderByDesc / limit / select(...campos) / selectOne(...campos) / get(chaves) / getBy(map) / insert / insertOrUpdate / update / updateMultiple / deleteMultiple / aggregate / count / sum / avg / min / max / groupBy / having / parse(tabela, encodedQuery) / toGlideRecord`.
Retornos: `Stream` (`forEach/map/filter/toArray/reduce/find/some/every/limit...`) e `Optional` (`isPresent/get/orElse/ifPresent/map`). Valida campos/tipos/operadores e lança erro claro.

## GlideSystem `gs` (Global ✔ / Scoped ✔, subconjunto em scoped)
`info/warn/error/debug` · `getProperty(n,[def])` / `setProperty` · `getUserID()` / `getUserName()` / `getUser()` · `hasRole(r)` · `getSession()` · `addInfoMessage/addErrorMessage` · `nowDateTime()` · `now()` · `daysAgo(n)` / `daysAgoStart/End` · `beginningOfToday/…` · `dateDiff` · `generateGUID()` · `eventQueue(evt,gr,p1,p2)` · `getMessage(key)` · `isInteractive()` · `isMobile()` · `tableExists(t)` · `getCurrentScopeName()` · `include('Script')` · `nil(x)` · `getDisplayColumn(t)` · `print()`/`log()` (**legado**; global).

## GlideUser `gs.getUser()` / cliente `g_user` (Global ✔ / Scoped ✔)
`getID()` · `getName()` · `getFullName()` · `getEmail()` · `getCompanyID()` · `getDepartmentID()` · `getManagerID()` · `getMyGroups()` · `isMemberOf(group)` · `hasRole(r)` · `getRoles()` · `hasRoleExactly` · `getPreference/savePreference` · `getLanguage()` · `getTZ()`. Cliente: `g_user.userID/userName/firstName/lastName`, `hasRole(r)`, `hasRoleExactly(r)`, `hasRoles()`.

## GlideSession `gs.getSession()` (Global ✔ / Scoped ✔)
`isInteractive()` · `isLoggedIn()` · `getClientData/putClientData` · `getSessionToken()` · `getLanguage()` · `getTimeZoneName()` · `getRoles()` · `isImpersonating` · `getUrlOnStack/getStack()`.

## Datas (Global ✔ / Scoped ✔)
- **GlideDateTime**: `getValue()` (UTC) · `getDisplayValue()` (fuso do usuário) · `setValue/setDisplayValue` · `addSeconds/addDays/addMonths...` · `compareTo` · `before/after` · `getNumericValue()` · `subtract(a,b)`→GlideDuration · `isValid()` · `getDate()/getTime()`.
- **GlideDate** (só data) · **GlideTime** (só hora) · **GlideDuration** (`getNumericValue`, `getDurationValue`, `add`, `subtract`) · **GlideSchedule** (`isInSchedule`, `duration`, `add`) · **GlideCalendarDateTime**.

## GlideElement (Global ✔ / Scoped ✔)
`getValue/setValue` · `getDisplayValue` · `changes()` / `changesFrom(v)` / `changesTo(v)` · `nil()` · `getRefRecord()` · `getReferenceTable()` · `getChoices()` · `getHTMLValue()` · `getJournalEntry(n)` · `canRead/canWrite` · `getED()`(descriptor) · `setDisplayValue`.

## Integração
- **sn_ws.RESTMessageV2** / **RESTResponseV2**: `setEndpoint, setHttpMethod, setRequestHeader, setRequestBody, setStringParameter(NoEscape), setHttpTimeout, setBasicAuth, setAuthenticationProfile, setMIDServer, execute, executeAsync, getStatusCode, getBody, getErrorMessage, haveError`.
- **sn_ws.SOAPMessageV2** / **SOAPResponseV2** · **GlideHTTPRequest** (legado, global) · **GlideScriptedProcessor/Scripted REST** (`request`, `response`, `sn_ws_err.*`) · **GlideJWT** · **GlideOAuthClient** · **Secrets** · **GlideEncrypter**.

## Utilitários frequentes
`GlideFilter` (`checkRecord`) · `GlideStringUtil` (`escapeHTML`, `escapeNonPrintable`, `getHTMLValue`, `base64Encode/Decode`, `isEligibleSysID`) · `GlideEvaluator` · `GlideSecureRandomUtil` · `GlideDigest` · `GlideTableHierarchy` · `GlideSysAttachment` (`getAttachments, write, copy, deleteAttachment`) · `GlideEmailOutbound` · `GlideLocale` · `GlideAppProperty`/`GlideApplicationProperty` · `JSON` (`JSON.parse/stringify` nativos; `new global.JSON()` legado) · `ArrayUtil` · `GlideImpersonate` · `GlideSPScriptable $sp` (Service Portal) · `GlideCacheManager`/ScopedCacheManager · `workflow` (`Workflow`, `WorkflowScoped`) · `sn_fd`/Flow API (`sn_fd.FlowAPI.startFlow/startSubflow/startAction`).

## Catálogo
`sn_sc.CatItem`, `sn_sc.CatCategory`, `sn_sc.CatalogItemVariable(Set)`, `sn_sc.CartJS`, `sn_sc.CatalogSearch`, `OrderGuide`, `producer` (record producer), `current.variables.*`.

## Classes do tipo Script Include padrão
`Class.create()` · `Object.extendsObject(Pai, {...})` · `AbstractAjaxProcessor` (`getParameter`, `newItem`, `getDocument`) · `type:` property.
