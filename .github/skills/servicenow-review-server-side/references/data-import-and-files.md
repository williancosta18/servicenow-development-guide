# Importação de dados e arquivos — referência de review (Brazil)

## Escopo e uso

Use esta referência para Import Sets, transformações, ingestion de arquivos/streams, anexos e inbound email. A documentação oficial `brazil` prevalece. Não repetir checks genéricos: aplicar primeiro **P**, **E** e **S** de `performance-and-queries.md`, `error-handling-and-contracts.md` e `security.md`, e usar os IDs desta página apenas para riscos específicos de ingestão.

Quando a origem do fluxo for um Record Producer que cria `sys_data_source` e
recebe o arquivo por anexo, aplique também
[record-producer-file-import.md](./record-producer-file-import.md). A referência
específica define a responsabilidade transacional do produtor, a ordem entre
carga e transformação e o tratamento de APIs internas não documentadas.

> Evidência limitada à documentação raw `ServiceNow/ServiceNowDocs`, branch `brazil`, consultada em 2026-12-16. Itens identificados como **Boa prática geral** não são afirmações explícitas da documentação oficial.

## Cobertura

| Área | Verificação do reviewer | Evidência/referência |
|---|---|---|
| Ciclo Import Set | Fonte carrega staging; transform map/RTE converte para destino; limpeza e retenção tratadas | `c_ImportSetsKeyConcepts.md` |
| Data sources | Confirmar File, JDBC, LDAP, OIDC, REST (Integration Hub), Data Stream e Custom (Load by Script) | `c_DataSources.md` |
| JDBC/LDAP/OIDC/REST | Transform map válido, conexão/credencial e MID Server conforme origem | docs específicas de cada type |
| File | Formato, batch, retrieval method, delimitador, XPath/JSON path e expansão de filhos | `create-file-type-data-source.md` |
| Custom Load by Script | Loader, batch e parallel loading limitados e observáveis | `create-custom-type-data-source.md` |
| Transform event scripts | Uso correto de `onStart`, `onBefore`, `onAfter`, `onComplete`, `onForeignInsert` | `r_MapWithTransformationEventScripts.md` |
| Robust Transform Engine | Definição ETL/RTE ativa; um preparo pode alimentar vários destinos | `robust-import-set-transformers.md` |
| Coalesce | Chave única e comportamento explícito para vazio/case; múltiplas linhas não ambiguamente direcionadas | `c_ImportSetCoalesce.md` |
| Concorrência | Usar apenas em volume grande; partição quando ordem importa; sincronização de insert considerada | `concurrent-imports.md` |
| Remote tables | Dados externos sem importação/persistência; não confundir com extraction table | `exploring-erp-remote-tables-and-extraction-tables.md` |
| CSV/Excel/XML/JSON | Contrato de parser, path, encoding, schema e limites validados | `c_ImportSetsKeyConcepts.md`, `create-file-type-data-source.md` |
| Streaming | Resposta >10 MB ou paginada; Splitter/Script Parser; retry fixo; backpressure/transaction count | `data-stream-actions.md` |
| Anexos/binário | Usar stream para bytes; não materializar binário grande em string/base64 desnecessariamente | `c_GlideSysAttachmentScopedAPI.md` |
| Bulk update/delete | Condição limitada, impacto de Business Rules e atomicidade observados | **P9**, `r_DeleteMultiple.md` |
| Logs | `glide.importlog.log_to_table`; distinguir `import_log` de localhost | `GlideImportLogAPI.md`, `GlideTransformLogAPI.md` |
| Inbound email | Precedência flow/action, classificação new/reply/forward, attachments, domínio e MIME | `processing-inbound-emails.md`, `c_InboundEmailActions.md` |
| Ingestion “recordless” | E-mail novo sem watermark pode criar registro; `RESTMessageV2()` sem registro é **outbound**, não inbound | docs abaixo |

## Regras operacionais

### Staging, transform e execução

