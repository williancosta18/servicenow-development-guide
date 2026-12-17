# Integrações e web services (server-side)

Use este guia depois de `performance-and-queries.md`, `error-handling-and-contracts.md` e `security.md`. Não repita seus checks: cite **P1/P11/P14**, **E4/E5/E6/E8/E10**, **S1/S3/S5/S6/S10/S11/S12** conforme o caso.

Legenda: itens **[boas-práticas]** são recomendações de review não prescritas literalmente pela documentação consultada. Comportamentos dependentes de configuração, release, proxy, MID Server ou contrato externo são **A CONFIRMAR**.

## Escolha da interface

| Cenário | Interface | Risco principal |
|---|---|---|
| Envio HTTP/HTTPS de script server-side | `sn_ws.RESTMessageV2`; resposta em `RESTResponseV2` | E8, timeout, redirects, limite, segredos |
| SOAP WSDL existente | `sn_ws.SOAPMessageV2` | E8, XML, timeout, MID Server |
| Entrada REST controlada | Scripted REST; validar `request`, responder via `response`/`sn_ws_err` | S1/S10, schema, autenticação, quota |
| CRUD inbound padrão | Table API | S1, ACL, paginação, impacto do volume |
| Carga multipart ou em massa | Attachment/Batch API; Import Set API para staging e transformação | Volume, atomicidade, duplicação |
| Rede interna/porta/host não acessível pela instância | REST/SOAP por MID Server; ECC queue | Disponibilidade, seleção do MID, correlação |
| DB externo | JDBC IntegrationHub/Flow action; quando necessário, MID Server/driver compatível | Credenciais, query, timeout, driver |
| Entrada por e-mail | Inbound Email Action/Flow | spoofing, anexo, mensagem duplicada, parsing |
| Callback assinado | Webhook Registry/Scripted REST conforme produto | assinatura, replay, segredo, CSRF/SSRF |

## Outbound REST e SOAP

`RESTMessageV2` suporta scoped/global, endpoint, método, headers, body, variáveis, timeout, autenticação, redirects permitidos, MID Server e execução síncrona/assíncrona. `RESTResponseV2` expõe status, headers, body, cookies, erro e attachment criado; não leia `getBody()` quando a resposta foi salva diretamente como attachment.

```javascript
// CORRETO: configuração administrável, timeout, erro transport/HTTP e correlação.
try {
    var rm = new sn_ws.RESTMessageV2('Partner API', 'get');
    rm.setHttpTimeout(10000); // [boas-práticas] valor validado com SLA do parceiro
    rm.setRequestHeader('X-Correlation-ID', correlationId);
    var res = rm.execute();
    var status = Number(res.getStatusCode());
    if (res.haveError() || status < 200 || status >= 300) {
        gs.error('[Partner] correlation=' + correlationId + ' status=' + status +
            ' error=' + res.getErrorMessage(), 'PartnerIntegration');
        return { ok: false, status: status };
    }
    return { ok: true, data: JSON.parse(res.getBody()) };
} catch (e) {
    gs.error('[Partner] correlation=' + correlationId + ' failure=' + e.name,
        'PartnerIntegration'); // sem payload/token; ver E5/E6/S12
    return { ok: false, status: 0 };
}
```

```javascript
// INCORRETO: segredo, endpoint e timeout hardcoded/ausentes; ignora transporte e HTTP.
var rm = new sn_ws.RESTMessageV2();
rm.setEndpoint('https://partner.example/api/items');
rm.setRequestHeader('Authorization', 'Bearer hardcoded-secret');
var body = rm.execute().getBody();
return JSON.parse(body);
```

