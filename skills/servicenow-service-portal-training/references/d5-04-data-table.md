# Dia 5 · Cap. 9 — Data Table

## 6. Data Table

## Widget Record: Data Table and Fields

- Identifies where the Widget's Options Schema is stored
- **Instance [sp_instance]** is the default Data table
- **Fields** are the Options a Widget Instance can dynamically configure
- Identify **Fields** from the table to include in the Widget Instance Options dialog

> 📷 Imagem: formulário do Widget com Data table = "Instance [sp_instance]" e seletor de Fields (Available: Active, Additional options, JSON format, Application (+), Bootstrap class name, Bootstrap size, CSS, Class, Column (+), Created, Created by…; Selected: Title, Bootstrap color, Roles). Setas vermelhas ligam os campos selecionados (Title, Bootstrap color, Roles) às opções exibidas no diálogo "Instance" (Presentation: Title, Bootstrap color; Behavior: Roles).

- If a field does not exist, add additional Options using the **Options Schema**

More complex Widget Options are NOT configured on the *Instance [sp_instance]* table.

## Data Table: Instance [sp_instance]

- Widget Options do NOT communicate with one another

> 📷 Imagem: à esquerda, texto com a configuração; à direita, diálogo "Instance" (Other Options: Table name = Incident; Field names = campo em "Searching…") marcado com um grande X vermelho.
>
> Data table: **Instance [sp_instance]**
>
> Widget Options Schema
>
> | Label | Name | Type | Reference table |
> |---|---|---|---|
> | Table name | table_name | reference | Table [sys_db_obj] |
> | Field names | field_names | field_list | — |

- Creating the link between tables and fields can be done
  - Portal Administrator must manually enter the system names of tables and fields
  - Not a good User Experience (UX) for the Portal Administrator

In this example, a manually added Option called **Table name** (reference field pointing to the Table [sys_db_obj] table) has "Incident" set as its value. This information is NOT communicated to other fields, which means a manually added Option called Field names (field_list field) will not display the fields in the Incident table.

## Select a Data Table With More Options

- **Instance of/with** tables exist baseline to provide more complex Widget Options
- Open the Widget record
  1. Select the appropriate **Data table**
  2. Select the **Field(s)** to use as Options
  3. Configure additional Options using the Widget's **Options Schema**
- Manually added Options communicate with Options set in the **Field** field

> 📷 Imagem: campos do Widget com Data table = "Instance with Table [sp_instance_table]" e Fields = "Table".

> **CAUTION:**
> - Widgets on a Page do NOT recognize Data table changes
> - If you change the Data table of Widget, you must replace the Widget on the Page with the new version

In this example, the Widget record has the **Instance with Table [sp_instance_table]** set as its *Data table*. This table is extended from Instance [sp_instance] – which means it contains all of the fields from Instance [sp_instance] plus the added Table [table] field.

By identifying the **Table** field in the Fields field, the **Table** Option automatically appears on the Widget Instance Options dialog and can communicate with any manually added Options.

If a Platform Administrator identifies a specific table, manually adding Options of type **field_name** or **field_list** will reflect the fields in the identified table.

## Pontos-chave para code review (pt-BR)

