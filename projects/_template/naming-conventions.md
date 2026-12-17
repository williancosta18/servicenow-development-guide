# Convenções de nomenclatura

> Padrão **proposto** (boas práticas gerais). Substituir/confirmar com o projeto — marcar cada item `Confirmado` quando validado.

| Item | Convenção proposta | Status |
|---|---|---|
| Escopo | `x_<empresa>_<app>` | A CONFIRMAR |
| Script Include | PascalCase, substantivo/serviço: `IncidentUtil`; Ajax: sufixo `Ajax` | A CONFIRMAR |
| Business Rule | `<Tabela> - <Quando> - <Ação>` (ex.: `Incident - Before - Set Priority`) | A CONFIRMAR |
| Client Script | `<Tabela> - <Tipo> - <Ação>` | A CONFIRMAR |
| UI Action / UI Policy | Verbo no infinitivo claro | A CONFIRMAR |
| Fix Script | `Fix - <TICKET> - <descrição>` | A CONFIRMAR |
| System Property | `<prefixo>.<módulo>.<nome>` (minúsculo, pontos) | A CONFIRMAR |
| Evento | `<prefixo>.<objeto>.<ação>` | A CONFIRMAR |
| Widget (`sp_widget`) | Nome legível + `ID` kebab/snake com prefixo do escopo | A CONFIRMAR |
| Option do widget | `snake_case` | Confirmado (treinamento SP) |
| Provider (`sp_angular_provider`) | camelCase p/ service/factory; kebab/camel p/ directive | A CONFIRMAR |
| CSS de widget | Classe raiz única do widget; BEM opcional | A CONFIRMAR |
| Variáveis JS | camelCase; constantes UPPER_SNAKE; funções privadas `_nome` | A CONFIRMAR |
| Logs | `[Fonte] mensagem` + source em `gs.info(msg, source)` | A CONFIRMAR |
| Descrição | Todo registro customizado com *Description* preenchida | Confirmado (Instance Scan/manageability) |
