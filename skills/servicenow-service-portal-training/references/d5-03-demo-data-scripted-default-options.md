# Dia 5 · 8.2 Demo Data & Scripted Default Options

## Demo Data & Scripted Default Options

## Widget Record: Demo data

- Before Options are configured, they are **undefined**
- The **Demo data** field is **one strategy** for providing default values
- Provides visuals as Widgets are developed

> 📷 Imagem: registro do Widget "Cool Clock" com o campo Demo data preenchido (JSON abaixo) e, ao lado, o preview mostrando um relógio analógico com legenda "San Diego, CA".

```json
{"options":
    {
        "zone": "America/Los_Angeles",
        "title": "San Diego, CA",
        "c_color": "blue"
    }
}
```

Stored in JSON format.

## Scripted Default Options

- More complex Widget Options can be scripted
- Search an object for a value, if it is empty, search another object
- Example

```javascript
data.myProperty =
input.myProperty ||
$sp.getParameter('myProperty') ||
options.myProperty ||
'default value';
```

> 📷 Imagem: setas ligando cada linha do código a uma anotação:
> - `input.myProperty ||` → Check the input object for values, if it is empty
> - `$sp.getParameter('myProperty') ||` → Check this parameter for values, if it is empty
> - `options.myProperty ||` → Check the options object for values, if it is empty
> - `'default value';` → Use these values as a last resort

Example:

```javascript
data.table_name = input.table_name ||
$sp.getParameter('table_name') || options.table_name ||
'incident';

data.fields = input.fields || $sp.getParameter('fields') ||
options.fields || 'number,short_description,sys_updated_on';
```

## Pontos-chave para code review (pt-BR)

- Antes de configuradas, as Options são `undefined`; o campo Demo data (JSON no formato `{"options": {...}}`) é uma estratégia para fornecer valores padrão/visuais durante o desenvolvimento.
- Opções mais complexas podem ser definidas por script, encadeando fontes com `||`: `input` → `$sp.getParameter()` → `options` → valor default como último recurso.
- Padrão do material: `data.table_name = input.table_name || $sp.getParameter('table_name') || options.table_name || 'incident';`.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_WidgetInstanceOptions.md` (last_updated 2026-09-10); `.../general-guidelines-developing-widgets.md` (2026-09-10); `.../widget-api-reference.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../c_NestedWidgets.md` (2026-09-10); `.../c_ConfigureWidgetInstances.md` (2026-09-10); `.../cool-clock-widget.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10); `api-reference/server-api-reference/SPWidgetAccessControlGlobalAPI.md` (2026-09-10).

