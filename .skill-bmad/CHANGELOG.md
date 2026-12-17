# Changelog

## 0.6.1 — Estrutura publicável e descoberta das skills
- Restaurados os caminhos esperados pelo Copilot: `.github/skills/` e `.github/copilot-instructions.md`.
- Restaurado o mini-BMAD em `.skill-bmad/` para que os workflows, templates e referências internas permaneçam resolvíveis.
- Completada a skill `servicenow-service-portal-training` com seu `SKILL.md` e os documentos de integração complementar ausentes.
- README atualizado com instalação, catálogo clicável, cópia para outros repositórios e validação.
- Removidas referências a caminhos locais da máquina e documentada a origem autorizada do material de treinamento.

## 0.6.0 — Desenvolvimento guiado por boas práticas
- Nova skill `servicenow-development-guide`: orquestra descoberta, reuso, design, implementação, validação e self-review antes da entrega.
- Especialistas existentes são reutilizados no desenvolvimento sem duplicar checklists; `servicenow-review-project-standards` agora também orienta reuso antes de criar.
- Adicionados roteamento por artefato, gate de validação, template de handoff e estratégia de progressive disclosure para evitar carregar o corpus completo.
- Benchmark inicial: 68 arquivos Markdown, 739.117 caracteres e aproximadamente 184.780 tokens por estimativa `chars / 4`; a leitura completa levou 129 ms localmente, mas análise de IA depende de contexto, modelo e código.

## 0.5.0 — Cobertura completa de server-side
- `servicenow-review-server-side` agora roteia explicitamente todas as superfícies server-side, com 6 checklists adicionais: automação/eventos (`AE-*`), artefatos de produto (`PA-*`), dados/importação/arquivos (`DI-*`), integrações/web services (`INT-*`), operação/observabilidade (`OPS-*`) e runtime/segurança/delivery (`RS-*`).
- Cobertura ampliada para Script Actions, eventos, jobs, Flow/Workflow, Catalog/Record Producer, UI Page processing, mail/inbound email, ACL, Import Sets/Transform/RTE, parsers/streams/attachments, REST/SOAP/Scripted REST, MID/ECC/JDBC, crypto/cross-scope, concurrency, idempotência, observabilidade, update set e rollback.
- Correções de alta confiança: lock owner com GUID; perda de linha de Import Set separada de OOM; dados sensíveis em log tratados como Critical. Lacunas da doc oficial marcadas `A CONFIRMAR`.

## 0.4.0 — Treinamento revisado contra a doc oficial + complementos AngularJS
- Os 36 temas da skill `servicenow-service-portal-training` ganharam a seção "Atualização oficial e complementos" (confirmado / divergências / complementos ServiceNow e AngularJS / impacto no review), baseada na release Brazil (docs até 2026-11).
- Novos guias: `d9-01-angularjs-complementos.md` (anti-padrões `NG1–NG35`) e `d9-02-boas-praticas-e-novidades-oficiais.md` (regras `SPX1–SPX38`).
- `servicenow-review-service-portal`: correções em CS2, CS4, LF3, O6, SS7 e SS13; novo `references/official-updates.md`. `servicenow-api-reference`: métodos `$sp` não documentados marcados `A CONFIRMAR`.
- Achado principal: a doc Brazil lida não informa a versão do AngularJS do portal (AngularJS está EOL desde jan/2022) — verificar `angular.version` na instância de cada projeto.

## 0.3.0 — Treinamento de Service Portal em Markdown
- Nova skill `servicenow-service-portal-training`: 37 temas do treinamento (8 dias) transcritos em `references/` + sumário e mapa de consulta; ligação com os checklists de `servicenow-review-service-portal`.
- Distribuição condicionada à autorização aplicável ao material (slides ServiceNow Education); revisar trechos marcados `[ilegível]`.

## 0.2.0 — Framework multi-projeto (pronto para repositório)
- Contexto de projeto separado do framework: `projects/_template/` (perfil, registro de reuso, nomenclatura, padrões, overrides de regras, decisões, histórico), `active-project.md` e `.gitignore` que protege contextos reais.
- `servicenow-review-project-standards` reescrita para carregar o projeto ativo; arquivos de conteúdo movidos para `projects/_template/`.
- Novo workflow `onboard-project`; `capture-project-knowledge` e `review-code` ajustados.
- Adicionados `README.md`, `CONTRIBUTING.md`, `.github/copilot-instructions.md` e `scripts/validate-skills.ps1`.

## 0.1.0 — Versão inicial
- Suíte ServiceNow Code Review: orquestrador, Service Portal, UI Pages, Server-side, API Reference (catálogo gerado de 448 entradas da release Brazil), Project Standards (starter).
- Mini-BMAD: 4 agentes, 4 workflows, 4 templates, registro de fontes.
- Base: ServiceNowDocs (branch `brazil`, docs `last_updated` até 2026-11), treinamento de Service Portal (PDFs).

### Pendências conhecidas
- Nomes exatos dos checks do Instance Scan do cliente (preencher em `project-patterns.md`).
- Confirmar assinaturas de métodos listados em `server-apis-core.md` contra a doc da release do projeto.
- Preencher `servicenow-review-project-standards` conforme descoberta.
