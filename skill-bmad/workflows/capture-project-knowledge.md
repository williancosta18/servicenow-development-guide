# Workflow: Capturar conhecimento do projeto

Quando: durante reviews, onboarding, conversas com o time.

1. Resolver o projeto ativo (`projects/active-project.md`). Sem projeto ativo → `onboard-project.md`.
2. Identificar o item (utilitário reutilizável, convenção, decisão, anti-padrão, check customizado, regra ajustada).
3. Preencher `templates/project-knowledge-entry.template.md`.
4. Gravar em `projects/<slug>/`:
   - código reutilizável → `shared-code-registry.md`
   - nomes → `naming-conventions.md`
   - padrões/anti-padrões/checks/ambientes → `project-patterns.md`
   - ajuste de regra do framework → `review-rules-overrides.md`
   - decisões → `decisions-log.md`
   - perfil/ambiente/escopo → `project-profile.md`
   - resultado de review/achado recorrente → `review-history.md`
5. Status inicial `A CONFIRMAR`; `Confirmado` após validação com dono/time.
6. Sem segredos, dados pessoais ou sys_ids sensíveis; pessoas como papéis.
7. Se o aprendizado for **genérico** (vale para qualquer projeto), proponha melhoria nas skills do framework (ver `CONTRIBUTING.md`) em vez de gravar no projeto.
