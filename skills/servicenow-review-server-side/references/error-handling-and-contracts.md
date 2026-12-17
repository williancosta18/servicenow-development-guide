# Tratamento de exceções e contratos de entrada/saída

Todo método público deve ter **contrato explícito**: o que recebe, o que devolve, o que lança.

## Checklist

| # | Verificar | Esperado |
|---|---|---|
| E1 | Validação de entrada | Checar tipo, nulo/vazio, formato de `sys_id` (32 hex), enum permitido **antes** de consultar |
| E2 | Valores padrão | Parâmetros opcionais com default explícito |
| E3 | Retorno consistente | Sempre o mesmo tipo; nunca `undefined` implícito; array vazio em vez de `null` |
| E4 | try/catch | Em integrações (REST/SOAP), `JSON.parse`, entrada externa, escritas críticas |
| E5 | Não engolir erro | `catch` vazio é Major; logar com contexto **e** retornar/relançar conforme contrato |
| E6 | Log com contexto | `gs.error('[Fonte] método: msg', 'Fonte')` — sem dado sensível; `gs.info/warn/error/debug` |
| E7 | Resultado de escrita | Checar retorno de `insert()`/`update()` e `isValidRecord()` quando aplicável |
| E8 | Integração | `getStatusCode()`, tratar 4xx/5xx/timeout, `setHttpTimeout`, retry controlado, sem logar token |
| E9 | Abortar ação | Before BR: `current.setAbortAction(true)` + `gs.addErrorMessage()` |
| E10 | JSON | `JSON.parse` em try/catch; validar chaves esperadas |
| E11 | Datas | `GlideDateTime` válido; considerar fuso (armazenado em UTC) |
| E12 | JSDoc | `@param {tipo} nome`, `@returns {tipo}`, `@throws` em todo método público |
| E13 | Funções pequenas | Uma responsabilidade; sem efeito colateral oculto; nome verbo+objeto |
| E14 | `var` e escopo | Sem globais acidentais; não sombrear `current`/`previous`/`gs` |
| E15 | Igualdade | `===`/`!==`; cuidado com `GlideElement == 'x'` (use `getValue`) |

## Modelo de Script Include

```javascript
var IncidentUtil = Class.create();
IncidentUtil.prototype = {
    initialize: function () {
        this.LOG_SOURCE = 'IncidentUtil';
    },

    /**
     * Retorna o número do incidente.
     * @param {string} incidentSysId - sys_id (32 hex).
     * @returns {string} número, ou '' se não encontrado.
     * @throws {Error} se incidentSysId for inválido.
     */
    getNumber: function (incidentSysId) {
        if (!incidentSysId || !/^[0-9a-f]{32}$/.test(String(incidentSysId))) {
            throw new Error('incidentSysId inválido');
        }
        try {
            var gr = new GlideRecord('incident');
            if (gr.get(incidentSysId)) {
                return gr.getValue('number');
            }
            return '';
        } catch (e) {
            gs.error('[' + this.LOG_SOURCE + '] getNumber falhou: ' + e.message, this.LOG_SOURCE);
            throw e;
        }
    },

    type: 'IncidentUtil'
};
```

## Integração (REST)

```javascript
try {
    var r = new sn_ws.RESTMessageV2('Nome da API', 'get');
    r.setHttpTimeout(10000);
    var resp = r.execute();
    var code = resp.getStatusCode();
    if (code < 200 || code >= 300) {
        gs.error('[Integ] HTTP ' + code + ' ' + resp.getErrorMessage(), 'Integ');
        return { ok: false, status: code };
    }
    return { ok: true, data: JSON.parse(resp.getBody()) };
} catch (e) {
    gs.error('[Integ] exceção: ' + e.message, 'Integ');
    return { ok: false, error: e.message };
}
```
