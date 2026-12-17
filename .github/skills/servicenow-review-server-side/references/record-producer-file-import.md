# Record Producer com importação de arquivo

Use esta referência quando um Record Producer cria um `sys_data_source`, recebe um
arquivo por anexo e inicia carga em Import Set. Aplique também
[product-artifacts.md](./product-artifacts.md) e
[data-import-and-files.md](./data-import-and-files.md).

## Separação obrigatória

O script do Record Producer deve apenas:

- validar a autorização no servidor;
- preencher `current` com `setValue`;
- configurar o formato, a recuperação do arquivo, o cabeçalho e a planilha;
- definir os redirects de Platform UI e Service Portal.

Ele não deve:

- chamar `current.insert()` ou `current.update()`;
- chamar `current.setAbortAction(true)` para simular fluxo próprio;
- carregar o arquivo ou transformar dados antes de a plataforma concluir o insert;
- bloquear a transação com `gs.sleep()` ou espera ocupada;
- iniciar cargas longas dentro da submissão do catálogo.

O anexo deve ser considerado disponível para o processamento somente após o insert
do `sys_data_source`. Coloque carga e transformação em Flow, ação assíncrona,
Business Rule async after insert ou job equivalente.

## APIs e níveis de suporte

| API | Situação na documentação Brazil | Uso |
|---|---|---|
| `GlideImportSetTransformer` | Pública, Scoped/Global | Executar o Transform Map de um Import Set existente |
| `sn_impex.GlideExcelParser` | Pública, Scoped/Global | Ler `.xlsx` de forma customizada |
| `GlideImportSetLoader` | Não localizada na Server API Reference pública | Carregador interno; registrar como risco de upgrade |
| `GlideImportSetTransformerWorker` | Não localizada na Server API Reference pública | Não recomendar; usar `GlideImportSetTransformer` |

Não inferir suporte público porque uma classe está disponível no runtime ou
aparece em um artigo da Community. Classificar o uso de uma API interna como
🔶 **Major** quando não houver justificativa e plano de substituição.

## Ausência de documentação não comprova inexistência

Não localizar uma API na documentação oficial prova apenas que o contrato público
não foi confirmado naquela fonte e release. O reviewer não deve afirmar que a API
não existe, remover o código ou exigir sua exclusão sem validação do desenvolvedor
e da instância.

Para uma API disponível no runtime, mas ausente da referência:

1. Descrever o risco: assinatura, comportamento e compatibilidade podem mudar sem
   garantia pública.
2. Confirmar com o desenvolvedor se a API está em uso, validada e necessária.
3. Solicitar evidência da instância: execução, release, escopo, permissões e
   comportamento após upgrade.
4. Deixar explícita a decisão do desenvolvedor de **manter**, **substituir** ou
   **isolar por compatibilidade**.
5. Só sugerir remoção quando houver alternativa coerente, equivalente no
   requisito, compatível com a release/escopo e validada como substituta.
6. Não recomendar uma solução alternativa apenas porque ela está documentada; ela
   deve preservar carga, staging, transformação, erros, volume e operação.

Se não houver substituto confiável, registrar a API como dependência não
documentada, seu risco de upgrade e o owner responsável pela validação. A ausência
de documentação não é, isoladamente, Blocker ou autorização para apagar um fluxo
existente.

## Transformação suportada

Depois que o Import Set existir e sua staging table estiver carregada:

```javascript
var transformer = new GlideImportSetTransformer();
transformer.setImportSetID(importSetGr.getUniqueValue());
transformer.setMapID(transformMapSysId);
transformer.setSyncImport(false);
transformer.transformAllMaps(importSetGr);

if (transformer.isError()) {
    throw new Error('Import Set transform failed');
}
```

`GlideImportSetTransformer` transforma; ele não substitui a etapa que lê o arquivo
e cria as linhas de staging.

## Alternativas de carga

### Nativa e preferencial

Configurar um Scheduled Data Import ou mecanismo nativo equivalente para o
`sys_data_source`. Preservar o parsing, batch, retenção e histórico gerenciados
pela plataforma.

Validar:

- gatilho único;
- Data Source e Transform Map corretos;
- run-as de menor privilégio;
- concorrência e reexecução;
- tratamento do erro de importação.

### Compatibilidade existente

Se `GlideImportSetLoader` já estiver em produção:

```javascript
var loader = new GlideImportSetLoader();
var importSetGr = loader.getImportSetGr(dataSourceGr);
var loaded = loader.loadImportSetTable(importSetGr, dataSourceGr);

if (loaded === false) {
    throw new Error('Import Set load failed');
}
```

Antes de aprovar essa alternativa:

- documentar que a API não foi confirmada como pública;
- validar `getImportSetGr` e `loadImportSetTable` na release/instância;
- registrar a validação necessária após upgrade;
- manter uma alternativa suportada planejada.

Não assumir o tipo ou significado do retorno sem prova na instância. Inspecionar
também estado, histórico e erros do Import Set.

### Carga customizada suportada

Ler o anexo com `GlideSysAttachment.getContentStream()` e
`sn_impex.GlideExcelParser`, validar o schema e inserir as linhas na staging com
`GlideRecord`.

Usar essa opção apenas quando o fluxo nativo não atender ao requisito, pois o
código passa a ser responsável por:

- extensão e MIME do arquivo;
- cabeçalhos, tipos e células obrigatórias;
- tamanho e batch;
- erros por linha e lote;
- rollback ou quarentena;
- idempotência e reprocessamento;
- fechamento do parser/stream.

## Contratos e operação

Verificar:

1. Transform Map e tabela staging vêm de configuração, não de `sys_id` literal.
2. Coalesce usa chave de negócio única e trata vazio/case de forma explícita.
3. O anexo pertence ao `sys_data_source` esperado.
4. Existe no máximo um processamento por Data Source.
5. O processamento grava estado, Import Set Run e erro sem payload/PII em logs.
6. `setSyncImport(true)` só é usado em processamento já assíncrono ou controlado.
7. Redirect não depende de entrada do usuário.
8. `producer.redirect` e `producer.portal_redirect` atendem os dois canais.
9. Reenvio não duplica ou altera silenciosamente registros.
10. Falha posterior ao insert não gera aparência de sucesso para o usuário.

## Matriz do review

| ID | Severidade | Detecção | Ação |
|---|---|---|---|
| PA-DI-01 | Blocker | `insert/update`, transformação ou carga dentro da submissão causa comportamento transacional inválido ou duplicidade | Separar gatilho, carga e transformação |
| PA-DI-02 | Major | `GlideImportSetLoader` tratado como API pública sem validação | Registrar risco e plano de migração |
| PA-DI-03 | Major | `GlideImportSetTransformerWorker` usado quando a API pública atende | Substituir por `GlideImportSetTransformer` |
| PA-DI-04 | Major | Transformer executado antes de staging estar carregada | Ordenar execução e validar estado |
| PA-DI-05 | Major | Sucesso ignorado ou `isError()` não verificado | Falhar explicitamente e manter histórico |
| PA-DI-06 | Major | `gs.sleep()` ou transformação síncrona bloqueia Record Producer | Mover para contexto assíncrono |
| PA-DI-07 | Minor | Somente um tipo de redirect configurado | Cobrir Platform UI e Service Portal |

## Aprendizado evolutivo

Não confundir “API existe no runtime” com “API pública suportada”. Confirmar a
presença na documentação oficial da release, manter a classe interna com ressalva
quando a compatibilidade existente exigir, e separar no review responsabilidade
de produto, carga, transformação e operação.
