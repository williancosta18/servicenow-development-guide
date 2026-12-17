# Workflow: Onboarding de um novo projeto

Quando: início em um projeto/cliente novo, ou ao revisar código de um projeto ainda sem contexto.

1. Perguntar o nome e definir o **slug** (minúsculas-hífen, sem nome sensível do cliente se a política exigir).
2. Copiar `projects/_template/` para `projects/<slug>/`.
3. Criar `projects/active-project.md` a partir de `projects/active-project.example.md` (ignorado pelo Git).
4. Conduzir o questionário em `.github/skills/servicenow-review-project-standards/references/onboarding-questionnaire.md`; gravar respostas nos arquivos indicados com status `A CONFIRMAR`.
5. Rodar (ou solicitar) o **Instance Scan** do app e preencher `review-rules-overrides.md` (mapeamento de checks) e `project-patterns.md`.
6. Inventariar código compartilhado existente (Script Includes, widgets, providers) → `shared-code-registry.md`.
7. Listar lacunas em `project-profile.md › Perguntas em aberto`.
8. Confirmar com o usuário: não registrar segredos/dados pessoais; pessoas como papéis.
9. Registrar no `.skill-bmad/CHANGELOG.md` **apenas se o framework mudou** (contexto de projeto não entra no changelog do framework).
