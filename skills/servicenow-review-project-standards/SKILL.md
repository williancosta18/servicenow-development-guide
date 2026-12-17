---
name: servicenow-review-project-standards
description: Carrega o contexto do projeto ativo (projects/<slug>/) durante um code review ou novo desenvolvimento ServiceNow - perfil, nomenclatura, padrões, regras ajustadas, código compartilhado reutilizável e histórico. Use para planejar reuso antes de criar, verificar Script Includes/widgets/providers do projeto, aplicar convenções, fazer onboarding de projeto ou registrar descobertas.
---

# ServiceNow — Padrões do Projeto (skill viva, multi-projeto)

O **framework é genérico**; o **conhecimento do projeto fica em `projects/<slug>/`** (fora desta skill, não versionado por padrão — confidencial). Esta skill diz *como localizar, aplicar e alimentar* esse contexto.

## 1. Resolver o projeto ativo (sempre primeiro)

1. Ler `projects/active-project.md` → pegar `slug`.
2. Se não existir: perguntar ao usuário qual projeto; se for novo, executar o onboarding (`.skill-bmad/workflows/onboard-project.md`) e criar `projects/<slug>/` a partir de `projects/_template/`.
3. Se `projects/<slug>/` estiver vazio/`A CONFIRMAR`, **avisar** que o review está usando só regras genéricas e quais lacunas existem.

## 2. Aplicar em desenvolvimento e review (ordem)

| Passo | Arquivo em `projects/<slug>/` | O que fazer |
|---|---|---|
| 1 | `project-profile.md` | Escopo, release, volumes, Instance Scan exigido, DoD |
| 2 | `review-rules-overrides.md` | Aplicar regras ajustadas/desativadas/`PRJ-*` por cima das skills |
| 3 | `shared-code-registry.md` | **Reuso antes de criar**: existe utilitário/widget/provider equivalente? Duplicação → 🔵 no design, 🟡 no review (🟠 se regra de negócio crítica) |
| 4 | `naming-conventions.md` | Nomes de registros, propriedades, eventos, classes |
| 5 | `project-patterns.md` | Padrões, anti-padrões e checks customizados |
| 6 | `decisions-log.md` | Antes de contestar algo "estranho": pode ser decisão registrada |
| 7 | `review-history.md` | Achados recorrentes → reforçar orientação |

Itens `A CONFIRMAR` **não são regra**: cite como sugestão (🔵 Info) e pergunte.

## 3. Alimentar o contexto (a cada desenvolvimento ou review)

Ao descobrir utilitário reutilizável, convenção, decisão, anti-padrão recorrente ou check de scan → registrar via `.skill-bmad/workflows/capture-project-knowledge.md` usando `.skill-bmad/templates/project-knowledge-entry.template.md`. Ao fim do trabalho, registre aprendizados relevantes em `review-history.md`.

## 4. Regras

- **Precedência:** segurança (Blocker) > `review-rules-overrides.md` > checklists genéricas > treinamento interno; doc oficial da release vence o treinamento.
- Sem segredos, dados pessoais, sys_ids/URLs sensíveis; pessoas só como **papéis**.
- Obsoleto → `Deprecated` + substituto (não apagar).
- Não copie contexto de um projeto para outro: cada projeto isola o seu.

## 5. Onboarding rápido

Perguntas-guia em [references/onboarding-questionnaire.md](./references/onboarding-questionnaire.md).
