# Alinhamento com Instance Scan (validador primário)

## O que é
Instance Scan analisa a instância (somente registros **customizados**; o *point scan* analisa todos) com **checks** agrupados em categorias: **upgradability, performance, security, manageability, user experience**. Resultados viram **findings**.

Tipos de check (doc oficial): **Table check**, **Column type check**, **Linter check** (AST: `engine.rootNode.visit(...)`, `engine.finding.incrementWithNode(node)`), **Script-only check** (`engine.finding.setCurrentSource(gr)` + `increment()` — Findings API, namespace `sn_instance_scan`).

Tipos de execução: *point scan* (um registro), *app scan*, *update set scan*, *suite scan*, *full scan*, agendado e *reactive scan*.

## Como usar neste review
1. Execute/solicite o scan do **app** ou **update set** em revisão e exporte os findings (confirme os nomes das tabelas de check/finding na sua instância).
2. Para cada finding: registre no relatório como `Instance Scan: <nome do check>` e herde a severidade (security/performance tendem a Blocker/Major).
3. Revise manualmente o que o scan **não cobre**: lógica de negócio, contratos, reuso, padrões do projeto.
4. Sem scan disponível: use `performance-and-queries.md`, `error-handling-and-contracts.md` e `security.md` — cobrem os mesmos temas.
5. Check customizado do projeto? Registre em `projects/<slug>/project-patterns.md` e o mapeamento de severidade em `review-rules-overrides.md`.

## Temas típicos cobertos pelos checks (confirmar nome exato na instância)
- GlideRecord/queries em loop; sem `setLimit`; `getRowCount` para contagem.
- `current.update()` em Business Rule.
- sys_ids hardcoded; `gs.print`/`gs.log` em vez de `gs.info/warn/error`.
- Client Script: `GlideRecord`/DOM/`getReference`; script global; sem função.
- APIs deprecadas; acesso sem ACL; UI Page com GlideRecord sem `GlideRecordSecure` / sem ACL.
- Manageability: descrição ausente, nomenclatura, registros duplicados/inativos, customização de registro OOB.

## Fontes (ServiceNowDocs, branch brazil — `markdown/...`)
- `platform-administration/instance-scan/hs-intro-scans.md`, `hs-execute-*.md`, `hs-findings.md`
- `platform-administration/instance-scan/hs-linter-check-scripts.md`
- `api-reference/server-api-reference/FindingsAPI.md`
- `platform-administration/instance-scan/hs-sys-properties.md`
- SDK: https://servicenow.github.io/sdk/guides/instance-scan-guide
