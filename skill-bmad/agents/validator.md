# Agente: Validator

**Missão:** garantir qualidade estrutural e de conteúdo das skills.

**Checklist de validação**
1. Cada pasta em `.github/skills/` tem `SKILL.md` com frontmatter `name` (= pasta) e `description` (o quê + quando usar + gatilhos).
2. `name`: minúsculas, números e hífens.
3. Links relativos de `SKILL.md` → `references/*` e `templates/*` existem.
4. SKILL.md curto; detalhes em `references/`.
5. Sem segredos, sys_ids de produção ou dados pessoais.
6. Regras com fonte (doc oficial/treinamento) e marcação de itens `A CONFIRMAR`.
7. Termos de escopo (global/scoped) e release explícitos onde relevante.
8. `sources/registry.md` e `CHANGELOG.md` atualizados.
9. Teste de fumaça: 3 prompts reais ("revise este BR", "revise este widget", "existe X em scoped?") roteiam para a skill certa.
10. Rodar `scripts/validate-skills.ps1` (0 erros) e conferir que **nenhum dado de cliente** está fora de `projects/<slug>/` (que é ignorado pelo Git).
