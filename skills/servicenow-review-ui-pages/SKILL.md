---
name: servicenow-review-ui-pages
description: Revisão de código ServiceNow UI Pages (sys_ui_page) - HTML/Jelly, Client Script, Processing Script, UI Macros, parâmetros sysparm_, ACL ui_page, páginas de alto risco e uso de GlideRecordSecure. Use ao revisar UI Page, Jelly (g:evaluate, g:ui_form), dialogs e processadores.
---

# ServiceNow Review — UI Pages

Fonte oficial: *UI pages* (`api-reference/scripts/r_UIPages.md`, release Brazil) e boas práticas de client script (`client-script-best-practices.md`).

## Anatomia
**Name** (sem espaços; URL = `<escopo_>nome.do`) · **Direct** (sem HTML/CSS/JS comuns) · **HTML** (Jelly/XHTML) · **Client Script** (navegador) · **Processing Script** (servidor, no submit de `g:ui_form`/`g:form`) · **Access Controls** (ACL `ui_page`/`read`).

## Checklist

| # | Verificar | Esperado |
|---|---|---|
| U1 | **ACL** | Existe ACL (`type=ui_page`, `operation=read`, name = nome da página) com role adequada; página pública (`sys_public`) só com justificativa |
| U2 | **GlideRecordSecure** | No HTML e no Processing Script usar `GlideRecordSecure` (ou checar `canRead/canWrite`); `GlideRecord`/`GlideDBQuery` gera mensagem de *high risk* |
| U3 | **Página de alto risco** | Sem ACL, pública, ou GlideRecord no lugar de GlideRecordSecure → tratar como 🟠/🔴 |
| U4 | **Parâmetros URL** | `sysparm_*` viram variáveis Jelly; validar/sanitizar; **nunca** passar client script por URL (propriedade `glide.security.disable_ui_pages_sysparm_client_script` deve manter `true`) |
| U5 | **Variável `sys_id`** | Reservada (id da própria UI Page) → usar `sysparm_id`/outro nome |
| U6 | **Escape/XSS** | Escapar saída de dados do usuário (`${JS:...}`, `${HTML:...}`/`GlideStringUtil.escapeHTML`); evitar `<g:no_escape>` com input |
| U7 | **Jelly com lógica pesada** | Não executar queries grandes em `g:evaluate`; `setLimit`; mover regra para **Script Include** |
| U8 | **Client Script** | Código em funções (sem globais); sem DOM frágil; usar GlideAjax assíncrono; sem `GlideRecord` síncrono |
| U9 | **Processing Script** | Validar todas as entradas do form; try/catch; mensagens ao usuário; redirecionar corretamente (`response.sendRedirect`) |
| U10 | **Escopo** | O exemplo de `GlideSession.get().getStack().bottom()` só vale p/ Global; em scoped usar alternativa documentada |
| U11 | **Processors** | *Custom processors* são **deprecated** → usar **Scripted REST API** |
| U12 | **Segurança da propriedade** | `glide.script.ui_page.customer_scoped.security_msgs_enabled` mantém mensagens de segurança ativas |
| U13 | **Reuso** | Macros/Jelly repetido → UI Macro/Script Include compartilhado |
| U14 | **Moderno** | Para UI nova, avaliar **Service Portal widget**/UI Builder em vez de UI Page (registrar como Info) |
| U15 | **Performance** | Evitar listas sem limite, `g:evaluate` aninhado em loop, imagens/CSS pesados inline |
| U16 | **Acessibilidade e i18n** | `getMessage`/`${gs.getMessage()}`, labels, aria |

## Padrão seguro (exemplo)

```xml
<j:set var="jvar_user_id" value="${sysparm_user}" />
<g:evaluate>
  var roles = [];
  var uid = '${JS:jvar_user_id}';
  if (/^[0-9a-f]{32}$/.test(uid)) {
    var gr = new GlideRecordSecure('sys_user_has_role');
    gr.addQuery('user', uid);
    gr.setLimit(200);
    gr.query();
    while (gr.next()) roles.push(gr.getDisplayValue('role'));
  }
</g:evaluate>
```

> Reporte usando o template do orquestrador (`servicenow-code-review`). APIs duvidosas → `servicenow-api-reference`.
