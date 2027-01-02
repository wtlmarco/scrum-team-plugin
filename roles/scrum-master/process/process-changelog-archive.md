# Changelog do Processo — Arquivo

> **Dono:** SM · Continuação de [`process-changelog.md`](process-changelog.md), que mantém as três entradas mais recentes.

Entradas anteriores, **íntegras e inalteradas**. Arquivar é relocar para tirar do caminho de leitura quente — nunca reescrever nem resumir. Mais recente no topo.

> **Nota de leitura (v3.0):** as entradas abaixo foram escritas quando a unidade de trabalho se chamava **item** e o plano do Arquiteto, **Plano de Execução**. A v3.0 renomeou os dois — item → **Task**, com a **História** acima dela como unidade de valor; Plano de Execução → **Plano de Implementação**, agora conteúdo da Task. O texto arquivado **não foi ajustado**, porque entrada de changelog não se reescreve (R17): leia "item" como "Task" e "Plano de Execução" como "Plano de Implementação".

---


## v3.79 — O código da Task no commit dela: cada papel entra e sai por um contrato que o script confere, e o trabalho alheio nunca se descarta (SM + Arquiteto + Dev) — 18/12/2026

**Instrução:** (stakeholder, 18/12/2026) sobre o bloqueio da T-147 no garden: "quero uma versão de correção, mas antes quero uma análise profunda para um caminho sem puxadinho"; "Não existe um protocolo de entrada e saída para cada um com regras explícitas que deveriam impedir isso?". No formulário: D1 o commit leva tudo o que a Task mudou; D2 linha **Movimento:**; D3 "Ele deve perguntar seguindo a escada de responsabilidade até chegar a mim se necessário"; D4 vale o relatório do dev; D5 uma versão só; D7 o plano por contratos. Plano em `melhorias/plano-v3.79-codigo-da-task-no-commit-dela.md`.
**Classificação:** instrumento (`run.ps1` `done`, `start`, `next` e a ação `leftover`; `lib.ps1` `Get-TaskArea`, `Get-TaskCommitFiles`, `Invoke-ScopedCommit`, `Resolve-PendingOwners`, `Get-OpenGap`, `Get-DecisionCommandGaps`; `plan.ps1` regras 15 e 32; `close.ps1` R4; `hooks/pre-tool.ps1` G9; `quality-phases.ps1`) · regra (modelo `implementation-plan.md` regra 15; `agents/task-runner.md`). Papéis movidos: 1 (SM: decide o dono da sobra na área de uma Task, pelo `run.ps1 leftover`).

| Contrato | O que o script confere |
|---|---|
| 1 · saída da Task | O ✅ gravado pelo `close.ps1 -Apply` leva o commit logo em seguida, também quando o `-Post` não confirma. O commit leva a área do plano e, na Task em construção, tudo o que ela mudou desde o início (o retrato `alheios.json` separa o que já estava lá). Commit que falha fica em `handoff/<ID>-uncommitted.json` e o `next` tenta de novo antes de qualquer outra Task. Checkpoint, fechamento e complemento seguem uma regra só. |
| 2 · entrada da Task | Ao entrar na construção, o pendente vai ao dono: a Task aberta **que já começou** → checkpoint dela; a fechada → `<ID> (complemento)`. Task em 🟦 nunca começada não é dona de nada. Sem dono, ou com dois, na área da Task: o dev não começa, o `next` leva ao SM; se seguir, 🔴 com causa `outside` (degrau 1, depois o stakeholder). Fora da área: aviso. |
| 3 · saída do Arquiteto | A decisão que o dev segue (bloco `**Decisão do GAP …:**` do plano e a `## D-<k>` que vale para a Task) passa pela mesma leitura de destrutivo, instalação, rede e push da lista de comandos; `git restore` e `git stash` entram como destrutivo. O `plan.ps1` reprova e o `start` recusa. |
| 4 · entrada do done | Vale a seção mais recente do relatório do dev: `-Result ok` com 🔺 GAP aberto ali segue como GAP. |
| régua | As linhas da Task vêm só dos commits com o id dela feitos depois do primeiro start. |

**Por quê:** no S9 do garden, a T-142a e a T-142b fecharam ✅ pelo ramo do R24 sem commit; o código delas acabou nos commits "checkpoint" da T-207, da T-187 e da T-204, que nem tinham começado. A T-146 moveu dezenas de telas por script e o commit dela levou 2 arquivos. A D-18 mandava `git checkout --` para devolver o trabalho alheio, a G14 negava e a T-147 parou; o executor rodou `done -Result ok` sem ler o GAP do dev e o operator mediu 32 min de suíte numa árvore intocada.

**Quem passa a ser cobrado de forma diferente:** o SM decide o dono da sobra (`run.ps1 leftover -Task <ID> -Owner <T-ID | chore> -By sm`), sem apagar nem desfazer nada. O Arquiteto declara `**Movimento:**` e não escreve decisão que descarte trabalho.

**Conflitos:** a v3.64.0 (checkpoint de outra Task aberta no start) segue, só para Task que já começou. A v3.73.0 (régua pelo git blame) segue, com a data do início. A matriz de impasses não muda: a sobra sobe pela causa `outside`.

**Como saberemos que funcionou (no próximo sprint do garden):** nenhuma Task ✅ sem commit com o id dela; nenhum commit "checkpoint" de Task em 🟦; nenhuma decisão com `git checkout --`; nenhum done `ok` medido com 🔺 GAP aberto.

**Projeto antigo:** a sobra que já está no disco aparece no próximo start de cada Task. A D-18 do garden precisa ser reescrita (o `plan.ps1` da T-147 reprova até lá).

**Evidência (R19):** o `plan.ps1` novo no plano da T-147 do garden → `comandos | falhou` pela decisão do GAP (`git checkout --`) e pela D-18 (`git checkout -- <arq>`); `run-all-tests.ps1 -Only 'v3\.79\.0|v3\.65\.0 A2-06'` → 82 casos · 0 falharam · `-Full` → 1669 casos · 0 falharam · FIM exit=0 · C3 ok

**Pendente do stakeholder:** nada.

---

## v3.78 — O quadro para quem acompanha: o Agora dentro do Resumo, o burndown pelo Registro e as decisões pendentes pela mesma lista do aviso (SM) — 15/12/2026

**Instrução:** (stakeholder, 15/12/2026) "Preciso conseguir ler o avanço do sprint, e agora está bem confuso": remover do `kanban.md` a Série e o Registro de transições; corrigir o gráfico do Burndown e remover a tabela abaixo dele; o Resumo e o Agora "melhor explicitados e atualizados para de maneira simples indicar o que está sendo trabalhado"; e o "Precisa de você: 15 decisões" com a seção "Decisões pendentes do stakeholder" vazia. No formulário: "Todas, com a tabela" e "Resumo com o agora".
**Classificação:** instrumento (`kanban.ps1`; `lib.ps1` `Merge-SprintRecord`, `Get-DoneDates`, `Get-SprintSchedule`; `mark.ps1`; `plain.ps1` `Format-PlainNowLine`, `Format-PlainPendingTable`, `Get-PlainBlockInfo`, `Get-PlainBlockReason`; `hooks/common.ps1` `Write-NowSection`) · regra (modelo `kanban.md`; `sprint-backlog.md`). Papéis movidos: 1 (SM: não escreve mais a tabela "Decisões pendentes do stakeholder"; a pendência sobe pela §7, com `pending.ps1 add`).

| Onde | O que muda |
|---|---|
| `kanban.md` · Resumo | A seção "## Agora" vira a linha **Agora**, em frase: a parte, a etapa, quem trabalha, fazendo o quê, desde quando e quem chamou. O hook a regrava a cada ação, com a hora do Resumo. A última parte pronta vai no Andamento. O **Parado** diz o motivo pela causa do bloqueio, quem destrava e desde quando. |
| `kanban.md` · Burndown | Só o gráfico. O restante de cada dia vem do Registro de transições: a parte sai do restante no dia em que fica ✅. A tabela por dia sai. |
| `kanban.md` · Série e Registro | Vão sempre ao `consumption.md` do sprint, também quando ele já tem as duas seções vazias do modelo. O `mark.ps1` faz o mesmo antes de gravar a transição. |
| `kanban.md` · Controle | "Decisões pendentes do stakeholder" é gerada das pendências abertas do README §7, de qualquer sprint, a mesma conta do "Precisa de você". |

**Por quê:** no S9 do garden, o burndown marcava 0 em todos os dias e saltava para 101,25 hoje. O modelo do `consumption.md` traz a Série vazia, então a linha 0 ficava no quadro e o `mark.ps1` gravava a partir da linha de separação da tabela. O Resumo (18:50) e o Agora (19:08) diziam horas diferentes, e o motivo da T-172 parada saía "os testes passaram do tempo máximo": "teto" casava dentro de "Arquiteto". O aviso pedia 15 decisões que a tabela não mostrava.

**Quem passa a ser cobrado de forma diferente:** o SM não preenche mais a tabela de decisões pendentes. A pendência decidida ou superada sai da §7 com `pending.ps1 resolve`, senão continua contando.

**Conflitos:** a v3.60 (Série e Registro no consumo) segue, agora sem exceção. A v3.57.1 (o Agora por ação, com horários fixos) segue, dentro do Resumo. A R24 não muda: o Registro continua sendo a fonte das transições.

**Como saberemos que funcionou (no próximo sprint do garden):** o kanban não tem mais Série nem Registro depois da primeira rodada; o burndown cai no dia em que cada parte fica pronta; a linha Agora e a hora do Resumo mudam a cada ação; o número do "Precisa de você" é o número de linhas da tabela.

**Projeto antigo:** nada a fazer. A próxima rodada regrava o quadro. As pendências antigas da §7 aparecem na tabela até serem resolvidas.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.78\.0|v3\.54\.2|v3\.59\.0|v3\.57\.1|v3\.63\.0 I|v3\.60\.0'` → 292 casos · 1 falhou (a paridade da v3.62.0, intermitente: sozinha, 8 casos · 0 falharam) · `-Full` → 1647 casos · 0 falharam · FIM exit=0 · C3 ok

**Pendente do stakeholder:** nada.

### Addendum v3.78.1 — direto ao stakeholder só a pergunta que é dele: o comando pela mesma G14, o cenário pelo QA e a configuração sem mudança fora do formulário (SM + Arquiteto + QA) — 16/12/2026

**Instrução:** (stakeholder, 16/12/2026) "Se o requisito é qualidade pq eu devo liberar comando de validar isso? Não seria próprio do processo essa autorização?"; "por qual motivo a escalada para o arquiteto e PO não resolveu?"; "Existem outros casos? Mantemos a via única de escalada sem puxadinhos?"; "pode fazer". Depois de liberar: "veja o que deu agora" (o segundo formulário).
**Classificação:** instrumento (`hooks/pre-tool.ps1` modo biblioteca e `Get-RunListMisses`; `lib.ps1` `Get-PlanCommandGaps`, `Test-PluginScriptText`; `run.ps1 allow` e `done -Result env`; `plan.ps1`; `knowledge.ps1`) · regra (matriz de impasses §1 e §1d; `workflow-sprint.md`; modelo `retrospective.md`; modelo `implementation-plan.md`). Papéis movidos: 1 (QA: confere o começo do cenário antes do formulário do estado de partida).

| Onde | O que muda |
|---|---|
| `commands` · regra 32 | O que falta se lê pela **mesma** `Test-CommandText` da G14 (o `pre-tool.ps1` em modo biblioteca), não por um corte próprio. O script do plugin nunca falta; a leitura entre parênteses (`(Get-Content … \| …).Count`) também não. |
| `starting-state` | A rota espera o QA (`waitsFor qa`). Ajustou o `.scn`: o accept de novo, sem formulário. O cenário está certo: `impasse.ps1 ladder` e o formulário só com o estado de partida ou a prova por teste. |
| fechamento · configuração | A contagem de reparos e os comandos que ficam em `runCommands` vão a **Configuração para acompanhar** no `lessons.md`, sem formulário. |

**Por quê:** no S9 do garden, a T-144 declarou o `quality.ps1` do plugin. A conferência do plano o deu por faltante, o formulário pediu a liberação, o `run.ps1 allow` recusou gravá-lo (a G14 já o libera pelo caminho) e o formulário voltou dizendo que a autorização não ficou. O mesmo corte gravou `(Get-Content` e `ConvertFrom-Json).duplicates` no `runCommands` em 15/12. A porta única estava certa; a classificação antes dela, não. No S8, a proposta "27 reparos… não mexer agora (recomendado)" foi formulário.

**Quem passa a ser cobrado de forma diferente:** o QA, no estado de partida, antes do stakeholder.

**Conflitos:** a decisão de 06/12 (tipos diretos) segue: `commands`, `starting-state` e `configuration` continuam diretos; muda o que chega a eles. A v3.64.1 (script do plugin fora do `runCommands`) segue, agora com a mesma leitura na conferência do plano.

**Como saberemos que funcionou (no próximo sprint do garden):** nenhum formulário de comandos para script do plugin ou leitura; o formulário de comandos só com comando novo do projeto; nenhum estado de partida no formulário sem a conclusão do QA; o formulário do fechamento sem a proposta "não mexer".

**Projeto antigo:** o `runCommands` do garden tem `(Get-Content` e `ConvertFrom-Json).duplicates`, sobras do corte antigo; não liberam nada e podem sair quando o stakeholder quiser.

**Evidência (R19):** os planos do S9 do garden pela conferência nova → nenhum com comando faltante (antes: T-144 e os de `(Get-Content … | …)`); `run-all-tests.ps1 -Only 'v3\.78\.1|v3\.55\.0|v3\.64\.1|v3\.54\.2|v3\.65\.14|G14|v3\.62\.2|v3\.70\.0'` → 777 casos · 1 falhou (a paridade PAR-11 da v3.62.0, intermitente: sozinha, 8 casos · 0 falharam) · `-Full` → 1653 casos · 4 falharam (v3.62.2 ×2, v3.67.1 ⚠️, verify mutation -Only: intermitentes de espera; sozinhos, 168 casos · 0 falharam) · C3 ok

**Pendente do stakeholder:** o `plugin-update` quando o próprio stakeholder digitou `/team update` (confirmar de novo ou aplicar e resumir) — fora desta entrega.

## v3.77 — A mesma mudança em vários arquivos é uma Task só: a série conta uma receita no teto de 6, com critério que um comando confere (Arquiteto + Dev) — 14/12/2026

**Instrução:** (stakeholder, 14/12/2026) "imagine uma refatoração que impacta diversos arquivos sendo a mesma tarefa valeria muito a pena ser executada de uma vez"; "aprovo D1 a D6 pela recomendação"; depois, "Assim q terminar pode iniciar os demais e entregue tudo nessa mesma branch como commits diferentes". Plano em `melhorias/plano-lote-de-planos.md`, Entrega B.
**Classificação:** instrumento (`lib.ps1` `Get-FichaSeries`, `Get-FichaUnits`, `Get-SeriesMax`, `Test-FichaTooBig`; `run.ps1 next` e `Write-SplitAction`; `plan.ps1` regra 41) · regra (`breakdown.md` regra 12 e campo **Série:**; modelo `implementation-plan.md` regra 41; `external-plan.md` `[série]`; `agents/architect.md`; `agents/developer.md`). Papéis movidos: 2 (Arquiteto: a quebra declara a série e o plano a traz uma vez; Dev: aplica a receita em blocos, com o critério a cada bloco).

| Onde | O que muda |
|---|---|
| ficha · `breakdown.md` regra 12 | `**Série:** <receita> — <arquivos ou glob> (<n>) · critério: \`<comando>\``: a mesma mudança mecânica em vários arquivos. **Arquivos previstos:** continua com o total. |
| `run.ps1 next` · `Test-FichaTooBig` | O teto de 6 conta receitas: a série com critério conta 1, mais os arquivos fora dela. Sem critério, não é série. A série acima de `quality.seriesMax` (30) pede a divisão da série ou um **Comandos implicados:**. |
| `plan.ps1` regra 41 (`série`) | O plano traz a **Série:** com a receita e o critério por comando; a lista fechada tem todos os arquivos da série (R7). |
| dev | Aplica a receita em blocos de até 6 arquivos e roda o critério a cada bloco; o arquivo que não cabe na receita é 🔺 GAP. |

**Por quê:** no S9 do garden, o teto de 6 partiu 24 migrações da mesma receita em 5 Tasks (T-157 a T-161); cada uma pagou de novo o plano, o dev, o `verify` e o fechamento. O custo que o teto evita (o plano que cresce mais rápido que a Task) vem de decisões por arquivo; a receita repetida não tem decisão nova por arquivo. O critério por comando é a trava para a série não virar porta larga.

**Quem passa a ser cobrado de forma diferente:** o Arquiteto da quebra declara a série com o critério, em vez de partir a Task; o do plano escreve a receita uma vez. O dev aplica em blocos e roda o critério a cada um.

**Conflitos:** a v3.53.2 (teto de 6 por Task) segue com o mesmo valor; muda o que se conta. A regra 22 (30 KB) segue: o plano com série não repete o passo por arquivo. A R7 (lista fechada) não muda.

**Como saberemos que funcionou (no próximo sprint do garden):** a mudança repetida de mais de 6 arquivos sai numa Task com série, não em várias; o custo total dessas Tasks (plano + dev + verify) cai pela metade em relação às Tasks partidas; nenhuma série reprova no portão por arquivo fora da receita.

**Projeto antigo:** nada a fazer. Ficha sem **Série:** segue igual.

**Evidência (R19):** `run-all-tests.ps1 -Suites check -Only 'v3\.77\.0|v3\.76\.0|v3\.53|v3\.57\.7|v3\.75\.0|v3\.67\.11|v3\.60\.0'` → 303 casos · 0 falharam · `-Full` → 1633 casos · 0 falharam · FIM exit=0 · C3 ok (R17 bloco v3.77 com 3327 bytes, 3 entradas vivas)

**Pendente do stakeholder:** nada.

### Addendum v3.77.1 — o quadro separa o plano pronto do plano por fazer, e o link do plano vai à coluna pelo `next` (SM) — 14/12/2026

**Instrução:** (stakeholder, 14/12/2026) relato do S9 do garden ("108 sendo planejadas, 98 com plano"); depois, "sim" ao conserto proposto.
**Classificação:** instrumento (`kanban.ps1`, `team-view.ps1`, `plain.ps1`, `lib.ps1`, `run.ps1 next`) · regra (`sprint-run.md`: o 🟦 em duas etapas; o link do plano é do `next`, não da sessão).
**Por quê:** a marca 🟦 vale do disparo do plano até o dev começar, e o quadro a chamava só de "Sendo planejadas": 98 planos prontos e 10 nunca escritos apareciam juntos. A coluna Plano ficava em "a escrever" porque o link era passo à mão da sessão, que os planos em grupo (v3.76) multiplicaram. A marca não muda, para o Registro de transições e o R24 seguirem iguais.

---

## v3.76 — Os planos que leem o mesmo código saem de um Arquiteto só: o grupo cresce até o contexto que ele ocupa, e a falta de ficha deixa de mandar a História inteira (SM + Arquiteto) — 14/12/2026

**Instrução:** (stakeholder, 14/12/2026) "Não seria possível uma organização das fichas encontrando todas as que são semelhantes e assim o teto fica variável pelo contexto da tarefa"; depois, "aprovo D1 a D6 pela recomendação, comece pela entrega A". Plano em `melhorias/plano-lote-de-planos.md`, Entrega A.
**Classificação:** instrumento (`lib.ps1` `Get-Ficha` em `S<n>-*.md`, `Get-FichaReadSet`, `Get-PlanGroup`, `Get-PlanGroupLimits`; `run.ps1 next` `Write-PlanGroupAction` e o fallback sem ficha; `plan.ps1` regra 28 aponta o arquivo da ficha) · regra (modelo `implementation-plan.md` regras 25 e 28; `breakdown.md`; `agents/architect.md`; `roles/architect/README.md`; `sprint-run.md` passo 1; `how-to.md`). Papéis movidos: 2 (SM: o preparo pede o plano por grupo; Arquiteto: escreve vários planos numa instância, um arquivo por Task).

| Onde | O que muda |
|---|---|
| `Get-FichaReadSet` | A leitura de cada ficha vira blocos de 20 linhas: faixas do **Código a ler**, seções das **Fontes**, Fontes nomeadas sem caminho e as decisões comuns da seção. |
| `Get-PlanGroup` | Duas fichas se ligam pela parte comum (Dice ≥ 0,3); bloco lido por mais da metade das fichas não liga (com 8 ou mais). O grupo parte da Task pronta e cresce pela maior sobreposição enquanto o contexto estimado (80 mil + 72 tokens por linha única + 4 mil por plano, calibrado em 35 planos do S8–S9) couber em `run.planGroup.context` (150 mil) e em `run.planGroup.max` (20). A dependência sem plano entra só depois da dela e vem antes. |
| `run.ps1 next` · `Write-PlanGroupAction` | Com 2 ou mais no grupo: grava `handoff/<semente>-grupo.md` (leitura comum uma vez, uma seção por Task, decisões, conhecimento, trechos de todas, guia) e pede "Escreva os Planos de Implementação de …, um arquivo por Task". Fora do grupo: **Base:**, acima de 6 arquivos previstos, caminho ou faixa a corrigir. |
| fallback sem ficha | Pede o primeiro grupo pelo mesmo teto (2 Tasks por padrão), e o `next` seguinte o resto, sem repedir as fichas. Acaba a instância com a História inteira. |
| `Get-Ficha` | Lê o `S<n>.md` e depois os `S<n>-<tema>.md`. |
| `guards.json` → `run.planGroup` | `context` e `max`; `max: 1` volta ao plano por Task. |

**Por quê:** no S9 do garden, o plano por Task relia o mesmo código a cada instância (~84 mil tokens, US$ 1,02 por plano), e as 104 Tasks do `S9-debitos.md` caíram no fallback sem teto porque o `Get-Ficha` não lia aquele arquivo: uma instância fez ~62 planos por US$ 20 e parou no limite de 5 horas. Juntar o que lê o mesmo código paga a leitura uma vez; o teto pelo contexto impede a instância que cresce sem fim. Simulado nas fichas do S9: 110 pedidos viram 57 grupos.

**Quem passa a ser cobrado de forma diferente:** o Arquiteto do grupo escreve cada plano pela ficha da Task, com o seu `**Li além da ficha:**`: a leitura é comum, as decisões não. O Arquiteto da quebra aponta faixas e seções na ficha, não o arquivo inteiro sem necessidade, porque é por elas que o grupo se forma.

**Conflitos:** a v3.53 (plano por Task com ficha) e a v3.67.11 (ficha antes do plano) seguem: o grupo de 1 é o pedido de antes, e a ficha que falta ainda vem antes. A v3.75 (plano filho) não muda: Task com **Base:** fica fora do grupo. As 24 migrações partidas em 5 Tasks pelo limite de 6 arquivos são da Entrega B (v3.77, **Série:**).

**Como saberemos que funcionou (no próximo sprint do garden):** custo do Arquiteto por plano de US$ 1,02 para ≤ 0,60 em média; nenhuma instância de plano acima do teto de contexto nem parada pelo limite de 5 horas; o `**Li além da ficha:**` dos planos do grupo não cresce em relação ao plano sozinho.

**Projeto antigo:** nada a fazer. Para voltar ao plano por Task: `guards.json` → `"run": { "planGroup": { "max": 1 } }`.

**Evidência (R19):** `run-all-tests.ps1 -Suites check -Only 'v3\.76\.0|v3\.75\.0|v3\.53|v3\.67\.11|v3\.60\.0'` → 295 casos · 0 falharam · `-Full` → 1625 casos · 1 falharam (PAR-08 da paridade CDP, intermitente: de novo, 8 casos · 0 falharam) · C3 ok (R17 bloco v3.76 com 4275 bytes, 3 entradas vivas)

**Pendente do stakeholder:** nada.

---

## v3.75 — A Task dividida herda o plano: o run grava o plano filho pelos passos da Base e o Arquiteto só o ajusta (SM + Arquiteto) — 13/12/2026

**Instrução:** (stakeholder, 13/12/2026) "aprovo D1 a D7 pela recomendação"; "comece a entrega B da divisão". Plano em `melhorias/plano-regua-no-plano-e-divisao.md`, Entrega B (D-1 e D-2; minor pela D5).
**Classificação:** instrumento (`lib.ps1` `Get-FichaBaseRef` e `New-ChildPlan`; `run.ps1 next` e `Write-SplitAction`; `plan.ps1` regra 40) · regra (modelo `implementation-plan.md` regra 40; `external-plan.md` linha `[marcas]`; `agents/architect.md`; `sprint-run.md` §Plano acima de 30 KB). Papéis movidos: 2 (SM: o passo da divisão no run; Arquiteto: o plano filho se ajusta, não se escreve).

| Onde | O que muda |
|---|---|
| `Write-SplitAction` (D-1) | O prompt da divisão pede em cada ficha nova `**Base:** \`<plano pai>\` — passos 1, 2, 3, 5` (ou `blocos 1-2`): números e faixas da §4 que ela herda, na forma que o script lê. |
| `run.ps1 next` · `Get-FichaBaseRef` (D-1) | Lê a **Base:** da ficha antes do plano. Forma que não se lê, plano pai que não existe ou passo que a §4 do pai não tem → o Arquiteto, numa instância curta, corrige a linha da ficha antes do plano. |
| `run.ps1 next` · `New-ChildPlan` (D-2) | Grava `plan/<ID>-<slug>.md` a partir do pai: título da Task nova, as seções do pai inteiras e, na §4, só os passos (ou blocos) da **Base:**, renumerados, cada um com "(passo N do plano pai)". Marcas `<<ajustar` no cabeçalho, na §1, na §2a, nas Premissas e na §6. O filho já gravado não se regrava. O neto sai do filho pela mesma lógica. |
| prompt do plano filho (D-2) | "Ajuste o Plano de Implementação … em `<caminho>`": em cada marca, tire o que é só da outra Task e apague a marca; não reescreva o que segue valendo; rode `plan.ps1`. |
| `plan.ps1` regra 40 | Plano com `<<ajustar` ou `<<preencher` reprova (linha `marcas`) e lista as linhas. |
| `guards.json` → `run.splitPlanCopy` | `false` volta ao plano escrito do zero, com o pai como referência (o de antes). Padrão: ligado. |

**Por quê:** no S9 do garden, o plano de cada Task nascida da divisão custou em média US$ 0,96 ao Arquiteto, que relia o plano pai e reescrevia decisões já tomadas; a divisão só muda o recorte. Copiar o trecho é trabalho de script, e o Arquiteto fica só com o julgamento do que é da outra Task.

**Quem passa a ser cobrado de forma diferente:** o Arquiteto que divide escreve a **Base:** na forma que o script lê. O Arquiteto da Task nova ajusta o plano filho em vez de escrever um plano novo, e não o devolve com marca.

**Conflitos:** a precedência do plano acima de 30 KB (v3.65) segue: só a divisão antes da construção gera filho; o plano emendado depois da construção continua sendo substituído no lugar. O pacote externo (v3.53.4) não muda: a Task do piloto segue pelo pacote, com o pai em `files/`.

**Como saberemos que funcionou (no próximo sprint do garden, por Task nascida da divisão):** custo do Arquiteto no plano filho de US$ 0,96 para ≤ 0,40 em média; os GAPs de design dessas Tasks não sobem; os planos reprovados pela regra 40 são contados (marca esquecida).

**Projeto antigo:** nada a fazer. A ficha antiga com **Base:** em texto livre volta uma vez ao Arquiteto para a forma nova, antes do plano; `run.splitPlanCopy: false` evita isso.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.75\.0|v3\.53\.6 item 1|v3\.57\.7|v3\.53\.4' -Suites check` → 130 casos · 0 falharam · `-Full` → 1616 casos · 0 falharam · FIM exit=0 (C3 ok: R17 bloco v3.75 com 3725 bytes, 3 entradas vivas)

**Pendente do stakeholder:** nada.

---

## v3.74 — A régua decidida no plano: a função que já existia não vira nova, o arquivo perto do limite tem saída prevista e o plano leve também responde à régua (Arquiteto + Dev) — 13/12/2026

**Instrução:** (stakeholder, 13/12/2026) depois da análise do Arquiteto no sprint 9 do garden: "sim, escreva o plano da régua no plano e da divisão"; "aprovo D1 a D7 pela recomendação"; "comece a entrega A da régua no plano". Plano em `melhorias/plano-regua-no-plano-e-divisao.md`, Entrega A (R1 a R4; a R5 não entra, D2).
**Classificação:** instrumento (`quality-lib.ps1` Q6; `quality-phases.ps1` `Get-QmTaskPrior`, `Get-QmFileFacts` e a ficha; `plan.ps1` regra 38) · regra (modelo `implementation-plan.md` regra 38 e 38c, variante leve; `agents/developer.md` item 13). Papéis movidos: 2 (Arquiteto: o modelo do plano e a régua no plano; Dev: a saída prevista sem GAP).

| Onde | O que muda |
|---|---|
| `quality-lib.ps1` Q6 · `quality-phases.ps1` (R1, D1) | Nova é a função cujo nome não estava no arquivo antes da Task: a versão do pai do primeiro commit dela no arquivo, ou a do HEAD sem commit dela (`Get-QmTaskPrior`). A que já existia e teve a assinatura mudada segue o teto da régua e a exceção, sem passar do valor dela. A linha da Q6 diz a regra que valeu (`— nova, limite …` ou `— tocada, teto … · exceção até …`). Sem git, como antes. |
| ficha · `Get-QmFileFacts` (R3, D2) | A seção "Medidas — régua de qualidade" ganha a coluna **Folga** e marca **perto** o arquivo com linhas ≥ `quality.headroomPct` do limite (padrão 80; `0` desliga). |
| `plan.ps1` regra 38c (R3) | Arquivo de produção perto do limite que o plano toca pede "- headroom: `<arquivo>` — +<n> previstas; se passar: split: → `<novo>`" (o novo em **Arquivos tocados:**) ou "…; se passar: debt: DT-<nnn>". `+0 previstas` dispensa a saída. A previsão é do Arquiteto; o script não a confere. |
| `plan.ps1` regra 38 na trilha leve (R2) | A 38a e a 38c valem também no plano leve, com as linhas da régua em qualquer parte dele (o leve não tem §2a). A 38b, a responsabilidade e os passos continuam só no pleno. |
| `agents/developer.md` item 13 · `roles/developer/README.md` (R4, D3) | A saída prevista (`se passar:`) é passo condicional do plano: o dev mede depois do passo que faz o arquivo crescer e, se passou, a executa e registra no relatório, sem 🔺 GAP. O GAP fica para quando a saída não basta ou o plano não traz a linha. O `close.ps1` não muda. |
| modelo `implementation-plan.md` · `standards/quality-measure.md` | A linha `headroom:` na §2a e na variante leve; a regra 38 descreve a 38c, a saída sem GAP e a trilha leve; o padrão de medida diz o que é função nova e a folga. |

**Por quê:** no trecho do S9 do garden (08/12 a 13/12), o Arquiteto custou US$ 19,2 de 23,1 (83 %), e 6 dos 9 GAPs decididos por ele foram da régua (US$ 5,0, 26 % do Arquiteto). T-109a: a Task acrescentou um parâmetro a `criar`, a linha da assinatura passou a ser dela no `git blame`, a Q6 julgou `criar` como nova e a exceção DT-021 deixou de valer — 3 GAPs, US$ 1,92 e 162 min do dev. T-124: `lote-sementeira.service.ts` foi de 253 a 308 linhas; a regra 38 só olhava arquivo já acima, e o plano só sabia mandar ao GAP — US$ 0,67 e 36 min. T-141: plano leve, e a regra 38 não valia na trilha leve — US$ 2,00 e 51 min.

**Quem passa a ser cobrado de forma diferente:** o Arquiteto escreve a previsão e a saída do arquivo perto do limite, e responde à régua também no plano leve. O dev executa a saída prevista em vez de abrir GAP. A régua só cobra como nova a função que a Task criou.

**Conflitos:** a v3.73.0 (régua pelas linhas da Task) segue; muda só o que conta como função nova. A regra 9 do dev (GAP para o que o plano não cobre) ganha o caso escrito da saída prevista, como a margem da v3.54.

**Como saberemos que funcionou (no próximo sprint do garden, por Task fechada):** GAPs ao Arquiteto pela régua (Q6, Q25, Q29) de 6/8 para ≤ 1/8; o tempo do dev em `verify` (mediana ~50 min) não sobe; os planos reprovados pela 38c sem saída são contados. Freio: GAPs do dev, todos os motivos (64/30 no S7–S9), não sobem.

**Projeto antigo:** nada a fazer. O plano já aprovado não é reconferido; o próximo plano escrito, ou o emendado, responde à 38c e, no leve, à 38a. Sem `quality.headroomPct`, vale 80.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.74\.0|v3\.69\.1|variante leve|Plano leve'` → 202 casos · 0 falharam · `-Full` → 1610 casos · 0 falharam · C3 ok (R17: bloco v3.74 com 4835 bytes, 3 entradas vivas)

**Pendente do stakeholder:** nada. A R5 (funções acima do limite na ficha) não entra: depende de a medida por função ser barata, e a R1 cobre o caso medido (D2).

---

## v3.73 — O bloqueio que volta depois da resposta do dono sobe, e a régua julga só as linhas da Task (SM + Arquiteto) — 12/12/2026

**Instrução:** (stakeholder, 12/12/2026) leu o `plugin-report.md` da parada da T-130 (garden S9) e perguntou por que o sprint ainda parava se o controle já era central; "pense mais para resolvermos corretamente otimizando o código e não mais criando puxadinhos"; "sim, escreva o plano, ao término pode executá-lo até o final". Plano em `melhorias/plano-v3.73-bloqueio-e-diff.md` (partes A, B e C).
**Classificação:** instrumento (`lib.ps1` registro do bloqueio e `Get-BlockDecision`; `run.ps1` `start` e `done`; `mark.ps1`; `impasse.ps1 raise`; `quality-lib.ps1` Q6 e `sources`; `quality-phases.ps1` `Get-QmTaskLines`; `verify.ps1` a medida da Task) · regra (`hooks/impasses.json` e `impasse-matrix.md` §1c, causa `repeated`). Papéis movidos: 2 (SM: a matriz, o `mark` e o run; Arquiteto: a saída "não é do time" no prompt do GAP e da reprovação repetida).

| Onde | O que muda |
|---|---|
| `verify.ps1` · `quality-phases.ps1` | A medida da Task julga só os arquivos em que ela tem linha, pelo `git blame`: linha de commit cujo assunto começa pelo id da Task, linha ainda sem commit (salvo em arquivo alheio) e arquivo fora do git. A medida grava `owned` (quantas linhas da Task por arquivo); a medida de antes, sem o campo, não é reaproveitada. Sem git, segue como antes. |
| `quality-lib.ps1` Q6 | Função por função: sem linha da Task, não reprova (o portão do sprint a mede); a nova vale pelo limite cheio; a antiga tocada vale pelo teto da régua e pela exceção com DT; se a régua não mediu funções (baseline sem `maxFnLoc`), ela vira **aviso** com a ordem de regravar a régua. O baseline novo grava `sources`. |
| `lib.ps1` · `run.ps1 done` | Um registro só, `handoff/<ID>-bloqueio.json`: cada `done` que não fecha grava a assinatura do bloqueio (as linhas do close que reprovaram, sem data nem hash; no GAP, mais a causa), a árvore e para quem foi. Uma regra decide: a mesma assinatura que um dono recebeu **duas vezes** (no GAP, na mesma árvore) → a Task vai a 🔴 com `-Cause repeated` e a fila segue; a mesma na mesma árvore depois do dev ou do operator → Arquiteto (a D4); três idas seguidas ao dev com a mesma → Arquiteto; senão, quem a natureza manda. Saem o `handoff/<ID>-evidencia.json`, o `planSig` e o `fail`/`gap` do `handoff/<ID>.json`. |
| `run.ps1 start` | O modelo do dev sai do mesmo registro: sonnet com duas falhas do código dele desde a última resposta de um dono e desde o último sonnet. A Task em 🔴 é recusada (exit 2): o executor devolve a linha 🔴 e a fila segue. |
| `impasses.json` · matriz §1c · `mark.ps1` | Causa nova `repeated` (tipo `blocked`). O `mark` apaga o registro quando a Task sai de 🔴. O Arquiteto que conclui que a decisão não é do time tem a saída escrita no prompt: `mark.ps1 -To blocked -Cause outside`, sem emendar o plano. |
| `impasse.ps1 raise` | A recusa durante o sprint run diz o comando que leva a decisão (`mark.ps1 … -Cause outside`) e que a fila segue. |

**Por quê:** na T-130 a Q6 reprovou `carregar` (`dashboard.page.ts:167`, 57 linhas), que a Task nunca tocou: a medida usava os **Arquivos tocados** do plano, e a régua do S8 não tinha `maxFnLoc`, então toda função antiga contava como nova. O mesmo GAP voltou ao Arquiteto e ao dev em laço porque cada caminho tinha o seu contador: o `fail` zerava com a emenda do plano, o `gap` não levava a degrau, a D4 só valia na mesma árvore e o retrato do laço mudava a cada relatório novo. O caminho central (dono → 2 vezes → degrau 1 → formulário) já existia no portão, mas o run nunca mandava a Task para lá. A sessão, sem saber como subir a decisão, pausou.

**Quem passa a ser cobrado de forma diferente:** o Arquiteto, quando a decisão não é do time, marca 🔴 `-Cause outside` em vez de emendar o plano de novo. O executor devolve a linha 🔴 quando o `start` recusa. A régua só cobra da Task o que ela escreveu.

**Conflitos:** a R27 (escalonamento por falha do código) segue; muda a fronteira, que passa da emenda do plano para a resposta do dono. A D4 da v3.64.0 vira um caso da regra única.

**Como saberemos que funcionou (no próximo sprint do garden):** nenhuma Task reprovada na Q6 por função sem linha dela; nenhum par dono → dev → dono com o mesmo bloqueio mais de duas vezes por Task; nenhuma pausa da sessão por bloqueio repetido. A Task que sobe aparece em 🔴 `repeated` e chega ao degrau 1 pelo portão.

**Projeto antigo:** a Task parada numa versão anterior é reaberta uma vez pelo `next` (v3.68.2); a T-130 do garden volta e a Q6 deixa de reprovar `carregar`. A régua sem `sources` é regravada no próximo portão (`quality.ps1 -Baseline`). O `handoff/<ID>-evidencia.json` antigo é ignorado.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.73\.0|M1|item 14|item 9: run start'` → 0 falharam · `-Full` → 1580 casos · 1 falhou (intermitente: v3.65.10 A, sozinho 41/0) · C3 ok, 3 entradas vivas

**Pendente do stakeholder:** nada.

---

## v3.72 — O padrão de API: a borda HTTP tem régua própria, o erro tem um formato só e o plano declara o contrato que a Task muda (Arquiteto + QA) — 11/12/2026

**Instrução:** (stakeholder, 11/12/2026) "pode revalidar o plano-api-design com as boas praticas de qualidade" e "pode iniciar a v3.72.0". Plano em `melhorias/plano-api-design.md` (três etapas; esta é a etapa 1), com as decisões P1 a P5 da §9 e os achados R1 a R10 da revalidação (§11).
**Classificação:** normativo (`standards/implementation-api-design.md` novo, API-1 a API-12; `implementation-principles.md` §2.3, §6 V23, §7 linhas 30 a 33 e §8; `implementation-appsec-web-api.md` §7, §11 e §13; `stacks/dotnet/guide.md` §11) · modelo (`deliverables/sdd/05-api-model.md`; `implementation-plan.md`, `fix-plan.md`, `external-plan.md` e `technical-delta.md` do Arquiteto; `verdict.md` do QA) · instrumento (`plan.ps1` regra 10 e regra 39) · competência (`roles/quality-assurance/skills.md` §10). Papéis movidos: 2 (Arquiteto e QA).

| Onde | O que muda |
|---|---|
| `implementation-api-design.md` | Doze regras da borda HTTP: rotas, versionamento, verbos, idempotência, sucesso, erro em Problem Details (RFC 9457) com a tabela canônica de status (400 entrada, 422 regra de negócio, 409 duplicata ou conflito, 412 versão desatualizada), coleções, JSON, cache, controller fino, log e documentação. Cada regra diz como se verifica. |
| `implementation-principles.md` | Caso 5 do teste de arquitetura (a borda não referencia adaptador fora da composição), V23 na Ficha (gerador da OpenAPI e teste do `no-store`), Q30 a Q33 no Quadro. Q30 e Q31 ficam na frente 2 do QA até a medida existir (v3.72.2); Q32 e Q33 bloqueiam o merge. |
| appsec · .NET §11 · `05` | O corpo de erro e a escolha entre 400, 409 e 422 saem desses textos e passam a remeter à API-6, e a contradição do .NET §11.2 (409 para regra de negócio) some. O `05` ganha as Convenções (paginação, cursor, dinheiro, OpenAPI), o catálogo de `type` e o campo "Idempotência · cache · concorrência" por área. |
| `implementation-plan.md` · `plan.ps1` regra 39 | O "Mapeamento de erro" vira o bloco **Contrato HTTP** (rota, verbo, sucesso, erros, cache e idempotência, com as `API-<n>`). Plano com passo **Anel:** borda e sem o bloco reprova, `API-<n>` inexistente reprova e `n/a` sem motivo reprova. A regra 10 aceita `API-<n>` como citação de standard. A Correção e o plano externo levam o mesmo bloco. |
| `technical-delta.md` · QA `skills.md` §10 · `verdict.md` | "Compatível?" segue a API-2 (incompatível pede `/v2/`). A borda HTTP tem duas réguas na frente 2 (desenho e appsec), e o objeto 2 do veredito traz uma linha por `API-<n>` exigida. |

**Por quê:** o normativo só tinha a segurança da borda. O desenho do contrato ficava com o projeto, e cada Task decidia de novo. O próprio plugin se contradizia: o `05` e o appsec pediam um corpo de erro próprio, e o .NET §11.2 mandava 409 para regra de negócio. O plano do Arquiteto só mapeava erros, e o QA não tinha seção para citar quando a Task tocava a borda (objeto 2).

**Quem passa a ser cobrado de forma diferente:** o Arquiteto escreve o Contrato HTTP em todo plano com passo na borda, e o `plan.ps1` confere. O QA confere esse contrato contra a resposta real.

**Conflitos:** a regra 10 do plano exigia `§<n>` na citação de standard. Agora aceita também `API-<n>`. O formato de erro já publicado num projeto continua, por ADR, naquela versão (P1).

**Como saberemos que funcionou (no próximo sprint com borda HTTP):** todo plano com passo na borda tem o Contrato HTTP, com `API-<n>` (regra 39). Nenhum veredito do QA reprova por status trocado (409 × 422) sem que o plano tenha citado a API-6.

**Projeto antigo:** o sprint aprovado antes de 11/12/2026 tem a regra 39 como n-a. O plano antigo com "Mapeamento de erro" continua legível. A nova regra vale para o plano escrito a partir de hoje.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.72\.0|v3\.69\.1|plan\.ps1' -Suites check` → 193 casos · 0 falharam · `-Full` → 1569 casos · 0 falharam · FIM exit=0 (C3 ok: R17 bloco v3.72 com 4390 bytes, 3 entradas vivas).

**Pendente do stakeholder:** nada. As etapas 2 (perfis de stack, v3.72.1) e 3 (conferência mecânica Q30 e Q31, v3.72.2) são `PATCH` sem entrada nova.

---

## v3.71 — O modelo pelo trabalho: o dev sobe a sonnet só pela falha do código dele, e o executor de Task roda em haiku (SM) — 11/12/2026

**Instrução:** (stakeholder, 11/12/2026) "vamos trabalhar no plano /melhorias/plano-consumo-medido.md"; decisões em formulário, todas pela recomendação: D7 congelamento liberado, D6 este plano antes do padrão de API, D1 o sonnet vale para uma instância, D2 o executor direto para haiku. Plano em `melhorias/plano-consumo-medido.md` (cinco entregas; esta é a Entrega 1: M1, M2 e M8).
**Classificação:** regra (`sprint-run.md` passo 3 e §Modelo por papel; `working-rules.md` R27) · instrumento (`run.ps1` `Get-DevCounter`, `Save-DevCounter`, `Get-PlanSig`, `Reset-DevFail`, `start` e `done -Result gap`; `hooks/common.ps1` `$script:ModelRoles`; `scripts/metrics/transcript-metrics.js` `reads`, `ops` e `--until`) · comportamento de agente (`agents/task-runner.md`, `model: haiku`). Papéis movidos: 1 (SM; o executor de Task é instrumento).

| Onde | O que muda |
|---|---|
| `run.ps1 done -Result gap` | O 🔺 GAP soma em `gap` no `handoff/<ID>.json` (vai ao relatório) e não em `fail`: não sobe o modelo do dev. |
| `run.ps1` (falha do código) | Evidência reprovada no `done` e APP no diagnóstico do operator continuam em `fail`, agora com `planSig` (SHA-256 do plano na hora). |
| `run.ps1 start` | Plano emendado desde a última falha zera o `fail` (run-log: "plano emendado: o escalonamento recomeça"). O sonnet vale para **uma** instância: depois do disparo, o `fail` zera (D1). A chave `developer` do `models.json` continua vencendo. |
| `agents/task-runner.md` · `models.json` | O executor de Task passa a `haiku`. A chave `"task-runner"` entra no `models.json` (`"sonnet"` desfaz a troca sem versão nova), e a G17 confere. Não confundir com `"executor"`, o perfil Arquiteto executor. |
| `sprint-run.md` · R27 · `how-to.md` | O texto do escalonamento e do modelo do executor seguem as duas mudanças. |
| `transcript-metrics.js` | `reads` (custo de cada leitura no contexto), `ops` (custo por operação, `verify` do dev, `plan.ps1` por regra, `run.ps1` do executor, negações das guardas) e `--until`. |

**Por quê:** no garden (S7–S9, US$ 259,6), o dev teve 64 GAPs e nenhum era de capacidade dele. Mesmo assim, 17 de 30 Tasks escalaram, com 52 instâncias em sonnet (US$ 25,75), e a T-120 ficou no sonnet com 13 "falhas" que eram GAP de plano. O executor fez trabalho mecânico em sonnet: 71 instâncias, US$ 21,8, saída média de 386 tokens por chamada. A sessão do run já orquestra em haiku.

**Quem passa a ser cobrado de forma diferente:** o executor de Task roda em haiku e segue a linha que o script imprime, como antes. O dev só ganha o sonnet pela falha do próprio código.

**Conflitos:** a R27 dizia "falha de papel (🔺 GAP, teste vermelho, evidência reprovada)". O GAP sai da lista, e a R27 foi reescrita junto.

**Como saberemos que funcionou (no próximo sprint do garden, por Task fechada):** instâncias do dev em sonnet de 35 % para ≤ 10 %; US$ do executor por instância de 0,248 para ≤ 0,03 (mediana). Freios que não podem subir: GAPs do dev por Task (2,1), negações das guardas ao executor (G7 ×3, G8 ×3) e o `done` repetido (34 pares `done→done` em 182). Se um freio subir, `"task-runner": "sonnet"` no `models.json` do projeto desfaz a M2 antes da próxima entrega.

**Projeto antigo:** nada a fazer. O `handoff/<ID>.json` sem `gap` nem `planSig` vale com 0 e vazio, e o `planSig` vazio nunca zera a conta.

**Evidência (R19):** `run-all-tests.ps1 -Only 'M1|M2|models\.ps1|G17|item 14|item 9'` → 242 casos · 0 falharam · `-Full` → 1562 casos · 0 falharam · FIM exit=0 (C3 ok: R17 bloco v3.71 com 4113 bytes, 3 entradas vivas) · `transcript-metrics.js cost|reads|ops` na janela da §2 (23/11 11:36 a 08/12 07:49) → US$ 259,6, Arquiteto US$ 145,4, executor US$ 21,8, 258 `verify` RODANDO, 13 leituras do template e 191 execuções do `plan.ps1` em 79 instâncias, iguais ao plano. As reprovadas dão **95**, não 46: são 97 com exit ≠ 0. O plano foi corrigido.

**Pendente do stakeholder:** nada. `agents/task-runner.md` aplicado pela decisão D2.

---

## v3.70 — O portão por regras, não por casos: uma porta só ao stakeholder, o técnico fica com o time e o desconhecido também (SM + Arquiteto) — 06/12/2026

**Instrução:** (stakeholder, 06/12/2026) "o que me incomoda são diversos problemas que não acabam"; "isso está tornando o plugin uma colcha de retalho ou um modelo mais maduro?"; "concordo com a abordagem, pode prosseguir"; decisões em formulário (D1 perguntar sempre na atualização do plugin; D2 nenhum recurso novo até a v3.70.3 no garden; D3 ação física ou externa continua com ele); "segue com a v3.70.0". Plano em `melhorias/plano-v3.70.0-portao-por-regras.md` (quatro entregas; esta é a v3.70.0).
**Classificação:** instrumento (`lib.ps1` `Set-AskRoute`, `Set-AskRouteRepairFailed`, `Convert-RunOutLine`, `Get-HeldSayText`; `run.ps1` `Out` e `Say`; `impasse.ps1 ladder`; `release.ps1`, regra **porta**) · regra (`impasse-matrix.md` §1 e §1d; `hooks/impasses.json`).

| Onde | O que muda |
|---|---|
| `impasse-matrix.md` §1 · `impasses.json` | `environment`, `environment-repeated`, `stalled`, `no-progress` e `target-flapping` passam de `direct` a `afterLadder`. |
| `Set-AskRoute` (R-A, porta única) | O tipo `afterLadder` ou `never` sem `waitsFor` grava em espera do degrau 1. Exceção: `-Evidence` em tipo que não é só de script, porque o degrau já passou. |
| `Set-AskRoute` (R-D) | A rota que a matriz não conhece também grava em espera: o estado que nenhuma regra cobre é do time. |
| `Out` e `Say` do `run.ps1` | Com a rota retida, a PRÓXIMA AÇÃO "formulário ao stakeholder" vira o disparo do Arquiteto, com o prompt dos instrumentos. As linhas com "stakeholder" ou "formulário" viram contexto para ele. A fala diz que o time resolve. |
| `Set-AskRouteRepairFailed` | O reparo que falhou passa a rota técnica ao degrau 1, não ao formulário. |
| `impasse.ps1 ladder` | A rota técnica só sobe com `-Type external-action`, `configuration` ou `accepted-risk` e o `-Detail` do que só o stakeholder faz. |
| C3, regra **porta** | Gravar a `.ask-route` fora do `Set-AskRoute` reprova a entrega. A linha do gancho que só anota o uso leva `# porta-única:`. |

**Por quê:**
- No garden (S7–S8), 32 de 55 subidas ao stakeholder eram de tipos técnicos, e 30% do run-log repetia a mesma ação.
- A v3.68.2 já tinha a matriz, mas não uma porta: 36 pontos gravavam a rota e cada ramo novo fez o mesmo.
- No portão do S8 (06/12), três perguntas seguidas eram do time.
- Agora a regra mora num lugar e a C3 a garante.

**Projeto antigo:** nada a fazer. A rota técnica que já estava gravada continua como está, e a próxima passa pelo degrau.

**Evidência (R19):** `run-all-tests.ps1 -Full` → 1529 casos, 1 falha intermitente (paridade do CDP, 8/0 na repetição) · `-Only 'v3\.70'` → ver a entrega no `CHANGELOG.md`.

### Addendum v3.70.1 — o laço geral: a mesma ação com o mesmo estado sai no máximo 2 vezes e depois sobe um degrau (SM + Arquiteto + PO) — 07/12/2026

**Instrução:** (stakeholder, 07/12/2026) "Segue com a v3.70.1". Segunda entrega do plano `melhorias/plano-v3.70.0-portao-por-regras.md` (R-B).
**Classificação:** instrumento (`lib.ps1` `Test-NextLoop`, `Get-NextLoopKey`, `Get-NextLoopState`, `Get-NextLoopLines`, `Convert-LoopContextLine`; `run.ps1` `next` e `Say`) · regra (`impasse-matrix.md` §1d, **Laço**).

| Onde | O que muda |
|---|---|
| `Convert-RunOutLine` | A primeira PRÓXIMA AÇÃO do `next` passa pelo histórico. Pela 3ª vez com a mesma chave e o mesmo retrato, o `next` dispara o Arquiteto; pela 4ª, o PO; pela 5ª, a porta única. |
| Saída depois do laço | O disparo original (agente, prompt, depois) vira "contexto do laço — não repita", e a ação pendente da G20 passa a ser a do degrau. |
| `Say` | A fala do laço diz que o time vai mudar o caminho, sem formulário. |
| run-log | Cada subida grava "laço: a mesma ação N vezes sem mudar o estado → <degrau>". |

**Por quê:** no garden (S7–S8), 249 de 833 linhas do run-log (30%) eram laço. Cada caso tinha um contador próprio (73 linhas), e o caso sem contador não parava.

**Projeto antigo:** nada a fazer. O histórico começa no primeiro `next` com a v3.70.1.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.70\.1'` → 4/0 · `-Full` → 1533 casos, 1 falha intermitente (v3.65.5, 63/0 na repetição).

### Addendum v3.70.2 — estado gravado: a rodada registra quem é e como terminou, e o achado diz o que o fecha (SM + Arquiteto + QA) — 07/12/2026

**Instrução:** (stakeholder, 07/12/2026) "siga para o próximo passo". Terceira entrega do plano `melhorias/plano-v3.70.0-portao-por-regras.md` (R-C).
**Classificação:** instrumento (`lib.ps1` `Save-RunRecord`, `Set-RunRecordState`, `Get-RunRecordState`, `Get-RunInterruptedNote`, `Enter-TargetLock`, `Exit-TargetLock`, `Test-TargetLockOwnerProcess`, `Stop-TargetLockHolder`, `Read-ValidationFindings`; `quality.ps1`; `gate.ps1`) · modelo (`sprint-validation.md` do QA, coluna **Fecha com**) · regra (`impasse-matrix.md` §1d, **Estado gravado**).

| Onde | O que muda |
|---|---|
| `runs/<id>.json` | O accept e o target (pela trava do alvo) e o `quality.ps1` gravam o registro da rodada. O `-Kill` o marca como encerrada, e o "rodando" com o processo morto é a rodada interrompida. |
| Trava do alvo | A trava aponta o registro. O dono é reconhecido por ele, mesmo no shell do agente; a heurística da v3.69.7 fica para a trava sem registro. |
| `gate.ps1` (medir) | A rodada anterior interrompida ou encerrada vira o motivo de medir de novo. |
| `validation.md` (QA) | Coluna **Fecha com**. O achado de ambiente vai pelo que ela diz: medir, reparar e repetir, ou o comando que o operator roda. |

**Por quê:** no garden (S8), o portão deduzia o dono da trava pela linha de comando e a natureza do achado pelo texto, e errou as duas vezes: o accept no shell do agente foi ao stakeholder, e a régua foi ao reparo do alvo. Gravado, não precisa deduzir.

**Projeto antigo:** nada a fazer. A trava e o `validation.md` sem os campos novos seguem pelo caminho antigo, e o QA passa a escrever a coluna nas rodadas novas.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.70\.2|v3\.69\.7'` → 70/0 · `-Full` → 1540 casos, 0 falhas.

### Addendum v3.70.3 — tirar os retalhos que as regras cobrem (SM + Arquiteto) — 07/12/2026

**Instrução:** (stakeholder, 07/12/2026) "Segue com a v3.70.3". Quarta entrega do plano `melhorias/plano-v3.70.0-portao-por-regras.md` (§4, §10).
**Classificação:** instrumento (`gate.ps1`; `lib.ps1` `Set-AskRoute`, `Update-HeldRunLog`, `Test-TargetLockOwnerProcess`, `Get-GateState`; `run.ps1` `Add-RunLog`).

| Saiu | Quem cobre |
|---|---|
| Contador do "pedido 7" (v3.63.1: o mesmo `result.json` pedindo reparo de novo) | R-B (v3.70.1): Arquiteto na 3ª vez |
| Expressão da régua sobre o texto do achado (v3.69.7) | coluna **Fecha com** (v3.70.2); sem ela, o reparo, e a R-B se não andar |
| Heurística do dono da trava: `progress.json` e filhos (v3.69.7) | registro da rodada (v3.70.2) |
| Linha "→ stakeholder" no run-log da rota retida | `Update-HeldRunLog`: a porta única reescreve a linha da chamada |

**Ficou:** os contadores que contam "rodou e falhou de novo" (o estado mudou entre as vezes: a R-B não cobre) e os que levam o conhecimento do caso no prompt. Os 36 pontos de rota passam todos pela porta única, e a C3 garante. O inventário e o critério dos próximos cortes (o campo e o braço NT do benchmark) estão no §10 do plano.

**Projeto antigo:** a trava do alvo de antes da v3.70.2 (sem registro) só é reconhecida pela linha de comando. O `validation.md` sem a coluna **Fecha com** manda o achado de ambiente ao reparo.

**Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.70|v3\.69\.7|v3\.63|v3\.65'` → 532/0 · `-Full` → 1543/1 (intermitente v3.66.2, sozinho 7/0); C3 ok.

---

## v3.69 — A régua de qualidade: o sistema cresce dentro do padrão em qualquer tecnologia — uma medida comum, comparada com o estado aceito do projeto (SM + Arquiteto + Dev + QA) — 05/12/2026

**Instrução:** (stakeholder, 05/12/2026) "Esses padrões de qualidade e de validação de crescimento da aplicação seguindo as regras e respeitando essas boas práticas precisam ser validados independente da técnologia de construção .NET, Java, Angular, React,... tudo seguindo os padrões no standards"; "como saber se um componente não foi construído de maneira duplicada ou um código ter atingido um nível de crescimento em linhas de código, complexidade e dependências exessivas?"; "sim, escreva o plano da versão em melhorias/"; decisões em formulário (05/12) e "sim, crie a branch e comece". Plano em `melhorias/plano-v3.69.0-regua-de-qualidade.md` (quatro entregas; esta é a v3.69.0).
**Classificação:** regra (nível 1: §2.4, §4.4 ampliado, §4.8, §4.9, linhas 25–29 do §7) · formato de documento (`measure.json`, `baseline.json`, `growth.md`; seção Módulos e Mapa provisório do `03`) · instrumento (`quality-lib.ps1`, `quality-formats/`, `quality.ps1 -Measure -Baseline -Init`, `gate.ps1`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `standards/implementation-principles.md` | §2.4 · §4.4 · §4.8 · §4.9 · §7 | Módulos vêm do SDD técnico e a pasta reflete o módulo. Limites novos: 300 linhas por arquivo, 9 módulos de dependência, 0 ciclos, clone até 30 linhas ou 100 tokens no diff, duplicação que não sobe. Responsabilidade única, substituição e segregação com verificação. A régua: novo cumpre o limite, antigo acima dele não cresce, exceção só com `DT`. Linhas 25–29; a linha 1 também pelas arestas; "não configurado" das linhas 1, 6, 8 e 25–28 reprova pelo calendário. Decisões SIZE-LIMITS, MODULES-SDD e RULER |
| `standards/quality-measure.md` (novo) | | O formato comum (`measure.json`), o adaptador `guards.json → quality.measure`, a régua (`baseline.json`), o calendário e onde cada linha do §7 lê a medida |
| `deliverables/sdd/03-architecture.md` | Módulos · Mapa provisório | Tabela módulo · pasta · responsabilidade e o mapa provisório com o `DT` de cada linha |
| `scripts/checks/quality-lib.ps1` (novo) · `quality-formats/` (novo) | | Mede arquivos, linhas, módulo e anel (Ficha V1–V4, inclusive a linha única `V1–V4` dos perfis); roda as ferramentas e lê ESLint, dependency-cruiser, jscpd, SARIF e `custom`; sem ferramenta de arestas, varre os imports (JS/TS, Kotlin/Java, C#, Python, ou `quality.imports.pattern`). Calcula dependências por módulo, ciclos, arestas de anel e clones; compara com a régua; escreve o `growth.md` |
| `scripts/checks/quality.ps1` | medida · régua | Toda chamada mede e grava `measure.json` e `growth.md`; as linhas Q1, Q6, Q8 e Q25–Q29 saem da medida. `-Measure` (só a medida), `-Baseline` (mostra), `-Baseline -Init` (grava a primeira; a segunda é recusada), `-EnforceFrom`. A linha `régua:` diz se a falha reprova ou avisa |
| `scripts/checks/gate.ps1` · `lib.ps1` `Copy-Proof` | portão aprovado | O portão passado vira a nova régua (uma vez por medida; projeto existente sem régua não ganha uma aqui). O `growth.md` vai para a prova da rodada |
| `standards/stacks/react/quality.md` · `angular/quality.md` · `deliverables/team-project/guards.json` | `measure` | O bloco pronto para copiar (ESLint com limites em 0, dependency-cruiser, jscpd) e as chaves `measure`, `imports`, `limits` e `architectureDoc` |

### Por quê
A régua do §4.4 existia, mas sem medida ela não era cobrada: chave vazia em `quality` virava "não configurado" e caía no julgamento do QA. Ninguém media o crescimento do arquivo e do módulo, a dependência entre partes do sistema nem a cópia que o percentual do projeto esconde. E o que se media dependia da ferramenta de cada stack. Agora a medida tem um formato só. Linhas, dependências, ciclos e camadas o plugin calcula sozinho a partir da lista de arquivos e das arestas de import. O legado entra na régua sem precisar ser corrigido antes e não pode piorar.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Arquiteto | Declara os módulos e a pasta de cada um no `03` (e o Mapa provisório no sistema existente); a Ficha diz "não aplicável" com o substituto, ou a regra sem medida reprova |
| QA | Lê no portão as linhas Q25–Q29 e o `growth.md` da prova; a linha que falha vira achado com causa, como as outras |
| SM / sessão | Grava a régua do projeto existente com `quality.ps1 -Baseline -Init` (até o `/sm sprint0 quality` da v3.69.2); o portão aprovado a atualiza sozinho |

### Conflitos com o processo vigente
- §4.4 dizia "acoplamento ≤ 9" por classe, sem medida: a linha nova mede por módulo, pelas arestas. As duas ficam; a de módulo é a medida.
- "Não configurado" não reprovava. Passa a reprovar só no calendário da decisão 2 do plano (novo: já; existente: depois do sprint 0 e de um sprint de aviso). Antes dele, a linha avisa.

### Como saberemos que funcionou
No primeiro sprint com a régua, o `growth.md` do portão mostra por módulo o que cresceu. Nenhum arquivo acima de 300 linhas cresce sem `DT` e nenhum ciclo novo passa pelo portão. Em dois sprints, a rodada de QA cita a Q25–Q29 com o número em vez de "o arquivo está grande".

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| casos novos e os do `quality.ps1` | `run-all-tests.ps1 -Only 'v3\.69\.0\|quality' -Suites check` | 115 casos · 0 falharam | ✅ |

### Pendente do stakeholder
Nada nesta entrega. As fases de plano, construção e `fix` (v3.69.1), o sprint 0 com diagnóstico e estimativa e o registro de débito (v3.69.2) e as outras stacks (v3.69.3) seguem o plano.

### Addendum v3.69.1 — a régua no plano, na Task e no fix: o Arquiteto planeja com as medidas, o dev fecha sem violação no diff e a Correção não faz o arquivo crescer (SM + Arquiteto + Dev + QA) — 05/12/2026

**Instrução:** (stakeholder, 05/12/2026) "vire para develop e faça o pull e pode começar branch seguinte", a segunda entrega do plano `melhorias/plano-v3.69.0-regua-de-qualidade.md` (§5.2–§5.5 e §7). **Classificação:** formato de documento (§2a do plano com `split:`, `split-by:`, `debt:` e `· responsabilidade:`; regra 38; regras 8 e 10 conferidas; C9 no mini-plano do fix; `inventory.md`) e instrumento (`quality-phases.ps1` e `inventory.ps1` novos; recorte da ficha no `run.ps1` e no `external-plan.ps1`; linhas `régua`, `responsabilidade` e `passos` no `plan.ps1`; a medida da Task no `verify.ps1` full; R7-qualidade no `close.ps1`; C9, item 11 e a régua que desce no `fix.ps1`; `growth.md` e as frentes do QA no `gate.ps1`).
**Por quê:** a v3.69.0 media só no portão, quando o arquivo de 400 linhas já estava pronto e a correção virava retrabalho de sprint. Agora o Arquiteto recebe as medidas no recorte da ficha e planeja a saída do arquivo grande (dividir, outra Task, débito registrado). O `plan.ps1` confere a saída, a pasta do módulo, a frase de responsabilidade e o nome parecido com uma peça do inventário. O verify full mede os arquivos de produção da Task, e o `close.ps1` não fecha com violação medida no diff. A Correção do fix não faz crescer arquivo acima do limite, e o fechamento grava a régua mais baixa quando o arquivo diminuiu. Ao QA fica o que a ferramenta não mede: responsabilidade (§4.8), nomes (§4.1) e o que escapou às Tasks no `growth.md`. **Sprint antigo:** com o ③ aprovado antes da v3.69.1, as regras novas do plano e da Task ficam n-a. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.69|quality|v3\.57\.7|v3\.63\.0 H' -Suites check` → 239 casos · 0 falharam.

### Addendum v3.69.2 — sprint 0 e débito: o projeto existente sabe quanto está fora da régua, quanto custa adequar e como pagar (SM + PO + Arquiteto + QA) — 05/12/2026

**Instrução:** (stakeholder, 05/12/2026) "vire para develop e faça o pull e pode começar branch seguinte", a terceira entrega do plano `melhorias/plano-v3.69.0-regua-de-qualidade.md` (§5.1 e §6). **Classificação:** regra (R35: a frente `qualidade` do sprint 0 na retomada e pelo `/sm sprint0 quality`; a Planning com a reserva de débito) · formato de documento (`quality-diagnosis.md` do QA, `quality-adequacy.md` do Arquiteto, `## Débito técnico` do Product Backlog, linha **Estratégia de adequação** do quadro, **Valor da unidade** no README §2a, bloco da retrospectiva) · instrumento (`quality-debt.ps1` novo; `quality.ps1 -Diagnose -Adequacy -Debt -Repeated`; QUA-* e `close -Strategy` e `quality` no `foundation.ps1`; o débito do portão no `gate.ps1`; o DT pago sai das exceções no `quality-lib.ps1`).
**Por quê:** a v3.69.0 gravava a régua do projeto existente sem dizer o tamanho do que ficava fora dela, e a exceção com DT só se escrevia à mão. Agora o sprint 0 mede, o QA confirma que a medida retrata o projeto e o Arquiteto revisa a estimativa de cada DT. O stakeholder escolhe na review como pagar: adequação antes, reserva por sprint ou só os gates. As exceções saem do script, presas ao DT, e o DT pago sai sozinho da régua. O achado que se repete em dois sprints vira proposta de verificação automática na retrospectiva. **Projeto antigo:** o sprint 0 fechado antes da v3.69.2 recebe a frente pelo `/sm sprint0 quality`; sem ela, nada muda. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.61|v3\.69\.2' -Suites check` → 43 casos · 0 falharam.

### Addendum v3.69.3 — as outras stacks: .NET, Java, Kotlin, Python e Go medem com as próprias ferramentas, no mesmo formato (Arquiteto + QA) — 06/12/2026

**Instrução:** (stakeholder, 05/12/2026) "pode começar", a última entrega do plano `melhorias/plano-v3.69.0-regua-de-qualidade.md` (§4.2 e §7). **Classificação:** instrumento (conversores `roslyn-metrics`, `pmd-cpd` e `jdeps`; mensagens novas no `sarif`; varredura de import do Go e arestas com nome com ponto no `quality-lib.ps1`) · formato de documento (bloco `measure` nos perfis .NET e Kotlin/Android; perfis só de qualidade de Java, Python e Go, com os identificadores `JV-Q`, `PY-Q`, `GO-Q`).
**Por quê:** a régua tinha conversor e perfil pronto só para React e Angular, e as outras stacks dependiam do `custom` ou ficavam sem funções, clones e arestas medidos — a regra comum a todas as tecnologias, que é o objetivo da v3.69, só valia de verdade em duas. Agora cada perfil traz o bloco `measure` para copiar, e a conferência lê os blocos de todos os perfis e recusa a ferramenta sem conversor. **Projeto antigo:** nada muda até o Arquiteto copiar o bloco para o `guards.json`. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.69\.3' -Suites check` → 65 casos · 0 falharam.

### Addendum v3.69.5 — a medida na subpasta do app: a chave `dir` em cada ferramenta (Arquiteto) — 06/12/2026

**Instrução:** (stakeholder, 06/12/2026) "faça a v3.69.5 com a chave dir", depois de ver como aplicar a régua num projeto com o app em `source/`. **Classificação:** instrumento (`dir` em `quality.measure`, no `quality-lib.ps1`) · formato de documento (`standards/quality-measure.md` §3, perfil Angular).
**Por quê:** num projeto com o app numa subpasta, a ferramenta que grava caminho relativo à pasta onde rodou tinha as arestas e os clones descartados sem aviso — a régua parecia medida e não estava. Agora o Arquiteto declara a pasta, e o plugin roda lá e corrige os caminhos. **Projeto antigo:** sem `dir`, nada muda. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.69\.(3|5)' -Suites check` → 66 casos · 0 falharam.

### Addendum v3.69.6 — o detekt medido de verdade: o SARIF pelo nome da regra e o número medido (Arquiteto) — 06/12/2026

**Instrução:** (stakeholder, 06/12/2026) "pode corrigir o plugin primeiro", depois do ensaio da medida sobre o código do SunScape. **Classificação:** instrumento (conversor `sarif`) · formato de documento (comando do CPD nos perfis Kotlin/Android, Java e .NET; `standards/quality-measure.md` §3).
**Por quê:** num projeto Kotlin/Android, a régua parecia medida e não estava. O método longo e a lista longa de parâmetros do detekt sumiam da Q6, a lista de parâmetros nunca reprovava com o limite do perfil, e o CPD dos perfis não rodava no PMD 7.9. Agora a Q6 do detekt bate com o próprio detekt, e a duplicação é medida. **Projeto antigo:** quem copiou o comando do CPD com `--report-file` troca pela forma do perfil. A Q6 pode passar a mostrar violação que antes sumia. Na régua em aviso, ela avisa. Na régua em vigor, reprova no portão seguinte, como qualquer violação medida. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.69' -Suites check` → 196 casos · 0 falharam.

### Addendum v3.69.7 — o impasse do alvo e do app que o time resolve sem subir ao stakeholder (SM + Arquiteto) — 06/12/2026

**Instrução:** (stakeholder, 06/12/2026) "verifique o que é correção no plugin para o time poder atuar nesse tipo de situação e não ter subido para mim", sobre o portão do sprint 8 do garden. **Classificação:** instrumento (`lib.ps1` `Test-TargetLockOwnerProcess`; `gate.ps1` alvo preso e app recusado) · regra (`sprint-run.md` §Portão, item 2).
**Por quê:** duas perguntas falsas no mesmo portão. O accept que o Arquiteto rodou dentro do shell do agente não foi reconhecido como do plugin, e o aceite que passava cenários foi ao stakeholder como "teste preso". Encerrado à mão, ele não gravou resultado. O portão leu a recusa antiga (APK de antes da regeração) como "recusado depois do Arquiteto" e perguntou de novo. A rodada seguinte deu 64/64. Agora o dono com a hora de criação batendo e prova do accept (progress.json ou filho do plugin) é do plugin. O script do plugin parado no próprio projeto é encerrado pela sessão (até 2 vezes). O APK mais novo que a recusa é medido de novo pelo operator. No mesmo portão, o achado de ambiente da régua de qualidade ia ao reparo do alvo e ao aceite, em laço. Agora vai à medição contra a régua, e a régua mais nova que a medição a torna velha. **Projeto antigo:** nada a fazer. **Evidência (R19):** `run-all-tests.ps1 -Only 'v3\.69\.7|v3\.65\.1[02]' -Suites check` → 67 casos · 0 falharam.

---

## v3.68 — O comando tratado pelo que ele faz: o prazo anda com a suíte que anda, o teto duro é a última trava e cada falha de ambiente diz a causa (SM + Arquiteto + Dev + QA) — 05/12/2026

**Instrução:** (stakeholder, 04/12/2026) "verifique no projeto garden sprint 8 as tasks T-108 e T-122 que ambos falharam por problema de ambiente no docker, veja se não é um problema que o plugin poderia tratar"; depois, "não seria possível ter uma indicação do que foi o comando iniciado e sobre a sua função determinar se realmente precisa encerrá-lo além de medi-lo e tratá-lo devidamente como o comando precisa?" e "pode implementar como v3.68.0". Plano em `melhorias/plano-v3.68.0-comando-pelo-que-faz.md`.
**Classificação:** instrumento (`lib.ps1` `Invoke-ProjectCommand`, perfil e histórico; `verify.ps1`; `run.ps1` rota da queda; `accept.ps1`; `plain.ps1`) · formato de documento (`command-history.jsonl`, `cause` e `limits` no `result.json`, `verify.profiles` no `guards.json`).

### O caso
No S8 do garden, a T-108, a T-111 e a T-122 pararam como "problema no ambiente de teste (emulador ou Docker)". O garden não usa Docker, e a T-108 nem usa emulador. A suíte do Karma andava sem falha (3363 de 3497, 2978 de 3388) quando o teto fixo de 40 min (`verify.timeoutMinutes`) a derrubou. A mensagem era a de processo travado. O run mandou reparar o alvo e abriu um dev novo, que rodou a mesma suíte até o mesmo teto, e na 2ª queda subiu ao stakeholder pedindo um "reparo fora do repositório". As suítes verdes do sprint já levavam 93–99% do teto desde 02/12, e o aviso dos 80% saía em toda Task sem que ninguém o lesse.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `scripts/checks/lib.ps1` | `Get-CommandProfile` · `Invoke-ProjectCommand` | O perfil sai da chave: **contado** (`suite*`, `focused`, `accept-*`), **finito** (o resto) e **residente** (`watch`, fora deste laço). `verify.profiles.<chave>` troca `kind`, `pattern`, `stallMinutes`, `silenceMinutes` e `hardCapMinutes`. O `timeoutMinutes` vira o prazo de **partida**. Contado: depois de 5% do total, ou de 2 min de contagem, o prazo é a projeção pelo ritmo. Finito: no prazo, com bytes novos no log dentro da janela, ganha mais uma janela. Calado no prazo: o "não devolveu o controle" de sempre. Teto duro: o maior entre 3× o tempo esperado e 2× a partida; chegar nele andando é `cap`, com o fato no log (`TEMPO MÁXIMO:`) |
| `scripts/checks/lib.ps1` | histórico | `.team-project/verify/command-history.jsonl`: uma linha por rodada, com hash de chave e comando, desfecho, tempo, contagem e segundos por teste, semeado pelos `result.json` na primeira leitura. Com 3 verdes, a partida sobe ao p90 × 1,5 quando passa do configurado. O ritmo 2× o histórico no comando calado vira a causa `slow` |
| `scripts/checks/verify.ps1` | `Invoke-Logged` · aviso de 80% | `cap` → repete uma vez com o teto dobrado. Passou: vale, com o aviso de ajustar o prazo. Chegou de novo: exit 4 com causa `ceiling` e o caminho do Arquiteto. Cada comando grava `cause` e `limits`. O verde que estendeu o prazo avisa. O aviso dos 80% (v3.52.3) traz a tendência e não diz mais que passar do teto vira falha de ambiente |
| `scripts/checks/run.ps1` | `done -Result env` | Sem queda do accept na árvore, a causa do verify decide: `ceiling` vai ao `/arc question` (prazo do projeto ou tamanho da suíte), sem reparo, sem dev novo e sem contar queda. Outra causa do verify segue como queda, mas sem `target.ps1 -Repair` e com a causa no texto e no run-log |
| `scripts/checks/accept.ps1` | executor do projeto | Executor que chega ao teto duro andando diz isso. O prazo citado é o final, não o de partida |
| `scripts/checks/plain.ps1` | `Get-PlainReason` | Cada causa tem a sua frase: a suíte que passou do tempo máximo, a máquina ocupada ou suspensa, o emulador ou aparelho, o Docker só com Docker, e "problema no ambiente de teste" por último. "emulador ou Docker" saiu |
| `how-to.md` | verify | O prazo pelo que o comando faz, `verify.profiles`, o histórico e as causas |

### Fora desta versão
- CPU da árvore como sinal de vida e o encerramento por silêncio antes do prazo. Sem a CPU, um `ng build` calado por 2 min seria encerrado. O silêncio só decide no prazo, como antes.
- A tendência de crescimento da suíte como dívida técnica no fechamento do sprint: por ora, só no aviso do verify.

### Addendum v3.68.1 — o app se fecha pelo plugin, a permissão negada vai ao Arquiteto e a pergunta ao stakeholder já sai no formato (SM + Arquiteto + Dev) — 05/12/2026

**Instrução:** (stakeholder, 05/12/2026) "pode corrigir na v3.68.1 com os pontos 2 e 4", sobre o relato do S8 do garden. **Classificação:** instrumento (`target.ps1` `-StopApp`/`-RestartApp`; `run.ps1` `done -Result env`; `lib.ps1` `Add-AskRoutePlain`, `Get-AskFormLine`, `Get-PermissionDeniedPattern`; `impasse-lib.ps1` `Add-RoutePending`; G14 e G3 no `pre-tool.ps1`) e processo (roteiro do dev; `impasse-matrix.md`, linha `technical` da permissão negada).
**Por quê:** na T-115, a nota K-55 do Arquiteto mandava rodar `adb shell am force-stop`, o classificador de permissões negou e a Task parou como "ambiente": reparo do alvo e dev novo não mudam uma permissão. Agora o app se fecha e reabre pelo `target.ps1`, a G14 indica esse verbo, e a negação lida no relatório do dev vai ao `/arc question` sem contar queda e sem formulário. A pergunta ao stakeholder da pendência 234 teve 4 recusas da guarda e nenhum formulário. Agora a fala ao stakeholder do run grava a pendência na §7 e imprime o prefixo e o formato que a G3 confere, e a recusa da G3 traz o prefixo já gravado. **Fora desta versão:** não travar a revisão final por Task bloqueada por ambiente, que muda o processo e espera a decisão do stakeholder.

### Addendum v3.68.2 — o impasse pela causa: cada Task parada vai ao dono da causa, e a pergunta ao stakeholder só sai depois do degrau certo (SM + Arquiteto + PO) — 05/12/2026

**Instrução:** (stakeholder, 05/12/2026) "Esse tipo de falha não é tratada o impasse para saber para onde deveria ser encaminhado?", depois "precisa identificar outros furos que podem não passar no impasse" e "implemente e destrave o garden". Plano em `melhorias/plano-v3.68.2-impasse-pela-causa.md`. **Classificação:** processo (`impasse-matrix.md` §1c causas do bloqueio e §1d rota em espera; `sprint-run.md`, Bloqueio com `-Cause`) e instrumento (`mark.ps1 -Cause`; `gate.ps1` pela causa; `impasse.ps1 ladder`; `.ask-route` com `ready`/`waitsFor`; G24 no `pre-tool.ps1`; C3 no `release.ps1`).
**Por quê:** no portão do S8 do garden, seis Tasks em 🔴 viraram uma pergunta de "ambiente" ao stakeholder, mas as causas eram do time (teto de tempo, passo do executor, falha do plugin já corrigida). A causa agora é campo do bloqueio e decide o dono. O que é do time vai ao dono e, sem solução, ao degrau 1; só a causa do stakeholder abre o formulário. A rota que espera o reparo, o degrau 1 ou o PO não passa pela G24. A trilha distingue "respondido" de "superado", a pendência da rota vence quando as Tasks saem de 🔴, e a Task parada numa versão anterior do plugin é retomada uma vez.

---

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

### Addenda v3.67.1 e v3.67.2 — relocados, íntegros, para [`process-changelog-archive.md`](process-changelog-archive.md) (R17: o bloco v3.67 chegou à barreira) — 02/12/2026

### Addendum v3.67.12 — o run por um caminho só: o `next` é a fonte do que a sessão faz (SM) — 03/12/2026

**Instrução:** (stakeholder, 03/12/2026) "Pq o garden S8 iniciou sem a criação da branch de trabalho e construindo sobre develop?"; depois, "não seria melhor um caminho único melhor organizado e otimizado?" e "pode começar". Plano em `melhorias/plano-v3.67.12-run-caminho-unico.md`. **Classificação:** instrumento (`run.ps1`, `git-flow.ps1`, `lib.ps1`, `hooks/common.ps1`, `stop.ps1`, `session-start.ps1`, `dom-probe.js`) e processo (`sprint-run.md`, `fix-run.md`, `commands/sm.md`, `sm-modes.md`; `sprint-run-session.md` sai).
**Por quê:** a v3.66.2 abriu o run pelo cartão da sessão, e o cartão não dizia para gravar o `.active-run` (só o roteiro dizia). No garden, o fim do S7 e o S8 inteiro rodaram sem marcador: 25 commits na `develop`, sem a `feat/sprint-8`, sem G14, G19, G20 e G22. Agora passo obrigatório da sessão é ação do script: o `next` confere a aprovação do pacote, grava o marcador, abre a branch e apaga o marcador no fim da fila; o `git-flow.ps1` faz o mesmo no fix. As regras do laço saem do `next` uma vez por sessão (`run-loop.txt`), e a citação do roteiro vem com o caminho e as linhas. No mesmo caso, a T-104 parou porque o executor de teste tocava duas vezes o `ion-button type="submit"`: ele guardava só o último clique.
### Addendum v3.67.11 — a Task sem ficha ganha a ficha antes do plano (SM + Arquiteto) — 02/12/2026

**Instrução:** (stakeholder, 02/12/2026) "Mas explique melhor o que eram as fichas e por qual motivo sumiram no S8?"; depois, "sim crie a próxima fix a partir de develop". **Classificação:** instrumento (`run.ps1`) e processo (Planning passo 4, regra 25).
**Por quê:** no S8 do garden, a quebra veio sem ficha (o pedido da sessão não citou o modelo; "fichas de S7 mantidas" por referência), e o `next` caiu calado no plano por História: 19 planos em duas instâncias do Opus, ~US$ 38, contra ~US$ 1,3 por plano pela ficha no S7. Agora o `next` pede antes as fichas que faltam, numa instância curta; o lote só segue se o Arquiteto voltar sem elas, com a linha no `run-log.md`.

### Addendum v3.67.10 — a falha do script do projeto vai ao Arquiteto, não ao stakeholder (SM) — 02/12/2026

**Instrução:** (stakeholder, 02/12/2026) "Pq um erro operacional do time subiu pra mim? Não haveria como o Arquiteto resolver?"; depois, "Sim" à correção. **Classificação:** instrumento (`accept.ps1`, `run.ps1`, `lib.ps1`, `verify.ps1`, `mark.ps1`; matriz §6).
**Por quê:** no S8 do garden, a massa de dados da T-119 falhou porque o `capturar.mjs` fixava a porta 9222, presa por um Chrome do Karma órfão. O emulador estava na tela inicial. Toda falha de massa era ambiente: o reparo reiniciou um emulador sadio, o diagnóstico só tinha AMBIENTE × PROVA, e o vaivém levou ao stakeholder "deixar bloqueado?". Agora a massa com exit diferente de 4 e o alvo de pé é FERRAMENTA DO PROJETO: vai ao Arquiteto, sem reparo, sem queda e sem formulário.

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
## v3.67 — addenda relocados do bloco vivo (R17) — 02/12/2026

O bloco vivo da v3.67 segue em [`process-changelog.md`](process-changelog.md). Estes addenda saíram dele sem alteração, para o bloco caber sob a barreira do R17.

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

## v3.64 — A evidência que o script já sabe, o cartão que só diz o que o plano diz, a árvore e a máquina com dono e o portão que não duplica correção (SM + Arquiteto + Dev + QA) — 18/11/2026

**Instrução:** (stakeholder, 18/11/2026) "consegue fazer uma análise no projeto garden para identificar tudo que gerou retrabalho durante o sprint 6"; depois "monte o plano de correção dos itens 2, 5 e 6", "inclua no plano v3.64.0" (a parada da Q-S6e no Karma), "inclua somente o necessário para resolver no plugin" (o portão que mandava abrir a Q-S6f) e "pode construir". Decisões D1–D8 em formulário, no mesmo dia (`melhorias/plano-v3.64.0.md` §8).
**Medido (piloto, S6, 11 a 18/11):** 58 reprovações do `done` viraram "dev novo, só a evidência, não mude código" — 9 eram só papel, 18 só um comando, 17 repetiam a anterior igual, e com a suíte vermelha o dev não podia mudar código; o cartão dizia "**Verificação:** sem verify" (o estado) e o dev leu "não rode" (T-083, T-093); a T-090 parada em 🔴 deixou 6 arquivos no disco e a T-093 só fechou com um commit à mão (`6e84fcf`); às 19:21 de 18/11 outro projeto da máquina subiu um servidor do adb próprio e um emulador no meio da suíte do Karma — o emulador do piloto caiu e a suíte ficou 2,6× mais lenta — e o diagnóstico mandou abrir Task de configuração; o `validation.md` começado antes da v3.63.0 nunca chegou ao caminho por causa, e o `next` mandou abrir a Q-S6f com a Q-S6e aberta para os mesmos 21 cenários.
**Classificação:** rota (a reprovação do `done` segue a natureza — script, operator, dev, ambiente; repetição idêntica escalona; uma `Q-S<n>` por vez; Q-S em 🔴 vai ao bloqueio) · instrumento (prova registrada e R12 escritos pelo script; checkpoint; `treeIgnore`; diagnóstico da máquina; trava pesada e `machine-lock.ps1`; `inputs` e `lastGreen`) · formato de documento (cartão em duas seções; tabela da rodada com `Cause`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `agents/task-runner.md` | O ciclo, passo 4a | a reprovação do `done` pela natureza: mecânica o script preenche · prova não rodada → operator, sem dev · vermelha ou escopo → dev normal, que pode mudar código · a mesma reprovação pela 2ª vez → Arquiteto (ou stakeholder, ambiente) |
| `roles/developer/templates/delivery-report.md` | Documentos vivos · Ajustes na margem | sem a seção R12, o `done` a escreve; com o verify verde, a saída não precisa ser colada (`### Prova registrada`); a linha de margem que se lê é aviso |
| `roles/quality-assurance/templates/sprint-validation.md` | Rodada 2 | a tabela da rodada é a dos achados (com `Cause` na coluna); o formato antigo converte os achados abertos |
| `sprint-run.md` | §Validação do sprint · Correção do portão | uma `Q-S<n>` por vez, achados novos à aberta com o plano emendado pelo Arquiteto, `**Corrige:**` substitui, 🔴 vai ao bloqueio, o diagnóstico do operator é informação nova; checkpoint antes de medir; a suíte reaproveitada por `inputs` roda de fato na revisão final |
| `how-to.md` | Alvos | um servidor do adb por máquina e uma porta de emulador por projeto; trabalho pesado um por vez (`machine-lock.ps1` para scripts do projeto); `inputs` da suíte; `treeIgnore` e o checkpoint |

### Pendente do stakeholder
Nada.

---

## v3.63 — O portão do QA por marcos: ambiente não vira veredito, a rodada nova mede e julga só o que venceu, cada achado tem causa e dono, e a prova de cada rodada fica no sprint (SM + QA + PO + UX + Arquiteto + Dev) — 17/11/2026

**Instrução:** (stakeholder, 17/11/2026) "Avalie se o processo de QA desde que inicia possui marcos do processo sobre as diversas validações que realiza pois uma falha em um deles não necessariamente poderá reiniciar todo o processo do zero"; "existe na falha dos cenários uma marcação do motivo para talvez resolvê-lo a nível de UX, PO, Arquiteto ou dev?"; "o Kanban, consumption precisam controlar também essa tarefa além de dentro do sprint guardar as evidências das entregas". Formulários do mesmo dia: tudo numa 3.63.0; nomes em inglês; o portão vira item controlado; guardar o resultado e as capturas, sem os logs brutos. Plano em `melhorias/plano-v3.63.0.md`.
**Medido (garden, S6, 15–17/11):** 3 rodadas do portão reprovadas, quase todas por ambiente, e 4 Tasks de correção (Q-S6 a Q-S6d); cada rodada refez a qualidade inteira e os 49 cenários, também depois de correções só na ferramenta de prova; o `validation.md` citava `accept/6/S6/result.md` das rodadas 1 e 2, e só existia o da última; o "Volta para" só tinha dev e Arquiteto, em texto livre; a medição e o julgamento do portão caíram em `n/a · sprint-6` no consumo (~2,1 mi de tokens); o "## Agora" mostrou como trabalhando agentes encerrados havia 37 min.
**Classificação:** instrumento (`gate.ps1`; `accept.ps1 -Resume`; `Get-ProductionTree`, `gate.json`, `proof/`; G16 e registro de agentes) · formato de documento (`validation.md` com `## Frentes` e `## Achados`: ID `S<n>-F<k>`, `Cause`, `State`; `**Cause:**` no GAP; `gate/<ID>.md` com `**Resolution:**`) · rota (a causa decide o dono: PO, UX, Arquiteto, QA, `Q-S<n>`, reparo) · cerimônia (rodada focada do QA).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | passos 4 e 5 da tabela · §Validação do sprint · Gap (natureza → causa) | o portão por marcos (medir só o que venceu, ambiente fora do veredito, prova guardada, causa com dono em ordem fixa, rodada focada); a `Q-S<n>` cita os IDs; quadro e consumo do portão |
| `quality-assurance/templates/sprint-validation.md` · `quality-assurance/README.md` · `agents/quality-assurance.md` | modelo inteiro · `/qa sprint <n>` passos 1, 2, 4 e 5 | tabelas `## Frentes` e `## Achados` com valores fixos em inglês; ID que não se reaproveita; a prova citada por `proof/`; rodada focada sem reabrir frente mantida |
| `developer/templates/gap.md` · `agents/developer.md` · `agents/task-runner.md` | linha do GAP · rota | `**Cause:**` com `appearance`, `design`, `scenario`, `screen`, `requirement`, `process`, `environment` (os nomes antigos são sinônimos); `screen` → UX, `requirement` → PO, `scenario` → QA |
| `user-experience/README.md` · `agents/user-experience.md` | achado ou GAP de tela | o UX acrescenta o caso na especificação da tela e grava a resolução |
| `product-owner/README.md` · `agents/product-owner.md` | achado ou GAP de requisito | o PO decide o que é dele e devolve em `STAKEHOLDER:` o que é do stakeholder; resolução `done`, `code` ou `debt` |
| `scrum-master/templates/sprint-backlog.md` | linha da `Q-S<n>` | os IDs dos achados que ela corrige |
| `standards/scenario-language.md` | §6 (nova) | `-Resume`: identidade do app, hash do cenário, o que o `result.json` passa a trazer |
| `how-to.md` · `hooks/COVERAGE.md` | `/team-status` · pastas · bloco v3.63.0 | a revisão final no `/team-status` e no `kanban.md`; a pasta `proof/`; G16 com o portão; o registro sem sinal; o que o `host_pid` prova |

### Por quê
O portão tinha marcos grossos: a medição valia pela árvore inteira, então qualquer correção refazia tudo, e o aceite que caía no ambiente virava veredito do QA e correção do dev. A falha de um marco reiniciava os outros. E o achado só tinha dois destinos, então o que era da tela ou do critério voltava ao dev, e a especificação continuava sem o caso.

### Conflitos com o processo vigente
Nenhum com regra. Muda a rota da natureza `produto` do GAP (v3.57.0: ia direto ao formulário do stakeholder) — agora passa pelo PO, que é o canal do stakeholder (R22). O "cenário não exercitado reprova o portão" da v3.51 fica: o que muda é que o ambiente é reparado antes de o QA julgar.

### Como saberemos que funcionou
No próximo portão de um projeto com alvo: nenhuma `Q-S<n>` aberta por ambiente; a rodada 2 roda só os cenários que falharam, não rodaram ou mudaram; nenhuma frente de código rejulgada depois de correção só em ferramenta de prova; todo caminho de prova citado no `validation.md` existe no fim do sprint; o consumo separa o custo de cada rodada do portão.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.60 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.63, v3.62, v3.61 | ✅ |
| Comportamento | `run-check-tests.ps1`, casos marcados v3.63.0 | ver `CHANGELOG.md` v3.63.0 | ✅ |
| Entrega | `release.ps1` (C3) | R17 e R18 ok | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`scripts/checks/gate.ps1` (novo), `run.ps1` (portão, `done -Cause`, registro ignorado), `accept.ps1` (`-Resume`), `lib.ps1` (árvore de produção, `gate.json`, achados, prova, causas), `quality.ps1`, `close.ps1` (`proof/<ID>/`), `kanban.ps1`, `team-view.ps1`, `consumption.ps1`, `hooks/subagent-stop.ps1`, `hooks/common.ps1`. Detalhe e suítes no `CHANGELOG.md` v3.63.0.

### Decidido pelo stakeholder (formulários de 17/11)
- Uma entrega só (3.63.0), com os marcos do QA, as causas com dono, o controle no quadro e no consumo e a prova guardada.
- Identificadores novos em inglês; o texto para pessoas continua em português.
- Guardar o resultado e as capturas de cada rodada e de cada Task, sem os logs brutos.

### Addendum v3.63.1 — toda falha de cenário do aceite passa pelo diagnóstico, com a prova do aparelho, e o alvo preso não prende o run (SM + QA + Arquiteto) — 2026-11-18

**Instrução:** (stakeholder, 18/11/2026, sessão `/sm sprint run` do projeto piloto) "Esse erro não era previsto tratar pelo plugin retornando ao dev, ao UX ou ao PO para indicar qual botão acionar e onde ele está?" — com a lista de pedidos do sprint 6 (diagnóstico automático em toda falha de cenário; "app não ficou na frente" com motivo e registro do aparelho; foco e WebView recriada como sinais separados; identidade do app no `-Resume`; órfão de accept no travamento do operator; sonda de travamento pelo progresso; escalonamento do laço de reparo).
**Medido (piloto, S6, 18/11):** um operator travou 600 s e foi encerrado pelo watchdog; o `accept.ps1 -Task S6 -Resume` que ele disparou (PID 15292, de 06:13 a 08:22) segurou o alvo, o reparo recusou "em uso por accept S6", o `target.ps1 -Kill` disse "nada registrado" e o `next` repetiu "reparar e repetir" — o accept recusado não gravava `result.json`, então a contagem do portão nunca subia. Depois, o SC-118 falhou duas vezes ("a conexão com a página caiu", a captura na aba Geral, não na Estufa) e o cenário seguinte parou em "não ficou na frente, foco: nenhum"; o `next` tratou como ambiente, sem diagnóstico; o diagnóstico pedido à mão saiu AMBIENTE sem registro do aparelho. O `-Resume` leu "apk:?" (o APK instalado pelo comando do projeto, sem arquivo local) e rodou todos.
**Classificação:** rota (falha de cenário → diagnóstico antes do ambiente e antes do QA; PLANO → QA ou Arquiteto com o elemento e onde; o alvo preso → esperar ou stakeholder na primeira vez; o navegador da suíte que cai duas vezes no mesmo teste → dev) · instrumento (registro do aparelho e sinal do app no `accept`; identidade do app instalado; trava com hora de criação e pasta; `target.ps1 -Kill` encerra o dono da trava; o `verify` repete a rodada em que o navegador caiu).

| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | §Validação do sprint, item 2 | o diagnóstico antes do reparo e do julgamento; AMBIENTE só com prova; o alvo preso por outro processo; a 3ª repetição do mesmo `result.json` vai ao stakeholder |
| `agents/operator.md` | regra 9 | o diagnóstico vale para toda falha de cenário (Task e portão); lê o registro do aparelho e o sinal; grava `Cenário:`, `Motivo:`, `Elemento:`, `Onde:` e `Dono:`; o órfão sai por `target.ps1 -Kill` |
| `standards/scenario-language.md` | §6 | a identidade do `-Resume` é a do app instalado no aparelho; `signal`, `log` e `environmentSignal` no `result.json` |
| `sprint-run.md` · `agents/operator.md` | §Validação do sprint, item 2 · regra 9 | quem usa o aparelho por `target.ps1 -Who`; duplicado por `-KillDuplicates`; a trava atômica e o `-Unlock` que recusa dono vivo |

**Quem usa o aparelho** (mesmo dia: a sessão e o plugin leram um accept, o invólucro e os observadores da mesma rodada como "três accepts", e dois observadores foram encerrados): `target.ps1 -Who` mostra quem usa o alvo, sem adivinhar por lista de processos; `-KillDuplicates` encerra só o duplicado deste projeto; a trava é atômica, não é tomada de dono vivo que anda e o `-Unlock` recusa com o dono vivo.

**Dois projetos, um emulador** (v3.63.2, mesmo dia, pergunta do stakeholder): a trava do aparelho, comum aos projetos da máquina (`%LOCALAPPDATA%\team-plugin\device-locks`), tomada junto com a do projeto — o accept, o reparo e o `-Release` de um projeto não entram no aparelho que outro usa; o `next` espera ou leva ao stakeholder. Os dois ao mesmo tempo: um `targets.android.serial` por projeto.

**O navegador da suíte que cai no meio** (Karma "no message in 120000 ms", Q-S6d, duas quedas seguidas no `verify full`): não é teste reprovado. O `verify` repete a rodada uma vez, com a memória conferida. Caiu de novo no mesmo teste: um teste trava o navegador — código, vai ao dev. Caiu em pontos diferentes: carga ou memória — ambiente, com a medida; o prazo do runner e as flags do navegador são do projeto (Task, com o Arquiteto).

---

## v3.62 — A prova do app híbrido no aparelho é de primeira classe: o id é lido pelo CDP e a configuração do alvo vai ao stakeholder, não ao Arquiteto (SM + Arquiteto + QA) — 16/11/2026

**Instrução:** (stakeholder, 16/11/2026, sobre o item 25 de `note.md`, depois de análise no garden) versão com plano; `assert-count` e `assert-order` valem para a lista inteira; revogada a espera pelo espelho do id no `aria-label`; correção genérica para qualquer app híbrido. Depois: "aplicar a fase G do plano-v3.62.0".
**Medido (garden, sprints 4 a 6):** no alvo `android` com WebView, todo cenário por id dava "tag não encontrada"; 10 das 18 decisões do Arquiteto do S6 e 8 itens do README §7 eram sobre o meio de prova; a Task fechava com `NÃO EXERCITADA (ambiente)` ou com "prova por outro executor, com desvio registrado". A premissa dos documentos (o id chega ao `uiautomator`, ou pelo `aria-label`) foi desmentida em Android 15 / WebView 124.
**Classificação:** instrumento (`targets.android.locator = "cdp"`, `scenario-language.md`; parte mecânica no `CHANGELOG.md` v3.62.0) · rota (CONFIGURAÇÃO DO ALVO: exit 4 com `configuration` no `result.json` vai ao stakeholder) · formato de documento (standards e roteiros do dev, do Arquiteto e da QA)

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | passo 4 (Gap) · Paradas legítimas · Falha de ambiente | a CONFIGURAÇÃO DO ALVO não é GAP: o `run.ps1 done -Result env` a leva ao stakeholder (🔴 "configuração do alvo", rota `configuracao-do-alvo`), sem `operator` de diagnóstico, reparo, dev, Arquiteto nem reabertura automática; o `deviceProofFallback` não se aplica; o `result.json` com `locator: "cdp"` é prova de primeira classe |
| `templates/stakeholder-question.md` | Antes de perguntar | linha nova da configuração do alvo; "ids não publicados" sai da linha da prova que não roda |
| `standards/test-ids.md` · `standards/scenario-language.md` (novo) · guias Angular, React, Ionic/Capacitor, Kotlin | §2, §4, §6 · índice · IONIC-3 | o id do app híbrido é lido pelo CDP; saem "Não há driver por CDP", o `[PARCIAL]` como limite e a evidência com caminho de um projeto; IONIC-3 recomenda `locator: cdp`, `hiddenScopes`, depuração da WebView e `readyExpr`/`failExpr`; os guias deixam de afirmar que o `uiautomator` lê o id; exemplos `horta.*` → `pedido.*` (Arquiteto) |
| `roles/developer/{README,templates/gap}.md` · `roles/architect/templates/{implementation-plan,technical-decision}.md` | rota de GAP · P3 · ids | a CONFIGURAÇÃO DO ALVO sai da rota de GAP (não é GAP, nem ambiente da Task, nem decisão do Arquiteto) (Arquiteto) |
| `roles/quality-assurance/README.md` | l. 58 e 116 | a tela da WebView de app híbrido é cenário executável com `locator: "cdp"`; saem o limite `[PARCIAL]` e o "🔺 GAP ao Arquiteto por WebView opaca"; "tag não encontrada" em híbrido com `uiautomator` é configuração do alvo; o `result.json` com cdp é prova de primeira classe no portão, sem desvio registrado (QA) |
| `note.md` | item 25 · item 8 | o item 25 sai da fila (aplicado); ficam as provas de campo no item 8 |

### Por quê
O desvio institucionalizado custava uma decisão por Task: o `accept` só reconhecia o `uiautomator`, e a prova que funcionava (CDP) vivia num script do projeto e só entrava "por decisão". Dar ao plugin o executor que fala com a WebView tira o meio de prova da pauta do Arquiteto; separar a configuração do alvo da falha do app tira do dev, do operator e do Arquiteto um conserto que não é deles (o build e o `guards.json` são do stakeholder) e acaba com a ida repetida ao stakeholder pela mesma causa, agora com a mensagem que diz o que corrigir.

### Conflitos com o processo vigente
Nenhum com regra. Contraria o texto da v3.53.3 (GAP da prova no alvo vai ao `operator`) só para a configuração do alvo, que a v3.62.0 identifica antes do 1º cenário. A v3.60.1 (`run.deviceProofFallback`) segue valendo para estado de partida e serviço fora do ar, não para a configuração.

### Como saberemos que funcionou
Nos próximos sprints com app híbrido: nenhum 🔺 GAP ambiente por id não encontrado e nenhum de "WebView opaca"; nenhum `[PARCIAL]` por WebView; nenhuma decisão do Arquiteto sobre meio de prova; Tasks fechadas pelo `result.json` sem linha de desvio no `run-log.md`; a configuração do alvo chega ao stakeholder uma vez, com a correção dita. Prova de campo pendente em `note.md` item 8: `accept -Target android` com `locator: cdp` num app híbrido real, `done` fechando pelo `result.json`, zero `NÃO EXERCITADA` por id e id dinâmico confirmado em execução.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.59 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.62, v3.61, v3.60 | ✅ |
| Substituição de padrão | `Grep` de `Não há driver por CDP\|horta\|desvio registrado\|outro executor` em `standards/` e `roles/{developer,architect}` | zero (conferido pelo Arquiteto) | ✅ |
| Entrega | `release.ps1` (C3) | R17 e R18 ok | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`targets/android-cdp.js`, `cdp-verbs.js`, `dom-probe.js`; `android.ps1`, `accept.ps1` (exit 4 com `configuration`), `run.ps1` (rota `configuracao-do-alvo`), `web-runner.js` na semântica comum; teste de paridade. Detalhe e suítes no `CHANGELOG.md` v3.62.0.

### Decidido pelo stakeholder (formulário de 16/11)
- **Nome de projeto como procedência:** neutralizado para "projeto piloto" em todos os documentos do plugin (`standards/`, `roles/`, `agents/`, `rituals/`, `how-to.md`, `hooks/COVERAGE.md` e modelos). Data e sprint ficam, então a ligação com a medição continua rastreável. Os changelogs e os comentários de script ficam como histórico.
- **Tela de fora do app com `locator: "cdp"`:** é provada por teste (`(teste)` no cenário), conforme `standards/scenario-language.md` §3. O modo misto (passos de tela do sistema pelo `uiautomator`) ficou como item 26 da fila do `/review`.
- **Guia e rituais:** o `how-to.md` passou a ensinar o `locator: "cdp"`. O `team-init` o propõe para stack híbrida, e o `team-update` ganhou o passo 7o.

### Addendum v3.62.2 — comando longo em processo próprio: ninguém encerra o turno para esperar um comando (SM + Dev + operator) — 2026-11-17

**Instrução:** (stakeholder, 17/11/2026) "Preciso de uma solução definitiva para esse ponto pq travou o processo por diversas vezes, investigue"; depois, "implemente na versão fix 3.62.2".
**Medido (garden, S6, Q-S6d, 16–17/11):** a suíte de 17–25 min passou dos 600 s da ferramenta, foi para segundo plano e o dev encerrou o turno com `ESPERANDO`. O Claude Code a encerrou junto ("it is terminated when you give your final response and no notification can follow that"), o aviso não veio, e o executor e a sessão esperaram até alguém digitar: 7 instâncias de dev numa Task, e uma suíte rodada à mão para escapar. Nas transcrições de 30 dias, a mesma chamada recebe ora o aviso, ora o encerramento, conforme a versão (2.1.308, 2.1.310, 2.1.325 e 2.1.326 encerram). Ensaio: o encerramento leva a árvore inteira; o processo criado pelo WMI sobrevive.
**Classificação:** instrumento (`verify.ps1` e `detach.ps1` rodam o comando em processo próprio e só o acompanham; o `run.ps1` não espera rodada que não acorda ninguém) · regra (exit 3 = rode o mesmo comando no mesmo turno; nenhum papel encerra o turno esperando comando; `run_in_background` negado também ao operator).

| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | Disparo e espera, item 5 · Constantes · Ciclo do executor | o comando longo roda em processo próprio e é acompanhado no mesmo turno; a rodada do verify não depende do dev; o `ESPERANDO` sem comando acompanhável não segura o run; 480 s como constante |
| `agents/developer.md` · `roles/developer/README.md` | passo 6 · Falhou, eu corrijo | exit 3 = rodando: o mesmo comando no mesmo turno; nunca encerrar o turno para esperar; comando longo fora do verify pelo `detach.ps1` |
| `agents/operator.md` | Espera | comando longo pelo `detach.ps1`, acompanhado no mesmo turno; sem segundo plano |
| `agents/task-runner.md` | passo 3 | `ESPERANDO` do dev: não esperar o aviso; o `done` diz o passo (dev novo reencontra a rodada) |
| `hooks/COVERAGE.md` | G14 · bloco v3.62.2 | `run_in_background` negado a todo papel; o comando de dentro do `detach.ps1` conferido |


### Addendum v3.62.3 — o executor de cenários do projeto roda pelo `accept.ps1` (Arquiteto + Dev + QA + operator) — 2026-11-17

**Instrução:** (stakeholder, 17/11/2026, sobre a Q-S6d do garden: "hoje não há como acompanhar o aceite pela pasta de resultados") "Vamos fazer a correção na versão 3.62.3". Formulário do mesmo dia: o script do projeto roda **pelo plugin**; o resultado vem **das linhas** da saída; o estado de partida é **do plugin**.
**Medido (garden, S6, Q-S6d, 17/11):** o plano declarou `**Aceite:** não roda` citando o D-16 ("o `accept.ps1` no android não acha id do app") e mandou o operator provar os 49 cenários pelo `prova-cdp.mjs` numa pasta de job. O `guards.json` do projeto já declarava `locator: cdp` desde a v3.62.0. A prova correu sem trava do alvo, sem `progress.json` e sem conferir o APK instalado, e ficou fora de `.team-project/accept/`.
**Classificação:** formato (``**Aceite:** comando — `<cmd>` ``, contrato do executor em `standards/scenario-language.md` §5) · regra (34: `não roda` citando script do projeto reprova; cenário provado fora do `accept` não é evidência de aceite) · instrumento (`accept.ps1`, `plan.ps1`, cartão do `run.ps1`).

| Documento | Seção | Mudança |
|---|---|---|
| `standards/scenario-language.md` | §5 (nova) | executor do projeto: marcadores, ambiente, linhas de resultado, códigos de saída, repetição, o que o `accept` grava |
| `roles/architect/templates/implementation-plan.md` · `external-plan.md` | cabeçalho · regra 34 do checklist | linha `**Aceite:** comando`; `não roda` só para cenário provado pelos testes do plano |
| `roles/architect/plan-rules-why.md` | 34 | o caso da Q-S6d e por que o `não roda` com script reprova |
| `agents/developer.md` | passo 12 | a prova é o `accept.ps1` do cartão; o executor direto não vale |
| `agents/operator.md` | regras | pedido de rodar o executor do projeto como prova vai pelo `accept.ps1 -Task` |
| `agents/quality-assurance.md` | evidência do `verify` | cenário provado fora do `accept` não é evidência de aceite; `não roda` com script é achado de processo |

---

## v3.61 — Sprint 0: o backlog funcional abre sobre documentação conforme e ambiente de testes provado — o onboarding pergunta onde está a documentação e decide o sprint 0 (SM + PO + Arquiteto + QA) — 16/11/2026

**Instrução:** (stakeholder, 16/11/2026, depois de perguntar como usar QA, Sec, Arquiteto e PO em tarefas avulsas) "Não poderíamos considerar o processo de onboarding o questionamento da onde está a documentação, se não existir propor criá-la disparando uma atividade de sprint 0 para isso com a criação da documentação e do ambiente de testes, se existir o sprint 0 irá revisá-la e adequá-la aos pontos de boas práticas de qualidade tanto arquitetural quanto funcional e somente assim iniciar um backlog funcional. Avalie."; avaliação com cinco ajustes aceita: "Sim, implemente a v3.61.0 numa branch feat".
**Medido (garden, sprints 4–6):** 84% do custo do plano no S6 veio antes da primeira escrita — exploração do código que a documentação não respondia; as paradas do S6 por ambiente (emulador, Docker, prova no aparelho) aconteceram no meio do run, com Task em construção. No onboarding, documentação funcional ausente ia ao `brainstorm`, que descobre o que construir, não o que existe; a documentação técnica e o ambiente de testes não eram conferidos.
**Classificação:** regra (R35; R14 ajustada) · cerimônia (sprint 0: `plan`, `run`, `review`, `area`) · formato de documento (quadro do sprint 0, conformidade do QA, plano de ambiente) · instrumento (`foundation.ps1`; G25; C2 R35)

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` · `working-rules-index.md` | R14 · R35 (nova) · Resumo | o onboarding decide o sprint 0; R35: SDD `00`–`06` nos modelos, conferido pelo QA contra o código, e ambiente provado antes do primeiro `prepare`; dispensa só pelo stakeholder |
| `workflow-sprint0.md` (novo) | — | `plan` (assess → init → formulário do escopo → approve), `run` (laço `foundation.ps1 next`), `review` (formulário único → close), `area` |
| `workflow-ritos.md` | §5a passo 3 · condição de saída · rastreio de pendências | "onde está a documentação, e ela serve?": tabela do `assess` e rota; projeto com código vai ao sprint 0, sem código ao brainstorm |
| `workflow-sprint.md` | prepare, passo 1 | a candidata cai numa área documentada; o requisito aceito no sprint 0 vale como ① e ② |
| `templates/foundation.md` · `quality-assurance/templates/conformance.md` · `architect/templates/foundation-env-plan.md` (novos) | — | o quadro, a conformidade por documento (régua + amostra `arquivo:linha` + verificabilidade) e o plano de ambiente com o `guards.json` proposto |
| `templates/project-context.md` · `deliverables/team-project/README.md` · `artifact-ownership.md` §1e | §2 · §8 · A pasta do sprint 0 | a linha `Sprint 0 (fundação)`; as sequências de início; `sprints/0/` e os donos |
| `team-update.md` | 7n (novo) | projeto em andamento não ganha a linha: adotar é `/sm sprint0 plan` |

### Por quê
O backlog nascia sobre documentação que ninguém tinha conferido contra o código: o QA sem requisito verificável para escrever cenário, o Arquiteto pagando a exploração a cada plano, o sprint parando por ambiente que devia estar pronto antes da primeira Task. Os cinco ajustes da avaliação seguram o outro extremo: **liberar por área** (o transversal e a 1ª onda, o resto quando o backlog chegar — `area`), **régua verificável** (os modelos do SDD, não "boas práticas" em aberto), **documentar como é** (má prática vira dívida no backlog, o sprint 0 não refatora), **ambiente com condição de pronto objetiva** (`verify`, `run.prereqs`, baseline, um cenário no alvo) e **mecânica própria** — o executor de Task só dispara dev e a G8 não deixa o dev escrever o SDD, então o sprint 0 tem quadro e script próprios, fora do índice "Sprint corrente".

### Conflitos com o processo vigente
R14 dizia "documentação funcional ausente aciona o brainstorm": vale agora só para projeto sem código. R15 cobra o ① antes do `03`–`05`: o documento aceito no sprint 0 fica fora (o C2 o isenta pela data do aceite). A v3.34 (parte 2) recusou um "sprint 0" para o plano de calibração (quebraria o índice do sprint corrente): este não entra no índice. R20 (Task sob História) não se aplica: o quadro do sprint 0 é de itens `S0-nn`, sem Task de entrega.

### Como saberemos que funcionou
No próximo projeto que fizer o onboarding: o sprint 0 fecha com até 2 devoluções por item; o 1º sprint funcional não para por ambiente; o custo de exploração do plano (antes do 1º `Write`) cai abaixo de 50% (era 84% no S6 do garden). Sprint 0 com mais de 3 itens 🔴, ou mais longo que o 1º sprint funcional, volta ao `/review`.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.58 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.61, v3.60, v3.59 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.61.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`foundation.ps1` (novo): `assess`, `init`, `approve`, `next`, `check [-Item]`, `area`, `close`, `dispense`, `gate`. `prompt-submit.ps1`: G25 bloqueia `/sm sprint prepare|plan` com o sprint 0 exigido e não concluído; G21 conhece `sm sprint0 <modo>`. `project.ps1`: R35 e a isenção da R15. `commands/sm.md`: modo `sprint0` e pré-condições.

### Pendente do stakeholder
Nada.

---

## v3.60 — A ficha leva os trechos (o Arquiteto do plano lê uma vez e escreve) e o kanban acompanha o prazo: previsão por parte, farol e burndown visual, com o registro técnico no consumo (SM + Arquiteto) — 15/11/2026 · *com addendum v3.60.1*

**Instrução:** (stakeholder, 14–15/11/2026, sobre a H-M do garden dividida em 3 Tasks) "Não seria melhor o Desenvolvedor Haiku receber as 3 tarefas de uma mesma vez"; depois "avalie talvez a possibilidade de em somente uma interação com o Arquiteto ele já gerar os 3 planos sem precisar reler tudo de novo … assim mantemos o benefício da divisão menor para evitar os erros do Haiku e otimizamos o Arquiteto", "consegue fazer uma simulação para ver qual seria o modo mais otimizado" e "pode implementar essa melhoria em uma branch feat". A divisão para o dev fica como está.
**Medido (sprint 6 do garden, H-M, plugin 3.58.2):** os 3 planos (T-092 a T-094) custaram US$ 9,02 em 125 chamadas; 111 delas e 84 % do custo foram exploração antes do primeiro `Write` (~75 buscas, leituras em pedaços — o `migracoes.spec.ts` foi aberto 7 vezes). O que os 3 leram em comum era pouco (template, `context.md`, `.scn`); o template, ~35 mil caracteres, era lido inteiro na 1ª chamada e reenviado em todas as outras. A ficha apontava 4 arquivos; o plano leu ~11. O breakdown do S6 já trazia as linhas medidas na Planning.
**Simulação** (calibrada nas 3 conversas: reconstrói US$ 8,95 dos 9,02): um Arquiteto para a História, explorando, US$ 13,57; o atual com o template enxuto, 8,05; um por Task com os trechos no recorte e o guia, 4,37 a 6,85 (base 5,67); um para a História com os trechos, 5,24 a 9,28, com contexto acima de 260 mil.
**Classificação:** formato (ficha com faixa `caminho:a-b` e seção `§`; recorte com os trechos e o guia de escrita) · comportamento de agente (o Arquiteto do plano abre a ficha e o `context.md` numa chamada, não abre o template inteiro e pede o que faltar numa chamada só)

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `templates/breakdown.md` | abertura · regras 2, 3 e 6 | a ficha aponta a faixa que o plano usa (`caminho:a-b`, `:c-d` na mesma linha) e a seção da fonte (`§2.5`, `§2–§7`, `§"título"`); quem copia é o script; faixa fora do arquivo se corrige antes do plano |
| `templates/implementation-plan.md` | regra 28 | o recorte traz os trechos, o resumo da dependência e o guia; a regra inteira só pela linha que o guia dá; o que faltar, numa chamada |
| `agents/architect.md` · `roles/architect/README.md` | Plano pela ficha · Preparo · Ficha por Task | a abertura nova; a medição e a simulação |
| `workflow-sprint.md` | Planning, passo 4 | código com faixa, fontes com seção |
| `sprint-run.md` | Como o SM verifica · O que fica onde · Marcador | indicador da v3.60; a Série e o Registro no `consumption.md`, sob a trava dele |
| `working-rules.md` (R24) · `artifact-ownership.md` · `workflow-sprint.md` §5f | — | a Série e o Registro no `consumption.md` do sprint; o Burndown visual no `kanban.md` |
| `templates/kanban.md` · `templates/consumption.md` | estrutura e §Como preencher | o Kanban com a previsão, a seção Burndown e as regras do prazo; as quatro seções técnicas no consumo |

### Por quê
O custo de uma instância é chamadas × contexto: cada chamada reenvia a conversa inteira. A exploração do plano refazia a busca que a Planning já tinha feito. Juntar os planos numa instância não resolve: o que se poupa (prompt e template uma vez) é menor que carregar a exploração da Task anterior em todas as chamadas da seguinte — foi o H-K1 do sprint 4 (US$ 16,3) que levou à v3.53. Trazer os trechos prontos tira as chamadas sem crescer a instância, e o dev continua recebendo Task de até 6 arquivos.

**As linhas andam com o código** (stakeholder, 15/11: "uma tarefa pode modificar o código e assim as referências irão quebrar"): a ficha é da Planning, e no garden 6 de 60 faixas tinham andado até o plano (`migracoes.ts:1131`, 80 linhas). O `run.ps1 next` traduz a faixa pelo `git diff` desde o início do sprint (ou desde a correção da ficha), copia no lugar novo, diz quanto andou e por qual Task, e marca ⚠ quando o próprio trecho mudou. A seção (`§`) se acha pelo título. O pacote do plano externo recebe os mesmos trechos, e o roteiro dele (`external-plan.md`) passa a mandar citar as linhas de hoje, não as da ficha.

**Acompanhamento** (stakeholder, 15/11: "passar do Kanban para consumption: Série, Registro de Transições, Rodada a Rodada, Espera de Comando"; "estimativa de tempo de cada tarefa … do Sprint e um farol No Prazo, Atrasado e adiantado"; "um gráfico Burndown visual"): as quatro seções técnicas vão ao `consumption.md` (R24 passa a apontar para lá; a Série nasce no `kanban.md` na Planning e o `kanban.ps1` a leva no run); o `kanban.md` ganha a previsão de cada parte pelo ritmo medido no sprint, a linha **Prazo** com o farol no Resumo e a seção **Burndown** (gráfico Mermaid e tabela). Prazo: fim da Janela · duração do sprint · a estimativa em dias.

### Conflitos com o processo vigente
Nenhum com regra. A ficha continua só apontando (regra 1 do breakdown). R24 muda o arquivo, não a regra: uma transição continua sendo uma linha no Registro e uma na Série, no mesmo arquivo e no mesmo momento. O template continua a única fonte do formato: o guia é gerado dele a cada recorte, e sem as marcas de forma o prompt volta a mandar abrir o template. Ficha antiga, com `caminho:linha`, segue valendo, com janela de 40 linhas.

### Como saberemos que funcionou
Sprint 7 do garden: ~10 chamadas por plano (eram 33 a 50); US$ do plano por Task perto de 2 (era 2,3 a 3,5); `**Li além da ficha:**` com até 2 arquivos; reprovações do `plan.ps1` e 🔺 GAPs de plano por Task não maiores que no S6. Plano que não barateia, ou GAP de plano que sobe, volta ao `/review`.

### Verificação
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.57 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.60, v3.59, v3.58 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.60.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`lib.ps1`: `Get-FichaCodeRefs`, `Get-FichaSourceRefs`, `Get-MdSectionSpan`, `Get-FichaExcerpts`, `Get-FichaBadRanges`, `Get-PlanGuide`; `Get-Ficha` devolve as faixas e as seções. `run.ps1`: o recorte ganha os trechos e o guia, a faixa fora do arquivo vai à correção da ficha, e o prompt do Arquiteto do plano muda (sem guia, o de antes).

### Addendum v3.60.1 — o time decide o que o stakeholder já respondeu (SM + Arquiteto + QA) — 2026-11-15

**Instrução:** (stakeholder, 15/11/2026) "analise o sprint 6 do garden e veja todas as paradas que aguardaram minha interação… quais ainda podem ser tratadas para o próprio PO, SM ou Arquiteto tomarem as decisões"; depois, "pode aplicar as propostas".
**Medido (garden, S6, de 14/11 15h a 15/11):** a prova no aparelho que não roda (ids não publicados, estado de partida) foi ao stakeholder 4 vezes com a mesma resposta, e na T-090 duas vezes, porque a decisão não chegou ao plano; "arquivos soltos" de outra Task, 3 formulários e 4 voltas do dev; Docker desligado, 4 formulários; "encurtar ou dividir" um plano que passou de 30 KB com as decisões de GAP; pausar exigiu apagar o `.active-run` pelo Explorador; uma rota da G24 deixou passar outras perguntas.
**Classificação:** instrumento (`run.ps1 prove` e `pause`; política e pré-requisitos no `guards.json`; retrato dos arquivos alheios; teto do plano sem as decisões de GAP) · regra (G24: uma pergunta por rota; o update não retoma o run).

| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | Paradas legítimas · Pausa segura | pausa por `run.ps1 pause`; prova por teste por `run.ps1 prove` ou pela política; a rota vale para um formulário |
| `stakeholder-question.md` | Antes de perguntar | oito linhas novas de "quem decide" (prova no aparelho, decisão que não chegou ao plano, plano > 30 KB, arquivos alheios, id dinâmico, serviço desligado, pausa, atualização) |
| `team-update.md` | 9. Feche | o update não retoma o run nem pergunta "retomar agora?" |
| `deliverables/team-project/guards.json` | `_exemplos` | `run.deviceProofFallback` e `run.prereqs` |

---

## v3.59 — Acompanhar o sprint em palavras simples: a fala da sessão, o Resumo do quadro e o /team-status para quem é de negócio, com o técnico sob pedido (SM + PO + Arquiteto) — 14/11/2026 · *com addendum v3.59.2*

**Instrução:** (stakeholder, 14/11/2026) "precisamos melhorar as frases de conversação e posicionamento na sessão do orquestrador e no kanban para facilitar o acompanhamento … frases simples e mais diretas que deem clareza do que está acontecendo para alguém de negócio entender, sem termos técnicos, que podem ser solicitados caso necessário"; avaliação aprovada por inteiro ("pode fazer todas").
**Medido (sprint 6 do garden, 14/11):** o quadro do `kanban.md` mostrava só códigos (`T-069b`, `T-070a`); os bloqueios e as decisões ficavam no fim de 58 KB, depois das tabelas de tokens; o "Agora" chegou a mostrar `QA | — | trabalhando`; o `/team-status` mostrava a T-069a "em execução" e PARADA ao mesmo tempo que "Fechada", e "131 decisões" esperando o stakeholder, 98 delas resolvidas; a sessão repetia o vocabulário do `run.ps1 next` (PRÓXIMA AÇÃO, R12, `.scn`, executor de Task, GAP).
**Classificação:** formato (`## Resumo` e `## Detalhe técnico` no `kanban.md`, quadro em lista por etapa, coluna **Para o stakeholder** no Sprint Backlog, `/team-status detalhe`) · comportamento de agente (a sessão do `sprint run` fala pela linha `PARA O STAKEHOLDER:`) · propriedade (o PO escreve o nome de negócio de cada Task na Planning)

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | §Fala ao stakeholder (nova) · §Como o SM verifica · passo 8 · §Marcador | a fala da sessão é a linha `PARA O STAKEHOLDER:` do `next`, copiada, uma por turno; o técnico, só quando o stakeholder pede; o `done` apaga o registro da Task fechada |
| `workflow-sprint.md` | §5e passo 4 | o PO escreve o nome de negócio de cada Task (coluna **Para o stakeholder**) |
| `templates/sprint-backlog.md` | tabela e §Como preencher | coluna **Para o stakeholder**, a última |
| `templates/kanban.md` | estrutura e §Como preencher | Resumo · Agora · Kanban · Controle · Fechamento; depois Detalhe técnico (Linha de base, Série, Registro, Rodadas); o quadro em lista por etapa, com o nome de negócio |
| `commands/sm.md`, `commands/team-status.md`, `how-to.md` | `sprint run` · `/team-status` | a fala ao stakeholder; `/team-status` simples por padrão e `detalhe` para o técnico |

### Por quê
Quem acompanha o sprint é de negócio. O que ele vê precisa dizer o que está pronto, o que anda, o que parou e por quê, e o que depende dele, sem precisar saber o que é uma Task, um GAP ou o `accept`. A regra H1 já dava essa forma ao formulário, mas o acompanhamento contínuo não tinha regra. As frases saem de um script (`plain.ps1`), não do modelo: custam zero token e são as mesmas no quadro, no `/team-status` e na fala da sessão. O código da parte vai sempre no fim, entre parênteses, para o stakeholder pedir o detalhe pelo nome que o time usa.

### Conflitos com o processo vigente
A regra "nenhuma mensagem ao stakeholder entre a aprovação do pacote e a Review que não seja formulário" passa a admitir a linha `PARA O STAKEHOLDER:`. A sessão já escrevia algo a cada fim de turno, e nada definia o que era. O Controle (Bloqueios, Decisões) continua escrito à mão pelo SM. O Resumo e o quadro só o traduzem, e a natureza do bloqueio deve ser escrita sem caminho de arquivo nem nome de regra.

### Como saberemos que funcionou
Sprint 7 do garden: nenhuma fala da sessão com `PRÓXIMA AÇÃO`, sigla de regra ou caminho de arquivo sem o stakeholder ter pedido detalhe (transcript); toda Task do quadro com a coluna **Para o stakeholder** preenchida na Planning; o `/team-status` sem Task "em execução" que já está ✅; "Precisa de você" com o número real de decisões abertas.

### Verificação
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.56 que saiu do vivo × arquivo (`.Contains`) | o vivo fica com v3.59, v3.58, v3.57 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.59.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`scripts/checks/plain.ps1` novo (nome de cada parte, papel, ação, etapa, motivo de parada, pendências do README §7, o Resumo); `kanban.ps1` (Resumo, quadro em lista, ordem das seções); `team-view.ps1` (visão simples e `-Detail`; Task do registro já ✅ ou 🔴 fora de "em execução"; pendências sem as resolvidas); `run.ps1` (`PARA O STAKEHOLDER:` em cada ação do `next`, "Pronto/Parou" uma vez por `.stakeholder-seen`, `dispatch -Clear` no `done`); `external-plan.ps1`; `hooks/common.ps1` (o "## Agora" com nomes de negócio); `hooks/prompt-submit.ps1` (`/team-status detalhe`).


### Addendum v3.59.2 — a consolidação dos documentos vivos é conferida, chega aos donos e é versionada (SM + Arquiteto) — 2026-11-14

**Instrução:** (stakeholder, 14/11/2026) "toda tarefa gera, quando necessário, a atualização do SDD? Quem faz? Sempre a documentação está atualizada?"; depois da avaliação, "faça as três correções no plugin".
**Medido (garden, sprints 5 e 6):** a consolidação do sprint 5 está "feita" desde 09/11, mas `architecture.md`, `data-model.md` e os ADRs 0001 e 0011 continuam sem commit. A parte do `api-spec.md` entrou no commit da T-079. Os 4 pedidos ao PO nunca foram aplicados: o `requirements.md` não muda desde 31/10, e o RF-MAN-02 ainda diz "um canteiro por vez", com o manejo em vários canteiros construído no sprint 5. A Review conferia só a linha `**Estado:** feita`.
**Classificação:** instrumento (`run.ps1 next`: `Get-ConsolidationRows`, `Test-DocChangedInSprint`, `Save-DocsCommit`, `.docs-check.json`) · fluxo (os donos dos pedidos disparados no passo 6) · formato (modelo `roles/architect/templates/docs-consolidation.md`).

| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | R12 | "feita" é conferida no git; os pedidos vão aos donos; commit próprio dos documentos; o que não mudou vai à Review |
| `sprint-run.md` | passo 6 | os donos dos pedidos (PO, UX, SM, QA), uma vez cada; o commit é do script |
| `artifact-ownership.md` | Consolidação dos documentos vivos | o dono aplica no documento dele; o commit não é do Arquiteto nem dos donos |
| `roles/architect/README.md` · `templates/docs-consolidation.md` (novo) | Documentos vivos | as três tabelas que o script lê; o Arquiteto não faz commit |

---

## v3.58 — Security Engineer: pentest e secure code review sob demanda, com o laço que leva o achado ao standard do Arquiteto (SM + Arquiteto + Security Engineer) — 2026-11-12 · *com addendum v3.58.3*

**Instrução:** (stakeholder, 11–12/11/2026) "criaremos uma nova role como analista de segurança … para avaliar o sistema"; e "uma revisão de práticas de segurança que direcione aos standards do Arquiteto a base para escrita de planos de código e arquitetura que já atenda aos princípios de segurança que esses testes irão validar".
**Classificação:** escopo de papel · comportamento de agente · propriedade · formato de documento

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `agents/security-engineer.md`, `commands/sec.md` | novos | Papel **sob demanda** (fora dos seis dos rituais), Sonnet, três modos: `blackbox`, `graybox`, `whitebox` |
| `roles/security-engineer/` | novo | README, skills, `playbooks/{black,gray,white}-box.md` (generalizados do marcador-next), `templates/{context,security-report}.md` |
| `standards/implementation-appsec-web-api.md` | novo (transversal) | Superfície web/API: validação, injeção, saída/XSS, mass assignment, token na borda, CORS, cabeçalhos/HSTS, rate limiting, SSRF, erros, SCA — o eixo que o `security-lgpd` não cobre |
| `standards/README.md` | índice | linha do appsec |
| `hooks/common.ps1` | CallerByRole, Get-CallerToken, Get-PlainRole, ModelRoles/Aliases | `sec` / `security-engineer` |
| `hooks/pre-tool.ps1` | G7 | o papel dispara o `operator` (R28) |
| `hooks/ownership.json` + `artifact-ownership.md` §1 | G8 | `roles`; `.team-project/security-engineer/context.md`, `security/**`, `roles/security-engineer/**`, process-changelog; linha nova em §1 (relatórios de segurança) |
| `deliverables/team-project/{README.md,models.json}`, `rituals/review-contract.md`, `README.md`, `how-to.md`, `.claude-plugin/*` | registros | seeds sob demanda, chave de modelo, alcance do `/review`, tabelas e contagens de comando/agente |

### Por quê
A checagem de segurança do QA (frente 3) é **por Task, no portão** — rasa para um pentest ou uma revisão de segurança de código do **sistema**. Faltava um papel dono de um engajamento profundo, sob demanda, com relatório. E faltava o **laço**: o que o pentest acha no fim, o standard deve exigir no começo — por isso o achado cuja causa-raiz é standard ausente/fraco vai ao Arquiteto complementar `standards/`, como o QA já faz com defeito de standard (R16). A análise de lacuna mostrou identidade/autorização/LGPD já cobertas; a superfície web/API dinâmica (injeção, CORS, cabeçalhos, rate limiting, token na borda, SCA) não — virou o `implementation-appsec-web-api.md`.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Security Engineer (novo) | Dono do engajamento sob demanda; reporta, não corrige; roteia achado de código ao PO/QA e de causa sistêmica ao `/review` |
| Arquiteto | Dono editorial do novo standard appsec; recebe o achado de causa sistêmica pelo `/review` |
| QA | Mantém a frente 3 (checagem por Task); não se sobrepõe ao `/sec` |
| SM | Matriz §1 e manifesto ganham o papel; mantém a coerência do `context.md` |

### Conflitos com o processo vigente
Nenhum: o papel é sob demanda, fora dos seis dos rituais; não entra em onboarding/sdd/sprint. O homônimo `/qa security` × `/sec` é distinguido no README e no `how-to` (§1b).

### Como saberemos que funcionou
Um engajamento `/sec` produz relatório em `.team-project/security/<data>/` com achados roteados; um achado de causa sistêmica vira entrada de `/review` que complementa `standards/`. Indicador: planos de Task que tocam borda HTTP passam a citar `implementation-appsec-web-api.md`.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| substituição de padrão (playbooks sem marcador-next) | `Select-String roles/security-engineer/playbooks/*.md -Pattern 'marcador-next\|eyeclinic\|X-Authorization\|localhost:3000'` | 0 ocorrências | ✅ |
| Entrega | `release.ps1` (C3) · `run-guard-tests.ps1` · `run-check-tests.ps1` | ver CHANGELOG v3.58.0 | ✅ |

### Pendente do stakeholder
`agents/security-engineer.md`, `commands/sec.md` e `.claude-plugin/*` são do stakeholder — propostos nesta entrega, aplicados com a aprovação do PR.

### Addendum v3.58.3 — o formulário só sai pela rota do `run.ps1` (SM) — 2026-11-14

**Instrução:** (stakeholder, 14/11/2026) "avalie o sprint 6 … questões apresentadas a mim que poderiam ter sido decididas sozinhas subiram para minha decisão parando o processo"; depois da avaliação, "prepare a proposta para o /review; crie a branch fix e aplique a correção".
**Medido (sprint 6, transcripts de 11 a 14/11):** 22 formulários ao stakeholder. 12 contra a regra vigente (cenário "(teste)" que o roteiro marca sem formulário; nome de teste que é 🔺 GAP do Arquiteto; Task bloqueada com a fila andando — 6 formulários, ~2h30, uma linha de teste; "tento de novo?"; "retomo?" num outro comando; dois planos da mesma Task). 3 pela regra do travamento, que perguntava já na primeira vez (2 h parada). 6 atualizações do plugin pedidas pelo próprio stakeholder.
**Classificação:** instrumento (G24, `run.ps1 → .ask-route`, `Write-StallAction`) · fluxo (travamento com uma tentativa automática; retomada só pelo comando do run) · ritual (`/team update` sem formulário na correção sem processo) · formato (`stakeholder-question.md` §Antes de perguntar).

| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | R25 (SM verifica) · R34 (julgamento) | a G24 é o instrumento da janela de R25 (c): nenhuma regra nova, a regra que existia ganha a guarda |
| `sprint-run.md` | Paradas legítimas · item 5 da espera · contrato do watcher | o formulário durante o run só pela rota; POSSÍVEL TRAVAMENTO: 1ª vez encerrar e retomar sem formulário (regra 5), 2ª ao stakeholder |
| `templates/stakeholder-question.md` | Antes de perguntar | a tabela "a decisão é dele?" com os seis casos do sprint 6; a pendência sai da §7 na mesma resposta |
| `rituals/team-update.md` | passo 5 · passo 7 | correção da mesma linha com `**Processo:** nenhum`, pedida pelo stakeholder: aplica sem formulário |
| `hooks/pre-tool.ps1` · `session-start.ps1` · `scripts/checks/{run,lib,external-plan}.ps1` · `agents/watcher.md` | G24 · retomada · rota · travamento | ver CHANGELOG v3.58.3 |

**Quem passa a ser cobrado de forma diferente:** a sessão que orquestra (SM) — pergunta só pela rota; o bloqueio com a fila andando vai ao par PO + Arquiteto, como R25 (c) já mandava. Nenhum papel muda de dono.
**Conflitos com o processo vigente:** nenhum. A lista de paradas e os três formulários de R25 já existiam; muda a verificação, de julgamento para guarda. A regra 5 do protocolo de espera ("no máximo uma tentativa automática por causa") passa a valer também para o encerramento do processo travado, que antes ia direto ao stakeholder.
**Como saberemos que funcionou:** no sprint 7, os formulários do `sprint run` são só os de rota gravada (`guards.log` sem G24 repetida na mesma pergunta); nenhum formulário de travamento na primeira vez de uma Task; nenhum "retomo?" fora do `/sm sprint run`; §7 sem item respondido em aberto.

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Entrega | `run-guard-tests.ps1` · `run-check-tests.ps1` · `release.ps1` (C3) | ver CHANGELOG v3.58.3 | ✅ |

---

## v3.57 — O sprint real: protocolo de espera, sessão medida e reiniciada pelo teto, suíte só pelo verify, Arquiteto com contexto enxuto e o que o sprint 5 do garden não tinha onde pôr (SM + Arquiteto + Dev + QA) — 07/11/2026 · *com addenda v3.57.1 a v3.57.3*

**Instrução** (stakeholder, 07/11 a 10/11/2026: relatório intermediário do sprint 5 do garden e `decisoes-plugin-report.md` → v3.57.0; `note.md` itens 1 a 13 → v3.57.1; ocorrências do sprint 5, itens 14 a 24, com as decisões de 09/11 por formulário → v3.57.2; o `plugin-report.md` final do sprint 5 conferido contra a 3.57.2, com as decisões de 10/11 por formulário → v3.57.3, "podemos já fazer todos").
**Medido (sprint 5 do garden, plugin 3.57.0):** sessão principal 364 M tokens (46,7 % do total, 8,5× o sprint anterior), 56 mil → 409 mil de contexto numa sessão; executor de Task com 83 % das rodadas em ≤ 3 chamadas; Arquiteto em Opus 37,6 % de papéis + `operator`, planos refeitos inteiros; 3 suítes completas ao mesmo tempo numa Task; 11 entradas fora da Planning (+35 % da capacidade); 6 das 11 lições de GAP de plugin eram Tasks sem caminho no `verify`/`close`; `operator` sem chamador em 27 %.
**Classificação:** regra (G14 da suíte; G7 do chamador; regras 33, 34 e 35 do plano; teto da sessão) · formato (`**Aceite:**`, `**Verificação:**`, `Chamador:`) · instrumento (`run.ps1`, `verify.ps1`, `quality.ps1`, `kanban.ps1`, `close.ps1`, `plan.ps1`, `accept.ps1`, hooks) · ritual (o formulário da entrada fora da Planning traz a conta).

### O que mudou
- **Espera** (v3.57.0–v3.57.1): seis regras em `sprint-run.md` §Protocolo de espera; comando de terceiros com prazo (`Invoke-Bounded`); o watcher confere por `run.ps1 wait -For`.
- **Sessão** (v3.57.2): medida a cada Task fechada (`consumption.ps1 -Session`); acima de `run.sessionContextCap` sem agente em voo, o `next` manda reiniciar e a G20 aceita o veredito.
- **Dev e executor** (v3.57.2): suíte e cobertura só pelo `verify.ps1` (G14); evidência que falta vai ao cartão. **v3.57.3:** `verify.ps1 -Kill` encerra o que o verify da Task iniciou; a rodada nova encerra o órfão da anterior.
- **Arquiteto** (v3.57.1–v3.57.3): envelope de medidas (33) e linha `**Aceite:**` (34) reprovam; GAP decidido pelo recorte e plano mudado por delta; **regra 35** — `**Verificação:** dispensada — <motivo>` (o `close` não exige o full; o QA revisa no portão) ou ``comando — `<comando>` `` (o `verify` o roda como o passo `plano`).
- **QA** (v3.57.3): a Q11 reaproveita a cobertura do verify full da mesma árvore; "Unknown% / 0 de 0" é "não medido", não reprovação.
- **SM** (v3.57.3): a entrada fora da Planning leva ao formulário a linha de `kanban.ps1 -Capacity -Add <est>`; o R4 repete a conta. Todo pedido ao `operator` começa por `Chamador: <papel> <ID>` (G7), gravado no consumo.

### Por quê
O plugin foi escrito para o caminho em que tudo dá certo; o sprint real teve emulador lento, processo que não termina, notebook que dorme, plano que muda no meio e Tasks que não cabiam em nenhum caminho oficial. Cada mudança dá um caminho declarado ao que antes virava GAP de processo, parada ou custo escondido.

### Conflitos com o processo vigente
A regra 18 continua: com `**Verificação:** dispensada`, a mutação sai por `sem prova: <motivo>`. A G14 não libera comando novo com o `Set-Location`: só lê o caminho a partir da pasta. O estouro de capacidade continua decisão do stakeholder; a conta só fica visível.

### Como saberemos que funcionou
Sprint 6 do garden (`validacoes-sprint-6.md`): sessão principal abaixo de 1/3 do total; nenhuma suíte duplicada nem `taskkill` à mão; Arquiteto abaixo de 25 % de papéis + `operator`; nenhum GAP de processo por Task sem caminho no `verify`; `operator` com chamador em 100 %; entradas fora da Planning com a conta no formulário.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.54 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.57, v3.56, v3.55 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.57.0 a v3.57.3 | ✅ |

---

## v3.56 — A lição de cada GAP no lugar certo: origem e destino na decisão, conhecimento do projeto que atravessa sprints, armadilhas da stack e o SM atualizando o lado do projeto no fechamento (SM + Arquiteto + Dev + QA) — 06/11/2026

**Instrução** (stakeholder, 06/11/2026, `melhorias/plano-v3.56.0.md` aprovado com as recomendações do §9: SM mecânico no fechamento, teto de 15 KB, P-r2 do benchmark com a 3.56.0, os três defeitos abertos do plugin nesta versão). Implementar antes de retomar o garden no sprint 6.
**Medido (garden, sprints 1 a 5, 117 GAPs classificados):** 40 lições ficam no plugin (31 defeitos, 9 com conferência mecânica que já existia), 40 vão ao projeto (25 conhecimento do app, 10 ambiente, 5 requisito), 7 à stack, 30 só aparecem executando. O template do GAP só distinguia `plano` de `standard`; o `decisions/S<n>.md` morria com o sprint e misturava níveis (no S5, a D-1 era lição de stack, a D-2 e a D-3 remendavam o plugin). O limiar de 160 px reprovou na T-052 do S4 e de novo na T-063 do S5. Dos 31 defeitos do plugin, 21 já estavam tratados e 10 abertos em 3 defeitos (o `-Only` do accept, os cenários do backlog contra os do plano, a G9 com saída de build).
**Classificação:** formato (`**Origem:**` e `**Lição:**` na decisão; `**Decisões:** D-<k>, K-<n>`; `knowledge.md`; `pitfalls.md`) · regra (R6 a decisão tem destino; R16 a camada local de stack; R25 o formulário segue único; regra 29 ampliada) · instrumento (`knowledge.ps1` novo; `plan.ps1`, `run.ps1`, `accept.ps1`, `close.ps1`, G9, G13) · ritual (`/sm sprint close` e `prepare`; `/team update` 7m; `/team init` 4a).

### O que mudou
- **Arquiteto** (`technical-decision.md` §Origem e Lição, `implementation-plan.md` regra 29, `plan-rules-why.md`, `knowledge.md` novo, `agents/architect.md`): toda decisão de 🔺 GAP declara **Origem** (previsão · conhecimento · requisito · ambiente · processo) e **Lição** (projeto · stack:<nome> · plugin · nenhuma); grava D quando vale para mais de uma Task **ou** a lição é de projeto ou de stack. Cita K em `**Decisões:**`. Consolida o `knowledge.md` quando o teto estoura (primeiro item do `prepare`).
- **Dev** (`gap.md`, `agents/developer.md`): sugere a Origem; o cartão traz **Conhecimento do projeto** e **Armadilhas da stack** que casam por glob com os arquivos da Task — não abre os arquivos. O plano manda nos cenários; ordem do cartão que o contradiga é GAP de processo.
- **SM** (`workflow-sprint.md` §Retrospective e §Preparação, `retrospective.md` §Lições do sprint, `plugin-report.md` §GAPs de processo, `working-rules.md` R6/R16/R25, `artifact-ownership.md` §1, `sm.md`, `team-update.md` 7m, `team-init.md`): no `close`, `knowledge.ps1 -Sprint <n> -Apply` antes de fechar a pasta — tabela origem × destino, D → K e D → L por cópia, lição de plugin como ocorrência (iii) no formulário único, repetição com registro, propostas de configuração; escritor do `knowledge.md` e da camada local **só** por essa promoção.
- **QA** (README): o `accept -Only` valida só os cenários pedidos; o `-ParseOnly` sem `-Only` segue sendo a conferência do arquivo.

### Por quê
O que o sprint ensinava sobre o sistema não voltava a nenhum lugar que o seguinte lesse, e lição de plugin virava remendo de projeto. Com o destino declarado na decisão e a promoção mecânica no fechamento, o conhecimento atravessa sprints sem ninguém reler arquivos inteiros: o cartão traz só as entradas que casam com a Task.

### Conflitos com o processo vigente
A regra 29 é ampliada, não substituída: o rótulo `**Decisões do sprint:**` continua aceito. Decisão anterior à 3.56.0 só avisa (sprint antes do `**Classificação desde:**`). A ocorrência de plugin ganha o critério (iii) sem limiar, no mesmo formulário de (i) e (ii). A G9 passa a liberar saída ignorada pelo git; a G5 continua antes.

### Como saberemos que funcionou
Sprint 6 do garden (`validacoes-sprint-6.md` item 20): tabela origem × destino contra a linha de base do S5 (previsão 11, processo 15, conhecimento 2, ambiente 10, requisito 1); **repetição com registro = 0**; conhecimento ≤ 2 e caindo; linhas de K e de stack por cartão (média e máximo); tamanho do `knowledge.md`; propostas de configuração aprovadas.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.53 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.56, v3.55, v3.54 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.56.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`lib.ps1` (`Get-LessonClass`, `Get-KnowledgeSince`, `Get-PlanGapDecisions`, `Get-ProjectKnowledge`, `Get-TaskKnowledgeLines`, `Get-KnowledgeDigest`, `Get-Stacks`, `Get-StackPitfallLines`, `Get-PlanScenarios`, `Get-ScenarioFiles`; os cenários da Task pelo plano em `Get-SprintTasks`); `knowledge.ps1` novo; `plan.ps1` (regra 29); `run.ps1` (cartão, recorte, prompts, `Get-AcceptArgs`); `accept.ps1` (`-Only`); `close.ps1` (R30 pelo plano); `hooks/pre-tool.ps1` (G9 × `git check-ignore`), `session-start.ps1` (G13 sem `stacks`), `common.ps1` (`Get-InferredStacks`); `ownership.json`; `standards/stacks/ionic-capacitor/` e `pitfalls.md` das stacks.

---

## v3.55 — Fechamento da margem, verificador por caminho e padrão de ids de teste: a fixture com regra na margem, o comando de teste escolhido pelo caminho, um nome de id para todo o sistema e os comandos do run declarados antes da construção (SM + Arquiteto + Dev + QA) — 05/11/2026

**Instrução** (stakeholder, 05/11/2026, carta 2 da sessão do sprint 5 do garden — fechamento da R7-margem — e itens 10 e 11 da fila do `/review`; análise com o stakeholder e `plano-v3.55.0.md`). Recusados: aceitar mutação manual do dev como evidência de R7-margem e dispensar a trava para teste da própria Task. Decidido: padrão de ids para **todo** o sistema (todo elemento que um teste ou cenário lê ou toca); o `/team update` **audita e propõe, nunca corrige**.
**Medido (sprint 5 do garden):** a T-072b trocou `content-desc` por `text` na fixture de um teste `node:test`; o `close` recusou duas vezes em série (formato, depois R7-margem) e o 🔺 GAP custou horas em 🟨 — a ida ao Arquiteto foi correta pelo processo (a troca mudou a entrada da regra testada), o caminho é que era caro. O `verify -Mode mutation` usava só `focused[0]` (Karma): teste `node:test` nunca entrou na prova. O `uiautomator` do app híbrido lê o `id` HTML como `resource-id` (o `data-testid` não chega); 237 `<ion-button>`/`<button>` em 53 templates passavam sem id, e o contrato de ids feito à mão numa Task cobria 12 das 53 telas. ≈ 25 formulários de comando negado pela G14 em 4 Histórias (≈ 3× o sprint 4).
**Classificação:** formato (`- A<k> · fixture`; `**Corrige:**` + `### Testes herdados`; `### Comandos da Task`; `verify.focused` por objeto) · regra (R4: quarto desvio, a fixture; regras 31 e 32 do plano; padrão de ids) · instrumento (`close.ps1`, `verify.ps1`, `plan.ps1`, `run.ps1 allow`, `ids.ps1`, G14 só na mensagem) · ritual (`/team update` 7l; `/team init` 4a).

### O que mudou
- **Arquiteto** (`implementation-plan.md` regras 31 e 32, premissa P3 `medido: dump`, ids pelo mapa; `plan-rules-why.md`; **`standards/test-ids.md`** novo; perfis Angular, React e Kotlin/Android): plano de Task que corrige outra traz `### Testes herdados`; todo plano traz `### Comandos da Task`; elemento do próprio app é citado pelo id do mapa gerado do código, elemento de tela de fora pelo dump real. Gramática única de ids; o atributo muda por alvo (`id` no híbrido, `data-testid` na web, `testTag` no Compose).
- **Dev** (`agents/developer.md` regra 1, `delivery-report.md`): linha fora do formato não esconde as outras travas; plano em `sem prova` manda ajuste de teste direto ao 🔺 GAP; `- A<k> · fixture · … · regra: <standards § | dump .xml>` ajusta a fixture ao que a regra ou o dump dizem (arquivo em **Arquivos tocados:**, regra obrigatória, dump existente); comando que escapou da declaração volta como `<ID> 🔺 comando: <prefixo>`.
- **SM** (`working-rules.md` R4, `sprint-run.md`, `fix-run.md`, `how-to.md`, `artifact-ownership.md` §1, `team-update.md` 7l, `team-init.md` 4a): a parada única dos comandos (`run.ps1 next`/`start` → um formulário → `run.ps1 allow` grava em `runCommands` e no `run-log.md`); mapa e auditoria de ids com dono Arquiteto; o 7l roda `ids.ps1 -Map`/`-Audit` e abre dois formulários (atributo; retrofit como Habilitadora), sem editar código, plano aprovado nem `.scn`.
- **QA** (README, frente 2): o cenário localiza por id (texto só em tela de fora, com dump); a fixture nova é conferida contra o padrão ou o `.xml` citado; prova de app híbrido em emulador de container (serial de rede, `id`, `baseline`), com o limite do WebView sem id em `[PARCIAL]`.

### Por quê
O processo perdia horas em dois caminhos baratos de evitar: a recusa em série escondia a segunda trava atrás da primeira, e o verificador nem via o runner do teste ajustado. O padrão de ids resolve na origem o que o garden remendou à mão: um nome só, gerado do código, no atributo que o alvo enxerga. Os comandos do run são conhecidos no plano; perguntar uma vez antes custa um formulário, perguntar a cada negação custou 25.

### Conflitos com o processo vigente
A R4 (margem do dev) ganha o quarto desvio nomeado, a fixture, com instrumento; o "Deve falhar se…" continua do plano. A G14 não muda a lista — o comando liberado mora no `runCommands` do projeto, nunca no padrão do plugin. O `data-testid` do NG-5 passa a valer só para web pura.

### Como saberemos que funcionou
Sprint 6 do garden: zero GAP por ajuste de teste em `sem prova`; zero recusa em série no `done`; formulários de comando negado pela G14 ≤ 1/3 do sprint 5 (alvo: perto de zero); cenários `[PARCIAL]` "por falta de id" caindo a cada sprint; cenários de WebView provados pelo `accept` sem desvio de `adb input`.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.52 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.55, v3.54, v3.53 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.55.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`lib.ps1` (`Get-MarginAdjustments` com leitura tolerante e `fixture`; `Get-TestIdAttribute`; `Find-UntaggedUi` com Ionic, item de lista e raiz da tela; `Get-PlanCommandGaps` e auxiliares); `close.ps1` (R7-margem: tolerante, `sem prova`, fixture); `verify.ps1` (`focused` por objeto, `Resolve-FocusedItem`, `tests 0` do `node:test`); `plan.ps1` (regras 31 e 32); `run.ps1` (`allow`, `Get-CommandStop`, `Add-RunCommands`); `ids.ps1` novo; `hooks/common.ps1` (`runBase`, `Get-RepairCommands`, `Test-CommandPrefix`, movidos do `pre-tool.ps1`); `ownership.json`.

## v3.54 — Mutação pela regra e margem do dev: o Arquiteto diz o que provar, o dev escreve o trecho e corrige o defeito do próprio teste, com travas no fechamento (SM + Arquiteto + Dev + QA) — 04/11/2026

**Instrução** (stakeholder, 04/11/2026, relatório de encadeamento do sprint 5 do garden: "vamos seguir com as duas", depois da explicação do problema, da proposta e do ganho de cada uma).
**Medido (sprint 5 do garden):** o maior plano trazia 19 mutações com a linha de código original, escritas antes de o código existir; mutação com trecho escrito de outro jeito pelo dev sai `inconclusivo` e vira 🔺 GAP ao Opus. Das 4 decisões de GAP dessa Task, 2 eram defeito do próprio teste (medida contra a raiz de 360 px; popover lido antes de renderizar) e 1 era CSS que a regra do projeto já definia (44 px); só 1 era desenho.
**Classificação:** formato (plano: mutação pela regra, regra 18; regra 30; relatório: `**Mutações:**` e `### Ajustes na margem`) · regra (R4 ganha a margem do dev) · instrumento (`plan.ps1`, `verify.ps1`, `close.ps1` R7-margem). **Sem regra nova** (34). **Papéis movidos (R17):** 4 — SM, Arquiteto, Dev, QA.

### O que mudou
- **Arquiteto** (`implementation-plan.md` regras 18 e 30, `fix-plan.md`, modelos do plano externo): a mutação se declara **pela regra** (`· regra: <o que quebra>`); literal só com trecho que já existe uma vez no código — o `plan.ps1` reprova o adivinhado.
- **Dev** (`agents/developer.md` regras 1 e 6, `delivery-report.md`): escreve o trecho e o mutante das mutações pela regra no relatório; corrige sem GAP o defeito mecânico do próprio teste e o CSS que a regra do projeto define, registrando em `### Ajustes na margem`.
- **SM** (`working-rules.md` R4 e o índice): a margem é a exceção explícita do "não antecipar escopo", com as travas do `close`.
- **QA** (README, frente 2): confere que a mutação do dev ataca a regra declarada e que cada ajuste é mesmo da margem.

### Por quê
O modelo mais caro escrevia código que ainda não existia, e cada diferença de grafia custava uma volta ao Opus e uma instância nova do dev. Defeito do teste e valor de CSS já definido não são decisão de desenho. A prova não afrouxa: a mutação continua obrigatória e rodada, e o ajuste no teste só fecha se a mutação dele for pega na árvore final.

### Conflitos com o processo vigente
R4 e o template diziam "o que não está no plano vira GAP, nunca improviso": a margem é exceção nomeada, com instrumento. A regra 18 (v3.46) pedia o trecho exato no plano: passa a valer só para trecho que já existe.

### Como saberemos que funcionou
Sprint 6: zero mutação `inconclusivo` por trecho; 🔺 GAPs ao Arquiteto por Task construída abaixo do sprint 5; ajustes na margem por Task e quantos o QA julgou divergentes (alvo zero).

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.51 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.54, v3.53, v3.52 | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | ver CHANGELOG v3.54.0 | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`lib.ps1` `Get-Mutations` (forma pela regra), `Get-DeliveryText`, `Get-TaskMutations`, `Get-MarginAdjustments`; `verify.ps1 -Mode mutation` roda a linha do dev (e de novo quando ela muda); `close.ps1` R7-margem (bloqueante); `plan.ps1` regra 18; `fix.ps1` aceita a forma pela regra.

### Addendum v3.54.1 — alvo que se religa, margem stub, plano reconferido no meio da construção (SM + Arq + Dev + QA) — 05/11/2026

**Instrução:** stakeholder, 05/11 (carta da sessão do sprint 5 do garden; "pode seguir" com A, B e C). Muda: o pré-voo religa o emulador de rede antes de dizer "fora" e a sessão cita a causa dele no formulário de bloqueio; a margem do dev ganha o **stub** da dependência nova em teste que já existe e monta um arquivo do plano; decisão de 🔺 GAP com a construção começada **substitui** o trecho que derrubou (sem divisão), a contagem vale também pelo último commit e o `start` recusa plano acima do teto. Recusados: campo `reconnect` no `guards.json`, comandos de diagnóstico liberados à sessão e regra do `plan.ps1` que adivinha `inject()`. Sem regra nova (34). **Indicador (sprint 6):** zero bloqueio de ambiente com o emulador no ar; zero 🔺 GAP por stub de teste; zero dev começando com plano reprovado. **Evidência:** CHANGELOG v3.54.1.

### Addendum v3.54.2 — accept que para no estado de partida, progresso visível, quadro em dia (SM + Dev + QA) — 05/11/2026

**Instrução:** stakeholder, 05/11 (pontos 3 e 4 da mesma carta; "pode fazer" com D, E, F e G). Muda: os 2 primeiros cenários na mesma tela param o accept como **estado de partida**, sem reparo e sem reabertura automática, e com decisão do stakeholder; o estado de partida se declara em `targets.android.baseline`, que o QA aponta; a espera de um accept mostra o avanço e **SEM AVANÇO**; o quadro mostra a Task nova em ⬜ e o motivo da 🔴, e reabre pelo alvo de volta uma vez só. Recusados: tipos de bloqueio e a sessão abrir a captura. Sem regra nova (34). **Indicador (sprint 6):** nenhum accept acima de 15 min sem cenário passando; nenhuma Task reaberta duas vezes pelo alvo; nenhuma Task do Sprint Backlog fora do quadro. **Evidência:** CHANGELOG v3.54.2.

---

## v3.53 — Plano pela ficha: a quebra em Tasks traz a ficha de cada Task, um Arquiteto por Task e o template do plano só com o operativo (SM + Arquiteto + Dev + QA) — 28/10/2026

**Instrução** (stakeholder, 28/10/2026, `note.md` itens 7 e 8, "pode então fazer" depois da explicação de como um item pesa no outro). **Decisão:** a primeira opção do piloto do item 8, ficha por Task na Planning + um Arquiteto por Task; os itens 7 e 8 numa entrega só, porque um sem o outro rende pouco. Os lotes por dependência ficam como segunda opção.
**Medido (sprint 4 do garden, plugin 3.52.2, transcripts da sessão `3af98c37…`):** a instância "Planos da H-K1" (8 planos, 100 chamadas, contexto de 19 → 434 mil) custou ≈ US$ 16,3, 63 % dos subagentes, 97 % disso em cache lido. A abertura chegava a ~117 mil antes da pesquisa: README 10,6 mil, `breakdown/S4.md` 19,1 mil, `sprint-backlog.md` 9,0 mil, template 15,6 mil, `plan.ps1` 11,9 mil; a listagem de `sprints/3/plan` (8,9 mil) não foi usada. A seção "Regras do formato" era 16,5 KB dos 34,9 KB do template.
**Causa:** cada chamada do modelo reenvia a conversa inteira acumulada, então o custo é a abertura somada à pesquisa e aos planos já escritos, reprocessados a cada passo. **Estimativa (não medição):** por Task com a abertura de hoje, −14 %; só o item 7, −9 %; com a abertura enxuta, −34 %; com a ficha, abertura ~35 mil e ≈ US$ 6 a 7 na H-K1 (≈ −55 %).
**Classificação:** fluxo (preparo do `sprint run`) · formato (template do plano: regras só operativas e regra 28; modelo novo `breakdown.md`) · comportamento de agente (abertura do Arquiteto pela ficha; não abrir o `plan.ps1`). **Sem regra nova** (34): a regra 25 do template muda de "uma instância por História" para "por Task com ficha; por História sem ela". **Papéis movidos (R17):** 2 — SM, Arquiteto.

### O que mudou
- **Planning, passo 4** (`workflow-sprint.md`, `roles/architect/README.md` §Quebra em Tasks, `templates/breakdown.md` novo): na seção de cada História do `breakdown/S<n>.md`, as **decisões comuns** (nomes que mais de uma Task usa, com a grafia final) e uma **ficha por Task** — `**Código a ler:**` (caminho, linha e porquê), `**Fontes:**` (SDD, standards, tela) e `**Nomes comuns:**`. A ficha só aponta; até ~25 linhas.
- **`sprint-run.md` etapa 1, "Por que assim" e §Como o SM verifica; `commands/sm.md`:** Task com ficha → um Arquiteto por Task, que abre o recorte da ficha, o template, o plano da dependência e o `architect/context.md`; primeiro a Task cujas dependências já têm plano, uma por vez (R1). Task sem ficha → a História numa instância, como na v3.51. Indicador do piloto no "Como o SM verifica".
- **Template do plano:** regras só com o operativo, numeração mantida (1–27), ✓ nas que o `plan.ps1` confere e "não abra o script"; o texto até a v3.52.3, íntegro, foi **relocado** para `roles/architect/plan-rules-why.md` (não é leitura do plano). Cabeçalho com `**Li além da ficha:**`; **regra 28** (plano pela ficha). 33,6 → 22,7 KB.
- **`agents/architect.md`:** leitura de abertura do plano pela ficha; o código do `plan.ps1` não é leitura. **`roles/architect/README.md`** §Preparo e a tabela de documentos; `deliverables/team-project/README.md` (linha do `breakdown/`).

### Por quê
O plano por História (v3.51) tirou a releitura por Task do P-r6, mas a instância longa passou a reprocessar a própria pesquisa e os planos já escritos a cada chamada. Dividir por Task só rende com a abertura pequena, e a abertura só fica pequena se alguém já tiver separado o que cada Task precisa ler: é o Arquiteto da Planning, que já tem a História e o código abertos para quebrar em Tasks. O template enxuto vale nas duas formas, mas pesa mais por Task: cada instância paga a abertura e grava o cache dela de novo.

### Conflitos com o processo vigente
A regra 25 e o "Por que assim" da v3.51 (plano por História) passam a valer só para Task sem ficha. O P-r6 mostrou o plano por Task custando 41 % — aquele era por Task **sem ficha**, relendo o projeto inteiro; o risco é medido no piloto.

### Quem passa a ser cobrado de forma diferente
**Arquiteto:** escreve a ficha e as decisões comuns na Planning; no plano pela ficha, declara o que leu além dela e usa os nomes comuns literalmente; não abre o `plan.ps1`. **SM/sessão:** confere no "Como o SM verifica" um Arquiteto por Task com ficha e o indicador do piloto. **Demais papéis:** sem mudança.

### Como saberemos que funcionou
Próximo sprint, contra o sprint 4: US$ do plano por Task construída (`consumption.md`) ao menos 40 % menor; 🔺 GAPs de plano por Task construída sem subir (sprint 4: um por Task); arquivos em `**Li além da ficha:**` por plano — ficha com muitos é ficha incompleta. Custo que não cai, ou GAP que sobe, devolve ao `/review` com os lotes por dependência como segunda opção.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.50 que saiu do vivo × arquivo (`.Contains`) | True; o vivo fica com v3.53, v3.52, v3.51 | ✅ |
| Extração/remoção | "Regras do formato" do template no HEAD (regras 1 a 27) × `plan-rules-why.md` (`.Contains`); `Length` do template | True; 33 628 → 22 693 B | ✅ |
| Substituição de padrão | `Grep` de "regra 25"/"planos de todas as Tasks"/"uma instância do Arquiteto" fora dos changelogs | só o fallback sem ficha (`run.ps1`, testes, comentário do G16), lido no contexto | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | C3 exit 0 (R18 3.53.0 nos três; R17 bloco v3.53 ≤ 10 240, 2 papéis, 3 entradas; ownership 63; órfãos 49 ok); conferências 206/0 (+6); guardas 253/0 (+1) | ✅ |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`lib.ps1` `Get-Ficha`/`Resolve-FichaPath`; `run.ps1 next` grava `sprints/<n>/handoff/<T-ID>-ficha.md` e dispara o Arquiteto da Task; `plan.ps1` regra 28 (`**Li além da ficha:**`, nomes comuns no plano, caminhos da ficha existem); G16 (`subagent-stop.ps1`) não conta como trabalho da rodada o ID dentro de caminho (o plano da dependência citado no prompt rateava a rodada entre as duas Tasks).

### Addendum v3.53.1 — teto de contexto do dev, agente vivo de outra sessão, aceite sem assert (SM + Dev + QA) — 01/11/2026

**Instrução:** stakeholder, 31/10/2026, avaliação do `plugin-report.md` do fim do sprint 4 do garden ("pode executar" sobre os defeitos e a medição). Sem regra nova (34), sem conflito; o piloto da ficha (v3.53) não foi medido, porque o sprint foi planejado na 3.52.2. **Medido:** 6 instâncias de dev com 61 a 159 chamadas, pico até 242 mil e 34 % do US$ dos subagentes (na de 157, cache lido ≈ 71 % do custo da rodada); dois devs no mesmo emulador depois de abrir uma segunda sessão; `accept` "18 de 18" sem nenhum assert. **Mudou:** dev — teto de contexto (G23, `guards.json → devContextCap`, padrão 100 mil): grava `### Parei no passo` e volta com `TETO` (`agents/developer.md` regra 11); executor — `done -Result teto` e o `start` que recusa outro dev vivo (`agents/task-runner.md`); QA — cada cenário com ao menos um `assert-*` (README §preparo); SM — `sprint-run.md` §Retomada após queda (segunda sessão aberta, limite na mesma sessão) e `team-remote.md` §1a (troca de sessão). Instrumentos: CHANGELOG v3.53.1. **Estimativa, não medição:** −35 a −45 % do cache lido nas instâncias longas do dev; custo novo de uma carga fixa (≈ 18 mil) e do ponto de retomada por corte. **Indicador:** próximo sprint com zero dev acima de 100 mil de contexto, Σ US$ das instâncias longas abaixo dos 34 %, 🔺 GAP por Task ≤ 1,7 e nenhum redisparo com agente vivo. **Evidência:** conferências 214/0, guardas 264/0, C3 ok.

### Addendum v3.53.2 — toda pergunta ao stakeholder em formulário (SM) — 01/11/2026

**Instrução:** stakeholder, 01/11/2026: "sempre vir como modo formulário", com uma opção para digitar e outra para pedir mais esclarecimento, de maneira simples. Também pediu que o problema fosse corrigido na origem, sem uma volta a mais. **Mudou:** R22 vale para **toda** pergunta da sessão ao stakeholder, não só para a decisão. Isso inclui dado, confirmação e próximo passo. Na pergunta aberta, as respostas prováveis viram opções e o campo "Outro" do formulário serve para digitar. "Pedir mais contexto" traz a explicação curta e repete o formulário na mesma resposta. A linguagem é simples, com termo técnico só quando é indispensável, e isso é orientação, não bloqueio. A forma entra no contexto de toda sessão pelo `SessionStart`. Uma guarda no `Stop` foi descartada porque custaria uma volta do modelo, e o stakeholder pediu que não houvesse. Sem regra nova (34). **Indicador:** nenhuma pergunta em texto corrido ao stakeholder no próximo sprint, contada na retrospectiva. **Evidência:** CHANGELOG v3.53.2.

**Plano do Arquiteto (Arquiteto · SM):** decisão do stakeholder sobre o relatório prévio do sprint 5 do garden, em que o Arquiteto gastou 84% e cortar planos custou ~US$ 9. O plano não se corta por tamanho; acima de ~30 KB só se avisa Task grande. A ficha ganha **Arquivos previstos** (até 6, acima disso a Task se divide). O `run.ps1 next` confere a ficha antes do Opus e põe nela o resumo do plano da dependência. A leitura é por trecho. Sem regra nova. **Indicador:** o Arquiteto gasta 35–40% menos por plano no próximo sprint, sem mais GAPs de plano.

**Bloqueios do run (QA · SM · Dev):** 11 de 19 decisões do sprint 5 vieram de nomes de teste. Cenário diz o modo de prova (`(teste)` sem `.scn`); nomes que faltam viram Task na Planning; `# aguarda <T-ID>` no `.scn` adia o cenário; `verify -WaitBusySeconds`; reparo do emulador em `targets.android.repair`. Sem regra nova. **Indicador:** zero formulário de mapeamento no run.

### Addendum v3.53.3 — construção e prova sem retrabalho (SM + Dev + QA) — 02/11/2026

**Instrução:** stakeholder, 02/11/2026, avaliação do meio do sprint 5 do garden (itens 1 a 5 aceitos). O título do bloco passou a declarar Dev e QA, que os addenda v3.53.1 e v3.53.2 já tocavam. **Medido:** ~US$ 100 com 4 de 16 Tasks fechadas, sendo o Arquiteto 84 % dos subagentes. O contrato de nomes de teste cresceu 3× (~US$ 19 de Opus): os `.scn` de quatro Histórias foram escritos antes da Task que cria os nomes. As capturas da falha do aceite mostravam a tela inicial do Android ou a página do cenário anterior, e o time leu "APK sem os ids". A T-058 teve 3 devs, porque o dev que esperava um comando em segundo plano parecia ter voltado. **Mudou:** o preparo é de uma História por vez, e a que depende de outra vem depois (`sprint-run.md` passo 1). O GAP da prova no alvo vai ao operator, pelas capturas, antes do Arquiteto. O dev que espera comando volta com `ESPERANDO`, e `done`, `start` e `next` não redisparam enquanto o verify ou o accept da Task roda. Sem regra nova (34). **Indicador (sprint 6):** zero dev duplicado; zero GAP de alvo no Opus sem veredito do operator; nenhum plano refeito por contrato que mudou depois; Arquiteto em retrabalho bem abaixo dos US$ 28,6. **Evidência:** CHANGELOG v3.53.3.

### Addendum v3.53.4 — plano externo (SM + Arquiteto) — 02/11/2026

**Instrução:** stakeholder, 02/11/2026: tirar do limite da conta Claude o trabalho que mais pesa, mantendo controles e scripts. **Medido:** sprint 5 do garden, Arquiteto US$ 66,77 de ~US$ 100 (planos 38,2 · retrabalho 28,6); dev US$ 3,13. **Mudou:** opção do projeto `guards.json` → `"run": { "planner": "external", "tasks": [] }`, desligada por padrão. O plano da Task com ficha sai num pacote por História (`sprints/<n>/pack/`) para um assistente de fora; o `run.ps1 next` só o aceita depois do `plan.ps1`, e o reprovado volta num pacote de correção. O 🔺 GAP dessa Task também vai num pacote. Na trilha fix, a mesma chave manda para fora os mini-planos do `/sm fix plan` (conferidos pelo `fix.ps1 -PlanOnly`; o modo retoma no passo 4) e o 🔺 GAP de uma Correção; a estrutura do fix não muda. Ficha, cenários, construção e fechamento seguem no Claude. Sem regra nova (34). **Indicador (piloto, 3 Tasks do sprint 6):** plano aprovado em até uma correção, GAPs de PLANO não acima dos do Opus, US$ de Arquiteto dessas Tasks perto de zero. **Evidência:** CHANGELOG v3.53.4.

### Addendum v3.53.5 — espera com sinal de vida e um emulador só (SM + Dev) — 02/11/2026

**Instrução:** stakeholder, 02/11/2026, no sprint 5 do garden: "acompanhar essas paradas longas pra saber se são travamentos" e mostrar no `/team-status` a Task em execução e há quanto tempo ela roda. **Medido:** o reparo do alvo (`target.ps1 -Repair`) ficou 81 min parado com 1 s de CPU, à espera de `adb emu kill`. A causa eram dois emuladores, um AVD local e um container Docker, nas mesmas portas 5554/5555. A trava do alvo tinha dono `target.ps1 android`, que o `next` não via, e a G20 barrou 43 fins de turno na T-042 enquanto o `next` mandava esperar a T-061. **Mudou:**
- todo `adb` tem prazo, e o reparo recusa abrir um segundo emulador com as portas ocupadas;
- `targets.android.serial` fixa o aparelho de trabalho;
- o reparo do alvo também segura a Task;
- cada espera do `next` traz o sinal de vida (tempo, CPU, processo, último arquivo) e `POSSÍVEL TRAVAMENTO`, que vai ao stakeholder em formulário;
- a G20 segue a decisão "esperar" do `next` (`.next-verdict`, 30 min) e cita a Task em construção;
- o `/team-status` ganhou "Em execução" com `PARADA`.

Sem regra nova (34). **Indicador (sprint 6):** nenhuma espera acima de 15 min sem `POSSÍVEL TRAVAMENTO` ou resultado; bloqueios da G20 por dia abaixo de 5; zero reparo do alvo que passe de 10 min. **Evidência:** CHANGELOG v3.53.5.

### Addendum v3.53.6 — Task grande se divide, prova pendente bloqueia (SM + Arq + Dev + QA) — 04/11/2026

**Instrução:** stakeholder, 04/11, sobre o relatório do sprint 5 do garden. Muda:
- plano acima de 30 KB reprova e a Task vai à divisão, com o plano como base; nunca se corta;
- id de teste é padrão de código: id do `.scn` fora do código e controle sem id reprovam o `verify`;
- Task sem prova no alvo por ambiente vai a 🔴 e volta quando o alvo responde; não fecha ✅;
- consumo medido pela cota da assinatura, não por US$.

Sem regra nova (34). **Indicador (sprint 6):** zero plano acima de 30 KB no dev; zero "tag não encontrada" no accept; zero ✅ sem prova no alvo; cota por Task no `consumption.md`. **Evidência:** CHANGELOG v3.53.6.

### Addendum v3.53.7 — prova pela camada certa, decisão do sprint num lugar só (Arq + Dev + QA) — 04/11/2026

**Instrução:** stakeholder, 04/11 (encadeamento do sprint 5 do garden). Muda: o QA prova cada critério na camada mais barata, e o cenário de aparelho declara a massa (`seed`); premissa de layout se mede executando; decisão de GAP comum fica uma vez em `architect/decisions/S<n>.md`, citada pelo plano. Sem regra nova (34). **Indicador (sprint 6):** zero decisão copiada entre planos; cenários tirados da prova por gesto ou massa perto de zero. **Evidência:** CHANGELOG v3.53.7.

---

## v3.52 — Orquestrador enxuto: sessão nova por ritual, `run` em sessões curtas, espera sem sondagem, registro de decisões e commit por Task (SM) — 23/10/2026

**Instrução** (stakeholder, 23/10/2026, `note.md` itens 1 a 9 e decisões em formulário): reduzir o custo da sessão que orquestra, medido no benchmark `sunscape-P-r1` (plugin v3.51.3). Decisões: (1) o fim de cada Task é **parada permitida** (`.team-project/.safe-point`); (2) **ampliar a R29**, sem regra nova; (3) o brief do brainstorm é gravado ao **fechar**, em `scrum-master/context.md` §"SDD em elaboração"; (4) hooks e scripts a sessão principal implementa.
**Medido (itens 1 a 4):** passo `run` de 504 min, US$ 14,20; a sessão que orquestra gastou 67 % (US$ 10,76 em 113 chamadas, mediana de 376 mil tokens, máximo de 438 mil), quase tudo releitura do próprio contexto; leitura de documentos pesou ~6 %, a construção ~US$ 6,3 e o dev em Haiku menos de US$ 1. O contexto já chegava a ~200 mil quando o `run` começava (init a plan na mesma sessão). **48 chamadas de `Start-Sleep`** (60 a 598 s) custaram US$ 3,68. A trilha `fix` começaria com ~440 mil tokens.
**Causa confirmada da espera (item 3):** o disparo em primeiro plano bloqueia normalmente (62 disparos, até 3.824 s) — a hipótese do vigia de 600 s caiu. Vem de **(a)** retomada por `SendMessage`, assíncrona, com a sessão sondando o disco, e **(b)** a sessão rodando ela mesma comando longo em segundo plano (aceite, lotes com `adb`) e sondando por horas — trabalho do `operator` (R28).
**Classificação:** fluxo (`run`, `fix`, rituais) · regra ampliada (R29; R15 e R27 com exceção) · formato (modelo novo `run-log.md`) · propriedade (`run-log.md`, `.safe-point`). **Sem regra nova** (34). **Papéis movidos (R17):** 1 — SM.

### O que mudou
- **R29 ampliada** (`working-rules.md`, índice): troca de ritual, fronteira sprint → fix e cada Task do `run`; tudo o que o ritual decide fica em disco antes de fechar. **R15:** o brainstorm não escreve durante as fases, mas **ao fechar** grava o brief (≤ 15 linhas, fronteira de escopo, confirmação) em `context.md` §"SDD em elaboração". **R27:** no `run` a retomada é sempre instância nova em primeiro plano.
- **Cada ritual** (`workflow-ritos.md` onboarding e brainstorm, `workflow-sdd.md`, `workflow-sprint.md` prepare/plan/review/close, `sprint-run.md`, `fix-run.md` note → fix plan → fix run): lista fixa de leitura na abertura e fecho "em sessão nova (`/clear` e o comando)".
- **`sprint-run.md`:** sessão curta, uma Task por sessão; commit `T-<nnn>: <título>` no fechamento (nunca `.team-project/`, R31; sem git, cópia como o `fix run`); parada **(f)** e `.safe-point`; §Disparo e espera (primeiro plano, sem `Start-Sleep`, comando longo só pelo `operator`); §Retomada sem `SendMessage` — **inclusive Haiku** (assíncrono, e o ganho de reaproveitar o contexto dele é de centavos); **toque de cache retirado** (não dispara durante a chamada bloqueante, e a sessão curta regrava barato); preparo de História independente vira passo sequencial do `next` (exceção da R1 retirada); §Registro de decisões.
- **`templates/run-log.md`** (novo): quando · item · decisão · porquê · evidência; `sprints/<n>/` e `fixes/B-<nnn>/`; lido só em retomada, bloqueio e Review; diz o que fica no `kanban.md`, `handoff/`, `guards.log`, `.usage-limit` e `.safe-point`. `artifact-ownership.md`: linhas do `run-log.md` e do `.safe-point`.

### Por quê
Quase todo o custo da sessão era reler contexto longo; sessão curta (50 a 80 mil), espera dentro da chamada bloqueante e passagem pelo disco o tiram sem retirar verificação alguma. Estimativa (não medição): a releitura do `run` do P-r1 (US$ 14,5) cairia para ~US$ 3 e a espera (US$ 3,7) para perto de zero; cada sessão nova regrava ~US$ 0,15 a 0,20.

### Conflitos com o processo vigente
O "Fim de Task não é parada" do `sprint-run.md` e a G20 ganham a exceção do `.safe-point`. A v3.49 mandava retomar Haiku por `SendMessage` e criar o toque de cache: esta entrada reverte as duas. A G19 hoje só nega papel caro depois de 5 min.

### Quem passa a ser cobrado de forma diferente
**Sessão/SM:** abre cada ritual lendo só a lista fixa, para em sessão nova, não sonda o disco nem roda comando longo, anota o `run-log.md`. **Dev:** o commit da Task é do script. **Demais papéis:** sem mudança de roteiro.

### Como saberemos que funcionou
P-r2 (SunScape, mesma regra de comparação): contexto mediano da sessão ≤ 80 mil tokens e máximo ≤ 150 mil; zero chamada de `Start-Sleep` da sessão no `run`; releitura da sessão ≤ US$ 4; cada Task ✅ com um commit `T-<nnn>:`; nenhum ritual iniciado na sessão que já rodou outro sem aviso.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | bloco v3.49 que saiu do vivo × arquivo (`.Contains`) | True; vivo termina em `---`, arquivo tem v3.49 antes da v3.48 | ✅ |
| Substituição de padrão | `Grep` de `SendMessage`/`segundo plano`/`CronCreate`/toque em `roles/scrum-master/` | restam só `consumption.md` (histórico de rodada) e `artifact-ownership.md` (`.active-agents`), lidos no contexto; o resto reescrito e lido | ✅ |
| Entrega | `release.ps1` (C3); `run-check-tests.ps1`; `run-guard-tests.ps1` | C3 exit 1 só por R18 (v3.52 ainda sem CHANGELOG/bump, a sessão escreve); R17 ok (bloco 5,8 KB, 1 papel), ownership 62 ok, órfãos ok; conferências 161/0; guardas 227/0 | ✅ (R18 esperado) |

### Parte mecânica (implementada pela sessão principal, citada aqui)
`run.ps1 done` grava `.team-project/.safe-point` (JSON `task`, `sprint`, `desde`; só no `sprint run`) e faz o commit `T-<nnn>: <título>` (sem `.team-project/`; sem git, checkpoint por cópia); `next` mostra RETOMADA e apaga o marcador (o `start` também). **G20** libera com `.safe-point`; **G21** (`hooks/prompt-submit.ps1`) avisa ritual aberto em sessão que já rodou outro; **G22** (`pre-tool`) nega à sessão principal `Start-Sleep` e comando em segundo plano durante o `run`. **Ainda proposta ao stakeholder:** G19 negar `SendMessage` a qualquer papel com `.active-run`; retirar o `CronCreate` do toque de cache onde `SessionStart`/`commands` o mencionem; `ownership.json` para o `run-log.md`; driver do benchmark sem `--resume`.

### Addendum v3.52.2 — executor de Task, agente assíncrono, retomada após queda, plano que prova, Q-S<n> e Review adiada (SM + Arquiteto + Dev + QA + UX) — 26/10/2026

**Instrução** (stakeholder, 26/10/2026, `note.md` itens 1–17, avaliação do sprint 3 do piloto em v3.52.0; tudo numa entrega). **Decisões:** opção A — executor de Task (spike aprovado: subagente espera o filho encerrando o turno, três níveis, um aviso só à sessão); correção do portão = Task `Q-S<n>`; Review adiável por caminho formal; o SDD de mudança visível o Arquiteto consolida (o dev não edita).
**Medido:** sessão por `message.id` 207 → 228 mi (+10 %; a análise somava por linha, ~1,8×); 87/87 rodadas assíncronas; 195 bloqueios G20 (~230 respostas "aguardando", ~100 mi); 27 de 29 GAPs nascidos no plano.
**Classificação:** fluxo (`run`, `fix run`, Review) · regra ampliada (R21, R25, R27, R28, R29, R33) · formato (plano: Contagem, Premissas, Documentos vivos; `sprint-validation`; `sprint-review` adiada; seção Q-S) · propriedade (`run-log.md` com o executor; `.interrupted`) · agente novo (`task-runner`). **Sem regra nova** (34). Este bloco é a reversão parcial da v3.52 no que supunha agente em primeiro plano e `/clear` por Task.

- **SM:** `sprint-run.md` (§Disparo e espera, §Executor de Task, §Retomada após queda, §Validação com Q-S<n> e Decisão do PO, escalonamento por falha de papel); `fix-run.md` (executor por F-ID); `working-rules(-index).md`; `artifact-ownership.md`; `workflow-sprint.md` §5e; modelos `sprint-review`, `sprint-backlog`, `kanban`, `run-log`, `consumption` (sessão por `message.id`), `retrospective`, `plugin-report`; `commands/sm.md`, `dev.md`, `po.md`; `agents/task-runner.md`.
- **Arquiteto:** "decida, documente e prove — não construa"; regras 26 (Premissas) e 27 (Documentos vivos) do plano; mutante que compila; contagem pelo próprio Arquiteto, execução pelo `operator`. **Dev:** volta ao executor; cita `report.md` e o chamador do `operator` (R28).
- **QA:** veredito `**Veredito (rodada N):**` e `**Decisão do PO:**` (só ⚠️); achado do portão vira Q-S<n>. **UX:** `/ux prototype` com abertura e fecho (R29). **Rituais:** init/update §7k propõem `quality` e `verify.compile`.
- **Instrumentos (stakeholder, aplicados nesta entrega):** G20 sem filtro `bg`; `.active-agents` com `session`/`parent`; SessionStart → `.interrupted`; G7/G8 do executor; `run.ps1` (executor, retomada, commit `-F`, veredito, Q-S, `SESSÃO:`), `plan.ps1` (Contagem, Premissas, Documentos vivos), `lib.ps1` (`Get-Mutations`, `Get-PlanScope`, `targets: {}`, árvore sem `docs/`), `close`/`kanban`/`project`/`consumption`.
- **Indicador:** próximo sprint com zero G20 por espera, linha `SESSÃO:` ≤ 150 mil, orquestração por Task ≤ 5 mi, GAPs de origem no plano ≤ 10 de cada 29, toda correção do portão como Q-S<n>.
- **Evidência (R19):** guardas 249/0 (+20), conferências 190/0 (+27), C3 ok; `grep` de `run_in_background`/"primeiro plano"/"2º plano" nos documentos de processo: só histórico, lido no contexto.

### Addendum v3.52.3 — espera da verificação, aceite sem alvo, GAP no registro, consumo em US$ (SM + Dev) — 27/10/2026

**Instrução:** stakeholder, 27/10/2026, `/review` dos itens 1–5, 9 e 10 do `note.md` (sprint 4 do garden). Sem regra nova (34), sem conflito. **Mudou:** dev — comando movido para segundo plano: encerre o turno e espere o aviso; exit 5 (`agents/developer.md` regra 6, `roles/developer/README.md`); modelos `run-log.md` (o `done` grava GAP e ambiente) e `consumption.md` (coluna US$). Instrumentos: CHANGELOG v3.52.3. **Indicador:** zero "moved to the background" e zero espera por sondagem no próximo sprint. **Evidência:** conferências 200/0, guardas 252/0, C3 ok.

---

## v3.51 — O sprint do benchmark: dev constrói e verifica sozinho, plano por História ao lado dos cenários, portão do QA no fim, orquestração por script, contexto e cache, ambiente em qualquer tecnologia (SM + Arquiteto + Dev + QA + PO) — 21/10/2026

**Instrução** (stakeholder, 21/10/2026, a partir do benchmark P × N-forte × protótipo Coordenador–Operador; plano aprovado em `plano-plugin-p-plus.md`, decisões no §8 e em formulário): manter o processo e a documentação antes e depois da Sprint, mas chegar o mais perto possível do N-forte na construção — o plano e os cenários prontos antes do dev, o dev (Haiku) construindo, verificando e corrigindo sozinho, o QA como portão de validação do produto (qualidade de código e funcional, com prova no alvo real) uma vez no fim, a dúvida subindo ao Arquiteto só quando é dúvida; atacar a transferência de contexto e a perda de cache; scripts para qualquer tecnologia (Android e Web nesta versão; API e Windows desktop depois); toda decisão ao stakeholder com o problema simples, um exemplo e formulário; os itens do `note.md` e as propostas pendentes.
**Classificação:** fluxo da Sprint e da trilha `fix` · formato de documento (plano, relatório de entrega, validação do sprint, Kanban) · comportamento de agente (os seis papéis) · guardas novas (G19, G20) e guarda alterada (G3) · scripts novos e alterados · standard (perfis de nível 2 por tecnologia). **Sem regra nova** (34): R7, R12, R22 e R30 ganham o parágrafo v3.51.

### O que mudou

- **Construção (A1–A6).** A Sprint abre com o **preparo da construção** por História: o QA escreve os cenários executáveis (`.scn`, linguagem do `accept.ps1`), depois **uma instância do Arquiteto** escreve os planos de todas as Tasks da História. O plano fica enxuto (regras 22 a 25: ~12 KB, cenários, risco, layout novo) e o `plan.ps1` confere tamanho, cenários, risco e render. O **dev** constrói, roda `verify` e os cenários da Task no alvo, e corrige sozinho; a Task fecha pela **evidência do dev** (`close.ps1`, R7-aceite). O **QA** é o portão do sprint (`/qa sprint <n>`, `validation.md`): mede pelo `operator` (`quality.ps1`, `accept.ps1`) e julga SOLID, clean code, aderência e segurança. Documentos vivos (R12) consolidados **uma vez** pelo Arquiteto (`docs-consolidation.md`). Teste pelo risco, freado pela cobertura medida no portão.
- **Orquestração (B1, B2).** `scripts/checks/run.ps1` (`next`, `start`, `done`, `handoff`) devolve a próxima ação pronta; o `sprint-run.md` foi reescrito para esse fluxo (34 KB → ~14 KB).
- **Contexto e cache (C1–C5).** Papel em Sonnet ou Opus parado há mais de 5 min abre **instância nova** com o **cartão de passagem** (~2 KB, `handoff/<T-ID>.md`); a **G19** nega o `SendMessage` fora disso. Comando longo só no dev, no `operator` ou em script. Os agentes leem só as seções do README do time que usam; o dev lê cabeçalho, §6, §9 e o próprio bloco do plano.
- **Ambiente (D1–D4) em qualquer tecnologia.** `verify.ps1` com tempo limite próprio, árvore de processos encerrada e higiene por ferramenta (`tool-hygiene.json`: Gradle sem daemon, `dotnet` sem reúso de nó, `CI=true` no Node); **exit 4 = falha de ambiente**. `target.ps1` (pré-voo e reparo: emulador desenhando a tela, site no ar) e `accept.ps1` (cenários no alvo, Android por uiautomator, Web por Playwright com Edge/Chrome de reserva, captura por cenário), com a trava de dono único. `SessionStart` avisa perfil do Windows com acento.
- **Trilha `fix` (§3a).** Defeito vira cenário `FX-<nnn>` (falha antes, passa depois, com captura); métricas só dos arquivos tocados; formulário dos ajustes no formato H1.
- **Organização (G1–G4).** `kanban.md` no lugar do `burndown.md` (Kanban, Burndown e o controle das Tasks embaixo); `kanban.html` regravado a cada transição, sem token. `standards/stacks/<tecnologia>/` (.NET com `desktop.md`, Kotlin/Android, React, Angular) com ferramenta por regra Q, coluna "ecossistema restrito" e Ficha pré-preenchida; índice com identificadores.
- **Comunicação (H1).** Modelo `templates/stakeholder-question.md`; a G3 nega formulário sem exemplo prático.
- **Paradas (propostas a e b).** Hook `Stop` (**G20**): barra o fim de turno com Task elegível e `.active-run`; o `SessionStart` **retoma** o run em vez de só avisar. Proposta c (energia) no `how-to.md`; proposta d (render no `plan.ps1`) entrou ajustada pelo A6. O `proposals-pending.md` foi apagado (todas aplicadas).
- **Medição (M1).** `transcript-metrics.js activity`: custo por atividade, igual para qualquer braço do benchmark.

### Por quê

Medido no P-r6 (Mente Ativa, v3.50.1, transcripts): Arquiteto 41 % do custo e 632 min de relógio; sessão principal 35 %, a 274 mil tokens por chamada; dev em Haiku 3 %. O plugin escreveu mais documento (planos de 42 KB em média) que código e 6× mais teste que o N-forte. Perda de cache: 15 % no P-r6, 30 % no protótipo, zero no N-forte. No protótipo, a vistoria repetida depois do construtor nunca achou defeito real, e 38 % do custo foram chamadas que só diagnosticaram ambiente quebrado.

### Quem passa a ser cobrado de forma diferente

- **Dev:** fecha a Task com a própria evidência, inclusive os cenários no alvo; corrige sem esperar o QA; exit 4 é parar e dizer.
- **QA:** sai da verificação por Task; entra no portão do sprint e na escrita dos cenários executáveis; não roda comando longo.
- **Arquiteto:** planeja por História, sem instância por Task; consolida R12 uma vez; não roda comando longo.
- **Sessão / SM:** orquestra por `run.ps1`; não retoma papel caro depois de 5 min; formulários no formato H1.

### Conflitos com o processo vigente

O `/qa <ID>` continua para validação avulsa fora do `run`; a evidência do QA por Task (`evidence/`) continua aceita pelo `close.ps1` (regra anterior). Sprint aberto antes da v3.51 segue com o `burndown.md` e o controle no `sprint-backlog.md` — os scripts leem os dois lugares.

### Como saberemos que funcionou

Etapa 6a do benchmark (P+ no SunScape, contra N-forte e protótipo, mesmo oráculo): a construção do dev ≤ 1,5× o custo e ≤ 2× o relógio do N-forte; qualidade 15/15 e lote 4/4; documentação não abaixo do P-r6 na avaliação cega. Projeção registrada no plano: de US$ 59 para ~US$ 28 num projeto como o Mente Ativa.

### Evidência (R19)

Suítes: guardas e conferências (contagem na entrega), C3, `claude plugin validate`. Validação real: `accept.ps1` e `target.ps1 -Repair` no emulador do benchmark (3 cenários do SunScape com captura; reinício do AVD em 88 s) e num site local pelo Edge headless (deslizante, toque, contagem, ordem; servidor subido e encerrado pelo executor).

### Pendente do stakeholder

Autorização de custo da Etapa 6a (P+ no SunScape). API e Windows desktop no executor de cenários: próximo incremento.

### Addendum v3.51.5 — Task habilitadora fica sob uma História (SM) — 23/10/2026

**Decisão** (stakeholder, pendência da v3.51.4): R20 mantida. Planning passo 4 e `sprint-backlog.md`: a Task habilitadora fica sob a 1ª História que depende dela; as outras a citam em "Depende de". **Evidência:** C3 ok.

### Addendum v3.51.4 — o run do SunScape e o sprint 2 do garden: G14 lendo o que os papéis escrevem, limite de uso legível, quadro que não perde linha (SM + Arquiteto + Dev + UX) — 23/10/2026

**Instrução** (stakeholder, 23/10/2026, `note.md` itens 1–16 e `plugin-report-garden.md` itens 1–27, tudo numa entrega só; item 14 decidido em 23/10: reduzir a partida do Gradle sem tirar mutação nem verificação completa).
**Classificação:** guardas (G8, G14, G16, G20) · fluxo do `run` (paradas, retomada, marcador) · formato (Kanban, plano) · instrumentos (`run`, `mark`, `close`, `kanban`, `plan`, `verify`, `dispatch`). **Regra nova: nenhuma.** Paradas legítimas ganham **(e)** pausa pedida pelo stakeholder no ponto seguro (o stakeholder pediu o ponto seguro no item 11).

- `sprint-run.md`: 🟦 no preparo, sem `.scn` sem `targets`; `run.ps1 done` confere, marca 🟪 e fecha (GAP → 🟨); `verify` exit 3 = parcial; §Retomada após limite de uso; §Pausa segura; "## Agora"; marcador sob trava.
- Modelos `kanban.md` e `sprint-backlog.md`; dev (exit 3, `target.ps1`, `-Precheck`, comando no topo do bloco); Arquiteto (`plan.ps1` cobra §3/§9 e trecho único); UX (a linha do protótipo no pacote é do SM); `kotlin-android/quality.md` (`verify.daemon`, `verify.compile`).
- **Fora do plugin:** item 9 (driver do benchmark). **Sem mecanismo novo:** item 8 (custo da T-001 — voltas da G14 e replano; medir com a "Espera de comando"); item 7 (o UX não estava no run: G19 no SDD, G8 na Planning).
- **Pendente do stakeholder:** Task habilitadora sem História (garden 20) contra a R20 — o close segue reprovando até a decisão.
- **Indicador:** próximo braço P+ com ≤ 3 negações da G14 e nenhuma de leitura; zero R7/R24/R28 por formato; `.usage-limit` em toda parada por limite.
- **Evidência (R19):** guardas 217/0 (+28), conferências 159/0 (+19), C3 ok.

### Addendum v3.51.3 — kanban do bloco de fix marcado na entrada de cada fase (SM) — 22/10/2026

**Instrução** (stakeholder, `note.md`): "o kanban do sprint e do fix devem ser atualizado a cada transição de fase de trabalho para verdadeiramente indicar o status da evolução das tarefas". No sprint o quadro já acompanha cada transição (`mark.ps1`, `close.ps1`, G16); no bloco de fix o estado da F-ID era deduzido de rodadas **concluídas**, então ficava em ⬜ durante a rodada do dev.
**Classificação:** fluxo da trilha `fix` (roteiro SM) · formato de documento (`kanban.md`) · script alterado (`kanban.ps1`, aplicado pelo stakeholder). **Sem regra nova** (34).

- `kanban.ps1 -Block B-<nnn> -Fid F-<n> -To plan|build|qa` marca a F-ID na **entrada** da fase (`fixes/B-<nnn>/.marks`) e regrava na hora; as rodadas (G16) só confirmam o estado e somam custo.
- `fix-run.md`: **Marca de fase** no preâmbulo do §Run (antes de acionar dev, Arquiteto ou QA; QA uma chamada por F-ID), `-To plan` no passo 4 do §Plan, fechamento sem `-Fid`.
- `templates/kanban.md`: variante do bloco marca na entrada de cada fase (fechamento e "Critério que caiu" seguem derivados); notas dizem "a cada transição e ao fim de cada rodada"; histórico de versão enxugado do cabeçalho.
- **Indicador:** no próximo `fix run`, cada F-ID tem a marca de entrada (🟦/🟨/🟪) no `kanban.md` antes da primeira rodada da fase.
- **Evidência (R19):** `release.ps1` (C3) ok, conferências 140/0, guardas 189/0; `-Fid F-1 -To build` em bloco de teste moveu a F-ID ⬜ → 🟨 com "marca na entrada da fase", e F-ID fora do plano foi recusada.

### Addendum v3.51.2 — relato de uso do `fix` e um quadro só (SM + Arquiteto + Dev + QA + PO) — 22/10/2026

**Instrução** (stakeholder, 21 e 22/10/2026, `note.md`, itens 1–10 e decisões em formulário): resolver, pela opção que **não aumenta o gasto**, o que a v3.51.1 mostrou na trilha `fix` (negações da G14 ao dev e ao Arquiteto, ficha negada pela G8, veredito reprovado pelo C4 por formato, `consumption.md` do bloco que não nasce, `verify -Mode mutation` que não rodou) e dar ao sprint e ao bloco **um quadro só**, em Markdown, com o gasto de cada rodada. Hooks, scripts, versão e CHANGELOG aplicados direto nesta rodada.
**Classificação:** comportamento de agente (roteiros do dev, do Arquiteto e do QA) · formato de documento (`kanban.md`, `fix-plan.md`, `verdict.md`) · guarda alterada (G14, G16) · script novo (`kanban.ps1`, no lugar do `kanban-html.ps1`) e alterados · fluxo da trilha `fix`. **Sem regra nova** (34).

#### O que mudou

- **Item 1 (e 5, consequência).** `fix-run.md` §Run passo 2 cita o comando completo do `verify.ps1` (`-Mode full`, depois `-Mode mutation -Plan …`), um por chamada, sem `cmd /c`, `-ExecutionPolicy` nem `Tee`; o `developer/README.md` diz que teste do projeto é o prefixo de `runCommands` puro. **G14** (`hooks/pre-tool.ps1`): script de conferência liberado também como trecho de comando composto (`Set-Location …; $log = …; powershell -NoProfile -File "<plugin>/scripts/checks/x.ps1" … | Select-Object …`), **só com o caminho dentro de `${CLAUDE_PLUGIN_ROOT}/scripts/checks/` (antes passava qualquer `scripts/checks/*.ps1`, inclusive do projeto). Sem o item 1, o dev não escreveria evidência à mão em `verify/` (item 5).
- **Item 2.** A negação de `cmd /c` diz "rode o comando direto, sem cmd /c".
- **Item 3.** `$env:TEMP`/`$env:TMP` em variável ou no destino se resolve (criar pasta no scratchpad passa); **executar arquivo do scratchpad (`node` etc.) continua negado** — contornaria a G8 e a G9. No run (`sprint run`, `fix plan`, `fix run`) o Arquiteto valida lendo o código e escreve "não validado — o dev confirma no passo <n>"; scratchpad executável e `operator` ficam só no sprint fora do run (`architect/README.md`, `fix-run.md`).
- **Item 4 (sem exceção na matriz).** `fix-run.md` §Promoção: o Arquiteto registra `**Critério que caiu:**` no mini-plano; dev e QA, no próprio relatório, e a sessão copia a linha para o mini-plano (sem invocar o Arquiteto só para isso); a sessão muda o estado e devolve ao PO, que grava `## Destino` na ficha (a linha que o C4 confere) **na invocação que a promoção já dispara**. A ficha continua só do PO.
- **Item 6.** `quality-assurance/templates/verdict.md` (trilha fix): o formato que o C4 lê (R33/3) fica explícito — `> comando` em linha própria, saída em bloco nas linhas seguintes, `exit <n>` na linha do rótulo. O C4 **não foi flexibilizado**.
- **Item 7.** `kanban.ps1 -Block B-<nnn> -Init` cria a pasta, o `consumption.md` e o `kanban.md` do bloco no passo 2 do `fix plan`; o hook G16 (`subagent-stop.ps1`) os cria na primeira rodada se faltarem (rede).
- **Item 8.** `fix-plan.md` ganha `**Mutações:**` por F-ID no formato do `verify.ps1`; o `-Mode mutation` lê todos os blocos e, sem `**Arquivos tocados:**`, usa `- produção:`/`- teste:` como escopo; o dev o roda depois do `full` do bloco.
- **Itens 9 e 10 — um quadro só.** `kanban.html` e `kanban-html.ps1` **saem do plugin**. O `kanban.ps1` regrava, ao fim de cada rodada (G16) e a cada transição (`mark.ps1`, `close.ps1`), o `## Kanban` e a nova `## Rodadas` do `sprints/<n>/kanban.md` — por tarefa e fase (Plano · Construção · Verificação · Outros), por papel e modelo, e rodada a rodada, **custo = tokens e tempo** — e o `fixes/B-<nnn>/kanban.md` **inteiro** (F-IDs nas colunas do sprint; promovida e devolvida como nota no Registro). `fix-run.md` §Fechamento roda `kanban.ps1 -Block` uma vez depois do `## Fechamento`. Documentos: `templates/kanban.md` (seção Rodadas e variante do bloco), `artifact-ownership.md` §1 (bloco), `project-context.md`, `how-to.md`, `rituals/team-init.md` sem o `kanban.html`.
- **Roteiro mais curto.** `fix-run.md` §Run: 7 443 → 6 383 B (arquivo: 21 771 → 21 451 B), com as regras novas dentro.

#### Por quê

Cada negação custou uma invocação extra ou a sessão fazendo o trabalho do papel (o dev sem `verify`, o PO copiando uma linha, o QA reescrevendo um veredito); o quadro em dois formatos repetia a informação e o gasto da rodada só aparecia no `consumption.md`. As correções saem de roteiro, modelo e script — nada de papel novo nem instância a mais.

#### Quem passa a ser cobrado de forma diferente

- **Dev:** roda o `verify` com o comando completo e sem decoração; reporta a promoção no relatório.
- **Arquiteto:** no run não executa nada — lê e marca "não validado"; escreve `**Mutações:**` e a promoção no mini-plano.
- **QA:** escreve `Antes`/`Depois` no formato que o C4 lê. **PO:** grava `## Destino` na invocação da promoção. **SM/sessão:** `-Init` no `fix plan`, `kanban.ps1 -Block` no fechamento, e copia para o mini-plano a promoção que o dev ou o QA reportou.

#### Conflitos com o processo vigente

Nenhum. A G14 ficou **mais estreita** num ponto (só scripts do plugin) e mais larga noutro (trecho composto). A matriz de propriedade não mudou de dono; o `kanban.md` do bloco é do SM, escrito por script. O `kanban.html` da v3.51 (acima) é revertido por esta entrada.

#### Como saberemos que funcionou

No próximo `fix run`: zero negações G14 ao dev em `verify.ps1` e ao Arquiteto por executar arquivo do scratchpad; `verify mutation` com ok em cada F-ID não promovida; nenhuma F-ID reprovada pelo C4 R33/3 por formato; `consumption.md` e `kanban.md` do bloco existindo desde o `fix plan`; nenhum `Edit`/`Write` negado pela G8 na ficha.

#### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Grep "kanban\.html\|kanban-html"` em `RAIZ/`, fora de `CHANGELOG.md`, `plano-plugin-p-plus.md`, v3.51 arquivada e testes que afirmam a ausência | zero fora de `process-changelog.md` (v3.51 e este adendo, histórico), `kanban.ps1:1` e dos testes que afirmam a ausência (`run-check-tests.ps1`); `note.md` limpo | ✅ |
| Extração/remoção | `Length` de `fix-run.md` e do §Run, antes (HEAD) × depois | 21 771 → 21 451 B; §Run 7 443 → 6 383 B | ✅ |
| Entrega | `release.ps1` (C3) | R18 ok (3.51.2 nos três); R17 ok (bloco v3.51 com 13 658 B ≤ 17 920, 5 papéis, 3 entradas); ps1-5.1 ok; ownership ok (62 regras); órfãos ok (47 modelos) | ✅ |

#### Pendente do stakeholder

Reiniciar a sessão (comportamento de agente e guarda mudam). Versão, `CHANGELOG.md` e `note.md` da sessão.

---

## v3.50 — Mudança de layout se prova em render real: navegador headless, 3 fontes × telas, mutação que quebra a medição; e as paradas do `run` fecham no texto (SM + Arquiteto + Dev + QA) — 16/10/2026

**Instrução** (stakeholder, `/review note`, item 2, decisão "Render real" de 16/10/2026; item 4 movido da v3.49): Task que muda layout ou estilo visível exige, no plano, caixas medidas em navegador headless, 3 tamanhos de fonte × as telas relevantes; prova só por estrutura não basta; a mutação tem de quebrar a medição. **Causa medida:** layout (Ionic) provado por CSSOM/seletor passou no plano, no QA e na mutação e quebrou no aparelho (~15,5 M tokens de conserto no piloto).
**Classificação:** formato de documento (plano, veredito, evidência, relatório de entrega) · standard (`implementation-principles.md`) · comportamento de agente (QA decide "interface" e executa a medição). **Sem regra nova** (34): reforça R23 e R26. A R17 abriu esta versão, e não um addendum da v3.49, porque o bloco v3.49 estava na barreira (15 344 de 15 360 B); o item 4 foi **movido** para cá, texto intacto.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/architect/templates/implementation-plan.md` | §3, §6, §9, regra 21, trilha leve | Linha do navegador headless medido; tabela **Render real** (teste × tela × 3 fontes × caixas × "deve falhar se…"); linha fixa de 🔺 GAP (headless ausente); regra 21; leve **nunca** com interface |
| `roles/architect/templates/fix-plan.md` · `roles/architect/README.md` | regra 15 · regra 21 e indicador | Correção de layout: o teste de regressão é de render; sem headless no `developer/context.md` é C7 ✘ e promoção |
| `standards/implementation-principles.md` | §5.1, §6, §7 | Nível **Render**; "mudança de layout se prova em render real"; **V22** (navegador/driver, versão, comando); linha 23 do quadro (Task volta ao dev) |
| `roles/developer/templates/delivery-report.md` | regras | Saída do render em trecho **e** ponteiro; render pulado ou trocado por estrutura é 🔺 GAP |
| `roles/quality-assurance/README.md` · `templates/verdict.md` · `evidence.md` · `scenario.md` | frente 1, `/qa`, trilha leve; tabela **Render real**; cenário | O QA decide se há interface, **executa ou reexecuta** o comando de V22, confere 3 fontes × telas e a mutação sobre a medição; sem render real é ❌ ou 🔺 GAP, nunca ✅; cenário não prova layout; Task "leve" com interface = achado de processo à Planning |
| `roles/scrum-master/process/fix-run.md` · `deliverables/sdd/03-architecture.md` | §Plan passo 4 · Ficha | Ponteiro à regra 15 do `fix-plan.md`; a Ficha passa a V1–V22 |

### Por quê
Estrutura (regra presente, seletor que casa, snapshot) não prova geometria: o navegador pode aplicar a regra e a caixa quebrar mesmo assim. Sem a medição no plano, o QA não tinha o que reexecutar e a mutação sobre uma regra de estilo "matava" sem tocar a caixa; o defeito só aparecia no aparelho do stakeholder, depois de três portões. A leve fica de fora porque a prova exige o navegador medido na §3, que ela não tem.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Arquiteto | Task com interface sem tabela **Render real**, headless medido na §3 e mutação sobre a medição não sai do plano; layout provado por estrutura é achado de processo contra ele |
| Dev | Entrega a saída do teste de render; trocar a medição por teste de estrutura não é decisão dele (🔺 GAP) |
| QA | Em Task com interface, executa a medição e reprova ou abre GAP sem ela; "há interface?" é julgamento dele, por stack |
| SM | Task "leve" com interface devolve-se à trilha plena na Planning |

### Conflitos com o processo vigente
Nenhum (R23 e R26 reforçadas). Trilha leve do Arquiteto ("nunca com interface") e do QA ("se chegou como leve, a render é exigida e vira achado") dizem a mesma coisa pelos dois lados.

### Como saberemos que funcionou
Zero defeito de layout achado pelo stakeholder no aparelho depois do ✅ do QA em Task com interface; todo veredito de Task com interface traz a tabela **Render real** preenchida (conferível em `evidence/<T-ID>.md`).

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| substituição de padrão | `Select-String -List "Render real\|render real\|regra 21\|V22"` em `roles/architect`, `roles/developer`, `roles/quality-assurance`, `standards/implementation-principles.md` | 9 arquivos (os 9 da tabela acima), cada ocorrência lida no contexto | ✅ |
| substituição de padrão | `Select-String "render real \(v3\.49\)"` em `implementation-plan.md` · `Grep "V1–V21"` fora dos changelogs | 0 · 0 (regra 21 marcada v3.50, que o Arquiteto escreveu como v3.49; Ficha de `03-architecture.md` passa a V1–V22) | ✅ (2 resíduos consertados) |
| arquivamento | bloco v3.49 e v3.47 do HEAD × working tree (`git show HEAD:` contra o arquivo, `-ceq`); `git diff HEAD -U0` do changelog | v3.49 igual ao HEAD (o addendum saiu dele; hunks só no índice, no bloco v3.50 e na saída da v3.47); v3.48 igual; v3.47 no arquivo igual ao HEAD; addendum movido sem uma linha diferente | ✅ |
| extração/remoção | `powershell -NoProfile -File scripts/checks/release.ps1` | R17 ok (bloco v3.50 ≤ 15 360 B, 4 papéis, 3 entradas vivas), ps1-5.1, ownership e órfãos ok; R18 falha só por `CHANGELOG.md` ainda na v3.49.0 (a sessão escreve a entrada) | ✅ (R18 esperado) |

### Pendente do stakeholder
**(d) `scripts/checks/plan.ps1`: resultado novo `render`** (Arquiteto; texto em [`proposals-pending.md`](proposals-pending.md) §Item 2); as três propostas do addendum abaixo seguem pendentes. **Achado do QA:** a trilha `fix` não tem tabela **Render real** no veredito, embora a regra 15 do `fix-plan.md` exija o teste de render.

### Addendum — as paradas do `run`: o texto fecha, o instrumento fica proposto (16/10/2026)
**Instrução** (`/review note`, item 4). **Causa medida:** 4 paradas fora da lista fechada (~24,5 h) e ~122 h de máquina suspensa com `.active-run` (71 h sem retomar). **Sem regra nova** (regra mecânica só com guarda).
- `sprint-run.md` §Ordem da fila e §Como o SM verifica: não-paradas listadas; formulário de bloqueio só com a Task 🔴, degrau 1 aberto e fila esgotada; retomada da fila ao reabrir com `.active-run`. R25(c): ponteiro.
- **Achado:** nenhuma regra sobre atualizar o plugin no meio do sprint (`team-update.md` só cobre migração de pastas). Sem regra criada.
- **Indicador:** zero parada fora da lista no próximo `run` real (`waits` > 1 h com Task ⬜ elegível).
- **Evidência (R19):** `release.ps1` ok; `Select-String` de "duas condições" em `sprint-run.md` → 0 (corrigido para "três").
- **Pendente do stakeholder:** (a) hook `Stop` G20, (b) `session-start.ps1` com retomada, (c) `how-to.md` energia — texto e especificação em [`proposals-pending.md`](proposals-pending.md).

---

## v3.49 — Custo medido nos transcripts: retorno curto à sessão com o relatório do dev em arquivo, Arquiteto novo quando o cache venceu, toque de cache da sessão, gravação por etapa e dev por F-ID no `fix` (SM + Arquiteto + Dev + QA) — 16/10/2026

**Instrução** (stakeholder): "Pode seguir", sobre a classificação dos itens de `note.md` a aplicar antes do benchmark (antigos 1, 2, 11, 13 e 15), com as decisões do formulário de 16/10/2026: retomada → **"Arquiteto novo"**; relatório → **"Retorno curto + arquivo"**. **Condução:** os agentes do time não estavam carregados na sessão que aplicou (plugin instalado em outro diretório de configuração). Por isso a sessão conduziu os cinco passos de `review-contract.md`, respeitando o alcance de cada papel, e aplicou `agents/`, `commands/`, `README.md`, `rituals/`, `hooks/ownership.json` e `scripts/` só pela decisão do stakeholder.
**Causas medidas** nos transcripts do primeiro sprint do piloto (04–13/10, plugin 3.46.0; 758 M tokens, ~US$ 282 em preço de API):
- **A sessão principal** é ~40 % do custo, com 403 mil tokens por chamada; ~37 % do crescimento dela são retornos de agente (estimado).
- **As quebras de cache** custaram ~US$ 96 (34 %), quase todas por expiração. US$ 38 vieram da sessão esperando agente por mais de 1 h, e US$ 22 de 16 retomadas do Arquiteto (Opus, 288 mil tokens) depois de o cache de 5 min vencer.
- **Trabalho perdido em interrupção:** o Arquiteto ficou ~2 h sem gravar o plano, e o QA 5 h 33 min sem gravar a evidência.

**Classificação:**
- fluxo: `sprint-run.md` passos 3–6, §Disparo e §Retomada (nova); `fix-run.md` passos 2–3 e §Bloco;
- regra: a R27 ganha a exceção do Arquiteto, e a R28 ganha o retorno à sessão;
- propriedade: `delivery/` no sprint e `delivery.md` no bloco, dono dev; `architect/breakdown/`;
- formato: o relatório de entrega passa a ser arquivo;
- comportamento de agente.

**Sem regra nova** (34).
**Papéis movidos (R17):** 4 — SM, Arquiteto, Dev, QA → barreira de 15 360 B.

### O que mudou
| Documento | Mudança |
|---|---|
| `working-rules.md` R27 · R28 | R27: o Arquiteto parado há mais de 5 min é aberto em instância nova, que lê o disco. R28: **retorno à sessão** no `run`, em até 15 linhas (estado · arquivo · próximo · execução delegada); o conteúdo fica no artefato e passa pelo caminho; fora do `run`, vale o artefato inteiro |
| `sprint-run.md` | passo 3: relatório em `sprints/<n>/delivery/<T-ID>.md`; passo 4: GAP ao Arquiteto pelo caminho (o mesmo se parou há menos de 5 min, senão um novo); §Retomada; §Disparo: retorno curto e **toque de cache** (`CronCreate` `17,47 * * * *` junto com o `.active-run`, fora do benchmark, em avaliação); Como o SM verifica |
| `fix-run.md` | dev **uma instância por F-ID**, com o `.active-task` da F-ID; relatório em `fixes/B-<nnn>/delivery.md`; GAP a Arquiteto novo; N + 2 invocações por bloco |
| README do Arquiteto · `workflow-sprint.md` Planning 4 | plano gravado seção a seção; quebra em Tasks em `architect/breakdown/S<n>.md` a cada História; `/arc question` em instância nova lê só o plano, o GAP e o código citado |
| README do QA | evidência aberta no passo 1 e gravada frente a frente; retorno curto |
| `delivery-report.md` · `gap.md` · README do dev | onde fica o relatório; seções acrescentadas no fim; o GAP no mesmo arquivo; na calibração, o relatório continua na resposta |
| `artifact-ownership.md` §1 · §1e · `hooks/ownership.json` · `deliverables/team-project/README.md` | linhas novas para os relatórios de entrega e o `delivery.md` do bloco (dono dev; escritores dev e Arquiteto executor); `architect/breakdown/`; `scripts/metrics/` junto de `hooks/`; cinco donos na pasta do sprint |
| Pela decisão do stakeholder | `agents/*` (retorno curto; o dev grava o relatório; o QA lê o arquivo; o Arquiteto em instância nova) · `commands/dev.md` · `README.md` (tipos de documento) · `team-update.md` 7j · `scripts/metrics/` (novo) · 5 casos novos da G8 · `note.md` renumerado |

### Por quê
O registro do time media o volume dos subagentes. Medido em US$ e com a sessão incluída, o custo está na sessão (40 %) e no Arquiteto (38 %); o dev em Haiku é ~5 %. Dois mecanismos explicam a maior parte:
- **O que volta inteiro para a sessão é relido em cada chamada seguinte dela.** Os papéis já gravavam o artefato (plano, evidência); faltava o relatório do dev, que só existia na resposta. Com ele em arquivo, a sessão passa caminhos.
- **O cache que vence durante a espera é regravado inteiro.** Para o Arquiteto, as duas formas de manter o cache vivo foram medidas e descartadas. O cache de 1 h para subagentes (`CLAUDE_CODE_SUBAGENT_PROMPT_CACHE_TTL`, documentado no Claude Code), simulado no mesmo sprint, sairia US$ 5,6 **mais caro**: toda gravação passa a 2×, e as retomadas caras vieram depois de mais de 1 h. O toque, por sua vez, não alcança subagente. Na sessão, o toque compensa: as esperas de 1 a 4 h custaram US$ 27,8 regravando, contra ~US$ 5 com um toque a cada 30 min.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Dev | grava o relatório de entrega (e o GAP) em arquivo e devolve o retorno curto; no fix, uma instância por F-ID |
| Arquiteto | grava o plano e a quebra por etapa; numa instância nova, lê só o plano, o GAP e o código citado |
| QA | lê o relatório do arquivo; grava a evidência frente a frente; retorno curto |
| Sessão / SM | passa caminhos, não conteúdo; decide entre a mesma instância e uma nova pelo tempo parado; cria e apaga o toque junto com o `.active-run` |

### Conflitos com o processo vigente
- **R27 e o passo 4 do `sprint-run.md`** mandavam sempre retomar o mesmo agente por `SendMessage`. Levado ao stakeholder (formulário de 16/10/2026): só a retomada do Arquiteto muda, decidida pelo tempo parado.
- **O README** classificava o relatório de entrega como "saída". Reclassificado como vivo, pela mesma decisão.

### Como saberemos que funcionou
No próximo sprint real, medido com `scripts/metrics/transcript-metrics.js` contra o sprint 1 do piloto, **mecanismo por mecanismo**:
- retornos de agente em até 15 % do crescimento da sessão (`growth --session`; eram ~37 %);
- regravação do Arquiteto depois de devolver em até US$ 5 (`breaks`; eram US$ 22, em 16 retomadas), sem subir o número de GAPs por plano;
- regravação da sessão por pausa de mais de 1 h com agente rodando em até US$ 10 (eram US$ 38), e nenhum toque em que a sessão trabalhou;
- nenhuma interrupção que descarte plano ou veredito parcial.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Select-String` em todo `*.md` fora dos changelogs: `uma F-ID por vez` · `quatro donos diferentes` · `três subpastas de outros donos` · a linha "Saída" antiga do README | zero ocorrências | ✅ |
| Leitura no contexto | `delivery/` e `delivery.md` (27 ocorrências em 16 arquivos) e `§Retomada` (8 em 6), lidos um a um | caminho, dono e seção coerentes em cada ocorrência; a pasta do sprint passa a ter cinco donos e quatro subpastas de outros donos | ✅ |
| Arquivamento de entrada | o bloco v3.46 que saiu do vivo × o que entrou no arquivo (`.Contains`) | idêntico; `git diff --stat`: −44 no vivo, +45 no arquivo (o separador) | ✅ |
| Guardas | `run-guard-tests.ps1` | 166 casos · 0 falharam (5 novos da G8: dev em `delivery/` e em `delivery.md` do bloco liberados; QA em `delivery/` e dev em `plan.md` do bloco negados; Arquiteto em `breakdown/` liberado) | ✅ |
| Conferências | `run-check-tests.ps1` | 91 casos · 0 falharam | ✅ |
| Medição | `transcript-metrics.js cost · breaks · session · waits · growth` sobre o piloto | reproduz os números da análise (US$ 282,3; quebras US$ 95,7; sessão com 697 chamadas e 403 mil por chamada; plano com 18 % do crescimento) | ✅ |

**Não exercitado:** um `sprint run` real com retorno curto, instância nova do Arquiteto e o toque (o `CronCreate` disparando durante a espera da notificação). O ensaio do benchmark roda em primeiro plano, onde o toque não dispara.

### Pendente do stakeholder
Propostas com especificação, sem texto aplicado:
- **G19 (nova):** `PreToolUse · SendMessage` na sessão. Nega o `SendMessage` a uma instância de `team:architect` cuja última rodada no `usage.jsonl` terminou há mais de 5 min, com a rota "instância nova — `sprint-run.md` §Retomada". É o instrumento da exceção da R27.
- **G16:** gravar o tamanho da resposta final (linhas e bytes) no `usage.jsonl`. É o instrumento do retorno curto (R28).
- Os itens de scripts e hooks da fila entraram nos addenda abaixo; ficam em `note.md` os 5 itens de desenho e medição.

Depois de mesclar: atualizar o plugin no piloto e no benchmark, `/team update` (7j), reiniciar a sessão.

### Addendum — o registro de consumo que fecha, atualizado pelo hook, com o modelo servido (16/10/2026)
**Instrução** (stakeholder): "Vamos seguir na opção 1": itens 1, 6 e 10 da fila, e a investigação do item 9. **Causa:** no piloto, os Totais diziam 100 invocações contra 137 linhas no Registro, e o fechamento os corrigiu à mão. Havia uma linha de `operator` sem chamador, o SM aparecia com 0 processado (só tinha a notificação), e "haiku" juntava Haiku 4.5 e 5.5, com preço por token ~10× diferente. A sessão rodou `consumption.ps1` 33 vezes e editou o `consumption.md` à mão 20 vezes, a ~400 mil tokens por chamada.
**Classificação:** instrumento (`consumption.ps1`, G16) · formato (`templates/consumption.md`, `plugin-report.md`, `retrospective.md`). **Sem regra nova.**

| Documento | Mudança |
|---|---|
| `scripts/checks/consumption.ps1` | modelo servido com versão (`haiku 4.5`); Totais com uma linha por papel e modelo, **Instâncias** e **Rodadas** em colunas separadas, e `não medido — só notificação` no grupo sem medida; `operator` sem filho na linha do pai ganha o chamador pela rodada de outro papel, na mesma Task, que contém o início dele (`chamado por <papel> (pelo horário)`) |
| `hooks/subagent-stop.ps1` (G16) | roda o `consumption.ps1` no destino ao fim de cada rodada, no mesmo processo e com a saída fora do harness; uma falha vira linha `G16 · consumo` |
| `templates/consumption.md` · `plugin-report.md` · `retrospective.md` · `sprint-run.md` §Disparo · `how-to.md` · `COVERAGE.md` · `team-update.md` 7j | a sessão só roda o script antes de uma conferência; colunas e modelo novos; corrigida uma linha de regra colada à anterior no modelo do consumo |
| `scripts/metrics/transcript-metrics.js` | descarta evento repetido (mesmo `uuid`): a "parada de 68 h" do piloto era uma linha regravada antes de uma compactação; `waits` cai de ~206 h para ~137 h, e custo e quebras não mudam |
| `note.md` | saem os itens de consumo; o item das paradas é reescrito com a investigação: ~24,5 h fora do contrato, ~122 h de máquina suspensa com agentes rodando, ~6,8 h de decisão legítima do stakeholder |

**Verificação (R19):** `run-check-tests.ps1` → 93 · 0 (2 novos: Totais com instâncias × rodadas e o modelo com versão; chamador pelo horário); `run-guard-tests.ps1` → 167 · 0 (1 novo: a G16 grava a linha medida no `consumption.md` do sprint aberto); `release.ps1` ok. **Não exercitado:** a G16 rodando o script num sprint real, e duas rodadas terminando no mesmo instante (as duas reescrevem a partir do `usage.jsonl`, e a última vence com os dados completos).

### Addendum — as escritas mecânicas da sessão em script (16/10/2026)
**Instrução** (stakeholder): "Pode fazer o 3 que são scripts mecânicos". **Causa medida:** no piloto, a sessão gastou 18 chamadas em quadro e burndown, 50 em `.active-*` e 33 em `consumption.ps1`, a ~400 mil tokens cada. Um `.active-task` gravado fora do formato derrubou a G9. E a sessão, ~40 % do custo, não entrava no registro do time.
**Classificação:** instrumento (`mark.ps1` e `dispatch.ps1` novos, `consumption.ps1 -Session`, G16) · fluxo (`sprint-run.md` passos 3, 7, 8, §Marcador e §Modelo por papel; `fix-run.md` passo 2). **Sem regra nova.**

| Documento | Mudança |
|---|---|
| `scripts/checks/mark.ps1` (novo) | `-Task -To plan\|build\|qa\|blocked\|todo`: troca o marcador no quadro, acrescenta a linha da Série (composição recontada, estimativa inalterada) e a do Registro (no burndown, ou no quadro anterior à v3.44.1). Calcula tudo antes de gravar. Recusa o ✅, que é do `close.ps1 -Apply` |
| `scripts/checks/dispatch.ps1` (novo) | grava o `.active-task` em JSON (e o `.active-executor` no perfil executor), marca pelo `mark.ps1` e imprime o papel efetivo, o `model` do `models.json` e o `run_in_background` (falso no benchmark com `foreground`); `-Clear` apaga os dois marcadores |
| `consumption.ps1 -Session` · G16 | a G16 grava o `session_transcript` em cada linha; com `-Session` (no `close` e na retrospectiva, nunca no hook), o script mede a sessão desde a primeira rodada do destino, deduplicado por `message.id` e `uuid`, e a escreve como linha `sessão` medida, que entra nos Totais. Sem `-Session`, a linha já medida fica |
| `sprint-run.md` · `fix-run.md` · `commands/dev.md` · `artifact-ownership.md` · `templates/consumption.md` · `COVERAGE.md` · `README.md` · `team-update.md` 7j | os passos usam os scripts; a sessão medida no registro |

**Verificação (R19):** `run-check-tests.ps1` → 105 · 0 (12 novos: `mark` em quadro, Série e Registro, a composição recontada, o marcador repetido e o ✅ recusados; `dispatch` com o JSON, o marcador, o modelo do `models.json`, o primeiro plano no benchmark, o executor, o `-Clear` e o dev sem plano; `-Session` com o `uuid` repetido descartado e a linha mantida sem `-Session`); `run-guard-tests.ps1` → 167 · 0; `release.ps1` ok. **Medido:** o `-Session` sobre um transcript real de sessão do piloto (9,4 MB, 418 chamadas) leva 7 s no PowerShell 5.1 e dá 204,6 M processados, coerente com `scripts/metrics`. **Não exercitado:** os três scripts num sprint real.

---
## v3.48 — O que o primeiro sprint do piloto mostrou: relatório do `operator` gravado pelo hook, guardas sem falha aberta nem falso negado, C1 que fecha o que é legítimo (SM + Arquiteto + Dev + QA) — 14/10/2026

**Instrução** (stakeholder): "Pode aplicar", sobre `avaliacao-first-result.md` — grupos A (fechamento) e B (guardas). Base: `first-result/plugin-report.md` (relatório do SM do piloto, plugin 3.46.0 instalado), `first-result/guards.log` (04 a 13/10/2026, 4 821 linhas) e o `guards.json` do projeto; os comandos negados foram **reexecutados contra o hook da v3.47.1** antes da correção. **Causas medidas:** 9 edições do dev sem G6/G8/G9 (`.active-task` não JSON derrubava o hook — falha aberta); 6 falsos negados na G8/G9 (`>` dentro de texto lido como destino); ≥ 19 na G14 (caminho entre aspas virava `""`, conferência com `2>&1`, `Get-Process`, `npm --prefix`, `[Math]::`); C1 com R26/R28 `falhou` em toda Task com `operator` (o harness recusa relatório gravado por subagente), sem lugar para a decisão do stakeholder na R4, lendo só o bloco mais novo da evidência (R7) e com o `-Apply` saindo com exit 2 no quadro anterior à v3.44.1.
**Classificação:** instrumento (G9, G11, G14, G15, G16, `Get-WriteTargets`, C1, `plan.ps1`) · formato de documento (Sprint Backlog: coluna "Decisão do stakeholder"; plano: regra 16) · comportamento de agente (`operator`: relatório em texto, pasta do job citada). **Sem regra nova** (34): R28 muda quem grava o `report`; R4 ganha o registro da exceção decidida.
**Papéis movidos (R17):** 4 — SM, Arquiteto, Dev (via `operator`/guardas), QA.

### O que mudou
| Documento | Mudança |
|---|---|
| `hooks/pre-tool.ps1` | G9 nega com `.active-task` ilegível; `Get-WriteTargets` mascara texto entre aspas e resolve variável atribuída a literal no mesmo comando; G14 restaura o texto entre aspas para ler o destino, aceita conferência com `2>&1` ou `Out-String` no fim, `Get-Process`, `npm --prefix`, método estático de leitura, confere destino de `*>`, mensagens próprias para `Start-Sleep` e `robocopy`; G11 só no segmento `<n>`/`pre-sprint`/`B-nnn` |
| `hooks/subagent-stop.ps1` (G16) | rodada do `operator` grava a última resposta como `report.md` (ou `report-<agente>-r<rodada>.md`) na pasta do job citada; campo `report` no `usage.jsonl` |
| `hooks/notification.ps1` · `hooks/common.ps1` | G15 ignora o `AskUserQuestion`; `guards.log` com alvo numa linha |
| `scripts/checks/close.ps1` (C1) | R28 conta todo `report*.md` das pastas citadas; R7/R12/R4/R30 leem a última rodada **com** veredito; R4 aceita "Decisão do stakeholder" datada; `-Apply` grava o Registro no `sprint-backlog.md` quando o burndown não o tem |
| `scripts/checks/plan.ps1` | linha `dono`: arquivo de outro papel (matriz) ou de gate na lista reprova o plano |
| `agents/operator.md` · R28 (`working-rules.md`) · `templates/consumption.md` | o relatório é a resposta; o hook grava; a resposta cita a pasta do job |
| `templates/sprint-backlog.md` · `implementation-plan.md` regra 16 · `sprint-run.md` passo 3 · `team-update.md` 7i · `COVERAGE.md` | coluna nova; arquivo de outro papel fora da lista; `.active-task` é JSON; migração do Registro e do `testRoot`; cobertura v3.48 |

### Por quê
A proposta das guardas pedia dois sprints sem linha `erro` e com até um falso positivo por guarda; o piloto reprovou as duas, e a G12 não pode entrar enquanto o C1 diverge do fechamento legítimo. O caso mais grave não aparecia no relatório do SM: a falha aberta é silenciosa por desenho (D5) e só o `guards.log` a mostra. A regra que fica: dado ruim do projeto decide (nega com a rota); só defeito do hook falha aberto. O `report` do `operator` passa ao hook porque a recusa é do harness — contorná-la pelo shell burlaria a recusa; gravar a resposta depois que ela existe não.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| `operator` | não grava `report.md`; devolve o relatório em texto, citando a pasta do job |
| Arquiteto | `**Arquivos tocados:**` só com arquivo do executor (o `plan.ps1` reprova o resto) |
| SM / sessão | `.active-task` em JSON; entrada fora da Planning com "o que saiu" **ou** "Decisão do stakeholder" datada |
| QA | revisão/nota acima da rodada não esconde mais o veredito |

### Verificação (R19)
`run-guard-tests.ps1` → **161** casos · 0 falharam (21 novos); `run-check-tests.ps1` → **89** · 0 (8 novos). Replay do `guards.log` do piloto contra o hook novo: os falsos negados reproduzíveis passam; o que segue negado são comandos que o log truncou em 120 caracteres (aspas sem fechar), `Start-Sleep` (com a rota nova), `robocopy`, script `.ps1` do scratchpad e `run_in_background` — negações corretas. **Não exercitado:** um `sprint run` real; se o `SubagentStop` traz a resposta final do `operator` no transcript antes do hook rodar (a suíte usa transcript montado).

### Pendente do stakeholder
Grupo C da avaliação (retomada por `SendMessage` com contexto grande, Totais do consumo por instância, onde gravar a quebra em Tasks, prova de UI com render real) vai pelo `/review` — registrado como sintoma em `note.md`, itens 1 a 5. A contagem dos 2 sprints do indicador da fase 2 e da condição da G12 recomeça com esta versão instalada no piloto.

### Addendum v3.48.1 — `verify.testItem`: o teste focado em runner que recebe classe (14/10/2026)
**Instrução** (stakeholder): "atualize o necessário para iniciarmos o teste de benchmark". **Causa:** os três projetos-padrão do benchmark são Android/Gradle; o `verify.ps1` troca `{tests}` pelos **caminhos** dos arquivos de teste, e o `--tests` do Gradle espera **classe** — o `focused`, a linha de base e toda mutação dariam "No tests found" (`inconclusivo`), e o C1 não fecharia nenhuma Task com `**Mutações:**`.
**Classificação:** instrumento (`verify.ps1`) · formato (`guards.json` → `verify.testItem`). **Sem regra nova.**

| Documento | Mudança |
|---|---|
| `scripts/checks/verify.ps1` | `testItem`: molde por teste com `{path}` (padrão) e `{class}` (`src/<conjunto>/java\|kotlin\|scala\|groovy/…` → nome qualificado; fora disso, o nome do arquivo) |
| `deliverables/team-project/guards.json` · `team-update.md` 7h | chave opcional documentada, com o exemplo do Gradle |

**Verificação (R19):** `run-check-tests.ps1` → 91 · 0 (2 novos: Gradle com `testRoot` + `--tests {class}`; `{path}::{class}` fora do padrão `src/`); `run-guard-tests.ps1` → 161 · 0. **Não exercitado:** um Gradle real — o ensaio do P é o primeiro.

---

## v3.47 — Modelo por papel (G17), perfil Arquiteto executor, modo benchmark (G18) e ritual "modo projeto": o plugin pronto para o experimento sem intervenção (SM + Arquiteto + QA + Dev) — 10/10/2026

**Instrução** (stakeholder): "já habilite esse chaveamento configurável pelo `models.json` sendo possível para todas as rules" (M1, generalizada a todos os papéis) e, depois, "pode executar [M2, M3 e M4] sobre a branch 3.47.0 como um novo commit" — sobre `proposta-benchmark-projeto.md` (§9, §13). **Causa:** o modelo de cada papel estava fixo no `model:` de `agents/<papel>.md` e em duas exceções do processo; o experimento de benchmark em modo projeto exige três coisas que o plugin não tinha — variar o papel que implementa (P2), responder os formulários sem o stakeholder e tratar a navegação do protótipo como simulada — e um roteiro para o conjunto.
**Classificação:** instrumento (G17 e G18 no `pre-tool.ps1`, `models.ps1`, C2) · formato (`models.json`, `.active-executor`, `guards.json` → `bench`) · fluxo (`sprint-run.md` §Modelo por papel, §Modo benchmark, passos 3, 4 e 8) · comportamento de agente (`/arc execute`) · ritual (`benchmark.md` §7). **Sem regra nova** (34).
**Papéis movidos (R17):** 4 — SM, Arquiteto, QA, Dev → barreira de 15 360 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `.team-project/models.json` (novo, opcional, **do stakeholder**) | — | chave = papel ou apelido do comando; valor `opus` `sonnet` `haiku` `fable`; `""` = não configurado; **chave ligada vence o agente e as exceções** (trilha leve, 3ª instância); `executor` liga o perfil Arquiteto executor |
| `hooks/pre-tool.ps1` · `common.ps1` | **G17** | nega o disparo pela ferramenta `Agent` cujo modelo efetivo difere do `models.json`; sessão e `operator` disparado por papel; arquivo ilegível ou valor inválido → ignorado |
| `hooks/pre-tool.ps1` | **perfil executor (M2)** | `models.json` → `executor: architect` **e** `.active-executor`: a **G8** libera o código ao Arquiteto, a **G9** o limita aos arquivos do plano (rota "corrija o plano"), a **G6** veta teste ignorado; marcador sem perfil é ignorado |
| `hooks/pre-tool.ps1` | **G18 (M3)** | `guards.json` → `bench`: o `AskUserQuestion` é **negado com a resposta do dossiê** (`answers`: regex pergunta → regex rótulo; sem regra, a recomendada; nunca "Pedir mais contexto"), `questions.log` por braço, e `foreground` nega `Agent` em segundo plano |
| `scripts/checks/project.ps1` (C2) | R15 | "navegação simulada (benchmark)" aceita **só com `bench` ligado**; fora dele, falha |
| `scripts/checks/models.ps1` (novo) | `-Role` · `-Check` · tabela | modelo configurado, validação e efetivo dos 7 papéis, com o estado do perfil executor |
| `agents/architect.md` · `roles/architect/README.md` | `/arc execute <ID>` | o Arquiteto implementa o próprio plano: contrato do dev, plano errado se corrige (linha em `**Plano corrigido durante a execução:**`), mudança funcional continua subindo, sem planejar a Task seguinte |
| `sprint-run.md` | §Modelo por papel · §Modo benchmark · passos 3, 4, 8 · pré-condição 1 | despacho por `models.json`; perfil executor no passo 3; apagar `.active-executor` na saída da Task; "navegação simulada" vale com `bench` |
| `rituals/benchmark.md` §7 · `templates/benchmark.md` | modo projeto | projeto-padrão, braços P · N · N-forte, escopo de 1 sprint + `fix`, oráculo oculto, rubrica de documentação, sonda de manutenibilidade, regra datada, laço de melhoria, modelo do `result.md` |
| `artifact-ownership.md` §1 · `ownership.json` · manifesto · `how-to.md` · `COVERAGE.md` | linhas novas | `models.json` (stakeholder); `.active-executor` com `.active-run`/`.active-spike`; G17, G18 e o perfil executor |

**Verificação (R19):** `run-guard-tests.ps1` → 132 casos · 0 falharam (47 novos desde a v3.46: G17, perfil executor, G18); `run-check-tests.ps1` → 74 casos · 0 falharam (22 novos: `models.ps1`, C2). **Não exercitado:** um `sprint run` real com qualquer das três configurações sob `claude -p`; se o harness lê a negação do `AskUserQuestion` como resposta — o ensaio do P0 é o primeiro teste real.

### Addendum v3.47.1 — prova de falha que só conta com o teste rodando, mutação em fatias, G14 sem falso negado (12/10/2026)
**Instrução** (stakeholder): "Sim faça" — itens 1 a 3 da avaliação de `relatorio-processo-sprint-1-parte-2.md` (projeto-piloto, 07 a 12/10). **Causa:** `verify.ps1` contava como mutação pega **todo** exit ≠ 0 — mutante que não compila, `Executed 0 of 0`, navegador desconectado (T-012 fechada com prova inválida e reaberta); a mutação inteira (~25 min) numa chamada estourava o vigia de 600 s; a G14 cortava `(Get-Content f).Count` nos parênteses e negava o `.Count` como comando — a forma que o próprio card do `operator` manda usar —, e a mensagem não dizia qual trecho do comando composto falhou (🔺 GAP indevido).
**Classificação:** instrumento (`verify.ps1`, `plan.ps1`, G14) · formato (`guards.json` → `verify.testRoot`, `inconclusive`, `caught`) · comportamento de agente (dev, QA: exit 3 e `inconclusivo`). **Sem regra nova.**

| Documento | Mudança |
|---|---|
| `scripts/checks/verify.ps1` | **linha de base** por teste (sem mutação: passa e executa teste) · `inconclusivo` com compilação quebrada, zero teste ou runner caído (padrões embutidos + `inconclusive`; `caught` opcional) · trecho vazio não estoura · **`-MaxMinutes`** (padrão 8) → exit 3, a chamada seguinte na mesma árvore continua · `-Tests`/`-Only` em lista por vírgula (`powershell -File`) · `testRoot` |
| `scripts/checks/plan.ps1` | trecho de mutação vazio (crase dupla) reprova |
| `hooks/pre-tool.ps1` (G14) | propriedade entre parênteses liberada, método negado · `git branch` só de listagem · `--version` · a negação cita o trecho recusado |
| `agents/developer.md` · `agents/quality-assurance.md` · `sprint-run.md` passo 3 · modelo do plano (regra 18) · `team-update.md` 7h · modelo do `guards.json` · `COVERAGE.md` | exit 3 = rodar de novo; `inconclusivo` não é pega; mutante tem de compilar; chaves opcionais |

**Verificação (R19):** `run-check-tests.ps1` → 81 casos · 0 falharam (7 novos); `run-guard-tests.ps1` → 140 · 0 (8 novos). **Fora deste addendum:** o `report.md` do `operator` — o harness recusa a subagente gravar relatório ("Subagents should return findings as text, not write report files", testado em 12/10), e contornar pelo shell seria burlar a recusa; o contrato da R28 muda em entrega própria.

---

## v3.46 — Plano em contrato conferido antes do dev, prova de falha por mutação, trilha leve por Task, Arquiteto um passo à frente e fechamento pela sessão (SM + Arquiteto + Dev + QA) — 06/10/2026

**Instrução** (stakeholder): "pode aplicar", sobre `proposta-custo-run.md` com as decisões D2, D3, D5, D6 e D7 (formulário de 06/10/2026, todas pela recomendação). Terceiro e último pacote da §4 da proposta (M2, resto da M3, M5 `close -Apply`, M6, M7), sobre a v3.45.1. **Causas medidas no piloto (v3.42):** 5 de 8 Tasks com defeito no código literal do plano (Opus escrevendo código sem compilar, 20 a 70 mil tokens e 10 a 30 min por ciclo de 🔺 GAP); a prova de falha sem lugar (6 negações da G9 a arquivo temporário, prova rodada pelo dev e de novo pelo QA); Task de harness com o pacote inteiro (~530 mil tokens); o SM chamado só para edição mecânica (213 mil tokens em 8 fechamentos); plano fora do caminho crítico proibido pela série total, embora a R1 o permita.
**Classificação:** formato de documento (plano, Sprint Backlog) · instrumento (`plan.ps1` novo, `verify.ps1 -Mode mutation`, C1 `R7-mutação`, `close.ps1 -Apply`) · fluxo (`sprint-run.md` 1, 3, 7, §Disparo; Planning passo 5) · comportamento de agente (Arquiteto lê o índice de `standards/` e a seção do modo). **Sem regra nova** (34): reforça R7, R8, R23, R1, R24.
**Papéis movidos (R17):** 4 — SM, Arquiteto, Dev, QA → barreira de 15 360 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `implementation-plan.md` | regras 7, 17–20 · §6 · cabeçalho · Variante leve (nova) | **plano é contrato**: escolha que não muda comportamento, contrato, camada ou standard é do dev; trecho literal até 15 linhas ou `**Validado em:**`; teste não vai escrito no plano; `**Mutações:**` por teste (`- M<k> · teste … · produção · trecho → mutante`) ou `sem prova:`; `plan.ps1` antes do dev; `**Planejado durante:**`; `**Trilha:**` e a variante leve |
| `scripts/checks/plan.ps1` (novo) | — | lista legível com teste · protegidos · blocos (≤ 8, Pronto com exit 0) · trecho ≤ 15 linhas ou validado · mutações dentro da lista · critério mecânico da leve; exit 1 = o plano volta ao Arquiteto |
| `verify.ps1` | `-Mode mutation -Plan [-Only]` | sobre a árvore do último `full`: troca o trecho (uma ocorrência, arquivo do plano), roda o teste focado, espera exit ≠ 0, restaura byte a byte (BOM preservado; backup restaurado na próxima execução se o processo morrer); árvore tem de voltar igual; amostragem do QA mantém as outras do registro |
| `close.ps1` (C1) | `R7-mutação` · `-Apply` | toda mutação do plano pega, na árvore do `full` (bloqueante com `verify`); `-Apply`: sem falha bloqueante, marca ✅, grava Registro e Série (estimativa baixada, composição recontada), roda o `-Post` e imprime a entrada de status pré-preenchida |
| `agents/architect.md` · README do Arquiteto | leitura · passo 4 | `standards/README.md` e só as seções da Task (não os ~135 KB a cada invocação); a seção do modo, não o README inteiro; plano em contrato e `plan.ps1` antes de responder |
| `sprint-run.md` | 1 · 3 · 7 · §Disparo · Como o SM verifica | leve em Sonnet; `plan.ps1` antes do dev (reprovado volta ao mesmo Arquiteto); `-Mode mutation` no fim; **a sessão fecha com `close.ps1 -Apply`**, o Agent `scrum-master` só com julgamento; Arquiteto planeja a Task independente seguinte durante a construção |
| `agents/developer.md` · `agents/quality-assurance.md` · README do QA | prova de falha · trilha leve | o dev roda a mutação e não cria arquivo temporário; o QA julga se a mutação representa a regra e reexecuta uma por amostragem; Task leve: frentes 1, 2 (objeto 1), 4 e cenários |
| `templates/sprint-backlog.md` · `workflow-sprint.md` Planning 5 · `working-rules.md` R23 · índice das regras | Trilha | coluna `Trilha` (`plena`/`leve`) com o critério mecânico; quadro anterior sem a coluna = plena |
| README do SM · `COVERAGE.md` · `how-to.md` | — | o `close` da sessão; a escrita temporária da mutação fora da G9 e os limites dela |
| Sessão (stakeholder) | `scripts/*` e testes · `agents/*` · `plugin.json` · `README.md` · `CHANGELOG.md` | aplicados pela sessão, a pedido |

### Por quê
O texto mais caro do sprint — o plano em Opus — era o que menos se validava, porque a regra 7 pedia o código inteiro e a G8 (certa) proíbe o Arquiteto de compilar no projeto. Contrato com mutação desloca o "como" para quem tem o compilador e mantém o controle: a Conferência do passo, o `verify` e a mutação dizem se o resultado está certo, sem o Arquiteto escrever o corpo. A prova de falha passa a ser dado do plano, executada uma vez por script e amostrada pelo QA. A trilha leve aplica a R23 à Task: menos escopo verificado, a mesma evidência. O `close -Apply` tira um agente do caminho de cada fechamento — a escrita é a mesma que a sessão já faz a cada transição (§Marcador).

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Arquiteto | escreve contrato e mutações; trecho longo só validado; passa no `plan.ps1`; lê o índice dos standards; adianta o plano da Task independente |
| Dev | escreve o corpo; roda `-Mode mutation` no fim; não cria arquivo para provar falha |
| QA | julga a mutação e reexecuta uma; frentes reduzidas na leve |
| SM / sessão | `plan.ps1` antes do dev; `close.ps1 -Apply`; trilha decidida na Planning |

### Verificação (R19)
| Item | Comando | Resultado | |
|---|---|---|---|
| Conferências | `run-check-tests.ps1` | 52 casos · 0 falharam (11 novos: mutação sem execução não fecha; mutação pega com árvore restaurada; `R7-mutação` ok; mutação decorativa com `-Only` reprova e mantém a amostra anterior; `-Apply` grava quadro, Registro, Série, `-Post` ok e entrada de status; `-Apply` de novo = 2; `-Apply` com R12 pendente não toca o quadro; plano em contrato ok; plano com código longo, 9 arquivos sem bloco, sem teste, sem mutação e sem protegidos reprova; leve com 6 arquivos volta à plena) | ✅ |
| Guardas | `run-guard-tests.ps1` | 85 casos · 0 falharam | ✅ |
| Release | `release.ps1` | exit 0 — R18 v3.46.0 · R17 bloco v3.46 ≤ 15 360 (v3.43 arquivada) · ps1-5.1 16 · ownership 53 · órfãos 45 | ✅ |

**Não exercitado:** um `sprint run` real com plano em contrato, mutação e `-Apply`; mutação em arquivo com CRLF misto ou codificação que não seja UTF-8 (o script lê e grava UTF-8, preservando o BOM).

### Pendente do stakeholder
Atualizar o plugin, `/team update` (7g, 7h) e reiniciar. **Medir** com o consumo da v3.45 os indicadores da §5 da proposta nos dois sprints seguintes (tokens por Task, suítes por Task, ciclos de GAP por defeito de plano). Remover `proposta-custo-run.md` depois do aceite desta entrada.

---

## v3.45 — Consumo medido no transcript (G16), R28 por Task e plano em blocos de até 8 arquivos com uma instância de dev por bloco (SM + Arquiteto + Dev + QA + UX) — 06/10/2026

**Instrução** (stakeholder): "Avalie profundamente pois realmente a execução está onerosa e demorada; gere a proposta de correção", sobre o relatório de processo do primeiro `sprint run` de um projeto-piloto (v3.42, 04–06/10/2026: 8 de 19 Tasks, 4,99 M tokens registrados, ~620 mil por Task fechada, ~34 h corridas). Proposta em `proposta-custo-run.md`, decisões D1–D7 em formulário (todas pela recomendação), "pode aplicar". **Esta entrega é o primeiro pacote da §4** (M0, M5, blocos da M3/M4); `verify.ps1` (M1) vem na v3.45.1 e o resto na v3.46.
**Classificação:** instrumento (G16 novo, `consumption.ps1` novo, C1 R28) · formato de documento (consumo, Execução delegada, plano, relatório do dev) · fluxo (`sprint-run.md` passo 3). **Sem regra nova** (34): reforça R28, R7, R1.
**Papéis movidos (R17):** 5 — SM, Arquiteto, Dev, QA, UX → barreira de 17 920 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `hooks/subagent-stop.ps1` (novo) · `hooks.json` · `session-start.ps1` | `SubagentStop` · **G16** | uma linha por rodada de subagente em `.team-project/usage.jsonl`, somada no transcript dele (dedup por `message.id`): processado, contexto 1ª/pico/final, modelo servido, duração, Task do prompt, filhos (`agentId`), destino; retomada = rodada nova com o delta; nunca bloqueia |
| `scripts/checks/consumption.ps1` (novo) | — | reescreve as linhas medidas (`medido:` na Nota) e os Totais de cada `consumption.md` aberto; mantém as linhas à mão; categoria mecânica (retomada, QA depois de QA, Arquiteto/dev depois de QA, Arquiteto depois do dev = `retrabalho`); `triagem;` em F-ID fora do bloco; sprint/bloco fechado recusado |
| `templates/consumption.md` | cabeçalho · §O que mede · Registro · Totais · §Como gravar · §Regras | Tokens = **processado**; a Nota traz o número da notificação; uma linha por **rodada**; modelo **servido**; a sessão só roda o script e grava a linha de sessão; Totais com "Σ notificação" (linhas antigas somam só ali) |
| `scripts/checks/close.ps1` (C1) | R28 | conta **por Task**: `report*.md` de `operator/<n>/<T-ID>…/` + os citados na §11 do plano e na evidência × linhas `operator` daquela Task |
| `agents/{developer,quality-assurance,architect,operator}.md` · `commands/qa.md` · `delivery-report.md` · `verdict.md` · `evidence.md` · `implementation-plan.md` §11 · `spike-checkpoint.md` · protótipos do UX · `skills.md` de Dev, QA, Arquiteto e UX | Execução delegada | vira **índice dos jobs** (job + Task); ninguém copia token nem duração; job da Task em `operator/<n>/<T-ID>[-<slug>]/`; o `operator` diz quando o `report` não foi gravado |
| `implementation-plan.md` regra 2 · §4 | blocos | acima de 8 arquivos, `### Bloco <k>` com `**Arquivos do bloco:**`, `**Depende de:**`, `**Pronto do bloco:**` |
| `sprint-run.md` passo 3 · §Disparo · Como o SM verifica · `agents/developer.md` item 9 · `delivery-report.md` | blocos · consumo | uma instância de dev por bloco; duas sem o Pronto no mesmo bloco → a terceira com `model: "sonnet"`; o dev para quando o Pronto não bate; a sessão roda o `consumption.ps1` |
| `working-rules.md` R28 · índice · `workflow-sprint.md` · `workflow-processo.md` · README do SM · `artifact-ownership.md` §1 (linha nova `usage.jsonl`) · `ownership.json` | — | alinhados |
| Sessão (stakeholder) | `hooks/*` · `COVERAGE.md` · testes · `team-update.md` 7g · `how-to.md` · `plugin.json` · `README.md` · `CHANGELOG.md` | aplicados pela sessão, a pedido |

### Por quê
O registro de consumo copiava o número da notificação, e esse número — medido em dois transcripts desta máquina — é o **contexto da última chamada**, não o processado (49 004 × 273 190; 53 245 × 322 194). O sprint do piloto custou de 5 a 6 vezes os 4,99 M anotados, quase tudo leitura de cache; e a transcrição à mão teve seis correções. Sem medida certa, nenhuma das mudanças seguintes da proposta se avalia. O R28 contava o sprint inteiro: uma divergência reprovava todo fechamento seguinte (7 de 8 no piloto). Blocos de até ~8 arquivos acabaram com as paradas do dev por contexto esgotado no próprio piloto (T-009, T-010); a regra não existia.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão que orquestra | roda `consumption.ps1`; não transcreve número; uma instância de dev por bloco; escalona a terceira para Sonnet |
| Arquiteto | divide em blocos acima de 8 arquivos, com o Pronto de cada um; §11 é índice |
| Dev | executa um bloco; para quando o Pronto não bate; ID da Task no pedido ao `operator` |
| QA · UX | Execução delegada como índice |
| SM | confere consumo medido e R28 por Task |

### Verificação (R19)
| Item | Comando | Resultado | |
|---|---|---|---|
| Guardas | `run-guard-tests.ps1` | 84 casos · 0 falharam (3 novos: rodada com dedup por `message.id`, Task do prompt e filho; parada sem chamada nova não grava; retomada = rodada 2 com o delta e o modelo servido) | ✅ |
| Conferências | `run-check-tests.ps1` | 33 casos · 0 falharam (novos: R28 por Task com outra Task divergente; Task sem `operator`; `consumption.ps1` mantém manual e sessão, não duplica, liga o `operator` ao chamador, recusa sprint fechado; C1 lendo as linhas medidas) | ✅ |
| Release | `release.ps1` | R18 ok v3.45.0 · R17 ok (bloco v3.45 ≤ 17 920; v3.42 arquivada) · ps1-5.1 ok (14) · ownership ok (52) · órfãos ok (45) · exit 0 | ✅ |
| Hook real | `subagent-stop.ps1` num transcript desta máquina (`agent-a537fd715c6f98b7e`) | 9 chamadas, 322 194 processados, contexto final 52 082 (notificação: 53 245), 1,35 s; segunda parada sem chamada nova não grava | ✅ |

**Não exercitado:** o `SubagentStop` disparado pelo harness num `sprint run` (campo do caminho do transcript não documentado — o hook deriva; a sonda grava os campos recebidos); `operator` aninhado ligado ao chamador num run real.

### Pendente do stakeholder
Atualizar o plugin, `/team update` (passo 7g) e **reiniciar a sessão**; no primeiro run, `"probe": true` para ver os campos do `SubagentStop`. `proposta-custo-run.md` fica até a v3.46.

### Addendum — 06/10/2026 (v3.45.1): verificação uma vez só, amarrada à árvore
**Instrução** (stakeholder): a mesma ("pode aplicar"), segundo pacote da §4 da proposta (M1, decisão D1). **Causa medida no piloto:** a mesma suíte (~2 min) e a mesma prova de falha (4 a 8 min) rodavam duas ou três vezes por Task — dev pelo `operator`, QA pelo `operator` de novo, a sessão com `--include` —, porque nenhuma evidência estava amarrada ao código: o "nunca aceite alegação" do QA chocava com o "não reexecuta para conferir" da R28. **Classificação:** instrumento (`verify.ps1` novo, `Get-WorkTree`, C1 `R7-verify`) · fluxo (dev, QA, sessão). **Sem regra nova:** R7 e R28 ganham a frase que resolve o choque.

| Documento | Mudança |
|---|---|
| `scripts/checks/verify.ps1` (novo) · `lib.ps1` | `-Mode focused` (`{tests}`) · `full` (build, lint, suíte, cobertura) · `check` (só compara); comandos de `guards.json` → `verify`; código de saída real (`-EncodedCommand`, cmdlet que falha = 1); log por comando e `result.json` em `.team-project/verify/<n>/<ID>/`, com a **impressão digital da árvore** — tree do git num índice temporário, novo não rastreado incluído, `.team-project/` fora — antes e depois |
| `close.ps1` (C1) | `R7-verify` bloqueante quando `verify` está configurado: `full` presente, todo exit 0, árvore igual à do disco |
| `working-rules.md` R7 · R28 | saída do `verify.ps1` para a árvore do disco é saída real; não se reexecuta — nem QA, nem sessão; `operator` fica para o que o `verify` não cobre |
| `agents/developer.md` 6 · `delivery-report.md` | `focused` durante o bloco, `full` uma vez no fim, linhas coladas |
| `agents/quality-assurance.md` · README do QA (frente 4, `/qa <ID>` 3) · `verdict.md` | começa por `-Mode check`; igual e verde → cita, não reexecuta; diferente → `full` dele, uma vez; o tempo vai para "o teste pega a regressão" |
| `sprint-run.md` 3 · 5 · 7 · `fix-run.md` · `implementation-plan.md` §7 e Pronto · `how-to.md` | a sessão não reexecuta verificação de papel; prompt do dev com o `verify`; C1 lê o `result.json` |
| `guards.json` (modelo) · `team-update.md` 7h (novo) · `team-init.md` 4a · `ownership.json` · `artifact-ownership.md` §1 (linha nova) | chave `verify`; preenchida a partir do `developer/context.md` num formulário; `.team-project/verify/` sem escritor de papel |

**Verificação (R19):** `run-check-tests.ps1` → 41 casos · 0 falharam (8 novos: `focused` sem `-Tests` = 2; `full` verde grava `result.json`; C1 `R7-verify` ok com a árvore igual; `check` igual = 0; arquivo novo não rastreado → `check` diferente e C1 não fecha; suíte com exit 4 → código real e C1 não fecha) · `run-guard-tests.ps1` → 85 · 0 (G14 libera o `verify.ps1` ao dev) · `release.ps1` → exit 0 (R18 v3.45.1; R17 bloco v3.45 ≤ 17 920; ps1-5.1 15; ownership 53; órfãos 45). **Não exercitado:** `verify.ps1` com a toolchain real de um projeto (npm/dotnet) e suíte acima do timeout da ferramenta (600 s — acima disso, `operator`).

---

## v3.44 — Run sem trava: o Arquiteto decide e não escreve no código (G8 nega), a G14 libera o operacional do run, a G15 registra pedido de permissão, a R27 lê o transcript; o que sobe ao stakeholder (SM + Arquiteto + PO) — 06/10/2026

**Instrução** (stakeholder): "Gere um plano de alteração para corrigir esses problemas", sobre o relato de um projeto-piloto (v3.42, 05–06/10/2026): quatro chamadas a agentes voltaram "interrupted" — uma por pergunta da G8 (Arquiteto escrevendo `relogio.service.spec.ts`, recusada), três paradas de 24 min a 5 h 33 min sem nada no `guards.log`. Mais duas perguntas da G8 aceitas. As quatro escritas do Arquiteto vieram do prompt de GAP da sessão ("valide contra o compilador"). Plano em `proposta-run-sem-travas.md`. **Decisões do stakeholder (06/10/2026):** **D1** — "o Arquiteto pode resolver questões técnicas operacionais mais complexas sem precisar subir para eu decidir… ele orienta e passa para o demandante a resposta" (fecha o P2 da v3.42: G8 nega, sem pergunta); **D2** — registrar o pedido de permissão **e** "no operacional do sprint run e fix os guards… podem permitir o acesso"; **D3** — lista liberada no `init`/`update`: ok; **revista no mesmo dia** ("ela não deveria estar no `.team-project` para o usuário do plugin?"): a lista é só `runCommands` no `guards.json`, aplicada pela G14 — o plugin não escreve em `.claude/settings*.json` (o harness só lê permissão de lá, e fora do run o stakeholder está presente). **Detalhe (mesmo dia):** Arquiteto e PO sobem ao stakeholder só mudança funcional, impacto significativo ou arquitetura fora do SDD que altera significativamente o esperado do sistema.
**Classificação:** instrumento (G8, G14, G15, G13; `notification.ps1` novo) · fluxo (`sprint-run.md`, `fix-run.md`) · propriedade de artefato (`.active-run`, `.active-spike`) · regra (R27: segunda conferência) · comportamento de agente (card do Arquiteto) · roteamento (`workflow.md` §6). **Sem regra nova** (34): reforça R25, R27, R9, R28.
**Papéis movidos (R17):** 3 — SM, Arquiteto e PO → barreira de 12 800 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `hooks/pre-tool.ps1` · `common.ps1` | G8 · G14 (nova) | **G8** nega código-fonte ao Arquiteto salvo com `.active-spike`, com a rota na mensagem (scratchpad · `operator` no sprint · prova do teste com o dev); vale também para escrita pelo `PowerShell`/`Bash` (heurística, `*.log` liberado). Nenhuma guarda pergunta mais (`Ask` removida). **G14** — com `.active-run`, papel do time: `allow` em `Edit`/`Write` no projeto ou no temporário e em comando cujos segmentos estão todos na lista (git sem push, leitura, `Get-WinEvent`, `runCommands`, conferências `scripts/checks`); nega `--no-verify`, `Invoke-Expression`, `Start-Process`, escrita por `[IO.File]`, escrita fora do projeto e — com `runCommands` preenchido — o que está fora da lista |
| `hooks/notification.ps1` (novo) · `hooks.json` | `Notification · permission_prompt` | **G15** grava o pedido de permissão no `guards.log`, com o texto e o run ativo |
| `hooks/session-start.ps1` | G13 | lista G14/G15; avisa `.active-run`/`.active-spike` sobrando |
| `ownership.json` · `artifact-ownership.md` §1 | linha nova | `.active-run` e `.active-spike`: dono SM, escritor a sessão |
| `deliverables/team-project/guards.json` | `runCommands` | chave nova, vazia no modelo |
| `sprint-run.md` | pré-condições · paradas · R27 · passos 2 e 4 · Como o SM verifica | `.active-run` gravado antes do 1º agente e apagado em toda parada; R27 com as duas conferências e "permissão pendente"; escalação só pelo critério novo; prompt de GAP nunca pede escrita/compilação no projeto; deny G8 por prompt é achado contra a orquestração; linha G15 no run vai à retro |
| `fix-run.md` | §Run, paradas | o mesmo contrato; no fix, validação do Arquiteto só no scratchpad |
| `working-rules.md` | R27 | segunda conferência: transcript do subagente (último `tool_use` sem `tool_result`) e linhas G15; classificação "permissão pendente" |
| `roles/architect/README.md` · `skills.md` §11 · `templates/fix-plan.md` regra 6 | `/arc question` 3–4 · §Validar sem escrever no produto (nova) · spike | questão técnica operacional decide e devolve; sobe só o critério novo; validar por scratchpad, `operator` (sprint) ou "não validado"; spike só com `.active-spike`; prova do teste de regressão é do dev |
| `roles/product-owner/README.md` · `workflow.md` §6 | degrau 1 · roteamento | o que sobe ao stakeholder, e só isso; questão técnica operacional → Arquiteto |
| `rituals/team-update.md` 7e · 7f (novo) · `team-init.md` 4a (novo) | — | `runCommands` no `.team-project/guards.json` a partir do `developer/context.md`, só acrescentando, um formulário; o plugin não escreve em `.claude/settings*.json` |
| Sessão (stakeholder) | `agents/architect.md` · `hooks/COVERAGE.md` · `run-guard-tests.ps1` (+19 casos) · `plugin.json` · `README.md` · `CHANGELOG.md` | Aplicados pela sessão, a pedido |

### Por quê
A lista fechada de paradas da v3.43 não cobria duas saídas do contrato que o piloto mediu: a **pergunta da própria guarda** (G8 `ask`) e o **pedido de permissão do harness**, que trava o subagente — em primeiro ou segundo plano — até alguém responder, sem rastro no `guards.log`. A primeira nascia de prompt da orquestração; a segunda virava "interrompido" sem causa, e a sessão chegou a atribuí-la ao stakeholder (R27 já proibia). A documentação do Claude Code (consultada em 06/10/2026) confirma que `permissionDecision: "allow"` num `PreToolUse` pula o pedido também em subagente — por isso a liberação vive na guarda, restrita ao run e ao que as outras guardas já conferiram.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão que orquestra | grava e apaga `.active-run` (e `.active-spike`); prompt de GAP sem escrita no projeto; R27 com as duas conferências; acrescenta prefixo de build/teste/lint a `runCommands` quando falta |
| Arquiteto | decide a questão técnica e devolve; não escreve no código fora de spike declarado; registra como validou |
| PO | sobe ao stakeholder só o critério novo |
| SM | verifica marcadores sobrando, deny G8 por prompt e linhas G15 no run |

### Verificação (R19)
| Item | Comando | Resultado | |
|---|---|---|---|
| Guardas | `powershell -NoProfile -File scripts/checks/tests/run-guard-tests.ps1` | 73 casos · 0 falharam (G8 nega com a rota, libera com `.active-spike` e no scratchpad, nega `Set-Content` em código; G14 libera git/leitura composta/`runCommands`/C1/escrita no escopo e no temporário, deixa ao harness sem run e sem `runCommands`, nega fora da lista, `--no-verify`, destino variável e fora do projeto; G15 grava; G13 avisa marcador) | ✅ |
| Release (R17 · R18) | `powershell -NoProfile -File scripts/checks/release.ps1` | R18 ok: plugin.json = CHANGELOG = README L3 = v3.44.0, processo 3.44/3.43/3.42 com entrega · R17 ok: bloco v3.44 ≤ 12800 (3 papéis), 3 entradas vivas (v3.41 arquivada) · ps1-5.1 ok: 12 scripts · ownership ok: 51 regras · órfãos ok: 45 modelos · exit 0; `run-check-tests.ps1` → 25 · 0 | ✅ |

**Não exercitado:** um `sprint run` e um `fix run` reais com a v3.44. **A confirmar no disparo real:** se o evento `Notification · permission_prompt` dispara para pedido feito dentro de subagente (a documentação não diz); se `allow` da G14 prevalece sobre regra `ask`/`deny` do `settings` (não documentado). Sem a G15, a R27 segue pelo transcript.

### Pendente do stakeholder
Atualizar o plugin, rodar `/team update` (passo 7f) em cada projeto e **reiniciar a sessão**; no primeiro run, `"probe": true` para ver as linhas `G14 allow` e `G15`. Remover `proposta-run-sem-travas.md` depois do aceite desta entrada.

### Addendum — 06/10/2026 (mesma v3.44.0): segundo relato, cinco interrupções
**Instrução** (stakeholder): "Faça uma averiguação profunda sobre essas reclamações e tendo essa certeza pode aplicar". **Relato** (outro usuário): cinco chamadas `Agent` em primeiro plano "interrupted", sem ação dele; não é limite de tempo (uma de 82 min terminou bem); duas coincidem, em até 70 ms, com a entrega de notificação de agente em fila; quase todos os subagentes estavam parados esperando (comando em segundo plano, pergunta de autorização ou nada registrado). **Averiguação:** (1) transcripts desta máquina — em todo "interrupted" de pedido de permissão, logo antes vem o `tool_result` "The user doesn't want to proceed" (pedido fechado sem aprovação); os demais são Esc durante a ferramenta; (2) issue anthropics/claude-code#84346 (fechada sem correção) — vigia de ~600 s sobre requisição de modelo parada sai como "interrupted by user"; (3) documentação — pedido de permissão em subagente **não expira**; notificação **não interrompe** ferramenta em curso (confirmado aqui com comando em primeiro plano); sessão interativa dispara subagente em segundo plano por padrão; (4) **não medido:** se notificação fecha pedido pendente (o modo desta sessão não abre pedido). **Conclusão:** a coincidência com notificação não está provada; o que está provado é que o papel parado esperando — permissão, comando em segundo plano ou modelo — derruba a chamada em primeiro plano e prende a sessão, e os seis `commands/` forçavam esse primeiro plano.

| Documento | Mudança |
|---|---|
| `sprint-run.md` §Disparo (era §Task pesada) · Como o SM verifica · `fix-run.md` | **todo** agente do `run` com `run_in_background: true`; série R1 mantida aguardando a notificação; encerrar o turno à espera não é parada |
| `commands/{arc,dev,qa,po,ux,sm}.md` | `run_in_background: false`, salvo no `sprint run`/`fix run` (`true`) |
| `hooks/pre-tool.ps1` G14 · `COVERAGE.md` · `how-to.md` | nega comando com `run_in_background: true` aos papéis no run, salvo `operator` (R28) |
| `working-rules.md` R27 · `sprint-run.md` | transcript lido pelas três assinaturas: permissão fechada (com a `G15`) · ~600 s de silêncio (vigia) · notificação no mesmo segundo (só registro); sem nenhuma, "causa não identificada" |

**Verificação (R19):** `run-guard-tests.ps1` → 75 casos · 0 falharam (G14 nega comando em segundo plano ao QA, libera ao `operator`) · `release.ps1` → exit 0 (R17: bloco v3.44 ≤ 12800). **Não exercitado:** um run real todo em segundo plano.

### Addendum — 06/10/2026 (v3.44.1): burndown parado até o fim da Task
**Instrução** (stakeholder): item do `note.md` ("o Registro de transições… deveria ficar dentro do `burndown.md`… o burndown parece congelado até o final da tarefa"), aplicado como v3.44.1. **Causa:** a terceira edição do §Marcador (linha na Série) não era conferida — o C1 só lia → ✅ —, a sessão podia gravar o Registro e pular a Série; o `burndown.md` ainda descrevia a granularidade de antes do `run`. **Classificação:** formato de documento · instrumento (C1 R24). **Sem regra nova.**

| Documento | Mudança |
|---|---|
| `templates/burndown.md` · `sprint-backlog.md` | Registro de transições sai do quadro e vive no burndown, ao lado da Série; Evento cita a passagem; texto anterior ao `run` removido |
| R24 · `workflow-sprint.md` §5f · `sprint-run.md` §Marcador · `artifact-ownership.md` §1 · índice | transição = linha no Registro + linha na Série, no mesmo arquivo |
| `close.ps1` · `fix.ps1` · `lib.ps1` | R24 `-Post` exige → 🟦/🟨/🟪 e uma linha da Série por transição; Registro lido do burndown, com recuo ao Sprint Backlog (sprint aberto antes) |

**Verificação (R19):** `run-check-tests.ps1` → 28 casos · 0 falharam (Registro legado lido; Série parada e → 🟨 ausente reprovam o R24). **Não exercitado:** um `sprint run` real gravando no burndown.

### Addendum — 06/10/2026 (v3.44.2): o `guards.log` do primeiro `sprint run`
**Instrução** (stakeholder): "pode corrigir", sobre o `guards.log` do primeiro `sprint run` (v3.42/3.43): 7 linhas `erro` (`IsPathRooted`) e 2 negações da G9 em `Env:`. **Classificação:** instrumento (heurística do `PowerShell` em G5/G8/G9/G14). **Sem regra nova.** `pre-tool.ps1`: alvo com caractere inválido descartado; drive que não é de arquivo fora de G5/G8/G9; G14 libera drive da sessão e nega outro. `COVERAGE.md` alinhado.

**Verificação (R19):** `run-guard-tests.ps1` → 81 casos · 0 falharam; os 6 novos reprovam no código anterior. **Não exercitado:** run real com a v3.44.2. Indicador da fase 2 recomeça aqui (`proposta-guards-fase2.md`).

---

## v3.43 — `sprint run` sem paradas fora do contrato: lista fechada de paradas, rota do gate protegido, negação ao dev vira 🔺 GAP, interrupção pelo stakeholder e marcador acompanhando a Task; addendum: veredito pelo primeiro marcador, desvio aceito no R4, código de saída do `operator` (SM + Arquiteto + QA) — 05/10/2026

**Instrução** (stakeholder): "aplique o proposta-run-interrupcoes.md para termos um teste mais correto" — pré-requisito do benchmark de projeto (simulação sem intervenção). Origem: 4 interrupções e 1 queixa de burndown em `note.md` (sprint 1 de um projeto-piloto). Decisões do formulário de 05/10/2026: **P2 — sessão principal aplica o arquivo protegido** (com o pedido de permissão do harness) · **P5 — sem modo novo:** "já existe uma marcação, ela só precisa refletir onde a tarefa está" (a sessão marca no momento da transição; `board --marca` descartado) · versão única v3.43.0.
**Classificação:** fluxo (`sprint-run.md`, `fix-run.md`) · formato de documento (plano: `**Arquivos protegidos:**`, §12, teste de cada arquivo de produção na lista) · propriedade de artefato (a sessão escreve marcador e transição no `run`) · comportamento de agente (card do dev, `commands/sm.md`, mensagens da G5/G9 — aplicados pela sessão). **Sem regra nova** (34): reforça R22, R24, R25, R27 e R7.
**Papéis movidos (R17):** 3 — SM, Arquiteto e QA (este no addendum) → barreira de 12 800 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `sprint-run.md` | Quem executa · Ordem da fila · passos 1, 3–6, 8 · §Marcador (nova) · Como o SM verifica | **P1** paradas legítimas em lista fechada (fim da fila, bloqueio de R22 sem Task elegível, pré-condição, interrupção); fim de Task não é parada; "sigo?", fronteira de História e resumo no meio da fila proibidos; Task 🔴 não para o `run`. **P2** passo 3: a sessão aplica o diff de `**Arquivos protegidos:**` antes do dev; recusado → 🔴 e a fila segue. **P3** passo 4: deny de G9/G6/G5 ao dev é sempre 🔺 GAP, nunca pergunta ao stakeholder. **P4** interrupção pelo stakeholder: não reexecuta, disco consistente, uma linha, espera. **P5** a sessão marca ⬜→🟦→🟨→🟪 (e 🟪→🟨, →🔴) na hora: marcador, Registro de transições e linha de composição no burndown; o `run` deixa de acionar `board` |
| `fix-run.md` | §Run | Mesmas paradas, deny ao dev = GAP, timeout = não exercitado |
| `working-rules.md` | R24 | A sessão do `run` também grava transição; intermediários exatos no `run`; Task fechada sem → 🟦/🟨/🟪 é achado |
| `artifact-ownership.md` | §1 Sprint Backlog · Burndown | Escritor adicional no `run`: a sessão (marcador e linhas), como no `.active-task` |
| `templates/burndown.md` · `sprint-backlog.md` | cabeçalho · granularidade · custo · Registro de transições | Linha por transição do `run`, com data e hora |
| `roles/architect/templates/implementation-plan.md` | cabeçalho · §12 (nova) · regras 15 e 16 · exemplo | `**Arquivos protegidos:** nenhum \| ver §12`, separado por linha em branco (a G9 não o lê); §12 com o diff exato; teste de cada arquivo de produção na lista, ou `sem teste: <arquivo> — <motivo>` na §6 |
| `roles/scrum-master/README.md` | `sprint run` | SM só no `close` |
| Sessão (stakeholder) | `agents/developer.md` (timeout ≠ limpo; gate protegido é da §12) · `commands/sm.md` (tabela de modos; R27 com ação do stakeholder) · `hooks/pre-tool.ps1` (mensagens G5 e G9 dão a rota) · `hooks/COVERAGE.md` · `run-guard-tests.ps1` (`ExpectErr` + 3 casos) · `plugin.json` · `README.md` · `CHANGELOG.md` | Aplicados pela sessão |

### Por quê
No sprint 1 do piloto o `run` parou quatro vezes sem motivo de contrato: ofereceu parar depois de uma Task fechada, travou num `ci.yml` que nenhum subagente pode editar (sem rota), repassou ao stakeholder a negação da G9 de um `*.spec.ts` esquecido no plano, e não retomou depois de uma interrupção manual. O burndown só via abertura e fechamentos porque o `board` rodava no fim da Task. O benchmark de projeto exige `sprint run` e `fix run` sem intervenção — cada parada fora do contrato seria medida como custo do plugin, não como defeito.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão que orquestra | não para entre Tasks; aplica o diff protegido no passo 3; transforma deny ao dev em GAP; marca cada transição; responde em uma linha à interrupção |
| Arquiteto | lista o teste de cada arquivo de produção; arquivo de gate vai à §12 com diff exato |
| dev | timeout não é resultado; arquivo de gate é da §12 |
| SM | entra só no `close`; verifica paradas, linhas de transição e `.active-task` × 🟨 |

### Verificação (R19)
| Item | Comando | Resultado | |
|---|---|---|---|
| Guardas | `powershell -NoProfile -File scripts/checks/tests/run-guard-tests.ps1` | 54 casos · 0 falharam (G5 cita `sprint-run.md passo 3`; §12 fora do escopo da G9; teste listado liberado) | ✅ |
| Conferências | `powershell -NoProfile -File scripts/checks/tests/run-check-tests.ps1` | 20 casos · 0 falharam (C1 R24 lê a data de `aaaa-mm-dd hh:mm`) | ✅ |
| Release (R17 · R18) | `powershell -NoProfile -File scripts/checks/release.ps1` | R18 ok: plugin.json = CHANGELOG = README L3 = v3.43.0, processo 3.43/3.42/3.41 com entrega · R17 ok: bloco v3.43 ≤ 10240 (2 papéis), 3 entradas vivas (v3.40 arquivada) · ps1-5.1 ok · ownership ok: 50 regras · órfãos ok: 45 modelos · exit 0 | ✅ |

**Não exercitado:** um `sprint run` real com a v3.43 (exige plugin atualizado e sessão reiniciada). **Não mecanizado:** a conferência "teste de cada arquivo de produção na lista" do plano — fica na verificação do SM e na frente 2 do QA até existir conferência de plano por script.

### Pendente do stakeholder
Atualizar o plugin e **reiniciar a sessão**. Remover `proposta-run-interrupcoes.md` depois do aceite desta entrada. Os cinco itens de `note.md` que originaram a P1–P5 saíram da fila; ficaram os três achados de processo do mesmo sprint que esta entrada não trata — tratados no addendum abaixo, no mesmo dia.

### Addendum — 05/10/2026 (`/review note`, entregue na mesma v3.43.0): os três achados de processo do sprint 1 do piloto, e um quarto
**Instrução** (stakeholder): "pode rodar o /review note". Fonte: `scrum-master/context.md` do piloto (achado de processo de 05/10/2026) e o bloqueio 14 do quadro. **Classificação:** instrumento (C1 R7/R4/R28, C4 item 4) · formato de documento (evidência e veredito: `**Desvio aceito:**`; um bloco `##` completo por rodada) · comportamento de agente (card do `operator`) · regra (R4 "SM verifica", R28 nome da pasta). **Sem regra nova** (34).

| # | Sintoma | Causa | Mudança |
|---|---|---|---|
| 1 | O `operator` tabulou "código 0" para provas que reprovam e não gravou `report.md` | o código lido era o do *wrapper* da ferramenta `PowerShell`; nada mandava conferir o relatório em disco | card: `$LASTEXITCODE` capturado na mesma chamada e gravado como `EXIT=<n>` no log; prova que deve reprovar compara o real com o esperado; `Test-Path` do `report` antes de responder |
| 2 | `close.ps1` R7 barrou a T-019 duas vezes: revisão do QA sem `**Veredito:**`, depois "✅ único" com ⚠️/❌ do histórico na linha | o C1 lê só o bloco mais recente e exigia a linha sem nenhum outro marcador | C1 e C4 leem o **primeiro** marcador da linha (`Get-VerdictMark`, `lib.ps1`); `evidence.md`: toda rodada é bloco `##` completo, e o primeiro marcador é o veredito |
| 3 | R4 barrou "Fora do plano" com desvio que o stakeholder decidiu manter (`ci.yml:6-7`) | não havia rótulo para a decisão; qualquer arquivo listado era falha | `**Desvio aceito:** aaaa-mm-dd — quem decidiu — onde está` em `evidence.md` e `verdict.md` (Arquiteto se técnico e incluído no plano; stakeholder por formulário se muda escopo); C1 R4 aceita com data, falha sem ela; não vale na trilha `fix` (lá é promoção) |
| 4 | Job do Arquiteto em `operator/sprint-1/` ficou fora da contagem do C1 (0 reports) | `<sprint>` sem valor definido; o C1 conta `operator/<n>/` | R28 e card: `<sprint>` é o número; C1 R28 aponta `operator/sprint-<n>/` como nome fora do padrão |

**Verificação (R19):** `run-check-tests.ps1` → 25 casos · 0 falharam (novos: ✅ com histórico ok; ⚠ antes do ✅ falha; desvio aceito com data ok; sem data falha + `operator/sprint-1` apontado; C4 ✅ com histórico fecha e ⚠ não) · `run-guard-tests.ps1` → 54 · 0 · `release.ps1` → exit 0. **Não exercitado:** o card do `operator` num job real.

---

## v3.42 — Guardas por papel (fase 2): gate protegido, teste ignorado, `Agent` só ao `operator`, matriz de propriedade, escopo do dev e pasta do job — G5 · G6 · G7 · G8 · G9 · G11 (SM + Arquiteto) — 04/10/2026

**Instrução** (stakeholder): "pode aplicar criando a branch a partir de develop" a `proposta-guards-fase2.md`, depois da sonda de 04/10/2026 num `/sm sprint plan` real. Decisões do formulário de 04/10/2026: **P1 — fase 2 inteira** (a recomendação era G7 + G9 + G6 primeiro) · **P2 — adiada:** a G8 entra com `ask` ao Arquiteto em código-fonte, decisão `ask` × `deny` + pedido registrado depois de 2 sprints de `guards.log` · versão-alvo v3.42.0, levando junto o addendum da v3.41 (previsto como v3.41.1).
**Classificação:** instrumento (G5–G9, G11; C3 `ownership`) · formato de documento (`**Arquivos tocados:**` legível por script; `.active-task`) · propriedade de artefato (linha `.active-task`; `ownership.json` derivado da matriz) · fluxo (`sprint run` passos 3, 4, 8; `fix run` passo 2 e fechamento; `/dev`) · comportamento de agente (cards, `hooks/`, `scripts/`, `commands/dev.md`, guias: aplicados pela sessão). **Sem regra nova** (34): as guardas reforçam R4, R7, R8, R28 e a matriz — critério de entrada de regra mecânica (`review-contract.md`).
**Papéis movidos (R17):** 2 — SM e Arquiteto → barreira de 10 240 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `artifact-ownership.md` | §1 | Linha nova **Escopo ativo do dev** (`.active-task`: dono SM, escritor a sessão); linha `hooks/` cita G5–G9/G11 e declara `hooks/ownership.json` **derivado** desta matriz (mudou a matriz, muda o JSON no mesmo ciclo — R12) |
| `sprint-run.md` · `fix-run.md` | passos 3, 4, 8 · passo 2 e §Fechamento · "Como o SM verifica" | A sessão grava `.active-task` antes de disparar o dev e o apaga quando a Task/bloco sai dele; GAP que acrescenta arquivo entra na lista do plano; deny seguido de contorno é achado |
| `working-rules.md` · `working-rules-index.md` | R4 · R7 · R8 · R28 · legenda | "Instrumento" ganha G9 (R4, R8), G5/G6 (R7), G7/G11 (R28); G8 = a matriz |
| `deliverables/team-project/` | `README.md` · `guards.json` | Chaves `protectedPaths`, `sourceRoots`, `testSkipPatterns`; linha `.active-task` (não semeada) |
| `roles/architect/templates/` | `implementation-plan.md` (regra 15, exemplo) · `fix-plan.md` | `**Arquivos tocados:**` = lista fechada, um caminho por linha entre crases; `- produção:`/`- teste:` também lidos pela G9 |
| Sessão (stakeholder) | `hooks/` (`pre-tool.ps1`, `common.ps1`, `session-start.ps1`, `hooks.json` + `Agent`, `ownership.json`, `COVERAGE.md`) · `release.ps1` (C3 `ownership`) · suítes · `agents/` (dev, arquiteto, QA, UX, operator) · `commands/dev.md` · `team-update.md` (7e) · `how-to.md` · `README.md` · `plugin.json` · `CHANGELOG.md` | Aplicados pela sessão |

### Por quê
A sonda resolveu a dúvida que travava a fase 2: dentro do subagente o hook recebe `agent_type` = `team:<papel>`; na sessão principal, nada. Com isso o "papel X não faz Y" dos cards passa a valer mesmo quando o modelo esquece — inclusive o dev em Haiku, que é quem mais improvisa escopo. O filtro casa o sufixo (`(^|:)developer$`), como a G4 já fazia com o `operator`.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão / SM | grava e apaga `.active-task`; lê os deny no `guards.log` na retrospectiva |
| Arquiteto | lista de arquivos do plano legível e completa (produção e teste); GAP que acrescenta arquivo entra nela; código-fonte só com o "sim" do stakeholder |
| dev | barrado fora do plano, em gate e em teste ignorado — o caminho é 🔺 GAP |
| Stakeholder | responde a pergunta da G8 quando o Arquiteto vai escrever código; ajusta `protectedPaths`/`sourceRoots` do projeto |

### Conflitos com o processo vigente
- **R25** (sem pergunta ao stakeholder durante o `run`): o `ask` da G8 é uma pergunta. Só dispara se o Arquiteto escrever código — fora do papel dele no `run` —, e a P2 o revisa com dados. Registrado, não resolvido.
- **Matriz × JSON:** duas fontes possíveis. Resolvido: a matriz é a fonte, o JSON cita linha e dono, o C3 reprova a divergência.

### Como saberemos que funcionou
Em 2 sprints: zero arquivo fora do plano no diff de Task fechada (R4) e de Correção fechada (C4 item 5); zero teste ignorado introduzido pelo dev; `guards.log` sem linha `erro`; falso positivo ≤ 1 por guarda; contagem dos `ask` da G8 para decidir a P2.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Sonda (entrada) | linhas `probe` do `guards.log` de um projeto, `/sm sprint plan` de 04/10/2026 | `agent_type=team:product-owner` · `team:architect` · `team:user-experience` · `team:quality-assurance` · `team:scrum-master`; sessão `agent_type=(ausente)`; `script_ms` 144–393 | ✅ |
| Teste | `run-guard-tests.ps1` | `51 casos · 0 falharam` (30 novos: G5–G9, G11, G8 no repositório-fonte, projeto sem o time) | ✅ |
| Teste | `run-check-tests.ps1` | `20 casos · 0 falharam` (1 novo: `ownership.json` com dono divergente → exit 1) | ✅ |
| Arquivamento | `Contains` ordinal do bloco `## v3.39` no arquivo, depois de sair do vivo | True (7 506 B); índice com a linha `v3.39`; 3 entradas vivas (v3.42, v3.41, v3.40) | ✅ |
| Carga fixa (caracteres, `git show HEAD:` → arquivo) | cards | `developer` 3 896 → 3 960 · `architect` 5 316 → 5 278 · `quality-assurance` 6 534 → 6 437 · `user-experience` 5 469 → 5 474 · `operator` 5 941 → 5 990 · `commands/dev.md` 2 083 → 2 313 | medida |
| Release (R17 · R18 · ownership) | `powershell -NoProfile -File scripts/checks/release.ps1` (depois de gravar a v3.42) | R18 ok: plugin.json = CHANGELOG = README L3 = v3.42.0; processo 3.42, 3.41, 3.40 com entrega · R17 ok: bloco v3.42 ≤ barreira 10240 (2 papéis); 3 entradas vivas · ps1-5.1 ok: 11 scripts com BOM · ownership ok: 50 regras batem com linha e dono de §1, 7 com nota · órfãos ok: 45 modelos · exit 0 | ✅ |
**Não exercitado:** disparo real de cada guarda numa sessão com o plugin atualizado (só os testes, que entregam ao despachante o JSON do harness); `team:developer` e `team:operator` literais (deduzidos); o `ask` da G8 dentro de subagente no harness real.

### Pendente do stakeholder
Atualizar o plugin e **reiniciar a sessão**; `/team update` (passo 7e) em cada projeto; ligar a sonda no primeiro `sprint run` para confirmar `team:developer`/`team:operator`. Remover `proposta-guards-fase2.md` depois do aceite desta entrada (a fase 3, G12, segue registrada em `hooks/COVERAGE.md`).

---

---

## v3.41 — R34: contato remoto por Remote Control — identidade do projeto, pendência em disco, fim do `sprint run` em formulário de autorização da Review e protótipo publicável como artifact (SM + UX) — 03/10/2026

**Instrução** (stakeholder, `/review`): "finalizamos os testes do `proposta-remote.md`, podemos rodar o review e aplicá-lo". Decisões D1–D6 da proposta (Remote Control; ① e ③ respondíveis no celular com a navegação **declarada**; Identificador remoto; fim do `run` em formulário; artifact privado pela conta do celular; conta por projeto) e as do formulário de 03/10/2026: **G3 estendida** (prefixo + pendência em §7) · pendência = **item numerado em §7**, sem rótulo "Aguarda stakeholder" · **fim do `fix run` sem formulário** (R33 intacta) · ficha do ① na opção A · protótipo num `index.html` único (ratificado).
**Classificação:** regra nova (R34; R15, R22 e R25 emendadas, R27 por remissão; saldo +1) · fluxo (fim do `sprint run`, portões ①–④, `/team remote`) · formato de documento (campos remotos em §1, item numerado em §7, linhas do ③, ficha do ①) · instrumento (G3, C2 linha R34) · comportamento de agente (`commands/`, `hooks/`, `scripts/`, `rituals/`, `how-to.md`: aplicados pela sessão).
**Papéis movidos (R17):** 2 — SM e UX → barreira de 10 240 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` · `working-rules-index.md` | R34 · R15 · R22 · R25 · R27 · tabelas | **R34 nova** ("SM verifica" = G3 + C2 parcial, julgamento declarado). R15: navegação é do stakeholder e "aprovar" declara; 7 regras do artifact. R22: decisão de portão com navegação declarada, ④ com resumo do dossiê, pendência gravada antes. R25: três formulários admitidos na janela; fim do `run` abre o 2º ponto fixo. Índice R1–R34; contagem 33 → 34 em `README.md`, `agents/scrum-master.md`, `roles/scrum-master/README.md` |
| `sprint-run.md` · `fix-run.md` | Ao fim da fila · §Plan · §Fechamento | Formulário de autorização da Review (4 opções; "iniciar depois" fica em §7); ajustes do `fix plan` com prefixo e pendência por pergunta; fim do `fix run` declarado **sem** formulário |
| `workflow-sdd.md` · `workflow-sprint.md` · `workflow.md` | ① ② · passo 10 e Review · §8 | Prefixo, pendência, canal e declaração de navegação; ④ com resumo do dossiê |
| `templates/` (SM) | `project-context` · `sprint-backlog` · `sprint-review` | §1 com `Identificador remoto`, `Conta remota`, `Verificação remota`; linhas `Canal da decisão` e `Protótipo (URL · rótulo)` no ③; texto de uso do §7 **fora** do bloco copiado (o C2 lê o README por padrões) |
| `deliverables/team-project/README.md` | manifesto | §1 remoto = estrutura + conteúdo local (o `update` cria vazio) |
| UX (`roles/user-experience/`, `deliverables/prototype/README.md`) | protótipo | `index.html` único e autocontido, "Publicável como artifact" com rótulo de versão, ficha do ① com `canal: … · declarada [· artifact: …]`, ficha do ③ com Canal e Artifact, A1–A6 |
| Sessão (stakeholder) | `hooks/pre-tool.ps1` (G3) · `project.ps1` (C2 R34) · `rituals/team-remote.md` (novo) · `team-update.md` · `commands/` · `how-to.md` · `plugin.json` | Aplicados pela sessão |

### Por quê
O stakeholder conduz vários projetos e só responde na frente do terminal: a sessão para e, quando ele volta, não há sinal de qual projeto espera o quê. Pelo celular o risco é responder no projeto errado, ler formulário expirado como recusa e perder a pergunta quando a sessão cai. R34 põe a identidade na mensagem, a pendência em disco antes da pergunta e a limitação medida (sem *push* no Android) dentro do desenho. A navegação passa a ser responsabilidade declarada porque o protótipo não abre no celular sem artifact.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| SM / sessão | prefixo e pendência em §7 antes de todo formulário; formulário de fim do `run`; registro do ③ com canal e URL · rótulo |
| UX | entrega o HTML único publicável (a sessão publica); registra canal na ficha |
| Stakeholder | aprovar ① e ③ declara a navegação; abrir App → Code para ver o que espera |

### Conflitos com o processo vigente
- **R15 · R22 · R25(a)** exigiam navegar "fora do formulário e antes dele"; D2 move a navegação para responsabilidade declarada. **Resolvido pelo stakeholder (D2, D5)**; as três regras foram reescritas.
- **R25** "nenhuma mensagem entre pacote e Review": emendada (bloqueio, ajustes do `fix plan`, autorização da Review). **R22 L189**: registro ≠ resolução mantido, com a exceção de ordem de R34. **R33**: intacta. **R21, R27, R31, R3, R5**: sem conflito (carga fixa medida abaixo).

### Como saberemos que funcionou
Nos 2 sprints seguintes, por projeto remoto: **100%** das decisões de portão e bloqueio com prefixo e pendência anterior · **zero** decisão no projeto errado · ① e ③ com canal registrado em 100% · mediana formulário → decisão **menor** que a dos 2 sprints anteriores; sem queda, a Retrospective decide se mantém.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `Select-String '^### R\d+\.'` em `working-rules.md` · `'^\| R\d+ '` no índice · `'^\| R\d+ \|'` no resumo | 34 · 34 · 34 (antes: 33) | ✅ |
| Substituição de padrão | `Select-String '33 regras\|R1–R33\|R30-R33\|R1-R33'` em `*.md/.ps1/.json` fora dos changelogs e propostas | 0; novas (`README.md:189`, `agents/scrum-master.md:34`, `roles/scrum-master/README.md:185`, índice) lidas: "34 regras", "R30-R34", "R1–R34" (4 linhas) | ✅ |
| Substituição de padrão | `Select-String 'fora do formulário e antes\|acontece fora do formulário'` em `*.md` | 0; as reescritas (R22, R25(a), `workflow.md`, `workflow-sdd.md`) lidas no contexto | ✅ |
| Referência | `Select-String 'team-remote'` em `commands/team.md`, `README.md` | `team.md:17` · `README.md:49` — sem órfão | ✅ |
| Arquivamento | `-ceq` do bloco `## v3.38` no arquivo contra o texto que saiu do vivo | True (`Contains` do texto do bloco no arquivo; 10 268 B; zero linha fora do separador); índice com a linha `v3.38`; 3 entradas vivas (v3.41, v3.40, v3.39) | ✅ |
| Teste | `run-guard-tests.ps1` · `run-check-tests.ps1` | `21 casos · 0 falharam` · `19 casos · 0 falharam` (4 e 3 casos novos de G3/C2 R34) | ✅ |
| Carga fixa (caracteres, antes → depois) | `git show HEAD:` × arquivo | `commands/sm.md` 8 215 → 8 769 · `team.md` 2 895 → 3 465 · `po.md` 5 336 → 5 465 · `ux.md` 5 219 → 5 724 | medida |
| Release (R17 · R18) | `powershell -NoProfile -File scripts/checks/release.ps1` (depois de gravar a v3.41) | R18 ok: plugin.json = CHANGELOG = README L3 = v3.41.0; processo 3.41, 3.40, 3.39 com entrega · R17 ok: bloco v3.41 com 7618 bytes ≤ barreira 10240 (2 papéis); 3 entradas vivas · ps1-5.1 ok: 11 scripts com BOM · órfãos ok: 45 modelos, todos referenciados · exit 0 | ✅ |
**Não exercitado:** G3 contra um `AskUserQuestion` real do harness (só os testes); C2 R34 contra projeto real com Identificador; `/team remote` de ponta a ponta num projeto (o mecanismo foi medido no spike M10–M21).

### Pendente do stakeholder
Nada a aplicar. Mudança de hook, comando e agente só vale **após atualizar o plugin e reiniciar a sessão**; `/team update` (passo 7d) e `/team remote` em cada projeto. Remover `proposta-remote.md` depois do aceite desta entrada.

### Addendum — 04/10/2026 (previsto como v3.41.1, entregue na v3.42.0): a saída de qualquer modo leva decisão em formulário (R22)
**Achado (stakeholder, num projeto):** o `/sm sprint prepare` devolveu 9 decisões do stakeholder e 2 do PO em tabela de prosa, "responda ou aceite as recomendações", sem `AskUserQuestion`. **Causa:** `prepare` "não sobe ao stakeholder" (lido como "sem formulário"), nenhum passo previa as decisões que os papéis levantam, e os `commands/` mandavam "destacar em uma linha" a decisão — que a sessão cumpria em prosa. **Emenda:** R22 ganha o parágrafo "A saída de qualquer modo também" (até 4 perguntas por chamada, várias chamadas) e o "SM verifica" cobre fim de modo; `prepare` ganha o passo 7 e passa a "não cria portão nem aprovação"; `sm.md`, `po.md`, `arc.md`, `ux.md` e `team.md` trocam "destaque" por `AskUserQuestion`. **Sem regra nova** (34 regras). **Não coberto por guarda:** a G3 só vê pergunta feita; resumo em prosa segue sendo achado de verificação do SM.

---

## v3.40 — R33: trilha `fix` para defeito e ajuste pequeno — critério verificável na entrada, plano e execução em bloco, consumo próprio, piso de evidência por Correção e conferência C4 (SM + PO + Arquiteto + QA + UX) — 03/10/2026

**Instrução** (stakeholder, `/review`): "aplicar a proposta em `proposta-fix.md` (terceira da rodada evaluation → guards → fix)". Decisões do formulário de 02–03/10/2026: **P1** o Arquiteto escreve os mini-planos · **P2** N = 5 · **P3** o ✅ do QA encerra a Correção, sem aceite na Review (reabrir = anotar no `note.md` citando a F-ID) · **P4** o UX só atualiza quando a especificação de tela cita o texto literal · **P5** ordem evaluation → guards → fix · **P6** teto de 5 Correções e 2N arquivos · regra **R33** (a `remote` passa a R34) · **C4 sim** (`fix.ps1`, escrito pela sessão) · **R15 com emenda**.
**Classificação:** regra nova (R33; R25 e R15 emendadas, R20 com uma frase; R23 mantida; saldo +1) · fluxo (`/sm fix`, `fix plan`, `fix run`; §5g reescrito) · formato de documento (ficha, mini-plano, índice, pasta do bloco, variantes do veredito e do consumo) · propriedade de artefato (`fixes.md`, `fixes/`) · instrumento (C4) · comportamento de agente (`commands/`, aplicado pela sessão).
**Papéis movidos (R17):** 5 — SM, PO, Arquiteto, QA e UX → barreira de 17 920 B.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/working-rules.md` · `working-rules-index.md` | R33 · R25 · R20 · R15 · R28 · tabelas | **R33 nova**: critérios C1–C8, bloco com consumo próprio, piso por Correção, promoção obrigatória, "SM verifica" = **C4** (parcial) e o julgamento declarado. R25: "construir produto" + a única exceção (a trilha); `fixes/` fora da pasta do sprint. R15: o delta de ajuste é a única exceção ao ①. R20: Correção não é Task. R28: caminho `operator/B-<nnn>/<F-ID\|bloco>/`. Índice R1–R33, `C4` na legenda, linha R33 sem [close]. Contagem 32 → 33 |
| `roles/scrum-master/process/fix-run.md` (novo) | §Elegibilidade · §Triagem · §Plan · §Run · §Promoção · §Fechamento | Fonte única da trilha. `run` passo 0 = C4 `-Pre` (exit 1: não começa); passo 5 = C4 antes de gravar o estado final (exit 1: só as F-IDs listadas não fecham, D6); commit `F-<nnn>:` por Correção |
| `process/workflow-sprint.md` §5g · `workflow.md` §8 · `artifact-ownership.md` §1 · §1c | Manutenção · gates · matriz | Elegível → trilha `fix`, sem folga nem histórico; os três sprints só para a correção pontual não elegível; gates técnicos por Correção; linhas de `fixes.md` (escritor a sessão), ficha (PO), pasta do bloco (SM · Arquiteto · QA); retenção por bloco; poda dos jobs do bloco depois do fechamento |
| `templates/consumption.md` · `fix-log.md` (novo) · `retrospective.md` · `project-context.md` | destinos · índice · "Trilha fix no período" · §2a | Três destinos por prioridade; a **triagem fica nos destinos de sempre**, com Nota `triagem;`; Unidade `B-<nnn>`; variante "bloco" com custo por Correção fechada; `fixes.md` (devolvida leva o motivo na célula "Promovida para"); indicadores do §8; rótulos "Limite de arquivos por Correção (N)" e "Teto de Correções por bloco" |
| `deliverables/team-project/README.md` | manifesto | `fixes.md` e `fixes/` não semeados; N e teto no README do projeto; `operator/B-<nnn>/` |
| `roles/product-owner/` | `templates/fix-card.md` (novo) · `README.md` · `skills.md` · `templates/note.md` | Ficha com C1–C4, reprodução, delta, confirmação do stakeholder, destino; `/po bug` e `/po note` seguem `fix-run.md` §Triagem (ajuste, "elegível à trilha fix", História do aceite **por item** ao `/qa bug` em lista, reaberta **sem novo escape**); aplicação do delta no `fix run` (R12, R15 emendada); sem aceite na Review (P3) |
| `roles/architect/` · `roles/developer/` | `templates/fix-plan.md` (novo, 14 regras, teto de 60 linhas por F-ID) · `README.md` · `skills.md` §3 · `gap.md` · `delivery-report.md` | Mini-planos do bloco e revalidação (D9); promoção (C5–C8) com o critério que caiu; dev: uma Correção por vez, commit `F-<nnn>:` com `git add -- <arquivo>`, sem git checkpoint com os trechos originais, teste falha antes pela asserção e passa depois; relatório com "Teste de regressão: saída antes / saída depois" |
| `roles/quality-assurance/` | `templates/verdict.md` ("Variante trilha fix") · `README.md` · `deliverables/implementation/pending.md` | `bug` em lista; veredito por F-ID com os rótulos que o C4 lê (`**Antes:** exit`, `**Depois:** exit 0`, `**Commit:**`, `### Escopo`, `### Documentos vivos (R12)`, `## Fechamento`); defeito funcional vira `SC-nnn`; entrada do `pending.md` fecha com ponteiro `F-<nnn>`/`B-<nnn>` |
| `roles/user-experience/README.md` | "Texto de tela na trilha fix" | Só com citação literal (grep em `screens/` e `journeys/`); uma invocação por bloco |
| *Aplicado pela sessão* | `scripts/checks/fix.ps1` (C4, `-Pre` e completo) · `tests/run-check-tests.ps1` · `commands/sm.md` · `po.md` · `qa.md` · `how-to.md` · `README.md` · `plugin.json` 3.40.0 · `CHANGELOG.md` | C4 com promovidas fora do teto e commits `F-<nnn>:` (inclusive retrabalho) nos itens 5 e 9; `fix`, `fix plan`, `fix run`; cenários D e F; banner e estrutura |

### Por quê
Corrigir um defeito de três linhas custava quase o mesmo que entregar uma Task de História — seis invocações por correção, cada uma pagando de novo a carga fixa do papel — e antes do terceiro sprint não havia caminho pequeno nenhum. O custo empurra o stakeholder a pedir a correção "por fora", e o consumo das correções dentro do sprint distorce a capacidade observada. A trilha corta a cerimônia (de seis para três papéis) e amortiza a carga fixa pelo bloco, **sem** tirar o que dá qualidade: evidência real (R7), gate técnico, teste que falha antes e passa depois e verificador diferente de quem corrigiu, **por Correção**. Para a trilha não virar atalho de feature disfarçada, a entrada é fechada por oito critérios que se conferem lendo o requisito, o plano e o código — e o que é mecânico é conferido pelo **C4**, não por julgamento.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| SM | Orquestra `plan`/`run` pela sessão, roda C4 `-Pre` e C4 completo e cola a saída, mantém `fixes.md`, lê a "Trilha fix no período" na retrospectiva |
| PO | Triagem com C1–C4 e delta do ajuste na ficha; História do aceite por item; aplica o delta só depois do ✅ |
| Arquiteto | Mini-plano por F-ID (C5–C8, arquivos, teste, revalidação); promove o que cai |
| dev | Uma Correção por vez, diff isolado, teste antes e depois colados |
| QA | Reproduz em lote, veredito por F-ID com os rótulos exatos, suíte do módulo uma vez por bloco |
| UX | Só quando a especificação cita o texto literal |
| Stakeholder | Confirma cada ajuste em formulário no `fix plan`; recebe o resultado por F-ID; reabre anotando a F-ID |

### Conflitos com o processo vigente
- **R25** ("não há dois jeitos"): emendada — vale para **construir produto**; a trilha é a única exceção, fechada por critério verificável, e o ajuste passa por formulário antes de ser construído.
- **R15** (SDD funcional só por `/sm sdd` com ①): **emendada** (decisão do stakeholder) — o delta de **ajuste** (no máximo um requisito existente, formulário antes, aplicado ao SDD só depois do ✅) é a única exceção.
- **R20** (Task com História): a Correção não é Task; promovida, nasce Task com História.
- **R21** (aceite só na Review): sem conflito — Correção não é História; o ✅ do QA encerra (P3). A taxa de reabertura passa a ser o único sinal do stakeholder sobre a trilha.
- **R23**: mantida; a trilha não é "modo leve", é escopo fechado com verificação plena. **R1**: só o `fix run` disputa a construção (nenhuma Task em 🟨, conferido pelo C4 `-Pre`).

### Como saberemos que funcionou
- **Custo:** mediana do custo por Correção fechada ≤ **40%** da mediana por Task de correção pontual (ponderada por modelo). **Bloco médio ≥ 2** Correções.
- **Qualidade:** reabertura ≤ **10%** (acima, reabre a P3). **Promoção entre 10% e 40%** (abaixo: critério frouxo; acima: triagem ruim). Zero Correção fechada acima de N arquivos; zero linha de consumo de bloco no sprint.
- Revisão depois das 10 primeiras Correções ou de 2 sprints.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `Select-String '^### R\d+\.'` em `working-rules.md` · `'^\| R\d+ '` no índice · `'^\| R\d+ \|'` no resumo | 33 · 33 · 33 (antes: 32) | ✅ |
| Substituição de padrão | `Select-String -CaseSensitive 'Não há dois jeitos de trabalhar'` em `working-rules.md` | 0; a frase nova ("Para **construir produto** não há dois jeitos…", R25) lida no contexto | ✅ |
| Substituição de padrão | `Select-String 'R1.R32\|32 regras\|R30-R32'` fora dos changelogs | 0; novas ocorrências (`README.md:189`, `roles/scrum-master/README.md:185`, `agents/scrum-master.md:34`, índice) lidas: "33 regras", "R30-R33", "R1–R33" | ✅ |
| Referência | `Select-String 'fix-card.md\|fix-plan.md\|fix-log.md\|fix-run.md'` fora dos changelogs | arquivos que citam: 9 · 8 · 4 · 16 — nenhum órfão; seções `fix-run.md` §Elegibilidade · §Triagem · §Plan · §Run · §Fechamento existem como os ponteiros dos outros papéis as citam | ✅ |
| Arquivamento | `-ceq` do bloco `## v3.37` movido contra o texto que saiu do vivo; `Contains` no arquivo | True; 7 472 B; zero linha fora do separador | ✅ |
| Teste | `powershell -NoProfile -File scripts/checks/tests/run-guard-tests.ps1` | `17 casos · 0 falharam`, exit 0 (reexecutado) | ✅ |
| Teste | `powershell -NoProfile -File scripts/checks/tests/run-check-tests.ps1` | `16 casos · 0 falharam`, exit 0 (reexecutado). C4: feliz exit 0 com R33/1–10 ok · `-Pre` sem Task em 🟨 exit 0 · `-Pre` com T-041 em 🟨 exit 1 "não começa" · teste que não falhou antes + promoção sem motivo + linha `B-001` no consumo do sprint → exit 1, "Não fecham: F-002, F-003", F-001 fecha, consumo como aviso | ✅ |
| Teste | `fix.ps1` contra o exemplo do próprio `fix-plan.md` (Arquiteto) | `-Pre` exit 0; completo exit 0 | ✅ |
| Release (R17 · R18) | `powershell -NoProfile -File scripts/checks/release.ps1` (depois de gravar a v3.40) | R18 ok: plugin.json = CHANGELOG = README L3 = v3.40.0; processo 3.40, 3.39, 3.38 com entrega · R17 ok: bloco v3.40 com 11371 bytes ≤ barreira 17920 (5 papéis); 3 entradas vivas · órfãos ok: 45 modelos, todos referenciados · exit 0 | ✅ |
**Não exercitado:** C4 contra um bloco de projeto real; disparo do `fix run` pela sessão (exige plugin atualizado e sessão reiniciada); PowerShell 7 — fora do requisito (o requisito é o Windows PowerShell 5.1 do computador dos projetos, exercitado nas suítes).

### Pendente do stakeholder
Nada a aplicar — `commands/`, `how-to.md`, `README.md`, `scripts/`, `plugin.json` e `CHANGELOG.md` aplicados nesta entrega. Mudança de comportamento de agente só vale **após atualizar o plugin e reiniciar a sessão**. Remover `proposta-fix.md` depois do aceite desta entrada. `proposta-remote.md` já foi renumerada para R34.

---

## v3.39 — Guardas e conferências mecânicas: hooks de plugin (G1 · G2 · G3 · G4 · G13) e três scripts (C1 `close.ps1` · C2 `project.ps1` · C3 `release.ps1`) tiram do julgamento o que é mecânico (SM + QA) — 02/10/2026

**Instrução** (stakeholder, `/review`; formulário de 02/10/2026 sobre a triagem de `proposta-guards.md`): aplicar a fase 1 mais C1/C2/C3 — verificação mecânica das regras que têm forma objetiva, para que o `/sm close` e a retrospectiva deixem de reler arquivos que um script já conferiu. T11 e T12 aceitas. Decisões: G1 bloqueia **tudo** de `.team-project/` no stage, inclusive remoção, e a migração R31 (passo 7b de `/team update`) o desliga no `guards.json` durante o passo; G3 universal, com o motivo do deny lembrando que até pergunta simples segue a forma de R22; G4 silencia quando `agent_type` termina em `operator`; Windows PowerShell 5.1 (requisito: o do computador que roda os projetos — esclarecido pelo stakeholder em 03/10/2026; o PowerShell 7 não é requisito); C3 manual antes do PR; G9 (bloqueia) fica na fase 2.
**Classificação:** formato de documento (campos lidos por script; coluna "Instrumento") · propriedade de artefato (`guards.json`, `guards.log`, `hooks/`, `scripts/checks/`) · cerimônia (`/sm close`, retrospectiva) · comportamento de agente (hooks) — o que é de `hooks/`, `scripts/`, `rituals/`, `commands/` e raiz foi **aplicado pela sessão por decisão do stakeholder**. **Sem regra nova** (R1–R32 não mudam de texto).
**Papéis movidos (R17):** 2 — SM e QA → barreira de 10 KB.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/working-rules.md` | linhas "SM verifica" | marcador `**Instrumento:**` em 19 regras + 1 item na R28; texto das regras intacto |
| `roles/scrum-master/process/working-rules-index.md` | tabelas R1–R32 | coluna **Instrumento** (C1, C2, C3, G1, G3, G4; `— (julgamento)` onde só há leitura) e legenda |
| `roles/scrum-master/README.md` · `templates/status-entry.md` · `process/sprint-run.md` | `/sm close` · entrada de status · passo 7 | o `close` começa por `close.ps1 -Task <T-ID>`, cola a saída (exit 1 = não fecha, R7/R12) e, depois de gravar a transição, roda `-Post` (R24); o SM só abre o arquivo da regra que falhou |
| `roles/scrum-master/templates/sprint-backlog.md` | Pacote de abertura | linha `**Aprovado em**` (aaaa-mm-dd), lida por C1 em R20/R25 |
| `roles/scrum-master/templates/retrospective.md` | nova seção | "Guardas: deny legítimo · falso positivo · desligadas · latência" (fonte `guards.log`) e a tabela de C2 |
| `roles/scrum-master/templates/benchmark.md` | braço B′ | habilitado só com a fase 2 de guards (G5–G11) |
| `roles/scrum-master/process/artifact-ownership.md` | §1 | `guards.json`/`guards.log`; `hooks/` e `scripts/checks/` do stakeholder |
| `deliverables/team-project/README.md` · `guards.json` (novo) | manifesto | `guards.json` estrutura + conteúdo local (preserva `disabled`); `guards.log` conteúdo do projeto, não reconciliado |
| `roles/quality-assurance/templates/evidence.md` · `verdict.md` · `README.md` (passo 6) | fim do bloco de evidência | `### Documentos vivos (R12)` com `**Estado:** atualizados \| pendentes` e `### Escopo` com `**Fora do plano:** nada \| <lista>`, **cabeçalhos e rótulos exatos**; o QA transcreve do veredito para o bloco |
| *Aplicado pela sessão* | `hooks/` · `scripts/checks/` · `rituals/` · `commands/` · `README.md` · `how-to.md` · `plugin.json` 3.39.0 · `CHANGELOG.md` | G1 G2 G3 + sonda, G4, G13; C1 C2 C3 e testes; `team-update` 7b desliga G1 e 7c cria `guards.json`; `review audit` começa por C3; seção "Quando uma guarda bloqueia" |

### Por quê
O `/sm close` relia o índice e vários arquivos para dizer o que um comando prova em milissegundos (existe bloco de evidência? documentos vivos atualizados? linha do R24? duas Tasks em construção?), e a R22/R31 só valiam por disciplina. Conferência mecânica falha por cansaço, não por falta de regra: o script a faz igual toda vez e deixa o SM e o QA no que é julgamento. O desenho fixa **onde** o mecânico acaba: R5 e R16 só em parte, regras de qualidade de conteúdo continuam do SM.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| SM | roda `close.ps1` antes de ler qualquer arquivo e cola a saída; lê `guards.log` e roda C2 na retrospectiva; mantém a coluna "Instrumento" e `guards.json` (modelo) |
| QA | transcreve para o bloco da evidência `Estado` e `Fora do plano` com os rótulos exatos — grafia diferente reprova C1 |
| Stakeholder | recebe deny de G1/G2/G3 com o motivo no ato; desliga uma guarda no `guards.json`, nunca em silêncio (vira linha na retrospectiva) |
| PO · Arquiteto · UX · dev | sem mudança de regra; G3 passa a negar pergunta ao stakeholder fora da forma de R22 |

### Conflitos com o processo vigente
G1 × passo 7b de `/team update` (a migração R31 remove arquivos de `.team-project/` do git): **bloquear tudo**, e o 7b desliga G1 durante o passo (decisão do stakeholder). G3 × pergunta simples: universal, deny com motivo. G4 × `operator`: silenciado. Nenhuma regra vigente contradita.

### Como saberemos que funcionou
- **Tokens médios da invocação `close`** (Categoria `cerimônia`) caem **≥ 30%** contra a média dos 2 sprints anteriores. Se não caírem, o script roda **e** o SM relê tudo — achado de processo.
- Retrospectiva: **falso positivo de guarda = 0** recorrente e nenhuma guarda desligada sem linha na retro.
- **C1 contra uma Task fechada de projeto real** bate com o fechamento manual (ainda não exercitado).

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | comparação ordinal do bloco `## v3.36` movido contra o texto que saiu do vivo | `-ceq` = True; 10331 B, zero linha fora do separador | ✅ |
| Substituição de padrão | `Select-String -Pattern '\*\*Instrumento:\*\*' working-rules.md` | 20 ocorrências (19 regras + item da R28), cada uma lida no fim da linha | ✅ |
| Substituição de padrão | linhas `^\| R\d+ ` com a coluna nova em `working-rules-index.md` | 32 (R1–R32) | ✅ |
| Teste | `powershell -NoProfile -File scripts/checks/tests/run-guard-tests.ps1` | `17 casos · 0 falharam`, exit 0 (reexecutado) | ✅ |
| Teste | `powershell -NoProfile -File scripts/checks/tests/run-check-tests.ps1` | `12 casos · 0 falharam`, exit 0 (reexecutado) | ✅ |
| Release (R17 · R18) | `powershell -NoProfile -File scripts/checks/release.ps1` (depois de gravar a v3.39) | R18 ok: plugin.json = CHANGELOG = README L3 = v3.39.0, processo 3.39/3.38/3.37 com entrega · R17 ok: bloco v3.39 com 7291 B ≤ 10240 (2 papéis), 3 entradas vivas · órfãos ok: 42 modelos · exit 0 | ✅ |
**Não exercitado:** disparo real dos hooks no harness (exige plugin atualizado e sessão reiniciada); C1 contra Task fechada de projeto real; PowerShell 7 — fora do requisito (o requisito é o Windows PowerShell 5.1 do computador dos projetos, exercitado nas suítes). Latência medida: 0,6–0,8 s por disparo (612, 726, 775, 702, 754 ms).

### Pendente do stakeholder
Nada a aplicar — `hooks/`, `scripts/`, `rituals/`, `commands/`, `README.md`, `how-to.md`, `plugin.json` e `CHANGELOG.md` aplicados nesta entrega. Mudança de comportamento de agente e os hooks só valem **após atualizar o plugin e reiniciar a sessão**.

---

## v3.38 — Medir custo e resultado: Categoria e Unidade no registro de consumo, bloco "Custo × resultado" na retrospectiva, modelo de benchmark A/B/C e "História de origem" no defeito (SM + PO + QA) — 02/10/2026

**Instrução** (stakeholder, `/review`; decisões P1–P4 do formulário de 02/10/2026): "aplicar a proposta em `proposta-evaluation.md`" — saber se o plugin aumenta a qualidade com custo otimizado ou não faz diferença frente ao Claude sem ele, com o registro de consumo já em uso num projeto novo. Primeira da rodada `evaluation` → `guards` → `fix`.
**Classificação:** formato de documento (colunas, bloco, modelo, campo) · propriedade de artefato (`benchmark/`) · cerimônia (retrospectiva). **Sem regra nova; carga fixa zero** (`commands/` e `agents/` intactos).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/templates/consumption.md` | tabelas · §Como gravar · §Regras | Colunas **Categoria** e **Unidade** (modelo e variante fora de sprint). Regra de `retrabalho` (invocação depois do primeiro ⚠️/❌ ou de 🔺 GAP). **Linha de sessão** (`/usage` colado, custo US$ observado) com **premissa R7 própria, distinta da do `operator`**: até a verificação no piloto **não se soma** às linhas por invocação, é lida à parte |
| `roles/scrum-master/templates/retrospective.md` | bloco novo · Regras | "Custo × resultado" (8 indicadores, leitura em 3 linhas, no máximo uma ação). Fonte de "Defeitos que escaparam" = `pending.md` (a janela de 2 sprints atravessa a pasta); conta só `H-nnn` + sprint do aceite dentro da janela |
| `roles/scrum-master/templates/benchmark.md` *(novo)* | — | Experimento A/B/C (+ B′ opcional, habilitado quando `guards` estiver aplicada). Regra de decisão **datada antes da 1ª execução**: 50% · 3× · 25% como padrão, linha "inconclusivo → ampliar a amostra", **diferença mínima de 3 defeitos** |
| `process/artifact-ownership.md` §1 · `deliverables/team-project/README.md` · `roles/scrum-master/README.md` | linha `.team-project/benchmark/` · índice de modelos | Dono SM; stakeholder executa os braços; não semeada |
| `process/workflow-processo.md` | §5c | A pegada estática convive com "Custo × resultado"; não se somam |
| `roles/product-owner/` (`README.md` · `skills.md` · `templates/note.md`) | `/po bug` passo 6 · `/po note` passo 3 · skill 8 | **História de origem** (`H-nnn` + sprint do aceite, lida do quadro e dos dossiês, sem abrir código; janela de 2 sprints; "fora da janela" · "não identificada"); passada à QA no `/qa bug` e citada no Product Backlog; orientação opcional ao stakeholder em `note.md` |
| `roles/quality-assurance/` (`README.md` · `skills.md` · `templates/gap-record.md`) · `deliverables/implementation/pending.md` | "Defeito reportado pelo stakeholder" passo 2 · competência 12 · "Abrir um GAP" · formato e regra | Grava a História de origem **como o PO passou, sem reinterpretar** (quatro valores); "não identificada" só se resolve com `arquivo:linha`; entrada `Origem: stakeholder` sem o campo é formato incompleto e não conta no resumo (§2, §2.1) |

### Por quê
"O plugin compensa?" não tinha resposta com dado: o processo media o tamanho dos próprios documentos e o consumo por invocação, mas não **o que o produto ganhou** nem **onde o custo está**. Sem Categoria e Unidade o corte de custo é chute; sem a História de origem não há "defeito que escapou", o indicador que mede o que o processo existe para impedir; sem regra de decisão datada antes, qualquer resultado confirma o que já se acreditava. A premissa própria da linha de sessão existe porque **não se sabe** se o `/usage` já inclui os subagentes — somar às cegas dobraria o custo (R7: sem evidência, não aconteceu).

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão que orquestra | Preenche Categoria e Unidade por classificação (nunca estimativa); grava a linha de sessão do `/usage` quando o stakeholder a cola |
| SM | Preenche "Custo × resultado" na retrospectiva; mantém `benchmark/` quando o stakeholder abre o experimento |
| PO | No `/po bug`, registra a História de origem de defeito em funcionalidade já aceita |
| QA | Transcreve o campo no `pending.md` sem reinterpretar; entrada `Origem: stakeholder` sem ele é formato incompleto |
| Stakeholder | Roda `/usage` no fim da sessão e cola; executa os braços do benchmark |

### Conflitos com o processo vigente
- **R7** (nunca estimar): custo US$ só do `/usage` (observado) ou derivado na retrospectiva, com fórmula e preço ao lado; Categoria é classificação mecânica. **R28** inalterada: o `operator` entra como `verificação`. **§1c:** `benchmark/` fica fora da pasta do sprint de propósito (atravessa sprints, como o spike).
- **Auto-contradição corrigida (SM):** "Métrica sem fonte não entra… todas na pasta do próprio sprint" excluía o `pending.md`, fonte de "Defeitos que escaparam"; exceção declarada em `retrospective.md`.
- **Escalado e decidido pelo stakeholder (ver "Decisões" abaixo; o nome "História de origem" nas linhas acima é o da primeira redação, hoje "História do aceite"):** (1) **homonímia** — "História de origem" já é o campo Task→História de R20 (Sprint Backlog, `agents/scrum-master.md`, retrospectiva, `working-rules`); o campo novo é outro objeto (a História aceita onde o defeito nasceu). Candidato: renomear o novo para "História do aceite" no PO, QA e `pending.md`. (2) **"fora da janela"** — o PO o descreve como a mesma `H-nnn` "marcada fora da janela"; QA, `gap-record.md` e `pending.md` o listam como valor **alternativo** a `H-nnn`. Falta dizer se o ID acompanha o marcador. (3) **"não aplicável"** aparece no PO só no passo 7 e em `/po note`, não no passo 6 que define os valores; os três documentos de QA o têm entre os quatro.

### Como saberemos que funcionou
Na **primeira retrospectiva** depois da aplicação: "Custo × resultado" preenchido, com no máximo **uma** célula "não disponível" por indicador e a fração `cerimônia` conhecida. Nos defeitos do stakeholder do período: 100% das entradas `Origem: stakeholder` com a linha `História de origem`. Quando o stakeholder abrir o benchmark: `protocol.md` com a regra datada antes do 1º resultado e `result.md` lido por ela, sem limiar alterado. A premissa da linha de sessão fecha na verificação do piloto; se não fechar em dois sprints, volta ao `/review`.

### Evidência (R19)
Reexecutada pelo SM na curadoria, em amostra de cada papel.
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão (SM) | `Grep` do cabeçalho `\| Data \| Papel \| Modelo \| Comando \| Task/História \|` em todo o repositório (sem `proposta-*.md`) | 2 ocorrências, ambas em `consumption.md` (linhas 20 e 37), as duas com `Categoria \| Unidade \| Tokens`; `Categoria` nas linhas 20, 37, 40, 61, 81 | ✅ |
| Referência (SM) | `Grep -c benchmark` fora de `proposta-*.md`; `rituals/benchmark` em `roles/scrum-master/` | `team-project/README.md` 1 · `scrum-master/README.md` 1 · `benchmark.md` 3 · `artifact-ownership.md` 1 (todas para `templates/benchmark.md`); `rituals/benchmark`: 0 — nenhum ponteiro órfão | ✅ |
| Contagem (PO) | `Select-String 'História de origem'` por arquivo, em `roles/product-owner/` (sem changelog) | `README.md` 3 · `skills.md` 1 · `templates/note.md` 3 = 7 linhas em 3 arquivos | ✅ |
| Contagem (QA) | idem em `roles/quality-assurance/` e `pending.md` | `README.md` 1 · `skills.md` 1 · `gap-record.md` 4; `pending.md` linhas 52, 72, 82 | ✅ |
| Arquivamento | entrada v3.35 movida; `Contains` do texto de `HEAD` no arquivo | True (17.555 caracteres); `process-changelog.md` fica com v3.38, v3.37, v3.36 | ✅ |
| Carga fixa | `git status --porcelain commands agents rituals how-to.md README.md CHANGELOG.md .claude-plugin` | vazio — nada alterado ali; 13 arquivos modificados + `benchmark.md` novo, todos de `roles/` e `deliverables/` | ✅ |
| Migração (T14) | leitura de `rituals/team-update.md` passo 8 e `deliverables/team-project/README.md` linhas 20, 53 e 76 | `consumption.md` (sprint) e `.team-project/consumption.md` (fora de sprint) constam como "Sim — estrutura"; o passo 8 mostra o delta de coluna e pede aprovação por arquivo; sprint fechado é "histórico imutável — não reconcilie" | ✅ — `team-update.md` **não muda** |

**Migração:** a coluna nova entra no meio da tabela; ao aprovar o delta, as linhas existentes ganham duas células vazias — passado não se reconstrói.

### Decisões do stakeholder (formulário de 02/10/2026) sobre "Para escalar"
1. **Homonímia:** o campo novo do defeito passa a se chamar **"História do aceite"** (PO, QA, `pending.md` e `retrospective.md` renomeados); "História de origem" fica só para o campo Task→História de R20.
2. **"fora da janela" leva o ID.** Quatro valores: `H-nnn + sprint do aceite` · `H-nnn · fora da janela` · `não identificada` · `não aplicável`. Nota da retrospectiva alinhada (só o primeiro entra na contagem).
3. **"não aplicável" no passo 6 do `/po bug`:** o PO completa a lista de valores.

### Aplicado pela sessão, por decisão do stakeholder
`rituals/benchmark.md` (novo, sob demanda) · `commands/po.md` (modo `bug`) · `commands/qa.md` · `how-to.md` (cenário H) · versão **v3.38.0** (`plugin.json`, `README.md`, `CHANGELOG.md`, R18). Pontos de coerência do SM para `rituals/benchmark.md` (`templates/benchmark.md`, `artifact-ownership.md` §1, `deliverables/team-project/README.md`, `review-contract.md`): acrescentados em `templates/benchmark.md`, `artifact-ownership.md` §1 e `deliverables/team-project/README.md`; `review-contract.md` **não enumera rituais** (conferido), nada a apontar. `roles/scrum-master/README.md` já aponta para o modelo e fica como está.

### Pendente
- **Verificação da premissa da linha de sessão** no projeto-piloto: um `/po status` com `/usage` antes e depois, comparado com a linha do PO; o resultado volta ao `/review`.
- **Reiniciar a sessão** (mudança de comando só vale depois) e **`/team update`** nos projetos.

---

## v3.37 — R32: consultoria externa especializada pelo `/sm consulting` — técnica e de negócio, carta sanitizada, até 3 réplicas, validação do time antes do formulário (SM + PO + Arquiteto + QA + UX) — 02/10/2026

**Instrução** (stakeholder, proposta `proposta-consulting.md`, com as decisões D1–D10 já tomadas): "Decisões técnicas especializadas (banco de dados, segurança, design, arquitetura, infraestrutura) hoje saem só do conhecimento do próprio time, sem forma de buscar uma segunda opinião externa com rastreabilidade; e o ADR registra a decisão já tomada, sem apresentar ao stakeholder opções comparáveis para escolher. O mesmo vale para o lado funcional: quando o projeto entra numa área de negócio que o time não domina, o PO escreve requisitos e regras só com o que o stakeholder sabe dizer, sem apoio especializado nos processos daquela área."
**Classificação:** regra nova (R32) · etapa de fluxo (modo `/sm consulting`) · formato de documento (6 modelos) · propriedade de artefato (`consulting/`; `business-proposal.md` do PO) · comportamento de agente (`commands/sm.md`, aplicado pelo stakeholder).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` · `working-rules-index.md` | R32 · resumo · verificação binária · índice | Regra nova. Consultor sempre externo (humano ou IA), do registro do projeto; o stakeholder transporta; SM abre e conduz; papéis do domínio escrevem e validam; Arquiteto (técnico) ou PO (`business`) escrevem proposta e registro final; sanitização do QA por rodada (+ PO no `business`); teto de 3 réplicas; decisão em R22; **só fora do `sprint run`** (D8). Contagem 31 → 32 |
| `process/workflow.md` | §5 · §6 | Cerimônia "Consultoria externa"; linha de escalação "decisão especializada → `/sm consulting` (opcional, antes do stakeholder)" |
| `process/artifact-ownership.md` | §1 (ADRs · casos · requisitos) · §1c | Linha `consulting/` com dono por arquivo; ADR via `adr-proposal`; regra funcional via `business-proposal`; caso fora da pasta do sprint, como o spike |
| `roles/scrum-master/README.md` | novo §`/sm consulting` · documentos | Roteiro em 7 passos, tabela domínio × autores × validadores, checklist de sanitização e de consenso |
| `roles/scrum-master/templates/` | `consulting-case` · `service-letter` · `consultant-response` · `reply` (novos) · `project-context.md` | Modelos do caso; §7a "Registro de consultores" (lista livre de áreas, D10; critério de guarda do dado) com a lista de exemplo **comentada**; `consulting/` na estrutura; modo na §8 |
| `deliverables/team-project/README.md` | manifesto | `consulting/` não semeada, reconcilia os modelos; §7a do README como estrutura + conteúdo local |
| `roles/architect/` | `templates/adr-proposal.md` (novo) · `adr.md` (regra "Origem") · `skills.md` §7 · `README.md` | Proposta com 3 opções R22, recomendação do time × do consultor, parecer dos validadores; ADR resultante sem citar `consulting/` |
| `roles/product-owner/` | `templates/business-proposal.md` (novo) · `skills.md` §10 · `README.md` | Processo futuro em 3 opções, sem solução técnica (R20), destino no formato do §4 de `functional-analysis`; quando pedir, seção da carta, coassinatura, incorporação ao SDD |
| `roles/quality-assurance/skills.md` | §14 (novo) | Conferência de sanitização por rodada, com tabela |
| `roles/user-experience/skills.md` | §11 (novo) | Seção da carta (design; jornada atual no `business`) e validação quando a jornada muda |
| `commands/sm.md` · `how-to.md` · `README.md` · `agents/scrum-master.md` | modo · pré-condição · cenário G · contagem | Aplicados a pedido do stakeholder (texto pronto da proposta); "31 regras" → "32" |

### Por quê
A opinião externa já acontecia por fora — colada em conversa, sem dono, sem sanitização e sem opções comparáveis. A regra a torna **dado, não decisão**: ninguém do time responde por ela sem validar, nada sensível sai sem assinatura, o ciclo tem teto e o stakeholder escolhe entre 3 opções maduras. No `business`, dá ao PO apoio especializado sem trazer solução técnica para o requisito.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| SM | Abre e conduz casos; recusa `consulting` com sprint em `run`; cobra assinaturas, checklist e teto |
| Arquiteto | Escreve a carta técnica, valida, escreve `adr-proposal` e o ADR resultante |
| PO | Necessidade em toda carta; no `business`, *as-is*, coassinatura, `business-proposal` e incorporação ao SDD |
| QA | Assina a sanitização de toda rodada que sai; no `security`, escreve e valida |
| UX | Contexto de design; jornada atual no `business`; valida quando a jornada muda |
| Sessão que orquestra | Dispara só os papéis do domínio; formulário R22 no consenso ou no teto |

### Conflitos com o processo vigente
- **R25** (dois contatos por sprint): resolvido por **D8** — consulting só fora do `sprint run`; caso aberto fica suspenso até o `close`; decisão estratégica em voo segue R25(c).
- **R21 / SM não escreve ADR:** o SM só conduz; consenso é dos validadores; proposta e registro, do dono do destino.
- **R31:** ADR e SDD resultantes não citam `consulting/` — regra nos dois modelos de proposta e em `adr.md`.

### Como saberemos que funcionou
Nos 3 primeiros casos: consenso em ≤ 3 réplicas em todos · zero proposta sem parecer dos validadores · zero rodada sem assinatura de sanitização (e sem a do PO, no `business`) · decisão em formulário em 100%. No primeiro caso `business`: zero solução técnica no texto incorporado ao SDD. A Retrospective registra qual consultor rendeu mais por domínio (e por área). Carga fixa medida no `/review metrics` seguinte.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `Select-String '^### R\d+\.'` em `working-rules.md` · `'^\| R\d+ '` em `working-rules-index.md` · `'^\| R\d+ \|'` no resumo | 32 · 32 · 32 | ✅ |
| Substituição de padrão | `Grep '31 regras\|R1.R31\|R30-R31'` fora dos changelogs | 0; as 4 ocorrências novas (`README.md:186`, `roles/scrum-master/README.md:154`, `working-rules-index.md:1`, `agents/scrum-master.md:34`) lidas no contexto — a lista de blocos do `README.md` passou a "método R13-R27 e R30-R32" | ✅ |
| Referência | `Select-String 'consulting'` nos 4 normativos, no manifesto e em `commands/sm.md` | `working-rules` 2 · índice 1 · `workflow` 2 · `artifact-ownership` 3 · manifesto 1 · `sm.md` 3 | ✅ |
| Órfão | arquivos `.md` que citam cada modelo novo (fora de propostas e changelogs) | `service-letter` 6 · `consultant-response` 5 · `reply` 6 · `consulting-case` 3 · `adr-proposal` 8 · `business-proposal` 7 — nenhum órfão | ✅ |
| Arquivamento | entrada v3.34 (parte 3) movida para o arquivo; `Contains` do texto de `HEAD` no arquivo | True (13.616 caracteres) | ✅ |
| Carga fixa | bytes (LF) de `commands/sm.md` · `agents/scrum-master.md`, `HEAD` → agora | 6.843 → 7.472 (+629) · 6.656 → 6.656 | ✅ |

### Pendente do stakeholder
Nada a aplicar — `commands/sm.md`, `how-to.md`, `README.md` e versão aplicados nesta entrega. Mudança de comando só vale **após reiniciar a sessão**. Primeiro uso real: preencher o §7a do `.team-project/README.md` (o `/team update` traz a estrutura).

---

## v3.36 — R27 confere a energia e retoma o mesmo agente; Task pesada em segundo plano; ocorrência de plugin só se registra no `run` e se pergunta na Review; `replicate-in-new-project.md` fundido no `how-to.md` (SM) — 01/10/2026

**Instrução** (stakeholder, `/review note`, sete itens de `note.md`, resolvidos em formulário R22). Itens literais: (1) "quando uma invocação voltar 'interrompida' sem ação do stakeholder, a orquestração deve conferir os eventos de energia na janela da falha e classificar como falha de ambiente com causa"; (2) "Retomada, não reinício: abri um agente novo na retentativa. O correto era retomar o mesmo por SendMessage"; (3) "o sprint run deve disparar Arquiteto e QA com run_in_background: true quando a Task for pesada"; (4) "o sprint run pode avisar o stakeholder uma vez para impedir a suspensão do PC"; (5) "na retrospective levar falhas na execução do plugin ou um uso abusivo de tokens … abrir uma vez no sprint run o formulario … investigar e gerar relatorio e correcao ao fabricante do plugin … ou ignorar e seguir"; (6) "Os arquivos review-contract, team-init, team-update, team-version precisam ficar na raiz?"; (7) "o arquivo replicate-in-new-project ainda precisa existir se temos o how-to?".
**Classificação:** regra (R27), etapa de fluxo (`sprint run`), cerimônia (Review e retrospectiva), formato de documento (`plugin-report.md` condicional) e propriedade/estrutura de guias de raiz. Papel único: SM.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` · `working-rules-index.md` | R27 (texto, Evita, SM verifica) · linha R27 | **Antes de retentar**, a orquestração confere energia/suspensão do SO na janela da falha e classifica **falha de ambiente com causa e horário** — nunca defeito do plugin nem culpa de alguém (suspender o PC é decisão do stakeholder). **Retentar é retomar:** o mesmo agente por `SendMessage` (R3); instância nova só se ele não existe mais e depois de ler o disco (R5). Contagem de regras inalterada (31) |
| `process/sprint-run.md` | "Quando a fila para" · nova seção "Task pesada" · "Como o SM verifica" | Remissão a R27 (energia + `SendMessage`); **Task pesada** = estimativa ≥ 2× a mediana do sprint ou já acionou o `operator` → `architect` e `quality-assurance` com `run_in_background: true`, série R1 mantida; ocorrência de plugin **só se registra** no quadro, sem formulário no `run` |
| `process/workflow-sprint.md` | §5e Review · Sprint Retrospective (novo parágrafo "Ocorrência de plugin", fonte única) · verificação | **Ocorrência de plugin** = ≥ 2 falhas R27 persistentes no sprint **ou** consumo de um papel > 2× a média dos últimos sprints. O formulário R22 **investigar · ignorar e seguir · pedir mais contexto** abre **uma vez por sprint, no contato da Review** (R25 intacta: nenhum contato novo). Falha de ambiente com causa externa não conta. `plugin-report.md` passa a **condicional a "investigar"** |
| `templates/retrospective.md` · `plugin-report.md` · `process/artifact-ownership.md` · `roles/scrum-master/README.md` · `templates/project-context.md` · `deliverables/team-project/README.md` · `how-to.md` | blocos do relatório ao dono do plugin | Ponteiros alinhados: `plugin-report.md` só existe quando houve "investigar"; retrospectiva registra a ocorrência e a escolha; relatório traz a ocorrência que o motivou |
| `how-to.md` | nova seção "Calibrar a instalação" (+ parágrafo "Uma origem, vários projetos") | Recebe do `replicate-in-new-project.md` o que era único: composição de modelos (passo 4), primeira rodada de validação (passo 6) e o checklist, uma vez, ao fim da instalação |
| `replicate-in-new-project.md` | — | **Removido** (`git rm`). Passos 1, 2 e 5 já eram do `how-to.md` (instalar, `/team init`, cenários A/B); passo 3 (entregáveis) vive em `deliverables/README.md` |
| `rituals/` (**novo**) · `commands/team.md` l.14–16 · `commands/review.md` l.52 e l.56 · `agents/{scrum-master,product-owner,quality-assurance,user-experience}.md` · `README.md` (índice e l.191) · `artifact-ownership.md` l.36 e l.56 · `workflow-processo.md` l.45 e l.100 · `working-rules.md` l.146 e l.162 · `deliverables/team-project/README.md` l.21 e l.69 · `rituals/review-contract.md` (l.3, l.5 e l.69) | item 6 | `review-contract.md`, `team-init.md`, `team-update.md` e `team-version.md` **movidos da raiz para `rituals/`** (pelo stakeholder, à mão: o `git mv` foi negado ao SM). Curadoria de referência cruzada aplicada pelo SM: ponteiros `${CLAUDE_PLUGIN_ROOT}/rituals/…` e `RAIZ/rituals/…`, links relativos (`../`) e a lista de guias de raiz. Os guias usam `${CLAUDE_PLUGIN_ROOT}/…` para o resto, sem link relativo próprio além do `review-contract.md` |
| `README.md` · `standards/README.md` · `commands/arc.md` l.12 · `commands/review.md` l.52 · `review-contract.md` l.69 · `artifact-ownership.md` l.15 e l.56 | ponteiros e listas de guias de raiz | Cinco ponteiros repontados para `how-to.md` e o arquivo sai das listas (curadoria de referência cruzada). Índice de estrutura do `README.md` ganha a linha de `team-version.md`, que faltava |

### Por quê
- **R27 (1+2):** a falha medida foi três chamadas "interrompidas" que eram suspensão do PC — sem a conferência, o ambiente vira mistério ou culpa; sem a retomada por `SendMessage`, cada retentativa joga fora o contexto já pago.
- **Task pesada (3):** um bloqueio de 27 minutos da sessão por falha que só se sabia ao fim; em segundo plano a falha chega como notificação, e a série (R1) não muda.
- **Ocorrência de plugin (5):** o relatório ao fabricante era sempre gerado, sem decisão do stakeholder e sem gatilho objetivo; agora tem limiar verificável, uma pergunta por sprint no contato que já existe, e o "ignorar" é resposta válida.
- **Fusão (7):** dois guias com a mesma instalação e o mesmo "nova estrutura" divergem — já havia a contagem "8 comandos e 7 agentes" duplicada.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Sessão que orquestra | Confere energia antes de retentar; retoma por `SendMessage`; dispara Arquiteto/QA em segundo plano em Task pesada; abre o formulário de ocorrência na Review |
| SM | Registra a ocorrência no quadro durante o `run`; gera `plugin-report.md` só com "investigar"; verifica a conferência de energia no relato de falha |

### Conflitos com o processo vigente
- **Item 4 descartado pelo stakeholder:** "se o PC suspender foi determinado pelo stakeholder e não é um problema" — nada aplicado; a conferência de energia do item 1 só **classifica** a falha com a causa.
- **Item 5, opção B:** a posição A (formulário durante o `run`) contrariava "não peça nada ao stakeholder aqui" (sprint-run) e R25 ("dois pontos de contato por sprint"); ficou a B — o `run` só registra e a Review pergunta.
- **Item 3:** `commands/arc.md` e `commands/qa.md` trazem `run_in_background: false` literal; só o `sprint-run.md` foi mudado, e o literal vira proposta (abaixo).

### Como saberemos que funcionou
Primeira falha de invocação do próximo sprint: relato traz energia (causa/horário ou "nada achado") e a forma da retomada; nenhuma instância nova aberta onde o agente ainda existia (`ListAgents`). Task pesada com marca de segundo plano no registro de consumo. Zero formulário de plugin durante o `run`; no máximo um por sprint, na Review. Prazo: dois sprints.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Remoção | `git rm replicate-in-new-project.md` | `rm 'replicate-in-new-project.md'`; 60 linhas removidas; `how-to.md` 203 → 230 linhas não vazias; entrada v3.34 (parte 2) arquivada idêntica (`Contains` do texto original de `HEAD` no arquivo: True) | ✅ |
| Substituição de padrão | `Select-String 'replicate-in-new-project'` em todos os `*.md` fora de `CHANGELOG*`/`process-changelog*`/`note.md` | 0 ocorrências; as 6 novas referências a `how-to.md` § "Calibrar a instalação"/"Instalar…" lidas no contexto | ✅ |
| Contagem | `Select-String '^### R\d+\.'` em `working-rules.md` · `'^\| R\d+ '` em `working-rules-index.md` | 31 · 31 (inalterada) | ✅ |
| Links | varredura de `](caminho)` relativos nos 14 arquivos tocados | 0 quebrados novos; 1 preexistente (`project-context.md` → `how-to.md`, texto de modelo copiado ao projeto, fora desta rodada) | ✅ |
| Extração (item 6) | `Get-ChildItem -File` na raiz e em `rituals/` | raiz: `.gitignore`, `CHANGELOG.md`, `how-to.md`, `note.md`, `README.md`; `rituals/`: os 4 guias | ✅ |
| Substituição de padrão (item 6) | `Grep` de `review-contract`, `team-init`, `team-update`, `team-version` fora de changelogs e `note.md`, cada ocorrência lida no contexto | ver bloco "Evidência do item 6" abaixo | ✅ |

**Item 6 (aplicado no mesmo dia):** o `git mv` foi negado ao SM pelo harness; o stakeholder moveu os quatro arquivos à mão e o SM aplicou só a curadoria de referência cruzada. O git os vê como delete + untracked até o stakeholder dar `git add`.

**Nota de migração.** Projeto instalado em versão anterior lê os guias (`team-init.md`, `team-update.md`, `team-version.md`) **pela raiz do plugin** (`${CLAUDE_PLUGIN_ROOT}/…`). O `commands/team.md` novo aponta para `rituals/`; as duas coisas chegam juntas pelo `/team update` e **só valem depois de reiniciar a sessão**. Quem copiou algum desses guias para fora do plugin precisa trocar o caminho.

### Fecho — propostas aplicadas pelo stakeholder (01/10/2026)
- **Propostas de `commands/` aprovadas e aplicadas:** `commands/sm.md` l.35 (R27 aponta para a fonte única, com conferência de energia e retomada por `SendMessage`) e `commands/arc.md`/`commands/qa.md` l.10 (`run_in_background: false` salvo no `sprint run` de Task pesada).
- **Release (R18):** `plugin.json` 3.36.0 · entrada `v3.36.0` no topo de `CHANGELOG.md` · banner `v3.36.0` no `README.md`. Branch `feat/v3.36.0` a partir de `develop`, com o `rituals/` adicionado ao git (renomeação), e PR para `develop`.
- **Pendente:** reinício da sessão (comportamento de agente) e, na primeira falha de invocação, conferir o relato com energia e forma de retomada.

---

## v3.35 — `.team-project/` sai do git (R31); R28 enxuta: relatório do job com teto, `report-<log>.md` por chamada, dev isento, log podado não é achado; consumo fora de sprint em `.team-project/consumption.md` (SM) — 30/09/2026

**Instrução** (stakeholder, `/review note`, em três momentos no mesmo dia). (1) *"Otimizar a evidência do Operator para guardar o trecho do log … e não o log inteiro para não precisar subir no git … um log que passa de 100MB afetando o Git"*. (2) *"O registro de consumo dentro do sprint está sendo registrado em consumption.md; agora, onde está registrando os gastos das tarefas que estão fora do sprint?"* — e a decisão: *um arquivo `consumption.md` na raiz de `.team-project/`, no mesmo modelo*. (3) Decisão final: **remover `.team-project/` do git** — `.gitignore` com `.team-project/` na raiz; o git recebe só o produto (código e `docs/`); continuidade e retrabalho aceitos; documento de produto não referencia `.team-project/`; comportamento de agentes, comandos e guias de raiz autorizado; sem bump de versão.
**Classificação:** regra de trabalho (R28 reescrita; **R31 nova**) · propriedade de artefato (`.team-project/consumption.md`; §1f produto × processo) · formato de documento · comportamento de agente e de comando (aplicado por autorização do stakeholder).
**Papéis movidos (R17):** 6 — SM, PO, Arquiteto, dev (documentos do dev, pelo Arquiteto), QA e UX → barreira 20 KB (10 KB até dois papéis + 2,5 KB × 4 adicionais; teto absoluto 20 KB). Entrada final: 17,6 KB (≤ 20 KB).

### Desenho final
O desenho intermediário do mesmo dia (relatório versionado como "único arquivo no git", `.gitignore` de `*.log`, "resolve em qualquer máquina", "log ausente") **foi substituído antes de qualquer release** pelo que segue; nada dele sobra em `roles/scrum-master/`, `agents/`, `commands/` nem nos guias.
- **R31 (nova):** `.team-project/` inteiro fora do git; o repositório recebe só o produto; o estado da gestão é local e sem histórico; **documento de produto (`docs/`) nunca referencia `.team-project/`** (o processo pode citar `docs/`). Verifica-se por `git ls-files .team-project` vazio, `git check-ignore`, e grep de `.team-project` em `docs/` e nos modelos que o geram.
- **R28 (enxuta):** (a) cada chamada deixa um `report.md` — trecho decisivo + contagens + ponteiro do log — com **teto de 200 linhas e 20 KB**, para economizar o contexto de quem lê; (b) **várias chamadas na mesma pasta de job → um `report-<log>.md` por chamada**, sem sobrescrita; (c) o **build de fim de passo do dev** continua dele, isento de `report` (log redirecionado + trecho no relatório de entrega); (d) **severidade mista no aceite:** `report` ausente = rejeição (R7); acima do teto = achado de processo, e o aceite segue pelo trecho; (e) retenção e poda do log bruto viram **gestão de disco local** — log podado não é achado e o `report` sobrevive; com gatilho disparado e log podado, re-rodar pelo `operator` ou "não verificado — log podado". Some: "versionado", "único no git", "resolve em qualquer máquina", `.gitignore` de `*.log`. **Exceção de coerência com R31:** em documento de produto (`docs/`), só o trecho — o ponteiro fica no artefato de processo que o cita.
- **Consumo fora de sprint:** `.team-project/consumption.md` (mantido; agora local também), mesmo modelo, Nota `pre-sprint;`/`entre-sprints;`, sem rotação, sem transcrição; substitui a subseção de `context.md` e o passo 9 da Planning.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` | R28 (corpo · Evita · SM verifica) · **R31** · resumo | R28 no desenho final acima; contagem de fechamento em duas janelas (sprint × sprint; `pre-sprint/` desde o fechamento anterior × fora de sprint); R31 nova com "o que evita" e "como o SM verifica" |
| `process/working-rules-index.md` | linhas R28 e R31 · título | Acompanha (R1–R31) |
| `process/artifact-ownership.md` | §1 (linha do consumo fora de sprint) · §1c · **§1f (novo)** | `.team-project/consumption.md`, dono SM, sem rotação; §1f "Produto × processo — o que o git recebe" |
| `process/workflow-sprint.md` · `workflow-sdd.md` · `workflow-processo.md` | §5e passo 9 · registro de consumo · verificação de fechamento · §5h · §5c | O `consumption.md` do sprint nasce vazio; sem transcrição; contagem de R28 por `report` |
| `templates/consumption.md` · `retrospective.md` · `project-context.md` · `roles/scrum-master/README.md` | Como gravar · Regras · contagem R28 · passos 3 e 9 · tabela de artefatos | Destino por estado do sprint; `report-<log>` na identificação da chamada; subseção antiga de `context.md` migrada no `update` |
| `deliverables/README.md` · `deliverables/team-project/README.md` | índice · manifesto (linha `.gitignore` `.team-project/`, aviso "tudo aqui é local") | Produto × processo (R31); acumulado de consumo inclui o arquivo da raiz |
| `agents/operator.md` | "Onde grava" · "Formato do relatório" · "Retenção" | `report.md` ≤ 200 linhas · 20 KB com conferência antes de devolver; `report-<log>.md` por chamada; segmento `pre-sprint/` = "sem sprint aberto"; poda = disco local |
| `agents/quality-assurance.md` (l. 38) · `agents/scrum-master.md` (l. 34) | regra de registro · contagem | Ponteiro do job (`report`), log podado não é achado; 31 regras |
| `commands/{sm,po,arc,ux,qa,dev}.md` | "Registro de consumo" | Destino: sprint aberto → `sprints/<n>/consumption.md`; senão `.team-project/consumption.md` |
| `team-init.md` · `team-update.md` (**passo 7b novo**) · `how-to.md` · `README.md` · `replicate-in-new-project.md` | árvore · `.gitignore` · migração · "onde mora" | `init` acrescenta `.team-project/` ao `.gitignore` (só acrescenta) e cria o `consumption.md` vazio; `update` 7b reescrito: `.gitignore` → desrastrear → **limpar o histórico** (backup, `filter-repo`, push forçado) → verificação, cada passo destrutivo com confirmação no momento da execução; migra a subseção antiga |
| `process/artifact-ownership.md` | §1 (nova linha) | **Jobs do `operator`** (`.team-project/operator/**`): SM verifica e poda, papel chamador cita |
| `CHANGELOG.md` · `.claude-plugin/plugin.json` · `README.md` (banner) | entrada `v3.35.0` · `version` · "Versão atual" | Release (R18): `3.35.0` nos três; `marketplace.json` não tem `version` |
| `process/process-changelog(-archive).md` | — | v3.34 arquivada (R17, três entradas mantidas) |

### Rodadas 2 e 4 — os papéis simplificam os próprios documentos; correções da reavaliação (curadoria do SM)
Nenhum papel editou este arquivo; uma linha por papel, pelo relato dos donos.
- **PO** — `acceptance.md` (o aceite confere o `report`); `01-scope-and-criteria.md` migrado para **Sprint/História** (H-nnn, `[x]` só com aceite na Review, congelamento R4/R25; §4 e duplicidades removidas); skill 9 nova; "Como o QA valida" virou ponteiro para as seis frentes. −32 linhas.
- **QA** — "ponteiro do log" → "ponteiro do `report`" em todo o alcance; citações de passo nomeadas; `pending.md` e `03-code-map.md` sem caminho de processo (R31); `/arc comply` fora de `verdict.md`; README enxuto. 7 arquivos, +24/−24.
- **UX** — `deliverables/prototype/README.md` como fonte única dos critérios (regras dos modelos e passos do roteiro viraram ponteiros); saem o campo "Log bruto" das fichas e as "Falhas comuns" de `screen-spec` e `journey-map`; limiares e "Como se verifica" em §9. −42 linhas, −6,1 KB.
- **Arquiteto (+ dev e standards)** — `compliance-review.md` **apagado** (fim do `/arc comply`; aderência só na frente 2 do QA); `standards/` **Vigentes**; lista única de gatilhos de GAP em `gap.md`; fonte única para R16, checklist de segurança e ADR; exemplos neutros de stack. −124 linhas, −9,7 KB (−8,7%).
- **SM** — R28 em subitens (8,9 → 6,1 KB) com o consumo fora de sprint só em `templates/consumption.md`; R31 verifica o diretório de produto declarado no §4; `project-context.md` (árvore e §4); `/arc comply` fora de `commands/arc.md`, `agents/architect.md` e guias; "prepare, passo N"/"Planning, passo N"; consumo dos 6 `commands/` só em ponteiro (carga fixa 62.971 → 61.770 B, `/sm` 13.436 B); `dev resume` corrige só o achado do QA; `team-update` 7b por `AskUserQuestion`; escopo por sprint em `artifact-ownership`, `deliverables/README.md`, `implementation/README.md` e `02-status.md`; suíte de cenários na linha do QA de `review-contract.md`.

### Por quê
**R31:** o repositório do produto carregava estado de gestão e logs de centenas de MB; o desenho intermediário tentava salvar o que dava (relatório no git, log fora) e acabou criando três estados por arquivo. Tirar o `.team-project/` inteiro elimina o problema pela raiz, ao custo aceito pelo stakeholder de não ter histórico do processo nem continuidade entre máquinas. A regra de links decorre: produto que aponta para `.team-project/` quebra para quem clona. **R28:** sem versionamento, o valor do `report` é economizar contexto (daí o teto), não ser evidência distribuída; uma pasta com mais de uma chamada sobrescrevia o relatório da primeira (achado do Arquiteto); o build de fim de passo do dev nunca foi chamada ao `operator`; e podar log é higiene de disco.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| `operator` | `report` ≤ 200 linhas e 20 KB, conferido antes de devolver; `report-<log>.md` quando há mais de uma chamada na pasta |
| QA · Arquiteto · UX · Dev · PO | Ponteiro = `report` do job; "versionado / resolve em qualquer máquina / fora do git" saem; aceite: `report` ausente = rejeição, acima do teto = achado (lista por papel na entrega do `/review`) |
| Dono de modelo de produto (PO, Arquiteto, QA, UX) | Modelo que gera `docs/` não cita `.team-project/` (R31) |
| SM | Verifica `git ls-files .team-project`, `.gitignore` e grep em `docs/`; consumo fora de sprint direto no arquivo da raiz |
| Stakeholder | Migração 7b: aprova o desrastreamento; decide limpar (ou não) o histórico |

### Conflitos com o processo vigente
Resolvidos pela decisão do stakeholder: R28 ("versionado com o projeto"; "ponteiro que resolve") e §1c (retenção só em pasta) deixaram de conflitar ao reescrever R28 e declarar o registro fora de sprint. Pendências de 30/09 (várias chamadas por pasta; build do dev; severidade no aceite) decididas em (b), (c), (d) acima.

### Como saberemos que funcionou
No primeiro projeto atualizado: `git ls-files .team-project` vazio e `git check-ignore -v .team-project/README.md` devolvendo a regra; `git status` sem arquivo de `.team-project/`; nenhum `.team-project/` em `docs/`; nenhum `report` sobrescrito (um `report-<log>.md` por chamada na mesma pasta); `.team-project/consumption.md` com uma linha por invocação fora de sprint.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição | `Select-String` em `roles/scrum-master`, `agents`, `commands`, guias de raiz, `deliverables/{README,implementation/README,team-project/*}` por `resolve em qualquer máquina`, `só o report.md`, `git recebe só o report`, `*.log` do `.gitignore`, `versionado com o projeto`, `ainda não contadas`, `transcreve nele`, `log (bruto) ausente` | 0 ocorrências | ✅ |
| Substituição (contagem) | `Select-String '30 regras\|R1.R30'` fora dos changelogs / `'31 regras\|R1.R31'` | 0 / 4 (`agents/scrum-master.md:34`, `working-rules-index.md:1`, `roles/scrum-master/README.md:154`, `README.md:184`); a lista de blocos de `README.md:184` passou a "método R13-R27 e R30-R31" | ✅ |
| Substituição (leitura em contexto) | leitura das ocorrências novas de `report-<log>`, `.team-project/consumption.md` e `.gitignore` | destino, nome e o "só acrescenta" idênticos em R28, `consumption.md`, `operator.md`, `team-init.md`, `team-update.md` 7b | ✅ |
| Substituição (R31 no plugin) | `Select-String '\.team-project' deliverables/sdd, deliverables/implementation` (modelos de produto) | 2 ocorrências (`03-code-map.md:4`, `pending.md:4`), do QA, **roteadas**; `adr.md:3,63` (orientação fora do bloco do ADR) sinalizado ao Arquiteto; `deliverables/prototype/` é processo | ✅ (achados roteados) |
| Arquivamento | `git diff --numstat` dos changelogs (passo anterior, inalterado) | archive `+82 −0` | ✅ |
| Grep cruzado final (rodada 2) | `Select-String` em `roles/ deliverables/ standards/ agents/ commands/` e guias de raiz (98 arquivos, sem `*changelog*`, `CHANGELOG.md` e `note.md`) por: `(log\|report)…versionad` · `(log\|report)…fora do git` · `qualquer máquina` · `único…no git\|só o report` · `log (bruto )?ausente` | **0 / 0 / 0 / 0 / 0**. Controles lidos em contexto: `fora do git` tem 10 ocorrências, todas sobre `.team-project/` inteiro (R31: `working-rules.md:57,233`, `deliverables/README.md:5,16`, `deliverables/team-project/README.md:5,21`, `how-to.md:186`, `README.md:10,14`, `team-init.md:33`), nenhuma sobre log ou `report`; `versionad` perto de log/report: só R18 (`artifact-ownership.md:56`, `working-rules-index.md:43`, entrega versionada do plugin) | ✅ |
| Grep cruzado final (R31) | `Select-String '\.team-project' deliverables/sdd, deliverables/implementation` | 0 ocorrências (o QA reescreveu `03-code-map.md:4` e `pending.md:4`) | ✅ |
| Coerência | `Select-String 'Exceção \(R31\)'` em `working-rules.md`; `Select-String 'report-<log>' agents/operator.md`; leitura de `adr.md` (bloco ```markdown``` nas linhas 7–46) e de `requirement.md:3` | exceção em `working-rules.md:55`; `operator.md:40`; `adr.md:3,63` e `requirement.md:3` estão fora do bloco do modelo → legítimos | ✅ |
| Fila | `Get-Content note.md` | "Abertas" vazia; `git diff --stat note.md` vazio (idêntico ao HEAD) | ✅ |
| Release (R18) | `plugin.json` `version` · 1ª `## v` de `CHANGELOG.md` · 1ª linha "Versão atual" de `README.md` · contagem de `## v3.35 ` em `process-changelog.md` | `3.35.0` · `## v3.35.0 — 2026-09-30` · `**Versão atual: v3.35.0**` · 1 entrada `v3.35` (par `vX.Y` ↔ `vX.Y.0`); `marketplace.json` sem `version` | ✅ |
| Formato (release e migração) | bytes iniciais e LF solto em `CHANGELOG.md`, `plugin.json`, `README.md`, `team-update.md`, `team-init.md` | 0 BOM e 0 LF solto nos cinco | ✅ |
| Migração 7b | títulos `## 7b.` e `## 8.` em `team-update.md`; leitura do passo | 7b na linha 99 e passo 8 na 118 (separados por linha em branco); ordem (a) `.gitignore` → (b) desrastrear → (c) backup + `filter-repo` + push → (d) verificação; confirmação "no momento da execução" nos passos 2 e 3; pula em projeto não-git | ✅ |
| Propriedade | busca de "Jobs do `operator`" em `artifact-ownership.md` | 1 linha na matriz §1 (SM verifica e poda · papel chamador cita) | ✅ |
| Grep final (rodada 4) | `Select-String` em todos os `.md` fora de changelogs: `comply\|compliance-review` · `R25 ?\(b\)` · `ponteiro do log` · `30 regras\|R1.R30` · `31 regras\|R1.R31` | 0 · 6 (UX, citações válidas: R25 tem o item "(b) Cada sprint entrega valor real") · 1 (a própria R28, `working-rules.md:57`) · 0 · 4 | ✅ |
| Links (rodada 4) | script sobre os 103 `.md`, fora de blocos de código | 7 apontamentos, todos placeholders (`sprint-backlog.md:43,48`) ou texto de changelog; **0 links reais quebrados**; `compliance-review.md` não existe mais | ✅ |
| R18 (rodada 4) | `plugin.json` `version` · 1ª `## v` de `CHANGELOG.md` · banner de `README.md` | `3.35.0` == `## v3.35.0 — 2026-09-30` == `v3.35.0` | ✅ |
| Formato | bytes iniciais e `(?<!\r)\n` dos 47 arquivos modificados | 0 com BOM e 0 com LF solto (corrigidos `how-to.md` e `team-init.md`, que tinham LF) | ✅ (desvio corrigido) |

### Decisões finais do stakeholder (rodada 3, 30/09/2026)
1. **Protótipo = processo.** Funcional e do sprint ficam em `.team-project/user-experience/prototype/`, fora do git; nada mudou nos documentos (R31 cita o protótipo como processo).
2. **Dono de `.team-project/operator/**`:** o SM verifica e poda; o papel chamador cita o `report`. Linha nova na matriz de `artifact-ownership.md` (§1).
3. **Limpeza do histórico aprovada**, e a pasta `.team-project/` já commitada também sai do git. O passo 7b de `team-update.md` foi reescrito: (a) `.gitignore`; (b) desrastrear com `git rm --cached` + commit; (c) limpar o histórico com `git filter-repo --path .team-project --invert-paths`, **backup obrigatório antes** (cópia local e `git clone --mirror`), instalação ou alternativa (BFG) se o `filter-repo` faltar, `git push --force` de branches e tags, com os avisos (re-clonar ou rebasear; GitHub pode manter objetos em cache e PRs antigas); (d) verificação por `git log --all -- .team-project` vazio e `git count-objects -vH` antes e depois. **Cada passo destrutivo exige confirmação explícita do stakeholder no momento da execução no projeto**; projeto que não é repositório git pula. `team-init.md` remete ao 7b.
4. **Teto das capturas de tela do `operator`:** só se o disco local virar problema. Nenhuma mudança.
5. **Release aprovada:** `plugin.json` 3.35.0 · entrada `v3.35.0` no topo de `CHANGELOG.md` (par da `v3.35` deste changelog) · banner `v3.35.0` no `README.md` (R18). `marketplace.json` não tem `version`. Branch, commit e push **não** feitos: ficam para o stakeholder autorizar.

### Pendente do stakeholder
- **Git da entrega (R18):** criar a branch `feat/v3.35.0` a partir de `develop`, commitar e abrir o PR — não feito aqui. Mensagem de commit no padrão das entregas anteriores: `v3.35.0: .team-project fora do git (R31), R28 enxuta e consumo fora de sprint`.
- **Execução da migração nos projetos:** a limpeza do histórico e o `push --force` só rodam no projeto, com a confirmação do stakeholder no momento (7b).
- `agents/` e `commands/` só valem após reiniciar a sessão.

---

## v3.34 (parte 3) — Novo modo `/sm sdd`: a transição do brief ao SDD aprovado e às Histórias, com os portões ① e ② disparados pelo próprio modo (SM + PO + UX + Arquiteto) — 30/09/2026

**Instrução** (stakeholder, `/review`, formulário): *"Por qual comando, depois do brainstorm, se elabora o SDD funcional e o técnico que servem de base para o `/sm sprint prepare`?"* — a resposta era uma sequência manual (`/po requirement` → `/po analyze` → `/ux journey` → `/ux prototype` → ① → `/arc` em modo livre → ② → `/po story`), e os formulários dos portões dependiam de "a sessão que orquestrou o comando anterior". **Decisões:** (1) novo modo **`/sm sdd`**, orquestrado pela sessão, com a cadência `brainstorm → sdd → prepare → plan → run → review → close`; (2) alcance nos **dois casos** — ideia nova depois do brainstorm e evolução de área já documentada depois do `/po analyze` (só o delta, portões só no que mudou).

**Classificação:** cerimônia + etapa de fluxo + comportamento de comando (proposta). Entrada **separada** (a "parte 2" tem 14 KB); mesma versão, pois a v3.34.0 está na branch aberta.

### O que mudou (fase do SM)
| Documento | Seção | Mudança |
|---|---|---|
| `process/workflow-sdd.md` (novo, 7,4 KB) | **§5h** | Roteiro do `/sm sdd`: casos A/B e pré-condições (brief fechado **ou** `/po analyze` com decisão; onboarding); estado e retomada em `context.md` §"SDD em elaboração"; 5 etapas com quem é despachado; ① e ② em formulário **disparados pelo `sdd`**; portão sem delta (só com delta nulo declarado pelo dono); saída; o que não faz; consumo pré-sprint; verificação |
| `process/workflow-ritos.md` | §5b "Transição para o SDD" | A tabela vira ponteiro para §5h; o brief passa a ter lugar declarado (`context.md` §"SDD em elaboração", ≤15 linhas); verificação dos portões migra para §5h |
| `process/workflow.md` | §2 · §2a (linha **0c**, linha 1) · §5 (nova linha; "Protótipo funcional") · tabela §5a–5h · §3a DoR-a · §8 (①②) | `/sm sdd` na cadeia e nas cerimônias; ① e ② disparados pelo `sdd` (fim do "quem orquestrou o comando anterior"); DoR-a exige SDD aprovado (① e ②) — projeto retomado: SDD reconhecido no onboarding vale |
| `process/workflow-sprint.md` | §5e "Preparação" passo 1 | `prepare` só recebe Histórias **de SDD aprovado (① e ②)**; requisito sem ② volta ao `sdd` |
| `process/working-rules.md` · `working-rules-index.md` | R15 | Elaboração do SDD por `/sm sdd`; formulários dos portões do próprio `sdd`; regra do portão sem delta (evolução) |
| `process/artifact-ownership.md` | §1 · diagrama | Nova linha: "SDD em elaboração" (seção do `context.md` do SM), com o brief e a decisão do ② |
| `templates/project-context.md` · `consumption.md` | tabela `/sm` · "Por onde começar" · `context.md` do SM · subseção de consumo | `sdd` na tabela e nas sequências; §"SDD em elaboração"; subseção "Consumo pré-sprint (prepare · sdd)" (era "do prepare") |
| `roles/scrum-master/README.md` | nova `/sm sdd` · tabela de documentos · brainstorm · prepare | seção do modo; ponteiros |
| `README.md` · `how-to.md` · `replicate-in-new-project.md` · `team-init.md` | comandos · caminhos A/D · diagrama | `sdd` na lista de modos, no caminho padrão e nas sequências; `/po requirement` → `/ux prototype` → ① → ② manual sai dos caminhos |
| **Aplicação das propostas** (orquestrador, com autorização do stakeholder) | `commands/{sm,po,arc,ux,dev}.md` · `agents/{scrum-master,product-owner,architect,user-experience}.md` | As 9 propostas de `proposals-v2/` **aplicadas**; frontmatter dos 4 agentes conferido igual ao HEAD; 0 resíduos de `architect/plans` ou "sessão que orquestrou" em `commands/` e `agents/` (a ocorrência em `commands/qa.md:27` é a regra geral de R22, correta) |
| **Ajustes finais dos donos** | `roles/user-experience/README.md:56` · `templates/functional-prototype.md:100` · `templates/requirement.md` · `templates/functional-analysis.md` | UX: "portões só dentro do `sdd`" (carga fixa UX 10.842 B); PO: campo **"O que muda (caso B do `/sm sdd`)"** (`requirement.md` 5.699 → 6.169 B; `functional-analysis.md` 2.480 → 2.614 B), README do PO aponta para eles |
| **`how-to.md` reescrito — a pedido direto do stakeholder** (guia de raiz, dele; fora da exceção de curadoria do SM) | `how-to.md` · `team-version.md:21` · `replicate-in-new-project.md:12,:22,:62` · `README.md:17,:42` · `templates/project-context.md:138` | Guia por uso: "Em um minuto" · "o que você quer → comando" · cenários A–F · "Os seus quatro portões" · regras · "Referência dos comandos" · onde cada coisa mora · "Instalar e manter atualizado" (com "Problemas de instalação"). Ponteiros dos demais documentos atualizados para as seções novas; `project-context.md:138` diz que a cópia do guia é criada pelo `/team init` e **substituída** pelo `/team update` (cópia literal — `team-update.md:107`) |
| `process/workflow-sprint.md` §5g "Manutenção" | correção pontual (2 ocorrências) | O caminho manual "caminho C" (`/arc question` → `/arc plan` → `/dev` → `/qa` → `/sm close`) vira: `/arc question` se a causa não é óbvia → entrada fora da Planning registrada por `/sm board` com "o que saiu para caber" → `/sm sprint run <T-ID>`, alinhado a `sprint-run.md` pré-condição 2 e ao how-to |
| **Regressão da parte 2 corrigida** (achado do Arquiteto) | `team-update.md:76,:97` × plano de calibração | A parte 2 pôs o plano de calibração em `.team-project/architect/plans/`, que o `team-update` trata como **caminho legado a migrar** (verificação exige zero ocorrências). **Decisão do SM:** o caminho de calibração passa a **`.team-project/architect/calibration/<Task-ID>-<slug>.md`**, sem colisão, e o `team-update` **não é tocado**. Trocado em `artifact-ownership.md` §1/§1e, `sprint-run.md` (pré-condição 2), `deliverables/team-project/README.md`, `project-context.md` (árvore), README do Arquiteto e `implementation-plan.md:3` (só o nome do caminho); nas propostas `commands/arc.md`, `agents/architect.md` e `commands/dev.md`. As menções `architect/plans` nesta e nas entradas anteriores são **históricas** |
| `process/workflow-sdd.md` §5h | etapa 5 · portões | **Etapa 5 só começa depois do ② registrado (ou dispensado com motivo)**; a versão aprovada no `06-changelog` é do PO e vem **antes** das Histórias (achado do PO). Nova regra: **portões só se decidem dentro do `sdd`** — `/ux prototype` e `/arc` avulsos não abrem nem fecham ①/② (resolve a divergência UX × Arquiteto sobre "avulso → a sessão") |
| **PO** — `roles/product-owner/README.md` · `deliverables/sdd/README.md` | `/po analyze` · `/po requirement` · `/po story` (Esboço) · regras do SDD | Decisão formal do `analyze` habilita o `sdd` (caso B) e declara o que muda; `requirement` chamado pelo `sdd` (etapa 1a), delta nulo com motivo dispensa ①; `story` (etapa 5) registra a versão aprovada no `06-changelog` e atualiza o índice (R12) |
| **UX** — `roles/user-experience/README.md:47,:56` · `templates/functional-prototype.md:76,:100` | `/ux prototype` · registro do ① | Despachado pelo `sdd` (etapa 1c, depois de `02`; caso B só os fluxos afetados); ficha = registro único do ①, UX transcreve |
| **Arquiteto** — `roles/architect/README.md` · `templates/implementation-plan.md:3` | SDD técnico da fatia · indicador · `/arc plan` (calibração) | Caminho oficial é o `sdd` (etapa 3); modo livre só conversa avulsa; delta nulo com motivo dispensa ②; formulário do ② é do `sdd` |
| `proposals-v2/commands/sm.md` · `agents/scrum-master.md` | linha `sdd`, description, hint, pré-condições | **Proposta** (`commands/`, `agents/` são do stakeholder): `/sm` de carga fixa 13.455 B (`sm.md` 6.807 + agente 6.648), dentro de ≤13,5 KB |
| `process/process-changelog(-archive).md` | — | v3.33.1 arquivada (R17, três entradas mantidas); "Pendente" da parte 2 atualizado (propostas aplicadas em 29–30/09 na `feat/v3.34.0`, frontmatter dos 6 agentes igual ao HEAD, bump v3.34.0; **pendentes: reinício de sessão e remedição da tabela de custo**) |

### Por quê
O caminho do brief às Histórias era o único trecho do processo sem comando dono: cinco comandos de papel em sequência manual e dois portões cujo formulário dependia de lembrar qual sessão orquestrou qual comando (R22). Sem um dono, o `prepare` recebia "Histórias" de origem não verificável. O `/sm sdd` dá dono, estado (retomável) e portões próprios, e fecha a cadeia até o `prepare`.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| PO | escreve `00`/`01`/`02`/`06`/índice e depois as Histórias (esboço) **dentro do `sdd`**; declara o delta funcional no caso B (base para dispensar ①) |
| UX | jornadas e protótipo funcional despachados pelo `sdd`; o formulário do ① é do `sdd` (a decisão continua na ficha do protótipo) |
| Arquiteto | SDD técnico despachado pelo `sdd`; declara o delta técnico no caso B (base para dispensar ②); o formulário do ② é do `sdd` |
| SM | abre e mantém §"SDD em elaboração"; verifica ①②→Histórias e que `prepare` só recebe Histórias de SDD aprovado |

### Conflitos com o processo vigente
Nenhum com regra escrita. Ponto de atenção: **R15 diz que os portões não se negociam** — o "portão sem delta" (caso B) não abre exceção: só se dispensa o que **não mudou**, com o delta nulo declarado pelo dono e o motivo em `context.md`.

### Como saberemos que funcionou
Nos próximos dois ciclos de SDD: (a) zero `03`/`04`/`05` datado antes do registro do ① e zero História antes do ②; (b) todo `prepare` cita Histórias de SDD aprovado; (c) zero portão ①/② em texto corrido; (d) o número de comandos digitados entre o brainstorm e o `prepare` cai de ~8 para 1; (e) toda retomada de `sdd` entra na etapa correta (estado em `context.md`).

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição | grep `/po requirement <ID>\s+o brief` e a sequência `→ /po requirement → /ux prototype` em `.md` de RAIZ (exceto changelogs) | 0 restos da sequência manual fora de `workflow-sdd.md:7` (que a cita para dizer que foi substituída) | ✅ |
| Referência cruzada | ocorrências de `/sm sdd`\|`workflow-sdd` por arquivo | 14 arquivos, 64 ocorrências, cada uma lida no contexto (contagem/lista adjacente: tabela do `/sm` de `README.md`, `how-to.md`, `project-context.md` traz **11 modos**) | ✅ |
| Links | resolução de `](x.md)` em todos os `.md` (exceto `CHANGELOG.md` e o arquivo) | 0 quebrados novos (só o `how-to.md` do template e o texto literal `x.md` desta linha) | ✅ |
| Extração | bytes: `workflow.md` 39.053 → 40.506 · `workflow-ritos.md` 14.592 → 13.391 · `workflow-sdd.md` novo 7.424 · `working-rules.md` 71.630 → 72.145 | o `sdd` só é lido em `/sm sdd` | ✅ |
| Arquivamento | `Contains` do bloco v3.33.1 (98 linhas) no arquivo; entradas vivas | `True`; entradas: parte 3, parte 2, v3.34 (três) | ✅ |
| Carga fixa | `Length` de `proposals-v2/commands/sm.md` + `agents/scrum-master.md` | 6.807 + 6.648 = **13.455 B** (era 13.345; teto 13.500) | ✅ |
| Substituição (regressão) | `Select-String "architect/plans"` em `.md` de RAIZ e `proposals-v2/` (exceto changelogs e `team-update.md`) | 0 depois da troca para `architect/calibration`; sobram só `commands/arc.md:12`, `agents/architect.md:55` e `commands/dev.md:10` de RAIZ, que as propostas substituem; `team-update.md:76,:97` intacto | ✅ |
| Coerência das propostas | bytes e `diff` linha a linha RAIZ × `proposals-v2/` das 6 propostas dos papéis; ①/② e "avulso" | só linhas editadas, nenhuma removida sem contraparte (`po.md` 8/8, `arc.md` 3/3, `ux.md` 3/3, `agents/po` 8/9, `architect` 2/2, `user-experience` 1/1); ①/② são do `sdd` em `sm.md`, `arc.md:22`, `ux.md:31`; **1 divergência** ("avulso" decidia ① no UX e não decidia ② no Arquiteto) resolvida na §5h | ✅ |
| Carga fixa | `Length` agente + comando, aplicado → proposto | `/sm` 13.345 → 13.455 · `/po` 11.066 → 11.207 · `/arc` 8.563 → 8.497 · `/ux` 10.710 → 10.897 · `/dev` 6.113 → 6.119 · `/qa` 11.622 → 11.622; total 61.419 → 61.797 (era 95.021 antes da v3.34) | ✅ |
| Leitura | `consumption.md` §Como gravar (achado do UX) | existe (linha 39) | ✅ |
| Aplicação | conferência do orquestrador: frontmatter dos 4 agentes × HEAD; grep `architect/plans` e "sessão que orquestrou" em `commands/` e `agents/` | igual ao HEAD; 0 resíduos (1 ocorrência legítima em `qa.md:27`) | ✅ |
| Referência cruzada (how-to novo) | grep em RAIZ (exceto changelogs, `note.md`, `proximo.md`) de `how-to.md` + `§`, "quatro caminhos", "caminho [A-D]", "Os comandos"; cada ocorrência lida contra os headings do how-to novo | 7 ponteiros resolvem (`§"Referência dos comandos"` → how-to:154; `§"Instalar e manter atualizado"` → :226; "cenário A" → :42; "quatro portões" → :129); **1 resto** — `README.md:42` ("os 4 caminhos de entrada") — corrigido; "caminho C" em `workflow-sprint.md:149,:155` corrigido | ✅ |
| Desvio | parágrafo "Pendente" da entrada v3.34 apagado por engano no arquivamento da v3.33.1 | recomposto com ponteiro para a "parte 2" e nota; o texto original listava as 14 propostas, hoje na "parte 2" e no `CHANGELOG.md` v3.34.0 | ⚠️ registrado |

### Pendente do stakeholder
**Aplicado** em 29–30/09/2026 na `feat/v3.34.0`: as 9 propostas de `commands/` e `agents/` e os ajustes finais do PO e do UX (frontmatter dos agentes igual ao HEAD); o `how-to.md` novo foi feito a pedido direto do stakeholder e o `CHANGELOG.md` v3.34.0 já tem as linhas do `/sm sdd`, da calibração e do how-to. **Continuam pendentes:** o **reinício da sessão** (comportamento de agente só vale depois) e a **remedição da tabela de custo** (`workflow-processo.md` §5c; carga fixa atual: `/sm` 13.455 · `/po` 11.207 · `/arc` 8.497 · `/ux` 10.842 · `/dev` 6.119 · `/qa` 11.622 B).

---

## v3.34 (parte 2) — Split do `workflow.md`, índice das regras, roteiro do `run` como fonte única e correções da auditoria (SM) — 29/09/2026

**Instrução** (stakeholder, formulário sobre o relatório de `/review audit` + giro Act): *"aplicar tudo numa rodada"* e *"sim ao split do `workflow.md` e ao índice de regras"*. Fase **A1**: normativos e referência cruzada; `commands/` e `agents/` ficam como proposta (fase A2).

**Classificação:** formato de documento + etapa de fluxo + coerência de referência cruzada. Entrada **separada** da v3.34 (17,4 KB, no teto de cinco papéis — R17); mesma versão, pois a v3.34 ainda não saiu (R18: sem bump novo).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/workflow.md` (94 → 39 KB) | tudo | **Núcleo**: §1–4a, §5 (tabela), §6–9. §5a–5g viram tabela de ponteiros. **Numeração das seções inalterada.** DoR §3a dividida em **DoR-a** (verificada no `prepare`) e **DoR-b** (passo 3 da Planning); §4a-i: `/sm close` lê o índice, não o `working-rules.md`; §2a: parágrafo do `run` vira ponteiro; §7 2a isenta o `prepare` do limite de papéis pesados; §8: onboarding bloqueia também o `prepare`, formulário de ①/② disparado pela sessão que orquestrou `/ux prototype`/`/arc` |
| `process/workflow-ritos.md` (novo) | §5a · §5b | Onboarding e brainstorm, verbatim; SDD técnico com Comando `/arc` em modo livre; formulário de ①/② |
| `process/workflow-sprint.md` (novo) | §5e · §5f · §5g | Preparação grava a lista em `context.md` §"Candidatas do próximo sprint"; passo 2 da Planning confirma o marcador (não reconfere a DoR-a); passo 9 transcreve o "Consumo do prepare" (`pre-sprint;`); passo 10 registra a **decisão**; removidos a tabela "Como roda" (§5g) e as verificações do §5e que repetiam "SM verifica" de R20/R21/R24/R25/R30 |
| `process/workflow-processo.md` (novo) | §5c · §5d | PDCA e lançamento, verbatim; **tabela de custo remedida** (SM 15,4→19,7 KB · PO 16,7→19,4 · UX 11,2→15,0 · Arq 10,4→14,1 · QA 11,1→16,8 · dev 7,1→10,1); linhas do `run`/`brainstorm` "a remedir após a fase A2" |
| `process/sprint-run.md` (novo) | — | **Fonte única do `/sm sprint run`**: pré-condições (pacote com decisão; `<T-ID>` no quadro; cenários), retomada pelo marcador, sem resumo por Task ao stakeholder, UX vira conferência de DoR, passo do QA aponta `/qa <ID>`, fechamento condicionado ao campo **"Documentos vivos (R12)"** do veredito, `board` ao fim de cada Task |
| `process/working-rules-index.md` (novo) | R1–R30 | Uma linha por regra, "o que conferir", marcadas **[close]**; derivado de `working-rules.md` (que vale em divergência) |
| `process/working-rules.md` | R14 · R25(a) · "Como o SM aplica" · resumo | `prepare` sob R14; "quatro peças"; `/sm close` lê o índice; **R30 entra no resumo**; ponteiros §5x → arquivo novo |
| `templates/consumption.md` | `## Como gravar` (nova) | **Fonte única da gravação de consumo** — só onde o registro existe; linha por subagente; modelo; `operator`/"Execução delegada"; "não disponível — motivo"; sprint fechado não recebe linha. Todo `commands/*.md` passa a ter uma linha que aponta para cá |
| `templates/sprint-backlog.md` · `sprint-review.md` · `project-context.md` | pacote · Aceite · `prepare` · §8 e context do SM | Linha **"Decisão do stakeholder"** (registro único do ③); heading `### Aceite — H-<nnn>` limpo (âncora resolve); consumo do `prepare`; seção "Candidatas do próximo sprint"; `/ux` com `prototype sprint <n>` |
| `process/artifact-ownership.md` | §1 registro de sprint | Exceção declarada: seções `Aceite — H-<nnn>` de `review.md` escritas pelo PO |
| `roles/scrum-master/README.md` · `skills.md` | run · prepare · plan · close · tabela de documentos | ponteiros para `sprint-run.md`/índice; `prepare` e `plan` sob onboarding |
| `README.md` · `how-to.md` · `replicate-in-new-project.md` · `review-contract.md` · `team-init.md` · `team-version.md` + 12 documentos de papéis | ponteiros | Referência cruzada §5x → arquivo do split (só o ponteiro); README: "30 regras", ③ depois da Planning, estrutura com `team-version.md` e o split, `/ux prototype sprint`; replicate: passo 6 sem `run` antes da 1ª Planning; how-to: `run <T-ID>` sem `/arc plan` duplicado |
| **PO** — `roles/product-owner/README.md` · `templates/user-story.md` | `/po story` (Detalhe) · `/po accept` · `/po bug` · "Como sei" · novo "Brainstorm — Fase 1" | Saída do detalhe = **DoR-a**; risco/congelamento reduzido a ponteiro; Task fecha no ✅ do `sprint run`; lista de classes do bug vira ponteiro; 11 → 5 itens verificáveis; Fase 1 do brainstorm como participante (lê só README + `context.md`, sem gravar). 2 bullets duplicados saem do modelo. README do PO ~69,5 → 68,0 KB |
| **QA** — `templates/verdict.md` · `README.md` · `skills.md` | "Documentos vivos (R12)" · cenários · §12/§13 | Campo `Estado: atualizados \| pendentes` + tabela documento/dono/ponteiro (lido pelo `sprint-run.md` passo 7); cenários "crio no `prepare`, mapeio na Planning, executo no veredito"; skills §12/§13 viram ponteiro. Pasta ~81,4 → 78,3 KB |
| **UX** — `README.md` · `skills.md` · `templates/{sprint-prototype,functional-prototype}.md` | `journey`/`screen` · Brainstorm fase 1 · `prototype sprint` · ficha do ③ | Destinos explícitos; participante da fase 1 (≤10 linhas, sem gravar); `prototype sprint` 21 → 12 linhas (fonte única em `deliverables/prototype/README.md`); ficha do ③ aponta para a "Decisão do stakeholder" (① mantém a decisão na própria ficha); "Falhas comuns" e "Como sei" cortados. README 16,5 → 12,8 KB · skills 25,9 → 23,3 KB |
| **Arquiteto (+ dev)** — `README.md` · `skills.md` · `templates/implementation-plan.md` | `/arc plan` · Brainstorm fase 2 · SDD técnico | Exceção do plano fora de sprint; rodada de viabilidade (bloco "Viabilidade — rodada <n>", ponto fixo, sem gravar); SDD técnico da 1ª fatia em modo livre, formulário do ② pela sessão; regras do plano com fonte única no modelo (regra 4 recebe "mesma migration = uma Task"). README 21,3 → 23,1 KB (+2 seções) · skills 21,8 → 21,5 KB |
| **Propostas dos papéis** (`scratchpad/proposals/`) | `commands/{po,arc,dev,qa,ux}.md` · `agents/{product-owner,architect,developer,quality-assurance,user-experience}.md` | Completos, com as frases-padrão de consumo e R22 (uma linha cada, apontando para `consumption.md` §Como gravar e R22); comando como índice de modos (o agente lê só a seção `/<papel> <modo>` do README). Blocos antigos (`*-block.md`) apagados |
| `process/process-changelog(-archive).md` | — | v3.33 arquivada (R17); **retificação da v3.34**: a evidência "9 modos iguais" está errada — as tabelas trazem **10** (onboarding · brainstorm · prepare · plan · run · review · close · board · agreement · close `<T-ID>`); o conteúdo estava certo, a contagem citada não |

### Por quê
A auditoria mediu o custo: **`/sm` a 31,9 KB de carga fixa** com a proposta, `workflow.md` de 94 KB lido inteiro por qualquer modo, e 71 KB de regras lidos **a cada `/sm close`**. Dividir por cerimônia e dar ao `close` um índice de 7 KB troca leitura por ponteiro. O resto são contradições que só apareciam ao cruzar documentos: DoR circular (a mesma lista exigia "bloqueios varridos na Planning" *antes* da Planning), `prepare` sem onde gravar, `run <T-ID>` sem definir Task fora do quadro, ③ registrado em dois lugares.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| QA | veredito traz o campo "Documentos vivos (R12)" (pré-condição do `close` automático); passo do QA no `run` é `/qa <ID>` |
| UX | a ficha do protótipo do sprint aponta para a "Decisão" do Sprint Backlog, não a duplica |
| PO | escreve as seções `Aceite — H-<nnn>`; `prepare` grava/lê a lista de candidatas via SM |
| SM | `close` percorre o índice; `prepare` grava candidatas e consumo; `run` chama `board` |
| Arquiteto/dev | plano avulso só como **calibração**, em `.team-project/architect/plans/`; participam do brainstorm (fase 2) e da Planning por pedido da sessão |

### Conflitos com o processo vigente
Nenhum com regra escrita. Ponto de atenção: o **total dos quatro arquivos do split (98 KB) é maior que o original (93,8 KB)** — cabeçalhos, tabela de ponteiros, DoR dividida. O ganho é por leitura (núcleo 39 KB; um modo de sprint lê ~29 KB), não no somatório.

### Como saberemos que funcionou
Na remedição depois da fase A2: (a) `/sm` de carga fixa ≤ 13,5 KB (proposta A2: 13,3; hoje 19,7; primeira proposta 31,9); (b) leitura por `/sm close` ≤ 15 KB (era ~80 KB: agente + 71 KB de regras); (c) zero `sprint run` sobre Task fora do quadro; (d) todo `prepare` com a lista em `context.md`; (e) carga fixa por papel: PO 19,4 → 11,1 KB · QA 16,8 → 11,6 · UX 15,0 → 10,7 · Arquiteto 14,1 → 8,3 · dev 10,1 → 6,0 · SM 19,7 → 13,3 (propostas, a remedir depois de aplicadas); (f) nenhum 03/04/05 antes do ①, nenhuma História sem o ② em formulário, toda Task fechada pelo `run` com "Documentos vivos (R12)" preenchido.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração | contagem de linhas/bytes antes e depois | `workflow.md` 607 l / 93.800 B → 291 l / 39.053 B + `-ritos` 82 l / 14.592 B + `-sprint` 155 l / 28.549 B + `-processo` 103 l / 15.833 B (98.027 B no total) | ✅ |
| Extração | headings `##`–`####` do original ausentes nos quatro arquivos novos | 1 — `### Como roda, entre os dois pontos` (removido de propósito, ponteiro para §2/§2a) | ✅ |
| Extração | `## <n>.` por arquivo | núcleo `1 2 3 4 4a 5 6 7 8 9` · ritos `5a 5b` · sprint `5e 5f 5g` · processo `5c 5d` — numeração inalterada | ✅ |
| Substituição | regex `workflow\.md`+`§5[a-g]` em 78 `.md` de RAIZ (exceto changelogs, `note.md`, `commands/`, `agents/`), lendo cada ocorrência no contexto | 26 arquivos alterados; **0** ponteiros §5x apontando para `workflow.md`; 1 combinação (`§2a/§5e` no README do QA) separada à mão | ✅ |
| Substituição | mesmo padrão em `commands/` e `agents/` (fora do alcance) | 7 ocorrências para a fase A2: `review.md:38`, `sm.md:15,17`, `team.md:50,64,70`, `ux.md:18` | ✅ registrado |
| Links | resolução de `](x.md)` em todos os `.md` (exceto `CHANGELOG.md` e o arquivo) | **0 quebrados** (placeholders `<…>` e o `how-to.md` do template de contexto, cópia destino, são pré-existentes) | ✅ |
| Fonte única | `Select-String "^## Como gravar"` em `templates/consumption.md` e existência dos alvos citados pelas propostas | linha 39; 12 de 12 alvos existem (`workflow-ritos/-sprint`, `sprint-run`, `working-rules(-index)`, `consumption`, `sprint-review`, `retrospective`, `plugin-report`, `status-entry`, `sprint-backlog`, README do SM) | ✅ 
| Propostas A2 (SM) | tamanho e regex `workflow.md`+`§5[a-g]` nos 4 arquivos propostos | `sm.md` 10.487 → 6.673 B · `team.md` 12.417 → 2.917 · `review.md` 7.498 → 7.520 · `agents/scrum-master.md` 9.229 → 6.672; `/sm` de carga fixa 19,7 → 13,3 KB; 0 ponteiros §5x; 0 nomes antigos | ✅ |
| Arquivamento | `Contains` do bloco v3.33 (66 linhas) no arquivo | `True` — verbatim; changelog 320 → 252 l (−9.316 B), arquivo 3.409 → 3.478 l (+9.318 B, os 2 B são o separador) | ✅ |
| Substituição (papéis) | Grep `/team \|/sm review\|workflow.md §5` em `roles/{product-owner,quality-assurance,user-experience,architect}/**` e nas propostas dos papéis (relato de cada papel) | 0 fora do alias; §5e/§5g → `workflow-sprint.md`, §5b → `workflow-ritos.md`; 1 ponteiro errado do Arquiteto corrigido | ✅ |
| Extração (papéis) | bytes antes/depois relatados: `commands/po` 9.644 → 4.972 · `agents/po` 9.746 → 6.094 · `qa` 7.979 → 5.115 / 8.785 → 6.507 · `ux` 6.729 → 5.334 / 8.255 → 5.376 · `arc` 4.814 → 2.884 / `architect` 9.246 → 5.388 · `dev` 3.753 → 2.018 / `developer` 6.354 → 4.011 | todos os `*-block.md` apagados (`Test-Path` = False) | ✅ |
| Coerência entre as 14 propostas | regex `workflow.md`+`§5[a-g]` · `/team (cycle\|plan\|build\|qa\|brainstorm)` · `/sm review` · frases-padrão de consumo e R22 · despacho de `sm.md` × cartões dos papéis | 0 ponteiros §5x · 0 nomes antigos (1 `/sm review` histórico em `review.md:6`, sobre os antigos modos de papel) · frases idênticas (`sm`/`team` alinhados ao padrão literal) · 3 contradições de plano avulso corrigidas (`arc.md`, `dev.md`, `agents/architect.md`) | ✅ |
| Contagem de regras | `Select-String '^### R\d+'` × linhas do índice | 30 regras × 30 linhas | ✅ |

### Decisões do SM na curadoria
- **Plano feito fora de sprint** (achado do Arquiteto): vive em `.team-project/architect/plans/<Task-ID>-<slug>.md`, pasta sob demanda — não cria "sprint 0", que quebraria o índice de sprint corrente. **E só existe como calibração:** Task de entrega não existe antes da 1ª Planning (R20 · R25), então o plano/veredito de calibração não gera `evidence/` nem `close`. Declarado em `artifact-ownership.md` §1, `sprint-run.md` pré-condição 2, `project-context.md` e `deliverables/team-project/README.md`.
- `sm.md` (`sprint plan`) agora abre o **formulário único do ③** e registra na linha "Decisão do stakeholder" do Sprint Backlog (achado do UX). O `agents/product-owner.md` proposto nomeia a seção do modo no README (`/po <modo>`), sem offset implícito (achado do PO).

### Pendente do stakeholder
As 14 propostas de `commands/` e `agents/` foram **aplicadas em 29–30/09/2026** na branch `feat/v3.34.0` (frontmatter dos 6 agentes conferido igual ao HEAD), e o **bump v3.34.0** está feito (`plugin.json`, README, `CHANGELOG.md`). **Continuam pendentes:** o **reinício da sessão** (comportamento de agente só vale depois) e a **remedição da tabela de custo** (`workflow-processo.md` §5c, meta `/sm` ≤ 13,5 KB). Resta ao stakeholder, opcionalmente, o caminho completo de R22 nas frases-padrão.

---

## v3.34 — Cadência do sprint em cinco modos do `/sm` (prepare · plan · run · review · close); `/team cycle|plan|build|qa` removidos; decisão de portão em formulário (R22) (SM + PO + Arquiteto + QA + UX) — 29/09/2026

**Instrução** (stakeholder, `/review note`, seis itens de `note.md`, literais): (1) "a inicialização do sprint pelo comando /sm sprint plan precisa de diversos processos que antecedem a planning meeting rodando na sequência: /po story, /arc plan, /qa scenarios create, /ux prototype, gostaria de gerar um novo comando para o /sm como sprint prepare"; (2) "Migrar o /team cycle para o /sm sprint run"; (3) "simplificar os comandos de execução do sprint em plan, run, review, close"; (4) "Revisar se ainda será necessário o /team plan, /team build, /team qa"; (5) "as questões necessárias para levar ao stakeholder devem ser apresentada em modo formulário"; (6) "Revisar os pontos de aprovação necessários do Stakholder para seguir no processo"; (7) *(mesma rodada, instrução posterior)* "passar o /team brainstorm para o /sm".

**Classificação:** cerimônia + etapa de fluxo (`prepare`, `run`), nome de modo (`sprint review`), regra (R22 estendida, R25 referenciada) e comportamento de comando (proposta ao stakeholder). Rodada de **cinco papéis** (o SM aplica os normativos e a curadoria; PO, Arquiteto, QA e UX aplicam no próprio alcance) — barreira aplicável: 20 KB (R17); as contrapartes de `commands/`/`agents/` ficam como proposta.

### Decisões do stakeholder (formulário, triagem do SM)
| # | Decisão | Escolha |
|---|---|---|
| D1 | Escopo do `prepare` e lugar do ③ | **A** — `prepare` só leva à DoR (`/po story` detalhe, `/ux journey\|screen`, `/qa scenarios create`, varredura técnica opcional do Arquiteto). `/arc plan` fica por Task no `run`; `/ux prototype sprint` e o ③ ficam no `plan` (razão: dependência de Task, de ③ e de corte — R20) |
| D2 | `run` fecha a Task? | **A** — fecha no ✅ com documentos vivos atualizados (R12), chamando `/sm close <T-ID>`, que segue existindo manual |
| D3 | Destino do `/team cycle\|plan\|build\|qa` | **A** — removidos, sem alias. A granularidade por etapa é a dos comandos de papel |
| D4 | Formulário nos portões | **A** — R22 estendido a ①②③④: aprovar · aprovar com ajuste · reprovar · pedir mais contexto; ④ uma pergunta por História; navegação do protótipo fora do formulário; instrução também em `/qa` e `/ux` (proposta) |
| D5 | Aprovação própria para GAP/bug entrar no sprint | **A** — mantido: entram no lote do ③ (Sprint Backlog e `planning.md`). **Revisão do item 6 feita, sem mudança normativa.** Pontos vigentes conferidos: onboarding (passo 5), brainstorm, ①, ②, ③, ④, degrau 2, decisão estratégica, lacuna de especificação, exceção a padrão, `plugin-report`, bump de versão (R18) |

**Item 7 — `/team brainstorm` → `/sm brainstorm`; alias? — decisão do SM (dentro do alcance): NÃO fica alias.** Motivo: coerente com D3 (removidos sem alias); manter `/team brainstorm` deixaria o `/team` disparando agente e carregando `consumption`/falha de invocação só por um modo. O custo é o hábito do stakeholder — mitigado porque `/team` sem modo reconhecido **roteia** ("ideia sem cobertura → `/sm brainstorm`"), então digitar o nome antigo devolve a rota certa em uma linha. Reversível por entrada nova. **A medição de ~39 KB de `/team brainstorm` (v3.16) deixa de valer** — o modo carrega agora `commands/sm.md`; marcada "a remedir".

**Alias de `/sm review` — decisão do SM (dentro do alcance):** mantido como alias de `sprint review`, por dois motivos: `/sm review` está em `how-to.md`/`README.md` de projetos já instalados, e remover o alias quebraria muscle memory sem ganho de clareza (o aviso "`/sm sprint review` não é `/review`" já cobre a confusão). O nome canônico nos documentos é `sprint review`. Reversível com uma entrada nova.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/workflow.md` | §2 (cadeia) · §2a (tabela e parágrafo) · §5 (tabela de cerimônias) · §5e (nova subseção "Preparação — `/sm sprint prepare`", verificação) · §5g (linhas 2b e 5) · §6b · §8 · footprint (§5c) | `prepare` (etapa 2b) e `run` (substitui `cycle`; fecha Task); `sprint review`; declara removidos `/team cycle\|plan\|build\|qa`; ③/④ em formulário; linha de custo do `run` marcada "a remedir" |
| `roles/scrum-master/process/working-rules.md` | R22 (novo parágrafo "decisão de portão também é formulário" e verificação) · R25 (cadência de cinco modos) | Extensão de R22 aos portões; R25 cita `prepare` sem contato novo com o stakeholder. **Sem regra nova** — R22 e R25 já existiam |
| `roles/scrum-master/process/artifact-ownership.md` | §1 (registro de sprint) | `/sm review` → `/sm sprint review` |
| `roles/scrum-master/README.md` | seções dos modos | Novas `sprint prepare` e `sprint run`; `sprint review` (alias); formulário no ③ e no ④ |
| `roles/scrum-master/templates/{project-context,sprint-review,retrospective}.md` | tabelas de comandos e sequências | Nomes de modo; `/team` fica só com `init · update · version` (o `brainstorm` migrou para o `/sm` — ver a instrução 7 e a linha "brainstorm" abaixo) |
| `roles/scrum-master/process/workflow.md` · `working-rules.md` (R15) · `artifact-ownership.md` · `roles/scrum-master/README.md` (nova seção `/sm brainstorm`) · `templates/{project-context,consumption}.md` · `README.md` · `how-to.md` · `team-init.md` | brainstorm (§2a etapa 0b · §5 · §5a passo 3 · §5b · custo §5c) | `/team brainstorm` → **`/sm brainstorm <ideia>`**, fora da cadência do sprint e orquestrado pela sessão (fase 1 PO+UX em paralelo, fase 2 Arquiteto em rodadas, SM facilita); **sem alias**; `/team` deixa de disparar agente, então sai de `consumption.md` como comando que grava |
| `README.md` · `how-to.md` · `replicate-in-new-project.md` · `team-init.md` · `deliverables/team-project/README.md` | tabelas de comandos, fluxos, checklist | Coerência de referência cruzada (nome de modo/ponteiro), incluindo o ③ passar a "depois da Planning" onde o texto ainda o situava no detalhamento |
| `roles/scrum-master/templates/sprint-review.md` | seção "Aceite — H-<nnn>" (nova) + regra | Âncora `review.md#aceite--h-<nnn>` que o PO cita na pergunta do ④; sem dossiê apontável, a pergunta não sai (achado do PO) |
| `roles/scrum-master/process/workflow.md` | §5e Preparação (passo 5 e verificação) | Saída do Arquiteto apontada para `technical-decision.md` §Variante; verificação de "varredura sem Task, estimativa nem job do `operator`" (achado do Arquiteto) |
| `roles/product-owner/README.md` · `templates/acceptance.md` · `templates/user-story.md` | `/po story` · `prioritize` · `accept` · Ponteiro do dossiê · estados | (PO) `prepare` passo 2 sem aprovação, saída = DoR §3a sem Task; `prioritize` alimenta o `prepare` e o `planning.md`; ④ em formulário, uma pergunta por História com ponteiro do dossiê e recomendação do PO; fechamento da Task = ✅ do `sprint run` |
| `roles/architect/README.md` · `templates/technical-decision.md` | `/arc plan` · nova subseção da varredura · variante | (Arquiteto) plano por Task, dentro do `sprint run`, só depois do ③ (R20); varredura técnica opcional do `prepare` **sem modo novo** — `/arc question` com a variante do modelo (História · dependência técnica · risco · pré-requisito de ambiente · bloqueia a Planning?), sem plano, Task, estimativa nem `operator`; indicador: nenhum plano antecede o ③ |
| `roles/quality-assurance/README.md` · `skills.md` §13 · `templates/{scenario,scenarios-index,verdict}.md` | `scenarios create` · competência · origem · "Volta para" | (QA) `create` roda no `prepare`; mapeamento por Task continua na Planning (R30); `/team` → `/sm` no veredito |
| `roles/user-experience/README.md` · `templates/{functional-prototype,sprint-prototype,screen-spec}.md` · `deliverables/prototype/README.md` | entradas · registro dos portões ① e ③ · checklist | (UX) `journey`/`screen` vêm do `prepare`, e o `run` aciona o UX só com interface; fichas do ① e do ③ ganham decisão (formulário R22), data e ajuste pedido — no ③ a decisão é **uma só, sobre o pacote inteiro**; critério verificável no `deliverables/prototype/` |

### Por quê
O stakeholder rodava quatro comandos de papel em sequência à mão antes de cada Planning, e o "time construindo" morava em `/team`, que deveria só instalar, atualizar e descobrir. Sem `prepare`, a DoR da História (§3a) era um pré-requisito sem comando dono; sem `run` no `/sm`, a cadência do sprint tinha quatro verbos em dois comandos. E os portões — as decisões mais caras do stakeholder — chegavam em conversa, sem a forma que R22 já dava às escalações. A escolha de **não** pôr `/arc plan` nem o protótipo do sprint no `prepare` evita o modo de falha de R20: plano antes do pacote aprovado é trabalho perdido se o pacote for reprovado.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| PO | `/po story` (detalhe) passa a ser chamado pelo `prepare`; priorização da Review anterior segue no `planning.md` |
| UX | `journey`/`screen` no `prepare`; `prototype sprint` no `plan`; decisão do ①/③ em formulário depois da navegação |
| QA | `scenarios create` é insumo do `prepare`; o mapeamento por Task continua na Planning (R30) |
| Arquiteto | varredura técnica opcional no `prepare`; `/arc plan <T-ID>` dentro do `run` |
| dev | nenhuma mudança de papel; é disparado pelo `run` |
| SM | conduz cinco modos; fecha a Task dentro do `run`; verifica que decisão de portão não chegou em texto corrido |

### Conflitos com o processo vigente
Nenhum com regra escrita. Dois pontos de atenção: (i) a verificação de R22 dizia que aprovação de portão é "diálogo direto" (§6b) — reconciliada ali, sem contradição residual; (ii) `consumption.md` só nasce no `sprint plan`, então as invocações do `prepare` não têm onde ser gravadas — segue a regra de R28 para `pre-sprint` (o total do sprint é um piso), declarado na proposta de `commands/sm.md`.

### Como saberemos que funcionou
Nos próximos dois sprints: (a) zero Planning aberta com História sem DoR (§5e, verificação); (b) zero decisão de portão em texto corrido (achado contra a orquestração, R22); (c) o número de comandos digitados à mão antes da Planning cai de quatro para um.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Select-String 'team cycle\|team plan\|team build\|team qa\|/sm review\|cycle sprint\|`cycle'` em 79 `.md` de RAIZ, excluindo `commands/`, `agents/`, `CHANGELOG.md`, `process-changelog*.md`, `note.md` | 9 ocorrências, todas **intencionais e lidas no contexto**: `workflow.md:55` e `:57` (declaram a remoção e o alias), `:130` (corrigido para `/sm sprint run`), `:272` (nota histórica do custo); `project-context.md:124`, `README.md` (sm):79 e :100, `how-to.md:79`, `README.md`:115 (todas "antes `/sm review`, ainda alias") | ✅ (uma ocorrência antiga em `workflow.md:130` consertada) |
| Substituição de padrão | leitura das ocorrências novas de `sprint review`/`sprint run`/`sprint prepare` (83 de `sprint review`) | cada uma lida ao lado de contagens e listas: "cinco modos" (workflow:57) enumera prepare·plan·run·review·close = 5; "Onze passos" do `sprint plan` na proposta segue com 11 (a Planning não mudou); a tabela de `/sm` de `README.md`, `how-to.md` e `project-context.md` traz os 9 modos iguais | ✅ |
| Arquivamento de entrada | comparação `Contains` do bloco v3.32 (12.269 caracteres, 106 linhas) no arquivo de arquivo | `True` — zero linhas diferentes, só o separador `---` acrescentado | ✅ |
| Extração ou remoção | contagem de linhas | `process-changelog.md` 346 → 239 ao tirar a v3.32, e 298 depois da v3.34 e da linha de índice (três entradas: v3.34, v3.33.1, v3.33 — teto de R17 respeitado); `process-changelog-archive.md` 3.409 (recebeu a v3.32) | ✅ |
| Extração ou remoção | `git diff --stat` | `process-changelog-archive.md` +108, `process-changelog.md` −107 (a diferença de +1 é o separador) | ✅ |
| Substituição de padrão (QA) | grep `Volta para: /team\|dev / \`/team\`\|/team (cycle\|qa\|plan\|build)` em `roles/quality-assurance/`; leitura de 2 ocorrências novas de `/sm` em `verdict.md` e 4 menções de `prepare` contra §2a/§5e | 0 do antigo; novas coerentes | ✅ |
| Substituição de padrão (PO) | grep `/team (cycle\|plan\|build\|qa)\|/sm review` em `roles/product-owner/`, `deliverables/sdd/`, `01-scope-and-criteria`; leitura dos trechos novos contra §3a e a linha 351 | 0; coerentes | ✅ |
| Extração ou remoção (PO) | Select-String dos 6 marcadores novos; contagem do README do PO | 6 presentes; 162 linhas | ✅ |
| Substituição de padrão (UX) | Select-String `team cycle\|/team (plan\|build\|qa)` em `roles/user-experience/**` e `deliverables/prototype/README.md`; leitura da tabela do ③ | 0; tabela do ③ com 5 colunas no cabeçalho e na linha-modelo | ✅ |
| Substituição de padrão (Arquiteto) | Select-String `team cycle\|/team plan\|/team build\|/team qa\|\`cycle\`\|/sm review\b` em 24 `.md` de `roles/architect`, `roles/developer`, `standards`, `deliverables/sdd`; leitura de `README.md:35,:59-60,:145` e `technical-decision.md:3,:42,:44`; âncora `#variante--varredura-técnica-do-prepare` | 0; coerentes; âncora bate | ✅ |
| Substituição de padrão (item 7) | `Select-String 'team brainstorm'` em `.md` de RAIZ excluindo `commands/`, `agents/`, `CHANGELOG.md`, `process-changelog*.md`, `note.md`, `proximo.md` — **antes**: 14 ocorrências em 7 arquivos (`workflow.md` ×5, `project-context.md` ×2, `how-to.md` ×2, `README.md` ×2, `artifact-ownership.md`, `roles/scrum-master/README.md`, `team-init.md`; mais `commands/sm.md:15` e `commands/team.md:42`, que ficam na proposta) | **depois**: 2, ambas intencionais e lidas no contexto — `workflow.md:202` e `roles/scrum-master/README.md:42` ("antes `/team brainstorm`, sem alias"). Em `commands/sm.md:15` e `commands/team.md:42` restam 2, por serem proposta. `/sm brainstorm`: 24 ocorrências novas, cada uma lida ao lado da tabela ou do fluxo. Nenhuma ocorrência em `roles/product-owner/`, `roles/user-experience/` e `roles/architect/` (nada a trocar nos outros papéis) | ✅ |
| Referência cruzada (SM) | contagem de modos: `/sm` passa a listar `onboarding · brainstorm · sprint prepare · plan · run · review · close · board · agreement · close <T-ID>` em `README.md`, `how-to.md` e `project-context.md`; `/team` = `init · update · version` nos três | tabelas idênticas nos três; `consumption.md` sem `/team` como comando que grava | ✅ |
| Referência cruzada (SM) | conferência de "§5e passo 10 e §5g" (`roles/user-experience/README.md:59`, `deliverables/prototype/README.md:68`) e "passo 7 da Planning" (`roles/user-experience/README.md:63`) contra a tabela do §5e | passo 10 = pacote, passo 7 = corte — **corretos**, nada a trocar (a subseção Preparação tem tabela própria e não renumera a Planning) | ✅ |
| Referência cruzada (SM) | âncora `review.md#aceite--h-<nnn>` (PO) contra `templates/sprint-review.md` | seção "Aceite — H-<nnn>" criada; âncora resolve | ✅ (era ❌: a seção não existia) |

**Teto R17:** entrada de rodada de 5 papéis, barreira de 20 KB; bloco `## v3.34`, `[Text.Encoding]::UTF8.GetByteCount` sobre o trecho até `## v3.33.1`, medido em 29/09/2026: **15.754 bytes (~15,4 KB) < 20 KB** ✅ (remedido depois do item 7). Entradas do arquivo: três (v3.34, v3.33.1, v3.33).

**Contradições entre mudanças de papéis (SM curador):** (i) UX × SM — o bloco do SM previa formulário do `prototype sprint` no UX, o que duplicaria o ③; resolvido a favor do UX (formulário único no passo 10 do `sprint plan`, o UX só transcreve), e a proposta de `commands/sm.md` foi alinhada. (ii) QA × SM — "deixe o run fechá-la" induzia a ler que `/qa` avulso fecha; resolvido a favor do QA ("dentro do `/sm sprint run` o SM fecha sozinho"). (iii) PO × SM — o ④ exigia dossiê apontável que o modelo `sprint-review.md` não tinha; criada a seção. Nenhuma contradição exige decisão do stakeholder.

### Pendente do stakeholder
As propostas de `commands/` e `agents/` desta entrada (texto pronto em `scratchpad/proposals/`) foram **aplicadas em 29–30/09/2026** na branch `feat/v3.34.0` — ver "Pendente do stakeholder" da "v3.34 (parte 2)", acima. *(Nota de recomposição: o texto original deste parágrafo, que listava cada proposta, foi apagado por engano durante o arquivamento da v3.33.1 e substituído por este ponteiro; a lista das 14 propostas está na entrada "parte 2" e no `CHANGELOG.md` v3.34.0.)*

---

## v3.33.1 — O papel chamador retrata o consumo do `operator`; o registro o soma em linhas por chamador (SM) — 29/09/2026

**Instrução** (stakeholder, `/review`, item de `note.md` "Consumo do `operator` não aparece no registro de consumo do sprint"): "que o uso do operator possa ser retratado pelo seu chamador, assim teríamos a economia nessa transferência de atividade".

**Classificação:** formato de documento (`consumption.md`, `retrospective.md`, `plugin-report.md`) + extensão de verificação de regra existente (R28) + comportamento de agente/relatório dos papéis chamadores (fora do alcance do SM, aplicado pelos donos). Sem regra nova. Rodada de **um papel aplicando na mão do SM** (os demais papéis aplicam a própria contraparte, ver abaixo) — barreira aplicável: 10 KB.

**Lacuna (confirmada):** o `operator` roda aninhado dentro do papel chamador; a sessão só recebe o total do papel e nunca vê o `operator`. O registro só tinha linha por invocação de papel, então o consumo delegado ou ficava invisível ou (se fosse dentro do número do papel) impossível de separar — e sem separar não há como saber se delegar economiza.

**Conflito levantado na triagem e decidido pelo stakeholder:** "Quem escreve" dizia que o papel nunca grava a própria linha; a instrução pede que o chamador retrate. **Posição B adotada:** o papel retrata, em seção própria do relatório; **a sessão** grava as linhas — um escritor só, o registro continua do SM. Totais: o `operator` **entra** no Total do sprint, em linhas próprias por chamador (`operator ← arc`, `operator ← qa`…), cada uma com o modelo do `operator` (o `model:` de `agents/operator.md`, "configurado, não servido"). Sem piso nem teto.

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `templates/consumption.md` | cabeçalho, "o que mede", registro, totais, regras | Papel aceita `operator`; linha-modelo com Nota `chamado por <papel>; job <caminho>`; Totais com `operator ← <chamador>` e Total do sprint (papéis + `operator`); "Quem escreve" cobre o `operator` (papel retrata em "Execução delegada", sessão grava na mesma passada); premissa de não-duplicidade como ressalva (R7) |
| `templates/retrospective.md` | "Consumo real do sprint" | Linhas `operator ← <chamador>` e Total; bullet "Delegação ao `operator`" (chamador × `operator` por Task/História, com modelos, candidato a investigar); bullet de contagem R28; premissa |
| `templates/plugin-report.md` | seção 1 | Mesmas linhas por chamador e bullet de delegação (Tasks anônimas, sem afirmar economia absoluta) |
| `workflow.md` | §5c; registro de consumo; retro como análise; "Como o SM verifica" | O consumo real inclui o `operator` retratado; quem escreve; contagem jobs × linhas |
| `working-rules.md` | R28 ("SM verifica") | Estendida com a verificação por contagem — `.team-project/operator/<sprint>/` × linhas `operator`; relatório de papel que delegou sem "Execução delegada" é achado contra o chamador. Sem regra nova |
| `artifact-ownership.md` | §1, linha de consumo | Toda chamada ao `operator` vira linha |
| `roles/scrum-master/README.md`, `how-to.md`, `deliverables/team-project/README.md` | ponteiros | Coerência de referência cruzada (exceção de curadoria) |

### Por quê

Sem o consumo do `operator` no registro, o total do sprint subestimava o time e a pergunta que motivou R28 — delegar a execução pesada ao modelo barato **economiza**? — ficava sem número. Com a linha por chamador, a retro compara, por Task, o custo do papel e o do `operator` que ele chamou, com o modelo de cada um. **Ressalva honesta:** isso compara custos, não mede a economia absoluta (falta o cenário sem delegação); por isso é "candidato a investigar".

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **Arquiteto · QA · Dev · UX** (chamadores) | Retratam cada chamada ao `operator` na seção **"Execução delegada"** do relatório final: Operator job · Task/História · Modelo · Tokens · Duração (ou "não disponível — motivo"). Aplicação em `roles/<papel>/`, feita pelos donos |
| **Quem orquestra** | Grava as linhas `operator` na mesma passada da linha do papel (instrução em `commands/`, proposta ao stakeholder) |
| **SM** | Confere a contagem de jobs × linhas `operator`; lê a delegação na retro e no relatório |

### Conflitos com o processo vigente

Um, resolvido (acima): "quem escreve". R7 mantida (sem número → "não disponível — motivo"). R28 intacta — só ganha a verificação. **Premissa a validar:** o número que o papel devolve não inclui o do `operator` aninhado. Se uma medição mostrar soma dupla, volta ao `/review`.

### Como saberemos que funcionou

No primeiro sprint fechado após a atualização: nº de linhas `operator` no `consumption.md` = nº de chamadas em `.team-project/operator/<sprint>/` (pasta de job, mais um por log adicional na mesma pasta); a retro traz a tabela de delegação preenchida ou "nenhuma delegação". Sinal de falha: jobs sem linha, ou relatório de papel que delegou sem "Execução delegada".

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento | `.Contains()` do bloco `## v3.31` (salvo antes de mover) no `process-changelog-archive.md` | `True` — íntegro; índice ganhou a linha `v3.31` | ✅ |
| Coerência de índice | regex `^## v3\.[0-9.]+ ` em `process-changelog.md` | 3 entradas (v3.33.1, v3.33, v3.32) | ✅ |
| Substituição de padrão | `Select-String "Execução delegada"` em `process/`, `templates/`, README do SM (fora changelogs) | `artifact-ownership.md:33` · `workflow.md:378` · `working-rules.md:58` · `consumption.md` ×3 · `retrospective.md:51` · `README.md:134` — cada uma lida no contexto; nome idêntico ao dos relatórios dos papéis | ✅ |
| Substituição de padrão | `Select-String "operator ←"` em `templates/` | `consumption.md`, `retrospective.md`, `plugin-report.md`, uma linha de totais cada; Total do sprint dos três diz "papéis + `operator`" | ✅ |
| Coerência (leitura) | "Quem escreve" × "nunca é ele quem grava" em `consumption.md` | a frase antiga permanece verdadeira (o papel não grava a própria linha) e a exceção "vale também para o `operator`" vem logo após: papel retrata, sessão grava | ✅ |
| Contagem | `^### R\d+\.` em `working-rules.md` | 30 — sem regra nova | ✅ |
| Teto de entrada (R17) | bloco `## v3.33.1`, UTF-8 | 9.098 B após a curadoria (rodada de SM + Arquiteto + QA + UX; barreira 17,5 KB), sob a barreira | ✅ |
| Coerência (leitura) | regra única da célula "Operator job" lida em `consumption.md:48`, `working-rules.md:58`, `workflow.md:392`, `retrospective.md:52` × células de `delivery-report.md`, `verdict.md`, `evidence.md`, `functional-prototype.md`, `sprint-prototype.md`, `architect/skills.md` | contagem de R28 agora em chamadas nos 4 normativos/modelos do SM; formatos dos papéis compatíveis | ✅ |

### Pendente do stakeholder
Nenhum. Bump R18 aplicado pela sessão principal com autorização do stakeholder em 29/09/2026: `plugin.json` `3.33.1`, banner do `README.md` e entrada `v3.33.1` no `CHANGELOG.md`; `commands/` e `agents/` também aplicados (ver "Aplicação dos papéis"). Mudança em `agents/`/`commands/` só vale após reiniciar a sessão.

### Aplicação dos papéis e curadoria (29/09/2026)

| Papel | Documentos | Retrato |
|---|---|---|
| **QA** | `skills.md` §2 ("Retrato da chamada"), `README.md` passo 3, `templates/verdict.md`, `templates/evidence.md` | seção "Execução delegada" (5 colunas) no veredito e na evidência |
| **UX** | `skills.md` §10 (retrato + "Como se verifica"), `templates/functional-prototype.md`, `templates/sprint-prototype.md`, `README.md` | seção na ficha do protótipo |
| **Arquiteto** (e Dev, aplicado por ele) | `roles/architect/skills.md` §14 ("Retrato da delegação", na resposta, não no plano/ADR), `README.md` item 4; `roles/developer/templates/delivery-report.md`, `skills.md` §6, `README.md` passo 6 | seção no relatório do dev; build de fim de passo rodado pelo próprio dev **não** entra |
| **Sessão / stakeholder** | `commands/{arc,qa,ux,dev,team}.md`, `agents/{architect,quality-assurance,developer,user-experience,operator}.md`, `plugin.json` 3.33.1 | grava as linhas `operator`; papel só retrata; `operator` não relata o próprio consumo |

**Divergência resolvida (curadoria):** o Dev traz na célula "Operator job" caminho + log (`.team-project/operator/3/ABC-02/ — test.log`), porque no dev `<job>` = `<T-ID>` e duas chamadas da mesma Task caem na mesma pasta; QA e UX trazem só o caminho. **Regra única**, agora em `consumption.md` ("Identificação da chamada"): célula = caminho do job, acrescido de `— <log>` quando houver mais de uma chamada na mesma pasta. Os três formatos são compatíveis com ela; nenhum roteiro de papel precisou ser reescrito. Consequência: a contagem de R28 passa a ser de **chamadas**, não de pastas (ajustada em `working-rules.md`, `workflow.md`, `retrospective.md`, `consumption.md` e neste "Como saberemos").

**Ponto devolvido ao UX (roteiro do outro papel):** `templates/sprint-prototype.md`:94 já usava "Execução delegada" como **rótulo de regra** ("Execução delegada, veredito meu (R28)"), agora também nome da seção de retrato — ambiguidade de leitura na mesma ficha. O nome da seção fica fixo porque o SM e os demais papéis o citam. **Resolvido pelo UX:** rótulo da regra renomeado para "Delegação da verificação, veredito meu (R28)"; o rótulo antigo só existia ali, e `grep "Execução delegada"` em `roles/user-experience/` devolve só a seção de retrato (5 ocorrências em 4 arquivos).

### Reavaliação e ajustes finais (29/09/2026)

Uma reavaliação (`/review` vazio) achou três pontos; o stakeholder mandou resolver os três, ainda dentro da v3.33.1.

| # | Achado | Resolução | Dono |
|---|---|---|---|
| 1 | Jobs de `operator/pre-sprint/` (Arquiteto e UX antes do sprint 1) nunca entravam no registro: `consumption.md` só nasce no `/sm sprint plan` e a contagem de R28 só olhava `operator/<sprint>/` | Ao criar o **primeiro** `consumption.md`, o SM lança uma linha `operator` por job de `pre-sprint/`, **transcrita** da "Execução delegada" do chamador (Nota `pre-sprint;`); contagem de R28 = `<sprint>/` + `pre-sprint/` ainda não contado; cada job é contado uma vez; invocações de papel anteriores não são reconstruídas (R7). Em `working-rules.md` R28, `workflow.md:392`, `consumption.md`, `retrospective.md:52`; `commands/sm.md` (sprint plan) aplicado pela sessão principal | SM |
| 2 | `evidence.md`: seções do bloco-modelo sem cabeçalho, desalinhadas a `verdict.md` | Cinco seções viraram `###`. Só apresentação | QA |
| 3 | "Execução delegada" do Arquiteto vivia só no texto da resposta, sem modelo verificável; o checkpoint de spike não tinha modelo | Seção 11 nova + regra 14 em `implementation-plan.md`; modelo **novo** `roles/architect/templates/spike-checkpoint.md`; `skills.md` §12/§14 e `README.md` apontam para eles; **não há terceira casa** (execução fora de plano é spike). A resposta repete as linhas para a sessão transcrever. `agents/architect.md` aplicado pela sessão principal | Arquiteto |

**Ajustes de coerência (SM):** `working-rules.md` R28 — o registro conferido é a seção do relatório (QA, UX, Dev) **ou** a seção 11 do plano/do checkpoint de spike (Arquiteto); `artifact-ownership.md` §1, linha de checkpoints, cita o modelo novo; `consumption.md` e R28 dizem de onde o SM transcreve o job do Arquiteto; ponteiros do modelo novo em `README.md` (estrutura de templates), `deliverables/team-project/README.md` e `project-context.md` (exceção de curadoria).

**Verificado sem contradição:** seção 11 do plano × frente 2 do QA (a regra 14 declara que a frente 2 não a confere — não é passo; a tabela passo × conforme e a regra 13 seguem intactas); `consumption.md` × `commands/sm.md` × R28 (mesma sequência: primeiro registro, uma linha por job, transcrita, `pre-sprint;`).

| Quem | Passa a ser cobrado |
|---|---|
| **SM** | Ingere os jobs `pre-sprint/` na Planning que cria o primeiro registro; sem a seção do chamador, "não disponível — motivo" e achado contra o chamador |
| **Arquiteto** | Registra cada chamada ao `operator` **no artefato** (seção 11 do plano ou checkpoint de spike) e repete na resposta; job sem linha é achado |
| **QA** | Nada novo (só apresentação de `evidence.md`) |

**Resolvido pelo Arquiteto:** `roles/architect/skills.md` §14 (linhas 179, 200, 207) e `templates/implementation-plan.md:33` passam a `<sprint|pre-sprint>`, como QA e UX; ficam com `<sprint>` só o exemplo preenchido do plano (156, 188) e os do Dev, cujo job é sempre de Task dentro do sprint. Aplicado também em `commands/sm.md` (sprint plan): a origem da transcrição do Arquiteto é a seção 11 do plano ou o checkpoint de spike.

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Select-String "operator/pre-sprint"` em `process/`, `templates/`, `commands/sm.md`, lido em contexto | `working-rules.md` R28, `workflow.md:392`, `consumption.md` ×2, `retrospective.md:52`, `sm.md:17` — mesma regra (soma `<sprint>/` + `pre-sprint/` ainda não contado; uma vez) | ✅ |
| Substituição de padrão | `Select-String "spike-checkpoint"` em `*.md` fora de changelogs | `artifact-ownership.md:18`, `architect/README.md`, `architect/skills.md`, `README.md`, `deliverables/team-project/README.md`, `project-context.md`; alvos resolvem | ✅ |
| Cobertura de modelos | `Test-Path roles\architect\templates\spike-checkpoint.md` · leitura de `implementation-plan.md` seção 11 e regra 14 | `True`; seção 11 presente, regra 14 exclui a frente 2 do QA | ✅ |

---

## v3.33 — Retrospectiva analisa consumo por papel e por modelo, procura ineficiência e gera o relatório ao dono do plugin (SM) — 29/09/2026

**Instrução** (`note.md`, `/review note`, item único): usar a retrospectiva para melhorar o processo analisando o uso de tokens de cada papel durante o sprint e os modelos usados em cada um, em busca de ineficiência por processo repetitivo, gap, bloqueio, falha e uso excessivo de tokens, **por meio de um relatório enviado ao dono do plugin**, para que o modelo possa ser melhorado.

**Classificação:** cerimônia (retrospectiva) + formato de documento (`consumption.md`, `retrospective.md`) + propriedade de artefato nova (`plugin-report.md`, SM). Sem regra nova: nenhuma obrigação de papel muda, só o conteúdo de uma cerimônia do SM e um artefato dele. Rodada de **um papel** (SM) — barreira aplicável: 10 KB.

**Levantamento das lacunas (confirmado contra os arquivos, não presumido):**

| Lacuna | Veredito | Evidência |
|---|---|---|
| (a) modelo por papel/invocação não é registrado | **real** | `consumption.md` só tinha Tokens e Duração; `retrospective.md` idem |
| (b) a retro não analisa ineficiência | **real** | a seção de consumo só somava por papel e comparava com o sprint anterior; "Divergência contra a carga fixa" era a única leitura |
| (c) sem relatório formal ao dono do plugin | **real, em parte** | havia a tabela "Sintomas para o `note.md`", que o stakeholder "decide se leva" — sem consumo, sem modelo, sem ineficiência e **sem regra contra vazamento de contexto do projeto** |
| tokens de cada papel por sprint; retro lê o registro; PDCA (§5c) | **já existia** | não duplicado |

**Observabilidade do modelo (o que se pode afirmar):** a notificação de fim de subagente devolve tokens (um total) e duração — **não o modelo**. O que a sessão que orquestra vê é o agente que disparou e o `model:` do cartão `agents/<papel>.md` (hoje: Opus no Arquiteto, Sonnet em SM/PO/QA/UX, Haiku em dev/`operator`) ou um override que ela passou. O registro grava **o modelo configurado, não o servido**; sem leitura do cartão nem override, "não disponível — motivo". Divisão entrada/saída/cache não é observável e a análise não a presume.

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `templates/consumption.md` | tabela de registro, totais, regras | Coluna **Modelo** por invocação e nos totais; regra "modelo é o configurado, não o servido" (com a régua "não disponível — motivo" e a nota de que tokens são um total) |
| `templates/retrospective.md` | "Consumo real do sprint" | Coluna Modelo; nova tabela de **ineficiência** com cinco verificações mensuráveis sobre o registro — papel repetido na mesma Task/História (alerta a partir de 3), Task/História cara (> 2× a média), papel desproporcional (contra a carga fixa), modelo × trabalho, consumo × falha (cruza com reprovação, reabertura, GAP, bloqueio); regra "aponta onde olhar, não o que cortar" |
| `templates/retrospective.md` | "Sintomas para o `note.md`" → "Relatório ao dono do plugin" | A tabela de sintomas **sai daqui** e vai para o novo arquivo; a retro guarda o ponteiro e duas linhas de encerramento (gerado? relido contra vazamento? encaminhado?) |
| `templates/plugin-report.md` | **novo** | Relatório em 5 seções — consumo por papel × modelo, ineficiências, bloqueios/falhas de processo (com o degrau de R25), sintomas, encaminhamento —, com **lista do que não entra** (nome, cliente, domínio, código, caminho, ID de Task/História — "Task A") e o fluxo: SM escreve, **stakeholder lê e encaminha**, `/review` no clone-fonte transforma em mudança |
| `workflow.md` | §5c (parágrafo novo); "Como o SM verifica"; fechamento de `sprints/<n>/` | A retro como análise de consumo e origem do relatório; +1 linha de verificação (modelo por linha, leitura de ineficiência, relatório sem contexto); `plugin-report.md` entra na lista da pasta completa |
| `artifact-ownership.md` | linha de consumo (§1); árvore e tabela §1e | `plugin-report.md`: dono SM, sai do projeto pela mão do stakeholder; consumo cita o modelo |
| `README.md` do SM; `templates/project-context.md`; `how-to.md`; `team-init.md`; `README.md` (raiz); `deliverables/team-project/README.md` | árvores e índices de `sprints/<n>/` | Coerência de referência cruzada: `plugin-report.md` listado onde a pasta é descrita (exceção de curadoria, sem mudança de comportamento) |

### Por quê

O consumo era **medido e ninguém o interpretava**: a retro somava tokens por papel e parava, sem dizer se um papel foi chamado três vezes para a mesma Task, se uma Task custou o triplo das outras ou se o trabalho mecânico caiu no modelo caro — e sem o modelo registrado, "Arquiteto custa mais que o SM" não distinguia preço de modelo de volume de trabalho (§5c já avisa que o modelo pesa mais que os KB). E o caminho de volta ao dono do plugin era uma tabela solta que o stakeholder teria de recortar à mão da retrospectiva — que carrega contexto do projeto —, sem barreira de vazamento. Um arquivo próprio, sem contexto, com fluxo declarado, dá ao `/review` evidência numérica em vez de impressão.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **SM** | Na retro, lê o registro por ineficiência e escreve `plugin-report.md` sem contexto de projeto; verifica que cada linha de consumo traz o modelo |
| **Quem orquestra** | Grava o modelo em cada linha (instrução nos sete comandos de papel, aplicada em 29/09/2026) |
| **Stakeholder** | Lê o relatório antes de encaminhar — é a barreira final contra vazamento — e decide o que vai ao `note.md` |

### Conflitos com o processo vigente

Nenhum. Confrontado com: R7 (número sem fonte → regra "n/a"/"não disponível", sem estimativa); R25/§5f (pasta fecha por último — o relatório é escrito antes do fechamento, entra na lista); "o projeto não edita o plugin" (mantido: só relata, o stakeholder encaminha, o `/review` decide); `/review` nunca grava consumo (inalterado); ação única da retro (mantida, o relatório não a substitui). Efeito colateral: projeto com `consumption.md` de versão anterior tem linhas sem a coluna Modelo — `/team update` mostra o delta de estrutura e pede aprovação; linhas antigas ficam sem o valor.

### Como saberemos que funcionou

No primeiro sprint fechado após a atualização do projeto para `v3.33.0`: (1) toda linha de `consumption.md` traz modelo ou "não disponível — motivo"; (2) `retrospective.md` tem a tabela de ineficiência preenchida (ou "nenhuma", cada uma sustentada por linha do registro); (3) `plugin-report.md` existe na pasta fechada e uma leitura por `Select-String` dos nomes de projeto/cliente devolve zero. Sinal de falha: relatório com ID real de Task ou nome de domínio.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Select-String -Pattern "Sintomas para o .note.md. do plugin"` em toda a RAIZ, exceto changelogs | 1 ocorrência, o título da seção 4 do **novo** `plugin-report.md` (intencional: é o mesmo formato de sintoma). Era 1 no `retrospective.md` e 1 no `README.md` do SM — ambos reescritos, cada trecho novo lido ao lado do ponteiro para `plugin-report.md` | ✅ |
| Substituição de padrão | `Select-String -Pattern "plugin-report" -Path` em todos os arquivos que listam a pasta `sprints/<n>/` (workflow, artifact-ownership, README do SM, project-context, how-to, team-init, README raiz, deliverables/team-project) | ocorrência em cada um; a lista de `workflow.md` (2 pontos) e a árvore de `artifact-ownership.md` conferem entre si | ✅ |
| Extração/adição | `Select-String -Path templates/plugin-report.md -Pattern "^## "` e `Test-Path` | 5 seções numeradas + Regras; arquivo existe | ✅ |
| Arquivamento | `Compare-Object` do bloco `## v3.30` (texto salvo antes de mover) contra o mesmo trecho no arquivo | 0 diferenças; índice de arquivadas com a linha `v3.30` | ✅ |
| Coerência de índice | `## v3.` em `process-changelog.md` | 3 entradas (v3.33, v3.32, v3.31) | ✅ |
| Teto de entrada (R17) | bloco `## v3.33`, `[IO.File]::ReadAllText` UTF-8 explícito; um papel → barreira 10 KB | ver "Teto" abaixo | ✅ |
| Substituição de padrão (aplicação 29/09/2026) | `grep "modelo (o \`model:\`" commands/` · `grep plugin-report commands/sm.md` | 7 ocorrências (`sm`, `po`, `arc`, `ux`, `qa`, `dev`, `team`), cada uma apontando o cartão existente em `agents/`; 1 em `sprint close` | ✅ |

### Aplicado a pedido do stakeholder (29/09/2026)

As propostas de `commands/` foram aprovadas e aplicadas: as sete instruções de gravação de consumo passam a gravar o **modelo** (o `model:` do cartão em `agents/`, ou o override; sem leitura, "não disponível — motivo"), e `/sm sprint close` passa a gerar `plugin-report.md`. Bump R18: `plugin.json` `3.33.0`, banner do `README.md` e entrada `v3.33.0` no `CHANGELOG.md`. Mudança em `commands/` só vale após reiniciar a sessão.

**Teto (R17):** bloco `## v3.33`, `[IO.File]::ReadAllText` UTF-8, medido em 29/09/2026 — **9.137 B**, sob a barreira de 10 KB (1 papel).

---

## v3.32 — R30: QA mapeia cenário de teste funcional/regressivo na Planning e o executa no veredito; GAP não-bloqueante ganha caminho explícito ao Product Backlog (SM) — 23/09/2026

**Instrução** (`note.md`, triagem `/review note`, três itens fechados numa decisão do stakeholder via `AskUserQuestion`): **(1)** QA lê Histórias aprovadas + protótipo funcional e monta cenários de teste funcionais do sprint, também regressivos pelo impacto da Task; **(2)** isso ocorre a cada sprint — mapeado na Planning por Task, executado na entrega do dev, mesmo conceito de "Histórias aprovadas para o sprint" aplicado aos cenários; **(3)** erros/gaps de cenário entram no Backlog para o próximo sprint. Decisão do stakeholder sobre o conflito de R25 §5e: **GAP que bloqueia História em voo continua virando Task no sprint corrente** (R25 intacto); só o que **não bloqueia** vai ao Product Backlog — e o stakeholder pediu para fechar a lacuna preexistente de **quem** escreve essa linha. Decisão sobre onde a suíte vive: **avaliar aderência** de "ficar na área da QA e ser referenciada como Task no Sprint Backlog" contra `artifact-ownership.md` §1/§1c/§1e — aderente, aplicado como tal.

**Classificação:** etapa de fluxo + propriedade de artefato nova (regra de trabalho, R30) + formato de documento (roteiro/skills/templates do QA e do PO, aplicando a própria contraparte da regra). **Rodada de três papéis aplicando na própria mão** (SM em `working-rules.md`/`workflow.md`/`artifact-ownership.md`; QA em `roles/quality-assurance/`; PO em `roles/product-owner/`) — as três aplicações datam do mesmo `/review` de 23/09/2026 e compõem uma entrada só (R17, precedente v3.25/v3.31: a unidade é a decisão, não o papel). Barreira aplicável: **12,5 KB** (10 KB + 2,5 KB pelo terceiro papel).

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | Bloco C, após R27 | **R30 nova**: QA mapeia cenários (novos + regressivos) por Task na Planning, a partir do critério de aceite do PO e do protótipo funcional; opera o critério, não o reescreve (dúvida escala ao PO por R9/§6b, sem redeclarar); execução pesada segue R28; GAP de cenário bloqueante vira Task no sprint corrente (R25 intacto), não-bloqueante ganha par no Product Backlog escrito pelo PO — mecânica que fecha a lacuna geral de todo GAP não-bloqueante de `pending.md`, não só o de cenário |
| `workflow.md` | §1 (Task); §2a etapas 3/7; §3b DoR; §4a-i DoD; §5e passo 4 e "Durante o sprint"; §8 gates | Task ganha campo "cenários mapeados (IDs)"; etapa 7 e o veredito cobrem o resultado; DoR/DoD exigem cenário mapeado/executado; "Durante o sprint" ganha `pending.md` (QA) → PO → Product Backlog; +2 linhas de gate |
| `artifact-ownership.md` | matriz §1; §1c; §1e; §4 | Nova linha **Suíte de cenários** (`.team-project/quality-assurance/scenarios/`, dono QA, fora da pasta, acumulada); Tasks/Product Backlog/GAPs atualizadas; §1c/§1e (quatro artefatos fora da pasta) e §4 (`SC-nnn`) incluem a suíte |

### Por quê

Sem cenário mapeado antes da construção, a verificação funcional era reinventada a cada Task, sem memória do que já tinha sido coberto — uma Task quebrava um fluxo que já funcionava e isso só aparecia na Review ou em produção. E, sem o passo mecânico `pending.md` → PO → Product Backlog, um GAP confirmado pela QA fora da Sprint Review ficava preso no registro da QA sem nunca concorrer no próximo sprint, apesar de `workflow.md` §5e já dizer que deveria — lacuna preexistente, exposta por este item, não criada por ele.

**Avaliação de aderência do local da suíte** (pedido do stakeholder): **aderente** manter a suíte na área da QA, fora de `sprints/<n>/`, com o Sprint Backlog carregando só a referência (lista de IDs) por Task — critério e racional completos ficam em `artifact-ownership.md` §1c/§1e (norma que governa o assunto), esta entrada só referencia. Nenhuma parte do pedido foi considerada não aderente.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda para ele |
|---|---|
| **QA** | Mapeia cenários (novos + regressivos) por Task na Planning, além de já contribuir na quebra (§5e passo 4); executa e registra o resultado no veredito; aponta GAP não-bloqueante para o PO com o ID de `pending.md`. Contraparte de roteiro/skills/templates aplicada nesta mesma entrada — ver "Aplicação do QA", abaixo |
| **PO** | Ganha a obrigação explícita de abrir a linha do Product Backlog para todo GAP não-bloqueante que a QA registrar em `pending.md`, citando o ID, no mesmo ciclo da confirmação (R12) — antes implícito em `workflow.md` §5e, agora mecânico. Contraparte de roteiro/skills/templates aplicada nesta mesma entrada — ver "Aplicação do PO", abaixo |
| **SM** | Verifica o campo de cenários no Sprint Backlog (DoR/DoD), a dupla cobertura do veredito e o par GAP↔Product Backlog nas duas pontas |

### Conflitos com o processo vigente

Um só, já resolvido pelo stakeholder (registrado em B(i) da triagem): item 5 do `note.md`, lido ao pé da letra, mandaria **todo** erro/GAP de cenário para o próximo sprint — contradizendo a exceção de R25 §5e ("GAP que bloqueia uma História já no sprint vira Task da mesma História", imediato, não represado). **Resolução:** a exceção de R25 fica intacta; R30 só formaliza o caminho do que **não** bloqueia. Registrado como parte da própria regra nova (R30, working-rules.md), não como pendência aberta.

### Como saberemos que funcionou

No próximo sprint que rodar `/sm sprint plan`, toda Task do Sprint Backlog cita cenários mapeados (ou "nenhum aplicável" com motivo) antes de entrar em construção, e nenhum veredito de `/qa <Task>` fecha sem o resultado deles. Em `pending.md`, todo GAP não-bloqueante registrado a partir desta versão tem par datado no Product Backlog dentro do mesmo sprint em que foi confirmado — GAP sem par depois de uma Planning inteira é o sinal de que a mecânica não pegou.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/adição de regra nova | `Select-String -Path working-rules.md -Pattern "^### R30"` | 1 ocorrência, "### R30. Cenário de teste funcional e regressivo é mapeado na Planning e executado no veredito do QA" | ✅ |
| Substituição de padrão | `Select-String -Path artifact-ownership.md -Pattern "Três artefatos ficam fora"` | 0 ocorrências (era 1) — substituído por "Quatro artefatos ficam fora..." com a suíte de cenários incluída e lida no contexto | ✅ |
| Substituição de padrão | `Select-String -Path workflow.md,working-rules.md,artifact-ownership.md -Pattern "R30"` | `workflow.md`: 9 · `working-rules.md`: 1 · `artifact-ownership.md`: 6 — total 16, cada ocorrência lida no contexto de inserção | ✅ |
| Extração/remoção | Contagem de linhas do bloco "Como o SM verifica" (§5e) e da tabela de gates (§8) antes/depois | "Como o SM verifica": 9 → 10 linhas (+1, a de R30); gates: 20 → 22 linhas (+2, construção e veredito) | ✅ |
| Substituição de padrão (aplicação 25/09/2026) | `grep mcp__claude-in-chrome agents/{operator,quality-assurance}.md` · `grep "scenarios (create\|run)" commands/qa.md` · `git diff --stat -- agents/ commands/` | ferramenta nos 2 cards; hint + 2 modos em `commands/qa.md`; `git diff --stat`: 3 arquivos, 8 inserções / 3 remoções — cada trecho lido, coerente com o roteiro do QA (R30) | ✅ |

*(Tamanho da entrada consolidada e pendente do stakeholder: no fecho, depois das aplicações do QA e do PO — uma lista e uma medição só.)*

### Aplicação do QA (`/review`, 23/09/2026) — `roles/quality-assurance/`

| Documento | Mudança |
|---|---|
| `README.md` | Suíte nas Entradas/Saídas/Escreve; seção de mapeamento/execução; "Planning Meeting" no roteiro; `/qa <ID>` passo 4/6 |
| `skills.md` | Skill 13 nova — critério de aceite → cenário, sem reescrevê-lo |
| `templates/verdict.md` | Seção de cenários, roteamento por bloqueio |
| `templates/evidence.md` | Mesma tabela de cenários do veredito |
| `templates/cross-audit.md` | Passe 1 ganha checagem de cenário |
| `templates/scenario.md` (novo) | Modelo `SC-nnn` |
| `templates/scenarios-index.md` (novo) | Modelo do índice |

**Evidência (R19):** `R30` em 7 arquivos do QA, 15 ocorrências (README:3 · skills:3 · verdict:3 · evidence:1 · cross-audit:1 · scenario:2 · scenarios-index:2) — conferido por `grep`, cada ocorrência lida no contexto. `git diff --stat -- roles/quality-assurance/`: 5 arquivos, 82 inserções / 7 remoções, + 2 arquivos novos — conferido.

**Dois achados devolvidos ao SM** (fora do alcance do QA) — tratados em "Curadoria do SM", abaixo.

### Aplicação do PO (`/review`, 23/09/2026) — `roles/product-owner/`

| Documento | Mudança |
|---|---|
| `README.md` | Seção nova — GAP não-bloqueante da QA vira linha no Product Backlog; `/po bug` passo 5 unificado ao mesmo caminho |
| `skills.md` | Skill 3/8 apontam a mesma fonte, sem duplicar |
| `templates/product-backlog.md` | Seção "GAPs não-bloqueantes (origem `pending.md`, QA)" |
| `templates/user-story.md` | Nota: Critérios de aceite é a fonte que a QA opera, sem reescrevê-la |

**Por quê:** `/po bug` (passo 5) e a skill 8 descreviam o mesmo destino em prosa divergente — unificados nesta entrada.

**Evidência (R19):** `R30` em 4 arquivos do PO, 11 ocorrências (README:5 · skills:2 · product-backlog:3 · user-story:1) — conferido por `grep`, cada ocorrência lida no contexto. `git diff --stat -- roles/product-owner/`: 4 arquivos, 22 inserções / 4 remoções — conferido.

### Curadoria do SM — dois achados do QA aplicados, e referência cruzada da rodada

O QA devolveu dois achados fora do alcance dele — nenhum é comportamento, os dois são coerência de referência cruzada já coberta pela exceção de `review-contract.md` §Limites, aplicados direto:

- **`sprint-backlog.md`** (SM): ganha a coluna **Cenários** (ponteiro, nunca cópia) — faltava para a referência que R30 já exige (DoR/DoD).
- **`deliverables/README.md`** (SM): linha nova para a Suíte de Cenários em "Conjuntos".
- **`deliverables/team-project/README.md`** (achado da própria curadoria): manifesto e "O que fica FORA da pasta" passam a citar `scenarios/`, já nomeada em `artifact-ownership.md` §1e.

**Contradição entre os dois papéis (QA × PO):** nenhuma — caminho da suíte, par modelo×arquivo e "quem escreve o quê" conferidos lado a lado, mesma fronteira, sem sobreposição nem lacuna.

**Evidência (R19):** as três edições acima (`sprint-backlog.md`, `deliverables/README.md`, `deliverables/team-project/README.md`) lidas depois de aplicadas — coluna nova resolve no exemplo; linha nova resolve nos dois links; a frase "O que fica FORA" cita os quatro artefatos, mesma contagem de `artifact-ownership.md` §1e.

### Pendente do stakeholder (consolidado — SM + QA + PO, uma lista só)

**Aprovado e aplicado pelo stakeholder em 25/09/2026** (sessão principal, em nome dele), com o texto abaixo — os dois itens saem de `note.md` (Abertas), que volta a ficar vazia:

| Arquivo | Mudança |
|---|---|
| `agents/operator.md` | `tools:` ganha `mcp__claude-in-chrome`; item **8** do contrato — cenário de navegador em lote (R30) roda por Claude in Chrome, uma linha por cenário no relatório; sem extensão, `inconclusivo — sem ferramenta` |
| `agents/quality-assurance.md` | `tools:` ganha `mcp__claude-in-chrome`; parágrafo novo — cenário isolado roda no próprio QA, grupo/suíte inteira vai ao `operator` (R28); sem extensão conectada na sessão, ⚠️ **não executado — sem ferramenta** |
| `commands/qa.md` | `argument-hint` e corpo ganham `scenarios create` (povoa a suíte a partir do SDD + protótipo) e `scenarios run <SC-nnn\|grupo\|all>` (isolado no QA; grupo/`all` no `operator`), roteando GAP por R30 |
| `roles/quality-assurance/{README.md,templates/scenario.md,templates/scenarios-index.md}` (QA) | "sem ferramenta no card" → "extensão não conectada na sessão"; Roteiro por modo aponta os dois modos novos. Evidência: `Select-String "ferramenta.{0,40}(não existe\|não tem\|não carrego\|fora do meu alcance)"` → 0 (era 4) |

**Condição inalterada, causa diferente:** o card tem a ferramenta; sem a extensão conectada, o resultado segue ⚠️ não executado — sem ferramenta.

**Teto (R17):** bloco `## v3.32`, `[IO.File]::ReadAllText` UTF-8, medido em 25/09/2026 — **12.718 B**, sob 12,5 KB (3 papéis).

---

---

## v3.31 — QA passa a cobrir aderência de execução, não só o standard; `/arc comply` sai do ciclo; `cycle sprint` deixa de ser "proposta" (SM) — 23/09/2026

**Instrução** (stakeholder, `/review`, três decisões): **(1)** `workflow.md`:53 dizia que `cycle sprint` "é proposta ao stakeholder, não aplicada", mas `commands/team.md`:60–84 já o implementa — corrigir sem duplicar o comando. **(2)** "o QA é quem executa essa tarefa usando o plano definido pelo Arquiteto, e isso é importante para evitar o consumo pelo Arquiteto, que custa muito mais" — a verificação de aderência de execução ao plano passa à frente 2 do QA, ao lado da completude/correção do standard que ela já cobria; `/arc comply` sai do ciclo e da rota de volta, só sobrevive como exceção pedida pelo stakeholder. **(3)** "Adicionar como uma tarefa do sprint a ser executada pelo QA ao fim de cada tarefa executada pelo DEV" — Task não fecha sem essa dupla checagem.

**Classificação:** obsolescência de fluxo (item 1) + fluxo, com reatribuição de responsabilidade entre papéis (item 2) + reforço de gate existente, sem regra nova (item 3). **Rodada de três papéis aplicando na própria mão** (SM em `workflow.md`/`artifact-ownership.md`; Arquiteto em `roles/architect/`, `standards/` e `roles/developer/` — R16/v1.3; QA em `roles/quality-assurance/`) — as três aplicações datam do mesmo `/review` de 23/09/2026 e compõem uma entrada só (R17, precedente v3.25: a unidade é a decisão, não o papel). Barreira aplicável: **12,5 KB** (10 KB + 2,5 KB pelo terceiro papel).

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `workflow.md` | §2a, fecho da cadeia (linha do `cycle`) | "Escopo de sprint do `cycle`… é **proposta ao stakeholder**, não aplicada" → `cycle sprint` está **implementado** em `commands/team.md`, sem duplicar o conteúdo do comando |
| `workflow.md` | §2a, etapa 7 (Validação) | Saída passa a citar, sempre, a checagem de aderência de execução **e** de standard, na mesma invocação |
| `workflow.md` | **§4a reescrita** — título e corpo | De "`/arc comply` × frente 2, objetos diferentes" para "Aderência de execução e de standard — as duas, na frente 2 do QA": dois objetos no mesmo veredito, motivo de custo, rota de volta por tipo de defeito (execução → dev direto; defeito do plano → GAP ao Arquiteto **e** achado de processo, rota dupla), `/arc comply` fora do ciclo, verificação do SM com as **duas tabelas** obrigatórias |
| `workflow.md` | §4a-i (DoD da Task) | Bullet novo: frente 2 cobre os dois objetos; Task não fecha sem os dois |
| `workflow.md` | §8 (gates) | Linha do gate de standard vira "aderência de execução **e** standard, as duas, na mesma frente 2"; frase de abertura do §8 ganha "aderência de execução" ao lado de "standard" |
| `artifact-ownership.md` | §3, "Conflitos comuns" | Linha do `/arc comply` reescrita: a tabela passo × conforme não é redundante — é o objeto 1, obrigatório, desde que o `/arc comply` saiu do ciclo |

### Por quê

`/arc comply` cobria a aderência de execução por **autoconferência do próprio autor do plano**, sob demanda, nunca garantida em toda Task. Motivo do stakeholder: **custo** — o Arquiteto é o papel mais caro do time (§5c), e reexecutar Task a Task uma comparação mecânica contra um documento já escrito não exige o julgamento de desenho que só ele tem. O QA já fazia o objeto 2 (completude do standard) de forma independente desde a v2.4; a mesma independência passa a cobrir o objeto 1, sem papel novo — mesma leitura do plano e do código, uma pergunta a mais na mesma frente. Item 1 fecha obsolescência simples: `workflow.md` descrevia `cycle sprint` como não implementado quando `commands/team.md` já o executa.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **QA** | Frente 2 de `/qa <Task>` traz **duas tabelas sempre** — passo × conforme e seção exigida × citada — em vez de só a segunda; roda **ao fim de toda Task**, não sob demanda |
| **Arquiteto** | Deixa de rodar `/arc comply` no ciclo ou como rota de volta padrão; só a pedido nomeado do stakeholder |
| **Dev** | Achado de aderência de execução volta **direto** por `/dev resume`, sem Arquiteto |
| **SM** | Verifica as duas tabelas da frente 2; trata `cycle sprint` como implementado |

### Conflitos

- R16 (dono editorial do Arquiteto sobre `standards/`) — sem conflito: muda quem confere a execução do plano, não o dono do standard.
- Independência da frente 2 desde a v2.4 ("autor não audita a própria omissão") — sem conflito, reforça: o QA, não-autor do plano, herda o objeto 1.

### Como saberemos que funcionou

Próximo veredito de frente 2 traz as duas tabelas, sempre; próximo achado de aderência de execução é resolvido por `/dev resume` sem uma chamada de `/arc comply` no meio; nenhum relatório de `/team cycle sprint` trata o modo como "ainda não implementado".

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `proposta ao stakeholder.{0,20}não aplicada` em `workflow.md` | 0 — única ocorrência reescrita para "implementado", coerente com `commands/team.md`:60-84 | ✅ |
| Substituição de padrão | `comply` em `workflow.md` e `artifact-ownership.md` | 2, ambas novas e coerentes: nenhuma sobra dizendo que ele ainda roda no ciclo | ✅ |
| Coerência (leitura) | §2a etapa 7, §4a-i, §8, §4a lidos lado a lado | os quatro concordam: frente 2 cobre os dois objetos, sempre, Task não fecha sem eles | ✅ |
| Contagem | `^### R\d+\.` em `working-rules.md` | 29·29, sem mudança — nenhuma regra nova | ✅ |
| Arquivamento (teto 3) | bloco `v3.28` relocado, `Compare-Object` UTF-8 | 0 diferenças; índice com a linha nova | ✅ |
| Teto de entrada (R17), consolidado | bloco `## v3.31` inteiro (SM + Arquiteto + QA), `[IO.File]::ReadAllText` UTF-8; rodada de **3 papéis** → barreira 12,5 KB | **≈12,3 KB**, sob a barreira, medido depois de consolidar as 3 aplicações numa entrada só (nota: esta própria linha altera o total em poucas dezenas de bytes; valor final confirmado no relatório do `/review`) | ✅ |

*(Pendente do stakeholder desta entrada: consolidado ao final, depois das aplicações do Arquiteto e do QA — uma lista só, sem repetir `arquivo:linha`.)*

### Aplicação do Arquiteto (`/review`, 23/09/2026) — `roles/architect/` · `standards/` · `roles/developer/`

| Documento | Mudança |
|---|---|
| `roles/architect/README.md` | "Responde por" sem "aderência arquitetural"; `/arc question` item 3 e §Bloqueio apontam §4a; seção `/arc comply` vira "Aderência do código ao plano — não é minha" (exceção a pedido do stakeholder); bullet novo em "Como sei": plano conferível sem julgamento de desenho |
| `roles/architect/skills.md` | §2: linha "Conferência" no raso × bom; §12: "auditoria de aderência pedida pelo stakeholder"; §13: linha `/arc comply` removida |
| `templates/implementation-plan.md` | Campo **Conferência** por passo (+ exemplo) e regra 13 — dele sai a tabela passo × conforme do QA |
| `templates/compliance-review.md` | Mantido, **só exceção**: rotas (a)/(b) e modo leve da rota de volta saem; cabeçalho exige o pedido do stakeholder |
| `standards/implementation-principles.md` §7 | Linhas 5 e 13: verificação passa à frente 2 do QA, consequência "Task volta ao dev" |
| `roles/developer/` | README passo 7 (achado de execução volta direto por `/dev resume`); `skills.md` §6 e `delivery-report.md` sem citar o Arquiteto como revisor |

**Evidência (R19):** `comply` em `roles/architect/`, `standards/`, `roles/developer/` → 3, todas a exceção; zero em `standards/` e `roles/developer/`.

### Aplicação do QA (`/review`, 23/09/2026) — `roles/quality-assurance/`

| Documento | Mudança |
|---|---|
| `README.md` | Frente 2 reescrita: **objeto 1** (execução — critério é o campo **Conferência** do plano, R13) ao lado do **objeto 2** (standard); degrau 1 da escada sem `/arc comply` |
| `skills.md` §2 | Tabela "passo × conforme" usa a **Conferência** como critério; leitura eficiente (plano + diff, uma vez cada); comparação pesada delegável ao `operator` (R28); passo inconferível vira 🔺 GAP |
| `skills.md` §10 | Rota da omissão/citação errada de standard corrigida para a **dupla** (🔺 GAP → `/arc question` **e** achado de processo → `/review`) |
| `templates/verdict.md` | Sub-tabela **"passo × conforme"** (objeto 1) ao lado de **"seção exigida × citada"** (objeto 2); regra nova: frente 2 sem as duas tabelas é achado de processo |

**Achado corrigido pelo QA:** `README.md`/`skills.md` roteavam omissão/citação errada **só** para `/review`, sem GAP. Corrigido para a rota dupla.

**Evidência (R19):** `comply` em `roles/quality-assurance/` → 2, ambas explicativas, zero como mecanismo vigente. Tabelas e rotas dos 4 documentos concordam entre si.

### Curadoria do SM — §4a não reunia a rota dupla num lugar só

Achado: "Rota de volta" nomeava **um** destino para "Defeito do plano" (Arquiteto, GAP); o resumo de estados do objeto 2 nomeava os mesmos dois estados só como "achado de processo" — nenhuma das duas, sozinha, registrava os **dois** destinos que o QA já implementava. **Corrigido no normativo:** as duas linhas de `workflow.md` §4a agora nomeiam os dois destinos juntos; o texto do QA já estava certo e não mudou.

**Evidência (R19):** as duas linhas de `workflow.md` §4a citam GAP **e** achado de processo juntos; nenhuma tabela resta com destino único.

### Pendente do stakeholder (consolidado — SM + Arquiteto + QA, uma lista só)

**Aplicado pelo stakeholder em 23/09/2026** (autorizou na mesma sessão), com o texto abaixo — inclusive o bump para `3.31.0` e a entrada no `CHANGELOG.md`. A verificação final achou mais uma sobra, fora da lista e também aplicada: `agents/architect.md` (item 4 de Responsabilidades e `description`) ainda mandava o Arquiteto revisar aderência "sob demanda, por sua iniciativa"; e a `description` de `agents/quality-assurance.md` passou a nomear a aderência ao Plano de Implementação:

| Arquivo:linha | Hoje (resumo) | Proposta (texto pronto) |
|---|---|---|
| `commands/team.md`:82 | comply "sob demanda" antes do `/dev resume` | "devolva os achados conforme a rota do próprio veredito — aderência de execução vai **direto** a `/dev resume <ID>`; defeito do plano vai a `/arc question` **e** entra como achado de processo na fila do `/review`; defeito do standard só à fila do `/review`. `/arc comply` **não** roda neste ciclo: só como exceção pedida nomeadamente pelo stakeholder (`workflow.md` §4a)" |
| `commands/qa.md`:30 | mesma rota antiga | "achado de aderência de execução (objeto 1) → `/dev resume <ID>`, direto; achado de defeito do plano (objeto 2) → `/arc question` **e** achado de processo à fila do `/review`; defeito do standard → só fila do `/review`. `/arc comply` não entra nesta escada — só roda como exceção pedida nomeadamente pelo stakeholder" |
| `commands/arc.md`:16 | comply "sob demanda", rota de volta de achado ⚠️/❌ | "**Só roda como exceção explícita, pedida nomeadamente pelo stakeholder** — não é etapa do ciclo nem rota de volta de achado de aderência (isso é da frente 2 do `/qa`, `workflow.md` §4a)" |
| `agents/scrum-master.md`:41 | "a frente 2 existe apesar do `/arc comply`" | "a frente 2 do QA cobre sozinha a aderência de execução e a de standard, sem o Arquiteto" |
| `README.md`:115 | sem marcar a restrição | acrescentar, no parêntese: "(aderência do código ao plano, **só como exceção pedida pelo stakeholder** — a frente 2 do `/qa` cobre isso em toda Task)" |
| `README.md`:105 · `how-to.md`:66 | listam `comply` como modo | **sem correção** — o modo continua existindo, só como exceção; nome de modo é cross-reference já coberta pela curadoria do SM |
| `.claude-plugin/plugin.json` · banner do `README.md` · topo do `CHANGELOG.md` | `3.30.0` | bump para `3.31.0` (par com este `vX.Y`, R18); `CHANGELOG.md`: "## v3.31.0 — QA cobre aderência de execução e de standard na mesma frente 2; `/arc comply` vira exceção pedida pelo stakeholder. Branch: `feat/v3.31.0` a partir de `develop`. Verificar: `/qa <Task>` produz as duas tabelas sempre; ver `process-changelog.md` v3.31." |

**Resolvido nesta rodada, fora da lista acima** (dentro do alcance do SM, sem esperar o stakeholder): `roles/scrum-master/templates/project-context.md`:113 ganhou o mesmo qualificador *(exceção pedida pelo stakeholder)* ao lado de `comply <T-ID>`. `CHANGELOG.md`:72 é entrada histórica de uma versão anterior — R17 não reescreve entrada antiga, e o texto ali já se referia ao comportamento da época; não é sobra desta rodada.

---

## v3.30 — Checkpoint de sessão entre fases heterogêneas (R29 nova); item de `note.md` sobre build em background fechado por já estar coberto (R28); sequenciamento de branch do projeto-cliente fechado por estar fora do alcance (SM) — 22/09/2026

**Instrução** (`/review note`, item único de `note.md` — relatório da sessão garden-management, 21/09, três sugestões de melhoria de processo): (1) fechar a sessão/`/clear` entre fases heterogêneas de uma mesma sessão (triagem+correção verde → build nativo/release), para a fase seguinte não pagar pelo histórico de debug morto; (2) build do Docker em background via `run_in_background`, não polling em primeiro plano; (3) merge/rebase da branch de trabalho antes de abrir a branch de correção, para não conflitar com outra branch nos arquivos de rastreamento de dono único.

**Classificação:** regra de trabalho (**R29** nova) + achado de processo fechado sem alteração normativa (item 2, já coberto por R28/v3.29) + item fora do alcance do `/review` (item 3, convenção de git do projeto-cliente) + curadoria de coerência de referência cruzada (contagem de regras desatualizada em `agents/scrum-master.md` e `README.md`, achada nesta rodada). Rodada de **um papel** (SM) — barreira aplicável: 10 KB.

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | R29 nova (Bloco A — Eficiência, após R28) | Sessão que atravessa fases de natureza diferente fecha ou `/clear` no fim da fase que chegou a um estado verde, antes de abrir a fase seguinte — a fase seguinte parte do estado do repositório, não do histórico de turnos |
| `working-rules.md` | "Como o SM aplica" (lista de regras binárias) | R29 entra na lista, ao lado de R28 |
| `working-rules.md` | "Resumo em uma tela" | Linha nova: `R29 · Fase heterogênea começa em sessão nova · Eficiência` |
| `workflow.md` | §2a (fecho da cadeia) | Cross-reference: fila de correções que chega a verde antes de uma fase de natureza diferente (ex.: §5d) aciona R29 |
| `workflow.md` | §5d, abertura do "Ciclo de uma entrega" | Cross-reference: checkpoint de sessão (R29) antes do passo 1, quando a entrega vem de uma fase de triagem+implementação que acabou de fechar verde |
| `agents/scrum-master.md` | linha 45 (contagem de regras) | "As 25 regras… método R13-R25" → "As 29 regras… eficiência R1-R6 e R28-R29… método R13-R27" — achado de coerência de referência cruzada, defasado desde antes da v3.27; corrigido sob a exceção de curadoria do SM (`review-contract.md` §Limites) |
| `README.md` (raiz) | linha 181 | Mesma contagem, mesmo achado, mesma correção |
| `note.md` | Abertas | Os três itens saem da fila — item tratado sai de `note.md` e passa a viver só aqui (mesma convenção do homônimo `.team-project/note.md`, `artifact-ownership.md` §1b) |

### Por quê

O relatório de origem (sessão garden-management, 21/09, `ad367987`) mediu uma sessão contínua de 911 linhas / 360 turnos / 86M tokens, sem nenhum `/clear` entre quatro fases de natureza diferente — triagem, implementação, build nativo travado e resolução de conflito de merge —, com `cache_read` crescendo de 25K tokens no turno 1 a 363K no turno 360 só pelo reenvio do histórico acumulado a cada turno: a fase de release pagou pelo histórico inteiro das três fases anteriores. Nenhuma regra vigente cobria proativamente esse corte — R5 trata de interrupção não planejada, R3 trata de releitura incremental **dentro** do mesmo tópico, nenhuma das duas prescreve fechar a sessão numa fronteira de fase planejada. R29 fecha essa lacuna. Os outros dois achados do mesmo relatório não geraram regra: o padrão de build travado com polling manual em primeiro plano já é resolvido, de forma mais forte que a proposta (delegação inteira ao `operator`, sem polling algum), pela R28 aplicada na v3.29 — a sessão relatada rodou antes dessa correção existir; e o sequenciamento de branch git do projeto-cliente não é um objeto que este plugin governa (`review-contract.md` §Limites: `/review` não altera `.team-project/`, o código, o quadro nem o backlog — só o processo do plugin).

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **Quem orquestra** (qualquer sessão que conduz Task/correção seguida de build/release) | Fecha ou `/clear` a sessão na fronteira entre uma fase que fechou verde e uma fase de natureza diferente, em vez de manter tudo numa janela de contexto só |
| **SM** | Verifica R29 pela ausência de diagnóstico/GAP de fase já fechada no relatório da fase seguinte, e pelo bloco de invocação novo em `consumption.md` quando o projeto o registra |

### Conflitos

Nenhum real. Avaliei tensão com R3 (releitura incremental depende de sessão persistente para retomada de subagente via `ListAgents`/`SendMessage`) — não é conflito: R3 otimiza releitura **dentro do mesmo tópico**; R29 corta exatamente na fronteira em que o tópico muda de natureza, onde o benefício de retomada já é baixo. As duas se complementam.

### Como saberemos que funcionou

Próximo relatório de uma fase de natureza diferente da anterior (ex.: entrada de `CHANGELOG.md`/branch de uma entrega) não cita diagnóstico específico de uma fase já fechada verde. Indicador auxiliar, quando o projeto registra consumo: a transição de fase aparece como bloco de invocação novo em `sprints/<n>/consumption.md`, não como continuação do mesmo turno acumulado.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `^### R\d+\.` / `^\| R\d+ \|` em `working-rules.md` | 29·29 (era 28·28) — R29 é a única regra nova; sem colisão de número (R1…R28 já ocupados, confirmado por leitura antes de numerar) | ✅ |
| Substituição de padrão | `R29` em `workflow.md` | 2 ocorrências, ambas nas notas de cross-reference (§2a e §5d), lidas no contexto — coerentes com o corpo da regra em `working-rules.md` | ✅ |
| Substituição de padrão (curadoria) | `25 regras\|R13-R25` em toda a RAIZ | 2 ocorrências achadas (`agents/scrum-master.md`, `README.md` raiz), as duas corrigidas; 0 depois. As duas ocorrências novas (`29 regras`) lidas no contexto, coerentes com a contagem real (8 Eficiência + 6 Qualidade + 15 Método = 29) | ✅ |
| Extração/remoção | `note.md`, linhas antes/depois | 30 → 7 linhas; os três itens saem por inteiro, sem arquivo-espelho em `note.md` (mesma convenção do homônimo do PO) — o registro sobrevive só aqui, no changelog | ✅ |
| Arquivamento (teto 3) | bloco `v3.27` relocado, `Compare-Object` UTF‑8 | 0 diferenças; índice de arquivadas com a linha nova | ✅ |
| Teto de entrada (R17) | bloco `## v3.30`, `[IO.File]::ReadAllText` UTF‑8 explícito; rodada de **um papel** → barreira 10 KB | **7.454 B (7,28 KB)**, sob a barreira | ✅ |

### Pendente do stakeholder

Nenhuma decisão pendente. `agents/scrum-master.md` foi tocado só na contagem de regras — cabe na exceção de coerência de referência cruzada do SM (`review-contract.md` §Limites), não é mudança de comportamento de agente; ainda assim, **qualquer edição em `agents/*.md` só entra em vigor depois de reiniciar a sessão**, e a mudança só chega a outros projetos depois de `git push` + `claude plugin marketplace update team` + `claude plugin update team@team`.

---

## v3.29 — R28 troca o mecanismo impossível pelo implementável (arquivo na origem + agente `operator`); R26 aceita medição do `operator`; agente conta sobe a 7 (SM + PO + Arquiteto + QA + UX) — 21/09/2026

**Instrução** (stakeholder, sobre a v3.28 recém-aplicada): R28 mandava "descartar do próprio contexto" um log que já tinha sido recebido por inteiro — mecanismo que nenhum papel consegue executar, porque o histórico da conversa já reteve os tokens antes de qualquer decisão de descarte. A correção troca o mecanismo por **redirecionamento de saída para arquivo na origem** e **delegação da execução pesada ao novo agente `operator`** (aplicado pelo stakeholder nesta mesma versão, fora deste alcance); R26(i) recebe emenda para aceitar a medição do `operator` como a medição que a regra exige; `workflow.md` e os guias de raiz são realinhados.

**Classificação:** regra de trabalho (**R28** reescrita; **R26** emendada) + curadoria de coerência de referência cruzada (`workflow.md`, `how-to.md`, `replicate-in-new-project.md`, `README.md`, `agents/architect.md`) + achado de processo roteado (a delegação de R28 aos `skills.md` de Arquiteto/QA/Dev, prevista desde a v3.28) + modelo do PO alinhado (`acceptance.md`). **Rodada de 6 papéis** — SM, PO, Arquiteto, QA, UX aplicaram com a própria mão; o **Dev entra como papel movido à parte**, porque o Arquiteto aplicou em `roles/developer/*` no lugar dele (R16 · v1.3), e é cobrado como os cinco — barreira: **20 KB (teto absoluto)**, ver nota de racional em R17 (v3.29).

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | R28 (corpo) | Mecanismo trocado: saída longa vai para arquivo na origem (`comando *> arquivo.log`), só o trecho decisivo volta ao contexto; execução pesada delegada ao agente `operator`; log em `.team-project/operator/<sprint>/<job>/`, retido durante o sprint e podado após o aceite do PO; relatório exige **trecho e ponteiro**, nunca um sozinho; lista de papéis que detalham a mecânica no próprio `skills.md` ganha **UX** |
| `working-rules.md` | R28 (Evita / SM verifica / título / "Resumo em uma tela") | Reescritos para o novo mecanismo; título passa a "Saída pesada de build/teste/lint vai para arquivo na origem, e a execução pesada é delegada ao `operator`" |
| `working-rules.md` | "Como o SM aplica" (lista de regras binárias) | R28 entra na lista — fora dela por lapso da v3.28 |
| `working-rules.md` | R26 (i) | Emenda: medição do `operator` vale como a medição que a regra exige, se trouxer comando, código de saída, versões e caminho do log bruto; caduca se a toolchain declarada mudar de arquivo, ou o log sumir do caminho; veredito **inconclusivo** nunca vale |
| `working-rules.md` | R26 (SM verifica) | "comando e saída, não afirmação" → "...próprias ou do `operator`, com o caminho do log bruto — nunca afirmação" |
| `workflow.md` | §8, linha do gate de R26 | Mesmo texto alinhado |
| `how-to.md` · `replicate-in-new-project.md` · `README.md` (raiz) | contagem de agentes | "6 agentes"/"6 agents" → "7" nos três lugares — `README.md:241` era achado extra, fora da lista original (evidência R19) |
| `roles/architect/skills.md` | **§14** (nova) | Delegação de R28: o que extrair por tipo de verificação, o que delegar ao `operator`, os **quatro gatilhos** de aprofundamento, a forma trecho + ponteiro |
| `roles/architect/README.md` | `/arc plan` p.1 · spike · indicadores | R26(i) alinhada ao "plano inteiro"; spike passa de três a **quatro** obrigações (§11–§14); indicador novo de execução nunca inline |
| `roles/architect/templates/` | `implementation-plan.md` §3 · `compliance-review.md` §2 | §3 aceita medição do `operator`, ganha coluna **Log bruto**; comply exige trecho **e** caminho |
| `roles/developer/` | `skills.md` §6 · `README.md` | Execução pesada ao `operator` (inline só como exceção **declarada, com motivo**); build de fim de passo redirecionado; tabela do trecho por comando (aplicado pelo Arquiteto — o dev não edita o próprio normativo) |
| `roles/developer/skills.md` | §6 (fecho do achado) | Os quatro gatilhos, texto idêntico a Arquiteto §14/QA §2/UX §10; gatilho sem explicação = 🔺 GAP ao Arquiteto; exceção de execução inline passa a apontar R28 em vez de redeclará-la |
| `roles/developer/templates/delivery-report.md` | Verificação | Bloco `comando → saída real` vira tabela **Comando · Código de saída · Trecho decisivo · Log bruto** |
| `standards/implementation-principles.md` · `implementation-guide.md` | §5.4 (nota nova), §5.6 P6, §7 #21 · §9 | Explícito que **trecho + ponteiro** satisfaz "saída real"; piso inalterado (código de saída ≠ 0, Arquiteto dono editorial — R16) |
| `roles/product-owner/templates/acceptance.md` | regra de História sob orçamento de desempenho | "saída real do comando de carga" → "trecho decisivo **e** ponteiro do log em `.team-project/operator/<sprint>/<job>/`"; regra nova: ponteiro que não resolve = "não exercitado" (rejeição), nunca reexecutado por conta própria |
| `roles/user-experience/skills.md` | §10, subseção "Delegar a execução..." | O que extrair do harness; harness delegado ao `operator`, veredito continua do UX; trecho **e** ponteiro; os quatro gatilhos; `inconclusivo` = não exercitada. Alcance: só o harness (4 dos 6 modos do `/ux` não executam nada) |
| `roles/user-experience/templates/` · `deliverables/prototype/README.md` | fichas · `verification-log.md` · checklist do ① | Colunas **O que falhou (trecho)** e **Log bruto** na tabela append-only; ① passa a exigir "exercitado, com trecho + ponteiro" (incoerência com o ③, que já exigia) |
| `working-rules.md` | R17 (corpo + nota de racional nova) | **Curadoria (SM):** ganha a frase que resolve "papel movido" pelo documento que mudou, não por quem editou — e uma nota de racional (v3.29) que fixa a contagem desta própria rodada em 6 papéis |
| `working-rules.md` | R28 (corpo + SM verifica) | **Curadoria (SM):** log ganha o segmento `.../operator/pre-sprint/<job>/` para verificação anterior ao sprint 1 (onboarding, `brainstorm`, harness do ①, baseline do QA); retenção ancorada no fechamento da cerimônia; a exceção do dev sobe do `skills.md` para o próprio R28 — depois removida, ver "Conflitos" |
| `agents/architect.md` | linha 67 | "skills §11–§13" → "§11–§14": só a contagem cabe na exceção de coerência de referência cruzada do SM; a cláusula de delegação ao `operator` na mesma linha é obrigação nova de comportamento de agente, que entrou por autorização do stakeholder, não pela exceção — ver "Conflitos" |
| `working-rules.md` | R28 (corpo + SM verifica) | **Curadoria (SM), aprovada pelo stakeholder:** os quatro gatilhos viram **lista canônica em R28**; cada `skills.md` passa a **apontar** para ela em vez de redeclará-la — corte feito nesta mesma rodada, pelos papéis donos, linhas abaixo |
| `roles/architect/skills.md` | §14 | Corte do texto que redeclarava os quatro gatilhos (**−7 linhas**), substituído por ponteiro a R28 |
| `roles/developer/skills.md` | §6 | Mesmo corte (**−4 linhas**), aplicado pelo Arquiteto (R16 · v1.3) |
| `roles/quality-assurance/skills.md` | §2 | Mesmo corte (**−4 linhas**); achado do QA: **quinta** redeclaração em `verdict.md:59` — corrigida junto |
| `roles/user-experience/skills.md` | §10 | Mesmo corte; achado do UX: redação já divergente antes do corte — ver "Conflitos" |
| `agents/operator.md` | corpo | Corrigido pela sessão principal, por autorização do stakeholder — redeclarava a mesma lista |

### Por quê

R28 (v3.28) descrevia um mecanismo que nenhum agente consegue executar: uma vez que uma chamada de ferramenta devolve texto, ele já está no histórico da conversa — "descartar do próprio contexto" não é ação disponível a quem opera dentro dele. A metade cumprível (o *relatório* citar só o trecho) já vinha sendo cumprida, e por isso o custo da sessão medida (~303M tokens, 20 subagentes, 59–70 chamadas PowerShell por subagente, Arquiteto respondendo pela maior fatia) continuou alto: podar o relatório não evita que o log inteiro entre e permaneça no contexto de quem o rodou. A correção ataca a causa: o que nunca entra no contexto não precisa ser descartado dele, e a execução mais cara passa a ser trabalho do `operator`, lido por quem decide em vez de reexecutado por ele. A emenda de R26 é consequência direta — sem ela, o `operator` seria ilegal pelo próprio processo. A curadoria fechou dois furos que só apareceram depois de os cinco papéis aplicarem: verificação que roda **antes de existir sprint 1** não tinha `<sprint>` para preencher (achado do UX, endossado pelo Arquiteto), e o dev **não tinha ferramenta** para acionar o `operator` — a mesma classe de mecanismo impossível que motivou esta rodada inteira, achada num canto que R28 ainda não cobria. Essa segunda lacuna fechou de dois lados na mesma janela: o stakeholder deu ao dev a ferramenta `Agent`, e a exceção que a hospedava saiu de R28 nesta consolidação (ver "Conflitos").

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| Arquiteto | Não roda mais build/teste/lint pesado inline: delega ao `operator`, lê trecho + ponteiro; medição de ambiente de R26 pode vir do `operator` |
| QA | Mesma delegação; audita o relatório do dev pelo ponteiro do log do `operator` |
| Dev | Mesma delegação, mesma régua de trecho + ponteiro. **A exceção estrutural que existia para ele caducou nesta versão** — ganhou a ferramenta `Agent` e sai de R28 |
| UX | Passa a detalhar, no próprio `skills.md`, o que extrair do harness antes de descartar o log; só o harness muda — os modos que não executam nada seguem iguais |
| PO | Confere a saída de carga do `operator` na Sprint Review, pelo mesmo ponteiro que o QA auditou |
| SM | Verifica trecho + ponteiro sempre juntos, delegação efetiva, os quatro campos da medição do `operator`, e o caminho `pre-sprint/`; a exceção do dev **saiu do escopo de verificação** |

### Conflitos

- Delegação de R28 aos `skills.md` de Arquiteto/QA/Dev, pendente desde a v3.28 — **resolvida** (Arquiteto §14, QA §2, UX §10, Dev via Arquiteto).
- Exceção do dev (sem ferramenta para o `operator`) subiu a R28 nesta curadoria, por ser estrutural — depois, na mesma janela, o stakeholder deu a `agents/developer.md` a ferramenta `Agent`. A condição de caducidade que o próprio R28 previa ("some no dia em que o agente ganhar a ferramenta") se cumpriu. **Decisão: a exceção sai de R28** — corpo da regra e "SM verifica" reescritos, dev tratado como qualquer outro papel.
- R28 fixava `.team-project/operator/<sprint>/<job>/` sem cobrir verificação anterior ao sprint 1 (① protótipo funcional, onboarding, baseline do QA) — achado do UX, endossado pelo Arquiteto — **resolvido**: R28 ganha o segmento `pre-sprint/`.
- `roles/developer/skills.md` §6 não lista os quatro gatilhos de aprofundamento que Arquiteto §14 / QA §2 / UX §10 trazem — inconsistência entre papéis, achada na curadoria. **Roteada ao Arquiteto** (dono da aplicação no normativo do dev, R16 · v1.3) e **fechada** por ele nesta mesma versão.
- `agents/architect.md:67`: a contagem (§11–§13 → §11–§14) cabe na exceção de coerência de referência cruzada do SM, legítima. **A cláusula de delegação ao `operator` na mesma linha é obrigação nova de comportamento de agente — a exceção nunca cobre isso.** Entrou por autorização do stakeholder (parte C), não pela caneta do SM; o estado final é legítimo, mas o registro original desta entrada atribuía as duas coisas à mesma exceção, o que era falso. Corrigido aqui, não apagado.
- `roles/developer/skills.md:45` citava, com redação própria, "a exceção estrutural que o próprio R28 declara para o dev" — sem referente, depois de R28 removê-la. **Roteado ao Arquiteto** (dono da aplicação em `roles/developer/*`, R16 · v1.3) e **fechado** por ele nesta mesma versão: o dev delega como qualquer outro papel, sem via alternativa.
- A redação do UX em §10, antes do corte, já trazia glosa própria no item "Os totalizadores" ("telas percorridas ≠ telas do escopo declarado") que nenhum outro `skills.md` tinha — divergência de redação **já em curso**, não risco hipotético; é a evidência de por que R28 precisava da lista canônica. Achado permanente, não deliberação.

### Como saberemos que funcionou

Próxima verificação pesada mostra o comando delegado ao `operator` no relatório, com trecho extraído e ponteiro — não dezenas de chamadas PowerShell inline no mesmo subagente. Indicador: contagem de chamadas PowerShell por subagente de Arquiteto/QA/Dev no relatório de consumo do sprint cai da faixa observada no incidente (59–70). Indicador auxiliar: próxima verificação anterior ao sprint 1 grava o log em `.../operator/pre-sprint/<job>/` sem inventar caminho ad hoc; próxima entrega do dev delega ao `operator` sem invocar exceção — a via já não existe.

### Evidência (R19)

| Papel | Classe | Comando | Saída | Ok? |
|---|---|---|---|---|
| SM | Substituição | `descarta o restante\|do próprio contexto` na RAIZ | 2, ambas históricas: R28 cita o mecanismo abandonado entre aspas (explicação, não resíduo); `v3.28` é entrada antiga, não reescrita (R17) | ✅ |
| SM | Substituição | `comando e saída, não afirmação` na RAIZ | 0 — só a frase de R26 mudou, nenhum outro documento a repetia | ✅ |
| SM | Substituição | `6 agentes\|6 agents` fora de changelogs | achado extra em `README.md:241` fora da lista original, corrigido nesta rodada; 0 depois nos três guias | ✅ |
| SM | Contagem | `^### R\d+\.` em `working-rules.md`, antes/depois da curadoria | 28→28 (corpo de R28 reescrito na v3.29; R17 ganhou frase + nota de racional, sem regra nova) | ✅ |
| SM | Arquivamento | bloco `v3.26` relocado, `Compare-Object` UTF-8 | 0 diferenças | ✅ |
| SM | Substituição (curadoria) | `operator/<sprint>/<job>` em `working-rules.md` (R28) | 3 ocorrências, todas coerentes: 1 mantém o caso de sprint, 2 novas citam `pre-sprint/<job>/` ao lado, sem contradição | ✅ |
| SM | Coerência (curadoria) | `agents/architect.md:67` × `architect/README.md:89` × `architect/skills.md` §14 | os três concordam: quatro obrigações, §11–§14 | ✅ |
| PO | Substituição | `saída real.{0,5}do comando de carga` na RAIZ | 0 — única ocorrência (`acceptance.md:40`) virou trecho+ponteiro; ganhou a regra do ponteiro que não resolve | ✅ |
| PO | Coerência | `product-owner/README.md:84` e `requirement.md:34`/`122` ao lado de `acceptance.md:40` | nenhum precisou de edição — sem conflito | ✅ |
| QA | Substituição | `colar a saída` em `roles/quality-assurance/` | 0 — única ocorrência (`README.md:65`) reescrita para citar a delegação | ✅ |
| QA | Substituição | `<saída real>` isolado em `verdict.md`/`evidence.md` | 0 — os dois campos passam a exigir trecho + ponteiro, régua de R7 mantida | ✅ |
| QA | Extração | `skills.md`: contagem de seções antes/depois | 11→12 (nova §2; 2–11 renumeradas p/ 3–12, sem lacuna) | ✅ |
| QA | Extração | `verdict.md`/`evidence.md`: linhas antes/depois | 67→70 · 47→49 (campo de log bruto novo em ambos) | ✅ |
| UX | Substituição | `As duas disciplinas` na RAIZ | 1, histórica (`process-changelog-archive.md:1210`, v3.8, R17 não reescreve); `skills.md` §10 já fala em três disciplinas | ✅ |
| UX | Substituição | `**Checkpoint:**\|**Log bruto` nos dois modelos de protótipo | 4 ocorrências, pareadas e idênticas em forma | ✅ |
| UX | Contagem | colunas da tabela append-only de `verification-log.md` | 8·8·8 — as duas colunas novas entram sem desalinhar | ✅ |
| UX | Extração | `git diff --numstat` no alcance UX (5 arquivos) | +43/−8, nenhuma remoção de conteúdo vigente | ✅ |
| Arquiteto | Substituição | `primeiro passo` no alcance (architect + developer + standards) | 0 no alcance; 1 fora — `agents/architect.md:38`, relatado, não corrigido (é regra de comportamento de agente, não coerência de referência) | ✅ |
| Arquiteto | Contagem | `^## \d+\.` em `architect/skills.md`; contagem citada em `README.md:89` | 13→14; README passa de "três...§11–§13" a "quatro...§11–§14" | ✅ |
| Arquiteto | Substituição | `colad\|cola a saída\|...` em `roles/developer/` + `roles/architect/` | 0 como obrigação (2 reescritas); 2 restantes são a proibição nova, lidas no contexto | ✅ |
| Arquiteto | Extração | `git diff --numstat` no alcance + `delivery-report.md` | +118/−41 em 9 arquivos, sem remoção de obrigação vigente | ✅ |
| Arquiteto | Coerência | nota de §5.4 × §5.6 P3/P6 × §7 #11/#19/#21 × `implementation-guide.md:853` | piso intacto: código de saída ≠ 0; a nota define só a forma | ✅ |
| Arquiteto (fecho) | Coerência | os quatro gatilhos nos 4 `skills.md` (arq · dev · QA · UX) + bloco `v3.29` remedido | 4/4 trazem os quatro; dev verbatim igual a QA §2 (arq §14 e UX §10 mantêm a forma adaptada já vigente); bloco medido em **17.418 B ≈ 17,0 KB**, sob os 20 KB | ✅ |
| SM | Contagem | `^### R\d+\.` em `working-rules.md`, antes/depois da consolidação de R28 | 28→28 (corpo de R28 reescrito para hospedar a lista canônica; nenhuma regra nova) | ✅ |
| SM (segundo fecho) | Substituição | `exceção.*dev\|não carrega hoje ferramenta` em `working-rules.md` | 0 — as três ocorrências (corpo, "SM verifica", "Como o SM aplica") reescritas; `R25(c)` tem "Exceção" homônima e sem relação, não tocada | ✅ |
| SM (segundo fecho) | Coerência | `grep -i "exceção\|inline"` em `roles/developer/` depois de R28 remover a exceção | 3 ocorrências, **nenhuma órfã** — duas são exceção de linguagem, uma é o texto novo em sentido proibitivo. Roteado ao Arquiteto e fechado por ele nesta versão; as duas linhas de status foram atualizadas pela sessão que orquestra, não pelo SM | ✅ (fechado) |
| Sessão principal (teto, R17) | Medição final | bloco `## v3.29`, `[IO.File]::ReadAllText` UTF-8 explícito, `IndexOf`/`Substring` até `## v3.28`, depois de todos os fechos | **≈20,1 KB** — sob os **20,48 KB** (20 KB) de teto absoluto, margem estreita. Chegou a 20.880 B (estouro) e voltou cortando três linhas de evidência **superadas**: duas afirmavam texto idêntico dos gatilhos entre documentos, o que a consolidação tornou falso, e uma era medição intermediária substituída por esta | ✅ |

**Achado de processo fechado (fecho da rodada):** delegação de R28 aos quatro `skills.md`, cumprida. **Segundo fecho, corrigindo o que esta entrada afirmava antes:** o corte dos quatro `skills.md` para apontar à lista canônica — que ficaria para a rodada seguinte — **foi feito agora** (linhas 99–103 acima: Arquiteto −7, Dev −4, QA −4 + achado extra em `verdict.md:59`, UX + achado de redação já divergente, `operator.md` corrigido).

### Pendente do stakeholder

Nenhuma decisão pendente do stakeholder. Registro do que foi resolvido nesta janela, e um achado técnico roteado ao Arquiteto (não é decisão do stakeholder):

- `agents/operator.md` — aplicado.
- `agents/architect.md:38` — corrigido; já traz "o plano inteiro exige" (R26(i) ampliada desde a v3.28).
- `agents/architect.md:69`, `agents/developer.md`, `agents/quality-assurance.md:40`, `agents/user-experience.md:66`, `commands/dev.md:20` — os quatro cards ganharam a ferramenta `Agent`, restrita ao `operator` (escrita em cada um); a delegação que R28 cobra passou a ser executável para o dev também.
- **Decidido nesta consolidação** (antes, ficava para o próximo `/review`): a exceção do dev caducou pela própria condição que R28 previa, e **saiu** do corpo de R28 e da "SM verifica" — não ficou com redação ajustada.
- **Achado aberto, roteado ao Arquiteto:** `roles/developer/skills.md:45` ainda cita essa exceção, agora sem referente — fora do alcance do SM.

---

## v3.28 — R26(i) passa a cobrir o plano inteiro, não só o primeiro passo; R28 nova poda o log de build do contexto do subagente (SM) — 21/09/2026

**Instrução** (`/review note`, item único de `note.md` sobre o custo do incidente do Arquiteto em T‑001/T‑002 — 2 das 4 tasks do item, roteadas ao SM nesta rodada): **(b)** "Preflight único de toolchain no início da task, em vez de descobrir detekt → node_modules → plugin Kotlin em 3 GAPs sequenciais" — R26(i) media só "o que o primeiro passo exige", mais estreito que R26(ii) (já exigia validar "cada comando citado **no plano**") e que o próprio gate de `workflow.md` §8 (fala em "os comandos citados", no plural, sem restringir ao primeiro passo); fecha-se a inconsistência ampliando (i) para o plano inteiro, do primeiro ao último passo. **(d)** "Podar log de build do contexto do subagente após extrair a falha relevante" — busca na RAIZ inteira não achou essa prática documentada em nenhum normativo; vira regra nova.

**Classificação:** regra de trabalho (**R26** ajustada; **R28** nova, Bloco A). Rodada de **um papel** (SM) — barreira aplicável: 10 KB.

### O que mudou

| Documento | Mudança |
|---|---|
| `working-rules.md` (**R26**, item i) | "versão de runtime, SDK e ferramenta de build que **o primeiro passo exige**" → "...que **o plano inteiro exige, do primeiro ao último passo**". (ii) e (iii), e a linha "SM verifica", não mudam — já cobriam o plano inteiro |
| `working-rules.md` (**R28 nova**, Bloco A, após R6) | Log de build/teste/lint longo não fica inteiro no contexto de quem o rodou: extrai-se o trecho que localiza a causa (erro, stack trace, linha de causa) e descarta-se o resto antes de seguir ou de reportar. A mecânica de "o que extrair" fica para o `skills.md` de cada papel que roda esse tipo de comando (Arquiteto, QA, Dev) — aqui só a regra geral e a obrigação |
| `working-rules.md` ("Resumo em uma tela") | Linha nova: `R28 · Log de build podado do contexto do subagente depois de extrair a falha relevante · Eficiência` |

### Por quê

R26(i) media só o pré-requisito do **primeiro** passo, mas (ii) já exigia validar "cada comando citado no plano" — todos os passos — e o gate de `workflow.md` §8 já falava em "os comandos citados" no plural. Essa redação estreita de (i) é consistente com os 3 GAPs sequenciais de ambiente/toolchain do incidente T‑001b (detekt, exclusão de node_modules, versão do plugin Kotlin): cada pré-condição descoberta uma de cada vez, cada uma disparando um ciclo completo novo (Arquiteto decide → dev revisa → QA reconfirma) no papel mais caro do time. Um preflight único, medindo o que o plano inteiro depende antes do primeiro ciclo dev→QA, teria evitado os ciclos extras de retrabalho. R28 fecha uma lacuna diferente do mesmo incidente: log de build/teste ficava inteiro no contexto do subagente e era reenviado via cache a cada turno da mesma conversa (150–275 chamadas em subagentes longos), inflando o custo sem ganho de rigor — prática que já acontecia em parte ("Extract failure message from log", "Show failure block from log") mas não em todo lugar, e que não estava escrita em nenhum normativo.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **Arquiteto** | A seção 3 do Plano de Implementação (ambiente medido) passa a cobrir o que o **plano inteiro** exige antes do primeiro passo — não só o que o primeiro passo pede; menos ciclos de GAP de ambiente descoberto incrementalmente |
| **Arquiteto, QA, Dev** | Ao citar saída de build/teste/lint num relatório ou verificação, extraem o trecho relevante e descartam o resto do log do próprio contexto (R28); cada um declara no próprio `skills.md` o que conta como "falha relevante" para o tipo de verificação que faz |
| **SM** | Verifica R26 conferindo que a seção 3 cobre o plano inteiro, não só o primeiro passo; verifica R28 conferindo que relatório citando build/teste traz o trecho extraído, não o log colado inteiro |

### Conflitos

Nenhum. R26(i) não contradizia (ii)/(iii) nem o gate de `workflow.md` §8 — estava mais estreita que os dois, e a ampliação fecha a inconsistência sem afrouxar nada do que já valia. R28 é aditiva: nenhuma regra tratava de poda de log do contexto do subagente; R3 (contexto mínimo) trata de leitura de documentação, não de saída de comando — sem sobreposição.

### Como saberemos que funcionou

Próximo Plano de Implementação não gera GAP sequencial de pré-requisito de ambiente depois do primeiro ciclo dev→QA — a seção 3 já cobre o que os passos 2..n exigem, medido de uma vez. Próximo relatório de Task ou de verificação que cita saída de build/teste traz o trecho extraído, não o log completo colado; e o `skills.md` do Arquiteto, do QA e do Dev nomeia o que extrair antes de descartar o resto, na próxima vez que `/review` tocar esses documentos.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `que o primeiro passo exige` em toda a RAIZ | **2**, ambas fora do alcance do SM: `agents/architect.md:38` (do stakeholder) e `roles/architect/README.md:36` (do Arquiteto) — **zero** em `working-rules.md`, onde a inconsistência vivia. Cada ocorrência lida no contexto: as duas ainda descrevem a redação estreita e ficam desalinhadas com o R26(i) ampliado — achado fora do alcance do SM, reportado para roteamento (não corrigido aqui) | ✅ (zero na normativa; achado externo relatado, não corrigido) |
| Contagem | `^### R\d+\.` / `^\| R\d+ \|` em `working-rules.md` | 28·28 (era 27·27) — R28 é a única regra nova; nenhuma colisão de número (`R1`…`R27` já ocupados, confirmado por leitura da lista antes de numerar) | ✅ |
| Leitura de coerência | R26 (i)/(ii)/(iii) e "SM verifica" lidos lado a lado | (ii) e (iii) já cobriam o plano inteiro; (i) ampliada fica coerente com as duas e com a linha "SM verifica", que já falava em "todo comando citado num passo" | ✅ |
| Arquivamento (teto 3) | bloco `v3.25` (69 linhas) relocado, `Compare-Object` UTF‑8 | 0 diferenças; índice de arquivadas com a linha nova | ✅ |
| Teto de entrada (R17) | bloco `## v3.28`, `[IO.File]::ReadAllText` com UTF‑8 explícito; rodada de **um papel** → barreira 10 KB | **7.517 B (7,34 KB)**, sob a barreira | ✅ |

**Achado fora do alcance do SM, para roteamento:** `agents/architect.md:38` e `roles/architect/README.md:36` ainda trazem a redação estreita de R26(i) ("que o primeiro passo exige"). O primeiro é do stakeholder (`agents/` — proposta, não aplicação direta, `review-contract.md` §Limites); o segundo é do Arquiteto (`roles/architect/*`). Nenhum dos dois foi tocado nesta rodada — cabe ao Arquiteto realinhar o próprio roteiro, e ao stakeholder aprovar a proposta em `agents/architect.md`, para que os três lugares (normativo, roteiro do papel, carga fixa do agente) voltem a dizer a mesma coisa.

### Pendente do stakeholder

Nenhum item de `agents/`/`commands/` tocado nesta rodada. Seguem em aberto, no mesmo item de `note.md`: **(a)** persistir prova de ambiente em `context.md` do Arquiteto, e **(c)** separar spike de prova de decide-e-documenta — ambos fora do alcance desta chamada (Arquiteto e proposta ao stakeholder, respectivamente). `note.md` só sai de **Abertas** quando as 4 tasks do item estiverem processadas.

---

## v3.27 — Os três pontos abertos de `note.md`, resolvidos em formulário (R22): teto da R17 escala, R27 nova, R5 ganha o lado de quem orquestra (SM) — 20/09/2026

**Instrução** (stakeholder, resolução em formulário `AskUserQuestion` conforme R22, três perguntas, recomendação do time aceita nas três): fechar os pontos que sobraram em `note.md` depois da rodada v3.25/v3.26 — o teto da R17 que não escala, as chamadas de agente canceladas com atribuição falsa ao stakeholder, e o relatório de retomada que não chega a quem orquestra.

**Classificação:** regra de trabalho (**R17** alterada, **R5** ampliada, **R27** nova) + comportamento de agente (`commands/team.md`). Rodada de **um papel** (SM) — barreira aplicável: 10 KB.

### O que mudou

| Documento | Mudança |
|---|---|
| `working-rules.md` (**R17**) | A barreira deixa de ser número fixo: **10 KB até dois papéis, +2,5 KB por papel adicional, teto absoluto de 20 KB**. O que a regra combate é deliberação repetida, que não cresce com o número de papéis; registro de decisão cresce. Número fixo obrigava a escolher entre estourar e apagar decisão. A entrada passa a declarar quantos papéis a rodada moveu |
| `working-rules.md` (R17, "SM verifica") | A medição passa a exigir **decodificação UTF‑8 explícita**: `Get-Content` sem `-Encoding utf8` infla ~7,5% e acusa estouro inexistente — a conferência é o total bater com o tamanho em disco. Erro medido nesta mesma rodada, que levou a uma condensação desnecessária e a uma acusação injusta a um papel |
| `working-rules.md` (R17, nota de racional) | Ajustada à barreira escalada, e o precedente da v3.25 corrigido para o valor real (9,14 KB) |
| `working-rules.md` (**R5**) | Ganha **o lado de quem orquestra**: relatório final que não chega — notificação sem texto, "resultado provisório", ou nada — obriga a **ler o estado em disco antes** de reinvocar o papel ou declarar perda. O parcial existe porque R5 já o exige; não consultá-lo paga duas vezes pelo mesmo trabalho |
| `working-rules.md` (**R27 nova**) | Chamada a agente que volta interrompida/cancelada/recusada **sem ação observada do stakeholder** é retentada uma vez; persistindo, reporta-se **falha de ambiente** com o texto literal do harness — nunca "o usuário interrompeu". Entra na linha de verificação binária e no "Resumo em uma tela" |
| `commands/team.md` | Seção "Quando uma invocação falha": a retentativa de R27 e a leitura de disco de R5, escritas onde quem orquestra as lê |

### Por quê

Os três pontos tinham a mesma raiz: **o processo descrevia o caminho feliz e deixava a falha ao improviso**. A barreira fixa presumia que todo excedente fosse deliberação; a v3.24 provou que não — 10.453 B só de campo obrigatório, cinco papéis movidos, nada para cortar. A atribuição falsa de interrupção fez o time afirmar ao stakeholder, com autoridade de relatório, algo falso sobre ele próprio. E o relatório de 4h que se perdeu só foi recuperado porque alguém lembrou de ler o disco — funcionou por iniciativa, não porque estivesse escrito.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **SM** | Mede a entrada em bytes UTF‑8 com decodificação explícita e contra a barreira **da rodada**, não contra 10 KB fixos; a entrada declara quantos papéis moveu |
| **Quem orquestra** | Retenta uma vez antes de reportar falha de invocação, e nunca atribui interrupção ao stakeholder sem ação dele registrada (R27); lê o disco antes de reinvocar papel cujo relatório não chegou (R5) |

### Conflitos

Nenhum. R27 é aditiva — nenhuma regra tratava de falha de invocação. A ampliação de R5 é o lado do orquestrador da mesma obrigação que o papel já tinha, sem contradizê-la. A R17 alterada **não reabilita** a v3.24: entrada antiga não se reescreve, e o addendum datado permanece como registro do que aconteceu; a barreira nova vale das próximas rodadas em diante.

### Como saberemos que funcionou

Próxima rodada multi-papel fecha dentro da barreira escalada sem addendum e declarando quantos papéis moveu. Nenhum relatório ao stakeholder volta a atribuir a ele interrupção que não fez. Próximo relatório que não chegar tem, no relato de quem orquestrou, a leitura do disco antes da reinvocação.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `^### R\d+\.` / `^\| R\d+ \|` / `**SM verifica:**` em `working-rules.md` | **27·27·27** (era 26·26·26) | ✅ |
| Leitura de coerência | R27 e R5 lidas lado a lado com `commands/team.md` | mesma obrigação nos dois lugares, sem divergência de texto | ✅ |
| Substituição de padrão | `barreira de 10 KB` em toda a RAIZ, cada ocorrência lida no contexto | **2**, ambas históricas e corretas como estão: a entrada `v3.26.0` do `CHANGELOG.md`, que narra o estado de então, e esta própria linha. **Zero** em texto normativo — `working-rules.md` só traz a forma escalada | ✅ |
| Arquivamento (teto 3) | bloco `v3.24` (74 linhas) relocado, `Compare-Object` UTF‑8 | 0 diferenças; índice de arquivadas com a linha nova | ✅ |
| Teto de entrada (R17) | bloco `## v3.27`, `[IO.File]::ReadAllLines` com UTF‑8 explícito; rodada de **um papel** → barreira 10 KB | **5.510 B (5,38 KB)**, sob a barreira | ✅ |

**Pendente do stakeholder:** nenhum. As três decisões foram tomadas em formulário e aplicadas no fecho. Entrega **v3.27.0** (R18).

---

## v3.26 — UX desce de Opus para Sonnet, por medição de custo (stakeholder) — 20/09/2026

**Instrução** (stakeholder, decisão direta após levantamento de custo por papel): *"Vamos descer o UX para Sonnet"*. Origem: o UX era o papel **mais caro por invocação do time** — carga fixa 13,4 KB × US$ 5/MTok = 67 ponderado, contra 56 do Arquiteto e 37,6 do PO. O stakeholder havia escolhido Opus pelo trabalho criativo de desenho de tela, e perguntou se Haiku daria conta.

**Classificação:** comportamento de agente (declaração de modelo em `agents/`). Decisão e aplicação do **stakeholder**, que é o dono de `agents/` — não aplicada por papel.

### O que mudou

| Documento | Mudança |
|---|---|
| `agents/user-experience.md` | `model: opus` → `model: sonnet` |
| `roles/user-experience/README.md` | Linha do agente: **Opus** → **Sonnet** |
| `README.md` (raiz) | Tabela de papéis: UX passa a Sonnet |
| `replicate-in-new-project.md` | Tabela de distribuição de modelos: UX sai da linha do Opus e entra na de Sonnet; "Dois papéis em Opus" → "Um papel em Opus", com o porquê da descida e o registro de que **Haiku não é opção** para o UX |
| `workflow.md` §5c | O item "O modelo importa mais que os KB" passa a listar a distribuição correta e a dizer que ranquear a tabela por KB inverte a ordem real |

### Por quê

Sonnet tem a **mesma janela de 1M** do Opus e captura a maior parte da economia: −60% na carga fixa ponderada (67 → 26,8) e **2,5× menos por invocação**. Haiku foi considerado e **descartado com motivo**: janela de 200K não sustenta o `index.html` navegável ponta a ponta do protótipo, e o modo de falha é truncar no meio de um entregável que é um arquivo só — quebrando o portão ① e o ③ (R25), não um documento. Soma-se a isso que o UX tem **mais autonomia que o dev** (é o autor, não executa plano fechado), e o incidente T‑001 já mediu o que Haiku faz com latitude neste harness mesmo tendo plano fechado.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **UX** | Mesmo roteiro, mesmas obrigações, modelo mais barato. Nada no que ele entrega foi afrouxado |
| **Stakeholder** | Passa a ler o **registro de verificação (harness)** do protótipo de sprint comparando com o do sprint anterior em Opus — é o instrumento que decide se a troca se sustenta |

### Como saberemos que funcionou

O registro de verificação do próximo protótipo de sprint segura contra o do sprint anterior: cobertura das Histórias, fluxo ponta a ponta atravessado, seis estados presentes, critérios de acessibilidade verificáveis. Se segurar, a economia é de 2,5× por invocação do papel com evidência. Se não segurar, volta a Opus e o registro diz por quê.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Opus\|opus` em toda a RAIZ fora dos changelogs | 4 ocorrências, todas do **Arquiteto** — zero do UX | ✅ |
| Leitura no contexto | cada ocorrência nova de Sonnet lida ao lado do que a cerca | `README.md` tabela, `replicate` tabela + parágrafo, `workflow.md` §5c, roteiro do UX — todas coerentes | ✅ |
| Contagem | `model:` em `agents/*.md` | opus 1 (architect) · sonnet 4 · haiku 1 = 6 | ✅ |
| Teto de entrada (R17) | bloco `## v3.26`, `[IO.File]::ReadAllLines` com UTF‑8 explícito | **5.038 B (4,92 KB)**, sob a barreira | ✅ |
| Índice (teto de 3) | `^## v3\.` no vivo | `v3.26`, `v3.25`, `v3.24` — 3; `v3.23` relocada ao arquivo, 72 linhas, `Compare-Object` 0 diferenças | ✅ |

### Fecho da rodada — propostas autorizadas e aplicadas

O stakeholder autorizou no fecho o que estava pendente em `agents/`, `commands/` e guias de raiz, e foi aplicado: `agents/architect.md` (medir o ambiente — R26; decidir e documentar sem executar — R9), `agents/developer.md` (item 6 "nunca mexa no gate", três gaps novos, a execução volta ao dev), `commands/dev.md` e `commands/team.md` (o Arquiteto não reproduz; afirmação a conferir é do QA), `how-to.md` (nota do prefixo `/team:<comando>` em colisão de nome). Entrega **v3.26.0** por R18: `plugin.json` 3.24.0 → 3.26.0, banner do `README.md` e entrada no `CHANGELOG.md`.

**Addendum na `v3.24`** (R17): a entrada foi registrada com 10.453 B, acima da barreira de 10.240 B, e o estouro passou sem medição no fecho daquela rodada. Registrado como **addendum datado, sem reescrita** — o invariante do changelog vale inclusive contra a própria R17. Medida seção a seção, a entrada não tem deliberação para mover: é registro obrigatório de uma rodada que moveu cinco papéis. O que isso expõe na R17 — barreira fixa contra volume que cresce com o número de papéis da rodada — ficou **em aberto para o stakeholder**, em `note.md`.

**Pendente do stakeholder:** a mudança de modelo do UX **só entra em vigor após reiniciar a sessão**; nos demais projetos, após `git push` + `claude plugin marketplace update team` + `claude plugin update team@team`.

---

## v3.25 — R26 (plano mede o ambiente); gate desligado/não exercitado é 🔺 GAP; consumo cobre notificação parcial; R9 decide-e-documenta (item 2a) (SM + Arquiteto) — 20/09/2026

**Instrução** (`/review note`, mesmo incidente T‑001): **2‑A** — plano saiu "fechado" sem medir o ambiente nem validar os comandos citados, com regra de parada que não cobria pré-requisito ausente (custo: 3 reativações do Arquiteto). **2‑B** (Arquiteto) — a R26 não tinha onde ser cumprida no modelo de plano. **3‑B** (idem) — o dev declarou PASS/ENTREGUE sobre gate que falhava, não rodava ou fora alterado sem autorização; exigido 🔺 GAP, nunca entrega. **4‑B** — notificação de `SendMessage` chegou parcial e final na mesma invocação, sem instrução de não acumular. **Item 2a** (rota do 🔺 GAP do dev, parado desde a triagem) — **decidido pelo stakeholder nesta rodada**: quem recebe o gap decide e complementa o Plano de Implementação — não executa nem reproduz na máquina; a conferência do que o dev afirma continua no QA (R7), sem degrau novo. Objetivo: economia — no T‑001 o Arquiteto gastou 3 invocações e 499.008 tokens reproduzindo o que o relatório do dev já afirmava.

**Classificação:** regra de trabalho (**R26** nova; **R9** ampliada) + formato de documento (modelo de plano, relatório de entrega, `consumption.md`) + escopo de papel (contrato do dev). Nenhuma regra nova além de R26 — 2‑B/3‑B endurecem R4/R7/R8; R9 estende aos três roteamentos o que `workflow.md` §2a‑6 já descrevia para o dev.

### O que mudou

| Documento | Mudança |
|---|---|
| `working-rules.md` | **R26 nova** (Bloco C, após R25): plano registra, antes dos passos, ambiente medido (comando+saída), comandos validados na versão medida, e parada incondicional para pré-requisito ausente. Entra na linha combinada de verificação binária e no "Resumo em uma tela" |
| `working-rules.md` (**R9**) | **Ampliada:** quem recebe um gap **decide e registra a decisão no documento que já governa aquela execução** (o Plano de Implementação, no caso do dev) e devolve a execução a quem a tinha — não reproduz, não roda a verificação de quem escalou, não replaneja. Conferir afirmação verificável continua sendo do QA, no veredito (R7) |
| `workflow.md` | §8: linha nova de R26 — ambiente medido, comandos validados e parada para pré-requisito ausente, aferidos na entrada da construção |
| `working-rules.md` (R17) | **Nota de racional**: rodada de `/review` que move dois papéis continua sendo **uma** entrada — a unidade é a decisão, não o autor; o teto se cumpre cortando o que a R17 já exclui, não fatiando por papel |
| `templates/consumption.md` | Regra nova: notificação parcial de `SendMessage` na mesma invocação não abre linha — grava-se só a final |
| `architect/templates/implementation-plan.md` | **§3 nova** "Ambiente medido e comandos validados" (§4–§10 renumeradas); Regra 11 nova; §7 e exemplo ajustados |
| `architect/README.md` / `skills.md` | `/arc plan` passo 1: medir o ambiente e validar comandos antes dos passos |
| `architect/README.md` + `developer/README.md` (**item 2a**) | O ciclo do gap escrito ponta a ponta: `/arc question` decide, **complementa o Plano de Implementação** e devolve por `/dev gap` — sem reproduzir na máquina, sem rodar a verificação do dev, sem se confundir com `/arc comply`; a linha "Escala para" do dev diz que **ele retoma**, do passo em que parou. A execução nunca muda de dono. `technical-decision.md` fecha a coerência (a decisão entra no plano, ler e parar aí). `architect/skills.md` §5 já era compatível — **sem mudança** |
| `architect/templates/compliance-review.md` | Linha nova: configuração de verificação intacta — nenhum gate desligado/afrouxado/contornado sem GAP |
| `developer/README.md` | Item 6 → "Verificar de verdade — e nunca mexer no gate" (8 itens); 3 gaps novos (de 8→11) |
| `developer/templates/delivery-report.md` | Gate desligado/afrouxado/contornado/não exercitado vira 🔺 GAP e linha de Verificação com motivo |
| `standards/implementation-principles.md` | §5.6 P5: baseline de desempenho não é válvula de quem executa o passo |

### Por quê

Plano que presume o ambiente só revela o erro na execução, com o custo no papel mais caro do time. Gate contornado é pior que gate que reprova, porque some da vista. `consumption.md` não previa retomada longa com mais de uma notificação por invocação. Item 2a: reproduzir o que o relatório do dev já afirma é o mesmo desperdício, no papel mais caro — e não compra evidência nenhuma, porque quem confere a afirmação continua sendo o QA.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **Arquiteto** | Plano sem a §3 (ambiente medido) não entra em construção (régua de R8); ao responder gap (R9), decide e **documenta no plano** — não reproduz nem roda a verificação do dev. Escrito no roteiro `/arc question` (passos 2 e 3) e cobrado no indicador do papel |
| **Dev** | Gate não se desliga/afrouxa/contorna — é 🔺 GAP; não exercitado vai ao relatório como tal. Recebida a decisão, **retoma a execução** (R9) por `/dev gap <resposta>` — escrito na linha "Escala para" do roteiro dele |
| **QA** | Ganha "não exercitado" e "gate ausente sem GAP" no relatório; continua único a conferir a afirmação verificável do dev, no veredito (R7 · R9) |
| **SM** | Verifica R26 na linha binária; em R9, que a resposta a gap reflete a decisão no documento que governa a execução, não só na conversa |
| **Quem orquestra** | Grava só a notificação final de invocação com múltiplas notificações |

### Conflitos

Nenhum de conteúdo. R26 é aditiva a R8/R11; 2‑B/3‑B endurecem R4/R7/R8 sem reescrevê-las. **R9 ampliada × R7 · R26 · `/arc comply` (§4a)** — nenhum: objetos e momentos distintos. **R17 (teto 10 KB) × entrada de dois papéis + item decidido depois** — resolvida condensando; critério geral na **nota de racional em R17**.

### Como saberemos que funcionou

Próximo plano traz a §3 com comando+saída, sem 🔺 GAP de pré-requisito ausente que ela já cobriria. Zero gates removidos/afrouxados sem GAP. Notificação parcial+final grava uma linha só. Resposta a gap traz a decisão no Plano de Implementação, e nenhum relato de quem respondeu descreve ter reproduzido a verificação do escalador.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Contagem | `^### R\d+\.` / `^\| R\d+ \|` / `**SM verifica:**` em `working-rules.md` | 26·26·26 (R9 ampliada, não nova) | ✅ |
| Leitura de coerência | `'R26'`; R9 ampliada × R7/R26/`workflow.md` §4a+§2a-6 | R26: 3 ocorrências coerentes; R9 sem contradição | ✅ |
| Extração/remoção | tamanho antes/depois | `working-rules.md` 47.019→**51.281** B (R26 +2.356 · R9 +1.906) · `consumption.md` 4.478→4.962 B | ✅ |
| Arquivamento (teto 3) | bloco `v3.22` (105 linhas) × relocado, `Compare-Object` UTF‑8 | 0 diferenças | ✅ |
| Índice | `^## v3\.(2[0-5])` no vivo | `v3.25`,`v3.24`,`v3.23` — 3, teto respeitado | ✅ |
| Renumeração | `^#{2}\s+\d+\.` em `implementation-plan.md` | 1…10 em sequência, `3.` = Ambiente medido | ✅ |
| Ponteiro externo | `seção \d+ do plano` / `plano[^.]{0,40}§\d` na RAIZ | 8: 6 de outro objeto, 2 novas à §3 — nenhuma para numeração antiga | ✅ |
| Vazamento de contexto | termos de stack nos arquivos tocados | 0 novas; 1 pré-existente em `implementation-principles.md` §6, fora do escopo tocado | ✅ |
| Extração/remoção | linhas antes/depois (`HEAD`×atual) | `implementation-plan.md` 123→162 · `compliance-review.md` 65→66 · `architect/README.md` 132→136 · `skills.md` 162→163 · `developer/README.md` 88→92 (8 itens; gaps 8→11) · `technical-decision.md` 58→59 · `delivery-report.md` 101→102 · `implementation-principles.md` 415→415 | ✅ |
| Leitura no contexto + fronteira (item 2a) | `/arc question`, `/arc comply` e a linha "Escala para" lidos lado a lado; `/arc comply` contado nos `.md` fora dos changelogs | ciclo fecha sem o dono da execução mudar; `comply` **21 vivas — 20 intactas + 1 nova que nega a confusão**, não restringido | ✅ |
| Teto de entrada (R17) | bloco `## v3.25`, `[IO.File]::ReadAllLines` com UTF‑8 explícito (`Get-Content` sem `-Encoding utf8` decodifica errado e infla ~7,5%) | **9.364 B (9,14 KB)**, sob a barreira de 10.240 B | ✅ |
| Gate de fluxo | R26 em `workflow.md` §8; §2a etapa 6 × R9 ampliada | R26 após R8; §2a-6 coerente com R9 (decisão do Arquiteto, dev retoma) | ✅ |

**Desvios corrigidos antes do fecho, nenhum outro:** R26 citava ferramentas específicas na primeira redação — reescrita agnóstica, 0 ocorrências; e a entrada estourou o teto de R17 duas vezes durante a rodada, condensada nas duas. `git status --porcelain` mostra só os arquivos do alcance do SM e do Arquiteto listados nesta entrada.

### Pendente do stakeholder

**Item 2a — decidido nesta rodada, aplicado em R9 e refletido nos roteiros do Arquiteto e do dev** (o segundo é do Arquiteto por contrato). Segue pendente só o que é do stakeholder: `agents/developer.md`, `commands/dev.md:30` e `commands/team.md:80` continuam **propostos**, não aplicados.

---

## v3.24 — O sprint vira a unidade de aprovação e de entrega (R25): ③ em lote sobre pacote navegável, bloqueio em dois degraus, registro por sprint (5 papéis) — 20/09/2026

**Instrução do stakeholder** (fila `Abertas` de `note.md`, cinco itens fechados em oito rodadas de análise): *"um automode onde após o stakeholder aprovar o protótipo o time pode seguir o desenvolvimento até a sua conclusão sem necessitar dos gates de aprovação"*, com a exceção de escalar o problema em que *"a construção poderia falhar"*; mais os dois modos de trabalho no `how-to`, e o automode de manutenção pela fila `note.md` do produto.

**O desenho entregue não é o pedido literal, e o stakeholder decidiu assim.** Sumir do ① até o MVP reintroduzia os dois modos de falha mais caros do processo — R15 (aprovar por escrito o que só se vê construído) e R21 (somar aprovações técnicas e descobrir no fim que o valor não chegou) — com o dano multiplicado pelo número de sprints. A saída foi **agregar os gates na fronteira do sprint**, não removê-los: o ciclo de detecção de deriva volta a ser de **um** sprint. O termo "automode" não existe.

**Classificação:** regra de trabalho (**R25** nova, **R20** reescrita, **R21** restaurada) + etapa de fluxo (§2, §5e, §5g, §8) + propriedade de artefato (§1e nova, §1c) + formato de documento (9 modelos) + comportamento de comando (`commands/`, `agents/`, guias de raiz — aplicados com autorização nominal do stakeholder no fecho).

### O que mudou

| Documento | Mudança |
|---|---|
| `working-rules.md` | **R25 nova** — o sprint é a unidade de aprovação e de entrega: pacote navegável na abertura, execução contínua, bloqueio em dois degraus, registro por sprint. **R20 reescrita** — o ③ passa a ser aprovado **em lote, depois da Planning**; guarda-corpo deslocado para "nenhuma Task em construção antes do pacote". **R21 restaurada** ao original, com nota que separa *conduzir* (PO) de *decidir* (stakeholder). R25 entra na linha colapsada de verificação binária (v3.23), sem linha própria |
| `workflow.md` | **§5g nova** — o ciclo do sprint: pacote de 4 peças · execução contínua · bloqueio em 2 degraus · manutenção pela fila `note.md`. **§5e** — Planning de 6 → **11 passos** (valor real no 2, varredura de bloqueios no 3, pasta e `planning.md` no 9, pacote no 10, congelamento e índice no 11). §2, §2a, §3a/§3b, §4a-ii, §5, §5f, §6a, §6b e **§8 com 21 gates** (2 novos) |
| `artifact-ownership.md` | **§1e nova** — `sprints/<n>/` com **dono por subpasta** (SM o contêiner · `stories/` PO · `plan/` Arquiteto · `evidence/` QA). **§1c** — um padrão de retenção só: o par vivo+archive do consumo deixa de existir, e a pendência que a v3.19 devolveu ao stakeholder fica **resolvida**. Linhas novas: protótipo do sprint, `architect/spikes/` (existia desde a v3.9 **sem linha de matriz**), `quality-assurance/baseline.md` |
| Modelos do SM | `sprint-backlog.md` (vive e **fecha** na pasta — `sprint-backlog-snapshot.md` deixa de existir; relaciona História ↔ Task ↔ plano ↔ evidência), `sprint-review.md` (veredito do stakeholder por História), `retrospective.md` (consumo em seção própria + **sintomas para o `note.md` do plugin**), `project-context.md`, `burndown.md`. **Novos:** `planning.md`, `consumption.md`. **Removido:** `consumption-log.md` |
| Os quatro papéis roteados | **PO** — detalha sem ③ prévio, **congela** a cópia em `stories/`, alimenta o `planning.md`. **Arquiteto** — planos em `plan/`; **Task retomada tem plano reescrito** (`Retomada de:`); spike fora da pasta. **QA** — evidência por Task; **baseline separada**, porque roda antes do sprint 1. **UX** — entregável novo, o **protótipo costurado do sprint**, com régua própria de verificação leve. Caminho, dono e regra de cada um: matriz §1e |
| `commands/`, `agents/`, guias de raiz | `cycle sprint` e `prototype sprint <n>` novos; `team-init.md` deixa de semear a estrutura antiga e declara **o que não cria**; `team-update.md` ganha o **passo 7a** de migração estrutural com a classe "histórico imutável"; `how-to.md` ganha a seção do ciclo do sprint **e a estrutura de `.team-project/`** (é a cópia que o cliente recebe); 31 ponteiros corrigidos. **`prototype <tela>` → `prototype screen <tela>`** — os três sentidos passam a se distinguir por palavra reservada, não por nome livre |

### O modo de falha que isto evita

Dois opostos: o time parar a cada História para pedir aprovação, pagando latência em trabalho que deriva de um SDD já aprovado; e o stakeholder sumir até o fim, descobrindo a deriva quando o retrabalho já é código de N sprints. O pacote navegável resolve os dois — e prova, de quebra, que o sprint entrega fatia usável: protótipo que não atravessa um fluxo ponta a ponta denuncia o corte errado **antes** de o sprint arrancar.

### Conflitos

| O que conflitou | Com | Resolução |
|---|---|---|
| ③ em lote × R20 ("aprovado antes da Planning") e §8 ("gates não negociáveis") | R20 · §8 | Stakeholder decidiu: agregar, não remover. R20 reescrita; §8 mantém os 21 gates, o ③ muda de **momento e granularidade**, não de dono |
| ④ sem o stakeholder (desenho inicial) × R21 | R21 | Descartado. O ④ sempre foi dele — `sprint-review.md` já dizia "Decide: o stakeholder". R21 **restaurada**, não emendada |
| `§1d` do ciclo do sprint × `§1d` da v3.21 (Product Backlog índice) | v3.21 | A da v3.21 já estava publicada e mantém `§1d`; a do sprint vira **`§1e`**, e 21 ponteiros foram reclassificados um a um |
| `stories/` do sprint × `stories/` do PO (v3.21) | v3.21 | Convivem com papéis distintos: `product-owner/stories/` é a **fonte viva**; `sprints/<n>/stories/` é a **cópia congelada** do que foi aprovado. Mesmo ID, objetos diferentes |
| Bloco "Registro de consumo" e tabela "Como o SM aplica" | v3.22 · v3.23 | A base desta entrega era `develop` em v3.19 — quatro entregas atrás. Resolvido tomando a versão **enxugada** dos dois giros Act e reaplicando só a mudança semântica: **nenhum corte das v3.22/v3.23 foi revertido** |

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **stakeholder** | Deixa de aprovar História por História antes da Planning. Passa a **navegar e aprovar o pacote** na abertura e **decidir por História** na Review, e recebe no pacote o que **não** entrou, com o motivo. Fora disso só é acionado pelo degrau 2 — e por decisão estratégica, que vem direto |
| **SM** | Planning de 11 passos; varre bloqueios, confere fatia vertical, cria a pasta com as subpastas, escreve `planning.md`, **segura a construção** até a aprovação, congela, abre o burndown no dia 0 e mantém o índice do sprint corrente. Registra o **degrau** de cada bloqueio. Fecha o Sprint Backlog **sem snapshot** |
| **PO** e **Arquiteto** | São o **degrau 1**: conversam antes de qualquer bloqueio subir ao stakeholder |
| **UX** | Entra na Planning com um entregável que **bloqueia o arranque do sprint** |
| **QA** · **dev** | Caminhos novos; nenhum critério de veredito nem prática de construção muda |

### Como saberemos que funcionou

Primeira Planning sob R25 fecha com `planning.md` completo e data de aprovação no Sprint Backlog, e nenhuma Task em 🟨 antes dela. Primeiro sprint sem acionar o stakeholder fora dos dois pontos, com todo bloqueio trazendo o degrau nomeado. Primeira Review com a coluna Decisão preenchida por ele. **Fracasso:** pacote aprovado sem protótipo navegado, ou bloqueio escalado sem o degrau 1 registrado.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | vocabulário extinto (`automode`, `aceite único do MVP`, `fronteira do MVP`) **e** caminhos antigos (`scrum-master/sprints`, `architect/plans`, `scrum-master/sprint-backlog`, `quality-assurance/evidence.md`, `consumption-log`), em todos os `.md`/`.json` da RAIZ | **0** no processo vigente; sobrevivem só a tabela "de → para" do passo 7a de `team-update.md` e as declarações de que cada padrão foi extinto — todas lidas no contexto | ✅ |
| Auditoria de fecho | varredura de coerência do conjunto (órfão · modo morto · regra sem verificação · etapa sem comando · nome ambíguo) | **0** em todas; **4 gaps corrigidos** — ponteiro `/ux prototype` da etapa 3b resolvia para o artefato do ①; `/qa bug` fora do `how-to`; o comando com que o PO aciona a QA não era nomeado; `/qa audit` × `/review audit` sem desambiguação | ✅ |
| Substituição de padrão | `§1d` × `§1e` em todo o repositório, lidas **uma a uma** no contexto | 21 reclassificadas para `§1e` (pasta do sprint); 7 mantidas em `§1d` (Product Backlog, v3.21) | ✅ |
| Contagem | `^### R\d+\.` · `^\| R\d+ \|` · card do SM | **25 · 25 · 25** | ✅ |
| Contagem | linhas de gate da tabela do §8 | **21** (eram 19; 2 novos: `planning.md` e degrau 1) | ✅ |
| Extração/remoção | `wc -l` antes/depois | `planning.md` 0→54 · `consumption.md` 0→31 · `sprint-prototype.md` 0→97 · `consumption-log.md` 26→0 · `sprint-backlog-snapshot.md` deixa de existir | ✅ |
| Arquivamento | `v3.21` relocada para `process-changelog-archive.md` (teto de 3 entradas, R17) | 83 linhas movidas íntegras; vivo 326→240 linhas | ✅ |
| Links | validador de links `.md` relativos em toda a RAIZ | **0 quebrados** (1 falso positivo conhecido: `project-context.md → how-to.md`, que resolve no `.team-project/` gerado) | ✅ |
| Encoding | `U+FFFD` em todos os `.md`/`.json` | **0** (148 reparados em `usability-review.md` pelo UX) | ✅ |
| Tríade R18 | `plugin.json` × banner do `README.md` × topo do `CHANGELOG.md` | `3.24.0` nos três | ✅ |

**Desvio declarado (R19).** Aplicado sobre `develop` em **v3.19** sem conferir `git branch -a` — havia quatro entregas não mescladas. Detectado pelo stakeholder antes do PR e corrigido por rebase sobre `origin/develop`, com 31 blocos de conflito resolvidos um a um; os dois giros Act (v3.22, v3.23) foram preservados integralmente. **Lição de método:** `/review` que abre branch confere as branches remotas antes, não só `develop` local.

**Pendente do stakeholder:** nenhum. As quatro propostas (`commands/team.md`, `commands/sm.md`, `how-to.md`, `team-update.md`) e os 31 ponteiros foram autorizados nominalmente e aplicados no fecho.

> **Addendum — 20/09/2026 (R17).** Esta entrada foi registrada com **10.453 B**, acima da barreira de 10.240 B da R17; o estouro passou sem ser medido no fecho da v3.24. O texto **não foi reescrito**, porque a R17 é explícita: correção de entrada antiga é addendum datado, nunca reescrita — o invariante do changelog vale inclusive contra a própria R17.
>
> **Por que o excedente não foi movido.** A R17 manda "mover o excedente" antes de registrar, presumindo que o excedente seja deliberação — derivação de conflito, reavaliação do conjunto, exemplo trabalhado. Medida seção a seção, esta entrada **não tem deliberação para mover**: os 10.453 B são só campos obrigatórios (O que mudou 2.930 B · modo de falha 444 B · Conflitos 1.232 B · quem é cobrado 982 B · indicador 407 B · Evidência R19 2.778 B, mais o preâmbulo de instrução e classificação). Foi uma rodada que moveu **cinco papéis** de uma vez (R25), e cinco papéis produzem mais registro de decisão do que a barreira comporta.
>
> **O que isso expõe na R17, e fica em aberto.** A barreira é um número fixo por entrada, mas o volume legítimo de registro cresce com o número de papéis que a rodada move. Nas rodadas de um ou dois papéis ela funciona (v3.25 fechou em 9,4 KB com dois papéis e quatro itens); numa de cinco, ela obriga a escolher entre estourar e apagar decisão — e apagar decisão é pior. **Não foi resolvido nesta rodada:** mudar a barreira é alterar a R17, e a decisão é do stakeholder. Enquanto não for decidido, vale a R17 como está.

---

## v3.23 — Segundo giro Act: a tabela de indicadores parava de dizer algo novo em 13 das 23 linhas (SM) — 18/09/2026

**Instrução:** *(stakeholder)* "Vale um olho nisso no próximo giro, refaça o giro encontrando como melhorar novamente" — segundo `/review metrics` consecutivo, pedido depois de ler o saldo do primeiro.

**Classificação:** formato de documento — remoção por redundância no normativo do SM. Nenhuma regra nova, nenhuma regra alterada; a contagem segue em **24**.

### Onde procurei, e por que não foi na carga fixa

O primeiro lugar da lista de §5c é a carga fixa. Varri `agents/` + `commands/` procurando linha idêntica em 3 ou mais arquivos e sobraram **duas**, ambas legítimas de duplicar (cada arquivo é lido isolado, sem o outro):

| Bloco | Arquivos | Peso |
|---|---:|---:|
| Ponteiro do `review-contract.md` | 5 `agents/*` | 2,06 KB |
| Gancho do formulário de R22 (v3.20) | 4 `commands/*` | 1,57 KB |

A duplicação barata já tinha saído na v3.22. Como corte na carga fixa é **proposta, não aplicação** (§5c), as duas ficam como pendência abaixo, e o giro foi procurar no conjunto sob demanda — onde está o maior volume do time: `roles/scrum-master/` com 198,6 KB, 3,7× o segundo colocado.

### O achado

`working-rules.md` (40,2 KB, o segundo maior arquivo do SM) dizia a **mesma verificação duas vezes**. Cada regra já traz a própria linha `**SM verifica:**`, nomeando o artefato a conferir. A tabela "Como o SM aplica", da retrospectiva, repetia essa verificação regra a regra — e em **13 das 23 linhas** a coluna "Alerta" era tautológica: *"qualquer ocorrência → Rnn ignorada"*, que não é limiar, é a definição de violar a regra.

As outras 10 linhas **ganham** o lugar: têm limiar de verdade (`> 2 → plano raso`, `> 30%`, `> 2×`, `recorrente`, `> 25% dois sprints seguidos`), que é o que transforma uma medida contínua em sinal — exatamente o que uma tabela de retrospectiva deve fazer.

### O que mudou

| Arquivo | Onde | O quê |
|---|---|---|
| `working-rules.md` | "Como o SM aplica", 13 linhas | **Colapsadas numa só**, que nomeia as regras cobertas (R13·R14·R15·R16·R18·R19·R20·R21·R22·R23·R24) e aponta para a linha "SM verifica" de cada uma como fonte |
| | as outras 10 linhas | **Intocadas** — têm limiar próprio |

**Verificado antes de cortar, uma a uma:** cada uma das 13 linhas está integralmente coberta pela linha "SM verifica" da sua regra — inclusive a cláusula que a v3.21 acabara de acrescentar a R20 (índice do Product Backlog que volta a carregar conteúdo de História). Nenhuma verificação foi perdida; o que saiu foi a segunda cópia dela.

### Quem passa a ser cobrado de forma diferente

Ninguém. A varredura da retrospectiva continua cobrindo as 24 regras — agora numa linha que manda ler a verificação onde ela é escrita, em vez de repeti-la.

### Como saberemos que funcionou

| Medida | Antes | Depois | Δ |
|---|---:|---:|---:|
| `working-rules.md` | 40,20 KB | **37,74 KB** | **−2,46 KB (−6,1%)** |
| Tabela "Como o SM aplica" | 5,90 KB | **3,31 KB** | −2,59 KB (−44%) |
| Linhas de indicador | 23 | **12** | −11 |
| `roles/scrum-master/` (sem changelogs) | 198,6 KB | **196,1 KB** | −2,5 KB |

Indicador de que não quebrou: o `grep` de `^### R\d+\.`, de `^\| R\d+ \|` e de `^\*\*SM verifica` continua dando **24, 24, 24**. O corte deste giro é **4,6× o do anterior** (−2,46 contra −0,54 KB), e veio de procurar redundância estrutural em vez de texto obsoleto.

### Conflitos com o processo vigente

Nenhum. §5c manda que todo giro considere remover, e nomeia "seção que repete outra" como candidata de primeira linha.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Busca de duplicação | linhas >80 chars de `agents/`+`commands/` agrupadas por conteúdo idêntico, filtradas por ocorrência em 3+ arquivos | 2 blocos (2,06 e 1,57 KB), ambos legítimos — viraram proposta, não corte | ✅ |
| Cobertura antes de cortar | linha `**SM verifica:**` de R13·R14·R15·R16·R18·R19·R20·R21·R22·R23·R24, lida integralmente | as 11 presentes e completas; R20 inclui a cláusula da v3.21 | ✅ |
| Extração/remoção | `(Get-Item working-rules.md).Length` e recorte da seção, antes/depois | 40,20 → 37,74 KB; seção 5,90 → 3,31 KB; 241 → 229 linhas | ✅ |
| Integridade estrutural | `^### R\d+\.` · `^\| R\d+ \|` · `^\*\*SM verifica` | **24 · 24 · 24** — nenhuma regra, linha de resumo ou verificação perdida | ✅ |
| Encoding | primeiros 3 bytes de todo `.md` de `process/`, `commands/`, `agents/` | zero BOM — ver desvio abaixo | ✅ |

**Desvio corrigido no fecho (R19).** As edições por script deste giro e do anterior usaram `Set-Content -Encoding utf8`, que no Windows PowerShell 5.1 **grava BOM**. Três arquivos (`working-rules.md`, `process-changelog.md`, `process-changelog-archive.md`) ficaram com BOM enquanto os outros 16 de `process/`+`commands/`+`agents/` não tinham nenhum. Removido no fecho, conteúdo conferido intacto depois. **Lição para o próximo giro:** cirurgia de linha em arquivo do repositório usa `UTF8Encoding($false)`, nunca `Set-Content -Encoding utf8`.

### Pendente do stakeholder

Os dois blocos de duplicação da carga fixa, que §5c manda propor e não aplicar. **Nenhum é corte óbvio** — em ambos os casos cada arquivo é lido isolado, então "duplicação" aqui não é desperdício no mesmo contexto, e sim texto repetido que cresce junto quando muda:

1. **Ponteiro do `review-contract.md`** — 421 chars × 5 `agents/*.md`. Só é lido quando o `/review` aciona aquele papel; nas outras invocações é carga morta. Comprimível para ~150 chars sem perder a instrução.
2. **Gancho do formulário de R22** — 403 chars × 4 `commands/*.md`, acrescentado na v3.20 desta mesma rodada. Comprimível para ~180 chars.

Juntos, ~1,3 KB de carga fixa. Decisão tua, item a item, como na v3.22.

---

## v3.22 — Giro Act do ciclo de eficiência: footprint remedido e a arqueologia do `consult` sai de §5c (SM) — 18/09/2026

**Instrução:** *(stakeholder)* `/review metrics` — giro completo do ciclo de eficiência (`workflow.md` §5c), com **uma** mudança.

**Classificação:** regra de trabalho / formato de documento — remoção por excesso e obsolescência no normativo do SM. Nenhuma regra nova; a contagem segue em **24**.

### Footprint remedido — 18/09/2026

**Carga fixa** (`agents/<papel>.md` + `commands/<papel>.md`, paga em toda invocação), contra a remedição anterior da v3.16 (14/09/2026):

| Papel | v3.4 | v3.16 | v3.22 | Δ desde v3.16 |
|---|---:|---:|---:|---:|
| Product Owner | 13,0 | 16,7 | **17,7** | +6,0% |
| Scrum Master | — | 15,4 | **16,4** | +6,5% |
| UX | — | 11,2 | **11,8** | +5,4% |
| QA | — | 11,1 | **11,7** | +5,4% |
| Arquiteto | — | 10,4 | **11,4** | +9,6% |
| dev | — | 7,1 | **7,7** | +8,5% |
| **Total do grupo** | **66,0** | **71,9** | **76,7** | **+6,7%** |

**Conjunto sob demanda** (`roles/<papel>/`, sem os changelogs) — primeira medição por papel; vira a linha de base:

| Papel | KB |
|---|---:|
| Scrum Master | 198,3 |
| Product Owner | 54,2 |
| UX | 47,1 |
| Arquiteto | 44,1 |
| QA | 39,1 |
| dev | 22,0 |

### Por quê

O gatilho de Act fora de cadência de §5c disparou: **o footprint total cresceu dois giros seguidos sem nenhuma remoção registrada**. Em quatro dias e cinco versões de processo (v3.17→v3.21), a carga fixa subiu **+6,7%** e nenhum papel registrou corte. Nenhum papel isolado cruzou o limiar de 20%, então o gatilho que valeu foi o do crescimento sem remoção — o menos visível dos três, e o que mede exatamente o modo de falha que §5c existe para conter.

A remoção escolhida é a mais defensável por evidência: **§5c era a maior seção de `workflow.md`** (9,2 KB de 59,4 — 15,5% do arquivo), e carregava **três parágrafos de arqueologia do modo `consult`**, um comando que não existe mais em lugar nenhum do repositório (`grep` de `\bconsult\b` em `roles/`, `commands/`, `agents/`: zero). A seção que existe para impedir inchaço era a mais inchada do documento, e parte do peso era história de um comando extinto.

### O que mudou

| Arquivo | Onde | O quê |
|---|---|---|
| `workflow.md` | §5c, parágrafo "Não existe mais broadcast dos seis" | Reescrito como **regra viva** ("Chame só quem a questão toca"), absorvendo o ganho nos dois eixos que o parágrafo separado de "A lição de R3" explicava |
| `workflow.md` | §5c, parágrafo "A lição de R3 sobreviveu ao comando que a originou" | **Removido** — narrava a migração do passo 1 do `consult` extinto para o `/sm agreement`; o que governa hoje ficou no parágrafo acima |
| `workflow.md` | §5c, parágrafo "Sem número fechado, de propósito" | **Comprimido** de 5 linhas para 2, preservando a única norma que ele carregava: a tabela sustenta ordem de grandeza, não delta exato |
| `workflow.md` | §5c, item 3 de "Três coisas que a carga fixa não mostra" | "No broadcast, **as seis saídas** retornam" → cada saída de subagente retorna, uma por papel disparado — o broadcast dos seis não existe mais |

**O que foi preservado de propósito:** a definição dos dois números, a tabela de custo por comando, o comando de remedição, os gatilhos e o bloco de pegada estática × consumo real. Nada normativo saiu.

### Quem passa a ser cobrado de forma diferente

Ninguém. É remoção de texto morto: nenhuma regra, gate ou verificação mudou. O SM ganha um §5c 6% menor para ler a cada giro.

### Como saberemos que funcionou

**Saldo final do giro inteiro** (as três mudanças somadas, medido no fecho):

| Medida | Início do giro | Fecho | Δ |
|---|---:|---:|---:|
| Carga fixa do grupo | 76,7 KB | **75,3 KB** | **−1,4 KB** |
| `workflow.md` §5c | 9,20 KB | **9,00 KB** | −0,20 KB |
| `workflow.md` | 59,4 KB | **59,25 KB** | −0,15 KB |
| `roles/scrum-master/` (sem changelogs) | 198,8 KB | **198,6 KB** | −0,2 KB |

**O corte em §5c foi quase anulado pela própria mudança que o giro produziu.** A remoção da arqueologia do `consult` tirou 0,54 KB; o parágrafo novo que fechou a contradição de propriedade devolveu 0,86 KB, e §5c chegou a ficar **maior** que no início (9,52 KB) — a seção que existe para impedir inchaço, inchada pelo giro que a governa. Corrigido no fecho: o parágrafo foi comprimido de 0,86 para 0,34 KB, movendo o racional para esta entrada (R17 — a análise vive no changelog, a norma no normativo), e §5c fechou em 9,00. Fica registrado porque é o modo de falha que §5c nomeia, acontecendo dentro dela.

O indicador do próximo giro é que a linha "Total do grupo" pare de subir sem remoção — hoje ela subiu 6,7% com zero cortes registrados, e este giro devolveu 1,4 KB.

### Conflitos com o processo vigente

Nenhum. §5c manda que todo giro considere remover; esta entrada é o giro cumprindo a própria regra.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento (teto de 3) | bloco `## v3.19` capturado antes da remoção (57 linhas) × relocado em `process-changelog-archive.md:11-70` | 60 linhas = 57 do bloco + linha em branco + `---` + linha em branco; zero linhas de conteúdo fora do separador. `## v3.19` no vivo: 0 ocorrências | ✅ |
| Extração/remoção | `(Get-Item workflow.md).Length` e recorte de §5c, antes/depois | §5c 9,20 → 8,66 KB após a remoção isolada; **9,00 KB no fecho**, depois do parágrafo novo da terceira mudança e da compressão dele. Arquivo: 59,4 → 59,25 KB | ✅ |
| Substituição de padrão | `Select-String "\bconsult\b"` em `roles/**/*.md`, `commands/*.md`, `agents/*.md` | **0** ocorrências antes e depois — o termo já estava extinto no código; o que saiu foi a narrativa sobre ele | ✅ |
| Medição de footprint | `Get-ChildItem agents,commands -File | Select Name,Length`, somado por papel; `roles/<papel>/` recursivo excluindo `process-changelog*` | tabelas acima | ✅ |

### Segunda remoção — autorizada pelo stakeholder, em `commands/` (addendum do mesmo giro, 18/09/2026)

O stakeholder autorizou, no formulário de fecho, comprimir o parágrafo **"Registro de consumo"**, duplicado quase palavra por palavra nos **7 arquivos** de `commands/`. Aplicado nos sete: a instrução inteira foi preservada (quando gravar, quais campos, R7 para número indisponível, o no-op quando o arquivo não existe, e em `team.md` a linha por subagente mais os três modos que não disparam agente); saiu a explicação repetida.

| Medida | Antes | Depois | Δ |
|---|---:|---:|---:|
| Parágrafo, por arquivo | ~516 chars | ~316 chars | −39% |
| Carga fixa por papel | PO 17,7 · SM 16,4 · UX 11,8 · QA 11,7 · Arq 11,4 · dev 7,7 | 17,4 · 16,1 · 11,6 · 11,5 · 11,2 · 7,5 | −0,2 a −0,3 KB |
| **Total do grupo** | **76,7 KB** | **75,3 KB** | **−1,4 KB (−1,8%)** |

**Desvio de medição registrado (R19).** A proposta levada ao stakeholder dizia "~1,1 KB por arquivo, 6–10% da carga fixa, −70%". **Estava errada, e por um erro de método:** o recorte automático do bloco ia do título `## Registro de consumo` até o **fim do arquivo** — como é a última seção de cada comando, arrastava junto o gancho de R22 (v3.20) e a linha de fecho. O parágrafo de consumo sozinho era ~0,5 KB, não ~1,1 KB. O ganho real é **−1,4 KB no grupo (−1,8%)**, não os ~5 KB projetados. A decisão do stakeholder não muda com o número certo — é remoção de duplicação literal, sem perda normativa —, mas o número que a sustentou estava inflado em ~2×, e fica registrado. **Lição para o próximo giro:** recorte de seção por "até o próximo `##`" mede errado na última seção do arquivo; medir o parágrafo, não o resto do arquivo.

### Terceira mudança — a contradição de §5c fechada por decisão do stakeholder (18/09/2026)

**A tensão:** §5c mandava cortar prioritariamente na carga fixa (`agents/` + `commands/`), e esses são justamente os dois grupos que o `/review` não edita. O normativo apontava para um lugar que o comando não alcança.

**Escalado ao stakeholder com três saídas** — estender a exceção de curadoria do SM para cobrir remoção de duplicação literal; manter como está, com autorização caso a caso; ou tirar a carga fixa do ciclo. **Decisão: manter como está**, tornando-o explícito no texto.

| Arquivo | Onde | O quê |
|---|---|---|
| `workflow.md` | §5c, após "Onde o corte rende mais" | Parágrafo novo: **"O corte de maior valor é proposta, nunca aplicação direta."** Os dois primeiros lugares da lista são do stakeholder; o Act mede, encontra e propõe com texto pronto, e ele autoriza item a item no fecho. A exceção de curadoria do SM **não** cobre remoção nesses arquivos — só coerência de referência cruzada. Só o item (3), o conjunto sob demanda, o `/review` aplica sozinho |

**Nenhum poder foi alargado.** A mudança é de redação: o que já era prática (e foi o que aconteceu neste giro) passa a estar escrito, e a contradição entre "corte aqui" e "não edite aqui" desaparece. O racional ficou no próprio §5c, com o caso da v3.22 como evidência: a projeção de −5 KB que virou −1,4 KB real só não virou edição às cegas porque passou pelo stakeholder.

**Como saberemos que funcionou:** nenhum giro futuro aplica corte em `agents/`/`commands/` sem autorização registrada no fecho, e nenhum giro volta a escalar esta mesma pergunta como se estivesse aberta.

## v3.21 — Product Backlog deixa de conter a História: índice com ponteiro, conteúdo em arquivo próprio do PO (SM, parte normativa) — 18/09/2026

**Instrução:** *(stakeholder, via `/review note`, item 2)* "As histórias que o po desenvolve devem ficar em outro arquivo que não o ProductBacklog pois está ficando um arquivo muito grande."

**Classificação:** propriedade de artefato + formato de documento. O item se divide em duas Tasks: esta (normativa — matriz de propriedade e R20, SM) e uma seguinte, do PO, sobre os próprios modelos (`product-backlog.md`, `user-story.md`, `README.md`, `skills.md`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `artifact-ownership.md` | matriz §1, linhas "Histórias" e "Product Backlog" | Histórias passam a `.team-project/product-owner/stories/`, um arquivo por História (`<H-ID>-<slug>.md`); o Product Backlog é redefinido como **índice ordenado**, não o conteúdo |
| `artifact-ownership.md` | **§1d nova** | Critério explícito: o que fica no Product Backlog (índice, régua, plano de entrega, requisitos em elaboração, ressalvas, decisões pendentes, fora de escopo) × o que sai (só o conteúdo por História — regras, protótipos, critérios de aceite, portão ③); e a forma de verificação |
| `artifact-ownership.md` | §4 Convenções | Linha nova: nome de arquivo de História, `<H-ID>-<slug>.md`, mesmo padrão dos Planos de Implementação |
| `working-rules.md` | R20 — corpo | "A História vive no Product Backlog" → vive em arquivo próprio, indexada pelo Product Backlog |
| `working-rules.md` | R20 — "SM verifica" | Ganha a forma de verificar que o índice não voltou a inchar com conteúdo de História |
| `working-rules.md` | tabela de indicadores da retrospectiva, duas linhas de R20 | Coluna "Fonte" corrigida para "arquivo da História" onde antes dizia "Product Backlog"; a segunda linha passa a cobrir também a recaída (conteúdo de volta ao índice) |
| `workflow.md` | §1 (tabela "Duas unidades" + frase), §2 (diagrama), §2a (etapa 1) | Coerência: "Vive em" da História, a frase "conjunto das Histórias = Product Backlog", o diagrama e a saída da etapa 1 — todos ajustados à nova estrutura (achado na reavaliação do conjunto, não pedido pelo item) |
| `deliverables/README.md` | linha sobre "Depois do portão ②..." | Mesma coerência — a História vive em arquivo, o Backlog é índice |
| `deliverables/team-project/README.md` | manifesto (linha `product-backlog.md`, linha nova `stories/`) + nota "Histórias:" | Manifesto ganha linha para a pasta nova; nota final perde a opcionalidade ("à escolha do projeto") |
| `roles/scrum-master/templates/project-context.md` | linha `product-owner/product-backlog.md` + linha nova `product-owner/stories/` | Mesma coerência no modelo que gera o `.team-project/README.md` §4 |

### Por quê
O Product Backlog crescia sem limite porque acumulava o **texto de cada História**, não só a lista delas — o mesmo modo de falha que R17 já corrigiu no changelog do processo (v1.0→v1.8, 12× em nove versões), agora no artefato do PO. `user-story.md` já previa a extração como opção ("no arquivo da História ou em seção própria deste documento — a escolha é do projeto"); esta entrada fecha a opção, não inventa a estrutura.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| PO | escreve cada História em arquivo próprio, sempre — deixa de valer a opção "seção do backlog"; mantém os dois documentos (índice e arquivo), ambos seus |
| SM | ao verificar R20, confere também que a tabela de Histórias do Product Backlog não carrega conteúdo — só índice com ponteiro |
| Demais papéis | nenhuma — leem a História onde sempre leram (o PO aponta o caminho) |
| stakeholder | recebe a Task seguinte (PO) para aplicar nos próprios modelos, e duas propostas de texto pronto para `commands/po.md` (abaixo) |

### Conflitos com o processo vigente
Um, já analisado antes de aplicar (não é conflito de intenção): parecia contradizer R20 ("A História vive no Product Backlog") e a linha da matriz ("Product Backlog = o conjunto das Histórias"), mas R20 fixa **propriedade e locus lógico** (a História é do PO, em contraste com a Task, do SM) — não layout físico de arquivo; e `user-story.md:22` já previa a extração como opção do projeto, então a instrução remove a opcionalidade, não inverte a regra. Resolvido sem escalar ao stakeholder, registrado em uma linha na §1d nova.

### Como saberemos que funcionou
A próxima História escrita (`/po story <ID>`) nasce em `.team-project/product-owner/stories/<H-ID>-<slug>.md`, e o Product Backlog ganha só a linha de índice com o link. Nenhuma seção "Regras funcionais"/"Protótipos"/"Critérios de aceite"/"Aprovação — portão ③" aparece dentro do Product Backlog a partir de agora.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento (teto de 3, `process-changelog.md:10`) | `git show HEAD` não serve de baseline aqui — o HEAD do repositório está muitas versões atrás do estado da sessão (drift pré-existente, não desta Task); verificação feita por leitura direta: bloco `## v3.18` capturado por `Read` antes da remoção (52 linhas de conteúdo) × bloco relocado em `process-changelog-archive.md:11-62` (52 linhas), conferido título a título e linha de tabela a linha de tabela | 0 diferenças de conteúdo — só o separador `---` que a archive acrescenta depois, fora das 52 linhas contadas | ✅ |
| Substituição de padrão | `Select-String -Path artifact-ownership.md,working-rules.md,workflow.md,deliverables\README.md,deliverables\team-project\README.md,templates\project-context.md -Pattern "A História vive no Product Backlog","conjunto das Históri","à escolha do projeto"` | 0 ocorrências nos seis arquivos do meu alcance | ✅ |
| Substituição de padrão | mesmos seis arquivos, `-Pattern "stories/","§1d"` | 14 ocorrências — `artifact-ownership.md:12,24,109,124,179`; `working-rules.md:139,142,194`; `workflow.md:9,12`; `deliverables/README.md:83`; `deliverables/team-project/README.md:24,34`; `project-context.md:31` — cada uma lida no contexto: todas coerentes com a estrutura nova (matriz, §1d, R20, indicadores, workflow, os dois READMEs de entregável, o modelo de contexto) | ✅ |
| Extração/remoção | linhas de `artifact-ownership.md` antes/depois (`(Get-Content ...).Count`) | 164 → 183 linhas (nova §1d + linha de §4) | ✅ — o crescimento é a regra nova, não inchaço; §1d é a mesma forma de §1c |
| Fronteira não ultrapassada | `git status --porcelain` + `git diff HEAD` por arquivo | 11 arquivos modificados no total; 8 são desta entrada (os de "O que mudou" + `process-changelog*.md`); os outros 3 (`note.md`, `roles/scrum-master/README.md`, `roles/scrum-master/skills.md`) são resíduo não commitado da v3.20 anterior, confirmado por `git diff` (conteúdo de R22, não desta instrução). Nenhum `roles/product-owner/`, `commands/`, `agents/` tocado por mim | ✅ |

### Pendente do stakeholder
**Roteamento à Task seguinte (PO), fora do meu alcance — não aplicado:**
- `roles/product-owner/templates/product-backlog.md:4` — "O Product Backlog é o conjunto das Histórias" → "é o índice ordenado das Histórias"; `:22` — remover a opcionalidade ("no arquivo da História ou em seção própria... a escolha é do projeto") e fixar `.team-project/product-owner/stories/<H-ID>-<slug>.md`; a tabela de Histórias ganha o link por linha.
- `roles/product-owner/templates/user-story.md:3` — "vive no Product Backlog" → "vive em arquivo próprio (`.team-project/product-owner/stories/`), indexada pelo Product Backlog".
- `roles/product-owner/README.md:129,132` — mesma coerência: "o conjunto das Histórias" → "o índice das Histórias"; "`.team-project/product-owner/` (arquivo ou seção do backlog)" → "`.team-project/product-owner/stories/` (arquivo próprio, obrigatório)".
- `roles/product-owner/skills.md` — sem menção direta encontrada; conferir na Task do PO se algo depende da estrutura antiga.

**Duas propostas de texto pronto para `commands/po.md`** (`commands/*` é do stakeholder — não aplicado):
```
Linha 13, trecho "(o conjunto das Histórias **e o plano de entrega**)" →
"(o **índice** das Histórias, com o plano de entrega — cada História vive em arquivo próprio sob `.team-project/product-owner/stories/`)"

Linha 20, trecho "ordenar o Product Backlog — que é o **conjunto das Histórias** —" →
"ordenar o Product Backlog — que é o **índice das Histórias** —"
```
**Mudança de comportamento de agente/comando não se aplica ainda** — `commands/po.md` não foi tocado; as duas propostas só valem, se aprovadas, após reiniciar a sessão e depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

### PO — parte funcional aplicada

Itens roteados acima: **aplicados**.

| Documento | Mudança |
|---|---|
| `product-backlog.md:4,16-22,69-70` | Cabeçalho vira índice; tabela linka ID→`stories/<H-ID>-<slug>.md`; opcionalidade sai |
| `user-story.md:3` | vive em arquivo próprio, indexada pelo Backlog; **decisão** — arquivo nasce no **Esboço** (senão o índice linkaria vazio) |
| `README.md:52-67,129-133` | `/po story`: Esboço cria arquivo+linha; Detalhe só edita o arquivo; índice atualiza o Estado |
| `skills.md` | conferido — sem ocorrência |

**Evidência (R19)** — `Select-String` nos 3 arquivos: "seção própria\|escolha é do projeto\|conjunto das Histórias" → 0; "stories/" → 7 (`product-backlog.md:4,18,22`; `user-story.md:3,7`; `README.md:57,133`), lidas no contexto — coerentes. ✅

— PO, 18/09/2026

### Addendum — 18/09/2026: as duas propostas de `commands/po.md` foram aprovadas e aplicadas

O stakeholder aprovou no formulário de fecho do `/review`. `commands/po.md:13` e `:20` passaram de "o **conjunto** das Histórias" para "o **índice** das Histórias" — a contradição entre o comando e o normativo desta entrada está fechada.

**Achado novo, não aplicado** (surgiu ao abrir o arquivo, fora do que foi aprovado): `commands/po.md:19`, no modo `story`, ainda diz que o esboço *"entra no Product Backlog sem detalhar"*. Pela decisão do PO nesta entrada, o esboço passa a criar **o arquivo da História e a linha de índice**, na mesma sessão. É mudança de comportamento de comando, não coerência de referência cruzada — proposta ao stakeholder, na fila do `/review` seguinte. Texto pronto: *"valor em uma frase, origem rastreada, tamanho grosseiro; nasce em `.team-project/product-owner/stories/<H-ID>-<slug>.md` e ganha a linha correspondente no índice do Product Backlog, na mesma sessão, sem detalhar"*.
---


## v3.20 — Pendência do stakeholder resolvida em formulário: R22 ganha o meio de apresentação, restrito a quem orquestra (SM) — 18/09/2026

**Instrução:** *(stakeholder, via `/review note`, item 1)* "As pendências do Stackholder devem ser sempre apresentadas modo formulário para resolução com a última opção abrindo para mais esclarecimentos."

**Classificação:** regra de trabalho — R22 (v3.6) evolui; não nasce R25. A forma da pergunta já existia (pergunta + por que bloqueia, alternativas descritas, recomendação, via de mais contexto); faltava o **meio de apresentação**.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `working-rules.md` | R22 — título, corpo, Evita, SM verifica | Título ganha "e a resolução é em formulário". Corpo acrescenta dois parágrafos: **quem** apresenta (a sessão que orquestra a invocação — única com `AskUserQuestion`; nenhum `agents/*.md` a lista) e **quando** (no momento da resolução, não no do registro em tabela). Papel entrega a estrutura fixa; a orquestração a renderiza em formulário, com a via de mais contexto sempre a última opção |
| `working-rules.md` | "Resumo em uma tela" + indicador da retrospectiva | Título e linha de indicador acompanham o enunciado novo — inclui "resolvida em texto corrido" como ocorrência de R22 ignorada |
| `workflow.md` | §5a passo 5 · "O que o SM escala" · §6 diagrama de escalação · §6 texto pós-diagrama | As quatro citações que hoje enumeram a forma de R22 passam a citar também o formulário e a última opção fixa |
| `roles/scrum-master/skills.md` §10, `roles/scrum-master/README.md` (`/sm onboarding`) | Onboarding | Mesma coerência nas duas citações que enumeram a forma de R22 por extenso |

### Por quê
R22 já fixava **o quê** perguntar (as quatro peças) mas nunca fixava **o meio**: nada impedia — nem hoje impede, sem esta entrada — um papel de devolver a estrutura em texto corrido, e nada dizia quem a transforma em formulário de fato. O gatilho que obriga a forma exata: nenhum `agents/<papel>.md` carrega `AskUserQuestion` (confirmado nos seis frontmatters antes de escrever a regra) — só a sessão que orquestra a invocação a tem. Uma regra que exigisse do papel "apresente em formulário" nasceria inaplicável, cobrando de quem não tem a ferramenta; a solução é dividir a responsabilidade — o papel entrega a estrutura pronta, a orquestração a renderiza — e é isso que o texto novo fixa.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Os seis papéis (`agents/*`) | Nenhuma mudança de ferramenta — continuam sem `AskUserQuestion`, de propósito. A cobrança nova é entregar a **estrutura fixa** de R22, nunca a pergunta em prosa; devolver em prosa é achado de processo contra o papel |
| Sessão que orquestra (`/sm`, `/po`, `/arc`, `/team`, `/review` e os demais comandos que repassam decisão ao stakeholder) | Passa a **renderizar em `AskUserQuestion`** toda pergunta que o papel devolveu na forma de R22, via de mais contexto como última opção — nunca repassar "na íntegra" em texto corrido. Essa parte só produz efeito prático depois que `commands/*.md` incorporar a proposta abaixo (não aplicada — é do stakeholder) |
| stakeholder | Recebe cinco propostas de texto pronto (abaixo) e um roteamento aberto ao PO/Arquiteto |

### Conflitos com o processo vigente
Nenhum de conteúdo — as quatro peças de R22 continuam as mesmas; esta entrada fixa o meio e o momento, sem contradizer nenhuma linha existente. Ponto de atenção, não conflito: `roles/product-owner/README.md:16,115`, `roles/product-owner/templates/functional-analysis.md:38,46` e `roles/architect/README.md:48` seguem descrevendo a escalação como "até 3 opções e recomendação" / "com recomendação", sem citar R22 nem a via de mais contexto — já era roteamento aberto desde a v3.6 (`process-changelog-archive.md` v3.6, "Roteamento aberto") e segue aberto, agora também sem o formulário; fora do meu alcance (PO, Arquiteto), listado abaixo.

### Como saberemos que funcionou
Toda citação de R22 dentro do alcance do SM (`working-rules.md`, `workflow.md`, `skills.md`, `README.md`) menciona o formulário e a última opção — checável por `grep` (feito nesta entrada). Efeito de comportamento — a próxima pergunta de R22 chegando como cartões de `AskUserQuestion` em vez de texto corrido — só é verificável depois que o stakeholder aprovar e aplicar a proposta em `commands/*.md`, e a sessão reiniciar.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento (teto de 3, `process-changelog.md:10`) | `Compare-Object` do bloco `## v3.17` pré-sessão (`git show HEAD:...`, 78 linhas) × relocado em `process-changelog-archive.md` (79 linhas) | 1 diferença, a linha separadora `---` que a archive acrescenta entre entradas (mesmo padrão das demais); 0 diferenças de conteúdo | ✅ |
| Checagem semântica (premissa da regra) | leitura do frontmatter `tools:` dos seis `agents/*.md` | nenhum lista `AskUserQuestion` — confirma que a regra não pode cobrar a renderização do papel, só da orquestração | ✅ |
| Substituição de padrão | `Select-String -Path roles\scrum-master\process\working-rules.md,roles\scrum-master\process\workflow.md,roles\scrum-master\skills.md,roles\scrum-master\README.md -Pattern "R22"` | 9 ocorrências: `working-rules.md:150,202,239` (título/corpo, indicador, Resumo); `workflow.md:150,162,385,421` (§5a passo 5, "O que o SM escala", diagrama §6, pós-diagrama §6); `skills.md:138`; `README.md:38` — cada uma lida no contexto: todas as que enumeram a estrutura por extenso agora citam formulário/última opção. Fora desta busca (fora do alcance do SM ou citação por pointer, não por enumeração): `pending.md`, `gap-record.md`, QA — deixadas intactas de propósito | ✅ |
| Checagem semântica | contagem `^\| R\d+ \|` e `^### R\d+\.` em `working-rules.md` | 24/24, R1–R24 sem buraco — confirmando que R22 evoluiu, não numerou R25 | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | só `working-rules.md`, `workflow.md`, `skills.md`, `README.md` (de `roles/scrum-master/`) e `process-changelog*.md` no diff; nenhum `commands/`, `agents/`, `roles/product-owner/`, `roles/architect/` tocado | ✅ |

### Pendente do stakeholder
**Cinco propostas de texto pronto**, não aplicadas (`commands/*` é do stakeholder) — inserir antes da linha "Ao receber a resposta…"/"Ao final…" de cada arquivo:

`commands/sm.md`, `commands/po.md`, `commands/arc.md`, `commands/team.md`:
```
Se a saída do agente traz uma pergunta na forma de R22 (pergunta + por que bloqueia, alternativas descritas, recomendação, via de pedir mais contexto), não a repasse em texto corrido: chame `AskUserQuestion`, uma opção por alternativa descrita, com a via de pedir mais contexto sempre como a última opção. É você — a sessão que orquestrou — quem tem essa ferramenta; o agente não a tem.
```
`commands/review.md`, na seção "Como conduzir", passo 1, onde hoje diz *"Conflito com regra vigente **não se resolve sozinho**: apresente as duas posições e **pare** para decisão do stakeholder"*:
```
Apresente as duas posições em `AskUserQuestion`, com a via de pedir mais contexto como última opção — não em texto corrido.
```

**Roteamento aberto** (fora do alcance do SM, para o `/review` seguinte): `roles/product-owner/README.md:16,115`, `roles/product-owner/templates/functional-analysis.md:38,46` (PO) e `roles/architect/README.md:48` (Arquiteto) — descrevem escalação ao stakeholder sem citar R22 nem a via de mais contexto; pendente desde a v3.6, agora também sem o formulário.

**Mudança de comportamento de agente/comando não se aplica ainda** — nenhum `agents/`/`commands/` foi tocado nesta entrada; as cinco propostas só valem, se aprovadas, após reiniciar a sessão e depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

### Addendum — 18/09/2026: as cinco propostas foram aprovadas e aplicadas

O stakeholder aprovou as cinco no formulário de fecho do `/review` (a própria R22 desta entrada, exercida pela sessão que orquestra). Aplicadas por ele, via `/review`, nos arquivos que são dele:

| Arquivo | O que entrou |
|---|---|
| `commands/sm.md:33` · `commands/po.md:37` · `commands/arc.md:28` · `commands/team.md:87` | O parágrafo do gancho, imediatamente **antes** da linha "Ao receber a resposta…"/"Ao final…" |
| `commands/review.md:54` | "apresente as duas posições" → "apresente as duas posições em `AskUserQuestion`, com a via de pedir mais contexto como última opção — não em texto corrido" |

**Em vigor só após reiniciar a sessão**, e nos demais projetos só depois de `git push` + `claude plugin marketplace update team` + `claude plugin update team@team`.

**Achado novo, não aplicado** (surgiu ao abrir `commands/po.md`, fora do que foi aprovado): `commands/po.md:25` ainda diz *"escalação ao stakeholder com no máximo 3 opções e uma recomendação"* — contradiz R22, que não fixa quantidade e exige a via de pedir mais contexto. É irmão do roteamento aberto desde a v3.6. Fica na fila do `/review` seguinte.

---

## v3.19 — Pasta `sprints/<n>/` para Review/Retrospectiva/snapshot, burndown desenhado (R24), tríade R18, duas contagens e uma contradição entre normativos (SM) — 16/09/2026

> Fecho de `note.md`: onde vivem os documentos de execução do sprint. Diagnóstico prévio: Histórias/Tasks já têm lugar; Planning não precisa de artefato próprio; Review/Retro tinham modelo sem caminho persistido; burndown não existia (nem artefato nem dado).

**Instrução:** *(stakeholder, via coordenador)* Decisão 1 — pasta física por sprint (não arquivo único): `.team-project/scrum-master/sprints/<n>/review.md`, `retrospective.md`, `sprint-backlog-snapshot.md`; Histórias/Tasks ficam de fora; convivência com `consumption-log.md` (vivo+archive) declarada, não uniformizada por conta própria. Decisão 2 — desenhar o burndown de ponta a ponta (o quê mede, de onde sai o dado, onde persiste, modelo, verificação), realista sobre custo. Num segundo turno, o coordenador apontou 3 furos na 1ª aplicação — tríade do R18 ausente, as duas contagens de regras (que eu tinha deixado como pendência por bloqueio da rodada anterior) autorizadas a aplicar, e uma contradição entre `review-contract.md` e `commands/review.md` sobre o alcance da exceção de coerência de referência cruzada, com direção de resolução já dada pelo stakeholder.

**Classificação:** propriedade de artefato (pasta `sprints/<n>/`, Registro de transições, burndown) + regra de trabalho (**R24** nova) + coerência de referência cruzada (contagem de regras, `review-contract.md`×`commands/review.md`) + entrega (R18).

### O que mudou
| Documento | Mudança |
|---|---|
| `working-rules.md` | **R24 nova** (Bloco C): transição de Task vira linha no Registro de transições; granularidade exata na abertura/fechamento, por rodada de `/sm board` nos estados intermediários. Indicador nas duas tabelas de aplicação |
| `artifact-ownership.md` | Sprint Backlog ganha Registro de transições; Registro de sprint (Review/Retro/snapshot) migra para `sprints/<n>/`; burndown com dono/caminho/regra; **§1c nova** — critério vivo+archive × pasta numerada, e tensão residual com `consumption-log` devolvida ao stakeholder |
| `templates/burndown.md` (novo) | Linha de base, série por evento, fechamento, custo declarado (reaproveita `/sm board`) |
| `templates/sprint-backlog.md` | Seção "Registro de transições" + regra de preenchimento + nota de snapshot no fechamento |
| `templates/sprint-review.md`, `templates/retrospective.md` | Persistência em `sprints/<n>/`; retro ganha indicador R24, linhas de encerramento (snapshot + burndown fechado) e regra de ordem |
| `workflow.md` | §2a passo 8, §5e (abertura da pasta na Planning, persistência Review/Retro, checklist), **§5f nova** (mecânica do burndown) |
| `roles/scrum-master/README.md`, `skills.md`, `project-context.md`, `deliverables/team-project/README.md` | Roteiro/tabelas/manifesto/árvore atualizados para `sprints/<n>/` e o burndown; `consumption-log.md` somado à árvore (já existia sem constar — corrigido de passagem) |
| `.claude-plugin/plugin.json`, `CHANGELOG.md`, `README.md` (raiz) | Tríade do R18: `3.18.0`→`3.19.0`; entrada nova em `CHANGELOG.md` |
| `README.md:181`, `agents/scrum-master.md:45` | Contagem "23/R13-R23"→"24/R13-R24" — **autorizado nesta rodada pelo stakeholder** |
| `review-contract.md`, `commands/review.md` | Exceção de coerência de referência cruzada do SM explicitada como válida para os **quatro grupos** igualmente (não só guias de raiz), nunca para comportamento/roteiro/regra — **autorizado nesta rodada**, resolve contradição entre os dois documentos |

### Por quê
Review/Retro sem caminho persistido se perdiam a cada sprint (o próprio sintoma de `note.md`); burndown sem dado datado seria reconstituído de memória no fechamento (modo de falha de R7, agora em processo). Pasta numerada evita fragmentar Histórias/Tasks, que têm dono em outro lugar. Tríade do R18 é par obrigatório do changelog do processo. As duas contagens e a contradição `review-contract`×`commands/review` são achado de coerência de referência cruzada — a contagem manual já falhou 9 vezes (`process-changelog-archive.md`); candidata a virar derivada, não corrigida agora (fora do escopo).

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | abre/fecha `sprints/<n>/` na Planning/close; grava o Registro de transições em `/sm board` e `/sm close`; a exceção de referência cruzada agora cobre os quatro grupos igualmente, mas contradição de sentido entre normativos continua exigindo autorização nomeada |
| PO, Arquiteto, dev, QA | nenhuma — granularidade do burndown limitada à cadência de `/sm board`, de propósito |
| stakeholder | ponto de curadoria devolvido (convivência `consumption-log`×`sprints/<n>/`, §1c); as duas contagens e a contradição deixaram de ser pendência |

### Conflitos com o processo vigente
Não resolvido por mim: convivência de dois padrões de retenção em `.team-project/scrum-master/` — critério em §1c, decisão de uniformizar é do stakeholder. Resolvido sob autorização nomeada: contradição entre `review-contract.md:69` (exceção valia para os quatro grupos) e `commands/review.md` (só aplicava aos guias de raiz) — alinhados à leitura ampla; não é o SM decidindo o próprio alcance.

### Como saberemos que funcionou
Próximo `/sm sprint plan`/`/sm review`/`/sm close`/`/sm sprint close` populam e fecham `sprints/<n>/` sem achado. Próxima regra nova (R25) chega com as contagens já corrigidas no mesmo commit, não como pendência.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento (teto de 3, `process-changelog.md:10`) | `Compare-Object` do bloco `## v3.16` (50 linhas) pré-sessão × relocado | 0 diferenças | ✅ |
| Extração/criação | `(Get-Content templates\burndown.md).Count` | 0→33 linhas | ✅ |
| Substituição/extensão | `Select-String -Pattern "sprints/<n>/"` em `roles\scrum-master\**\*.md` + manifesto | ocorrências em 8 arquivos, cada uma lida no contexto, coerentes com criação (Planning)/fechamento (`sprint close`) | ✅ |
| Checagem semântica | contagem `^\| R\d+ \|` e `^### R\d+\.` em `working-rules.md` | 24/24, R1–R24 sem buraco | ✅ |
| Tríade do R18 | `plugin.json`, topo `CHANGELOG.md`, banner `README.md` | os três `3.19.0` | ✅ |
| Substituição de padrão | `Select-String -Pattern "23 regras\|R13-R23"` em `*.md` fora de changelogs | 0 ocorrências (varredura completa da RAIZ) | ✅ |
| Substituição de padrão | `Select-String -Pattern "24 regras\|R13-R24"` em `README.md`, `agents\scrum-master.md` | 2, uma por arquivo, lidas no contexto | ✅ |
| Substituição de padrão | texto antigo de `commands\review.md` (exceção só nos guias de raiz) | 0 ocorrências restantes | ✅ |
| Substituição de padrão | `"válida para os quatro grupos"` em `review-contract.md` + `commands\review.md` | 2, uma por arquivo, coerentes entre si | ✅ |
| Fronteira, com autorização nomeada | `git status --porcelain` | `agents/scrum-master.md` e `commands/review.md` entram na lista nesta rodada, ambos citados em "O que mudou" com a autorização; nenhum outro arquivo desses grupos tocado | ✅ |
| Autocorreção de integridade (achada nesta sessão) | edição que reabria `## v3.18` perdeu o cabeçalho sem perder o corpo; corrigido e verificado por `Compare-Object` do corpo `## v3.18`→`## v3.17` (55 linhas) contra `git show HEAD` | 0 diferenças | ✅ |

### Pendente do stakeholder
Convivência `consumption-log` (vivo+archive) × `sprints/<n>/` (pasta numerada) em `.team-project/scrum-master/` — critério em §1c, decisão de uniformizar é do stakeholder. Achado de processo sem correção nesta rodada: contagem de regras deveria ser derivada, não copiada à mão (candidata a `/review metrics`/`/review audit`).

**Nada mais pendente sobre `agents/`/`commands/`.** As duas contagens e o alinhamento de `commands/review.md` foram aplicados sob autorização explícita do stakeholder nesta rodada. **Mudança de comportamento de agente/comando se aplica** — `agents/scrum-master.md` e `commands/review.md` tocados: só valem após reiniciar a sessão, e só chegam aos projetos após `git push` + `claude plugin marketplace update` + `claude plugin update`.

---

## v3.18 — As três decisões escaladas em v3.17 fechadas: arquivamento por sprint, granularidade definitiva, e as duas propostas aplicadas sob a restrição de escopo `.team-project/` (SM) — 15/09/2026

> **Fecho da v3.17.** As duas decisões que ficaram escaladas (retenção, granularidade) e as duas propostas de texto pronto (gravação em `commands/*`, exibição em `team-version.md`) — todas pendentes na entrada anterior — voltam decididas/autorizadas pelo stakeholder, com uma restrição nova sobre a proposta de gravação.

**Instrução:** *(stakeholder)* (1) Retenção: **arquivar por sprint** — "no fechamento do sprint, as linhas do período vão para um arquivo histórico; o registro vivo guarda o sprint corrente mais os totais acumulados", espelhando o padrão de R17. (2) Granularidade: **toda invocação** — qualquer subagente de papel que termina vira linha, com Task/História quando houver e `n/a` quando não; deixa de ser provisório. (3) Aplicar as duas propostas (`commands/*` e `team-version.md`), **com uma condição**: *"esse registro é somente aplicado na versão instalada do plugin, ou seja, nessa em que estamos não há necessidade de registro"* — a gravação só ocorre onde `.team-project/` existe; o clone-fonte do plugin, onde o `/review` roda, não grava.

**Classificação:** propriedade de artefato (retenção e escopo do registro) + cerimônia (arquivamento amarrado ao `/sm sprint close` já existente) + comportamento de agente (gravação em `commands/*`, exibição em `team-version.md`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/templates/consumption-log.md` | Regras + corpo do modelo | Retenção: arquivar por sprint no `/sm sprint close`, para `consumption-log-archive.md` (`## Sprint <n>`, íntegro); `## Registro` fica só com o sprint corrente, `## Totais por papel` acumula sem reset; granularidade: "pendente" removido, toda invocação vira linha; linha nova de **escopo** — só existe onde `.team-project/` existe |
| `roles/scrum-master/process/workflow.md` | §5e (Sprint Retrospective) + "Como o SM verifica que o sprint aconteceu" | Passo de arquivamento do registro de consumo amarrado à cerimônia existente, sem inventar cerimônia nova; item novo na lista de verificação |
| `roles/scrum-master/README.md` | `/sm sprint close` | Frase do passo de arquivamento |
| `roles/scrum-master/templates/retrospective.md` | Encerramento + Regras | Linha "Registro de consumo arquivado" na Encerramento; regra nova sobre a ordem (medir o consumo real do sprint antes de arquivar) |
| `roles/scrum-master/process/artifact-ownership.md` | §1, linha do registro de consumo | "Pendentes do stakeholder" → retenção e escopo decididos, citando esta entrada |
| `commands/sm.md`, `commands/po.md`, `commands/arc.md`, `commands/ux.md`, `commands/qa.md`, `commands/dev.md` | seção nova, antes do parágrafo de repasse ao stakeholder | "Registro de consumo — só onde o registro existe": grava uma linha se `.team-project/scrum-master/consumption-log.md` existir; nunca no clone-fonte |
| `commands/team.md` | idem, antes de "Ao final" | Mesmo texto no plural — uma linha por subagente disparado; nota explícita de que `init`/`update`/`version` não disparam agente e não gravam |
| `commands/review.md` | `## Limites`, linha nova | `/review` nunca grava — roda no clone-fonte, que não tem `.team-project/`, e dispara o Agent do papel direto, não os comandos `/sm`/`/po`/… |
| `team-version.md` | `## 2.` renumerada para "As cinco respostas" + item `e)` novo | Exibição do consumo real acumulado/por período, condicionada à existência do arquivo, com a mesma ressalva de que mede o trabalho dos papéis, não a sessão |
| `.team-project/note.md` | `## Abertas` | Item 3 ("Não há onde consultar o consumo acumulado…") removido — resolvido pelo item `e)` de `team-version.md` |

### Por quê
Sem retenção, o registro de consumo cresceria sem fim — o mesmo modo de falha que R17 já corrigiu no changelog do processo (v1.0→v1.8, 12× em nove versões), agora à espreita num arquivo por projeto em vez de um por plugin. Sem granularidade fechada, cada projeto inventaria seu próprio critério de "o que vale registrar", e o registro deixaria de ser comparável entre sprints. Sem a restrição de escopo explícita, `commands/*` gravaria — ou tentaria gravar — em toda invocação disparada por `/review`, que roda no clone-fonte sem `.team-project/`: a condição "se o arquivo existir" já bastava tecnicamente, mas o stakeholder pediu a intenção por extenso, não só o efeito colateral de uma condição.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | arquiva o registro de consumo a cada `/sm sprint close`, no mesmo ciclo em que fecha a retrospectiva; verifica que a tabela `## Registro` fica vazia depois |
| PO, Arquiteto, UX, QA, dev | ao terminarem uma invocação, a sessão que os disparou (não eles) grava a linha — sem mudança de prática do próprio papel |
| stakeholder | as três decisões e as duas propostas saem da fila; nenhuma pendência nova |

### Conflitos com o processo vigente
Nenhum. A restrição de escopo não contradiz a proposta de v3.17 — ela já dizia "(se `.team-project/scrum-master/consumption-log.md` existir)"; esta entrada só torna a intenção explícita nos três lugares que o stakeholder pediu (`commands/*`, `consumption-log.md`, `artifact-ownership.md`), e acrescenta a quarta menção que ele não pediu mas que fechava o vão (`commands/review.md`).

### Como saberemos que funcionou
Primeiro `/sm sprint close` de um projeto com `consumption-log.md` deixa a tabela `## Registro` vazia e o sprint fechado íntegro em `consumption-log-archive.md`. Primeira invocação de qualquer comando de papel num projeto com o registro grava uma linha; a mesma invocação disparada por `/review` (clone-fonte) não grava nenhuma. `/team version` responde o item `e)` sem inventar número quando o arquivo não existe.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada (pré-condição do teto de 3 — `process-changelog.md:10`, esta entrada some a 4ª) | `Compare-Object` do bloco `## v3.15` pré-sessão (`git show HEAD:...`, 56 linhas) × relocado em `process-changelog-archive.md` (56 linhas) | 0 diferenças | ✅ |
| Substituição de padrão | `Select-String -Path roles\scrum-master\templates\consumption-log.md,roles\scrum-master\process\artifact-ownership.md -Pattern "pendente de decisão"` | 0 ocorrências (as duas linhas que diziam isso foram substituídas pela decisão) | ✅ |
| Substituição de padrão | `Select-String -Path commands\*.md -Pattern "Registro de consumo"` | 7 ocorrências, uma por arquivo (`sm`, `po`, `arc`, `ux`, `qa`, `dev`, `team`), cada uma lida no contexto: singular nos seis primeiros, plural + nota de `init`/`update`/`version` no `team.md` | ✅ |
| Substituição de padrão | `Select-String -Path commands\review.md -Pattern "nunca grava"` | 1 ocorrência, na seção `## Limites`, coerente com o resto da seção | ✅ |
| Substituição de padrão | `Select-String -Path team-version.md -Pattern "gastou de fato"` | 1 ocorrência, item `e)` novo, título da seção 2 renumerado para "cinco respostas" | ✅ |
| Extração/remoção | `.team-project/note.md`: contagem de itens em `## Abertas` antes (1) × depois (0) | seção continua existindo, vazia — estrutura preservada | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | arquivos listados em "O que mudou" + tríade de versão + este bloco; nenhum outro documento do plugin tocado | ✅ |
| Tríade do R18 | `plugin.json`, topo `CHANGELOG.md`, banner `README.md` | os três `3.18.0` | ✅ |

### Pendente do stakeholder
Nada. As três decisões escaladas em v3.17 e as duas propostas foram fechadas nesta entrada. **Mudança de comportamento de agente/comando se aplica** — `commands/*` e `team-version.md` foram tocados: só valem após reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

---

## v3.17 — Registro de consumo do time: propriedade, modelo e gancho no ciclo de eficiência; gravação e exibição propostas ao stakeholder (SM) — 15/09/2026

> **Fecho do `/review note` — três itens, um assunto.** Os três de `RAIZ/note.md` são "não há contabilidade de custo do time", escritos como sintomas separados. Insumo apurado nesta sessão: a coleta não exige mecanismo novo — quando um subagente termina, a sessão que o disparou já recebe tokens e duração (evidência real: 205k/136k/21k/224k/83k nesta sessão); faltava alguém gravar, e onde.

**Instrução:** *(stakeholder, via `/review note`)* (1) "Não sei quanto o time custou neste projeto. Desde o `/team init` não há registro de consumo por papel nem por período..."; (2) "A retrospectiva e o `/review metrics` discutem eficiência sem número real de consumo — só a pegada estática..."; (3) "Não há onde consultar o consumo acumulado do time no projeto sem abrir changelog e somar na mão."

**Triagem:**

| Item | Classificação | Documento-alvo | Papel dono |
|---|---|---|---|
| 1 — sem registro de consumo | propriedade de artefato (novo) | `artifact-ownership.md` + `templates/consumption-log.md` + manifesto `deliverables/team-project/README.md` | SM (aplicado) |
| 2 — eficiência sem número real | etapa de fluxo (`workflow.md` §5c) + formato de documento (`templates/retrospective.md`) | os dois | SM (aplicado) |
| 3 — sem consulta agregada | comportamento de agente (exibição em `/team version`) | `team-version.md` | stakeholder (**proposta**, não aplicada) |

A gravação da linha após cada subagente retornar também é comportamento de agente, em `commands/*` — **proposta**, não aplicada.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `artifact-ownership.md` | §1, linha nova | Registro de consumo do time — dono SM, `.team-project/scrum-master/consumption-log.md`, modelo `templates/consumption-log.md` |
| `roles/scrum-master/templates/consumption-log.md` | arquivo novo (34 linhas) | Uma linha por invocação (data · papel · comando · Task/História · tokens · duração · nota), totais derivados por papel, nota do que o número não mede, relação com `/review metrics` |
| `roles/scrum-master/README.md` | "Documentos que administro" | Linha nova apontando ao modelo |
| `deliverables/team-project/README.md` | Manifesto | Linha nova, classe "estrutura + conteúdo local" |
| `team-init.md` | árvore do passo 2 + prosa | `consumption-log.md` somado a `scrum-master/` (coerência de referência cruzada — SM aplica) |
| `roles/scrum-master/process/workflow.md` | §5c | Parágrafo novo: pegada estática × consumo real convivem, nunca se somam; Check cita os dois quando o registro existe, Act usa a divergência como achado |
| `roles/scrum-master/templates/retrospective.md` | Métricas do sprint + Regras | Linha nova de consumo real por sprint (`n/a` sem registro) + nota de que mede trabalho dos papéis, não a sessão |

### Por quê
A pegada estática de `/review metrics` — hoje a única leitura — mede o custo fixo do *processo*, igual em todo projeto; não mede o que o time gastou *construindo o produto*, que varia por projeto e sprint. Sem o segundo número, "esse papel está caro" era palpite, e a fase Check comparava a única métrica que tinha, proxy desde a v3.2. A sessão principal não enxerga o próprio consumo — por isso os três documentos tocados declaram que o número mede o **trabalho dos papéis**, não o custo total: sem a ressalva, o total seria lido como se fosse a sessão inteira.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | Dono do modelo e da propriedade; soma o consumo real na retrospectiva quando o registro existe |
| Demais papéis | Nenhum grava a própria linha — quem grava é sempre a sessão que orquestrou aquela invocação (fato apurado nesta sessão), nunca o papel |
| stakeholder | Duas propostas de texto pronto e duas decisões escaladas, ambas abaixo |

### Conflitos com o processo vigente
Nenhum. O registro novo não substitui `/review metrics` — o parágrafo de `workflow.md` §5c existe justamente para as duas medidas não virarem duas verdades sobre "custo".

### Decisões escaladas — não decidi sozinho
1. **Retenção.** Sem política, o registro cresce sem fim e repete o modo de falha que R17 já corrigiu no changelog (v1.0→v1.8, 12× em nove versões). Opções: **(a)** manter tudo; **(b)** arquivar por sprint fechado, padrão R17 (só o total do sprint fica no vivo); **(c)** o SM decide caso a caso. **Recomendação:** (b). Até a decisão, o modelo não remove nem arquiva nenhuma linha — conservador por padrão, não a política final.
2. **Granularidade do que entra.** Toda invocação vira linha, mesmo a trivial (ex.: "Arquiteto trocando uma palavra", 21k tokens), ou só as que tocam Task/História? Opções: **(a)** toda invocação; **(b)** só as ligadas a Task/História — mais enxuto, perde o custo de coordenação avulsa. **Recomendação:** (a), até haver volume real para julgar — filtrar depois é mais barato que reconstruir o que não foi gravado.

Terceira dúvida do mesmo tipo, **não escalada**: número indisponível. Resolvida por extensão direta de R7 — "não disponível — <motivo>", nunca estimar. É regra vigente, não decisão nova.

### Como saberemos que funcionou
Próxima retrospectiva (repositório-fonte ou projeto instalado) cita a linha de consumo real ao lado da carga fixa sem confundir as duas. Próximo `/review metrics` compara as duas medidas sem somá-las. Se o stakeholder aprovar as propostas abaixo, a próxima entrega registra a primeira linha real do registro e a primeira consulta agregada por `/team version`.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento de entrada | `Compare-Object` do bloco `## v3.14` pré-sessão (`git show HEAD:...`, 64 linhas) × relocado em `process-changelog-archive.md` (64 linhas) | 0 diferenças | ✅ |
| Extração/criação de arquivo | `(Get-Content roles\scrum-master\templates\consumption-log.md).Count` | arquivo não existia antes (0); 34 linhas depois — referenciado por `artifact-ownership.md`, `roles/scrum-master/README.md`, `deliverables/team-project/README.md`, `workflow.md`, `retrospective.md` | ✅ |
| Substituição/extensão de padrão | `Select-String -Path * -Pattern "consumption-log" -Recurse` (RAIZ) | 9 ocorrências em 7 arquivos (`deliverables/team-project/README.md`, `team-init.md` ×2, `artifact-ownership.md`, `workflow.md`, `roles/scrum-master/README.md`, `retrospective.md`, o próprio `consumption-log.md`) — cada uma lida no contexto: manifesto, árvore + prosa de `team-init.md`, linha de matriz, parágrafo §5c, linha da tabela de documentos, linha de métrica; nenhuma órfã ou contraditória | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | só arquivos do alcance do SM tocados (listados em "O que mudou" + tríade de versão + este bloco); `commands/*`, `agents/*`, `team-version.md` intocados — as duas propostas ficam pendentes | ✅ |
| Tríade do R18 | `plugin.json`, topo `CHANGELOG.md`, banner `README.md` | os três `3.17.0` | ✅ |

### Pendente do stakeholder
**Duas decisões escaladas** (retenção e granularidade — ver acima), mais **duas propostas de texto pronto**, não aplicadas (`commands/*` e `team-version.md` são do stakeholder):

**1. Gravação — mesmo texto em `commands/sm.md`, `commands/po.md`, `commands/arc.md`, `commands/ux.md`, `commands/qa.md`, `commands/dev.md`** (trocar `<papel>`):
```
## Registro de consumo (se `.team-project/scrum-master/consumption-log.md` existir)
Ao subagente retornar, você — a sessão que orquestrou — recebe o total de tokens e a duração desta invocação. Acrescente uma linha ao registro: data, papel `<papel>`, comando, Task/História (se houver), tokens, duração. Número indisponível: registre "não disponível — <motivo>", nunca estime (R7).
```
Em `commands/team.md`, mesmo texto, no plural — "uma linha por subagente disparado nesta invocação".

**2. Exibição — `team-version.md`, item novo "e) O que o time gastou de fato", após o item d) existente:**
```
## e) O que o time gastou de fato (se houver registro)
Se `.team-project/scrum-master/consumption-log.md` existir, leia os totais e responda a soma por papel do período pedido (ou o acumulado, se não especificado) — tokens e nº de invocações. Deixe explícito que este número mede o trabalho dos papéis — a sessão principal não se autoobserva, e o total de uma sessão inteira não está aqui. Se o registro não existir, diga isso.
```

**Item 3 de `note.md` permanece na fila** — a resolução inteira dele é esta segunda proposta, não aplicada; itens 1 e 2 saem, por terem aplicação real neste ciclo.

**Mudança de comportamento de agente/comando não se aplica** — nenhum `agents/`/`commands/` foi tocado; as duas propostas só valem, se aprovadas, após reiniciar a sessão.

---

## v3.16 — Tabela de custo remedida (v3.4 → v3.16) e R18 realinhada ao modelo de branch em uso (`develop`, empilhamento) (SM) — 14/09/2026

> **Duas mudanças do alcance do SM**, roteadas por `/review` direto (sem passar por `note.md`). A primeira fecha o item 1 da fila de `note.md`: a tabela de custo por comando de `workflow.md` §5c avisava, desde a própria v3.4, que "tabela de custo que não se remede vira folclore" — nunca tinha sido remedida. A segunda nasceu de uma observação do stakeholder ao pedir esta própria entrega ("gere uma branch a partir de `develop`"), contrastada com a prática registrada em `CHANGELOG.md` desde a `v3.6.0`.

**Instrução:** *(stakeholder, via `/review`)* Remedir a tabela de custo com os números atuais, anexar o comando de medição e datar; realinhar R18 ao modelo de branch (`develop`) que o time já usa, cobrindo também o caso de branch empilhada — com a alçada de PARAR e escalar se a mudança de modelo de branch fosse julgada decisão estratégica do stakeholder em vez de reconciliação. Avaliada: não é — é reconciliação de normativo contra prática já registrada e confirmada nesta mesma sessão.

**Classificação:** formato de documento (tabela de custo, `workflow.md` §5c) + regra (R18, `working-rules.md`) + coerência de referência cruzada (`workflow.md` §5d/§8, `CHANGELOG.md` cabeçalho, `README.md`, `templates/retrospective.md`).

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/workflow.md` | §5c, tabela "Custo por comando" | Números da v3.4 substituídos pelos atuais (SM 15,4 · PO 16,7 · UX 11,2 · Arquiteto 10,4 · QA 11,1 · dev 7,1 KB); `/team brainstorm` ~37→~39 KB, `/team cycle` ~26→~27 KB, `/review` ~15→~14 KB de base; comando de medição anexado (`Get-ChildItem agents,commands -File \| Select-Object Name,Length`) e a nota datada (14/09/2026) |
| `roles/scrum-master/process/working-rules.md` | R18 (corpo, Evita, SM verifica) | "a partir de `main`, PR para `main`" → "a partir de `develop` — ou empilhada —, PR para `develop`"; `main` descrita como linha estável que recebe `develop` por decisão do stakeholder; "SM verifica" trocado de `git log main` para `git log develop` |
| `roles/scrum-master/process/workflow.md` | §5d "Ciclo de uma entrega" (passo 1 e 3) | Passo 1 cobre branch empilhada com os dois precedentes (`v3.14.0`, `v3.16.0`); passo 3 explica `main`/`develop`; passo 6 menciona declarar a base quando empilhada |
| `roles/scrum-master/process/workflow.md` | §8, linha do gate de entrega | "merge do PR em `main`" → "merge do PR em `develop`" |
| `roles/scrum-master/templates/retrospective.md` | linha de indicador R18 | "merge em `main`" → "merge em `develop`" |
| `CHANGELOG.md` | cabeçalho do ritual (linhas 6-10) | Realinhado ao mesmo modelo, coerência de referência cruzada com R18 (curadoria do SM em guia de raiz) |
| `README.md` | linha 4, banner de versionamento | "a partir de `main`" → "a partir de `develop` (ou empilhada), PR para `develop`" — mesma curadoria de referência cruzada |

### Por quê
A tabela de custo é a base numérica de toda decisão do ciclo de eficiência (`workflow.md` §5c/§5d) — com números de nove versões atrás, o giro **Act** corta no lugar errado. O achado que mais importa: a carga fixa do **PO** cresceu **13 → 16,7 KB (+28%)** sem que nenhum giro de `/review metrics` o notasse, porque a tabela nunca foi remedida para comparar. R18 descrevia um modelo de branch que zero entregas reais seguem desde a `v3.6.0` (evidência no próprio `CHANGELOG.md`: `v3.10.0`, `v3.14.0`, `v3.14.1`, `v3.15.0` todas saem para `develop`) — normativo que a prática já abandonou sem ninguém atualizar é o mesmo modo de falha da tabela de custo, só que em regra em vez de número.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | próxima remedição da tabela de custo é mecânica (comando anexado), não arqueologia; toda entrega nova declara base `develop` (ou a branch empilhada) na entrada do `CHANGELOG.md`, e o SM verifica contra `git log develop`, não `main` |
| Demais papéis | sem mudança de prática — nenhum já seguia o modelo antigo |

### Conflitos com o processo vigente
Nenhum de conteúdo. Uma divergência **não** aplicada, registrada abaixo.

**Divergência registrada — proposta recusada.** Eu (SM) havia sugerido, na mesma sessão, remover a seção "Evolução dos seus documentos — `/review`" dos 5 `agents/*.md` (economia de carga fixa). **Recusada na condução do `/review`**, não pelo stakeholder — que depois autorizou a entrega com a recusa já dentro dela. Motivo, registrado sem suavizar: aquele bloco já é o resultado da compressão feita na v2.7 (`process-changelog-archive.md:1031`) e carrega duas salvaguardas ausentes de `commands/review.md:57` — "nunca escreva em `${CLAUDE_PLUGIN_ROOT}`" e "sem a RAIZ, pare e peça" — que corrigem um defeito observado em campo (`process-changelog-archive.md:869`: quatro papéis lendo o contrato da cópia instalada). Cortar 2,4 KB reabriria esse modo de falha. Não aplicada; não entra em `agents/*.md`.

### Como saberemos que funcionou
Próximo giro de `/review metrics` (§5c) remede a tabela usando o comando anexado sem precisar reconstruir a metodologia; o Δ contra esta remedição aparece sem surpresa de duas dígitos como a do PO nesta entrada. Próxima entrega nova declara `fix/vX.Y.Z` a partir de `develop` (ou empilhada, com a base nomeada) na entrada do `CHANGELOG.md`, sem citar `main` como origem.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Get-ChildItem -Recurse -Include *.md \| Where-Object { $_.FullName -notmatch 'changelog' -and $_.FullName -notmatch 'CHANGELOG' } \| Select-String -Pattern "a partir de \`main\`\|PR para \`main\`"` | 0 ocorrências (excluídos `CHANGELOG.md`/`*changelog*.md`, onde entradas históricas narram corretamente o modelo antigo em vigor na época — não se reescrevem, R17) | ✅ |
| Substituição de padrão | `Select-String -Path roles\scrum-master\process\workflow.md -Pattern "~37 KB\|~26 KB\|Medidos em v3.4\|15 . 13 . 11 . 10 . 10 . 7 KB"` | 0 ocorrências | ✅ |
| Substituição de padrão — leitura em contexto | `working-rules.md` R18 completa, `workflow.md` §5d passos 1/3/6, §8 linha do gate, `templates/retrospective.md` linha do indicador, `CHANGELOG.md:6-10`, `README.md:4` | cada ocorrência nova é coerente com o texto ao lado — nenhuma menciona `main` como origem de branch; `main` só aparece como linha estável que recebe `develop` | ✅ |
| Arquivamento de entrada (pré-condição do teto de 3 — `process-changelog.md:10`, esta entrada some a 4ª) | `Compare-Object` do bloco `## v3.13` pré-sessão (64 linhas, índice 178..241 do array de linhas) × relocado em `process-changelog-archive.md` (índice 10..73) | 0 diferenças — bloco idêntico, só a posição mudou | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | 8 arquivos, todos do alcance do SM: `plugin.json`, `CHANGELOG.md`, `README.md` (tríade R18 + curadoria de referência cruzada), `process-changelog-archive.md`, `process-changelog.md`, `workflow.md`, `working-rules.md`, `templates/retrospective.md` | ✅ |
| Tríade do R18 | `plugin.json`, topo `CHANGELOG.md`, banner `README.md` | os três `3.16.0` | ✅ |

### Pendente do stakeholder
Nada novo. A divergência sobre remover a seção `/review` dos `agents/*.md` já foi decidida (recusada) — ver acima.

**Mudança de comportamento de agente/comando não se aplica** — nenhum `agents/`/`commands/` foi tocado.

---

## v3.15 — `/po accept` alinhado a R21, vão de alcance do `/review` fechado, resíduo de find-replace e numeração da própria entrada corrigidos (SM + Arquiteto) — 14/09/2026

> **Fecho do `/review audit` desta sessão, em duas rodadas.** 1ª: três achados do audit original — **(1)** alta, `/po accept` mirando Task contra R21 em `commands/qa.md`/`commands/team.md`; **(2)** média, `02-status.md`/`deliverables/README.md` sem linha na tabela de alcance; **(3)** baixa, resíduo `item`→`Task` em 4+1 documentos (parte do Arquiteto em `standards/`, aplicada e verificada por ele, só consolidada aqui). 2ª: um code review independente sobre o trabalho ainda não commitado achou 9 defeitos nesta própria aplicação — corrigidos abaixo, marcados **2ª rodada**.

**Instrução:** *(stakeholder)* 1ª rodada — "dispare todas as correções" em `agents/`/`commands/`/raiz, mais decisão sobre `deliverables/README.md` entrar no alcance do SM e bump da tríade. 2ª rodada — autorização explícita para corrigir os 9 achados do code review, inclusive em `commands/` e na tríade de versão.

**Classificação:** regra (R21) + escopo de papel (alcance do `review-contract.md`) + propriedade de artefato (`artifact-ownership.md`, linha nova) + formato de documento (concordância verbal; numeração da própria entrada).

**Conflito — numeração da entrada (achado 6).** Nasceu `v3.14.2`, três partes, copiando o `CHANGELOG.md` em vez da convenção `vX.Y` deste changelog. Ainda não commitada nem publicada quando corrigida — não é "entrada antiga" protegida contra reescrita (R17/linha 6): terminar de escrevê-la no lugar certo é fechamento, não reescrita. **Resolução:** renumerada `v3.15`. Consequência por R18 ("entrada nova sai como `vX.Y.0`"): a entrega no `CHANGELOG.md` deixava de casar sendo `v3.14.2` (PATCH sobre a linha `3.14`, que não carregava entrada nova) — renumerada `v3.15.0`, com `plugin.json`/banner do `README.md`/branch atualizados junto. Não reescreve `v3.14`/`v3.14.1`. Tratada como reconciliação de referência cruzada dentro do próprio alcance do SM (R18), não escalada; registrada para o stakeholder reverter se discordar do enquadramento.

### O que mudou
| Documento | Mudança |
|---|---|
| `commands/qa.md:24` | `/po accept <ID>` → `/sm close <ID>` no ✅; aceite explicado como posterior (R21) |
| `commands/team.md:70` | mesma correção; **2ª rodada** — metade ⚠️/❌ ainda dizia "não siga para o **aceite**" → "para o **fechamento**" |
| `agents/developer.md:42` · `deliverables/README.md:36` · `deliverables/implementation/02-status.md:3` | resíduo `permTask`/"é fechado" → concordância corrigida |
| `standards/implementation-quality.md:194` *(Arquiteto, R16)* | idem, "os dois permTask que" → "permitem que" |
| `review-contract.md` (alcance do SM) | **2ª rodada** — passa a citar os **três** índices transversais, não só dois |
| `artifact-ownership.md` §1 *(2ª rodada, não tocado na 1ª)* | linha nova: `deliverables/README.md`, `deliverables/implementation/README.md`, `deliverables/team-project/README.md` — dono **SM**, curadoria |
| `process-changelog-archive.md` *(2ª rodada, ausente da 1ª)* | `## v3.12` relocado — pré-condição do teto de 3 (`process-changelog.md:10`) para esta entrada caber |
| `.claude-plugin/plugin.json` · `CHANGELOG.md` · `README.md` | tríade R18 → `3.15.0` (**2ª rodada**, não `3.14.2` — ver conflito acima) |

### Por quê
`/po accept <ID>` mirava Task antes de `/sm close`, contra R21 desde a v3.3 — alvo e ordem errados, sugerindo aceite antes do fechamento técnico; a 1ª rodada corrigiu só a metade ✅ de `commands/team.md:70`. `02-status.md` já tinha dono declarado sem linha de alcance; `deliverables/README.md` **não tinha dono em lugar nenhum** (a 1ª rodada afirmou o contrário, por engano) — mesma lacuna, não notada, em `deliverables/implementation/README.md` e `deliverables/team-project/README.md` (este último já tratado como "do SM" desde a `v3.13`, sem nunca entrar na matriz). Resíduo do find-replace `item`→`Task`: 13 ocorrências já corrigidas antes (`process-changelog-archive.md:724`), estas cinco sobreviveram — a de `standards/` deixava a frase sem verbo, standard ilegível é standard não seguido (achado do Arquiteto).

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | orienta `/sm close <ID>` direto no ✅ sem citar `/po accept`; devolução em ⚠️/❌ não sugere mais aceite; cura os três índices transversais, agora também na matriz de propriedade |
| PO | sem mudança de prática — só sai a instrução divergente dos dois comandos |
| Arquiteto | corrige a própria frase normativa em `standards/`, sem mudança de prática |
| dev, QA | leem `standards/implementation-quality.md:194` completo |

### Conflitos com o processo vigente
Nenhum de conteúdo. O único conflito é de forma (numeração), resolvido dentro do alcance do SM — ver acima.

### Como saberemos que funcionou
`/qa <ID>`/`/team cycle` com ✅ recomenda `/sm close`; com ⚠️/❌ não sugere aceite em nenhuma das duas metades. Achado de processo em qualquer um dos três índices chega ao SM pela tabela de alcance **e** encontra dono na matriz. Próxima entrada nova deste changelog nasce `vX.Y`, nunca três partes.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Grep "permTask" path=agents/` e `path=standards/` | 0 ocorrências | ✅ |
| Substituição de padrão | `Grep "/po accept <ID>" path=commands/` | 0 — demais usos são `<H-ID>` ou citam a forma antiga como exemplo (`CHANGELOG.md:230` — **2ª rodada:** ponteiro corrigido de `:210`, deslocado pela inserção desta entrada) | ✅ |
| Substituição de padrão — **2ª rodada, comando reescrito** | `Select-String "Task é fechado\|Task está pronto\|permTask"` em `*.md` de RAIZ **excluindo changelogs** (`*changelog*.md`, `CHANGELOG.md` — convenção de "arquivos vivos" de `working-rules.md` §5c) | 0 ocorrências | ✅ *(a 1ª rodada rodou sem excluir changelogs; deixa de ser reproduzível assim que a própria entrada cita as strings como exemplo — 9 ocorrências sem exclusão, não é regressão)* |
| Leitura em contexto — **2ª rodada, ampliada** | `commands/qa.md:24`, `commands/team.md:70` (as duas metades), `review-contract.md:17-23`, `artifact-ownership.md` (linha nova) | nenhuma metade sugere aceite antes do fechamento; sem sobreposição com PO/QA/Arquiteto/UX; linha nova da matriz não contradiz dono existente de nenhum documento interno | ✅ |
| Substituição — leitura em contexto *(Arquiteto)* | linhas 190-195 de `standards/implementation-quality.md` | antecedente plural explícito, concordância correta, referência a nível 1 §5.4 intacta | ✅ |
| Escopo *(Arquiteto)* | `git --no-pager diff -- standards/implementation-quality.md` | 1 linha, 1 arquivo | ✅ |
| **Arquivamento de entrada — 2ª rodada, ausente na 1ª** | `Compare-Object` do bloco `## v3.12` pré-sessão (`git show HEAD:...`, 55 linhas) × relocado em `process-changelog-archive.md` (58 linhas) | 0 diferenças de conteúdo — as 3 linhas a mais são o separador (branco + `---` + branco), padrão das linhas 9/67 do arquivo; `## v3.12` sumiu do changelog vivo | ✅ *(números do achado — 55/57/dif. 2 — eram estimativa; real é 55/58/dif. 3, íntegra em separador)* |
| Tríade do R18 | `plugin.json`, topo `CHANGELOG.md`, banner `README.md` | os três `3.15.0` (**2ª rodada**, renumerado de `3.14.2`) | ✅ |
| Coerência de referência cruzada *(2ª rodada)* | `Select-String "v3\.14\.2"` em `*.md`, fora de `*changelog*` | 2, ambas narrativas (explicam o número antigo, não apontam para ele): `CHANGELOG.md:20`, esta entrada | ✅ |
| Fronteira não ultrapassada — **2ª rodada, contagem corrigida** | `git --no-pager diff --stat` | **14 arquivos** (13 nossos + `note.md`, do stakeholder, não tocado): os 9 de "O que mudou" + tríade de versão + este bloco | ✅ *(1ª rodada registrou 11, omitindo `process-changelog-archive.md`)* |

### Pendente do stakeholder
Nada novo. Renumeração (achado 6): reconciliação de referência cruzada, não escalada — ver "Conflito" acima. Índices do achado 4 (`implementation/README.md`, `team-project/README.md`): fechados nesta entrada, não deixados pendentes — propriedade dedutível dos normativos (índices transversais sem outro papel reivindicando; o segundo já tinha precedente textual na `v3.13`).

---

## v3.14 — Nascimento dos documentos de implementação declarado, rastreio de pendências no onboarding, bug do stakeholder no fluxo e em `.team-project/note.md`, e curadoria da rodada (SM) — 12/09/2026

> **Fecho da rodada de `/review note`** que também produziu `v3.12` (QA) e `v3.13` (PO). Cobre os itens 1 (reformulado pela própria triagem), 5 e 6 de `note.md`, a fatia de fluxo do item 4, e a curadoria do conjunto (consolidação, checagem de contradição, arquivamento por R17).

**Instrução:** *(stakeholder, decisões já fechadas na triagem)* **(A)** o manifesto não erra por omitir os 4 documentos de implementação — falta algo lembrar o SM de declará-los quando nascem. **(B)** rastrear no onboarding bugs/pendências existentes, sem duplicar `/qa audit`/`/qa baseline`. **(C)** refletir no fluxo que o bug do stakeholder entra pelo PO (já decidido em `v3.12`/`v3.13`). **(D)** `.team-project/note.md` (criado por `v3.13`) precisa nascer no `/team init`. **(E)** o homônimo `note` (agora três artefatos) entra em `artifact-ownership.md` §1b, com a régua aplicada às listas "Não faz"/"Proibido". **(F)** ordem explícita para atualizar `RAIZ/how-to.md` com o uso de `.team-project/note.md`.

**Classificação:** fluxo (`workflow.md` §5a/§6a/§6b) + propriedade de artefato (`artifact-ownership.md` §1/§1b) + formato de documento (manifesto, `project-context.md`) + guia de raiz por ordem explícita (`how-to.md`) + coerência de referência cruzada, exceção já declarada (`README.md`). Nenhum R novo — é tradução verificável de decisões já tomadas em `v3.12`/`v3.13`.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `workflow.md` | §5a | Documento de implementação nasce sob demanda e entra em `.team-project/README.md` §4 na mesma sessão; três fontes de pendência/bug a rastrear no onboarding (código retomado, doc herdada — já cobertas; defeito já conhecido do stakeholder → `/po bug` — nova); bullets na Condição de saída |
| | §6a | Canal do PO ganha "defeito que ele reporta"; bug não abre canal novo |
| | §6 (diagrama) · §6b | Linha nova de escalação do bug; nota — origem stakeholder não muda o degrau da escada de falha |
| `artifact-ownership.md` | §1 | Linha nova `.team-project/note.md`: dono stakeholder, tratado pelo PO |
| | §1b | Linha nova do homônimo **note** |
| `deliverables/team-project/README.md` | Manifesto | Linha nova `.team-project/note.md`, modelo do PO, classe estrutura + conteúdo local |
| `project-context.md` | árvore, tabela, §4, §8 | `note.md` na árvore/tabela; "Regra de nascimento" em §4; `/po` ganha `bug`/`note` em §8; caminho "Bug" reescrito para entrar por `/po bug` |
| `how-to.md` | comandos, novo parágrafo, caminho C | Linha `/po` com `bug`/`note`; parágrafo explicando `.team-project/note.md`; caminho C com o passo `/po bug` |
| `README.md` (raiz) | bloco de comandos | Linha `/po` com `bug`/`note` (referência cruzada) |
| *(addendum — decisão do "Pendente" abaixo)* | | |
| `workflow.md` | §6a/§6b | Bifurcação por **origem**: bug do stakeholder pelo PO (já estava) × bug do time direto na QA; parágrafo sobre a visão do PO via Product/Sprint Backlog quando o defeito interno vira Task; linha nova no diagrama §6 |
| `how-to.md` | caminho C | Duas entradas: a do stakeholder detalhada; a do time, uma frase de contexto |
| `project-context.md` | §8, linha "Bug" | Reescrita numa linha só, cobrindo as duas entradas |

### Por quê
**(A)** sem lembrete, cada projeto reinventa quando declarar os quatro documentos em §4. **(B)** pendência/bug pré-existente não capturado no primeiro contato se perde; faltava só a terceira fonte (o que o stakeholder já sabe quebrado), sem lugar formal antes desta rodada. **(C)** `§6a` fechava os canais do stakeholder sem citar bug — depois de `v3.12`/`v3.13`, o normativo geral precisava dizer isso, ou `/review audit` acharia a lacuna depois. **(D)** modelo que o `init` semeia e não entra no manifesto é o defeito que o manifesto existe para evitar (pendência que a própria `v3.13` já apontava a mim). **(E)** homônimo sem entrada em §1b é o mesmo modo de falha da `v3.4`. **(F)** pedido explícito — sem o guia, o arquivo novo da `v3.13` fica sem instrução de uso para quem não lê `roles/`.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **SM** | Pergunta por defeito conhecido no onboarding; confirma documento novo em §4 na mesma sessão; `.team-project/note.md` nasce por manifesto no `init` |
| **PO** | `§6a`/diagrama registram formalmente o que já era prática desde `v3.13` |
| **QA** | Sem mudança de prática — `§6b` só declara em texto o que já valia |
| **stakeholder** | Lê em `how-to.md` para que serve `.team-project/note.md`; `/po bug`/`/po note` documentados sem divergência em três lugares |

### Conflitos com o processo vigente
Nenhum novo — os conflitos da rodada (canal direto stakeholder→QA; registro único) já vinham decididos. Curadoria: conferi três pontos de possível atrito entre `v3.12`/`v3.13`, sem divergência — (1) `/po note`/`/po bug` roteiam à QA para escrita, e `gap-record.md` (v3.12) mantém "dono único da escrita é o QA"; (2) `/po bug` (avulso) e `/po note` (fila) não se sobrepõem — o segundo aplica a **mesma** classificação do primeiro sobre fonte diferente; (3) "PO não confirma com evidência" tem a mesma substância nos dois lados.

### Como saberemos que funcionou
Próximo onboarding cita a pergunta sobre defeito conhecido (mesmo se "nenhum"); documento de implementação novo aparece em §4 na mesma sessão. Próximo `/team init` cria `.team-project/note.md` sem intervenção manual. Próxima leitura de "Não faz"/"Proibido" por qualquer papel: nenhuma recusa por "note" cru — não há ocorrência crua (confirmado nesta entrada). Próxima leitura de `how-to.md`: o stakeholder sabe o que escrever em `.team-project/note.md` e como `/po note` o esvazia, sem abrir `roles/`.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição/extensão de padrão | `Select-String -Path deliverables\team-project\README.md, roles\scrum-master\templates\project-context.md, roles\scrum-master\process\artifact-ownership.md, roles\scrum-master\process\workflow.md, how-to.md, README.md -Pattern 'note\.md\|/po bug\|/po note'` | 16 ocorrências nos 6 arquivos, cada uma lida no contexto (manifesto, árvore/tabela/§4/§8 de `project-context.md`, três parágrafos de `workflow.md`, explicação+tabela+caminho C de `how-to.md`, homônimo de `artifact-ownership.md`) — nenhuma órfã ou contraditória | ✅ |
| Substituição de padrão — coerência da linha `/po` | `Select-String -Path README.md, how-to.md, roles\scrum-master\templates\project-context.md -Pattern 'bug <relato>.*note'` | 5 ocorrências nos 3 arquivos (2 em `how-to.md` e em `project-context.md` — a linha de modos **e** o parágrafo/caminho que também cita os dois na mesma frase — 1 em `README.md`) — lidas no contexto, todas coerentes: `bug <relato>` sempre antes de `note`, nunca um sem o outro | ✅ |
| Verificação de homônimo (leitura, não `grep` — R19) | leitura de "Não faz" nos 6 `roles/*/README.md` e "Proibido" nos 6 `agents/*.md`; `Select-String -Path agents\*.md -Pattern 'note' -i` | zero ocorrências de "note" em `agents/*.md`; as 3 ocorrências fora das listas de proibição (`product-owner`, `architect`, `scrum-master`) já vêm qualificadas — nenhuma correção necessária | ✅ |
| Arquivamento de entrada | diff do bloco extraído (v3.11+v3.10+v3.9, 148 linhas) contra o texto realocado, comparado via `PowerShell -Raw` antes de gravar os dois arquivos | zero linhas de diferença fora do separador `---` inserido | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | arquivos deste agente: `README.md`, `deliverables/team-project/README.md`, `how-to.md`, `artifact-ownership.md`, `process-changelog.md`, `process-changelog-archive.md`, `workflow.md`, `project-context.md`; os demais são das entradas irmãs (`v3.12`/`v3.13`), não tocados por mim | ✅ |
| Substituição de padrão — addendum bifurcação | `Select-String -Path roles\scrum-master\process\workflow.md, how-to.md, roles\scrum-master\templates\project-context.md -Pattern 'passar pelo PO\|passar por você'` | 3 ocorrências, uma por arquivo, mesma origem-como-critério nas três, lidas no contexto — sem divergência | ✅ |
| Checagem semântica — visão do PO preservada | `workflow.md` §6a (parágrafo novo) vs. `roles/product-owner/README.md` passo 1 de `/po status` | parágrafo cita exatamente o que o PO já lê (Product + Sprint Backlog); nenhum canal novo criado, nenhum documento do PO mudou | ✅ |

### Pendente do stakeholder — resolvido nesta mesma entrada
Tinha ficado um ponto para sua decisão (R22): caminho C de `how-to.md` só com `/po bug` na frente, ou bifurcado por origem do achado. **Decisão: bifurcar**, pela **origem** — nunca por gravidade ou tipo:

- **Bug relatado pelo stakeholder** → PO (`/po bug`/`/po note`) classifica e só aciona a QA se for defeito. Já era assim, não mudou.
- **Bug achado pelo time** (QA numa validação, dev implementando, Arquiteto/UX numa revisão) → direto ao registro da QA, pelos canais que já existem (🔺 GAP, achado próprio, §6b) — **não passa pelo PO**.

**Por quê:** achado interno já chega com `arquivo:linha` e classificação óbvia — repassar pelo PO seria repasse sem agregar nada. O que o PO agrega é julgar se o relato **de fora** do time é de fato defeito; achado interno não tem essa pergunta.

Aplicado em `workflow.md` §6a/§6b (bifurcação + visão do PO preservada via Product/Sprint Backlog), `how-to.md` caminho C e `project-context.md` §8, ver "O que mudou" acima. Propostas de `agents/`/`commands/` de `v3.12`/`v3.13` seguem como propostas, sem mudança.

**Mudança de comportamento de agente/comando** não se aplica — nenhum `agents/`/`commands/` foi tocado.

---

## v3.13 — O bug entra pelo PO: classificação do relato do stakeholder, e a fila `.team-project/note.md` tratada em lote (PO) — 12/09/2026

> **Entrada irmã da mesma rodada de `/review note`.** A triagem do Agent `scrum-master` apontou que `workflow.md` §6a fecha de forma exaustiva os canais diretos do stakeholder (PO, Arquiteto, UX) e que a QA não é canal de entrada — o stakeholder decidiu, antes desta aplicação, que **o bug entra pelo PO**: ele reporta o defeito ao PO, que classifica e aciona a QA, sem abrir canal direto stakeholder→QA. Esta é a parte do **PO**; o Agent `quality-assurance` aplica `roles/quality-assurance/*` e `deliverables/implementation/pending.md` em paralelo (`v3.12`, já registrada acima) e o Agent `scrum-master` fecha a curadoria (`v3.14`). No meio da aplicação, o stakeholder acrescentou um pedido complementar — replicar, no nível do projeto, o mesmo padrão de fila que o próprio plugin usa (`RAIZ/note.md` + `/review note`) — e pediu para manter tudo nesta mesma entrada.

**Instrução:** *(stakeholder, via `/review note`, decisão já fechada na triagem, mais o acréscimo em conversa)* "O stakeholder pediu... um caminho para reportar bugs que ele identifica no sistema, e um comando para a QA tratar" (item de `note.md`) — decidido: "o bug entra por você [PO]... nenhum canal direto stakeholder→QA é criado"; e, na sequência: "quer um arquivo `.team-project/note.md` onde ele anota, ao longo do uso, os problemas que encontra — e um modo `/po note` que lê esse arquivo e faz a tratativa de **todos** os itens reportados de uma vez... o mesmo padrão que o próprio plugin já usa para si."

**Classificação:** escopo de papel (roteiro/skills do PO para tratar relato de defeito) + formato de documento novo (modelo de `.team-project/note.md`, análogo a `RAIZ/note.md`). Não é regra de trabalho nova — `workflow.md` §6a (canal do stakeholder) e R4 (não antecipar escopo) já cobriam a fronteira; o que faltava era o **roteiro do PO instruir** o que fazer quando o relato não é "demanda de valor", e sim "isto está quebrado".

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/product-owner/README.md` | "O que respondo" (Entradas · Saídas · Escreve · Não faz) | **Entradas** ganha relato de defeito do stakeholder (avulso ou pela fila); **Saídas** ganha a classificação com destino acionado; **Escreve** ganha `.team-project/note.md`, só para remover item já tratado; **Não faz** ganha a fronteira explícita — não investiga código, não confirma defeito com evidência, não escreve no registro da QA (é dela) |
| `roles/product-owner/README.md` | "Roteiro por modo" | Dois modos novos, após `/po accept`: **`/po bug <relato>`** (classifica um relato avulso em defeito · mudança de escopo disfarçada de bug · dúvida de uso, com a régua do portão ③/R21, a fronteira e a rastreabilidade relato→classificação→destino) e **`/po note`** (lê `.team-project/note.md` inteiro, trata todos os itens da fila com a mesma classificação, devolve item a item ao stakeholder e fecha a fila) |
| `roles/product-owner/README.md` | "Como sei que estou funcionando" | Bullet novo: todo relato de defeito tem linha rastreável relato → classificação → destino, nunca fica só numa conversa |
| `roles/product-owner/README.md` | "Documentos que administro" | Linha nova: **Relatos do stakeholder (fila)** — vivo, `.team-project/note.md`, modelo `templates/note.md` |
| `roles/product-owner/skills.md` | **Skill 8 nova** — *Classificar relato de defeito antes de agir* | Tabela de três casos (defeito / mudança de escopo disfarçada de bug / dúvida de uso) com a régua e o destino de cada um; o caso "não dá para decidir sem investigar" (aciona a QA para investigar antes de classificar, o que é legítimo); a fronteira (não investigo, não confirmo, não escrevo no registro da QA) |
| `roles/product-owner/templates/note.md` | **arquivo novo** | Modelo de `.team-project/note.md` — fila de relatos do stakeholder **deste projeto**: cabeçalho com dono (stakeholder escreve) e quem trata (PO), seção "O que escrever aqui" (relato bruto, com exemplo do que não escrever), seção "Abertas", e "Como este arquivo é fechado" (tabela classificação → destino; item tratado sai da fila e não duplica registro) — mesma mecânica de `RAIZ/note.md` + `/review note`, no nível do projeto |

### Por quê
Sem um modo explícito, um relato de "isto está quebrado" tinha três destinos plausíveis e nenhuma régua escrita para escolher entre eles: virar bug automático mesmo quando é mudança de escopo disfarçada (inflando indevidamente `pending.md` da QA com o campo `origem: stakeholder` que a v3.12 acabou de criar), ou ser resolvido em conversa sem nunca chegar a um registro (violando o espírito de R6 — decisão registrada). A régua explícita — critério de aceite aprovado no portão ③ e o que foi aceito na Sprint Review (R21) — é o que já existe para julgar se o sistema faz o que devia; faltava só apontá-la para este uso. O `/po note` replica, no nível do projeto, um padrão já comprovado (`RAIZ/note.md` + `/review note`): fila só de sintomas, tratada em lote, sem virar segundo registro que diverge do destino real de cada item.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **PO** | Passa a classificar todo relato de defeito do stakeholder — avulso (`/po bug`) ou pela fila (`/po note`) — contra a régua do critério de aceite aprovado, antes de acionar qualquer destino; não pode mais tratar "está quebrado" como bug automático nem resolver em conversa sem registrar a linha relato→classificação→destino |
| **QA** | (Aplicado por ela em `v3.12`) passa a receber o defeito **já classificado** pelo PO, nunca diretamente do stakeholder |
| **stakeholder** | Reporta defeito ao PO, não à QA; ganha um canal de anotação contínua (`.team-project/note.md`), tratado em lote por `/po note` sem precisar reportar item a item em conversa |

### Conflitos com o processo vigente
Nenhum novo — o único conflito (canal direto stakeholder→QA romperia o fechamento exaustivo de `workflow.md` §6a) já foi decidido pelo stakeholder antes desta aplicação: o bug entra pelo PO. Esta entrada só aplica a decisão já fechada.

### Como saberemos que funcionou
Todo relato de defeito recebido pelo PO — avulso ou pela fila — aparece na resposta como uma linha relato → classificação → destino (Task/investigação da QA, ID novo no Product Backlog, ou a resposta dada); nenhum relato "some" numa conversa sem essa linha. Depois de um `/po note`, `.team-project/note.md` só mantém os itens ainda não classificáveis (aguardando investigação da QA), nunca um item já tratado.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição/extensão de padrão | `Select-String -Path roles\product-owner\README.md, roles\product-owner\skills.md, roles\product-owner\templates\note.md -Pattern '/po bug\|/po note\|templates/note\.md'` | 11 ocorrências nos 3 arquivos (`README.md`: 6, linhas 12/85/99/101/104/133 · `skills.md`: 1, linha 88 · `note.md`: 4, linhas 1/3/16/24) — cada uma lida no contexto: `README.md` (Entradas, os dois modos completos, referência cruzada `/po bug`↔`/po note`, linha da tabela de documentos), `skills.md` (ponteiro da skill 8 para os dois modos), `note.md` (título, cabeçalho, corpo) — nenhuma ocorrência órfã ou contraditória | ✅ |
| Checagem semântica | leitura de `roles/product-owner/README.md` completo após a edição | os dois modos novos ficam entre `/po accept` e "Como sei que estou funcionando" (mesma posição de todo modo no roteiro); a tabela "O que respondo" e a tabela "Documentos que administro" foram atualizadas nas quatro linhas certas; nenhuma seção antiga ficou contradizendo o texto novo | ✅ |
| Extração/criação de arquivo | `(Get-Content roles\product-owner\templates\note.md).Count` antes/depois | antes: arquivo não existia (0); depois: 34 linhas — modelo referenciado por `README.md` linha 133 e pelo próprio corpo do modo `/po note` resolve para um arquivo existente | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | dez arquivos modificados/novos no total; os deste agente são exatamente `roles/product-owner/README.md`, `roles/product-owner/skills.md`, `roles/product-owner/templates/note.md` (novo, `??`) e este bloco em `roles/scrum-master/process/process-changelog.md`; os demais (`deliverables/implementation/README.md`, `deliverables/implementation/pending.md`, `roles/quality-assurance/README.md`, `roles/quality-assurance/skills.md`, `roles/quality-assurance/templates/cross-audit.md`, `roles/quality-assurance/templates/gap-record.md`) são do Agent `quality-assurance` em paralelo (`v3.12`), e `note.md` da raiz é da triagem do Agent `scrum-master` — nenhum deles editado por mim; `commands/*`, `agents/*` e `artifact-ownership.md` seguem intocados | ✅ |

### Pendente do stakeholder
Duas propostas de **texto pronto**, não aplicadas (`commands/po.md` e `agents/product-owner.md` são do stakeholder):

**1. `commands/po.md`** — `argument-hint` (linha 3), acrescentar antes do fecho de aspas:
```
| bug <relato> | note
```
Descrição (linha 2), acrescentar ao final: `Classifica relato de defeito do stakeholder e trata a fila de .team-project/note.md.`

Novo bullet no passo 3 (lista de modos), após o bullet de **accept**:
```
   - **bug `<relato>`** → classificar o relato do stakeholder em **defeito** (aciona a QA para investigar, confirmar com evidência e registrar em `pending.md` com `Origem: stakeholder`) · **mudança de escopo disfarçada de bug** (trata por `/po analyze`/`/po impact`, vai ao Product Backlog) · **dúvida de uso** (responde; o achado pode virar melhoria de UX ou de documentação). Régua: o critério de aceite aprovado no portão ③ e o que foi aceito na Sprint Review (R21). Quando não dá para decidir sem investigar, aciona a QA para investigar **antes** de classificar — legítimo, não é fugir da classificação. Nunca investiga código, nunca confirma com evidência, nunca escreve no registro da QA — isso é dela. Responde sempre com a linha relato → classificação → destino acionado.
   - **note** → ler `.team-project/note.md` inteiro (modelo em `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/note.md`), seção **Abertas**, e tratar **todos** os itens com a mesma classificação do modo `bug`, um a um. Devolver ao stakeholder, item a item: relato → classificação → destino → o que foi feito. Remover da fila todo item tratado — ele passa a viver só no destino (registro da QA, Product Backlog, ou a resposta já dada); item que só a QA consegue classificar depois de investigar permanece na fila, marcado como "aguardando investigação da QA".
```

**2. `agents/product-owner.md`** — no card `description` (linha 3), acrescentar: `classifica relato de defeito do stakeholder (bug · mudança de escopo · dúvida de uso) e trata a fila .team-project/note.md`. Na lista de leitura obrigatória (item 2), acrescentar: `Nos modos bug e note, ler também .team-project/note.md, se existir.` No modo (item 3), acrescentar os dois bullets do mesmo texto proposto para `commands/po.md`, acima. Nos "Arquivos que você pode escrever" e na lista de limites (item 4), acrescentar: `.team-project/note.md — só para remover item já tratado; nunca escreve no registro de GAPs da QA`.

**3. Homônimo `note`** — pedido ao Agent `scrum-master` (não aplicado por mim): acrescentar a linha `note` à tabela de homônimos de `artifact-ownership.md` §1b (`RAIZ/note.md` — fila do `/review`, SM · `.team-project/note.md` — fila do `/po note`, PO).

**4. `deliverables/team-project/README.md` e `roles/scrum-master/templates/project-context.md`** — pedido ao Agent `scrum-master` (não aplicado por mim, ambos são dele): semear `.team-project/note.md` a partir de `roles/product-owner/templates/note.md` no `/team init`, e acrescentar `bug <relato> | note` à linha `/po` da seção 8 fixa do `README.md` do projeto.

**Mudança de comportamento de agente/comando só entra em vigor após reiniciar a sessão.**

---

## v3.12 — Pendências e bugs num só registro: campo `origem`, leitura filtrada do stakeholder e estado de escalação em `pending.md` (QA) — 12/09/2026

> **Entrada irmã da mesma rodada de `/review note`** (item de `note.md` sobre concentrar pendências e bugs em quatro documentos geridos por QA). A triagem do Agent `scrum-master` identificou três conflitos com regra vigente e o stakeholder decidiu todos **antes** desta aplicação — nenhuma reabertura aqui. Esta é a parte do **QA**; o Agent `product-owner` aplica `roles/product-owner/*` em paralelo (`v3.13`) e o Agent `scrum-master` fecha a curadoria (`v3.14`).

**Instrução:** *(stakeholder, via `/review note`, decisão já fechada na triagem)* Um registro só — `pending.md`, sem `pendings.md`/`bugs.md`/`pendings-resolved.md`/`bugs-resolved.md` — distinguindo "bug" (relatado pelo stakeholder) de "pendência" (achado do time) por um campo `origem`, não por arquivo; resolvido continua saindo do registro da QA para `02-status.md` do SM (R12 preservada); só o QA escreve em `pending.md` — os demais papéis reportam pelos canais que já existem e o QA transcreve com evidência; bug do stakeholder entra **pelo PO**, nunca direto na QA.

**Classificação:** formato de documento (entregáveis do QA: `pending.md` e a entrada individual `gap-record.md`) + escopo de papel (roteiro/skills do QA para tratar defeito acionado pelo PO). Não é regra de trabalho nova — R9, R22 e `workflow.md` §6b já cobriam a escalação; o que faltava era o **registro mostrar** esse estado.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `deliverables/implementation/pending.md` | Cabeçalho (Natureza), §2 Resumo executivo, §4 (entrada-modelo), Regras, Falhas comuns | **Natureza** passa a nomear "pendências e bugs abertos" como um só registro, dono único QA; **§2** ganha as linhas "Por origem" e "Aguardando decisão do stakeholder"; **§2.1 nova** — visão filtrada: só as entradas com `Origem: stakeholder`, sem atravessar a lista técnica (resolve o pedido de leitura separada sem criar arquivo); entrada-modelo ganha `**Origem:** time \| stakeholder` e `**Aguarda decisão do stakeholder:** não \| sim — <pergunta/ponteiro>`; duas regras novas (campos sempre preenchidos, §2.1 é leitura e não escrita separada) e duas falhas comuns novas |
| `roles/quality-assurance/templates/gap-record.md` | "Abrir um GAP", seções novas `Origem` e `Aguarda decisão do stakeholder`, Regras, Exemplo | Linha de cabeçalho da entrada ganha `**Origem:** time \| stakeholder`; linha nova `**Aguarda decisão do stakeholder:**`; duas seções explicam os campos com verificação própria; Regras ganha "dono único do registro é o QA" (transcrição com evidência, nunca narrativa de terceiro) e "campos sempre preenchidos"; Exemplo atualizado com os dois campos |
| `roles/quality-assurance/templates/cross-audit.md` | "GAPs a abrir" | Coluna `Origem` acrescentada à tabela, com nota de que é quase sempre `time` (achado de auditoria) — coerência com o campo agora obrigatório em `gap-record.md` |
| `roles/quality-assurance/README.md` | Nova subseção "Defeito reportado pelo stakeholder (acionado pelo PO)", após `/qa security` | Roteiro de 5 passos: investigar/reproduzir, abrir com `Origem: stakeholder` só se confirmado (senão suspeita), rotear pela escada de falha de sempre, marcar `Aguarda decisão do stakeholder` quando aplicável, e reafirmar a fronteira — reprova e registra, não corrige |
| `roles/quality-assurance/skills.md` | **§11 nova** — *Bug do stakeholder chega pelo PO, nunca direto — e só entra confirmado* | Competência transferível espelhando a subseção do README: sem canal direto, investigação antes de registro, dono único da escrita, escada de falha inalterada pela origem, estado de espera explícito |
| `deliverables/implementation/README.md` | Tabela dos quatro documentos; tabela "Critérios de qualidade" | Descrição de `pending.md` passa a citar a origem (`time` \| `stakeholder`); critério "todo GAP tem `arquivo:linha`, impacto e criticidade" ganha "e origem" — descrição ficaria incompleta sem o campo novo |

### Por quê
O pedido original criava quatro cargas fixas de leitura para separar dois bits (origem e estado), e um canal de escrita paralelo que quebraria a garantia central do registro: **toda entrada tem evidência verificada** porque só um papel escreve nela. Um campo na ficha resolve a mesma necessidade de leitura filtrada sem multiplicar arquivo, e manter o QA como dono único preserva a regra que faz `pending.md` "vencer a narrativa de status" (`deliverables/implementation/README.md`). O estado de escalação já existia em regra (R9/R22/§6b); sem aparecer no registro, uma entrada parada por decisão do stakeholder era indistinguível de uma simplesmente não priorizada — o que gerava cobrança errada no quadro do SM.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **QA** | Toda entrada nova ou existente em `pending.md` declara `Origem` e `Aguarda decisão do stakeholder`; ganha um roteiro explícito para quando o PO aciona com um defeito relatado pelo stakeholder; segue sem escrever `pending.md` para ninguém além de si mesmo |
| **PO** | (Aplicado por ele em `v3.13`, referenciado aqui) passa a ser o único canal de entrada de bug do stakeholder rumo à QA |
| **stakeholder** | Ganha uma leitura filtrada (§2.1 de `pending.md`) só do que ele relatou, sem precisar abrir um arquivo novo nem atravessar a lista técnica completa |
| **SM** | No resumo executivo de `pending.md`, agora vê quantas entradas aguardam decisão do stakeholder e quais IDs — informação que antes só existia implícita numa thread |

### Conflitos com o processo vigente
Nenhum novo — os três conflitos identificados na triagem já foram decididos pelo stakeholder antes desta aplicação (registrados na origem do item em `note.md`, agora consumido). Esta entrada só aplica as decisões já fechadas: um registro só, resolvido fora do QA (R12 preservada), dono único de escrita.

### Como saberemos que funcionou
Na próxima vez que o PO acionar a QA com um defeito relatado pelo stakeholder: a entrada resultante em `pending.md` tem `Origem: stakeholder`, evidência `arquivo:linha` (ou aparece como suspeita, nunca como entrada sem confirmação), e aparece em §2.1 sem precisar de outro arquivo. Zero entradas com `Origem` ausente na próxima `/qa audit`. Primeira entrada que ficar de fato esperando decisão do stakeholder carrega `Aguarda decisão do stakeholder: sim` com a pergunta no formato de R22, visível no resumo executivo sem precisar reconstituir a thread.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | `Select-String -Path roles\quality-assurance\templates\gap-record.md, deliverables\implementation\pending.md, roles\quality-assurance\templates\cross-audit.md, deliverables\implementation\README.md -Pattern 'Origem'` | 19 ocorrências nos 4 arquivos (`gap-record.md`: 7 · `pending.md`: 8 · `cross-audit.md`: 2 · `README.md`: 2) — cada uma lida no contexto: `gap-record.md` (campo na entrada, seção explicativa, verificação, regra, exemplo), `pending.md` (Natureza, resumo por origem, §2.1, entrada-modelo, regras, falhas comuns), `cross-audit.md` (coluna nova da tabela "GAPs a abrir"), `README.md` (descrição do documento e critério de qualidade) | ✅ |
| Checagem de fato — decisão 1 não reintroduzida | `Select-String -Path roles\quality-assurance\*.md, roles\quality-assurance\templates\*.md, deliverables\implementation\*.md -Pattern 'pendings\.md\|bugs\.md\|bugs-resolved\|pendings-resolved'` | zero ocorrências — nenhum dos quatro arquivos proibidos pela decisão do stakeholder foi criado ou citado como caminho real | ✅ |
| Checagem semântica | leitura de `deliverables/implementation/pending.md` completo após a edição | `§2.1` está posicionada logo após o resumo executivo (leitura de topo, antes da lista técnica das seções 4–7); a entrada-modelo da §4 tem os dois campos novos na ordem certa (`Origem` na linha do cabeçalho, `Aguarda decisão…` na linha seguinte); nenhuma seção antiga (1, 3, 8, 9, 10) ficou inconsistente com os campos novos | ✅ |
| Fronteira não ultrapassada | `git status --porcelain` | únicos arquivos tocados por este agente: `deliverables/implementation/README.md`, `deliverables/implementation/pending.md`, `roles/quality-assurance/README.md`, `roles/quality-assurance/skills.md`, `roles/quality-assurance/templates/cross-audit.md`, `roles/quality-assurance/templates/gap-record.md` — nenhum arquivo de `roles/product-owner/*` (Agent `product-owner`, em paralelo), `roles/scrum-master/*` (exceto esta entrada) ou `commands/*` foi editado | ✅ |

### Pendente do stakeholder
Proposta de **texto pronto**, não aplicada (`commands/qa.md` é do stakeholder) — modo novo em vez de comando novo, para não somar carga fixa, acionado sempre **pelo PO**:

`argument-hint` (linha 3), acrescentar ao final antes do fecho de aspas:
```
| bug <descrição>
```
Novo bullet no passo 3 (lista de modos), após o bullet de `security <ID>`:
```
   - **bug `<descrição>`** → acionado pelo **PO**, nunca diretamente pelo stakeholder, com a descrição do defeito já classificado por ele. Investigar e tentar reproduzir; confirmado com `arquivo:linha`, registrar/atualizar a entrada em `pending.md` com `Origem: stakeholder` (e `Aguarda decisão do stakeholder` quando for o caso), no formato de `${CLAUDE_PLUGIN_ROOT}/roles/quality-assurance/templates/gap-record.md`; não reproduzido, reportar como suspeita — nenhuma entrada nova sem evidência. Roteia pela escada de falha de sempre; o QA reprova e registra, não corrige.
```
**Mudança de comportamento de agente/comando só entra em vigor após reiniciar a sessão.**

---

## v3.11 — Delegar tarefa simples de PO/SM/UX/QA ao dev (Haiku): proposta avaliada e descartada — 12/09/2026

> Nenhum documento de processo mudou nesta entrada — é o registro de uma **decisão negativa**, para que a ideia não seja reproposta sem que quem a leia veja por que já foi avaliada e recusada.

**Instrução:** *(stakeholder, via `/review note` — item único de `note.md`)* "Revisar o modelo para avaliar a adoção do seguinte padrão: quando os membros do time PO, SM, UX e QA (que usam modelos de maior custo) precisam realizar tarefas simples e repetitivas eles podem acionar o DEV que trabalha sobre o Modelo HAIKU desde que esteja bem instruído e, é claro que eles precisam revisar, e assim otimizar o custo da IA. É uma boa proposta?"

**Classificação:** mecanismo operativo de `commands/dev.md`/`agents/developer.md` (**proposta ao stakeholder**, `review-contract.md`) mais possível exceção a **R8** e à matriz de propriedade de artefatos (normativo exclusivo do SM) — mista, e por isso triada e não aplicada por nenhum papel sozinho.

### Análise (Agent scrum-master, triagem)

1. **Conflito com o contrato vigente do dev.** `commands/dev.md`: "sem plano, o dev não codifica"; `agents/developer.md`, contrato item 1: "nunca preencha a lacuna por conta própria"; **R8**: "o dev não escreve uma linha sem Plano de Implementação do Arquiteto". Não existe hoje canal PO/SM/UX/QA → dev; o único fluxo é Arquiteto planeja → dev constrói.
2. **O que seria "simples e repetitivo" nesses quatro papéis quase sempre é edição do próprio deliverable** (SDD, backlog, protótipo, registro de QA) — cada um com dono explícito na matriz de propriedade de artefatos (`artifact-ownership.md`), não código. Delegar ali ao dev romperia essa matriz, não só R8.
3. **Revisão prevista não resolve a fronteira**: o dev estaria produzindo conteúdo dentro do domínio de decisão de outro papel; revisão sob a mesma pressão de custo que motivou a delegação tende a virar aprovação rasa, sem checklist de verificação nomeado.
4. **O ganho de custo alegado já tem endereço**: R23 (modo leve de verificação, `v3.7`) e R3 (releitura incremental, `v3.7`) atacam o mesmo problema — trabalho repetitivo caro — sem abrir canal novo entre papéis; o ciclo de eficiência (`workflow.md` §5c, `/review metrics`) já busca uma remoção a cada 3 sprints.

### Decisão do stakeholder

Apresentadas duas posições — **(1)** não adotar, seguir pelos mecanismos já existentes (R23/R3/`/review metrics`); **(2)** adotar em versão restrita (lista fechada de subtarefas mecânicas, formato de instrução obrigatório escrito pelo papel dono, checklist de revisão nomeado — mudança coordenada em `commands/dev.md`, `agents/developer.md`, exceção a R8 e recorte na matriz de propriedade) — o stakeholder escolheu **(1): descartar a ideia**. Nenhum arquivo de processo foi alterado.

### Por quê

O custo de reabrir a fronteira do dev (mudar `agents/*`, abrir exceção em R8, recortar a matriz de propriedade) supera o ganho, dado que R23/R3/`/review metrics` já perseguem o mesmo objetivo sem tocar em quem decide o quê no time.

### Conflitos com o processo vigente

Identificado e não resolvido por nenhum papel sozinho — escalado ao stakeholder por tocar `agents/*`/`commands/*` e uma possível exceção a R8; decisão tomada acima.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Checagem de fato | leitura de `commands/dev.md`, `agents/developer.md`, `working-rules.md` R8, `workflow.md` (diagrama de escalação) | confirma: dev só recebe instrução via Plano de Implementação do Arquiteto; nenhum canal PO/SM/UX/QA → dev existe hoje | ✅ |
| Checagem de fato | `agents/*.md` — campo `model:` | `developer.md: haiku`; `architect.md`/`user-experience.md`: `opus`; `product-owner.md`/`scrum-master.md`/`quality-assurance.md`: `sonnet` | ✅ (confirma a premissa de custo da proposta, sem validar o mecanismo) |
| Remoção do item da fila | `note.md`, seção "Abertas" | item removido; decisão vive só aqui | ✅ |

### Pendente do stakeholder

Nenhum. Decisão fechada; nada a propagar aos outros projetos (nenhum documento de processo, `agents/` ou `commands/` mudou).

---

## v3.10 — Pendentes de v3.8/v3.9 aplicados a pedido do stakeholder: timeout do Arquiteto, verificação do protótipo no comando e retomada nativa entre invocações — 12/09/2026

> Fecho do `/review note` de `feedback-plugin-team-consumo-sessao.md`. Depois do resumo da rodada (v3.7 SM · v3.8 UX · v3.9 Arquiteto), o stakeholder respondeu **"Pode aplicar os pendentes"** — autorização explícita para tocar `agents/*` e `commands/*`, que normalmente ficam como proposta sem aplicar (`review-contract.md`). Quem aplicou foi o orquestrador do `/review note` (sessão principal), não um agente de papel — são arquivos de ninguém no `review-contract.md`.

**Instrução:** aplicar as duas propostas de texto pronto deixadas em `v3.8` (`commands/ux.md`) e `v3.9` (`agents/architect.md`, `commands/arc.md`), e desenhar e aplicar o **Item 2** do relato original (`feedback-plugin-team-consumo-sessao.md`) — retomada nativa entre invocações do mesmo papel — que a triagem tinha deixado como proposta **sem texto pronto**, por não ter localização/mecanismo óbvio até este fecho.

**Classificação:** comportamento de agente/comando (`agents/architect.md`, `commands/{arc,ux,po,qa,sm}.md`) — aplicada por exceção, com autorização direta do stakeholder.

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `agents/architect.md` | "Arquivos que você pode escrever", proibição | Texto de `v3.9` aplicado verbatim: exceção de spike agora cita timeout curto, backoff limitado, checkpoint por etapa e relato de causa externa (skills §11–§13) |
| `commands/arc.md` | item 4, lembrete de limites | Texto de `v3.9` aplicado verbatim: frase nova sobre timeout/tentativas explícitos e etapa inconclusiva por causa externa em spike |
| `commands/ux.md` | modo `prototype` | Texto de `v3.8` aplicado verbatim: frase sobre exercitar com verificação executável no escopo (R23) e gravar o parcial em `verification-log.md` (R5) |
| `commands/po.md` · `commands/arc.md` · `commands/ux.md` · `commands/qa.md` · `commands/sm.md` | abertura da invocação do Agent | Passo novo: antes de abrir instância nova, checar com **ListAgents** se já existe, nesta sessão, um agente do mesmo papel invocado há pouco sobre a mesma Task/tema; se existir, retomar com **SendMessage** em vez de acionar o Agent de novo — implementa o Item 2 do relato (retomada nativa), citando R3 como motivo |

`commands/dev.md` **não** foi tocado: seu modo `gap` já tinha o mecanismo equivalente ("se o agente anterior ainda estiver ativo, prefira continuar por SendMessage") desde antes desta rodada — não havia lacuna a fechar.

### Por quê

Duas das três pendências eram só texto esperando autorização (`v3.8`/`v3.9` já tinham a redação pronta). A terceira — retomada nativa — era o item do relato original com o maior potencial de economia (threads retomadas do Arquiteto somaram ~1,2M tokens no relato) e não tinha dono nem texto: nenhum papel tem alcance sobre `commands/`/`agents/` (`review-contract.md`), e a triagem corretamente não inventou um mecanismo sem esse alcance. Com a autorização do stakeholder, o mecanismo concreto é o que a própria orquestração desta sessão já usa: `ListAgents` para achar a thread, `SendMessage` para retomá-la.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **PO · Arquiteto · UX · QA · SM** | Reinvocado sobre a mesma Task pouco depois, é retomado por `SendMessage` em vez de reaberto do zero — quando há uma thread para retomar |
| **Arquiteto** | A obrigação de timeout/checkpoint/modo leve em spike (skills §11–§13, de `v3.9`) agora também aparece na instrução do comando e no roteiro do agente, não só no `skills.md` |
| **UX** | A obrigação de verificação executável no escopo (skills §10, de `v3.8`) agora também aparece na instrução do comando `/ux prototype` |

### Conflitos com o processo vigente

Nenhum. Duas partes são aplicação de proposta já registrada e sem objeção. A terceira (retomada nativa) é aditiva: não muda quando um papel é acionado, só evita reabrir do zero quando já existe thread recente do mesmo papel sobre o mesmo tema — o comportamento sem thread prévia (o caso comum) não muda.

### Como saberemos que funcionou

Na próxima Task com mais de uma invocação do mesmo papel em sequência próxima (ex.: `/arc question` seguido de `/arc plan` sobre a mesma dúvida): a segunda chamada cita a primeira em vez de reler tudo do zero. Próximo spike do Arquiteto acionado por `/arc`: reporta timeout/checkpoint desde a primeira etapa, sem precisar que o agente "lembre" disso sozinho.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/inserção | `git diff --stat -- agents/architect.md commands/arc.md commands/ux.md commands/po.md commands/qa.md commands/sm.md` | 7 arquivos alterados, cada um com 1–2 linhas adicionadas, nenhuma removida além da linha substituída pela versão estendida | ✅ |
| Substituição de padrão | `Select-String -Path commands\{po,arc,ux,qa,sm}.md -Pattern 'ListAgents'` | 5 ocorrências, uma por arquivo, cada uma seguida do nome do `subagent_type` correto daquele comando | ✅ |
| Checagem semântica | leitura de `agents/architect.md` e `commands/arc.md` após a edição, comparada ao texto proposto em `v3.9` | frase aplicada verbatim, sem edição no meio | ✅ |
| Checagem semântica | leitura de `commands/ux.md` após a edição, comparada ao texto proposto em `v3.8` | frase aplicada verbatim, sem edição no meio | ✅ |
| Verificação de ferramenta real | `ListAgents` e `SendMessage` conferidas como ferramentas disponíveis nesta sessão (não hipotéticas) | ambas presentes na lista de ferramentas | ✅ |

### Pendente do stakeholder

- **Reiniciar a sessão** para as mudanças de `agents/architect.md` e `commands/{arc,ux,po,qa,sm}.md` entrarem em vigor — mudança de comportamento de agente/comando, R-padrão já citado em `v3.7`/`v3.8`/`v3.9`.
- Propagar aos demais projetos: `git commit` + `git push` + `claude plugin marketplace update team` + `claude plugin update team@team`.

---

## v3.9 — Spike do Arquiteto para de travar: timeout/backoff na borda externa, checkpoint por etapa e modo leve de verificação — 12/09/2026

> **Entrada irmã da mesma rodada de `/review note`** (consumo de sessão em uso intensivo, `feedback-plugin-team-consumo-sessao.md`). A parte geral — extensão de R3/R5 e a **R23** nova (modo leve) — está em `working-rules.md`, registrada em **v3.7** (SM); a parte do **UX** está em **v3.8**. Esta é a parte do **Arquiteto**. Renumerada pela curadoria do SM (de `v3.7-arc`, sufixo usado para evitar colisão entre agentes concorrentes, para `v3.9`) — mesma curadoria que arquivou `v3.6` e `v3.5` para respeitar o teto de três entradas quentes (R17).

**Instrução:** *(stakeholder, via `/review note`)* Item de `note.md` sobre estouro de limite de taxa da conta em sessão intensiva, detalhado em `feedback-plugin-team-consumo-sessao.md`. Três pontos roteados ao Arquiteto: **(A)** chamada externa de spike sem timeout/backoff explícito — um spike travou 600 s sem progresso e sem relatar; **(B)** verificação pesada sem checkpoint — duas chamadas cortadas por limite de sessão perderam 150–300 mil tokens de trabalho; **(C)** ausência de um modo mais barato para follow-up pequeno sobre entrega já validada.

**Classificação:** competência de papel (skills do Arquiteto) + formato de documento (dois modelos). Não é regra de trabalho nova: a obrigação geral é do SM em `working-rules.md`; aqui fica a **tradução verificável** dela no papel que produz spike, ADR e revisão de aderência. Causa confirmada pelo stakeholder: **código do spike sem timeout/retry explícito**, não ambiente.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/architect/skills.md` | **§11 nova** — *Conduzir spike técnico com chamada a serviço externo* | Timeout por tentativa, máximo de tentativas com backoff e teto (retry indefinido proibido) e teto de tempo da etapa, todos no código do spike; esgotadas as tentativas, a etapa fecha como **inconclusiva por causa externa** com o erro literal e o spike segue ou encerra; etapa não exercitada não vira ADR nem passo de plano (R7). Verificação: os três números e o desfecho por etapa no relato. Fronteira declarada: governa o código do spike, não a resiliência do produto |
| | **§12 nova** — *Salvar checkpoint em verificação pesada* | Resultado parcial em disco ao fim de **cada** etapa (`.team-project/architect/spikes/<ID>-<slug>.md`), com comando, saída real, decisão parcial e **próxima etapa**; retomada parte do checkpoint. Contraparte de R5 no papel. Verificação: trabalho multietapa sem arquivo de checkpoint é entrega incompleta |
| | **§13 nova** — *Modo leve: a segunda passada não paga o preço da primeira* | Tabela completa × leve para spike, ADR, plano e `/arc comply`; quatro limites — leve reduz escopo de execução e **nunca** a exigência de evidência (R7), o não reexecutado vem com ponteiro para a evidência original, portão e limiar de `standards/` não mudam de altura, e na dúvida é completa. Verificação: linha obrigatória *"modo leve: reexecutado X; reaproveitado Y, evidência em `<caminho>`"* |
| `roles/architect/README.md` | **"Spike técnico e verificação pesada"** (nova, após `/arc adr`) · "Como sei que estou funcionando" | O roteiro passa a descrever o que o papel já fazia na prática (spike aparecia só em `agents/architect.md` e `commands/arc.md`); três obrigações em ponteiro para skills §11–§13, mais o indicador "spike não trava" |
| `roles/architect/templates/adr.md` | Regras | Etapa de spike **inconclusiva por causa externa não sustenta decisão**: ADR fica em `Proposed` com a pendência nomeada, nunca `Accepted` sobre etapa não exercitada |
| `roles/architect/templates/compliance-review.md` | Regras | Rota (b) — reabertura por achado ⚠️/❌ — roda em modo leve declarado: só os passos reabertos; os demais carregam o resultado anterior **com ponteiro**, nunca ✅ de memória, e o gate de cobertura continua exigindo saída real |

### Por quê
Três modos de falha observados na sessão relatada. **(A)** Chamada externa sem limite no código do spike consome a janela inteira e devolve **nada** — nem resultado nem negativa; um "inconclusivo por causa externa" relatado em 45 s vale mais que 600 s de silêncio. **(B)** Sem checkpoint, corte de sessão transforma trabalho já produzido em zero, e a retomada paga tudo de novo — o custo que mais se repetiu no relato. **(C)** Sem modo leve declarado, todo follow-up pontual paga o preço da primeira entrega; sem os limites escritos, "leve" vira desculpa para aprovar sem evidência — que é o oposto do que o time é.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **Arquiteto** | Spike com os três números declarados no relato; checkpoint por etapa em trabalho multietapa; follow-up leve com a linha de declaração — sem ela, é cobrado como verificação completa |
| **QA** | Ganha o que checar num spike/ADR: etapa inconclusiva por causa externa não pode aparecer sustentando decisão `Accepted`; resposta em modo leve sem a linha de declaração é achado |
| **SM** | Vê no relato do Arquiteto se a etapa fechou ou ficou inconclusiva, e leva a pendência ao quadro em vez de perdê-la na thread |
| **stakeholder** | Deixa de pagar janela inteira por chamada externa travada, e recebe a negativa explícita quando o provedor limita |

### Conflitos com o processo vigente
Nenhum. Aditiva e alinhada a R5 (interrupção é estado) e R7 (sem evidência, não aconteceu) — §13 reafirma R7 explicitamente em vez de abrir exceção a ela. Nada em `process/` foi tocado: a parte normativa geral é da entrada irmã do SM nesta mesma rodada.

### Como saberemos que funcionou
Nos próximos três spikes ou verificações pesadas do Arquiteto: **zero** travamentos sem relato (toda etapa termina concluída com saída real ou inconclusiva por causa externa nomeada); **100%** com arquivo de checkpoint citado na resposta; e pelo menos **uma** retomada que parte do checkpoint em vez do zero. Para §13, a queda no tamanho médio da segunda chamada sobre a mesma entrega — sem nenhum veredito de QA apontando aprovação sem evidência.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/inserção — numeração de seção | `Select-String -Path roles\architect\skills.md -Pattern '^## \d+\.'` | §1–§13 em sequência contínua, sem número repetido; §11, §12 e §13 são as novas | ✅ |
| Substituição de padrão — alvo dos ponteiros novos | `Test-Path standards\README.md` · `Test-Path roles\architect\skills.md` | `True` · `True` — os destinos de `../../standards/README.md` (skills §11, §13) e `../skills.md` (adr.md, compliance-review.md) resolvem | ✅ |
| Substituição de padrão — leitura no contexto | `Select-String -Path roles\architect\*.md, roles\architect\templates\*.md -Pattern 'skills.md\) §1[123]\|modo leve\|inconclusiv\|checkpoint'` | 18 ocorrências: `README.md` 70/72/73/74/93, `skills.md` 125–162, `adr.md` 53, `compliance-review.md` 61 — cada uma lida no contexto: o ponteiro do README §11–§13 bate com a numeração real; o "checkpoint" de `README.md:93` é a linha nova de "Como sei que estou funcionando"; `adr.md:53` e `compliance-review.md:61` estão dentro das respectivas seções "Regras" | ✅ |
| Cobertura da instrução | leitura das três seções novas contra os itens A, B e C do roteamento | A → §11 (timeout, tentativas, teto, relato de causa externa); B → §12 (checkpoint por etapa, retomada); C → §13 (tabela completa × leve + quatro limites) — nenhum item sem seção, nenhuma seção sem verificação declarada | ✅ |
| Fronteira não aspiracional | `Select-String -Path standards\*.md -Pattern 'timeout\|resiliên\|retry\|circuit\|backoff' -i` | 3 ocorrências, nenhuma sobre a **borda de saída** (fila com retry interno, nível de log, semântica de `429` recebido) — a frase de fronteira de §11 apontava para um normativo inexistente e foi corrigida: aponta o documento de arquitetura do projeto e registra que ampliar `standards/` é mudança própria, por `/review` | ✅ após correção |

### Pendente do stakeholder
Duas propostas, **não aplicadas** (arquivos do stakeholder):

1. `agents/architect.md`, linha 65 — a única menção a spike fora de `roles/` diz só "spike de investigação que você desfaz depois". Proposta de redação: *"…ou (b) for um spike de investigação que você desfaz depois — com timeout curto e backoff limitado em toda chamada externa, checkpoint por etapa e relato de etapa inconclusiva por causa externa (skills §11–§13); nos dois casos, diga que fez."*
2. `commands/arc.md`, linha 4 do lembrete de limites — acrescentar ao fim: *"Spike com chamada externa: timeout e tentativas explícitos, checkpoint por etapa, e etapa que estourar as tentativas é relatada como inconclusiva por causa externa, nunca deixada travando."*

**Mudança de comportamento de agente só entra em vigor após reiniciar a sessão.**

---

## v3.8 — Harness do protótipo grava enquanto roda e mede o próprio escopo: checkpoint por tela e modo leve (R5 · R23) — 12/09/2026

> **Entrada irmã da mesma rodada de `/review note`** (consumo de sessão em uso intensivo, `feedback-plugin-team-consumo-sessao.md`). A parte geral — extensão de R3/R5 e a **R23** nova — está em `working-rules.md`, registrada em **v3.7** (SM); a parte do **Arquiteto** está em **v3.9**. Esta é a parte do **UX**. Renumerada pela curadoria do SM (de `v3.7-ux`, sufixo usado para evitar colisão entre agentes concorrentes, para `v3.8`) — a mesma curadoria arquivou `v3.6` e `v3.5` para respeitar o teto de três entradas quentes (R17) com as três aplicações desta rodada ocupando as posições mais recentes.

**Instrução:** *(stakeholder, via `/review note`)* Item de `note.md` sobre estouro de limite de taxa da conta em sessão intensiva, detalhado em `feedback-plugin-team-consumo-sessao.md`. Dois pontos roteados ao UX: **(B)** durante o harness headless completo do protótipo (todas as telas, todos os cliques, todos os critérios de aceite), salvar resultado parcial em disco a cada etapa concluída, para que um corte de sessão não descarte a verificação já produzida; **(C)** definir, para o UX, o que conta como modo "leve" de verificação em follow-up pequeno sobre protótipo já validado por harness completo — reduzindo só o escopo executado, sem abrir mão de evidência real nem de portão.

**Classificação:** comportamento de papel (roteiro + skill + formato de documento). A regra geral é do SM (R5 estendida e R23); aqui entra a **definição específica do UX** que a própria R23 delega a cada papel que faz verificação pesada.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/user-experience/skills.md` | **§10 nova** — "Verificar o protótipo sem pagar a verificação duas vezes" | Nomeia o *harness* como a evidência de R7 no papel; **checkpoint** append-only a cada tela/fluxo concluído, com as duas invalidações (versão do protótipo mudou · linha sem critério nomeado) e a retomada que só roda o que não tem linha; **modo leve** com tabela de escopo (primeira entrega e mudança transversal → completo; ajuste pontual → telas alteradas + vizinhança de um salto; alcance que não se consegue nomear → completo) e os quatro guarda-corpos (roda de verdade · o que não rodou é declarado · portão nenhum muda · três leves seguidas esgotam o modo) |
| `roles/user-experience/README.md` | `/ux prototype` | Passo **6 novo** (exercitar com harness no escopo declarado, gravando parcial a cada tela — R5/R23); antigos 6 e 7 passam a **7** e **8**; passo 7 agora exige o registro de verificação na ficha; parágrafo "modo leve não é atalho de aprovação" |
| | "O que respondo" | Saídas incluem o registro da verificação; Repertório aponta `skills.md` §10 |
| | "Como sei que estou funcionando" | Dois indicadores novos: verificação interrompida que não custou a verificação inteira; rodada leve que nomeia o que rodou e aponta a completa que cobre o resto |
| | "Documentos que administro" | Linha nova: registro de verificação do protótipo (vivo, `prototype/verification-log.md`) |
| `roles/user-experience/templates/functional-prototype.md` | Estrutura de arquivos · ficha · regras · falhas comuns | `verification-log.md` na árvore; bloco **"Registro de verificação (harness)"** na ficha (modo, por quê, rodadas leves consecutivas, telas executadas, qual completa cobre o resto, estado do checkpoint); formato do log append-only; duas regras novas; três falhas comuns novas |

### Por quê
O harness completo é a coisa mais cara que o papel executa — e, do jeito que estava, ele era **tudo ou nada duas vezes**: gravava só no fim (um corte de sessão descartava a verificação inteira) e rodava sempre inteiro (corrigir uma paleta de uma tela custava o protótipo todo). Nenhum documento do UX sequer nomeava a verificação executável, então as duas disciplinas não tinham onde morar. O risco simétrico — "leve" virando aprovação sem execução — é o que os quatro guarda-corpos e a regra das três rodadas cobrem: deriva que entra por soma de mudanças pequenas não aparece em nenhuma delas isolada.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **UX** | Grava o parcial a cada tela/fluxo, não no fim; declara na ficha o modo, o alcance e o que **não** reexecutou; não usa leve em primeira entrega nem em mudança transversal |
| **SM** | Ganha objeto verificável para R5 e R23 no UX: o `verification-log.md` e o bloco da ficha |
| **QA / stakeholder** | Sabem, ao ler a ficha, o que foi exercitado nesta rodada e qual verificação completa cobre o restante — em vez de supor "tudo verificado" |

### Conflitos com o processo vigente
Nenhum. Aditiva e alinhada às regras gerais da mesma rodada (R5 estendida e R23, aplicadas pelo SM em `working-rules.md`). Não toca portão: o ① continua exigindo o stakeholder **navegando** o protótipo, e o modo leve é explicitamente proibido de justificar pulo de gate.

### Como saberemos que funcionou
Nas próximas três rodadas de verificação de protótipo: **zero** verificações interrompidas que precisem recomeçar da primeira tela (o log tem linhas anteriores ao corte); **100%** das rodadas leves declarando telas executadas + a completa que cobre o resto; e **nenhuma** rodada leve sobre mudança transversal. Indicador de custo: tempo/tokens de uma rodada de follow-up cai para a fração das telas tocadas, sem aumento de divergência encontrada na navegação do stakeholder no ①.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/adição — contagem antes/depois | `git diff --numstat -- roles/user-experience` | `10/4` README · `37/0` skills · `27/0` functional-prototype | ✅ nada removido de conteúdo vigente; as 4 linhas trocadas no README são a renumeração dos passos e as duas linhas de tabela reescritas |
| Substituição de padrão — coerência do ponteiro novo | `Select-String -Path roles\user-experience\*.md,roles\user-experience\templates\*.md -Pattern 'verification-log'` | 8 ocorrências (README roteiro e tabela de documentos · skills §10 · template: árvore, ficha, formato do log, regras) | ✅ cada ocorrência lida no contexto: mesmo caminho `prototype/verification-log.md` nos três documentos |
| Substituição de padrão — citação da regra geral | `Select-String ... -Pattern 'R23'` | 5 ocorrências (README passo 6 e parágrafo do modo leve · skills §10 abertura e guarda-corpo 3 · template regra) | ✅ todas coerentes com o texto de R23 recém-aplicado pelo SM (*"cada papel define no próprio `skills.md`"*) |
| Checagem semântica da renumeração | `Get-Content roles\user-experience\README.md | Select-String '^\d\.'` na seção `/ux prototype` | passos **1–8**, sem repetição nem salto; nenhum outro documento cita "7 passos" do modo | ✅ |
| Checagem semântica da sequência de seções | `Select-String -Path roles\user-experience\skills.md -Pattern '^## '` | §1 a §10, sequenciais; README cita §8, §9 e §10 e as três existem | ✅ |

### Pendente do stakeholder
`commands/ux.md` (modo **prototype**) não cita a verificação executável nem o modo leve — o agente chega nisso pelo roteiro de `roles/user-experience/README.md`. **Proposta, não aplicada** (é arquivo do stakeholder, e cada palavra ali é carga fixa paga em toda invocação): acrescentar ao fim do item **prototype** do §3 a frase — *"Exercitar o protótipo com a verificação executável no escopo que a mudança pede (completo na primeira entrega ou em mudança transversal; leve no ajuste pontual — R23), gravando o parcial em `prototype/verification-log.md` a cada tela concluída (R5)."* Recomendação do papel: **aplicar**, por ser o único ponto onde a instrução chega sem depender de o agente abrir o roteiro — ou **não aplicar**, se a prioridade do período for encolher a carga fixa. Se faltar contexto para decidir, o SM traz a medida de footprint de `commands/ux.md` no próximo `/review metrics`.

**Resolvido em `v3.10`:** proposta aplicada em `commands/ux.md`, a pedido explícito do stakeholder.

---

## v3.7 — Consumo de sessão em uso intensivo: leitura incremental, checkpoint de verificação pesada, limite de paralelismo e modo leve de verificação — 12/09/2026

> **Parte geral desta rodada de `/review note`** (`feedback-plugin-team-consumo-sessao.md`). As aplicações de papel estão em **v3.8** (UX) e **v3.9** (Arquiteto) — cada papel acrescenta a própria entrada (`artifact-ownership.md`). **Curadoria:** renumerei as irmãs de `v3.7-ux`/`v3.7-arc` (sufixos anti-colisão) para `v3.8`/`v3.9`, e arquivei `v3.6`/`v3.5` para caber no teto de três entradas quentes (R17). De passagem, corrigi uma contagem de regras já defasada desde a v3.6.

**Instrução:** *(stakeholder, via `/review note` — item único de `note.md`, a partir de `feedback-plugin-team-consumo-sessao.md`)* relato de sessão de ~2 dias corridos que bateu o limite de taxa da conta Anthropic repetidas vezes. Quatro pontos couberam ao SM: **(1)** leitura incremental de documentos grandes em invocações consecutivas do mesmo papel; **(3, parte normativa)** checkpoint de progresso em verificação pesada de qualquer papel, não só construção; **(5, parte não conflitante)** orientação contra disparar 3+ papéis pesados em paralelo fora de fluxo que já prevê isso; **(6, parte normativa)** regra geral de modo "leve" de verificação. O conflito do Item 5 (paralelismo do `brainstorm`) já vinha **decidido pelo stakeholder**: mantido como está.

**Classificação:** regra (extensão de R3, extensão de R5, **R23 nova**) + fluxo (`workflow.md` §7, item novo).

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` | R3 | Parágrafo **"Releitura incremental, quando aplicável"**: invocação consecutiva do mesmo papel sobre o mesmo tópico relê só o delta desde a última leitura (changelog curto, diff de seção, nota do que já foi visto); releitura plena só sem registro anterior ou após mudança extensa. "Evita" e "SM verifica" estendidos |
| | R5 | Parágrafo novo: a mesma regra cobre verificação pesada de **qualquer papel** (spike do Arquiteto, harness completo do UX) — resultado parcial salvo em disco a cada etapa concluída, não só ao final. "Evita" e "SM verifica" estendidos |
| | **R23 nova**, Bloco C | *Verificação plena na primeira entrega; modo leve em follow-up, nunca abaixo do piso de evidência.* Modo leve reduz **escopo**, nunca evidência (R7) nem gate do §8; cada papel que verifica (Arquiteto, UX) define "leve" no próprio `skills.md` — feito em `v3.8`/`v3.9`. Linha nova no "Resumo em uma tela" e nos indicadores de retrospectiva |
| `process/workflow.md` | §7, item **2a novo** | Quem orquestra evita disparar 3+ papéis pesados (Arquiteto, UX, verificação custosa) simultaneamente, fora de fluxo que já prevê isso por desenho (`brainstorm`, §5b) — **não revoga** o paralelismo do brainstorm, decisão já tomada pelo stakeholder |
| `README.md` (raiz) · `agents/scrum-master.md` | contagem de regras | Coerência de referência cruzada (exceção do `review-contract.md` — o SM aplica direto): "21 regras … R13-R21" → "23 regras … R13-R23". Já estava defasado desde a v3.6 (R22 existia e não tinha sido refletido); achado durante a reavaliação do conjunto desta entrada, não parte da instrução |
| `review-contract.md` | linha **UX** | Coerência de referência cruzada: PO e QA já listavam "os entregáveis que possui"; a linha do UX não citava `deliverables/prototype/`, embora o roteiro do UX o aponte como entregável próprio (confirmado: o caminho existe). Acrescentado, no mesmo padrão de PO/QA. Achado pelo Agent UX na reavaliação do próprio alcance em `v3.8`; aplicado pelo orquestrador do `/review note` na curadoria final por ser a exceção de referência cruzada |

### Por quê

Sintoma: sessão real de ~2 dias, ≈4,43M tokens de subagente, bateu o limite de taxa da conta repetidas vezes. Três causas no meu alcance: cada chamada relia documentos inteiros mesmo minutos depois da anterior sobre o mesmo tópico (R3 não cobria isso); verificação pesada perdia tudo num corte de sessão por falta de checkpoint (R5 só falava de construção); e nada impedia "leve" de virar desculpa para pular evidência num follow-up (R23 fecha essa fresta desde a origem). O paralelismo é orientação de orquestração, não regra de Task — por isso vai em `workflow.md`, não em `working-rules.md`.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda |
|---|---|
| **Todos os papéis** | Ao serem reinvocados sobre o mesmo tópico, citam o delta desde a última leitura em vez de renarrar o documento inteiro (R3) |
| **Arquiteto · UX** | Verificação pesada salva resultado parcial em disco a cada etapa (R5); definem no próprio `skills.md` o que conta como "leve" (R23) — feito nesta mesma rodada, em `v3.8`/`v3.9` |
| **Quem orquestra** (`/team`, stakeholder) | Evita empilhar 3+ papéis pesados na mesma leva fora do `brainstorm` |
| **SM** | Verifica as três coisas na curadoria: nota de delta na releitura, artefato em disco de verificação pesada interrompida, e ausência de "leve" na primeira entrega de uma Task |

### Conflitos com o processo vigente

O Item 5 chegou com um conflito identificado pela triagem — o paralelismo do `brainstorm` (fase 1 PO+UX, fase 2 +Arquiteto) parecia contradizer a orientação pedida. **Já decidido pelo stakeholder antes desta aplicação:** o paralelismo do `brainstorm` fica como está; a orientação nova vale **fora** dele, e o texto de `workflow.md` §7 2a diz isso explicitamente. Os demais três pontos são aditivos, sem conflito com regra vigente.

### Como saberemos que funcionou

Nas próximas três invocações repetidas do mesmo papel sobre o mesmo tópico dentro de uma Task/sprint: a saída cita o delta, não o documento inteiro. Nenhuma verificação pesada perdida por corte de sessão sem artefato parcial em disco (ver indicador equivalente em `v3.8`/`v3.9`). Nenhuma leva de orquestração com 3+ papéis pesados fora do brainstorm, nas próximas 3 sessões de uso intensivo. Indicador indireto: queda no volume médio de tokens por subagente nas chamadas de retomada do mesmo papel, comparável ao ~507K/3-retomadas da thread de ADR relatado no feedback.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Extração/inserção — checagem semântica | leitura de R3, R5 e R23 em `working-rules.md` após a edição | os três parágrafos novos presentes, com "Evita"/"SM verifica" coerentes ao lado | ✅ |
| Checagem semântica | contagem de `^\| R\d+ \|` no "Resumo em uma tela" e de `^### R\d+\.` no corpo | **23 em ambos**, R1–R23, sem buraco nem duplicata | ✅ |
| Checagem semântica | leitura de `workflow.md` §7 após a edição | item 2a presente, cita §5b e a exceção do brainstorm explicitamente | ✅ |
| Substituição de padrão (coerência de referência cruzada, `review-contract.md`) | `Select-String 'R13-R21\|21 regras'` em `README.md`, `agents/scrum-master.md` | 2 ocorrências, ambas corrigidas para `R13-R23`/`23 regras`; zero restante | ✅ |
| Arquivamento (pré-condição de R17 — teto de 3 quentes) | `Compare-Object` dos blocos `## v3.4`, `## v3.5`, `## v3.6` movidos para `process-changelog-archive.md` × o texto original | idêntico nos três, fora do separador; índice de arquivadas ganhou as três linhas | ✅ |
| Teto de leitura | `^## v` no changelog quente após a mudança | 3 entradas: v3.7, v3.8, v3.9 | ✅ |

### Pendente do stakeholder

- **Ordem de exibição:** as três entradas (v3.7 SM, v3.8 UX, v3.9 Arquiteto) ficam em ordem crescente, não decrescente — concorrentes, sem "mais recente" real entre si; não movi os blocos grandes de UX/Arquiteto só por estética, para não arriscar erro de transcrição em conteúdo alheio. Reordenar é mecânico, se preferido.
- **Fecho da entrega:** carrega `v3.7`+`v3.8`+`v3.9` — sai como `vX.9.0` (R18), a mais alta das três.
- **Reiniciar a sessão** — não necessária para `working-rules.md`/`workflow.md`/`README.md` (sob demanda); **necessária** se `agents/scrum-master.md` for recarregado (contagem de regras mudou), e pelas propostas em `agents/architect.md`/`agents/developer.md` das entradas irmãs, quando aplicadas.
- `note.md`: item segue na fila até as três partes fecharem; remoção é do orquestrador do `/review note`, não minha.

**Resolvido em `v3.10`:** as propostas de `v3.8`/`v3.9` para `agents/architect.md`, `commands/arc.md` e `commands/ux.md` foram aplicadas pelo orquestrador do `/review note`, a pedido explícito do stakeholder.

---

## v3.6 — Pergunta ao stakeholder ganha forma fixa: opções descritas, recomendação e a via de pedir mais contexto (R22) — 10/09/2026

**Instrução:** *(stakeholder, via `/review note` — item único de `note.md`)* "Ao apresentar uma questão que necessita de resposta pelo stakeholder deve ser apresentada no modelo de questionamento com a interface de opções para escolha com a descrição o mais clara possível para entendimento e ao final adicionar uma opção do stakeholder pedir mais detalhes para a tomada de decisão."

**Classificação:** regra nova (**R22**, Bloco C — Método, ligada a R9). O item chegou como solução pronta (formato de interface), não como sintoma; traduzido: R9 diz **para quem** escalar, mas nenhum normativo dizia **como** a pergunta chega ao stakeholder — "opções + recomendação" já vivia espalhada e informal em `workflow.md` (§5a, §6), sem forma verificável nem a via de pedir mais contexto.

**Por que regra nova, e não extensão de R9.** R9 governa a **escalação em si** (quem escala para quem, e que quem recebe decide) — dev → Arquiteto, funcional → PO, estratégico → stakeholder. A instrução do item cobre só a **apresentação** do ramo que pousa no stakeholder, e esse ramo também nasce fora de R9 (onboarding R14 §5a, brainstorm R15 §5b, lacuna de especificação e exceção de padrão em §6). Sobrecarregar R9 misturaria "escalar" com "como formular" e não cobriria as origens que não são gap de dev. R22, **ligada a R9** (cita-a como parte da forma), cobre a fração comum a todas as origens: toda vez que a pergunta pousa no stakeholder.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` | **R22 nova**, Bloco C | Pergunta em uma frase + por que bloqueia; alternativas **descritas**, não só nomeadas; recomendação do time (R9); alternativa fixa de **pedir mais contexto** — escolhê-la não é "não decidiu", é resposta válida |
| | Resumo em uma tela · indicadores de retrospectiva | Linha R22 nas duas tabelas |
| `process/workflow.md` | §5a passo 5 · §5a "O que o SM escala" | "opções · recomendação" → forma fixa de R22, com a via de mais contexto citada |
| | §6, diagrama de escalação | `(3 opções + recomendação)` → `(opções descritas + recomendação + pedir mais contexto — R22)` — o "3" caía porque R22 não fixa quantidade, só forma |
| | §6, texto após o diagrama | "vem com opções e recomendação" → "vem na forma fixa de R22" |
| `roles/scrum-master/skills.md` §10 · `roles/scrum-master/README.md` (`/sm onboarding`) | onboarding | Mesma reescrita — as duas cópias do papel do SM citavam a convenção antiga e ficariam em forma divergente do normativo que acabaram de referenciar |

### Por quê
Sintoma por trás do pedido: R9 diz para quem escalar, não como a pergunta chega. "Opções + recomendação" já era prática registrada em quatro pontos de `workflow.md`, mas nenhum obrigava **descrever** cada alternativa nem previa a via de o stakeholder **pedir mais contexto** — a pergunta podia chegar como lista de rótulos, forçando-o a adivinhar a implicação de cada opção, ou a decidir sem munição e sem saída formal para pedir mais.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **Todos os papéis** | Pergunta que escalam ao stakeholder (R9, onboarding, brainstorm, §6) traz alternativas descritas, recomendação e a via de pedir mais contexto — não mais texto livre |
| **SM** | Verifica a forma na curadoria; devolve pergunta incompleta antes que chegue ao stakeholder |
| **stakeholder** | Ganha via explícita e sem custo de pedir mais contexto antes de decidir |

### Conflitos com o processo vigente
Nenhum. Aditiva sobre uma convenção que já existia informalmente em `workflow.md` (§5a, §6); não contradiz regra vigente, formaliza o que já era prática e fecha a lacuna que ela deixava (descrição da alternativa + via de mais contexto).

### Como saberemos que funcionou
Nas próximas três perguntas escaladas ao stakeholder por qualquer via (R9, onboarding, brainstorm, §6): **zero** em texto corrido ou lista de rótulos sem descrição; **100%** com a via de pedir mais contexto presente. Uso real dessa via numa das três é o teste de que não é decorativa.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição de padrão | leitura de cada ocorrência de "opções"/"recomendação" em `workflow.md`, `skills.md`, `roles/scrum-master/README.md` (checagem semântica, não só `grep`) | 6 ocorrências normativas do SM reescritas citando R22 (`workflow.md` §5a×2, §6×2; `skills.md` §10; `roles/scrum-master/README.md`) | ✅ |
| Extração/relocação (pré-condição de R17 — teto de 3 quentes) | leitura do bloco `## v3.3` + addendum movido para `process-changelog-archive.md` linha a linha contra o texto removido de `process-changelog.md` | idêntico, 66 linhas de conteúdo (11–76 no arquivo); changelog vivo caiu a 2 entradas (v3.5, v3.4) antes de `v3.6` entrar | ✅ |
| Checagem semântica | contagem de `^\| R\d+ \|` no "Resumo em uma tela" | **22** — R1–R22, sem buraco nem duplicata | ✅ |

### Pendente do stakeholder
- **Roteamento aberto (fora do meu alcance nesta sessão):** `roles/product-owner/README.md:16,89`, `roles/product-owner/templates/functional-analysis.md:38,46` e `roles/architect/README.md:48` seguem com "até 3 opções e recomendação" / "com recomendação", sem citar R22 nem a via de pedir mais contexto. São do PO e do Arquiteto — roteados a eles no `/review` seguinte.
- **Fecho da entrega:** carrega a entrada `v3.6` — sai como `vX.6.0` (R18).
- **Reiniciar a sessão** — não é necessária: nenhum `agents/`/`commands/` mudou nesta entrada; R22 é normativo lido sob demanda, não carga fixa de agente.
- `note.md`: item único da fila **consumido**.

---

## v3.5 — Três reforços de coerência: o banner do README no gate de fechamento, a mensagem de bloqueio do `/review` e a avaliação de impacto de processo no `/team update` — 10/09/2026

**Instrução (Item 1):** *(stakeholder, via `/review note` — Item 1 de `note.md`)* "Depois de uma entrega (`v3.4.0`), o README continuou anunciando a versão anterior (`v3.3.0`) — só o `CHANGELOG.md` e o `plugin.json` tinham sido atualizados. Nenhuma rotina de revisão/QA confere se o número de versão anunciado no README bate com o do `CHANGELOG.md`/`plugin.json` antes de fechar a entrega."

**Instrução (Item 2):** *(stakeholder, via `/review note` — Item 2 de `note.md`)* aprovada e aplicada **no texto exato proposto pelo SM**: `/team update` passa a avaliar, antes de aplicar, se a entrada nova do changelog do processo desacorda de algo que os deliverables já escritos seguiram de outro jeito; decisão de ficar numa versão antiga vai para `.team-project/README.md` §7.

**Classificação:** regra (R18 ganha uma terceira checagem, no mesmo padrão que já aplica às outras duas) + fluxo (o ciclo de uma entrega de `workflow.md` §5d ganha um passo, a curadoria do SM em §5d/§8 ganha a mesma checagem, e `team-update.md` ganha um passo novo antes de aplicar a atualização, com renumeração dos passos seguintes).

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `process/working-rules.md` | R18, corpo | O trio de requisitos de uma entrega ganha o banner "Versão atual" do `README.md`; **evita** passa de dois para três modos de falha, nomeando o defeito de campo da `v3.4.0`; **SM verifica** ganha a igualdade `plugin.json` == topo do `CHANGELOG.md` == banner do `README.md` |
| | indicador de retrospectiva (R18) | A linha de violação ganha a condição "banner ≠ `plugin.json`/`CHANGELOG.md`", e a fonte ganha `README.md` |
| `process/workflow.md` | §5d, "Ciclo de uma entrega" | **Passo 5 novo** — atualizar o banner do `README.md` — inserido entre o bump de `version` (4) e a entrada do `CHANGELOG.md` (6, era 5); passo 7 (era 6) renumerado |
| | §5d, "O que o SM reconcilia" | Bullet novo: banner do `README.md` == `plugin.json` == topo do `CHANGELOG.md` |
| | §8, gate de entrega | A linha do gate de merge em `main` passa a nomear os três artefatos, não dois |
| `process/artifact-ownership.md` | matriz, linha `CHANGELOG.md` | A mesma igualdade de três pontas, para a linha ficar coerente com `workflow.md` §5d (reavaliação do conjunto — coerência interna) |
| `commands/review.md` | Pré-condição — só no clone do repositório-fonte | *(Item 3 de `note.md`, aplicado pelo stakeholder — `commands/` é domínio dele, não do SM, `review-contract.md`)* A mensagem de bloqueio (clone errado ou marcador ausente) perde a explicação de onde rodar `/review` e o que fazer; vira só *"Comando não permitido nesse contexto. Entre em contato com o fornecedor do plugin."* — texto mais curto que a proposta original do SM |
| `team-update.md` | **passo 6 novo** — "Avalie o impacto de mudança de processo sobre os deliverables já escritos" | *(Item 2, aplicado no texto exato do SM)* Entre "Compare (semver)" (5) e "Aplique" (era 6); cruza a entrada nova do changelog do processo contra `.team-project/**`/SDD/ADRs, avisa sem corrigir sozinho; decisão de ficar em versão antiga vai a `.team-project/README.md` §7. Renumerado: 6→7 "Aplique", 7→8 "Reconcilie", 8→9 "Feche" |
| `commands/team.md` · `process/workflow.md` §5d | ponteiro de contagem | `workflow.md:295` dizia "os oito passos" — **corrigido pelo SM (curadoria)** para "os nove passos"; `commands/team.md:22` já dizia "nove… passo 8", coerente |

### Por quê

R18 já obrigava `plugin.json` e `CHANGELOG.md` a baterem entre si no fechamento de uma entrega, e o SM verificava essa igualdade. O `README.md` carrega o mesmo número, no mesmo tipo de banner, e **não estava na lista** — nada no gate de fechamento olhava para ele. Na `v3.4.0`, só `plugin.json` e `CHANGELOG.md` foram tocados no fechamento; o README ficou anunciando `v3.3.0`, e nenhuma rotina pegou. A régua nova fecha o mesmo buraco que R18 já fechava para os outros dois, sem criar checagem nova de espécie — só estende a existente a um terceiro arquivo com o mesmo número.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda para ele |
|---|---|
| **SM** | Ao fechar/verificar uma entrega, cruza três arquivos, não dois: `plugin.json`, `CHANGELOG.md` e o banner do `README.md` |
| **stakeholder** | O ciclo de uma entrega (§5d) ganha um passo explícito (5) entre o bump de `version` e a entrada do `CHANGELOG.md` |
| **quem opera `/review` fora do clone-fonte** | Recebe uma mensagem de bloqueio mais curta — sem indicação de onde rodar o comando nem do que fazer, só que não é permitido e para contatar o fornecedor do plugin |
| **quem roda `/team update`** | Ganha um passo a mais antes de "Aplique": conferir se a entrega desacorda de algo que o projeto já escreveu |

### Conflitos com o processo vigente

Para a checagem do banner (Item 1): nenhum. A checagem é aditiva — estende o mesmo padrão de igualdade que R18 já aplicava a `plugin.json`/`CHANGELOG.md` a um terceiro arquivo, sem alterar o que já existia nem introduzir uma regra nova de espécie diferente.

Para a mensagem curta em `commands/review.md` (Item 3): **ressalva, não bloqueio.** O SM havia proposto um texto mais longo, dizendo onde rodar `/review` e o que fazer; o stakeholder escolheu a frase curta acima, que não diz nenhuma das duas coisas. Não há, em `working-rules.md`/`workflow.md`, um padrão vigente de UX de erro que essa escolha contradiga — não é uma regra de trabalho do time, é o teor de uma mensagem num arquivo que é do stakeholder (`commands/`). Fica registrado como decisão editorial dele, no domínio dele, sem correção do SM.

Para o passo novo em `team-update.md` (Item 2): nenhum — só lê e avisa, não decide nem corrige sozinho; renumeração conferida em `commands/team.md` e `workflow.md` §5d.

### Como saberemos que funcionou

Zero ocorrências, nas próximas entregas, de `README.md` anunciando versão diferente de `plugin.json`/topo do `CHANGELOG.md` no fechamento. A `v3.4.0` é o defeito de campo que abriu esta entrada; a entrega que carrega esta mudança de processo (`vX.5.0`) é a primeira em que o SM confere as três pontas antes de considerar o fechamento válido.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Substituição/extensão de padrão | `Select-String -Pattern 'Versão atual'` em `working-rules.md`, `workflow.md`, `artifact-ownership.md` | 7 ocorrências: 3 em `working-rules.md` (R18 corpo, "SM verifica", indicador), 3 em `workflow.md` (§5d passo 5, "O que o SM reconcilia", gate §8), 1 em `artifact-ownership.md` (matriz) — todas lidas no contexto, coerentes com o que está ao lado | ✅ |
| **Checagem semântica — o gate hoje** | leitura de `README.md` linha 3, `.claude-plugin/plugin.json` campo `version`, topo de `CHANGELOG.md` | `v3.4.0` nos três — a régua nova, aplicada ao estado atual do repositório, **passaria** | ✅ |
| Arquivamento (pré-condição de R17 — teto de 3 entradas quentes) | `Compare-Object` do bloco `## v3.2` movido para `process-changelog-archive.md` × `git show HEAD:` do original | **76 × 76 linhas, 0 diferenças** fora do separador; índice de arquivadas ganhou a linha `v3.2` | ✅ |
| Teto de leitura | `Select-String -Pattern '^## v'` no changelog quente, após a mudança | 3 entradas: v3.5, v3.4, v3.3 | ✅ |
| Checagem semântica — Item 3 aplicado | leitura de `commands/review.md`, seção "Pré-condição", linhas 22-24 | Texto confere com o aplicado pelo stakeholder: *"pare. Ao usuário, diga apenas: Comando não permitido nesse contexto. Entre em contato com o fornecedor do plugin."* — sem instrução de onde rodar `/review` nem do que fazer, ao contrário da proposta original do SM | ✅ |
| Checagem semântica + numeração — Item 2 | leitura de `team-update.md` linha a linha; contagem dos cabeçalhos `## N.` | Passo 6 idêntico à proposta do SM; **1–9 sem buraco nem duplicata** | ✅ |
| Substituição/extensão de padrão | `Select-String 'oito passos\|nove passos'` em `commands/team.md`, `workflow.md` | `commands/team.md:22` já "nove… passo 8"; `workflow.md:295` "oito"→"nove", corrigido nesta entrada | ✅ |

### Pendente do stakeholder

- **Fecho da entrega:** carrega a entrada `v3.5` do changelog do processo — sai como `vX.5.0` (R18).
- **Reiniciar a sessão** — passa a ser **necessária**: `commands/review.md` mudou nesta entrada (Item 3, aplicado pelo stakeholder). Mudança de comportamento de comando só entra em vigor depois de reiniciar (fecho do `/review`, `review.md` §4).
- **Item 2 de `note.md`** — **aplicado** pelo stakeholder em `team-update.md`, no texto exato proposto pelo SM, sem ressalva de conteúdo (ao contrário do Item 3). Sai de pendente.
- **Item 3 de `note.md`** — **aplicado** pelo stakeholder em `commands/review.md`, com texto mais curto do que a proposta original do SM. Ver a linha nova na tabela "O que mudou" e a ressalva em "Conflitos com o processo vigente".

---

## v3.4 — Substantivo homônimo em lista de proibição: a régua, as cinco correções e o fecho do `/review note` — 09/09/2026

**Instrução (1):** *(stakeholder, após triagem de `note.md` — Tasks 2, 3 e 4 fundidos)* "Escreva em `artifact-ownership.md` a nota de nomenclatura que fecha o círculo: quando um substantivo nomeia **dois artefatos de donos diferentes** (o caso `status`: executivo ao stakeholder = PO, documento de progresso = SM), toda menção em lista de proibição precisa **qualificar qual** e **nomear o dono** — porque proibição curta num papel cujo modo tem o mesmo nome derruba o modo. Cite o padrão que já funciona como forma a copiar. Deixe a nota utilizável como critério de verificação."

**Instrução (2), fecho do `/review note`:** curadoria das cinco correções · registrar `team-version.md` na matriz · corrigir a sobra da v3.3 no §5c, onde a mesma seção declara o `consult` extinto e sete linhas abaixo instrui a partir dele.

**Classificação:** propriedade de artefato (nomenclatura da fronteira entre artefatos homônimos; dono de guia de raiz) + escopo de papel (as cinco linhas de fronteira corrigidas) + obsolescência (§5c).

**Como esta mudança entrou — desvio de roteamento.** A triagem roteou as três fichas aos agentes donos (PO, QA e Arquiteto-pelo-dev); **os três caíram por limite de sessão e a sessão principal aplicou as três**, seguindo §1b, mais os dois cards autorizados pelo stakeholder. As fichas mudaram **sem passar pelo dono e sem entrada de changelog própria** — esta entrada as absorve, depois de o SM conferi-las por leitura. **Não vira precedente:** o atalho existiu porque o sintoma estava aberto em campo e a régua já estava escrita. Fica registrado porque quem ler o diff daqui a seis meses veria três papéis "concordando" com uma correção que nenhum deles escreveu.

**Curadoria:** as cinco linhas passaram nos três passos de §1b — qualificador **e** dono em 5/5, artefato próprio preservado na mesma linha em 3/5 (nos dois cards, em outra seção). Detalhe por arquivo no bloco de evidência. **O que a curadoria devolveu à régua:** o caso do QA mostrou que o substantivo cru é só metade do defeito — *"a especificação"* não diz se o vedado é **escrever** ou também **validar contra**, e validar contra é a frente 2 do papel. §1b ganhou o **verbo** como terceiro elemento da forma completa.

### O que mudou

| Documento | Seção | Mudança |
|---|---|---|
| `process/artifact-ownership.md` | **§1b nova** | *Substantivo homônimo — como se escreve uma proibição sem derrubar um modo.* Os 4 homônimos vivos (`status`, `especificação`, `protótipo`, `documentação`), a forma obrigatória (**qualificador + dono + verbo**, nunca o substantivo cru), por que a lista de proibição vence a linha que concede, e os **3 passos de verificação** do SM |
| | §3 · matriz | Conflito novo (*papel recusa o próprio modo citando "Não faz"*); a linha do documento de status passa a apontar o homônimo do PO e §1b; **`team-version.md` registrado** entre os guias de raiz, ao lado de `team-init`/`team-update`, que já estavam — dono stakeholder |
| 3 fichas + 2 cards | "Não faz" / "Proibido" | `status` (PO), `especificação` (QA) e `documentação` (dev) deixam de aparecer cruas, nas fichas e nos dois cards que carregam no subagente. **Aplicadas pela sessão principal, não pelos donos** — ver o desvio acima |
| `process/workflow.md` | §5c | **Sobra da v3.3 removida:** a seção declarava o `consult` extinto e, 7 linhas abaixo, instruía a partir dele com uma economia de "~38 KB" medida contra o broadcast que já não existe. A lição de R3 foi reancorada no **passo 1 do `/sm agreement`**, e ficou **sem número fechado** porque a tabela não sustenta o delta — ela soma `commands/` + `agents/`, e o `agreement` só acrescenta `agents/` |
| | §5c, custo | **Remedido:** `/sm` 13 → **15**, `/po` 10 → **13**, `/team cycle` 28 → **26**, `/review` 14 → **15**. Nota nova: os números somam `commands/` + `agents/`, e remedir é fase **Check** |

**Modo de falha que evita:** um papel recusar o modo que a própria ficha lhe dá, e devolver ao stakeholder um comando extinto. Em campo: `/po status` numa instalação v3.3.0 entregou a leitura de produto e **em seguida se desautorizou**, dizendo que status "é tipicamente papel do Scrum Master" e oferecendo um `/sm status` que a v3.3 havia removido. Instalação e contexto do projeto foram descartados como causa; era a palavra `status` **crua** na lista "Não faz" do PO, quatro linhas abaixo da que lhe dá "prazo, plano de entrega e status". A lista curta venceu a tabela, com o prior de Scrum empurrando junto.

### Quem passa a ser cobrado de forma diferente

| Papel | O que muda para ele |
|---|---|
| **SM** | Passo de verificação novo na reavaliação do `/review`: cruzar "Não faz" × modos declarados, papel a papel, **por leitura** — `grep` não distingue uso qualificado de uso cru |
| **PO · QA · dev** | Nenhuma conduta muda **exceto deixar de recusar o próprio modo**: o PO responde `/po status` sem se desautorizar, o QA mantém a frente 2, o dev entrega relatório e GAP |
| **Arquiteto · stakeholder** | Herdam o roteamento do §7 do dev (abaixo), cada um no seu arquivo |

### Roteamentos abertos

`Documentação não é minha/sua` continua cru no **Contrato §7** do dev — `roles/developer/README.md:28` (dono: **Arquiteto**) e `agents/developer.md:32` (dono: **stakeholder**). Está **fora** da superfície que §1b verifica e a frase seguinte preserva a exceção (*"Minha entrega é código, testes e o relatório"*), mas ficou em forma inconsistente com a linha 15, agora qualificada. É conteúdo do papel, não coerência de referência: **o SM roteia, não reescreve**.

### Conflitos com o processo vigente

**A régua poderia virar R22** em `working-rules.md` — R1–R21 governam como o time trabalha **num projeto**, e esta governa como os normativos do plugin são redigidos. **Escalado e decidido pelo stakeholder:** fica em `artifact-ownership.md`; regra que não se verifica numa Task não entra na lista percorrida a cada Task fechada. Precedente de forma: §1a, que R17 já nomeia como o lugar da "nota de racional no próprio documento normativo que ela governa".

### Como saberemos que funcionou

Zero ocorrências, nas próximas três versões, de papel recusando modo próprio ou oferecendo comando extinto. Verificável já no `/review` seguinte: o cruzamento "Não faz" × modos fecha **limpo nos seis papéis** — na abertura eram 3 sujos (PO, QA, dev), no fecho são 6 limpos na superfície verificada, com 2 resíduos roteados fora dela. O teste real é o próximo `/po status` em campo: entrega a leitura e **para**.

### Evidência (R19)

| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento | `Compare-Object` bloco `## v3.1` × `git show HEAD:` | 55 linhas, **0 diferenças**; arquivo 1244 → 1301; índice ganhou `v3.1` | ✅ |
| Extração / criação | `git show HEAD:…/artifact-ownership.md` × disco | **112 → 145 linhas**; §1b em 57–87; conflito novo em §3 | ✅ ¹ |
| Checagem semântica | leitura dos 4 homônimos de §1b na origem | os 4 conferem: `status` · `especificação` · `protótipo` · `documentação` | ✅ |
| Forma a copiar | leitura da linha "Não faz" de `roles/scrum-master/README.md` | *"…nem status **ao stakeholder** — é do PO (§6a)"*: qualificador + dono | ✅ |
| Teto de leitura | `^## v` no changelog quente | 3 entradas — v3.4, v3.3, v3.2 | ✅ |
| Curadoria das 5 correções | leitura contra os 3 passos de §1b (**não `grep`**) | 5/5 qualificador + dono; 3/5 preservam o próprio na mesma linha; 1 defeito de **verbo** → virou régua em §1b | ✅ |
| Resíduo do defeito | leitura de `Documentação não é (minha\|sua)` | 2 cruas: `roles/developer/README.md:28`, `agents/developer.md:32` — fora da superfície de §1b | ✅ roteado |
| Obsolescência §5c | `consult` em `workflow.md` | 2 na seção: `:245` declara a remoção, `:252` cita a origem histórica. Nenhuma instrui no presente | ✅ |
| Substituição do número | `38 KB` em `process/*.md` | 1, nesta entrada, citando o número errado como defeito. Zero no normativo | ✅ |
| Remedição do custo | `.Length` de `agents/*` + `commands/*` | sm 15,1 · po 13,0 · ux 10,7 · arc 9,7 · qa 9,8 · dev 6,9 KB — `/sm` e `/po` errados | ✅ |
| Guia sem dono | `team-version` na matriz + `Test-Path` | linha 41, com `team-init`/`team-update` que **já estavam**; arquivo existe | ✅ |
| Links | `](*.md)` nos 5 arquivos tocados | 2 achados, ambos **falsos positivos** (notação em crase). Reais: **0** | ✅ |
| **R17 — teto da entrada** | contagem do bloco `## v3.4` | **13,7 KB na 1ª medição — acima da barreira de 10 KB.** Excedente movido (curadoria detalhada → evidência; análise da régua → §1b); remedido | ✅ ² |

¹ Desvio: escrevi "113 → 148" antes de contar; o real era 112 → 145. Contagem estimada não é evidência.
² A própria R17 reprovou esta entrada, duas vezes. O corte seguiu o critério dela: sai o raciocínio de uma vez, fica o registro permanente, e a análise que precisava sobreviver foi para §1b — o normativo que ela governa.

### Pendente do stakeholder

- **`agents/developer.md:32`** — o último `Documentação não é sua` cru, agora fora de forma com a ficha corrigida. Roteado acima.
- **`/team version`** (Task 1 de `note.md`) — reenquadrado por ele como **modo meta**, ao lado de `init` e `update`, e por isso sem colisão com a linha 10 de `commands/team.md`, que proíbe conversa. `commands/team.md` e `team-version.md` foram aplicados por ele; o que coube a mim foi **registrar o dono na matriz**, feito.
- **Reiniciar a sessão** — `agents/product-owner.md` e `agents/quality-assurance.md` mudaram, e comportamento de agente só entra em vigor depois.
- **Entrega:** esta versão de processo ainda não chegou a instalação nenhuma. `git commit` + `push` + `claude plugin marketplace update team` + `claude plugin update team@team` (R18). O sintoma de campo que abriu a v3.4 **continua vivo na instalação do cliente** até esse passo.

---

## v3.3 — O canal do stakeholder é o PO; o broadcast acaba; prazo, plano e status mudam de dono — 08/09/2026

**Instrução:** *(stakeholder, direta)* "podemos remover o comando `/team <mensagem>` pois eu como stakeholder devo me relacionar com o PO prioritariamente pois ele controla as minhas demandas, mas posso levar questões ao Arquiteto ou UX diretamente. O SM como mantenedor do processo tem como responsabilidade o PDCA do processo… Um acerto é o prazo, ele também é definido pelo PO e não o SM, o PO recebe as estimativas das tarefas do time mas como o representante do Produto ele detém o plano de entrega. O SM é processo, organização e eficiência. No caso do `/team agreement` podemos direcionar o comando ao PO que deverá orquestrar os envolvidos." Mais três decisões por questionário: **árbitro pelo tipo do achado** para o degrau 2 do QA · **SM mantém os rituais**, e prazo/status/planejamento vão ao PO · o acordo vira **`/sm agreement`**, não broadcast.

**Classificação:** escopo de papel (governança: quem fala com quem, e quem detém prazo, plano e status) + comportamento de agente (dois modos removidos, dois criados) + fluxo (§6 escalação, §6a e §6b novas, §5e Planning) + propriedade de artefato (plano de entrega e status executivo ganham dono) + formato de documento (modelo de status muda de papel e de unidade).

**Uma proposta foi aceita com correção.** O stakeholder propôs que o **PO orquestrasse o acordo**. Isso foi apontado como conflito e a proposta virou **`/sm agreement`**: o achado que atravessa papéis é, com frequência, *"o requisito está errado ou a implementação está?"* — e nessa pergunta **o PO é parte**. Fazê-lo conduzir o julgamento do próprio artefato contraria o princípio que já sustenta a frente 2 do QA (§4a: *um autor não audita a própria omissão*) e a regra de que o dev não revisa os próprios normativos. **Quem facilita é o SM, porque não é dono de requisito, desenho nem evidência.** O stakeholder acatou.

### O que mudou

| Documento | Onde | O quê |
|---|---|---|
| `commands/team.md` | modos | **`consult` removido** — não há mais broadcast. Sem termo reconhecido, `/team` **roteia sem disparar agente**: demanda ao PO, técnica ao Arquiteto, tela ao UX, questão que atravessa a `/sm agreement`, ideia sem cobertura a `brainstorm`. **`agreement` removido** daqui |
| `commands/sm.md` · `agents/scrum-master.md` · `roles/scrum-master/README.md` | modos, mandato | **`agreement` criado** — facilitação, não broadcast: o SM identifica **quais papéis a questão toca** (2–3, nunca os seis), consolida uma recomendação e registra a divergência. **`status` removido** |
| `commands/po.md` · `agents/product-owner.md` · `roles/product-owner/README.md` | modos, mandato | **`status` criado.** O PO passa a ser declarado **o canal do stakeholder** e dono de **prazo, plano de entrega e status** |
| `templates/status.md` | `roles/scrum-master/` → **`roles/product-owner/`** | Muda de dono **e de unidade**: fala em **Histórias**, não em Tasks. "Entregue" é História **aceita na Review** (R21) — não Task fechada nem soma delas. Lê o Sprint Backlog do SM, não o edita |
| `templates/product-backlog.md` | **seção nova** | **Plano de entrega** — que Histórias saem em que sprint, com soma estimada, capacidade do SM e compromisso externo. Seção do backlog, **não documento novo**, para não haver duas verdades sobre prazo |
| `process/workflow.md` | **§6a nova** | *O canal do stakeholder é o PO.* Declara o que mudou de dono e por quê: **quem ordena o backlog por valor e é dono das Histórias é quem pode dizer quando o valor chega**. Ao SM fica a pergunta vizinha — **quanto cabe** |
| | **§6b nova** | *Achado que atravessa papéis — o QA roteia pelo objeto.* Tabela de objeto → dono, a regra de que **quem recebe e não é dono devolve**, e o porquê de não haver orquestrador |
| | §6 escalação | "dúvida de prioridade → SM" **vira** "prioridade, prazo, plano → PO" e "capacidade, fila, bloqueio → SM" |
| | §5e Planning | **O SM facilita, o PO decide o conteúdo**: passa a 7 passos — o PO seleciona (2) e o PO corta no limite (6); o SM confere a DoR e **apresenta a conta** da capacidade (5). *"O SM não veta escopo por valor e o PO não altera a conta de capacidade"* |
| | §5, §5c | Daily passa a `/po status`; "Consulta ao time" e "Acordo" viram uma linha só, `/sm agreement`; a tabela de custo por comando perde os dois broadcasts |
| `process/artifact-ownership.md` | matriz, §3 | **Plano de entrega** e **status executivo** entram com dono PO; o Sprint Backlog ganha a fronteira explícita (*quanto cabe, não quando sai*); **4 conflitos novos**, entre eles "stakeholder quer saber prazo → é do PO" e "SM quer tirar História por baixo valor → valor é do PO" |
| `roles/quality-assurance/README.md` | escada de falha | Degrau 2 **vira dois**: `2 · Outro dono` (o QA classifica pelo objeto e entrega) e `2b · Não consigo classificar` (raro — vai a `/sm agreement`) |
| raiz e `.team-project/` | `README.md`, `how-to.md`, `project-context.md`, `replicate-in-new-project.md` | Superfície de comandos, seção "com quem o stakeholder fala", escada de falha e o bloco fixo §8 |

**Modo de falha que evita:** duas cabeças respondendo *quando o valor chega*. O SM detinha "prazos" enquanto o PO ordenava o backlog por valor e era dono das Histórias — e o stakeholder tinha seis interlocutores para uma pergunta que tem um dono. Também mata a via mais cara do time: o broadcast que reunia seis papéis para uma pergunta que quase sempre tinha um só.

**Quem passa a ser cobrado de forma diferente:** o **PO** (ganha prazo, plano de entrega e status, e passa a ser o canal); o **SM** (perde prazo e status, ganha a facilitação de acordo e a ênfase em rituais); o **QA** (roteia pelo objeto em vez de convocar o time); o **stakeholder** (fala com o PO, e com Arquiteto/UX quando quiser).

**Indicador de sucesso:** nenhum pedido de prazo ou status respondido pelo SM; nenhum acordo facilitado que tenha chamado papel que a questão não tocava; nenhuma História no Sprint Backlog escolhida por outro que não o PO.

### Evidência (R19)

| Classe | Comando | Resultado |
|---|---|---|
| Arquivamento | `Compare-Object` do bloco `## v3.0` movido × `git show HEAD` | **67 × 67 linhas, diff = 0.** Índice de arquivadas ganhou a linha `v3.0` |
| Renomeação | `git mv roles/scrum-master/templates/status.md → roles/product-owner/templates/status.md` | rename detectado pelo git; conteúdo reescrito para a unidade História |
| Substituição de padrão | `/team <mensagem>` · `/team <questão>` · `/team agreement` · `/sm status` · `prazo é do SM` | **0 ocorrências** de cada, fora dos changelogs |
| **Checagem semântica** | leitura de cada tabela de comando e de cada escada de falha | a tabela do `/team` em `how-to.md` usava `<ID>` e **não casou** com a substituição automática — pego na leitura, corrigido à mão. Idem a linha de estrutura `scrum-master/ processo, quadro, status` no `README.md` |
| Ponteiros | varredura de todo `](….md)` relativo | **0 quebrados** *(1 falso positivo conhecido: link dentro do bloco gerado de `project-context.md`)* |
| Encoding | decodificação UTF-8 estrita de todo `*.md` | **0 arquivos inválidos** |

### Pendente do stakeholder

- **Fecho da entrega:** passa a **`v3.3.0`** — carrega quatro entradas de processo (v3.0, v3.1, v3.2, v3.3).
- **Reiniciar a sessão** — `agents/` e `commands/` mudaram.
- ~~**`impact-analysis.md` continua no SM**~~ — **resolvida no addendum abaixo.**

### Addendum — 08/09/2026 · a análise de impacto migra ao PO

*(Anexado, não reescrito — R17. Resolve a pendência que esta mesma entrada declarou; não corrige nada acima.)*

**Instrução:** *(stakeholder, direta)* "sim, migra também."

**O que mudou:** `templates/impact-analysis.md` sai de `roles/scrum-master/` e vai para `roles/product-owner/` (`git mv`); **`/sm impact` vira `/po impact <mudança>`**. O objeto da análise é o **plano de entrega** — manter a análise no SM deixaria o dono do plano sem o instrumento que o altera.

**A fronteira que não migrou.** O template passa a declarar **três insumos com dono explícito**, e o PO **consolida sem inventar nenhum**: quadro, capacidade e "o que sai para caber" vêm do **SM**; retrabalho, contrato e migration vêm do **Arquiteto**, porque **o PO não decide "como"**; risco e recomendação são dele. Regras novas: *"não invente insumo técnico — estimar retrabalho sem o Arquiteto é opinião com aparência de número"* e *"não recalcule capacidade — a conta é do SM"*.

**Por que isto não contradiz o `/sm agreement` desta mesma entrada.** Lá o SM facilita porque há **disputa** e o PO seria **parte** (*"o requisito está errado ou a implementação está?"*). Aqui **não há disputa**: é a análise de uma mudança a um plano que é do PO. **Reunir insumo para informar a própria decisão não é arbitrar** — arbitrar é decidir entre duas partes, e o PO não está julgando ninguém. A distinção está escrita nos dois documentos, para que a próxima leitura não os veja como contraditórios.

**R13 se divide, e continua coerente:** **nomear o instrumento é do SM** — método é o domínio dele, e ele **sinaliza o gatilho** de controle integrado de mudanças; **conduzir a mudança de baseline é do PO**, porque a baseline vive no plano de entrega. Refletido em `skills.md` §9, `working-rules.md` R13, `commands/{sm,po}.md` e nos dois roteiros.

**Evidência (R19):** `git mv` detectado como rename; **`grep '/sm impact'` fora dos changelogs = 0**; a **leitura no contexto** pegou três ocorrências que a substituição de padrão não casaria — o título da seção no roteiro do SM, a linha da tabela de documentos dele e o texto de `skills.md` §9, todos reescritos à mão para a divisão insumo/instrumento. **Sem bump de versão:** a entrega segue `v3.3.0`, porque isto completa uma decisão já registrada, não abre uma nova.

---

## v3.2 — A métrica de eficiência para de medir história fria; o `/review` sai do caminho quente — 08/09/2026

**Instrução:** *(stakeholder, direta)* "faça uma revisão de processo geral e otimização sempre com o objetivo de otimizar o gasto com tokens e garantia de qualidade do processo e do produto desenvolvido pelo time."

**Classificação:** formato de documento (extração de conteúdo frio do caminho quente) + regra (a métrica de §5c e os indicadores de retrospectiva mudam de definição). Nenhum fluxo, cerimônia, portão ou propriedade de artefato alterado — **a garantia de qualidade não foi tocada**, e a auditoria abaixo confirma que continua íntegra.

### Medição — a fase Check do PDCA (§5c)

| Papel | Carga fixa antes | Carga fixa depois | Δ |
|---|---|---|---|
| scrum-master | 13,5 KB | 12,7 KB | −6% |
| product-owner | 10,4 KB | 10,0 KB | −4% |
| architect | 10,9 KB | 9,8 KB | −10% |
| user-experience | 11,2 KB | 10,7 KB | −4% |
| developer | 7,4 KB | 6,9 KB | −7% |
| quality-assurance | 10,2 KB | 9,6 KB | −6% |
| **Total** | **63,6 KB** | **59,7 KB** | **−6%** |

Custo de um broadcast `/team <mensagem>`: **69 KB** (os seis fixos + `commands/team.md`), antes de qualquer leitura de `.team-project/`. É a operação mais cara do time por uma ordem de grandeza.

### O que mudou

| Documento | Onde | O quê |
|---|---|---|
| `agents/{scrum-master,product-owner,architect,user-experience,quality-assurance}.md` | seção final | A seção "Evolução dos seus documentos" **era duplicação literal** de `review-contract.md` §"Alcance por papel" — inclusive os "cuidados do Arquiteto sobre `standards/`", quase palavra por palavra. Reduzida a **um parágrafo** que aponta para o contrato e preserva a única regra que precisa ser lida antes dele: *escreva na RAIZ, nunca em `${CLAUDE_PLUGIN_ROOT}`*. **−1,9 KB de caminho quente, zero informação perdida** |
| `commands/{po,arc,qa,ux,dev,sm}.md` | seção final | O parágrafo "Evolução dos documentos do X — não é aqui" repetia o que o `review-contract.md` já diz. Comprimido a **uma linha de roteamento** (`/X review …` → `/review …`), que é a única parte usada em tempo de invocação. As instruções operacionais ("ao receber o veredito/relatório…") foram **preservadas na íntegra** |
| `process/workflow.md` | §5c, "Métrica por papel" | **Passa a ser dois números, nunca somados:** *carga fixa* (`agents/` + `commands/`, paga em toda invocação) e *conjunto sob demanda* (`roles/<papel>/`, **sem os changelogs**). Seção nova ordenando onde o corte rende mais, e o custo do broadcast declarado |
| `process/working-rules.md` | indicadores | A linha única de footprint vira **duas**, alinhadas à métrica nova |
| `templates/retrospective.md` | métricas | Idem: carga fixa e conjunto separados; o teto de entrada de changelog (R17) vira linha própria |
| `review-contract.md` | `/review metrics` | O giro **Act** passa a exigir os dois números separados, e a preferir a remoção na carga fixa |

**O defeito que a métrica tinha.** `roles/scrum-master/` mede **320,9 KB**, dos quais **159,4 KB (50%) são o changelog arquivado** — frio por construção (só lido em `/review history`) e **monotonicamente crescente por decisão do próprio processo**, já que R17 manda arquivar em vez de apagar. Contra ~30 KB dos outros papéis, o SM aparecia dez vezes mais pesado por causa de história que ninguém carrega. O giro **Act** apontaria sempre para o SM e nunca para o desperdício real, que estava nos 63,6 KB de carga fixa. **Métrica errada não deixa de corrigir — dirige o corte para o lugar errado**, e teria custado ao time um giro inteiro de PDCA cortando o documento errado.

**Modo de falha que evita:** o ciclo de eficiência otimizar o que não custa e ignorar o que custa. É o análogo, para o processo, do que R7 evita no produto: decidir sem medir o que importa.

**Quem passa a ser cobrado de forma diferente:** o **SM** (reporta dois números na retrospectiva, não um) e **todo papel** no `/review metrics`.

**Indicador de sucesso:** a carga fixa total não volta a subir sem regra ou cerimônia nova que a justifique; o próximo `/review metrics` propõe remoção na carga fixa, não no conjunto sob demanda.

### Auditoria de qualidade — o que foi verificado e está íntegro

| Verificação | Resultado |
|---|---|
| Toda regra tem forma de verificação ("SM verifica") | **21/21** |
| Contagem declarada × real de regras | 21 × 21, e 21 linhas no resumo |
| Modelo órfão (template que ninguém referencia) | **0** |
| Links `.md` quebrados | **0** *(1 falso positivo: link dentro do bloco markdown gerado de `project-context.md`)* |
| Portões, gates, DoR/DoD, escada de falha, seis frentes do QA | **inalterados** — nenhum controle de qualidade foi removido nesta entrada |

### Evidência (R19)

| Classe | Comando | Resultado |
|---|---|---|
| Arquivamento | `Compare-Object` do bloco `## v2.11` movido × `git show HEAD` | **53 × 53 linhas, diff = 0.** Índice de arquivadas ganhou a linha `v2.11` |
| Extração | tamanho de `agents/` + `commands/` antes e depois | 63,6 KB → 59,7 KB (−6%); por papel, na tabela acima |
| **Integridade da extração** | `grep` de "Alcance por papel" e dos 5 papéis em `review-contract.md`; `grep` do roteamento `/X review` nos 6 comandos | contrato cobre **5/5** papéis e os cuidados de `standards/`; roteamento preservado em **6/6** comandos |
| **Encoding** | contagem de mojibake (`Ã`, `â€`, `Â`) em `agents/` e `commands/` | **0.** Uma primeira tentativa da extração usou `Get-Content` (ANSI no PS 5.1) com `WriteAllLines` (UTF-8) e **corrompeu 5 arquivos por dupla codificação** — detectado porque os *bytes subiram enquanto as linhas caíam*; revertido com `git checkout` e refeito com `ReadAllText`/`WriteAllText` |
| Auditoria | varredura de regras sem verificação, modelos órfãos, contagens e links | tabela acima |

### Pendente do stakeholder

- **Fecho da entrega:** a entrega passa a **`v3.2.0`** — carrega três entradas de processo (v3.0, v3.1, v3.2).
- **Reiniciar a sessão** — `agents/*` e `commands/*` mudaram.
- **Não aplicado, proposto:** o bloco fixo §8 do `.team-project/README.md` custa **2,6 KB lidos por todo papel em toda invocação**. Cortá-lo exige decidir o que o agente precisa saber de cor sobre a superfície de comandos — é a maior economia restante, e é sua a caneta sobre esse bloco.

### Addendum — 08/09/2026 · correção do custo de broadcast

*(Anexado, não reescrito — R17. A entrada acima fica como foi registrada.)*

O número **"69 KB por broadcast"** registrado acima **está errado**. Ele somava os seis arquivos de `commands/` à carga do broadcast, e eles **não são carregados ali**: `commands/<x>.md` entra no **contexto principal** quando o stakeholder digita `/x`; `agents/<papel>.md` entra no contexto do **subagente**. Um broadcast carrega `commands/team.md` **uma vez** mais um `agents/<papel>.md` por subagente — nunca os seis arquivos de comando.

**Valores corretos:** `/team <mensagem>` = **47,9 KB** · `/team agreement` = 55,1 KB · `/team brainstorm` = 36,6 KB · `/team cycle` = 27,6 KB. A ordem de grandeza e a conclusão não mudam — o broadcast continua sendo a operação mais cara —, mas o número estava 44% acima do real.

**O que a correção acrescentou ao normativo:** `workflow.md` §5c passou a declarar **onde cada arquivo é carregado** (principal × subagente), a tabela de custo por comando, e as **três coisas que a carga fixa não mostra** e costumam dominar o custo real — o **modelo** de cada agente (`/arc` e `/ux` em Opus, `/dev` em Haiku: `/arc` carrega menos que `/sm` e custa mais), a **leitura em tempo de execução** (que costuma superar a carga fixa e é multiplicada pelo número de subagentes) e o **retorno das respostas** ao contexto principal na consolidação.

**Como foi detectado:** o stakeholder perguntou quais são os comandos mais caros do time; a conta refeita papel a papel não fechou com o registrado. **Modo de falha que isto expõe:** medir sem declarar *onde* cada arquivo é carregado produz número plausível e errado — e a v3.2 é exatamente uma entrada sobre não confiar em métrica mal definida.

---

## v3.1 — Protótipo funcional em HTML vira entregável e pré-condição do portão ①; o Sprint Backlog ganha o próprio nome — 08/09/2026

**Instrução:** *(stakeholder, direta)* "nos documentos do team-project está faltando o SprintBacklog; a elaboração do protótipo funcional em html também é entregável e requisito antes de aprovar a sdd funcional."

**Classificação:** entregável novo (protótipo funcional) + regra (R15 ganha a pré-condição do ①) + fluxo (§5b, §5, §8) + propriedade de artefato (o protótipo deixa de ser "exploração" e vira entregável do UX) + formato de documento (modelo novo, renomeação do quadro) + escopo de papel (o UX passa a ter entregável que **bloqueia um portão**).

**Complementa a [`v3.0`](#), não a corrige.** A v3.0 fica como está (R17: entrada nunca é reescrita); o que ela descreveu como "portão ① — o stakeholder aprova o SDD funcional" passa a exigir, a partir daqui, **protótipo navegado**.

### O que mudou

| Documento | Onde | O quê |
|---|---|---|
| **`deliverables/prototype/README.md` novo** | — | O **protótipo funcional** como entregável: por que vem antes do ①, a tabela que o distingue do protótipo de tela do ③, as 7 exigências, o que ele **não** é, os critérios verificados no portão e como ele vence quando a fatia fecha |
| **`roles/user-experience/templates/functional-prototype.md` novo** | — | Estrutura de arquivos (`index.html` + `flows/` + `assets/`, sem build) e a **ficha** com a tabela fluxo × caminho completo, os requisitos representados, o "fora", as premissas e o **registro datado da navegação do stakeholder** |
| `process/working-rules.md` | **R15** | Título e corpo ganham "o ① com protótipo navegado". O modo de falha evitado passa de três para quatro: *o stakeholder aprovar por escrito um produto que só vai **ver** depois de construído* — o mais caro dos quatro, porque o retrabalho já é código. "SM verifica" ganha a exigência do registro de navegação |
| | indicadores | Linha nova: portão ① sem protótipo, sem registro datado de navegação, ou com fluxo principal de `02-flows` sem caminho no protótipo → **o ① foi aprovado por leitura** |
| `process/workflow.md` | §2, §5, §5b, §8 | O diagrama da cadeia mostra o protótipo antes do ①; cerimônia nova na tabela de §5; a transição do brainstorm ganha a linha do protótipo e o ① passa a ler "o stakeholder **NAVEGA** o protótipo e aprova"; §8 ganha **duas** linhas de gate (o protótipo existe · o ① com protótipo navegado); "como o SM verifica" do §5b exige o registro |
| `process/artifact-ownership.md` | matriz, §2 | A linha "Protótipos \| UX \| Exploração, não código de produção" **vira duas**: o **protótipo funcional** (entregável, pré-condição do ①) e os **protótipos de tela e explorações** (portão ③, que **não substituem** o primeiro). O fluxo de §2 mostra o UX no ramo do ① |
| `roles/user-experience/` | README, `/ux prototype` | O modo se desdobra: **`/ux prototype` sem argumento** é o protótipo funcional (7 passos, incluindo conduzir a navegação e registrar); **`/ux prototype <tela>`** continua sendo exploração de tela. Tabela de documentos ganha o entregável |
| `agents/user-experience.md` · `commands/ux.md` | descrição, responsabilidades, modos | O protótipo funcional vira a **responsabilidade 1** do papel; `argument-hint` e a descrição do agente passam a nomeá-lo *(propriedade do stakeholder — aplicado por instrução direta dele)* |
| `deliverables/README.md` | conjuntos, ordem, propriedade | Conjunto novo na tabela; o ① passa a ler "NAVEGA o protótipo e aprova"; linha nova em "por que o portão ① existe"; o protótipo entra na matriz de propriedade (dono UX, revisa stakeholder) |
| **Sprint Backlog** | `templates/work-board.md` → **`sprint-backlog.md`** | O achado do stakeholder: a v3.0 renomeou o **título** do quadro para "Sprint Backlog" e deixou o **arquivo** como `work-board.md`, de modo que em `.team-project/scrum-master/` o artefato central do sprint continuava com o nome antigo. `git mv` + 9 arquivos reapontados, incluindo o manifesto e o passo 7 do `team-update.md` |
| `.team-project/` | estrutura | `user-experience/` ganha `prototype/`; `scrum-master/` passa a listar `sprint-backlog.md`. Refletido em `team-init.md`, `project-context.md`, no manifesto `deliverables/team-project/` e no `README.md` da raiz |

**Modo de falha que evita:** o stakeholder aprovar `00`/`01`/`02` **lendo** e descobrir a divergência só quando o produto existe. A divergência entre o que ele imaginou e o que o time entendeu aparece sempre na primeira vez que ele atravessa o fluxo; a única variável é quanto já foi construído até lá. O protótipo antecipa esse momento para o ponto em que o descarte custa HTML, não arquitetura e código.

**Quem passa a ser cobrado de forma diferente:** o **UX** (ganha um entregável que **bloqueia** um portão, e a obrigação de conduzir a navegação, não de apresentar); o **stakeholder** (não aprova o SDD funcional sem navegar); o **Arquiteto** (não começa o SDD técnico sem o registro de navegação); o **SM** (passa a verificar o registro datado como parte de R15).

**Indicador de sucesso:** todo portão ① com registro datado de navegação e com 100% dos fluxos principais de `02-flows-and-roles` cobertos; nenhuma ocorrência de "aprovado sem navegar" nas retrospectivas.

### Conflitos resolvidos

| Conflito | Com que regra | Resolução |
|---|---|---|
| `artifact-ownership.md` dizia "Protótipos — exploração, **não** entregável" | a instrução do stakeholder diz que é entregável | A linha virou **duas**: o funcional é entregável; o de tela segue exploração. Nenhuma das duas verdades foi apagada |
| O detalhamento da História (③) já exigia protótipo | R20 · DoR da História | São **dois protótipos com escopos diferentes** — produto × tela —, e a tabela de `deliverables/prototype/README.md` declara a distinção para que um não seja usado como desculpa para não fazer o outro |
| "Protótipo é descartável" × "protótipo é entregável" | — | Convivem: é entregável **e** descartável. A ficha marca **vencido** quando a fatia fecha, e a verdade passa a ser o produto |

### Evidência (R19)

| Classe | Comando | Resultado |
|---|---|---|
| Arquivamento | `Compare-Object` do bloco `## v2.10` movido × `git show HEAD:…/process-changelog.md` | **62 × 63 linhas, diferença = 1 linha em branco final**; conteúdo idêntico. Índice de arquivadas ganhou a linha `v2.10` |
| Substituição de padrão | `work-board.md` → `sprint-backlog.md` (+ `git mv` do modelo) | 9 arquivos alterados; **`grep 'work-board'` fora dos changelogs = 0** |
| **Checagem semântica** | leitura das linhas de estrutura do `.team-project/` e das tabelas de comando em cada arquivo | `README.md` da raiz tinha a árvore de `roles/` com `work-board`, fora do padrão de caminho — pego na leitura, não pelo `grep` de caminho |
| Extração / criação | `deliverables/prototype/README.md`, `templates/functional-prototype.md` | 2 novos, referenciados de `deliverables/README.md`, da matriz de propriedade, do README e do agent do UX |
| Ponteiros | varredura de todo `](…​.md)` relativo contra o disco | **1 link quebrado real encontrado e corrigido**: o manifesto `deliverables/team-project/README.md` apontava `sdd/README.md` e `implementation/README.md` como se estivesse em `deliverables/` — corrigidos para `../sdd/` e `../implementation/`. Restante: 0 |
| Manifesto | `claude plugin validate . --strict` | passou |

### Pendente do stakeholder

- **Fecho da entrega:** a entrega passa de `v3.0.0` para **`v3.1.0`** — carrega **duas** entradas de processo (v3.0 e v3.1), como a v2.9.0 carregou três. Bump e entrada única no `CHANGELOG.md` (R18), na branch `feat/v3.0.0`.
- **Reiniciar a sessão** — `agents/user-experience.md` e `commands/ux.md` mudaram.
- **Nome da branch:** continua `feat/v3.0.0` embora a entrega saia como `v3.1.0`. Renomear ou aceitar a divergência é decisão sua; a entrada do `CHANGELOG.md` nomeia a branch real.

---

## v3.0 — Redesenho do modelo de trabalho: História e Task, sprint como caixa de tempo, aceite na Sprint Review — 08/09/2026

**Instrução:** *(stakeholder, via questionário)* o bloco "Revisão do Processo" de `note.md` (15 linhas descrevendo uma cadeia Scrum completa) mais as respostas a seis decisões: sprint como caixa de tempo · SDD funcional/técnico como **portão**, não documento · hierarquia História → Task, com o plano dentro da Task · **aceite só na Sprint Review** · estimativa da Task pelo time na Planning · comandos novos `/po story`, `/sm sprint`, `/sm review`.

**Classificação:** fluxo (§2, §2a, §3, §4, §5, §5e nova) + regra (R1–R2, R4–R8, R11–R17 reescritas; **R20 e R21 novas**) + propriedade de artefato (História, Task, Sprint Backlog, registro de sprint) + formato de documento (modelos de História, Sprint Review, quadro, backlog, aceite, retrospectiva, plano) + comportamento de agente (6 agents, 8 commands) + escopo de papel (PO ganha a História; SM ganha a cadência; QA deixa de ser "o último passo antes do PO").

### O que mudou

| Documento | Onde | O quê |
|---|---|---|
| `process/workflow.md` | §1, §2, §2a | Duas unidades declaradas: **História** (valor, PO, só funcional) e **Task** (trabalho, SM + Arquiteto). Cadeia SDD → História → Sprint → Task com **quatro portões**. Ciclo da Task em 11 etapas |
| | §3, §4 | DoR e DoD **desdobradas em duas**: da História (§3a, §4a-ii) e da Task (§3b, §4a-i). "Aceite do PO" sai da DoD da Task |
| | §5, **§5e nova** | Planning Meeting, Sprint Review e Sprint Retrospective entram nas cerimônias; §5e descreve o sprint como caixa de tempo — Planning em 6 passos com estimativa e **capacidade observada**, escopo congelado, Review, retrospectiva, e como o SM verifica |
| | §5b, §8 | Transição para o SDD ganha os portões ① (funcional) e ② (técnico); a tabela de gates ganha os quatro |
| | §5d | `/team update` passa a **reconciliar o `.team-project/`** (item 29 de `note.md`) |
| `process/working-rules.md` | R1–R17 | Reescritas sobre Task/História/sprint. R14 passa a bloquear a **primeira Planning**; R15 ganha os dois portões do SDD |
| | **R20 nova** | *História é a unidade de valor; Task é a unidade de trabalho.* Toda Task pertence a uma História; detalhamento é **só funcional**; trabalho técnico precisa de História que declare o valor |
| | **R21 nova** | *Aceite funcional é por História, na Sprint Review.* Fechar Task é técnico. **História rejeitada devolve todas as Tasks, inclusive as aprovadas pelo QA** — preço aceito conscientemente |
| | indicadores | Passam a rodar por sprint; linhas novas de R20, R21 e estimado × entregue. **19 → 21 regras** |
| `process/artifact-ownership.md` | matriz, §2, §3, §4 | História (PO), Task (SM + Arquiteto), registro de sprint; Product Backlog = conjunto das Histórias; fluxo com os quatro portões; 5 conflitos novos; IDs `H-nnn`/`T-nnn` |
| `roles/product-owner/` | **`templates/user-story.md` novo** | A História em dois estados (esboço · detalhada), com o portão ③ |
| | `product-backlog.md`, `acceptance.md`, README | Backlog vira o conjunto das Histórias, com estados; aceite muda de alvo (História) e de lugar (Review); modo `/po story` |
| `roles/scrum-master/` | **`templates/sprint-review.md` novo** | Registro da Review: o SM conduz e registra, o PO aceita |
| | `work-board.md`, `retrospective.md`, `status-entry.md`, README | Quadro vira Sprint Backlog com cabeçalho de sprint e Tasks sob a História; retro roda por sprint, depois da Review; status-entry registra fechamento técnico; modos `sprint plan`, `sprint close`, `review` |
| `roles/architect/` | `execution-plan.md` → **`implementation-plan.md`** | Renomeado e reposicionado: **é o conteúdo técnico da Task**, não um artefato irmão. É o primeiro e único lugar onde entra decisão técnica |
| `deliverables/` | `README.md`, `sdd/README.md` | Os dois portões do SDD documentados, com o porquê de cada um. O conjunto continua **um só, com versão única** |
| | **`team-project/README.md` novo** | Manifesto do `.team-project/` (itens 27–28 de `note.md`): o que o `init` cria, de onde cada arquivo nasce e **a classe de reconciliação** de cada um. É índice, não cópia |
| `team-update.md` | **passo 7 novo** | Reconciliação do `.team-project/` em três classes, **sem apagar conteúdo do projeto sem aprovação**. 7 → 8 passos |
| `team-init.md` | passos 2, 3, 5 | Aponta o manifesto; coleta **duração do sprint** e **unidade de estimativa** |
| raiz | `README.md`, `how-to.md` | Superfície de comandos com `<H-ID>` × `<T-ID>`; caminho padrão redesenhado com os portões; desambiguação `/sm review` × `/review` |
| `agents/*`, `commands/*` | 6 + 8 arquivos | Superfície, contagens e limites atualizados *(propriedade do stakeholder — aplicado por instrução direta dele, não por proposta do `/review`)* |

**Modo de falha que evita:** o time entregar Tasks tecnicamente corretas que, somadas, não entregam nada que o stakeholder reconheça como valor — e não haver momento formal em que isso apareça. Antes, "entregue" era a soma de aprovações técnicas por item; agora é o aceite de uma História, ante o stakeholder, contra critérios que ele mesmo aprovou.

**Quem passa a ser cobrado de forma diferente:** o **PO** (escreve e detalha Histórias, e só aceita na Review); o **SM** (conduz a cadência do sprint e **não aceita nada**); o **QA** (valida por Task e fornece evidência na Review, em vez de ser "o último passo antes do PO"); o **UX** (protótipo migra para o detalhamento da História, antes da Planning); o **stakeholder** (passa a ter quatro portões de aprovação).

**Indicador de sucesso:** nenhuma Task sem História de origem no Sprint Backlog; nenhuma História na Planning sem o portão ③ registrado; nenhum aceite fora da Review; desvio estimado × entregue abaixo de 25% a partir do terceiro sprint.

### Conflitos resolvidos

| Conflito | Com que regra | Resolução |
|---|---|---|
| "Sprint Backlog" era apelido do quadro do SM; `note.md` dava o artefato ao PO | dono único (`artifact-ownership.md`) | O Sprint Backlog **continua do SM**; o que é do PO é a História e o Product Backlog |
| "Task" e "Plano de Execução" seriam dois artefatos | referência cruzada em vez de repetição | O plano vira **conteúdo da Task**; um nome só, `Plano de Implementação` |
| SDD funcional/técnico como dois documentos | "versão única para o conjunto" (`sdd/README.md`) | Viraram **portões de aprovação**; a estrutura de 8 arquivos fica intacta |
| Sprint como 2º relógio ao lado de "a cada 3 itens" | gatilhos de §5, §5c | Todos os gatilhos passam a contar **sprints**; o relógio por item foi removido |
| `/sm review` colidia com o `/review` do processo | `commands/sm.md` dizia "não há mais `/sm review`" | Mantido o nome escolhido pelo stakeholder, com **tabela de desambiguação** em `commands/sm.md`, `roles/scrum-master/README.md`, `README.md`, `how-to.md` e no `project-context.md` |
| Item 27 pedia mover todos os modelos para `deliverables/` | `roles/<papel>/templates/` é do papel | `deliverables/team-project/` é **manifesto/índice**, não cópia — resolve o sintoma sem criar duas verdades |

### Evidência (R19)

| Classe | Comando | Resultado |
|---|---|---|
| Arquivamento | `Compare-Object` do bloco `## v2.9` movido × `git show HEAD:…/process-changelog.md` linhas 159–205 | **47 linhas × 47 linhas, diff = 0.** Relocado íntegro; índice de arquivadas ganhou a linha `v2.9` |
| Substituição de padrão | `Plano de Execução` → `Plano de Implementação` e `execution-plan.md` → `implementation-plan.md`, em todo `*.md` menos changelogs e `note.md` | 19 arquivos alterados; `grep` do padrão antigo = 0 |
| Substituição de padrão | `item` → `Task` com concordância de gênero, idiom `item a item` protegido | 56 arquivos alterados |
| **Checagem semântica** da substituição acima | varredura de concordância + **leitura de cada ocorrência no contexto** | **13 erros de concordância** corrigidos (`um Task aberta`, `a Task inteiro`, `Task concluído`…) e **4 falsos positivos** revertidos, onde `Item` era rótulo genérico de linha de tabela: `README.md` → "Arquivo / pasta"; `compliance-review.md` → "Verificação"; `cross-audit.md` → "Especificação"; `product-backlog.md` → "O que". O `grep` zerado teria mentido nos quatro |
| Substituição de padrão | `19 regras` → `21 regras`, `R13-R19` → `R13-R21`, `/sm plan` → `/sm sprint plan` | 6 arquivos; residual dos três padrões e de `sprint sprint` = 0 |
| Extração / criação | `deliverables/team-project/README.md`, `templates/user-story.md`, `templates/sprint-review.md` | 3 novos, referenciados de `deliverables/README.md`, dos READMEs dos papéis e da matriz |
| Renomeação | `git mv execution-plan.md → implementation-plan.md` | rename detectado pelo git (77%); nenhum ponteiro órfão |

### Pendente do stakeholder

- **Fecho da entrega:** bump para `3.0.0` e entrada `v3.0.0` no `CHANGELOG.md` (R18), na branch `feat/v3.0.0`.
- **Reiniciar a sessão** — `agents/` e `commands/` só entram em vigor no próximo carregamento.
- **Projetos instalados** precisam de `/team update`; o vocabulário mudou, então quadro e backlog existentes pedem leitura antes de aplicar.
- **`note.md`:** o bloco "Revisão do Processo" e os itens 27–29 saem da fila, consumidos aqui.


---

## v2.11 — Guias de raiz ganham dono; roteiro de instalação endurecido; R19 passa a exigir checagem semântica — 07/09/2026

**Instrução:** *(stakeholder)* "por corrigir" — sobre a triagem do relato de instalação em `note.md` e os achados da reavaliação.
**Classificação:** **propriedade de artefato** (guias de raiz sem dono na matriz) + formato de documento (roteiro de instalação; resíduo da v2.10) + regra (R19 ganha a checagem semântica).
**Registrada por:** SM (curador), acionado pelo `/review`. **Escopo:** fecha o buraco de titularidade que impedia o roteamento de 5 dos 6 sub-itens do relato, e aplica o relato.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/artifact-ownership.md` | §1 matriz | **Linha nova:** guias e rituais de raiz (`README.md`, `how-to.md`, `replicate-in-new-project.md`, `review-contract.md`, `team-init.md`, `team-update.md`) → dono **stakeholder**; o SM mantém a **coerência de referência cruzada** (contagem, ponteiro, nome de modo, índice) como curadoria. Eram os únicos arquivos do plugin sem dono declarado |
| `review-contract.md` · `commands/review.md` | §Limites · tabela de triagem | Os guias de raiz entram como classe própria: proposta ao stakeholder, com a exceção de curadoria do SM |
| `how-to.md` | §"Instalar em um projeto" | Reescrito em **5 passos numerados**, do relato de campo: URL `.git` completa obrigatória (nunca `owner/repo` — duas formas do mesmo marketplace não casam no resolvedor); bloco esperado do `.claude/settings.json`; passo de verificação `marketplace list` (project × user settings); **reinício como passo numerado e verificável** (`/plugin` enabled, `/help` com 8 comandos e 6 agentes); e a afirmação positiva de que o projeto-alvo **não precisa ser repo git**. Nova subseção **"Windows e múltiplos perfis"**: um `CLAUDE_CONFIG_DIR` por vez, caixa da letra do drive em `installed_plugins.json`, `git clone` "vermelho" no PS 5.1, exibição duplicada em `plugin list` — os três últimos **marcados como contorno de bug externo**, que envelhecem quando a ferramenta corrigir |
| `replicate-in-new-project.md` | passo 1 · checklist | Mesma forma de identificador em todos os registros; projeto-alvo não precisa ser repo git; checklist ganha a verificação de **escopo** (project × user) e o reinício verificável |
| `process/working-rules.md` · `review-contract.md` | R19 · passo 5 | **`grep` zerado não é substituição completa.** A classe "substituição de padrão" passa a exigir **ler cada ocorrência nova no contexto** e conferir o que depende dela — contagem enumerada, lista adjacente, total citado noutro documento |
| `README.md` · `commands/review.md` · `roles/architect/README.md` | resumos do `/review` | "cinco passos" com enumeração de **quatro** → os cinco, com `verificar com evidência`. Resíduo da v2.10 |
| `roles/scrum-master/templates/retrospective.md` | Métricas | **Linha de R19** — o mesmo gap que a v2.10 fechou para R18 ficara aberto para a regra que ela própria criou |
| `README.md` · `process/workflow.md` | índice · §5d | `team-update.md` no índice de estrutura; o ponteiro de §5d passa a citar `team-update.md`, não `commands/team.md` (os passos saíram de lá em `450adce`) |
| `process/process-changelog.md` | — | v2.8 arquivada íntegra (teto de 3 — R17); linha no índice |

### Por quê
**Titularidade.** A matriz cobria `CHANGELOG.md`, `agents/`, `commands/`, `roles/`, `standards/` — e nenhum dos guias de raiz, que são a **face de instalação** do plugin. Sem dono não há rota: 5 dos 6 sub-itens acionáveis do relato de campo não tinham para onde ser roteados, e um relato bom ficaria parado por falta de linha na tabela. **Evita:** item legítimo que morre na triagem porque o alvo não pertence a ninguém.

**Roteiro de instalação.** O relato documenta uma instalação que falhou em silêncio por três causas independentes — identificador do marketplace em duas formas, registro caindo em user settings apesar do `--scope project`, e caixa da letra do drive. O roteiro anterior tinha 4 linhas e um comentário; não verificava nada. **Evita:** "Successfully installed" seguido de plugin que nunca aparece.

**R19.** A regra nasceu na v2.10 para o `/review` não declarar o que não verificou — e a própria v2.10 passou no `grep` de "quatro passos" (0 antigo / 10 novo) deixando ao lado três enumerações com quatro itens. O `grep` provou que a string sumiu, não que o sentido fechou.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **SM** | Ganha a curadoria de referência cruzada nos guias de raiz — e a retrospectiva coleta o indicador de R19 |
| **Todos os papéis** | Substituição de padrão não fecha com `grep` zerado: exige ler cada ocorrência nova no contexto |
| **stakeholder** | Passa a ser dono declarado dos guias de raiz; o `/review` propõe o texto, não aplica |

### Conflitos com o processo vigente
Nenhum. A recomendação de `--scope project` do relato **reforça** o que `how-to.md` e `replicate-in-new-project.md` já prescreviam; a remoção do registro global foi limpeza da máquina do relator, fora do escopo do plugin. A linha nova da matriz não retira caneta de ninguém — cobre arquivos que não estavam em linha alguma.

### Como saberemos que funcionou
Nas próximas três instalações em máquina nova: **zero** casos de "instalou e não apareceu" que o roteiro não antecipe. E nos próximos três `/review`: **zero** achados de contagem/enumeração incoerente sobrevivendo ao passo 5 — o teste é a v2.10, que hoje seria pega. Se o `grep` continuar passando defeito semântico, a classe precisa de comando próprio, não de instrução.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento | `Compare-Object` v2.8 do archive × `450adce` | 47/47 linhas, **0 de diferença** | ✅ |
| Substituição **semântica** | contar `·` nas 3 linhas de "cinco passos" | `README.md:162`, `commands/review.md:55`, `roles/architect/README.md:55` → **5/5 itens** cada | ✅ |
| Substituição | R19 nos três lugares (regra · indicador · instrumento) | `working-rules` 3 · `retrospective` 1 · template `Evidência` 2 | ✅ |
| Substituição | guias de raiz na matriz de propriedade | 5/5 (`how-to`, `replicate`, `review-contract`, `team-init`, `team-update`) | ✅ |
| Extração | `team-update.md` referenciado de todos os pontos | índice do `README` 1 · `workflow` §5d 1 · `commands/team.md` 1 | ✅ |
| Manifesto | `claude plugin validate . --strict` | passou | ✅ |

### Pendente do stakeholder
- **Fecho da entrega:** bump de `plugin.json` e entrada `v2.9.0` no `CHANGELOG.md` (R18), com a divergência de numeração §5d declarada — a entrega carrega agora **duas** entradas de processo (v2.10 e v2.11).
- **Reiniciar a sessão** — `commands/review.md` e `agents/*` só valem no próximo carregamento.
- `note.md`: o lote do relato de instalação foi **consumido**; a fila `## Abertas` volta a ficar vazia.


---

## v2.10 — Reavaliação do conjunto: caminho de escrita do `/review`, contagem de regras e modo `note` reconciliados — 07/09/2026

**Instrução:** *(stakeholder, direta)* "faça a correção dos itens encontrados na review" — e, na segunda rodada, a decisão de aplicar a R19, extrair o modo `update` e manter a numeração da entrega em `v2.9.0`.
**Classificação:** formato de documento (contagens e listas de modo obsoletas) + comportamento de agente (`agents/*`, `commands/team.md`) + **regra nova (R19)** — as mudanças em `agents/` e `commands/` foram **aplicadas com autorização direta do stakeholder**, dono desses diretórios, em vez de ficarem como proposta.
**Registrada por:** SM (curador), acionado pelo `/review` em modo reavaliação — **duas rodadas**: a primeira aplicou as correções, a segunda pegou dois defeitos da primeira e produziu a R19.
**Escopo:** correção de coerência + uma regra de método. Nenhum fluxo, cerimônia ou propriedade de artefato novo.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `review-contract.md` | cabeçalho | **Caminho de escrita corrigido:** todo caminho do contrato passa a ser relativo à **RAIZ** — o clone, cujo caminho absoluto o `/review` passa ao agente — e não a `${CLAUDE_PLUGIN_ROOT}`. Nota explícita: nunca escrever na cópia instalada; sem RAIZ, parar e pedir. Justificativa histórica da extração ("ocupava 53–63% de cada comando de papel") enxugada |
| `review-contract.md` | §"O que o `/review` é" · passo 4 · "Reavaliação" · "Modos auxiliares" | Quatro ocorrências de `${CLAUDE_PLUGIN_ROOT}/` → `RAIZ/`, inclusive o **destino do `process-changelog.md`** no passo 4 |
| `review-contract.md` | modos auxiliares | **`/review note` acrescentado** à lista, que só citava `audit · metrics · history` |
| `agents/scrum-master.md` | "Regras de trabalho" | "As **17** regras … método **R13-R17**" → "**18** … **R13-R18**" (R18 entrou na v2.9) |
| `agents/scrum-master.md` | "Evolução do processo" | Lê o `review-contract.md` **da RAIZ recebida**, não de `${CLAUDE_PLUGIN_ROOT}`; `/review note` acrescentado aos modos auxiliares |
| `agents/{architect,product-owner,user-experience,quality-assurance}.md` | "Evolução do processo" | Mesma correção de RAIZ, replicada nos outros quatro agentes que rodam `/review`. **Achada na segunda reavaliação**: a primeira passada corrigiu só o do SM, deixando quatro papéis lendo o contrato da cópia instalada — o modo de falha que esta entrada existe para fechar, aberto em 4 de 5 papéis. (`agents/developer.md` não referencia o contrato: o dev não roda `/review`) |
| `roles/scrum-master/templates/retrospective.md` | Métricas do período | **Linha de R18** ("entrega sem bump / `plugin.json` ≠ topo do `CHANGELOG.md` / entrada de `process-changelog.md` sem par") — o indicador existia em `working-rules.md` §"Como o SM aplica" desde a v2.9, mas não no instrumento que o coleta. Marcada **`n/a` quando a retro roda num projeto consumidor**, que não tem `plugin.json` para versionar |
| `roles/scrum-master/templates/project-context.md` | §8 (bloco fixo) | Linha `/team` ganha `update`; a seção é copiada literalmente em todo `.team-project/` novo, que nascia sem a referência |
| `commands/team.md` | frontmatter | `argument-hint` ganha `plan <ID> \| build <ID> \| qa <ID>`, modos parciais que o corpo documentava e o hint omitia |
| `deliverables/README.md` · `deliverables/sdd/README.md` | "Ordem de elaboração" · título §5 | "os sete" → "os sete documentos **de conteúdo** (`00`–`06`)", com o `README` nomeado como oitavo arquivo; o título do índice do SDD ganha o mesmo qualificador. Desambigua o "sete" (documentos de conteúdo) do "oito" (com o índice) que `agents/{product-owner,architect}.md` usam. **Não reconciliado:** `deliverables/sdd/README.md:54`, `06-changelog.md:35` e `workflow.md:145` seguem dizendo "os sete documentos" — corretos em contexto, mas sem o qualificador |
| `process/process-changelog.md` · `-archive.md` | — | v2.7 arquivada em `process-changelog-archive.md` (teto de 3 — R17); linha acrescentada ao índice. **A primeira tentativa truncou a entrada em ~40%** (12 das 48 linhas), deixando o resto órfão no arquivo vivo colado à v2.8 — detectado na segunda reavaliação e refeito; a v2.7 no arquivo foi conferida **linha a linha contra o `HEAD`** e está íntegra |
| `process/working-rules.md` | **nova R19** · resumo · "Como o SM aplica" | "O `/review` produz evidência do que aplicou": bloco de evidência obrigatório na entrada, com a evidência mínima das três classes (arquivamento · substituição de padrão · extração/remoção). Linha nova na tabela de indicadores. **19 regras** (método R13-R19) |
| `review-contract.md` | §"Cinco passos" | Quinto passo — **verificar e anexar o bloco de evidência**. O título e as 9 referências a "quatro passos" no plugin viraram "cinco" |
| `roles/scrum-master/templates/process-change.md` | modelo · regras | Seção `### Evidência (R19)` no modelo da entrada, e a regra correspondente |
| `commands/team.md` · **`team-update.md`** | `## Modo update` | **E1 aplicado:** os sete passos (~18 linhas) extraídos para `team-update.md`, lido só nesse modo; no comando fica ponteiro + "não dispare agente". Mesmo movimento que a v2.7 fez com `Modo init` → `team-init.md` |
| `roles/scrum-master/templates/project-context.md` | §8 | Linha `/team` também ganha `plan/build/qa <ID>` |
| `note.md` | `## Abertas` | Bullet órfão → `_(vazia)_`. A fila foi esvaziada pelo stakeholder |

### Por quê
**Caminho de escrita (o achado que motiva a entrada).** A v2.9 e o commit `6bf8f7c` moveram a pré-condição do `/review` para `git rev-parse --show-toplevel` (→ RAIZ), porque a cópia instalada é descartável e, no Windows, não há como apontá-la para o working tree. Mas `review-contract.md` — o documento que o **agente de papel** obedece — continuou em `${CLAUDE_PLUGIN_ROOT}`, inclusive no passo "registrar o changelog": o agente era mandado escrever a evolução do processo na árvore que o próximo `claude plugin update` sobrescreve. **Evita:** mudança aplicada, reportada como feita, e perdida sem sinal.

**R19.** Os passos do `/review` terminavam em "registrar", sem verificação — e nesta rodada isso produziu dois defeitos declarados como feitos (v2.7 truncada em 60%; RAIZ corrigida em 1 de 5 agentes), pegos só porque o stakeholder rodou o comando uma segunda vez. É a R7/R12 ("não afirme progresso sem evidência") que o `/review` cobrava do projeto e não de si.

**O resto** são derivas de contagem e de lista de entregas anteriores, todas com o mesmo efeito: o agente carrega no prompt uma descrição do processo que já não é o processo.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| **Todos os papéis** | Escrevem na **RAIZ recebida**; sem RAIZ, param e pedem. E **fecham com bloco de evidência** — sem ele o `/review` não fecha (R19) |
| **SM** | A retrospectiva coleta o indicador de R18; a curadoria reexecuta por amostragem um comando do bloco de evidência |
| **SM** | Todo `.team-project/` novo nasce com `/team update` na tabela de comandos |

### Conflitos com o processo vigente
Dois, ambos decididos pelo stakeholder. **(1)** `agents/` e `commands/` são dele e o `/review` só **propõe** — a instrução "faça a correção dos itens encontrados" valeu como aprovação das propostas em aberto, aplicadas aqui; sem instrução explícita a regra permanece. **(2)** `workflow.md` §5d manda a entrega pareada com a entrada nova do processo sair como `v2.10.0`; o stakeholder **decidiu manter `v2.9.0`**, o nome da branch. A divergência tem de ser declarada na entrada do `CHANGELOG.md` no fecho, como foi na v2.8.0 — senão a reconciliação do SM a acusa (§5d).

### Como saberemos que funcionou
Nos próximos três `/review` que roteiem item a agente de papel: **zero** entradas escritas fora do clone, **zero** achados de "contagem divergente" (hoje foram cinco) e **zero** entradas sem bloco de evidência. Se a contagem divergente reaparecer, o problema não é o número: é que a informação está duplicada em N lugares e a correção deve virar ponteiro.

### Evidência (R19)
| Classe | Comando | Saída | Ok? |
|---|---|---|---|
| Arquivamento | `Compare-Object` v2.7 do archive × `HEAD` | 0 linhas fora do separador | ✅ |
| Substituição | `grep '[Qq]uatro passos'` em todo o plugin | 0 antigo / 10 novo | ✅ |
| Substituição | `grep 'leia ${CLAUDE_PLUGIN_ROOT}/review-contract'` em `agents/*` | 0 antigo / 5 em RAIZ | ✅ |
| Substituição | `grep '18 regras\|R13-R18'` | 1 restante — `CHANGELOG.md:65`, registro histórico da v2.8.0, imutável por R17 | ✅ |
| Extração | `wc -l` `commands/team.md` antes/depois | 125 → 111; `team-update.md` 41 linhas; ponteiro resolve | ✅ |
| Teto R17 | tamanho do bloco `## v2.10` | **10280 bytes na 1ª medição — acima da barreira de 10240; entrada enxugada antes de registrar** | ✅ após corte |
| Manifesto | `claude plugin validate . --strict` | passou | ✅ |

### Pendente do stakeholder
- **Fecho da entrega:** bump de `plugin.json` e entrada `v2.9.0` no `CHANGELOG.md` (R18), com a nota da divergência §5d acima e o registro de que as propostas de "Proposto ao stakeholder" da v2.8.0 foram consumidas aqui.
- **Reiniciar a sessão** — as mudanças em `agents/` e `commands/` só entram em vigor no próximo carregamento.


---

## v2.9 — Processo de atualização e lançamento do plugin ganha documento e dono — 06/09/2026

**Instrução:** *(stakeholder, direta)* "Esse último processo que fechamos passe pelo processo de review para organizar o processo de atualização do plugin."
**Classificação:** fluxo (nova seção `workflow.md` §5d) + propriedade de artefato (`CHANGELOG.md` e o processo de lançamento ganham dono na matriz) + regra (R18, com verificação).
**Registrada por:** SM (curador), acionado pelo `/review`. **Escopo:** formaliza um processo que já operava disperso — não altera como as entregas são feitas hoje; dá a elas documento, dono e verificação.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/workflow.md` | **nova §5d** | "Atualização e lançamento do plugin": os dois registros (`process-changelog.md` `vX.Y` × `CHANGELOG.md` `vMAJOR.MINOR.PATCH`), o ciclo de entrega (branch → PR → bump de `version` → entrada no `CHANGELOG.md` → `/team update` no cliente), a regra de numeração (`vX.Y.0` quando a entrega carrega mudança de processo) e o que o SM reconcilia |
| `process/workflow.md` | §5 · §8 | Nova cerimônia "Lançamento de entrega" e novo gate "bump + entrada no `CHANGELOG.md` no merge do PR"; linha "Retrospectiva" — comando `/sm impact retro` (inexistente) → `/sm close` (3º item) |
| `process/workflow.md` | §4a | "(o ciclo é 0→1→2→3→4→5; ver commands/team.md)" — numeração que colidia com a da §2 — → "etapas de construção 3→4→5→6 na numeração da §2; `commands/team.md` modo `cycle` usa índice local próprio 0–6" |
| `process/working-rules.md` | **nova R18** | "Entrega do plugin é ramificada, versionada e registrada": branch/PR/bump/entrada, numeração acompanha o changelog do processo, verificação via `git log main` + `CHANGELOG.md` + `plugin.json`. Adicionada ao resumo e à tabela de indicadores de "Como o SM aplica" |
| `process/artifact-ownership.md` | §1 · §3 | Duas linhas novas na matriz: `CHANGELOG.md` (dono: stakeholder; SM reconcilia no `/review`) e "Processo de lançamento" (dono: stakeholder; SM verifica rastreabilidade). §3 ganha a linha "mudança de `/review` aplicada mas não lançada" |
| `roles/scrum-master/templates/process-change.md` | classificação | "cerimônia" acrescentada à lista (alinha com `review-contract.md` passo 1) |
| `roles/scrum-master/README.md` | triagem · modos aux. · tabela | "cerimônia" no vocabulário de classificação; `/review note` na lista de modos auxiliares; retro anotada como emitida no `/sm close` do 3º item |
| `README.md` (raiz) | "Regras que governam todos" | "as 17 regras … R13-R17" → "as 18 regras … R13-R18" |
| `replicate-in-new-project.md` | checklist | "os 7 comandos" → "os 8 comandos" (+`review`) |
| `process/process-changelog.md` | — | v2.6 arquivada em `process-changelog-archive.md`, íntegra (teto de 3 — R17); linha acrescentada ao índice "Versões arquivadas" |

### Por quê
O modelo de lançamento existia só no cabeçalho do `CHANGELOG.md`, no `how-to.md` e no `README.md` — nenhum deles normativo, nenhum com dono declarado. Uma entrega podia ser cortada sem bump, ou `plugin.json` / `CHANGELOG.md` / `process-changelog.md` derivarem entre si, sem nada que o SM pudesse verificar. Dar ao processo uma seção em `workflow.md`, uma regra com verificação e um dono na matriz fecha o buraco entre "o `/review` mudou o processo" e "a instalação do cliente recebeu a mudança".

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | Na curadoria do `/review`, reconcilia os três registros: entrada de `process-changelog.md` ⇒ entrada em `CHANGELOG.md` na mesma linha `vX.Y`; `version` de `plugin.json` == topo do `CHANGELOG.md`. Verifica R18 a cada merge em `main` |
| stakeholder | Dono declarado do `CHANGELOG.md` e do processo de lançamento — corta a versão, abre a branch, faz o PR, dá o bump |
| Nenhum outro | R1–R17, gates de item, DoR/DoD, matriz de propriedade dos artefatos de projeto — inalterados |

### Conflitos com o processo vigente
- **Regra de numeração §5d × entrega em curso.** §5d/R18 dizem que uma entrega que carrega entrada nova de `process-changelog.md` (aqui, `v2.9`) sai como `vX.Y.0` — seria `v2.9.0`. A entrega em curso é a `v2.8.0`, que **ainda não foi ao ar** e continua acumulando nesta mesma branch. **Resolução (stakeholder):** o lote permanece **v2.8.0**; a entrada `CHANGELOG.md` `## v2.8.0` passa a listar as mudanças de processo `v2.7`–`v2.9`. A regra de numeração §5d **vale a partir da próxima entrega** — desvio pontual, registrado.
- **R17 — teto de 3 entradas.** Resolvido: `v2.6` movida íntegra para `process-changelog-archive.md`, linha acrescentada ao índice "Versões arquivadas". Changelog vivo com `v2.9`, `v2.8`, `v2.7`.

### Como saberemos que funcionou
- `git show main:.claude-plugin/plugin.json` → `version` igual à da entrada do topo de `CHANGELOG.md`, em todo commit de `main`.
- Toda entrada futura de `process-changelog.md` tem par em `CHANGELOG.md` na mesma linha `vX.Y` — verificado em cada `/review`.
- Nenhuma entrada de `CHANGELOG.md` volta a afirmar "sem entrada no changelog do processo" quando carrega uma.
- Em 3 entregas, nenhuma chega a `main` sem branch nomeada + bump + entrada no `CHANGELOG.md`. Se acontecer, R18 não pegou e a verificação vira gate de PR.
- **Footprint (§5c):** medição na próxima `/review metrics`. Esperado: `process/` +~2,7 KB (§5d + R18 + linhas de matriz e indicador); `roles/scrum-master/` +~0,3 KB. v2.6 (~3,4 KB) sai do caminho quente para o arquivo — líquido do changelog vivo próximo de neutro.

### Pendente do stakeholder
- **Lote permanece `v2.8.0`** (decisão do stakeholder): a entrada `CHANGELOG.md` `## v2.8.0` foi consolidada para cobrir `/review` único + `/team update` + esta formalização; `plugin.json` fica em `2.8.0`. A regra de numeração §5d vale a partir da próxima entrega.
- **`commands/team.md` modo `cycle`** numera as etapas num índice local 0–6 que colide com a numeração da §2 de `workflow.md`. Proposta de texto pronto na resposta do `/review` — acrescentar uma linha de nota, sem renumerar.
- **`commands/sm.md`** e **`agents/scrum-master.md`** — o resumo dos modos de `/review` omite `note`; `agents/scrum-master.md:41` diz "As 17 regras … R13-R17". Propostas de texto pronto na resposta.
- Reiniciar a sessão não é necessário: nada em `agents/` / `commands/` foi alterado por esta entrada.


---

## v2.8 — Evolução do processo num comando só: `/review`, guardado ao repositório-fonte, com `note.md` como fila — 06/09/2026

**Instrução:** *(stakeholder, direta)* "vamos mudar e criar um comando `review` que somente roda no contexto desse projeto (removendo dos roles o comando) e o SM usa o arquivo `note.md` para levantar e melhor direcionar a melhoria na role ou processo."
**Classificação:** comportamento de agente (`agents/*` e `commands/*` — novo `/review`, removido o modo `review` de cinco comandos) + fluxo (a evolução do processo deixa de ser cinco portas e passa a ser uma, com triagem do SM sobre `note.md`) + formato de documento (todas as referências a `/<papel> review` reapontadas).
**Registrada por:** stakeholder. **Escopo fechado — troca de mecanismo, sem mudança de regra, gate, DoR/DoD ou matriz de propriedade.**

### O que mudou
| Documento | Mudança |
|---|---|
| `commands/review.md` | **Novo.** Comando único de evolução do processo. Pré-condição: recusa se `${CLAUDE_PLUGIN_ROOT}` não tiver `.git/` **e** `.claude-plugin/marketplace.json` (não é o repositório-fonte). Modos: `<instrução>` · `note` (processa a fila de `note.md`) · vazio (reavaliação + triagem) · `metrics` · `audit` · `history`. Triagem e curadoria no Agent `scrum-master`; a edição de cada documento no agente do papel dono |
| `review-contract.md` | Deixa de ser "contrato comum dos papéis" e passa a ser o **contrato do `/review`**. Recebe a **tabela de alcance por papel** que estava espalhada nos cinco `commands/<papel>.md`. Quatro passos, reavaliação do conjunto e limites mantidos |
| `commands/{sm,po,arc,ux,qa}.md` | Modo `review` **removido** do `argument-hint` e da lista de modos; a seção `## Modo review …` vira um parágrafo curto "Evolução dos documentos deste papel — não é aqui: `/review`" |
| `commands/dev.md` | "`/dev review` não existe — é do Arquiteto" → "a evolução é pelo `/review`, que roteia os documentos do dev ao Arquiteto" |
| `agents/{scrum-master,architect,product-owner,user-experience,quality-assurance,developer}.md` | Seção `## Modo review` → `## Evolução dos …documentos — /review`, apontando `review-contract.md`; alcance do papel mantido |
| `process/{workflow,artifact-ownership,working-rules,process-changelog}.md` · `templates/{process-change,retrospective}.md` · `roles/*/README.md` · `roles/*/skills.md` · `standards/README.md` · `replicate-in-new-project.md` · `templates/project-context.md` | Toda referência a `/sm review` · `/arc review` · `/<papel> review` · `review metrics/audit/history` → `/review` (· `/review metrics` etc.). O invariante de dono único é reafirmado: `/review` roteia, o dono aplica |
| `README.md` · `how-to.md` | Bloco de comandos e a seção "Como o processo evolui" reescritos para o comando único e a fila `note.md`; contagem **7 → 8 comandos** (`sm po arc ux dev qa team review`); guarda do repositório-fonte documentada |
| `note.md` | Reescrito como **entrada do `/review`**: o item continua sendo sintoma, mas quem classifica e roteia é o `/review` (SM), não o stakeholder escolhendo a porta. Nota de que melhoria percebida noutro projeto é trazida para cá |
| `.claude-plugin/{plugin.json,marketplace.json}` | Descrições ganham `/review` na lista de comandos |
| `process/process-changelog.md` | v2.5 arquivada (teto de 3 entradas, R17) — pendência aberta desde a v2.4 |

### Por quê (modo de falha evitado)
O modo `review` existia em cada comando de papel e, portanto, em **qualquer projeto onde o plugin estivesse instalado**. Rodá-lo lá edita `${CLAUDE_PLUGIN_ROOT}`, que nesse caso é a **cópia instalada no cache do Claude Code** — não versionada, e **sobrescrita no próximo `claude plugin update`**. A melhoria de processo era feita e se perdia, sem chegar à origem nem se replicar. A guarda de repositório-fonte torna o erro impossível de cometer em silêncio. E cinco portas de entrada (`/sm review`, `/arc review`, …) faziam o stakeholder decidir o roteamento que é trabalho do curador: uma porta só, com o SM triando `note.md`, põe a classificação onde ela pertence.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Todos com `review` | Não há mais `/<papel> review`. O papel é **acionado pelo `/review`** para aplicar a mudança nos próprios documentos, seguindo `review-contract.md`. O alcance de cada um é o mesmo, agora listado num só lugar |
| SM | Ganha a **triagem** de `note.md` (classificar + rotear) como parte do `/review`, além da curadoria que já era sua. Continua sendo o único a editar os normativos que governam todos |
| Arquiteto | Continua sendo quem aplica as mudanças em `standards/` e nos documentos do dev — agora acionado pelo `/review`, não por `/arc review` |
| dev | Sem mudança de conduta: o retorno segue subindo por 🔺 GAP e "Não fiz" |
| Nenhum | Nenhuma regra (R1–R17), gate, DoR/DoD ou matriz de propriedade mudou de conteúdo — só o comando que as evolui |

### Conflitos com o processo vigente
Nenhum. O invariante de dono único (`artifact-ownership.md` §1) é preservado — `/review` roteia ao dono, não centraliza a caneta. O invariante do changelog (entrada antiga nunca reescrita) é respeitado: as entradas v2.5–v2.7 e o arquivo **não** foram reapontados de `/arc review` para `/review` — são registro histórico do comando que existia à época.

### Como saberemos que funcionou
- `claude plugin details team@team` lista **8 comandos** (`sm po arc ux dev qa team review`) e 6 agents — após reiniciar a sessão.
- `grep -rn "/sm review\|/arc review\|/po review\|/ux review\|/qa review\|/<papel> review"` retorna **zero fora de `process-changelog.md` e `process-changelog-archive.md`**.
- `/review` invocado fora de um clone do repositório-fonte **recusa** com a mensagem de repositório-fonte; dentro dele, sem argumento, devolve reavaliação + triagem de `note.md` sem editar.
- Em 3 ciclos, toda melhoria de processo entra por `note.md` + `/review` — nenhuma tentativa de `/<papel> review`. Se aparecerem tentativas, o redirecionamento nos comandos não bastou e o modo volta como alias explícito.
- **Footprint (§5c):** medição na próxima `/review metrics`. Esperado: `commands/` −5 seções `review` (~0,5 KB cada) +1 arquivo `review.md`; `agents/` sem mudança líquida (seção renomeada, não removida); `review-contract.md` cresce (recebe a tabela de alcance). Δ do conjunto por papel na próxima retrospectiva.

### Pendente do stakeholder
- **Reiniciar a sessão** — `commands/review.md` novo e as mudanças em `commands/*` e `agents/*` só entram em vigor no próximo carregamento.
- Confirmar em sessão interativa que `claude plugin validate . --strict` passa e que `claude plugin details` lista os 8 comandos.
- `note.md`: item "revise" segue fechado (v2.7). Nenhum item novo aberto por esta entrada.

---

## v2.7 — Faxina pós-isolamento em plugin: resíduo de caminho, contagens do UX e extração dos modos frios — 06/09/2026

**Instrução:** *(stakeholder, direta)* "agora que isolamos em um plugin, revise tudo para remover redundância, validar links e relações entre os arquivos e otimizar o processo para menor consumo de tokens."
**Classificação:** formato de documento (caminhos e contagens obsoletos) + comportamento de agente (`agents/*` e `commands/*` compactados) — aplicada pelo **stakeholder**, não por um `review` de papel.
**Registrada por:** stakeholder. **Escopo fechado — uma faxina, sem mudança de regra, fluxo ou propriedade.**

### O que mudou
| Documento | Mudança |
|---|---|
| `.claude-plugin/plugin.json` · `marketplace.json` | Descrições listavam 5 papéis — **UX ausente**. Corrigido nos dois manifestos |
| `process/artifact-ownership.md` | §1 — **linha duplicada removida** (`roles/<papel>/README.md, skills.md, templates/` aparecia 2×, com regras diferentes); prefixos `team/roles/…` → `${CLAUDE_PLUGIN_ROOT}/roles/…` e `team-project/` → `.team-project/` (6 linhas) |
| `standards/README.md` · `deliverables/README.md` · `roles/{architect,developer,quality-assurance,scrum-master}/README.md` | Resíduo `.team/standards/` → `standards/` e "diretório de primeiro nível de `.team/`" → "do plugin" (25 ocorrências). O repositório **é** o plugin desde a v2.0; o prefixo `.team/` descrevia a estrutura anterior |
| `agents/{product-owner,architect,user-experience,quality-assurance,scrum-master}.md` | Bloco "Evolução dos seus documentos (`review`)" — 3–4 parágrafos reproduzindo `review-contract.md` — **colapsado em ponteiro + alcance do papel**. O mesmo movimento que a v2.0 fez nos `commands/`, agora nos `agents/` |
| `agents/developer.md` · `commands/dev.md` | A justificativa de por que o dev não tem `review` estava **inteira nos dois**; fica o essencial em cada um, com o racional em `artifact-ownership.md` §1 |
| `commands/team.md` | Modo `init` (32 linhas) extraído para **`team-init.md`** — roda uma vez por projeto e pagava contexto em toda invocação de `/team`. Modo `brainstorm` colapsado em despacho + ponteiro para `workflow.md` §5b, que já continha o ritual completo |
| `team-init.md` | **Novo** — ritual do `/team init`, lido só nesse modo |
| `commands/team.md` · `commands/sm.md` · `process/workflow.md` · `scrum-master/{README,skills}.md` | Contagens obsoletas da entrada do UX: "cinco agentes/respondem" → **seis** no broadcast; e o onboarding §5a se contradizia — passo 4 dizia "os outros cinco papéis / Cinco leituras", a checklist de saída e três outros documentos diziam "seis". Unificado em **cinco leituras** (PO · Arquiteto · UX · dev · QA); o SM coordena e consolida, não escreve uma sobre si |
| `README.md` | Índice de estrutura não listava `how-to.md`, `review-contract.md`, `note.md` — nem o novo `team-init.md` |
| `process/process-changelog.md` | v2.4 arquivada (teto de 3 entradas, R17) — pendência aberta desde a v2.5 |

### Por quê (modo de falha evitado)
Dois modos, ambos já observados neste changelog. **Obsolescência silenciosa:** a v2.0 isolou o time num plugin, mas os caminhos `.team/` e `team/roles/` continuaram escritos em 6 roteiros — um agente que os siga procura um diretório que não existe, e o `review audit` os lê como se fossem verdade. Os manifestos omitindo o UX são a mesma falha na porta de entrada: quem instala o plugin lê que o time tem cinco papéis. **Custo fixo por invocação:** o contrato do `review` foi extraído dos `commands/` na v2.0 exatamente porque era injetado em toda invocação — mas ficou intacto nos `agents/`, onde tem o mesmo custo e a mesma raridade de uso; e o `init`, que roda **uma vez na vida do projeto**, era carregado em todo `/team`.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Todos com `review` | O contrato não está mais no corpo do agente: **ler `review-contract.md` ao entrar no modo** deixa de ser redundância e passa a ser obrigatório. O alcance do papel continua declarado no agente e no comando |
| SM (onboarding) | A entrega são **cinco** leituras de entrada, não seis. O SM coordena e consolida |
| `/team init` | Lê `team-init.md` antes de criar o `.team-project/` |
| Nenhum | Nenhuma regra (R1–R17), gate, DoR/DoD ou matriz de propriedade mudou de conteúdo |

### Conflitos com o processo vigente
Nenhum. Nenhuma regra nova, nenhuma removida. A contradição interna do onboarding (cinco × seis leituras) foi **resolvida em favor do passo 4 de `workflow.md` §5a**, que já nomeava os cinco papéis explicitamente — a checklist e os três documentos derivados é que estavam errados.

### Como saberemos que funcionou
- **Footprint (§5c) — carga fixa por invocação (`agents/<papel>.md` + `commands/<cmd>.md`), antes → depois:** `/sm` 11,5 → 10,7 KB · `/po` 8,7 → 7,6 · `/arc` 12,8 → 11,7 · `/ux` 9,4 → 8,5 · `/dev` 7,6 → 6,6 · `/qa` 11,6 → 10,7 · `/team` 13,1 → 8,7. **Total 74,7 → 64,5 KB (−10,2 KB, −14%);** `/team` sozinho −33%. Movido para leitura sob demanda: `team-init.md` 3,2 KB. Primeira redução líquida registrada desde a v2.0.
- `grep -r '\.team/' --exclude='*changelog*'` retorna **zero** — e volta a zero em toda `review audit`.
- Validação mecânica de links: **0 links relativos quebrados, 0 refs `${CLAUDE_PLUGIN_ROOT}` quebradas** (era 1 e 0). Repetir a cada `review audit`.
- `claude plugin details team@team` continua listando **7 comandos e 6 agents**.
- Se em 3 ciclos algum papel executar `review` sem os quatro passos, o ponteiro para `review-contract.md` não bastou e o contrato volta, resumido, ao corpo do agente.

### Pendente do stakeholder
- **Reiniciar a sessão** — mudança em `agents/` e `commands/` só entra em vigor no próximo carregamento.
- `note.md` continua com o item aberto "revise"; esta faxina o consome parcialmente. O que sobra e não foi tocado: a duplicação dos "Princípios inegociáveis" entre `agents/architect.md` e `roles/architect/README.md` — mantida de propósito (o agente é caminho quente, o roteiro é referência), mas é candidata a remoção numa `review metrics`.
- **Pendências herdadas, não tocadas aqui** (continuam roteadas): `agents/architect.md:33` "antes do QA" → `/arc review` (v2.5); `compliance-review.md:29` e `deliverables/sdd/03-architecture.md` §2b "V1–V17" → `/arc review` (v2.3/v2.4).

---

## v2.6 — QA frente 2 ganha a redação final: objeto próprio e o terceiro achado de processo — 06/09/2026

**Instrução:** *(roteada pelo SM ao QA, `/qa review` da v2.4)* substituir a nota provisória da frente 2 (`quality-assurance/README.md:23`) pela redação final da Opção C — objeto = normativo `.team/standards/` + completude do plano ante o item, quatro estados por área de engenharia, interseção reverificada; dar ao `verdict.md` a coluna "seção exigida × citada"; acrescentar a `skills.md` §9 o terceiro caso (plano que omitiu/errou a seção exigida = achado de processo) com o método de reconhecimento.
**Classificação:** formato de documento (roteiro do QA + template de veredito + skills), sob a decisão de fluxo da v2.4 (`workflow.md` §4a).
**Registrada por:** QA, via `/qa review`. **Escopo fechado — um assunto.** *(Deliberação na resposta do `review` — R17.)*

### O que mudou
| Documento | Mudança |
|---|---|
| `roles/quality-assurance/README.md` | Frente 2: nota provisória → parágrafo **"Objeto desta frente"** (normativo + completude do plano, não reexecução do `/arc comply`); lista dos **quatro estados** (citada e aplicada · citada e divergente = reprovação R16 · exigida e ausente / citada errada = processo → `/arc review`); parágrafo da **reverificação independente da interseção**, analogia da frente 3 — não depende de o comply ter rodado |
| `templates/verdict.md` | Linha "Especificação técnica" remete à nova sub-tabela **"Frente 2 — seção exigida pelo item × seção citada no plano"** (área de engenharia · seção exigida · seção citada · estado · volta para) + nota da reverificação. Regra estendida: **dois** achados tipo `processo` a `/arc review` sem virar GAP — defeito de standard **e** omissão/citação errada |
| `skills.md` §9 | **Terceiro caso**: método de reconhecimento em 4 passos (áreas de engenharia do item pelo aceite+diff → seção que governa cada uma → confronto com o citado → sinal de alerta), distinção dos outros dois casos, rota `/arc review` sem GAP |

### Por quê (modo de falha evitado)
A nota provisória deixava a frente 2 sem objeto próprio desde a v2.2: o QA ou repetia a tabela passo × conforme do `/arc comply` (o teste da v2.4 marca isso como achado de processo contra o veredito), ou abandonava a frente por redundância aparente. Nos dois casos ninguém pega o defeito que o autor do plano **estruturalmente não vê** — a seção que o item exigia e o plano omitiu, ou a que citou errada. O terceiro caso do §9 faltava por ser o mais difícil (exige a régua do item, não a leitura do plano); sem método escrito, não seria aplicado.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| QA | Frente 2 sempre com a sub-tabela "seção exigida × citada" e os quatro estados; interseção reverificada, não delegada ao comply; omissão/citação errada = achado de processo, não de código |
| SM | Verifica a presença da sub-tabela; veredito de frente 2 que só replica a tabela do comply = achado de processo (teste da v2.4, agora com o modelo que o torna natural de cumprir) |

### Conflitos com o processo vigente
Nenhum. A v2.4 decidiu a Opção C e o posicionamento do comply; a v2.5 escreveu a contraparte do Arquiteto. Esta entrada materializa o lado do QA. `.team/standards/` não tocado (R16). A tabela de README "Eu valido contra `.team/standards/`" e a Regra do `verdict.md` já roteavam "seção não citada → achado de processo"; ficaram coerentes.

### Como saberemos que funcionou
- Todo veredito de frente 2 traz a sub-tabela "seção exigida × citada" com um dos quatro estados por linha; ausência = achado de processo do SM.
- Nenhum veredito de frente 2 que só reproduz a tabela passo × conforme do `/arc comply`.
- Ao menos um achado "seção exigida e ausente do plano" ou "citada errada" ao `/arc review` em até 3 ciclos de engenharia (indicador da v2.4). Zero em 6 → a frente 2 encolhe para nota e volta a confiar no comply.
- **Footprint (§5c):** `/qa` carga fixa = 11,5 KB (`agents/quality-assurance.md` 7,7 + `commands/qa.md` 3,8), **inalterado**. `roles/quality-assurance/` = 28,4 → 32,1 KB (+3,7 / +13,0%, dentro do teto de 20%): README 10,2→11,0, skills 6,6→8,4, verdict 2,8→3,8. Primeira medição do conjunto do QA pós-v2.0 — sem Δ anterior. **Remoção candidata (mantida da v2.2):** `skills.md` §7 (auditoria cruzada em dois passes, ~0,9 KB — repete `templates/cross-audit.md` + README `/qa audit`) e §8 (linha de base, ~0,5 KB — repete README `/qa baseline`). Seguem válidas; não removidas — escopo fechado.

### Pendente do stakeholder
- Nada novo em `agents/` ou `commands/`. `commands/qa.md:30` (comply "como remediação pós-QA") já tem ajuste proposto na v2.4 — não reaberto aqui.
- Changelog vivo agora com 5 entradas (teto 3): arquivamento de v2.1 e v2.2 segue pendente do stakeholder (v2.4/v2.5). Não toquei no arquivamento (R17).

---

## v2.5 — Obsolescência corrigida nos documentos do Arquiteto: comply sob demanda e Ficha até V21 — 06/09/2026

**Instrução:** *(stakeholder, escopo fechado — quatro itens)* posicionar o comply como revisão **sob demanda**, fora do ciclo, em `compliance-review.md:1` e no título `architect/README.md:51`; **delimitar** (linha 29, cabeçalho da §2 e Regras) que ele afere só a **aplicação** do que o plano citou, não a completude da citação — esta é da frente 2 do QA (`workflow.md` §4a); e atualizar `deliverables/sdd/03-architecture.md` §2b de "V1–V17" para **V1–V21**, registrando que a Ficha **transcreve, não origina** o número *(item roteado pelo PO, v2.3)*.
**Classificação:** formato de documento (modelo de saída do comply + modelo de entregável SDD-03) + fluxo (posicionamento do comply refletido onde ele é lido).
**Registrada por:** Arquiteto, via `/arc review`. **Escopo fechado — rodada de correção de obsolescência.** *(Deliberação na resposta do `review`, não aqui — R17.)*

### O que mudou
| Documento | Mudança |
|---|---|
| `roles/architect/templates/compliance-review.md` | Cabeçalho reescrito: sob demanda, **não é etapa do ciclo**, os dois momentos (a) iniciativa antes do QA / (b) rota de volta de achado ⚠️/❌ antes do `/dev resume`; parágrafo **"Objeto: o Plano de Execução vigente"** com a exclusão explícita da completude da citação. Nota de escopo sob o cabeçalho da §2; linha 29 reescrita para "seção **citada pelo passo** aplicada de fato — *só a aplicação do que o plano citou*". Regra nova: omissão ou citação errada é da frente 2 e vira 🔺 GAP na seção 5, nunca linha da §2. Veredito da §4 ganha a forma da rota (b) |
| `roles/architect/README.md` | Título §`/arc comply` de "antes do QA" → **"sob demanda, fora do ciclo"**; corpo ganha os dois momentos e a fronteira com a frente 2 |
| `deliverables/sdd/03-architecture.md` | §2b: **V1–V17 → V1–V21**, com os campos de V18–V21 (operações sob orçamento · comando de carga por unidade · margem de ruído medida · ambiente e baseline) e o parágrafo **"V18 transcreve, não origina, o número"** (origem = RNF de `01-requirements.md`, cinco campos de P1). Regra de pré-requisito ganha "Ficha com V18–V21 ausentes é ficha incompleta" (§7 #22). Falha comum nova: linha de V18 sem RNF de origem |

### Por quê (modo de falha evitado)
Documento obsoleto não é ruído neutro. "Antes do QA" reintroduz o comply como etapa obrigatória — a invocação de agente por item que o stakeholder recusou; a linha 29 sem delimitação faz o QA concluir que a frente 2 é redundante e abandoná-la, deixando sem dono o defeito que o autor do plano não vê. "V1–V17" faz a Ficha ser dada como completa sem V18–V21: o projeto entra em construção com desempenho nem medido nem declarado "não exercitado" — o estado que §5.6 proíbe. E sem "transcreve, não origina", o Arquiteto inventa limiar na Ficha, quebrando a cadeia PO → V18 → veredito da v2.3.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Arquiteto | Roda comply por decisão sua, não por etapa; citação omitida não vira linha de tabela — vira 🔺 GAP. Ao preencher §2b, cobre V18–V21 e aponta o RNF de origem de cada linha de V18 |
| Dev · QA | Nada muda no que executam; o modelo do Arquiteto passa a **confirmar** por escrito que a completude da citação é da frente 2 |

### Conflitos com o processo vigente
Nenhum. `commands/arc.md:16` e `commands/team.md` passo 6 já traziam a delimitação (v2.4) e ficaram coerentes com estes textos. `standards/implementation-principles.md:382` ("Ajuste antes do QA") é coluna de **consequência** do achado, não de momento — sem conflito. `.team/standards/` não foi tocado.

### Como saberemos que funcionou
- Nenhum `/arc comply` do período traz linha de §2 acusando "seção obrigatória omitida do plano" (omissão vai à seção 5 como 🔺 GAP), e toda ocorrência declara qual dos dois momentos a motivou.
- Próximo projeto que preencher a §2b entrega V18–V21 no primeiro passe, cada linha de V18 com o RNF de origem citado. Ficha em V1–V17 de novo em até 2 projetos → o modelo não está sendo lido, e a Ficha vira checklist de gate no `execution-plan.md`.
- **Footprint (§5c):** `/arc` = 12,2 KB (`agents/architect.md` 8,0 + `commands/arc.md` 4,2) · `roles/architect/` = 34,7 KB (+0,3, todo em `compliance-review.md` 4,2 → 4,5). `.team/standards/` (dono editorial) = 135,5 KB, **inalterado**. `deliverables/sdd/03-architecture.md` 4,3 → 5,0 KB. **Remoção candidata:** `architect/README.md` §"Dono editorial de `.team/standards/`" (~1,4 KB), que repete `standards/README.md` — colapsável a ponteiro. Não removido: escopo fechado.

### Pendente do stakeholder
- **`agents/architect.md:33`** — "revisar o que voltou do dev contra o padrão **antes do QA**" é o último texto obsoleto e está fora da minha caneta. Substituição proposta: *"**Aderência** — sob demanda, revisar o que voltou do dev contra o plano e o padrão: cada passo como escrito e a seção de standard que o passo citou aplicada de fato (`workflow.md` §4a)."* Não obrigatória; vigora só após reiniciar a sessão.
- Com a v2.5 o changelog vivo fica com **4 entradas** (teto = 3): arquivar a v2.1 continua pendente da v2.4. Não toquei no arquivamento (R17).

---

## v2.4 — Aderência ao plano × aderência ao standard: `/arc comply` e a frente 2 do QA verificam objetos diferentes — 06/09/2026

**Instrução:** *(roteada pelo QA, `/qa review` v2.2, para decisão de fluxo do SM)* "decidir a divisão de trabalho entre `/arc comply` e `/qa <ID>` na verificação de aderência à seção de standard citada no plano." **Decisão do stakeholder: Opção C — não é duplicação, é sobreposição mal definida.** `/arc comply` afere **plano → código** (o autor conferindo a execução da sua instrução); a frente 2 afere **standard → código** e a **completude do plano ante o item** (o plano omitiu uma seção obrigatória ou citou a errada). A interseção — seção citada aplicada no código — o QA reverifica de forma independente por ser o gate ao stakeholder.
**Classificação:** fluxo (posicionamento do `/arc comply` e objeto de cada verificação de aderência) + formato de documento (linha de gate em `workflow.md`, linha de conflito em `artifact-ownership.md`).
**Registrada por:** SM, via `/sm review`. **Escopo fechado.** *(Deliberação e reavaliação do conjunto na resposta do `review`, não aqui — R17.)*

### O que mudou
| Documento | Mudança |
|---|---|
| `process/workflow.md` | **§4a nova** — "Aderência: `/arc comply` e a frente 2 do QA verificam objetos diferentes": o `/arc comply` **não é etapa do ciclo**, é revisão sob demanda em dois momentos (proativa antes do QA · rota de volta de achado de aderência ⚠️/❌ antes do `/dev resume`); tabela objeto × pergunta; critério verificável de que o veredito da frente 2 traz "seção exigida pelo item × seção citada" com quatro estados. §8 — gate novo: "seção de standard exigida pelo item presente no plano e aplicada no código · veredito · QA · R16 · §4a" |
| `process/artifact-ownership.md` | §3 — linha nova em "Conflitos comuns": frente 2 que parece repetir o `/arc comply` → checar o que o comply não vê (plano omitiu/errou a seção que o item exigia), ponteiro a `workflow.md` §4a |

### Por quê (modo de falha evitado)
A frente 2 do QA (v2.2) e `compliance-review.md:29` checavam ambos "seção de standard citada aplicada de fato" — trabalho e tokens potencialmente duplicados, e a frente 2 carregava nota provisória "pendente do SM". Sem a separação de objeto: ou o QA repete a revisão do Arquiteto (custo sem ganho), ou abandona a frente por parecer redundante — e aí ninguém pega o defeito que o autor do plano **estruturalmente não vê**: a seção obrigatória omitida ou a citada errada. O processo também se contradizia sobre quando o comply roda (`architect/README.md:51` "antes do QA" × `commands/qa.md:30` comply como remediação pós-QA) e `workflow.md` era silencioso.

### Resolução da contradição de fluxo
`/arc comply` **fora do ciclo**, sob demanda, nos dois momentos (antes do QA por iniciativa do Arquiteto · rota de volta de achado de aderência). **Não vira etapa formal** entre dev e QA — isso adicionaria uma invocação de agente por item, e a Opção C torna a frente 2 independente do comply de qualquer forma. `workflow.md` §4a é a fonte; os textos "antes do QA" em `architect/README.md:51` e `compliance-review.md:1` são roteados ao `/arc review`. Sem mudança de custo por item.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| QA | Frente 2 nomeia, por área de engenharia do item, a seção **exigida** × a seção **citada**; omissão ou erro de citação = achado de processo ao `/arc review`, não achado de código; a interseção é reverificada, não delegada ao comply |
| Arquiteto | `/arc comply` declarado sob demanda, não etapa de ciclo; o comply responde só pela **aplicação** do que citou, não pela completude da citação |
| SM | Verifica que o veredito da frente 2 traz a coluna "seção exigida × citada"; veredito que só replica a tabela do comply = achado de processo |

### Conflitos com o processo vigente
- **`architect/README.md:51` / `compliance-review.md:1` "antes do QA" × `commands/qa.md:30` comply como remediação pós-QA.** Resolvido: comply é sob demanda nos dois momentos; `workflow.md` §4a é a fonte; edições de texto roteadas ao `/arc review`.
- Nenhum conflito com R16 — a frente 2 já era consumo obrigatório; §4a só define o objeto. Nenhuma regra nova (R18 avaliada e descartada — ver resposta do `review`).

### Como saberemos que funcionou
- Todo veredito de frente 2 do período traz a coluna "seção exigida pelo item × seção citada"; ausência = achado de processo.
- Nenhum veredito de frente 2 que apenas reproduz a tabela passo × conforme do `/arc comply`.
- Ao menos um achado de "seção obrigatória omitida do plano" ou "seção citada errada" roteado ao `/arc review` em até 3 ciclos que toquem engenharia — sinal de que a frente pega o que o comply não vê. Zero em 6 ciclos com itens de engenharia → §4a encolhe para nota e a frente 2 volta a confiar no comply.
- **Footprint (§5c):** `/sm` (`agents/scrum-master.md` + `commands/sm.md`) = 11,3 KB · `roles/scrum-master/` = 119,3 KB ativo (+ 90,2 KB de `process-changelog-archive.md`, frio). Total do papel = 130,6 KB. Esta rodada: `workflow.md` 20,6 → 23,1 KB (+2,5); `artifact-ownership.md` 8,3 → 8,6 KB (+0,3); `process-changelog.md` +7,8 KB (entrada v2.4). Primeira medição do footprint do SM pós-v2.0 — sem valor anterior para Δ. **Remoção candidata p/ a próxima `review metrics`:** os dois parágrafos finais de `workflow.md` §5a ("O que o SM pergunta primeiro..." / "O que o SM escala...") reafirmam a tabela de passos e a §6 — colapsáveis a ponteiro, ~0,6 KB. Não removido agora — escopo fechado.

### Roteamentos
| Achado | Para quem |
|---|---|
| `compliance-review.md:29` e §2 do template não delimitam que o comply afere só a **aplicação** do que o plano citou; `compliance-review.md:1` e o título `architect/README.md:51` dizem "antes do QA" — refletir o posicionamento sob demanda de `workflow.md` §4a | **`/arc review`** — instrução pronta na resposta do `review` |
| Nota provisória da frente 2 (`quality-assurance/README.md:23`) "pendente de decisão do SM — changelog v2.2" — trocar pela redação final da Opção C (objeto da frente 2, quatro estados, coluna "seção exigida × citada" no `verdict.md`, ajuste em `skills.md` §9) | **`/qa review`** — instrução pronta na resposta do `review` |
| *(carona, roteamento pendente do PO — v2.3)* `deliverables/sdd/03-architecture.md` §2b diz "A tabela **V1–V17**" e não reflete V18–V21 | **`/arc review`** — mesma instrução da v2.3 |
| Com a v2.4, o changelog vivo passa de 3 entradas | **stakeholder** — arquivar a v2.1; não toquei no arquivamento (R17) |

### Pendente do stakeholder
- **`commands/qa.md:30`, `commands/arc.md:16`, `commands/team.md` (passo 6 do `cycle`):** propostas de uma linha cada, texto pronto na resposta do `review`, para alinhar a linguagem do comply ("sob demanda", rota de achado de aderência). Não obrigatórias; vigoram só após reiniciar a sessão.
- **Confirmar** que `/arc comply` permanece **fora do ciclo** (resolução do SM) — ou, se quiser o comply como etapa formal entre dev e QA, isso adiciona uma invocação de agente por item e precisa do seu aval.

---

## v2.3 — PO ganha a forma completa do RNF de performance e a cadeia RNF → V18 → veredito — 06/09/2026

**Instrução:** *(roteada pelo Arquiteto, `/arc review` das v2.1–v2.2)* "P1 cobra do PO uma forma de escrever RNF que os modelos dele não ensinam. Ensinar em `deliverables/sdd/01-requirements.md` a forma completa do RNF de performance — os cinco campos de P1, com exemplo preenchido e contraexemplo, mantendo o princípio que já está lá. Fazer `templates/requirement.md` carregar os cinco campos quando o requisito for de performance. Deixar explícita a cadeia: PO escreve o RNF com os cinco campos → Arquiteto transporta para a Ficha V18–V21 (V18 = lista fechada) → QA valida e registra três estados (dentro · fora · não exercitado); operação fora de um RNF não é medida por ninguém. Decidir se o critério de aceite de item que toca operação sob orçamento menciona desempenho explicitamente ou basta o RNF existir."
**Classificação:** formato de documento (modelo de entregável SDD-01 + template de requisito + template de aceite) + escopo de papel (o PO passa a responder pela completude do RNF de performance e por decidir o que entra em V18).
**Registrada por:** PO, via `/po review`. **Escopo fechado.** *(Deliberação e reavaliação do conjunto na resposta do `review`, não aqui — R17.)*

### O que mudou
| Documento | Mudança |
|---|---|
| `deliverables/sdd/01-requirements.md` | Segundo exemplo no bloco Estrutura (RNF de performance com os 5 campos). Bullet de Regras desdobrado (5 campos obrigatórios; faltando um, volta ao PO — §7 #18). **Seção nova "RNF de performance — a forma completa"**: tabela dos 5 campos com o erro que invalida cada um; exemplo preenchido (RNF-014, números ilustrativos); contraexemplo; subseção **"A cadeia"** (PO → Arquiteto/V18–V21 → QA/três estados) com a consequência "operação fora de um RNF não entra em V18 e não é medida por ninguém — o que entra é decisão do PO"; subseção sobre o critério de aceite de item que toca V18 |
| `roles/product-owner/templates/requirement.md` | Bloco **"Orçamento de desempenho"** (tabela dos 5 campos, obrigatório se o requisito fixa tempo de resposta ou vazão) antes do Critério de aceite; linha de critério condicional apontando o comando de V19. Duas Regras novas (5 campos obrigatórios; requisito que toca V18 menciona desempenho no critério — RNF não substitui). Exemplo novo de requisito de performance |
| `roles/product-owner/templates/acceptance.md` | Regra nova: aceite de item que toca V18 confere o estado do QA (dentro · fora · não exercitado) e a saída real do comando de V19; "fora" = rejeição, "não exercitado" sem motivo = rejeição |
| `roles/product-owner/README.md` | `/po requirement` ganha passo 4: requisito de performance carrega os 5 campos de P1 |
| `roles/product-owner/skills.md` | §3 ganha parágrafo: para RNF de performance "verificável" tem forma fixa — os 5 campos; "responder em 400 ms" sozinho não é RNF |

### Por quê (modo de falha evitado)
P1 (`implementation-principles.md` §5.6) e a Consequência #18 passaram a **devolver ao PO** todo RNF de performance sem cinco campos, e a frente 6 do QA (v2.2) reprova com base nisso — mas o material do PO só ensinava dois dos cinco campos ("500 ms no p95"). Um PO seguindo o modelo escreveria um RNF que o Arquiteto devolve, travando o item antes da construção. Sem a cadeia documentada do lado do PO, ninguém registrava que **V18 é lista fechada alimentada pelo RNF**: operação que o PO não colocasse num RNF ficava sem medição e sem responsável, e o "não exercitado" do QA parecia acidente, não decisão do PO.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| PO | RNF de performance sai com os 5 campos ou não é RNF; decide explicitamente quais operações entram em V18 (via RNF); no aceite de item que toca V18, confere o estado de desempenho e a saída de V19 |
| Arquiteto | Recebe do PO os 5 campos prontos para transcrever em V18–V21 (a cadeia agora está escrita dos dois lados) |

### Decisão — critério de aceite de item que toca operação sob orçamento
**O critério de aceite do item menciona o desempenho explicitamente** (operação, percentil, limiar), com "como verificar" apontando o comando de V19 — o RNF existir no documento **não basta**. Régua do PO: critério de aceite sem verificação não existe; "implementado" ≠ "funcionando". Número que só vive no documento de requisitos não prova que *aquela* entrega foi medida; para o QA tirar o item de "não exercitado" é preciso ter rodado o cenário, e isso só é cobrável se o critério do item declarar o estado e a saída esperados. Aplicado em `01-requirements.md`, `requirement.md` e `acceptance.md`.

### Conflitos com o processo vigente
- Nenhum. O material do PO era **incompleto** ante P1, não contraditório; o princípio "500 ms no p95" foi mantido e estendido, não substituído.

### Como saberemos que funcionou
- Zero RNF de performance sem os cinco campos entrando em Plano de Execução, em até 3 ciclos (mesmo indicador de standards v2.1, agora com o modelo que o sustenta).
- Todo item que toca operação de V18 tem, no critério de aceite, a linha de desempenho com o comando de V19 — verificável nos requisitos e nos aceites do período.
- Nenhum "não exercitado" no veredito do QA sem motivo declarado que o PO tenha aceitado.
- Sinal de excesso contrário: 3 ciclos sem nenhum RNF de performance escrito e sem item tocando V18 → "A forma completa" encolhe para ponteiro ao §5.6 do standard.
- **Footprint (§5c):** `/po` + `roles/product-owner/` = **25,8 → 29,1 KB** (+3,3 / +12,6%, dentro do teto de 20%), quase toda em `requirement.md` (+2,3). O modelo de entregável `deliverables/sdd/01-requirements.md` (fora da métrica de §5c): 2,5 → 6,3 KB. **Remoção candidata p/ a próxima `review metrics`:** o exemplo RF-017a de `requirement.md` e o exemplo ABC-01 de `acceptance.md` ilustram a mesma entrega (download assinado); um dos dois pode virar ponteiro (~0,8 KB). Não removido agora — escopo fechado.

### Roteamentos
| Achado | Para quem |
|---|---|
| `deliverables/sdd/03-architecture.md` (modelo do Arquiteto) diz "A tabela **V1–V17**" e lista campos só até "métricas, estágios de CI" — não reflete V18–V21 (criadas na v2.1) nem registra que os cinco campos de V18 chegam vindos do RNF de performance do `01-requirements` | **`/arc review`** — instrução: *"atualizar `deliverables/sdd/03-architecture.md` §2b: a Ficha vai até V21; acrescentar V18–V21 (operações sob orçamento, comando de carga, margem de ruído, ambiente/baseline) e registrar que os cinco campos de V18 vêm do RNF de performance do `01-requirements` — a Ficha transcreve, não origina o número."* |
| Com a v2.3, o changelog vivo passa de 3 entradas | **SM** — arquivar a mais antiga (v2.0); não toquei no arquivamento (R17) |

### Pendente do stakeholder
- **`agents/product-owner.md`** / **`commands/po.md`**: sem mudança obrigatória. Proposta opcional de uma linha em "Regras de conduta" do agente — texto pronto na resposta do `review`. Vigora só após reiniciar a sessão.

---

## v2.2 — QA alinhado a R16 e ganha a frente de desempenho; veredito endereçado ao stakeholder — 06/09/2026

**Instrução:** *(mandato ao QA, literal)* "Um ponto chave do qa é ser o gate para o stakeholder, ele é quem deve validar para responder ao stakeholder que eu tenho um produto de qualidade, seguro, performático, consistente com os requisitos e funcional. Falhas devem voltar para a construção e, dependendo do problema, resolução do time. Dependendo do problema necessitará de uma visão especialista mais aprofundada com o arquiteto." Derivadas: aplicar R16 ao QA em três camadas (espelhando o `/arc review` da v1.9); criar a frente de desempenho (roteamento da v2.1) — `implementation-principles.md` §5.6 e Ficha V18–V21, três estados (dentro do orçamento · fora · não exercitado), desvio de limiar = reprovação; resolver duas incoerências entre papéis.
**Classificação:** escopo de papel (QA) + formato de documento (veredito, registro de GAP, auditoria cruzada) + controle de qualidade novo (frente de desempenho) + fluxo (fronteira `/arc comply` × frente 2, roteada).
**Registrada por:** QA, via `/qa review`. **Escopo fechado.** *(Deliberação e reavaliação do conjunto ficam na resposta do `review`, não aqui — R17.)*

### O que mudou
| Documento | Mudança |
|---|---|
| `roles/quality-assurance/README.md` | Abertura: veredito **endereçado ao stakeholder** (qualidade, segurança, desempenho, requisitos, funcionalidade); PO segue dono do aceite de valor (matriz inalterada). `.team/standards/` entra em "Entradas" e em "Não faz" (é do Arquiteto). Frente 2 nomeia `<arquivo> §<n>`; desvio = **reprovação, não ressalva**. Frente 4 cita a fonte do limiar (§5.4/§5.5). **Frente 6 — Desempenho** (§5.6 P1–P6, V18–V21, três estados, evidência = saída real de V19). Seção nova "Eu valido contra `.team/standards/`, não escrevo" (tabela errado × certo, simétrica à do dev). Seção nova "Escada de falha": **construção (dev) → time (`/team`) → Arquiteto (`/arc question`/`plan`)**, com o que caracteriza cada degrau; PO como rota paralela |
| `roles/quality-assurance/skills.md` | **§9** distingue desvio de standard no código (achado = reprovação) de defeito no próprio standard (achado de processo → `/arc review`), com os três sinais e o que **não** é defeito. **§10** "Exercitar desempenho como número": lista fechada V18, evidência = saída de V19, três estados, item de V18 sem saída = achado bloqueante |
| `roles/quality-assurance/templates/verdict.md` | Linha **Desempenho** na tabela de frentes; evidência da `§` de standard na linha "Especificação técnica"; achados ganham coluna **Tipo (código/processo)** e "Volta para" cobrindo a escada; três regras novas (desvio de standard = reprovação; desempenho sempre num dos três estados; cobertura/desempenho sem saída no relatório não vai a "ok") |
| `roles/quality-assurance/templates/gap-record.md` | Campo **`Tipo: código | processo`** (espelha `plano | standard` do `gap.md` do dev) + tabela de contraste: achado de processo **não** abre item no registro de GAPs do projeto e não fecha com a decisão técnica |
| `roles/quality-assurance/templates/cross-audit.md` | Bloco novo "Achados de processo em `.team/standards/` — rota `/arc review`" + regra: incoerência de standard é achado de processo roteado, nunca GAP de projeto nem correção na auditoria |

### Por quê (modo de falha evitado)
R16 alcançou Arquiteto e dev (v1.9) mas **não o QA** — zero menções a `standards`/`R16` em `roles/quality-assurance/`. Sem isso: o QA rebaixa desvio de standard a ressalva (item passa com dívida invisível), ou reprova o dev por defeito do próprio normativo (que ele não tinha como cumprir) em vez de rotear ao dono. A frente de desempenho não existia porque desempenho não tinha forma de verificação até a v2.1; agora tem, então **critério verificável precisa entrar no veredito** — senão "performático" vira impressão ou some por omissão.

### Quem é cobrado de forma diferente
| Papel | O que muda |
|---|---|
| QA | Valida contra a `§` de standard citada no plano (desvio = reprovação); roda a frente 6 em todo item que toca V18; classifica cada achado por Tipo e por degrau da escada; nunca edita `.team/standards/` |
| Arquiteto | Recebe do QA **achado de processo** (defeito de standard) como insumo do `/arc review` seguinte, ao lado do 🔺 GAP do dev |
| stakeholder | Recebe veredito que se declara endereçado a ele, com um dos três estados de desempenho sempre presente |

### Conflitos com o processo vigente
- **Frente 2 × `compliance-review.md:29` (`/arc comply`)** — ambos checam "seção de standard citada aplicada de fato"; possível trabalho duplicado. **É questão de fluxo — não resolvido aqui:** roteado ao `/sm review` com duas posições. Frente 2 redigida nomeando o standard (instrução explícita), com nota de que a profundidade ante o `/arc comply` aguarda o SM.
- **`delivery-report.md:52` define conduta do QA** ("o QA trata como não verificado") sem que os documentos do QA a registrassem. **Resolvido registrando a conduta** em `verdict.md` (Regras) e `skills.md` §10 — conduta minha a documentar, sem roteamento.
- Nível 2 afrouxando nível 1: nenhum — QA só consome.

### Como saberemos que funcionou
- Nenhum veredito de item que toca V18 omite a frente 6; cada um traz um dos três estados ("não exercitado" com motivo conta como sucesso).
- Todo desvio de standard sai como reprovação (não ⚠️); todo achado de processo aparece no roteamento do veredito **e** na fila do `/arc review` seguinte.
- Zero commits de `/qa` tocando `.team/standards/**` (violação de R16, verificável no histórico).
- Sinal de excesso contrário: 3 ciclos sem item tocar V18 e sem achado de processo → frente 6 encolhe para nota, §10 vira ponteiro.
- **Footprint (§5c):** `/qa` + `roles/quality-assurance/` = **27,4 → 38,7 KB** (+11,3 / +41%; toda em `README.md` +5,1 e `skills.md` +3,3). Cresce acima do limiar de 20% de §5c, mas com regra nova (R16 no QA) e frente nova (6) que a justificam. **Remoção candidata p/ a próxima `review metrics`:** `skills.md` §7 e §8 reexplicam a auditoria de dois passes e a linha de base que `cross-audit.md` e o roteiro `/qa baseline` já especificam — colapsáveis a ponteiros, ~1,2 KB. Não removidas agora (escopo fechado).

### Roteamentos
| Achado | Para quem |
|---|---|
| Fronteira `/arc comply` × frente 2 na checagem da `§` de standard aplicada de fato — possível duplicação de trabalho e de tokens | **`/sm review`** — instrução: *"decidir a divisão de trabalho entre `/arc comply` e `/qa <ID>` na verificação de aderência à seção de standard citada no plano. Posição A: QA confia no `/arc comply` (pré-checagem do dono editorial, 'antes do QA') e só amostra quando ele foi pulado, houve GAP de standard no item, ou outra frente aflora divergência. Posição B: QA verifica de forma independente por ser consumidor obrigatório (R16) e por o veredito ser o gate ao stakeholder — como já faz a frente 3 de segurança apesar do checklist no plano. Ajustar a nota da frente 2 do QA conforme a decisão."* |
| Com a v2.2, o changelog vivo passa de 3 entradas | **SM** — arquivar a mais antiga (não toquei no arquivamento — R17) |

### Pendente do stakeholder
- **`agents/quality-assurance.md`** e **`commands/qa.md`**: "cinco frentes" → "seis frentes", com a frente 6 (Desempenho) conforme a frente 6 do roteiro. Texto pronto na resposta do `/qa review`. Vigora só após reiniciar a sessão.
- **Decisão de fluxo** roteada acima (fronteira `/arc comply` × frente 2) — o QA não a resolve sozinho.

---

## v2.1 — PERF-TEST fechada: desempenho vira obrigação verificável nos dois níveis do `standards/` — 06/09/2026

**Instrução:** *(mandato ao QA)* "ele é quem deve validar para responder ao stakeholder que eu tenho um produto de qualidade, seguro, **performático**, consistente com os requisitos e funcional" — derivada: "feche PERF-TEST em `.team/standards/` respeitando os dois níveis; cada obrigação nova precisa de como se verifica; não invente threshold numérico universal".
**Classificação:** conteúdo normativo (níveis 1 e 2) + regra nova com gate + formato de documento (Ficha e quadro de verificação).
**Registrada por:** Arquiteto, via `/arc review`. **Escopo fechado** — só PERF-TEST. *(8,1 KB: acima do alvo de 6 de R17, dentro da barreira de 10; cobre cinco documentos e três roteamentos com instrução literal.)*

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `standards/implementation-principles.md` | **§5.6 nova** · §5.1 · §7 · §8 · v1.0→**1.1** | §5.6 "Desempenho — RNF verificável, orçamento e regressão", seis obrigações com verificação: **P1** RNF só existe com cinco campos (operação · percentil · limiar · condição de carga · ambiente); **P2** orçamento é lista fechada, com a fronteira "fora da lista não bloqueia" e o estado válido "não exercitado"; **P3** cenário é código versionado com o limiar dentro dele e saída ≠ 0, sem dado pessoal de produção; **P4** baseline medida, nunca declarada; **P5** regressão = piora acima da **margem medida**, e quando bloqueia; **P6** evidência é a saída real, e quando se exercita. §5.1 ganha o nível **Carga**; §7, as linhas **18–22**; §8, o passo 7 |
| `standards/implementation-principles.md` | §6 — Ficha | **V18–V21 novas**: operações sob orçamento (5 campos) · ferramenta e comando de carga por unidade implantável · **margem de ruído medida** · ambiente e onde vive a baseline. "Nenhuma operação" é resposta válida — **escrita**, não omitida |
| `standards/implementation-guide.md` | Pendências · §9.1 · **§9.6 nova** · v3.2→**3.3** | PERF-TEST **fechada**. Ferramenta **decidida**: k6 na borda HTTP (cenário fora da solution, `thresholds` com exit ≠ 0), NBomber só para alvo não-HTTP. Layout `tests/perf/`, forma obrigatória do cenário, seis regras com verificação, comando local |
| `standards/implementation-quality.md` | Pendências · Visão Geral · §4 · **§4.2 nova** · §5 · v1.3→**1.4** | PERF-TEST **fechada**. Estágio `test-perf` com **dois jobs distintos**: `perf-budget` (limiar de V18) e `perf-regression` (baseline + margem de V20). Quatro linhas novas no "o que bloqueia o merge" |
| `standards/README.md` | Índice · "Por dúvida" | Rota de leitura de desempenho pelos três documentos, com a guarda "os números são do projeto, na Ficha V18–V21" |

### Por quê
Enquanto PERF-TEST era "Definição Futura", **desempenho não tinha forma de verificação** — e critério sem verificação não entra no veredito. Restavam dois modos de falha: o QA declarar "performático" por impressão (aprovação sem evidência, o oposto do mandato) ou performance sumir do veredito por omissão. Agora só há três estados, todos explícitos: **dentro do orçamento**, **fora** (exit ≠ 0) ou **não exercitado** (V18 vazia). O nível 1 fixa a obrigação sem um único número: normativo agnóstico com limiar de latência estaria acomodando um caso de produto, o que a §10 das skills do Arquiteto proíbe.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Arquiteto | Preenche V18–V21 na Ficha de todo projeto (vazia é resposta; ausente não é) e cita §5.6 no passo de plano que toca operação sob orçamento |
| dev | Item que toca operação de V18 traz a **saída real** do comando no relatório; cenário sem `thresholds` não conta como entregue |
| QA | Ganha do normativo o que faltava para julgar desempenho — a frente em si é dele (ver roteamento) |
| PO | RNF de performance sem os cinco campos **volta para ele**; o item não entra em construção (§7 #18) |

### Conflitos com o processo vigente
- **Nível 2 afrouxando o nível 1:** nenhum — §9.6 e §4.2 só traduzem ferramenta, caminho e comando.
- **Ferramenta não-.NET num perfil .NET (k6):** resolvido em §9.6 — o perfil descreve a stack do produto, não obriga o teste de carga à mesma linguagem; cenário fora da solution é o que impede ele referenciar tipo interno.
- **Bloquear regressão relativa × gate que trava o time:** resolvido com válvula visível — a saída é atualizar a baseline no mesmo merge, o que põe a piora no diff, não no log do pipeline.
- **Escopo antecipado (princípio 5) × medir performance:** resolvido pela fronteira de P2 — mede-se só operação declarada em V18.

### Como saberemos que funcionou
- **Toda Ficha de Vinculação tem V18–V21 preenchidas ou declaradas vazias com motivo** — contável nas fichas dos documentos de arquitetura; linha ausente é achado.
- **Nenhum veredito do QA omite desempenho** — cada um traz um dos três estados; "não exercitado" conta como sucesso do normativo, não como falha.
- **Zero RNF de performance sem os cinco campos entrando em Plano de Execução**, em até 3 ciclos.
- **Sinal de excesso na direção contrária:** se em 3 ciclos nenhum projeto declarar uma operação em V18 e nenhum GAP citar §5.6, a seção encolhe para nota — skills do Arquiteto §10, não reforço da regra.
- **Footprint (PDCA, workflow §5c):** `.team/standards/` ≈ 117,4 → **135,5 KB** (≈ +18 KB / +15%), sendo 13,2 KB nas três seções novas. É a maior adição de uma rodada até aqui, e fecha a última pendência que impedia uma frente inteira de validação. **Nenhuma remoção candidata** — escopo fechado; a próxima `review metrics` do Arquiteto deve olhar §9.6 e §4.2 primeiro, por serem os blocos mais novos e menos exercitados.

### Roteamentos desta rodada
| Achado | Onde | Para quem |
|---|---|---|
| A frente de performance do QA não existe: as cinco frentes não a citam | `roles/quality-assurance/*` | **`/qa review`** — instrução: *"crie a frente de desempenho citando `implementation-principles.md` §5.6 e a Ficha V18–V21: o veredito registra um de três estados (dentro do orçamento · fora · não exercitado), a evidência é a saída real do comando de V19, e desvio de limiar é reprovação, não ressalva"* |
| O modelo de RNF do PO não cobra os cinco campos de P1 | `deliverables/sdd/01-requirements.md` · `roles/product-owner/templates/requirement.md` | **`/po review`** — instrução: *"RNF de performance declara operação · percentil · limiar numérico · condição de carga (taxa/usuários e duração) · ambiente; sem os cinco campos, não entra em construção (`implementation-principles.md` §5.6 P1)"* |
| Com a v2.1, o changelog vivo fica com **4** entradas — o teto é 3 | `process-changelog.md` | **SM** — arquivar a v1.8; não toquei no arquivamento |

### Pendente do stakeholder
- **Decisão de ambiente e custo (única, e é dele):** onde a carga roda — ambiente dedicado ou staging compartilhado — e quem paga a janela de execução. O normativo exige que a resposta seja **escrita em V21**; ele não pode escolher por ninguém. Enquanto não houver ambiente, o estado correto é "não exercitado", não "aprovado".
- **`agents/` e `commands/`:** nada a propor nesta rodada.

---

## v2.0 — Changelog arquivado, contrato do `review` extraído, ciclo de eficiência PDCA e teto por entrada (R17) — 06/09/2026

**Instrução:** "o importante é que o time se aperfeiçoe continuamente, então os documentos envolvidos por cada role deve validar essa eficiência em um modelo tipo PDCA"; criar um teto por entrada de changelog que impeça a inflação sem custar rastreabilidade; corrigir o registro da R16 (base de referência comum já decidida).
**Classificação:** fluxo/cerimônia (PDCA sobre gatilhos existentes) + formato de documento (retrospectiva, changelog) + regra nova (R17) + correção de registro (R16) + estrutura de `.team/` já aplicada pelo stakeholder (arquivamento do changelog, extração do contrato do `review`).
**Registrada por:** SM, via `/sm review`. **Aplica R17 a si mesma** — primeira prova do teto: cobre cinco mudanças em ~7 KB (acima do alvo de 6, bem abaixo da barreira de 10), com a deliberação fora da entrada.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `process/process-changelog.md` + `process-changelog-archive.md` | topo · "Teto de leitura" · "Versões arquivadas" | *(mecânico, stakeholder)* mantém as 3 entradas recentes + tabela de arquivadas; v1.6–v1.0 movidas **íntegras** para o arquivo (82 KB → 43,9 KB). Arquivar é relocar, não reescrever — o invariante "entrada antiga nunca muda" segue |
| `commands/review-contract.md` | arquivo novo (4,4 KB) | *(mecânico, stakeholder)* núcleo comum do `review` (4 passos, tabela de reavaliação, limites, modos auxiliares) extraído dos 5 comandos; lido só no modo `review`. Cada comando mantém inline só o **alcance** e os **cuidados** do papel |
| `process/working-rules.md` | Bloco C · **R17 nova** · "Como o SM aplica" (linha + parágrafo PDCA) · "Resumo em uma tela" | R17: entrada de changelog registra a **decisão, não a deliberação** — alvo ~6 KB, barreira 10 KB, campos fixos do modelo; raciocínio de uma vez sai da entrada (vai para a resposta do `review` ou para nota de racional no documento normativo, modelo `artifact-ownership.md` §1a); correção é addendum datado |
| `process/workflow.md` | §5 (2 linhas) · **§5c nova** | §5c: PDCA de eficiência mapeado em gatilhos que já existem — **Plan** em `review metrics`, **Do** na operação + `/<papel> review`, **Check** no `review` sem instrução + retrospectiva, **Act** em `review metrics`. Métrica por papel (KB de `agents/`+`commands/`+`roles/<papel>/`), gatilhos de limiar, onde fica registrado |
| `templates/retrospective.md` | métricas · Regras | Linha "carga fixa dos documentos do processo (KB): atual / retro anterior / Δ · causa · ação" como fase Check, série contínua entre giros; bullet de Regras explicando a medição e o encaminhamento a `review metrics` |
| `roles/scrum-master/skills.md` | §7 | Métrica "footprint dos documentos" por papel |
| `.team/README.md` | "Regras que governam todos" | "16 regras … R13-R16" → "17 regras … R13-R17" |
| `process-changelog.md` v1.8 e v1.9 | "Pendente do stakeholder" | Addendum datado marcando a R16 resolvida — texto original intacto |

### Por quê
1. **A eficiência dependia de faxina do stakeholder.** O arquivamento e a extração do contrato foram feitos à mão porque nenhum gatilho do time media o custo dos próprios documentos. O PDCA de §5c põe a medição (em KB) no `review` sem instrução e na retrospectiva, e o corte no giro de `review metrics` — os gatilhos já existiam; faltavam a métrica e o alvo (uma remoção candidata por giro).
2. **A entrada de changelog inflou 12× em 9 versões** (v1.0 = 1,4 KB → v1.8 = 17,1 KB). A v1.8 é grande por deliberação repetida e por conteúdo que já está em `artifact-ownership.md` §1a e em `deliverables/README.md` — não por decisão que só existe ali. R17 separa registro permanente (fica) de raciocínio de uma vez (sai), preservando a análise de conflito como **uma linha de veredito** por conflito e como nota de racional no documento normativo que ela governa.

### Correção de registro — R16 "base de qualidade compartilhada"
v1.8 e v1.9 deixaram pendente a leitura de "compartilhada". **Stakeholder decidiu: base de referência comum** — Arquiteto dono editorial, dev e QA consumidores. O modelo editor/consumidores já aplicado vale sem alteração; a leitura "caneta compartilhada para o dev" fica descartada e a v1.3 não reabre. Addendum datado anexado às duas entradas, sem tocar o texto original.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Todo papel com `review` | No `review` sem instrução, mede o footprint dos próprios documentos e compara com o valor anterior; footprint que cresce sem regra ou cerimônia nova é candidato a corte, não a nota |
| SM | Na retrospectiva mede o footprint total do processo e registra a série; no giro de `review metrics` consolida a tabela por papel e tira **uma** remoção; toda entrada de changelog que escrever cabe em R17 (10 KB é barreira) |

### Conflitos com o processo vigente
Nenhum. R17 reforça o invariante do changelog ("entrada antiga nunca é reescrita"): arquivar e anexar addendum datado não são reescrita. O PDCA não cria cerimônia — usa `review metrics`, retrospectiva e `review` sem instrução, todos já normativos.

### Como saberemos que funcionou
- **Indicador primário — carga fixa por invocação (KB), antes → depois** *(medido pelo stakeholder nesta rodada)*: `/sm` 14,2→11,3 · `/arc` 14,0→11,9 · `/qa` 12,3→10,3 · `/po` 10,3→8,2 · `/ux` 11,2→9,2 · `/dev` 7,5 (inalterado). Total dos 5 comandos: 28,0→17,0 KB (**−39%**). Zero links quebrados.
- **R17:** nenhuma entrada de changelog acima de 10 KB a partir desta; v2.0 fecha em ~7 KB cobrindo cinco mudanças. As três anteriores — v1.7 (11,7), v1.8 (17,1), v1.9 (11,5) — teriam disparado a barreira.
- **PDCA:** a cada giro de `review metrics`, a tabela de footprint por papel existe e o período produz ao menos uma remoção candidata nomeada; o footprint total de `.team/` não cresce dois giros seguidos sem remoção.
- **Sinal de excesso na direção contrária:** se em 3 giros nenhuma remoção for possível e nenhum footprint crescer, baixar a cadência de medição para cada 6 retrospectivas.

### Pendente do stakeholder
- **`agents/scrum-master.md:45`** — "As 16 regras … método R13-R16" → "As 17 regras … método R13-R17".
- **`commands/review-contract.md`** (bullet `review metrics`) — acrescentar: "inclui o giro **Act** do ciclo de eficiência (workflow §5c) — cada papel reporta o footprint dos próprios documentos, o SM consolida na tabela por papel e a proposta única do período pode ser uma remoção".
- **`commands/sm.md`** (opcional, modo `review`) — uma linha lembrando que `review metrics` é o giro Act do PDCA de eficiência.
- Mudança de comportamento de agente/comando só vigora após **reiniciar a sessão**.

### Roteamentos desta rodada
Nenhum. Todos os documentos tocados estão no alcance do `/sm review` (normativos que governam todos + roteiro/skills/templates do SM + curadoria do `.team/README.md`). Os papéis PO, Arquiteto, UX e QA passam a medir o próprio footprint no `review` sem instrução por força de R17/§5c — é aplicação de regra, não edição dos documentos deles; cada um pode tornar a medição explícita no próprio texto no seu próximo `/<papel> review`.

---

## v1.9 — Arquiteto e dev revistos à luz de `.team/standards/` como base compartilhada; GAP de tipo `standard` ganha forma — 05/09/2026

**Instrução:** "reveja o roteiro e as skills do Arquiteto e do dev à luz de `.team/standards/` como base de qualidade compartilhada (R16 / artifact-ownership §1a): o Arquiteto é dono editorial e responde pela coerência nível 1 × perfis de nível 2; o dev é consumidor obrigatório — aplica a seção citada no plano e levanta 🔺 GAP quando o standard tem contradição, lacuna ou regra inverificável, sem corrigir de passagem; atualize o caminho para `.team/standards/` e a referência ao novo diretório de primeiro nível; e ajuste `.team/standards/README.md` conforme o roteamento acima"
**Classificação:** escopo de papel (Arquiteto e dev) + formato de documento (modelos de plano, GAP, relatório de entrega, revisão de aderência, decisão técnica) + conteúdo normativo (`.team/standards/`)
**Registrada por:** Arquiteto, via `/arc review` — roteamento da v1.8. **Cobre as duas execuções do mesmo `/arc review`**: a primeira foi interrompida por erro de API antes de registrar; esta entrada consolida tudo.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `standards/README.md` | cabeçalho · **tabela R16 nova** · "Como usar" | "Pasta do Arquiteto" → "**normativo de engenharia do time, mantido pelo Arquiteto**", diretório de primeiro nível irmão de `deliverables/`. Tabela quem escreve / quem consome / **canal de defeito por papel** (dev: 🔺 GAP; QA: achado de processo), regra de desempate e subtabela "Como consome" por papel |
| `standards/implementation-security-lgpd-copyright.md` | cabeçalho · nota de agnosticismo | Ponteiro de aplicação concreta passa a `.team-project/README.md` §4 (sem nome de produto). **`Nível: transversal`** acrescentado ao cabeçalho, para casar com a coluna "Nível" do índice de `standards/README.md`. Versão 1.0 → **1.1** |
| `standards/implementation-guide.md` | **linha 17** · cabeçalho | **Vazamento de contexto de produto removido:** o exemplo `../sdd/03-architecture.md` "para a plataforma Ploteon" foi trocado pelo ponteiro genérico `.team-project/README.md` §4. Era a única ocorrência de nome de produto em todo o `.team/` fora deste changelog. Versão 3.1 → **3.2** |
| `roles/architect/README.md` | tabelas de responsabilidade · **"Dono editorial de `.team/standards/` (R16)" nova** · `/arc plan` · `/arc review` · "Como sei que estou funcionando" · "Documentos que administro" | Formaliza o papel de **dono editorial** e as três obrigações que decorrem dele (citar a seção em todo plano de engenharia; responder pela precedência nível 1 × nível 2; tratar 🔺 GAP de standard e achado do QA como insumo obrigatório do `review` seguinte). `/arc plan` passa a exigir citação **com número** e proíbe liberar plano que dependa de standard defeituoso |
| `roles/architect/skills.md` | §6 · §9 · **§10 nova** | §10 "Manter um normativo que outros dois papéis consomem": escrever para quem consome (obrigação + **como se verifica** + fronteira), guardar a precedência nível 1 × nível 2, tratar defeito reportado como defeito (destravar o item primeiro, corrigir no `review`), e o sinal de que o normativo virou enfeite — três ciclos sem citação e sem defeito → **encolher** |
| `roles/architect/templates/execution-plan.md` | §3 (campo novo) · §8 · **regra 10 nova** | Campo **"Standard aplicável: `<arquivo>` §`<n>`"** por passo, obrigatório quando o passo tem regra de engenharia. Item fixo em "onde parar e perguntar": standard contraditório/lacunar/inverificável → 🔺 GAP. Regra 10: "seguir os standards" não é citação |
| `roles/architect/templates/compliance-review.md` | §2 (linha nova) · §5 | Linha de verificação "seção de standard citada em cada passo **aplicada de fato** no código"; §5 passa a registrar o defeito de standard levantado no item, que entra na fila do próximo `/arc review` |
| `roles/architect/templates/technical-decision.md` | Classificação · Regras | Nova classificação **"Defeito no standard"** — decidir agora para destravar **e** enfileirar no `/arc review`; regra explícita de nunca editar `.team/standards/` no meio de um item nem mandar "ignorar a regra por enquanto" sem registro |
| `roles/developer/README.md` | tabelas · **regra 8 nova** · **"`.team/standards/` — eu consumo, não escrevo" nova** · roteiro (passo 2a) · lista de gaps | Standards entram como **entrada** do papel. Tabela de 4 situações errado × certo. Passo 2a do roteiro: ler **só** as seções citadas (R3). Frase fechada: "eu **nunca** edito arquivo em `.team/standards/`" |
| `roles/developer/skills.md` | §8 · **§9 nova** · §9→§10 | §9 "Consumir o normativo de engenharia sem editá-lo": ler só o que o plano citou; **tabela dos três sinais de defeito** (contradição · lacuna · regra inverificável) e o que **não** é defeito (não entendi / dá trabalho / eu faria diferente); rotear, nunca consertar — com as três saídas erradas nomeadas. §8 passa a citar §4.4 e troca "~50 linhas, 10 caminhos" pelos limites exatos da fonte única (50 linhas, **10 de complexidade ciclomática**, 4 parâmetros) |
| `roles/developer/templates/gap.md` | bloco do modelo · "quando levantar" · **seção nova** · "quando não levantar" · regras · exemplo 2 | Campo **`Tipo: plano | standard`** no modelo, com duas linhas próprias (`Standard citado` + `Defeito`). Seção nova caracterizando o defeito de standard, com o que **não** é defeito. Regra nova: **GAP de tipo `standard` não fecha com a resposta** — a decisão destrava o item, o documento se corrige no `/arc review`. Exemplo 2 completo, do tipo `standard` |
| `roles/developer/templates/delivery-report.md` | campo "Gaps levantados" · Regras | Gap passa a declarar o tipo. Duas regras novas: GAP de tipo `standard` **permanece no relatório mesmo depois de respondido** (é a trilha que o leva ao `review`); e **nenhum arquivo de `.team/standards/` aparece em CRIADOS/ALTERADOS/REMOVIDOS** |

### Por quê
R16 (v1.8) criou o modelo **editor / consumidores** mas parou na porta dos papéis: os documentos do Arquiteto ainda tratavam `standards/` como pasta própria, e os do dev não diziam **o que fazer** ao encontrar um standard quebrado. Sem isso, R16 falha de dois jeitos previsíveis. Do lado do dev: ele topa com uma contradição no meio do passo e resolve como sempre se resolveu — improvisando uma leitura e seguindo, ou "arrumando" o texto de passagem. Nos dois casos o normativo deriva sem ninguém notar, que é exatamente o que R16 existe para impedir. Do lado do Arquiteto: sem a citação **com número** no plano, "siga os standards" vira fórmula, o dev não lê nada e o normativo vira enfeite.

A peça que faltava era **operacional, não conceitual**: o dev júnior precisa reconhecer o defeito por sinal objetivo (são três, e só três), saber que isso tem um tipo de GAP próprio, e saber que a resposta do Arquiteto destrava o item mas **não** fecha o defeito do documento. Daí o `Tipo:` no modelo de GAP e a permanência dele no relatório — é a trilha física que faz o defeito chegar ao `/arc review` seguinte, que é o indicador (c) da v1.8.

O vazamento "Ploteon" no `implementation-guide.md:17` é do mesmo problema, pela outra ponta: um guia que se declara agnóstico três linhas acima e cita um produto na quarta ensina, pelo exemplo, que dá para acomodar o caso do projeto atual no normativo. Como `.team/` viaja intacto para o próximo projeto, o nome erraria de dono na primeira replicação.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda para ele |
|---|---|
| Arquiteto | Todo passo de plano com regra de engenharia cita `<arquivo> §<n>` — sem número não conta. Responde pela precedência nível 1 × nível 2 como defeito de documento. GAP de standard e achado do QA são **insumo obrigatório** do `/arc review` seguinte, decididos ou adiados com motivo escrito. Não libera plano que dependa de standard sabidamente defeituoso |
| dev | Lê as seções citadas (só elas — R3) e as aplica como se fossem o plano. Defeito de standard vira 🔺 GAP de **tipo `standard`**, com `<arquivo> §<n>`, e a codificação para. O GAP fica no relatório mesmo depois de respondido. Nunca edita `.team/standards/` |
| QA | Nada muda **por esta entrada** — os documentos do QA são de outro papel e foram roteados ao `/qa review` na v1.8. Ver "Roteamentos" abaixo: o roteamento continua **aberto** |
| SM | Ganha duas evidências físicas para verificar os indicadores de R16: o campo "Standard aplicável" nos planos e o `Tipo:` dos GAPs nos relatórios |

### Conflitos com o processo vigente
**Nenhum aplicado, um herdado e ainda aberto.**

1. **Sem conflito novo.** A instrução usa "base de qualidade compartilhada"; o stakeholder confirmou na v1.8 que isso significa **base de referência comum**, não caneta compartilhada. Tudo o que esta entrada aplica ao dev é consumo e roteamento de defeito — nenhuma linha lhe dá escrita em `.team/standards/`. O invariante de dono único e a v1.3 (o dev não revisa o próprio normativo) ficam intactos.
2. **Herdado da v1.8, ainda aberto:** se "compartilhada" significar co-autoria do dev, esta entrada precisaria ser revista junto com a v1.8. Enquanto não houver resposta, vale o modelo editor/consumidores.

### Como saberemos que funcionou
Quatro indicadores, em até três ciclos — os dois primeiros são os que faltavam para fechar os indicadores (a) e (c) da v1.8:

(a) **Todo passo de plano com regra de engenharia traz o campo "Standard aplicável" preenchido com número de seção** — contável nos planos de `.team-project/architect/plans/`. Passo com "n/a" é aceitável; passo sem o campo, ou com "siga os standards", conta como falha de formato.
(b) **Todo 🔺 GAP declara `Tipo:`**, e todo GAP de tipo `standard` aparece na seção "Gaps levantados" do relatório **e** na fila do `/arc review` seguinte — rastreável do relatório ao changelog, sem depender da memória de ninguém.
(c) **Zero edições de `.team/standards/` fora de `/arc review`** — verificável no histórico do repositório: commit que toca `.team/standards/**` sem entrada correspondente aqui é violação de R16.
(d) **Zero nomes de produto em `.team/`** fora deste changelog — verificável por busca textual do nome do produto do projeto corrente; hoje em **zero ocorrências**.

**Sinal de excesso, na direção contrária:** se em três ciclos nenhum GAP de tipo `standard` for levantado **e** nenhum plano precisar citar uma seção, o normativo não está sendo exercitado — e a ação, pela §10 das skills do Arquiteto, é **encolher o normativo**, não reforçar a regra.

### Roteamentos desta rodada
| Achado | Onde | Para quem |
|---|---|---|
| Os documentos do QA (`README.md`, `skills.md`, `templates/*`) **não citam `.team/standards/` uma única vez** — nem o consumo obrigatório, nem a reprovação por desvio de standard, nem o achado de processo como canal. O roteamento da v1.8 ao `/qa review` **segue aberto**: é a única ponta de R16 que nenhum papel documentou ainda | `roles/quality-assurance/*` | **`/qa review`** — instrução da v1.8, inalterada |

### Pendente do stakeholder
- **Herdado da v1.8:** confirmar a leitura de "compartilhada" (base de referência comum — já aplicado — **ou** caneta compartilhada para o dev, que contradiz a v1.3).
  - **↳ Resolvido em v2.0 (2026-09-06):** stakeholder confirmou — **base de referência comum**: Arquiteto dono editorial, dev e QA consumidores. O conflito herdado da v1.8 está fechado; o modelo editor/consumidores aplicado nesta entrada vale sem revisão.
- **`commands/dev.md`** (proposta nova, opcional): no item 5, acrescentar que o 🔺 GAP declara `Tipo: plano | standard`, e que o de tipo `standard` cita `<arquivo do standard> §<n>` além do `arquivo:linha`. O modelo já cobre; é ponteiro de conveniência.
- As propostas de `agents/` e `commands/` da v1.8 **já foram aplicadas** pelo stakeholder (`commands/arc.md`, `commands/qa.md`, `agents/architect.md`, `agents/developer.md`, `agents/quality-assurance.md`, `agents/scrum-master.md`) e estão **coerentes** com o que esta entrada escreveu — conferido em `agents/developer.md:20` e `commands/arc.md:25/31/33/37/51`. Nada a repropor.

---

## v1.8 — `standards/` promovido a diretório de primeiro nível e reclassificado como base de qualidade compartilhada (R16) — 05/09/2026

**Instrução:** "o que está no standards deve ser a base de qualidade de trabalho de revisão compartilhada entre o architect, developer e quality-assurance acho melhor revisar esses papéis considerando esses documentos e colocar a pasta standards no nível do deliverables"
**Classificação:** propriedade de artefato (novo modelo de dono para `.team/standards/`) + regra que governa todos (R16, método) + estrutura de `.team/` (mudança física já aplicada pelo stakeholder) + roteamento aos papéis Arquiteto, dev e QA + comportamento de agente/comando (proposto, não aplicado)
**Registrada por:** SM, via `/sm review`

### Contexto — o que já estava feito quando esta entrada foi escrita
O stakeholder já havia aplicado no disco, com todas as referências reescritas e validadas (zero links quebrados):
1. `docs/team/` → `.team/` e `docs/team-project/` → `.team-project/`, na raiz do repositório.
2. `.team/roles/architect/standards/` → `.team/standards/`, irmã de `deliverables/`.

Esta entrada trata só da **parte normativa**: o modelo de propriedade, a regra, e a atualização dos documentos de processo.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/working-rules.md` | **Bloco C · R16 nova** · "Como o SM aplica" (2 indicadores novos) · "Resumo em uma tela" | R16: `.team/standards/` é base de qualidade comum de Arquiteto, dev e QA — **dono editorial único** (Arquiteto, muda só por `/arc review`), **consumo obrigatório** (dev aplica no plano, QA valida contra), **defeito roteado** (dev por 🔺 GAP, QA por achado de processo, os dois ao Arquiteto). Traz o que evita e como o SM verifica |
| `roles/scrum-master/process/artifact-ownership.md` | matriz (linha `standards`) · **§1a nova** | Caminho `team/standards/**` → `.team/standards/**`; dono passa a "Arquiteto (dono editorial) · dev e QA consumidores obrigatórios". §1a explica por que "base compartilhada" **não** afrouxa o invariante de dono único: a caneta continua sendo de um só; o compartilhado é a obrigação de consumo e o direito de levantar defeito. Tabela por papel + regra de desempate |
| `roles/scrum-master/process/workflow.md` | §6 (escalação) · §8 (gates) | Linha de escalação nova: `defeito em .team/standards/ ──▶ Arquiteto ──▶ /arc review`. Gate novo: "Plano cita a seção de `.team/standards/` que a mudança de engenharia toca" bloqueia construção |
| `roles/scrum-master/templates/retrospective.md` | Métricas do período | Duas linhas novas ligadas a R16 |
| `roles/scrum-master/README.md` | "Como sei que estou funcionando" | Bullet sobre R16 |
| `README.md` (raiz de `.team/`) | árvore de estrutura · tabela "Cada pasta em `roles/`" · "Regras que governam todos" · tabela de alcance de `review` | `standards/` sai da subárvore de `roles/architect/` e entra como diretório de primeiro nível, irmão de `deliverables/`, com os 4 arquivos listados. Removida a linha "*(só no Arquiteto)*" da tabela de `roles/` e substituída por um parágrafo "Fora de `roles/`" com o modelo de R16. "15 regras (… R13-R15)" → "16 regras (… R13-R16)". Linhas de `/arc review` e `/qa review` anotadas com o papel de cada um sobre `standards/` |
| `deliverables/README.md` | tabela "Conjuntos" · "Cobertura por papel" | Linha "Padrões de engenharia" marcada *(relacionado — não é entregável)* + nota explicando por que não é um quinto conjunto: é normativo/guia, não é elaborado nem versionado por projeto, o QA valida a entrega *contra* ele e não *ele*. "Cobertura por papel" passa a dizer que o Arquiteto é **dono editorial** dos padrões, que não são entregável |

### Por quê
Dois problemas, e a instrução resolve os dois.

1. **`standards/` estava escondido dentro de um papel.** Vivia em `roles/architect/standards/` e a tabela de `.team/README.md` dizia "*(só no Arquiteto)*" — o que fazia dele um documento privado de um papel, quando na prática o dev executa contra ele e o QA valida contra ele todo ciclo. Promovê-lo a diretório de primeiro nível, irmão de `deliverables/`, alinha a estrutura ao uso real: é normativo do time, não pasta de um papel.
2. **"Base compartilhada" ameaçava o invariante de dono único da matriz de propriedade.** Se três papéis "compartilham" um documento, quem decide quando discordam? E o dev não tem `review` — como propõe mudança? Sem um modelo explícito, "compartilhado" viraria ou terra de ninguém (ninguém mantém) ou edição concorrente (perde coerência e vira o oposto de uma régua). R16 fixa o modelo **editor / consumidores**: uma caneta (Arquiteto), consumo obrigatório dos outros dois, canal de defeito nomeado para cada um, e regra de desempate — engenharia decide o Arquiteto, o que ultrapassa engenharia sobe ao stakeholder pelo SM.

### Modelo de propriedade — como ficou
| Papel | Sobre `.team/standards/` | Como propõe mudança |
|---|---|---|
| **Arquiteto** | Dono editorial. Escreve, versiona, mantém a coerência entre nível 1 e perfis de nível 2 | `/arc review` |
| **dev** | Consumidor obrigatório: aplica a regra ao executar o plano | 🔺 GAP apontando contradição / lacuna / regra inverificável → Arquiteto decide → `/arc review` (o dev não tem `review` — v1.3) |
| **QA** | Consumidor obrigatório: valida a entrega contra os standards | Achado de processo (não achado de código) roteado ao Arquiteto; ou `/qa review` que roteia ao `/arc review` |

**Desempate:** regra de engenharia — decide o Arquiteto. Divergência que ultrapassa engenharia (custo, prazo, escopo, política) — sobe ao stakeholder pelo SM, posições lado a lado.

**`/arc review` continua sendo a única porta de escrita de `standards/`.** O que muda é que agora o dev e o QA têm canal formal e rastreável de alimentar esse `review` — o dev pelo 🔺 GAP, o QA pelo achado de processo — e o SM verifica que o defeito apontado chega ao `/arc review` seguinte.

### `standards/` não vira um quinto conjunto de entregável — e por quê
A instrução pede a pasta "no nível de `deliverables/`" — isto é, **diretório irmão**, o que a mudança física já fez. **Não** deve virar um quinto conjunto dentro de `deliverables/README.md`:

- Pela taxonomia de quatro tipos do próprio time (`.team/README.md`), `standards/` é **"Processo / guia"** — normativo —, não **"Entregável"**.
- Um entregável tem instância preenchida por projeto em `.team-project/`, dono que responde pela atualização a cada ciclo e validação do QA a cada entrega. `standards/` não tem nada disso: é consumido como está, viaja intacto entre projetos, e o QA valida a entrega *contra* ele, não *ele*.
- Tratá-lo como conjunto de entregável implicaria SM/PO governando sua ordem de elaboração e o QA validando-o por item — governança que não faz sentido para um normativo.

Fica registrado na tabela de `deliverables/README.md` **só como relacionado**, para descoberta.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Arquiteto | Formalizado como **dono editorial** de `.team/standards/` (não muda a prática — muda o nome e a responsabilidade explícita pela coerência nível 1 × nível 2); passa a ter dois canais de entrada obrigatórios a tratar no `/arc review` — os 🔺 GAPs de standard do dev e os achados de processo do QA |
| dev | Consumo do standard passa a ser verificado: o plano que ele executa cita a seção aplicável; defeito que ele encontrar num standard vira 🔺 GAP, não improviso nem correção de passagem |
| QA | Defeito num standard deixa de ser achado de código e passa a ser **achado de processo roteado ao Arquiteto**; e o QA reprova (não ressalva) desvio de standard no código |
| SM | Novo gate a verificar (plano cita a seção de standard); novos indicadores de retrospectiva; responde pela ligação defeito-de-standard → `/arc review` seguinte |
| Stakeholder | Decide a superfície de agente/comando (ver pendências); e confirma que "compartilhada" significa base de referência comum, não caneta compartilhada (ver conflito) |

### Conflitos com o processo vigente
**Um, resolvido no documento; um risco de leitura, escalado.**

1. **Resolvido — invariante de dono único (`artifact-ownership.md`) × "compartilhada entre três".** O invariante diz "cada arquivo tem um único dono; quem não é dono lê, cita e pede alteração — nunca edita". "Base compartilhada entre Arquiteto, dev e QA" parece contradizê-lo. Resolvido pelo mesmo desenho das v1.4 (Boy Scout Rule × R4) e v1.5 (leveza × repertório): **escrever a fronteira em vez de deixar duas verdades convivendo.** O dono *editorial* continua único (Arquiteto); o que é compartilhado é o **consumo obrigatório** e o **direito de levantar defeito**. O invariante fica intacto — há exatamente uma caneta.
2. **Escalado (risco de leitura) — se "compartilhada" significa co-autoria do dev, colide com a v1.3.** A v1.3 estabeleceu que o dev **não revisa os próprios normativos** porque roda no modelo mais simples do time, calibrado para executar plano com fidelidade — e que deixá-lo reescrever a regra que o governa é "o caminho mais curto para ela afrouxar sem ninguém notar". Dar ao dev caneta em `.team/standards/` reabriria exatamente esse buraco. **Interpretação adotada:** a palavra "revisão" na instrução ("base de qualidade de trabalho de revisão compartilhada") indica base de referência comum *para* o trabalho de revisão de arc/dev/qa — não permissão de escrita. Sob essa leitura não há conflito e o modelo editor/consumidores vale. **Se o stakeholder quis dizer que o dev deve poder editar `standards/` diretamente, isso contradiz a v1.3 e precisa da decisão dele** — ver pendências.

### Como saberemos que funcionou
Quatro indicadores, em até três ciclos:
(a) **todo Plano de Execução que toca engenharia cita a seção de `.team/standards/` aplicável** — verificável lendo os planos em `.team-project/architect/plans/`; era exigido só para segurança (R11) e para o anel (v1.4), agora é gate geral;
(b) **todo desvio de standard achado no código pelo QA aparece como reprovação, não ressalva** — contável nos vereditos do período;
(c) **todo 🔺 GAP ou achado de QA que aponta defeito no próprio standard chega ao `/arc review` seguinte** — rastreável no registro de GAPs e no changelog; GAP de standard aberto por mais de um ciclo sem decisão do Arquiteto tem de estar como bloqueio no quadro;
(d) **`.team/standards/README.md` nomeia o editor e os dois consumidores com o canal de defeito** — depende do roteamento ao `/arc review` abaixo.
Se em três ciclos nenhum plano precisar citar um standard e nenhum defeito de standard for levantado, R16 não terá sido exercitada — candidata a encolher para nota em `artifact-ownership.md` na próxima `review metrics`.

### Pendente do stakeholder
- **Leitura de "compartilhada" (conflito 2 acima).** Confirmar: base de referência comum (modelo editor/consumidores, já aplicado) **ou** caneta compartilhada para o dev (contradiz a v1.3 — reabrir). Enquanto não houver resposta, vale o modelo editor/consumidores.
  - **↳ Resolvido em v2.0 (2026-09-06):** stakeholder confirmou — **base de referência comum**: Arquiteto dono editorial, dev e QA consumidores. A leitura "caneta compartilhada para o dev" fica descartada; a v1.3 não reabre; nada a revisar nas v1.8/v1.9.
- **Superfície de agente/comando** — `agents/` e `commands/` são do stakeholder; propostas prontas para colar, **não aplicadas**:
  - **`commands/arc.md`** — no modo `review`, registrar que `.team/standards/` tem o Arquiteto como **dono editorial** e o dev e o QA como consumidores obrigatórios (R16), e que os 🔺 GAPs de standard do dev e os achados de processo do QA são insumo obrigatório do `review`.
  - **`commands/qa.md`** — no modo `review`, acrescentar: "defeito em `.team/standards/` (contradição, lacuna, regra inverificável) vira **achado de processo** roteado ao `/arc review`, nunca achado de código nem correção de passagem (R16)".
  - **`agents/architect.md`** — na descrição de `.team/standards/` como "a sua régua", acrescentar "e você é o **dono editorial**: dev e QA consomem e levantam defeito, não editam (R16)".
  - **`agents/developer.md`** e **`agents/quality-assurance.md`** — uma linha cada: o standard é base obrigatória; defeito nele é 🔺 GAP (dev) / achado de processo (QA) roteado ao Arquiteto, não improviso.
  - **`agents/scrum-master.md`** — trocar "As 15 regras … método R13-R15" por "As 16 regras … método R13-R16" (linha 45).
- Mudança de comportamento de agente/comando só vigora após **reiniciar a sessão**.

### Roteamentos desta rodada
| Achado | Onde | Para quem |
|---|---|---|
| A linha 3 do `.team/standards/README.md` ainda declara "**Pasta do Arquiteto.**" — com a promoção a diretório de primeiro nível e o modelo de R16, precisa passar a "normativo do time, dono editorial: Arquiteto; consumo obrigatório: dev e QA", e o `README.md` do diretório precisa nomear o **canal de defeito** de cada consumidor | `.team/standards/README.md` | **`/arc review`** — instrução: *"o `.team/standards/README.md` deve refletir a promoção a diretório de primeiro nível (irmão de `deliverables/`) e o modelo de R16: dono editorial Arquiteto, dev e QA consumidores obrigatórios com canal de defeito (dev: 🔺 GAP; QA: achado de processo); a linha 'Pasta do Arquiteto' passa a 'normativo de engenharia do time, mantido pelo Arquiteto'"* |
| Os três papéis Arquiteto, dev e QA precisam ser revistos "considerando esses documentos" — roteiro, skills e a relação de cada um com `.team/standards/` sob o modelo de R16 | `roles/architect/*`, `roles/developer/*` (via Arquiteto), `roles/quality-assurance/*` | **`/arc review`** (cobre Arquiteto **e** dev) — instrução: *"reveja o roteiro e as skills do Arquiteto e do dev à luz de `.team/standards/` como base de qualidade compartilhada (R16 / artifact-ownership §1a): o Arquiteto é dono editorial e responde pela coerência nível 1 × perfis de nível 2; o dev é consumidor obrigatório — aplica a seção citada no plano e levanta 🔺 GAP quando o standard tem contradição, lacuna ou regra inverificável, sem corrigir de passagem; atualize o caminho para `.team/standards/` e a referência ao novo diretório de primeiro nível; e ajuste `.team/standards/README.md` conforme o roteamento acima"* · **`/qa review`** — instrução: *"reveja o roteiro, as skills e os modelos do QA à luz de `.team/standards/` como base de qualidade compartilhada (R16 / artifact-ownership §1a): o QA valida a entrega contra os standards e reprova (não ressalva) desvio de standard no código; defeito no próprio standard é achado de processo roteado ao `/arc review`, não achado de código; atualize o caminho para `.team/standards/`"* |

### Reavaliação do conjunto — 8 verificações
- **Coerência interna:** OK após esta rodada. `standards/` agora aparece como diretório de primeiro nível na árvore de `.team/README.md`, na matriz de propriedade, no fluxo (§6/§8) e em `deliverables/README.md` com a mesma descrição (dono editorial + consumo obrigatório).
- **Aderência à prática:** o modelo editor/consumidores descreve o que já acontece — o dev já executa contra o standard, o QA já valida contra ele. R16 dá nome e canal ao que era informal.
- **Verificabilidade:** R16 tem gate (plano cita a seção), indicador de reprovação e indicador de rastreio defeito→`/arc review`. Sem verificação nenhum item entrou.
- **Cobertura de modelos:** `retrospective.md` recebeu as duas linhas de R16. Nenhum modelo do SM ficou órfão.
- **Fronteiras entre papéis:** o ponto sensível da rodada. Resolvido escrevendo a fronteira em `artifact-ownership.md` §1a: uma caneta, dois consumidores, desempate nomeado. O risco de leitura (co-autoria do dev × v1.3) foi escalado, não resolvido em silêncio.
- **Vazamento de contexto de projeto:** nenhum. Esta rodada não tocou `.team-project/`. Os exemplos de stack (.NET/GitLab) na árvore de `.team/README.md` são rótulo de perfil de nível 2, não conteúdo de produto.
- **Obsolescência (atenção reforçada — caminhos mudaram em todo o repo):**
  - `.team/README.md` árvore: `roles/architect/standards/` **corrigido** para `standards/` de primeiro nível.
  - `.team/README.md` tabela "Cada pasta em `roles/`": linha "*(só no Arquiteto)*" **removida** — era obsoleta (standards saiu de `roles/`).
  - `artifact-ownership.md`: `team/standards/**` **corrigido** para `.team/standards/**`.
  - `.team/standards/README.md:3` "Pasta do Arquiteto" — obsoleto, **roteado ao `/arc review`** (é do Arquiteto).
  - `commands/arc.md:31`, `agents/architect.md:18/63` citam `.team/standards/` com caminho correto mas sem o modelo de R16 — nas propostas de agente/comando.
  - `replicate-in-new-project.md:88` cita `.team/standards/implementation-principles.md` com caminho correto; texto ainda diz "único ponto de `.team/` que pode precisar de troca" — coerente com nível 2, sem ação.
  - `process-changelog.md` v1.5 §193-195 e v1.4 — entradas antigas, **não se reescrevem** (regra do changelog).
- **O que dá para remover:** nada nesta rodada — R16 é adição com gatilho e verificação. Candidata a encolher se não for exercitada em três ciclos (ver "Como saberemos"). Observação de curadoria: a tabela "Cada pasta em `roles/`" de `.team/README.md` ficou com uma só linha entre parênteses (`process/` "*(só no SM)*") + um parágrafo solto; se numa próxima rodada outra pasta sair de `roles/`, converter as duas num bloco único "normativos fora de `roles/`".

### Curadoria — contradições entre mudanças de papéis diferentes
Nenhuma pendente. Esta rodada cria trabalho roteado para `/arc review` (Arquiteto + dev) e `/qa review`; quando esses `review` rodarem, o SM confere que o caminho `.team/standards/` e o modelo de R16 ficaram idênticos nos três conjuntos de documentos. Enquanto não rodarem, `.team/standards/README.md` segue com a linha "Pasta do Arquiteto" — divergência conhecida e roteada, não arredondada.

---

## v1.7 — Onboarding do projeto (R14) e brainstorm de descoberta funcional (R15) — 05/09/2026

**Instrução:** "review adicione um comando ao sm para tratarmos o ritual de onboarding do projeto. Nessa atividade o SM irá coordendar todo o time no entendimento e alinhamento do projeto de trabalho podendo questionar ao stackholder (que sou eu) para melhor entendimento como padrão ele deverá questionar a documentação existente do projeto para poder entender, mas se não tiver abriremos com um novo comando brainstorm que tem o foco de avaliarmos uma ideia nova que é o desejo do stackholder primeiramente em nível funcional onde participarão somente o stackholder (eu) o PO e UX, quando a ideia estiver melhor formada e tendo um entendimento funcional base levaremos para o ARC avaliar e fica em rodada de análise e proposta com os envolvidos até fecharmos para a elaboração dos documentos do SDD"
**Classificação:** duas cerimônias novas (fluxo) + duas regras que governam todos (R14, R15, método) + roteiro e skills do SM + comportamento de comando (`/sm onboarding`, `/team brainstorm` — propostos, não aplicados)
**Registrada por:** SM, via `/sm review`

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/process/working-rules.md` | **Bloco C · R14 e R15** · "Como o SM aplica" · "Resumo em uma tela" | R14: projeto novo ou retomado passa por onboarding antes do primeiro `/sm plan`; a documentação existente é interrogada antes do stakeholder. R15: ideia sem cobertura em visão/requisitos/fluxos passa por `brainstorm` de duas fases antes de virar requisito ou SDD; ideia em área documentada segue por `/po analyze`. Ambas com o que evitam e como o SM verifica. Dois indicadores novos de retrospectiva |
| `roles/scrum-master/process/workflow.md` | §2 (etapas 0 e 0b) · §5 (cerimônias) · **§5a nova** (ritual de onboarding) · **§5b nova** (ritual de brainstorm) · §6 (escalação) · §8 (gates) | Onboarding e brainstorm entram como etapas anteriores ao ciclo. §5a: seis passos, condição de saída em checklist, o que se pergunta à documentação e o que se escala. §5b: fase 1 (stakeholder + PO + UX), fase 2 (+ Arquiteto) em rodadas até ponto fixo, critério de fechamento, transição para o SDD com dono por documento. Exceção de escalação declarada: no brainstorm/onboarding o stakeholder é participante. Dois gates novos |
| `roles/scrum-master/process/artifact-ownership.md` | matriz · §2 (fluxo) | Registro de onboarding e brief de brainstorm são saída de facilitação do SM — **não** substituem a propriedade do PO sobre o requisito nem a divisão de autoria do SDD. Diagrama de fluxo ganha os dois passos a montante |
| `roles/scrum-master/README.md` | roteiro (`/sm onboarding` novo) · "Como sei que estou funcionando" · "Documentos que administro" | Modo `/sm onboarding` com os seis passos; linha sobre facilitar o brainstorm sem decidir conteúdo funcional |
| `roles/scrum-master/skills.md` | **§10 nova** — "Conduzir onboarding e facilitar brainstorm" | Disciplina de fonte (documentação antes do stakeholder), divergência não se arredonda, participação escalonada do brainstorm, propriedade sobrevive à sessão, o brief não vira entregável permanente |
| `roles/scrum-master/templates/retrospective.md` | Métricas do período | Duas linhas novas ligadas a R14 e R15 |
| `README.md` (raiz de `.team/`) | comandos · modos de `/team` · "Regras que governam todos" · "Caminho padrão de um item" | `/sm onboarding` e `/team brainstorm` na lista; linha do modo `brainstorm`; "13 regras (… método R13)" → "15 regras (… método R13-R15)"; diagrama do caminho padrão ganha onboarding e brainstorm a montante |

### Por quê
Dois buracos no início do fluxo, os dois com modo de falha já vivido neste projeto.

1. **Não havia porta de entrada para um projeto.** O fluxo começava em `/po analyze` — um requisito — pressupondo que o time já entendia o produto, a stack, o ambiente e o que estava construído. Ploteon é a prova do custo disso: o time foi montado sobre um `02-status` que declarava "14/14 sprints" enquanto o código sustentava 50 GAPs, e ninguém cruzou uma coisa contra a outra antes de propor um plano. O onboarding força esse cruzamento **uma vez**, com a documentação como primeira fonte e o stakeholder como segunda — e transforma a divergência status × código em risco no quadro em vez de arredondamento.
2. **Não havia forma de moldar uma ideia greenfield.** Uma ideia sem documentação, hoje, ou virava requisito formal por um único papel (com a inviabilidade técnica aparecendo só na construção), ou era jogada num `/team consult` que responde tudo de uma vez, sem fase nem fechamento. O brainstorm dá as duas fases que a instrução pede: funcional primeiro (stakeholder + PO + UX, sem restrição técnica prematura), viabilidade depois (+ Arquiteto, em rodadas), com um ponto fixo que fecha para a elaboração do SDD.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | Conduz o onboarding antes do primeiro `/sm plan` de qualquer projeto (R14); facilita o brainstorm — mantém as fases, registra o delta de cada rodada, declara o ponto fixo — **sem decidir conteúdo funcional**; responde por projeto planejado sem onboarding e por requisito sem origem rastreável como violação |
| PO | Participa da fase 1 do brainstorm conduzindo o enquadramento funcional; o requisito ainda é escrito por ele, via `/po analyze` / `/po requirement`, **depois** do fechamento. `/po analyze` passa a ser explicitamente para ideia em área já documentada — ver roteamento |
| UX | Participa da fase 1 do brainstorm com jornada e contexto de uso; participa da fase 2 — ver roteamento |
| Arquiteto | Entra na fase 2 do brainstorm para viabilidade, em rodada de análise e proposta; **aconselha, não reescreve requisito**; no fechamento escreve `03`/`04`/`05` só da primeira fatia — ver roteamento |
| dev / QA | Não entram no brainstorm; participam do onboarding com uma leitura de entrada de ≤10 linhas |
| Stakeholder | Ganha uma porta de entrada de projeto e uma de ideia nova; decide a superfície de comando dos dois modos (ver pendências) |

### Conflitos com o processo vigente
Um analisado a fundo, **resolvido no documento** (não escalado); nenhum exigiu parar para decisão.

**Sobreposição entre `brainstorm` e `/po analyze` / `/team consult`, e a fronteira de autoria do SDD.** O brainstorm molda uma ideia funcionalmente com PO **e** UX na sala, e depois com o Arquiteto — o que poderia ler-se como violação de "requisito é do PO" e da divisão de autoria do SDD (PO: visão/requisitos/fluxos; Arquiteto: arquitetura/dados/API). Resolvido escrevendo três fronteiras explícitas, no mesmo espírito com que a v1.4 tratou Boy Scout Rule × R4 e a v1.5/v1.6 trataram leveza × repertório:

1. O brainstorm produz um **brief**, não um requisito. O requisito continua sendo escrito pelo PO, depois do fechamento.
2. O Arquiteto na fase 2 **aconselha**; mudança funcional forçada por viabilidade é feita pelo PO.
3. A divisão de autoria do SDD não muda — o brainstorm precede e alimenta a elaboração, não a executa.

E o roteamento por **gatilho objetivo** (a área da ideia tem ou não cobertura em visão/requisitos/fluxos) impede que o brainstorm engula o `/po analyze` ou vire cerimônia para toda ideia pequena — mesmo desenho opt-in-por-gatilho de R13 e do método de pesquisa do UX (§9).

### Como saberemos que funcionou
Quatro indicadores, em até três ciclos: (a) **todo projeto novo ou retomado tem um registro de onboarding antes do primeiro `/sm plan`**, com a tabela de inventário de fontes preenchida e as seis leituras de entrada — verificável lendo a saída e o `.team-project/README.md` datado; (b) **toda divergência status × código encontrada no onboarding vira linha na tabela de riscos do quadro**, nenhuma arredondada — é o defeito que o onboarding existe para pegar, e havia ocorrência real antes dele; (c) **todo requisito novo do SDD rastreia a um fechamento de `brainstorm` ou a uma decisão de `/po analyze`** — contável no `06-changelog` e nos requisitos; (d) **toda saída de `brainstorm` mostra a fase 1 sem o Arquiteto e a fase 2 com ele**, e nenhum documento do SDD foi escrito antes do fechamento — checável por ordem de data. Se em três ciclos nenhum projeto novo entrar e nenhuma ideia sem documentação aparecer, R14/R15 não terão sido exercitadas — candidatas a encolher para nota de fluxo na próxima `review metrics`.

### Pendente do stakeholder
- **Superfície de comando dos dois modos.** `agents/` e `commands/` são do stakeholder — as propostas abaixo estão prontas para colar, **não foram aplicadas**:
  - **`commands/sm.md`** — novo modo `onboarding` (texto pronto na resposta do `/sm review`).
  - **`brainstorm`** — recomendado como **modo de `/team`** (`commands/team.md`), reusando o orquestrador multi-papel; texto pronto na resposta. Alternativa: arquivo novo `commands/brainstorm.md` (mesmo corpo) — nesse caso o plugin passa a ter **8 comandos**, e `README.md` §"Como o time é carregado" e `replicate-in-new-project.md` precisam do ajuste de contagem.
  - **`agents/scrum-master.md`** — acrescentar onboarding/brainstorm às responsabilidades e trocar "As 12 regras" por "As 15 regras" (a contagem já estava defasada desde a v1.5).
- **Onboarding retroativo de Ploteon.** R14 manda o projeto já em andamento fazer um onboarding retroativo uma vez. Ploteon está nesse caso — o `/sm review` não toca `.team-project/`; isso é um `/sm onboarding` a rodar fora do `review`.
- Mudança de comportamento de agente/comando só vigora após **reiniciar a sessão**.

### Roteamentos desta rodada
| Achado | Onde | Para quem |
|---|---|---|
| O roteiro do PO e o modo `/po analyze` precisam dizer que a ideia pode chegar já moldada pelo brainstorm, que na fase 1 o PO conduz o enquadramento mas o requisito escrito sai por `/po analyze` / `/po requirement` **depois** do fechamento, e que `/po analyze` é para ideia em área já documentada | `roles/product-owner/README.md`, `skills.md`, `commands/po.md` | **`/po review`** — instrução: *"o PO participa da fase 1 do brainstorm (R15 / workflow §5b) conduzindo o enquadramento funcional; o requisito continua sendo escrito por ele depois do fechamento; `/po analyze` passa a ser explicitamente para ideia em área já documentada"* |
| O roteiro do UX precisa registrar a participação na fase 1 (jornada, contexto de uso, usabilidade) e na fase 2 do brainstorm | `roles/user-experience/README.md`, `skills.md` | **`/ux review`** — instrução: *"o UX participa das duas fases do brainstorm (R15 / workflow §5b): fase 1 com jornada e contexto de uso, fase 2 acompanhando a rodada de viabilidade; os mapas de jornada das jornadas moldadas são escritos após o fechamento"* |
| O roteiro do Arquiteto precisa registrar a entrada na fase 2 do brainstorm (viabilidade, rodada de análise e proposta, aconselha sem reescrever requisito) e que no fechamento escreve `03`/`04`/`05` só da primeira fatia | `roles/architect/README.md`, `skills.md` | **`/arc review`** — instrução: *"o Arquiteto entra na fase 2 do brainstorm (R15 / workflow §5b) para avaliar viabilidade em rodada de análise e proposta; aconselha, não reescreve requisito; no fechamento escreve arquitetura/dados/API só da fatia que a primeira entrega exige"* |

### Reavaliação do conjunto — correções de curadoria
- **Sem remoções nesta rodada.** R14 e R15 são adições com gatilho e verificação; as cerimônias §5a/§5b são roteiro que não existia. Candidatas à remoção na próxima `review metrics` se, em três ciclos, nenhum projeto novo entrar e nenhuma ideia sem documentação aparecer.
- **Contagem de regras alinhada:** `README.md` (raiz) passou de "13" para "15"; `agents/scrum-master.md` ainda diz "12" (defasado desde a v1.5) — na lista de pendências do stakeholder acima.
- **Fronteira `/team consult` × `/team brainstorm`:** consult é broadcast de uma rodada sem fechamento; brainstorm é faseado, com participação restrita e ponto fixo. As duas coexistem sem sobreposição — registrado na tabela de modos de `/team` no `README.md`.

---

## v1.6 — UX com repertório de padrões consolidados e método de pesquisa acionável por gatilho — 02/09/2026

**Instrução:** "review UX conhece os padroes de UI/UX do Google o Certificado de Design UX do Google"
**Classificação:** skill do UX + roteiro do UX + formato de documento (os três modelos do papel) + critério verificável novo (acessibilidade e estados de interação)
**Registrada por:** UX, via `/ux review`

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/user-experience/skills.md` | **§8 nova** — "Repertório de padrões consolidados" | Vocabulário de padrão maduro (estados de interação do controle, hierarquia de ação, comunicação transitória, feedback de espera, navegação, ritmo visual, formulário) + as heurísticas de usabilidade como vocabulário do *critério violado*. Regra: **a referência é do padrão, não da biblioteca**, e a convenção do produto vence o repertório. Introduz **os dois eixos de estado** — os seis estados são da tela, os de interação são de cada controle — com forma de verificação |
| `roles/user-experience/skills.md` | **§9 nova** — "Método de pesquisa e prototipação" | As etapas do método (empatizar · definir · idear · prototipar · testar) com **gatilho objetivo** e o default quando o gatilho não ocorre; níveis de fidelidade (baixa · alta · só especificação) e o que cada um fixa; três regras transversais, sendo a central **"pesquisa declarada é pesquisa feita"** |
| `roles/user-experience/skills.md` | §2 · §4 · §7 | §2 aponta o segundo eixo de estados. §4 passa a abrir por **acessibilidade-first**, ganha 4 pares vago→verificável (zoom/reflow, movimento, gesto complexo, linguagem clara), estende a base mínima e ganha a subseção **"Design equitativo: quem fica de fora"** com verificação. §7 ganha quatro fronteiras: **ator é do PO / perfil de uso é do UX**, teste com pessoa é do UX / verificação de critério é do QA |
| `roles/user-experience/README.md` | tabela do papel · `journey` · `screen` · `prototype` · `review-ui` · seis estados · "Como sei que estou funcionando" | Linha **Repertório** apontando §8/§9. `journey` ganha base de evidência e condição limitante; `screen` ganha fidelidade declarada e estados de interação; `prototype` ganha o nível por gatilho; `review-ui` ganha método declarado e critério violado nomeado. Removida a frase sobre "caminho feliz", já dita em `skills.md` §2 e nas falhas comuns de `screen-spec.md` |
| `roles/user-experience/templates/screen-spec.md` | cabeçalho · **§3.1 nova** · §6 · regras · falhas | Campo **Fidelidade do entregável**; tabela de **estados de interação por controle** com repouso obrigatório; 3 critérios de acessibilidade novos (zoom 200%/320 px, gesto e movimento, condição de uso limitante com providência); 4 regras novas (repouso obrigatório, uma régua por critério, repertório antes de criar, fidelidade declarada); 2 falhas comuns novas |
| `roles/user-experience/templates/journey-map.md` | cabeçalho · seção nova · regras · falhas | Campos **Perfil de uso** e **Base de evidência**; seção **Condições de uso que limitam**; 3 regras novas (evidência declarada, perfil não inventa ator, condição com providência); 2 falhas comuns novas |
| `roles/user-experience/templates/usability-review.md` | cabeçalho · estados · acessibilidade · seção nova · regras | "Como revisei" vira **Método** com teste de participantes explícito; os seis estados passam de **uma linha para seis, com "como verifiquei"** (defeito de verificabilidade corrigido); tabela nova de estados de interação; 3 critérios de acessibilidade novos, espelhando a especificação; seção de resultado de teste com participantes; 3 regras novas |

### Por quê
O papel tinha **disciplina sem repertório**. Os seis estados, o "reaproveite antes de criar" e a acessibilidade verificável são regras de rigor — dizem *o que precisa estar escrito*, não *o que se sabe sobre o assunto*. Faltavam três coisas concretas, e cada uma tem modo de falha já observado:

1. **Padrão de interface sem vocabulário.** Sem repertório consolidado, "não inventar" só funcionava quando o produto já tinha a convenção. Quando não tinha, o papel inventava do zero — e o resultado é um produto com dois jeitos de avisar o usuário e três jeitos de mostrar espera.
2. **O eixo de estado que faltava.** Os seis estados são da tela; o defeito mais comum de afordância é do **controle** — o botão que existe e não se vê em repouso. Uma especificação podia estar 100% completa nos seis estados e ainda assim deixar o dev escolher se o botão aparece parado. Esse buraco já produziu correção real neste time.
3. **Método sem gatilho.** Pesquisa, persona, wireframe de baixa fidelidade, teste com participantes e iteração ou eram feitos por hábito, ou não eram feitos nunca — e, pior, o papel não tinha proibição escrita contra **afirmar comportamento de usuário sem participante**. Para um papel operado por IA, essa é a falha mais perigosa do conjunto: uma frase inventada do tipo "os usuários preferem X" vira premissa citada como fato e contamina toda decisão seguinte. A regra "pesquisa declarada é pesquisa feita" é o equivalente do R7 ("sem evidência, não aconteceu") no território do desenho.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| UX | Declara **fidelidade e gatilho** no entregável; especifica o **repouso de todo controle**; nomeia ao menos uma **condição de uso limitante com providência**; não afirma comportamento de usuário sem participante, data e número |
| Dev | Recebe o estado de repouso, foco, pressionado e desabilitado por controle — deixa de escolher aparência de controle parado |
| QA | Ganha 3 critérios de acessibilidade a mais e a tabela de estados de interação; e passa a reprovar **por estado**, não com um veredito único para os seis |
| PO | Fronteira explícita: **ator e permissão continuam sendo dele**; perfil de uso descreve, não cria. Perfil que exige ator novo chega como escalação |
| Stakeholder | Uma decisão em aberto: a régua de alvo de toque (ver abaixo) |

### Conflitos com o processo vigente
Dois. **Um parou para o stakeholder, o outro foi resolvido no documento:**

1. **PARADO — régua de alvo de toque: 44×44 (vigente) × 48×48 (repertório).** Os modelos do papel exigem hoje **alvo de toque ≥ 44×44 px** (`screen-spec.md` §6, `skills.md` §4). O repertório de sistemas de design maduros trabalha com **48×48**. As duas réguas são defensáveis e **mutuamente exclusivas na prática**: um controle de 44 px reprova numa e passa na outra, e a diferença muda espaçamento e densidade de tela inteira. Não foi resolvido por conta própria. **Até a decisão, vale 44×44** — nenhum documento passou a citar as duas, e a pendência está declarada num aviso em `skills.md` §4 apontando para esta entrada. As duas posições: *manter 44×44* preserva o que já foi especificado e evita reabrir telas existentes; *adotar 48×48* alinha ao repertório que o papel passa a usar como referência e dá margem em toque impreciso, ao custo de densidade e de retrabalho nas telas já desenhadas.
2. **Resolvido no documento — método completo × leveza do processo.** Rodar o método inteiro (pesquisa, persona, auditoria, ideação, dois níveis de protótipo, teste, iteração) em todo item afogaria um time de um dev, e contraria o princípio de leveza (v1.3, v1.5). Resolvido pelo mesmo desenho que a v1.5 usou para PMBOK/APF: **cada etapa é opt-in por gatilho objetivo**, o default continua sendo desenhar a partir do requisito do PO, e nenhum artefato de pesquisa vira permanente sem lugar declarado no contexto do projeto.

### Como saberemos que funcionou
Quatro indicadores, em até três ciclos: (a) **toda especificação de tela nova declara fidelidade e traz a §3.1 preenchida com o repouso de cada controle** — verificável lendo as especificações; (b) **zero achados de afordância invisível em repouso** nas revisões do período — é o defeito que a §3.1 existe para matar, e havia ocorrência real antes dela; (c) **nenhuma jornada ou revisão afirma comportamento de usuário sem participante, data e número** — contável por busca das expressões "o usuário espera / os usuários preferem" nos artefatos do papel; (d) **toda revisão de usabilidade traz os seis estados em seis linhas, com "como verifiquei"**, em vez de um veredito único. Se em três ciclos nenhum gatilho de §9 for acionado e nenhuma especificação precisar justificar o nível de fidelidade escolhido, a §9 virou enfeite e é candidata a encolher na próxima `review metrics`.

### Adendo — decisão do stakeholder, 02/09/2026
*(Acrescentado no mesmo dia, fechando a única pendência que a entrada declarou. O texto original acima não foi reescrito.)*

| Pendência | Decisão do stakeholder | Onde foi aplicada |
|---|---|---|
| Régua de alvo de toque — **44×44 × 48×48** | **Manter 44×44.** 48×48 **não** é adotado: fica registrado como repertório de referência, não como régua vigente | `roles/user-experience/skills.md` §4 (aviso reescrito de "pendência declarada" para "decidido") · `templates/screen-spec.md` §6 **sem alteração** — o número já era 44×44 |

Consequência prática: **nenhuma tela existente é reaberta** por causa de alvo de toque, e o caso vira o primeiro exemplo concreto da regra de §8 — *quando a convenção do time contradiz o repertório, a convenção vence, e se escreve por quê*. Alterar 44×44 no futuro exige nova decisão registrada.

### Pendente do stakeholder
- **Nada em aberto sobre a régua de alvo de toque.** Resolvida em 02/09/2026 (adendo acima): **44×44 mantida**.
- **Proposta para `agents/user-experience.md`** (stakeholder aplica; vigora após reiniciar a sessão): na seção "Os estados que ninguém lembra", acrescentar uma linha distinguindo **os seis estados da tela** dos **estados de interação de cada controle** (repouso inclusive); e, em "Regras de conduta", uma linha para **"pesquisa declarada é pesquisa feita — sem participante, é inspeção"**.
- **Proposta para `commands/ux.md`** (opcional, não é necessário para a regra funcionar): nos modos `screen` e `prototype`, um ponteiro para `skills.md` §8/§9 (repertório e nível de fidelidade por gatilho); no modo `review-ui`, a exigência de **declarar o método** da revisão.

### Roteamentos desta rodada
| Achado | Onde | Para quem |
|---|---|---|
| `.team-project/user-experience/context.md` não declara nível de fidelidade do ambiente de protótipo, nem onde ficariam artefatos de pesquisa/perfil de uso — a regra "artefato só vira permanente com lugar declarado" precisa desse lugar | `.team-project/` | **`/sm`** (contexto de projeto é do SM, com aporte do UX) — fora do alcance de `review` |
| Nenhum teste automatizado de frontend deixa a regressão de interface invisível; os critérios de acessibilidade do papel não têm ferramenta de verificação declarada no projeto | contexto de QA | **`/qa review`** — decidir se verificação de acessibilidade entra no registro de evidências como comando ou como inspeção declarada |

### Reavaliação do conjunto — correções de curadoria
- **Corrigido (verificabilidade):** `usability-review.md` julgava os seis estados numa **única linha com um único veredito** — um "falha" ali não dizia qual estado falhou, e um "ok" carimbava seis estados de uma vez. Passou a seis linhas com coluna "como verifiquei".
- **Removido (duplicação):** a frase "especificação que só descreve o caminho feliz devolve a decisão ao dev" saiu do `README.md` do papel — a mesma ideia já está em `skills.md` §2 e na tabela de falhas comuns de `screen-spec.md`. Três cópias da mesma justificativa é o começo do documento que ninguém lê inteiro.
- **Candidatos à remoção na próxima rodada**, se não pegarem: a tabela de níveis de fidelidade de §9 (se toda tela sair como "só especificação" por três ciclos) e a seção de resultado de teste com participantes de `usability-review.md` (se nenhum teste com pessoa acontecer — nesse caso a linha "não houve, foi inspeção" basta).

---

## v1.5 — SM com repertório de PMBOK e APF acionável por gatilho, sobre a base Scrum — 02/09/2026

**Instrução:** "review SM pratica Scrum mas conhece as praticas do PmBok e Ponto de Funcao (APF) que podem ser usados quando necessário nos momentos de estimativas, gestão de riscos, gestão de mudanças, planejamento, gestão de escopo"
**Classificação:** regra de trabalho nova (R13, normativo que governa todos) + skill do SM + roteiro do SM + formato de documento (modelos de impacto e retrospectiva)
**Registrada por:** SM, via `/sm review`

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `roles/scrum-master/skills.md` | **§9 nova** — "Repertório complementar: quando Scrum não basta" | Cinco frentes (estimativa, riscos, mudança, planejamento, escopo), cada uma com o default Scrum e a lista de **gatilhos objetivos** que acionam APF ou instrumento de PMBOK (registro formal de riscos, controle integrado de mudanças, EAP, baseline de escopo). Regra transversal: nomear o gatilho na saída; instrumento formal só vira artefato permanente com entrada no changelog; resultado de APF sempre convertido para a unidade do projeto |
| `roles/scrum-master/process/working-rules.md` | **Bloco C novo · R13** · tabela de indicadores de "Como o SM aplica" · "Resumo em uma tela" | R13: o instrumento de dimensionamento/controle é escolhido pelo gatilho, não por hábito. Traz o que evita e como o SM verifica. Novo indicador de retrospectiva: lote/épico > 3× a unidade sem dimensionamento formal nem justificativa |
| `roles/scrum-master/README.md` | roteiro `/sm plan` (passo 3 novo) · `/sm impact` (passo 2 novo) · "Como sei que estou funcionando" | Planejamento aciona APF/EAP no gatilho; `impact` conduz como controle integrado de mudanças quando toca contrato implantado, baseline acordada ou > 3 itens em voo |
| `roles/scrum-master/templates/impact-analysis.md` | Regras | Regra nova: mudança que toca contrato implantado / baseline acordada / > 3 itens em voo é controle integrado de mudanças, não ajuste informal |
| `roles/scrum-master/templates/retrospective.md` | Métricas do período | Linha nova ligada a R13 |
| `README.md` (raiz de `.team/`) | §"Regras que governam todos" | "12 regras" → "13 regras (… método R13)" |

### Por quê
O time nasceu 100% Scrum, e para o ritmo de um dev e itens pequenos isso basta na maior parte do tempo. Mas há situações em que a estimativa relativa e o quadro como registro de risco **não dão conta** e o SM não tinha, no processo escrito, autorização nem critério para sacar outra ferramenta: dimensionar um escopo grande de retomada para dar um número que o stakeholder possa usar em decisão de orçamento; controlar uma mudança que altera contrato já implantado; enxergar caminho crítico num entregável com dependências não-lineares. O modo de falha concreto é este projeto: "14 sprints concluídas" convivendo com 50 GAPs — escopo grande dimensionado no olho, sem contagem objetiva que teria exposto o buraco antes. A instrução não troca o método; dá repertório com **gatilho objetivo** para cada frente, e a regra transversal impede que o repertório vire papelório por precaução.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | Passa a **nomear o gatilho** quando sai do Scrum; responde por escopo grande dimensionado no olho como violação de R13; instrumento formal que criar tem de entrar no changelog do processo |
| PO / Arquiteto | Consomem estimativa que, em lote grande, pode vir de contagem funcional convertida — e a premissa de conversão fica explícita |
| Stakeholder | Ganha, quando pedir, previsão de conclusão e número de escopo auditável; e uma decisão em aberto: confirmar ou ajustar os limiares numéricos |

### Conflitos com o processo vigente
Um, **resolvido no documento** (não escalado): o repertório de PMBOK/APF tensiona o princípio de leveza do time ("processo que só cresce fica caro", v1.3). Resolvido a favor da leveza pelo desenho: os instrumentos são **opt-in por gatilho objetivo**, o default continua sendo Scrum, e nenhum instrumento vira artefato permanente sem entrada no changelog. Mesma lógica com que a v1.4 resolveu Boy Scout Rule × R4 — escrever a fronteira em vez de deixar duas verdades convivendo.

Nenhum conflito com regra vigente exigiu parar para decisão do stakeholder. O que precisa de confirmação dele é calibragem, não contradição — ver abaixo.

### Como saberemos que funcionou
Três indicadores, em até três ciclos: (a) **todo plano de lote grande ou épico acima de 3× a unidade traz contagem ou a justificativa de por que a estimativa relativa bastou** — verificável lendo os planos e o quadro; (b) **toda análise de impacto que toca contrato implantado ou baseline acordada é conduzida como mudança formal** — solicitação numerada e aprovação registrada, contável nas análises de impacto do período; (c) **nenhum instrumento de PMBOK/APF em uso sem entrada correspondente aqui** — se aparecer um registro formal de riscos ou uma EAP sem changelog, a regra transversal falhou. Se em três ciclos nenhum gatilho for acionado e nenhum plano justificar o não-uso, ou o time nunca precisou (remover R13 na próxima `review metrics`) ou a régua está sendo ignorada.

### Pendente do stakeholder
- **Calibragem dos limiares de R13 / skills §9** — **RESOLVIDO pelo stakeholder em 02/09/2026, sem ajuste.** Confirmados como escritos: 3× a unidade de trabalho para lote/épico, 5 riscos abertos no status, 20% de crescimento de escopo, ~8 itens com dependências não-lineares. Alteração futura desses valores exige nova decisão registrada.
- **Proposta para `agents/scrum-master.md`** (stakeholder aplica; vigora após reiniciar a sessão): trocar "As 12 regras" por "As 13 regras" na seção de regras de trabalho, e acrescentar uma linha em "Como trabalhar" sobre o repertório de APF/PMBOK acionável por gatilho (R13 / skills §9). `commands/sm.md` pode receber, opcionalmente, um ponteiro para `skills.md §9` nos modos `plan` e `impact` — não é necessário para a regra funcionar.

### Roteamentos do `/arc review` v1.4 tratados nesta rodada
Os três itens que a v1.4 roteou para `/sm review` por serem documentos genéricos de `.team/`:

| Item | Onde | Tratamento |
|---|---|---|
| `.team/standards/` descritos como "três arquivos de uma stack" | `README.md` (tree em ~§35) | Reescrito: `implementation-principles` (nível 1) · perfis de stack nível 2 · security-lgpd-copyright transversal · README |
| `.team/standards/` como "agnósticos de produto que guiam a construção" | `README.md` (tabela "Cada pasta em `roles/`", ~§53) | Reescrito para "dois níveis — princípios agnósticos de linguagem (não mudam) e perfis de stack substituíveis" |
| standards "assumem uma stack … único ponto que pode precisar de troca" | `replicate-in-new-project.md` ~§88 | Reescrito: nível 1 não muda; só o perfil de nível 2 é substituído, pelo Arquiteto via `/arc review` |

**Fora do alcance de `review`** (tocam `.team-project/`, que o `review` não altera): `team-project/developer/context.md:25` (front-end sem comando de teste/cobertura — agora gap bloqueante) e `team-project/architect/context.md:47` (diz que os standards "assumem exatamente esta stack"). Encaminhados para um `/sm` fora de `review` (contexto de projeto é do SM com aporte do papel) e para o Arquiteto atualizar o próprio `context.md`.

### Reavaliação do conjunto — correções de curadoria
- **Contagem de componentes do plugin inconsistente** entre dois documentos genéricos: `README.md` §183 dizia "6 skills e 5 agents" e `replicate-in-new-project.md` §113 dizia "8 skills e 6 agents". O repositório tem **7 arquivos de comando** (`sm` `po` `arc` `ux` `dev` `qa` `team`) e **6 de agente**. Ambos padronizados para "7 comandos e 6 agents". O rótulo exato que `claude plugin details` usa ("skills" × "commands") deve ser confirmado em sessão interativa — a contagem, não.
- Sem remoções nesta rodada: R13 é adição com gatilho e verificação; a §9 de skills é repertório que faltava. Candidato à remoção na próxima `review metrics` se, em três ciclos, nenhum gatilho for acionado e nenhum plano precisar justificar o não-uso.

---

## v1.4 — Standards em dois níveis: princípios agnósticos de linguagem (Clean Architecture · Clean Code · CQRS · cobertura 80%) — 02/09/2026

**Instrução:** "Atualizar o standards para ter os padroes que adotaremos em todos os projetos independente da linguagem ou plataforma de desenvolvimento usando Clean Architecture, Clean Code e CQRS e Cobertura de Testes em 80%. Temos que ser capaz de organizar qualquer projeto dentro dessas praticas."
**Classificação:** formato de documento + regra (normativo de engenharia do Arquiteto)
**Registrada por:** Arquiteto, via `/arc review`

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `.team/standards/implementation-principles.md` | **novo** | Normativo de **nível 1**, agnóstico de linguagem e plataforma: Clean Architecture (4 anéis + regra de dependência verificada por teste automatizado), CQRS (e o que ele **não** obriga), Clean Code (regras verificáveis + limites numéricos como fonte única), testes e **gate de 80%**, **Ficha de Vinculação de Stack (V1–V17)**, quadro de verificação de 17 linhas e roteiro de adoção em projeto legado |
| `.team/standards/README.md` | índice | Passa a declarar os **dois níveis**, a regra de precedência (nível 1 vence) e o caminho para stack sem perfil |
| `.team/standards/implementation-guide.md` | cabeçalho · §1 · §3 · §9 | Retitulado **Perfil de Stack .NET** (v3.1); ganha ponteiros para a regra normativa de nível 1 e o projeto de teste de arquitetura |
| `.team/standards/implementation-quality.md` | cabeçalho · §3 · §5 · pendências | Retitulado **Perfil .NET/GitLab** (v1.3); limites numéricos passam a citar o nível 1 como fonte única (+ limite de parâmetros); tabela do que bloqueia ganha teste de arquitetura e `TODO` sem ID; 3 pendências novas registradas |
| `.team/standards/implementation-security-lgpd-copyright.md` | documentos relacionados | Declarado transversal aos dois níveis; C# nele é ilustração de perfil, não obrigação de sintaxe |
| `roles/architect/README.md` | roteiro `plan` · documentos | Passo 2 cita os dois níveis; **sem Ficha de Vinculação preenchida não há Plano de Execução**; todo passo declara o anel |
| `roles/architect/skills.md` | §8 · §9 (nova) | Gate previsto e não configurado vira sinal de dívida; nova skill "Vincular qualquer stack aos princípios" |
| `roles/architect/templates/execution-plan.md` | §3 · §5 · §6 · regras 8–9 | Cada passo declara o **anel**; cobertura entra como verificação obrigatória; proibido passo de refatoração de passagem |
| `roles/architect/templates/compliance-review.md` | §2 | Tabela de padrão arquitetural generalizada (saem nomes de arquivo de uma stack específica) e ampliada com regra de dependência, CQRS, limites de código limpo e gate de cobertura |
| `deliverables/sdd/03-architecture.md` | §2b (nova) · regras · falhas | Ficha de Vinculação de Stack passa a ser **seção obrigatória** do documento de arquitetura de qualquer produto |
| `roles/developer/skills.md` | §8 (nova) | Limites mecânicos de código limpo, e o que vira 🔺 GAP em vez de iniciativa |
| `roles/developer/templates/gap.md` | quando levantar | Dois gatilhos novos: limite de código estourado, constante não definida pelo plano |
| `roles/developer/templates/delivery-report.md` | Verificação · regras | Saída real do gate de cobertura passa a fazer parte da entrega |

### Por quê
Os `.team/standards/` eram bons, mas **casados com uma stack**: os três documentos abriam com "Stack alvo: .NET 10", e `replicate-in-new-project.md` §88 já admitia que eram "o único ponto de `.team/` que pode precisar de troca". Consequência prática de duas formas. Primeira: **um projeto em outra linguagem herdava o time sem normativo de engenharia** — e, sem régua, cada item vira decisão nova. Segunda, visível já no projeto atual: a metade em Angular não tem gate de cobertura nenhum (`.team-project/developer/context.md:25` roda só `lint` e `build`), porque o normativo só sabia falar de `Domain`/`Application` em .NET. Separar princípio de perfil resolve os dois sem quebrar as ~40 referências que os documentos do produto já fazem às seções do perfil .NET.

**Clean Code não existia em lugar nenhum** — a busca por "Clean Code" em `docs/` não retornava uma linha. O que havia eram limites de métrica escondidos num documento de CI, sem nome, sem regra de nomenclatura, sem regra de comentário, sem proibição de código morto. Agora tem nome, verificação e fonte única.

E a razão de a Ficha de Vinculação existir: sem ela, "aplicar Clean Architecture em qualquer linguagem" é conversa. Com ela, o Arquiteto é obrigado a nomear o anel real e **o comando que prova a regra** antes do primeiro plano — que é o que impede o padrão de virar slogan.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Arquiteto | Preenche a Ficha de Vinculação antes do primeiro plano; declara o anel em cada passo; responde por gate previsto e não configurado como dívida arquitetural |
| Dev | Ganha limites mecânicos (nome, magia, código morto, `TODO` com ID, captura vazia, tamanho de função) e dois gatilhos novos de 🔺 GAP; passa a colar a saída do gate de cobertura no relatório |
| QA | Passa a ter um quadro de 17 verificações com estágio e consequência para conferir aderência, em vez de julgar caso a caso |
| Stakeholder | Duas decisões abertas (COVERAGE-STAT e COVERAGE-SCOPE) registradas, não resolvidas por conta do Arquiteto |

### Conflitos com o processo vigente
Três, e **nenhum foi resolvido em silêncio**:

1. **Média × mínimo no gate de cobertura.** O perfil .NET aplicava `ThresholdStat=average` — média entre módulos, que deixa um módulo a 40% passar às custas de outro a 100%. O nível 1 exige mínimo por módulo. Levado ao stakeholder como `COVERAGE-STAT` — **resolvido no mesmo dia, ver adendo abaixo**.
2. **Escopo do gate.** "Cobertura de 80%" na instrução não dizia de quê. Levado ao stakeholder como `COVERAGE-SCOPE` — **resolvido no mesmo dia, ver adendo abaixo**.
3. **Boy Scout Rule × escopo fechado.** Clean Code clássico manda melhorar o código que se encosta; a regra R4 do time proíbe refatoração de passagem. Resolvido **a favor da regra do time**, com a exceção escrita e justificada em §4.5 do novo normativo — em vez de deixar as duas verdades convivendo.

### Adendo — decisão do stakeholder, 02/09/2026
*(Acrescentado no mesmo dia, fechando as duas pendências que a própria entrada declarou. O texto original acima não foi reescrito.)*

| Pendência | Decisão do stakeholder | Onde foi aplicada |
|---|---|---|
| `COVERAGE-STAT` | O gate de 80% é **mínimo por módulo — nunca média**. O gate reprova pelo pior módulo | `implementation-principles.md` §5.4 e §7 (linha 11) · `implementation-quality.md` §2 (`ThresholdStat=minimum`), §4 (`.gitlab-ci.yml`) e §5 |
| `COVERAGE-SCOPE` | O gate cobre **tudo**: núcleo, adaptadores, borda **e front-end**. Nenhum anel isento, nenhuma unidade implantável de fora | `implementation-principles.md` §5.3, §5.4, §5.5, §6 (V5/V10/V11/V12/V15), §7 (linha 14), §8 · `implementation-quality.md` §2 e **§4.1 (novo — um job de cobertura por unidade implantável)** · `templates/execution-plan.md` §5–6 · `templates/delivery-report.md` |

Consequência prática que a decisão assume: `average` e `total` deixam de ser configurações aceitas, e **unidade implantável sem job de cobertura no pipeline passa a ser achado bloqueante** — o item que a toca não é dado como verificado. O front-end deixa de ser exceção tolerada.

### Como saberemos que funcionou
Quatro indicadores, em até três ciclos: (a) **todo Plano de Execução novo declara o anel** em cada passo e traz o comando de cobertura da unidade que toca — verificável lendo os planos em `architect/plans/`; (b) **nenhum item fecha com "cobertura ok" sem a saída real** no relatório do dev; (c) **toda unidade implantável do repositório tem job de cobertura no pipeline, front-end incluído** — contável no arquivo de CI, e é o indicador que prova a decisão do stakeholder; (d) o próximo projeto a receber este time — em qualquer linguagem — sai da instalação com a **Ficha de Vinculação preenchida e os gates de todas as unidades ligados antes do primeiro item de negócio**, medido pela existência da §2b no documento de arquitetura. Se em três ciclos nenhum plano citar o anel, o normativo virou enfeite e a régua está no lugar errado.

### Pendente do stakeholder
- **Nada em aberto sobre o gate.** `COVERAGE-STAT` e `COVERAGE-SCOPE` foram decididos em 02/09/2026 (adendo acima).
- **Roteado ao `/sm review`** (documentos que não são do Arquiteto): `README.md` §35 e §53 e `replicate-in-new-project.md` §88 descrevem os `.team/standards/` como três arquivos de uma stack só — passaram a estar desatualizados com os dois níveis.
- **Roteado ao `/sm review`** (contexto de projeto): `team-project/developer/context.md:25` traz o front-end com `lint` + `build` e **nenhum comando de teste ou cobertura** — com a decisão de escopo, isso passou de lacuna tolerada a **gap bloqueante**; e `team-project/architect/context.md:47` ainda diz que os standards "assumem exatamente esta stack".
- Nada em `agents/` ou `commands/`: o alcance de `/arc review` já cobria `.team/standards/` e `roles/developer/**`.

---

## v1.3 — Reavaliação obrigatória no `review`, e os documentos do dev passam ao Arquiteto — 02/09/2026

**Instrução:** "é importante que cada um no seu review reavalie os documentos dos seus processos, templates, standards e controles; somente os de developer devem ser revisados pelo arquiteto e não pelo próprio developer, por usar uma IA mais simples".
**Classificação:** escopo de papel + comportamento de comando

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `commands/sm.md` · `po.md` · `arc.md` · `ux.md` · `qa.md` | modo `review` | Ganham a seção **Reavaliação do conjunto** — 8 verificações aplicadas sempre; `review` sem instrução faz só a reavaliação |
| `commands/dev.md` | modo `review` | **Removido.** O comando passa a redirecionar para `/arc review` em vez de executar |
| `commands/arc.md` | modo `review` | Alcance estendido a `roles/developer/**`, com os 🔺 GAPs e as seções "Não fiz" como evidência |
| `agents/*` | seção `review` | Reavaliação incorporada; o do dev troca a seção por "os seus documentos são revisados pelo Arquiteto" |
| `process/artifact-ownership.md` | matriz | `team/roles/developer/**` passa a ter o Arquiteto como responsável, com o motivo registrado |
| `roles/developer/README.md` · `roles/architect/README.md` | roteiro | A exceção e o novo alcance ficam visíveis nos dois lados |

### Por quê
Duas coisas, e a segunda é a mais importante. **Reavaliação:** aplicar a instrução sem reler o conjunto faz o documento crescer em camadas — cada mudança correta isoladamente, e o todo cada vez mais incoerente. Forçar a releitura no mesmo passe é o que mantém o normativo enxuto e verificável, e é onde entra a única pergunta que impede o processo de inchar: *o que dá para remover?*

**Documentos do dev:** o papel roda no modelo mais simples do time, calibrado para **executar plano com fidelidade** — exatamente o oposto do julgamento necessário para avaliar e reescrever a regra que o governa. Deixá-lo revisar o próprio normativo é o caminho mais curto para ele afrouxar sem ninguém perceber, e o time perderia justamente a disciplina que o torna produtivo. O Arquiteto é a escolha natural: escreve o plano que o dev consome, revisa a aderência do que ele devolve, e já lê os 🔺 GAPs e as seções "Não fiz" — a evidência real de onde o processo atrapalha.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Todos com `review` | Passam a **reavaliar**, não só aplicar; e a responder pela coerência do conjunto que mantêm |
| Arquiteto | Ganha os documentos do dev sob seu alcance — e a obrigação de usar o retorno real do dev como evidência |
| Dev | Perde o `review`; o seu retorno sobe pelo 🔺 GAP e pela seção "Não fiz", que passam a ter peso de insumo de processo |

### Conflitos com o processo vigente
Um, resolvido: a regra "cada papel só mexe nos próprios documentos" (v1.2) ganha uma exceção nomeada. Registrada na matriz de propriedade com o motivo, para não parecer arbitrária a quem chegar depois.

### Como saberemos que funcionou
Reavaliações produzindo pelo menos uma remoção a cada três rodadas — se o processo só cresce, a reavaliação virou formalidade. E mudanças em `roles/developer/**` sempre citando um 🔺 GAP ou uma seção "Não fiz" como origem.

### Pendente do stakeholder
Nada — as duas mudanças foram pedidas explicitamente.

---

## v1.2 — Evolução do processo distribuída por papel — 02/09/2026

**Instrução:** "gostaria que esse processo de aperfeiçoamento fosse para todos os roles em um comando, por exemplo `/sm review`, e remova esse `/process`".
**Classificação:** comportamento de comando + escopo de papel
**Substitui:** a v1.1, que concentrava a evolução do processo num comando único.

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `commands/process.md` | — | **Removido** |
| `commands/sm.md` · `po.md` · `arc.md` · `ux.md` · `dev.md` · `qa.md` | modos | Cada um ganha o modo `review`, com alcance limitado aos documentos do próprio papel |
| `commands/sm.md` | modo `review` | Mantém o alcance ampliado: normativos que governam todos + curadoria + `review audit` / `review metrics` / `review history` |
| `commands/dev.md` | pré-condição | `review` é o único modo do `/dev` que não exige Plano de Execução |
| `process/artifact-ownership.md` | matriz | Changelog do processo vira exceção explícita à regra de dono único: todo papel acrescenta, o SM cura |
| `process/workflow.md` | cerimônias | Melhoria de processo passa a `/<papel> review`; curadoria entra como cerimônia própria do SM |
| `README.md` | Como o processo evolui | Tabela de alcance por papel |

### Por quê
Concentrar a melhoria num comando só criava dois problemas. O primeiro é de **conhecimento**: quem sabe que o formato do relatório de entrega atrapalha é o dev, não o SM — e a instrução chegava filtrada por um papel que não vive o documento. O segundo é de **propriedade**: o `/process` fazia o SM editar documentos de outros papéis, contrariando a matriz que o próprio time usa. Distribuir o `review` alinha quem melhora com quem é dono, e mantém o SM onde ele é insubstituível: nos normativos que governam todos, e na curadoria do conjunto.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| Todos | Passam a responder pela **qualidade dos próprios documentos de processo**, não só por usá-los |
| SM | Deixa de ser o único autor e passa a ser **curador**: consolida o changelog, aponta contradição entre mudanças de papéis diferentes e escala o que ficou inconsistente |
| Stakeholder | Direciona a melhoria ao papel que vive o problema, em vez de passar tudo pelo SM |

### Conflitos com o processo vigente
Um, resolvido: o changelog é do SM pela matriz de propriedade, mas agora recebe entradas de todos. Registrado como **exceção explícita** em `artifact-ownership.md`, com o SM na função de curador — em vez de duplicar o documento por papel, que fragmentaria a memória do processo.

### Como saberemos que funcionou
Instruções de melhoria vindas de mais de um papel no changelog — se só o SM registrar, a distribuição não pegou. E nenhuma entrada de um papel alterando documento de outro.

### Pendente do stakeholder
Nada — a remoção do `/process` e os seis modos `review` foram pedidos explicitamente.

---

## v1.1 — Comando de evolução do processo — 02/09/2026 · *(substituída pela v1.2)*

**Instrução:** "o scrum-master recebe um comando cujo enfoque é o aperfeiçoamento do processo de trabalho do time, onde passarei instruções que alimentarão os documentos do /team, registrando melhorias dos métodos de trabalho, documentação e organização do time".
**Classificação:** escopo de papel + comportamento de comando

### O que mudou
| Documento | Seção | Mudança |
|---|---|---|
| `commands/sm.md` | novo | Comando `/sm review` com quatro modos: registrar melhoria, revisar por evidência, auditar coerência, ver histórico |
| `agents/scrum-master.md` | Responsabilidades | Nova responsabilidade: curadoria e evolução do processo |
| `roles/scrum-master/README.md` | Roteiro, documentos | Modo `/sm review` e os dois documentos novos |
| `roles/scrum-master/templates/process-change.md` | novo | Formato da entrada de mudança de processo |
| `roles/scrum-master/process/process-changelog.md` | novo | Este documento |
| `process/workflow.md` | Cerimônias | Revisão de processo entra como cerimônia periódica |
| `process/artifact-ownership.md` | Matriz | Changelog do processo atribuído ao SM |

### Por quê
O processo vinha mudando por conversa: cada ajuste chegava por mensagem, era aplicado e o motivo se perdia. Sem registro, a próxima pessoa desfaz uma regra por achar que é burocracia — e o modo de falha que a regra evitava volta. O comando dá um caminho único para a melhoria entrar, ser classificada, verificada quanto a conflito e registrada.

### Quem passa a ser cobrado de forma diferente
| Papel | O que muda |
|---|---|
| SM | Passa a responder pela **coerência** do processo, não só pelo seu cumprimento: classifica a instrução, detecta conflito com regra vigente e registra |
| Todos | Mudança de processo passa a ter origem rastreável; ninguém segue regra que não está escrita |
| Stakeholder | Mudança em `agents/` e `commands/` continua sendo dele — o SM propõe, não aplica |

### Conflitos com o processo vigente
Nenhum. Complementa a regra R6 ("decisão tomada é decisão registrada"), estendendo-a das decisões de produto para as decisões de processo.

### Como saberemos que funcionou
Nenhuma regra de trabalho sem entrada correspondente aqui; e, na próxima retrospectiva, o SM consegue explicar a origem de qualquer regra que o time questione.

### Pendente do stakeholder
Nada — `commands/sm.md` e a responsabilidade nova em `agents/scrum-master.md` foram criados a pedido explícito.

---

## v1.0 — Linha de base do time — 01–02/09/2026

**Instrução:** montagem do time Scrum a pedido do stakeholder, com evolução em várias rodadas.
**Classificação:** estrutura inicial

### O que ficou estabelecido
| Elemento | Decisão |
|---|---|
| Papéis | 6 — Scrum Master, Product Owner, Arquiteto, UX, Desenvolvedor, QA |
| Capacidade | Um único desenvolvedor; a construção é uma fila, o paralelismo é entre papéis |
| Distribuição de modelos | Opus no Arquiteto e no UX (produzem especificação), Sonnet em SM/PO/QA, Haiku no dev |
| Empacotamento | `.team/` é um plugin do Claude Code; comandos `/sm` `/po` `/arc` `/ux` `/dev` `/qa` `/team` `/sm review` |
| Fronteira | `.team/` genérico e reutilizável; `.team-project/` com o contexto do projeto |
| Normativos | 12 regras de trabalho (eficiência R1-R6, qualidade R7-R12), fluxo com DoR/DoD e gates, matriz de propriedade |
| Entregáveis | Modelos do SDD (8 documentos) e do conjunto de implementação (4), com dono por documento |

### Por quê
O projeto foi retomado após abandono, com 50 pendências abertas e um documento de status que declarava concluído o que o código não sustentava. As regras nasceram desses modos de falha concretos — cada uma nomeia o que evita.

### Como saberemos que funcionou
Nenhum item fechado sem evidência; nenhuma regra sem forma de verificação; o time replicável em outro projeto sem editar `.team/`.
