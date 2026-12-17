# Registro de fontes

Consultadas em dezembro/2026. Release alvo: **Brazil**.

## Oficiais
| Fonte | URL | Uso |
|---|---|---|
| ServiceNowDocs (GitHub, 1 branch por release) | https://github.com/ServiceNow/ServiceNowDocs | Fonte primária para LLM (`llms.txt`, `markdown/`) |
| Índice llms.txt (brazil) | https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/llms.txt | Descoberta de publicações |
| Server API reference | `markdown/api-reference/server-api-reference/` (`api-server.md`) | Catálogo de APIs |
| Client API (g_form, GlideAjax...) | `markdown/api-reference/c_Glide*API.md`, `spUtilAPI.md`, `SPModal-API.md` | APIs client/portal |
| UI pages | `markdown/api-reference/scripts/r_UIPages.md` | Skill UI Pages |
| Client script best practices | `markdown/api-reference/scripts/client-script-best-practices.md` | Client scripts |
| Server scripting overview | `markdown/api-reference/scripts/server-side-scripting-overview.md` | Server-side |
| Business Rules | `markdown/api-reference/business-rules-classic/` | BR |
| GlideQuery | `markdown/api-reference/server-api-reference/GlideQueryGlobalAPI.md` | Performance/Optional/Stream |
| Service Portal | `markdown/platform-user-interface/service-portal/` | Widgets, providers, client reference, performance |
| Instance Scan | `markdown/platform-administration/instance-scan/` | Validador primário |
| Findings API | `markdown/api-reference/server-api-reference/FindingsAPI.md` | Checks custom |
| SDK Instance Scan guide | https://servicenow.github.io/sdk/guides/instance-scan-guide | Check types |
| Release notes/deltas | `markdown/delta-australia-brazil/` etc. | Mudanças entre releases |
| Docs (humano) | https://www.servicenow.com/docs | Leitura (SPA; não usar via fetch) |
| KB current.update() em BR | https://support.servicenow.com/kb?id=kb_article_view&sysparm_article=KB0715782 | Recomendação oficial |
| Scripts e automações server-side | `markdown/api-reference/scripts/`, `markdown/build-workflows/business-rules-classic/`, `system-events/`, `workflow-studio/`, `legacy-workflow/` | Automação, eventos, jobs, Flow/Workflow, processors |
| Integrações e web services | `markdown/api-reference/rest-api-explorer/`, `rest-apis/`, `web-services/`, `server-api-reference/` | REST/SOAP, Scripted REST, credenciais, MID/ECC, attachments |
| Import e ingestão | `markdown/integrate-applications/system-import-sets/` | Data sources, Transform Maps/RTE, parsers, concorrência |
| Segurança, runtime e delivery | `markdown/platform-security/`, `application-development/system-update-sets/`, `server-api-reference/`, `platform-administration/instance-scan/` | ACL/cross-scope, KMF, sandbox, deploy, scan |

## Internas
| Fonte | Local | Observação |
|---|---|---|
| Treinamento Service Portal (38 PDFs, slides ServiceNow Education exportados do Figma) | `...\Documents\Service Portal\Treinamento\` | AngularJS 1.5, Bootstrap 3.3.6 — **defasado**. Transcrito em `.github/skills/servicenow-service-portal-training/` (texto não extraível dos PDFs; leitura visual das páginas; verificar direitos de redistribuição antes de publicar) |

## Pendente de validar
- Nomes exatos dos checks de Instance Scan (listar na instância do projeto).
- Lista de métodos em `server-apis-core.md` (conferir por release).
