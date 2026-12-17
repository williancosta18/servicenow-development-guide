# Operações e observabilidade de integrações server-side

Este checklist cobre produção, suporte e recuperação. Reuse os IDs existentes de performance/contrato/segurança: **P4/P11/P14/P16**, **E4-E8/E10**, **S1/S5/S6/S10-S12**. Os IDs de integração (`INT*`) estão em `integrations-and-web-services.md`.

Legenda: recomendações não prescritas literalmente pela documentação consultada aparecem como **[boas-práticas]**. Comportamentos de serviço, scheduler, Flow, ECC/MID, proxy, tenant ou release precisam de prova e ficam como **A CONFIRMAR**.

## Checklist operacional obrigatório

### 1. Tratamento de erro e contrato

- [ ] Classificar erro transport, timeout, HTTP, autenticação, validação, SOAP fault, quota/rate e regra de negócio; não usar um único “500”. [boas-práticas]
- [ ] Mapear status esperado para cada operação; distinguir retryable de terminal. Ver E4/E8. [boas-práticas]
- [ ] Capturar `haveError`, status, error code/message; não tratar body parseado como sucesso sem status 2xx. [boas-práticas]
- [ ] `JSON.parse`/XML parse em `try/catch`; validar campos obrigatórios e versão do schema (E10). [boas-práticas]
- [ ] Definir resposta de erro estável sem stack trace, segredo ou payload (S10/S12). [boas-práticas]
- [ ] Persistir estado suficiente para reprocessar sem repetir integralmente a operação. [boas-práticas]

### 2. Logging e correlação

- [ ] Gerar/preservar correlation ID por chamada de negócio e propagá-lo em HTTP, ECC, Flow, import run e logs. [boas-práticas]
- [ ] Logar fonte, operação, status, duração, attempt, cursor/checkpoint, entity ID não sensível e destino lógico. [boas-práticas]
- [ ] Não logar token, cookie, senha, private key, payload integral, PII nem resposta sensível (S12). [boas-práticas]
- [ ] Usar nível `error/warn/info/debug` coerente; evitar log por linha em loops (P16). [boas-práticas]
- [ ] Redigir/máscarar campos antes de serializar; teste de mascaramento faz parte do aceite. [boas-práticas]

```javascript
// INCORRETO: um loop gera ruído e grava token/payload.
items.forEach(function (item) {
    gs.info('token=' + token + ' payload=' + JSON.stringify(item));
});
```

```javascript
// CORRETO [boas-práticas]: uma evidência agregada e correlation ID.
gs.info('[PartnerSync] correlation=' + correlationId +
    ' operation=deltaSync processed=' + processed +
    ' succeeded=' + succeeded + ' failed=' + failed, 'PartnerSync');
```

### 3. Timeout, síncrono e assíncrono

- [ ] Definir timeout de conexão/HTTP/MID/Flow/DB conforme SLO e menor que o timeout do chamador. [boas-práticas] Limites efetivos por propriedade, proxy ou plugin são **A CONFIRMAR**.
- [ ] Não executar chamada externa síncrona longa em before BR, UI transacional ou alto volume (P11/P14). [boas-práticas]
- [ ] Para assíncrono, registrar pending/queued antes do envio e completar/cancelar por callback/polling. [boas-práticas]
- [ ] Definir TTL, dead-letter e comportamento de órfão. [boas-práticas] Suporte nativo de DLQ é **A CONFIRMAR** no produto/pacote.
- [ ] Não assumir que `executeAsync()` provê resultado HTTP final ao chamador; persistir mecanismo de resultado. **A CONFIRMAR** para a API usada. [boas-práticas]

### 4. Observabilidade e health checks

- [ ] Medir throughput, erro por classe, latência p50/p95/p99, filas/backlog, idade do item, último sucesso e drift de checkpoints. [boas-práticas]
- [ ] Monitorar ECC/MID: disponibilidade, capabilities, queue age, erro, retry e volume por `topic`. [boas-práticas] Nomes e limites de métricas são **A CONFIRMAR** por release/plugin.
- [ ] Definir health check sem provocar mutação ou consumo de quota externa. [boas-práticas] Endpoint sintético é **A CONFIRMAR** com o parceiro.
- [ ] Alertar por tendência e SLO, não apenas por um erro isolado; incluir owner/runbook. [boas-práticas]
- [ ] Reconhecer silêncio da origem: ausência de novos itens pode ser falha; definir watermark esperado. [boas-práticas]
- [ ] Monitorar credential/Certificate/JWT expiration, MID connectivity e import/Flow failures. [boas-práticas]

### 5. Retry

