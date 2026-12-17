# Runtime, segurança e delivery server-side — referência de review (Brazil)

## Escopo e uso

Use para decidir escopo/API, avaliar ACL e criptografia, preparar upgrade, executar scripts operacionais e promover mudanças. Aplicar primeiro **P**, **E**, **S** e o alinhamento com Instance Scan; esta referência adiciona controles específicos de runtime e delivery, sem duplicar checks existentes.

> Evidência limitada à documentação raw `ServiceNow/ServiceNowDocs`, branch `brazil`, consultada em 2026-12-16. Itens marcados **Boa prática geral** são recomendações, não afirmações explícitas da documentação.

## Cobertura

| Área | Verificação do reviewer | Evidência/referência |
|---|---|---|
| Application scope | `Accessible from`, `Caller Restriction`, target/source e operation mínimos | RCA + ARP |
| Cross-scope | Privilege necessário e aprovado no target; operation específica | `restricted-caller-access-privilege.md` |
| Protected records | Não contornar proteção Read-only/Protected; avaliar upgrade ownership | `c_ProtectingApplicationFiles.md` |
| API scoped/global | Título da API, namespace e assinatura da release; não mover código para Global por conveniência | API Reference Brazil |
| ACL | Usuário/role, operation, condição/script; não confiar apenas em `hasRole` | `ACL-access-checks.md`, **S1/S7** |
| Security manager | Confirmar contexto de usuário e path; API é Global | `GlideSecurityManagerAPI.md` |
| Cache/properties | Mudança rara; flush caro; valor tratado como string; private quando ambiente-específico | `t_AddAPropertyUsingSysPropsList.md` |
| Domain separation | Contexto do usuário/job e cache keys considerados; global properties/schema não separam por tenant | `bp-what-is-domain-separation.md` |
| Encryption | KMF ou `KMFCryptoOperation` com módulo configurado; `GlideEncrypter` legado | KMF + `GlideEncrypterAPI.md` |
| Credentials/secrets | Connections & Credentials/Secrets/alias; nunca código/property comum/log | **S5/S12** |
| Guarded/sandbox scripts | DSL/API permitidos, fase, exemption e Sandbox enabled | `guarded-script.md` |
| JavaScript mode | Compatibility/ES5/ES12 e regressões avaliadas antes do switch | `considerations-switching-javascript-mode.md` |
| Fix scripts | Purpose, idempotência, Before/Unloadable/Rollback, test em subprod | `t_CreateFixScripts.md`, `t_TestFixScripts.md` |
| Background scripts | Rollback/sandbox/scope e risco de produção explícitos | `c_ScriptsBackground.md` |
| Update sets | Preview, collision/missing object, commit log, back-out e risco de data loss | `system-update-sets/*.md` |
| ATF | Teste isolado e rollback; tabelas excluídas conhecidas | docs ATF |
| Instance Scan | Point/app/update set scan; update set scan lê versões atuais | `instance-scan/*.md` |
| Debug/observability | Script Debugger, Session Log/GSLog, scope debug, error correlation | `script-debug-overview.md` |
| Concurrency/locks | Sem API de lock inventada; usar evidência de jobs/record e observar mutex logs | `r_stats_slow_mutex.md` |

## Runtime e autorização

### Cross-scope privileges

- Restricted Caller Access (RCA) registra requests source-to-target. O privilege pertence ao target e controla scope, resource, target e event.
- ARP gera/gerencia `Cross Scope Privilege`: Tables suportam read/write/create/delete; Script Includes e script objects suportam execute.
- `Allowed`, `Requested` e `Denied` têm significados diferentes conforme tracking/enforcing. Não aprovar acesso amplo “scope-to-scope” se bastar source-to-target.
- Ao revisar: registrar source, target, operação, plugin/propriedade, status e dono do target. Acessos necessários devem ser mínimos e permanentes por justificativa de negócio (**S11**).

### Protected records e escolha de API

