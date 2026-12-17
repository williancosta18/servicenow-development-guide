---
name: servicenow-api-reference
description: Catálogo de consulta das APIs ServiceNow (server-side global/scoped e client-side/Service Portal) - GlideRecord, GlideRecordSecure, GlideAggregate, GlideQuery, GlideSystem, GlideUser, GlideSession, GlideDate, GlideDateTime, GlideDuration, GlideElement, GlideAjax, GlideForm, spUtil, RESTMessageV2 e demais. Use ao desenvolver ou revisar para confirmar existência, escopo (global/scoped), método correto, alternativa não deprecada e link da documentação oficial.
---

# ServiceNow API Reference (lookup para desenvolvimento e reviews)

Esta skill é um **índice de consulta**, não a doc completa. Fluxo ao desenvolver ou revisar:

1. Achei uma API no código → procure em [references/server-apis-core.md](./references/server-apis-core.md) (núcleo) ou [references/server-apis-catalog.md](./references/server-apis-catalog.md) (catálogo completo) ou [references/client-apis.md](./references/client-apis.md).
2. Confirme **escopo** (Global / Scoped / Both) e método.
3. Abra a doc oficial (links em [references/how-to-lookup.md](./references/how-to-lookup.md)) para **assinatura exata, parâmetros e deprecated** na release alvo.
4. Se a API não existir no escopo do script → achado 🟠 Major.

## Regras rápidas de escolha

| Necessidade | Use | Evite |
|---|---|---|
| Ler/gravar registros | `GlideRecord` (scoped: `GlideRecord`; global: `GlideRecord`) ou `GlideQuery` | `GlideRecord` no cliente |
| Respeitar ACL do usuário | `GlideRecordSecure` / `canRead()` / `GlideQuery.withAcls()` | `GlideRecord` em saída para usuário final |
| Contar/somar/agrupar | `GlideAggregate` / `GlideQuery.aggregate()/count()` | `getRowCount()` |
| Um registro | `get()` / `GlideQuery.selectOne()/get()` | `query()+next()` sem limit |
| Log | `gs.info/warn/error/debug` | `gs.print`/`gs.log` (legado) |
| Data/hora | `GlideDateTime`, `GlideDate`, `GlideTime`, `GlideDuration` | `new Date()` p/ regra de negócio com fuso |
| Config | `gs.getProperty()` | constantes hardcoded |
| HTTP saída | `sn_ws.RESTMessageV2` / `SOAPMessageV2` | `GlideHTTPRequest` (legado) |
| Cliente→servidor | `GlideAjax` assíncrono (`getXML`), `g_scratchpad` | `GlideRecord`/`getReference` síncronos, `getXMLWait` |

## Atualização

Fonte: ServiceNowDocs `markdown/api-reference/server-api-reference/` (branch `brazil`; ~450 arquivos). Ao subir de release, rode o workflow `update-from-docs` do `.skill-bmad`.