- [ ] Retry só de falhas classificadas como transitórias e somente com idempotência. [boas-práticas]
- [ ] Respeitar `Retry-After`, backoff exponencial + jitter, máximo de attempts e janela total. [boas-práticas]
- [ ] 4xx de autenticação/validação são terminais; 429 é controlado por quota; timeout/connection error pode ter side effect remoto e é ambíguo. **A CONFIRMAR** por contrato. [boas-práticas]
- [ ] Antes de retry, registrar attempt, próximo horário e motivo; evitar retry aninhado em Flow + script + parceiro. [boas-práticas]
- [ ] Dead-letter/manual replay precisa ser auditável e protegido por papel. [boas-práticas]

```javascript
// CORRETO: decisão explícita; o scheduler/persistência executa o próximo attempt.
function classifyRetry(status, haveError) {
    if (haveError || status === 408 || status === 429 || status >= 500)
        return 'RETRY';
    return status >= 200 && status < 300 ? 'SUCCESS' : 'TERMINAL';
}
```

### 6. Rate limit e backpressure

- [ ] Configurar o inbound rate limit; para outbound, conhecer quota por credential/tenant/IP. [boas-práticas]
- [ ] Limitar concorrência e tamanho de lote antes de atingir o parceiro (ver P14). [boas-práticas]
- [ ] Honrar `Retry-After` e headers de quota; o mapping de headers é **A CONFIRMAR** por API. [boas-práticas]
- [ ] Não paralelizar automaticamente por múltiplas credenciais para contornar quota. [boas-práticas]

### 7. Concorrência e sobreposição de jobs

- [ ] Bloquear/rejeitar segunda execução sobre a mesma partição/checkpoint; lock com TTL e owner. [boas-práticas]
- [ ] Partição e checkpoint devem ser determinísticos; ordenação estável quando offset (P4). [boas-práticas]
- [ ] Garantir liberação do lock em sucesso, erro e cancelamento; detectar lock órfão. [boas-práticas]
- [ ] Restringir concorrência por origem, API e credential; evitar thundering herd após indisponibilidade. [boas-práticas]
- [ ] Scheduled Job, Flow, event e import podem duplicar trabalho; alinhar o único gatilho/orquestrador. [boas-práticas]

```javascript
// INCORRETO: Scheduled Job recorrente sem guarda pode sobrepor.
function execute() {
    processAllPending();
}
```

```javascript
// CORRETO [boas-práticas]: lock/lease, token de owner e finally.
// tryAcquireLease/releaseLease são adaptadores do projeto; implementar sobre um
// mecanismo suportado pela instância (não assumir lock API nativa).
var owner = 'sync:' + gs.generateGUID();
if (!tryAcquireLease('partner-delta', owner, 300)) return;
try {
    processPendingWithCheckpoint();
} finally {
    releaseLease('partner-delta', owner);
}
```

### 8. Idempotência e reconciliação

- [ ] Definir chave idempotente de negócio ou hash estável; preservar em reprocessamento. [boas-práticas]
- [ ] Persistir `pending`, `sent`, `accepted`, `applied`, `failed` e resultado antes de novas tentativas. [boas-práticas]
- [ ] Chamada com timeout pode ter sucesso remoto; reconciliar por GET/status/ledger antes de repetir. [boas-práticas]
- [ ] Validar coalesce e transform map no Import Set; reconciliar recebidos, transformados, ignored/error. [boas-práticas]
- [ ] Rodar reconciliação periódica de totais, versão e checksums/checkpoints. [boas-práticas]

### 9. Run-as, escopo e segregação

- [ ] Identificar `run as`, app scope, credential alias e permissões de tabela/API/Flow. [boas-práticas]
- [ ] Usar conta de serviço dedicada, sem login interativo e mínimo privilégio (S1/S11). [boas-práticas]
- [ ] Não depender de `gs.hasRole` como autorização de dados; validar ACL e visibilidade (S1/S7). [boas-práticas]
- [ ] Verificar que Scripted REST, Scheduled Job, Flow e MID jobs não mudam identidade inesperadamente. **A CONFIRMAR** os defaults da instância. [boas-práticas]
- [ ] Segregar credenciais por ambiente/locatário; nunca reutilizar segredo de produção. [boas-práticas]

### 10. Resposta a incidente

- [ ] Runbook identifica owner, contato externo, SLO, feature flag/circuit breaker, logs, query de diagnóstico e procedimento de pausa/replay. [boas-práticas]
- [ ] Ao detectar duplicidade, pausar producer/job antes de apagar ou replay. [boas-práticas]
- [ ] Preservar `correlation ID`, attempt, ECC/Flow/import IDs, timestamps e mensagem sanitizada. [boas-práticas]
- [ ] Escalonar 429/quota para throttling, 401/403 para authz/credential, 5xx/timeout para parceiro/infra com evidências. [boas-práticas]
- [ ] Incidente termina com reconciliação, backlog zero e causa/ação corretiva; volume descartado precisa aprovação. [boas-práticas]

### 11. Retenção de payload e privacidade

