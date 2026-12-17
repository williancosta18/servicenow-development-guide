# Workflow: Executar um code review

1. Receber artefato(s) (código, widget, update set, PR). Identificar tipo e tabela.
2. Ativar `servicenow-code-review` → rotear para a(s) sub-skill(s).
3. Coletar contexto: escopo, release, gatilho, volume, consumidor. Declarar premissas.
4. Se houver Instance Scan: listar findings primeiro.
5. Aplicar checklists (IDs) da(s) skill(s); confirmar APIs em `servicenow-api-reference`.
6. Carregar o projeto ativo (`projects/active-project.md`) e verificar reuso/padrões/overrides via `servicenow-review-project-standards`. Sem projeto → `onboard-project.md`.
7. Classificar severidades e escrever relatório com o template de `servicenow-code-review/templates/review-report.md`; salvar (opcional) em `projects/<slug>/reviews/AAAA-MM-DD-<artefato>.md` (não versionado).
8. Se descobriu padrão/utilitário do projeto → `workflows/capture-project-knowledge.md`.
9. Se uma regra das skills estava errada/incompleta → corrigir a skill e registrar no `CHANGELOG.md`.
