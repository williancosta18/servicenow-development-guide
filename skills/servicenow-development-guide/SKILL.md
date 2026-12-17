---
name: servicenow-development-guide
description: Guia orquestrador para planejar e implementar soluções ServiceNow com boas práticas, incluindo Widgets/Service Portal, UI Pages, Business Rules, Script Includes, Flow, integrações, Scheduled Jobs, ACL, Import Sets e testes. Use quando o usuário pedir para criar, desenvolver, implementar, desenhar ou refatorar funcionalidade ServiceNow, inclusive quando quiser começar pelos requisitos e gerar uma entrega validada. Não use para pedidos que sejam exclusivamente code review já concluído; nesse caso use servicenow-code-review.
---

# Guia de desenvolvimento ServiceNow

Transforma um requisito em implementação ServiceNow segura, reutilizável, testável e compatível com a release e o projeto. Esta skill coordena as skills especializadas; não duplica seus checklists.

## Fluxo obrigatório

1. **Resolver o projeto ativo** antes de produzir código.
   - Leia `projects/active-project.md` e aplique `servicenow-review-project-standards`.
   - Sem projeto ativo, proponha `.skill-bmad/workflows/onboard-project.md`; se o usuário preferir não cadastrar, declare que a solução usa somente regras genéricas.
2. **Entender e registrar o requisito**: ator, resultado esperado, dados, autorização, escopo, release, volume, integração, pontos de falha e critérios de aceite. Use [references/discovery-and-design.md](./references/discovery-and-design.md).
3. **Decidir reutilização antes da arquitetura**: padrão/base existente → componente compartilhado do projeto → funcionalidade nativa/configuração → extensão/embed → criação nova. Não propor clone ou criação do zero sem justificativa.
4. **Desenhar contratos e fronteiras**: separar apresentação, controller/client, serviço/regras, persistência e integração. Para artefatos, APIs e checklists, siga [references/implementation-routing.md](./references/implementation-routing.md).
5. **Implementar em unidades verificáveis**:
   - produzir o menor conjunto de artefatos necessário;
   - usar os padrões de nome, escopo e APIs confirmados;
   - validar inputs, ACLs, erros, idempotência, logs e limites por design;
   - evitar lógica de negócio dentro de widgets ou templates quando ela deve ser compartilhada.
6. **Validar antes de entregar**: confirmar APIs na `servicenow-api-reference`, aplicar o checklist da frente e executar self-review com os critérios de `servicenow-code-review`. Use [references/validation-and-delivery.md](./references/validation-and-delivery.md).
7. **Entregar um handoff acionável**: arquivos/artefatos, registros a configurar, testes, premissas, riscos, rollback e próximos passos. Quando houver mudanças parciais, marque explicitamente o que foi implementado e o que continua pendente.

## Regras de carregamento

- Carregue apenas o `SKILL.md` orquestrador e os `references/` diretamente relacionados ao artefato.
- Para API específica, abra a entrada correspondente em `servicenow-api-reference`, não o catálogo completo.
- Para conceito de Service Portal, abra somente o tema indicado pelo mapa da `servicenow-service-portal-training`.
- Nunca leia todo o treinamento como pré-condição para uma tarefa.
- Se a tarefa cruzar widget + backend, carregue primeiro o contexto de widget; depois o backend apenas para a integração e o contrato.
- O benchmark e a estratégia de progressive disclosure estão em [references/progressive-disclosure.md](./references/progressive-disclosure.md).

## Decisões que exigem confirmação

Pare e pergunte apenas quando a escolha alterar de forma relevante a solução:

- experiência concorrente viável, como Service Portal versus UI Builder/Embeddables;
- modelo de autorização ou dados em um fluxo público/externo;
- operação irreversível, migração, bulk update/delete ou sem rollback;
- tecnologia de integração, credencial, timeout, retry ou idempotência;
- arquitetura de dados ou compatibilidade com requisitos que não foram informados.

Não pergunte o que pode ser adotado como padrão seguro. Registre a premissa e sinalize como tal.

## Sinais de bloqueio antes do código

1. Nenhum ator/consumidor ou regra de autorização definidos.
2. Tabela e volume desconhecidos apesar de a solução depender de query ou processamento em massa.
3. Necessidade crítica de integração sem estratégia de falha, timeout, retry ou idempotência.
4. Widget público aceitando tabela/registro/URL controlados pelo cliente sem allowlist e ACL.
5. Requisito de execução síncrona longa dentro do request/transação de formulário ou widget.
6. Operação em massa sem contagem, checkpoint, dry-run ou rollback.
7. API não confirmada no escopo e na release alvo.
8. Dados de cliente, segredo, URL, credencial ou sys_id incluídos no framework ou no código de exemplo reutilizável.

## Princípios

- A documentação oficial da release alvo vence o treinamento interno.
- Segurança, autorização e privacidade são requisitos de design, não etapa final.
- Configuração e componentes base vêm antes de customização.
- Dados e erros devem atravessar fronteiras por contratos explícitos e mínimos.
- Tests e observabilidade fazem parte da implementação.
- Se uma decisão do projeto divergir, preserve a fonte e o motivo em `projects/<slug>/`; não copie contexto confidencial para o framework.

## Handoff

Use o molde [templates/development-handoff.md](./templates/development-handoff.md). Finalize com o status de validação — não declare código "testado" sem evidência.

