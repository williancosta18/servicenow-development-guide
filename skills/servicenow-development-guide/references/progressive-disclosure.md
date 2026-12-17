# Progressive disclosure e custo de análise

## Benchmark do corpus em 2026-12-17

Medição local antes da criação desta skill:

| Métrica | Valor |
|---|---:|
| Arquivos Markdown em `.github/skills/` | 68 |
| Linhas | 7.666 |
| Caracteres | 739.117 |
| Palavras | 87.475 |
| Tokens aproximados por `chars / 4` | 184.780 |
| Leitura bruta local de todos os arquivos | 129 ms |

Os 129 ms medem somente I/O/processamento local, não análise de uma IA. A estimativa por caracteres não equivale à tokenização real do modelo. A leitura completa também compete com o código fornecido pelo usuário, o histórico e a resposta gerada.

## O que significa para a IA

O conteúdo inteiro está numa faixa grande para uma única janela de contexto de alguns modelos, especialmente quando somado ao requisito e ao código. Mesmo com I/O rápido:

- localizar tudo custa seleção e indexação;
- interpretar e cruzar regras custa inferência;
- carregar documentos irrelevantes aumenta dispersão e reduz espaço para o código;
- o gargalo principal é contexto/razão, não leitura do disco.

Como ordem de grandeza, um pedido típico deve carregar:

- 1 orquestrador;
- 1 a 2 especialistas;
- somente os 1 a 4 checklists da superfície;
- 0 ou 1 documento de treinamento para uma dúvida conceitual;
- 1 a 3 entradas de API relevantes.

Isso é deliberadamente muito menor que o corpus completo e pode ser percorrido em segundos após a IA carregar as ferramentas, mas o tempo total depende do tamanho do código, modelo, latência e profundidade da análise. Não há garantia fixa de duração.

## Comparação de rotas

Medição após incluir esta skill, usando os arquivos mínimos de cada cenário:

| Rota | Arquivos | Caracteres | Tokens aprox. |
|---|---:|---:|---:|
| Review seletivo de widget | 6 | 20.193 | 5.049 |
| Desenvolvimento seletivo de widget | 8 | 29.334 | 7.334 |
| Corpus completo atual | 74 | 770.600 | 192.650 |

Os cenários seletivos ainda não incluem o código fornecido pelo usuário, o histórico nem entradas adicionais de API. Eles mostram o ganho arquitetural: roteamento reduz a carga documental em mais de 95%, deixando contexto para analisar a implementação.

## Estratégia portátil para outras IAs

1. A `description` decide quando a skill entra; ela deve nomear o tipo de artefato e verbos do pedido.
2. O `SKILL.md` oferece um índice curto e regras de roteamento.
3. `references/` contém profundidade sob demanda.
4. IDs de regra evitam recarregar grandes explicações em cada resposta.
5. A skill não deve mandar "ler todos os documentos" como preparação.
6. O treinamento é fonte conceitual; checklists e documentação oficial da release prevalecem.
7. Cada fase termina com saída explícita antes de carregar a próxima, reduzindo releitura.

## Testes de roteamento

| Pedido | Skill esperada | Por que |
|---|---|---|
| "Crie um widget para consultar incidentes" | `servicenow-development-guide` | Verbo de construção + artefato |
| "Refatore este Script Include para suportar lote" | `servicenow-development-guide` | Mudança de implementação com boas práticas |
| "Desenhe uma integração com retry e depois implemente" | `servicenow-development-guide` | Abrange descoberta, design e entrega |
| "Revise este widget antes do merge" | `servicenow-code-review` | Pedido exclusivamente de review |
| "Existe `withAcls()` em scoped?" | `servicenow-api-reference` | Lookup pontual de API/escopo |
| "O que é `controllerAs` no treinamento?" | `servicenow-service-portal-training` | Consulta conceitual pontual |

O `description` da skill exclui explicitamente o pedido de review puro. Isso reduz sobreposição sem criar sub-skills de Portal e server-side duplicadas; os especialistas existentes já têm gatilhos técnicos melhores.

## Regra prática

Se uma tarefa leva a carregar mais de quatro referências profundas sem explicar por quê, revise o roteamento. O problema normalmente é um escopo excessivamente amplo, um artefato mal classificado ou duplicação entre os documentos.

## Retrieving novo benchmark

Reavalie quando o corpus crescer ou após uma grande atualização:

```powershell
$files = Get-ChildItem .github\skills -Recurse -File -Filter *.md
$files | Measure-Object -Property Length -Sum
($files | ForEach-Object { (Get-Content $_ -Raw).Length } | Measure-Object -Sum).Sum
```

Registre data, número de arquivos e caracteres; não transforme tempo local de I/O em promessa de latência da IA.

