# Dia 7 · Cap. 11 — Embedding Widgets

## 12. Embedding Widgets

## Embedding Widgets

- Widgets can be embedded within other Widgets
  - Do not recreate code in a new Widget
  - Embed it!
- Can be embedded in the **HTML Template**, **Client Script**, or **Server Script**
  - Reusable components
  - Decreases complexity
  - Dynamic Options

> 📷 Imagem: Banner "How can we help?" com barra de busca. A barra de busca está destacada e rotulada "Typeahead Search Widget"; o banner inteiro é indicado por uma chave rotulada "Homepage Search Widget".

In this example, the **Typeahead** Search Widget is embedded in the **Homepage Search** Widget.

This is another great way to re-use Widgets, and another reason Widgets should be made to be as reusable as possible, with Options. Embedding widgets gives you the ability to modularize pieces of code.

## Pontos-chave para code review (pt-BR)

- Widgets podem ser embutidos em outros widgets (HTML Template, Client Script ou Server Script) em vez de duplicar código.
- Widgets devem ser construídos o mais reutilizáveis possível, com Options, para viabilizar o embedding e a modularização.
- Benefícios citados: componentes reutilizáveis, menor complexidade e opções dinâmicas.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_NestedWidgets.md` (last_updated 2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/angular-providers.md` (2026-09-10); `platform-user-interface/service-portal/widget-dev-guide.md` (2026-09-10); `platform-user-interface/service-portal/configure-widget-security.md` (2026-09-10); `platform-user-interface/service-portal/embeddables-service-portal.md` (2026-09-23); AngularJS: https://docs.angularjs.org/guide/component, https://docs.angularjs.org/guide/directive, https://docs.angularjs.org/guide/providers, https://docs.angularjs.org/api/ng/type/$rootScope.Scope#$broadcast

### ✅ Confirmado / atualizado na documentação oficial
- "Embed a widget rather than clone when possible": embutir reaproveita a funcionalidade existente sem duplicar código e ainda permite passar parâmetros para controlar o comportamento (general-guidelines).
- Embedding é suportado no HTML Template, Client Script e Server Script (c_NestedWidgets). O widget embutido recebe `options`; o modelo traz `client_script`, `css`, `data`, `dependencies`, `options`, `template`.
- Widgets com **option schema** são o que viabiliza "opções dinâmicas": a doc só descreve `options` JSON no HTML quando o widget tem option schema (widget-dev-guide: option schema = "develop flexible, reusable widgets").
- A doc oficial traz o mesmo tipo de caso do slide: um widget "pai" que embute várias instâncias do Cool Clock com opções diferentes (zone/title), em loop no Server Script.
- Angular Providers (Directive, Factory, Service) são o mecanismo oficial para "manter widgets sincronizados, compartilhar contexto, persistir estado e injetar comportamentos em vários widgets".

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "Do not recreate code in a new Widget — Embed it!" é regra geral demais. A doc oficial qualifica: ao embutir pelo servidor, **todos os scripts do widget embutido são retornados**; se só uma subseção é necessária, o embedding vira overhead e a recomendação é **directive** (Angular Provider). Widgets completos (client + server) continuam sendo o caso para embedding.
- Slide trata o embedding como único mecanismo de modularização; a doc 2026 acrescenta **Embeddables** (componentes UI Builder reutilizáveis sem rebuild em AngularJS) como caminho de reuso entre plataformas.
- Nenhum outro erro factual identificado neste slide.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Quando usar o quê (guidelines oficiais): *embed widget* → bloco funcional completo com server+client; *directive em Angular Provider* → trecho leve de UI, escopo/behavior compartilhado, "augment widget behavior"; *service/factory* → dados e estado persistentes entre widgets (menos chamadas ao servidor); *publish/subscribe service* → eventos, em vez de `$broadcast` em `$rootScope`.
  - Para novos Angular Providers a doc sugere preferir **service** a factory, para facilitar migração para ECMAScript 6+. Remover providers não usados da related list e do `function(...)` do client script.
  - Navegação oficial: **Service Portal > Service Portal Configuration > Portal Tables > Widget Angular Provider**; associação ao widget pela related list Angular Providers do widget.
  - Segurança: cada widget tem **Public**, **Roles** e **Public Table Allow List** (configure-widget-security). Um widget "Public" é acessível por qualquer usuário mesmo com Roles preenchido; widgets que recebem `options.table` e são públicos devem chamar `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` antes de `GlideRecord`/`GlideRecordSecure` com a tabela. Ao reutilizar um widget que aceita `table` via options, revise isso. (A doc lida não define como a restrição de roles do widget embutido se comporta quando ele é embutido por outro — A CONFIRMAR.)
  - Evitar `<script type="text/ng-template">` inline no HTML do widget; usar o registro relacionado **Angular ng-template** (general-guidelines).
- **AngularJS 1.x:**
  - Em AngularJS 1.5+, o equivalente "leve" a embutir um widget é um `component`/directive com `bindings` (`<` entrada one-way, `@` string, `&` saída/callback) e isolate scope; evita acoplamento por `=` (two-way) que permite o filho mutar objetos do pai (guide/component).
  - Comunicação pai↔filho entre widgets embutidos: via `options`/`data` (pai → filho, na criação) e via **serviço compartilhado** (Angular Provider) ou callbacks para o restante; `$broadcast` percorre todos os scopes filhos e exige `$rootScope` (custo citado pela doc ServiceNow).
  - Providers são registrados com `factory`/`service`/`provider`; `factory` devolve o objeto, `service` é instanciado com `new` (guide/providers). Em SP, a classificação é feita pelo campo Type do Angular Provider.
  - AngularJS em EOL desde jan/2022; a doc ServiceNow Brazil lida não informa versão do AngularJS do Service Portal.

### 🔎 Impacto no code review
- Duplicação de widget clonado em vez de embed (Minor; guideline oficial). Embed de widget grande só para usar um pedaço de UI → sugerir directive/Angular Provider (Minor).
- AP: providers não usados no `function(...)` ou na related list (Minor); preferir service a factory em código novo (Info).
- Widgets embutidos devem ter option schema coerente e defaults (guideline "default state") — O.
- Widget público reutilizado que recebe `table` via options sem `SPWidgetAccessControl` → risco de exposição de dados a guest (Blocker/Major, sustentado por configure-widget-security).
- Eventos entre widgets via `$rootScope.$broadcast` → sugerir pub/sub service (Minor).
