# Descoberta e design

## Brief mínimo

Antes de implementar, normalize o pedido nesta tabela. Use `?` em lacunas sem inventar resposta.

| Dimensão | Pergunta | Saída |
|---|---|---|
| Resultado | O que muda para o usuário ou processo? | Critério de aceite observável |
| Atores | Quem inicia, consulta, aprova ou recebe? | Papéis e canais |
| Autorização | Quem pode ler, criar, alterar, executar ou operar? | ACL/role/criteria |
| Dados | Quais tabelas, campos, origem, retenção e sensibilidade? | Modelo mínimo |
| Escala | Volume inicial, concorrência, pico e crescimento? | Limites, lote, paginação |
| Experiência | Portal, UI Builder, formulário, catálogo, workspace ou API? | Superfície escolhida |
| Plataforma | Release, app scope, plug-ins e ambiente? | Compatibilidade |
| Integrações | Entrada/saída, contrato, dono, SLA e falhas? | Contrato e operação |
| Entrega | Update set, Source Control, Application Repository ou outro? | Plano de pacote |
| Qualidade | Testes, Instance Scan, Performance Analyzer e DoD? | Evidências exigidas |

## Ordem de decisão de reuso

1. Capacidade nativa ou configuração existente.
2. Componente base/plataforma que atenda ao requisito.
3. Código compartilhado registrado em `projects/<slug>/shared-code-registry.md`.
4. Widget/Provider/Script Include reutilizável da mesma aplicação.
5. Embedding/extension sem duplicar implementação.
6. Clone com justificativa e plano de manutenção.
7. Componente novo.

Cada desvio deve responder: por que as opções anteriores não servem e qual é o custo de manutenção.

## Escolha da superfície

| Necessidade | Preferência inicial | Evitar |
|---|---|---|
| Processo padrão suportado pela plataforma | Configuração/Flow/Data Model | Script customizado |
| UI de portal legado/AngularJS já adotado | Widget Service Portal | Recriar widget sem pesquisar base |
| UI reutilizável moderna disponível na release | UI Builder/Embeddable quando compatível | Rebuild AngularJS sem necessidade |
| Regra transacional simples | Business Rule específica | BR global sem condição |
| Regra de negócio reutilizável | Script Include | Duplicar lógica em cada cliente |
| Exposição de API | Scripted REST | Processor customizado novo |
| Processamento pesado ou agendado | Job/evento/Flow assíncrono com lotes | Bloquear request/interação |
| Consulta simples na UI | Capacidade nativa/GlideAjax assíncrono | GlideRecord no cliente |

A alternativa escolhida deve considerar a arquitetura já adotada pelo projeto; uma opção moderna não justifica uma migração fora do escopo.

## Contratos antes da implementação

Documente:

- entradas: tipo, obrigatório, domínio, limite e origem;
- saídas: formato, null/default, ordenação e campos sensíveis;
- erros: erro esperado, código/status, mensagem segura e retry permitido;
- autorização: onde é verificada no servidor, nunca só na UI;
- idempotência: chave, estado, reprocessamento e efeito duplicado;
- observabilidade: correlation ID, métricas, nível de log e owner;
- compatibilidade: consumidores existentes e versionamento.

## Estrutura proposta antes do código

```text
Objetivo
  -> Artefatos necessários
  -> Contratos entre eles
  -> Controles de segurança/performance
  -> Casos de teste
  -> Dependências de implantação
  -> Premissas e decisões pendentes
```

Se uma decisão impede a implementação correta, peça somente a confirmação necessária e não produza código baseado em uma suposição silenciosa.

