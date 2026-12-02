# Changelog do Processo

> **DOCUMENTO VIVO** · **Dono:** SM · Alimentado por `/review`
> Modelo da entrada: [`../templates/process-change.md`](../templates/process-change.md)

Registro de como o **processo de trabalho do time** evoluiu — o quê, quando, por quê e a pedido de quem. Cumulativo, mais recente no topo. Entrada antiga nunca é reescrita: reversão vira entrada nova, citando a que reverte.

Este documento viaja com o time na replicação: é a memória de por que cada regra existe, e o que impede alguém de desfazer uma regra por achá-la burocracia.

**Teto de leitura.** Este arquivo mantém as **três entradas mais recentes**. As anteriores vivem, íntegras e sem uma vírgula alterada, em [`process-changelog-archive.md`](process-changelog-archive.md) — arquivar é **relocar, não reescrever**. O índice abaixo é o caminho para elas. Quem precisa de uma entrada arquivada abre o arquivo; quem só precisa do estado atual não paga por ela.

## Versões arquivadas

| Versão | O que mudou |
|---|---|
| [`v3.64`](process-changelog-archive.md) | A evidência que o script já sabe, o cartão que só diz o que o plano diz, a árvore e a máquina com dono e o portão que não duplica correção (SM + Arquiteto + Dev + QA) — 18/11/2026 |
| [`v3.63`](process-changelog-archive.md) | O portão do QA por marcos: ambiente não vira veredito, a rodada nova mede e julga só o que venceu, cada achado tem causa e dono, e a prova de cada rodada fica no sprint (SM + QA + PO + UX + Arquiteto + Dev) — 17/11/2026 |
| [`v3.62`](process-changelog-archive.md) | A prova do app híbrido no aparelho é de primeira classe: o id é lido pelo CDP e a configuração do alvo vai ao stakeholder, não ao Arquiteto (SM + Arquiteto + QA) — 16/11/2026 |
| [`v3.61`](process-changelog-archive.md) | Sprint 0: o backlog funcional abre sobre documentação conforme e ambiente de testes provado — o onboarding pergunta onde está a documentação e decide o sprint 0 (SM + PO + Arquiteto + QA) — 16/11/2026 |
| [`v3.60`](process-changelog-archive.md) | A ficha leva os trechos (o Arquiteto do plano lê uma vez e escreve) e o kanban acompanha o prazo: previsão por parte, farol e burndown visual, com o registro técnico no consumo (SM + Arquiteto) — 15/11/2026 · *com addendum v3.60.1* |
| [`v3.59`](process-changelog-archive.md) | Acompanhar o sprint em palavras simples: a fala da sessão, o Resumo do quadro e o /team-status para quem é de negócio, com o técnico sob pedido (SM + PO + Arquiteto) — 14/11/2026 · *com addendum v3.59.2* |
| [`v3.58`](process-changelog-archive.md) | Security Engineer: pentest e secure code review sob demanda, com o laço que leva o achado ao standard do Arquiteto (SM + Arquiteto + Security Engineer) — 12/11/2026 · *com addendum v3.58.3* |
| [`v3.57`](process-changelog-archive.md) | O sprint real: protocolo de espera, sessão medida e reiniciada pelo teto, suíte só pelo verify, Arquiteto com contexto enxuto e o que o sprint 5 do garden não tinha onde pôr (SM + Arquiteto + Dev + QA) — 07/11/2026 · *com addenda v3.57.1 a v3.57.3* |
| [`v3.56`](process-changelog-archive.md) | A lição de cada GAP no lugar certo: origem e destino na decisão, conhecimento do projeto que atravessa sprints, armadilhas da stack e o SM atualizando o lado do projeto no fechamento (SM + Arquiteto + Dev + QA) — 06/11/2026 |
| [`v3.55`](process-changelog-archive.md) | Fechamento da margem, verificador por caminho e padrão de ids de teste (SM + Arquiteto + Dev + QA) — 05/11/2026 |
| [`v3.54`](process-changelog-archive.md) | Mutação pela regra e margem do dev: o Arquiteto diz o que provar, o dev escreve o trecho e corrige o defeito do próprio teste, com travas no fechamento (SM + Arquiteto + Dev + QA) — 04/11/2026 · *com addenda v3.54.1 e v3.54.2* |
| [`v3.53`](process-changelog-archive.md) | Plano pela ficha: a quebra em Tasks traz a ficha de cada Task, um Arquiteto por Task e o template do plano só com o operativo (SM + Arquiteto + Dev + QA) — 28/10/2026 · *com addenda v3.53.1 a v3.53.7* |
| [`v3.52`](process-changelog-archive.md) | Orquestrador enxuto: sessão nova por ritual, `run` em sessões curtas, espera sem sondagem, registro de decisões e commit por Task (SM) — 23/10/2026 |
| [`v3.51`](process-changelog-archive.md) | O sprint do benchmark: dev constrói e verifica sozinho, plano por História ao lado dos cenários, portão do QA no fim, orquestração por script, contexto e cache, ambiente em qualquer tecnologia (SM + Arquiteto + Dev + QA + PO) — 21/10/2026 |
| [`v3.50`](process-changelog-archive.md) | Mudança de layout se prova em render real: navegador headless, 3 fontes × telas, mutação que quebra a medição; addendum: as paradas do `run` fecham no texto (SM + Arquiteto + Dev + QA) — 16/10/2026 |
| [`v3.49`](process-changelog-archive.md) | Custo medido nos transcripts: retorno curto à sessão com o relatório do dev em arquivo, Arquiteto novo quando o cache venceu, toque de cache da sessão, gravação por etapa e dev por F-ID no `fix` (SM + Arquiteto + Dev + QA) — 16/10/2026 |
| [`v3.48`](process-changelog-archive.md) | O que o primeiro sprint do piloto mostrou: relatório do `operator` gravado pelo hook, guardas sem falha aberta nem falso negado, C1 que fecha o que é legítimo; addendum v3.48.1: `verify.testItem` (SM + Arquiteto + Dev + QA) — 14/10/2026 |
| [`v3.47`](process-changelog-archive.md) | Modelo por papel (G17), perfil Arquiteto executor, modo benchmark (G18) e ritual "modo projeto": o plugin pronto para o experimento sem intervenção (SM + Arquiteto + QA + Dev) — 10/10/2026 · *com addendum v3.47.1 de 12/10/2026* |
| [`v3.46`](process-changelog-archive.md) | Plano em contrato conferido antes do dev, prova de falha por mutação, trilha leve por Task, Arquiteto um passo à frente e fechamento pela sessão (SM + Arquiteto + Dev + QA) — 06/10/2026 |
| [`v3.45`](process-changelog-archive.md) | Consumo medido no transcript (G16), R28 por Task e plano em blocos de até 8 arquivos com uma instância de dev por bloco; addendum v3.45.1: verificação uma vez só, amarrada à árvore (SM + Arquiteto + Dev + QA + UX) — 06/10/2026 |
| [`v3.44`](process-changelog-archive.md) | Run sem trava: o Arquiteto decide e não escreve no código (G8 nega), a G14 libera o operacional do run, a G15 registra pedido de permissão; addendum v3.44.1/v3.44.2 (SM + Arquiteto) — 06/10/2026 |
| [`v3.43`](process-changelog-archive.md) | `sprint run` sem paradas fora do contrato: lista fechada de paradas, rota do gate protegido, negação ao dev vira 🔺 GAP, interrupção pelo stakeholder e marcador acompanhando a Task; addendum: veredito pelo primeiro marcador, desvio aceito no R4, código de saída do `operator` (SM + Arquiteto + QA) — 05/10/2026 |
| [`v3.42`](process-changelog-archive.md) | Guardas por papel (fase 2): gate protegido, teste ignorado, `Agent` só ao `operator`, matriz de propriedade, escopo do dev e pasta do job — G5 · G6 · G7 · G8 · G9 · G11 (SM + Arquiteto) — 04/10/2026 |
| [`v3.41`](process-changelog-archive.md) | R34: contato remoto por Remote Control — identidade do projeto, pendência em disco, fim do `sprint run` em formulário de autorização da Review e protótipo publicável como artifact (SM + UX) — 03/10/2026 |
| [`v3.40`](process-changelog-archive.md) | R33: trilha `fix` para defeito e ajuste pequeno — critério verificável na entrada, plano e execução em bloco, consumo próprio, piso de evidência por Correção e conferência C4 (SM + PO + Arquiteto + QA + UX) — 03/10/2026 |
| [`v3.39`](process-changelog-archive.md) | Guardas e conferências mecânicas: hooks de plugin (G1 · G2 · G3 · G4 · G13) e três scripts (C1 · C2 · C3) tiram do julgamento o que é mecânico (SM + QA) — 02/10/2026 |
| [`v3.38`](process-changelog-archive.md) | Medir custo e resultado: Categoria e Unidade no registro de consumo, bloco "Custo × resultado" na retrospectiva, modelo de benchmark A/B/C e "História de origem" no defeito (SM + PO + QA) — 02/10/2026 |
| [`v3.37`](process-changelog-archive.md) | R32: consultoria externa especializada pelo `/sm consulting` — técnica e de negócio, carta sanitizada, até 3 réplicas, validação do time antes do formulário (SM + PO + Arquiteto + QA + UX) — 02/10/2026 |
| [`v3.36`](process-changelog-archive.md) | R27 confere a energia e retoma o mesmo agente; Task pesada em segundo plano; ocorrência de plugin só se registra no `run` e se pergunta na Review; `replicate-in-new-project.md` fundido no `how-to.md` (SM) — 01/10/2026 |
| [`v3.35`](process-changelog-archive.md) | `.team-project/` sai do git (R31); R28 enxuta: relatório do job com teto, `report-<log>.md` por chamada, dev isento, log podado não é achado; consumo fora de sprint em `.team-project/consumption.md` (SM) — 30/09/2026 |
| [`v3.34 (parte 3)`](process-changelog-archive.md) | Novo modo `/sm sdd`: do brief ao SDD aprovado e às Histórias, com os portões ① e ② disparados pelo próprio modo (SM + PO + UX + Arquiteto) — 30/09/2026 |
| [`v3.34 (parte 2)`](process-changelog-archive.md) | Split do `workflow.md`, índice das regras, roteiro do `run` como fonte única e correções da auditoria (SM) — 29/09/2026 |
| [`v3.34`](process-changelog-archive.md) | Cadência do sprint em cinco modos do `/sm` (prepare · plan · run · review · close); `/team cycle\|plan\|build\|qa` removidos; decisão de portão em formulário (R22) (SM + PO + Arquiteto + QA + UX) — 29/09/2026 |
| [`v3.33.1`](process-changelog-archive.md) | O papel chamador retrata o consumo do `operator`; o registro o soma em linhas por chamador (SM) — 29/09/2026 |
| [`v3.33`](process-changelog-archive.md) | Retrospectiva analisa consumo por papel e por modelo, procura ineficiência e gera o relatório ao dono do plugin (SM) — 29/09/2026 |
| [`v3.32`](process-changelog-archive.md) | R30: QA mapeia cenário de teste funcional/regressivo na Planning e o executa no veredito; GAP não-bloqueante ganha caminho ao Product Backlog (SM) — 23/09/2026 |
| [`v3.31`](process-changelog-archive.md) | QA cobre aderência de execução e de standard na mesma frente 2; `/arc comply` sai do ciclo; `cycle sprint` deixa de ser "proposta" (SM) — 23/09/2026 |
| [`v3.30`](process-changelog-archive.md) | R29 nova: checkpoint de sessão entre fases heterogêneas; item de build em background fechado por já coberto (R28); sequenciamento de branch do projeto-cliente fora do alcance (SM) — 22/09/2026 |
| [`v3.29`](process-changelog-archive.md) | R28 troca o mecanismo impossível pelo implementável (arquivo na origem + agente `operator`); R26 aceita medição do `operator`; agente conta sobe a 7 (SM + PO + Arquiteto + QA + UX) — 21/09/2026 |
| [`v3.28`](process-changelog-archive.md) | R26(i) passa a cobrir o plano inteiro, não só o primeiro passo; R28 nova poda o log de build do contexto do subagente (SM) — 21/09/2026 |
| [`v3.27`](process-changelog-archive.md) | Os três pontos abertos de `note.md` resolvidos em formulário: teto da R17 escala, R27 nova, R5 ganha o lado de quem orquestra (SM) — 20/09/2026 |
| [`v3.26`](process-changelog-archive.md) | UX desce de Opus para Sonnet, por medição de custo (stakeholder) — 20/09/2026 |
| [`v3.25`](process-changelog-archive.md) | R26 (plano mede o ambiente); gate desligado/não exercitado é 🔺 GAP; consumo cobre notificação parcial; R9 decide-e-documenta (item 2a) (SM + Arquiteto) — 20/09/2026 |
| [`v3.24`](process-changelog-archive.md) | O ciclo do sprint: ③ em lote sobre pacote navegável, bloqueio em dois degraus, registro por sprint (5 papéis) — 20/09/2026 · *com addendum de 20/09/2026 sobre o teto da R17* |
| [`v3.23`](process-changelog-archive.md) | Segundo giro Act: a tabela de indicadores parava de dizer algo novo em 13 das 23 linhas (SM) — 18/09/2026 |
| [`v3.22`](process-changelog-archive.md) | Giro Act do ciclo de eficiência: footprint remedido e a arqueologia do `consult` sai de §5c (SM) — 18/09/2026 |
| [`v3.21`](process-changelog-archive.md) | Product Backlog deixa de conter a História: índice com ponteiro, conteúdo em arquivo próprio do PO (§1d) |
| [`v3.20`](process-changelog-archive.md) | Pendência do stakeholder resolvida em formulário: R22 ganha o meio de apresentação, restrito a quem orquestra (SM) — 18/09/2026 |
| [`v3.19`](process-changelog-archive.md) | Pasta `sprints/<n>/` para Review/Retrospectiva/snapshot, burndown desenhado (R24), tríade R18, duas contagens e uma contradição entre normativos (SM) — 16/09/2026 |
| [`v3.18`](process-changelog-archive.md) | As três decisões escaladas em v3.17 fechadas: arquivamento por sprint, granularidade definitiva, e as duas propostas aplicadas sob a restrição de escopo `.team-project/` (SM) — 15/09/2026 |
| [`v3.17`](process-changelog-archive.md) | Registro de consumo do time: propriedade, modelo e gancho no ciclo de eficiência; gravação e exibição propostas ao stakeholder (SM) — 15/09/2026 |
| [`v3.16`](process-changelog-archive.md) | Tabela de custo remedida (v3.4 → v3.16) e R18 realinhada ao modelo de branch em uso (`develop`, empilhamento) (SM) — 14/09/2026 |
| [`v3.15`](process-changelog-archive.md) | `/po accept` alinhado a R21, vão de alcance do `/review` fechado, resíduo de find-replace e numeração da própria entrada corrigidos (SM + Arquiteto) — 14/09/2026 |
| [`v3.14`](process-changelog-archive.md) | Nascimento dos documentos de implementação declarado, rastreio de pendências no onboarding, bug do stakeholder no fluxo e em `.team-project/note.md`, e curadoria da rodada (SM) — 12/09/2026 |
| [`v3.13`](process-changelog-archive.md) | O bug entra pelo PO: classificação do relato do stakeholder, e a fila `.team-project/note.md` tratada em lote (PO) — 12/09/2026 |
| [`v3.12`](process-changelog-archive.md) | Pendências e bugs num só registro: campo `origem`, leitura filtrada do stakeholder e estado de escalação em `pending.md` (QA) — 12/09/2026 |
| [`v3.11`](process-changelog-archive.md) | Delegar tarefa simples de PO/SM/UX/QA ao dev (Haiku): proposta avaliada e descartada — 12/09/2026 |
| [`v3.10`](process-changelog-archive.md) | Pendentes de v3.8/v3.9 aplicados a pedido do stakeholder: timeout do Arquiteto, verificação do protótipo no comando e retomada nativa entre invocações — 12/09/2026 |
| [`v3.9`](process-changelog-archive.md) | Spike do Arquiteto para de travar: timeout/backoff na borda externa, checkpoint por etapa e modo leve de verificação — 12/09/2026 |
| [`v3.8`](process-changelog-archive.md) | Harness do protótipo grava enquanto roda e mede o próprio escopo: checkpoint por tela e modo leve (UX) — 12/09/2026 |
| [`v3.7`](process-changelog-archive.md) | Consumo de sessão em uso intensivo: leitura incremental, checkpoint de verificação pesada, limite de paralelismo e modo leve de verificação (parte geral, SM) — 12/09/2026 |
| [`v3.6`](process-changelog-archive.md) | Pergunta ao stakeholder ganha forma fixa: opções descritas, recomendação e a via de pedir mais contexto (R22) — 10/09/2026 |
| [`v3.5`](process-changelog-archive.md) | Três reforços de coerência: banner do README no gate de fechamento, mensagem de bloqueio do `/review` e avaliação de impacto no `/team update` — 10/09/2026 |
| [`v3.4`](process-changelog-archive.md) | Substantivo homônimo em lista de proibição: a régua, as cinco correções e o fecho do `/review note` — 09/09/2026 |
| [`v3.3`](process-changelog-archive.md) | O canal do stakeholder é o PO; o broadcast acaba; prazo, plano e status mudam de dono — 08/09/2026 |
| [`v3.2`](process-changelog-archive.md) | A métrica de eficiência para de medir história fria; o `/review` sai do caminho quente — 08/09/2026 |
| [`v3.1`](process-changelog-archive.md) | Protótipo funcional em HTML vira entregável e pré-condição do portão ①; o Sprint Backlog ganha o próprio nome — 08/09/2026 |
| [`v3.0`](process-changelog-archive.md) | Redesenho do modelo de trabalho: História e Task, sprint como caixa de tempo, aceite na Sprint Review — 08/09/2026 |
| [`v2.11`](process-changelog-archive.md) | Guias de raiz ganham dono; roteiro de instalação endurecido; R19 passa a exigir checagem semântica — 07/09/2026 |
| [`v2.10`](process-changelog-archive.md) | Reavaliação do conjunto: caminho de escrita do `/review`, contagem de regras e modo `note` reconciliados — 07/09/2026 |
| [`v2.9`](process-changelog-archive.md) | Processo de atualização e lançamento do plugin ganha documento e dono — 06/09/2026 |
| [`v2.8`](process-changelog-archive.md) | Evolução do processo num comando só: `/review`, guardado ao repositório-fonte, com `note.md` como fila — 06/09/2026 |
| [`v2.7`](process-changelog-archive.md) | Faxina pós-isolamento em plugin: resíduo de caminho, contagens do UX e extração dos modos frios — 06/09/2026 |
| [`v2.6`](process-changelog-archive.md) | QA frente 2 ganha a redação final: objeto próprio e o terceiro achado de processo — 06/09/2026 |
| [`v2.5`](process-changelog-archive.md) | Obsolescência corrigida nos documentos do Arquiteto: comply sob demanda e Ficha até V21 — 06/09/2026 |
| [`v2.4`](process-changelog-archive.md) | Aderência ao plano × aderência ao standard: `/arc comply` e a frente 2 do QA verificam objetos diferentes — 06/09/2026 |
| [`v2.3`](process-changelog-archive.md) | PO ganha a forma completa do RNF de performance e a cadeia RNF → V18 → veredito — 06/09/2026 |
| [`v2.2`](process-changelog-archive.md) | QA alinhado a R16 e ganha a frente de desempenho; veredito endereçado ao stakeholder — 06/09/2026 |
| [`v2.1`](process-changelog-archive.md) | PERF-TEST fechada: desempenho vira obrigação verificável nos dois níveis do `standards/` — 06/09/2026 |
| [`v2.0`](process-changelog-archive.md) | Changelog arquivado, contrato do `review` extraído, ciclo de eficiência PDCA e teto por entrada (R17) — 06/09/2026 |
| [`v1.9`](process-changelog-archive.md) | Arquiteto e dev revistos à luz de `.team/standards/` como base compartilhada; GAP de tipo `standard` ganha forma — 05/09/2026 |
| [`v1.8`](process-changelog-archive.md) | `standards/` promovido a diretório de primeiro nível e reclassificado como base de qualidade compartilhada (R16) — 05/09/2026 |
| [`v1.7`](process-changelog-archive.md) | Onboarding do projeto (R14) e brainstorm de descoberta funcional (R15) — 05/09/2026 |
| [`v1.6`](process-changelog-archive.md) | UX com repertório de padrões consolidados e método de pesquisa acionável por gatilho — 02/09/2026 |
| [`v1.5`](process-changelog-archive.md) | SM com repertório de PMBOK e APF acionável por gatilho, sobre a base Scrum — 02/09/2026 |
| [`v1.4`](process-changelog-archive.md) | Standards em dois níveis: princípios agnósticos de linguagem (Clean Architecture · Clean Code · CQRS · cobertura 80%) — 02/09/2026 |
| [`v1.3`](process-changelog-archive.md) | Reavaliação obrigatória no `review`, e os documentos do dev passam ao Arquiteto — 02/09/2026 |
| [`v1.2`](process-changelog-archive.md) | Evolução do processo distribuída por papel — 02/09/2026 |
| [`v1.1`](process-changelog-archive.md) | Comando de evolução do processo — 02/09/2026 · *(substituída pela v1.2)* |
| [`v1.0`](process-changelog-archive.md) | Linha de base do time — 01–02/09/2026 |