### ✅ Confirmado / atualizado na documentação oficial
- Antes de um valor ser definido na instância, a option aparece como `undefined`; a doc manda usar o **server script** para os defaults: `options.text_color = options.text_color || "blue"; options.maximum_entry_count = options.maximum_entry_count || 5;` (c_WidgetInstanceOptions).
- `options` é acessível no server script (`options.x`) e no client script (`c.options.x`); em `c.options` o objeto é **somente leitura** (widget-dev-guide).
- `input` = propriedades do client em `c.data`; o valor é `undefined` até o client chamar `c.server.update()` (widget-api-reference) e, no 1º render, a doc diz que `input` é indefinido na inicialização (widget-dev-guide). Na prática o `input.x ||` do slide cai para o próximo elo da cadeia no 1º render (se `input` é objeto vazio ou `undefined` no runtime: conhecimento geral — A CONFIRMAR; para segurança use `(input && input.x)`).
- **Demo data** é JSON no formato `{"options": {...}}` — confirmado indiretamente pelo exemplo oficial de `$sp.log`, que faz `JSON.parse(gr.getValue("demo_data"))` e lê `demo_data.options` (GlideSPScriptable).
- Diretriz oficial: o widget deve ter um **estado default** que oriente o admin quando não há options; demo data serve para demonstrar o widget e **fornecer dados no preview do Widget Editor** — "Demo data is not visible in the designer" (general-guidelines).
- `$sp.getParameter(name)`: lê a chave da query string **ou** do post body; retorna `Object`, e `null` se não houver request, JSON request ou widget (GlideSPScriptable). `$sp.getValue(field)` / `$sp.getDisplayValue(field)` leem o campo do registro `sp_instance` **ou** `sp_portal` do widget.
- Schema de options: os tipos disponíveis são String, Boolean, Integer, Reference, Choice, Field_list (depende da tabela), Field_name (depende da tabela) e Glide_list. Valores da instância ficam em JSON no campo **Additional options, JSON format** de `sp_instance`; o schema fica em JSON no campo **Option schema** de `sp_widget` (c_WidgetInstanceOptions).
- Ao embutir um widget, as options podem ser passadas em JSON no `<widget id="..." options='{...}'>` ou via `data.clockOptions` no server script (c_NestedWidgets).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: Demo data é "uma estratégia para fornecer valores default". Doc: demo data é para **preview no Widget Editor** (e demonstração); **não aparece no Designer**, portanto não substitui defaults reais em instâncias — default de produção deve estar no server script (ou no *default value* do option schema).
- Slide põe o default no objeto `data.myProperty`. A doc oficial padroniza o default **na própria `options`** (`options.x = options.x || ...`), o que mantém um único ponto de verdade; se o client lê `c.options.x`, o default precisa estar em `options` (propagação para `c.options`: conhecimento geral — A CONFIRMAR).
- O exemplo oficial de c_WidgetInstanceOptions mostra `(function() { ... })` **sem a invocação final `()`** — erro da doc; não copiar. O correto é `(function() { ... })();`.
- A cadeia `input || $sp.getParameter || options` do slide deixa o **usuário** (query string/`input`) sobrescrever a configuração do admin. Para `table_name` isso permite pedir qualquer tabela (ver Impacto no code review).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** o editor de option schema aceita **default value** por option (ex.: `zone` = `America/Denver` na doc), além de *hint* e *form section* (padrão "Other options") — c_WidgetInstanceOptions. Prefira default no schema para o que é valor fixo e script apenas para lógica.
- **ServiceNow:** exemplos de defaults do Cool Clock: Timezone padrão `America/Los Angeles`, Second hand color `red` (cool-clock-widget).
- **ServiceNow:** limites configuráveis por option, ex. `gr.setLimit(options.limit || 100)` (general-guidelines).
- **ServiceNow:** `Public` + **Public Table Allow List** (related list do widget) + `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` antes de `GlideRecord(options.table)`/`GlideRecordSecure(options.table)` — mesmos parâmetros da query (configure-widget-security; SPWidgetAccessControl API).
- **AngularJS 1.x:** `||` trata `0`, `false` e `''` como "vazio". Para options numéricas/booleanas, prefira checagem explícita: `options.max = (typeof options.max === 'undefined') ? 5 : options.max;` (JavaScript puro).
- **AngularJS 1.x:** no client, não mute `c.options` (read-only); copie com `angular.copy(c.options)` se precisar alterar (conhecimento geral AngularJS — A CONFIRMAR).

### 🔎 Impacto no code review
- **SS:** default de option deve ser definido em `options.x = options.x || ...` (ou no schema); verificar que o IIFE é invocado `})();`. Cuidado com `||` em options booleanas/numéricas (`false`/`0` válidos). Severidade: Minor.
- **SS/O:** `table_name`/`table` vindos de `input` ou `$sp.getParameter()` sem validação permitem ler tabelas arbitrárias (a doc exige `SPWidgetAccessControl.hasPublicAccess` + Public Table Allow List para widgets públicos que aceitam tabela por parâmetro). Exigir allow-list/ACL e `GlideRecordSecure`; widget público: Major (sustentado por configure-widget-security).
- **O:** options com valor fixo → *default value* no schema; revisar tipo correto (`Field_list`/`Field_name` dependem de tabela).
- **H/CS:** widget sem options deve renderizar estado default informativo (general-guidelines); não depender de demo data em produção (Info).