- Protection policy `Read-only` impede edição por cliente; só ServiceNow employee pode alterar a policy e então editar. `Protected` Script Include bloqueia visualização/alteração de propriedade intelectual conforme política.
- Reverter customização para baseline faz o arquivo herdar a nova policy. Não usar cópia paralela ou mudança de scope para contornar uma proteção.
- Usar API compatível com o título “Scoped”, “Global” ou “Scoped, Global”. Exemplo: `GlideSecurityManager` é Global; `SecretsAPI` é Scoped no namespace `sn_usg_ns`; `KMFCryptoOperation` funciona nos dois scopes, mas exige `sn_kmf_ns`.
- Não declarar API como disponível no scope sem abrir seu documento da release alvo. Quando o consumidor exige namespace global, escolher import/interface explícita, não mudar toda a classe para Global.

### ACL e Security Manager

- ACL é controle primário. `gs.hasRole` sozinho não substitui ACL (**S7**).
- Para saída ao usuário, preferir `GlideRecordSecure`, `canRead/canWrite/canCreate/canDelete` ou `GlideQuery.withAcls()` conforme **S1**.
- Em scripts administrativos de app, ACL scoped pode ser usado; se não houver scoped ACL, global ACL pode herdar apenas conforme propriedade/tabela `sys_scoped_admin_acl_inheritance`.
- `GlideSecurityManager.hasRightsTo(path, context)` avalia ACLs para o recurso. É API Global; revisar path e contexto, pois false/true não prova autorização da ação completa se houver outras camadas.

Exemplo oficial exato:

```javascript
var sm = GlideSecurityManager.get();
var grInc = new GlideRecord('incident');
var path = 'record/incident/read';

gs.info(sm.hasRightsTo(path, grInc));
```

## Cache, properties e domain separation

- Cada add/update de system property flusha cache para manter nodes sincronizados; a documentação estima custo alto de 1 a 10 minutos e alerta contra uso excessivo.
- Não usar `sys_properties` para configuração alterada mais de uma ou duas vezes por mês; usar custom table para configuração dinâmica.
- `gs.getProperty()` devolve `String`, inclusive propriedades true/false. Tratar conversão explicitamente (**Boa prática geral**).
- `Private` evita que uma property entre em update sets e previna overwrite entre ambientes. Não confiar em `Private` como secret vault; continuar aplicando **S5/S12**.
- `Ignore cache` evita apenas parte dos flushes e pode preservar valor anterior em outros caches; deve ser exceção documentada, nunca otimização padrão.
- Domain separation pode separar data, UI e business logic, mas system properties, schema global e outros padrões globais não são tenant-specific.
- Em cache customizado, a chave deve representar domínio/contexto autorizado quando o resultado for domain-sensitive. Confirmar suporte específico; Script Debugger documenta que runtime inclui cache keys na domain separation.
- Instance Scan não suporta plenamente domain separation: findings são visíveis conforme domínio do source record.

## Encryption, credentials e secrets

- Usar KMF/crypto module configurado, key, spec e Module Access Policy. `KMFCryptoOperation` exige `sn_kmf_ns` em scoped **e** global.
- `GlideEncrypter` está deprecated. Em Brazil:
  - novas instâncias Zurich+ vêm desativadas;
  - upgraded instances podem habilitar a compatibilidade;
  - quando permitido, usa AES256-GCM via KMF;
  - com `glide.security.glideencrypter.allow=false`, a chamada retorna `null`.
- Não criar novo código em `GlideEncrypter`, mesmo que uma upgraded instance ainda aceite a API.
- Secrets Management/Unified Secrets Gateway aplicam access policies antes de decriptar. `SecretsAPI` é para internal platform scripts/MID delivery; não é substituto geral de ACL ou store client-side.
- `SecretsAPI.getSecret()` colapsa falhas em `null`; auditoria detalhada, se habilitada, fica separada para evitar probing. Verificar `successful`/`failed` em `getSecrets()`.
- Connections & Credentials/aliases são o padrão para integrações. Credencial, token, chave privada ou senha em código, property normal, update set XML, attachment ou log é **Blocker S5/S12**.

Exemplo oficial exato de instância KMF:

```javascript
var op = new sn_kmf_ns.KMFCryptoOperation("global.sj_cm","SYMMETRIC_ENCRYPTION");
```

## Guarded scripts, sandbox e JavaScript mode

