# Performance e consultas (grandes volumes)

Fontes: docs de GlideRecord, GlideAggregate, GlideQuery, Business Rules (release Brazil) e Instance Scan (categoria *performance*). Confirme assinaturas em `servicenow-api-reference`.

## Checklist

| # | Verificar | Errado | Correto |
|---|---|---|---|
| P1 | Query em loop (N+1) | `while(a.next()){ var b=new GlideRecord('x'); b.get(a.ref); }` | Uma query com `addQuery('f','IN',ids)` / dot-walk / carregar em mapa antes do loop |
| P2 | Contar registros | `gr.query(); gr.getRowCount();` | `GlideAggregate` com `addAggregate('COUNT')` + `getAggregate('COUNT')` ou `new GlideQuery(t).where(..).count()` |
| P3 | Só o primeiro registro | `gr.query(); gr.next();` | `gr.setLimit(1)` ou `gr.get(sys_id)` / `GlideQuery.selectOne()` |
| P4 | Sem limite em tabela grande | `query()` sem `setLimit` | `setLimit(n)` + paginação com `chooseWindow(first,last)` / lotes |
| P5 | Filtro não indexado | `CONTAINS`/`LIKE '%x'`, `!=` amplo | Filtrar por campo indexado/ref/sys_id/estado |
| P6 | Dot-walk caro em query | `addQuery('caller_id.department.manager.name', ..)` | Resolver o id antes e filtrar por referência direta |
| P7 | Ler campo | `gr.field` (GlideElement) em comparação/concat | `gr.getValue('field')` / `getDisplayValue()` |
| P8 | Agregações | somar em JS iterando | `GlideAggregate` (`SUM`, `AVG`, `MIN`, `MAX`, `groupBy`) / `GlideQuery.aggregate()` |
| P9 | Update/delete em massa | loop com `update()` | `updateMultiple()` / `deleteMultiple()` quando não precisar de BR; senão lote + `setLimit` |
| P10 | `setWorkflow(false)`/`autoSysFields(false)` | sem comentário | Só em migração/Fix Script, justificado, escopo mínimo |
| P11 | Lógica pesada em before BR | cálculo/integração síncrona | `async` BR, evento + Script Action, ou Flow |
| P12 | Condição da BR | BR sem filtro, `if` dentro do script | Usar `Condition`/Filter Conditions e `When` corretos; `current.<field>.changes()` |
| P13 | Business Rule `display` | cálculo pesado | Apenas dados leves para `g_scratchpad` |
| P14 | Scheduled Job | processa tudo de uma vez | Lote, `setLimit`, checkpoint, evitar sobreposição |
| P15 | Cache | mesma consulta repetida | Variável/mapa local; cache de plataforma quando cabível |
| P16 | Logs | `gs.info` dentro de loop grande | Log agregado (contagem, amostra) |
| P17 | Queries sequenciais dependentes | várias queries encadeadas | `addJoinQuery`/subquery por `IN`/GlideQuery |
| P18 | `GlideRecord`/`g_form.getReference` no cliente | síncrono, traz todos os campos | `g_scratchpad` (display BR) ou `GlideAjax` **assíncrono** (`getXML`) |

## Padrões recomendados

```javascript
/**
 * Conta incidentes ativos por prioridade.
 * @returns {Object} mapa { prioridade: total }
 */
function countActiveByPriority() {
    var result = {};
    var agg = new GlideAggregate('incident');
    agg.addActiveQuery();
    agg.addAggregate('COUNT');
    agg.groupBy('priority');
    agg.query();
    while (agg.next()) {
        result[agg.getValue('priority')] = parseInt(agg.getAggregate('COUNT'), 10);
    }
    return result;
}
```

```javascript
// Lote paginado (evita carregar tudo em memória)
var BATCH = 1000, offset = 0, processed;
do {
    processed = 0;
    var gr = new GlideRecord('incident');
    gr.addEncodedQuery('active=true');
    gr.orderBy('sys_id');
    gr.chooseWindow(offset, offset + BATCH);
    gr.query();
    while (gr.next()) { /* ... */ processed++; }
    offset += BATCH;
} while (processed === BATCH);
```

```javascript
// GlideQuery (plugin com.sn_glidequery; em scoped usar o prefixo global.)
var open = new global.GlideQuery('incident')
    .where('active', true)
    .where('priority', '<=', 2)
    .select('number', 'short_description')
    .limit(100)
    .toArray(100);
```

> Em paginação com `chooseWindow`, garanta ordenação estável e que o update não altere o próprio filtro (senão registros "pulam").
> `GlideQuery.withAcls()` executa a query via GlideRecordSecure (respeita ACLs). `disableWorkflow()` equivale a `setWorkflow(false)` — mesma regra P10.