- A tabela de Import Set é **staging**. Não adicionar colunas manualmente; incluir o campo no dado de entrada e recarregar para gerar o schema (**DI-02**).
- Import Sets executam como `System` e, portanto, não adicionam dados em campos criptografados.
- Não criar um único Import Set extremamente grande. A documentação alerta para atraso/outage; combinar lote, cleanup ativo e monitoramento.
- Um data source pode ter transform map e robust transformer; quando ambos existem, o sistema usa o robust transformer.
- `onStart` ocorre antes de qualquer linha; `onBefore` no início de cada linha; `onAfter` após salvar o destino; `onComplete` após todas as linhas; `onForeignInsert` antes de criar registro referenciado.
- Em `onBefore`, `ignore = true` ignora a linha atual; em `onStart`, aborta toda a transformação. Mesmo com `ignore` em `onBefore`, um `onAfter` definido ainda executa.
- `error = true` aborta o processamento conforme o evento, enquanto `log.info/warn/error` deve levar contexto sem PII/payload sensível (**E4–E6**, **S12**).
- Não executar queries/integrações por linha dentro de event scripts. Aplicar **P1/P7/P17** e carregar dados auxiliares antes do loop.

Exemplo oficial exato de transform API:

```javascript
var transformer = new GlideImportSetTransformer();
transformer.transformAllMaps(importSetGr);
```

### Coalesce e idempotência

- Escolher campos de coalesce que sejam únicos. Se vários destinos corresponderem, somente o primeiro é atualizado.
- Sem coalesce, todas as linhas são insert. Para “updates only”, a documentação usa `onBefore`:

```javascript
if (action == 'insert')
  ignore = true;
```

- Coalesce múltiplo exige correspondência em **todos** os campos. O matching padrão é case-insensitive; revisar opções `Coalesce case sensitive` e `Coalesce empty fields`.
- Transformações repetidas devem ser idempotentes (**E7**; **Boa prática geral**). Gravar métricas de inserted/updated/skipped/error por import run.

### Concorrência, locks e ordem

- Concurrent imports adicionam overhead; habilitar somente após ajustar índices e transformações.
- Sem ordem entre linhas, concorrência pode reduzir o tempo. Se ordem importa, usar partition key para manter linhas do mesmo valor no mesmo Import Set sequencial.
- A documentação afirma que o insert estabelece write lock na tabela-alvo para impedir outro Import Set de inserir o mesmo registro. Não generalizar isso para scripts customizados, eventos, external APIs ou `update` arbitrário.
- A estrutura/histórico deve preservar run, job e transform history para reprocessamento. Aplicar limite de retry e não permitir overlap sem regra explícita (**P14**, **Boa prática geral**).

## Arquivos, parsers e tamanho

- CSV deve seguir RFC 4180; a primeira linha define o cabeçalho.
- Excel: `.xls` ou `.xlsx`; para o data source atual, apenas o formato XML-based `.xlsx` é suportado, exceto “Strict Open XML Document”.
- XML exige XPath consistente por linha.
- JSON exige path de linha válido. Arrays podem ser descartados ou serializados; `Expand node children` expande objects, não arrays. Predicados/axes citados na documentação não são suportados.
- Custom `Parsing script` deve validar cada entrada, falhar por linha sem corromper lote e registrar índice/fonte (**E1/E4/E10**, **Boa prática geral**).
- Import Set limita cada linha a **8126 bytes**, considerando todos os campos e charset. Linha excedente é ignorada e aparece no log; isso pode causar perda parcial de dados.
- `Use Batch Import` mantém até `Batch Size` registros em memória. Dimensionar por tamanho do registro, não apenas contagem; valor padrão documentado é 1000 quando não há override.
- `glide.import_set_load_usebatch` e `glide.import_set_load_batch_size` têm precedência sobre os campos do data source.

## Streaming e binários

- Data Stream é indicado para resposta >10 MB ou paginação; requer Integration Hub. Complex data pode ser flattened ou JSON em uma coluna.
- Data Stream REST/SOAP usa Splitter JSONPath/XPath e Script Parser. `getNextPage` deve ser explicitamente `true` para continuar.
- JDBC Data Stream roda no MID Server; a documentação recomenda execução assíncrona e polling do `sys_attachment` para payloads. Tratar timeouts das propriedades da integração.
- Para anexos, distinguir:
  - `getContent()` retorna `String`;
  - `getContentStream()` retorna `GlideScriptableInputStream` com os bytes reais.