- A Data table do widget define onde o Options Schema é armazenado; o padrão é Instance [sp_instance], e os Fields escolhidos viram opções configuráveis no diálogo da instância.
- Options adicionadas manualmente em sp_instance não se comunicam entre si (ex.: Table name não filtra os Field names); isso força o administrador a digitar nomes de tabelas/campos — má UX.
- Para opções mais complexas, usar tabelas baseline "Instance of/with" (ex.: Instance with Table [sp_instance_table]) e selecionar o campo (ex.: Table) em Fields; Options manuais do tipo field_name/field_list passam a refletir os campos da tabela escolhida.
- Atenção: widgets já colocados em uma página NÃO reconhecem mudança de Data table; é preciso substituir o widget na página pela nova versão.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_WidgetInstanceOptions.md` (last_updated 2026-09-10); `.../c_ConfigureWidgetInstances.md` (2026-09-10); `.../data-table-widget.md` (2026-09-10); `.../data-table-url-widget.md` (2026-09-10); `.../simple-list-widget.md` (2026-09-10); `.../widget-dev-guide.md` (2026-09-10); `.../general-guidelines-developing-widgets.md` (2026-09-10); `.../configure-widget-security.md` (2026-09-10); `api-reference/server-api-reference/SPWidgetAccessControlGlobalAPI.md` (2026-09-10); `api-reference/server-api-reference/c_GlideSPScriptableScopedAPI.md` (2026-09-10).

### ✅ Confirmado / atualizado na documentação oficial
- Cada widget colocado numa página cria um registro em **Widget Instances [sp_instance]** com: referência ao widget, referência à coluna da página e a configuração (campos pré-definidos + **Additional Options** em JSON) — c_ConfigureWidgetInstances.
- Dois caminhos para options (c_WidgetInstanceOptions): (1) **option schema** — valores em JSON no campo **Additional options, JSON format** de `sp_instance`; (2) **tabela de extensão** de uma tabela `sp_instance`, usada como **Data table** do widget.
- Para a tabela de extensão, a doc cita duas tabelas-base em *Extends table*: **Instance [sp_instance]** ("base instance fields") e **Instance with Table [sp_instance_table]** ("fields to display table data such as Table and Filter").
- Fluxo oficial: criar tabela (System Definition > Tables, *Extends table*) → adicionar colunas → no widget (Service Portal > Widgets) preencher **Data table** → ajustar o **Form Layout** da tabela (`<instance>/<tabela>.do`) → escolher no slushbucket **Fields** os campos que viram instance options. Roles: `admin` ou `sp_admin`.
- Tipos do option schema: String, Boolean, Integer, Reference, Choice, Field_list (depende da tabela), Field_name (depende da tabela), Glide_list — confirma que `field_list`/`field_name` dependem de uma tabela já definida (c_WidgetInstanceOptions).
- Uso de tabela permite qualquer tipo de campo ServiceNow, schema complexo e **busca/filtro das instance options** (c_WidgetInstanceOptions).
- Opções do widget baseline *Data table from instance definition*: Table, Filter, Fields, Maximum entries, Order by, Order direction, Title, Bootstrap color, Glyph, Link to this page (data-table-widget). O filtro é montado com *condition builder* via "open the widget instance in the platform".
- Para acesso por **guest**, a doc exige marcar **Public** tanto no widget *Data table from instance definition* quanto no *Data Table*; o *Data Table from URL definition* tem Title/Use Instance Title, Fields, Enable Filter, Link to this page e **não suporta Maximum entries** (data-table-url-widget).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide apresenta as tabelas "Instance of/with" como a solução para opções complexas. A doc atual **desencoraja o default**: "this method is more difficult to maintain than editing the option schema"; para evitar tabelas desnecessárias e **chamadas extras ao servidor**, edite o option schema e use tabela **apenas** quando precisar de opções complexas ou pesquisáveis.
- Slide diz "Options manuais não se comunicam" e que o admin teria de digitar nomes de tabela/campo. Consistente com a doc ("Field_list/Field_name depend on table"): a solução oficial é a tabela de extensão (ex.: `sp_instance_table` com Table) — nada a corrigir, mas a doc só nomeia `sp_instance` e `sp_instance_table` como bases; as demais (carousel/link/menu/vlist) não são citadas nos docs lidos (ver d5-05).
- O CAUTION "widgets na página não reconhecem mudança de Data table; substituir o widget" **não consta** nos docs lidos do Brazil (conhecimento do treinamento — A CONFIRMAR em instância).
- Slide cita "Platform Administrator" e "Portal Administrator" de forma intercambiável; a doc especifica as roles `admin` ou `sp_admin` para configurar option schema/tabela.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** a doc de Simple List mostra que opções ricas também podem vir de widgets baseline sem tabela própria no slide: Display field, **Secondary fields**, List page, Show even when empty, View, **Disable record watcher**, List body height, Image field, Rounded images, Hide footer, e **Enforce field-level Read ACLs on Filter query terms** (simple-list-widget).
- **ServiceNow:** quando a propriedade `glide.service_portal.enable_acls_for_encoded_query_in_list` = true, read ACLs são sempre aplicadas às condições do filtro do Simple List (simple-list-widget).
- **ServiceNow:** widgets públicos que aceitam o parâmetro de tabela devem ter a tabela em **Public Table Allow List** e chamar `new global.SPWidgetAccessControl().hasPublicAccess(options.table, $sp, options, input)` **antes** de `GlideRecord(options.table)`/`GlideRecordSecure(options.table)` (configure-widget-security).
- **ServiceNow:** `$sp.getValue(field)` / `$sp.getDisplayValue(field)` leem direto do `sp_instance`/`sp_portal`, útil para campos da tabela de extensão no server script (GlideSPScriptable).
- **ServiceNow:** limite de leitura configurável: `gr.setLimit(options.limit || 100)`; filtros em `recordWatch` reduzem chamadas ao servidor (general-guidelines).
- **AngularJS 1.x:** options chegam ao client como dado simples (`c.options`, read-only); um `Field_list` costuma ser string separada por vírgula, que precisa de `split(',')` antes de `ng-repeat` (formato: conhecimento geral — A CONFIRMAR). Use `track by` no `ng-repeat` de colunas dinâmicas para evitar recriação de DOM.

### 🔎 Impacto no code review
- **O:** justificar o uso de Data table ≠ `sp_instance`; se bastar um option schema, preferir o schema (Info/Minor — a doc recomenda explicitamente).
- **SS:** opções `table`/`fields` consumidas em `GlideRecord(options.table)` devem usar `GlideRecordSecure`, `setLimit` e, em widget público, `SPWidgetAccessControl` + Public Table Allow List (Major em widget público).
- **O/CS:** campos `field_list`/`field_name` só funcionam com a option de tabela correspondente definida; validar a ordem/dependência no schema.
- **Processo:** ao trocar a Data table de um widget já usado, reposicionar o widget nas páginas (regra do treinamento — validar na instância).