- `execute()` é síncrono; prefira timeout curto e não use em volume alto. Para outbound SOAP, a documentação adverte que chamadas síncronas longas podem paralisar execução. [boas-práticas]
- `executeAsync()` não fornece a resposta HTTP síncrona ao chamador; desenhe callback/persistência/status antes de usá-lo. Semântica e mecanismo de callback são **A CONFIRMAR** para a configuração analisada.
- Para SOAP, valide action, envelope, namespace, SOAP fault e content type; `getStatusCode()` isoladamente não expressa todos os faults. [boas-práticas]
- `SOAPResponseV2` e o response de REST devem ser tratados como contratos distintos, mas o review mantém E8 para ambos.
- Redirecionamentos devem ser limitados por allowlist quando a API permitir; comportamento específico por proxy/MID é **A CONFIRMAR**.

## Scripted REST, Table API, Batch e Import

**Scripted REST**: aplique autenticação/ACL, schema, tamanho máximo, headers e tipos; retorne status estável com `response`/`sn_ws_err`. Não devolva stack trace (S10). Para CORS, CSRF e cookies de sessão, confirme se o consumidor usa browser/session ou token; não desative proteção globalmente. **A CONFIRMAR** o enforcement de CSRF no endpoint/proxy/release específico. [boas-práticas]

**Table API**: use filtros e `sysparm_fields`, `sysparm_limit`, `sysparm_offset`/ordenação ou paginação prevista no cliente. Não confunda total permitido com total retornado; valide `Link`, headers e contrato real. **A CONFIRMAR** a regra exata de próxima página do parceiro.

**Batch API**: trate cada subrequisição como operação independente, não como transação distribuída; valide códigos internos/ordem/rollback. **A CONFIRMAR** atomicidade e ordem garantidas pela combinação API/release usada. [boas-práticas]

**Import Set API**: staging, coalesce/transform maps e erros fazem parte do contrato. Para arquivo grande, prefira batch/chunking e monitore os import sets; não processe linhas inteiras em memória. [boas-práticas; ver P14] O "Import Batch API" comercial/documental deve ser identificado pelo endpoint real; não inferir que seja equivalente a Batch API. **A CONFIRMAR**.

## MID Server, ECC queue e scripts

- Roteie por MID quando a instância não alcança o host; configure alias/record de conexão, seleção e capabilities em vez de nome hardcoded (S6). [boas-práticas]
- `setMIDServer()`/configuração equivalente define o caminho; comandos/probes e resposta via ECC são assíncronos do ponto de vista operacional. Correlacione `queue`, `agent_correlator`, `topic`, `state` e registro de negócio conforme disponíveis. **A CONFIRMAR** os campos exatos no pacote habilitado.
- MID Script File e JDBC/Powershell executados no MID não devem aceitar input livre como código ou shell; use parâmetros allowlisted e least privilege. [boas-práticas]
- O ECC queue deve ser observado por backlog, erro e idade; **não** apague evidência antes do diagnóstico. Política de purge/retention é **A CONFIRMAR** na instância. [boas-práticas]

```javascript
// INCORRETO: seleção fixa de infraestrutura e ausência de correlação.
rm.setMIDServer('MID-PROD-01');
rm.executeAsync();
```

```javascript
// CORRETO [boas-práticas]: alias/configuração e correlator persistido antes do envio.
// persistPending é um adaptador do projeto, não uma API da plataforma.
var requestId = gs.generateGUID();
persistPending(requestId, sourceSysId);
rm.setMIDServer(gs.getProperty('x_app.mid_server_default'));
rm.setEccCorrelator(requestId);
var asyncResult = rm.executeAsync();
```

## Credenciais, OAuth 2.0, JWT e Secrets

- Nunca coloque senha, client secret, JWT, private key ou token em script, log, attachment ou payload de erro; use Connection & Credential alias/credential record e `Secrets`/provider apropriado (S5/S12).
- Prefira profile OAuth gerenciado por `setAuthenticationProfile`/REST Message record; token refresh fica na plataforma. [boas-práticas]
- Use `GlideJWT`/provider somente quando o contrato exigir assinatura; valide algoritmo, `kid`, audience, issuer, expiração e clock skew. [boas-práticas] Valores e claims mínimos são **A CONFIRMAR** com o consumidor.
- `setBasicAuth` só quando tecnicamente exigido; a credencial deve vir de configuração segura, não de literal. [boas-práticas]
- Não logue Authorization/Cookie/set-cookie nem corpo de token; mascarar antes de serializar. [boas-práticas]