- [ ] Definir necessidade, classificação, retenção e purge para payload, attachment, ECC, import staging e logs. [boas-práticas]
- [ ] Preferir metadata/correlation/checksum a payload completo; criptografar anexos/dados em repouso quando suportado. [boas-práticas]
- [ ] Não gravar secret/credential em comentário, audit, journal, payload de erro ou attachment (S5/S12). [boas-práticas]
- [ ] Configurar mascaramento antes de exportar logs ou abrir incidente. [boas-práticas]
- [ ] Retention e backup efetivos da tabela/queue são **A CONFIRMAR** com plataforma/governança. [boas-práticas]

### 12. Testes, deploy e rollback

- [ ] Testar sucesso, 2xx variantes, 4xx por classe, 429/Retry-After, timeout ambíguo, 5xx, body inválido e resposta parcial. [boas-práticas]
- [ ] Testar autenticação expirada, rotação de secret/cert/JWT e permissão insuficiente. [boas-práticas]
- [ ] Testar concorrência, lock/lease, sobreposição e reinício no checkpoint. [boas-práticas]
- [ ] Testar limite/tamanho/paginação, binary stream e anexo malicioso. [boas-práticas]
- [ ] Testar MID/ECC, credential alias, DNS/proxy/firewall e run-as em subprodução equivalente. [boas-práticas]
- [ ] Deploy progressivo/feature flag e smoke test; métricas comparadas com baseline. [boas-práticas]
- [ ] Rollback deve desabilitar scheduling/callback antes de reverter código, preservar estado e definir replay manual. [boas-práticas]
- [ ] Mudança de schema, chave ou idempotency exige compatibilidade backward/forward; plano específico é **A CONFIRMAR**. [boas-práticas]

## Gate de aceite da integração

| # | Gate | Falha | Severidade |
|---|---|---|---|
| OPS01 | Error mapping/contrato testado | stack trace/segredo vazado ou status sempre igual | Critical |
| OPS02 | Timeout/async compatíveis com transação | síncrono longo, órfão sem TTL/owner | Major |
| OPS03 | Correlation e logs mascarados | sem rastreio ou PII/token em log | Major/Critical |
| OPS04 | Retry/rate/concurrency documentados | retry cego, thundering herd, duplicação | Major |
| OPS05 | Checkpoint/idempotência/replay | perda/duplicação não detectável | Major |
| OPS06 | Job não sobrepõe; lock expira | execuções concorrentes na mesma partição | Major |
| OPS07 | Run-as/ACL/credential least privilege | acesso excessivo ou identidade errada | Major/Critical |
| OPS08 | Health/alarme/runbook/owner | falha silenciosa ou resposta sem evidência | Major |
| OPS09 | Payload retention/privacy definidos | dados sensíveis sem TTL/controle | Major |
| OPS10 | Testes e rollback executáveis | reverter/replay destrói ou duplica dados | Major |
| OPS11 | Reconciliação e contadores de baseline | backlog aparente “sucesso” sem validar destino | Major |
| OPS12 | MID/ECC/JDBC monitorados | capability, queue age ou driver sem health | Major |

## Evidências mínimas de review

1. Diagrama direcional: origem, destino, protocolo, auth, MID/ECC, run-as e retry. [boas-práticas]
2. Contrato versionado de request/response, status, schema e tamanho. [boas-práticas]
3. Matriz de erros/retry/rate e idempotency key. [boas-práticas]
4. Query/métricas para correlation, backlog, último sucesso e falhas. [boas-práticas]
5. Runbook de pausa, diagnóstico, reconciliação, rollback e replay. [boas-práticas]
6. Prova de teste dos itens ambíguos marcados **A CONFIRMAR**. [boas-práticas]

## Fontes ServiceNowDocs (branch `brazil`)

- `markdown/api-reference/server-api-reference/c_RESTMessageV2API.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/c_RESTResponseV2API.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-api-explorer/inbound-REST-API-rate-limiting.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-api-explorer/scripted-rest-good-practices.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-api-explorer/investigate-rate-limit-violations.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/batch-api.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/c_ImportSetAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/web-services/c_OutboundRESTMIDServerSupport.md` — `last_updated: 2026-09-10`.
- `markdown/build-workflows/workflow-studio/jdbc-step.md` — `last_updated: 2026-09-10`.
- `markdown/build-workflows/workflow-studio/retry-policy.md` — `last_updated: 2026-09-10`.
- `markdown/integrate-applications/system-import-sets/monitor-concurrent-imports.md` — `last_updated: 2026-09-10`.
- `markdown/integrate-applications/system-import-sets/monitor-concurrent-import-set-jobs.md` — `last_updated: 2026-09-10`.
- `markdown/integrate-applications/system-import-sets/concurrent-imports.md` — `last_updated: 2026-09-10`.
- `markdown/application-development/credential-storage.md` — `last_updated: 2026-09-10`.

> As políticas de alerta, retry, retention, locks e resposta a incidente são [boas-práticas] deste framework. Confirme limites e recursos nativos em `servicenow-api-reference` e na release/instância alvo antes de produzir finding como fato.
