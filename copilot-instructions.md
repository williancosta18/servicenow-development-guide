# Instruções do Copilot para este repositório

- Este repositório é um **framework de skills** para desenvolvimento e code review ServiceNow. Para criar/implementar, use `servicenow-development-guide`; para revisão de código, use `servicenow-code-review`.
- Antes de desenvolver ou revisar, resolva o **projeto ativo** em `projects/active-project.md`; se não existir, proponha o onboarding (`.skill-bmad/workflows/onboard-project.md`).
- A documentação oficial da release alvo (ServiceNowDocs, branch `brazil`) vence o treinamento interno.
- **Nunca** grave dados de cliente (nomes, URLs de instância, sys_ids, credenciais, pessoas) fora de `projects/<slug>/`, e nunca em arquivos versionados do framework.
- Ao editar skills: `name` = nome da pasta, `description` com gatilhos, SKILL.md curto, detalhes em `references/`; rode `scripts/validate-skills.ps1`.
- Idioma: pt-BR; termos técnicos e código em inglês.
