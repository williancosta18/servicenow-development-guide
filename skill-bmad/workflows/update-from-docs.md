# Workflow: Atualizar skills a partir da documentação oficial

Quando: nova release, nova regra de Instance Scan, API deprecada, divergência encontrada em review.

1. Ler `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/<branch>/llms.txt` e confirmar a **branch mais recente**.
2. Para releases novas, ler `markdown/delta-<antiga>-<nova>/*` (release notes) — procurar Instance Scan, APIs, Service Portal, scripting.
3. Reexecutar a listagem de `markdown/api-reference/server-api-reference/` e regenerar `servicenow-api-reference/references/server-apis-catalog.md`.
4. Reler: `r_UIPages.md`, `client-script-best-practices.md`, `server-side-scripting-overview.md`, `platform-user-interface/service-portal/*`, `platform-administration/instance-scan/*`.
5. Ajustar checklists afetados; marcar regras novas/alteradas com a release.
6. Atualizar `sources/registry.md` (data/branch) e `CHANGELOG.md`.
7. Rodar `agents/validator.md`.
