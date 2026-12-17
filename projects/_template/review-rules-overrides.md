# Ajustes de regras de review para este projeto

O framework traz regras genéricas. Aqui o projeto **ajusta** o que for diferente. O revisor aplica estas exceções por cima das skills.

## Precedência
1. **Segurança** (Blocker) não pode ser rebaixada sem registro em `decisions-log.md` aprovado por quem tem autoridade.
2. Este arquivo > checklists genéricas das skills.
3. Doc oficial da release > treinamento interno.

## Regras ajustadas
| ID da regra (ex.: P1, CS4, U2) | Ajuste (severidade/aplicabilidade) | Motivo | Decisão (link) | Status |
|---|---|---|---|---|
| _exemplo:_ P4 | Major → Minor em tabelas de configuração pequenas (<10k) | Volume baixo | — | A CONFIRMAR |

## Regras desativadas
| ID | Motivo | Validade/Revisão |
|---|---|---|
| _(nenhuma)_ | | |

## Regras adicionais do projeto
| ID (prefixo `PRJ-`) | Regra | Severidade | Como verificar |
|---|---|---|---|
| PRJ-1 | _ex.: todo log deve usar `ProjectLogger`_ | Minor | grep por `gs.info(` direto |

## Mapeamento Instance Scan do projeto
| Check (nome na instância) | Categoria | Severidade no review | Observação |
|---|---|---|---|
| _(preencher após rodar o scan)_ | | | |