- Para binário grande, preferir stream e não converter conteúdo inteiro em string/base64 sem necessidade (**Boa prática geral**, baseada no contrato de API).
- `com.glide.attachment.max_size` limita upload em MB; o valor recomendado é <=1024. A segurança também recomenda validar MIME em inbound email com `glide.security.file.mime_type.validation.inbound_email=true`.

## Remote tables versus importação

- Remote table executa script contra fonte externa e pode devolver/cachear dados em memória; não implica persistência local.
- No Zero Copy Connector for ERP, remote table é leitura em tempo real e extraction table é batch via Import Sets para tabela persistente. Não tratar remote table como fila de ingestão.
- Remote tables native não suportam domain separation. Script definitions associadas podem ser domain-separated.
- Se a necessidade é histórico, bulk reporting ou volume alto, preferir extraction/import local conforme a documentação, com controles de segurança e retenção.

## Logs, bulk e inbound

- Para visualizar logs de transformação, habilitar `glide.importlog.log_to_table=true` (**A CONFIRMAR** por instância). `GlideImportLog` grava em `[import_log]`; `GlideTransformLog` grava em localhost logs.
- `GlideImportLog` e `GlideTransformLog` são `Scoped, Global`; mensagens têm no máximo 4000 caracteres em `GlideImportLog`. Não registrar token, senha ou payload integral (**S5/S12**).
- O Web Service Import Set suporta `insertMultiple`; revisão deve confirmar plugin, modo synchronous/asynchronous e nova WSDL no cliente.
- Para bulk update/delete em scripts, usar **P9**. `deleteMultiple` SOAP usa query-by-example; uma condição incompleta pode apagar registros demais (**S1/S14** e **Boa prática geral**).
- Inbound email flows têm precedência sobre inbound email actions. Um e-mail é classificado como forward, reply ou new. A action pode fazer record action ou email reply.
- Sem watermark/record identificável, a action padrão pode tentar criar incident. Attachments são adicionados ao primeiro registro produzido.
- “Recordless” não deve ser mapeado para `new sn_ws.RESTMessageV2()`: o construtor recordless da API é uma chamada REST **outbound**. Para inbound sem alvo, modelar inbound flow/action ou endpoint de Import Set com criação explícita.

## Tabela de alto risco

| ID | Severidade | Detecção | Padrão esperado/corretivo |
|---|---|---|---|
| DI-01 | Blocker | Import extremo, sem lote/checkpoint/cleanup | Dividir lotes, limitar memória, agendar e monitorar; manter Import Set Deleter ativo ou cleanup suportado |
| DI-02 | Major | Coluna adicionada manualmente à tabela de Import Set | Reintroduzir no input e gerar schema com test/load |
| DI-03 | Blocker | Coalesce em campo não único, vazio ou case não definido | Escolher chave única; especificar case/empty; teste de duplicidade |
| DI-04 | Major | Confusão de `ignore/error` entre eventos; `onAfter` presumido não executado | Respeitar escopo do evento e documentar skip/error |
| DI-05 | Major | Query/lookup/integração por linha em transform script | Pré-carregar mapa/index; aplicar **P1/P17/P16** |
| DI-06 | Major | Concurrent import onde ordem global é necessária | Desabilitar concorrência ou criar partition key; provar independência dos lotes |
| DI-07 | Major | Transform map esperado, mas robust transformer ativo/preferido | Revisar ambos e remover ambiguidade; testar RTE como caminho efetivo |
| DI-08 | Major | Parser sem contrato/encoding/path; arquivo válido parcialmente | Validar RFC/path/schema; erro contextual por linha; não aceitar parcial silencioso |
| DI-09a | Blocker | Linha >8126 bytes é ignorada sem falhar o processo ou sem alarme | Não aceitar perda parcial silenciosa: falhar/quarentenar, registrar a linha e corrigir o lote |
| DI-09b | Blocker | Batch/payload materializado em memória pode causar OOM ou saturar transação | Reduzir/externalizar binário e dimensionar `Batch Size` por bytes reais; streaming/chunking e teste de carga |
| DI-10 | Major | Binário inteiro em string; base64/anexo sem limite/MIME | Usar `getContentStream()`/stream; limite e MIME; aplicar **S12** |
| DI-11 | Blocker | Bulk delete/update com query ampla ou sem blast-radius | Query exata, dry run/contagem, scope/limite; aplicar **P9**, **S14** |
| DI-12 | Major | Logs só em localhost ou ausência de run history | Usar `GlideImportLog`/logger associado e `isError()`; correlação por import run |
| DI-13 | Major | E-mail tratado como reply/new sem regra explícita; attachment não validado | Cobrir watermark/flow precedence/new; MIME e domínio; não confiar só no sender |
| DI-14 | Major | Import tenta gravar campo criptografado como `System` | Segmentar o fluxo; não esperar que Import Set grave campo criptografado |
| DI-15 | Major | Remote table usada como bulk/local storage ou assumida domain-separated | Usar Import/ETL para persistência; confirmar ACL/domain support |