- Guarded script usa DSL restrita e lista de APIs permitidas. Não se aplica a Script Includes, que executam fora do sandbox, nem a client-side scripts.
- Scripts guest incompatíveis são rejeitados por default. Authenticated varia por instance origin e fase 1/2/3. Scripts só aparecem na lista quando a transação relevante executa.
- Script Include chamado por untrusted expression deve ter **Sandbox enabled**; lógica complexa fica no Script Include e o original chama uma expressão simples.
- Exemption encaminha o script para script sandbox evaluator e reduz a proteção; usar raramente, revisar periodicamente e remover após migração.
- Guarded Script exemption não é carregada em update set; migração requer export/import manual.
- “Developer Sandbox” é ambiente isolado de desenvolvimento, diferente de “script sandbox/guarded script”. Não confundir as proteções.
- Antes de trocar mode, testar Compatibility, ES5 ou ECMAScript 2021. Diferenças incluem strictness, `arguments`, semicolon, reserved words, constructors, date parsing e error behavior.
- Brazil atualizou o Rhino; regressões em ES12 podem aparecer mesmo sem mudança de código. Reexecutar ATF/scan e smoke crítico no mode alvo.

## Delivery: fix/background scripts

### Fix scripts

- Devem existir somente para data integrity/product stability em install/upgrade.
- Testar fora de produção; desenhar para reexecução sem sobrescrever/duplicar. O “previous fix script” não executa em updates subsequentes; admins podem rodar manualmente.
- `Unloadable` controla Customer Update records; `Before` altera timing no install/upgrade; `Record for rollback` registra execução para reversão.
- Definir blast radius, pré-condição, contagem, checkpoint e resultado. Long-running deve rodar em background e ser cancelável/observável (**Boa prática geral**; os docs fornecem Progress Workers/Cancel).
- Se customizar fix script OOB, a customização é aplicada somente em execução manual; o upgrade usa o fix script OOB.

### Background scripts

- “Scripts - Background” executa arbitrary server JavaScript. **Não executar free-form script de produção**, segundo a documentação.
- `Record for rollback?` cria contexto de recuperação; `Execute in sandbox?` impede insert/update/delete; `Execute as scriptlet?` amplia acesso à funcionalidade server-side/global.
- O script pode rodar como global sem acesso amplo quando não é scriptlet; confirmar a combinação exata na UI da release.
- VS Code e UI exigem `admin`; não é controle de qualidade. Promoção real deve ser fix script, update set/app packaging, ou migration mechanism auditável.

## Update sets, rollback, ATF e Instance Scan

### Update sets

1. Scan do update set.
2. Preview remote update set.
3. Resolver Missing Object, Collision, Uncommitted update, application scope e table delete/data-loss.
4. Revisar cada preview record; default `Proposed action` é Commit mesmo se a instância tiver update mais novo.
5. Commit somente sem problemas.
6. Revisar Commit log e unsafe edit warnings.
7. Planejar back-out antes do commit.

- Back-out cria delete updates no current set e pode causar data loss; record-level/dictionary são revertidos. Não fazer back-out do Default update set.
- Para mudanças em data, tabelas ou schema, considerar um update set corretivo em vez de back-out se este puder gerar dano maior.
- `Instance Scan` de update set examina versões **atuais** dos records afetados; não detecta issue que existia só na versão contida no update set.

### ATF e execução paralela

- ATF rollback não cobre todas as tabelas. E-mails, ECC Queue, history, progress workers, mutex, counters, logs, report stats e outros prefixos/tables listados ficam excluídos.
- Não modificar system tables, `sys_metadata` ou records existentes em testes; criar dados próprios. Resource conflicts devem ser mutually exclusive.
- Para domain-separated tests, definir domain no primeiro impersonation step.
- Não executar ATF em produção sem autorização formal; default é desabilitado por risco de corrupção/outage.
- Testes resilientes usam semantic queries (`getByRole`, `getByLabelText`, `findBy*`) em vez de IDs/CSS, quando forem UI tests.

### Observabilidade

- Para server-side: Script Debugger + Session Log; `script_debugger` e `log_debugger` têm permissões próprias.
- Debug application/scope ajuda a explicar troca de scope e cross-scope denial.
- Correlacionar execução por update set/fix script/run ID, tempo, contagem e erro; não logar secrets/PII/payload completo (**E6/S12**, **Boa prática geral**).
- Instance Scan é validador primário: Table, Column Type e Linter checks; point/app/update-set/full scan. Herdar severidade do finding.

