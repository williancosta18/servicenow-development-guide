# Angular Providers, Dependencies, Options, Embedding, Eventos e Integrações

## Angular Providers (`sp_angular_provider`)
| # | Verificar | Esperado |
|---|---|---|
| AP1 | Tipo | `service`/`factory`/`directive`/`filter` coerente com o uso; nome único e descritivo |
| AP2 | Reuso | Código repetido em 2+ widgets vira provider (melhora performance e manutenção) |
| AP3 | Dependências | Campo *requires* correto; sem dependência circular |
| AP4 | Pureza | Sem acesso direto a DOM global; lógica testável; sem estado compartilhado perigoso |
| AP5 | Escopo | Provider no escopo certo; se usado em vários apps → Global (justificar) |
| AP6 | Injeção | Usar array/anotação de injeção quando minificado; sem `$scope` em services |

## Dependencies (`sp_dependency`)
| # | Verificar | Esperado |
|---|---|---|
| D1 | Mínimo necessário | Biblioteca realmente usada; preferir o que a plataforma já oferece (Lodash/Underscore, Bootstrap) |
| D2 | Origem | UI Script/Style Sheet local preferível a URL externa (CSP, disponibilidade, segurança) |
| D3 | Ordem | Campo **Order** correto (libs antes do código dependente) |
| D4 | Módulo Angular | Nome do módulo **exatamente** igual ao módulo da biblioteca |
| D5 | Page load | "Include on page load" só quando necessário (impacto em todas as páginas) |
| D6 | Versão | Versão fixa e documentada; sem libs com CVE conhecido |

## Option Schema / Demo Data / Data table
| # | Verificar | Esperado |
|---|---|---|
| O1 | Nome | `snake_case`; `label`, `hint`, `type`, `default_value`, `section` (Behavior/Data/Presentation/Other) |
| O2 | Parametrização | Valores que mudam por instância são options, não constantes no código |
| O3 | Tipos | Usar tipo adequado (string, boolean, integer, reference, choice...) |
| O4 | Demo Data | JSON válido e representativo para preview |
| O5 | Data table | Padrão `sp_instance`; usar `sp_instance_table` quando opções de tabela/campo se relacionam; extensões `_carousel`, `_link`, `_menu`, `_vlist`; trocar a tabela exige recolocar o widget na página |
| O6 | Leitura | No cliente tratar `options` como somente leitura (`c.options.x`); defaults devem ser definidos no **server script** (`options.x = options.x \|\| ...`) — a opção é `undefined` até ser configurada na instância; demo data serve só para preview |

## Embedding
| Cenário | Forma correta |
|---|---|
| Poucas options, estático | `<widget id="..." options='{...}'></widget>` no HTML |
| Dirigido pelo usuário | `spUtil.get(id).then(w => c.x = w)` + `<sp-widget widget="c.x">` |
| 3+ options conhecidas no servidor | `data.x = $sp.getWidget(id, opts)` + `<sp-widget widget="data.x">` |

## Comunicação entre widgets
- `$rootScope.$broadcast` (desce, não cancelável) / `$scope.$emit` (sobe) / `$on` (ouve).
- **Obrigatório**: guardar o retorno de `$rootScope.$on` e chamar em `$scope.$on('$destroy', deregister)`.
- Nome de evento namespaced (`meuapp.evento`); documentar payload; reaproveitar eventos base (ex.: `sp.update.breadcrumbs`).
- Alternativa simples: parâmetros de URL com `$location`.

## Integrações
| Local | Padrão |
|---|---|
| Cliente | `$http` para REST (`/api/now/table/...` ou Scripted REST) com tratamento de erro |
| Servidor | `sn_ws.RESTMessageV2` + service account, timeout, tratamento de status; roda síncrono antes de renderizar |
| Ambos (recomendado p/ externo) | Cliente chama `c.server.get()` → servidor chama o externo (evita CORS, carrega assíncrono) |
| Segurança | Sem secrets no cliente; nunca expor tokens em `data` |

## Portal / Page / Theme (quando revisados)
- Portal: URL suffix único (não usar "portal" nem sufixo CMS existente); homepage/404/KB/catálogo/login definidos; escopo (Application) correto.
- Page → Container → Row → Column (grid de 12) → Widget Instance; sem layout via CSS hack.
- Theme: header/footer e CSS comuns; estilos globais só aqui.
