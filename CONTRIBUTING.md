# Como contribuir

## O que vai no framework (este repo) × o que vai no projeto
| Vai para o **framework** | Vai para o **projeto** (`projects/<slug>/`, privado) |
|---|---|
| Regra válida para qualquer projeto ServiceNow | Convenção/regra específica do cliente |
| Correção de API/escopo/release | Código compartilhado do cliente, decisões, histórico |
| Novo template, workflow, checklist | Perfil, ambientes, checks de scan do cliente |

**Regra de ouro:** nenhum dado de cliente (nomes, URLs de instância, sys_ids, credenciais, pessoas) no framework.

## Fluxo
1. Branch: `feat/<tema>` · `fix/<tema>` · `docs/<tema>`.
2. Alterar skills seguindo `.skill-bmad/agents/skill-architect.md` (SKILL.md curto; detalhes em `references/`; regras com ID, "errado/correto" e fonte).
3. Rodar `pwsh ./scripts/validate-skills.ps1` (sem erros).
4. Atualizar `.skill-bmad/CHANGELOG.md` (e `sources/registry.md` se mudou fonte/release).
5. PR com: o que mudou, por quê, fonte oficial (URL/arquivo + release) e exemplo de review afetado.
6. Revisão por pelo menos 1 par (ideal: 1 dev ServiceNow sênior).

## Convenções
- Skill: pasta `servicenow-<função>-<área>`; `name` = pasta; `description` com o que faz **e** quando usar.
- Idioma: pt-BR no texto; termos técnicos e código em inglês.
- Severidades: Blocker · Major · Minor · Info.
- Regra incerta → marcar `A CONFIRMAR` até validar na doc oficial.
- Versionamento (SemVer) em `.skill-bmad/config.md`: MAJOR = mudança de estrutura/roteamento; MINOR = nova skill/checklist; PATCH = correções.

## Atualização por release do ServiceNow
Executar `.skill-bmad/workflows/update-from-docs.md`.
