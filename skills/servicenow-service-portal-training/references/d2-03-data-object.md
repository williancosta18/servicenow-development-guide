# Dia 2 · 2.3 Data Object

## Populate the data Object

- Use the syntax **data.[property_name]**

```javascript
/* populate the 'data' object */
if (!input) {
  data.slides =
  $sp.getRelatedList('sp_carousel_slide','carousel');
}
```

- Create as many **data.[property_name]** objects as necessary
- Object is JSON serialized and automatically sent to the client

> 📷 Imagem: diagrama com caixa azul "data: object of property/value pairs sent to the client" (Server Script) e caixa verde "data: serialized data object received from the server script" (Client Script), ligadas por seta do servidor para o cliente.

Requires knowledge of the ServiceNow API.

In this example, the **data.slides** object is created and populated with the carousel images.

## Pontos-chave para code review (pt-BR)

- Propriedades são adicionadas ao `data` com a sintaxe `data.[property_name]`, quantas forem necessárias.
- O objeto `data` é serializado em JSON e enviado automaticamente ao cliente.
- Popular `data` dentro de `if (!input)` (carga inicial), como no exemplo `data.slides = $sp.getRelatedList(...)`.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `widget-api-reference.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `general-guidelines-developing-widgets.md` (2026-09-10); `widget-troubleshooting-guide.md` (2026-09-10); `adv-widget-tutorial.md` (2026-09-10); `add-slides-carousel-widget.md` (2026-11-19); `carousel-widget.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/expression e https://docs.angularjs.org/api/ng/directive/ngRepeat (via ngdoc/código-fonte no GitHub angular/angular.js).

### ✅ Confirmado / atualizado na documentação oficial
- `data` é inicializado vazio, preenchido no server script e **enviado ao client controller como JSON** (widget-dev-guide); no client é lido por `c.data` (alias padrão `c`).
- O `input` só existe após o client chamar `c.server.update()` (posta `c.data` como `input`) ou `c.server.get(obj)` (posta `obj` como `input`); antes disso é `undefined` → o idiom `if (!input) { ... }` para carga inicial é coerente com a doc (widget-api-reference).
- Depois de `server.update()`, o `data` do client é **sobrescrito** pelo `data` do server (widget-dev-guide) — não confiar em estado local guardado dentro de `c.data` entre chamadas.
- Para preencher `data` a doc oferece: GlideRecord + `$sp.getRecordValues/getRecordDisplayValues/getRecordElements(data, gr, 'a,b,c')`, `$sp.getValue()`, `$sp.getParameter()`, etc. (GlideSPScriptable). Exemplo oficial: `$sp.getRecordDisplayValues(item, sc, 'name,price,sys_id')` e `results.push(item)`.
- Tutorial oficial depura/exibe o objeto no HTML com `{{data|json}}` (troubleshooting guide) e consome com `ng-repeat="item in c.data.items"` e `ng-if="!c.data.keywords"` (adv-widget-tutorial).
- Carousel: os slides são registros da related list **Carousel Slides** da *instância* do widget (campos Name, Order, HREF/URL, Background, Application, Carousel); imagens recomendadas 1022x300 px (add-slides-carousel-widget).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: `data.slides = $sp.getRelatedList('sp_carousel_slide','carousel')`. O método **`getRelatedList` não aparece** na referência oficial GlideSPScriptable (Brazil, 2026-09-10) nem no tutorial. Tratar como método não documentado (conhecimento do treinamento — A CONFIRMAR em instância); alternativa documentada: `GlideRecord` + `setLimit` + `$sp.getRecordValues(...)`.
- Slide: "Requires knowledge of the ServiceNow API" e `data.[property_name]` "quantas forem necessárias": a doc de guidelines alerta que **dados grandes** em `data` degradam performance e geram warning de "large JSON objects" em `syslog`. "Quantas forem necessárias" não significa "sem limite".
- Slide: objeto "JSON serialized": correto, mas apenas tipos serializáveis — não colocar GlideRecord/GlideElement em `data` (usar valores/`getDisplayValue`). (conhecimento geral — A CONFIRMAR; a doc oficial mostra sempre cópia de campos para objetos simples.)
- Observação: o `if (!input)` do slide usa `$sp.getRelatedList` apenas na carga inicial; para dados que mudam o slide não mostra o fluxo de refresh — ver `server.get/refresh`.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** `c.server.refresh()` reexecuta o server script substituindo `options` e `data` pela resposta; `c.server.get(obj)` + `input.action` roda ramos específicos (general-guidelines). Evite auto-refresh e record watchers sem filtro.
- **ServiceNow:** `$sp.getRecordElements(data, gr, names)` entrega nome, display value e value de cada campo; útil para exibir label/display no client sem segunda consulta.
- **ServiceNow:** limite o volume: `gr.setLimit(options.limit || 100)`; documente a option no Option Schema (O).
- **ServiceNow:** segurança — o `data` vai integralmente ao browser; não colocar campos sensíveis "só para o cliente esconder". A doc de widget security lembra restringir tabelas para widgets públicos (`SPWidgetAccessControl`).
- **AngularJS 1.x:** binding com `ng-repeat` — use `track by` quando houver identificador (`item in c.data.slides track by item.sys_id`) para evitar recriar DOM a cada `server.update()`; para dados estáticos use `{{::slide.name}}` (one-time binding). Fonte: ngRepeat (`track by`) e guide/expression (`::`).
- **AngularJS 1.x:** como `data` é reatribuído a cada resposta, referências antigas (`var slides = c.data.slides`) ficam obsoletas; ler sempre de `c.data` (inferência a partir de widget-dev-guide).

### 🔎 Impacto no code review
- **Major (SS):** `data` carregando conjuntos grandes/sem `setLimit` (sustentado por general-guidelines).
- **Minor (SS):** uso de `$sp.getRelatedList` (não documentado) → exigir justificativa/teste ou trocar por GlideRecord.
- **Minor (SS/CS):** copiar GlideRecord/GlideElement diretamente para `data`; usar `getValue`/`getDisplayValue`/`$sp.getRecordValues`.
- **Minor (H):** `ng-repeat` sobre `c.data.*` sem `track by`/sem `::` onde o dado é estático.
- **Info (SS):** manter carga inicial em `if (!input)` e ações subsequentes via `input.action`.
