# Dia 1 · 1.5 Architecture

## Architecture

> 📷 Imagem: diagrama "Service Portal's Architecture" — "The Portal Record identifies the Portal's homepage". Barra lateral "Service Portal"; URL `http://yourdomain.service-now.com/sp` aponta para o "Portal record"; abaixo, a "Homepage". O Portal record aponta para: URL suffix, Theme, Data Sources, Main Menu, Logo, Default Pages (Default Pages liga à Homepage).

The Page indentified in the homepage in the homepage field of the Portal record automatically opens. If this field is blank, the default Portal's Homepage opens

> 📷 Imagem: diagrama "Service Portal's Architecture" — "Widgets are used to display custom content on a Page". Mesmo diagrama anterior, com a Homepage contendo três "Widget Instance" que apontam para dois "Widget" (duas instâncias apontam para o primeiro Widget e uma para o segundo).

When a Widget is added to a Page it becomes an instance of that widget, meaning you can configure the Widget Instance Options to have it look and behave as needed.

## Pontos-chave para code review (pt-BR)

- O registro do Portal (URL suffix, Theme, Data Sources, Main Menu, Logo, Default Pages) define a homepage; se o campo homepage estiver em branco, abre a homepage padrão do portal.
- Widget adicionado a uma página vira uma instância do widget; o comportamento/aparência por instância é ajustado via Widget Instance Options (não duplicar o widget para variações configuráveis).
- Um mesmo widget pode ter várias instâncias em páginas diferentes, então alterações no widget afetam todas as instâncias.

## Atualização oficial e complementos (revisão 2026-12-16 · release Brazil)

> Fontes: `platform-user-interface/service-portal/c_CoreConcepts.md` (last_updated 2026-09-10); `.../create-a-portal.md` (2026-09-10); `.../assign-portal-homepage.md` (2026-09-10); `.../c_ConfigureWidgetInstances.md` (2026-09-10); `.../service-portal-widgets.md` (2026-09-10); `.../sp-what-to-know.md` (2026-09-10); `.../c_WidgetInstanceOptions.md` (2026-09-10); `.../widget-user-criteria.md` (2026-09-10); `.../configure-widget-loading-order.md` (2026-09-10); `.../embeddables-service-portal.md` (2026-09-10); `.../c_ServicePortal.md` (2026-09-10); `.../reroute-page.md` (2026-09-10). AngularJS: https://docs.angularjs.org/guide/providers e https://docs.angularjs.org/guide/directive (fonte ngdoc no GitHub angular/angular.js).

### ✅ Confirmado / atualizado na documentação oficial
- Fluxo de resolução (c_CoreConcepts): a URL é lida, o **suffix** escolhe o portal (tema + configurações) e o framework carrega a homepage configurada, *a menos que a URL traga um `id` de página*. O portal é "um grupo de páginas ligadas por page IDs".
- Campos do registro de portal documentados: **Title, URL suffix, Homepage, KB home page, Login page, Logo, Icon, Default, Application, 404 page, Catalog home page, Catalog category home page, Main menu** (refere `sp_instance_menu`), **Theme** (refere `sp_theme`, "o nível mais baixo de configuração de estilo"), **Quick start config, CSS variables, Inactive**.
- **URL suffix** deve ser único e evitar palavras reservadas como `portal` e `cms` (create-a-portal).
- Homepage: qualquer página de `sp_page` pode ser homepage (assign-portal-homepage; role `sp_admin` ou `admin`).
- Cada widget adicionado a uma página gera um registro em **`sp_instance`** com: referência ao widget, referência à **coluna** da página onde está e a configuração (campos do formulário + campo **Additional options, JSON format**).
- Editar o widget afeta todas as instâncias; alterações feitas na instância afetam só ela (service-portal-widgets).
- Instâncias herdam lógica do template base, client script, server script e, "dependendo do widget", CSS (c_CoreConcepts).
- Widgets "sem informação por padrão" só aparecem na página depois de configuradas as opções da instância.

