# HTML template (AngularJS), CSS/SCSS e i18n

## HTML / Angular

| # | Verificar | Esperado |
|---|---|---|
| H1 | Acesso a dados | `c.data.x`, `c.options.x` (via controllerAs); sem lógica complexa em expressões |
| H2 | One-time binding | `{{::options.title}}` para valores que não mudam |
| H3 | `ng-repeat` | Sobre **arrays**; `track by`; chaves iniciadas com `$` são ignoradas; ordem de objetos não é garantida; paginar/limitar listas grandes |
| H4 | `ng-if` vs `ng-show/hide` | `ng-if` remove do DOM (use p/ blocos pesados/condicionais raros); `ng-show` só alterna CSS |
| H5 | Filtros em `ng-repeat` | Evitar `filter`/funções pesadas reavaliadas a cada digest; pré-computar no controller |
| H6 | Funções no template | Evitar `ng-repeat="x in c.getList()"` (nova referência por digest) |
| H7 | Eventos | `ng-click`, `ng-change` chamando funções do controller; sem JS inline |
| H8 | Widget embutido | `<widget id="x" options='{...}'>` (poucas options) ou `<sp-widget widget="...">` |
| H9 | Acessibilidade | `aria-*`, `role`, `alt`, `label for`, foco visível, contraste; botões como `<button>` |
| H10 | Bootstrap 3.3.6 | Grid 12 colunas (`col-*`), componentes e utilitários Bootstrap 3; sem classes de BS4/5 |
| H11 | Ícones | Font Awesome da versão do portal; `aria-hidden` em ícones decorativos |
| H12 | Sem XSS | Usar `ng-bind`/interpolação (escapa); `ng-bind-html` só com conteúdo sanitizado (`$sce`/`$sanitize`) |
| H13 | Texto fixo | Usar `${Texto}` (i18n) — ver abaixo |

## CSS / SCSS

| # | Verificar | Esperado |
|---|---|---|
| C1 | Isolamento | Todos os seletores sob a classe raiz do widget (`.meu-widget { ... }`) — evita vazamento |
| C2 | Hierarquia de estilos | Bootstrap → Branding Editor/portal → Theme → Page → Container/Row/Column → Widget → Instance; colocar o estilo no **nível certo** |
| C3 | Variáveis | Usar variáveis SCSS/CSS do portal (`$brand-primary`, etc.) em vez de cores fixas |
| C4 | Especificidade | Sem `!important` desnecessário, sem IDs, sem estilo inline |
| C5 | CSS externo | Via **Style Sheet** vinculado ao Theme (ou dependency), não colado no widget |
| C6 | Responsivo | Grid/media queries; testar mobile |

## i18n

| # | Verificar | Esperado |
|---|---|---|
| I1 | Template/Client | `${Mensagem}` no HTML e no client script |
| I2 | Server | `gs.getMessage('Mensagem')` — melhor prática: buscar no servidor e fazer bind, pois aspas quebram `${}` no client script |
| I3 | Registro | Mensagens em `sys_ui_message`; chave estável; sem concatenar frases traduzidas |
| I4 | Datas/números | Formatar por locale (`spUtil.format`, `GlideDateTime` display) |
