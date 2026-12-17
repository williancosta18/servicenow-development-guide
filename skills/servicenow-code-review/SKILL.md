---
name: servicenow-code-review
description: Orquestrador de Code Review ServiceNow. Use quando o usuário pedir revisão/review/avaliação de código ServiceNow (Service Portal widget, UI Page, Business Rule, Script Include, Fix Script, Catalog Client Script, Scripted REST, Scheduled Job, ACL, update set, PR). Detecta o tipo de artefato, escolhe a sub-skill especialista correta, aplica severidade padrão e gera relatório único.
---

# ServiceNow Code Review (orquestrador)

Ponto de entrada de toda revisão de código ServiceNow. Esta skill **não contém checklists detalhados**: ela roteia para a sub-skill certa, padroniza severidade e relatório.

## 1. Roteamento (passo obrigatório)

Identifique o(s) artefato(s) e carregue **somente** as skills necessárias:

| Artefato / tabela | Sub-skill |
|---|---|
| Widget (`sp_widget`): HTML template, CSS, Client Script, Link, Server Script, Option Schema, Demo Data | `servicenow-review-service-portal` |
| Angular Provider (`sp_angular_provider`), Dependency (`sp_dependency`), Theme/Page/Portal (`sp_*`) | `servicenow-review-service-portal` |
| UI Page (`sys_ui_page`), UI Macro/Jelly, Processing Script | `servicenow-review-ui-pages` |
| Business Rule, Script Include, Fix Script, Scheduled Script Execution, Scripted REST, ACL script, Transform Map script, Flow/Action script step, Mail script, UI Action (server), Catalog server scripts | `servicenow-review-server-side` |
| Client Script / Catalog Client Script / UI Script / UI Action (client) | `servicenow-review-server-side` (ver `references/script-types.md`) + `servicenow-review-service-portal` se rodar no portal |
| Padrões do projeto, reuso de código compartilhado, nomenclatura, escopo | `servicenow-review-project-standards` |
| Dúvida sobre método/API/assinatura | `servicenow-api-reference` |
| Dúvida conceitual de Service Portal / "o que o treinamento diz sobre X" | `servicenow-service-portal-training` |

Um mesmo review pode acionar várias (ex.: widget que chama Script Include → portal + server-side + project-standards).

## 2. Fluxo do review

1. **Coletar contexto**: escopo (global/scoped), release alvo, tabela/gatilho, volume esperado de dados, quem consome. Se faltar, assuma e declare a premissa.
2. **Instance Scan primeiro**: se houver resultado de scan/findings, trate-os como validador primário (`servicenow-review-server-side/references/instance-scan-alignment.md`).
3. **Aplicar checklist** da sub-skill (apenas o que for relevante ao artefato).
4. **Carregar o projeto ativo** (`projects/active-project.md` → `projects/<slug>/`): reuso de código compartilhado, convenções e regras ajustadas (`servicenow-review-project-standards`). Sem projeto ativo, avisar e seguir só com regras genéricas.
5. **Classificar** cada achado com a severidade abaixo.
6. **Emitir relatório** usando [templates/review-report.md](./templates/review-report.md).

## 3. Severidade padrão

| Nível | Critério | Ação |
|---|---|---|
| 🔴 **Blocker** | Falha de segurança (ACL bypass, injection, secret hardcoded), perda/corrupção de dados, loop infinito, query sem limite em tabela grande, quebra de upgrade | Reprovar |
| 🟠 **Major** | Anti-pattern com impacto de performance/manutenção (GlideRecord em loop, `current.update()` em before BR, sem try/catch em integração, sys_id hardcoded) | Corrigir antes do merge |
| 🟡 **Minor** | Boas práticas, legibilidade, nomenclatura, comentários, duplicação evitável | Corrigir ou justificar |
| 🔵 **Info** | Sugestão, alternativa moderna (ex.: GlideQuery), oportunidade de reuso | Opcional |

## 4. Regras do revisor

- Cite sempre **registro + trecho + motivo + correção sugerida (código)**.
- Não invente API: confirme em `servicenow-api-reference` e na doc oficial da release alvo.
- Diferencie **escopo global vs. scoped** (algumas APIs não existem em scoped).
- Inclua "Pontos positivos" — review é para melhorar o time.
- O treinamento de Service Portal é **antigo (AngularJS 1.5)**; em conflito, a documentação oficial vence.
- Padrão novo/reutilizável **do projeto** → registre em `projects/<slug>/` (workflow `capture-project-knowledge`). Melhoria **genérica** → proponha no framework (`CONTRIBUTING.md`).
- Nunca copie dados de um projeto para outro nem para o framework versionado.

## 5. Fontes

Registro completo em `.skill-bmad/sources/registry.md`. Fonte primária: https://github.com/ServiceNow/ServiceNowDocs (branch `brazil`, via `llms.txt`) e https://www.servicenow.com/docs.