## Anexos, binário e streams

- Para binário, use `setRequestBodyFromAttachment`, `saveResponseBodyAsAttachment`, Attachment API ou `GlideScriptableInputStream`; não faça `String`/Base64 desnecessariamente (P15, uso de memória).
- `getContentStream()` devolve bytes; valide ACL, MIME, tamanho e tipo permitido antes de transformar/copiar. [boas-práticas]
- Para upload/download grande, limite por stream/chunks e documento; não use `getBody()` para response já salvo como attachment.
- Sanitização por nome/MIME não basta; antivírus e scan de arquivo são **A CONFIRMAR** no produto/configuração. [boas-práticas]

## Rate limit, retry e timeout

- Timeout deve ser menor que o tempo da transação chamadora e alinhado ao SLO. [boas-práticas]
- Retry automático somente após confirmar idempotência; use exponential backoff + jitter, limite máximo e respeito a `Retry-After`/rate-limit headers. [boas-práticas]
- Não faça retry cego de 4xx, autenticação inválida, validação ou payload irreversível. [boas-práticas]
- 429, 408 e 5xx transitórios podem ser retryable; falhas de conexão e timeout são ambíguos porque o servidor pode ter aplicado a operação. **A CONFIRMAR** no contrato externo. [boas-práticas]
- Para inbound, configure rate limit e observe violações; nunca trate rate limit como disponibilidade ilimitada.

## CSRF, SSRF e URL dinâmica

- Scripted REST usado por browser/session deve manter/validar proteção CSRF do canal; não afrouxar autorização para contornar erro. **A CONFIRMAR** o modo do consumidor. [boas-práticas]
- Não permita que input externo escolha host, esquema, porta, redirects ou caminho interno. Valide DNS/IP, allowlist e somente HTTPS quando aplicável (SSRF). [boas-práticas]
- Redirects do cliente podem fugir da allowlist; limite e teste destinos. A resolução de DNS/IP em cada salto é **A CONFIRMAR** na infra. [boas-práticas]
- Link de callback recebido por webhook não deve ser chamado por default; tratar como dado (SSRF). [boas-práticas]

## Paginação, idempotência e correlação

- Defina ordenação estável, page size, cursor/offset e detecção de término. Valide páginas vazias repetidas e mutação do filtro (P4). [boas-práticas]
- Envie/consuma idempotency key ou chave de negócio quando o sistema externo suportar; persista estado antes de retry. **A CONFIRMAR** a semântica e tempo de deduplicação. [boas-práticas]
- Use `X-Correlation-ID`, request ID e business ID no log, mas não inclua PII/token. Propague a mesma identidade entre REST, ECC, Flow, import run e incidente. [boas-práticas]
- Compare/reconcilie totais e checkpoints; não dependa apenas de contagem de páginas. [boas-práticas]

## Operações atuais e legadas

- **ECC queue/MID script**: trate como mensageria assíncrona e persistente; verifique MID online/capability, state, erro, idade e resposta correlacionada. [boas-práticas]
- **JDBC IntegrationHub/Flow**: use action/connection alias, driver suportado, query parametrizada/limitada e run-as/credencial de menor privilégio. [boas-práticas]
- **Inbound email/Flow**: valide sender/recipient, thread/deduplication, tamanho do anexo e spoofing; aplique idempotency key por Message-ID quando cabível. [boas-práticas] Disponibilidade de headers no pacote é **A CONFIRMAR**.
- **Webhook**: autentique assinatura/timestamp/nonce, limite replay window e responda rapidamente; persista para processamento assíncrono. [boas-práticas] Algoritmo/formato é **A CONFIRMAR** por provedor.
- **Scripted SOAP**: `sys_soap_service` pode receber inbound SOAP, mas review exige schema, ACL/auth, faults e versão. [boas-práticas]
- **Processors (`GlideScriptedProcessor`)**: marcados como deprecated pela documentação de Processors; preferir Scripted REST API em implementações novas. Migração e compatibilidade são **A CONFIRMAR**.

