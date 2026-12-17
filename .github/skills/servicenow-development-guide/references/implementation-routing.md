# Roteamento de implementação

Esta skill guia a construção; os checklists existentes definem o padrão técnico. Carregue apenas as linhas relevantes ao artefato.

| Artefato ou preocupação | Skill / referência | Quando abrir |
|---|---|---|
| Widget, Angular Provider, Dependency, página/tema do portal | `servicenow-review-service-portal` | Ao definir as seis partes do widget, state, eventos, options, embedding e integrações |
| Conceito, estrutura ou exemplo de Service Portal | `servicenow-service-portal-training` | Somente o tema indicado pelo mapa no `SKILL.md`; preferir a seção de atualização oficial |
| UI Page/Jelly e Processing Script | `servicenow-review-ui-pages` | Ao desenhar ACL, fluxo client/server, Jelly, parâmetros e alternativa moderna |
| Business Rule, Script Include, evento, job, Flow script, UI Action server, Background Script | `servicenow-review-server-side` | Automação, contratos, transação e operação |
| Catalog/Record Producer, ACL, CMDB, e-mail/inbound | `servicenow-review-server-side/references/product-artifacts.md` | Produto ou artefato específico da plataforma |
| Import Set, Transform/RTE, parser, stream, attachment, bulk | `servicenow-review-server-side/references/data-import-and-files.md` | Entrada/movimentação de dados e volume |
| Record Producer com `sys_data_source`, anexo e Import Set | `servicenow-review-server-side/references/record-producer-file-import.md` | Separar submissão, carga e transformação; validar APIs internas e operação |
| REST/SOAP, Scripted REST, MID/ECC, JDBC, credencial/webhook | `servicenow-review-server-side/references/integrations-and-web-services.md` | Integração externa |
| Logs, retry, lease, observabilidade, idempotência e replay | `servicenow-review-server-side/references/operations-and-observability.md` | Integração ou processamento operacional |
| Scope, ACL runtime, cache, crypto, deploy e rollback | `servicenow-review-server-side/references/runtime-security-and-delivery.md` | Quando houver risco de runtime ou entrega |
| API client/server/portal, escopo e alternativa | `servicenow-api-reference` | Ao selecionar uma API; confirmar assinatura na documentação da release alvo |
| Reuso, nomenclatura, decisões, padrões e overrides | `servicenow-review-project-standards` | Antes do design e novamente antes da entrega |

## Sequência por solução

### Widget Service Portal + backend

1. `servicenow-review-project-standards`: procurar widget, provider e Script Include reutilizáveis.
2. `servicenow-review-service-portal`: desenhar HTML/CSS/client/link/server/options.
3. Abrir no treinamento apenas o tema que resolve a dúvida conceitual.
4. Mover regra reutilizável para Script Include e validar com server-side.
5. Confirmar `$sp`, `spUtil`, REST e APIs escolhidas.
6. Validar performance de refresh, digest, payload e ACL.

### Automação ou integração server-side

1. Classificar o gatilho: síncrono, assíncrono, agendado ou evento.
2. Definir contrato, autorização, volume e idempotência.
3. Carregar performance/erros/segurança e somente o checklist do artefato.
4. Confirmar cada API no catálogo e na documentação da release.
5. Definir testes de falha, retry, concorrência e rollback.

### UI Page

1. Confirmar que Service Portal/UI Builder ou componente existente não atende melhor.
2. Aplicar ACL e `GlideRecordSecure`.
3. Separar Jelly/apresentação, client assíncrono e Processing Script.
4. Bloquear parâmetros não validados e evitar lógica pesada no template.

## Regras de composição

- Não carregue todos os checklists do server-side para um artefato pequeno.
- Aplique sempre: performance, contrato/erro e segurança.
- Aplique também o checklist específico da superfície.
- Se um arquivo de referência citar a doc oficial, confirme nela quando a assinatura ou o comportamento impactar a solução.
- Para dúvida entre regras conflitantes, use: release oficial > projeto confirmado > framework genérico > treinamento interno.

