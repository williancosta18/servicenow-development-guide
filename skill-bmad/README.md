# .skill-bmad — mini BMAD para suítes de Skills

Framework leve (inspirado no BMAD: **agentes + workflows + templates + fontes**) para criar, evoluir e validar suítes de Skills do Copilot de forma repetível. Hoje aplicado à suíte **ServiceNow Code Review**; reutilizável para qualquer outro domínio (trocando fontes e checklists).

## Estrutura

```
.skill-bmad/
├── README.md                 ← este guia
├── config.md                 ← parâmetros da suíte atual (domínio, release, idioma, destino)
├── CHANGELOG.md              ← histórico de evolução
├── agents/                   ← personas (papéis que o Copilot assume)
│   ├── analyst.md            ← levanta requisitos e fontes
│   ├── skill-architect.md    ← desenha/estrutura as skills
│   ├── reviewer.md           ← executa code review usando as skills
│   └── validator.md          ← valida qualidade das skills
├── workflows/                ← passo a passo reutilizável
│   ├── create-skill-suite.md
│   ├── update-from-docs.md
│   ├── onboard-project.md          ← NOVO: contexto de um projeto novo
│   ├── review-code.md
│   └── capture-project-knowledge.md
├── templates/                ← moldes
│   ├── SKILL.template.md
│   ├── checklist.template.md
│   ├── review-report.template.md
│   └── project-knowledge-entry.template.md
└── sources/registry.md       ← fontes oficiais, versão e data de consulta

projects/                     ← contextos de projeto (FORA do framework; reais não são versionados)
└── _template/                ← molde: perfil, registro de reuso, nomes, padrões, overrides, decisões, histórico

.github/skills/               ← as skills (o "produto")
├── servicenow-code-review/            (orquestrador + template de relatório)
├── servicenow-review-service-portal/  (AngularJS 1.x: widget, client, link, server, providers...)
├── servicenow-review-ui-pages/        (Jelly, client, processing, ACL)
├── servicenow-review-server-side/     (BR, SI, Fix Script, REST, ACL... + Instance Scan)
├── servicenow-api-reference/          (catálogo de APIs client/server)
└── servicenow-review-project-standards/ (carrega o contexto de projects/<slug>/)
```

## Como usar (no chat do Copilot)

| Quero... | Diga |
|---|---|
| Revisar código | "Faça code review deste Business Rule" / cole o código — a skill `servicenow-code-review` roteia |
| Revisar um widget | "Revise este widget" + cole HTML/Client/Server/Link |
| Confirmar uma API | "Essa API existe em scoped? `GlideRecordSecure`" |
| Começar em um projeto novo | "Siga `.skill-bmad/workflows/onboard-project.md` para o projeto <nome>" |
| Registrar descoberta do projeto | "Registre no padrão do projeto: usamos o Script Include X para log" (workflow `capture-project-knowledge`) |
| Atualizar para nova release | "Atualize as skills com a doc da release <nome>" (workflow `update-from-docs`) |
| Criar outra suíte (ex.: Flow Designer, ITSM) | "Siga `.skill-bmad/workflows/create-skill-suite.md` para <domínio>" |

## Princípios
1. **Orquestrador + especialistas**: 1 skill porta de entrada, N skills focadas; SKILL.md curto, detalhes em `references/` (progressive disclosure).
2. **Fonte oficial vence**: sempre registrar fonte/versão em `sources/registry.md`; material interno (treinamento) é apoio e pode estar defasado.
3. **Separação framework × projeto**: o framework é compartilhável; contexto de cliente vive em `projects/<slug>/` e não é versionado por padrão.
4. **Validável**: toda mudança passa pelo agente `validator` e por `scripts/validate-skills.ps1`.

## Reuso em outro domínio
Copie `.skill-bmad/`, edite `config.md` e `sources/registry.md`, e rode `workflows/create-skill-suite.md`.
