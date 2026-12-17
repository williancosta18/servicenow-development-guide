# Dia 4 · 6.5 Server Update Methods

## Server Update Methods

## Server Update Methods

- Updates to and from the Server must be made manually
- Use one of the following methods in the Client Script

| Method | Description |
|---|---|
| `c.server.get([Object])` | - Calls the server and **sends custom input**<br>- Returns a Promise |
| `c.server.refresh([Object])` | - Calls the server and **automatically updates the current 'options' and 'data' objects**<br>- Returns a Promise |
| `c.server.update([Object])` | - Calls the server and the **data object is automatically sent to the server** allowing you to modify the **data** object without processing the entire Server Script<br>- Returns a Promise |

Used to modify the existing records in a table.

c.server.methods can be considered "expensive" as they return the entire Widget. Consider using the spUtil.refresh() and spUtil.update() methods whenever possible.

## Pontos-chave para code review (pt-BR)

- Atualizações entre cliente e servidor são manuais: `c.server.get()` (envia input customizado), `c.server.refresh()` (atualiza `options` e `data`) e `c.server.update()` (envia o `data` automaticamente); todos retornam Promise.
- Os métodos `c.server.*` são "caros" porque retornam o widget inteiro; preferir `spUtil.refresh()` e `spUtil.update()` sempre que possível.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-api-reference.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `api-reference/spUtilAPI.md` (2026-09-10); `platform-user-interface/service-portal/widget-troubleshooting-guide.md` (2026-09-10); AngularJS: https://docs.angularjs.org/api/ng/service/$q, /$http, https://docs.angularjs.org/api/ng/directive/ngClick, /ngDisabled, https://docs.angularjs.org/guide/scope (lidos via código-fonte/ngdoc em raw.githubusercontent.com/angular/angular.js/master).

### ✅ Confirmado / atualizado na documentação oficial
- `widget-api-reference` (Client script global functions) confirma as três assinaturas e que todas retornam `Promise`:
  - `this.server.get([Object])` — "chama o servidor e envia `input` customizado".
  - `this.server.update()` — "chama o servidor e **posta `this.data`** para o server script".
  - `this.server.refresh()` — "chama o servidor e **substitui** options e data com a resposta".
- `widget-dev-guide`: após `server.update()` o `data` do client é **automaticamente sobrescrito** pelo `data` do server script; `c.options` é read-only.
- `spUtil.update($scope)` / `spUtil.refresh($scope)` são equivalentes a `server.update()` / `server.refresh()` com `$scope` explícito (útil para atualizar **outro widget**).
- A doc define promise como "resultado eventual de uma operação assíncrona" e remete ao `$q` do AngularJS.
- Debug oficial: `scopeRef = angular.element($0).scope(); scopeRef.server.refresh();` executa o server script manualmente (seguido de `$apply()` ao alterar dados no console).

### ⚠️ Divergências, defasagens ou erros do treinamento
- **"Considere `spUtil.refresh()`/`spUtil.update()` por serem menos caros" — não sustentado.** O `general-guidelines` lista **as quatro** chamadas (`server.update()`, `spUtil.update()`, `server.refresh()`, `spUtil.refresh()`) como equivalentes em custo: "toda vez ... a aplicação executa o server script do widget e devolve um data object ao cliente". Ou seja, `spUtil.*` apenas troca o `$scope`; não evita a execução do server script nem o retorno do widget.
- **`c.server.update()` "sem processar todo o Server Script"** (slide): incorreto. O server script roda inteiro, com `input` preenchido; o desenvolvedor controla o que executar via `if (input)` / `input.action`.
- **"Used to modify the existing records in a table"** (slide): impreciso. Os métodos `server.*` não alteram registros por si; quem grava é o **Server Script** (GlideRecord) ao receber `input`.
- Slide diz que `server.get` "sends custom input": correto; a doc recomenda `server.get` + `input.action` para executar partes específicas do server script e **não** `update()` em vários caminhos divergentes (`general-guidelines`).
- Slide não esclarece que **`server.get()` não substitui `c.data` automaticamente** (a resposta chega no `.then(response)`; use `response.data`) — (conhecimento geral — A CONFIRMAR).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** orientação oficial de performance: *"Use REST calls ou `server.get`"* — `server.update()` devolve o widget inteiro; para atualizações subsequentes usar scripted REST APIs que chamam script includes (separa lógica de UI e centraliza código). Evitar **auto-refreshing widgets** e **recordWatch sem filtro**.
- **ServiceNow:** padrão `input.action`:
```javascript
// Client
c.approve = function(id) {
  c.busy = true;
  return c.server.get({action: 'approve', sys_id: id}).then(function(resp) {
    c.result = resp.data.result;
  }).finally(function() { c.busy = false; });
};
// Server
if (input && input.action === 'approve') { data.result = doApprove(input.sys_id); }
```
- **ServiceNow:** `spUtil.update($scope)` + `recordWatch` — exemplo oficial só atualiza quando `data.changes.includes("state")`, evitando refresh a cada evento.
- **ServiceNow:** `server.update()` envia `this.data` inteiro (JSON); grandes objetos em `data` pesam na ida **e** na volta — o troubleshooting oficial manda checar `syslog` por avisos de "large JSON objects".
- **AngularJS 1.x — Promises (`$q`):** `.then(onOk, onErr)`; `.catch(fn)` e `.finally(fn)` existem; `.then` retorna **nova** promise (encadeável; o valor retornado propaga). `$q.all([p1, p2])` aguarda várias. `$q` roda dentro do digest — não use `$scope.$apply()` em `.then`.
- **AngularJS 1.x — `ng-click` + `$event`:** `ng-click="c.save($event)"`; para botões de submit dentro de `<form>`, prefira `ng-submit` no form (evita executar duas vezes e respeita validação).
- **AngularJS 1.x — `ng-disabled`:** `ng-disabled="c.busy || f.$invalid"` (o atributo `disabled` não aceita interpolação; por isso existe a diretiva). Evita *double submit* enquanto a Promise do `server.*` está pendente.
- **AngularJS 1.x — `$http` básico:** `$http.get(url).then(function(r){ r.data })`; interceptors (`$httpProvider.interceptors`) e `useApplyAsync` existem, mas widgets raramente configuram o provider (conhecimento geral — A CONFIRMAR).

### 🔎 Impacto no code review
- **CS · Major:** `c.server.update()`/`refresh()` em `ng-change`, `$interval` ou loops (auto-refresh) — "evitar auto-refreshing widgets" (doc oficial).
- **CS/SS · Major:** server script sem guarda `if (input)`/`input.action` e que re-executa consultas pesadas a cada `update()` — particionar caminhos ou usar REST/`server.get`.
- **CS · Minor:** justificar `spUtil.update/refresh` como "otimização" é incorreto; só vale para atualizar outro `$scope`.
- **CS · Minor:** chamadas `server.*` sem tratar rejeição (`.catch`) nem estado `busy`/`ng-disabled`.
- **CS · Info:** não assumir `c.data` atualizado fora do `.then` (assíncrono).
- **SS · Info:** gravações/queries feitas no server script em resposta a `input` precisam de validação e ACL (GlideRecordSecure) — ver checklist `servicenow-review-server-side`.
