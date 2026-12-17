---
name: servicenow-service-portal-training
description: Material completo do treinamento de ServiceNow Service Portal (8 dias, AngularJS 1.x) em Markdown, revisado contra a documentação oficial (release Brazil) e complementado com AngularJS 1.x e boas práticas oficiais. Use para tirar dúvidas, desenhar novos desenvolvimentos ou embasar reviews sobre portal/theme/page/widget, widget editor, data/input/options, server/client scripts, controllerAs, link function, i18n, directives, server.update, CSS, options, eventos, embedding, dependencies, integrações, segurança Public, performance e AngularJS.
---

# Treinamento Service Portal — base de consulta

Conteúdo do treinamento interno (slides ServiceNow Education, **AngularJS 1.5 / Bootstrap 3.3.6 — material defasado**), transcrito em Markdown por tema. Cada tema termina com a seção **"Atualização oficial e complementos"** (revisão 2026-12-16, release Brazil): ✅ confirmado, ⚠️ divergências do treinamento, ➕ complementos ServiceNow/AngularJS e 🔎 impacto no review. **Em conflito, vale a seção de atualização oficial, não o slide.** Serve de fonte de consulta e critério de design; para assinatura exata de API, ver `servicenow-api-reference`. Para **revisar** código use `servicenow-review-service-portal` (checklists acionáveis), que cita este material.

> Origem: slides do treinamento (PDFs). Transcrição fiel; imagens descritas em `> 📷`. Trechos `[ilegível]` indicam captura de tela sem leitura segura. Confirme direitos de redistribuição antes de publicar este conteúdo fora da empresa.

## Como consultar
1. Ache o tema na tabela abaixo (ou em [00-table-of-contents.md](./references/00-table-of-contents.md)).
2. Abra **somente** o arquivo do tema (cada um termina com *Pontos-chave para code review*).
3. Para o veredito de review, volte ao checklist de `servicenow-review-service-portal`.

## Mapa de temas