## Tabela de alto risco

| ID | Severidade | Detecção | Padrão esperado/corretivo |
|---|---|---|---|
| RS-01 | Blocker | Cross-scope resource sem RCA/ARP aprovado ou blanket scope-to-scope | Privilégio mínimo source/target/operation, aprovado no target; teste `Denied/Requested` |
| RS-02 | Major | Confusão entre RCA e ARP, status esperado diferente | Documentar tracking/enforcing e ambos os mecanismos; teste runtime real |
| RS-03 | Blocker | Contorno de protected/read-only ou upgrade customização sem ownership | Respeitar policy; extensão suportada; não reverter proteção |
| RS-04 | Major | API Global usada em scoped/namespace errado | Escolher API documentada para scope/namespace; skill `servicenow-api-reference` |
| RS-05 | Blocker | Saída ao usuário sem ACL ou só `gs.hasRole` | Aplicar **S1/S7**, ACL e authorization tests por persona |
| RS-06 | Major | `sys_properties` muda frequentemente ou guarda secret | Custom table/Connections & Credentials/Secrets; propriedade private e sem valor secreto |
| RS-07 | Blocker | Cache global retorna dado de outro domínio | Chave por domain/context; remover cache não seguro; testes cross-domain |
| RS-08 | Blocker | Novo uso de `GlideEncrypter` | Migrar para KMF; confirmar módulos/MAPs/keys |
| RS-09 | Blocker | Secret bypassa ACL/consumer grant/MAP ou é logado | Usar gateway/alias; tratar null/failures sem expor segredo; auditar separadamente |
| RS-10 | Blocker | Guarded script rejeitado ou exemption permanente | Reescrever para DSL + Script Include Sandbox enabled; remover exemption |
| RS-11 | Major | Upgrade/JS mode sem teste de runtime | ATF + Script Debugger + Instance Scan no mode e patch alvo |
| RS-12 | Blocker | Fix script não idempotente, sem rollback/precondition/blast radius | Reexecutável, dry/count/check, rollback/compensação testada em subprod |
| RS-13 | Blocker | Free-form background script em produção | Não executar; usar release control/auditable script e mudança formal |
| RS-14 | Blocker | Commit update set com preview problem/collision ignorado | Resolver todos; revisar default Commit; scan/log/backup plan |
| RS-15 | Blocker | Back-out default ou reversão destrutiva sem data-loss analysis | Usar update corretivo quando mais seguro; validar table/dictionary/data |
| RS-16 | Major | ATF assume rollback total | Revisar excluded tables e limpar manualmente/isoladamente efeitos externos |
| RS-17 | Major | Scan update set tratado como validação do conteúdo histórico | Scan current versions + revisão do XML/diff quando aplicável |
| RS-18 | Major | Sem observabilidade ou log com PII/secret | Correlacionar IDs/contagens/tempos; aplicar **E6/S12** |
| RS-19 | Major | Uso de “mutex/lock” custom sem garantia documentada | Não inventar API/semântica; usar mecanismo suportado pelo fluxo e medir mutex/transactions |

## Locks, mutex e concorrência — sem overclaim

- Os docs Brazil fornecem evidência operacional de **slow mutex locks** e métricas (mutex name, average/execution count, stack trace, URL, fast lock no DB vs lock em record).
- Isso prova que mutex pode afetar performance e é observável, mas **não documenta** um contrato JavaScript público de `GlideMutex`, reentrância, fairness, timeout, prioridade, escopo por cluster/node ou liberação em exceção.
- Também não se deve presumir que write lock de um Concurrent Import Set se aplique a qualquer custom script.
- Padrão seguro: preferir APIs/flows oficiais com lock interno; manter transação curta; evitar I/O sob lock; idempotência/retry; mutual exclusion only quando o mecanismo específico estiver documentado (**Boa prática geral**).
- Se o requisito depender dessas semânticas, registrar como **A CONFIRMAR** com teste de concorrência, node/worker e patch da instância.

