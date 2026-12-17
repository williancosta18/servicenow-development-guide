# Questionário de onboarding de projeto

Use em conversa com Tech Lead/Arquiteto/Admin. Registre as respostas em `projects/<slug>/` (arquivo indicado). Em dúvida, deixe `?`.

## 1. Plataforma → `project-profile.md`
- Qual release da instância? Doc de referência?
- Quais apps/escopos (`x_...`)? Global é permitido? Prefixo oficial?
- Quais produtos/plugins estão ativos? GlideQuery (`com.sn_glidequery`) disponível?
- Quais portais (Service Portal, Employee Center, UI Builder)? Sufixos?
- Quais tabelas têm grande volume? Há particionamento/archive/table cleaner?

## 2. Entrega → `project-profile.md`
- Ambientes e mecanismo de promoção (update set, source control, SDK/Fluent)?
- Quem revisa/aprova? Existe checklist de PR? DoD?
- Há janela de deploy e rollback padrão?

## 3. Qualidade → `project-profile.md`, `review-rules-overrides.md`
- Instance Scan: suites obrigatórias, limites aceitos, exceções aprovadas?
- Checks customizados do cliente? Linter/ESLint/Prettier?
- ATF: suites obrigatórias?

## 4. Reuso → `shared-code-registry.md`
- Existem Script Includes base (logger, datas, integração, ACL helper, util de grupo/usuário)?
- Widgets base/Providers/UI Scripts compartilhados? Tema do portal?
- Flow Actions/Subflows reutilizáveis? Connection & Credential Aliases?
- O que **não** deve ser reutilizado (deprecated, legado)?

## 5. Convenções → `naming-conventions.md`, `project-patterns.md`
- Nomenclatura de BR, SI, Client Scripts, Fix Scripts, propriedades, eventos, widgets.
- Padrão de logging e de tratamento de erro? Mensagens/i18n?
- Padrões de segurança (roles, ACL, `GlideRecordSecure`) e de integração (retry, timeout)?

## 6. Histórico → `decisions-log.md`, `review-history.md`
- Decisões arquiteturais importantes? Débitos técnicos conhecidos?
- Problemas recorrentes de qualidade nos últimos releases?
