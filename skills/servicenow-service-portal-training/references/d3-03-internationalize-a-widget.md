# Dia 3 · Cap. 5 — Internationalize a Widget

## Internationalize a Widget

- ServiceNow supports multiple languages
- Internationalize strings in a Widget using the
  - Syntax **${string}** client-side
  - **gs.getMessage("string")** method server-side
- Searches the **messages [sys_ui_message]** table and replaces the string with the translation

**HTML Template**

```html
<div>
  <p>${string}</p>
  <p>Not translated</p>
</div>
```

**Client Script**

```javascript
function() {
  var c = this;
  c.myObj = "${string}";
}
```

HTML

```html
<div>
  <p>{{c.myObj}}</p>
</div>
```

**Server Script**

```javascript
function() {
  data.myObj = gs.getMessage("string");
}
```

HTML

```html
<div>
  <p>{{c.data.myObj}}</p>
</div>
```

You can translate Widget Schema Options using the server script (e.g. `data.myObj = gs.getMessage(options.title);`

In some cases, the translation might have quotes or double quotes in it. That could lead to JavaScript errors if you are using the ${} syntax in the Client Script. It is considered best practice to fetch a translated message in the Server Script, then assign the value to a client-side Angular binding.

## Pontos-chave para code review (pt-BR)

- Strings de widget são internacionalizadas via `${string}` no cliente (HTML/Client Script) e `gs.getMessage("string")` no servidor; ambos consultam a tabela `sys_ui_message`.
- Opções do Option Schema podem ser traduzidas no Server Script (`gs.getMessage(options.title)`).
- Melhor prática: buscar a mensagem traduzida no Server Script e atribuí-la a um binding Angular no cliente, pois traduções com aspas/aspas duplas podem causar erros de JavaScript com `${}` no Client Script.
- Texto fixo sem marcação (ex.: "Not translated") não é traduzido.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_WidgetLocalization.md` (last_updated 2026-09-10); `api-reference/server-api-reference/c_GlideSystemScopedAPI.md` (2026-09-10); `api-reference/server-api-reference/sn_i18n.messageAPI.md` (2026-09-10); `platform-user-interface/service-portal/client-script-reference.md` (2026-09-10); `platform-user-interface/service-portal/general-guidelines-developing-widgets.md` (2026-09-10); `platform-user-interface/service-portal/css-directives-right-to-left-languages.md` (2026-09-10); `platform-user-interface/service-portal/mirror-portal-direction-right-to-left-languages.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `platform-user-interface/service-portal/language-switch-widget.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/expression (one-time binding) · https://docs.angularjs.org/guide/security · https://docs.angularjs.org/api/ng/directive/ngBindHtml (lidos via GitHub `angular/angular.js`, master).

### ✅ Confirmado / atualizado na documentação oficial
- `c_WidgetLocalization.md`: use `${}` ou `gs.getMessage()` nos campos **HTML Template**, **Client Script** ou **Server Script** para marcar strings para tradução; a busca é feita na tabela **Message `[sys_ui_message]`**. Escrever `${message}` é o atalho legível de `${gs.getMessage("message")}`.
- O texto dentro de `${...}` é a **chave em inglês** (ex.: `<p>${This message will be internationalized.}</p>`); texto sem marcação "will NOT be" traduzido.
- Nota oficial sobre aspas/aspas duplas em `${}` no Client Script ✔; a doc diz que o modo **mais seguro** ("safest way") é buscar no Server Script e atribuir a um binding Angular (o slide chama de "best practice").
- Server Script: `data.message = gs.getMessage("this message contains 'quotes'")` e, para opções do schema, `data.message = gs.getMessage(options.title)` ✔.
- `gs.getMessage(String id, Array args)` (GlideSystem Scoped): retorna a tradução no idioma corrente; **se não existir no idioma atual, devolve a versão em inglês; se a chave não existir na tabela, devolve o próprio id**. `args` (opcional) é uma lista usada por `java.text.MessageFormat` (ex.: `{0}`).
- `gs.getEscapedMessage(String id, Array args)` (Scoped): mesma busca, mas substitui caracteres especiais HTML por códigos (`&` → `&amp;`).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "`${string}` client-side / `gs.getMessage` server-side". A doc atual descreve `${}` **e** `gs.getMessage()` como válidos nos três campos (HTML, Client, Server); o slide é simplificação. Para o **HTML Template**, `${}` é o caminho documentado.
- Slide: "melhor prática… buscar no Server Script". A doc oficial usa o termo "safest way" (mais seguro) — a ressalva sobre aspas está confirmada; não há outra recomendação mais forte.
- A nota da doc do `gs.getMessage` cita `getMessageS(String, Object)` para escapar apóstrofos (`'`), mas a página do GlideSystem **Scoped** lista `getEscapedMessage(String id, Array args)` (escapa **HTML**, não apóstrofo de JS) e não lista `getMessageS` — inconsistência na doc; **não** presumir que `getEscapedMessage` resolve quebra de string JavaScript — A CONFIRMAR em teste.
- Nada no slide cobre idiomas RTL, mensagens com parâmetros nem desambiguação (ver complementos) — omissão, não erro.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - **API `sn_i18n.Message` (Global):** `sn_i18n.Message.getMessage(String code, String message, Map args)` — chave composta `code` + `message` (a `message` é o texto em inglês = campo `key` de `sys_ui_message`; usada como fallback se não houver tradução) com **parâmetros nomeados**, ex.: `sn_i18n.Message.getMessage("exampleCode","User {username} has been added as {role}",{username: user.name, role: user.role})`. `code` (até 255 chars) desambigua termos iguais (ex.: "open" verbo × status); recomendado usar o nome do escopo da aplicação. Sem plugin/role extra; os registros de `sys_ui_message` precisam existir com `key`, `code` e `language` coerentes.
  - `sn_i18n.Message.getMessageLang(code, message, args, language)`: traduz para idioma **específico**, independente da sessão (ex.: notificações multilíngues).
  - **Client-side:** a API `i18NV3.getMessage(String messageKey, Function callback)` está na lista de APIs suportadas (`client-script-reference.md`) para **client scripts/catalog client scripts** (Form/SC Catalog Item widget) — **não** para o client controller de widget, onde vale `${}` ou dados vindos do server.
  - **RTL:** em **Service Portal › Portals**, marcar **Support right-to-left languages** (requer idioma RTL ativo; role `sp_admin`/`admin`). Em widgets: mover `style` inline do HTML para o CSS do widget (conversão automática); usar seletores `[dir="rtl"]` ou `.rtl`; `$sp.isRTLEnabled()` no Server Script ou flag global `g_portal_isrtl` no Client Script; diretivas SCSS via interpolação (`#{"/*rtl:ignore*/"}`, `rtl:prepend`, `rtl:append`, `rtl:replace`, `rtl:insert`).
  - Widget OOB **Language Switch** permite ao usuário trocar o idioma da página (sem instance options).
  - `general-guidelines-developing-widgets.md`: "Wrap strings for translation in localization APIs"; usar variáveis SCSS e nomes de variáveis para cores.
- **AngularJS 1.x:**
  - `${}` é resolvido pelo ServiceNow (consulta `sys_ui_message`), **não** pelo AngularJS, cuja sintaxe é `{{ }}` (em que momento exato a substituição ocorre — conhecimento geral — A CONFIRMAR); atributos também podem ser marcados (o breadcrumb do slide d4-02 usa `aria-label="${Navigation breadcrumbs}"`).
  - Texto traduzido que não muda após o carregamento é candidato a **one-time binding** (`{{::c.data.title}}`), reduzindo watchers (guia de expressions).
  - Mensagem traduzida com HTML via `ng-bind-html` exige `$sanitize` (ngSanitize) ou valor confiado com `$sce.trustAsHtml`; sem isso lança exceção (doc do `ngBindHtml`). Se o SP disponibiliza ngSanitize por padrão — A CONFIRMAR. O guia de segurança do AngularJS alerta contra gerar templates no servidor com conteúdo controlado pelo usuário (risco de XSS).
  - Não concatene fragmentos traduzidos (`gs.getMessage('a') + x`): ordem de palavras varia por idioma; use placeholders (`{0}` / `{username}`).

### 🔎 Impacto no code review
- **I — Major:** string visível ao usuário (HTML, mensagens de erro, `spUtil.addErrorMessage`, `placeholder`, `aria-label`, `title`) sem `${}`/`gs.getMessage` (doc: "Wrap strings for translation in localization APIs").
- **I — Major:** `${}` no Client Script com texto que pode conter aspas → mover para `gs.getMessage` no Server Script + binding (nota oficial).
- **I — Minor:** concatenação de mensagens traduzidas em vez de `args`/placeholders; mensagens sem chave correspondente em `sys_ui_message` (fallback devolve o próprio id).
- **I/C — Minor:** CSS com `left/right` e estilos inline sem tratamento RTL quando o portal tem **Support right-to-left languages** ativo (usar `[dir="rtl"]`, `.rtl` ou `rtl:` directives).
- **SS — Info:** em app com muitos textos reutilizados/ambíguos, considerar `sn_i18n.Message.getMessage(code, message, args)`; não usar `getMessageLang` sem necessidade de idioma fixo.
