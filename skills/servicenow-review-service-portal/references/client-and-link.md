# Client Script (controller) e Link function

## Client Script

| # | Verificar | Esperado |
|---|---|---|
| CS1 | Assinatura | `api.controller = function(<injeções>) { var c = this; ... }` |
| CS2 | controllerAs | Usar `c` (`var c = this`) para estado e funções; `$scope` só quando exigido (`recordWatch`, `$on`, `$watch`, `update/refresh($scope)`); renomear `c` não é recomendado — se renomear, ajustar o campo *controllerAs* (A CONFIRMAR o comportamento do campo) |
| CS3 | Injeção | Injetar apenas o que usa (`spUtil`, `spModal`, `$http`, `$location`, `$scope`, `$rootScope`, `$timeout`) |
| CS4 | Server calls | `c.server.get/update/refresh` retornam **Promise** e trazem o widget inteiro → usar com moderação; `spUtil.update/refresh($scope)` **também** executam o server script (sem ganho de custo); sem disparo em loop/timer; ações pontuais via `server.get({action})` |
| CS5 | `c.data` | Binding bidirecional com a view; não mutar `c.data` para estados puramente de UI (usar `c.ui`/variáveis locais) |
| CS6 | Mensagens | `spUtil.addInfoMessage/addErrorMessage`, `spModal.alert/confirm/open/prompt` — nunca `alert()` |
| CS7 | Navegação | `$location` (não `window.location`); URL params para compartilhar estado entre widgets |
| CS8 | REST | `$http` com `.then(success, error)`; tratar erro; sem chamadas síncronas |
| CS9 | Timers/eventos | `$timeout`/`$interval` limpos em `$destroy`; listeners em `$rootScope` desregistrados |
| CS10 | recordWatch | `spUtil.recordWatch($scope, table, filter, cb)` somente com filtro restrito; custo de performance |
| CS11 | Debounce | `ng-change`/`ng-model` que dispara server call → `ng-model-options="{debounce: 300}"` |
| CS12 | Acessibilidade | `spAriaUtil` para anúncios; foco ao abrir modais |
| CS13 | Lógica pesada | Cálculo grande no servidor/provider, não no controller |
| CS14 | Estado | Sem variáveis globais (`window.x`); sem `$scope.$apply` desnecessário (já está em digest) |

## Link function

| # | Verificar | Esperado |
|---|---|---|
| LF1 | Assinatura | `function link(scope, element, attrs, controller)` — roda **depois** do controller |
| LF2 | Responsabilidade | **Toda manipulação de DOM** (jQuery/jqLite, foco, plugins) fica aqui, não no controller |
| LF3 | Binding | `$apply`/`$timeout` só em callbacks **fora** do AngularJS (eventos jQuery/DOM, `setTimeout`); `$apply` dentro do digest gera erro `$digest already in progress`; handlers registrados aqui devem ser limpos em `$destroy` |
| LF4 | Cleanup | `element.on(...)`/plugins desfeitos em `scope.$on('$destroy', ...)` |
| LF5 | Escopo de busca | Usar `element.find(...)`, não `$('body')`/seletores globais |
| LF6 | `$injector` | Acesso a serviços via `$injector` apenas quando necessário |
| LF7 | Diretivas | Lógica reutilizável de DOM → **Angular Provider (directive)** em vez de repetir em vários widgets |
