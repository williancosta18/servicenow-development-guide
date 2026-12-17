# Dia 3 · Cap. 3 — controllerAs

## 9. controllerAs

## Widget Record: controllerAs

- You learned in Module 2, the default Controller alias is **c**
- Also, recall it is NOT considered best practice to rename it
- If you do decide to give the Controller alias a different name
  - You MUST also identify the new name in the Widget record's **controllerAs** field

> 📷 Imagem: formulário Widget "New Widget Demo" com campo Client controller contendo o código abaixo (seta vermelha em `var c = this;`) e campo controllerAs com valor `c` (seta vermelha).

```javascript
function() {
  /* widget controller */
  var c = this;
}
```

| Campo | Valor |
|---|---|
| Client controller | (código acima) |
| controllerAs | c |

The value of **controllerAs** is the name assigned to the object that owns the main Client Script function.

## Pontos-chave para code review (pt-BR)

- O alias padrão do controller é `c` (`var c = this;`); não é considerado boa prática renomeá-lo.
- Se o alias for alterado, o novo nome DEVE ser informado também no campo `controllerAs` do registro do widget.
- O valor de `controllerAs` é o nome atribuído ao objeto que detém a função principal do Client Script.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/widget-dev-guide.md` (last_updated 2026-09-10); `c_WidgetInstanceOptions.md` (2026-09-10); `adv-widget-tutorial.md` (2026-09-10); `widget-api-reference.md` (2026-09-10); `client-script-reference.md` (2026-09-10); `widget-troubleshooting-guide.md` (2026-09-10); `unsupported_client_scripts.md` (2026-09-10); `general-guidelines-developing-widgets.md` (2026-09-10); `t_CloneAndEditAWidget.md` (2026-09-10). AngularJS (ngdoc/código-fonte no GitHub angular/angular.js): https://docs.angularjs.org/api/ng/directive/ngController; https://docs.angularjs.org/guide/controller; https://docs.angularjs.org/guide/di; https://docs.angularjs.org/guide/component; https://docs.angularjs.org/misc/version-support-status.

### ✅ Confirmado / atualizado na documentação oficial
- widget-dev-guide: "By default, widgets use the **c** variable to represent the controller instance using `controller as` syntax. You can change this variable when creating or cloning widgets." Todo o resto da doc oficial (tutorial, option schema, guidelines) usa `var c = this;` e `c.data`, `c.options`, `c.server`.
- Membros acessados pelo alias no client: `c.data` (objeto do server), `c.options` (**read-only**), `c.server.get([Object])`, `c.server.update()`, `c.server.refresh()` (retornam `Promise`) — widget-dev-guide / widget-api-reference.
- Assinatura do client script do tutorial oficial: `function($location, spUtil) { var c = this; ... }` — dependências são injetadas pelos **nomes dos parâmetros**; a doc manda remover Angular Providers injetados e não usados.
- HTML consome pelo alias: `ng-model="c.data.keywords"`, `ng-change="c.server.update()"`, `ng-repeat="item in c.data.items"` (adv-widget-tutorial).
- Debug: `angular.element($0).scope()` no elemento `widget=widget` devolve o scope do widget, onde se pode usar `scopeRef.data`, `scopeRef.server.refresh()` e rodar funções do controller; lembrar `scopeRef.$apply()` (widget-troubleshooting-guide).
- Client controllers de widget são "full Angular controllers"; `$scope` é utilizável (ex.: `$scope.page.field`/`$scope.page.g_form()` para widget embedded em variável Macro de catálogo) — unsupported_client_scripts.

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "NOT considered best practice to rename". A doc oficial **não classifica** a renomeação como má prática; apenas diz que o `c` é o padrão e que "pode ser alterado ao criar/clonar". Manter `c` é recomendação de consistência/legibilidade (todos os exemplos e widgets base usam `c`), não regra da doc.
- Slide: "MUST also identify the new name in the **controllerAs** field". O campo `controllerAs` do registro `sp_widget` **não é descrito** nos docs lidos (nenhuma ocorrência de "controllerAs" em widget-dev-guide, create-new-widget, t_CloneAndEditAWidget). O comportamento (alias do HTML = valor do campo) é do treinamento e coerente com `ng-controller="X as alias"` do AngularJS — (conhecimento do treinamento — A CONFIRMAR no formulário do widget).
- Slide: "controllerAs é o nome atribuído ao objeto que detém a função principal". Impreciso: `var c = this;` é só uma **variável local** do closure (usada em callbacks); o que o HTML enxerga é o alias do campo `controllerAs`. Os dois nomes são independentes e podem divergir sem erro de sintaxe — gerando bindings quebrados silenciosamente (conhecimento geral AngularJS — A CONFIRMAR).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** ao clonar widget que usa ng-template (ex.: `menuTemplate`), clonar também o template e renomear a referência (t_CloneAndEditAWidget); verificar se o template usa o alias do original.
- **ServiceNow:** `g_form` e `GlideAjax` **não** podem ser usados no client controller do widget (client-script-reference / widget-api-reference); usar `c.server.*`, `spUtil` ou REST.
- **ServiceNow:** guidelines — evitar `$broadcast` no `$rootScope`; usar serviço publish/subscribe (Angular Provider) para eventos entre widgets.
- **AngularJS 1.x:** `controller as` publica a instância do controller como propriedade do scope (`ng-controller="Ctrl as c"`). Vantagens citadas na doc `ngController`: fica óbvio qual controller está sendo acessado no template, e como há sempre um `.` no binding (`c.data.x`) evita-se o mascaramento de primitivos por herança prototipal de scopes.
- **AngularJS 1.x:** `var c = this;` é necessário porque `this` muda dentro de callbacks/promises (`.then(function(){ ... })`); arrow functions preservam `this` (conhecimento geral JavaScript — A CONFIRMAR quanto ao suporte do client script), mas o padrão do material usa `c`.
- **AngularJS 1.x:** Injeção de dependência — anotação implícita (por nome de parâmetro) "has caveats" e quebra com **minificação**; a doc AngularJS prefere array inline ou `$inject`. Em widgets, a injeção implícita é a convenção da plataforma: manter nomes exatos dos serviços (`spUtil`, `$location`, `$scope`) (conhecimento geral AngularJS — A CONFIRMAR quanto ao tratamento de minificação do Service Portal).
- **AngularJS 1.x:** em components (`.component()`) o alias default é `$ctrl` (guide/component) — não confundir com `c` do widget. AngularJS está em **EOL desde jan/2022** (version-support-status).

### 🔎 Impacto no code review
- **Minor (CS/H):** alias diferente de `c` (ou divergência entre `var x = this`, campo `controllerAs` e prefixo usado no HTML) → pedir consistência; **não** citar como "violação da doc" (a doc só diz que o padrão é `c`).
- **Minor (CS):** Angular Provider/parâmetro injetado e não usado na função do client script (guidelines).
- **Minor (CS):** uso de `g_form`/`GlideAjax` dentro do client controller (doc afirma que não podem ser usados).
- **Minor (CS/LF):** `$rootScope.$broadcast` para comunicação entre widgets → sugerir serviço pub/sub (AP).
- **Info (H):** `ng-model` sem `.` (sem alias, ex.: `ng-model="keywords"`) → risco de mascaramento por scope filho; usar `c.data.*`.
