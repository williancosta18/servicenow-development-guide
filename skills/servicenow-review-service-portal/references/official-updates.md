# Atualizações oficiais ao checklist (revisão 2026-12-16 · release Brazil)

A revisão dos 36 temas do treinamento contra a documentação oficial gerou regras adicionais e correções. Esta página resume o que mudou no checklist; **os detalhes e as fontes (doc + `last_updated`) estão na skill `servicenow-service-portal-training`**.

## Onde ver
| Conteúdo | Arquivo |
|---|---|
| **38 regras `SPX1–SPX38`** (segurança de widget/página Public, user criteria, performance, defer load, UI Type de scripts, SP não suportado, upgrade, theming, RTL, analytics...) com severidade sugerida e relação com SS/CS/LF/H/C/I/AP/D/O | `servicenow-service-portal-training/references/d9-02-boas-praticas-e-novidades-oficiais.md` (seção 10) |
| **35 anti-padrões AngularJS `NG1–NG35`** (scope, digest, watchers, `$http`, `$sce`, memory leak, DI, directives) | `servicenow-service-portal-training/references/d9-01-angularjs-complementos.md` (seção 9) |
| Divergências do treinamento por tema (⚠️) e impacto no review (🔎) | seção "Atualização oficial e complementos" no fim de cada `dN-NN-*.md` |

## Correções ao checklist feitas nesta revisão
| ID | Antes | Agora (fonte) |
|---|---|---|
| CS2 | Não usar `$scope` | `$scope` é permitido quando necessário; estado/funções do widget em `c` |
| CS4 | `spUtil.update/refresh` mais barato que `server.*` | Ambos reexecutam o server script; evitar disparo automático/em loop; ações pontuais via `server.get({action})` |
| LF3 | Usar `$apply` ao mudar scope na link | `$apply` só para callbacks fora do AngularJS; dentro do digest causa erro |
| O6 | `options` somente leitura | Somente leitura no cliente; defaults no server script; `undefined` até configurar; demo data só preview |
| SS7 | `getRelatedList`, `logStat`, `logSearch` | Não constam na doc de `GlideSPScriptable` (A CONFIRMAR); usar `$sp.log()`; `getCatalogItem` 1 parâmetro deprecated |
| SS13 | — | Widget Public: `SPWidgetAccessControl.hasPublicAccess` antes de consultar (`SPX1`) |

## Pontos de maior risco a aplicar já (da doc oficial)
1. **Segurança de widget/página Public** (`SPX1–SPX5`): Public ignora roles; validar tabela via `hasPublicAccess`; revisar `Public` em páginas OOB.
2. **Scripts em Catalog/Validation/UI Script no portal** (`SPX14–SPX16`): UI Type `All`/`Mobile / Service Portal`; sem `getXMLWait`; sem `GlideAjax`/`g_form` global no controller do widget; UI Macro/Formatter/Jelly não suportados.
3. **Query e refresh** (`SPX7–SPX8`): `setLimit` sempre; sem refresh automático; `recordWatch` com filtro.
4. **`<script>`/ng-template inline proibido** (`SPX11`): usar registro *Angular ng-template*.
5. **Eventos** (`SPX10`): preferir serviço pub/sub a `$broadcast`; `$emit` só sobe a cadeia de ancestrais (não alcança widgets irmãos).
6. **AngularJS EOL (jan/2022)**: a doc ServiceNow lida não informa a versão do AngularJS do portal — verificar `angular.version` na instância e registrar em `projects/<slug>/project-profile.md`.
7. **Customização de widget OOB** (`SPX18`): preferir clone/instance options; relatar nível (Base/Cloned/New/Customized).

## Itens ainda `A CONFIRMAR`
Consolidados no fim de `d9-01` e `d9-02` (ex.: versão do AngularJS, suporte a `.component()` em providers, `ngSanitize`/`ngMessages`, assinatura do callback de `recordWatch`, domain separation, métodos `$sp` não documentados). Confirmar na instância do projeto e registrar o resultado no `decisions-log.md` do projeto.