---

## v3.67 — Uma entrada só para o que o stakeholder pede: o `/po analyze` grava a análise e cria as Histórias, a evolução vai direto ao sprint, a mudança estrutural passa pelo ② e o SDD muda na Task do SDD (SM + PO + Arquiteto + UX + QA) — 27/11/2026

**Instrução:** (stakeholder, 27/11/2026) "vamos unificar o /po note no /po analyze; o /sm sdd passa a existir somente após o brainstorm e a parte de prepare pega os itens do product backlog para iniciar um novo sprint; importante é que na plan tenha a task de atualizar o sdd". Depois: o `/po bug` também sai; mudança estrutural passa pelo ② técnico, num documento próprio (não ADR); capacidade nova num sistema que já existe vai pelo analyze, sem brainstorm. Plano em `melhorias/plano-v3.67.0-entrada-unica-analyze.md`.
**Classificação:** regra (R15 reescrita; R12 com a Task do SDD) · formato de documento (análise gravada, índice de pedidos, Delta técnico, Trilha `sdd`) · instrumento (`run.ps1` fila, pré-condição, consolidação e `revert-docs`; `close.ps1` Trilha `sdd`; regra 37 do `plan.ps1`; G20 e G21) · propriedade de artefato (`demand-log.md`, `analysis/`, `architect/deltas/`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `commands/po.md` · `agents/product-owner.md` · `roles/product-owner/README.md` · `skills.md` §8 | modos | `/po note` e `/po bug` saem. `/po analyze [<pedido>]` é a entrada única: texto avulso ou a fila do `note.md`; um A-ID por pedido (item misto vira dois); classificação evolução · capacidade nova · defeito · ajuste · mudança em História do sprint · dúvida · negado; a triagem de defeito e ajuste segue o `fix-run.md` §Triagem |
| `templates/functional-analysis.md` · `templates/demand-log.md` (novo) · `templates/note.md` · `product-backlog.md` · `user-story.md` · `requirement.md` | | A análise aprovada vai a `product-owner/analysis/A-<nnn>-<slug>.md` (o que muda no SDD, requisito proposto, Histórias geradas, jornada); todo A-ID ganha linha no índice; a História cita `A-<nnn>` na Origem; o `note.md` aceita pedido além de sintoma, e o item `[plugin]` fica para o `/review`; a tabela "Requisitos em elaboração" sai do backlog |
| `process/working-rules.md` R15 · `workflow-sdd.md` · `workflow-ritos.md` §5b · `workflow.md` · `sm-modes.md` | | Brainstorm e `/sm sdd` só para produto sem SDD; o caso B do `sdd` sai. Num sistema existente, todo pedido vai por `/po analyze` ao `prepare`; a aprovação funcional da evolução é o ③; o que o brief deixa fora da primeira fatia vira A-ID |
| `process/workflow-sprint.md` · `workflow.md` §3a · `roles/architect/*` · `templates/technical-delta.md` (novo) · `technical-decision.md` | prepare 1, 5, 6, 7 · DoR-a | Entram as Histórias com Origem `A-<nnn>`; a varredura técnica é obrigatória para elas, com a coluna "Estrutural?"; estrutural (`03`/`04`/`05`) pede o **Delta técnico** `architect/deltas/A-<nnn>.md`, aprovado no **②** no passo 7 (tabela "Portão ②", registro único); a área nova da análise vale na regra do sprint 0 |
| `workflow-sprint.md` Planning 4 · `sprint-run.md` · R12 · `templates/sprint-backlog.md` · `docs-consolidation.md` · `breakdown.md` | Task do SDD | A História de evolução que muda o SDD ganha a **Task do SDD** (Trilha `sdd`, dono PO + Arquiteto, depende das outras), executada pela consolidação dos documentos vivos depois do portão do QA: o Arquiteto aplica o delta, o PO o funcional, cada linha cita a Task; o `run.ps1` a fecha depois do commit. A Review que rejeita a História roda `run.ps1 revert-docs` |
| `scripts/checks/{run,lib,close,plan,gate,impasse}.ps1` · `hooks/{stop,prompt-submit}.ps1` | | Fila sem a Task `sdd` e pré-condição dela; consolidação com a análise e o delta no prompt e o fechamento da Task; `revert-docs`; `close.ps1` pela consolidação; regra 37 (migration ou `structural.paths` sem o ② reprova); G20 não conta a Task `sdd`; G21 com `/po analyze` (a fila); marcador `[plugin]` |
| `roles/user-experience/README.md` | `/ux journey` | O mapa da jornada inteira da capacidade nova, pedido pelo PO no analyze, sem protótipo e sem portão |
| `rituals/team-update.md` 7s · `team-init.md` · manifesto · `artifact-ownership.md` · `README.md` · `how-to.md` | | O índice de pedidos nasce no `init` e no `update`; o caso B aberto vira pendência para o PO converter; as três pastas novas com dono |

### Por quê
O pedido do stakeholder entrava por três modos que se sobrepunham, e o caminho até o sprint tinha três falhas:
- a decisão do analyze não ficava gravada, e o `sdd` caso B a lia do disco em sessão limpa;
- mudança de escopo achada no `note.md` saía da fila e não chegava a lugar nenhum;
- toda evolução pagava uma sessão de `sdd` com o ① e o ②, e depois o ③ de novo: dois protótipos para a mesma mudança.

Agora cada pedido tem um A-ID num índice, a evolução comum vai do analyze ao `prepare`, o ② só aparece quando ela mexe em dados, API ou arquitetura, e o SDD muda depois do QA, pela consolidação que já existia.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| PO | Grava a análise e cria as Histórias no analyze; mantém o `demand-log.md`; aplica o funcional na consolidação; reverte o seu na História rejeitada |
| Arquiteto | Varredura obrigatória na evolução, com o Delta técnico quando estrutural; aplica o delta na consolidação; o `plan.ps1` reprova o plano estrutural sem o ② |
| UX | Mapa da jornada inteira na capacidade nova; sem protótipo funcional na evolução |
| SM | Confere a Task do SDD na Planning (o run para sem ela) e a área nova da análise no `prepare` |

### Como saberemos que funcionou
- Nenhum pedido sai do `note.md` sem A-ID no `demand-log.md`.
- Nenhuma evolução passa pelo `/sm sdd`; a evolução não estrutural chega à Review com uma aprovação só (③).
- Nenhuma História de evolução fecha a Review com o SDD desatualizado (Task do SDD ✅ ou pendência no formulário da Review).

### Pendente do stakeholder
Nada. A v3.67.0 não entra na virada do benchmark (`melhorias/plano-virada.md`, 3.66.2) sem decisão sua.

### Addendum v3.67.1 — o ⚠️ já decidido vai ao PO, não a outra rodada do QA (SM) — 29/11/2026

**Instrução:** (stakeholder, `/review` itens 31 e 32, 29/11/2026) item 32 do `note.md`. O sprint 7 do garden deu o mesmo ⚠️ nas rodadas 4, 5 e 6, sem achado aberto, e o `next` pediu a 7ª. Decisões (formulário): pedir a confirmação do PO, em formulário já preenchido, sem aceite automático pelo `Resolution: debt`; nenhuma rodada repetida.
**Classificação:** etapa de fluxo (portão do sprint) · instrumento (`gate.ps1`, a rota do ⚠️ sem achado aberto).

| Documento | Seção | Mudança |
|---|---|---|
| `process/sprint-run.md` | Veredito e decisão do PO | ⚠️ sem achado aberto, com a prova que a última rodada julgou, vai ao formulário do PO com os achados em `debt`/`wontfix`; o `Resolution: debt` não substitui a linha **Decisão do PO:**; prova nova ou ❌ seguem para a rodada |
| `scripts/checks/gate.ps1` (proposta do `/review`, aplicada pelo stakeholder na `fix/v3.67.1`) | rota final do portão | A rota "nenhum achado aberto, veredito ainda não aprovado" deixa de chamar a rodada focada com ⚠️ e prova igual; imprime `formulário ao PO — confirmar o aceite com dívida` e grava a linha no `run-log.md` |

**Por quê:** a regra já exigia a linha da Decisão do PO para o ⚠️, mas essa rota do `next` não a pedia (as rotas com achado aberto pediam). Cada rodada do QA julgava a mesma prova e devolvia o mesmo ⚠️; a decisão do stakeholder estava em `gate/S7-F1.md`, onde o portão não a procura.

### Addendum v3.67.2 — nenhuma Task fora do quadro, e as etapas depois das Tasks à vista desde a Planning (SM) — 29/11/2026

**Instrução:** (stakeholder, `/review` item 31, 29/11/2026) "a tarefa de qa tb não aparece no sprint, na realidade existem diversas tasks que não estão sendo consideradas no controle da fase de construção do sprint". Decisões (formulário): ler toda seção do quadro e ter no modelo uma seção para itens sem História, **mudando a R20** (conflito com a regra vigente, decidido pelo stakeholder); as etapas depois das Tasks fixas no quadro, sem entrar no backlog nem na estimativa.
**Classificação:** regra (R20: item sem História) · formato de documento (Sprint Backlog, kanban, Review) · instrumento (leitor do quadro; etapas do sprint).

| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` R20 · `working-rules-index.md` · `workflow.md` · `artifact-ownership.md` | R20 · §1 | Exceção declarada: o **item sem História** fica em `## Itens sem História`, com a linha de origem do Product Backlog; entra no ③, no quadro, no burndown e no portão; não tem cópia congelada nem aceite por História |
| `process/workflow-sprint.md` | Planning passo 4 · Review | A Planning põe o item sem História na seção própria, nunca numa seção com outro nome; a Review o lista com o veredito do portão, sem pergunta de aceite |
| `templates/sprint-backlog.md` · `templates/sprint-review.md` · `templates/retrospective.md` | seção nova · tabela nova · R20 | `## Itens sem História` com a coluna Origem; "Itens sem História" na Review; o achado R20 da retrospectiva exclui a seção |
| `templates/kanban.md` · `scripts/checks/{lib,kanban,plain}.ps1` (proposta do `/review`, aplicada pelo stakeholder na `fix/v3.67.2`) | Depois das Tasks · Resumo | As três etapas (revisão final, documentos, apresentação) com o estado de cada uma; "Tudo pronto" só com as três |
| `scripts/checks/{lib,close,consumption,run}.ps1` (idem) | leitor do quadro · R20 · preparo | A seção nova e a seção com a tabela no formato do quadro são lidas; a R20 aceita o item sem História; o `.scn` dos itens sai do Critério de pronto |

**Por quê:** no S7 do garden, 14 Tasks (7,25 dos 13,5 dias) ficaram em seções que nenhum script lia; o quadro disse "8 de 8 prontas · Tudo pronto" e elas só apareceram no portão, como achado. Depois do "Tudo pronto" ainda vieram 6 rodadas do QA, uma correção e a consolidação, que o quadro não mostrava.

### Addendum v3.67.9 — a espera depois da suspensão (SM) — 01/12/2026

**Instrução:** (stakeholder, 01/12/2026) "sim, junta as quatro na v3.67.9". **Classificação:** instrumento.
**Por quê:** no garden, a sonda disse "há 48 min" com 38 de suspensão; a sessão deu o teto de 40 min por vencido. O watcher passou 105 min sem o teto de 60: ia a segundo plano aos 180 s e voltava com a idade zerada no registro.

### Addendum v3.67.8 — o APK velho na prova da Task: gerar e repetir, sem o stakeholder (SM) — 01/12/2026

**Instrução:** (stakeholder, 01/12/2026) "sim, implemente a v3.67.8". **Classificação:** instrumento (`run.ps1`, `lib.ps1`, `accept.ps1`, `gate.ps1`; `guards.json` → `targets.android.build`).
**Por quê:** no S8 do garden, o accept da T-119 recusou o APK de antes da mudança. A frase "Não é falha de ambiente" casava com a palavra ambiente: a recusa foi à rota de ambiente e, igual pela 2ª vez, ao stakeholder. Agora o operator gera o APK e repete o accept; recusado igual de novo, o Arquiteto. O cartão do dev manda gerar o APK antes do accept.

### Addendum v3.67.7 — a suíte que para de contar é encerrada e repetida uma vez (SM) — 30/11/2026

**Instrução:** (stakeholder, 30/11/2026) "faz a v3.67.7 com a contagem de progresso". **Classificação:** instrumento (`verify.ps1`, `lib.ps1`; `guards.json` → `verify.progress`).
**Por quê:** no S8 do garden, a suíte parou no teste 3 de 3296 três vezes, 40 min cada até o teto, e cada uma voltou como ambiente; a sonda dizia "vivo" pela CPU do navegador. Junto: o `Get-DeviceKey` só chama o `adb devices` com um servidor do adb vivo (o servidor que ele subia herdava o pipe e prendia quem lia, e a suíte de checagem parou assim); e as suítes do plugin, chamadas sem o `run-all-tests.ps1`, recusam (a conferência desta versão foi rodada pela suíte errada), com um `CLAUDE.md` no clone dizendo como testar.

### Addendum v3.67.6 — o preparo espera o agente em voo, e a medição acha o item da rodada (SM) — 30/11/2026

**Instrução:** (stakeholder, 30/11/2026) "faz a v3.67.6 com os itens 1 a 3". **Classificação:** instrumento · regra (`sprint-run.md` §Disparo e espera, item 4).
**Por quê:** no S8 do garden, o `/clear` com o Arquiteto em voo levou a um segundo Arquiteto nos mesmos planos (21,5 mi), e a medição deixou 22,9 mi em "n/a".

### Addendum v3.67.5 — a coluna Plano com o link na pasta e a dependência da Task dividida (SM) — 30/11/2026

**Instrução:** (stakeholder, 30/11/2026) "aplica no quadro e implementa a v3.67.5". **Classificação:** instrumento · regra (`sprint-run.md` §Plano acima de 30 KB: reapontar a dependência na divisão).
**Por quê:** no S8 do garden, o link `(plan/)` fez o `next` pedir de novo seis planos já escritos, e quem dependia da T-117 dividida ficaria bloqueado.

### Addendum v3.67.4 — o "(teste)" do cenário é declarado pelo QA no `.scn` e levado ao quadro pelo `next`; o mesmo pedido de cenários não volta ao QA (SM + QA) — 30/11/2026

**Instrução:** (stakeholder, 30/11/2026) "por qual motivo o time não se resolveu?" (o run do S8 do garden parado); depois, "faça a correção no plugin 3.67.4".
**Classificação:** instrumento (`run.ps1 next`, `lib.ps1`, `plan.ps1`) · regra (a declaração `(teste)` do QA; a rota do pedido repetido e da massa que nenhuma Task cria).

| Documento | Seção | Mudança |
|---|---|---|
| `roles/quality-assurance/README.md` | Preparo | `# teste: SC-… — <por quê>` no `.scn`; cada cenário sai como `scenario`, `# aguarda` ou `# teste:` |
| `process/sprint-run.md` | Passo 1 | O `next` leva a declaração ao quadro e ao run-log; o pedido repetido vai ao Arquiteto (`raise -Type technical`) |
| `process/impasse-matrix.md` | Situações | Massa de dados ou id que nenhuma Task cria → `technical`, Arquiteto |

**Por quê:** no S8, o QA classificou 8 cenários da H-AA como teste num comentário do `.scn`, e a marca na coluna Cenários era passo à mão da sessão, que não o deu. O `next` pediu os mesmos cenários três vezes, e a sessão parou e perguntou ao stakeholder.
### Addendum v3.67.3 — a pendência do stakeholder vai à §7 pelo script, a recusa da G3 diz como corrigir, e a margem do R7 lê a isenção do arquivo certo (SM) — 29/11/2026

**Instrução:** (stakeholder, sessão do plugin, 29/11/2026) "verifique pq no garden usando o plugin aparece diversos erros PreToolUse:AskUserQuestion hook error"; com o diagnóstico, "faça 1, 2 e 3" (a recusa que aponta a linha fora da §7, o script que grava a pendência, e levar para a §7 as linhas do garden que estavam fora dela).
**Classificação:** instrumento (G3; `pending.ps1`; G14; `close.ps1` R7 e R7-margem) · regra (R34: a forma de gravar a pendência; margem do R7: o alcance do `sem prova:`).

| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` | R34 | A pendência é gravada pelo `scripts/checks/pending.ps1 add`, dentro da §7; a recusa da G3 traz o comando, ou a seção onde a linha caiu e o `repair` |
| `templates/stakeholder-question.md` | Antes de perguntar | `pending.ps1 add` antes do formulário e `resolve` depois da decisão; o `impasse.ps1 raise` segue gravando a do impasse que sobe |
| `rituals/team-remote.md` | Verificação, passo 1 | O formulário de teste grava a pendência pelo script (`[<ID> · remoto · teste]`) |
| `hooks/COVERAGE.md` · `hooks/pre-tool.ps1` · `scripts/checks/{pending,impasse-lib}.ps1` | G3 | A recusa diz o que fazer; o script grava, resolve e leva para dentro da §7 a linha que estava fora dela |
| `process/working-rules.md` · `agents/developer.md` · `scripts/checks/{lib,close}.ps1` (stakeholder, sobre o `plugin-report.md` do S7: "inclua 1, 2, 3 e 5") | R4 · margem do R7 | O `sem prova:` isenta só o teste que a linha da §6 nomeia (sem arquivo, a Task inteira); o texto que cita o rótulo não isenta; linha `M<k>` sob a margem não é ajuste; a mensagem do R7 com verify dispensado e aceite "não roda" pede o bloco com `> comando` e cita a seção lida |
| `hooks/pre-tool.ps1` (idem) | G14 | `$(` sem o `)` que fecha não derruba mais o hook; antes ele saía com exit 1 e o comando passava sem as guardas (72 vezes no garden, de 31/10 a 23/11) |
| `hooks/pre-tool.ps1` · `hooks/COVERAGE.md` (stakeholder, formulário de 29/11: "incluir na versão atual") | todas as guardas do `PreToolUse` | A negação sai em JSON (`permissionDecision: "deny"`), não em exit 2: a tela deixa de mostrar a recusa como "hook error" |
| `scripts/checks/{lib,kanban}.ps1` (idem: "seguir o mais novo") | quadro · Validação do sprint | Frente reprovada numa rodada mais velha que o último veredito ✅ ou ⚠️ aparece resolvida |
| `process/workflow-sprint.md` passo 11 · `README.md` do SM · `artifact-ownership.md` · `scripts/checks/{lib,kanban}.ps1` (idem: "um script faz") | R25 · passo 11 da Planning | O `kanban.ps1 -Init` congela `stories/` (antes, "o PO copia", e a G8 negava a cópia à sessão do SM) |

**Por quê:** no S7 do garden, a sessão escreveu a pendência à mão no fim do README, depois de `## Regras`. A G3 lê só a §7 e recusou o formulário três vezes com a linha já gravada; a extensão mostrava só "hook error", sem o motivo. Os itens 167 a 191, de 23/11, tinham caído no mesmo lugar. Na T-101, o `done` reprovou duas vezes a margem certa: a isenção era de outro arquivo e, na 2ª vez, a busca casou o rótulo no texto da decisão do Arquiteto (16,2M tokens na Task).

---
## v3.66 — A matriz de impasses: quem trava declara, a matriz diz quem resolve, e ao stakeholder só sobe o que é dele (SM + PO + Arquiteto + UX + QA) — 23/11/2026

**Instrução:** (stakeholder, 23/11/2026, depois da conferência da preparação do sprint 7 do projeto piloto) "um módulo central que avalie para onde vai o impasse, unificando isso por todo o plugin". Registro do que o time decidiu, por sprint ou fix, à vista no kanban; nomes de arquivo e identificadores em inglês. Plano em `melhorias/plano-v3.66.0.md`, etapa 1 nesta entrega.
**Classificação:** regra (R36) · instrumento (`impasse.ps1`; G24 estendida; G26; C3 `impasses`) · formato de documento (matriz; kanban; Review) · propriedade de artefato (`team-decisions.jsonl`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/impasse-matrix.md` (novo) · `hooks/impasses.json` (novo) | §1 Matriz | **Fonte única** da regra "a decisão é de quem?". Cada um dos 30 tipos tem dono, subida (`never` · `direct` · `afterLadder`, que é a R25), evidência exigida, se só o script grava a rota e as rotas antigas da `.ask-route`. O JSON é o derivado, e o C3 confere os dois e as rotas dos scripts |
| `process/working-rules.md` · `working-rules-index.md` | R36 (nova) | O impasse vai ao dono da matriz e ao stakeholder só o tipo que sobe. O já decidido para a mesma parte e o mesmo assunto não se pergunta de novo. No `sprint run`, a rota segue vindo do `run.ps1` (R25 c) |
| `process/artifact-ownership.md` · `hooks/ownership.json` · manifesto do `.team-project/` | §1 | `sprints/<n>/` e `fixes/B-<nnn>/team-decisions.jsonl`: dono SM, escrito só pelo `impasse.ps1`. A matriz guarda a regra geral, e o registro guarda os casos da trilha |
| `templates/kanban.md` · `templates/sprint-review.md` | Controle · Review | A subseção **Decisões do time**, gerada a cada impasse, e a linha do Resumo "o time decidiu N coisas sozinho; M subiram a você". Na Review, "Decidido pelo time sem você", revertível pelo stakeholder. O quadro da abertura sai do `kanban.ps1 -Sprint <n> -Init` |
| `templates/stakeholder-question.md` · `commands/{sm,po,arc,ux,team}.md` · `process/fix-run.md` | antes do formulário | O formulário só depois do `impasse.ps1 raise`, que diz o dono, recusa o já decidido e só grava a rota do tipo que sobe. Os ajustes do `fix plan` sobem como `gate` |
| `process/workflow-sprint.md` | Planning passo 11 · consolidação | O quadro pelo script, nunca à mão; a consolidação do Arquiteto termina com `knowledge.ps1 -Consolidated` |
| `hooks/COVERAGE.md` · `how-to.md` | v3.66.0 | A G24 em toda sessão principal; a G26 nova; a G8 com a linha do dono |
| `process/impasse-matrix.md` · `hooks/impasses.json` · `scripts/checks/{run,gate,lib}.ps1` (etapa 2) | §1a causas · §1b papéis · §6 exemplos | O dono da causa do 🔺 GAP e do achado do portão sai da matriz (fim do `$ownG` e do `$owners`); a rota do script entra no registro da trilha; as 25 linhas de "a decisão é dele?" viram exemplos, com o tipo; o `raise` grava a pendência R34 dentro da §7 e o `close` a resolve |
| `standards/implementation-principles.md` · `standards/stacks/*/guide.md` · `roles/architect/*` · `roles/quality-assurance/README.md` (item K, Arquiteto) | §4.6 · §4.7 · §7 linha 24 · §2a do plano (regra 36) · Shared parts · Comandos implicados | Reuso, centralização e design patterns viram standard com verificação: o plano pleno declara o que reaproveita, estende ou cria (com motivo) e o padrão pelo problema; o `plan.ps1` reprova sem isso; a quebra diz em que Task nasce a peça comum; a QA confere contra o diff |
| `hooks/pre-tool.ps1` (G7) · `process/impasse-matrix.md` §1a · `agents/task-runner.md` (item H) | sequência do 🔺 GAP | O executor de Task segue a sequência da causa (dono → Arquiteto → dev), gravada pelo `run.ps1 done`; a G7 libera o PO e o UX do GAP de requisito e de tela e nega o papel fora da sequência |

### Por quê
Na preparação do sprint 7 do projeto piloto (23/11), o stakeholder foi chamado 22 vezes, e 15 eram do time:
- 7 pediam licença para o próprio trabalho;
- 6 eram coisas já decididas ou já sabidas: o defeito que ele relatou do aparelho, a seta do teclado decidida no corte do sprint 6, o card reaberto no ③;
- 4 eram decisões de outro papel (plugin de teclado, legibilidade, triagem);
- 5 eram falhas do próprio plugin (permissão negada, branch não trocada, kanban sem Série).

A regra "quem resolve" morava em nove lugares, e cada entrega remendava um deles: a G24 só olhava a sessão do run, e as perguntas saíram do `prepare` e do `plan`. Agora há uma matriz, um script que a aplica e duas guardas que a cobram em toda sessão. O caso de cada trilha fica à vista no kanban, onde o stakeholder acompanha.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão (todo modo) | Não pergunta direto: declara no `impasse.ps1 raise`. Licença para passo do roteiro, registro em documento e ordem do trabalho, ela executa e informa. A G26 registra ou barra o "Quer que eu…?" |
| PO · Arquiteto · UX · QA | Recebem o impasse do tipo deles, decidem, gravam no próprio documento e devolvem o lugar (`close -Ref`); o relato do stakeholder vale como evidência observada para a QA |
| SM | O kanban mostra as Decisões do time; na retrospectiva, a linha "subiu a você" de tipo que não era do stakeholder é achado de processo |

### Addendum v3.66.2 — toda espera tem quem avise, e a conversa do sprint nasce menor (SM) — 25/11/2026

**Instrução:** (stakeholder, 24–25/11/2026, depois da T-100 do sprint 7 do garden, parada 3 h com o verify verde) investigar a parada e "a inconsistência na frase que diz que voltou a andar"; aprovados o watcher paciente, a máquina acordada parametrizável, o reinício em 100 mil e a conversa enxuta, oferecida por projeto. Plano em `melhorias/plano-v3.66.2.md`.
**Classificação:** regra (protocolo de espera: quem espera declara quem avisa; a G20 não libera o "esperar" sem agente da sessão em voo) · instrumento (régua única de vida no registro de agentes; pulso do comando; `lean-session.ps1`) · formato de documento (cartão da sessão do `sprint run`; `/sm` curto).

| Documento | Seção | Mudança |
|---|---|---|
| `process/sprint-run.md` · `agents/watcher.md` | §Protocolo de espera, regra 6 e contrato do watcher | O `next` imprime `quem avisa:`; o watcher chama a sonda até a espera mudar (terminou, travado ou teto de 60 min) e repete as palavras dela ("recomeçou do zero", nunca "voltou a andar"); a sessão não encerra o turno sem agente dela em voo |
| `process/sprint-run-session.md` (novo) · `process/sm-modes.md` (novo) · `commands/sm.md` | abertura do `sprint run` · tabela dos modos | A sessão abre pelo cartão (3,9 mil caracteres) e consulta o roteiro só por seção; o `/sm`, enviado inteiro a cada chamada, aponta o cartão e o arquivo dos modos |
| `agents/task-runner.md` | Dev interrompido | Interrupção do dev é queda de ambiente (`done -Result env`); a linha diz "dev interrompido", nunca "disparo interrompido" |
| `process/working-rules.md` R29 · `working-rules-index.md` · `templates/retrospective.md` | linha `SESSÃO:` | O teto que vira achado é o `run.sessionContextCap`, padrão 100 mil (era 150 mil) |
| `rituals/team-update.md` §7r · `rituals/team-init.md` §4a · `how-to.md` | conversa enxuta | Oferta, com formulário, de tirar das conversas do projeto o que o time não usa; desfaz com `-Off` |

**Por quê:** na T-100, o dev morreu sem SubagentStop quando a tampa abriu (07:53), o registro o contou vivo e segurou o executor "aguardando filho"; o watcher voltou "vivo" às 08:01 lendo a 2ª rodada da suíte, recomeçada depois da suspensão, como a 1ª voltando a andar; a sessão encerrou o turno e ninguém rodou o `next` quando o verify terminou (08:24). Do lado do custo, a sessão do sprint lia 70 mil caracteres de roteiro ao abrir e passava 72% das chamadas acima de 100 mil tokens, onde o Haiku cobra 5×.

---

## v3.65 — Revisão geral: uma fonte por regra, o plano grande com precedência escrita e o normativo sem história (SM + Arquiteto + Dev) — 19/11/2026

**Instrução:** (stakeholder, 19/11/2026, depois do `/review audit` da v3.64.5) corrigir tudo agora, antes do benchmark: achados A1-xx a A4-xx do relatório de auditoria (80), plano em `melhorias/plano-v3.65.0.md`.
**Classificação:** regra · fluxo · propriedade de artefato · formato de documento · comportamento de agente (proposto e aplicado pelo stakeholder, Q3).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/sprint-run.md` | §Plano acima de 30 KB (nova) | **Fonte única** da regra do plano grande, com a precedência: antes da construção a Task se divide pelos blocos do plano; construção começada (plano emendado por decisão do stakeholder, da Q-S ou de GAP) a Task não se divide, o Arquiteto substitui o texto derrubado pela decisão, sem acrescentar ao lado nem cortar o que vale, e roda o `plan.ps1` até passar; reprovação repetida sobe ao degrau 1. As paradas, o bloqueio e a retomada apontam para ela (A3-01..04, A3-16) |
| `process/sprint-run.md` | §Uma correção do portão por vez, §Disparo e espera, constantes | Os parágrafos cumulativos viram regras curtas com a precedência explícita e sem marca de versão (A3-20). A decisão do stakeholder que emenda o plano vai ao bloco `**Decisão do stakeholder (<data> · replan\|portão):**` com Origem e Lição, fora do teto, e a `architect/decisions/S<n>.md` se vale para mais de uma Task; **nunca** a `**Plano corrigido durante a execução:**`, que é só erro do próprio plano e métrica do benchmark (A2-01). O executor com `accept` ou reparo vivos devolve `⏸ esperando: <comando>` e para; a sessão segue o `next` e o redispara (A3-09). História, medições e o piloto da ficha saem (A4-10); a regra de sessão do run fica só na R29 (A4-01); a lista "quem decide" só na tabela de `stakeholder-question.md`, sem o dado "12 de 22" (A4-02, A4-03); fim do ttoque de cache (A4-09); siglas de plano (A4-16) |
| `process/working-rules.md` | R4 · R5 · R14 · R15 | R4: o C1 confere `git diff --name-only` × lista do plano (Q1; `close.ps1` pelo stakeholder/sessão) e a margem do dev aponta para `agents/developer.md` (A1-01, A4-04). Texto igual ao que o código confere: R5 (C1 `n-a` fixo), R14 (sem conferência de data), R15 (a metade ② não tem aplicação) (A1-08, A1-12, A1-13) |
| `process/working-rules.md` | R28 · R29 | R28: o portão roda `verify -Mode full -Fresh` (cobertura só por `inputs`), o dev tem o `detach.ps1`, o Security Engineer entra na G7, o layout do job aponta para `agents/operator.md` (A3-11, A3-12, A1-14, A4-06). R29 passa a ser a fonte da regra de sessão e lista o sprint 0 (A1-18) |
| `process/working-rules.md` | geral | "Evita:" em uma frase sem o caso medido; racionais e notas vX.Y saem (o caso vai a este changelog); sai o "Resumo em uma tela" e a R34 duplicada (A4-07, A4-12, A1-22); R17–R19 saem do normativo e viram ponteiro para `rituals/review-contract.md` (A4-11) |
| `process/artifact-ownership.md` · `hooks/ownership.json` | §1 · §1e | Donos de `gate/`, `proof/`, `gate.json`, `lessons.md`, `architect/breakdown/`, `.ask-route`, `.stakeholder-seen` e `scripts/**`; árvore e tabela de §1e completas (handoff, validation, docs-consolidation, pack); listas de guardas e rituais sem enumeração; fronteira: a previsão do quadro é do SM, o plano de entrega e o prazo ao stakeholder são do PO (A3-14, A3-15, A4-18..21) |
| `templates/stakeholder-question.md` · `README.md` do SM · `templates/benchmark.md` | tabela "a decisão é dele?" · contagem · métrica | Sair de 🔴 é `mark.ps1 -Reopen resume\|replan` (A2-05); R1–R35 (A3-13); a métrica "Plano corrigido" só conta erro do próprio plano |
| `roles/architect/*` (Arquiteto) | README · `implementation-plan.md` regras 22 e 29 · `external-plan.md` | A regra do plano grande e o bloco de decisão do stakeholder com Origem e Lição, iguais às de `sprint-run.md`; `plan-rules-why.md` removido com os 2 ponteiros (−25,2 KB) e notas de versão fora das regras do template (A3-04, A2-01, A4-15, A4-23) |
| `roles/developer/*` (Arquiteto aplica) | `templates/gap.md` · README | CONFIGURAÇÃO DO ALVO com o `cdp.pageUrl` que não casa nenhuma página; G14 nega `Start-Sleep` com ou sem `runCommands` (A3-18, A1-03) |

### Por quê
A mesma regra morava em quatro ou cinco lugares (script, mensagem, `agents/*`, roteiro, modelo externo) e cada correção atingia só os que o incidente tocava; o parágrafo cumulativo deixava duas versões divergirem sem mostrar a precedência. Cada regra tocada fica com **uma fonte** e ponteiros de uma linha. O normativo que todo papel carrega perdeu a história (casos medidos, racionais, marcas de versão), que o changelog guarda. Casos medidos que saíram do texto: sprint 6 do piloto com 12 de 22 formulários sem rota (A4-03); sessão do run a ~800 mil tokens e 13 pontos seguros sem `/clear` (R29); 303M tokens em 20 subagentes e 123 retornos de 5,5 KB (R28); 48 `Start-Sleep` e US$ 3,68 no P-r1 (G22); 84% do custo do plano antes da primeira escrita (R35); inflação do changelog de 1,4 KB (v1.0) a 17,1 KB (v1.8) (R17).

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| SM | Aplica a R4 com o diff × plano do C1; confere o executor `⏸ esperando` e a precedência do plano grande; mantém o dono de `gate/`, `proof/`, `lessons.md` e dos marcadores do run |
| Arquiteto | Plano acima de 30 KB com construção começada: substitui, não corta nem divide; decisão do stakeholder no bloco próprio, nunca em "Plano corrigido durante a execução" |
| Dev | A margem do dev vive só em `agents/developer.md`; `detach.ps1` para comando próprio acima de ~2 min |
| PO · UX · QA | Escrevem a resolução do achado do portão em `gate/<ID>.md`, agora com linha na matriz |

### Conflitos com o processo vigente
Nenhum aberto: a R4 (diff × plano) segue a decisão Q1; o resto preserva o sentido das regras (cortou-se história, repetição e caso medido).

### Como saberemos que funcionou
Nenhuma Task em construção dividida e nenhum plano emendado com o texto antigo ao lado da decisão; zero decisão do stakeholder em "Plano corrigido" nos planos do braço P; `working-rules.md` + `sprint-run.md` abaixo de 170 KB (de 189 KB) e a nova rodada de `/review audit` com zero achado aberto nas frentes tocadas.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/remoção | `git cat-file -s HEAD:<arquivo>` × `(Get-Item <arquivo>).Length` | working-rules 118118→102173 B · sprint-run 73364→66500 B · artifact-ownership 64177→67136 B (+linhas de dono) · index 13885→14267 B | ✅ |
| Substituição de padrão | `Select-String '34 regras\|R1–R34\|R30-R34\|12 de 22\|Resumo em uma tela\|toque de cache'` nos documentos do SM, fora dos changelogs | 0 ocorrências; `v3\.\d` em `sprint-run.md`: 0 (cada "(v3.x)" removido lido no contexto) | ✅ |
| Arquivamento | `diff` do bloco v3.62 do vivo (antes) × arquivo | zero linhas fora do separador | ✅ |
| Conferência | `scripts/checks/release.ps1` | R17 ok · ps1-5.1 ok · ownership ok (72 regras) · órfãos ok · R18 falha só pela versão (README L3, de outro papel) | ✅ |

### Pendente do stakeholder
`rituals/review-contract.md` §Regras do repositório-fonte (R17–R19, texto pronto): a guarda G8 negou a escrita ao SM; sem ele, o ponteiro da R17–R19 em `working-rules.md` aponta para a seção a criar. `close.ps1` (C1 × diff do plano, Q1) e os `agents/*` são do stakeholder.

---
