# projects/ — Contextos de projeto

Aqui ficam os **contextos específicos de cada cliente/projeto** que serão avaliados. O framework (skills + `.skill-bmad`) é genérico e compartilhado; **o contexto do projeto é separado dele**.

```
projects/
├── README.md                 ← este guia (versionado)
├── active-project.example.md ← modelo do ponteiro de projeto ativo (versionado)
├── _template/                ← molde para novos projetos (versionado)
└── <slug-do-projeto>/        ← contexto real (NÃO versionado por padrão — ver .gitignore)
```

## Como criar o contexto de um novo projeto
1. Peça ao Copilot: *"Siga `.skill-bmad/workflows/onboard-project.md` para o projeto <nome>"* — ou copie manualmente `_template/` para `projects/<slug>/`.
2. Crie `projects/active-project.md` (copie de `active-project.example.md`) apontando para o `<slug>`.
3. Preencha aos poucos; tudo nasce como `A CONFIRMAR`.

## Conteúdo de cada projeto
| Arquivo | Para quê |
|---|---|
| `project-profile.md` | Perfil: cliente, escopos, releases, ambientes, stack, Instance Scan, contatos por **papel** |
| `shared-code-registry.md` | Código compartilhado que os devs podem/devem reutilizar |
| `naming-conventions.md` | Nomenclatura do projeto |
| `project-patterns.md` | Padrões, anti-padrões, checks customizados |
| `review-rules-overrides.md` | Regras do framework ajustadas/desativadas/adicionadas **para este projeto** |
| `decisions-log.md` | Decisões (ADR leve) |
| `review-history.md` | Reviews feitos e achados recorrentes (lições aprendidas) |

## ⚠️ Confidencialidade (importante)
Contexto de projeto pode conter informação do cliente. Por isso:
- O `.gitignore` **ignora `projects/*`** (exceto `README.md`, `_template/` e `active-project.example.md`). Nada de projeto é versionado por acidente.
- **Nunca** registrar: credenciais, tokens, sys_ids/URLs de produção sensíveis, dados pessoais, nomes de pessoas (use **papéis**: "Tech Lead", "Dono do módulo X").
- Para versionar o contexto de um projeto, use **um repositório privado separado** do projeto (ex.: clonar/colocar `projects/<slug>/` como repo próprio ou submódulo) com a aprovação do cliente/gestor.

## Como o Copilot usa
A skill `servicenow-review-project-standards` lê `projects/active-project.md`, carrega o `<slug>` indicado e aplica `project-profile` → `review-rules-overrides` → registro de reuso → padrões. Se não houver projeto ativo, ela avisa e propõe o onboarding.