## Tabela de review de integração

| ID | Severidade | Verificar | Referência existente |
|---|---|---|---|
| INT01 | Critical | Secret/token/credencial em código, log ou payload | S5, S12 |
| INT02 | Major | REST/SOAP sem status, transporte, timeout ou limite de retry | E4, E5, E8 |
| INT03 | Major | Endpoint/host/redirect controlado por input sem allowlist | S3; proteção SSRF [boas-práticas] |
| INT04 | Major | Input/saída Scripted REST sem schema, auth/ACL ou status estável | S1, S10, E1/E3 |
| INT05 | Major | Operação mutável sem idempotency/deduplicação/estado antes de retry | E8; idempotência [boas-práticas] |
| INT06 | Major | Paginação sem ordenação/checkpoint; pode perder/duplicar registros | P4 |
| INT07 | Major | Binário convertido integralmente em string ou carregado sem limite | P11/P15 |
| INT08 | Major | Chamada síncrona em BR/job/Flow com SLA incompatível | P11/P14 |
| INT09 | Major | Retry ignora 4xx, 429/`Retry-After`, backoff, jitter ou máximo | E8 [boas-práticas] |
| INT10 | Major | MID/ECC sem correlação, backlog, state/erro ou ownership | E6 [boas-práticas] |
| INT11 | Major | JDBC/SQL ou MID script composto a partir de input externo | S3/S4; execução remota [boas-práticas] |
| INT12 | Major | Run-as/role/credential possui privilégio além do necessário | S1/S11 |
| INT13 | Moderate | Logs sem correlation ID, operação ou duração | E6; payload/token/PII redireciona para INT01 (Critical) |
| INT14 | Moderate | Processor custom usado para nova integração sem justificativa | Deprecated na documentação; **A CONFIRMAR** exceções |
| INT15 | Moderate | Batch/Import sem reconciliação, partial failure ou procedimento de replay | E3/E8 [boas-práticas] |

## Fontes ServiceNowDocs (branch `brazil`)

- `markdown/api-reference/server-api-reference/c_RESTMessageV2API.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/c_RESTResponseV2API.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/c_SOAPMessageV2API.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-api-explorer/t_CreateAScriptedRESTService.md` — `last_updated: 2026-09-10` **A CONFIRMAR** se alterado na release customizada.
- `markdown/api-reference/rest-api-explorer/t_CreateAScriptedRESTAPIResource.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-api-explorer/inbound-REST-API-rate-limiting.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/c_TableAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/batch-api.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/c_ImportSetAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/rest-apis/c_AttachmentAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/GlideSysAttachmentGlobalAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/c_GlideScriptableInpStrmScopedAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/GlideJWTScopedAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/server-api-reference/SecretsAPI.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/web-services/c_OutboundRESTAuth.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/web-services/c_OutboundRESTMIDServerSupport.md` — `last_updated: 2026-09-10`.
- `markdown/build-workflows/workflow-studio/jdbc-step.md` — `last_updated: 2026-09-10`.
- `markdown/build-workflows/workflow-studio/create-inbound-email-flow.md` — `last_updated: 2026-09-10`.
- `markdown/application-development/automation-center/webhook-registry.md` — `last_updated: 2026-09-10`.
- `markdown/api-reference/scripts/c_Processors.md` — `last_updated: 2026-09-10`; processors custom são deprecated.