## Pontos version-sensitive — A CONFIRMAR

| Item | Confirmação necessária |
|---|---|
| Cross-scope | Plugins, RCA/ARP em tracking ou enforcing, source/target/resources gerados |
| API scope | Título/namespace/signature no raw Brazil; plugin que habilita a API |
| Guarded script | Fase atual, auto-advance, exemptions e APIs permitidas |
| JavaScript mode | Mode de app/script; patch do engine; regressões específicas dos Rhino commits Brazil |
| Domain | Nível de support do app/table; contexto de scheduled job/integration e cache keys |
| Property | `Ignore cache`, `Private`, role read/write e frequência real |
| Encryption | Módulos, specs, key rotation, MAP e autorização do caller |
| Secrets | Plugin/licença USG, `sn_usg_ns`, group/alias/consumer grants |
| Fix script | `Unloadable`, Before, rollback, run count, manual vs install/upgrade |
| Update set | App scope, colisions, data deletes, back-out viability, release gate |
| ATF | Tabelas excluídas, external side effects, mutual exclusion e execução em non-prod |
| Instance Scan | Check suites, active findings, limite de domain e versão atual em update set scan |
| Mutex/locks | Semântica pública não declarada; medir stack/tempo e confirmar mecanismo em patch/Support |

## Fontes oficiais raw — Brazil

| Tópico | Caminho raw oficial |
|---|---|
| ARP cross-scope | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/arp-cross-scope-privilege.md` |
| RCA | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/restricted-caller-access-privilege.md` |
| Protected files | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/c_ProtectingApplicationFiles.md` |
| Script protection | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/c_ScriptProtectionPolicy.md` |
| ACL scoped/global fallback | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/ACL-access-checks.md` |
| Security Manager | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/GlideSecurityManagerAPI.md` |
| Properties | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/t_AddAPropertyUsingSysPropsList.md` |
| Cache performance | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/platform-performance/instance-cache-performance-effects.md` |
| Domain separation | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/bp-what-is-domain-separation.md` |
| Alternatives to domain | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/bp-domain-separation-alternatives.md` |
| Debug scope/domain | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/domain-separation-script-debugging.md` |
| Guarded script | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/guarded-script.md` |
| Guarded allowed APIs | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/guarded-script-allowed-apis.md` |
| Incompatible guarded | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/incompatible-guarded-scripts.md` |
| JavaScript modes | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/considerations-switching-javascript-mode.md` |
| JavaScript engine Brazil | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/updates-javascript-engine.md` |
| KMF crypto API | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/KMFCryptoOperationBothAPI.md` |
| GlideEncrypter deprecated | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/GlideEncrypterAPI.md` |
| GlideEncrypter deprecation behavior | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/platform-encryption/glideencrypter-deprecation.md` |
| Secrets API | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/server-api-reference/SecretsAPI.md` |
| Secrets Management | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/exploring-secrets-management.md` |
| Connections & Credentials | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-security/connections-and-credentials/r-credentials.md` |
| Fix scripts | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/c_FixScripts.md` |
| Create fix script | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/t_CreateFixScripts.md` |
| Test fix script | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/t_TestFixScripts.md` |
| Background scripts | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/c_ScriptsBackground.md` |
| Preview update set | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/system-update-sets/t_PreviewARemoteUpdateSet.md` |
| Commit update set | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/system-update-sets/t_CommitAnUpdateSet.md` |
| Back out update set | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/system-update-sets/t_BackOutUpdateSet.md` |
| ATF overview | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/automated-test-framework-atf/automated-test-framework.md` |
| ATF design | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/automated-test-framework-atf/automated-test-framework-design-considerations.md` |
| ATF rollback exclusions | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/application-development/automated-test-framework-atf/atf-excluded-from-rollback.md` |
| Instance Scan | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/instance-scan/hs-getting-started.md` |
| Update set scan | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/instance-scan/hs-execute-update-set-scan.md` |
| Debugging scripts | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/api-reference/scripts/script-debug-overview.md` |
| Slow mutex | `https://raw.githubusercontent.com/ServiceNow/ServiceNowDocs/brazil/markdown/platform-administration/r_stats_slow_mutex.md` |
