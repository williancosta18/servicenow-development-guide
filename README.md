# ServiceNow Development & Code Review — Skills Framework

Framework reutilizável de **Skills do GitHub Copilot** para desenvolvimento guiado e revisão de código ServiceNow, com orquestradores por trabalho, especialistas por frente e um **mini-BMAD** (`.skill-bmad/`) para criar/evoluir suítes de skills. Pensado para ser compartilhado entre consultores: o framework é genérico; o **contexto de cada projeto/cliente é isolado** em `projects/`.

Repositório: [williancosta18/servicenow-development-guide](https://github.com/williancosta18/servicenow-development-guide/)

## Instalação e descoberta

As skills deste repositório ficam em [`.github/skills/`](.github/skills/) e são descobertas pelo GitHub Copilot quando o repositório é aberto em um cliente compatível com Agent Skills. As instruções gerais do framework ficam em [`.github/copilot-instructions.md`](.github/copilot-instructions.md).

```powershell
git clone https://github.com/williancosta18/servicenow-development-guide.git
Set-Location .\servicenow-development-guide
code .
```

Para usar o framework dentro de outro repositório ServiceNow, copie preservando os caminhos:

- `.github/skills/`;
- `.github/copilot-instructions.md`;
- `.skill-bmad/`;
- `projects/_template/`, `projects/README.md` e `projects/active-project.example.md`;
- `scripts/validate-skills.ps1`.

As skills funcionam sem os dados de um cliente específico; o onboarding cria apenas o contexto local do projeto ativo, ignorado pelo Git.

> Abra o repositório no VS Code com GitHub Copilot e suporte a Agent Skills habilitado. Apenas ter a pasta `skills/` na raiz não ativa a descoberta automática do Copilot.

## Estrutura

```
.
├── .github/
│   ├── copilot-instructions.md        ← orientação geral ao Copilot neste repo
│   └── skills/                        ← AS SKILLS (descobertas automaticamente pelo Copilot)
│       ├── servicenow-development-guide/      orquestrador para criar/implementar + handoff
│       ├── servicenow-code-review/            orquestrador para reviews + template
│       ├── servicenow-review-service-portal/  AngularJS 1.x: widget, client, link, server, providers
│       ├── servicenow-service-portal-training/ treinamento de Service Portal (8 dias) em Markdown, por tema
│       ├── servicenow-review-ui-pages/        Jelly, client, processing, ACL
│       ├── servicenow-review-server-side/     todos os cenários server-side + Instance Scan
│       ├── servicenow-api-reference/          catálogo de APIs client/server (release Brazil)
│       └── servicenow-review-project-standards/ carrega o contexto do projeto ativo
├── .skill-bmad/                       ← mini-BMAD: agentes, workflows, templates, fontes, changelog
├── projects/                          ← contextos de projeto (reais = NÃO versionados)
│   ├── _template/                     ← molde para novo projeto
│   └── README.md
├── scripts/validate-skills.ps1        ← validação antes de PR
├── CONTRIBUTING.md
├── README.md
└── .gitignore
```

## Catálogo de skills

| Skill | Função |
|---|---|
| [`servicenow-development-guide`](.github/skills/servicenow-development-guide/SKILL.md) | Orquestra requisitos, reuso, desenho, implementação, validação e handoff. |
| [`servicenow-code-review`](.github/skills/servicenow-code-review/SKILL.md) | Identifica o artefato, roteia especialistas e consolida o relatório de review. |
| [`servicenow-review-service-portal`](.github/skills/servicenow-review-service-portal/SKILL.md) | Revisa widgets, providers, dependencies e integrações AngularJS 1.x. |
| [`servicenow-review-ui-pages`](.github/skills/servicenow-review-ui-pages/SKILL.md) | Revisa UI Pages, Jelly, client/processing scripts e controles de acesso. |
| [`servicenow-review-server-side`](.github/skills/servicenow-review-server-side/SKILL.md) | Revisa Business Rules, Script Includes, integrações, jobs, ACLs e demais componentes server-side. |
| [`servicenow-api-reference`](.github/skills/servicenow-api-reference/SKILL.md) | Confirma APIs, escopo, assinatura e alternativa recomendada. |
| [`servicenow-review-project-standards`](.github/skills/servicenow-review-project-standards/SKILL.md) | Carrega convenções, reuso e decisões do projeto ativo. |
| [`servicenow-service-portal-training`](.github/skills/servicenow-service-portal-training/SKILL.md) | Consulta o treinamento de Service Portal e seus complementos oficiais. |

## Capacidades das skills

### Visão geral: como as skills trabalham juntas

```
Pedido do usuário ("crie esta funcionalidade")
        │
        ▼
servicenow-development-guide (requisitos → reuso → design → implementação → validação)
        │
        ├── servicenow-review-project-standards ─ reuso, naming e decisões do projeto
        ├── especialista de Service Portal / UI Page / server-side ─ padrões da superfície
        ├── servicenow-api-reference ─ confirma API, escopo e alternativa
        └── servicenow-code-review ─ self-review antes da entrega
        │
        ▼
Handoff acionável (artefatos + decisões + testes + rollback)

Pedido do usuário ("revise este código")
        │
        ▼
servicenow-code-review  (orquestrador: identifica o artefato, roteia, padroniza severidade e relatório)
        │
        ├── servicenow-review-service-portal ── widgets / providers / dependências (AngularJS 1.x)
        │         └── servicenow-service-portal-training ─ consulta ao treinamento (conceito e exemplos)
        ├── servicenow-review-ui-pages ──────── UI Pages (Jelly, client, processing)
        ├── servicenow-review-server-side ───── todos os cenários server-side (+ Instance Scan)
        │         └── servicenow-api-reference ─ confirma API, escopo e alternativa moderna
        └── servicenow-review-project-standards ─ aplica o contexto de projects/<slug>/
        │
        ▼
Relatório único (veredito + achados com severidade, regra, fonte e correção sugerida)
```

O Copilot descobre as skills pela `description` de cada `SKILL.md`; por isso basta pedir a implementação ou o review em linguagem natural. As skills usam **progressive disclosure**: o `SKILL.md` é curto e os checklists detalhados ficam em `references/`, carregados só quando necessários. Cada regra tem um **ID** (ex.: `P1`, `CS4`, `U2`) que pode ser citado e ajustado por projeto.

### 1. `servicenow-development-guide` — desenvolvimento guiado

| Capacidade | Detalhe |
|---|---|
| **Brief de requisito** | Normaliza resultado, atores, autorização, dados, volume, release, integração, entrega e qualidade antes do código. |
| **Reuso antes de criar** | Procura capacidade nativa, componente base, registro compartilhado do projeto, extensão/embedding e só então criação nova. |
| **Arquitetura por artefato** | Separa portal/UI, client/controller, server/regras, persistência e integração; encaminha para o especialista correto. |
| **Implementação segura** | Trata ACL, validação, erro, idempotência, limites, logs, payload, compatibilidade e observabilidade durante o design. |
| **Validação e self-review** | Confirma APIs, aplica checklists da superfície e usa o orquestrador de review para classificar riscos antes do handoff. |
| **Handoff** | Registra decisões, artefatos, código/configuração, testes executados ou recomendados, premissas, dependências e rollback. |
| **Progressive disclosure** | Evita carregar todo o corpus; abre só os checklists, tema de treinamento e APIs necessários para a tarefa. |

As skills usam progressive disclosure para evitar carregar todo o corpus em cada solicitação. O modelo abre apenas os `references/` e checklists necessários para a tarefa.

### 2. `servicenow-code-review` — orquestrador

| Capacidade | Detalhe |
|---|---|
| **Roteamento** | Mapeia o artefato/tabela (`sp_widget`, `sp_angular_provider`, `sys_ui_page`, Business Rule, Script Include, Fix Script, Scripted REST, ACL, Transform Map, Catalog, UI Action etc.) para a(s) sub-skill(s) certa(s). Um mesmo review pode acionar várias (ex.: widget que chama um Script Include → portal + server-side + projeto). |
| **Fluxo padrão** | Coleta contexto (escopo global/scoped, release, gatilho, volume, consumidor) → Instance Scan primeiro → checklists → contexto do projeto → classificação → relatório. Declara premissas quando faltar contexto. |
| **Severidade padrão** | 🔴 Blocker (segurança, perda de dados, query sem limite em tabela grande → reprova) · 🟠 Major (anti-pattern de performance/manutenção → corrigir antes do merge) · 🟡 Minor (boas práticas) · 🔵 Info (sugestões e alternativas modernas). |
| **Relatório** | Template com veredito (Aprovado / Aprovado com ressalvas / Reprovado), tabela de achados (local, problema, regra/fonte, correção), código antes/depois, reuso/padrões do projeto, pontos positivos e premissas. |
| **Regras do revisor** | Nunca inventa API (confirma em `servicenow-api-reference`); diferencia global × scoped; a doc oficial da release vence o treinamento; elogia o que está bom. |

### 3. `servicenow-review-server-side` — back-end (Instance Scan como validador primário)

**Cobre todos os cenários server-side**: Business Rules, Script Includes, Script Actions/events, Scheduled Jobs, Flow/Workflow, Scripted REST/SOAP, Processors, UI Actions, UI Page processing, Catalog/Record Producer, ACL, Import Sets/Transform/RTE, parsers/streams/attachments, email/inbound actions, CMDB/Decision Table, JDBC/MID/ECC, Fix/Background Scripts, cross-scope, cache/properties, crypto, deploy, observabilidade e runtime.

| Frente | O que avalia | Checklist |
|---|---|---|
| **Performance / grandes volumes** | GlideRecord em loop (N+1), `getRowCount()` vs `GlideAggregate`/`GlideQuery.count()`, ausência de `setLimit`, filtros não indexados, dot-walk caro, update/delete em massa, paginação em lote, BR síncrona pesada (mover para async/evento/Flow), cache local, `GlideRecord`/`getReference` no cliente (usar `g_scratchpad` ou `GlideAjax` assíncrono) | `P1–P18` |
| **Exceções e contratos de entrada/saída** | Validação de entrada (tipo, nulo, formato de `sys_id`), defaults, retorno consistente, `try/catch` em integrações e `JSON.parse`, `catch` vazio, log com contexto, status code/timeout em REST, `setAbortAction` em before BR, JSDoc (`@param/@returns/@throws`), uso de `var`, igualdade estrita | `E1–E15` + modelos de Script Include e REST |
| **Segurança** | ACL (`GlideRecordSecure`, `canRead/canWrite`, `GlideQuery.withAcls()`), Script Include client-callable, injection em `addEncodedQuery`, `eval`, secrets, `sys_id`/URL hardcoded, saída HTML sem escape, Scripted REST, impersonate, dados sensíveis em log, `setWorkflow(false)`/`autoSysFields(false)` | `S1–S14` |
| **Automação e eventos** | BR before/after/async/display/query, Script Include (class/on-demand/AJAX/mobile/cross-scope), Script Action, job, Flow/Workflow, UI Action, Background Script e Processor | `AE-*` |
| **Artefatos de produto** | Catalog/Record Producer, UI Page processing, mail/notification/inbound email, ACL, CMDB, Decision Table e helpers | `PA-*` |
| **Dados, importação e arquivos** | Import Sets, data sources, Transform/RTE, coalesce/concurrency, parser, streaming, attachment/binário, remote table, bulk | `DI-*` |
| **Integrações e web services** | REST/SOAP, Scripted REST, Table/Batch/Import API, MID/ECC, JDBC, OAuth/JWT/Secrets, webhook, CSRF/SSRF e idempotência | `INT-*` |
| **Operação e observabilidade** | Error mapping, timeout, correlation, retry/rate limit, lease/overlap, health, runbook, replay, retention/privacy e reconciliação | `OPS-*` |
| **Runtime, segurança e delivery** | Scope/RCA, ACL runtime, protected record, cache/domain, KMF, sandbox, JS mode, Fix/Background Script, update set/rollback, ATF e deploy | `RS-*` |
| **Instance Scan** | Explica categorias (upgradability, performance, security, manageability, user experience), tipos de check (Table, Column type, Linter, Script-only) e execução (point/app/update set/suite/full/reactive); orienta tratar findings como validador primário e complementar com revisão manual do que o scan não cobre | `instance-scan-alignment.md` |

Inclui **20 sinais de reprovação rápida** e roteamento obrigatório por superfície. Cada checklist usa regras específicas com severidade, padrão esperado e referências oficiais; não transforma gaps documentais em hard rules sem marcar `A CONFIRMAR` ou `[boas-práticas]`.

### 4. `servicenow-review-service-portal` — front-end Service Portal (AngularJS 1.x)

Base: **treinamento interno** (AngularJS 1.5, Bootstrap 3.3.6 — defasado, usado como critério de design) + **documentação oficial** (que vence em caso de conflito).

| Parte do widget | O que avalia | Checklist |
|---|---|---|
| **Server Script** | Estrutura `if (!input)` / `if (input)`, validação de `input.action`, defaults de options, `data` enxuto (sem GlideRecord/GlideElement), queries com limite, ACL e `$sp.canReadRecord` (evitar em loop), uso correto do `$sp`, i18n via `gs.getMessage`, integrações, lógica reutilizável em Script Include | `SS1–SS14` |
| **Client Script (controller)** | `var c = this` + `controllerAs` (sem `$scope` direto), injeção mínima, custo de `server.get/update/refresh` (preferir `spUtil.update/refresh`), `spModal`/`spUtil` em vez de `alert`, `$location` em vez de `window.location`, `$http` com tratamento de erro, limpeza de timers/listeners, `recordWatch` com parcimônia, debounce, acessibilidade | `CS1–CS14` |
| **Link function** | Todo DOM fica aqui (não no controller), ausência de binding bidirecional (`$apply`/`$timeout`), cleanup em `$destroy`, busca via `element.find`, quando virar diretiva em provider | `LF1–LF7` |
| **HTML template** | One-time binding, `ng-repeat` com `track by` e arrays, `ng-if` × `ng-show`, funções/filtros pesados no digest, XSS (`ng-bind-html` + `$sce`), Bootstrap 3, Font Awesome, aria | `H1–H13` |
| **CSS/SCSS** | Isolamento sob classe raiz, hierarquia de estilos (Bootstrap → Branding → Theme → Page → Container → Widget → Instance), variáveis do portal, `!important`/inline, CSS externo via Style Sheet no Theme | `C1–C6` |
| **i18n** | `${}` no template/client, `gs.getMessage` no server, `sys_ui_message`, formatação por locale | `I1–I4` |
| **Angular Providers** | Tipo correto (service/factory/directive/filter), reuso entre widgets, `requires`, pureza, escopo | `AP1–AP6` |
| **Dependencies** | Mínimo necessário, origem local × URL externa, ordem, nome exato do módulo Angular, "page load", versão/CVE | `D1–D6` |
| **Option Schema / Demo Data / Data table** | Nomes `snake_case`, hint/default/section, parametrização, `sp_instance` × `sp_instance_table` | `O1–O6` |
| **Embedding, eventos, integrações, portal/tema** | Quando usar `<widget>`, `spUtil.get` + `<sp-widget>` ou `$sp.getWidget`; `$broadcast/$emit/$on` com deregistro em `$destroy`; REST no cliente × servidor × híbrido; sufixo/páginas/grid/theme | `providers-options-integration.md` |

Ordem de reuso exigida: **reutilizar widget base → embutir → clonar → criar do zero**. Inclui 12 sinais de reprovação rápida e orientação de uso do **Performance Analyzer** do portal.

### 5. `servicenow-review-ui-pages` — UI Pages

Baseada em `r_UIPages.md` (release Brazil) e nas boas práticas de client script.

| Capacidade | Detalhe |
|---|---|
| **Segurança** | ACL `ui_page`/`read` por role; `GlideRecordSecure` no HTML e no Processing Script; critérios de **página de alto risco** (sem ACL, pública em `sys_public`, GlideRecord no lugar de GlideRecordSecure); parâmetros `sysparm_*` validados; **nunca** passar client script por URL; variável reservada `sys_id`; escape de saída (XSS) |
| **Qualidade** | Jelly sem lógica pesada, client script em funções com GlideAjax assíncrono, Processing Script com validação de entrada e `try/catch`, limitações em escopo (`GlideSession...getStack`), custom processors **deprecated** → Scripted REST |
| **Manutenção** | Reuso via UI Macro/Script Include, i18n, acessibilidade, avaliação de alternativa moderna (widget/UI Builder) |
| **Checklist + exemplo seguro** | `U1–U16` e exemplo Jelly com `GlideRecordSecure`, `setLimit` e validação de `sys_id` |

### 6. `servicenow-api-reference` — catálogo de APIs (consulta)

| Capacidade | Detalhe |
|---|---|
| **Lookup rápido** | Tabela "necessidade → use / evite" (ex.: contar → `GlideAggregate`; ACL → `GlideRecordSecure`; log → `gs.info/warn/error`; HTTP → `RESTMessageV2`). |
| **Núcleo server-side** | Métodos mais usados de GlideRecord, GlideRecordSecure, GlideAggregate, GlideQuery (+ Stream/Optional), GlideSystem, GlideUser, GlideSession, GlideDate/DateTime/Time/Duration/Schedule, GlideElement, integração (REST/SOAP/JWT/OAuth), utilitários, catálogo e Script Include. |
| **Catálogo completo** | 448 entradas geradas da listagem oficial da release **Brazil**, com escopo (Scoped/Global/Both) inferido do nome do arquivo e link para a doc. |
| **Client e Service Portal** | `g_form`, `g_user`, `GlideAjax`, `g_scratchpad`, `GlideModal`, `spUtil`, `spModal`, `spAriaUtil`, `$sp`, APIs mobile/workspace, com observações de review. |
| **Como consultar a doc** | Passo a passo do ServiceNowDocs (`llms.txt`, padrão de URL, convenção de nomes de arquivo). |

> A lista curada de métodos veio de conhecimento próprio e **deve ser confirmada** na doc da release do projeto; o escopo do catálogo é inferido e também precisa de confirmação.

### 7. `servicenow-service-portal-training` — treinamento de Service Portal em Markdown (consulta)

| Capacidade | Detalhe |
|---|---|
| **Conteúdo** | Os 36 temas do treinamento de 8 dias (+ sumário) transcritos fielmente, com código reconstruído das capturas e telas descritas em `> 📷`. **Cada tema ganhou a seção "Atualização oficial e complementos"** (revisão 2026-12-16, release Brazil, fontes citadas com `last_updated`): ✅ confirmado, ⚠️ divergências/erros do treinamento, ➕ complementos ServiceNow e AngularJS 1.x, 🔎 impacto no review. |
| **Guias consolidados** | `d9-01-angularjs-complementos.md` (fundamentos de AngularJS 1.x que o material não traz + 35 anti-padrões `NG*`) e `d9-02-boas-praticas-e-novidades-oficiais.md` (posicionamento SP × alternativas, API de widget atual, segurança Public/user criteria, performance, theming, upgrade, propriedades + 38 regras `SPX*`). |
| **Consulta** | `SKILL.md` com mapa pergunta → arquivo, `00-table-of-contents.md` com o sumário original e tabela de ligação com os checklists de review (`SS`, `CS`, `LF`, `H`, `C`, `I`, `AP`, `D`, `O`). |
| **Para code review** | Cada arquivo termina com "Pontos-chave para code review (pt-BR)" derivados só do conteúdo do slide. |
| **Fidelidade** | Trechos ilegíveis marcados `[ilegível]`; erros presentes nos slides foram mantidos e sinalizados em nota. Material **defasado** (AngularJS 1.5): a doc oficial vence. |

### 8. `servicenow-review-project-standards` — contexto do projeto (skill viva)

| Capacidade | Detalhe |
|---|---|
| **Resolve o projeto ativo** | Lê `projects/active-project.md` → `projects/<slug>/`; se não houver, propõe o onboarding; avisa quando só regras genéricas estão sendo aplicadas. |
| **Aplica o contexto em ordem** | Perfil → overrides de regras → registro de reuso → nomenclatura → padrões → decisões → histórico. |
| **Reuso de código compartilhado** | Durante desenvolvimento, orienta o reuso antes de criar; durante review, aponta duplicação (Minor; Major se crítica). |
| **Overrides** | Ajusta, desativa ou adiciona regras (`PRJ-*`) por projeto; segurança (Blocker) só é rebaixada com decisão registrada. |
| **Aprende com o uso** | A cada desenvolvimento ou review, registra utilitários, convenções, decisões, anti-padrões recorrentes e checks de scan. Itens `A CONFIRMAR` não são regra. |
| **Onboarding** | Questionário guiado (plataforma, entrega, qualidade, reuso, convenções, histórico). |

### 9. Mini-BMAD (`.skill-bmad/`)

| Componente | Função |
|---|---|
| **Agentes** | Analyst (requisitos e fontes), Skill Architect (desenho das skills), Reviewer (executa reviews), Validator (qualidade das skills). |
| **Workflows** | `create-skill-suite`, `update-from-docs` (nova release do ServiceNow), `onboard-project`, `review-code`, `capture-project-knowledge`. |
| **Templates** | `SKILL.md`, checklist, relatório de review, handoff de desenvolvimento e entrada de conhecimento do projeto. |
| **Fontes** | `sources/registry.md` com URLs oficiais, release e data de consulta. |
| **Reuso em outro domínio** | Copiar `.skill-bmad/`, ajustar `config.md` e fontes, e rodar `create-skill-suite` para criar outra suíte (ex.: Flow Designer, ITSM). |

### Exemplos de uso

| Você diz | O que acontece |
|---|---|
| "Crie um widget para consultar incidentes" | Guia de desenvolvimento → brief, reuso do projeto, desenho das 6 partes, API/ACL/performance e self-review. |
| "Implemente uma integração REST assíncrona com retry" | Guia de desenvolvimento → server-side + operações/integração + contrato, idempotência, testes e rollback. |
| "Faça code review deste Business Rule" + código | Orquestrador → server-side (`P/E/S` + regras de BR) → contexto do projeto → relatório com severidades. |
| "Revise este widget" + HTML/Client/Link/Server | Orquestrador → service-portal (`SS/CS/LF/H/C/I`) e, se chamar Script Include, também server-side. |
| "Revise esta UI Page" | Orquestrador → ui-pages (`U1–U16`), com foco em ACL e `GlideRecordSecure`. |
| "Existe `GlideRecordSecure` em scoped? Qual a alternativa a `getRowCount`?" | api-reference → escopo, método e alternativa, com link da doc. |
| "O que o treinamento diz sobre link function / `$broadcast` / embedding?" | service-portal-training → abre só o arquivo do tema e resume com os pontos-chave. |
| "Tem findings do Instance Scan neste update set" | Findings tratados primeiro, depois revisão manual do que o scan não cobre. |
| "Esse código já existe no projeto?" | project-standards → consulta o registro de código compartilhado do projeto ativo. |
| "Registre no padrão do projeto: usamos o Script Include X para log" | `capture-project-knowledge` grava em `projects/<slug>/` com status `A CONFIRMAR`. |

### Limites e premissas

- Não executa o Instance Scan nem acessa a instância: trabalha sobre o código/findings fornecidos.
- Não substitui testes (ATF), análise funcional nem aprovação humana; é um apoio ao revisor.
- A release de referência é **Brazil**; para outra release, rode `update-from-docs`.
- Itens marcados `A CONFIRMAR` (nomes de checks, assinaturas, convenções do projeto) ainda precisam de validação.
- Contexto de cliente nunca deve ir para o repositório do framework.

## Início rápido (consultor novo)

1. Clone este repositório conforme a seção **Instalação e descoberta** e abra-o no VS Code com GitHub Copilot.
2. **Onboarding do seu projeto**: *"Siga `.skill-bmad/workflows/onboard-project.md` para o projeto <nome>"*. Isso cria `projects/<slug>/` (privado, ignorado pelo Git) e `projects/active-project.md`.
3. **Desenvolver**: descreva o requisito e peça *"crie/implemente"* — `servicenow-development-guide` pesquisa reuso, roteia a implementação e produz o handoff.
4. **Revisar código**: cole o código e peça *"faça code review"* — a skill `servicenow-code-review` roteia para o especialista certo e usa o contexto do projeto ativo.
5. Registre descobertas do projeto: *"registre no padrão do projeto: ..."* (workflow `capture-project-knowledge`).
6. Valide o framework antes de contribuir: `pwsh ./scripts/validate-skills.ps1`.

## Princípios
- **Instance Scan** é o validador primário no back-end; a doc oficial da release alvo vence qualquer regra aqui.
- Treinamento interno de Service Portal (AngularJS 1.5) é apoio de design e pode estar defasado.
- **Confidencialidade:** nada de cliente entra no repositório do framework. Veja [`projects/README.md`](projects/README.md).

## Fontes
Ver [`.skill-bmad/sources/registry.md`](.skill-bmad/sources/registry.md) (ServiceNowDocs oficial, branch por release).

## Manutenção e contribuição
Veja [`CONTRIBUTING.md`](CONTRIBUTING.md), [`.skill-bmad/CHANGELOG.md`](.skill-bmad/CHANGELOG.md) e [`.skill-bmad/config.md`](.skill-bmad/config.md). Antes de publicar uma alteração, execute:

```powershell
pwsh .\scripts\validate-skills.ps1
```
