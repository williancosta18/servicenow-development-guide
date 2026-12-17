---
name: servicenow-review-service-portal
description: Revisão de código ServiceNow Service Portal (AngularJS 1.x) - widgets (HTML template, Client Script, Link function, Server Script, CSS/SCSS, Option Schema, Demo Data), Angular Providers, Dependencies, embedding de widgets, comunicação entre widgets, integrações, i18n, temas/páginas/portal. Use para revisar sp_widget, sp_angular_provider, sp_dependency, sp_instance e afins.
---

# ServiceNow Review — Service Portal (AngularJS 1.x)

Base: treinamento interno (AngularJS 1.5, Bootstrap 3.3.6 — **desatualizado**, usar como critério de design; transcrito por tema na skill `servicenow-service-portal-training`, que serve de consulta: ver seu mapa de temas) + documentação oficial (Widget developer guide, Client script reference, Angular providers, Performance Analyzer). **Em conflito, a doc oficial da release alvo vence.**

## Fluxo

1. **Mapa do widget**: liste as 6 partes — HTML template, CSS/SCSS, Client Script (controller), Link function, Server Script, Option Schema (+ Demo Data, Dependencies, Angular Providers).
2. **Reuso antes de criar** (ordem): reutilizar widget base → **embutir** → clonar → criar do zero. Penalize clone/criação sem justificativa.
3. Aplique os checklists:
   - Server Script → [references/server-script.md](./references/server-script.md)
   - Client Script + Link → [references/client-and-link.md](./references/client-and-link.md)
   - HTML/Angular template + CSS + i18n → [references/html-css-i18n.md](./references/html-css-i18n.md)
   - Providers, Dependencies, Options, Embedding, Eventos, Integrações → [references/providers-options-integration.md](./references/providers-options-integration.md)
4. Para o backend chamado pelo widget (Script Include etc.) → `servicenow-review-server-side`.
5. Reporte com o template do orquestrador.

## Top 12 sinais de reprovação rápida

1. Estado/funções do widget pendurados em `$scope` em vez de `controllerAs` (`var c = this;`). Injetar `$scope` é permitido quando necessário (`spUtil.recordWatch/update/refresh`, `$on`, `$watch`).
2. Manipulação de DOM no **Client Script** (deve estar no Link function) / jQuery solto.
3. `server.update()`/`server.get()`/`refresh` desnecessário ou em loop/`ng-change` sem debounce (devolve o widget inteiro).
4. Server Script sem separar `if (!input)` (carga inicial) de `if (input)` (ações do cliente).
5. Query sem limite/`canRead` em loop dentro do server script do widget; `$sp.canReadRecord` em loop grande.
6. `$rootScope.$on` sem desregistrar em `$scope.$on('$destroy', ...)` (memory leak).
7. `window.location` em vez de `$location`; `alert()` em vez de `spModal`/`spUtil.addInfoMessage`.
8. `ng-repeat` sem `track by` em listas grandes; objeto no `ng-repeat`; `ng-if` vs `ng-show` mal escolhido.
9. Textos fixos sem i18n (`${}` / `gs.getMessage`); aspas quebrando `${}` no client script.
10. CSS global vazando (seletores genéricos sem prefixo do widget); `!important` em excesso; inline style.
11. Dependência/Provider no escopo/ordem errada; módulo Angular com nome divergente; dependência pesada incluída em "page load" sem necessidade.
12. Option Schema sem `hint`/default/nome snake_case; widget não parametrizável (valores hardcoded que deveriam ser options).

## Princípios (do treinamento)

- `data` é o único canal servidor→cliente (serializado em JSON); `input` é cliente→servidor; `options` é somente leitura.
- Client Script = lógica e interatividade; **Link = DOM**; Template = apresentação; Server = dados/regra.
- Fluxo padrão de opção: `data.x = input.x || $sp.getParameter('x') || options.x || 'default'`.
- Widgets são **scoped**: verifique o *application picker* e APIs disponíveis em scoped.
- **Todo** `server.update/get/refresh` e `spUtil.update/refresh` reexecuta o server script do widget (a doc oficial os trata como equivalentes em custo): evite disparos automáticos/em loop; para ações pontuais use `server.get({action})` com `input.action`.
- Regras novas da doc oficial (`SPX*`) e anti-padrões AngularJS (`NG*`): ver [references/official-updates.md](./references/official-updates.md).
- `recordWatch` com parcimônia (impacto de performance).
- Performance: usar **Performance Analyzer** do portal (benchmarks: tempo de load do widget, ACL, DB, BR, Ajax).