### ⚠️ Divergências, defasagens ou erros do treinamento
- O diagrama cita **"Data Sources"** e **"Default Pages"** no portal record. Nenhum dos dois consta na tabela de campos do portal na doc Brazil; o equivalente atual é o conjunto *Homepage / KB home page / Login page / 404 page / Catalog home page / Catalog category home page*. Tratar "Data Sources" como terminologia legada.
- "Se o campo homepage estiver em branco, abre a homepage padrão do portal": a doc não descreve o comportamento do campo vazio (apenas que **Default** = "portal a usar como portal principal"). (conhecimento do treinamento — A CONFIRMAR)
- A doc define **Homepage** como "página que os usuários veem primeiro após o login" — não é a única forma de entrada (URL com `?id=` abre qualquer página).
- sp-what-to-know afirma que páginas "não têm relação definida com registros de portal, simplesmente existem" — o diagrama sugere vínculo portal→página; o vínculo real é apenas por page ID/homepage/menus.

### ➕ Complementos (não cobertos no material)
- **ServiceNow:** Service Portal é recurso da plataforma "ativo por padrão" (c_ServicePortal).
- **ServiceNow:** o portal também controla autenticação e experiência: *Use portal-specific authentication*, *Enable local login*, *Portal Identity Providers* (Okta, Microsoft Azure), *Enable favorites*, *Support right-to-left languages*, *Hide portal name*, *Enable AIS* / *Search Application* / *Search Results Configuration* (AI Search).
- **ServiceNow:** **User criteria** pode ser aplicada a página, widget ou instância (**Who Can View / Who Cannot View**); exige o plugin `com.glide.service-portal.user-criteria` e a propriedade `glide.service_portal.user_criteria_enabled = true` (widget-user-criteria).
- **ServiceNow:** widget pode ter **carregamento adiado** (ordem *Viewport* ou *Parallel*, por tipo de dispositivo, com placeholder/skeleton) — configure-widget-loading-order.
- **ServiceNow:** na página renderizada, **CTRL+right-click** no widget abre o *widget context menu* (Instance options, Widget Options Schema, Widget in Editor, *Log to console: $scope.data* etc.), visível só com `admin`/`sp_admin`.
- **ServiceNow:** *Embeddables* (componentes UI Builder) podem ser incorporados em páginas do portal via serviço AngularJS `spEmbeddables`, sem reconstruir em AngularJS (embeddables-service-portal).
- **AngularJS 1.x:** cada widget na página é uma instância de diretiva com seu próprio controller; **services/factories são singletons** ("All services in AngularJS are singletons") — por isso o estado compartilhado entre instâncias/widgets deve ficar em um Angular Provider, não em variáveis de controller. Diretivas com **isolate scope** (`scope: {}`) não herdam o scope do pai, evitando acoplamento entre instâncias.
- **AngularJS 1.x:** AngularJS está **EOL desde jan/2022** (https://docs.angularjs.org/misc/version-support-status). A doc Brazil do Service Portal não declara a versão do AngularJS usada; cita apenas "AngularJS" e "Twitter Bootstrap" como tecnologias base (sp-what-to-know).

### 🔎 Impacto no code review
- Variação de comportamento/aparência entre usos do mesmo widget deve usar **option schema** (O) e `options.x = options.x || default` no server script (SS), nunca clonar o widget ou duplicar HTML.
- Estado que precisa ser compartilhado entre instâncias/widgets → Angular Provider (AP), não `$rootScope`/variável global (CS). (Severidade sugerida: Minor/Major conforme impacto; a doc apenas recomenda.)
- Referências a páginas em widgets usam **page ID** fixo; para trocar o destino sem clonar widgets base, a doc prevê **Page Route Map** `[sp_page_route_map]` (campos *Route from/Route to/Active/Roles/Order*; não redireciona o `id` na URL) — preferir isso a clonar widget só para trocar page ID.
- Pergunta de review: a instância depende de opções obrigatórias? Sem opções, o widget fica em branco (diretriz oficial: fornecer estado padrão/demo data) — Info/Minor.
