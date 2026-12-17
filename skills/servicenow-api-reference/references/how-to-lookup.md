# Como consultar a doc oficial (sempre a mais atual)

## ServiceNowDocs (GitHub oficial) — preferencial para LLM
- Repositório: https://github.com/ServiceNow/ServiceNowDocs — **uma branch por release** (`brazil` = mais recente; `australia`, `zurich`, `yokohama`). Só as 3–4 últimas existem.
- Índice: `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/llms.txt`
- Padrão de URL: `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/{branch}/markdown/{publicação}/{arquivo}.md`
- Frontmatter de cada arquivo: `title`, `product_area`, `last_updated`, `canonical_url`.
- **Não** buscar em servicenow.com/docs via fetch (SPA sem conteúdo para LLM) — use o markdown; o site é para leitura humana.

## Mapa de publicações úteis
| Tema | Caminho (`markdown/...`) |
|---|---|
| APIs server (global/scoped) | `api-reference/server-api-reference/` (índice: `api-server.md`) |
| APIs client (g_form, GlideAjax...) | `api-reference/` (`c_GlideFormAPI.md`, `c_GlideAjaxAPI.md`, `c_GlideRecordClientSideAPI.md`, `c_GlideUserAPI.md`, `spUtilAPI.md`, `SPModal-API.md`, `spAriaUtil-API.md`) |
| Scripting (visão geral, boas práticas) | `api-reference/scripts/` (`server-side-scripting-overview.md`, `client-script-best-practices.md`, `r_UIPages.md`) |
| Business Rules | `api-reference/business-rules-classic/` |
| Service Portal | `platform-user-interface/service-portal/` (`client-script-reference.md`, `angular-providers.md`, `analyze-page-performance.md`...) |
| Instance Scan | `platform-administration/instance-scan/` |
| Release notes / deltas | `release-notes/`, `delta-<a>-<b>/` (ex.: `delta-australia-brazil`) |

## Descobrir a API certa
1. Abrir `api-server.md` (lista todas, com tag *Scoped / Global / Both*).
2. Abrir o arquivo da classe (ex.: `c_GlideRecordScopedAPI.md` vs `c_GlideRecordAPI.md`).
3. Conferir `last_updated` e se há nota de *deprecated*.
4. Divergência que afete o projeto → registrar em `projects/<slug>/decisions-log.md`; que afete todos → corrigir a skill (ver `CONTRIBUTING.md`).

## Convenção de nomes de arquivo
`c_<Classe>API.md` = global · `c_<Classe>ScopedAPI.md` = scoped · `<Classe>BothAPI.md` / `<Classe>-Scoped-Global` = ambos · `GlideQueryGlobalAPI.md` (usar `global.GlideQuery` em scoped).
