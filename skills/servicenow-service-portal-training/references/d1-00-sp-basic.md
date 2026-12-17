# Dia 1 · Cap. 1 — Service Portal Basic

## 1. Service Portal Basic

### Service Portal:

- Visual way to transform the look and feel of ServiceNow
- Access any time from any device
- Greater user productivity and satisfaction
- Expert developers and beginners can configure Service Portal.

Service Portal is a portal framework that allows administrators to build a mobile-friendly self service experience for users. It interacts with parts of the ServiceNow platform, so users can access specific platform features using Service Portal. It is an alternative to the Content Management System(CMS) based on more modern technologies.

Check if the Service Portal application shows on your Application Navigator. If you don't have, enable the SP for Enterprise Service Management [com.glide.service-portal.esm] plugin.

## Pontos-chave para code review (pt-BR)

Conteúdo conceitual/de configuração; sem regra de código direta.

- Service Portal é um framework de portal mobile-friendly, alternativa moderna ao CMS, que interage com recursos da plataforma ServiceNow.
- A aplicação depende do plugin `com.glide.service-portal.esm` estar habilitado.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_ServicePortal.md` (last_updated 2026-09-10); `.../activate-service-portal.md` (2026-09-10); `.../exploring-service-portal.md` (2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../c_CMSAndSP.md` (2026-09-10); `.../unsupported-features-sp.md` (2026-09-10); `.../service-portal-roles.md` (2026-09-10); `.../sp-config-widgets.md` (2026-09-10); `.../widget-dev-guide.md`; AngularJS: https://raw.githubusercontent.com/angular/angular.js/master/README.md e https://raw.githubusercontent.com/angular/angular.js/master/CHANGELOG.md

### ✅ Confirmado / atualizado na documentação oficial
- Service Portal permite construir um portal self-service *mobile-friendly* para funcionários ou clientes; é uma feature da ServiceNow AI Platform **ativa por padrão** e interage com partes da plataforma (c_ServicePortal).
- Iniciantes e experts configuram portais: usuários menos técnicos usam o Branding Editor; avançados editam portais/páginas/widgets; experts usam o Widget Editor para escrever scripts e até criar *rich web applications* (c_ServicePortal).
- Service Portal é "alternativa ao CMS com tecnologias mais modernas": CMS usa Jelly + iFrames; Service Portal usa AngularJS, server-side JavaScript, HTML e CSS. **Scripts Jelly não funcionam no Service Portal** e construir widgets exige conhecimento de AngularJS (c_CMSAndSP).
- Em AngularJS, widgets são "essencialmente um superset de uma Angular directive" (sp-what-to-know).
- O papel exigido para configurar um portal é **admin** ou **sp_admin** (sp-what-to-know). `sp_admin` ("Service Portal administrator") contém `evam_admin`, `taxonomy_admin`, `search_application_admin` e `announcement_admin` (service-portal-roles).
- O plugin **Service Portal for Enterprise Service Management `[com.glide.service-portal.esm]`** instala: `com.glide.service-portal.knowledge-base`, `.service-catalog`, `.service-status`, `.config` (Configuration Pages), `.designer` e `.survey` (activate-service-portal).
- Service Portal é uma "camada de apresentação alternativa": nem toda feature da plataforma é estendida a ele — avaliar antes de investir (unsupported-features-sp).
- Tudo que se cria na página de configuração também existe como registro em tabela na UI da plataforma; as duas formas não são separadas (sp-what-to-know).

### ⚠️ Divergências, defasagens ou erros do treinamento
- Slide: "se não aparecer, habilite o plugin `com.glide.service-portal.esm`" × doc Brazil: o plugin é **ativo por padrão**; a ativação manual só se aplica se estiver inativo (via *Activate a plugin*). Não é erro, mas o passo raramente é necessário hoje.
- Slide trata o CMS como "alternativa" a ser substituída × doc: **ServiceNow continua suportando CMS** nas releases atuais e futuras; CMS e Service Portal são aplicações separadas e coexistem (c_CMSAndSP). Não há caminho de migração direto.
- Slide afirma "mobile-friendly" sem ressalvas × doc: o ambiente é *mobile-first*; client scripts de catálogo só podem usar APIs suportadas em mobile, e formulários têm **no máximo 2 colunas** (c_CMSAndSP).
- Slide não cita limitações: não suportados / sem planos — domain separation níveis 1–3 (só **Data only**), UI macros, formatters, UI actions marcadas como **Client**, embedded lists, @Mentions, click-through/pop-ups, embedded HTML fora de campos HTML, variáveis de catálogo em container aninhado, survey wizards, OpenFrame (unsupported-features-sp).

### ➕ Complementos (não cobertos no material)
- **ServiceNow:**
  - Os cartões "Get started" da doc oficial separam *Explore*, *Configure*, *Develop widgets*, *Improve SEO*, *Analyze* (Usage Insights) e *Reference*; SEO, AI Search e Usage Insights não existiam no material.
  - Roles adicionais: `announcement_admin`, `portal_analytics_admin` (cria settings de Usage Insights) e `portal_analytics_viewer` (somente leitura) (service-portal-roles).
  - Widgets da página de configuração (`/sp_config`) são **internos e não extensíveis**, vindos do plugin `com.glide.service-portal.config` (sp-config-widgets).
  - Embeddables (componentes UI Builder) permitem reutilizar componentes sem "AngularJS rebuild" (widget-dev-guide, citado em d1-02).
- **AngularJS 1.x:**
  - AngularJS é um framework estrutural onde HTML é a linguagem de template e *directives* ensinam sintaxe nova ao navegador (`{{}}`, repetição/visibilidade de DOM, forms/validação, eventos, componentes reutilizáveis).
  - **EOL:** o README oficial informa que o suporte ao AngularJS terminou em **janeiro/2022**; o último release do CHANGELOG é 1.8.3 (2022-04-07). A doc ServiceNow Brazil ainda usa "AngularJS" para widgets e **não** informa o número da versão embarcada (conhecimento geral AngularJS — A CONFIRMAR: o runtime do portal é uma versão 1.x própria da plataforma, sem receber patches da comunidade).

### 🔎 Impacto no code review
- Não reprovar por "usar AngularJS 1.x": é o modelo suportado pela doc para widgets; porém **não introduzir código Angular moderno** (`@Component`, TypeScript) nem Jelly em widgets (Info).
- Ao revisar migração CMS→SP: sinalizar uso de UI macros, formatters, UI actions *Client*, embedded lists e layouts >2 colunas como itens não suportados (Major — sustentado por unsupported-features-sp e c_CMSAndSP).
- Em ambientes com domain separation, o portal só suporta nível **Data only**; validar premissas do design (Major).
- Verificar se o desenvolvedor/revisor possui `admin` ou `sp_admin`; preferir `sp_admin` a `admin` ("avoid granting an admin role when more specialized roles are available") (Info).
- Relaciona-se a todos os eixos do `servicenow-review-service-portal` (SS/CS/H/LF/AP/D/O) apenas como contexto; sem regra de código direta.
