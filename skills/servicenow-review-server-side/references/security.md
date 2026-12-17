# Segurança (server-side)

| # | Verificar | Esperado |
|---|---|---|
| S1 | ACL em dados do usuário | `GlideRecordSecure`, `gr.canRead()/canWrite()/canCreate()/canDelete()` ou `GlideQuery.withAcls()` quando o resultado vai ao usuário (portal, UI Page, REST) |
| S2 | Script Include client-callable | `Client callable` só se necessário; validar parâmetros (`this.getParameter`); checar papel/ACL; expor o mínimo |
| S3 | Injection em query | Não concatenar input em `addEncodedQuery`; usar `addQuery(campo, op, valor)` e validar |
| S4 | `eval`, `GlideEvaluator.evaluateString`, `new Function` | Proibido com input externo |
| S5 | Secrets | Nunca em código; usar Connection & Credential Aliases, propriedade tipo password2 ou API `Secrets`/credential providers |
| S6 | `sys_id`/URLs/usuários hardcoded | System Property (`gs.getProperty`) ou registro de configuração |
| S7 | `gs.hasRole` como único controle | Preferir ACL; `hasRole` só complementar |
| S8 | Impersonate | `GlideImpersonate`/`impersonate` exige justificativa e revisão extra |
| S9 | Saída HTML | Escapar (`GlideStringUtil.escapeHTML`) dados do usuário antes de montar HTML |
| S10 | Scripted REST | Validar entrada, status HTTP corretos, autenticação/ACL, não vazar stack trace |
| S11 | Escopo | `Accessible from`/`Runs as` corretos; evitar cross-scope desnecessário |
| S12 | Dados sensíveis em log | Não logar PII/tokens/payload completo |
| S13 | Tabelas sensíveis | Cuidado com `sys_user`, `sys_user_has_role`, `sys_properties`, `sys_audit`, `syslog` |
| S14 | `setWorkflow(false)`/`autoSysFields(false)` | Evitam BR/auditoria — só com justificativa |