## Pontos version-sensitive — A CONFIRMAR

| Item | O que confirmar na release/instância |
|---|---|
| Formatos e propriedades efetivas | Lista de tipos de file/retrieval, strict XLSX, JSON path e properties instaladas |
| Tamanho | Limites atuais por row/attachment, MIME e quotas da instância |
| Data Stream | Licença Integration Hub, paginação, retry e timeout MID/instance |
| Logs | Valor de `glide.importlog.log_to_table`; retention/ACL de `import_log` |
| Concorrência | Nodes, workers e `glide.scheduled_import.max.concurrent.import_sets`; comportamento transacional observado |
| Locks/mutex | Docs confirmam write lock no fluxo concurrent import, mas **não definem** fairness, reentrância ou timeout de lock para scripts custom |
| Remote tables | Produto/conector específico, write capability, caching, ACL e domain support |
| Inbound email | Flows habilitados, actions concorrentes, impersonation, MIME e processing order da instância |
| RTE/ETL | Plugins, operações suportadas e campos nested disponíveis |

## Fontes oficiais raw — Brazil

| Tópico | Caminho raw oficial |
|---|---|
| Conceitos/formats | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/c_ImportSetsKeyConcepts.md` |
| Tipos de data source | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/c_DataSources.md` |
| File data source | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/create-file-type-data-source.md` |
| Custom Load by Script | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/create-custom-type-data-source.md` |
| Scripts de transformação | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/r_MapWithTransformationEventScripts.md` |
| Variáveis de transformação | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/r_TransformationScriptVariables.md` |
| Coalesce | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/c_ImportSetCoalesce.md` |
| Concorrência | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/concurrent-imports.md` |
| RTE | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/robust-import-set-transformers.md` |
| Data Stream source | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/data-stream-data-source.md` |
| Data Stream actions | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/integration-hub/data-stream-actions.md` |
| Limite por row | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/r_MaximumRowSize.md` |
| Remote versus extraction | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/erp-integration-framework/exploring-erp-remote-tables-and-extraction-tables.md` |
| Domain separation em remote table | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/servicenow-platform/remote-tables/domain-separation-remote-tables.md` |
| GlideImportSetTransformer | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/GlideImportSetTransformerAPI.md` |
| GlideImportLog | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/GlideImportLogAPI.md` |
| GlideTransformLog | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/GlideTransformLogAPI.md` |
| GlideSysAttachment scoped | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/c_GlideSysAttachmentScopedAPI.md` |
| deleteMultiple SOAP | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/web-services/r_DeleteMultiple.md` |
| insertMultiple | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/integrate-applications/system-import-sets/r_InsertingMultipleRecords.md` |
| Inbound processing | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/processing-inbound-emails.md` |
| Inbound email actions | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/c_InboundEmailActions.md` |
| Tamanho de attachment | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/instance-security-hardening-settings/sc-max-allowed-attachment-size.md` |
| MIME inbound | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/instance-security-hardening-settings/sc-validate-mime-type-of-attachments-from-inbound-emails.md` |
| Recordless REST (outbound) | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/web-services/r_RecordlessRESTMessageV2Example.md` |