| Pergunta / tema | Arquivo |
|---|---|
| O que é o Service Portal, plugin, /sp_config, visão geral | [d1-00-sp-basic.md](./references/d1-00-sp-basic.md) |
| Configuração do portal | [d1-01-portal-configuration.md](./references/d1-01-portal-configuration.md) |
| Tecnologias (AngularJS, Bootstrap, etc.) | [d1-02-technologies.md](./references/d1-02-technologies.md) |
| Registro do Portal (URL suffix, homepage, logo...) | [d1-03-portal-record.md](./references/d1-03-portal-record.md) |
| Theme (header/footer, CSS) | [d1-04-theme.md](./references/d1-04-theme.md) |
| Arquitetura Page → Container → Row → Column → Widget | [d1-05-architecture.md](./references/d1-05-architecture.md) |
| Page, layout, grid Bootstrap | [d1-06-page.md](./references/d1-06-page.md) |
| Widgets (base, instâncias, reuso) | [d1-07-widgets.md](./references/d1-07-widgets.md) |
| Application scope | [d1-08-application-scope.md](./references/d1-08-application-scope.md) |
| Criar widget customizado (visão) | [d2-00-develop-custom-widget.md](./references/d2-00-develop-custom-widget.md) |
| Widget Editor (IDE) | [d2-01-widget-editor.md](./references/d2-01-widget-editor.md) |
| Objetos do widget (`data`, `input`, `options`, `c`) | [d2-02-objects-in-widget.md](./references/d2-02-objects-in-widget.md) |
| Objeto `data` | [d2-03-data-object.md](./references/d2-03-data-object.md) |
| Estrutura do widget (HTML, CSS, Client, Server, Link) | [d2-04-widget-structure.md](./references/d2-04-widget-structure.md) |
| `controllerAs` | [d3-01-controller-as.md](./references/d3-01-controller-as.md) |
| Link function / DOM / client × link | [d3-02-link-function.md](./references/d3-02-link-function.md) |
| i18n do widget | [d3-03-internationalize-a-widget.md](./references/d3-03-internationalize-a-widget.md) |
| Como o AngularJS funciona (digest, scope, binding) | [d4-01-inside-angularjs.md](./references/d4-01-inside-angularjs.md) |
| Directives (ng-*) | [d4-02-angularjs-directives.md](./references/d4-02-angularjs-directives.md) |
| Entrada do usuário (ng-model, ng-click, forms) | [d4-03-user-input.md](./references/d4-03-user-input.md) |
| Serviços para entrada do usuário (spUtil, spModal...) | [d4-04-user-input-services.md](./references/d4-04-user-input-services.md) |
| `server.update/get/refresh`, `spUtil.update` | [d4-05-server-update-methods.md](./references/d4-05-server-update-methods.md) |
| CSS/SCSS do widget | [d5-01-style-the-widget.md](./references/d5-01-style-the-widget.md) |
| Option Schema / objeto `options` | [d5-02-options-object.md](./references/d5-02-options-object.md) |
| Demo data e default options por script | [d5-03-demo-data-scripted-default-options.md](./references/d5-03-demo-data-scripted-default-options.md) |
| Data table do widget | [d5-04-data-table.md](./references/d5-04-data-table.md) |
| Tabelas base de instância (`sp_instance*`) | [d5-05-baseline-sp-data-tables.md](./references/d5-05-baseline-sp-data-tables.md) |
| `$rootScope` | [d6-01-rootscope.md](./references/d6-01-rootscope.md) |
| `$broadcast` × `$emit` | [d6-02-broadcast-emit.md](./references/d6-02-broadcast-emit.md) |
| Comunicação entre widgets / eventos | [d6-03-communication-between-widgets.md](./references/d6-03-communication-between-widgets.md) |
| Embedding — estrutura e formas | [d7-01-embedding-widgets-structure.md](./references/d7-01-embedding-widgets-structure.md) |
| Embedding — prática | [d7-02-embedding-widgets.md](./references/d7-02-embedding-widgets.md) |
| Dependencies / Angular Providers de terceiros | [d7-03-dependencies.md](./references/d7-03-dependencies.md) |
| Integração client-side | [d8-01-integrations-client-side.md](./references/d8-01-integrations-client-side.md) |
| Integração server-side | [d8-02-integrations-server-side.md](./references/d8-02-integrations-server-side.md) |
| Integração client + server | [d8-03-integrations-both.md](./references/d8-03-integrations-both.md) |
| Segurança/performance/Public/user criteria, boas práticas e novidades oficiais da release | [d9-02-boas-praticas-e-novidades-oficiais.md](./references/d9-02-boas-praticas-e-novidades-oficiais.md) — 38 regras `SPX*` |
| Fundamentos de AngularJS 1.x que o treinamento não traz (digest, scope, `$q`, `$http`, `$sce`, directives, DI, performance, leaks) | [d9-01-angularjs-complementos.md](./references/d9-01-angularjs-complementos.md) — 35 anti-padrões `NG*` |

## Ligação com os reviews
Regras novas (`SPX1–SPX38`) e anti-padrões AngularJS (`NG1–NG35`) derivados desta revisão estão em `d9-02` e `d9-01`; o resumo das correções ao checklist está em `servicenow-review-service-portal/references/official-updates.md`.

| Área de review (`servicenow-review-service-portal`) | Tópicos do treinamento |
|---|---|
| Server Script (`SS*`) | d2-02, d2-03, d4-05, d8-02 |
| Client Script / controllerAs (`CS*`) | d2-04, d3-01, d4-01..d4-05, d8-01 |
| Link function (`LF*`) | d3-02 |
| HTML/CSS/i18n (`H*`, `C*`, `I*`) | d4-02, d4-03, d5-01, d3-03 |
| Providers / Dependencies / Options / Embedding / Eventos (`AP*`, `D*`, `O*`) | d5-02..d5-05, d6-*, d7-* |
| Portal/Page/Theme/Scope | d1-* |
