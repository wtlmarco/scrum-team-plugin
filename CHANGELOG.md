# Changelog de Entregas

> Versionamento de **entrega** do plugin, no padrão `vMAJOR.MINOR.PATCH` (`v2.x.y`).
> **Não confundir** com o [changelog do processo](roles/scrum-master/process/process-changelog.md) (`vX.Y`), que registra a evolução interna das regras de trabalho do time — esse é alimentado pelo `/review`.
>
> **Como funciona uma entrega:**
> 1. Branch `fix/vX.Y.Z` ou `feat/vX.Y.Z` a partir de `develop` — ou empilhada sobre a branch de uma entrega anterior ainda não mesclada, quando há dependência entre elas.
> 2. As correções/mudanças da entrega vão nessa branch.
> 3. PR para `develop` para aprovação. `main` recebe `develop` quando o stakeholder decide consolidar a linha estável, fora do ciclo por-entrega.
> 4. Uma entrada aqui, mais recente no topo, com **o que foi entregue**, **a branch** (e a base, se empilhada).
>
> `MAJOR.MINOR` acompanham a versão do changelog do processo quando a entrega inclui mudança de processo; `PATCH` (`vX.Y.1`, `vX.Y.2`…) é correção sobre a mesma linha.

---

## v3.82.0 — 2027-01-02
**Branch:** `feat/v3.82.0` a partir de `develop` (`540de4a`, com a v3.81.6) · **Origem:** pedido do stakeholder (02/01/2027) sobre o fechamento do sprint 9 do garden · **Processo:** `v3.82` · **Regra nova:** não

**O problema:** ninguém cuidava da versão, da branch e do pacote da entrega.
- No garden, a versão era escrita à mão. O S7 não teve nenhuma, o S8 e o S9 saíram com a mesma (1.06.00, código 77) e há dois APKs diferentes com esse número. Nenhuma tag existe.
- A tela Sobre não conta o que o S9 entregou.
- O quadro do S7, do S8 e do S9 mostra a Review em andamento, com o sprint já fechado. O `kanban.ps1` parava de gravar assim que a retrospectiva existia, e a retrospectiva é o que marca a Review como feita.

**O que entra:**
- **Uma entrega, uma versão.** Com a chave `release` no `guards.json`, cada sprint e cada bloco de fix reserva a versão ao começar: o sprint sobe a 2ª casa, o fix a 3ª, e o código interno sobe sempre 1. A branch leva a versão (`feat/v1.07.00`, `fix/v1.07.01`). O registro é `.team-project/releases.md`.
- **A 1ª casa nunca sobe sozinha.** O PO propõe na Planning e o stakeholder decide (`package.ps1 open -Major -Because`), por quebra para quem já usa ou marco do produto.
- **`package.ps1`** (novo): `open`, `bump` (escreve a versão nos arquivos, em commit próprio), `build` (gera o pacote com o nome da versão), `check` e `status`.
- **`run.ps1 next`:** com todas as Tasks prontas, confere a versão nos arquivos e pede ao PO o texto das novidades, antes do portão. A G8 libera ao PO só esse arquivo.
- **`git-flow.ps1 finish`:** fecha só com a conferência em ok: versão nos arquivos, código maior que o anterior, novidades, nada sem commit, e o pacote novo, com a versão certa por dentro (lida do próprio APK). Cria a tag e põe a versão no PR. `-NoPackage` e `-NoNotes` pedem o motivo.
- **Quadro:** o sprint fechado é gravado uma última vez, com a Review feita, e não muda mais. O sprint seguinte não abre o quadro com a entrega anterior pendente.

**Não muda:** projeto sem a chave `release` segue como antes, com as branches `feat/sprint-<n>` e `fix/<bloco>`. O push, o PR e a instalação seguem com o stakeholder. O número da versão do plugin segue a R18.

**Tarefas abertas:** nada muda nelas. O sprint em andamento continua na branch em que está; a versão é reservada no próximo `next` e entra nos arquivos depois da última Task.

**No garden:** declarar `release` no `guards.json`; rodar `kanban.ps1 -Sprint 7`, `8` e `9` uma vez; registrar o S9 como parte da 1.06.00; fechar o S10 como 1.07.00 (código 78), com as novidades do S9 e do S10 na tela Sobre.

---

## v3.81.6 — 2026-12-31
**Branch:** `fix/v3.81.6` a partir de `develop` (`37848a1`, com a v3.81.5) · **Origem:** formulário recusado na preparação do sprint 10 do garden · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** o `impasse.ps1` rodou com a raiz em `.team-project`, e não na raiz do projeto. Ele gravou os impasses numa segunda `.team-project` lá dentro, com o número do sprint 1, junto com a rota do formulário. A G24 lê a rota na pasta certa, achou só uma já usada e recusou a pergunta.

**O que entra:**
- Todo script de `scripts/checks` que recebe `-Root` recusa (exit 2) a raiz que fica dentro de `.team-project`, mesmo quando já existe uma segunda `.team-project` lá. A recusa mostra a raiz certa, e nada é gravado.
- A conferência é uma só (`Assert-ProjectRoot`, em `impasse-lib.ps1`). Um teste reprova o script novo que recebe `-Root` e não a chama.

**Não muda:** a raiz do projeto, a rota de uso único da G24 e o `impasse.ps1 close`.

**Tarefas abertas:** nada muda nelas.

**No garden:** repetir na raiz do projeto o `raise` do A-005, que saiu como S1-I2, e depois apagar `.team-project/.team-project/`.

---

## v3.81.5 — 2026-12-31
**Branch:** `fix/v3.81.5` a partir de `develop` (`8c0692d`, com a v3.81.4) · **Origem:** `plugin-report.md` do sprint 9 do garden · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** o S9 fechou, mas deixou cinco defeitos do plugin.
- Uma Task fechou ✅ com "0 de 3" passos: o verify estava verde porque nada tinha mudado. A instalação aprovada no ③ nunca foi rodada, e a G14 a negava ao dev.
- O APK certo foi recusado como velho três vezes. O atestado que resolvia era negado ao Arquiteto pela G8.
- Task sem cenário virava diagnóstico de aceite, com a pasta vazia.
- Doze decisões tinham o **Vale para** em texto livre e não chegaram a Task nenhuma.
- Uma correção do portão juntou seis achados sem relação.

**O que entra:**
- `close.ps1` (R7-passos): "Passos concluídos: n de m" com n menor que m não fecha. Vale a seção mais recente do relatório.
- `run.ps1`: a instalação aprovada no ③ para a Task é conferida antes do dev. Se falta, a sessão a roda e registra com `run.ps1 allow -Ran "<comando>"`.
- `accept.ps1`: guarda de que árvore é cada APK conferido. Arquivo com data nova e conteúdo igual ao dessa árvore não torna o app velho.
- G8: o Arquiteto grava o `apk-attest.json`. A ocorrência de plugin vai ao `note.md` pelo `impasse.ps1 occurrence`, e pelo próprio accept quando há atestado.
- Task sem cenário no alvo: o prompt diz que o accept não roda, o 🔺 GAP vai pela causa, e o verify não avisa de APK velho.
- `plan.ps1` (regra 29): **Vale para** que o script não lê reprova no plano da Task que recebe ou cita a decisão.
- `gate.ps1`: achados independentes abrem correções separadas. Ficam juntos os que citam a mesma Task, cenário ou arquivo.
- `gate.ps1`: a correção que já estava fechada quando o portão mediu não pede medição nova.
- Review e fechamento lembram a ocorrência de plugin sem escolha (investigar ou ignorar).
- Consumo anômalo é medido por Task fechada. Preços do Opus 5.6 e do Sonnet 5.6. A G16 não registra mais a parada sem tipo de agente.

**Não muda:** o portão com achados relacionados, a recusa do app de fato velho, e as permissões da G14.

**Tarefas abertas:** a Task em andamento com passos faltando no relatório passa a não fechar; o dev conclui ou abre 🔺 GAP. A que tem instalação aprovada e não feita espera a sessão instalar. O plano com decisão de **Vale para** ilegível reprova quando for conferido de novo; o Arquiteto acerta a linha.

**No garden:** atualizar o plugin antes do S10. Conferir a T-143, que fechou sem entrega, e as decisões do S9 com **Vale para** em texto livre.

---

## v3.81.4 — 2026-12-31
**Branch:** `fix/v3.81.4` a partir de `develop` (`8b61cae`, com a v3.81.3) · **Origem:** relato do stakeholder sobre o S9 do garden (a autorização da Review pedida quatro vezes, e dois aceites que nunca saíam) · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** dois defeitos se alimentavam.
- No fim da fila, o `run.ps1 next` pedia a autorização da Review sem olhar se ela já tinha sido dada ou se a Review já tinha começado.
- A rota da pergunta ao stakeholder é uma só. A sessão da Review abriu os três aceites de uma vez, e a rota da H-D apagou as outras. A G24 recusou o formulário da H-AD, e o `raise` repetido foi recusado como "já está em andamento". Sem saída, a sessão voltava ao `next`.

**O que entra:**
- `run.ps1 next`: com a fila, o portão e a consolidação feitos, a Review já autorizada (§7), em curso, decidida ou adiada não gera pedido novo. Ele diz as Histórias sem decisão, as decididas que faltam no `review.md` e o comando seguinte. Sai antes de gravar o `.active-run`, que faria o `raise` dos aceites ser recusado.
- `impasse.ps1 raise`: o impasse aberto que perdeu a rota a recebe de volta, com o mesmo id e a mesma pendência. Respondido na §7 e não fechado, manda fechar.
- `impasse.ps1 raise`: com Identificador remoto, a pergunta que ainda não saiu não é apagada pela seguinte (exit 3, nada gravado).
- G24: fora do `sprint run`, a recusa aponta o `impasse.ps1 raise`, e não o `next`.
- Roteiro da Review: uma História por vez — `raise`, formulário, `close`, registro, próxima.

**Não muda:** quem decide o aceite, as opções do formulário, e o projeto sem Identificador remoto, que pode levar várias perguntas num formulário.

**Tarefas abertas:** nenhuma mudança de estado. O sprint com a Review parada no meio se retoma com `/clear` e `/sm sprint review`.

**No garden:** atualizar o plugin e retomar a Review do S9. Faltam a decisão da H-AD (pendência 281) e da H-AB (282), e gravar a da H-D (283) no `review.md`.

---

## v3.81.3 — 2026-12-30
**Branch:** `fix/v3.81.3` a partir de `develop` (`f752b5a`, com a v3.81.2) · **Origem:** pergunta do stakeholder sobre o quadro do S9 do garden (Q-S9 com 527:10 de construção e 987:09 de pausa em cerca de 13 h de relógio) · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** a tabela "Por tarefa e fase" somava a duração e a pausa de cada agente. O executor da Task fica aberto enquanto o dev trabalha: o tempo dele entrava de novo, a espera acima de 20 min virava "pausa", e uma parada da máquina contava uma vez por agente aberto. No S9, os 119 itens com pausa mostravam mais do que a real (204 h contra cerca de 24 h no sprint). A máquina parada por menos de 20 min contava como trabalho.

**O que entra:**
- `scripts/checks/clock.ps1` (novo): soma as rodadas de um item pelo relógio. Cada instante conta uma vez, e só é pausa quando nenhum agente do item trabalhava. O Consolidado segue a mesma regra e conta uma vez o que correu em paralelo.
- A G16 desconta também a parada da máquina menor que 20 min (log de energia do Windows, só no trecho sem chamada do agente) e grava em `gaps` onde cada pausa ficou.
- As rodadas gravadas antes desta versão são medidas uma vez pela transcrição e guardadas em `.team-project/usage-gaps.jsonl`. No hook, até 8 s por chamada; à mão, `kanban.ps1 -GapBudget 600`.
- O `/team-usage` usa a mesma conta no tempo por Task. O total da 1ª linha e a tabela por papel seguem somando o tempo de cada agente, e o texto diz isso.

**Não muda:** custo, tokens, cota e o registro rodada a rodada.

**Tarefas abertas:** nenhuma mudança de estado; o quadro do sprint aberto se corrige na regravação seguinte. Sprint fechado fica como está.

**No garden:** a Q-S9 passa a 401:01 de construção e 347:05 de pausa.

---

## v3.81.2 — 2026-12-29
**Branch:** `fix/v3.81.2` a partir de `develop` (`ab245b9`, com a v3.81.1) · **Origem:** pergunta do stakeholder sobre o quadro do S9 do garden (os 16 achados da revisão final em "aberto", com 10 já tratados pelos donos e 6 na Q-S9) · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** a coluna Situação da "Validação do sprint" só copiava o State do `validation.md`, que o QA muda apenas na rodada seguinte. Entre uma rodada e outra, o quadro e o `/team-status` mostravam tudo em aberto, embora o portão já soubesse, pelo `gate/<ID>.md` e pela `Q-S<n>`, o que estava tratado.

**O que entra:**
- O achado ainda aberto mostra em que ponto está (`Get-FindingProgress`, `lib.ps1`): aberto · em correção (Q-S<n>) · correção parada (Q-S<n>) · corrigido, falta o teste (cenário) · tratado, aguarda a rodada N. "Resolvido" continua só com o QA.
- A linha **Achados** conta por ponto, e a linha "Revisão final" do `/team-status` separa os abertos dos em correção e dos tratados.
- **Defeito antigo corrigido no `/team-status`:** a linha "Revisão final" não aparecia, e as partes prontas "mais recentes" saíam na ordem do quadro. O laço do resumo usava `$s`, que no PowerShell é o mesmo `$S` da pasta do sprint (`team-view.ps1`).
- As regras de resolução que ainda vale, correção substituída e correção já julgada saíram do `gate.ps1` para a `lib.ps1`, para o portão e o quadro lerem a mesma coisa. As decisões do portão não mudam.

**Tarefas abertas:** nenhuma mudança de estado; o quadro se corrige sozinho na regravação seguinte. Nada a fazer à mão.

**No garden:** o quadro do S9 passa a mostrar 10 achados aguardando conferência e 6 em correção (Q-S9).

---

## v3.81.1 — 2026-12-27
**Branch:** `fix/v3.81.1` a partir de `develop` (`e3760df`, com a v3.81.0) · **Origem:** a preparação do benchmark (plano da virada §7, item 2d, achado em 08/12 e decidido pelo stakeholder em 27/12: corrigir e remontar) · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** na varredura de import (`quality-lib.ps1`, sem ferramenta de arestas), o `import com.app.R` que o Android gera não acha arquivo `R.kt` e cai para o pacote (`com/app`), virando aresta para um arquivo qualquer dele. No app Android quase toda tela importa o `R`, e o arquivo do pacote raiz (a `MainActivity`) importa a tela: o portão acusava um ciclo que não existe na Q27 e podia acusar violação de anel na Q1. O mesmo valia para `R.string`, `R.*`, `BuildConfig` e `Manifest`.

**O que entra:**
- `Get-QmAndroidGenerated` (`quality-lib.ps1`): nos arquivos `.kt`, `.kts` e `.java`, o import com um segmento `R`, ou que termina em `BuildConfig` ou `Manifest`, só vira aresta se existir um arquivo com esse nome exato (o `R.kt` de verdade continua valendo); nunca cai para o pacote. O `android.R` também não vira aresta.
- Caso novo na suíte (`v3.81.1: varredura do Kotlin`): sem a correção, a aresta falsa `Tela.kt → MainActivity.kt` aparece.

**Tarefas abertas:** nenhuma mudança de estado; a medida seguinte do portão ou do `verify full` já sai sem a aresta falsa. Nada a fazer à mão.

**No garden:** sem efeito (Angular/TypeScript; a varredura do JS/TS não muda).

---

## v3.81.0 — 2026-12-22
**Branch:** `feat/v3.81.0` a partir de `develop` (`3c07454`, com a v3.80.0) · **Origem:** o run do S9 do garden parado em 21/12 (a T-132b mandada 4 vezes e recusada 4 vezes; a T-159 em 🔴 por um motivo falso, segurando 9 Tasks) e a pergunta do stakeholder ("por que esses erros ainda acontecem com tanto que já mexemos no plugin?") · **Processo:** v3.81 (SM + Arquiteto) · **Plano:** `melhorias/plano-invariantes-do-run.md` (D-1 a D-6 de 21/12) · **Regra nova:** nenhuma (cinco garantias no lugar de regras pontuais)

**O problema:**
- A T-132b esperava a T-159, e só a decisão do 🔺 GAP no plano dizia. O `start` a recusava pela regra 42 e mandava "a sessão acrescenta" no quadro; a sessão não acrescentava, e o `next` a mandava de novo.
- O detector de laço (v3.70.1) não disparou: o `kanban.md` muda a cada chamada (previsão "falta ~5,2 h · termina às 02:01", Rodadas, custo), e o retrato nunca se repetia. No `next-history.jsonl` do garden, a mesma chave saiu 8 vezes, cada uma com contagem 1.
- A T-159 estava 🔴 porque "o parser não reconhece ## Parei no passo". Era falso: a regex lê a seção, e o relatório a tinha. O 🔴 com causa `outside` não pedia a decisão de ninguém.
- As 9 Tasks que esperavam a T-159 viraram 🔴 "dependência: T-159 ainda parada". A classe delas era 'outro', e nenhuma parada as via. O teto de contexto voltou 6 vezes no mesmo ponto, sem limite.

**O que entra (as cinco garantias):**
- **I1 · o `next` só manda o que o `start` aceita** (`run.ps1` `Get-StartRefusals`, `Invoke-StartGate`): o `start` e o `next` leem a mesma lista de recusas (bloqueada, replan, sobra, comandos, negado, dependência, exceções, tamanho). Antes do executor, a recusa vai ao dono dela: a dependência o script grava, o tamanho vai à divisão, o resto ao Arquiteto em instância curta. A mesma recusa depois da volta do dono → 🔴 `repeated`.
- **I2 · o script grava o estado que ele confere** (`lib.ps1` `Add-BoardDeps`): a dependência que o plano diz (§3 ou o campo novo `**Depende de (decisão do GAP):** T-<n>`, D-2) vai à coluna **Depende de** pelo script, no `next`, no `start` e no `mark`. Nenhuma PRÓXIMA AÇÃO manda a sessão acertar quadro, plano ou Bloqueios; um caso da suíte confere.
- **I3 · o bloqueio é dado** (`mark.ps1`): `-To blocked` sem `-Reason` recusa; `-Cause outside` pede `-Decision` (quem concluiu que não é do time e onde); `-Cause dependency -WaitsFor T-<n>` grava a espera no quadro, e a Task não fica 🔴: a fila a segura até a outra fechar. O 🔴 antigo "dependência: T-<n>" migra sozinho no `next`.
- **I4 · a mesma coisa duas vezes sobe** (D-3, `$script:NextLoopMax = 1`, `Get-KanbanLoopText`): a mesma ação com o mesmo retrato sai uma vez; a 2ª vai ao Arquiteto, a 3ª ao PO, a 4ª à porta única. O retrato do `kanban.md` é só o quadro e os Bloqueios, sem a previsão. O teto no mesmo ponto: 2ª vez → Arquiteto divide o passo, 3ª → 🔴 `repeated`.
- **I5 · o 🔴 que segura outra Task sobe na hora** (D-4, `Get-HoldingBlocks`, `Invoke-HoldingBlockStop`): o `next` vai ao degrau 1 (PO + Arquiteto, "confira o motivo no disco") no mesmo instante; se segue em 🔴, vai à porta única (`impasse.ps1 ladder`, exit 3). Estado em `handoff/S<n>-segura.json`.
- **A versão nova põe as Tasks abertas no modelo dela** (D-1, D-5, `Invoke-VersionPass`, era o `Invoke-PlanRecheck`): no primeiro `next` da versão, os planos ⬜, 🟦 e 🟨 passam pelo que o `start` recusaria; a dependência o script grava, o resto vai ao Arquiteto num pedido só. Sem congelar o sprint. O C3 (`release.ps1`) exige a linha **Tarefas abertas:** na entrada do CHANGELOG.
- Textos de `gate.ps1`, `impasse.ps1`, `hooks/pre-tool.ps1`, `plan.ps1` e do loop do PO com `-Decision`; `impasse-matrix.md` (R-B e as linhas de dependência e de 🔴 que segura), modelo `implementation-plan.md`, `agents/task-runner.md`, `rituals/team-update.md`.

**Tarefas abertas:** o primeiro `next` desta versão grava no **Depende de** a dependência que o plano de cada Task aberta diz (incluindo a 🟨), tira de 🔴 a Task que só esperava outra e leva ao degrau 1 a Task em 🔴 que segura outra. Planos com comando recusado vão ao Arquiteto num pedido só. Nada a fazer à mão.

**No garden:** a T-132b ganha a T-159 no **Depende de** e sai da fila sem disparo; as 9 Tasks "dependência: T-159 ainda parada" voltam à fila com a espera no quadro; a T-159 vai ao degrau 1 com "confira o motivo no disco" (o relatório tem `### Parei no passo`).

---
## v3.80.0 — 2026-12-19
**Branch:** `feat/v3.80.0` a partir de `develop` (`6f98f23`, com a v3.79.0) · **Origem:** as 11 Tasks paradas ao mesmo tempo no S9 do garden e a pergunta do stakeholder ("por qual motivo não poderia ter sido melhor organizada a execução ordenando por dependência primeiro?") · **Processo:** v3.80 (SM + Arquiteto) · **Plano:** `melhorias/plano-v3.80-fila-sem-parada-evitavel.md` (D1–D6 de 19/12) · **Regras novas:** 42 e 43 do plano

**O problema:**
- Só a T-162 esperava outra Task (a T-155). O plano dizia, o quadro não, e o dev parou no passo 0.
- Oito Tasks (Q1: T-151, T-173, T-175, T-180, T-182; Q27: T-183, T-199, T-202) esperavam uma exceção da régua que o Arquiteto já tinha decidido. A decisão mandava "a sessão ou o SM" rodar o `quality.ps1 -Debt`, e ninguém no run rodava. A T-172 voltou 9 vezes ao Arquiteto.
- A T-147 e a T-150 tinham plano com `git checkout --`, que a v3.79.0 recusa. A recusa só aparecia no `start`, uma Task por vez.
- A fila seguia abrindo Task nova: cada uma parava pela mesma causa e deixava um commit "(checkpoint, sem fechar)".

**O que entra (quatro ajustes):**
- **Dependência do plano no quadro** (`plan.ps1` regra 42, `Get-PlanPrereqGaps`, `run.ps1 start`): a Task que a §3 cita como origem de um pré-requisito tem de estar no **Depende de**, direto ou pela cadeia, ou já ✅. Se não estiver, o `plan.ps1` reprova (linha `dependência`) e o `start` recusa o dev (`⏸ dependência`). `não: <o contorno>` em **Atende ao plano?** diz que a Task não espera (D1).
- **Exceção da régua pelo script** (`plan.ps1` regra 43, `Get-PlanRulerExceptions`, `run.ps1 start`): a linha `` - exceção: DT-<n> · Q<n> · `<chave>` — D-<k> `` vai no plano, só para Q1, Q25, Q27, Q30 e Q31. O `plan.ps1` confere o formato, o DT em `## Débito técnico` do Product Backlog, a D-<k> e a forma da chave (linha `exceções`). O `start` grava a exceção pelo `quality.ps1 -Debt` antes do dev; a que já está gravada fica como está (D2). Na Q27, o ciclo cujos módulos estão todos num ciclo excetuado passa como o mesmo débito e é dito na linha (D3).
- **Os planos conferidos na versão nova** (`run.ps1 next`, `Invoke-PlanRecheck`): no primeiro `next` de cada versão, os planos ⬜/🟦 que não começaram passam pelo que o `start` desta versão recusa: comando que o run nunca libera, comando negado, dependência e exceção. Só dependência → a sessão acerta **Depende de**, sem agente. Outra recusa → o Arquiteto corrige todos num pedido só. A mesma recusa depois da volta → 🔴 causa `repeated`. O estado fica em `handoff/S<n>-planos-v<versão>.json`, e a lista no `.md` ao lado (D4).
- **A mesma causa para a fila** (`run.ps1 next`, `Get-BlockClass`, `Invoke-SameCauseStop`): com 2 ou mais 🔴 abertos da mesma classe (a régua por regra, o comando recusado), o `next` não abre Task nova. Na 1ª vez, vai ao degrau 1 numa instância para todas. Na 2ª, vai à porta única (`impasse.ps1 ladder`, um formulário). A Task em construção segue; a dependência e o alvo não contam. Estado em `handoff/S<n>-mesma-causa.json` (D5).
- `close.ps1` (R7): a mensagem da régua leva à linha `- exceção:`. `Get-NotTeamExit`: nunca manda a sessão ou o SM rodar o `-Debt`.
- Modelo `implementation-plan.md` (regras 42 e 43, `### Exceções da régua` na §2a, o T-ID na §3), `agents/architect.md`, `artifact-ownership.md`, `standards/quality-measure.md`, `rituals/team-update.md`.

**No garden:** o primeiro `next` desta versão pede à sessão a dependência da §3 em 11 planos (T-231 a T-241, todos ⬜/🟦). A T-162 já está em 🔴 e entra no **Depende de** à mão (T-155). As 8 Tasks da régua voltam pelo degrau 1 com a linha `- exceção:` no plano.

---
## v3.79.0 — 2026-12-18
**Branch:** `feat/v3.79.0` a partir de `develop` (`82ee7e1`, com a v3.78.1) · **Origem:** o bloqueio da T-147 no S9 do garden e a pergunta do stakeholder ("não existe um protocolo de entrada e saída para cada um?") · **Processo:** v3.79 (SM + Arquiteto + Dev) · **Plano:** `melhorias/plano-v3.79-codigo-da-task-no-commit-dela.md` (D1–D7 de 18/12) · **Regra nova:** nenhuma (a regra 15 do plano ganha a linha **Movimento:**)

**O problema:**
- A T-142a e a T-142b fecharam ✅ pelo ramo "o -Apply gravou, o -Post não confirmou (R24)", que não fazia commit. O código delas ficou no disco.
- O start atribuía o pendente a qualquer Task aberta com o arquivo na lista, também à 🟦 que nunca começou: a T-207, a T-187 e a T-204 receberam commits "checkpoint" com o código da T-142a e da T-146.
- A T-146 moveu dezenas de telas com um script; o plano listava 3 arquivos e o commit dela levou 2.
- A D-18 mandava `git checkout --` para devolver o trabalho alheio. A G14 nega, e a T-147 parou duas vezes.
- O executor rodou `done -Result ok` sem ler o GAP do dev; o operator mediu 32 min de suíte numa árvore intocada.

**O que entra (quatro contratos):**
- **Saída da Task** (`run.ps1 done`, `Save-TaskCommit`, `Save-CloseCommit`): o commit vem logo depois do ✅ gravado pelo `-Apply`, nos dois ramos. Uma regra só para checkpoint, fechamento e complemento (`Get-TaskCommitFiles`, `Invoke-ScopedCommit`): a área do plano e, na Task em construção, tudo o que ela mudou desde o retrato do início (D1). Commit que falha → `handoff/<ID>-uncommitted.json` e o `next` tenta de novo; na 2ª falha, o SM.
- **Entrada da Task** (`run.ps1 start`, `Resolve-PendingOwners`): só Task que já começou é dona. Pendente na área de Task aberta e começada → checkpoint dela; de Task fechada → `<ID> (complemento)`; sem dono ou com dois na área da Task → `handoff/<ID>-sobra.json`, o dev não começa e o executor devolve `⏸ sobra na área → SM`. O `next` leva ao SM, que grava o dono por `run.ps1 leftover -Task <ID> -Owner <T-ID | chore>`; se seguir, 🔴 causa `outside` (degrau 1, depois o stakeholder — D3). O retrato `alheios.json` ganha `first` e `left` e se refaz na volta.
- **Saída do Arquiteto** (`plan.ps1` regra 32, `Get-DecisionCommandGaps`): a decisão do GAP no plano e a `## D-<k>` que vale para a Task passam pela leitura de destrutivo, instalação, rede e push; `git restore` (fora do `--staged`) e `git stash` entram como destrutivo. O `start` recusa e manda ao Arquiteto.
- **Entrada do done** (`Get-OpenGap`): vale a seção mais recente do relatório; `-Result ok` com 🔺 GAP aberto ali segue como GAP, e a causa se lê na mesma seção (D4).
- **Movimento** (D2): a linha **Movimento:** (`<origem>/` → `<destino>/`) no plano — as duas pastas são área da Task na G9, no commit e no R4; o `plan.ps1` confere o formato (linha `movimento`).
- **Régua:** as linhas da Task vêm só dos commits com o id dela feitos depois do primeiro start (`Get-QmTaskLines`, `Get-QmTaskPrior`, `verify.ps1`).
- Modelo `implementation-plan.md` (regra 15), `agents/task-runner.md`, `COVERAGE.md` (G9).

**No garden:** os restos da T-142a e da T-142b já foram para `8aaf552` e `d5e2ebc` (D6). A D-18 do `decisions/S9.md` manda `git checkout --`: o `plan.ps1` da T-147 reprova até o Arquiteto reescrevê-la.

---
## v3.78.1 — 2026-12-16
**Branch:** `fix/v3.78.1` a partir de `develop` (`fd29f14`, com a v3.78.0) · **Origem:** formulários do S9 do garden (T-144) e a pergunta do stakeholder ("se o requisito é qualidade, por que eu libero o comando que a valida?") · **Processo:** addendum v3.78.1 (SM + Arquiteto + QA) · **Regra nova:** nenhuma

**O problema:**
- A T-144 declarou o `quality.ps1` do plugin no plano. A conferência do plano o deu por faltante e abriu o formulário de comandos. O `run.ps1 allow` recusou gravá-lo, porque a G14 já o libera pelo caminho, e o formulário voltou: "a autorização não ficou registrada". Laço sem saída pelas opções.
- A conferência tinha um corte próprio dos trechos. `(Get-Content a.json -Raw | ConvertFrom-Json).duplicates` virou `(Get-Content` e `ConvertFrom-Json).duplicates` no `runCommands` (15/12).
- O estado de partida ia ao stakeholder com uma opção que é do QA (ajustar o cenário).
- O fechamento do S8 levou ao formulário "27 reparos — não mexer agora (recomendado)".

**O que entra:**
- **A conferência do plano lê pela G14** (`hooks/pre-tool.ps1`, `lib.ps1` `Get-PlanCommandGaps`):
  - o `pre-tool.ps1` ganha o modo biblioteca (`$script:PreToolAsLibrary`): o `plan.ps1` e o `run.ps1` o carregam e o despachante não roda; a negação da G5/G8/G9 vira exceção em vez de sair;
  - `Get-RunListMisses` chama a própria `Test-CommandText` com a lista do projeto e o papel do dev, e devolve os trechos que ela não libera;
  - script do plugin (nome solto, `${CLAUDE_PLUGIN_ROOT}`, cache ou a pasta do plugin) nunca falta: `Test-PluginScriptText`, a mesma leitura que o `run.ps1 allow` passa a usar.
- **Estado de partida pelo QA** (`run.ps1 done -Result env`): a rota grava `waitsFor qa`; o QA ajusta o `.scn` (accept de novo, sem formulário) ou conclui pelo `impasse.ps1 ladder`, e só então o formulário com o estado de partida ou a prova por teste.
- **Configuração para acompanhar** (`knowledge.ps1`): a contagem de reparos e os comandos que ficam em `runCommands` saem das propostas do formulário e vão a uma seção própria do `lessons.md`.
- Matriz de impasses §1d, `workflow-sprint.md`, modelos `retrospective.md` e `implementation-plan.md`, `COVERAGE.md` (G14).

**No garden:** com a v3.78.1, o `run.ps1 next` segue a T-144 sem formulário. O `runCommands` tem `(Get-Content` e `ConvertFrom-Json).duplicates`, sobras sem efeito.

---

## v3.78.0 — 2026-12-15
**Branch:** `feat/v3.78.0` a partir de `develop` (`bbc3022`, com a v3.77.2) · **Origem:** pedido do stakeholder sobre o kanban do S9 do garden ("preciso conseguir ler o avanço do sprint") · **Processo:** sim (v3.78, SM) · **Regra nova:** nenhuma

**O problema:** no `kanban.md` do S9 do garden:
- a Série e o Registro de transições continuavam no quadro, parados na Planning;
- o Burndown marcava 0 de restante em todos os dias e saltava para 101,25 no dia de hoje;
- o Resumo (18:50) e o Agora (19:08) tinham horas diferentes, e o motivo da T-172 parada estava errado;
- o "Precisa de você: 15 decisões" convivia com a tabela "Decisões pendentes do stakeholder" vazia.

A causa dos dois primeiros é a mesma: o modelo do `consumption.md` já traz as duas seções vazias. Com isso, o `kanban.ps1` não levava a linha 0 para lá, e o `mark.ps1` gravava a partir da linha de separação da tabela: o restante saía "---", depois 0. O motivo errado vinha de "teto", que casava dentro de "Arquiteto".

**O que entra:**
- **A Série e o Registro saem do quadro** (`lib.ps1` `Merge-SprintRecord`, `kanban.ps1`, `mark.ps1`). As linhas do `kanban.md` que faltam no `consumption.md` entram no começo da tabela de lá, e a seção sai do quadro, mesmo quando o `consumption.md` já tem a seção.
- **Burndown pelo Registro** (`lib.ps1` `Get-SprintSchedule`, `Get-DoneDates`):
  - o restante de cada dia é o das partes abertas mais o das prontas depois desse dia, com a estimativa do quadro;
  - a Série só serve quando não há Registro;
  - a tabela por dia embaixo do gráfico sai.
- **O Agora dentro do Resumo** (`hooks/common.ps1` `Write-NowSection`, `plain.ps1` `Format-PlainNowLine`):
  - a seção "## Agora" vira a linha **Agora** do Resumo, em frase: a parte, a etapa, quem trabalha, fazendo o quê, desde quando e quem chamou;
  - o hook regrava essa linha e a hora do Resumo a cada ação; o `kanban.ps1` a mantém;
  - a última parte pronta vai no Andamento.
- **Parado com quem destrava** (`plain.ps1` `Get-PlainBlockInfo`, `Get-PlainBlockReason`):
  - o motivo vem da causa que o `mark.ps1` grava no bloqueio, e da frase só quando não há causa;
  - a linha diz quem destrava e desde quando;
  - "teto" só como palavra inteira, e "arquitet" não conta mais como dúvida técnica.
- **Decisões pendentes geradas** (`plain.ps1` `Format-PlainPendingTable`, `kanban.ps1`):
  - a tabela do Controle sai da mesma lista do "Precisa de você": todas as pendências abertas do README §7, de qualquer sprint, com o número, onde nasceu e desde quando;
  - o SM não a escreve mais à mão.

**No projeto:** depois de atualizar o plugin, a próxima rodada regrava o quadro: a Série e o Registro saem, o Burndown se corrige e a tabela de pendências se enche. Com a linha 0 da Série no lugar, o prazo pela estimativa volta a valer: no garden, "🔵 Adiantado", com prazo em 01/04. Pendência antiga que não vale mais sai com `pending.ps1 resolve -N <n> -Summary "<a decisão>"`.

---

## v3.77.2 — 2026-12-15
**Branch:** `fix/v3.77.2` a partir de `develop` (`a770ea5`, com a v3.77.1) · **Origem:** relato do garden no S9 (T-178 bloqueada pela Q1 com as exceções da DT-009 já gravadas) · **Processo:** não · **Regra nova:** nenhuma

**O problema:** o verify full da T-178 mediu às 08:56 e reprovou a Q1 em 5 arestas de `regras-colheita.ts`. Às 08:58 o `quality.ps1 -Debt` gravou as 5 exceções da DT-009 na régua. O verify seguinte, com a mesma árvore, reaproveitou a medida reprovada: a reutilização comparava só o `at` da régua, e a exceção muda a régua sem mudar o `at`. O close repetia a violação e mandava o dev corrigir o código; apagar o `quality.json` à mão não era de ninguém.

**O que entra:**
- **A impressão digital da régua** (`quality-lib.ps1` `Get-QmBaselineStamp`, SHA-256 do `baseline.json`): a medida da Task grava `baseStamp`. O verify full só reaproveita a medida com a mesma árvore **e** a mesma impressão; com a régua mudada, mede de novo e diz por quê. A medida anterior à v3.77.2, sem a impressão, é medida de novo uma vez.
- **O close pela régua de hoje** (`close.ps1` R7-qualidade): a violação de uma medida feita contra outra régua não manda corrigir o código; manda rodar o verify full de novo (a suíte da mesma árvore é reaproveitada, só a medida é refeita).

**No projeto:** depois de atualizar o plugin, rode o `verify.ps1 -Task <ID> -Mode full` da Task bloqueada (no garden, T-178) e o close. Não apague o `quality.json`.

---
## v3.77.1 — 2026-12-14
**Branch:** `fix/v3.77.1` a partir de `develop` (`9a4f61c`, com a v3.77.0) · **Origem:** relato do garden no S9 (o quadro mostrava 108 partes "Sendo planejadas") · **Processo:** sim (addendum da v3.77, SM) · **Regra nova:** nenhuma

**O problema:** no S9 do garden, o quadro mostrava 108 partes em "Sendo planejadas". Dessas, 98 já tinham o plano em `plan/` e esperavam a fila de um dev só; as 10 sem plano (T-203 a T-212) tinham o planejamento disparado em 13/12 pelo lote que parou no limite de 5 horas. O quadro separava só pela marca 🟦, que vale do disparo do plano até o dev começar. E a coluna Plano dizia "a escrever" com o plano gravado (T-179): o link era a sessão que punha à mão, e nos planos em grupo ela não punha.

**O que entra:**
- **O 🟦 dividido pelo arquivo do plano** (`lib.ps1` `Get-SprintTasks` ganha `PlanReady` e `PlanLinked`; `plain.ps1` `Test-PlainInStage`): o quadro do `kanban.md`, o "## Resumo" e o `/team-status` mostram **Com plano pronto** e **Sendo planejadas**; o `/team-status detalhe` conta `🟦 N (k com plano)`. A marca não muda: o Registro de transições e o R24 seguem iguais.
- **O link na coluna Plano pelo `next`** (`run.ps1`, `Set-BoardPlan` do plano externo): o plano que existe em `plan/` e não tem link na coluna ganha o link; a Task sem plano fica como está.
- Docs: `how-to.md` (`/team-status`), modelo `kanban.md`, `sprint-run.md`.

**Suíte:** quadro, `/team-status` e detalhe com uma Task de plano pronto e uma sem plano; o `next` grava o link só na que tem plano, e não regrava na volta seguinte.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.77\.1|v3\.53\.2|v3\.59\.0|v3\.67\.5|v3\.53\.4'` → 214 casos · 0 falharam · `-Full` → 1638 casos · 1 falhou (PAR-08, a rolagem da paridade CDP que já oscilou na v3.76.0; rodado de novo: 8 casos · 0 falharam) · C3 ok (R17 bloco v3.77 com 4291 bytes)

**Projeto antigo:** nada a fazer. O próximo `next` grava os links que faltam, e a próxima regravação do quadro já sai dividida.

---
## v3.77.0 — 2026-12-14
**Branch:** `feat/v3.76.0` (a mesma da v3.76.0, a pedido do stakeholder: um PR só) a partir de `develop` (`c150190`) · **Origem:** `melhorias/plano-lote-de-planos.md`, Entrega B (D4 e D5) · **Processo:** sim (v3.77, Arquiteto + Dev) · **Regra nova:** a 41 do plano e a 12 da ficha

**O problema:** no S9 do garden, o teto de 6 arquivos por Task partiu 24 migrações movidas pela mesma receita em 5 Tasks (T-157 a T-161). Cada uma pagou de novo o plano, o dev, o `verify` e o fechamento; o próprio breakdown dizia "nenhuma divisão cabe em 6 arquivos editados".

**O que entra:**
- **A série na ficha** (`lib.ps1` `Get-FichaSeries`, `Get-FichaUnits`, `Test-FichaTooBig`): `**Série:** <receita> — <arquivos ou glob> (<n>) · critério: \`<comando>\``. A série com critério conta 1 no teto de 6, mais os arquivos fora dela; sem critério por comando, conta arquivo por arquivo.
- **Teto da série:** `guards.json` → `quality.seriesMax` (padrão 30). Acima dele, o `next` pede a divisão da série ou um **Comandos implicados:** (o script que aplica a receita).
- **O pedido de divisão explica** a série acima do teto e a série sem critério (que não conta como série).
- **Regra 41** (`plan.ps1`, linha `série`): o plano traz `**Série:**` com a receita e o critério por comando, e a lista fechada com todos os arquivos da série (R7). Reprova a série sem critério, a série da ficha ausente no plano e a lista menor que a série.
- Docs: `breakdown.md` (campo e regra 12; a regra 7 conta receitas), modelo `implementation-plan.md` regra 41, `external-plan.md` `[série]`, `agents/architect.md`, `agents/developer.md` (aplicar em blocos de até 6, critério a cada bloco), `how-to.md`.

**Suíte:** série de 24 com 2 fora → 3 unidades, não divide; sem critério → divide com a explicação; série de 40 com teto 30 → divide ou Comando implicado; `seriesMax` 50 → cabe; regra 41 (plano sem a série, série sem critério, lista menor, ok).

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.77\.0|v3\.76\.0|v3\.53|v3\.57\.7|v3\.75\.0|v3\.67\.11|v3\.60\.0'` → 303 casos · 0 falharam · `-Full` → 1633 casos · 0 falharam · FIM exit=0 · C3 ok

**Projeto antigo:** nada a fazer. Ficha sem **Série:** segue igual.

---

## v3.76.0 — 2026-12-14
**Branch:** `feat/v3.76.0` a partir de `develop` (`c150190`, com a v3.75.0) · **Origem:** `melhorias/plano-lote-de-planos.md`, Entrega A (D1 a D6 pela recomendação) · **Processo:** sim (v3.76, SM + Arquiteto) · **Regra nova:** nenhuma (a regra 25 do plano muda de unidade)

**O problema:** no S9 do garden, o Arquiteto custou US$ 81. Cada ficha abria uma instância que relia o mesmo código (~84 mil tokens, US$ 1,02 por plano). Quando as fichas faltavam, uma instância recebeu 104 Tasks, fez ~62 planos por US$ 20 e parou no limite de 5 horas. As 104 Tasks caíram no fallback porque o `Get-Ficha` não lia o `S9-debitos.md`.

**O que entra:**
- **Planos em grupo** (`lib.ps1` `Get-FichaReadSet`, `Get-PlanGroup`, `Get-PlanGroupTokens`; `run.ps1 next` `Write-PlanGroupAction`):
  - a leitura de cada ficha vira blocos de 20 linhas (faixas do **Código a ler**, seções das **Fontes**, Fontes nomeadas, decisões comuns da seção);
  - duas fichas se ligam quando a parte comum passa de 0,3 (Dice); bloco lido por mais da metade das fichas não conta (com 8 ou mais);
  - o grupo parte da Task pronta, cresce pela maior sobreposição até o contexto estimado (80 mil + 72 tokens por linha única + 4 mil por plano) caber em `run.planGroup.context` (150 mil) e em `run.planGroup.max` (20 Tasks); a dependência ainda sem plano entra só depois da sua dependência, e vem antes no prompt;
  - o recorte `handoff/<semente>-grupo.md` traz a leitura comum uma vez, uma seção por Task (ficha, dependências, resumo do QM), as armadilhas da stack, as decisões, o conhecimento, os trechos de todas e o guia; o prompt pede um plano por Task, cada um no seu arquivo;
  - fica de fora: Task com **Base:**, acima de 6 arquivos previstos, com caminho da ficha que não existe ou faixa a corrigir;
  - `run.planGroup.max: 1` volta ao plano por Task.
- **Sem ficha, grupos pequenos:** o fallback deixa de mandar a História inteira e pede o primeiro grupo pelo mesmo teto (2 Tasks por padrão); o `next` seguinte pede o resto sem repedir as fichas.
- **Fichas em `S<n>-*.md`:** o `Get-Ficha` lê o `S<n>.md` e depois os `S<n>-<tema>.md`; a correção da ficha (regra 28 e divisão) aponta o arquivo dela.
- Docs: regras 25 e 28 do `implementation-plan.md`, `breakdown.md`, `agents/architect.md`, `roles/architect/README.md`, `sprint-run.md` passo 1, `how-to.md` (Conversa enxuta).

**Suíte:** casos novos do grupo (três fichas com a mesma faixa → um grupo, dependência antes, distinta de fora; teto de contexto 95 mil corta; `max: 1` volta ao de antes; **Base:** sai; plano já escrito sai do grupo), da ficha em `S1-debitos.md` e do fallback em grupos (2 de 3, depois o resto sem repedir as fichas).

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.76\.0|v3\.75\.0|v3\.53|v3\.67\.11|v3\.60\.0'` → 295 casos · 0 falharam · `-Full` → 1625 casos · 1 falharam (PAR-08 da paridade CDP, intermitente: de novo, 8 casos · 0 falharam) · C3 ok

**Projeto antigo:** nada a fazer. Para voltar ao plano por Task: `guards.json` → `"run": { "planGroup": { "max": 1 } }`.

---

## v3.75.0 — 2026-12-13
**Branch:** `feat/v3.75.0` a partir de `develop` (`baa7c79`, com a v3.74.0) · **Origem:** `melhorias/plano-regua-no-plano-e-divisao.md`, Entrega B (D-1 e D-2; minor pela D5) · **Processo:** sim (v3.75, SM + Arquiteto) · **Regra nova:** a 40 do plano

**O problema:** no S9 do garden, cada Task nascida da divisão custou em média US$ 0,96 de plano ao Arquiteto. Ele relia o plano da Task dividida e reescrevia decisões já tomadas, quando a divisão só muda o recorte.

**O que entra:**
- **D-1 · a Base: que o script lê** (`run.ps1` `Write-SplitAction`, `lib.ps1` `Get-FichaBaseRef`):
  - a divisão pede em cada ficha nova `**Base:** \`<plano pai>\` — passos 1, 2, 3, 5` (ou `blocos 1-2`);
  - o `next` confere a linha antes do plano. Forma que não se lê, pai que não existe ou passo que a §4 do pai não tem → o Arquiteto corrige a ficha numa instância curta.
- **D-2 · o plano filho gravado pelo run** (`lib.ps1` `New-ChildPlan`, `run.ps1 next`):
  - o `next` grava `plan/<ID>-<slug>.md` com o título da Task nova, as seções do pai e, na §4, só os passos da **Base:**, renumerados, cada um com "(passo N do plano pai)";
  - marcas `<<ajustar` no cabeçalho, na §1, na §2a, nas Premissas e na §6;
  - o prompt passa a "Ajuste o Plano de Implementação … em `<caminho>`": o Arquiteto tira o que é da outra Task e não reescreve o que segue valendo;
  - o filho já gravado não se regrava; o neto sai do filho pela mesma lógica.
- **Regra 40** (`plan.ps1`, modelo do plano, `external-plan.md`): plano com `<<ajustar` ou `<<preencher` reprova na linha `marcas`.
- **`guards.json` → `run.splitPlanCopy: false`** volta ao plano escrito do zero (documentado no `how-to.md`).
- Docs: `agents/architect.md`, `sprint-run.md` §Plano acima de 30 KB, modelo `implementation-plan.md` regra 40.

**Suíte:** casos novos da D-1 (pai ausente, forma que não se lê), da D-2 (filho gravado com os passos 1 e 3 renumerados, origem e marcas; prompt de ajuste), da regra 40 (filho reprova, sem marcas passa) e de `New-ChildPlan` (blocos 2-3, neto, passo que não existe, "1 e 2" fora da forma, faixa "1-3, 5"); o caso v3.53.6 da Base roda com `splitPlanCopy: false`.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.75\.0|v3\.53\.6 item 1|v3\.57\.7|v3\.53\.4' -Suites check` → 130 casos · 0 falharam · `-Full` → 1616 casos · 0 falharam · FIM exit=0 (C3 incluído)

**Projeto antigo:** nada a fazer. A ficha com **Base:** em texto livre volta uma vez ao Arquiteto, para a forma nova, antes do plano.

---

## v3.74.0 — 2026-12-13
**Branch:** `feat/v3.74.0` a partir de `develop` (`7dc21ee`, com a v3.73.3) · **Origem:** `melhorias/plano-regua-no-plano-e-divisao.md`, Entrega A (D1 a D3) · **Processo:** sim (v3.74, Arquiteto + Dev) · **Regra nova:** a 38c do plano

**O problema:** no trecho do S9 do garden, 6 dos 9 GAPs que o Arquiteto decidiu foram da régua de qualidade (US$ 5,0, 26 % do custo dele). A régua só aparecia no `verify full`, depois da construção, e o dev batia nela.

**O que entra:**
- **R1 · função nova é a que não existia antes da Task** (`quality-lib.ps1` Q6, `quality-phases.ps1` `Get-QmTaskPrior`):
  - a versão de antes é a do pai do primeiro commit da Task no arquivo, ou a do HEAD;
  - a função que já existia e teve a assinatura mudada segue o teto da régua e a exceção, sem passar dela (T-109a: `criar` com a DT-021 até 14 deixou de reprovar);
  - a linha da Q6 diz a regra que valeu.
- **R2 · a régua também no plano leve** (`plan.ps1`): a 38a e a 38c valem na trilha leve, com as linhas da régua em qualquer parte do plano.
- **R3 · folga e regra 38c** (`quality-phases.ps1`, `plan.ps1`):
  - a ficha ganha a coluna Folga e marca **perto** o arquivo com ≥ 80 % do limite (`quality.headroomPct`; 0 desliga);
  - o plano que toca um arquivo perto traz `- headroom: … — +<n> previstas; se passar: split: → … | debt: DT-<nnn>`.
- **R4 · a saída prevista não é GAP** (`agents/developer.md` item 13, `roles/developer/README.md`, modelo do plano): passou do limite, o dev executa a saída e registra no relatório.
- A R5 (funções acima do limite na ficha) não entra (D2).

**Suíte:** casos novos da R1 (exceção pela assinatura mudada, acima da exceção, função nova, sem a versão de antes, `Get-QmTaskPrior` com commit, sem commit, arquivo novo e alheio), da R3 (ficha com folga, 38c sem linha, `split:` fora da lista, com `split:`, sem `se passar:`, com `debt:`, `headroomPct` 0) e da R2 (plano leve sem saída e com `debt:`).

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.74\.0' -Suites check` · `-Full` → 1610 casos · 0 falharam · FIM exit=0 (C3 incluído).

**Projeto antigo:** nada a fazer. O plano já aprovado não é reconferido; o próximo plano escrito ou emendado responde à 38c e, no leve, à 38a.

## v3.73.3 — 2026-12-13
**Branch:** `fix/v3.73.3` a partir de `develop` (`be74213`, com a v3.73.2) · **Origem:** `melhorias/plano-regua-no-plano-e-divisao.md`, Entrega C (D6 e D7) · **Processo:** não (`PATCH`) · **Regra nova:** não

**O problema:** a tabela de consumo do kanban somava numa coluna só os tokens novos e o cache lido, que custa ~1/20. No sprint 9 do garden, o Arquiteto custou US$ 42,44 e o dev US$ 2,63, com tokens processados parecidos. A tabela não mostrava quem pesa.

**O que entra:**
- **K1 · kanban** (`scripts/checks/kanban.ps1`, `templates/kanban.md`):
  - "Por papel e modelo" passa a ter as colunas Custo, Novos e Cache lido, ordenada pelo custo;
  - "Por tarefa e fase" mostra `custo · tempo`;
  - "Rodada a rodada" mostra custo, novos e cache lido;
  - novos = entrada + cache gravado + saída;
  - a rodada sem preço sai `—` e é contada numa nota, nunca como US$ 0.
- **K2 · `consumption.md` e `/team-usage`** (`consumption.ps1`, `team-view.ps1`, `templates/consumption.md`):
  - a Nota da rodada e a da sessão trazem o cache gravado e o `custo US$`;
  - os Totais ganham as colunas Custo e Cache lido;
  - o `/team-usage` abre com o custo, separa novos × cache lido e ordena Task e papel pelo custo.
  - O US$ é o **preço de API**, rotulado como tal. A cota da assinatura (v3.53.6) continua sendo a medida do que se gasta.
- **K3 · uma tabela de preço só** (`scripts/checks/prices.json`, novo):
  - `prices.ps1` (G16, `consumption.ps1`) e `scripts/metrics/transcript-metrics.js` leem a mesma tabela;
  - entram a faixa acima de 100 mil tokens do Haiku 5.5 e o cache gravado por TTL (5 min / 1 h, pelo `usage.cache_creation`);
  - corrigidos o cache lido do Opus 5.5, que era cobrado em dobro, e o do Sonnet 5.5 no `transcript-metrics`.

**Suíte:** os casos K1, K2 e K3. Ajustados o caso de usd da G16, o da v3.53.6 (o US$ volta ao lado da cota) e as fixtures do rateio por Task, que ganham `usd` e passam a conferir o rateio em US$.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.73\.3' -Suites check` · `-Full` → 1597 casos · 0 falharam · FIM exit=0. Um projeto real: `kanban.ps1` no sprint e `/team-usage`, com o Total de custo e o cache lido separados.

**Projeto antigo:** nada a fazer. Os `usd` já gravados no `usage.jsonl` seguem pelo preço antigo; as rodadas novas usam a tabela nova.

## v3.73.2 — 2026-12-12
**Branch:** `fix/v3.73.2` a partir de `develop` (`cd76e94`, com a v3.73.1) · **Origem:** conferência do `melhorias/plano-api-design.md` item a item depois da v3.73.1 · **Processo:** não (`PATCH`) · **Regra nova:** não

**O que faltava e entra:**
- **A Q32 e a Q33 cobradas pelo QA** (`roles/quality-assurance/templates/verdict.md`, `evidence.md`): o plano dizia que o plugin as conferiria "como já faz com a V22", mas nenhum script confere a V22. Ela é cobrada pela regra 21 do plano e pela seção "Render real" do veredito. A Q32 e a Q33 seguem o mesmo caminho:
  - a seção **Borda HTTP**, obrigatória na Task com passo na borda, traz a linha Q30/Q31 da medida da Task, a saída do teste da Q32 e da Q33, e o Contrato HTTP do plano conferido contra a resposta real;
  - a regra nova do veredito: teste vermelho ou ausente com o comando na V23 é ❌, e a V23 sem o comando é 🔺 GAP.
- **A frente 5 do QA lê a Q30** (`roles/quality-assurance/README.md`): com a entrada `openapi`, a rota documentada × a rota que existe já vem medida, e o QA confere por amostra só o que a medida não cobre (corpo, exemplo, autorização).
- **Dois casos na suíte:** a Q30 e a Q31 na medida da Task (`Get-QmRows` com as linhas dela, como o `verify full` chama) e o débito da Q30 pelo portão (`Add-QmGateDebts`: a operação da coluna Onde vira a exceção; o achado sem operação não vira).

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.73\.[12]' -Suites check` → 87 casos · 0 falharam · `-Full` → 1593 casos · 0 falharam · FIM exit=0.

**Projeto antigo:** nada a fazer.

## v3.73.1 — 2026-12-12
**Branch:** `fix/v3.73.1` a partir de `develop` (`99beaf3`, com a v3.73.0) · **Origem:** plano `melhorias/plano-api-design.md`, etapa 3 (era a v3.72.2; a v3.73.0 entrou antes), revista para o modelo da v3.73.0 · **Processo:** não (`PATCH`) · **Regra nova:** não. A Q30 e a Q31 já estavam no Quadro desde a v3.72.0, na frente 2 do QA; agora têm medida

**O que muda:**
- **O conversor `openapi`** (`scripts/checks/quality-formats/openapi.ps1`): lê a OpenAPI 3.0 ou 3.1 em JSON (de `{out}` ou de um `.json` em `{dir}`) e preenche a parte `http` do `measure.json`: por operação, o verbo, o caminho com o do primeiro `servers`, os status, se a resposta 2xx é lista e os parâmetros de query. O Swagger 2.0 é recusado, e o comando que não grava o documento é falha da medida.
- **As rotas do `05`** (`lib.ps1` `Get-ApiDocRoutes`, `ConvertTo-HttpOpKey`; `quality-lib.ps1` `Find-QmApiDoc`): as linhas `VERBO /caminho` dos blocos ` ```http `, achadas em `quality.apiDoc` ou no `05-*.md` da pasta do `03`. A operação é comparada pela chave normalizada (o parâmetro vira `{}`, sem barra final).
- **Q30 e Q31** (`quality-lib.ps1` `Get-QmHttpCodes`, `Get-QmRows`):
  - a Q30 confere a rota só na OpenAPI, a rota só no `05` e a operação sem status 2xx;
  - a Q31 confere a barra no fim, a falta do `/v<n>/`, mais de dois parâmetros no caminho, o segmento fora de kebab-case ou com extensão, e o GET que devolve lista sem `page`+`pageSize` ou `cursor`+`limit`.
  - Só saem quando o projeto tem borda (rota no `05` ou a entrada `openapi`). Sem a entrada, vale o calendário do "não configurado", e a V23 "não aplicável" passa.
- **A régua por operação** (`New-QmBaseline`): `sources.http` e `http.operations` com os códigos de divergência de cada operação. Só o código novo reprova, e a operação intocada passa. A régua sem `sources.http` torna a divergência um aviso, com a ordem de regravar a régua.
- **A exceção** (`quality.ps1 -Debt`, `quality-debt.ps1` `Add-QmGateDebts`): `-Rule Q30|Q31 -Path 'VERBO /caminho'`, que vale 1 sem `-Value`. O débito do portão acha a operação na coluna Onde ou na resolução, e o caminho de arquivo é recusado.
- **Documentos:**
  - `implementation-principles.md` §7: as linhas 30 e 31 leem a medida e entram na nota "Regra sem medida", adiada da v3.72.0;
  - `quality-measure.md`: a parte `http`, o conversor, a régua por operação, a V23 e a chave da exceção, e também o que a v3.73.0 não registrou, que são o `sources` da régua e a Task julgada pelas próprias linhas (`owned`);
  - perfis .NET, Java, Python e Go: a entrada `openapi` no `measure`.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.73\.1'` (11 casos: não configurado, V23 n/a, as divergências no projeto novo, comando que não grava, régua gravada, divergência antiga que passa, operação nova que reprova, `-Debt` da Q31, a exceção na medida, régua sem `sources.http` e projeto sem borda; o caso dos perfis da v3.69.3 confere a entrada `openapi`). `-Full`: 1591 casos, 4 falhas de ambiente (projeto de teste sem `git init` na rodada); os 4 rodados de novo isolados: 94/0.

**Projeto antigo:** nada a fazer até configurar a entrada `openapi`. Depois dela, a régua gravada antes torna as divergências um aviso até o próximo portão a regravar.

## v3.73.0 — 2026-12-12
**Branch:** `feat/v3.73.0` a partir de `develop` (`e5e9201`, com a v3.72.1) · **Origem:** `plugin-report.md` do sprint 9 do garden (a parada da T-130) e o plano `melhorias/plano-v3.73-bloqueio-e-diff.md` · **Processo:** sim, [`v3.73`](roles/scrum-master/process/process-changelog.md) · **Regra nova:** sim, a causa `repeated` da matriz §1c

**O que muda:**
- **A régua julga só as linhas da Task** (`verify.ps1`, `quality-phases.ps1` `Get-QmTaskLines`, `quality-lib.ps1`): a medida da Task usa o `git blame` dos arquivos de produção do plano. É da Task a linha de commit cujo assunto começa pelo id dela, a linha ainda sem commit (salvo em arquivo alheio) e o arquivo fora do git. A Q6 julga função por função: a função sem linha da Task não reprova, a nova vale pelo limite cheio, a antiga tocada vale pelo teto da régua, e sem teto (baseline sem `maxFnLoc`) vira aviso. O baseline grava `sources`, e a medida da Task grava `owned`. A medida de antes da v3.73 não é reaproveitada.
- **Um registro do bloqueio e uma regra só** (`lib.ps1` `Get-BlockDecision`, `run.ps1 done`): cada `done` que não fecha grava em `handoff/<ID>-bloqueio.json` a assinatura do bloqueio, a árvore e para quem foi. A mesma assinatura que um dono recebeu duas vezes (no 🔺 GAP, na mesma árvore) leva a Task a 🔴 `-Cause repeated`: a fila segue, e o portão a leva ao degrau 1. A mesma na mesma árvore depois do dev ou do operator, ou em três idas seguidas ao dev, vai ao Arquiteto. Saem o `handoff/<ID>-evidencia.json`, o `planSig` e os contadores `fail` e `gap`.
- **O modelo do dev pelo mesmo registro** (`run.ps1 start`): sonnet com duas falhas do código dele desde a última resposta de um dono e desde o último sonnet. A Task em 🔴 é recusada (exit 2), e o executor devolve a linha 🔴.
- **A saída "não é do time"** (`run.ps1`, `impasse.ps1`, `mark.ps1`, `hooks/impasses.json`, `impasse-matrix.md`): o prompt do Arquiteto no GAP e na reprovação repetida diz como marcar 🔴 `-Cause outside` sem emendar o plano. A recusa do `impasse raise` no sprint run diz o mesmo comando. O `mark` apaga o registro quando a Task sai de 🔴.
- **Correção achada pelos testes:** com uma linha só da Task no arquivo, a Q6 quebrava, porque o PowerShell desembrulhava o conjunto num número. A atribuição passou a ser direta.

**Documentos:** o `process-changelog.md` ganha a v3.73 e arquiva a v3.70. O plano ficou em `melhorias/`.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.73\.0|M1'` (a regra em 15 casos, o GAP que sobe a 🔴, a reprovação depois de 2 idas ao Arquiteto, o `start` em 🔴, o `-Reopen`, a Q6 pelas linhas da Task, o `git blame`, o `sources` e a recusa do `raise`).

**Projeto antigo:** a Task parada numa versão anterior é reaberta uma vez pelo `next`. No garden, a T-130 volta, e a Q6 deixa de reprovar `carregar`. A régua sem `sources` é regravada no próximo portão (`quality.ps1 -Baseline`). O `handoff/<ID>-evidencia.json` antigo é ignorado.

## v3.72.1 — 2026-12-11
**Branch:** `fix/v3.72.1` a partir de `develop` (`77a3d5b`, com a v3.72.0) · **Origem:** plano `melhorias/plano-api-design.md`, etapa 2 · **Processo:** não (`PATCH`) · **Regra nova:** não. É o mecanismo, por stack, das regras da v3.72.0

**O que muda:**
- **.NET** (`standards/stacks/dotnet/guide.md` §10): a tabela de versionamento vira o **mecanismo da borda HTTP** no ASP.NET Core, com remissão à API-2: `Asp.Versioning` com sunset, `OutputCache` com `ETag` e `If-Match` → 412, `RateLimiter` com limitador global e políticas nomeadas, CORS por política nomeada, `Microsoft.AspNetCore.OpenApi` gerando o arquivo na build (interface só fora de produção), o log de acesso pelo template da rota e os testes da Q32 (NetArchTest e reflexão) e da Q33 (`WebApplicationFactory`). `quality.md` ganha a §7 (V23 e Q30 a Q33) e as linhas Q32 e Q33 no resumo do que bloqueia o merge.
- **Java, Python e Go** (`quality.md`): a V23 na Ficha e um bloco "Borda HTTP" com o gerador da OpenAPI (springdoc ou SmallRye · FastAPI ou `drf-spectacular` · ogen ou huma), o teste da Q32, o da Q33, o tratador único do Problem Details e o limite geral.
- **React, Angular, Kotlin Android e Ionic:** a V23 "não aplicável — sem borda HTTP própria", e o cliente segue a API-8 ao serializar.
- **Appsec** (`implementation-appsec-web-api.md` §8): limite geral por cliente, chave ou IP além dos endpoints sensíveis, com os cabeçalhos `RateLimit-Policy` e `RateLimit`.

**Fora do plano:** a entrada `openapi` do bloco `measure` não entrou no perfil .NET. Sem o conversor, a medida gravaria "conversor desconhecido" como falha; ela entra nos perfis de back-end junto com o conversor, na v3.72.2. Até lá, Q30 e Q31 continuam na frente 2 do QA.

**Como verificar:** só texto normativo; `run-all-tests.ps1 -Full` e o C3.

**Projeto antigo:** nada a fazer.

## v3.72.0 — 2026-12-11
**Branch:** `feat/v3.72.0` a partir de `develop` (`f74df8d`, com a v3.71.0) · **Origem:** plano `melhorias/plano-api-design.md`, etapa 1, revalidado contra a régua de qualidade em 11/12 (§11, R1 a R10), decisões P1 a P5 · **Processo:** sim, [`v3.72`](roles/scrum-master/process/process-changelog.md) · **Regra nova:** sim, a regra 39 do `plan.ps1` (Contrato HTTP)

**O que muda:**
- **O standard de API** (`standards/implementation-api-design.md`, novo): API-1 a API-12, de rotas e versionamento até log e documentação. O erro é Problem Details (RFC 9457) com `errors` e `traceId`, e a tabela canônica da API-6 decide o status: 400 entrada inválida, 422 regra de negócio, 409 duplicata ou conflito, 412 versão desatualizada. `standards/README.md` indexa o arquivo, e os identificadores passam a `Q1`–`Q33` e `API-<n>`.
- **O nível 1 e o appsec** (`implementation-principles.md`, `implementation-appsec-web-api.md`): caso 5 do teste de arquitetura (a borda não referencia adaptador fora da composição), V23 na Ficha, Q30 a Q33 no Quadro (Q30 e Q31 na frente 2 do QA até a medida da v3.72.2; Q32 e Q33 bloqueiam o merge), `no-store` em resposta autenticada, e a escolha 400/409/422 remete à API-6.
- **O .NET §11** (`standards/stacks/dotnet/guide.md`): §11.1 é o Problem Details do ASP.NET Core (`AddProblemDetails`, um `IExceptionHandler` só, `ValidationProblemDetails`), e §11.2 remete à tabela da API-6. A contradição "409 para regra de negócio" sai.
- **O `05`** (`deliverables/sdd/05-api-model.md`): Convenções (paginação, cursor, dinheiro, OpenAPI), o contrato de erro em Problem Details com o catálogo de `type`, rotas `/v1/` e o campo "Idempotência · cache · concorrência" por área.
- **O plano declara o contrato** (`implementation-plan.md`, `fix-plan.md`, `external-plan.md`, `scripts/checks/plan.ps1`): o "Mapeamento de erro" vira o bloco **Contrato HTTP**. A regra 39 reprova o plano com passo **Anel:** borda sem o bloco, com `API-<n>` inexistente ou com `n/a` sem motivo. A regra 10 aceita `API-<n>` como citação.
- **O Delta e o QA** (`technical-delta.md`, `roles/quality-assurance/skills.md` §10, `verdict.md`): "Compatível?" segue a API-2, a borda HTTP tem duas réguas na frente 2 e o objeto 2 do veredito traz as linhas `API-<n>`.

**Documentos:** o `process-changelog.md` ganha a v3.72 e arquiva a v3.69. O plano registra a nota "Regra sem medida" das linhas 30 e 31 adiada para a etapa 3 (sem a medida, a chave vazia reprovaria o portão), e a regra da M4a do `plano-consumo-medido.md` passa a ser a 40.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.72\.0'` (sete casos da regra 39: sem bloco, com bloco, `API-99`, `n/a` com e sem motivo, sem borda, sprint aprovado antes).

**Projeto antigo:** nada a fazer. A regra 39 é n-a no sprint aprovado antes de 11/12/2026, e o formato de erro já publicado continua por ADR naquela versão (P1).

## v3.71.0 — 2026-12-11
**Branch:** `feat/v3.71.0` a partir de `develop` (`ca4d88a`, com a v3.70.4) · **Origem:** medição dos sprints 7 a 9 do garden (US$ 259,6); plano `melhorias/plano-consumo-medido.md`, Entrega 1 (M1, M2 e M8), decisões D1, D2, D6 e D7 de 11/12 · **Processo:** sim, [`v3.71`](roles/scrum-master/process/process-changelog.md) · **Regra nova:** não. A R27 muda o que conta como falha de papel

**O que muda:**
- **M1 · o dev sobe pela falha dele** (`scripts/checks/run.ps1`): o `done -Result gap` passa a somar em `gap` no `handoff/<ID>.json`, e não em `fail`. A evidência reprovada e o APP no diagnóstico continuam em `fail` e gravam `planSig` (SHA-256 do plano). No `start`, o plano emendado desde a última falha zera a conta, com a linha "plano emendado: o escalonamento recomeça" no `run-log.md`. O sonnet vale para **uma** instância: o `fail` zera depois do disparo (D1). A chave `developer` do `models.json` continua vencendo.
- **M2 · o executor de Task em haiku** (`agents/task-runner.md`, `hooks/common.ps1`, `deliverables/team-project/models.json`): `model: haiku`. A chave `"task-runner"` entra no `models.json`, o `models.ps1` a mostra, a linha de disparo do `run.ps1 next` a leva e a G17 confere. `"task-runner": "sonnet"` desfaz a troca sem versão nova.
- **M8 · medição reproduzível** (`scripts/metrics/transcript-metrics.js`, `scripts/metrics/README.md`): os comandos `reads` (custo de cada leitura enquanto fica no contexto, por papel e por arquivo, com as leituras em partes) e `ops` (custo por operação e papel, o `verify` do dev por modo e resultado, o `plan.ps1` por regra, os subcomandos do `run.ps1` no executor e as negações das guardas), e a opção `--until`.

**Documentos:** `roles/scrum-master/process/sprint-run.md` (passo 3, §Modelo por papel e lista do que é achado), `working-rules.md` R27, `agents/task-runner.md` (escalonamento), `how-to.md` (G17). O `process-changelog.md` arquiva a v3.68.

**Medição de referência** (janela da §2 do plano, reproduzida com `cost`, `reads` e `ops`): os números batem com o plano, menos as reprovações do `plan.ps1`, que são 95 e não 46. O plano foi corrigido.

**Como verificar:** `run-all-tests.ps1 -Only 'v3\.71\.0'` e, no garden, a §6 do plano no sprint seguinte: instâncias do dev em sonnet ≤ 10 %, US$ do executor por instância ≤ 0,03, e GAPs por Task e negações ao executor sem subir.

**Projeto antigo:** nada a fazer. O `handoff/<ID>.json` antigo é lido sem erro, e o `models.json` sem a chave nova segue o agente (haiku).

## v3.70.4 — 2026-12-11
**Branch:** `fix/v3.70.4` a partir de `develop` (`8e331aa`, com a v3.70.3) · **Origem:** relato do garden, sprint 9 (a T-141 parou no portão e o run repetiu a mesma ação até a pausa manual); plano `melhorias/plano-v3.70.4-regua-e-laco.md` · **Processo:** não (`PATCH`) · **Regra nova:** não. São correções da v3.69 (régua) e da v3.70.1 (laço)

**O que aconteceu no garden:** a T-141 reprovou por Q6 e Q27 antigas, em módulos que ela tocou mas em código que não mudou. O sprint 0 já tinha gravado esse débito como exceção, mas o portão não lia a exceção dessas regras. O QA tentou regravar a régua quatro vezes, e a G14 negou as quatro com "fora da lista operacional". O laço (R-B) não subiu ao Arquiteto porque cada medição mudava o retrato do estado.

**Correções:**
- **A régua lê toda exceção** (`quality-lib.ps1` `Get-QmRows`): a Q6, a Q27, a Q1 e a Q28 passam a respeitar a exceção do DT, como a Q25 e a Q26 já faziam, e como `standards/implementation-principles.md` §4.9 manda. A exceção permite o valor gravado e nada acima dele. A linha "ok" diz quantos passaram por exceção. O ciclo da Q27 é comparado pelos módulos em ordem (`ConvertTo-QmCycleKey`).
- **`quality.ps1 -Debt`** aceita a chave da violação no `-Path`: o ciclo `a ↔ b` (ou `a <-> b`), a aresta `origem → destino` e o par `a ⇄ b`. Sem `-Value`, a Q27 e a Q1 valem 1.
- **O laço enxerga a medição repetida** (`lib.ps1` `Get-NextLoopState`): `runs/` (o registro das rodadas, v3.70.2) passa a ser volátil, e o `.md`/`.json` entram no retrato sem data, hora, PID, id do registro e duração (`ConvertTo-NextLoopStableText`). A medição que reprova igual conta como a mesma ação: a 3ª vai ao Arquiteto, a 4ª ao PO. O percentual, a contagem e o resultado continuam mudando o retrato.
- **A G14 diz o caminho da régua** (`hooks/pre-tool.ps1`): o comando ou o script do papel que chama as funções que gravam a régua, carrega a `quality-lib.ps1`/`quality-debt.ps1` ou escreve no `baseline.json` continua negado, mas a recusa cita o portão, o fix e o `quality.ps1 -Debt`, em vez de "fora da lista operacional".

**Documentos:** `roles/scrum-master/process/impasse-matrix.md` §1d (o retrato do laço), `standards/quality-measure.md` §8 (a chave do `-Path` por regra; corrigido `-Debt -Id` para `-Debt`), `hooks/COVERAGE.md` (G14).

**Projeto antigo:** nada a fazer. As exceções que o sprint 0 já gravou passam a valer na próxima medição. O histórico do laço (`next-history.jsonl`) recomeça a contagem pelo retrato novo.

**Fora desta entrega** (recurso novo, espera o fim do congelamento D2): a regravação autorizada da régua (`-Baseline -Refresh`) e a rota própria no `next` para o achado só de legado.

**Evidência:** `run-all-tests.ps1 -Only 'v3\.70\.4'` → 9/0 · `-Full` → 1552 casos, 0 falhas; C3 ok.

---

## v3.70.3 — 2026-12-07
**Branch:** `feat/v3.70.3` a partir de `develop` (`3b083c1`, com a v3.70.2) · **Origem:** plano `melhorias/plano-v3.70.0-portao-por-regras.md`, entrega 4 (tirar os retalhos que as regras cobrem) · **Processo:** v3.70 (addendum v3.70.3) · **Regra nova:** não — só tira o que as regras R-A, R-B e R-C já cobrem

**O que saiu, e o que cobre agora:**
- **Contador do pedido 7** (`gate.ps1`, `gate.env.sent`/`sentAt`): contava o mesmo pedido ao QA sem avanço. Agora quem cobre é o laço geral (R-B, v3.70.1): a 3ª vez da mesma ação com o mesmo estado vai ao Arquiteto.
- **Heurística do dono da trava** (`Test-TargetLockOwnerProcess`, v3.69.7: `progress.json` e filhos do processo): quem cobre é o registro da rodada (R-C, v3.70.2). Ficam a hora de criação, o registro e a linha de comando.
- **Expressão sobre o texto do achado** (`$isQm`, v3.69.7): só a coluna **Fecha com** decide se o achado é de medir (R-C). Sem a coluna, o achado segue o caminho geral de `environment`.
- **Linha "→ stakeholder" no run-log** (`run.ps1` `Add-RunLog`, `lib.ps1` `Update-HeldRunLog`): quando a porta única (R-A) segura o formulário, a linha já gravada é reescrita para "→ Arquiteto (degrau 1 …)". Antes, o registro dizia uma coisa e o next fazia outra.

**O que fica, e por quê** (plano §10):
- os contadores que contam "rodou e falhou de novo": o estado muda a cada rodada, então a R-B não os cobre;
- os prompts que levam conhecimento do domínio (APK, alvo, régua);
- as 36 rotas ao stakeholder continuam, mas todas passam pela porta única, e o C3 confere isso.

**Limite.** A meta do plano (73 contadores, 36 rotas) não foi atingida inteira. Só saíram as duplicatas puras. Outros cortes no next ficam para o campo e para o benchmark NT decidirem.

- **Testes:**
  - o pedido 7 repetido chega ao laço (Arquiteto na 3ª vez);
  - a trava sem registro não é mais do plugin pela heurística;
  - sem **Fecha com**, o texto da régua não decide mais;
  - o run-log reescrito quando a porta segura o formulário, com a outra linha intacta;
  - conferência estática de que os retalhos saíram.

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.70\.3'`. `-Full`: 1543 casos, 1 falha intermitente (v3.66.2 itens C e D, pulso sob máquina carregada), que passa sozinha (7/0); C3 ok. No garden, o achado de ambiente sem **Fecha com** não vai mais ao reparo pelo texto, e o run-log não mostra mais "→ stakeholder" quando o next mandou ao Arquiteto.

---
## v3.70.2 — 2026-12-07
**Branch:** `feat/v3.70.2` a partir de `develop` (`f87bf8a`, com a v3.70.1) · **Origem:** plano `melhorias/plano-v3.70.0-portao-por-regras.md`, entrega 3 (R-C, estado gravado) · **Processo:** v3.70 (addendum v3.70.2) · **Regra nova:** sim — o portão lê o estado gravado em vez de deduzir

**O caso.** No portão do S8 do garden (06/12), o plugin deduziu duas coisas e errou as duas:
- O dono da trava do alvo saiu pela linha de comando do processo. O accept que rodava no shell do agente não citava o `accept.ps1` e foi ao stakeholder como "processo de fora".
- A natureza do achado saiu pelo texto. A régua de qualidade nunca gravada foi ao reparo do aparelho, três vezes.

A v3.69.7 remendou as duas com heurísticas (`progress.json`, filhos do processo, uma expressão regular). A v3.70.2 grava o que antes se deduzia.

- **Registro da rodada** (`lib.ps1` `Save-RunRecord`, `Set-RunRecordState`, `Get-RunRecordState`; `.team-project/runs/<id>.json`):
  - o accept e o target gravam pela trava do alvo (`Enter-TargetLock`), e o `quality.ps1` pela trava dele;
  - o registro guarda o tipo, o dono, o PID, a hora de criação do processo, desde quando e o estado;
  - o `Exit-TargetLock` e a saída do `quality.ps1` marcam "terminou", e o `-Kill` marca "encerrada";
  - o "rodando" com o processo morto é a rodada **interrompida**;
  - ficam os 200 mais novos.
- **Dono da trava** (`Test-TargetLockOwnerProcess`): a trava aponta o registro (`run`). Com o mesmo PID e a mesma hora de criação, ela é do plugin, mesmo no shell do agente. A heurística da v3.69.7 fica só para a trava sem registro, de antes desta versão.
- **Motivo de medir de novo** (`gate.ps1`, `Get-RunInterruptedNote`): "a rodada anterior (accept S8, desde …) foi interrompida sem terminar (registro runs/<id>.json)".
- **Coluna Fecha com** (`validation.md`; `Read-ValidationFindings`; modelo `sprint-validation.md` do QA; o prompt da rodada do QA):
  - em cada achado `environment`, o QA escreve o comando ou a prova que o fecha;
  - `quality.ps1` → o operator mede, sem reparo do alvo;
  - `accept.ps1` ou `target.ps1` → reparo e aceite;
  - outro comando (seed, migração) → o operator roda o que a coluna diz;
  - sem a coluna (formato anterior), a expressão da v3.69.7 sobre o texto segue até a v3.70.3.
- **Testes:**
  - o ciclo do registro e a rodada interrompida;
  - o dono da trava pelo registro, com e sem;
  - `Enter-TargetLock` e `Exit-TargetLock` com o registro;
  - a coluna lida;
  - as três rotas da coluna no portão, a coluna vencendo o texto.

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.70\.2'`. `-Full`: 1540 casos, 0 falhas. Um caso antigo conferia o texto do pedido ao QA, que agora tem a coluna **Fecha com**, e foi ajustado. No garden, o próximo achado de ambiente traz a coluna **Fecha com**, e o portão segue por ela. O accept no shell do agente que parar é encerrado pelo time.

---

## v3.70.1 — 2026-12-07
**Branch:** `feat/v3.70.1` a partir de `develop` (`4afbbc5`, com a v3.70.0) · **Origem:** plano `melhorias/plano-v3.70.0-portao-por-regras.md`, entrega 2 (R-B, o laço geral) · **Processo:** v3.70 (addendum v3.70.1) · **Regra nova:** sim — a regra geral do laço, que substitui os contadores de cada caso na v3.70.3

**O caso.** No garden (S7–S8), 249 de 833 linhas do run-log (30%) eram o `next` mandando a mesma ação sem que nada mudasse. Exemplos: o reparo pedido de novo com o mesmo `result.json`, a medição da régua que não regravava, o dono parado do alvo. Cada caso ganhou um contador próprio (73 linhas), e o caso sem contador não parava.

- **Laço geral** (`lib.ps1` `Test-NextLoop`, chamado pelo `Convert-RunOutLine` na primeira PRÓXIMA AÇÃO do `next`):
  - **chave:** o texto da ação sem horas, PIDs, hashes e durações (`Get-NextLoopKey`). O item continua na chave;
  - **retrato:** o conteúdo dos `.md`/`.json` do `.team-project` e o tamanho e a hora do resto, fora os voláteis (marcadores com ponto, `run-log.md`, `*.jsonl`, `*.log`, `gate.json`), mais o HEAD, o diff e os arquivos novos do projeto (`Get-NextLoopState`);
  - a mesma chave com o mesmo retrato sai no máximo 2 vezes. A 3ª dispara o Arquiteto, a 4ª o PO e a 5ª a porta única (rota `sem-avanco` retida, v3.70.0);
  - histórico em `.team-project/next-history.jsonl` (as últimas 400 linhas).
- **Depois do laço** (`Convert-LoopContextLine`): o disparo que o `next` mandaria de novo vira "contexto do laço — não repita". A ação pendente que a G20 lê passa a ser a do degrau.
- **Fala** (`Get-HeldSayText`, `Say` do `run.ps1`): "Um passo se repetiu sem avançar…", sem formulário nos degraus do time.
- **run-log:** cada subida grava a linha "laço: a mesma ação N vezes sem mudar o estado → <degrau>".
- **Isentas:** espera, reinício da sessão, fim da fila, formulário e o próprio degrau.
- **Testes:**
  - degraus 3ª, 4ª e 5ª;
  - o resultado regravado zera a contagem;
  - o volátil não muda o retrato;
  - espera isenta;
  - chave sem hora, PID e hash.

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.70\.1'`. `-Full`: 1533 casos, 1 falha intermitente (v3.65.5, 63/0 na repetição). Dois casos antigos que chamavam o `next` três vezes no mesmo estado limpam o histórico antes, porque conferem o ramo e não a repetição. No garden, a próxima ação repetida mostra "PRÓXIMA AÇÃO: laço: Arquiteto em instância nova" na 3ª vez, não a mesma ação de novo.

**Medida (plano §5):** linhas de laço no run-log do próximo sprint do garden. Meta: nenhuma ação com mais de 2 repetições.

---

## v3.70.0 — 2026-12-06
**Branch:** `feat/v3.70.0` a partir de `develop` (`7aa67c3`, com a v3.69.7) · **Origem:** plano `melhorias/plano-v3.70.0-portao-por-regras.md` (o portão por regras, não por casos), pedido do stakeholder em 06/12 · **Processo:** v3.70 · **Regra nova:** sim — é a própria regra geral (R-A porta única e R-D desconhecido é do time) que as próximas entregas usam no lugar de ramos

**O caso.** No garden, os sprints 7 e 8 tiveram 55 subidas ao stakeholder. 32 eram de tipos técnicos: ambiente, travamento, sem avanço, vaivém do aparelho, bloqueio sem degraus. A matriz de impasses (v3.66, v3.68.2) dizia quem resolve, mas não havia porta: 36 pontos do `run.ps1` e do `gate.ps1` gravavam a rota direto. Cada correção nova acrescentou outro ponto, como as três perguntas falsas do portão do S8, em 06/12.

- **Porta única** (`lib.ps1` `Set-AskRoute`). Só ela grava a `.ask-route`.
  - O tipo `afterLadder` ou `never` sem `waitsFor` grava em espera do degrau 1 (`ladder`). Exceção: `-Evidence` em tipo que não é só de script, que prova que o degrau passou (o `impasse.ps1 raise` a passa).
  - A rota que a matriz não conhece também grava em espera (R-D).
- **Matriz** (`impasse-matrix.md` §1 e §1d, `hooks/impasses.json`). `environment`, `environment-repeated`, `stalled`, `no-progress` e `target-flapping` passam a `afterLadder`. Continuam diretos, por decisão do stakeholder:
  - configuração (`configuration`, `target-configuration`, `starting-state`);
  - `commands`, `external-action` e `plugin-update`;
  - produto e aprovação.
- **Saída do next** (`Convert-RunOutLine`, `Get-HeldSayText`; `Out` e `Say` do `run.ps1`). Com a rota retida:
  - a PRÓXIMA AÇÃO do formulário vira o disparo do Arquiteto, com o prompt dos instrumentos (`target.ps1 -Repair`, `-Who` ou `-Kill`, `accept -Resume`, operator, `mark.ps1`) e a consulta ao PO;
  - as linhas com "stakeholder" ou "formulário" viram "contexto para o Arquiteto (não pergunte)";
  - a fala diz que o time resolve.

  Os 13 pontos técnicos não mudaram de texto: a regra age neles pela saída.
- **Reparo que falhou** (`Set-AskRouteRepairFailed`): a rota técnica passa ao degrau 1, não ao formulário.
- **`impasse.ps1 ladder`:** a rota técnica só sobe com `-Type external-action`, `configuration` ou `accepted-risk` e o `-Detail` do que só o stakeholder faz.
- **C3** (`release.ps1`):
  - regra **porta**: gravar a `.ask-route` fora do `Set-AskRoute` reprova a entrega; a linha que só anota o uso leva `# porta-única:` (o gancho G24);
  - a conferência por chamada da v3.68.2 vale só para os tipos que não são de script.
- **`run.ps1 start`:** o pré-requisito fora do ar leva ao Arquiteto, não ao stakeholder.
- **Bloqueios do quadro** (`mark.ps1`): a causa técnica grava "Arquiteto (degrau 1) desde …" e o caminho de reabrir (`-Reopen resume` ou `replan`). A R25 do `close.ps1` aceita "degrau 1" como degrau nomeado.
- **Limite conhecido:** a linha do run-log de alguns ramos ainda diz "→ stakeholder (formulário)". É gravada antes da retenção. Sai na v3.70.3, com a remoção dos remendos.
- **Changelog do processo:** a v3.67 foi relocada, íntegra, para o arquivo (R17: três entradas vivas).
- **Testes:** o auxiliar do portão usa o mesmo `Convert-RunOutLine`. Há casos novos para:
  - rota técnica retida;
  - aprovação e configuração diretas;
  - bloqueio com prova;
  - rota desconhecida;
  - reparo que falhou;
  - troca da saída e da fala;
  - `ladder` sem e com `-Type`;
  - regra porta.

  Onze casos antigos que esperavam o formulário direto passam a esperar o degrau 1: ambiente, travamento, app recusado depois do Arquiteto e alvo preso. Também mudam a linha de Bloqueios e a C3 por chamada.

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.70'`. `-Full`: 1529 casos, 1 falha, a paridade do CDP (intermitente: na repetição, 8/0; a rodada `-Full` anterior passou nela). No campo, no próximo ambiente que cair no garden, o `run.ps1 next` imprime "PRÓXIMA AÇÃO: degrau 1 — /arc question" e a fala "Apareceu um problema técnico", não um formulário.

**Medida (plano §5):** subidas ao stakeholder fora da lista, contadas no `team-decisions.jsonl` do próximo sprint do garden. Meta: 0.

---

## v3.69.7 — 2026-12-06
**Branch:** `fix/v3.69.7` a partir de `develop` (`35a047e`, com a v3.69.6) · **Origem:** portão do sprint 8 do garden (06/12, 14:57–15:19), duas perguntas ao stakeholder que eram do time · **Processo:** v3.69 (addendum v3.69.7)

**O caso.** O APK tinha sido regerado às 12:12. O portão mandou o Arquiteto (14:57), e ele rodou o `accept.ps1 -Resume` dentro do shell do agente. O PID da trava era o do shell, cuja linha de comando é só o lançador (`Invoke-Expression`), e a trava não o reconheceu como do plugin. Às 15:02 (4 min de rodada) e às 15:17 (cenários passando) o portão levou ao stakeholder um "teste preso". Encerrado à mão, o aceite não gravou resultado. Às 15:18 o portão leu o `result.json` das 08:15 (APK de 05/12 20:21) como "recusado depois do Arquiteto" e perguntou de novo. A rodada seguinte deu 64 de 64.

- **Dono da trava** (`lib.ps1` `Test-TargetLockOwnerProcess`): além da linha de comando, vale como do plugin o processo com a hora de criação batendo e prova do accept: o `progress.json` da pasta da trava com o PID dele, ou um filho que é script do plugin (`android-cdp.js`, `accept.ps1`, `target.ps1`). Sem a hora de criação, só a linha de comando conta.
- **Alvo preso** (`gate.ps1`): o script do plugin do próprio projeto parado → `PRÓXIMA AÇÃO: encerrar o dono parado do alvo e retomar` (`target.ps1 -Kill` e `run.ps1 next`, o aceite retoma com `-Resume`), sem formulário. Até 2 vezes no portão. O mesmo dono vivo depois do `-Kill`, o 3º parado, o aparelho com outro projeto ou o processo de fora seguem ao stakeholder.
- **App recusado depois do Arquiteto** (`gate.ps1`): o APK do projeto mais novo que a recusa → o operator repete o aceite (uma vez por APK, `staleApp.rerun` no `gate.json`). Ao stakeholder só o APK que não mudou, ou o mesmo APK já mandado medir com o resultado igual.
- **Mensagens** do `-Kill` (`lib.ps1`, `target.ps1`, `detach.ps1`) e `sprint-run.md` §Portão item 2: o `run.ps1 next` diz quando encerrar, não "decisão do stakeholder".
- **Achado de ambiente da medição** (`gate.ps1`; mesmo portão, 16:43–17:10). O S8-F7 era a régua de qualidade nunca gravada (Cause `environment`, dono operator). O portão mandava reparar o alvo e repetir o aceite, três vezes, com o aceite já 64/64. A régua gravada às 16:51 também não tornava velha a medição das 11:58, porque a produção era a mesma. O QA a chamou de prova velha, e o executor parou sem saber o `-Id` da medição. Agora:
  - a régua (`quality/baseline.json`) mais nova que a medição da qualidade a torna velha, e o operator mede de novo (`quality.ps1 -Id S<n>`);
  - o achado `environment` sobre a medição (régua, `quality/`, `growth.md`, Q-nn no achado ou na coluna Onde) vai ao operator para gravar a régua, se falta, e medir. Não passa por reparo do alvo nem por aceite. Voltando depois de 2 medições, vai ao Arquiteto (degrau 1).
  - O leitor dos achados guarda a coluna Onde.
- **Testes:** 6 casos novos (accept dentro do shell → esperar; dono com e sem prova; APK regerado → operator; o mesmo APK de novo → stakeholder; achado da régua → medir; régua mais nova que a medição → medir de novo).

**Como verificar:** `run-all-tests.ps1 -Suites check -Only 'v3\.69\.7|v3\.65\.1[02]|v3\.63\.1'`. No campo, no garden S8:
- um accept rodado pelo agente com `& accept.ps1` faz o `run.ps1 next` esperar (watcher), não perguntar;
- o `run.ps1 next` manda medir a qualidade (`quality.ps1 -Id S8`) e não reparar o alvo.

---

## v3.69.6 — 2026-12-06
**Branch:** `fix/v3.69.6` a partir de `develop` (`a95b7b8`, com a v3.69.5) · **Origem:** ensaio da medida da régua sobre o código do SunScape (benchmark, braço N-forte-r1), sem custo de modelo; pedido do stakeholder (06/12): "pode corrigir o plugin primeiro" · **Processo:** v3.69 (addendum v3.69.6)

**O caso.** Com o bloco `measure` do perfil Kotlin/Android (detekt em SARIF + CPD do PMD), a Q6 saiu "0 função(ões) medidas", e o detekt tinha 4 violações (2 métodos longos e 2 listas de parâmetros). O detekt grava a regra como `detekt.complexity.LongMethod`, e a categoria `complexity` mandava todo achado dela para a complexidade, onde a mensagem não tem número: o achado sumia sem aviso. O número de parâmetros era lido do limite da mensagem ("threshold is set to 4"), não contado: com o limite 4 do KA-Q1, a lista longa nunca reprovava. E o comando do CPD dos perfis (`--report-file`) falha no PMD 7.9 ("Unknown option"), então a duplicação também ficava sem medida.

- **Conversor `sarif`** (`quality-formats/sarif.ps1`): vale o nome da regra, sem a categoria. Os parâmetros são contados na assinatura que o detekt escreve na mensagem, sem contar as vírgulas de genérico, de tipo função ou de texto. Para o resto vale o número medido (`too long (56)`, `(60 > 50)`), não o limite. A condição complexa (`ComplexCondition`) não é complexidade de função e fica fora. O nome entre aspas precisa de letra: o `'11'` do limite não vira nome.
- **Perfis Kotlin/Android, Java e .NET:** o CPD grava o XML por redirecionamento (`--no-fail-on-violation > {out}`), o que funciona em toda versão do PMD 7. Nota no KA-Q2 e em `standards/quality-measure.md` §3.
- **Testes:** 1 caso de conferência novo, com o SARIF do detekt: método longo, parâmetros com genérico, tipo função e texto com vírgula, construtor, complexidade com o limite entre aspas, condição complexa e 4 parâmetros fora.

**Como verificar:** no código do N-forte-r1 do SunScape, com o detekt em SARIF no `quality.measure`, o `quality.ps1 -Id S1 -Measure` mostra na Q6 as 4 violações (`SunScoreBadge (5 parâmetros)`, `DetailScreen (56 linhas)`, `DiscoveryList (5 parâmetros)`, `OriginPicker (55 linhas)`). É o mesmo número do leitor do detekt do avaliador do benchmark.

---

## v3.69.5 — 2026-12-06
**Branch:** `feat/v3.69.5` a partir de `develop` (`9ed6cc2`, com a v3.69.4) · **Origem:** pedido do stakeholder (06/12): "faça a v3.69.5 com a chave dir", depois de ver como aplicar a régua num projeto com o app em `source/` · **Processo:** v3.69 (addendum v3.69.5)

**O caso.** O projeto com o app numa subpasta (`source/`, com o `package.json` lá dentro) precisava de `Set-Location source;` e de `../{out}` em cada comando da medida. A ferramenta que grava caminho relativo à pasta onde rodou (dependency-cruiser, jscpd) tinha as arestas e os clones descartados sem aviso, porque os caminhos não casavam com os da medida.

- **Chave `dir`** em cada entrada de `quality.measure` (`quality-lib.ps1`): o comando roda dentro da pasta, `{out}` e `{dir}` vão absolutos e `{files}` perde o prefixo da pasta. O caminho relativo da saída ganha o prefixo, só quando o arquivo existe na medida. Pasta fora do projeto (`..`, absoluta, inexistente) é falha da medida.
- **Documentos:** `standards/quality-measure.md` §3, o exemplo de `guards.json` e o perfil Angular.
- **Testes:** 1 caso de conferência novo: arestas e clones prefixados, `{files}` sem o prefixo e `dir` fora do projeto recusado.

**Como verificar:** com `{ "tool": "depcruise", "dir": "source", "command": "npx depcruise src -T json -f {out}" }`, `quality.ps1 -Id S1 -Measure` mostra `arestas por depcruise` na Q26 com os arquivos `source/src/…`.

---

## v3.69.4 — 2026-12-06
**Branch:** `fix/v3.69.4` a partir de `develop` (`acee28c`, com a v3.69.3) · **Origem:** garden S8, T-111 (06/12): o sprint parado, com o pedido "por que ainda trava, se a v3.68.0 trata isso" · **Processo:** sem mudança

**O caso.** A T-111 escalou ao stakeholder 4 vezes em 4 minutos sem que nenhuma suíte rodasse. O done lia o `result.json` de 04/12, gravado antes da v3.68.0, quando o teto fixo de 40 min cortou o Karma em 3277 de 3497 testes. Ele tratava esse resultado como falha de ambiente da árvore de agora: contava as quedas, via "a mesma reprovação pela 2ª vez" e mandava o formulário. O next seguinte apagava a rota ("superado: a fila andou") e mandava construir a mesma T-111, e o executor recusava ("já decidido"). Com a regra nova, a T-108 passou a mesma suíte em 35 min.

- **A árvore e a regra antes da falha** (`close.ps1`, R7-verify):
  - resultado de outra árvore → "a árvore mudou, rode de novo", também quando ele falhou. Antes a falha velha vencia;
  - falha só por tempo esgotado, medida com regra que já não vale → "medido com regra que já não vale, rode de novo". Conta como regra antiga o comando gravado sem `limits` (antes da v3.68.0) ou com o prazo menor que o `verify.timeoutMinutes` de hoje (`Get-StaleVerifyFailure`, `lib.ps1`);
  - nos dois casos, o operator roda o verify full, sem dev e sem stakeholder. Falha que não é de tempo, ou de tempo com o prazo de hoje, segue como antes.
- **Quedas zeradas** (`run.ps1 done`): a reprovação por regra que já não vale zera as quedas de ambiente contadas com o resultado velho, com uma linha no run-log.
- **A mesma Task não supera a própria pendência** (`run.ps1 next`): o next não apaga mais uma rota pronta (ambiente, ambiente-repetido, configuração do alvo, estado de partida, vaivém do alvo, GAP de produto) gravada há menos de 24 h para a Task que ele escolheu. Ele manda o formulário e o `mark.ps1 -To blocked`, e sai com 3. Rota de outra Task continua sendo apagada quando a fila anda.
- **"2ª vez igual → stakeholder"** (`run.ps1 done`): passa a mandar também marcar a Task 🔴 (`mark.ps1 -To blocked -Cause environment`) e diz como retomá-la depois da resposta. Antes ela seguia em construção e voltava no next.
- **Testes:** 8 casos de conferência novos:
  - no close: outra árvore, sem `limits`, prazo de 40 × 60, prazo de hoje, tempo junto com lint vermelho;
  - no done: 4 quedas e a assinatura antiga → operator, quedas zeradas, sem formulário;
  - no next: rota da mesma Task × de outra.

## v3.69.3 — 2026-12-06
**Branch:** `feat/v3.69.3` a partir de `develop` (`f8efb79`, com a v3.69.2) · **Origem:** pedido do stakeholder (05/12): "pode começar" · **Processo:** v3.69 (addendum v3.69.3) · **Plano:** [melhorias/plano-v3.69.0-regua-de-qualidade.md](melhorias/plano-v3.69.0-regua-de-qualidade.md) §4.2 e §7 (última de quatro entregas)

**O caso.** A régua de qualidade tinha conversor e perfil pronto só para React e Angular. Um projeto .NET, Java, Kotlin, Python ou Go dependia do `custom` ou ficava sem funções, clones e arestas medidos.

- **Conversores novos** (`scripts/checks/quality-formats/`):
  - `roslyn-metrics` lê o XML do Microsoft.CodeAnalysis.Metrics. Junta todos os `*.Metrics.xml` da pasta e conta os parâmetros fora dos genéricos.
  - `pmd-cpd` lê o XML do CPD, com ou sem a linha final, e tolera aviso antes do XML.
  - `jdeps` lê texto ou DOT, com as classes resolvidas para o arquivo pelo caminho.
- **SARIF:** passa a ler as mensagens do ruff ("too complex", "too many arguments"), do golangci-lint ("too long") e do PMD (NCSS). A linha longa do lint continua fora.
- **Varredura de import do Go** (`quality-lib.ps1`): import simples e em bloco, resolvido pelo `module` do `go.mod`. Sem `go.mod`, resolve pelo sufixo da pasta. A biblioteca padrão fica fora.
- **Arestas com nome com ponto:** a aresta de um conversor com `dotted` resolve pelo mesmo índice de caminhos da varredura.
- **Perfis de stack:**
  - .NET (§6 nova) e Kotlin/Android recebem o bloco `measure`;
  - Java, Python e Go ganham perfis novos, só de qualidade, com ferramenta por regra, `guards.json` de referência e Ficha pré-preenchida (`JV-Q`, `PY-Q`, `GO-Q`).
- **Documentos:** `standards/quality-measure.md` §3 (conversores, varredura nativa por linguagem, perfis prontos), `standards/README.md` (os perfis e os identificadores) e `close.ps1` (cita `JV-Q`, `PY-Q`, `GO-Q`).
- **Testes:** 4 casos de conferência novos:
  - os três conversores num projeto Java;
  - a varredura do Go;
  - as mensagens do SARIF;
  - um caso que lê o bloco `measure` de todo perfil de stack e confere o JSON e o conversor de cada ferramenta.

**Como verificar:** com `guards.json → quality.measure` de um dos perfis (ex.: `standards/stacks/java/quality.md` JV-Q2), `quality.ps1 -Id S1 -Measure` grava o `measure.json` com funções, clones e arestas e mostra a fonte de cada um na Q26, na Q6 e na Q28.

---

## v3.69.2 — 2026-12-05
**Branch:** `feat/v3.69.2` a partir de `develop` (`257f33e`, com a v3.69.1) · **Origem:** pedido do stakeholder (05/12): "vire para develop e faça o pull e pode começar branch seguinte" · **Processo:** v3.69 (addendum v3.69.2) · **Plano:** [melhorias/plano-v3.69.0-regua-de-qualidade.md](melhorias/plano-v3.69.0-regua-de-qualidade.md) §5.1 e §6 (terceira de quatro entregas)

**O caso.** O projeto existente entrava na régua sem saber quanto estava fora dela nem quanto custava adequar. O débito técnico não tinha lugar no Product Backlog, e a exceção da régua só se gravava à mão.

- **Sprint 0, frente `qualidade`** (`foundation.ps1`): na retomada, o `init` cria QUA-medida, QUA-diagnóstico e QUA-adequação, com a régua no `check`. O `next` conduz Arquiteto → sessão → operator → QA → Arquiteto e roda o `-Adequacy` sozinho (de novo quando a medida é mais nova). O `close` pede `-Strategy adequação|reserva|gates`, sem distinguir acento nem caixa. Ele grava a estratégia no quadro e a exceção de cada DT das ações 3–5 no `baseline.json`. O projeto que já passou pelo sprint 0 recebe a frente pelo `/sm sprint0 quality` (`foundation.ps1 quality`, com QUA-módulos primeiro). Ao fechar, a régua passa a reprovar a partir do sprint seguinte.
- **Diagnóstico** (`quality.ps1 -Diagnose`; modelo `quality-diagnosis.md` do QA): seis seções — resumo, gates ausentes, mapa por módulo, pontos críticos (violação × mudanças em 6 meses), o que ferramenta não mede e sem medida. A seção 5 e o veredito são do QA e sobrevivem à regeração; com ❌, o item volta ao Arquiteto.
- **Adequação** (`quality.ps1 -Adequacy`; modelo `quality-adequacy.md` do Arquiteto): os DT em cinco ações (gate, rede de testes, camadas e ciclos, tamanho e complexidade, duplicação), com as dependências. A estimativa de partida vem da tabela `quality.effort`, com faixa de −30 % a +50 % e conversão em horas pela linha **Valor da unidade** do README §2a. A revisão do Arquiteto sobrevive à regeração; acima de 50 % pede motivo.
- **Débito técnico:** seção `## Débito técnico` no Product Backlog (PO). No portão, o achado da régua resolvido como `debt` com o DT vira exceção (`gate.ps1`). Fora dele vale `quality.ps1 -Debt -Id DT-<n> -Rule Q<n> -Path <…>`. O DT pago (arquivo da Q25 ou módulo da Q26 de volta ao limite) sai das exceções na próxima gravação da régua. A Planning reserva `quality.debtReserve` (20 %) e põe no topo o DT com mais de 2 sprints.
- **Achado repetido** (`quality.ps1 -Repeated`; retrospectiva): a mesma causa e a mesma regra em dois sprints viram proposta de verificação automática.
- **Documentos:** `workflow-sprint0.md` (frente de qualidade, estratégia na review, `/sm sprint0 quality`), `workflow-sprint.md` (prepare e Planning), `working-rules.md` R35, `standards/quality-measure.md` §8, os modelos do quadro do sprint 0, do contexto do projeto, do Product Backlog e da retrospectiva, `artifact-ownership.md` e `guards.json` (`quality.effort`, `quality.debtReserve`).
- **Testes:** 20 casos de conferência novos. Cobrem a frente de qualidade ponta a ponta, o diagnóstico regerado, a adequação com ajuste sem motivo, o close com e sem estratégia, a reabertura pelo `quality`, `-Debt`, o débito do portão, o DT pago e `-Repeated`.

**Como verificar:** num projeto retomado, `foundation.ps1 init` cria 13 itens. Depois de medir, `quality.ps1 -Diagnose` grava `sprints/0/quality-diagnosis.md`, e `quality.ps1 -Adequacy` grava `quality-adequacy.md` com os DT e os totais. `foundation.ps1 close -By <quem> -Strategy reserva` grava a estratégia e as exceções.

---

## v3.69.1 — 2026-12-05
**Branch:** `feat/v3.69.1` a partir de `develop` (`fb76e10`, com a v3.69.0) · **Origem:** pedido do stakeholder (05/12): "vire para develop e faça o pull e pode começar branch seguinte" · **Processo:** v3.69 (addendum v3.69.1) · **Plano:** [melhorias/plano-v3.69.0-regua-de-qualidade.md](melhorias/plano-v3.69.0-regua-de-qualidade.md) §5.2–§5.5 e §7 (segunda de quatro entregas)

**O caso.** A v3.69.0 media só no portão, com o código pronto. O Arquiteto planejava sem ver o tamanho dos arquivos, o dev fechava a Task sem a régua e a Correção do fix podia fazer crescer um arquivo que já estava acima do limite.

- **Recorte da ficha** (`quality-phases.ps1`, novo; `run.ps1`, `external-plan.ps1`): a seção **Medidas — régua de qualidade** traz, para cada arquivo, linhas × limite, maior complexidade, módulo, dependências do módulo e débito, mais as saídas da regra 38 e a pasta de cada módulo.
- **Plano** (`plan.ps1`; modelo do plano, regras 8, 10, 36 e 38 nova): a linha `régua` reprova arquivo acima do limite sem `split:`, `split-by: T-<nnn>` (no Depende de) ou `debt: DT-<nnn>` (exceção da régua ou linha do Product Backlog), e `new:` fora da pasta de módulo definitivo. A linha `responsabilidade` reprova `new:` sem `· responsabilidade:` e nome parecido com uma peça do inventário sem o porquê. A linha `passos` reprova passo sem `**Anel:**` ou sem `**Standard aplicável:**`. Sprint com o ③ antes da v3.69.1 e trilha leve: n-a.
- **Inventário** (`inventory.ps1`, novo): `.team-project/architect/inventory.md` com as peças por módulo; `-Name` lista as parecidas.
- **Task** (`verify.ps1`, `close.ps1`): o verify full verde mede os arquivos de produção do plano contra a régua e grava `quality.json` (reaproveitado na mesma árvore, régua e lista). O R7-qualidade não fecha com violação medida no diff; regra sem medida fica para o portão; régua em aviso vira aviso; plano sem produção é n-a.
- **Fix** (`fix.ps1`; `fix-plan.md`, `fix-run.md`): C9 no `-PlanOnly` (arquivo acima do limite pede a linha `- C9 ✔ · …`), item 11 no fechamento (passou da régua → promoção) e a régua que desce para o arquivo que diminuiu; a frente 4 do QA roda a Q29 nos arquivos da F-ID.
- **QA** (`gate.ps1`; README e `sprint-validation.md`): o prompt da rodada 1 leva o `growth.md` (quando existe) e o julgamento da responsabilidade, de §4.8 e de §4.1.
- **Documentos:** `standards/quality-measure.md` §7 (a régua por fase), `breakdown.md` regra 11, `external-plan.md` (`[régua]`, `[responsabilidade]`, `[passos]`), README do dev (R7-qualidade), `artifact-ownership.md` (inventário) e `sprint-run.md`.
- **Testes:** 18 casos de conferência novos: recorte com as medidas; sete do `plan.ps1`; a régua que desce; verify e close com violação, régua gravada, crescimento e plano só de teste; C9 sem e com a linha.

**Como verificar:** num plano com `**Arquivos tocados:**` citando um arquivo de produção acima de 300 linhas, `plan.ps1 -Plan <plano>` imprime `| régua | falhou` até a §2a ter `split:`, `split-by:` ou `debt:`; o `verify.ps1 -Mode full` imprime a linha `qualidade (…)` e o `close.ps1` mostra `R7-qualidade`.

---
## v3.69.0 — 2026-12-05
**Branch:** `feat/v3.69.0` a partir de `develop` (`032e2ef`, com a v3.68.2) · **Origem:** pedido do stakeholder (05/12): "Esses padrões de qualidade e de validação de crescimento da aplicação [...] precisam ser validados independente da técnologia de construção", com as decisões em formulário do mesmo dia · **Processo:** v3.69 · **Plano:** [melhorias/plano-v3.69.0-regua-de-qualidade.md](melhorias/plano-v3.69.0-regua-de-qualidade.md) (primeira de quatro entregas)

**O caso.** Os limites do §4.4 existiam, mas a regra sem ferramenta configurada virava "não configurado" e ficava com o QA. Ninguém media o crescimento de arquivo e de módulo, a dependência entre partes do sistema nem a cópia no diff, e o que se media mudava com a stack.

- **Regras** (`standards/implementation-principles.md` 1.2): §2.4 módulos pelo SDD e a pasta que reflete o módulo; §4.4 com 300 linhas por arquivo, 9 módulos de dependência, 0 ciclos, clone até 30 linhas ou 100 tokens no diff e duplicação que não sobe; §4.8 (responsabilidade, substituição, segregação); §4.9 a régua; linhas 25–29 do §7.
- **Formato comum** (`standards/quality-measure.md`, novo): `measure.json`, o adaptador `guards.json → quality.measure` (`{out}`, `{dir}`), `baseline.json` e o calendário do "não configurado".
- **Medida** (`scripts/checks/quality-lib.ps1` e `quality-formats/`, novos): arquivos, linhas, módulo (`03` §Módulos e §Mapa provisório) e anel (Ficha V1–V4); conversores ESLint, dependency-cruiser, jscpd, SARIF e `custom`; sem ferramenta de arestas, a varredura de import (JS/TS, Kotlin/Java, C#, Python ou `quality.imports.pattern`).
- **`quality.ps1`**: toda chamada mede e grava `measure.json` e `growth.md`; Q1 (arestas × anéis), Q6, Q8 e Q25–Q29 saem da medida, comparadas com a régua. Novo: `-Measure`, `-Baseline`, `-Baseline -Init`, `-EnforceFrom`. "Não configurado" das regras 1, 6, 8 e 25–28 reprova no projeto novo e, no existente, depois da régua e de um sprint de aviso; "não aplicável" com o substituto na Ficha passa.
- **Portão** (`gate.ps1`): o portão aprovado vira a nova régua; o `growth.md` vai para a prova da rodada (`Copy-Proof`).
- **Modelos**: seção Módulos e Mapa provisório no `deliverables/sdd/03-architecture.md`; bloco `measure` nos perfis React e Angular; chaves `measure`, `imports`, `limits` e `architectureDoc` no `guards.json`.
- **Testes:** 15 casos de conferência novos (medida sem régua, projeto novo, `-Baseline -Init`, sprint de aviso, régua em vigor, exceção com DT, `-Files`, os quatro conversores, conversor desconhecido, régua pelo portão).

**Como verificar:** `powershell -NoProfile -File scripts/checks/quality.ps1 -Id S1` num projeto com `src/` grava `.team-project/quality/<n>/S1/measure.json` e `growth.md` e imprime as linhas Q25–Q29 e a linha `régua:`.

---
## v3.68.2 — 2026-12-05
**Branch:** `fix/v3.68.2` a partir de `develop` (`d9570e0`, com a v3.68.1) · **Origem:** pedido do stakeholder (05/12), sobre as duas perguntas do garden S8 depois da v3.68.1 ("revisão final: autorizar fechar o app / aceitar o testado / consertar o computador de testes" e "T-104,T-108,T-111,T-113,T-114,T-122 bloqueio"): "Esse tipo de falha não é tratada o impasse para saber para onde deveria ser encaminhado?", depois "precisa identificar outros furos que podem não passar no impasse" e "implemente e destrave o garden" · **Processo:** addendum v3.68.2 · **Plano:** [melhorias/plano-v3.68.2-impasse-pela-causa.md](melhorias/plano-v3.68.2-impasse-pela-causa.md)

**O caso.** No portão do S8, seis Tasks em 🔴 chegaram ao stakeholder como uma pergunta só, de ambiente. As causas eram outras: teto de tempo (do Arquiteto), passo de toque do executor e falha do plugin já corrigida na v3.68.1. O portão escolhia a rota por palavra do motivo, a causa ficava só no texto, e a rota ia ao formulário antes do reparo, do degrau 1 ou do PO. A G24 só conferia a primeira pergunta, e uma pendência já vencida saiu junto.

- **A causa vira campo** (`mark.ps1 -To blocked -Reason … -Cause <causa>`, matriz §1c, `blockCauses` do `hooks/impasses.json`): environment · ceiling · executor · plugin · design · requirement · outside · starting-state · target-configuration. Cada causa tem tipo, dono e alcance. Sem `-Cause` (e sem etiqueta do script), o `mark` recusa e nada é gravado. A coluna Degrau grava `causa X · vY` e o Quem destrava vem da causa. Task já em 🔴 com `-Reason` novo ganha só a linha da nova causa.
- **O portão vai pela causa** (`gate.ps1`): causa do time, ou linha sem causa, vai ao dono (triagem do Arquiteto), sem formulário. Levada 2 vezes e ainda em 🔴, vai ao degrau 1 (PO + Arquiteto). Só a causa do stakeholder (ambiente que o reparo não resolveu, estado de partida, configuração do alvo) abre a rota pronta, com a evidência.
- **Rota em espera** (`.ask-route` com `ready: false` e `waitsFor` repair · ladder · po; matriz §1d): o reparo que falha (`target.ps1 -Repair`) libera a de ambiente; o `impasse.ps1 ladder -Summary` libera a do degrau 1 ou do PO. Causa do time só sobe com `-Type accepted-risk -Detail` (ou scope, schedule). A G24 recusa o formulário da rota em espera e a pergunta que traz o prefixo de outra rota.
- **Trilha honesta** (`Close-ImpasseRoutes`): a rota apagada fecha como "respondido" só com a pendência resolvida; senão "superado: <por quê>". A tabela de decisões conta os superados.
- **Pendência vencida** (`Resolve-StalePendings`, no `run.ps1 next`): a pendência gravada pela rota fecha quando todas as Tasks dela saem de 🔴.
- **Retomada depois da atualização** (`run.ps1 next`): a Task parada numa versão anterior do plugin volta uma vez a 🟨, com linha no run-log e a notícia ao stakeholder.
- **C3** (`release.ps1`): a §1c bate com `blockCauses`; `Set-AskRoute` de rota afterLadder sem `-WaitsFor` ou `-Evidence` reprova.
- **Corrigido de passagem:** `Get-BlockLines` e `Get-BuildStarts` liam a tabela de uma linha só como células (o `@()` em volta do `Get-Tables`).
- **Garden destravado:** T-104, T-108, T-111, T-113, T-114 e T-122 reabertas com `-Reopen resume`, pendências 234 e 237 resolvidas como superadas e a `.ask-route` apagada; o `run.ps1 next` segue em "construir T-122".
- **Testes:** novos casos de conferência (mark sem causa, causa ceiling, nova causa, Get-BlockInfo, retomada uma vez, pendência vencida, rota em espera → ready, portão pela causa, ladder com e sem tipo) e 3 de guarda (G24).

## v3.68.1 — 2026-12-05
**Branch:** `fix/v3.68.1` a partir de `develop` (`dd3152f`, com a v3.68.0) · **Origem:** pedido do stakeholder (05/12): "pode corrigir na v3.68.1 com os pontos 2 e 4", sobre o relato do S8 do garden · **Processo:** addendum v3.68.1

**O caso.** Na T-115 do garden, a nota K-55 do Arquiteto mandava o agente rodar `adb shell am force-stop`. O classificador de permissões do Claude Code negou o comando, e a Task parou como "ambiente": o run mandou reparar o alvo e abrir outro dev, e nenhum dos dois muda uma permissão. Depois, a pergunta ao stakeholder (pendência 234) foi recusada 4 vezes pela guarda (prefixo R34, exemplo, jargão) e o formulário não saiu.

- **Fechar e reabrir o app pelo plugin** (`target.ps1 -Target android -StopApp | -RestartApp`): fecha o app (`am force-stop`) ou o fecha e abre do zero, como o `accept` antes de cada cenário. Usa a trava do alvo, confere o alvo antes e acha o pacote em `targets.android.package` ou no APK construído. Os dados ficam.
- **G14:** a recusa do `adb` direto indica os dois verbos no lugar do `am force-stop`.
- **Permissão negada vai ao Arquiteto** (`run.ps1 done -Result env`): sem causa do verify nem queda do accept, a negação lida na seção mais recente do relatório do dev ("negado pelo classificador", "permission … denied", `Get-PermissionDeniedPattern`) manda o `/arc question` trocar o passo pelo verbo do plugin e corrigir a nota de conhecimento. Não há reparo, não conta queda e não sai formulário. O "Permission denied" do sistema (adb sem root) segue a queda comum.
- **Pergunta ao stakeholder já no formato** (`Add-AskRoutePlain`, `Get-AskFormLine`, `lib.ps1`; `Add-RoutePending`, `impasse-lib.ps1`): em projeto com Identificador remoto, a fala ao stakeholder do run grava a pendência na §7, uma vez por prefixo aberto (`[<ID> · <trilha> · <Task> <rota>]`). O prefixo e o número vão para a `.ask-route`, e a linha do formulário diz o prefixo, o "Exemplo:", as opções descritas com "Pedir mais contexto" por último e sem jargão. A rota `ambiente` não grava, porque o formulário só sai se o reparo falhar. A rota de ambiente repetido passou a imprimir a mesma linha. O `impasse.ps1 raise` segue gravando a sua pendência.
- **G3:** a pergunta sem prefixo, com a rota que já gravou a pendência, recebe o prefixo pronto na recusa.
- **Documentos:** `how-to.md` (verbos do app, permissão negada, G3), roteiro do dev, `impasse-matrix.md` (linha `technical` da permissão negada), `hooks/COVERAGE.md`.
- **Testes:** 7 novos (G14 com `am force-stop`, G3 com o prefixo da rota, `done` com a negação ao Arquiteto, "Permission denied" do sistema e a negação em seção antiga na queda comum, pendência gravada uma vez com a linha do formulário e a rota `ambiente` sem pendência, `-StopApp` fora do android).
- **Fora desta entrega:** não travar a revisão final por Task bloqueada por ambiente. Muda o processo e espera a decisão do stakeholder.
## v3.68.0 — 2026-12-05
**Branch:** `feat/v3.68.0` a partir de `develop` (`fd486b0`) · **Origem:** pedido do stakeholder (04/12): "verifique no projeto garden sprint 8 as tasks t-108 e T-122 que ambos falharam por problema de ambiente no docker, veja se não é um problema que o plugin poderia tratar"; depois, "não seria possível ter uma indicação do que foi o comando iniciado e sobre a sua função determinar se realmente precisa encerrá-lo além de medi-lo e tratá-lo devidamente como o comando precisa?" e "pode implementar como v3.68.0" · **Processo:** v3.68 (o comando tratado pelo que ele faz)

**O caso.** No S8 do garden, T-108, T-111 e T-122 pararam como "problema no ambiente de teste (emulador ou Docker)". O garden não usa Docker, e a T-108 nem usa emulador. A suíte do Karma andava sem falha (3363 de 3497; 2978 de 3388) quando o teto fixo de 40 min a derrubou, com a mensagem de processo travado. O run mandou reparar o alvo, abriu um dev novo para a mesma suíte e o mesmo teto, e subiu ao stakeholder na 2ª queda. As suítes verdes do sprint já levavam 93–99% do teto desde 02/12.

- **Perfil do comando** (`Get-CommandProfile`, `lib.ps1`): contado (`suite*`, `focused`, `accept-*`), finito (o resto), residente (`watch`). `guards.json → verify.profiles.<chave>` troca `kind`, `pattern`, `stallMinutes`, `silenceMinutes`, `hardCapMinutes`.
- **Prazo que anda com o comando** (`Invoke-ProjectCommand`): o `timeoutMinutes` é a partida. Contado: depois de 5% do total, ou de 2 min de contagem, o prazo é a projeção pelo ritmo. Finito: no prazo, com bytes novos no log, ganha mais uma janela. Calado no prazo: o mesmo "não devolveu o controle". Teto duro (3× o esperado ou 2× a partida): chegar nele andando é `TEMPO MÁXIMO:`, com a contagem, o ritmo e quanto faltava. O pulso grava `limitMin` atualizado, `projectedMin`, `ratePerMin`, `startMin` e `hardMin`.
- **Histórico do projeto:** `.team-project/verify/command-history.jsonl`, semeado pelos `result.json` existentes. Com 3 verdes, a partida sobe ao p90 × 1,5. Ritmo 2× o histórico no comando calado vira causa `slow`.
- **`verify`:** `cap` repete uma vez com o teto dobrado. Passou: vale, com aviso. De novo: exit 4 com `cause: ceiling`. Cada comando grava `cause` e `limits` no `result.json`. O verde que estendeu o prazo avisa. O aviso dos 80% traz a tendência e não diz mais que passar do teto é falha de ambiente.
- **`run.ps1 done -Result env`:** `ceiling` vai ao `/arc question` (prazo ou tamanho da suíte), sem reparo, sem dev novo e sem contar queda. Outra causa do verify segue como queda, sem `target.ps1 -Repair` e com a causa no texto.
- **`accept.ps1`:** o executor que chega ao teto duro andando diz isso; o prazo citado é o final.
- **Quadro e `/team-status`** (`plain.ps1`): a frase pela causa (tempo máximo, máquina, emulador, Docker só com Docker). "emulador ou Docker" saiu.
- **Testes:** 7 novos (suíte e build que andam além da partida, teto duro duas vezes com `ceiling`, rota do Arquiteto sem reparo, causa `silence` sem reparo, histórico semeado com partida pelo p90, frases do quadro).
- **Fora desta entrega:** a CPU da árvore como sinal de vida e o encerramento por silêncio antes do prazo (um `ng build` calado por 2 min seria encerrado); a tendência da suíte como dívida no fechamento do sprint.
## v3.67.12 — 2026-12-03
**Branch:** `fix/v3.67.12` a partir de `develop` (`d653310`) · **Origem:** pedido do stakeholder (03/12): "Pq o garden S8 iniciou sem a criação da branch de trabalho e construindo sobre develop? Analise o q travou"; depois, "não seria melhor um caminho único melhor organizado e otimizado?" e "pode começar" · **Processo:** addendum v3.67.12 (o run por um caminho só)

**O caso.** O S8 do garden rodou inteiro na `develop` (25 commits locais), sem a branch `feat/sprint-8` e sem as guardas do run (G14, G19, G20 e G22; todo G15 do sprint marcado "sem run ativo"). A branch nasce no `run.ps1 next`, mas só com o `.team-project/.active-run`, que era gravado pela sessão por uma frase do `sprint-run.md`. A v3.66.2 passou a abrir o run pelo cartão `sprint-run-session.md`, que não falava do marcador, e o roteiro deixou de ser lido na abertura. Depois da pausa de 25/11, nenhuma sessão regravou o marcador: o fim do S7 rodou sem ele (a branch já existia) e o S8 inteiro também. No mesmo sprint, a T-104 parou no SC-314 com "toque … cairia em div.toast-message (coberto)": o `ion-button type="submit"` do Ionic 8 dispara, dentro do próprio clique, um clique num botão oculto do formulário; o executor de teste guardava só o último clique, julgava o toque perdido e tocava de novo, já sob o aviso da validação.

- **O marcador e a branch são do `next`** (`run.ps1`): com o sprint aberto (sem `retrospective.md`), o `next` grava o `.active-run` se ele falta, com uma linha no `run-log.md`, e logo abre a `feat/sprint-<n>`. No fim da fila (parada (a)) ele o apaga; com a fila terminada, não o regrava.
- **Pré-condição 1 conferida antes de construir:** sem a aprovação do pacote no `sprint-backlog.md` (`Aprovado em`, `stories/ congelado em` ou a linha `Decisão do stakeholder` com "Aprovar" e a data), o `next` sai com exit 2 (parada (c)) e apaga o marcador. Antes, só o `close.ps1` via a ordem, com a Task já construída (`Get-PackageApproval`, `lib.ps1`).
- **Um caminho só para a sessão:** o `sprint-run-session.md` sai. O `next` imprime as REGRAS DO LAÇO na primeira chamada de cada sessão (`scripts/checks/run-loop.txt`, pela sessão do `.run-session`, guardada em `.loop-shown`). O `/sm sprint run` só manda rodar o `next`.
- **Citação do roteiro por linhas:** as citações do `sprint-run.md` que a sessão recebe (`run.ps1`, G20, G19, G24) saem com o caminho e o intervalo da seção (`Get-RunbookRef`, `hooks/common.ps1`), calculados na hora pelo título.
- **Fix run:** o `git-flow.ps1 begin -Track fix` grava o `.active-run` do bloco e o `finish` o apaga. A sessão não grava nem apaga o marcador em nenhuma trilha.
- **Toque duplo no executor de teste** (`targets/dom-probe.js`): o `arm` guarda todos os cliques do toque, e o toque conta quando algum deles passou pelo elemento. Caso PAR-27 na paridade, com um botão de envio que repassa o clique a um botão oculto do formulário e abre um aviso por cima.
- **Documentos:** `sprint-run.md` (abertura, Run ativo, paradas, Q-S<n>), `fix-run.md`, `commands/sm.md`, `sm-modes.md`, `how-to.md`; G20 e SessionStart sem "apague o .active-run".
- **Fora desta entrega:** guarda de `Read` do roteiro sem `limit`. Ela pediria um hook em todo `Read` de todo papel (um PowerShell por leitura); a regra 1 do laço e a citação por linhas bastam. O `target.ps1 -Repair` no início do run também fica de fora: o accept repara sozinho.
## v3.67.11 — 2026-12-02
**Branch:** `fix/v3.67.11` a partir de `develop` (`1fdfb83`) · **Origem:** pedido do stakeholder (02/12), ao analisar o consumo do S8 do garden: "Mas explique melhor o que eram as fichas e por qual motivo sumiram no S8?"; depois, "sim crie a próxima fix a partir de develop" · **Processo:** addendum v3.67.11 (a Task sem ficha ganha a ficha antes do plano)

**O caso.** No S8 do garden, o Arquiteto no Opus custou US$ 61,77 dos US$ 86,48 dos agentes, e US$ 52,70 foram as quatro rodadas de plano em lote. A quebra da Planning (`breakdown/S8.md`) veio sem nenhuma `### Ficha`. O pedido que a sessão escreveu ao Arquiteto não citou o modelo `breakdown.md`, e os itens sem História diziam "fichas de S7 mantidas (`breakdown/S7.md:178-292`)", referência que o `Get-Ficha` não segue. Sem ficha, o `run.ps1 next` caiu calado no plano por História: os 12 itens numa instância (126 chamadas, contexto até 463 mil, US$ 19,56) e a H-AA noutra (US$ 18,76). No S7, com ficha, cada plano custou ~US$ 1,3. A instância longa foi também a que o `/clear` interrompeu, de onde veio o segundo Arquiteto (US$ 11,88, já corrigido na v3.67.6).

- **Fichas antes dos planos** (`run.ps1 next`): a Task sem ficha no `breakdown/S<n>.md` não vai mais direto ao plano por História. O next pede ao Arquiteto, numa instância curta e sem plano, as fichas que faltam, no modelo `breakdown.md`, com a faixa do código de hoje. O next seguinte segue pela ficha, um Arquiteto por Task.
- **Ficha de outro sprint se copia:** o pedido diz que ficha ou plano de sprint anterior se copia para a seção do sprint, com caminhos e faixas conferidos; referência a outro arquivo não vale.
- **Saída se o Arquiteto voltar sem as fichas:** o mesmo pedido pela 2ª vez (`handoff/prep-ficha-<grupo>.json`) segue o plano por História, como antes, com a linha "preparo sem ficha" no `run-log.md`.
- **Documentos:** `workflow-sprint.md` (Planning, passo 4: o pedido ao Arquiteto cita o modelo; ficha copiada, nunca por referência), `sprint-run.md`, `roles/architect/README.md`, `templates/breakdown.md`, `templates/implementation-plan.md` (regra 25).
- **Fora desta entrega:** nenhuma conferência na própria Planning. O next pega a falta no primeiro preparo, antes de qualquer plano, e a instância curta custa menos do que a quebra pela segunda vez.

## v3.67.10 — 2026-12-02
**Branch:** `fix/v3.67.10` a partir de `develop` (`dc23d2a`) · **Origem:** pedido do stakeholder (02/12): "Pq um erro operacional do time subiu pra mim? Não haveria como o Arquiteto resolver?", "O emulador estava aberto e na tela inicial, pq foi diagnosticado como ambiente?"; depois, "Sim" à correção · **Processo:** addendum v3.67.10 (a falha do script do projeto vai ao Arquiteto)

**O caso.** No S8 do garden, a T-119 chegou ao stakeholder com "o ambiente de teste no celular não ficou estável: deixar bloqueado?". O emulador estava na tela inicial. A massa `lote-saldo` falhava com `adb forward tcp:9222 … cannot bind (10048)`. O `capturar.mjs` do projeto fixa a porta 9222, que é a do Chrome headless do Karma, e um Chrome do Karma órfão (aberto às 19:48 de 01/12, com o processo pai já morto) segurava a porta. Toda falha de massa era "falha de ambiente" (`Invoke-TargetSeed`). Por isso o reparo reiniciou um emulador sadio, o operator, que só podia dizer AMBIENTE ou PROVA, disse AMBIENTE citando o emulador que morreu durante esse reparo, e a rota do vaivém (`target-flapping`) foi direto ao stakeholder, sem olhar a causa.

- **FERRAMENTA DO PROJETO** (`lib.ps1` `Get-SeedToolingFailure` e `Get-AcceptTooling`; `accept.ps1` `Write-AcceptTooling`): a massa (o `seed` do cenário ou o `baseline`) que sai com código diferente de 4 e o alvo respondendo ao pré-voo grava `tooling` no `result.json`, com exit 4. Exit 4 (o script dizendo "ambiente"), prazo estourado e alvo fora continuam ambiente.
- **A FERRAMENTA vai ao Arquiteto** (`run.ps1 done -Result env`, `Write-ToolingRoute`): `/arc question` decide a correção do script no plano (porta livre, arquivo que falta, erro do script) e depois vem o dev novo. Não há reparo do alvo, a queda não conta e não há rota ao stakeholder.
- **O diagnóstico das quedas repetidas ganha o veredito FERRAMENTA**, que também vai ao Arquiteto. O pedido diz que o emulador morto durante o reparo não prova AMBIENTE.
- **O vaivém olha a última parada** (`run.ps1 next`): com a massa falhando (campo `tooling`, ou o texto de um `result.json` anterior) e o alvo de pé, a Task sai de 🔴 por `mark.ps1 -Reopen replan`, com a decisão do roteiro, e o Arquiteto emenda o plano antes do dev. O replan aberto pelo roteiro não é mais atribuído ao stakeholder (`mark.ps1`, `run.ps1`).
- **Navegador de teste órfão** (`lib.ps1` `Stop-OrphanTestBrowsers`; `verify.ps1` e `accept.ps1`, no início): o Chrome, o Edge ou o Firefox com perfil temporário de executor de testes (`karma-*`, `puppeteer_dev_*profile-*`, `playwright_*profile-*`) e o processo pai morto é encerrado com a árvore, e a saída diz qual foi. É uma exceção declarada à regra "processo que o run não iniciou não é tocado".
- **Correção:** o `mark.ps1 -Reopen replan` ignorava o `-By`. O `$PSBoundParameters` era lido dentro do bloco do `Invoke-WithFileLock`, onde vem vazio.
- **Documentos:** `how-to.md` (§Massa de dados: exit 4, FERRAMENTA, ponte com `adb forward tcp:0`, órfãos), `standards/scenario-language.md`, matriz de impasses §1 e §6, `deliverables/team-project/guards.json`. No `process-changelog.md`, os addenda v3.67.1 e v3.67.2 foram relocados, íntegros, para o arquivo (R17).
- **Fora desta entrega:** a correção do `capturar.mjs` é do garden (prompt ao Arquiteto de lá). Não há aviso de porta fixa no `guards.json`: a porta mora no script, não na declaração da massa.

## v3.67.9 — 2026-12-01
**Branch:** `fix/v3.67.9` a partir de `develop` (`e5474c8`) · **Origem:** pedido do stakeholder (01/12): "o que está acontecendo, estamos travados de novo?" e "mas pq tantas sondas foram usadas para acompanhar?"; depois, "sim, junta as quatro na v3.67.9" · **Processo:** addendum v3.67.9 (a espera depois da suspensão)

**O caso.** No S8 do garden (T-120), o `verify full` abriu às 16:57 e a máquina dormiu das 17:05 às 17:43. A sonda mostrou "há 48 min" e "testes: 864 de 3353 (último avanço há 4 min)". A sessão concluiu que o teto de 40 min já devia ter encerrado a rodada, mas o teto conta só o tempo acordado (uns 10 min). Às 17:49 o Karma caiu (tinha perdido o Chrome durante a suspensão), e o verify repetiu a rodada com o motivo "o navegador da suíte caiu no meio", sem citar a suspensão. Antes disso, o watcher `af2216` rodou 105 min (15:11–16:56) e só parou no limite de 12 chamadas: as 12 foram a segundo plano aos 180 s, apesar do `timeout: 570000`. Cada ida encerrava o turno dele, a SubagentStop o tirava do registro, e a volta o re-registrava como "retomado" com `desde` = agora. A idade zerava e o teto de 60 min nunca chegava. A sessão passou a conferir à mão, a ~115 mil tokens de contexto por consulta.

- **A sonda mostra o tempo acordado contra o teto** (`lib.ps1`): o pulso (`heartbeat.json`) grava `awakeMin`, `limitMin` e `progressAwake`. A sonda acrescenta "tempo acordado 10 de 40 min do teto do comando" e, com a contagem parada, "sem avanço, o verify encerra a rodada em ~6 min acordado". O "há N min" segue sendo relógio. Pulso antigo, sem os campos, aparece como antes.
- **A 2ª rodada cita a suspensão** (`verify.ps1`): a queda do navegador e a contagem parada numa rodada com suspensão medida levam ", depois da máquina suspensa 17:05–17:43" ao motivo, à linha do console e ao aviso da rodada repetida. A régua de 2 quedas ou paradas (mesmo ponto = teste, pontos diferentes = ambiente) não mudou.
- **O teto do watcher chega** (`hooks/common.ps1`, `Update-ActiveAgent`): o agente retomado volta ao registro com o `desde` do início da 1ª rodada dele (`usage.jsonl` → `start`), não o de agora. A idade sem sinal segue pelo `at`.
- **A chamada do watcher cabe nos 180 s** (`run.ps1`, `agents/watcher.md`, `sprint-run.md`): `wait -For 150` com `timeout: 175000` (eram 540 s e 570000), e o limite de segurança passa de 12 para 30 chamadas, com o teto de 60 min chegando perto da 24ª. O corte aos 180 s foi medido em watcher, executor e operator desde 28/11; o developer, com chamadas de 480 s e `timeout: 600000`, não foi cortado. O mecanismo não está documentado, então a chamada do watcher fica abaixo dele.
- **Teste:** `TEAM_TEST_SUSPENSION_ONCE=<chave>` (só nos testes) põe um trecho medido de suspensão na 1ª rodada do comando.

## v3.67.8 — 2026-12-01
**Branch:** `fix/v3.67.8` a partir de `develop` (`8b78923`) · **Origem:** pedido do stakeholder (01/12): "Por qual motivo o sistema para para testar uma versão que está desatualizada no emulador?"; depois, "sim, implemente a v3.67.8" · **Processo:** addendum v3.67.8 (APK velho na prova da Task)

**O caso.** No S8 do garden, o `accept -Task T-119` recusou o APK de `source/dist/` (de 28/11), porque o `lote-sementeira.service.ts` mudou depois dele. A recusa estava certa, mas ninguém mandou gerar o APK: o cartão do dev pedia o `accept` sem o build antes, e o `verify full` só avisava "não regerou o APK". No `done`, a linha do R7-aceite traz "Não é falha de ambiente", e o `Get-EvidenceNature` casava `-match 'ambiente'` com a negação. A recusa ia à rota de ambiente (reparo e o mesmo accept) e, igual pela 2ª vez (D4), ao stakeholder, num formulário. A rota de reconstruir só existia no portão (v3.65.10/v3.65.12).

- **A recusa por APK velho tem natureza própria** (`run.ps1`, `Get-EvidenceNature`): `reconstruir`, conferida antes de `ambiente`.
- **1ª recusa: o operator gera o APK e repete o accept** (`run.ps1 done`), sem dev, sem rota de ambiente e sem stakeholder, a mesma régua do portão: o `accept` roda mesmo com o hash igual, e ele mesmo recusa o APK velho.
- **A mesma recusa de novo, na mesma árvore: o Arquiteto** (`/arc question`), não o stakeholder. Ele confere se a recusa procede (alarme falso → `apk-attest.json` e item no `note.md`) ou acha a causa no caminho da fonte ao APK, e declara o comando do build se faltar.
- **O comando que gera o APK** (`guards.json` → `targets.android.build`, opcional; `lib.ps1`, `Get-ApkBuildHint`): o cartão e a ordem de início do dev mandam gerar o APK antes do `accept` quando há alvo android. O operator da Task e o do portão usam o comando declarado; sem a chave, o que o `CLAUDE.md` ou o `README` do projeto declaram, sem inventar. A mensagem de recusa do `accept` cita o comando.
- **Não mudou:** o aviso do `verify full` sobre o APK não regerado segue como `atenção:`. Reprovar o verify pararia também a Task sem cenário no alvo, que não precisa do APK.
- **Documentos:** `deliverables/team-project/guards.json` (`targets.android.build`), `how-to.md`.

## v3.67.7 — 2026-11-30
**Branch:** `fix/v3.67.7` a partir de `develop` (`93ea398`) · **Origem:** pedido do stakeholder (30/11): "vamos trabalhar no item 'Decidir o C3 R17'" e no defeito da T-117b do garden; depois, "faz a v3.67.7 com a contagem de progresso" · **Processo:** addendum v3.67.7 (suíte que para de contar); título do bloco v3.67 com o QA (R17)

**O caso.** No S8 do garden, a T-117b ficou mais de uma hora em "esperar". A suíte do Karma parava sempre em "Executed 3 of 3296", logo depois de um erro do `ion-datetime-button`. Ficava assim até o teto do projeto (`timeoutMinutes` 40, `exit=124`) e voltava como queda de ambiente: dev novo, mesma suíte, mesmo ponto. Foram três rodadas no dia: 18:16, 19:28 e 19:29. A sonda dizia "vivo" o tempo todo, porque o Chrome sem tela gasta CPU e abre processos filhos, e a regra de travamento só olhava CPU, processo filho e arquivo novo.

- **A contagem de testes prova o avanço** (`lib.ps1`, `Get-ProgressConfig`, `Get-LogProgress`, `Invoke-ProjectCommand`): a cada volta do pulso (30 s), quando o log cresce, o comando lê a última contagem do runner. Se ela ficar parada `verify.progress.stallMinutes` minutos acordados (padrão 10; `0` desliga) antes do total, a árvore é encerrada com `exit 124`, a linha `SEM AVANÇO:` vai ao log e o resultado leva `stall` (o teste, o total, os minutos). O padrão é o do Karma (`Executed (\d+) of (\d+)`); outro runner declara `verify.progress.pattern`. Comando que nunca imprime a contagem só tem o teto, como antes.
- **Uma repetição separa teste de máquina** (`verify.ps1`, `Invoke-Logged`), a mesma régua da queda do navegador (v3.63.1): parou, repete uma vez. Passou na repetição: aviso `atenção:` e rodada válida. Parou de novo no mesmo teste: um teste trava a suíte, exit 1, sem ambiente, com o ponto e o caminho (rodar o teste seguinte no focused). Parou em pontos diferentes: ambiente, exit 4. A linha `SEM AVANÇO:` torna a prova inconclusiva, como `TEMPO ESGOTADO:`.
- **A sonda mostra a contagem** (`Get-WaitPulse`): "testes: 3 de 3296 (último avanço há 38 min)". Parada além de `stallMinutes` + 2 sem o verify agir é POSSÍVEL TRAVAMENTO, mesmo com CPU e processo filho novo.
- **C3 R17** (`process-changelog.md`): o bloco v3.67 moveu 5 papéis (o adendo v3.67.4 mudou o README do QA); o título dizia 4. Corrigido, a barreira passa a 17.920 B, e o bloco passa sem reescrever texto.
- **O adb não sobe servidor pela leitura do aparelho** (`lib.ps1`, `Get-DeviceKey`): sem serial declarado, o `adb devices` só roda com um servidor do adb já vivo (`Get-AdbServerPorts`). Sem servidor, o `adb devices` subia um (`adb -L tcp:5037 fork-server server`) que herdava a saída de quem chamou e não saía, e quem lia essa saída por pipe esperava para sempre. Foi assim que a suíte de checagem desta versão parou no teste da v3.63.2. Sem servidor, a chave é o aparelho padrão da máquina (`android`), como já era sem adb. O teste fixa a máquina sem servidor (`TEAM_TEST_ADB_PORTS = ','`) e espera `android`.
- **As suítes do plugin só rodam pelo `run-all-tests.ps1`** (`run-check-tests.ps1`, `run-guard-tests.ps1`, `run-all-tests.ps1`). Nesta versão, a conferência antes do PR foi rodada com o `run-check-tests.ps1` direto: em série, sem as guardas, sem prazo por caso e sem descontar a suspensão. O cabeçalho dele ensinava essa forma, e o CHANGELOG cita o arquivo em toda entrada; a regra certa estava só no README e no `review-contract.md`. Agora o `run-all-tests.ps1` marca os processos que dispara (`TEAM_SUITE_RUNNER`). Sem a marca, as duas suítes recusam com exit 2 e mostram os comandos certos: `-Full -Detach` antes do PR, `-Suites check|guard` para uma suíte só. A forma direta, em série, fica para depurar, com `TEAM_SUITE_DIRECT=1`. As opções `-ListGroups`, `-CheckGroups` e `-Groups` das guardas seguem como antes. Um `CLAUDE.md` na raiz do repositório-fonte diz como testar a toda sessão aberta no clone; os projetos que instalam o plugin não o leem.
- **O caso da sonda `wait -For` deixa de depender da máquina** (`run-check-tests.ps1`, v3.57.0, casos 7 e 8). Com 6 blocos em paralelo, cada conferência passava de 1,5 s, e em `-For 3` cabia uma só (o caso pedia de 2 a 4). Falhou nas duas rodadas `-Full` desta versão e passou sozinho. Agora mede em `-For 8` (2 a 9 conferências, de 6 a 19 s), e o "para cedo" aceita até 9 s, de um prazo de 20.
- **Documentos:** `deliverables/team-project/guards.json` (`verify.progress`), `how-to.md`, `CLAUDE.md` (novo).
- **Não tratado aqui:** dois executores e dois devs na T-117b desde 17:33 (o registro tirado pelo `next` voltou 2 s depois); a barreira de escrita no `consumption.md` da T-117a.

## v3.67.6 — 2026-11-30
**Branch:** `fix/v3.67.6` a partir de `develop` (`2c574b6`) · **Origem:** pedido do stakeholder (30/11): "analise no kanban do S8 pq o uso de tokens e tarefas ficou estranho"; depois, "faz a v3.67.6 com os itens 1 a 3" · **Processo:** addendum v3.67.6 (preparo com agente em voo)

**O caso.** No S8 do garden, o Plano custou 93 mi de 112 mi, e a tabela "Por tarefa e fase" tinha uma linha "n/a" com 22,9 mi, uma linha "S8" com a escrita de cenários, uma linha T-117 (Task que já tinha saído do quadro) e nada na T-116. A transcrição mostrou a causa maior: às 11:48 a sessão disparou o Arquiteto dos planos da H-AA e, às 11:51, o stakeholder rodou `/clear` e `/sm sprint run`. O `next` da sessão nova não viu o Arquiteto vivo e mandou escrever os mesmos planos de novo. Por 30 min, dois Arquitetos escreveram nos mesmos arquivos (21,5 mi + 32,4 mi).

- **O preparo espera o agente em voo** (`run.ps1`, `Assert-NoPrepAgent`): antes de mandar o QA escrever cenários, o Arquiteto escrever planos, dividir a Task ou planejar a correção do portão, o `next` procura no registro de agentes um QA ou Arquiteto vivo, disparado pela sessão (de qualquer sessão), com o item da História, de uma Task dela, do portão ou sem item. Achou: `PRÓXIMA AÇÃO: esperar`, exit 3, com o watcher. A sonda (`run.ps1 wait`) segue esse agente pela chave dele e diz `terminou` quando ele sai do registro. O Arquiteto que o executor dispara (GAP de Task em construção) não segura o preparo. O pedido repetido de cenários (v3.67.4) só conta depois dessa checagem.
- **A transcrição copiada no `/clear`** (`hooks/common.ps1`, `Get-AgentTranscriptChain`; `subagent-stop.ps1`): com o agente em voo, o `/clear` troca a sessão e o Claude Code segue gravando a transcrição dele numa cópia na pasta da sessão nova, sem o pedido e sem as chamadas de antes. A G16 passa a ler também as cópias do mesmo agente nas outras pastas de sessão, a mais antiga primeiro, contando cada chamada uma vez. No caso do garden, o Arquiteto duplicado passa de "n/a · 72 chamadas · início 11:52" para "T-117 a T-123 · 93 chamadas · início 11:48".
- **O item da rodada** (`hooks/common.ps1`, `WorkIdRe`, usado pela G16 e pelo registro de agentes): a História com letras (H-AA, H-D) passa a ser item; o ID no nome de um arquivo (`scenarios/S8-itens-sem-historia.scn`, `decisions/S8.md`, `plan/T-108-texto.md`) deixa de ser. A pasta com o ID (`proof/S6/round-2/`) segue valendo. A lista de Tasks da rodada (`works`) não corta mais em 12: o plano dos itens sem História citava 13 Tasks, e a T-116 ficou sem custo.
- **O quadro reparte pelo item** (`kanban.ps1`, `Get-RoundRemap`): a rodada da História vai às Tasks dela no quadro, e a da Task dividida (T-117) vai às filhas (T-117a, T-117b), a mesma regra das dependências da v3.67.5. A rodada gravada como "n/a" antes desta versão, com a História na descrição, também é repartida. As rodadas antigas com o item errado ("S8" nos cenários) seguem como foram gravadas.

## v3.67.5 — 2026-11-30
**Branch:** `fix/v3.67.5` a partir de `develop` (`68ae9c0`) · **Origem:** pedido do stakeholder (30/11): "veja esse problema que recebi agora do sprint run do sprint 8 do garden"; depois, "aplica no quadro e implementa a v3.67.5" · **Processo:** addendum v3.67.5 (divisão da Task · coluna Plano)

**O caso.** No sprint 8 do garden, o plano da T-117 passou de 30 KB e o Arquiteto dividiu a Task em T-117a e T-117b. A sessão trocou as duas linhas no quadro. Os planos de T-118 a T-123 já estavam escritos e passavam no `plan.ps1`, mas a coluna Plano de cada um era `` [`plan/T-118-….md`](plan/) ``: o texto dava o arquivo, e o link apontava para a pasta. Só que o `Get-SprintTasks` lê o destino do link, e o `next` pediu ao Arquiteto, pela segunda vez, os seis planos que já existiam. O executor parou e reportou. Logo depois viria um segundo problema: T-118, T-119, T-123 e T-128 dependiam da T-117, que saiu do quadro e nunca fecharia.

- **Plano com o link na pasta** (`lib.ps1`, `Resolve-BoardPlan`): quando a coluna aponta para `plan/` ou não tem plano, o `Get-SprintTasks` usa o caminho entre crases, se o arquivo existir. Sem ele, usa o único `plan/<ID>-*.md` do disco, o mesmo nome que o `Get-OversizedPlan` já procurava. Com dois arquivos ou nenhum, a Task continua sem plano. O `next`, o `start` e o cartão passam a ler o mesmo valor.
- **Dependência de Task dividida** (`Get-SprintTasks`): uma dependência que não está no quadro, mas tem filhas nele (o mesmo ID mais uma letra), passa a ser a lista das filhas. Ela só fecha quando todas as filhas fecharem. Uma dependência sem filhas no quadro (de sprint anterior) continua como antes.
- **Instrução da divisão** (`run.ps1`, `Write-SplitAction`): o `depois:` manda reapontar, para a última Task nova, quem dependia da Task dividida. `sprint-run.md` §Plano acima de 30 KB diz o mesmo.

## v3.67.4 — 2026-11-30
**Branch:** `fix/v3.67.4` a partir de `develop` (`1b0a9ea`) · **Origem:** pedido do stakeholder (30/11): "veja no projeto garden um problema que parou a execução e me acionou — por qual motivo o time não se resolveu?"; depois, "faça a correção no plugin 3.67.4" · **Processo:** addendum v3.67.4 (preparo da construção · matriz de impasses)

**O caso.** No sprint 8 do garden, a T-112 fechou e o `run.ps1 next` pediu ao QA os cenários executáveis da H-AA. O QA respondeu certo: 7 cenários esperam as Tasks que criam os ids (`# aguarda`), 8 se provam por teste de serviço, migração ou render, e a massa `lote-saldo` (lote com 40 brotadas) não existe e nenhuma Task a cria. Os 8 de teste ficaram num comentário do `.scn` ("Fora do .scn … apontados como (teste)"), porque o prompt mandava "apontar na volta" para a sessão marcar a coluna Cenários à mão. A sessão não marcou, e o `next`, que lê só o quadro e as definições `scenario`, pediu os mesmos 8 cenários ao QA. Foram três disparos em dois minutos; depois a sessão parou o run e perguntou ao stakeholder se encaminhava a massa que falta ao Arquiteto ou rodava o `impasse.ps1 raise`, cujo tipo ela não sabia.

- **A declaração `(teste)` é do QA, no `.scn`** (`lib.ps1` `Get-ScnTestScenarios`): `# teste: SC-…, SC-… — <por quê>`, ou a forma da v3.57.7 (`# SC-nnn (teste) …`). Um id que o `.scn` também define com `scenario` continua sendo de tela.
- **`Get-SprintTasks`** passa o cenário declarado para a lista de teste da Task, no quadro e no plano. O `next`, o cartão e o `accept -Only` deixam de pedi-lo na tela.
- **O `next` marca o quadro e o run-log** (`run.ps1`, `Set-BoardTestScenarios`, que agora também serve ao `prove`): ao preparar a História, põe `(teste)` na coluna Cenários de cada Task que cita o id e grava uma linha no run-log com o porquê de cada cenário. Depois de marcado, não grava de novo.
- **O mesmo pedido de cenários não volta ao QA** (`handoff/prep-scn-<História>.json`): na 2ª vez com a mesma lista, o `next` não manda o QA de novo. Imprime o `impasse.ps1 raise -Type technical` pronto e o disparo do Arquiteto (`/arc question`), que decide, por cenário, a Task que cria o que falta (`# aguarda`) ou a prova por teste (`# teste:`).
- **O prompt do QA** pede uma das três formas para cada cenário (`scenario`, `# aguarda`, `# teste:`) e trata como 🔺 GAP a massa de dados que nenhuma Task cria, como já fazia com o id de teste. O `depois:` traz o `raise` para quando a volta tiver GAP.
- **`plan.ps1` (regra 23)** lê a declaração pela mesma função, então o `# teste:` vale no plano também.
- Documentos: `roles/quality-assurance/README.md`, `sprint-run.md` (passo 1), `impasse-matrix.md` (a linha do `(teste)` e uma linha nova, a massa ou o id que nenhuma Task cria → `technical`, Arquiteto).

**Prova de campo (cópia do `.team-project` do garden, no estado em que parou):** a 1ª chamada pede ao QA com o texto novo; a 2ª, com a mesma lista, vai ao Arquiteto com o `raise`; com as linhas `# teste:` no `.scn`, o `next` marca as 8 ids nas 6 Tasks, grava o run-log e segue aos planos da H-AA.

**Testes:** 5 casos novos (`v3.67.4: …`) em `run-check-tests.ps1`: o `# teste:` no `plan.ps1`, o prompt novo, o pedido repetido que vai ao Arquiteto, a marca no quadro e no run-log, e o `next` seguinte que não repete a linha.

---
## v3.67.3 — 2026-11-29
**Branch:** `fix/v3.67.3` a partir de `develop` (`4f487a6`) · **Origem:** pedido do stakeholder (29/11): "no garden aparecem diversos erros PreToolUse:AskUserQuestion hook error"; depois, a análise do `plugin-report.md` do sprint 7 do garden ("inclua 1, 2, 3 e 5") e o formulário de decisões do mesmo dia · **Processo:** addendum v3.67.3 (R34 · margem do R7 · passo 11 da Planning)

**(a) A pendência na §7 (G3).** Os "hook error" do AskUserQuestion no garden não eram falha do hook: eram recusas da G3 (exit 2, até esta versão), que o Claude Code mostra com esse rótulo, sem o motivo. A sessão do S7 levou 8 recusas em dois formulários. Três delas foram a mesma, "grave antes a pendência na §7", com a linha já gravada: a sessão escreveu a pendência à mão no fim do README, depois de `## Regras`, e a G3 só lê a §7 (do `## 7.` até o próximo `## `). Os itens 167 a 191, de 23/11, estavam no mesmo lugar.

- **`scripts/checks/pending.ps1`** (novo): `add -Where -Point -Text -Material` grava a pendência dentro da §7, com o próximo número livre, e imprime o prefixo com que a pergunta começa; a mesma pendência aberta não se grava duas vezes. `resolve -N -Summary` marca a linha como resolvida. `repair` leva para o fim da §7 as pendências que estão fora dela (`N. [RESOLVIDO …]` ou `N. [<ID> · …]`); número que já existe na §7 ganha o próximo livre, e o par sai no relatório. O `add` e o `resolve` fazem o `repair` antes.
- **`impasse-lib.ps1`:** `Find-StrayPending` e `Move-StrayPending` (o `repair` e a G3 usam); o `{subject: …}` do `Add-ImpassePending` passa a ser opcional.
- **G3 (`hooks/pre-tool.ps1`):** sem a linha na §7, a recusa traz o `pending.ps1 add` pronto, com o onde e o ponto do prefixo. Com a linha no README mas fora da §7, a recusa diz a seção onde ela está e manda o `pending.ps1 repair`.
- Documentos: R34 (`working-rules.md`), `templates/stakeholder-question.md`, `rituals/team-remote.md` (o formulário de teste grava pelo script, com o prefixo `[<ID> · remoto · teste]`), `hooks/COVERAGE.md`.

**(b) Do relatório do sprint 7 ao dono do plugin.** O relatório acertou os sintomas, mas errou a causa de dois; cada correção abaixo foi conferida contra o registro do garden.
- **R7-margem e o `sem prova:` (T-101, duas reprovações seguidas, 16,2M tokens na Task).** O `close.ps1` reprovava todo ajuste de teste na margem quando o plano tinha `sem prova:` em qualquer lugar. Na 1ª reprovação, a isenção era de outro arquivo (`dashboard.page.spec.ts`), e os ajustes A1–A3 estavam em testes com mutação (M7, M5). Na 2ª, a busca casou o rótulo citado no texto da própria decisão do Arquiteto. Agora `Get-PlanNoProof` (`lib.ps1`) lê só a linha da §6 que começa por `sem prova:`; a linha que nomeia arquivos isenta só eles (pelo caminho ou pelo nome), e a que não nomeia nenhum isenta a Task inteira, como antes. A mensagem diz o arquivo isento.
- **Linhas de mutação sob a margem (T-102b).** O bloco `**Mutações:**` colado dentro de `### Ajustes na margem`, sem título próprio, tinha as linhas `M<k>` lidas como ajuste fora do formato, e a Task voltou ao dev. Agora `Get-MarginAdjustments` encerra a margem em `**Mutações:**` e não lê linha `- M<k> ·` como ajuste (as mutações vêm do plano).
- **Mensagem do R7 com verify dispensado e `Aceite: não roda` (T-099).** A mensagem pedia "a saída colada do accept", mas não havia accept a rodar, e não dizia que o R7 lê só a última seção `## ` (lá era `## Laudo`, sem bloco). Agora pede o bloco cercado com `> comando`, cita a seção lida e lembra que laudo ou subseção vão em `###`. As outras mensagens do R7 também citam a seção.
- **Exceção na G14 que liberava o comando sem as guardas.** Em `hooks/pre-tool.ps1`, um `$(` entre aspas duplas sem o `)` que fecha (por exemplo, `'\('` dentro da subexpressão) levava o índice além do fim do texto. O `IndexOf` lançava, o hook saía com exit 1 (erro não bloqueante) e o comando passava sem G14, G8 e G9. No garden, foram 72 vezes de 31/10 a 23/11 (dev 55, operator 14, Arquiteto 3), cada uma mostrada como "hook error". O laço agora para no fim do texto, e o resto vira o trecho conferido.
- Documentos: a margem do R7 (`working-rules.md`, R4) e `agents/developer.md`.
- O consumo da UX (4,6M tokens) não era anomalia: 94% foi releitura de cache, com 32 chamadas e contexto até 199k; o `usage.jsonl` tem a divisão, só o resumo do `consumption.md` não a mostra.

**(c) Decisões do stakeholder no formulário de 29/11.**
- **A recusa deixa de aparecer como "hook error".** Toda negação do `PreToolUse` (`hooks/pre-tool.ps1`, função `Deny`) sai em JSON (`permissionDecision: "deny"`, exit 0), com o motivo em `permissionDecisionReason`, que continua chegando ao modelo. Antes era exit 2 com o motivo no stderr, que a extensão mostrava como erro, sem o motivo. O `run-guard-tests.ps1` lê a negação em JSON como código 2, então os casos existentes não mudaram; um caso novo confere a forma crua. A troca não foi vista na tela antes de entrar: confira no garden como a recusa aparece.
- **O quadro segue a rodada mais nova da revisão final.** A frente reprovada numa rodada mais velha que o último veredito, quando ele é ✅ ou ⚠️, aparece como "✅ resolvida depois (veredito da rodada N)" (`Get-GateSummary` e `Read-ValidationFindings` em `lib.ps1`, com a coluna Round; `kanban.ps1`). No S7, o QA não refez a tabela "Frentes" nas rodadas 2 a 6, e o quadro mostrou "revisão do código ❌ reprovada" até o fim.
- **O congelamento de `stories/` é do script.** O `kanban.ps1 -Sprint <n> -Init` (passo 11 da Planning) copia de `product-owner/stories/` cada História dos cabeçalhos `## História H-…` do quadro, sem sobrescrever a cópia que já existe, e preenche a linha "`stories/` congelado em" do pacote (`Invoke-StoryFreeze`, `lib.ps1`). A História sem arquivo fica no aviso, e a linha não é preenchida. Antes, "o PO copia", e a G8 negava a cópia à sessão do SM: no S7, ficou pendente o sprint inteiro. Documentos: `workflow-sprint.md` (passo 11), `roles/scrum-master/README.md`, `artifact-ownership.md`, `hooks/COVERAGE.md`.

**Testes:** 15 casos novos (`v3.67.3: …`): 10 em `run-check-tests.ps1` (pendência na §7, `sem prova:` de outro arquivo, rótulo no texto de uma decisão, linhas M sob a margem, mensagem do R7, frente superada no quadro, congelamento de `stories/`) e 5 em `run-guard-tests.ps1` (G3, G14 e a forma da negação). O caso A2 da v3.55.0 passa a pôr a isenção na §6 com o arquivo; o caso 5 B da v3.64.0 espera a seção na mensagem.

**Para o garden:** o `pending.ps1 repair` levou para dentro da §7 os itens que estavam depois de `## Regras`.

---

## v3.67.2 — 2026-11-29
**Branch:** `fix/v3.67.2` empilhada sobre `fix/v3.67.1` (`2fef40b`) · **Origem:** `note.md` item 31 (`/review` de 29/11) · **Processo:** addendum v3.67.2 (R20)

No sprint 7 do garden, a Planning pôs 14 Tasks (T-103..T-116, 7,25 dos 13,5 dias) em `## Itens de correção F-010 e F-011` e `## Gaps de qualidade do sprint 7`. Os scripts só liam `## História H-…`, `## Habilitadora` e `## Correção do portão`: o quadro disse "8 de 8 partes prontas" e "✅ Tudo pronto", o burndown contou 4 dias, e o `next` nunca ofereceu as 14. Elas só apareceram no portão, como o achado S7-F1. O quadro também não mostrava as etapas depois das Tasks: a revisão final teve 6 rodadas e uma correção depois do "Tudo pronto".

**(a) Itens sem História — mudança da R20 (decisão do stakeholder, 29/11).**
- A seção `## Itens sem História` do Sprint Backlog guarda a correção promovida, a pendência de qualidade e a arrumação técnica sem História, com a linha de origem do Product Backlog (coluna Origem). Ela se planeja, se constrói, se prova e passa pelo portão como as outras Tasks e conta no quadro e no burndown; não tem cópia congelada nem aceite por História (a Review a lista com o veredito do portão).
- `lib.ps1`: `Get-BoardGroup` reconhece a seção; outra seção cuja tabela tem o formato do quadro (1ª coluna ID e as colunas Task e Plano) é lida como itens sem História (`Resolve-BoardGroup`). A tabela de rastreabilidade, sem essas colunas, segue de fora (v3.51.4). O mesmo leitor no `close.ps1` (linha da Task e irmãs) e no `consumption.ps1`.
- `close.ps1` R20: item sem História ok, com a ordem pacote × construção conferida.
- `run.ps1`: o preparo dos itens sem História escreve o `.scn` `S<n>-itens-sem-historia.scn` a partir da coluna Critério de pronto; os textos dizem "itens sem História".
- Documentos: R20 (`working-rules.md` e índice), `workflow.md`, `workflow-sprint.md` (Planning passo 4 e Review), `artifact-ownership.md`, templates `sprint-backlog.md` (seção nova), `sprint-review.md` (tabela dos itens) e `retrospective.md`.

**(b) As etapas depois das Tasks no quadro, desde a Planning.**
- `lib.ps1` `Get-SprintPhases`: revisão final (✅ com ✅, ou ⚠️ com a linha **Decisão do PO:**), atualização dos documentos (✅ com o `docs-consolidation.md` feito) e apresentação (✅ com o sprint fechado ou a Review adiada).
- `kanban.ps1`: seção `## Depois das Tasks` logo depois do Kanban, regravada a cada rodada; modelo em `templates/kanban.md`.
- `plain.ps1` (Resumo, `/team-status`, Burndown): com as partes prontas e alguma etapa aberta, o Prazo diz "🟨 Partes prontas — falta …", o Em andamento diz a etapa da vez e o A seguir lista as que faltam; "✅ Tudo pronto" só com as três.

**Testes:** 6 casos novos (`v3.67.2: …`) em `run-check-tests.ps1`.

**Para o garden (sprint 8):** a Planning põe F-010, F-011 e os gaps em `## Itens sem História`; o quadro do S7, já fechado, não muda.

---

## v3.67.1 — 2026-11-29
**Branch:** `fix/v3.67.1` a partir de `develop` (`60338e1`) · **Origem:** `note.md` item 32 (`/review` de 29/11) · **Processo:** addendum v3.67.1

No sprint 7 do garden, o portão deu o mesmo ⚠️ nas rodadas 4, 5 e 6, sem achado aberto e com a mesma prova, e o `run.ps1 next` pediu a 7ª rodada. A decisão do stakeholder de fechar com a dívida estava em `gate/S7-F1.md`, mas o portão só aceita o ⚠️ com a linha `**Decisão do PO:** aceito com dívida — …` no `validation.md`, e essa rota não a pedia.

- **`gate.ps1`:** ⚠️ sem achado aberto, com a prova que a última rodada julgou (produção, cenários, aceite e medição de qualidade iguais ao `judged` do `gate.json`), imprime `formulário ao PO — confirmar o aceite com dívida`, com os achados em `debt`/`wontfix` e a resolução de cada um; grava a rota (`.ask-route`) e a linha no `run-log.md`. O `Resolution: debt` não vale como aceite (decisão do stakeholder). Prova nova, ou ❌, seguem para a rodada do QA.
- **`sprint-run.md`:** a rota descrita na seção "Veredito e decisão do PO".
- **Testes:** 4 casos novos (`v3.67.1: …`) em `run-check-tests.ps1`: o formulário com o achado em `debt`, o `next` repetido sem virar rodada, a medição nova que volta à rodada e o ❌ que segue para a rodada.

**Para o garden (sprint 7, agora):** a sessão grava a linha `**Decisão do PO:** aceito com dívida — S7-F1 …` no `validation.md` e segue o `next`; com a v3.67.1 instalada, o próprio `next` pede essa confirmação.

---

## v3.67.0 — 2026-11-27
**Branch:** `feat/v3.67.0` a partir de `develop` (`a3a0269`) · **Plano:** `melhorias/plano-v3.67.0-entrada-unica-analyze.md` · **Processo:** v3.67

Pedido do stakeholder (27/11): uma entrada só para o que ele pede, o `/sm sdd` só depois do brainstorm, e a Task de atualizar o SDD na Planning.

**Entrada única — `/po analyze`.**
- `/po note` e `/po bug` saem. `/po analyze <pedido>` analisa um pedido; `/po analyze` sem texto trata a fila do `.team-project/note.md`.
- Cada pedido ganha um **A-ID** e uma linha no índice novo `.team-project/product-owner/demand-log.md`. Item com dois pedidos vira dois A-IDs.
- Classificação: evolução · capacidade nova · defeito · ajuste · mudança em História do sprint (`/po impact`) · dúvida de uso · negado. Defeito e ajuste seguem a triagem da trilha `fix`, sem mudança de regra.
- Evolução e capacidade nova aprovadas: a análise vai a `product-owner/analysis/A-<nnn>-<slug>.md`, e as Histórias nascem em esboço com **Origem `A-<nnn>`**. Na capacidade nova, o UX desenha o mapa da jornada inteira (sem protótipo).
- O item do `note.md` com `[plugin]` no início é ocorrência do plugin: o analyze não o trata. O `impasse.ps1` e o `gate.ps1` passam a gravá-lo assim.

**`/sm sdd` só para produto novo.** Brainstorm e `sdd` ficam para o produto sem SDD; o caso B do `sdd` saiu. Num sistema que já existe, o pedido vai do analyze ao `/sm sprint prepare`, e a aprovação funcional é o ③ do sprint.

**Mudança estrutural com o ② — Delta técnico.**
- No `prepare`, a varredura técnica passa a ser obrigatória para a História com Origem `A-<nnn>` e diz se ela é **estrutural** (toca `03`/`04`/`05`).
- Estrutural: o Arquiteto escreve o **Delta técnico** `.team-project/architect/deltas/A-<nnn>.md` (modelo novo `technical-delta.md`: antes → depois, migration, compatibilidade, risco), e o stakeholder o aprova no ② no passo 7. Não é ADR.
- **Regra 37 do `plan.ps1`:** o plano de uma Task de evolução com migration (ou caminho de `guards.json` → `structural.paths`) reprova sem a linha `aprovado` da História no Portão ② do delta.

**Task do SDD (Trilha `sdd`).**
- Na Planning, a História de evolução que muda o SDD ganha a Task `SDD da H-<nnn>`, a última da História, dono PO + Arquiteto, estimada.
- Ela não vai ao dev: a **consolidação dos documentos vivos** (R12) a executa depois do portão do QA. O prompt do Arquiteto leva a análise e o delta; cada linha da consolidação cita a Task; o `run.ps1 next` a fecha pelo `close.ps1 -Apply` depois do commit `docs(sdd)`. Linha não aplicada: 🔴 e pendência da Review.
- `run.ps1 next` para quando a História precisa da Task e não a tem; `run.ps1 start` recusa a Task `sdd`; a G20 não a conta como elegível.
- **História rejeitada na Review:** `run.ps1 revert-docs -Story H-<nnn>` despacha o Arquiteto e o PO pelas linhas da Task e versiona a reversão.

**Migração (`/team update` 7s):** cria o `demand-log.md`, troca o cabeçalho do `note.md` (os itens ficam), registra o `sdd` caso B aberto como pendência para o PO converter e lista a tabela antiga "Requisitos em elaboração".

**Testes:** 15 casos novos na suíte de conferências (pré-condição, fila, consolidação, fechamento, reversão, regra 37) e 2 na das guardas (G21).

## v3.66.2 — 2026-11-25
**Branch:** `fix/v3.66.2` a partir de `fix/v3.66.1` (`2c9370f`, a mesma árvore que entrou em `develop` pelo PR #227) · **Plano:** `melhorias/plano-v3.66.2.md` (itens A a F) · **Processo:** addendum v3.66.2

Origem: a T-100 do sprint 7 do garden (24/11, plugin 3.65.15).
- O notebook entrou em espera moderna com a tampa fechada às 06:52 e acordou às 07:53. No mesmo segundo, o pedido preso do dev foi abortado (`[Request interrupted by user]`), sem SubagentStop.
- O executor devolveu ⏸ e ficou no registro como "aguardando filho" do dev morto. O `next` das 07:55 mandou esperar.
- O watcher voltou "vivo" às 08:01: era a 2ª rodada da suíte, recomeçada do zero depois da suspensão, que a sessão leu como "voltou a andar". A sessão encerrou o turno sem redisparar ninguém.
- O `verify` terminou às 08:24 com exit 0, e ninguém rodou o `next` até o stakeholder perguntar, 3 h depois.

**A · Uma régua de vida para agentes** (`hooks/common.ps1`).
- `Test-AgentInterrupted`: a última fala da transcrição do subagente (`<pasta da sessão>/<session>/subagents/agent-<id>.jsonl`, achada pelo `.session-transcript`) é a interrupção → o agente acabou ali, sem esperar os 20 min.
- `Get-PendingChildren`: o filho só segura o pai com sinal há menos de 20 min (ou rodada `ESPERANDO`), sem a interrupção, ou esperando um neto vivo. Antes, o filho sem linha de rodada contava para sempre.
- `Get-LiveAgents`: o filho listado no consumo e sem linha de rodada só conta se não estiver no registro (o do registro já foi julgado); `'*'` traz os de qualquer item.
- `Test-AgentStale`/`Remove-StaleAgents`: a interrupção também é fim, com o motivo "interrompido (fim na transcrição do subagente)" no `.interrupted`.
- **G20** (`hooks/stop.ps1`): "agente em voo" pela mesma régua, e não mais "sinal há menos de 3 h".
- `run.ps1`: a limpeza do registro (v3.63.0) roda também com o `verify` em processo próprio vivo (`Test-StaleSweep`).

**B · Toda espera tem quem avise — o watcher paciente.**
- O `next` imprime `quem avisa:` (o agente vivo, ou o watcher) junto da linha do watcher.
- **G20:** o "esperar" do `.next-verdict` deixa de liberar o fim de turno sozinho. Sem agente desta sessão em voo (o watcher conta), barra: "espera sem quem avise". A rota ao stakeholder gravada com a espera (travamento repetido) libera.
- `agents/watcher.md`: chama `run.ps1 wait -For 540` (com `timeout: 570000`) **até a espera mudar**; não volta mais com "vivo". A sonda diz `teto do watcher` quando ele foi disparado há mais de `run.watcherMaxMinutes` (padrão 60, lido do `desde` dele no registro; a sonda segue só de leitura). O teto do `-For` passou de 90 para 540.
- Descartada a espera por comando em segundo plano, aprovada em 24/11: o CHANGELOG da v3.62.2 registra que o Claude Code às vezes encerra esse comando com o turno, e a G22 o nega na sessão.
- Medido no garden: 183 rodadas do watcher custaram US$ 0,44; no sprint 6, as voltas "vivo" acordaram a sessão 405 vezes (~US$ 3,60).

**C · A rodada atual, a suspensão e o "recomeçou"** (`scripts/checks/lib.ps1`, `verify.ps1`).
- `Invoke-ProjectCommand`: laço de 30 s no lugar do `WaitForExit` único. Grava `heartbeat.json` na pasta do log: a rodada (`attempt`, `reason`), o tamanho **real** do log (aberto com compartilhamento — a data da pasta não anda com o arquivo aberto), quando ele cresceu e os trechos em que a máquina dormiu (volta de mais de 2 min). O prazo conta o tempo acordado.
- O `verify` declara a 2ª rodada (suspensão ou navegador caído) com o motivo: "máquina suspensa 06:52–07:53".
- `Get-WaitPulse`: com o pulso, o tempo conta da rodada em curso, a saída vem do log ("saída do comando há N min") e a linha diz "2ª rodada de suite desde HH:mm: recomeçou do zero (…)" e as suspensões. O watcher repete essas palavras e nunca diz "voltou a andar".

**D · A máquina não dorme por tempo ocioso no meio de um comando pesado** (`lib.ps1` `Set-KeepAwake`). `SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED)` enquanto roda um comando com prazo acima de `machine.keepAwakeMinMinutes` (padrão 5), desfeito no fim; `machine.keepAwake` (padrão `true`) desliga; `machine.keepAwakeDisplay` (padrão `false`) mantém também a tela. Não impede a tampa fechada.

**E · A conversa do coordenador reinicia antes da faixa cara.** `run.sessionContextCap` passa de 150 mil para **100 mil** (o valor declarado pelo projeto vale; 0 desliga), e o aviso da linha `SESSÃO:` usa o mesmo teto. Medido nas sessões do garden desde 11/11: 72% das chamadas do coordenador (Haiku 5.5) acima de 100 mil, onde o preço é 5×, com ~93% do custo da sessão.

**F · A conversa do sprint nasce menor.**
- **O roteiro fora da abertura:** a sessão do garden lia o `sprint-run.md` inteiro (≈70 mil caracteres) ao abrir, e a conversa ia de 55 para 80 mil tokens antes do primeiro passo. Agora ela lê o cartão `roles/scrum-master/process/sprint-run-session.md` (3,9 mil caracteres) e o roteiro só por seção.
- **`/sm` curto:** o `commands/sm.md`, enviado inteiro a cada `/sm`, caiu de 13,9 mil para 1,6 mil caracteres; a tabela dos modos foi, sem mudança de conteúdo, para `roles/scrum-master/process/sm-modes.md`.
- **Aviso de abertura** (`hooks/session-start.ps1`): as guardas ativas viram contagem, e a retomada aponta o cartão.
- **Conversa enxuta** (`scripts/checks/lean-session.ps1` + `lean-session.json`, oferecida no `/team init` e no passo 7r do `/team update`, só com a aprovação do stakeholder): `permissions.deny` de Artifact, ScheduleWakeup, ReportFindings, Workflow e ShareOnboardingGuide, `disableClaudeAiConnectors` e `skillOverrides` `"off"` nas 28 habilidades que o time não usa, em `.claude/settings.local.json`, juntando ao que existe; `-Off` desfaz só o que ele gravou. Medido em 25/11 (Claude Code 2.1.331, `claude -p` numa pasta vazia, Haiku 5.5): **49.561 → 21.706 tokens** na primeira chamada. `disableBundledSkills` piora (a ferramenta Workflow cresce de 5,9 mil para 23,6 mil caracteres) e o `deny` de `Skill(<nome>)` não tira a habilidade da lista.

**Documentos:** `sprint-run.md` (§Protocolo de espera: regra 6, constantes, contrato do watcher; abertura pelo cartão; a G20 sem o "esperar" de 30 min), `agents/task-runner.md` ("dev interrompido", nunca "disparo interrompido"), `rituals/team-update.md` §7r, `rituals/team-init.md` §4a, `how-to.md` §Conversa enxuta, `working-rules.md` R29, `working-rules-index.md`, `templates/retrospective.md`.

---

## v3.66.1 — 2026-11-24
**Branch:** `fix/v3.66.1` a partir de `develop` (`84ac1ef`, com a v3.66.0 mesclada pelo PR #225) · **Plano:** `melhorias/plano-v3.66.1.md` (itens A a E; o F ficou de fora, abaixo)
Origem: as rodadas da suíte durante a v3.66.0 (23 e 24/11):
- 16 minutos de parede com 4 processos;
- 48 falhas por tempo esgotado numa rodada com 8 processos e a máquina carregada;
- duas rodadas perdidas porque a sessão caiu no meio;
- o caso host_pid falhando em toda rodada separada.

Só a suíte e o script que a roda. O comportamento do plugin nos projetos não muda: a única linha fora dos testes é a variável que só a suíte liga, no `Get-HostProcess`.

**A · Nível lento** (`run-all-tests.ps1`, `suite-blocks.ps1` `Get-UnitTier`). A unidade com caso cujo último tempo no `test-times.json` passa de 20 s (`-SlowSec`) fica fora da rodada sem parâmetro. A saída diz quantos casos e quanto tempo isso poupou. Não há lista à mão: o caso que ficar mais rápido sai sozinho depois do `-Full` que o mediu, e caso novo, sem medição, é rápido. **`-Full`** roda tudo e é a conferência antes do PR (`rituals/review-contract.md`, R16 a R18). `-Only` roda o que casa, lento ou não.

**B · `-Changed`** (`suite-blocks.ps1` `Get-ChangedFiles`, `Get-AffectedNames`, `Get-PreambleTouch`). O que mudou desde o ponto em que a branch saiu de `-Base` (`develop`): os commits da branch, o disco e os arquivos novos fora do git.
- **Biblioteca comum** (`lib.ps1`, `hooks/common.ps1`, `plain.ps1`, `impasse-lib.ps1`, `hooks/*.json`): roda tudo.
- **Script, hook ou documento:** entram os blocos e os grupos das guardas que o citam, e os dos scripts que o **carregam ou chamam** (`Join-Path … 'x.ps1'`, `-File`, `. `, `& `), por fecho. Citar o nome numa mensagem não conta: o `lib.ps1` cita quase todos os scripts, e sem isso qualquer mudança rodava tudo.
- **Preâmbulo da suíte:** a função ou variável que carrega o nome alterado leva junto as unidades que a usam.
- **Linha alterada na própria suíte:** roda a unidade (ou o grupo) dela; no preâmbulo ou no executor, a suíte inteira.
- **O C3 roda sempre.** A saída lista o que mudou e por que cada bloco entrou. Não substitui o `-Full`.
- Medido nesta árvore, uma mudança só no `plan.ps1` roda 240 dos 894 casos de conferência e 1 dos 30 grupos das guardas; no `stop.ps1`, 11 grupos; num documento que nenhum script carrega, só o C3.

**C · As guardas em grupos paralelos** (`run-guard-tests.ps1`, `suite-blocks.ps1` `Get-GuardGroups`, `Invoke-GuardGroupCheck`).
- **Grupos:** a suíte se divide nas 28 seções (`# ---------- vX.Y — … ----------`), mais o grupo base e o dos casos montados depois da lista, 30 ao todo. Cada grupo roda num processo com o seu `$tmp` e o seu projeto falso. `-Groups 3,7` roda só esses, `-ListGroups` lista e confere que cada caso está num grupo só.
- **`-CheckGroups`:** roda cada grupo sozinho e acusa o que só passa depois de outro. Na primeira conferência foram **16 grupos**, que herdavam o run em curso, a Task ativa, o `guards.json` e o backlog do sprint 7 dos grupos anteriores.
- **O conserto:** cada um deles declara o estado de partida em `$GroupBase`, e o executor o monta antes do primeiro caso do grupo, em série e sozinho. Os grupos não foram juntados. Chave de `$GroupBase` que não acha exatamente uma seção quebra a suíte.
- **Robustez:** a `Setup` ou o `Check` que quebra falha o caso, com o erro, em vez de derrubar o processo.
- **No `run-all-tests.ps1`:** os grupos entram no mesmo pool dos blocos de conferência, pelo tempo medido de cada grupo. As guardas, 411 casos, passaram de ~300 s em série para **101 s de parede** com 6 processos.
- `run-guard-tests.ps1` sozinho segue rodando tudo em série.

**D · Rodada que sobrevive à sessão.**
- **`-Detach`:** sobe a rodada pelo `Start-DetachedJob` (`lib.ps1`, o mesmo processo fora da árvore da sessão da v3.62.2) e volta na hora com a pasta (`%LOCALAPPDATA%\team-plugin\suite-runs\…`) e o processo. A rodada grava `summary.txt`, com a contagem, as falhas com a saída, os mais lentos e a parede, e termina com `FIM exit=<código>`. Cada bloco que termina deixa `pronto: <bloco> (k/n, s)` no `job.out`.
- **`-Wait <pasta>`:** espera até `-WaitSeconds` (540). Imprime o resumo e sai com o código da rodada; exit 3 = ainda rodando, com o último `pronto:`.
- **O caso host_pid:** o hospedeiro é simulado (`TEAM_TEST_HOST_PID`, que só a suíte liga, lido pelo `Get-HostProcess` do `hooks/common.ps1`). Fora da sessão do Claude Code não há ancestral que não seja shell. O caso segue provando que o registro do Agent leva o processo vivo e o horário dele.
- Os `.bloco-*.ps1` de rodada que morreu no meio, com mais de 6 h, saem na rodada seguinte.

**D2 · A máquina suspensa não vira falha** (`check-watchdog.ps1`, `run-all-tests.ps1`). Numa rodada de medição, o notebook entrou em espera com a tampa fechada (18:12 às 18:41, eventos 506/507 do Kernel-Power). Ao acordar, a sentinela viu processos com 1.112 s de idade e os cortou. Cada corte deixou o caso seguinte sem o arquivo que esperava, e 29 minutos de tampa fechada viraram 160 falhas.
- **A sentinela:** uma volta do laço que levou mais de `-SleepGapSec` (60 s) é suspensão. O intervalo é descontado da idade de quem já existia. O caso preso de verdade segue cortado no prazo.
- **O `run-all-tests.ps1`:** mede a mesma lacuna no pool e diz "a máquina ficou suspensa ~N s durante a rodada". **Não grava** os tempos dessa rodada no `test-times.json`: os casos congelados pareceriam lentos, e o nível lento passou a pular 231 casos em vez de 13.

**E · Processos pela máquina** (`Get-DefaultWorkers`). O padrão de `-Workers` passa a ser o menor entre núcleos − 1, memória livre ÷ 1,5 GB e 6. Com menos de 4 GB livres, no máximo 2, com "máquina ocupada: N processos; a rodada fica mais lenta". O `-Workers` explícito vence.

**F · fora desta entrega.** Medidos os casos mais lentos, o tempo deles não está nos prazos de produção que o plano listava, e sim:
- na própria montagem do teste: o processo que segura a trava por 20 s, a suíte falsa de 14 s contra o teto de 18 s, o mutante que dorme 60 s até o prazo;
- no custo de cada chamada: as 12 chamadas ao `run.ps1 wait` do caso do protocolo.

Encurtar os dois lados deixa o atraso fixo de subir um processo, que é o que estoura com a máquina carregada, maior que a margem do caso. O ganho seria de poucos segundos por caso, contra o risco que esta entrega quer tirar. Os casos seguem no nível lento.

**Testes:** `run-check-tests.ps1`, 24 casos v3.66.1, contra um repositório falso (develop + branch, scripts, hooks, documento, suítes falsas de conferências e de guardas):
- **A:** a classificação pelo tempo; sem parâmetro pula o lento e diz quantos; `-Full` roda todos; o caso que ficou rápido sai do lento.
- **B:** só o `kanban.ps1`; `lib.ps1` roda tudo; um hook roda o grupo dele; só um `.md`; sem mudança, só o C3; o fecho pelo script que carrega e pela função do preâmbulo; a linha alterada na suíte.
- **C:** `-CheckGroups` acusa o grupo dependente (em série ele passa); grupos independentes passam; os grupos em paralelo no `run-all-tests.ps1`; na suíte real, a soma dos grupos é a lista.
- **D:** `-Detach` volta na hora; `-Wait` traz o resumo, a falha e o código; a rodada verde dá `FIM exit=0`; pasta sem rodada dá exit 2.
- **E:** os três limites; o aviso com pouca memória; o `-Workers` explícito.
- **D2:** a sentinela com o processo dela suspenso por 10 s (`NtSuspendProcess`, o que ela enxerga quando a máquina dorme) não corta o caso são ao voltar, e corta o preso no prazo. A sentinela da v3.64.1 corta o caso são. O `run-all-tests.ps1` suspenso por 6 s avisa e não grava os tempos.

**Achado da medição — o bloco que decidia a parede.** A primeira rodada sem parâmetro levou 507 s, e 459 deles eram um bloco só: 136 casos em 950 linhas que não se dividiam. Duas constantes da v3.63 (`$ok63` e `$fail63`, as marcas ✅ e ❌) eram definidas no meio da suíte e lidas até o fim dela. Elas foram para o preâmbulo, e o maior bloco caiu para ~230 s, uma unidade de verdade (os casos de mutação dividem o mesmo projeto falso).

**Medido (mesma máquina, 24/11; 12 núcleos lógicos, Core 7 150U; 6 processos pelo item E):**

| Rodada | Antes | Agora | Meta do plano |
|---|---|---|---|
| `-Full` | 978 s com 4 processos; 1.769 s e 48 falhas por tempo com 8 | **789 a 892 s**, 1313 casos, 0 falhas (duas rodadas; a variação é a carga do notebook) | 600 s |
| Sem parâmetro (dia a dia) | — | **599 s** com 6 processos e o Docker fechado (771 s com ele ligado); 907 s com 4 processos | 300 s |
| Guardas | ~300 s em série | 101 s em grupos | — |
| Rodada desacoplada | caía com a sessão | `-Detach`/`-Wait`, 0 falhas | 0 falhas |

**As metas de parede não foram atingidas.** A suíte é limitada pelo trabalho total (~4.200 s de casos), espalhado em centenas de casos de 5 a 15 s. Só 13 casos passam de 20 s depois da medição da `-Full`, então o nível lento poupa pouco, e mais processos disputam os mesmos núcleos. O ganho grande do dia a dia é o `-Changed`. O próximo passo de parede é o custo de cada caso, que fica fora desta entrega.
- **Onde está o custo** (as ~980 chamadas de uma rodada, cronometradas): a mesma chamada custa 3 a 4× mais dentro da suíte que sozinha. O `pre-tool.ps1` leva 0,54 s sozinho e 1,9 s na suíte; o `run.ps1 next`, 2,2 s e 6,4 s. É a disputa pelos núcleos do notebook (2 rápidos e 8 econômicos). Abrir o PowerShell e carregar a biblioteca custa 0,3 a 0,6 s e não é o gargalo.
- **Candidatos para uma entrega própria:** o `run.ps1 next` (84 chamadas, 541 s) e o hook `pre-tool.ps1`. O hook roda em toda ação de todo agente nos projetos, então deixá-lo mais leve ganha também fora da suíte.

## v3.66.0 — 2026-11-23
**Branch:** `feat/v3.66.0` a partir de `develop` (`8e20d86`, com a v3.65.15 mesclada pelo PR #223) · **Plano:** `melhorias/plano-v3.66.0.md` (etapa 1, itens A a F; etapa 2, itens G a J; e o item K)
Origem: a conferência da preparação do sprint 7 do garden (23/11, plugin 3.65.14). O stakeholder foi chamado 22 vezes, e 15 eram do time:
- licença para o próprio trabalho;
- o que ele mesmo tinha relatado ou decidido;
- decisão técnica e de desenho;
- falha do próprio plugin.

A regra "quem resolve" morava em nove lugares. A G24 só olhava a sessão do `sprint run`, e as perguntas saíram do `prepare` e do `plan`. Pedido dele: um módulo central que decida para onde vai o impasse, em todo o plugin, com o registro por sprint ou fix à vista no kanban.

**A · A matriz de impasses** (`roles/scrum-master/process/impasse-matrix.md`, fonte; `hooks/impasses.json`, derivado). Trinta tipos, cada um com dono, subida (`never` · `direct` · `afterLadder`, que é a R25), evidência, "só por script" e as rotas antigas da `.ask-route`.
- **Sobem:** escopo, dado gravado, prazo, contradição com aceite, portão, estratégico, risco aceito, ação externa, configuração, autorização, atualização do plugin, pedido do stakeholder, e o bloqueio e a lacuna de produto depois do par PO + Arquiteto.
- **Ficam no time:** técnica, desenho, regra de produto, prova, ordem do trabalho, passo do roteiro, registro em documento e falha do plugin.
- **Projeto:** acrescenta tipos em `guards.json → impasses.extra`, sem mudar os do plugin.
- **C3 (`release.ps1`, linha `impasses`):** confere os dois arquivos e que toda rota gravada pelo `run.ps1` e pelo `gate.ps1` tem tipo.

**B · `impasse.ps1`** (`raise` · `close` · `owner` · `list`; núcleo em `impasse-lib.ps1`, carregado pelo `plain.ps1` e por isso disponível aos hooks, ao kanban e ao run).
- **Já decidido:** recusa (exit 3) o que já foi decidido para a mesma parte e o mesmo assunto, no registro de qualquer trilha ou na §7 do README com `{subject: …}`, e mostra a decisão. Assunto novo numa parte com decisões pede `-Distinct`.
- **Evidência do tipo:** confere `-Detail`, `-Consulted` apontando o aceite, `-Quote`, `-Gate` e a categoria do estratégico.
- **Tipo do time:** dá a linha `Agent` do dono.
- **Tipo que sobe:** grava a rota com o texto simples.
- **No `sprint run`:** tipo que sobe é recusado (R25 c), salvo `stakeholder-request`.
- **`close -Allow`:** leva os comandos aprovados ao `run.ps1 allow`; instalação, rede e push ficam com a sessão, em nome da decisão.
- **Fonte única:** a linha `Agent` (`Get-AgentDispatchText`, `common.ps1`) e a regra de propriedade (`Find-OwnershipRule`) agora valem para o `run.ps1`, a G8 e o `impasse.ps1`.

**C · A G24 em toda sessão principal.** Fora do run, o formulário só sai com a rota do `raise`, e a recusa traz o comando e os tipos que sobem. O `stakeholder-request` só passa com a frase citada presente numa fala do stakeholder no transcrito. Ficam fora o papel, o clone-fonte do plugin e o modo benchmark.

**D · G26 (nova, `stop.ps1`).** Fora da sessão do run, o fim de turno que oferece ação do roteiro ("Quer que eu…?", "Posso…?"; frases em `impasses.json → offerPhrases`) sem rota. `warn` é o padrão (`guards.json → impasses.offerGuard`, só registra) e `enforce` barra; a 3ª vez em 10 min passa.

**E · As falhas do plugin não viram pergunta:**
- `kanban.ps1 -Sprint <n> -Init` gera o quadro da abertura, com a Série, o Registro e as Decisões do time, ou acrescenta a Série que falta. O `run.ps1 next` recusa partir sem a Série e dá o comando.
- `Invoke-GitBegin` troca de branch levando as alterações pendentes, e o git recusa quando não é seguro; o aviso vai ao SM uma vez por run.
- `knowledge.ps1 -Consolidated` apaga o `architect/consolidation.md`.
- A falha do plugin declarada vai a `note.md` como ocorrência.

**F · O registro por trilha, no kanban.**
- **Onde:** `sprints/<n>/team-decisions.jsonl`, ou `fixes/B-<nnn>/` no fix; fora dos dois, o sprint em preparação, que a Planning herda. Uma linha por evento, só acrescentada.
- **Kanban:** a subseção "Decisões do time" no Controle (e no kanban do bloco), mais a linha do Resumo e do `/team-status`.
- **Review:** a seção "Decidido pelo time sem você" (`impasse.ps1 list -Format review`), revertível.

**Regra:** R36 (`working-rules.md` e índice, R1–R36).
**Documentos:** `artifact-ownership.md` e `ownership.json`, o manifesto do `.team-project/`, os modelos do kanban, da Review e da pergunta, o `workflow-sprint.md` (passo 11, consolidação), o `fix-run.md`, os `commands/{sm,po,arc,ux,team}.md`, o `how-to.md`, o `hooks/COVERAGE.md` e o modelo do `guards.json`.

**Testes:**
- `run-check-tests.ps1`, casos v3.66.0: o `raise` em cada saída (dono, já decidido pelo registro e pela §7, `-Distinct`, evidência, só por script, R25 c), o `close` com `-Ref` e `-Allow`, o `list -Format review`, o `owner`, a trilha n+1, o `kanban -Sprint -Init` (novo e reparo), o `-Consolidated`, o `next` sem Série e a branch que leva a alteração ou é recusada pelo git.
- `run-guard-tests.ps1`: a G24 fora do run (com e sem rota, rota usada), o `stakeholder-request` (frase presente e ausente) e a G26 (`warn`, `enforce`, oferta "Posso…?", resposta sem oferta, rota recente, desligada). Os casos de forma da G3 gravam a rota antes; três casos antigos da G24 mudaram de sentido (outra sessão, trilha fix, sem `.active-run`: agora pedem rota).

**Etapa 2 — o run, o portão, o executor e a triagem na mesma matriz:**
- **G · O dono da causa vem da matriz.** A matriz ganha a §1a, causas do 🔺 GAP e do achado do portão (causa → tipo → dono, com o rótulo), e a §1b, papéis (comando e nome curto). Sai o mapa `$ownG` do `run.ps1 done -Result gap` e sai o `$owners` do `gate.ps1`: os dois leem `Resolve-ImpasseOwner`. O `$docOwnerRoles` da consolidação lê o papel pelo nome do dono no `hooks/ownership.json` (`Get-RoleByOwnerName`). A saída do run e do portão não muda (a suíte deles passa igual). O C3 confere a §1a e a §1b contra o JSON e que o dono de cada causa tem papel.
- **G · A rota do script entra no registro.** O `Set-AskRoute` (`lib.ps1`) registra cada rota do `run.ps1` e do `gate.ps1` no `team-decisions.jsonl` da trilha, com o tipo pela rota antiga, e põe o id do impasse na `.ask-route`. O `next` repetido não duplica, e a rota apagada (start, construir, pausa) fecha os impasses que o run abriu. Não recusa nada: a escada do run e do portão continua a dela.
- **H · A tabela "a decisão é dele?" vira exemplos da matriz.** As 25 linhas do `stakeholder-question.md` passam à §6 da matriz, cada uma com o tipo; o modelo fica só com a forma da pergunta. O §6b do `workflow.md`, a escada R25 do `workflow-sprint.md`, o `agents/task-runner.md` (o dono do GAP é o que o `done` imprime, pela matriz) e a triagem do `agents/product-owner.md` (defeito = `proof`, com o relato do stakeholder como evidência; escopo = `scope`; dúvida = `product-rule`) apontam para ela. A G20 aponta a matriz no lugar da tabela.
- **I · O dono antes do bloqueio da G8.** Já entrou na etapa 1 (a mensagem da G8 traz a linha `Agent` do dono, pelo `Find-OwnershipRule`).
- **J · O formulário passa na G3 de primeira.** Em projeto com Identificador remoto, o `raise` de tipo que sobe grava a pendência **dentro** da §7 do README, com o prefixo R34 e o `{subject:}`, e diz com que prefixo a pergunta começa. O `close` marca a pendência `[RESOLVIDO em … — <a decisão>]`.

**Testes (etapa 2):**
- `run-check-tests.ps1`: o dono de cada causa pela matriz e o papel pelo nome do dono; a rota do run registrada uma vez e fechada ao apagar; a pendência R34 gravada na §7 e resolvida pelo `close`, com a pergunta repetida recusada; o C3 com a causa só no JSON.
- `run-guard-tests.ps1`: o `raise` grava a pendência e o formulário com o prefixo passa na G3 e na G24.

**Item K — reuso, centralização e design patterns como standard do Arquiteto (aprovado em 23/11):**
- **Standard:** `standards/implementation-principles.md` ganha o **§4.6** (*Reuse, componentization and centralization*: procurar antes de criar, estender antes de duplicar, uma regra num lugar só, peça usada duas vezes vira compartilhada, o que varia é configuração) e o **§4.7** (*Design patterns*: o padrão vem do problema, com o catálogo Strategy · Adapter/Port · Factory · Observer/Mediator · Template Method · Repository e o que não se faz). O §4.5 ganha "abstração especulativa não é reuso", e o Quadro de Verificação (§7) ganha a linha 24.
- **Perfis de stack:** cada um ganha o exemplo na tecnologia, sem ser normativo: angular NG-8, ionic-capacitor IONIC-4, react RE-8, kotlin-android KA-9, dotnet §12.
- **Plano:** a **§2a. Reuse and patterns** entra no plano pleno (regra 36), com as linhas `reuses:` · `extends:` · `new:` com motivo · `pattern: <Name> — <problem> — <simpler alternative rejected>` · `none:` com motivo.
  - O `plan.ps1` reprova o plano sem a seção ou com uma linha incompleta.
  - Ficam de fora a variante leve e o plano de sprint com o ③ aprovado antes da v3.66.0, inclusive o sprint 7 em curso do projeto piloto.
- **Plano externo:** o roteiro do pacote (`external-plan.md`) ganha a instrução `[reuso]`.
- **Quebra:** `breakdown.md` ganha **Shared parts** (a peça comum nasce numa Task; as outras a citam em `reuses:`).
- **Arquiteto e QA:** `roles/architect/README.md` e `skills.md` §2a apontam para o §4.6 e o §4.7. A frente 2 da QA confere o `reuses:` e o `extends:` contra o diff.

**Pendências da etapa 1, fechadas:**
- **Comandos implicados:** a linha **Comandos implicados:** entra na ficha (`breakdown.md`, regra 10). O comando que a Task exige e o run não libera sozinho vai ao ③, e a aprovação vira `impasse.ps1 close -Allow`.
- **`/team-usage`:** ganha a seção "Impasses (matriz, R36)". Ela traz o registro do sprint (resolvidos, em andamento, subidos, recusados, por tipo) e as recusas da G3 e da G24 e as ofertas vistas pela G26, contadas no `guards.log`. É a medida da meta.
- **Inventário dos formulários:** um caso de guarda por modo que abre formulário legítimo (update, onboarding, brainstorm, ①, sprint 0, prepare, ③, Review, propostas de configuração do close, ajustes do fix plan, `/sec` e decisão estratégica). Cada um declara o impasse do tipo dele e passa na G24 de primeira.
- **G7 com a sequência do GAP (item H):** a matriz ganha, na §1a, a sequência de cada causa: requisito PO → Arquiteto → dev; tela UX → Arquiteto → dev; cenário QA → dev; desenho, aparência e processo Arquiteto → dev. O `run.ps1 done -Result gap` a grava em `.team-project/.gap-route` e a imprime. Com o GAP aberto, a G7 deixa o executor disparar, para aquela Task, só os papéis da sequência e o `operator`. Isso libera o PO e o UX, que eram negados ao executor desde a v3.63, e barra o que sai da sequência. A rota sai quando a Task fecha; o C3 confere a coluna.

**Testes (item K e pendências):**
- `run-check-tests.ps1`: a regra 36 em sprint antigo (n-a), sem a §2a, com `new:` e `pattern:` incompletos, completa, com `none:` e na trilha leve; o `/team-usage` com os impasses.
- `run-guard-tests.ps1`: o inventário, com doze modos; a G7 com a sequência (PO liberado no GAP de requisito, QA fora dela negada, `operator` sempre, outra Task pela regra de antes, GAP técnico ao PO negado, rota vencida).
- `run-check-tests.ps1`: a sequência pela matriz e a rota que sai com a Task.
## v3.65.15 — 2026-11-23
**Branch:** `fix/v3.65.15` a partir de `develop` (`94323fc`, com a v3.65.14 mesclada pelo PR #221)
Origem: o ensaio do kit do benchmark da virada (23/11), antes de qualquer braço. Num app Android nativo, um `.kt` mexido e desfeito (`git checkout`) deixou o `accept` recusando "APK mais velho que o código" a cada rodada. O `assembleDebug` viu as fontes iguais e não regravou o APK, cuja data não mudou. Só saiu apagando o APK. É o laço que a v3.65.12 (item A) queria fechar.

**A · A idade do APK pelo conteúdo vale para caminho com maiúscula** (`lib.ps1` `Get-ContentChangedSince`). As chaves dos arquivos são minúsculas, e iam assim ao `git ls-files`, ao `git status` e ao `git log`. O pathspec do git diferencia maiúsculas mesmo com `core.ignorecase = true`, no Windows. Todo caminho com maiúscula (quase todo `.kt`, `MainActivity.kt`, `Conteiner.kt`) saía como "fora do git", e a data voltava a valer. O caso do garden passou na v3.65.12 porque o arquivo era todo minúsculo (`lista-insumos.component.html`). Agora o pathspec vai como `:(literal,icase)<caminho>`: casa sem distinção de caixa, também com uma pasta que só mudou de grafia, e sem glob (`[`, `*` e `?` no nome).

**Testes:** `run-check-tests.ps1`, caso v3.65.15 (módulo nativo inferido de `build/outputs/apk`, `br/X/Tela.kt` e `Str[1].xml`): fonte com a data nova e o conteúdo do commit → não é app velho; `.kt` mudado → app velho. Suítes: `run-all-tests.ps1` 1223/0; `release.ps1` ok.
## v3.65.14 — 2026-11-23
**Branch:** `fix/v3.65.14` a partir de `develop` (`aa05e6f`, com a v3.65.13 mesclada pelo PR #219) · **Plano:** `melhorias/plano-v3.65.14.md` (itens A a K, aprovados pelo stakeholder em 23/11)
Origem: o `plugin-report.md` do sprint 6 do garden (22/11, plugin 3.65.12), conferido contra o `run-log.md`, o `lessons.md`, o `consumption.md`, as decisões do S6 e o código. A conferência mudou três itens do relatório:
- o "`next` manda construir com o verify vivo" era, na Task mais cara (Q-S6e, 20 M de tokens), uma série de **6 quedas de ambiente seguidas, sem limite**;
- o "cartão × plano" já estava quase todo resolvido na v3.64.0;
- a G5 tinha caminho de exceção e ele funcionou.

Mais o pedido do stakeholder sobre o git do sprint e do fix (J).

**A · A queda de ambiente ganha limite** (`run.ps1 done -Result env`; `Get-EnvDropLimit`, `Read-EnvDiag`, `handoff/<ID>-env.json`):
- Da 3ª queda no bloco em diante (`guards.json → run.envDropsBeforeDiagnosis`, padrão 3), sem reparo e sem dev, o operator diagnostica AMBIENTE × PROVA em `operator/<n>/<ID>-ambiente.md`. PROVA é o teste que estoura o prazo, como o `no message in 120000 ms` do Karma na Q-S6e.
- PROVA vai ao Arquiteto (`/arc question`), que decide o teste ou o prazo no plano.
- O 1º AMBIENTE segue o reparo e zera a contagem.
- O 2º AMBIENTE leva a Task a 🔴 sem reabertura automática, com a rota `ambiente-repetido` e a escolha em texto simples.
- O `done` que volta com o diagnóstico pedido não conta como queda nova, e o diagnóstico de antes do pedido não decide.

**B · O "Vale para" que o script lê** (`lib.ps1` `Read-AppliesTo`, `Get-ScopeTerms`, `Test-PlanTerms`, `Get-ScopeProse`, `Test-EntryApplies`, `Get-SprintDecisions`, `Get-TaskDecisionLines`; `knowledge.ps1`):
- Forma nova `plano: <termo>`: a decisão, o conhecimento ou a armadilha chega à Task cujo plano traz o termo (`plano: prova-cdp.mjs`).
- No fechamento, uma linha em §Achados de processo lista os registros com condição em texto, que não chegam a Task nenhuma. Medido no garden: **26 das 31 decisões do S6** ("toda Task de triagem…", "todo .scn que navega…").
- A repetição "não chegou à Task" traz a proposta pronta: o ID da Task, a pasta comum dos arquivos dela ou `plano:`.
- "portão do S<n>", `todas (…)` e caminhos contam como legíveis.

**C · Em conflito, vale o plano** (cartão do dev, `agents/developer.md` item 12): o cartão e o contrato dizem que, quando o texto padrão e o plano discordam, vale o plano, sem 🔺 GAP só por isso.

**D · A correção do portão prova o que corrige** (`close.ps1` R7-aceite, `run.ps1 done`, `gate.ps1`):
- O cenário que falhou e não é citado em nenhum achado que a Q-S cobre continua reprovando, sem afrouxar nada, com a linha "falharam fora dos achados da <Q-S>".
- O `done` que reprova só por esses cenários vai ao Arquiteto, para tirá-los da **Cenários:** do plano (ficam no portão), e não a outro dev.
- O portão, ao abrir ou emendar a Q-S, diz os cenários citados nos achados.

**E · Task dispensada sai riscada** (`mark.ps1 -To superseded -Decision "<decisão>"`): a linha fica "~~T-…~~ retirada — substituída", que a fila e o portão já pulavam. A estimativa sai do restante e o Registro e o run-log guardam a decisão. Nunca ✅, sem evidência; sem `-Decision`, recusa.

**F · O formulário do fechamento sem ruído** (`knowledge.ps1`):
- O GAP de ambiente que já é ocorrência de plugin não se repete nas propostas de configuração.
- A proposta só aparece quando a decisão cita uma chave de configuração, e traz a chave. Antes eram 12 linhas com o mesmo "rever … (ex.: seedTimeoutSec, timeoutMinutes)".
- O caminho de uma versão do plugin em `runCommands` vira proposta de tirar.

**G · O custo da sessão principal: medido, sem mudança de código.**
- Nas 4 maiores sessões do S6, o contexto parte de cerca de 48 mil e chega a 235 mil em 113 chamadas.
- As saídas de ferramenta somam cerca de 50 mil (`sprint-run.md` 13 mil, as 21 saídas do `next` 8 mil). O custo vem do comprimento da conversa.
- O reinício por teto já existe (`run.sessionContextCap`, 150 mil) e foi usado: 60 sessões no sprint. Ele só age sem agente em voo.
- 380 M dos 398 M da sessão rodaram em haiku 5.5, quase tudo leitura de cache. Os 47,6% em tokens exageram o custo.
- A alavanca que sobra é o teto do projeto, escolha do stakeholder.

**H · Duração legível** (`consumption.ps1` `Format-DurationTotal`): nos totais, de 1 h para cima, `191h48`, e não `11508:59`. As linhas do registro seguem em mm:ss, que os scripts leem.

**I · A contagem R28 por chamador** (`consumption.ps1`): abaixo dos Totais, os reports em `operator/<n>/` × as rodadas do operator chamadas por papel, com a diferença, mais as rodadas chamadas pela sessão (portão, diagnóstico, reconstrução), que gravam na pasta do portão e contam à parte.

**J · O git do sprint e do fix** (pedido do stakeholder; `scripts/checks/git-flow.ps1` novo; `lib.ps1` `Invoke-GitBegin`, `Invoke-GitFinish`, `Get-GitCompareUrl`; `run.ps1 next` e `Save-TaskCommit`; `guards.json → git`):
- O primeiro `next` do run cria `feat/sprint-<n>` a partir da base (`develop`; sem ela, `main`) ou volta a ela. O fix usa `git-flow.ps1 begin` e cria `fix/<id>`.
- Com alteração pendente fora de `.team-project/`, ele não troca e avisa.
- O commit de cada Task traz no corpo o "Feito" do relatório.
- No fechamento, `git-flow.ps1 finish`, rodado pela sessão: commit `docs: …` dos `docsPaths`, `git push -u origin <branch>` e o título e a descrição do PR para a base na tela, com o link de abertura no GitHub e uma cópia em `.team-project/pr/`.
- `git.push: false` só imprime o comando. Projeto sem git: nada muda.

**K · Aviso do arquivo protegido no plano** (`plan.ps1`, linha `protegidos-lint`): o plano que cita lint ou formatação, com "Arquivos protegidos: nenhum" e a configuração da ferramenta em `protectedPaths`, recebe o aviso antes da construção, sem reprovar.

**Fora:** a Q9 (resolvida na v3.65.1) e a prova no aparelho (v3.65.1 a v3.65.13, falta o campo no S7). Também fica de fora o "chegou ao cartão e não foi seguido" (3 repetições), que é obediência do agente.
**Textos:** `workflow-sprint.md` (Git do sprint), `fix-run.md` (Git do bloco), `guards.json` modelo (`git`, `run.envDropsBeforeDiagnosis`), `agents/developer.md`.
**Testes** (`run-check-tests.ps1`, marcados v3.65.14):
- A: 8 casos
- D: 4 casos
- B e F: 4 casos
- J: 8 casos, com repositório e remoto locais
- E: 2 casos
- K: 2 casos
- H: 1 caso
- I: a linha da contagem no caso do consumo existente

---

## v3.65.13 — 2026-11-22
**Branch:** `fix/v3.65.13` a partir de `develop` (`6304464`, com a v3.65.12 mesclada pelo PR #217)
Origem: o sprint 6 do garden, em 22/11, das 15:33 às 16:31. No portão, o SC-142 falhou em `tap estufa.filtro-estado.PERDIDO` com "Position out of bounds" em várias rodadas. O QA trocou o passo duas vezes, uma delas tocando em "TODOS", que caía na mesma falha. O Arquiteto não resolveu. O stakeholder recebeu "o teste não consegue voltar ao topo da lista: como seguir?". A sessão disse que a linguagem de cenário não tinha como voltar, mas os verbos para isso já existiam (sair da aba e voltar). A causa real era o executor: com a lista rolada, a faixa de filtros ficava acima da tela e o "Perdido" à direita dentro dela. O executor rolava a faixa **na horizontal, fora da tela**, e o Chromium recusava o gesto.
**A · O toque rola na ordem certa** (`dom-probe.js` `scroll-plan`, `scroll-pos`, `clipOf`, `find`; `cdp-verbs.js` `scrollOnce`, `intoView`, `pressId`). Com o elemento fora na vertical, a rolagem vertical vem primeiro e a faixa de lado vem depois. O rolador é o mais próximo que aparece na tela e ainda tem para onde ir: a faixa mais alta que ela mesma "rolava" alguns pixels na vertical e não trazia nada. O `scroll-pos` mede o mesmo rolador que o plano escolheu. O recorte usa a área de conteúdo, sem borda nem barra. O toque busca o centro a 12 px da borda: a 3 px, ele caía na barra sobreposta e ia à faixa ("coberto"). A caixa é medida de novo depois de a tela parar de rolar. O meio de gesto que o navegador recusa passa ao seguinte, em vez de derrubar o passo. Quando a rolagem não traz o elemento, a mensagem diz o porquê e o contorno.
**A2 · O mesmo no `uiautomator`** (`android.ps1` `Reach`, `ReachSideways`, `OnScreen`, `Get-ScreenWH`, `Tap`). Antes, o elemento na árvore com o centro fora da tela contava como alcançado, e o toque ia para fora. Agora "alcançado" é o centro dentro da tela (`wm size`); fora só na horizontal, rola a faixa na altura dele. O elemento na árvore que a rolagem não traz falha com "existe, mas a rolagem não o trouxe à tela" e o contorno, sem tocar.
**B · Cada cenário parte da tela inicial** (`accept.ps1` `Invoke-Once`). No Android, o cenário que chega ao primeiro passo de tela sem `launch`, `open` nem `restart` ganha um `launch` antes, como o web, que já abre página nova por cenário. "Voltar ao estado inicial" passa a ter sempre o mesmo sentido.
**C · Causa `executor`** (`lib.ps1` `Causes`, `CauseOrder`, `ConvertTo-Cause`, `CausePlain`; `gate.ps1`). A falha da ferramenta de prova do plugin deixa de ser `scenario`. Vai ao QA, que registra a ocorrência em `.team-project/note.md` (o `/review` leva ao plugin) e contorna no `.scn`.
**D · A escada do portão passa pelo PO** (`gate.ps1`; `lib.ps1` `Get-FindingEscalation`, `Get-FindingResolution`). Do dono da causa vai ao Arquiteto (degrau 1), depois ao **PO (degrau 2)** e só então ao stakeholder (R9). O PO aceita como dívida, manda fazer de outro jeito ou sobe só o que muda o produto, com `**Stakeholder:** <pergunta> — **Muda para o usuário:** <o que muda>` no `gate/<ID>.md`. Sem o que muda para o usuário, não há formulário. O Arquiteto e o dono não perguntam ao stakeholder: a decisão de produto vai em `**Para o PO:**`. O `Get-FindingResolution` passa a ler a última linha `**Resolution:**` (quem resolve depois acrescenta), e a pergunta do PO sem resposta faz a resolução anterior deixar de valer. Com a falha nova, o degrau 2 também recomeça.
**E · Contornos antes de "não há como"** (`gate.ps1`, prompts do QA e do Arquiteto). Em ordem: a captura; voltar a tela ao estado inicial (`restart`, `back`, outra aba e volta); reordenar ou dividir o cenário; `seed`. Quem disser que a linguagem não permite cita os verbos de `scenario-language.md` que conferiu.
**Regras e guias:** `scenario-language.md` (o `tap`, "na tela", cada cenário parte da tela inicial, falha do executor), `stakeholder-question.md` (o degrau 2 e a linha do passo de teste), R9 em `working-rules.md`, `sprint-run.md` (a escada do portão), `agents/quality-assurance.md`, `agents/product-owner.md`, `roles/quality-assurance/README.md` e `templates/sprint-validation.md` (a causa `executor`).
**Testes:** paridade (`parity.js`) com a tela que rola e a faixa de filtros no topo: PAR-25 (o último filtro com a faixa acima da tela) e PAR-26 (o primeiro filtro). Antes da correção, os dois e o PAR-08 davam "Position out of bounds"; depois, 26/26 em 4 rodadas seguidas (o lado web, sem Playwright nesta máquina, NÃO EXECUTADO). `run-check-tests.ps1`: o toque do `uiautomator` (rola a tela e depois a faixa, falha sem tocar, sem `wm size` vale a árvore); a escada (PO depois do Arquiteto, pergunta sem "Muda para o usuário" barrada, pergunta com ele vira formulário, respondida não volta, depois do PO o formulário, a falha nova zera o degrau 2); a causa `executor`.
## v3.65.12 — 2026-11-22
**Branch:** `fix/v3.65.12` a partir de `develop` (`3ba569a`, com a v3.65.11 mesclada pelo PR #215)
Origem: o sprint 6 do garden, em 22/11, das 08:18 às 08:35. O aceite do portão recusou o APK da Q-S6k como mais velho que o código, porque o `lista-insumos.component.html` tinha a data de 02:18. O conteúdo desse arquivo era o do commit `d713885` (21/11 00:14), anterior ao APK. O build estava certo: duas reconstruções deram os mesmos bytes, porque as fontes eram as mesmas. O operator devolveu "mesmo hash" sem repetir o aceite. Com o `result.json` igual, o portão pediu a mesma reconstrução de novo. Então a sessão pausou o run por conta própria, e o run-log registrou isso como "pedido do stakeholder". Ela levou ao stakeholder um relatório de cache, volume do Docker e SHA256 sem escolha. Mais tarde, descobriu sozinha que o app estava certo e ainda perguntou se seguia.
**A · A idade do APK pelo conteúdo** (`lib.ps1` `Get-ContentChangedSince`, `Get-ApkStaleness`). Das fontes com data posterior ao APK, contam só as que o git diz que mudaram depois dele: alterada na cópia de trabalho, não rastreada, ou num commit posterior. A fonte ignorada pelo git e o projeto sem git seguem pela data. No garden, o APK da Q-S6k passa, e o da Q-S6f (de antes do commit de 21/11) continua recusado.
**B · Fim do laço de reconstrução** (`gate.ps1`, `gate.json → staleApp.asked/arc`). O portão guarda o aceite cuja reconstrução já pediu. O mesmo aceite no `next` seguinte, ou uma nova recusa depois do pedido, vai ao **Arquiteto** (`/arc question`), e não ao operator de novo nem ao stakeholder. Ele acha a causa no caminho da fonte ao APK, conserta o ambiente do build, gera, instala e repete o aceite. O stakeholder só entra se o aceite continuar recusado depois dele, com uma escolha em palavras simples. O prompt do operator passa a mandar repetir o aceite mesmo com o hash igual, porque quem decide se o app é velho é o accept.
**B2 · O Arquiteto confere primeiro se a recusa procede** (`gate.ps1`; `lib.ps1` `Get-ApkAttest`; `accept.ps1`). O prompt traz o APK local e o hash dele. Antes de procurar defeito no build, o Arquiteto vê pelo git se o conteúdo que entra no app mudou depois do APK. Se não mudou, a recusa é alarme falso da conferência do plugin. Ele grava `.team-project/apk-attest.json` (hash, by, why, at), acrescenta o defeito do plugin a `.team-project/note.md` (o `/review` o leva ao plugin) e repete o aceite. O accept segue com o app atestado e o mostra como "conferido pelo Arquiteto" no `result.md`. A atestação vale só para aqueles bytes (build novo, conferência normal) e só com a prova (`why`). Nos dois casos, nada vai ao stakeholder.
**C · Pausa só do stakeholder** (`run.ps1 pause`). Sem `-Because` (o pedido dele), a pausa é recusada (exit 2) e o `.active-run` fica. A mensagem manda o problema técnico ao `run.ps1 next`. O run-log não grava mais "pedido do stakeholder" por padrão.
**D · Quem decide** (`stakeholder-question.md`). Ganhou a linha do build com o mesmo APK ("o app está certo, sigo?", "investigar a geração"): operator, depois Arquiteto, sem pausa nem pergunta.
**Testes** (`run-check-tests.ps1`): idade pelo conteúdo (só a data, conteúdo mudado, arquivo novo); as duas sequências do portão (o mesmo aceite e o aceite novo: operator → Arquiteto → stakeholder em texto simples); `pause` sem `-Because` recusado.

## v3.65.11 — 2026-11-22
**Branch:** `fix/v3.65.11` a partir de `develop` (`35caac7`, com a v3.65.10 mesclada pelo PR #213)
Origem: o sprint 6 do garden, de 21/11 21:13 a 22/11 02:21. O aceite do portão rodou com o app `apk:731dfab5b3fd`, de antes da correção da Q-S6h. As correções Q-S6i, j e k não mudaram a produção (`prod:f564a31bd676` nas quatro rodadas) e cada uma provou o SC-161 com o app novo (`apk:eb971aea13b1`). Mesmo assim, o QA julgou a mesma rodada das 21:13 três vezes (rodadas 13 a 15), e o script pediu uma quarta correção. A sessão discordou e perguntou ao stakeholder em texto, com hash, `exit 4` e nome de arquivo. Ele respondeu "não entendi nada". Nada daquilo era decisão dele.
**A · O portão mede de novo quando o app mudou** (`gate.ps1`). Com a mesma produção, uma correção fechada que passou um cenário que falhou no aceite do portão:
- com outro app, e a correção mais nova: a medição é velha, e o operator repete o aceite (`-Resume`), sem correção nova, sem QA e sem formulário;
- com outro app, e o portão mais novo: o aparelho não tem o app provado, e vale o caminho do app velho (v3.65.10: reconstruir e reinstalar, e o stakeholder só na 2ª vez);
- com o mesmo app (**B**): é contradição, não código. O Arquiteto decide a causa uma vez (`/arc question`, degrau 1), antes de uma rodada do QA sobre a mesma prova e antes de outra Q-S.
**C · O APK declarado, inferido do disco** (`lib.ps1` `Find-ApkCandidate`, `Get-ApkCandidateText`; `run.ps1`, `gate.ps1`, `team-update.md` passo 7q). Sem `targets.android.apk` e com uma pasta só de APKs fora de `node_modules`, o plugin dá a declaração: a máscara do nome e, no app híbrido, a pasta `src/` e o `capacitor.config`. Antes de medir o aceite, o portão manda a sessão gravá-la, sem formulário e dizendo como desfazer. O `next` faz o mesmo antes de construir uma Task com cenários, e o `/team update` também (7q). O formulário fica só para APKs em várias pastas. No garden, a inferência dá `"apk": "source/dist/garden-management-*.apk", "apkSources": ["source/src", "source/capacitor.config.ts"]`.
**D · Pergunta escrita barrada** (`hooks/stop.ps1`, G20). Durante o run, o fim de turno da sessão que o conduz fica barrado quando a última fala termina em pergunta ou pede a escolha, sem rota ao stakeholder nos últimos 15 min. A mensagem manda conferir "a decisão é dele?": discordar do `next`, reinstalar o app ou repetir o aceite vão ao Arquiteto ou ao operator.
**E · Linguagem do processo recusada no formulário** (`hooks/pre-tool.ps1`, G3). A G3 recusa, na pergunta e nas opções, código de versão, ID interno, nome de arquivo, comando, código de saída, nome de regra ou guarda e papel interno. O prefixo R34 fica de fora.
**F · O texto simples pronto** (`lib.ps1` `Add-AskRoutePlain`, `run.ps1` `Say`). A rota ao stakeholder leva a linha PARA O STAKEHOLDER (`.ask-route → plain`), e o `next` diz que o formulário parte dela.
**G · Prova velha na tabela do QA** (`roles/quality-assurance/README.md`, `sprint-validation.md`, prompts do portão). Antes de julgar, o QA confere se o app do aceite é o que a correção provou. Se não for, o achado é `environment` com "prova velha", e o portão mede de novo. Nas rodadas 14 e 15, o QA escreveu isso só no texto do veredito, que o script não lê, e manteve `code`.
**H · Revisão do processo de QA — rodadas que repetiam a mesma prova** (`gate.ps1`, `gate.json → noop`, `roles/quality-assurance/README.md`):
- **Correção que fechou sem mudar nada.** Se a árvore é a mesma da medição do portão e uma Q-S fechou depois dela, a falha pode não se reproduzir. O operator mede de novo uma vez por Q-S: com o mesmo app, o `-Resume` só repete o que falhou. A Q-S6i fechou assim, com a árvore `e20d96b` da medição das 21:13.
- **Correção que não mudou a produção nem os cenários.** Se a única novidade é essa Q-S fechada e a prova é a mesma da última rodada, o achado de cenário (que cita `SC-<n>`) vai ao Arquiteto uma vez (`/arc question`, chave `<ID>/semprova`), e não a uma rodada do QA que julgaria a mesma captura. É o caso da rodada 14, sobre a Q-S6j, que só acrescentou um teste de spec.
- **A rodada focada lê o resumo.** O portão grava `proof/S<n>/round-<k>/abertos.md`, com os achados abertos, as resoluções dos donos e o último veredito, e o QA lê esse arquivo, não o `validation.md` inteiro. No garden, cada uma das 15 rodadas abriu uma instância nova sobre as 324 linhas do arquivo.
**Documentos:** `stakeholder-question.md` (quatro linhas novas em "a decisão é dele?": aparelho e app são do operator, repetir o aceite é do roteiro, discordar do `next` é do Arquiteto, o APK declarado é do roteiro; e o ponto de partida do texto), `hooks/COVERAGE.md`, `team-update.md` 7q.
Casos em `run-check-tests.ps1` e `run-guard-tests.ps1` (marcados v3.65.11).

## v3.65.10 — 2026-11-21
**Branch:** `fix/v3.65.10` a partir de `develop` (`e5fedf7`)
Origem: relato do sprint 6 do garden sobre o SC-161 ("tag não encontrada: manejo-semeio.insumos.unidade"). O operator classificou como APP e abriu a Q-S6i. O Arquiteto achou outra causa: o app no aparelho era o APK da Q-S6f (`apk:731dfab5b3fd` em todas as rodadas de 6 a 12), e o id entrou no código depois dele (`9a2c2e2`). O `guards.json` não declara `targets.android.apk`. Sem APK local, o accept não instalava nem conferia nada e também não avisava. Assim, várias rodadas de correção rodaram sobre o app antigo, e a Q-S6h passou a ✅ sem a mudança no aparelho.
**A · App velho reconhecido sem depender de declaração** (`lib.ps1` `Get-InstalledAppStaleness`, `accept.ps1` `Test-AcceptFresh`).
- O accept olha as rodadas anteriores (`.team-project/accept/**/result.json`) e pega a mais antiga com a mesma identidade do app instalado (o hash do `base.apk`). Se o código do app mudou desde a árvore dessa rodada (`git diff-tree`), o accept recusa com exit 2 e grava `staleApp` no `result.json`, sem rodar cenários.
- Contam os arquivos de produção (sem teste e sem `quality.toolingPaths`). Com `apkSources` declarado, contam só eles. Com o APK em `<módulo>/build/outputs`, conta só o módulo.
- Um APK local mais novo que todas essas mudanças foi reconstruído e deu os mesmos bytes, então não é tratado como app velho.
**B · Aviso no lugar do silêncio** (`Get-ApkDeclarationNote`). Com `targets.android` e sem APK local, o aviso pede `targets.android.apk` e `apkSources`. Se a máscara de `apk` não casa nenhum arquivo, o aviso diz isso. Ele aparece no accept, no `verify full`, no `next` ao construir uma Task com cenários e no portão antes de medir o aceite.
**C · Elemento ausente só vira APP com o app conferido** (`result.json → fresh`, `Read-AcceptDiagnosis`, `run.ps1 done`, `operator.md` regra 9).
- O `result.json` e o `result.md` passam a levar o app instalado, o APK local (caminho, hash, data) e se o frescor foi conferido. Conferido quer dizer que o APK local foi comparado com as fontes e que é ele que está no aparelho.
- Um APP sem frescor conferido vale como PLANO, com o Arquiteto e o motivo "build não conferido". Isso vale no portão e no `done -Result gap|env`. O prompt do diagnóstico pede a linha `App: · build: · frescor:`.
**D · Cópia de sobra não conta como build novo** (`Get-ApkTwin`). O APK igual byte a byte a uma cópia mais velha na mesma pasta é tratado como sobra de um build anterior: a idade dele passa a ser a da cópia, e o accept e o `verify full` avisam.
**Portão** (`gate.ps1`, `gate.json → staleApp`). Com a rodada recusada, o operator reconstrói pelo build que o projeto declara, confere se o hash mudou, instala e repete o aceite. Se o mesmo app for recusado de novo depois desse pedido, o caso vai ao stakeholder.
Casos em `run-check-tests.ps1` (marcados v3.65.10).

## v3.65.9 — 2026-11-21
**Branch:** `fix/v3.65.9` a partir de `fix/v3.65.8` (`d9183d3`, ainda sem merge)
Origem: revisão das 8 interrupções do stakeholder no garden em 21/11. Só 2 eram decisões dele (atualizar o plugin; o zip com dados fora do git). As outras vinham de quatro lacunas do processo. A quinta (a medição viva) foi resolvida na v3.65.8.
**L1 · O contador do dono no portão** (`gate.ps1`, `gate.json`). Às 19:44, o S6-F10 e o S6-F15 foram ao stakeholder com `routed` 4, mas o QA tinha sido disparado de verdade duas vezes. Cada rodada tinha caído num ponto diferente (a abertura do app, depois um passo que faltava). O mesmo tinha acontecido às 03:54.
- O contador conta **disparos**: a mesma rodada do `validation.md` com a mesma resolução é o mesmo disparo, e o `next` repetido (pela G20, pelo `wait` ou pelo `/clear`) não soma (`gate.json → routedAt`). Vale também para a parte do `.scn` (`<ID>/scn`).
- Ele conta **repetição**, não progresso: a falha dos cenários citados no achado (status e detalhe do passo, no `result.json` do aceite) que mudou desde o disparo anterior zera a conta para 1 (`routedFail`).
- Esgotado o dono, vai ao **Arquiteto (degrau 1)**, uma vez por achado e com o histórico das resoluções e o diagnóstico (`escalated`). O formulário só abre se o achado voltar na mesma falha depois da decisão dele. Achado de desenho ou de requisito vai direto, como antes: o dono já é o degrau 1.
**L3 · O `quality.ps1` pelo `detach`** (`hooks/pre-tool.ps1`, `gate.ps1`). Às 19:18, a G14 negou ao operator o `detach.ps1` com o `quality.ps1` entre aspas escapadas por crase. Ele rodou o `quality.ps1` direto e a medição ficou órfã.
- A G14 entende o escape por crase dentro de aspas duplas.
- O comando de dentro do `detach` herda as variáveis do de fora e continua conferido trecho a trecho.
- O prompt do portão manda rodar o `quality.ps1` pelo `detach.ps1`, com exit 3 = chamar o mesmo comando de novo.
**L4 · Defeito do plugin não vira pergunta** (`stakeholder-question.md`, "a decisão é dele?"). Três casos novos: a medição que ainda roda (esperar é o padrão); a causa que é um padrão do próprio plugin, como o `readyExpr` das 08:50 às 17:30 (vai ao `note.md` e segue com o padrão novo); e o achado de cenário que voltou (QA, depois o Arquiteto).
**L5 · O update não pergunta sobre o que o plugin escreveu** (`team-update.md` 7p e §8, manifesto em `deliverables/team-project/README.md`).
- O trecho `readyState === 'complete'`, que o plugin sugeriu na v3.62.0, é trocado sem formulário, só ele, com aviso e o modo de desfazer.
- A §8 do README ("Como usar o time") é substituída sem formulário quando está igual à do modelo da versão instalada. Editada pelo time, é conflito.
- O manifesto ganha a classe "texto do plugin".

Testes:
- `run-check-tests.ps1`, 5 casos da L1: o `next` repetido conta um disparo; mesma falha → 2º disparo; 3ª vez → Arquiteto (o `next` repetido reimprime o Arquiteto); voltou depois dele → formulário; a falha mudou de passo → a conta volta a 1.
- `run-check-tests.ps1`: o caso do portão que mede passa a exigir o `detach` no prompt.
- `run-guard-tests.ps1`, 3 casos da G14: o comando do garden passa; `git push` escapado é negado; script fora do plugin escapado é negado.
- O caso `v3.53.2: OCUPADO com -WaitBusySeconds` falhava nas rodadas completas: a rodada viva durava 7 s e, com 8 blocos em paralelo, o `verify` subia depois dela. Ela passa a durar 20 s.

Suíte completa: 1147/1148 antes do ajuste (a falha era só esse caso); depois dele, o caso, os da v3.65.9 e a suíte de guardas inteira: 460/0.

## v3.65.8 — 2026-11-21
**Branch:** `fix/v3.65.8` a partir de `develop` (`fc33307`, PR #207)
Origem: portão do sprint 6 do garden, 19:18 → 19:32. O `quality.ps1` do portão rodava, e o `run.ps1 next` mandou o operator medir de novo, porque só olhava o `result.json`. A sonda `wait` respondeu "terminou" porque a espera não tinha Task, e a G20 barrou o fim do turno. Sem saída que a G20 aceitasse, a sessão perguntou ao stakeholder se esperava a medição terminar. Ela terminou sozinha. Estado de processo (rodando, terminou, travou) tem resposta do `next`, e o stakeholder só entra na segunda vez em que a medição trava.
**A trava da qualidade** (`quality.ps1`): uma medição por ID de cada vez, em `quality/<seg>/<ID>/quality.lock` (PID, hora de criação, início). A segunda chamada sai com exit 5 e a linha "em uso por", que o prompt do operator já manda devolver sem repetir. `-Kill` encerra a medição viva e a árvore dela e apaga a trava. A trava sai em toda saída do script.
**O portão espera a medição viva** (`gate.ps1`): antes de mandar medir, o portão lê o `Get-TaskWait` do `S<n>`: `verify.lock`, `quality.lock` e o `.target-lock` do accept. Medição viva e andando → `PRÓXIMA AÇÃO: esperar`, com a linha do watcher e a decisão `esperar` gravada, que a G20 aceita. POSSÍVEL TRAVAMENTO na 1ª vez → encerrar só a medição (`-Kill`) e rodar o `next`, sem formulário (regra 5; contador em `gate.json → stall`). Na 2ª vez → formulário, pela rota `travamento`.
**A sonda enxerga o portão** (`lib.ps1` `Get-TaskWait`, `run.ps1 wait`): com a espera gravada no `S<n>`, o `wait` acha a trava da qualidade e responde `vivo` ou `POSSÍVEL TRAVAMENTO`. Sem espera e com ação `agir` pendente, a linha diz "o último next mandou agir, não esperar", em vez de só "terminou".
Textos: `sprint-run.md` §Protocolo de espera ("Estado de processo não vai ao stakeholder") e `hooks/COVERAGE.md` (§v3.65.8).
Testes (`run-check-tests.ps1`, marcados v3.65.8): 7 casos da medição:
- qualidade viva: esperar, a sonda diz vivo e não há operator nem formulário;
- segunda chamada do `quality.ps1`: exit 5, e a trava fica;
- 1º travamento: encerrar e retomar, sem formulário;
- 2º travamento: formulário, pela rota `travamento`;
- `-Kill`: encerra a medição e apaga a trava;
- sem medição viva: o portão volta a medir;
- a medição que termina solta a própria trava.

Mais 3 casos de contrato: verify, accept e quality do sprint em voo, cada um → esperar, sem operator por cima e sem formulário.

## v3.65.7 — 2026-11-21
**Branch:** `fix/v3.65.7` a partir de `fix/v3.65.6` (`2aec342`, mesclada em `develop` pelo PR #205)
Origem: portão do sprint 6 do garden. Às 7:56, o `run.ps1 next` mandou o operator medir de novo o aceite com `-Resume`. A sessão escreveu o aviso ao stakeholder ("Revisão final: medindo de novo…") e encerrou o turno sem disparar o agente. O time ficou parado até 8:34, quando o stakeholder perguntou "como estamos". A G20 existe para barrar esse fim de turno, mas só olhava a fila de Tasks. No portão, todas estavam ✅: sem Task elegível, ela liberava calada, sem linha no `guards.log`.
**A ação pendente do `next`** (`run.ps1`, `Get-AgentLine`): o `next` que imprime a linha `Agent:` grava `.team-project/.next-verdict` com a ação `agir` e o motivo `disparar team:<papel> — <PRÓXIMA AÇÃO>`. O ponto é único e cobre todos os disparos do `next`: fila, portão, consolidação e Review. Uma decisão "esperar" ou "reiniciar" gravada depois, no mesmo `next`, a substitui. O `next` seguinte apaga a decisão no começo, como antes.
**A G20 lê a ação** (`hooks/stop.ps1`): com `agir` e nenhum agente desta sessão em voo, ela barra o fim do turno, com ou sem Task elegível. A mensagem traz a ação: dispare o agente que o `next` imprimiu ou, se ele já voltou, rode o `next`. A rota ao stakeholder (`.ask-route`) gravada no mesmo instante da ação ou depois dela libera. O alívio de 3 bloqueios em 10 min continua valendo. A liberação por "nenhuma Task elegível" passa a deixar linha no `guards.log`.
Textos: `sprint-run.md` §Disparo ("escrever o aviso não é disparar") e `hooks/COVERAGE.md` (G20, §v3.65.7).
Testes: 6 casos da G20:
- sem Task elegível e sem ação pendente: libera, com a linha no log;
- ação pendente do portão sem agente: barra, com a ação;
- com o agente em voo: libera;
- com o agente de volta: barra até o `next`;
- com a rota ao stakeholder mais nova que a ação: libera;
- com a rota ao stakeholder mais velha que a ação: barra.

Mais 1 caso do `next`: a medição do portão grava `agir` com o operator e a `PRÓXIMA AÇÃO`.

---

## v3.65.6 — 2026-11-21
**Branch:** `fix/v3.65.6` a partir de `develop` (`3273e6a`, v3.65.5 mesclada)
Origem: portão do sprint 6 do garden. Três cenários do aparelho (SC-161 e mais dois) pararam na abertura com "o app não ficou pronto em 30 s", e as capturas mostravam a tela pronta. As rodadas 10 e 11 terminaram sem diagnóstico, e a primeira pergunta ao stakeholder recomendou dar mais tempo. Medido no emulador, numa sonda pelo DevTools da WebView: a abertura normal falhou 6 de 6 vezes, com `readyState: interactive`, as fontes em `loading`, o `ion-app` hidratado e o splash fora. Com as fontes do Google bloqueadas, ficou pronta 3 de 3 vezes em 2,5 a 3 s. O pedido a `fonts.gstatic.com` ficava pendente, sem terminar nem dar erro, e o `readyState` nunca chegava a `complete`.
**A prontidão padrão é o DOM lido** (`cdp-verbs.js`, `android.ps1`): o padrão do `readyExpr` passa de `document.readyState === 'complete'` a `document.readyState !== 'loading'`. O `complete` só é verdadeiro quando todo recurso da página terminou, e isso inclui fonte, imagem e endereço de fora. Era uma condição de rede, e não do app. Quem diz que o app está pronto é o sinal dele, no `readyExpr` do projeto. O exemplo do guia do Ionic, que o garden copiou, e o modelo do `guards.json` saem do `complete`.
**O retrato da página quando a prontidão estoura** (`cdp-verbs.js`, `readyDiag` e `splitAnd`): a falha traz:
- a parte do `readyExpr` que ficou falsa, das partes ligadas por `&&` no nível de fora;
- o `readyState`;
- o estado das fontes e as famílias que ainda carregam;
- os endereços de outra origem que não terminaram (o `src` das `@font-face` que carregam, imagem incompleta, folha de estilo sem regra).

Antes, a mensagem só trazia a expressão inteira e a URL.
**`/team update` propõe a troca** (`team-update.md`, passo 7p): o projeto com `readyState === 'complete'` no `readyExpr` recebe a proposta por formulário, e nada é gravado sem aprovação. Projeto sem `readyExpr` declarado ganha o padrão novo sozinho.
Fica para o garden, decisão do Arquiteto do projeto: o `index.html` carrega as fontes do Google, e a regra do projeto é funcionar offline.
Fica para depois: o executor `web` (`web-runner.js`) abre a página com `waitUntil: 'networkidle'`, e um pedido de fora que não termina o seguraria do mesmo jeito.
Textos: `scenario-language.md` §3 (a prontidão é sinal do app, não da rede, e o retrato da falha), guia do Ionic/Capacitor (IONIC-3), `guards.json` modelo.
Testes: `parity.js --ready`, sobre a página `fixtures/parity/pendente.html`, com uma fonte de outra origem que o teste segura pelo `Fetch` e nunca entrega. O padrão passa; o `complete` estoura e a mensagem aponta só a parte do `readyState`, as fontes `loading` e o host. Também as partes por `&&` respeitando parênteses, colchetes e textos. O CD5 passa a esperar o padrão novo.

---

## v3.65.5 — 2026-11-21
**Branch:** `fix/v3.65.5` a partir de `develop` (`55970c1`, v3.65.4 mesclada)
Origem: portão do sprint 6 do garden. Três rodadas focadas (8, 9 e 10) julgaram os mesmos três achados (S6-F7, S6-F10, S6-F15) sem que nenhum `.scn` mudasse, e a sessão só parou na terceira, para perguntar ao stakeholder. Os ajustes dos cenários estavam descritos nas resoluções e no `validation.md`, mas nenhuma rota do portão os mandava aplicar.
**A resolução vale até a rodada seguinte** (`gate.ps1`): o achado que segue `open` num `validation.md` mais novo que o `gate/<ID>.md` volta ao dono. A resolução anterior vai no prompt ("não se sustentou… corrija de outro jeito"), e o disparo conta para o limite de 2, que leva ao stakeholder. Antes, o `done` do S6-F7 (o `open` da rota repetido com `wait 3`), desmentido pela rodada 9, segurava o achado para sempre.
**A metade do teste depois da `Q-S`** (`gate.ps1`; `lib.ps1`, `Get-FindingScenarioPart`): a resolução `code` que também muda o `.scn` passa a ter a linha `**Scenario:** <SC e o que muda>`. Sem ela, conta o texto que manda o QA mexer num `SC-<n>` ou num `.scn`, como no S6-F10 ("o QA troca nos SC-264 e SC-265…") e no S6-F15 ("depois o QA acrescenta ao SC-161…"). Com as `Q-S` que cobrem o achado fechadas, o QA aplica essa parte antes da rodada nova e grava `**Scenario applied:**`. Enquanto ela falta, a resolução não conta como desmentida: a rodada testou só a metade da correção.
**Sem mudança, sem rodada** (`gate.ps1`): "Q-S fechada" só pede rodada focada uma vez. O `gate.json` guarda em `judged.qs` as `Q-S` que cada rodada já julgou; sem a lista (o `gate.json` de antes desta versão), vale o `delivery/<Q-S>.md` mais velho que o `validation.md`. Antes, toda `Q-S` ✅ que cobria um achado aberto contava como novidade em toda chamada do `next`, e foi isso que abriu as rodadas 9 e 10. O achado `code` que segue aberto depois da rodada que já julgou a `Q-S` vai a uma correção nova.
Medido no garden (só leitura): o S6-F7 volta ao QA com a resolução desmentida; o S6-F10 (`Q-S6f`) e o S6-F15 (`Q-S6h`) vão à rota da metade do teste.
Textos: `sprint-validation.md` (resolução do dono) e `sprint-run.md` (passos 5 e 6 do portão).
Testes: 7 casos. Cobrem o `done` desmentido que volta ao QA, a metade do `.scn` pendente que vai ao QA antes da rodada, o `code` puro com a `Q-S` já julgada que pede correção nova, o `code` com o `.scn` aplicado e desmentido que volta ao Arquiteto, a `Q-S` fora e dentro de `judged.qs`, e o `gate.json` sem `judged.qs` com o `delivery` antigo.

---

## v3.65.4 — 2026-11-20
**Branch:** `fix/v3.65.4` a partir de `develop` (`fb9aa45`, v3.65.3 mesclada)
Origem: a brecha que a v3.65.3 deixou na regra 34. Ela confere a própria linha `**Aceite:**`. Um plano **sem** a linha, com cenários, que cita uma decisão do sprint mandando provar por script do projeto ficava calado, e o `close.ps1` exigiria o `accept.ps1` padrão. A Q-S6g do garden só não caiu aqui porque tinha a linha.
**A decisão do sprint que muda o aceite precisa da linha no plano** (`plan.ps1`, regra 34; `lib.ps1`, `Get-AcceptDecisionHits`): o plano sem `**Aceite:**`, com cenários e sem frase de dispensa no próprio texto, agora é conferido contra as decisões do sprint que chegam a ele. Chegam as citadas em **Decisões:** e as que têm a Task no **Vale para**; um "todas" sozinho não basta, porque é regra condicional. A decisão conta quando prova os cenários por um script que não é do plugin, com frase de prova no título ou no corpo ("se provam pelo", "provado pelo", "prova pelo", "prova cruzada", "executor do projeto"), ou quando dispensa o aceite. Nesse caso o plano reprova e aponta as três formas da linha. Medido no garden: nas decisões dos sprints 5 e 6, o critério pega a D-5 e a D-24 do S5 e a D-31 do S6, todas de prova por script do projeto, e nenhuma decisão que só cita o `capturar.mjs`, o `karma.conf.js` ou um script do plugin. Nos 46 planos sem a linha e com cenários, reprova só a T-042 do sprint 5, que cita a D-5 e a D-24 e é o mesmo caso da Q-S6g, um sprint antes.
Textos: `implementation-plan.md` (regra 34) e `technical-decision.md`.
Testes: 3 casos da regra 34 (decisão citada de prova por script e decisão com a Task no Vale para que dispensa o aceite: reprova; com `**Aceite:** comando`: ok; decisão "todas" não citada e decisão que só cita o `accept.ps1`: n-a).

---

## v3.65.3 — 2026-11-20
**Branch:** `fix/v3.65.3` a partir de `develop` (`c79d91c`, v3.65.2 mesclada)
Origem: SC-161, SC-122 e SC-147 do aceite do sprint 6 do garden. As três falhas foram dadas como defeito do app ("sem campo editável" e "a rolagem não o trouxe à tela"), com o elemento visível na captura. O portão travou a Task porque a decisão de provar por outro caminho não estava no plano.
**Ancestral pela árvore composta** (`dom-probe.js`, `up`): o executor subia pelo pai de luz. Num conteúdo projetado por `<slot>`, ele pulava o rolador e os recortes que ficam no shadow root do host (no Ionic, `ion-content` → `slot` → `.inner-scroll`). Com isso, o plano de rolagem escolhia o documento, que não rola, e media a posição dele: o gesto rolava a tela, a posição medida não mudava, e o executor desistia com a tela já rolada. Agora o pai é o `assignedSlot`, depois o pai, depois o host. Medido no aparelho do garden, a tela Novo Manejo: `upChain` ia de `form` direto a `ion-content`, e a cadeia composta passa por `slot > div.inner-scroll`.
**Filhos pelo acessor nativo** (`dom-probe.js`, `kidsOf`): o Stencil "scoped" (o `ion-input` do Ionic) troca `children` e `childNodes` no protótipo do componente para devolver só o conteúdo projetado. O `<input>` desenhado pelo componente sumia da leitura: `children` dava 0, e o acessor de `Element.prototype` dava 1. A busca do editável, a caixa por filhos, a leitura do valor e o `find-text` passam a usar o acessor de `Element.prototype`.
**Prova no aparelho** (emulador do garden, com o `cdp-verbs.js` desta entrega): o `type manejo-semeio.insumos.qtde = 2` com o campo fora da tela rola, digita e confere (SC-161 até a linha do insumo com "2"), o `tap semeio.registrar-manejo` passa (SC-122) e o `type semeio.obs` passa (SC-147). Com o executor antigo, o mesmo `type` dava "a rolagem não o trouxe à tela".
**O toque espera a rolagem parar e confere o clique** (`cdp-verbs.js`, `dom-probe.js`; garden SC-204, S6-F5): reproduzido no aparelho com uma sonda de eventos. Um toque em DESCANSANDO teve `pointerdown` e `touchend` no alvo, sem cancelamento, e nenhum `click`. A faixa ainda rolava: o último `scroll` veio 27 ms depois do `touchend`. O passo dava ok pelo `pointerdown`, e o `assert` seguinte falhava. A caixa do alvo para antes da rolagem quando o rolador bate na borda, e por isso a espera da v3.65.1 (caixa igual em duas leituras) não bastava. Agora o toque espera 250 ms sem nenhum evento de `scroll` (até 2 s) e confere o `click`. Toque que chegou, terminou sem o app cancelar e não virou clique, com o elemento ainda na página, é repetido uma vez; o segundo sem clique é FALHOU com o motivo. O app que cancela o clique (`preventDefault` no fim do toque) e o elemento que sai da página no toque contam como antes, sem repetir: assim não se repete uma ação que o app já fez. Prova no aparelho: o SC-204 inteiro três vezes, com as três fontes, deu 45 toques com clique e os asserts certos.
**`font-scale` espera a página nova** (`android.ps1`, `Set-AndroidFontScale`): no app que não trata a troca de fonte, o Android recria a tela e a WebView carrega outra página. Medido no garden: a página velha ainda respondia o `readyExpr` como pronta por 1,1 a 1,3 s depois do comando, e o passo esperava 0,8 s. O `ready` do accept podia passar na página velha, e o toque seguinte caía no splash ("coberto por div#boot-splash"). O SC-243 se defendia com `wait 3`; o SC-204 não tinha esse `wait`. Agora, com o valor mudado e o DevTools ligado, o passo espera até 3 s a lista de páginas do `/json` mudar. Valor igual ao atual, ou sem DevTools (`uiautomator`), segue como antes. O valor vai com ponto decimal em qualquer cultura.
**O aceite por outro executor não passa como `roda`** (`plan.ps1`, regra 34; garden Q-S6g): a Task travou no portão porque a D-31 mandou provar o SC-122, o SC-147 e o SC-161 pelo `prova-cdp.mjs` e o plano escreveu `**Aceite:** roda — … pelo executor do projeto (\`prova-cdp.mjs …\`)`. O `close.ps1` leu "roda" e exigiu o resultado do `accept.ps1` padrão. Agora o `roda` que cita script do projeto reprova como o `não roda` já reprovava, e aponta `**Aceite:** comando — \`<cmd com {scn} e {out}>\``. A linha fora das três formas (`roda`, `não roda`, `comando`) também reprova, com as formas. Medido nos 36 planos do garden com a linha: a regra nova pega só a Q-S6g (`prova-cdp.mjs`) e a T-069a ("pendente para o QA (D-4)"), as duas que o portão não sabia ler. O modelo de decisão técnica passa a dizer que a decisão que muda como o aceite se prova só vale na linha `**Aceite:**` de cada plano.
Fica para o QA do garden: no SC-122, o `assert-contains manejo-semeio.semeios = semeado em` lê o `value` do `ion-select` (o id do lote), como a norma manda para web component com `value`. O texto "semeado em" só aparece no rótulo exibido.
Textos: `scenario-language.md` (§1: ancestral pela árvore composta e filhos pelo acessor nativo; §2: o `tap` espera a rolagem parar e confere o clique; `font-scale` espera a página nova), `implementation-plan.md` e `external-plan.md` (regra 34), `technical-decision.md` (a decisão de aceite vai na linha `**Aceite:**`).
Testes: paridade PAR-21 (rolador no shadow root com conteúdo por slot e campo de slot emulado), PAR-22 (faixa de pílulas ida e volta), PAR-23 (toque que chega e não vira clique: repete uma vez) e PAR-24 (o app cancela o clique no fim do toque: não repete). Com o executor da v3.65.2, o PAR-21 falha com "coberto" e o PAR-23 com "esperado 'engole 1', obtido '—'", a mesma forma da falha do garden. O PAR-22 passa nas duas versões: no desktop o clique não é descartado, e fica como guarda. Com este executor, cdp 24/24. Mais 4 casos do `font-scale` (valor novo que muda a página, valor novo sem página nova, valor igual, sem DevTools) e 3 da regra 34 (`roda` com script do projeto, `roda` com o `accept.ps1`, linha fora das formas).

---

## v3.65.2 — 2026-11-20

**Branch:** `fix/v3.65.2` a partir de `develop` (`80621a9`, v3.65.1 mesclada)

Origem: o tempo do aceite no portão do sprint 6 do garden. A rodada 5 levou 80 min (49 cenários e 25 repetições) e a das 06:22 levou 50 min (23 cenários e 13 repetições). Cada execução de cenário levou de 65 a 85 s.

**A segunda tentativa só para a falha que pode ser oscilação** (`accept.ps1`): nas duas rodadas, 38 repetições salvaram 3, todas de toque não reconhecido (corrigido na v3.65.1). As 22 de id ausente, rolagem que não traz o elemento e valor diferente não salvaram nenhuma: cerca de 25 a 30 min. Essas falhas não se repetem mais, e a linha sai com "não repetido: <classe>". Toque, conexão e toda falha com sinal do app continuam repetindo. A regra vale para o executor interno e para o executor do projeto (`{only}`).

**Asserts que releem** (`cdp-verbs.js`, `android.ps1`): `assert-text`, `assert-contains`, `assert-absent`, `assert-checked`, `assert-count` e `assert-order` releem até o valor bater, por até 5 s, e a falha traz a última leitura. O cenário não precisa mais de `wait` fixo depois do toque (289 s deles nos 23 cenários da segunda rodada). A norma passa a dizer que `wait` é para o tempo do próprio app.

**Tempo no resultado** (`accept.ps1`, `web-runner.js`): cada linha traz `seconds` e `stepMs`. O `timing` da rodada traz o total, as execuções e cada verbo (vezes, soma e média, do mais caro ao mais barato). O `result.md` mostra o resumo e os segundos de cada cenário. Com esse dado, dá para medir no aparelho o custo de um processo do Node por passo antes de mudar o executor.

**S6-F4 (SC-123) é do executor e já estava corrigido na v3.65.1**: marcar "Todos" redesenha a lista e troca o nó tocado por outro com o mesmo id. O `armed` antigo achava o nó novo e dava "não chegou a ele (pointerdown em slot)", de forma intermitente. O PAR-20 reproduz a mensagem com o `dom-probe` da v3.65.0 e passa com o atual.

Textos: `scenario-language.md` (o `tap` da v3.65.1, os asserts que releem, a regra do `wait`, a segunda tentativa e o tempo).

Testes: paridade PAR-18 (a tela muda depois do toque, o assert espera), PAR-19 (o assert desiste no prazo) e PAR-20 (o toque redesenha a lista): cdp 20/20. Mais 3 casos do `accept.ps1`: a regra com as mensagens reais do garden, a repetição seletiva no laço e o tempo no resultado.

---

## v3.65.1 — 2026-11-20

**Branch:** `fix/v3.65.1` a partir de `develop` (`5c3965f`, v3.65.0 mesclada)

Origem: ocorrências de plugin do portão do sprint 6 do garden (`architect/decisions/S6.md`: D-19, D-20, D-29, D-30).

**O toque que fecha o alerta conta** (`dom-probe.js`, `cdp-verbs.js`; S6-F2, S6-F3, D-30): o `armed` procurava o elemento de novo 250 ms depois do toque. Quando o toque fecha o alerta ou troca a página, ele já saiu da tela e o passo FALHAVA com "não chegou a ele", com o toque certo (SC-128 gravou os 33 semeios). Agora o `arm` guarda o elemento e o ouvinte guarda o caminho do pointerdown no próprio evento, e o `armed` confere por eles.

**O toque espera o alvo parar** (`cdp-verbs.js`; S6-F5, D-30): o `tap` media a caixa assim que o elemento entrava na janela. Com rolagem que ainda desliza (inércia) ou tela entrando com animação, o toque parava o deslize sem virar clique, ou caía no vizinho. Agora espera a caixa ficar igual em duas leituras seguidas (até 2 s) e rola de novo se a espera o tirou da janela.

**Q9 conta o marcador, não a palavra** (`quality.ps1`; S6-F11, D-19): `\b(TODO|FIXME)\b` casava "cobre TODO o app" e "ANO TODO". Agora conta `TODO`/`FIXME` logo depois da abertura do comentário (`//`, `/*`, `#`, `*`, `<!--`, `--`) ou seguido de `:`, `(` ou `[`. `quality.todoPattern` troca a regra.

**Q11 lê cada módulo** (`quality.ps1`; S6-F12, D-20): com o `coveragePattern` do projeto, toda ocorrência conta e vale a menor, e a linha diz qual ("o menor de 4 ('módulo raiz: 85.00%')"). O padrão do plugin segue lendo só a primeira. O D-20 não precisa mais do padrão com `\A` e lookahead: basta `m.dulo\s+\S+:\s+(\d+(?:\.\d+)?)%`.

Textos: `guards.json` modelo (`todoPattern` e as duas chaves em `_exemplos`), `team-update.md` 7k.

Testes: paridade com PAR-16 (botão que fecha o próprio alerta) e PAR-17 (alvo ainda deslizando), os dois FALHOU no executor anterior; 4 casos novos do `quality.ps1`.

**Fica com o projeto** (S6-F12): gravar o `coveragePattern` e dar ferramenta a Q1, Q6, Q8 e à formatação do Q7.

---

## v3.65.0 — 2026-11-19

**Branch:** `feat/v3.65.0` a partir de `develop` (`4d6d7d4`, v3.64.5 mesclada) · **Processo:** v3.65 (`process-changelog.md`) · **Plano:** `melhorias/plano-v3.65.0.md` (decisões Q1–Q4 do stakeholder, 19/11)

Origem: revisão geral do plugin pedida pelo stakeholder em 19/11 (`/review audit` em quatro frentes — regras e guardas × código e teste, decisões v3.60–v3.64.5, regras que se encadeiam, excesso — mais o C3). 80 achados; o stakeholder escolheu corrigir todos nesta entrega, antes do benchmark da virada. Causa comum: a mesma regra morava em 4 a 5 lugares e cada correção atingia só os que o incidente tocou. Regra da entrega: cada regra tocada fica com uma fonte única, e o texto que o agente lê primeiro (contrato em `agents/*`, mensagem de reprovação) muda junto com o prompt.

**A métrica do benchmark** (`run.ps1`, `gate.ps1`, `lib.ps1`, `knowledge.ps1`): a decisão do stakeholder ou da Q-S que emenda o plano ia para `**Plano corrigido durante a execução:**` — o campo da métrica "precisão do plano", só para erro do próprio plano. Agora vai no bloco `**Decisão do stakeholder (<data> · replan|portão):**`, com **Origem** e **Lição** como a decisão de GAP: fora do teto de 30 KB, conferido pela regra 29 do `plan.ps1` e colhido como lição.

**Plano emendado acima de 30 KB — uma regra, com a precedência** (`plan.ps1`, `run.ps1`, `agents/architect.md`, `sprint-run.md`, `roles/architect/*`): antes da construção, não se corta e o `next` divide a Task; com a construção começada, a Task não se divide e o Arquiteto substitui o texto que a decisão derrubou. O contrato do Arquiteto e a mensagem do `plan.ps1` mandavam o contrário do prompt do `next` (a causa do laço da v3.64.2–v3.64.4). A reprovação do plano emendado não some mais do prompt depois da primeira vez.

**ESPERANDO com accept ou reparo vivo** (`run.ps1 done`, `agents/task-runner.md`, `sprint-run.md`): sobrava a regra da v3.53.3, revogada na v3.62.2 ("encerre o turno; o aviso te acorda"). O executor devolve `<ID> ⏸ esperando: <comando>` e a sessão segue o protocolo de espera.

**Redes que o texto prometia:**
- **C1 × arquivos mudados (decisão Q1):** linha `R4-arquivos` no `close.ps1` — arquivo alterado fora de `**Arquivos tocados:**`, sem margem declarada, alheio, `treeIgnore` ou desvio aceito, reprova o R4 com o caminho. Como o R4, não trava o close: o QA decide no portão.
- **Falha aberta com rastro:** `stop.ps1`, `session-start.ps1`, `prompt-submit.ps1` e `notification.ps1` gravam a linha `erro` no `guards.log`, como os outros três despachantes.
- **G14 com `runCommands` vazio** nega com a rota `Start-Sleep`, `Wait-Process`, `adb` direto, `robocopy`/`xcopy` (antes caía no pedido de permissão do harness).
- **C3 na suíte:** a rodada completa do `run-all-tests.ps1` roda o `release.ps1`; da v3.64.0 à v3.64.5 seis entregas saíram com o C3 vermelho (README na v3.63.2).

**D8 (adb):** o adb atual sobe o servidor como `adb -L tcp:<porta> fork-server server`; só o `-P` era lido e todo servidor contava como 5037 — dois servidores (5037 e 5038) passavam como um e a D8 não recusava. `Get-AdbServerPortFromCommandLine` lê as duas formas. A mensagem deixa de dizer "a porta padrão, 5037" (o plugin não fixa a porta do servidor) e o comentário de `Test-AndroidSerialPort` diz o que o código faz sem `serial`.

**Textos × código e donos:** `COVERAGE.md` em dia com as guardas (G4, G7, G9, G14, G19, G20, G21, G24, G3; 7 despachantes; sai a G12 nunca aplicada); `how-to.md`; G25 na linha de guardas do SessionStart; R4, R5, R14, R15, R28, R29 e a fronteira prazo SM × PO; `stakeholder-question.md` com `-Reopen`; donos de `gate/`, `proof/`, `lessons.md`, `breakdown/`, marcadores do run e `scripts/**` na matriz e no `ownership.json`; contagem R1–R35.

**Excesso:** `working-rules.md` 115 → 100 KB (sem o "Resumo em uma tela"; "Evita:", racionais e notas de versão no changelog; R17–R19 em `rituals/review-contract.md`); `sprint-run.md` 72 → 65 KB (história e versões fora; regra de sessão e lista "quem decide" com fonte única); `rituals/team-update.md` 41 → 20 KB (decisão Q2: migrações v3.20–v3.49 saem, versão mínima suportada v3.50 — abaixo dela, `/team init` de novo); `roles/architect/plan-rules-why.md` removido (25 KB, só história, links quebrados); linhas genéricas de R22 e de consumo fora dos comandos; siglas de plano fora dos agentes; o ramo morto do "toque de cache" fora do `stop.ps1`.

**Fora desta entrega** (`note.md` 27–30): critério de "emendado" pelo conteúdo, tabela de precedência do portão, a G14 por padrão de texto, e o empacotamento sem o histórico (decisão Q4: entrega própria — exige o plugin em `./plugin`).

**Testes:** casos `v3.65.0` em `run-check-tests.ps1` (D8 sem serial, leitura da porta do adb, `R4-arquivos`, lacunas de cobertura da auditoria) e a expectativa da linha de guardas do SessionStart (G25) em `run-guard-tests.ps1`. Dois casos antigos do `plan.ps1` mudaram de expectativa (a mensagem do tamanho diz os dois casos; as decisões fora da conta incluem as do stakeholder). O rodapé do `plan.ps1` ("Plano não vai ao dev") também dizia só o caso "antes da construção" — corrigido junto.

**Suítes** (`run-all-tests.ps1`, 8 processos, com o C3): 1.098 casos, 5 falharam na 1ª rodada — 3 de expectativa desta entrega (corrigidas) e 2 de tempo sob carga (`v3.53.2` OCUPADO e `item 5` perto do teto), que passam com a máquina sem a carga; os blocos dos 5 de novo: 47 casos, 0 falharam.

---

## v3.64.5 — 2026-11-19

**Branch:** `fix/v3.64.5` a partir de `develop` (`963e2ab`, v3.64.4 mesclada)

Origem: projeto piloto, 19/11. Os 13 cenários do `accept` com `locator: "cdp"` caíram em "a página do app não está no /json do DevTools", com o app aberto no emulador. O `pageUrl` do projeto era `^https://localhost/$`, escolhido na tela inicial. Ao abrir uma aba, o app troca a rota (`/tabs/...`), e nenhuma página casava mais. A mensagem dizia "o app fechou", e a causa ficou como hipótese.

**A página se identifica pela origem; a tela, pelo id da raiz** (`android-cdp.js`):
- **Escolha da página:** o `pageUrl` casa a URL inteira e, sem nenhuma assim, a URL sem a rota: origem + `/` em `http(s)`; sem `?` e `#` em `file://` (Cordova; a origem de `file://` é `"null"`). O `pageUrl` escrito na tela inicial continua achando o app em outra tela, sem mudar o `guards.json`.
- **Nenhuma página que case:** com página carregada na WebView e nenhuma casando o `pageUrl`, sai CONFIGURAÇÃO DO ALVO com as URLs vistas no `/json`. A prova vem na mensagem. Sem página nenhuma, continua "o app fechou ou não carregou a WebView".
- **Por que no plugin:** todo app de página única em WebView (Ionic, Angular, React, Vue; Capacitor ou Cordova) muda a URL ao navegar. A rota é o estado da tela, e quem diz a tela é o id da raiz (`test-ids.md` §3), o mesmo que a arquitetura, o plano, o código e o QA citam pelo `ids-map.md`.

**Textos:** `test-ids.md` §6 (a regra e o novo caso de CONFIGURAÇÃO), o `guards.json` modelo, o guia `ionic-capacitor` (`pageUrl: "^https://localhost(/|$)"`), o `team-init.md` (o `pageUrl` vem do guia, sem perguntar por uma tela), `scenario-language.md`, `stakeholder-question.md` e `sprint-run.md`.

**Testes:** 2 casos novos em `run-check-tests.ps1` (Capacitor `https` e `http`, rota por `#`, Cordova `file://`, precedência da URL inteira, CONFIGURAÇÃO com as URLs vistas, sem página).
## v3.64.4 — 2026-11-19

**Branch:** `fix/v3.64.4` a partir de `develop` (`2a3c1ca`, v3.64.3 mesclada)

Origem: sprint 6 do projeto piloto, 19/11, 11:14. A Q-S6e foi a 🟨 com o plano emendado (decisão 147: render spec, espera do Karma, emulador desligado). O disparo do executor dizia "se o dev voltou com a entrega, comece por `run.ps1 done`", e havia relatório no `delivery/`, só que de antes da emenda. O executor começou pelo `done`, que leu a prova antiga: a suíte reprovada como "ambiente" e o accept como "não rodado". Pela regra D3 da v3.64.0, mandou o operator rodar o `verify full`. Às 11:16, o operator media o código que a emenda mandava mudar, com o render spec e o `karma.conf.js` intactos no disco.

**Depois da emenda, o dev vem primeiro** (`run.ps1`):
- **`next`:** ao levar a Task replanejada a 🟨, deixa `handoff/<ID>-replanned.md`, com a decisão e a hora da emenda.
- **Disparo do executor:** com essa marca mais nova que o `delivery/<ID>.md`, manda começar pelo `run.ps1 start` (dev em instância nova pelo cartão), e não pelo `done`.
- **`done`:** com a marca mais nova que o último relatório, recusa fechar ou medir, sem operator. Manda `run.ps1 start` e registra no run-log. O relatório novo do dev libera o `done` e apaga a marca.

**O tamanho do plano emendado segue a regra do `start`** (`run.ps1 next`, corrige a v3.64.3):
- **Antes:** a v3.64.3 deixava o plano emendado só acima do teto "seguir como a Task em construção". O `run.ps1 start` recusa esse plano com a construção começada (v3.54.1), e no piloto o resultado foi um aviso de "segue" seguido da recusa.
- **Agora:** a reprovação por tamanho vai ao Arquiteto com o prompt de substituição da v3.54.1: trocar o texto que a decisão derrubou pela decisão, sem acrescentar ao lado e sem cortar o que vale. Foi esse prompt que destravou o piloto (31.840 → 30.928 bytes, `plan.ps1` ok).
- **Por que o laço da v3.64.2:** o prompt genérico ("corrija até passar") fazia o Arquiteto ler "cortar", e ele recusava.
- **Reprovação repetida:** continua saindo para o degrau 1, como na v3.64.3.

**Textos:** `agents/task-runner.md` e `sprint-run.md`.

**Testes:** 4 casos novos em `run-check-tests.ps1`, e 1 caso da v3.64.3 com a expectativa nova (Arquiteto com o prompt de substituição, e não 🟨):
- a marca ao levar a 🟨;
- o `done` recusado com o relatório de antes da emenda;
- o disparo mandando começar pelo `start`;
- o relatório novo liberando o `done` e apagando a marca.

**Suítes** (`run-all-tests.ps1`, 8 processos): 1.072 casos, 0 falharam, em 689 s.

## v3.64.3 — 2026-11-19

**Branch:** `fix/v3.64.3` a partir de `develop` (`78b88f5`, v3.64.2 mesclada)

Origem: sprint 6 do projeto piloto, 19/11. O Arquiteto emendou o plano da Q-S6e com a decisão 147, e o `plan.ps1` reprovou só pelo tamanho (31,8 KB contra o teto de 30 KB). O passo de replanejar da v3.64.2 tratava qualquer reprovação como "Arquiteto corrige até passar", e o `next` repetiu a mesma ação três vezes. Não havia saída:
- o `plan.ps1` manda não cortar plano grande;
- a divisão automática só vale para a Task no preparo ("a que está em construção segue", v3.53.6) e nunca roda para as correções do portão (Q-S), cujo ramo no preparo vem antes dela.

A sessão do piloto pausou o run e propôs dividir a Q-S6e à mão. Isso desfaria a amarração da Q-S com o portão: o nome `Q-S<n>` + letra, os IDs dos achados e a cadeia `**Corrige:**`.

**O plano emendado que não passa** (`run.ps1 next`, passo de replanejar):
- **Só o tamanho:** a Task segue para 🟨 com aviso, como a Task em construção. O dev lê o cartão e o bloco, não o plano inteiro. O run-log registra o motivo.
- **Outra reprovação:** as linhas reprovadas ficam no fim do `handoff/<ID>-replan.md`, e o Arquiteto, em instância nova, corrige só o que reprova, sem desfazer a decisão nem cortar o tamanho, e regrava o plano.
- **A mesma reprovação de novo** (assinatura sem datas): rota de bloqueio, degrau 1 (PO + Arquiteto) e, sem solução, formulário (R22). Sem outro Arquiteto igual nem dev.

**Testes:** 3 casos novos em `run-check-tests.ps1`:
- o plano emendado só acima do teto vai a 🟨 sem pedir o Arquiteto;
- a reprovação por outra regra vai ao handoff e ao Arquiteto;
- a mesma reprovação pela 2ª vez vai ao degrau 1.

**Suítes** (`run-all-tests.ps1`, 8 processos): 1.068 casos, 1 falhou, em 582 s. A falha foi a paridade do CDP da v3.62.0 ("paridade: erro — fetch failed", com o Chrome headless sob carga), fora desta entrega. Rodado sozinho, o trecho passou (5 casos, 0 falharam). É a 3ª intermitência sob carga em três rodadas, depois do `verify` A6 e do garden 28 na v3.64.2.

## v3.64.2 — 2026-11-19

**Branch:** `fix/v3.64.2` a partir de `develop` (`cc437f9`, v3.64.1 mesclada)

Origem: sprint 6 do projeto piloto, 19/11. A Q-S6e estava em 🔴 pela queda do Karma no `verify full`, e o stakeholder respondeu ao formulário "Ajustar a espera — o Arquiteto ajusta a espera e a forma de reconhecer o navegador pronto". A sessão fez `mark.ps1 -To build`, e o executor disparou um dev novo. O plano ainda dizia "NÃO mexer no `karma.conf.js`", e o dev repetiu os ~11 min do mesmo `verify full` que já tinha caído três vezes. O texto que mandava fazer isso era da própria v3.64.1: "o stakeholder repara → `mark.ps1 -To build` → o executor retoma".

**Sair de 🔴 diz como** (`mark.ps1 -Reopen`):
- **`resume`:** o reparo foi fora do repositório (máquina, emulador, configuração do stakeholder) ou o ajuste já está feito. A Task retoma como está.
- **`replan -Decision "<a resposta>"`:** a decisão muda o que o plano manda (configuração de teste, `guards.json`, arquivo fora de **Arquivos tocados:**, algo que o plano proíbe). A Task vai a 🟦, e a decisão fica em `sprints/<n>/handoff/<ID>-replan.md` com a linha de Bloqueios.
- **Sem `-Reopen`:** o `mark.ps1` recusa e nada é gravado.
- **Ficam de fora** as reaberturas que já têm dono: a "prova no alvo pendente", que o `next` reabre sozinho, e o "estado de partida", que volta a 🟪.
- **Chamadas do próprio `run.ps1`:** a "provar por teste" e o `done` que fecha pela evidência passam `resume`.

**O Arquiteto antes do dev** (`run.ps1`):
- **`next`:** com `handoff/<ID>-replan.md` e o plano ainda não regravado depois dele, dispara o Arquiteto (`/arc question`, instância nova) para emendar o plano com a decisão e rodar o `plan.ps1`. Emendado e verde, o `next` leva a Task a 🟨, apaga o handoff, registra no run-log e segue a fila. Emendado, mas com o `plan.ps1` reprovando, o Arquiteto corrige antes de qualquer dev.
- **`start`:** recusa o dev enquanto a emenda não vem. O executor devolve `<ID> ⏸ replanejar` (`agents/task-runner.md`).

**Textos:** a rota do bloqueio do portão (`gate.ps1`), a linha de Bloqueios (`mark.ps1`), a configuração do alvo e o vaivém do alvo (`run.ps1`) e o roteiro (`sprint-run.md`) citam as duas formas.

**Testes:** 8 casos novos em `run-check-tests.ps1`:
- a recusa sem `-Reopen`;
- `replan` sem `-Decision`;
- a reabertura que já tem dono;
- `replan` levando a 🟦 com o handoff;
- o `start` recusando;
- o `next` disparando o Arquiteto e não o dev;
- o plano emendado levando a 🟨.

Um caso da v3.64.1 passou a conferir o texto novo da linha de Bloqueios.

**Suítes** (`run-all-tests.ps1`, 8 processos): 1.065 casos, 0 falharam, em 631 s de parede.

A rodada completa anterior teve 2 falhas fora desta entrega, ambas em mutação do `verify`:
- `v3.57.0 A6`: "sem repositório git na raiz", num projeto que faz `git init` no mesmo trecho.
- `garden 28`: "rode -Mode full antes", logo depois de um `verify full` cujo resultado o caso descarta.

Sozinhos, os dois trechos passaram, e passaram também na rodada seguinte. Ficam como intermitência sob carga, com a causa exata não provada.

## v3.64.1 — 2026-11-19

**Branch:** `fix/v3.64.1` a partir de `develop` (`c42b301`, v3.64.0 mesclada)

Origem: sprint 6 do projeto piloto, 18–19/11. A Q-S6e (correção da rodada 4) parou em 🔴 porque a suíte do Karma caiu no `verify full` (Chrome Headless desconectado), e o accept dos 21 cenários nunca rodou. Na retomada, o `run.ps1 next` mandou o operator medir o portão de novo (`quality.ps1` e `accept.ps1 -Resume`) sobre o código parcial da correção, em vez de levar ao destravamento dela. O stakeholder perguntou: "se o problema está nas evidências faltantes, por que não se recomeça o trabalho nesse ponto?"

**Task em 🔴 segura a medição** (`gate.ps1`):
- O `$open` do `run.ps1` não conta as Tasks em 🔴, então a fila parecia vazia e o portão começava. A medição dependia só de a árvore de produção ter mudado.
- Agora, com algo a medir e uma Task em 🔴 que nenhuma outra substitui (`**Corrige:**`), o portão vai à rota do bloqueio dela, sem operator. Vale para a correção do portão e para a Task original.
- A rota grava `.ask-route`: `ambiente` quando o motivo é de ambiente (formulário ao stakeholder), `bloqueio` nos outros casos (degrau 1). A saída traz o motivo de Bloqueios e o caminho de volta (`mark.ps1 -Task <ID> -To build` e `run.ps1 next`).

**A rota do bloqueio vem antes da rodada focada** (`gate.ps1` §F):
- A medição ou a resolução mais nova que o veredito mandava o QA julgar de novo, e a regra "Q-S em 🔴 vai à rota do bloqueio" (v3.64.0) nunca era alcançada. A ordem agora é: a rota do bloqueio, depois a rodada focada.

**A linha de Bloqueios só promete o que o next faz** (`mark.ps1`):
- "o run.ps1 next reabre quando o alvo responder" só aparece com a etiqueta "prova no alvo pendente", a única que o `next` reabre sozinho.
- Os outros motivos de ambiente (ex.: "ambiente: suíte Karma…") recebem "reabre com mark.ps1 -To build depois do reparo". O alvo responder não prova que o Karma roda.

**A G14 diz o caminho certo do script do plugin** (`hooks/pre-tool.ps1`, `run.ps1 allow`). Em 19/11, o operator chamou `& '<plugin>\3.64.0\accept.ps1' -Task S6 -Resume`, sem o `scripts\checks\`, e esse arquivo não existe. A G14 negou com a mensagem genérica "fora da lista operacional", porque o trecho era cortado em 80 caracteres antes do teste de `.ps1`. A sessão concluiu que faltava autorização e gravou o caminho do cache, com a versão, em `runCommands`. Isso não destravou nada: a mesma chamada foi negada de novo.
- **Script do plugin no caminho errado:** quando o nome existe em `<plugin>/scripts/checks/` e o caminho é a pasta do plugin, o cache de plugins ou o nome solto, a recusa traz o caminho certo e diz para não pedir `run allow`. O script homônimo do projeto não é confundido com o do plugin.
- **Mensagem de `.ps1`:** o teste de `.ps1` da mensagem é feito antes do corte.
- **`run.ps1 allow`:** recusa script do plugin (pelo caminho do cache, por `${CLAUDE_PLUGIN_ROOT}`, por `scripts/checks` ou pelo nome solto) e não grava nada.
- **O que não muda:** a regra de liberação. Só passa `${CLAUDE_PLUGIN_ROOT}/scripts/checks/<script>.ps1`. Casar pelo nome base liberaria qualquer `accept.ps1` do projeto.

**As suítes em paralelo, com prazo por caso** (`scripts/checks/tests/`). Pedido do stakeholder em 19/11: a rodada de base levou mais de uma hora (692 casos em sequência; soma dos casos 3.579 s). Dois casos do `verify full` desprendido seguraram 1.369 s e 389 s sozinhos, e a suíte de guardas só começava depois da de conferências.
- **`run-all-tests.ps1` (novo):** roda as duas suítes ao mesmo tempo.
  - A de conferências é dividida em blocos independentes, cada um num processo com o próprio `$tmp`.
  - A de guardas roda inteira ao lado, porque os casos dela dividem o mesmo projeto falso.
  - O pool tem `-Workers` processos (padrão: núcleos − 1, de 2 a 8), e o bloco mais pesado entra primeiro.
  - A saída traz as falhas, com a saída do caso, os casos mais lentos, o tempo de cada bloco, o tempo de parede e "N casos · F falharam".
- **`suite-blocks.ps1` (novo):** acha os cortes pela árvore sintática da suíte. Nenhum valor atravessa um corte: variável, função definida no corpo, variável de ambiente e pasta do `$tmp` citada pelo nome. Os cortes são recalculados a cada rodada, então caso novo não precisa de marca. As constantes e os ajudantes que vários trechos usavam (`$warn`, `$ck`, `$bdText`, `New-FixBlock`, `$e0` e o harness do portão `$gh63`/`$g63`/`$lib63`) foram para o preâmbulo. O caso 8 (C2 no projeto feliz) ganhou um projeto próprio, no mesmo estado do caso 1.
- **`-Only '<regex>'`:** roda só os blocos com algum caso cujo nome casa. A suíte de guardas entra inteira, e só se algum caso dela casar. Serve para a rodada focada durante o desenvolvimento. Sem `-Only`, roda tudo: é a conferência antes do commit.
- **Prazo por caso:** a `check-watchdog.ps1` (nova) sobe no preâmbulo das duas suítes, também quando rodam sozinhas. A cada 3 s, encerra a árvore do processo filho que passou de `TEAM_TEST_CHECK_TIMEOUT_S` (padrão 240 s; `-CheckTimeoutSec` no `run-all-tests.ps1`), e o caso falha com "TEMPO ESGOTADO".
- **Equilíbrio dos blocos:** os tempos de cada caso ficam em `%LOCALAPPDATA%\team-plugin\test-times.json` e equilibram os blocos da rodada seguinte.
- Os dois arquivos de suíte seguem rodando sozinhos, como antes.

**Testes:**
- 5 checagens novas em `run-check-tests.ps1`:
  - a medição segurada com a Q-S em 🔴 e com a Task original em 🔴;
  - a rota do bloqueio antes da rodada focada;
  - o texto de Bloqueios com e sem a etiqueta;
  - o `allow` que recusa script do plugin.
- 4 checagens novas em `run-guard-tests.ps1`:
  - o caminho errado com `&` e com `powershell -File`;
  - o homônimo do projeto;
  - o caminho certo, que segue liberado.
- Um caso antigo mudou de expectativa: a Task com "prova no alvo pendente" fica fora da trava da medição, porque o `next` a reabre sozinho (v3.53.6 item 9c, inalterado).

**Suítes** (`run-all-tests.ps1`, 8 processos): 1.058 casos, 0 falharam (`run-check-tests.ps1` 692 e `run-guard-tests.ps1` 366), em 548 s de parede, contra mais de 1 h em sequência. Agora o caminho crítico é a suíte de guardas (540 s).

Problemas que a 1ª rodada em paralelo achou e foram corrigidos antes do commit:
- A sentinela encerrava o `conhost.exe` da própria suíte, que é filho dela e vive o tempo todo, e o bloco morria sem log. Agora ela o ignora.
- O `Add-Type` do `ZipFile` ficava num bloco e o uso dele em outro. A carga foi para o preâmbulo, e o `suite-blocks.ps1` recusa `Add-Type` no corpo.
- A suíte de guardas, com a saída redirecionada, escrevia na página OEM. Agora roda com UTF-8.

Na rodada de base em sequência, 3 casos do `verify full` desprendido falharam por demora (1.369 s e 389 s). Rodados de novo sozinhos, e depois na suíte completa, passaram.

## v3.64.0 — 2026-11-18

**Branch:** `feat/v3.64.0` a partir de `develop` (`74a03a9`, v3.63.2 mesclada) · **Processo:** v3.64 (`process-changelog.md`) · **Plano:** `melhorias/plano-v3.64.0.md` (decisões D1–D8 do stakeholder, 18/11)

Origem: análise do sprint 6 do projeto piloto pedida pelo stakeholder em 18/11 ("tudo que gerou retrabalho") e duas paradas do mesmo dia — a Q-S6e no Karma e o portão que mandava abrir a Q-S6f. O retrabalho que o próprio processo criava: 58 instâncias de dev só para a evidência (17 repetindo a anterior igual), cartões que contradiziam o plano, código de Task parada travando a seguinte, a máquina dividida com outro projeto sem trava nenhuma e o portão preso no formato antigo do `validation.md`.

**Item 2 · a evidência que o script já sabe** (`close.ps1`, `run.ps1 done`):
- O R7 do dev vale pela **prova registrada**: com o verify full verde na árvore de agora (ou o plano dispensando o full e o accept registrado), a saída não precisa ser colada; o `done` copia `### Prova registrada` para o relatório.
- Sem a seção `### Documentos vivos (R12)`, o `done` a escreve ("a consolidar", com o `**Documentos vivos:**` do plano) e confere de novo no mesmo processo. No modo dev, "n/a" e "nenhum" valem como "a consolidar".
- R7-margem: a linha fora do formato que a leitura tolerante entende vira **aviso** (D2); as travas seguem bloqueantes.
- **A rota da reprovação segue a natureza** de cada linha: prova não rodada → **operator** roda o comando, sem dev e sem contar como falha de papel (D3) · prova vermelha ou escopo → dev em instância normal, que pode mudar código · sem verify configurado → dev só para a evidência · só ambiente → rota de ambiente.
- **Repetição idêntica para** na 2ª vez (D4): a mesma assinatura na mesma árvore vai ao Arquiteto (ou ao stakeholder, se for ambiente), sem outro dev nem operator (`handoff/<T-ID>-evidencia.json`).

**Item 5 · o cartão que não contradiz o plano** (`run.ps1` `Write-Handoff`, `close.ps1`):
- O cartão separa **"O que o plano manda"** (as linhas `**Verificação:**`, `**Aceite:**` e `**Cenários:**` copiadas do plano) de **"O que já rodou"** (`**Verify registrado:**`, `**Accept registrado:**`). Antes, a linha **Verificação:** do cartão dizia o estado ("sem verify") com a etiqueta da ordem do plano.
- "Não mude código" saiu do cartão; o "Só completar a evidência" fica para a saída que só o dev tem.
- A mensagem do R7 fala só do que o plano manda rodar (com `**Aceite:** não roda`, só do verify) e cita a linha do plano.

**Item 6 · a árvore com dono** (`lib.ps1`, `mark.ps1`, `run.ps1`, `gate.ps1`, `close.ps1`):
- **Checkpoint** (D1): a Task que sai da construção sem fechar — 🔴 pelo `mark.ps1`, a pausa do run, a espera de um GAP — vai num commit só do escopo do plano, `<T-ID> (checkpoint, sem fechar): …` com `Task-State: parcial`. O marcador não muda.
- No `start`, o pendente do escopo de **outra** Task aberta vai num checkpoint dela; o que não tem dono aparece como aviso e no run-log.
- `guards.json → treeIgnore`: sobras que não são código saem da impressão da árvore e dos pendentes.
- "A árvore mudou depois do verify" passa a dizer os arquivos que mudaram (`Get-TreeDiff`).
- Antes de medir, o portão faz o checkpoint das Tasks abertas e mostra o pendente que sobra.

**Item 7 · a máquina dividida entre projetos** (`verify.ps1`, `lib.ps1`, `quality.ps1`, `gate.ps1`, `machine-lock.ps1` novo):
- **Diagnóstico da queda da suíte**: em pontos diferentes, o `verify` mede a CPU, o ritmo contra a última suíte verde e os emuladores, servidores do adb e travas de outros projetos. Máquina ocupada → "máquina ocupada", esperar e repetir, sem Task; só com a máquina livre ele aponta a configuração do projeto.
- **Trava de trabalho pesado** (D6), comum aos projetos da máquina (`device-locks/machine-heavy.json`): a suíte do verify full espera até `machine.heavyWaitMin` (padrão 30) e sai como ambiente; o accept e o reparo do android a tomam pelo `Enter-TargetLock` (reentrante no mesmo projeto); o portão espera. Scripts de fora do plugin: `machine-lock.ps1 -Take/-Release/-Who`.
- **Porta por projeto, adb único** (D8): com dois servidores do adb na máquina ou a porta do emulador fora do padrão (par, 5554–5584), a trava do alvo recusa com a causa e a proposta da primeira porta livre; o plugin não desliga nada de outro projeto.
- **Reaproveitar pelo que o comando lê** (D7): `guards.json → verify.<chave>` aceita `{ "command", "inputs" }`; o último verde de cada comando fica em `result.json → lastGreen` (uma rodada vermelha não o apaga) e é reaproveitado quando nada dos `inputs` mudou; a cobertura acompanha a suíte. A Q11 da revisão final não aceita a cobertura reaproveitada por inputs, e o portão roda `verify -Mode full -Fresh` antes da qualidade quando só ela existe.

**Item 8 · o portão preso no formato antigo** (`gate.ps1`):
- A rodada focada pede a tabela `| ID | Task | Achado | Onde | Cause | Owner | State | Evidência |` e, no formato anterior à v3.63.0, a conversão dos achados antigos abertos.
- Nenhuma `Q-S<n>` nova com outra aberta: os achados vão à aberta e o Arquiteto emenda o plano dela (`/arc question`, `plan.ps1`). `**Corrige:** <Q-S>` no plano faz a antiga contar como substituída.
- A correção que cobre os achados em 🔴 vai à rota do bloqueio dela, nunca a "esperar".
- O `diagnostico.md` do operator mais novo que o `validation.md` pede a rodada focada.

**O que mudou em relação ao plano:**
- **Sobra sem dono no `start`** é aviso e linha no run-log, sem parada ao SM: o checkpoint e o `treeIgnore` já resolvem o que travou o piloto, e a parada reprovaria o início de Tasks em projetos com qualquer arquivo solto.
- **Árvore pendente no portão** é checkpoint e aviso, sem recusar a medição.
- A trava pesada vale para o alvo **android** (o servidor web local de um projeto não pesa como emulador).
- A "correção substituída" é lida do plano a cada `next` (nota na saída), sem gravar no quadro.

**Arquivos:** `scripts/checks/lib.ps1`, `run.ps1`, `gate.ps1`, `close.ps1`, `verify.ps1`, `quality.ps1`, `mark.ps1`, `machine-lock.ps1` (novo); `agents/task-runner.md`; `roles/developer/templates/delivery-report.md`; `roles/quality-assurance/templates/sprint-validation.md`; `roles/scrum-master/process/sprint-run.md`, `process-changelog.md` e `process-changelog-archive.md`; `deliverables/team-project/guards.json`; `how-to.md`; testes em `scripts/checks/tests/run-check-tests.ps1` (casos v3.64.0).

**Testes novos** (`run-check-tests.ps1`, marcados v3.64.0): 5 do portão (item 8), 8 da evidência e do cartão (itens 2 e 5), 3 da árvore (item 6), 11 da máquina (item 7, com a D8). Dois casos antigos mudaram de expectativa pela decisão: o cartão do v3.57.2 não traz mais "não mude código", e a linha de margem lida do v3.55.0 vira aviso (D2). A suíte fixa a medida da máquina (`TEAM_TEST_MACHINE_LOAD`, `TEAM_TEST_ADB_PORTS`): nenhum caso depende do que roda de verdade nela.

**Suítes:** `run-check-tests.ps1` 687 casos, 0 falharam · `run-guard-tests.ps1` 362 casos, 0 falharam. A primeira rodada completa teve 1 falha (C5: o portão abria Q-S em vez da rodada focada — no PowerShell 5.1 um `PSCustomObject` sozinho não tem `.Count`); corrigida em `gate.ps1` antes do commit.

---

## v3.63.2 — 2026-11-18

**Branch:** `fix/v3.63.2` a partir de `develop` (`6c8edb6`, v3.63.1 mesclada) · **Processo:** addendum v3.63.1, item "dois projetos, um emulador" (`process-changelog.md`)

Origem: pergunta do stakeholder no mesmo dia, depois da v3.63.1: como impedir que dois projetos da mesma máquina usem o mesmo emulador ao mesmo tempo.

**Sintoma.**
- A trava do alvo é por projeto (`.team-project/.target-lock`): um projeto não via a trava do outro.
- Dois projetos apontando para o mesmo emulador entravam os dois, e os testes dos dois quebravam.
- O reparo de um (reiniciar o emulador) derrubava no meio o teste do outro.
- O `-Who` da v3.63.1 só avisava do accept de outro projeto.

**Correção** (`lib.ps1`, `target.ps1`, `gate.ps1`):
- **A trava do aparelho.** Fica em `%LOCALAPPDATA%\team-plugin\device-locks\<serial>.json`, comum a todos os projetos da máquina.
  - É tomada no mesmo ponto da trava do projeto (`Enter-TargetLock`), então cobre o accept, o reparo, a conferência e o `-Release`.
  - Usa as mesmas regras: criação atômica, dono vivo que anda não perde a trava, dono morto ou PID reaproveitado é assumido.
  - Com o aparelho ocupado, a trava do projeto é devolvida e a mensagem diz o projeto dono, o processo, desde quando e o sinal de vida.
- **Qual é o aparelho.** É o `guards.json → targets.android.serial`. Sem ele, o único aparelho conectado (`adb devices`). Sem aparelho único, o aparelho padrão da máquina. O alvo web não tem trava de aparelho: cada projeto sobe o seu site.
- **O portão** (`Get-TargetBusy`) também vê o aparelho com outro projeto: espera o que anda; parado, leva ao stakeholder com o `-Kill -Root` daquele projeto.
- O `target.ps1 -Who` mostra o aparelho e quem o segura.
- **Rodar os dois ao mesmo tempo:** cada projeto declara o seu aparelho em `targets.android.serial` (`how-to.md`).
- A suíte de testes usa uma pasta de travas própria e um serial fixo (`TEAM_DEVICE_LOCK_DIR`, `TEAM_TEST_DEVICE_SERIAL`): nenhum teste toca a trava real da máquina.

**Arquivos:** `scripts/checks/lib.ps1`, `target.ps1`, `gate.ps1`; `how-to.md`; `roles/scrum-master/process/sprint-run.md` e `process-changelog.md`; testes em `scripts/checks/tests/run-check-tests.ps1` (casos v3.63.2).

**Suítes:** `run-check-tests.ps1` 660 casos, 0 falharam · `run-guard-tests.ps1` 362 casos, 0 falharam.

---

## v3.63.1 — 2026-11-18

**Branch:** `fix/v3.63.1` a partir de `develop` (`0626656`, v3.63.0 mesclada) · **Processo:** addendum v3.63.1 (`process-changelog.md`)

Origem: pedidos do stakeholder do projeto piloto no sprint 6 (18/11, sessão `/sm sprint run`). A pergunta central foi: "Esse erro não era previsto tratar pelo plugin retornando ao dev, ao UX ou ao PO para indicar qual botão acionar e onde ele está?" Era previsto. A v3.63.0 levava o achado ao dono, mas a falha de cenário que saía como ambiente nunca chegava a ser achado.

**Sintoma.**
- Um operator travou 600 s e foi encerrado pelo watchdog. O `accept.ps1 -Task S6 -Resume` que ele disparou ficou órfão segurando o alvo.
- O reparo recusou com "em uso por accept S6", e o `target.ps1 -Kill` disse "nada registrado".
- O `next` repetiu "reparar e repetir o aceite" sem fim: o accept recusado pela trava não grava `result.json`, então a contagem do portão nunca subia.
- O SC-118 falhou duas vezes ("a conexão com a página caiu"; a captura mostrava a aba Geral, não a Estufa). O cenário seguinte parou em "app não ficou na frente, foco: nenhum".
- O `next` tratou como ambiente, sem diagnóstico. O diagnóstico pedido à mão saiu AMBIENTE sem registro do aparelho, e a revisão parou à espera do stakeholder.
- O `-Resume` leu "apk:?" (o APK foi instalado pelo comando do projeto, sem arquivo local) e rodou todos os cenários.

**Correção** (os números são os dos pedidos):
- **1 · Diagnóstico automático** (`gate.ps1`, `run.ps1 done -Result env`). Toda falha de cenário do aceite passa pelo operator antes de virar ambiente ou de ir ao QA: um FALHOU, ou a interrupção com sinal do app.
  - O prompt é um só (`Get-AcceptDiagPrompt`). Pede as capturas, o registro do aparelho e o sinal, e as linhas `Veredito`, `Cenário`, `Motivo`, `Elemento`, `Onde` e `Dono`. AMBIENTE só vale com prova.
  - No portão: AMBIENTE → reparo e retomada · APP → o QA registra o achado `code` · PLANO → `scenario` (Dono QA) ou `design` (Dono Arquiteto). O elemento e o onde vão para o prompt do QA.
  - Na Task: APP → dev novo com o diagnóstico · PLANO → `/qa` corrige o `.scn` ou `/arc question` · AMBIENTE → a rota de ambiente de sempre. O `done -Result gap` usa o mesmo prompt.
- **2 e 3 · Prova e sinal no android** (`accept.ps1`, `targets/android.ps1`).
  - O registro do aparelho começa limpo em cada cenário. Na falha, vai a `logs/<ID>-<tentativa>-logcat.txt`, com o buffer de crash; com o executor do projeto, um por arquivo.
  - O sinal é separado do foco: `crash`, `anr`, `closed`, `restarted`, `webview-recreated`, `system-window` ou `no-focus`.
  - O app que fecha com erro ou não responde ao abrir é FALHOU do cenário, não ambiente.
  - A interrupção grava `environmentSignal`. O registro entra na prova da rodada (`Copy-Proof`).
- **4 · Identidade do app instalado.** O `-Resume` lê o hash do `base.apk` no aparelho (`pm path` + `sha1sum`), igual ao do arquivo quando foi ele o instalado. Sem `sha1sum`: versão e hora da última instalação. Sem resposta do aparelho: o arquivo local.
- **5 · O órfão.** A trava do alvo grava a hora de criação e a pasta do dono. O `target.ps1 -Kill` encerra o dono da trava, com a árvore dele, quando é o `accept.ps1` ou o `target.ps1` do plugin (reconhecido pela hora de criação e pela linha de comando). PID reaproveitado ou processo de fora não é tocado.
- **6 · Sonda de travamento.** O sinal de vida do alvo preso lê a pasta do dono (o `progress.json` do accept), além da CPU e dos descendentes recentes. O "parece travado" de antes vinha só da CPU.
- **7 · O laço de reparo.** Com o alvo em uso, o portão espera (pelo watcher) o accept do plugin que ainda anda. Se o dono está parado, ou não é um processo do plugin, vai ao stakeholder na primeira vez. O mesmo `result.json` pedindo reparo pela 3ª vez também vai ao stakeholder.
- **8 · O navegador da suíte que cai no meio** (`lib.ps1` `Get-RunnerDisconnect`, `verify.ps1`). Caso: o Karma com "Disconnected … because no message in 120000 ms", ou o Chrome que fecha ou não é capturado (Q-S6d: duas quedas seguidas no `verify full`, reprovadas como suíte vermelha).
  - Agora a queda é reconhecida como "não é teste reprovado", com o ponto em que caiu (o último "Executed N of M").
  - O verify repete a rodada uma vez, conferindo a memória antes: abaixo de `verify.minFreeMB`, desliga o emulador que a suíte não usa.
  - Caiu de novo **no mesmo teste**: um teste trava o navegador. É falha do código (exit 1), com o suspeito apontado.
  - Caiu **em pontos diferentes**: é carga ou memória da máquina. Fica como ambiente (exit 4), com a memória livre e os maiores consumidores. O prazo do runner (`browserNoActivityTimeout`, `browserDisconnectTolerance`) e as flags do navegador são configuração do projeto e vão por Task, com o Arquiteto.

- **Quem usa o aparelho, e a trava que não deixa dois entrarem** (`lib.ps1`, `target.ps1`). Pedido do stakeholder no mesmo dia, depois de a sessão do piloto e o próprio plugin contarem "três accepts no aparelho". Eram um accept, o invólucro da rodada desacoplada e cópias do `detach.ps1` que só acompanhavam a mesma rodada; dois observadores foram encerrados como duplicados.
  - `target.ps1 -Who` (só leitura) separa o dono da trava (com o sinal de vida e os cenários), cada accept que usa o aparelho, os invólucros e quem só acompanha. O accept de outro projeto na máquina aparece como tal e nunca é tocado.
  - `-KillDuplicates` encerra só o accept deste projeto que não é o dono da trava. O projeto de cada accept vem do `-Root`, da pasta da rodada que o lançou ou do `progress.json` deste projeto.
  - A trava é criada de forma atômica (`CreateNew`): dois accepts que partem juntos não entram os dois.
  - A trava de um dono vivo que ainda grava progresso não é tomada nem depois de 3 h. Parado há mais de 3 h, sim.
  - O `-Unlock` recusa (exit 4) quando o dono está vivo.
  - O accept dentro do invólucro codificado (`-EncodedCommand`) é reconhecido pelo `-Kill`.
  - O `detach.ps1` confere o alvo antes de abrir uma rodada nova de accept. Com outro accept vivo segurando o alvo, não abre (exit 5, `OCUPADO`) e diz a pasta da rodada dele, que o mesmo comando volta a acompanhar. O operator que cai e é disparado de novo não empilha rodadas.

**Arquivos:** `scripts/checks/accept.ps1`, `targets/android.ps1`, `gate.ps1`, `run.ps1`, `lib.ps1`, `target.ps1`, `verify.ps1`; `agents/operator.md`; `roles/scrum-master/process/sprint-run.md` e `process-changelog.md`; `standards/scenario-language.md`; testes em `scripts/checks/tests/run-check-tests.ps1` (casos v3.63.1).

**Suítes:** `run-check-tests.ps1` 654 casos, 0 falharam · `run-guard-tests.ps1` 362 casos, 0 falharam. A suíte de checks deixou de tocar o adb real da máquina: o teste do `-Kill` da v3.57.0 removia o `adb forward` da WebView de um accept de projeto rodando no emulador.

---

## v3.63.0 — 2026-11-17

**Branch:** `feat/v3.63.0` a partir de `develop` (`a613c4f`, v3.62.3 mesclada) · **Processo:** v3.63 (o portão do QA por marcos) · **Plano:** `melhorias/plano-v3.63.0.md`

Origem: sprint 6 do garden (15–17/11). O stakeholder pediu marcos no portão do QA, para que a falha de uma validação não reinicie tudo; um motivo em cada falha de cenário, que leve a correção ao UX, ao PO, ao Arquiteto ou ao dev; o portão controlado no quadro e no consumo; e a prova de cada entrega guardada no sprint.

**Sintoma.**
- O portão reprovou em 3 rodadas seguidas, quase todas por ambiente, e abriu 4 Tasks de correção (Q-S6 a Q-S6d).
- Cada rodada refez a qualidade inteira e os 49 cenários, também depois de correções só na ferramenta de prova.
- O `validation.md` citava a prova das rodadas 1 e 2, e só existia a da última.
- O achado só podia voltar ao dev ou ao Arquiteto, em texto livre.
- A medição e o julgamento do portão caíram em `n/a · sprint-6` no consumo, e o "## Agora" mostrou como trabalhando agentes encerrados havia 37 min.

**Correção:**
- **Portão por marcos** (`scripts/checks/gate.ps1`, novo; chamado pelo `run.ps1 next`; estado em `sprints/<n>/gate.json`).
  - **A · ambiente não é veredito:** o `accept` com `environment` não conta como medição; o `next` manda `target.ps1 -Repair` e `accept.ps1 -Task S<n> -Resume`; na 2ª vez seguida, ou com `configuration`, formulário ao stakeholder — sem QA, `Q-S<n>` nem Arquiteto.
  - **C · base por frente:** a **árvore de produção** (`Get-ProductionTree`: os arquivos versionados menos os de teste e menos o novo `guards.json → quality.toolingPaths`) e o **conjunto de cenários** (`Get-ScenarioSetHash`). O `quality.ps1` e o `accept.ps1` gravam `prod`; o `accept`, também `app` e `scenariosHash`. O `result.json` antigo, sem `prod`, compara a árvore inteira, como antes.
  - **D · rodada focada:** o operator recebe só o comando vencido; o QA recebe as frentes a julgar, as que ficam como estavam e os achados abertos.
  - **E/F · causa com dono:** o `validation.md` traz `## Frentes` e `## Achados` (ID `S<n>-F<k>`, `Cause`, `State`; `Read-ValidationFindings`). Rota em série: `requirement` → PO · `screen` → UX · `design` → Arquiteto · `scenario` → QA · `code` → `Q-S<n>` (que cita os IDs) · `environment` → reparo. Cada dono grava `sprints/<n>/gate/<ID>.md` com `**Resolution:** done | code | debt`. Causa fora da lista volta ao QA só para classificar; dono disparado 2 vezes sem resolução vai ao stakeholder. Sem a tabela nova, o caminho de antes.
  - **H · prova da rodada:** antes de cada rodada, `Copy-Proof` leva o resultado e as capturas para `sprints/<n>/proof/S<n>/round-<k>/`, sem os logs brutos; o QA lê e cita de lá.
- **B · `accept.ps1 -Resume`:** reaproveita o PASSOU da rodada anterior com a mesma identidade do app (android: hash do APK; web: `targets.web.appSources` ou a árvore de produção) e o mesmo texto do cenário; roda o resto. O `progress.json` guarda todas as linhas, para retomar depois de uma queda. Vale no executor do projeto (com `{only}`). Identidade ilegível roda todos.
- **Causa no GAP do dev** (`run.ps1 done -Result gap`): a linha `**Cause:**` (a mesma lista, mais `appearance` e `process`); `-Cause` ao lado do `-Nature`, e os nomes antigos são sinônimos. `requirement` vai ao PO (antes, `produto` ia direto ao formulário), `screen` ao UX e `scenario` ao QA.
- **Prova da Task** (`close.ps1 -Apply` com ✅): `sprints/<n>/proof/<ID>/{verify,accept}/`, sem logs.
- **Quadro e consumo:**
  - `kanban.md` com a seção `## Validação do sprint` (`Format-GateSection`, em palavras simples), e o `/team-status` com a linha "Revisão final".
  - A G16 reconhece `S<n>` e `S<n>-F<k>` e grava `gate_round`; o `consumption.ps1` dá as unidades "validação do sprint" e "correção do portão", trata a 2ª rodada como retrabalho e escreve a tabela "Por rodada do portão".
- **Registro de agentes** (`hooks/common.ps1` `Test-AgentStale`, `Remove-StaleAgents`): o registro sem ação há 20 min ou mais, e sem filho vivo, aparece como "sem sinal desde HH:mm — provavelmente encerrado" no "## Agora" e no `/team-status`. O `next` e o `start` o tiram do `.active-agents` para o `.interrupted`, com uma linha e o `run-log.md`.
- **Papéis e documentos:** `sprint-run.md`, `sprint-validation.md`, README e agentes do QA, PO, UX, dev e executor, `gap.md`, `sprint-backlog.md`, `scenario-language.md` §6, `how-to.md`, `hooks/COVERAGE.md`; o bloco v3.63 no changelog do processo (v3.60 relocada para o arquivo).

**Testes novos** (`run-check-tests.ps1`, marcados v3.63.0): 20 casos do portão, do `-Resume`, do quadro, do consumo, do `Get-WorkId` e do registro de agentes, mais 2 de GAP (`screen` → UX, `scenario` → QA). Os casos de GAP da v3.57 passaram aos nomes novos, com os antigos como sinônimos.

**Suítes:** check 625 casos — 617 verdes na rodada completa; os 8 restantes eram os roteiros antigos do `accept` (v3.54.2, v3.62.0, v3.62.3), que extraem uma lista fixa de funções e não carregavam as do `-Resume`: com as funções na lista, os blocos deles rodaram de novo em 13/13 · guard 362/0 · release C3 ok.

**Fica de fora:**
- O aviso no `close.ps1` de prova citada que não existe (plano §2.7): a cópia para `proof/` tira a causa; fica para quando o campo mostrar um caso.
- O aceite do sprint pelo executor do projeto (`targets.<alvo>.command`), como na v3.62.3.

---
## v3.62.3 — 2026-11-17

**Branch:** `fix/v3.62.3` a partir de `develop` (`ce69149`, v3.62.2 mesclada) · **Processo:** addendum v3.62.3 (o executor de cenários do projeto roda pelo `accept.ps1`)

Origem: sprint 6 do garden, Q-S6d (17/11). O stakeholder estranhou não conseguir acompanhar o aceite.

**Sintoma.** O plano da Q-S6d declarou `**Aceite:** não roda` e mandou provar os 49 cenários por um script do projeto (`prova-cdp.mjs`, que lê os mesmos `.scn`), rodado pelo operator numa pasta de job. A prova ficou fora da trava do alvo e sem `progress.json`. Ninguém sabia qual APK estava no emulador, e as capturas e o resultado ficaram fora de `.team-project/accept/`, onde o `close.ps1`, o `/team-status` e o QA procuram. A sessão chegou a dizer que "a QA precisa aceitar esse formato".

**Causa.** O plano só sabia dizer `não roda`, e esse modo leva os cenários aos testes do plano: o `close.ps1` deu `R7-aceite n-a` e nada conferiu o alvo. O motivo citado (D-16, "o `accept.ps1` no android não acha id do app") era do `uiautomator`. Desde a v3.62.0 o `accept` tem `locator: cdp`, e o `guards.json` do garden já o declarava.

**Correção:**
- **``**Aceite:** comando — `<cmd>` ``** (`lib.ps1` `Get-PlanAccept`, `Expand-AcceptCommand`, `Read-AcceptCommandLines`; `accept.ps1` `Invoke-AcceptCommand`, `Invoke-AcceptCommandRun`, `Find-AcceptShot`, `-Command`).
  - O `accept.ps1 -Task <ID>` lê a linha do plano e faz o de sempre: trava, pré-voo e reparo, APK velho, instalação e `targets.<alvo>.baseline` depois de instalar (decisão do stakeholder: o preparo é do plugin).
  - No lugar do executor interno, chama o comando um `.scn` por vez. `{scn}` é o arquivo, `{out}` a pasta da prova (`accept/<seg>/<ID>/cmd/<arquivo>`), `{only}` os cenários da Task nele e `{task}` o ID. Cada um vira um argumento entre aspas.
  - O resultado vem das linhas `<SC-ID> PASSOU|FALHOU|NÃO EXERCITADO [detalhe]` da saída (decisão do stakeholder: pelas linhas — o executor do garden já imprime assim). Cenário da Task sem linha conta como FALHOU.
  - Exit 2 sem linha = uso (exit 2). Exit 4 ou tempo esgotado por arquivo (`targets.<alvo>.commandTimeoutMin`, padrão 5 min por cenário, mínimo 10) = FALHA DE AMBIENTE (exit 4).
  - O que falhou é repetido uma vez, sozinho, quando há `{only}`.
  - `progress.json` a cada arquivo; `result.json`/`result.md` de sempre, com `executor: "comando"`, o comando e `runs` (arquivo, cenários, exit, segundos, log). O `close.ps1` e o `/team-status` o leem sem mudança.
  - O comando passa pelo filtro da regra 35: instalação, rede, push e destrutivo saem com exit 2. Sem `{scn}`, exit 2.
- **Cenários no alvo** (`Get-PlanScenarios`, `Get-SprintTasks` `AcceptCommand`): com `comando`, os cenários ficam no alvo. O cartão e o `start` mandam o `accept.ps1` e dizem que ele roda o executor do plano — e que o executor direto não vale.
- **Regra 34** (`plan.ps1`): `**Aceite:** comando` sem `{scn}`, com comando proibido ou com `**Cenários:** nenhum` reprova; sem `{out}`, avisa. `**Aceite:** não roda` que cita um script do projeto (`*.mjs`, `*.js`, `*.ps1`, `*.py`…; os scripts do plugin não contam) reprova e aponta o `comando`.
- **CRLF** (`Get-PlanVerification`, `Get-PlanAccept`): a linha do cabeçalho seguida de `\r\n` não era lida (o `$` do .NET não casa antes do `\r`). Achado nos testes desta entrega; a **Verificação:** tinha a mesma falha.
- **Papéis e contrato:** `standards/scenario-language.md` §5 (executor do projeto), modelo de plano e `external-plan.md`, `plan-rules-why.md` (34), `developer.md`, `operator.md`, `quality-assurance.md` (cenário provado fora do `accept` não é evidência de aceite).

**Testes novos** (`run-check-tests.ps1`, marcados v3.62.3):
- regra 34: `comando` ok; `não roda` com `prova-cdp.mjs` reprova (com `accept.ps1` não); sem `{scn}` reprova; com `npm install` reprova; com `comando` os cenários ficam no alvo;
- `accept -ParseOnly` mostra o executor do plano; `-Command` sem `{scn}` ou com `git push` sai 2 antes do alvo;
- ponta a ponta no alvo web: o reparo sobe o servidor, um `.scn` por vez, cenário sem linha = FALHOU (exit 1), `result.json` com `executor`, `commandFrom` e `runs`, `progress.json`, trava devolvida;
- repetição só do que falhou (passou na 2ª, falhou nas 2), exit 4 do executor com a última linha e quantos ficaram de fora, exit 2 sem linha.

**Teste corrigido:** o caso da v3.62.2 "rodada terminada sem ninguém recolher" esperava 12 s fixos por uma rodada que leva ~15 s (build, suíte de 9 s e o processo próprio) e falhava sempre, também na `develop`. Agora espera o `job.exit` da rodada (até 60 s).

**Suítes:** check 603 casos (602 na rodada completa; o 603º é o caso acima, verde depois do ajuste, com o bloco da v3.62.2 inteiro em 10/10) · guard 362/0 · release C3 ok.

`melhorias/`: cinco planos e relatórios antigos saem da pasta (limpeza do stakeholder).

**Fica de fora:**
- O aceite do sprint inteiro pela sessão (`run.ps1`, portão do QA) não lê plano de Task e continua no executor interno. Um projeto cujo executor interno não serve ainda não tem `targets.<alvo>.command` no `guards.json`.
- O garden: trocar o `não roda` da Q-S6d por ``**Aceite:** comando — `Set-Location source; node scripts/alvo/prova-cdp.mjs --task {task} --cenarios {scn} --only {only} --saida {out}` `` (ou rodar o `accept` com o `locator: cdp` que ele já declara) é decisão do projeto.

---
## v3.62.2 — 2026-11-17

**Branch:** `fix/v3.62.2` a partir de `develop` (`5ae0188`, v3.62.1 mesclada) · **Processo:** addendum v3.62.2 (comando longo em processo próprio; ninguém encerra o turno para esperar um comando)

Origem: sprint 6 do garden, Q-S6d (16–17/11). O stakeholder pediu "uma solução definitiva para esse ponto pq travou o processo por diversas vezes".

**Sintoma.** A suíte completa do projeto (17–25 min, `verify.timeoutMinutes` 25) morria no meio, e o run parava até alguém digitar. Foram 7 instâncias de dev numa Task, e uma suíte rodada à mão (`manual-suite.log`) para escapar.

**Causa.** A chamada do `verify` passava dos 600 s da ferramenta, que a movia para segundo plano. O dev seguia a regra da v3.53.3 e encerrava o turno com `ESPERANDO`, contando com o aviso de conclusão. O Claude Code responde assim nesse caso: "it is terminated when you give your final response and no notification can follow that — so do not end your turn to wait for it". O aviso não vinha, e o executor e a sessão esperavam por ele. O registro de agentes mantinha o dev "vivo, aguardando", e o watcher respondia "vivo".

Medido nas transcrições de 30 dias desta máquina: a mesma chamada (subagente, `timeout` 600000, estourou os 600 s) recebe ora "You will be notified when it completes", ora o encerramento. O encerramento aparece nas versões 2.1.308, 2.1.310, 2.1.325 e 2.1.326; na 2.1.326, também na sessão principal e no `run_in_background` explícito.

Medido em ensaio: o encerramento leva a árvore inteira, e o filho de `Start-Process` morre junto. O processo criado pelo WMI sobrevive, na mesma sessão do Windows e com o mesmo PATH. A regra do plugin dependia de um comportamento que o Claude Code não garante.

**Correção:**
- **Rodada desacoplada** (`scripts/checks/lib.ps1`: `Start-DetachedJob`, `Get-DetachedJob`, `Wait-DetachedJob`, `Stop-DetachedJob`; executor novo `scripts/checks/detached-run.ps1`).
  - O comando roda num processo criado por `Win32_Process.Create`, fora da árvore do Claude Code.
  - O ambiente de quem chamou vai num arquivo do TEMP, que o executor lê e apaga na partida.
  - A saída fica em `job.out`/`job.err` e o código de saída em `job.exit`.
- **`verify.ps1`** (focused, full e mutation; o `check` não muda). A chamada só acompanha a rodada, por até 480 s.
  - Terminou: a saída e o exit code são os da rodada, como antes.
  - Não terminou: **exit 3 "RODANDO"**, com o passo em curso.
  - O mesmo pedido de novo volta a acompanhar a mesma rodada, sem abrir outra.
  - Outro pedido da Task enquanto ela roda: exit 5 (OCUPADO), ou espera com `-WaitBusySeconds`.
  - Rodada que caiu sem resultado: a chamada diz e abre outra; caindo de novo na mesma chamada, exit 4.
  - Rodada terminada que ninguém recolheu: entregue se a árvore é a mesma, senão roda de novo.
  - O `-Kill` encerra a rodada desacoplada e a árvore dela.
  - Sem `-MaxMinutes` explícito, a rodada roda tudo de uma vez. O orçamento por chamada existia por causa dos 600 s, que não valem mais para ela.
  - `TEAM_VERIFY_INLINE=1` roda como antes.
- **`detach.ps1`** (novo): o mesmo contrato para qualquer comando longo do operator, com a pasta do job, `output.log` e `-Kill`.
- **`run.ps1`:**
  - O `done`, com o verify da Task em processo próprio, não fecha nem espera o aviso: manda `run.ps1 start`.
  - O `start` e o `next` seguem com a rodada viva, e o dev novo a reencontra pelo mesmo comando. Rodada travada continua indo ao POSSÍVEL TRAVAMENTO.
  - Agente vivo só por ter encerrado com `ESPERANDO`, sem comando acompanhável da Task, não conta como vivo para o `next`, o `start` e o watcher (`Select-LiveAgents`; `Test-AgentOnlyWaiting` em `hooks/common.ps1`).
  - O prompt do dev não manda mais encerrar o turno.
- **G14** (`hooks/pre-tool.ps1`):
  - `run_in_background` negado a todo papel durante o run, o operator incluído, com a rota do `detach.ps1`.
  - O comando de dentro do `detach.ps1 -Command "<…>"` passa pela mesma conferência dos trechos, e a negação cita o trecho de dentro.
  - Dev e executor rodando a suíte por dentro do `detach.ps1` são negados como a suíte direta.
  - As rotas do `Start-Sleep`/`Wait-Process` e da suíte direta apontam o processo próprio.
- **Papéis:** `developer.md`, `roles/developer/README.md`, `operator.md`, `task-runner.md`, `sprint-run.md`, `hooks/COVERAGE.md` e o addendum v3.62.2 no changelog do processo.

**Testes novos:**
- **`run-check-tests.ps1`:**
  - full mais longo que a espera sai com exit 3;
  - outro pedido com a rodada viva sai com exit 5;
  - o mesmo comando entrega o resultado;
  - **a árvore de quem chamou encerrada no meio da suíte, e a rodada sobrevive**;
  - rodada caída é refeita;
  - rodada não recolhida é entregue na mesma árvore;
  - o `-Kill` não deixa processo vivo;
  - `detach.ps1` sai com exit 3, depois exit 5, e por fim com o exit do comando e o log;
  - o `done` e o `start` com o verify em processo próprio;
  - o `next` com `ESPERANDO` sem comando vivo segue, e com o verify vivo espera.
- **`run-guard-tests.ps1`:**
  - operator com `run_in_background` negado;
  - `detach.ps1` com o comando de dentro liberado ou negado, e sem aspas;
  - `-Kill`;
  - suíte por dentro do `detach.ps1`: negada ao dev, liberada ao operator.

**Não testado em sessão real:** o sprint do garden com a suíte de 17–25 min do começo ao fim, sob o Claude Code 2.1.326. A prova de campo é retomar a Q-S6d.

## v3.62.1 — 2026-11-17

**Branch:** `fix/v3.62.1` a partir de `develop` (`4d35ae4`, v3.62.0 mesclada) · **Processo:** sem mudança

Origem: ensaio do braço NT do benchmark (`melhorias/plano-virada.md`, passo 3), antes de qualquer braço rodar. Decisão do stakeholder em 17/11 (formulário): corrigir antes de congelar.

**Sintoma.** Em projeto Android, o `verify` caía com exit 2 ("o processo não pode acessar o arquivo `…full-build.log`") logo depois de um build **verde**. Medido 3 de 3 vezes no código do N-forte-r1 do SunScape.

**Causa.** Com `org.gradle.jvmargs` diferente da JVM cliente (o padrão de projeto Android), o Gradle sobe um daemon de uso único mesmo com `org.gradle.daemon=false`. O daemon herda a saída redirecionada e fica órfão: o `gradlew` sai antes, e o `Stop-ProcessTree` não o alcança pela árvore. Ele segura o log e o `.err` por alguns segundos. O `Invoke-ProjectCommand` (`lib.ps1`) esperava 200 ms fixos e então lia o `.err` e acrescentava ao log com `ReadAllText`/`AppendAllText`, que não compartilham o arquivo. O código é o mesmo desde a v3.51.0: o P-r1 (v3.51.3) passou porque ganhou a corrida.

**Correção** (`scripts/checks/lib.ps1`):
- `Read-LogText`: lê com `FileShare.ReadWrite`, sem brigar com quem ainda escreve. Usada no `.err` e no `Get-Decisive`.
- `Add-LogText`: espera o log ficar livre (até 30 s), depois grava compartilhando a escrita e, se ainda assim não der, devolve `$false`. Nunca derruba a rodada nem escreve no stderr: um aviso ali derrubaria quem chama o `verify` com `2>&1` e erro fatal, como a própria suíte caiu na primeira versão desta correção.
- A remoção do `.err` não lança mais.

Medido: com um órfão de ~4 s, a chamada termina em 5 s (antes: exit 2). Com um órfão que não solta o arquivo, ela grava pelo caminho de reserva aos 30 s e segue.

**Testes novos:** caso `v3.62.1 log preso por órfão` na suíte de conferências, com quatro situações: órfão real de ~4 s; arquivo preso por quem escreve compartilhando; arquivo exclusivo (devolve `$false`, não lança, stderr vazio); `Get-Decisive` com o arquivo aberto.

**Não testado em sessão real:** o `verify full` de um braço do benchmark do começo ao fim (é o ensaio do passo 3 do plano da virada, que roda em seguida).

## v3.62.0 — 2026-11-16

**Branch:** `feat/v3.62.0` a partir de `develop` (`432680e`, v3.61.0 mesclada) · **Processo:** v3.62 (a prova do app híbrido no aparelho é de primeira classe; a CONFIGURAÇÃO DO ALVO vai ao stakeholder) · **Plano:** `melhorias/plano-v3.62.0.md`

Origem: item 25 de `note.md`, que absorveu o antigo item 2 e o sub-item do `content-desc` do item 8. Em app híbrido (WebView), o `accept` no alvo `android` não achava nenhum id. As WebViews atuais não publicam o id HTML no `uiautomator`, e o `aria-label` chega como `text`, não como `content-desc`, como medido em campo (Android 15, WebView 124). Por isso, cada Task com cenário no alvo virava decisão do Arquiteto e "prova por outro executor, com desvio registrado".

Decisões do stakeholder em 16/11:
- versão com plano;
- `assert-count` e `assert-order` valem para a **lista inteira**;
- revogada a espera pelo espelho do id no `aria-label`;
- **correção genérica**, para qualquer app híbrido, com o que é de um projeto vindo por configuração.

1. **`targets.android.locator = "cdp"`.** Os verbos de tela (`tap`, `type`, `select`, `slider` e `assert-*`) vão pelo DevTools Protocol da WebView. O ciclo de vida (instalar, `reset`, `seed`, `baseline`, `launch`, `back`, `clock`, `font-scale`, captura) continua no `android.ps1`.
   - **Conexão:** pid do app → socket `webview_devtools_remote_<pid>` → `adb forward tcp:0`. A porta é livre e escolhida pelo `adb`, nunca a 9222, que é também a do Chrome headless do Karma.
   - **Forward:** é refeito quando o pid muda e removido no fim do `accept` e pelo `target.ps1 -Kill`.
   - **Chamadas:** uma chamada do Node por passo, com prazo (`targets.android.cdp.stepTimeoutSec`, e `callTimeoutMs` em cada chamada CDP). Medido: **368 ms por passo** (30 passos, Chromium de desktop), dentro do orçamento de 0,5 s do plano. O modo "cenário inteiro" não foi construído.
   - **Configuração por projeto** (`targets.android.cdp`): `pageUrl` (regex da página do app no `/json`), `readyExpr` (app pronto depois de abrir), `failExpr` (tela de falha do próprio app → FALHOU), `hiddenScopes` (áreas do DOM fora da tela, como páginas em cache), `readyTimeoutSec`, `stepTimeoutSec`, `callTimeoutMs`. Nenhum app id, rota, seletor nem framework fixo no plugin.
   - **Node 22+** (`fetch` e `WebSocket` globais), CDP cru, sem dependência. O executor nunca chama `Page.navigate`.
2. **Uma implementação dos verbos de tela para todo alvo que fala CDP** (`targets/cdp-verbs.js`) e uma leitura do DOM (`targets/dom-probe.js`):
   - o `web-runner.js` usa os mesmos verbos pela sessão CDP do Playwright, com clique de mouse;
   - o `android-cdp.js` usa a WebView, com toque por dedo;
   - a semântica está escrita uma vez em `standards/scenario-language.md` (novo).
3. **CONFIGURAÇÃO DO ALVO** (`accept` exit 4, campo `configuration` no `result.json`, mensagem que diz o que corrigir):
   - APK sem a depuração da WebView (nomeia o `android.webContentsDebuggingEnabled` do Capacitor e o `WebView.setWebContentsDebuggingEnabled` dos demais);
   - Node < 22;
   - mais de uma página sem `cdp.pageUrl`;
   - com o `uiautomator`, a tela do app ser uma WebView sem nenhum id do app. Isso é conferido **antes do 1º cenário** e substitui o `Test-IdsHidden` / IDS NÃO PUBLICADOS da v3.57.1, que só disparava depois de 2 cenários falharem.

   O `run.ps1 done -Result env` leva a configuração ao stakeholder: 🔴 "configuração do alvo", rota `configuracao-do-alvo`, sem reparo, sem dev, sem Arquiteto e sem reabertura automática. O `run.deviceProofFallback` não se aplica a ela. Um `result.json` antigo com IDS NÃO PUBLICADOS é lido como configuração.
4. **Remendos retirados:**
   - o comentário C2 do `android.ps1` (o id HTML "chega como resource-id puro"), que é falso;
   - o recurso ao `content-desc` no `Find` (v3.57.1);
   - o texto "outro executor, com desvio registrado" do `accept`;
   - o ramo IDS NÃO PUBLICADOS do `run.ps1`;
   - no modelo `guards.json`, o nome de container de um projeto, que virou `meu-emulador`.
5. **Mudança visível para projetos existentes**, que é correção de semântica (§4 do plano):
   - no `web`, `assert-absent` não conta elemento não renderizado; id repetido vale pelo primeiro renderizado; `type` em web component acha o campo interno; `tap` faz hit-test e reprova toque coberto;
   - no `android/uiautomator`, `type` **substitui** o valor (`MOVE_END` + `DEL` × tamanho + texto, antes inseria no cursor) e recusa texto fora do ASCII com o motivo, em vez de corrompê-lo calado.

6. **Decisões do stakeholder no fecho (formulário de 16/11):**
   - **Guia e rituais:** o `how-to.md` ensina o `locator: "cdp"` e a CONFIGURAÇÃO DO ALVO. O `rituals/team-init.md` o propõe para stack híbrida. O `rituals/team-update.md` ganhou o passo **7o**, que propõe o `locator` ao projeto híbrido existente sem gravar sem o formulário.
   - **Tela do próprio Android com `cdp`:** é provada por teste (`standards/scenario-language.md` §3). O modo misto é o item 26 de `note.md`.
   - **Nome de projeto como procedência:** neutralizado para "projeto piloto" nos documentos do plugin (97 menções). Os changelogs e os comentários de script ficam como histórico.

**Testes novos:**
- `tests/parity.js`, com a página neutra `tests/fixtures/parity/index.html` e 15 cenários em `parity.scn`. Cobre: `type` em campo com texto, web component com `textarea` em shadow root, página em cache com id repetido, `display: contents`, camada cobrindo o toque, lista de 40 itens fora da janela, faixa horizontal, `select` nativo e de botões, `slider`, texto fora do ASCII, `display: none`, `checkbox` e id inexistente. Roda pelo CDP num Edge/Chrome headless com toque emulado (o caminho do `locator: cdp`, sem emulador) e pelo `web-runner.js` quando `PARITY_PLAYWRIGHT_ROOT` resolve o Playwright. Medido em 3 rodadas seguidas: **cdp 15/15 · web 15/15**. Na suíte, sem Playwright, o web sai NÃO EXECUTADO, nunca verde.
- No `run-check-tests.ps1`:
  - localizador CDP (pid, socket, forward `tcp:0`, mesmo pid não refaz, pid novo refaz, limpeza só deste aparelho);
  - configuração com os padrões;
  - socket ausente = CONFIGURAÇÃO;
  - app fechado = falha do passo;
  - `Test-HybridWithoutIds`;
  - `type` do `uiautomator`;
  - `Find` sem `content-desc`;
  - `accept` parado na configuração (exit 4 e `configuration`);
  - `done -Result env` com `configuration` e com o IDS NÃO PUBLICADOS antigo;
  - `deviceProofFallback` sem efeito sobre a configuração;
  - o caso `ocultos` agora é ESTADO DE PARTIDA.

**Medido no desktop:** Edge headless não rola a página na vertical por gesto de toque (`dispatchTouchEvent` nem `synthesizeScrollGesture`), mas rola pela roda do mouse. A rolagem tenta, em ordem, gesto do sistema (`adb`, no aparelho) → arrasto → gesto sintetizado → roda, e confere a posição.

**Não testado em sessão real:** o `locator: cdp` num emulador com um app híbrido de verdade. O critério de campo está no plano, §7: `accept -Target android` com `type` que substitui e `assert-contains` lido do campo, `run.ps1 done` fechando pelo `result.json` sem decisão do Arquiteto, nenhum `NÃO EXERCITADA (ambiente)` por id e um id dinâmico confirmado em execução (o antigo item 2).

## v3.61.0 — 2026-11-16

**Branch:** `feat/v3.61.0` a partir de `develop` (`586731b`, v3.60.1 mesclada) · **Processo:** v3.61 (sprint 0: o backlog funcional abre sobre documentação conforme e ambiente de testes provado)

Origem: o stakeholder perguntou, em 16/11/2026, como usar QA, Sec, Arquiteto e PO em tarefas avulsas e propôs: "o processo de onboarding [é] o questionamento da onde está a documentação; se não existir, propor criá-la disparando uma atividade de sprint 0 … com a criação da documentação e do ambiente de testes; se existir, o sprint 0 irá revisá-la e adequá-la aos pontos de boas práticas … e somente assim iniciar um backlog funcional". A avaliação trouxe cinco ajustes, que ele aceitou: liberar por área, régua verificável, documentar como é (sem refatorar), ambiente com condição de pronto objetiva e mecânica própria.

1. **O onboarding decide o sprint 0** (`workflow-ritos.md` §5a, passo 3). `foundation.ps1 assess` classifica cada documento do SDD (`00`–`06`) e cada frente do ambiente como **ausente · fora do padrão · conforme**, e o projeto como **retomada** (há código) ou **novo**. Com código, o caminho é o sprint 0; sem código e sem documentação, o brainstorm. Dispensar é decisão do stakeholder, com o risco registrado.
2. **`/sm sprint0 plan · run · review · area <área>`** (`workflow-sprint0.md`, novo), guiado por `scripts/checks/foundation.ps1`:
   - `plan`: o quadro `sprints/0/foundation.md` com um item por documento (criar ou revisar contra o código) e por frente de ambiente, e **um formulário de escopo**: as áreas da 1ª onda e a autorização para a sessão gravar o `guards.json`;
   - `run`: laço `foundation.ps1 next`. PO (`00`–`02`, `06`) e Arquiteto (`03`–`05`) escrevem o sistema **como ele é**. Cada documento fecha com a **régua** e com o ✅ do QA em `evidence/conformance.md` (régua + amostra `arquivo:linha` + verificabilidade). Ambiente: plano do Arquiteto, o dev pelo escopo da G9, a sessão grava o `guards.json` proposto, depois baseline refeita e um cenário ponta a ponta rodado no alvo. Três devoluções levam o item a 🔴;
   - `review`: o PO apresenta o que mudou, os achados e a dívida (já como itens do backlog); **um formulário de aceite**; `foundation.ps1 close` só grava com a régua completa ok;
   - `area`: reabre só a área que o backlog vai tocar (`01`, `02`, `04`, `05`), sem fechar o backlog das áreas já documentadas.
3. **A régua** (`foundation.ps1 check [-Item]`):
   - `00` com `OBJ-nnn` e "Como saberemos";
   - todo `RF` com critério de aceite e "Como verificar", e todo `RNF` com "Como verificar";
   - `02` com papel, fluxo e "Pontos de falha";
   - `03` com índice, `P-nnn` com consequência observável e a Ficha de Vinculação de Stack V1–V22 com valor em toda linha;
   - `04` com entidades e relacionamentos;
   - `05` com contrato de erro, ou "não se aplica — <motivo>";
   - `06` com uma versão e o índice do SDD;
   - `01` e `02` citam as áreas do escopo, e nenhum documento guarda marcador do modelo;
   - ambiente: `verify.suite`, `run.prereqs` no ar, baseline do sprint 0 e cenário ✅ com `sprint 0` no Histórico;
   - o documento com o nome do projeto (`requirements.md`, `architecture.md`, `api-spec.md`) é achado e revisado onde está, sem renomear, e a linha diz o nome do modelo; ID com área (`RF-CAN-01`) vale.
4. **G25** (`hooks/prompt-submit.ps1`): bloqueia `/sm sprint prepare` e `plan` quando a linha `Sprint 0 (fundação)` do `README.md` §2 existe e não diz **concluído** nem **dispensado**. O motivo e o caminho vão ao stakeholder, e o prompt não chega ao modelo. Projeto sem a linha (anterior à v3.61.0, como o garden) fica como está. A G21 passa a conhecer `sm sprint0 <modo>`.
5. **C2 (`project.ps1`)**: a linha R35 reprova sprint funcional com pacote aprovado e o sprint 0 exigido. A R15 deixa de cobrar o ① dos `03`–`05` aceitos no sprint 0.
6. **R35 nova e R14 ajustada** (`working-rules.md`, índice). No `prepare`, passo 1, a candidata precisa cair numa área documentada, e o requisito aceito no sprint 0 vale como ① e ②.

- Modelos novos: `templates/foundation.md` (SM), `quality-assurance/templates/conformance.md`, `architect/templates/foundation-env-plan.md`.
- Documentos: `commands/sm.md` (modo e pré-condições), `project-context.md` (§2, §8 e "Por onde começar"), `artifact-ownership.md` §1e, `deliverables/team-project/README.md` (a pasta do sprint 0), `workflow-sprint.md`, `team-update.md` (7n: projeto em andamento não ganha a linha; adotar é `/sm sprint0 plan`), `how-to.md` (cenários A e B), `README.md`, `hooks/COVERAGE.md`.
- Testes de conferência (+24): o `assess`; o `init` com a linha no README; o portão antes e depois; o formulário do escopo sem disparo; o dono disparado com o modelo e a régua; devolução pela régua e pelo QA; a Ficha com marcador; os 7 documentos em laço; o plano de ambiente, o escopo do dev gravado e apagado; o `guards.json` pela sessão; baseline e cenário; o `close` sem `-By` e com a régua ok; a `area`; o documento com o nome do projeto e os requisitos em lista; e o C2 R35 (concluído, sprint aberto sem o sprint 0, dispensado).
- Testes de guarda (+9): a G25 com o sprint 0 exigido, com o marcador do modelo, concluído, dispensado, desligada, sem a linha, e o `sprint run` fora dela.
- Suítes: 568 conferências (com 23 dos casos novos) e 356 guardas, nenhuma falha; o 24º caso (nomes do projeto e README em CRLF) rodou no bloco do sprint 0, 24 de 24; `release.ps1` (C3) ok.
- Correções durante a entrega:
  - "Não se aplica — o app é offline" não passava no `05`, porque a regex pedia três letras seguidas depois do travessão. O teste de fumaça pegou.
  - O `assess` rodado no garden (só leitura) dava os sete documentos como ausentes: o SDD dele existe, com nomes sem número. Agora o script acha o documento pelo assunto. A V12 da Ficha saía "sem valor" por causa de `<commit-base>` dentro de crases; código entre crases deixou de contar como marcador. Os "84 requisitos em lista sem seção própria" do `requirements.md` e a falta da V22, do índice e dos princípios `P-nnn` no `architecture.md` são achados reais.
  - As regex de fim de linha ([^\r\n]*$) não casavam numa linha terminada em CRLF, e o README de projeto no Windows teria a linha do sprint 0 duplicada em vez de atualizada. Agora a linha é trocada no lugar, com o fim de linha do arquivo; o teste usa README em CRLF.

---

## v3.60.1 — 2026-11-15

**Branch:** `fix/v3.60.1` a partir de `develop` (`6341ae3`, v3.60.0 mesclada) · **Processo:** addendum v3.60.1 (o time decide o que o stakeholder já respondeu)

Origem: análise pedida pelo stakeholder em 15/11/2026 das paradas do sprint 6 do garden que esperaram por ele ("quais ainda podem ser tratadas para o próprio PO, SM ou Arquiteto tomarem as decisões"), e depois "pode aplicar as propostas". Depois da v3.58.3, ainda subiram ao stakeholder:
- a prova no aparelho que não roda, 4 vezes com a mesma resposta;
- a mesma decisão duas vezes na T-090, porque ela não chegou ao plano;
- "arquivos soltos" de outra Task (T-093), em 3 formulários;
- o Docker desligado, em 4 formulários;
- "encurtar ou dividir" um plano que passou de 30 KB por causa das decisões de GAP;
- a pausa, que acabou com o `.active-run` apagado pelo Explorador.

1. **`run.ps1 prove -Task <T> -By <quem> -Because <motivo>`: a decisão "provar por teste" é aplicada inteira pelo script.**
   - Os cenários de tela viram `(teste)` na linha **Cenários:** do plano (que manda desde a v3.56.0) e na coluna do quadro.
   - O plano ganha a linha **Prova no aparelho pendente:**, e a Task entra em `sprints/<n>/device-pending.md`. O prompt do QA na validação do sprint passa a citar essa lista.
   - A Task em 🔴 volta a 🟨 e a rota ao stakeholder é apagada. A saída manda fechar com `run.ps1 done -Result ok`.
2. **Política do projeto: `guards.json` → `run.deviceProofFallback: "teste"`.** Quando o accept para em IDS NÃO PUBLICADOS ou no ESTADO DE PARTIDA, o `done -Result env` aplica o `prove` sozinho, sem formulário e sem 🔴. Sem a chave, a decisão continua com o stakeholder, e a saída manda oferecer, no mesmo formulário, gravar a política.
3. **Fim do laço "evidência incompleta" da T-090.** Quando o único reprovado do close é o R7-aceite, com o accept parado no estado de partida na árvore de agora, o `done -Result ok` vai à rota de ambiente (item 2), em vez de mandar outro dev rodar o mesmo accept.
4. **As decisões de 🔺 GAP não contam para o teto de 30 KB do plano** (`Get-PlanCoreKb`), no `plan.ps1` (regra 22) e no `run.ps1 start`/`next`. A linha do tamanho diz quantos KB ficaram fora. A Task já construída não vai à divisão nem ao stakeholder por crescer com as decisões.
5. **Arquivos alheios.** Na primeira vez da Task, antes do relatório do dev, o `run.ps1 start` grava em `handoff/<T-ID>-alheios.json` o hash de cada arquivo pendente no git.
   - O R7-margem do `close.ps1` ignora o arquivo que segue com o mesmo hash. Se a Task mexer nele depois, a cobrança volta.
   - A saída do start lista os alheios.
6. **Pré-requisitos do ambiente: `guards.json` → `run.prereqs`** (`name`, `check`, `start`, `waitSec`).
   - O `run.ps1 start` confere cada um antes do dev. O que não responde, ele sobe pelo `start` e espera o `check` passar.
   - Só o que não sobe vai ao stakeholder, pela rota de ambiente.
   - O modelo do `guards.json` traz o exemplo do Docker Desktop.
7. **`run.ps1 pause -Because <motivo>`.** Apaga o `.active-run`, o `.ask-route` e o `.safe-point`, registra a pausa no run-log e diz como retomar. A parada (d)/(e) do `sprint-run.md` passa a usar o comando.
8. **G24: uma pergunta por rota.**
   - O primeiro formulário marca a rota como `usado`. As refações nos 10 minutos seguintes passam (a G3 recusou a forma).
   - Outra pergunta é negada com o caminho: aplicar a resposta (`prove`, `mark`, `next`) ou `pause`.
   - A mensagem de negação ganha os caminhos novos: `prove`, arquivos alheios e id dinâmico declarado no código pelo Arquiteto.
9. **O `/team update` não retoma o run** (`team-update.md`, passo 9). Termina dizendo para reiniciar e digitar `/sm sprint run`, sem perguntar "retomar agora?".
10. **O reinício por teto de contexto avisa que é ponto seguro para atualizar o plugin** (linha PARA O STAKEHOLDER).

- Documentos: `stakeholder-question.md` (oito linhas novas em "a decisão é dele?"), `sprint-run.md` (paradas legítimas, pausa segura, G24), `team-update.md`, `deliverables/team-project/guards.json` (`run.deviceProofFallback`, `run.prereqs`).
- Fica com o stakeholder: liberar comando novo em `runCommands`. É fronteira de segurança, porque o comando roda sem pedido de permissão. O id dinâmico deixa de precisar do `guards.json`: o Arquiteto o declara no código (`// testid-dinamico:`), que o `ids` já aceitava.
- Testes de conferência (+9):
  - o teto sem as decisões (passa com 27 + 4 KB; reprova com 31 + 4);
  - o `prove`: plano, quadro, lista da validação, 🔴 → 🟨 e rota apagada; rodar de novo não duplica nada;
  - a política no `done -Result env`, sem formulário nem 🔴;
  - o `pause`;
  - os arquivos alheios: ignorado quando segue igual, cobrado de novo quando muda;
  - o `run.prereqs`, que sobe pelo `start` e falha com o motivo quando não há `start`.
- Testes de guarda (+2): a rota marcada como usada no primeiro formulário; outra pergunta com a rota já usada é negada.
- Suítes: 545 conferências e 347 guardas, nenhuma falha; `release.ps1` (C3) ok.
- Correção durante a entrega: o parâmetro do motivo se chama `-Because`. Como `-Why`, ele colidia com a variável `$why` do `next`, e o PowerShell não diferencia maiúsculas: o motivo do "alvo ainda fora" saía como uma letra só. O caso 9c da suíte pegou.

---

## v3.60.0 — 2026-11-15

**Branch:** `feat/v3.60.0` a partir de `develop` (`119077f`, v3.59.2 mesclada) · **Processo:** v3.60 (a ficha leva os trechos; o Arquiteto do plano lê uma vez e escreve · o kanban acompanha o prazo, com o registro técnico no consumo)

Origem: pergunta do stakeholder em 14/11/2026 sobre a H-M do garden, dividida em 3 Tasks, e o pedido seguinte: manter a divisão para o dev em Haiku e otimizar o Arquiteto. Medido nas conversas dos 3 Arquitetos do plano (sprint 6, US$ 9,02): 84 % do custo e 111 de 125 chamadas foram exploração antes do primeiro `Write`. A simulação calibrada nessas conversas apontou um Arquiteto por Task com os trechos prontos (≈ US$ 5,7, entre 4,4 e 6,9). Um Arquiteto para a História inteira saiu mais caro em todos os cenários (até US$ 13,6 explorando; 25 a 35 % acima com os trechos).

1. **A ficha leva os trechos.** O `run.ps1 next` copia para o recorte da ficha (`sprints/<n>/handoff/<T-ID>-ficha.md`) os trechos que ela aponta, com o número da linha:
   - **Código a ler:** aceita `caminho:a-b`, com faixas extras do mesmo arquivo na linha (`:c-d`, `:e`). `caminho:linha` copia 40 linhas a partir de 5 antes; `caminho` sozinho copia o arquivo inteiro só até 150 linhas.
   - **Fontes:** aceita `§2.5`, `§2–§7` e `§"título"`. O script copia a seção pelo título do markdown, ignorando os títulos que estão dentro de bloco de código.
   - Faixas sobrepostas se juntam num bloco por arquivo. O teto dos trechos é de 60 KB; o que passar vira nota "não copiado", com o motivo.
2. **Guia de escrita gerado do template.** O recorte traz a introdução, o esqueleto inteiro e a primeira frase de cada regra, com a linha dela no `implementation-plan.md`, mais a variante leve. São 19,5 mil caracteres, contra 34,8 mil do template. Não existe segunda cópia: se o template perder as marcas de forma, o guia sai vazio e o prompt volta ao de antes.
3. **Prompt do Arquiteto do plano.** Ele abre a ficha e o `context.md` na mesma chamada e escreve a partir deles. Não abre o template inteiro nem relê arquivo já copiado; o que faltar pede numa chamada só, em paralelo e no trecho, e registra em `**Li além da ficha:**`.
4. **Faixa fora do arquivo se corrige antes do plano**, como o caminho que não existe: o Arquiteto, numa instância curta, acha o trecho com Grep e escreve a faixa nova.
5. **As linhas da ficha andam com o código** (pergunta do stakeholder em 15/11: "uma tarefa pode modificar o código e assim as referências irão quebrar"). A ficha é escrita na Planning, e as Tasks das Histórias anteriores mudam o código antes do plano. No garden, S6, 6 de 60 faixas tinham andado: `migracoes.ts:1131` desceu 80 linhas com a T-089, e `plantio-form.page.ts` desceu 24 com a T-087.
   - O `run.ps1 next` traduz cada faixa pelo `git diff -U0` contra o disco. A base é o último commit antes da 1ª linha do `run-log.md`; para a ficha corrigida no run, é o commit da correção, gravado em `sprints/<n>/.ficha-base.json`.
   - O trecho é copiado no lugar novo, e o cabeçalho diz quanto andou e por qual Task (pela mensagem do commit).
   - Se o próprio trecho mudou, o script copia o de hoje e marca ⚠ para o plano conferir.
   - Seção (`§`) se acha pelo título, sem depender de linha. Sem git, as linhas valem como estão.
   - Conferido no garden: as 17 linhas da H-M que não mudaram caem no mesmo código hoje (deslocamentos de até 80); as 2 que a T-092 alterou saem com ⚠.

- Documentos: `breakdown.md` (abertura e regras 2, 3 e 6), `implementation-plan.md` (regra 28), `agents/architect.md`, `roles/architect/README.md`, `workflow-sprint.md` (Planning, passo 4), `sprint-run.md` (indicador). A entrada v3.57 do changelog do processo foi arquivada sem alteração.
- Testes: as conferências do recorte (5d2) passam a cobrir a faixa fora do arquivo, os trechos numerados, a seção do SDD com a subseção, o standard do plugin, a faixa exata com a faixa extra na linha e o guia, que é menor que o template e não traz o exemplo. Num projeto com git, cobrem ainda: a faixa deslocada por um commit de outra Task, o trecho alterado (⚠), a correção que grava a base e a ficha corrigida, que não é deslocada de novo. Nos quatro cenários do pacote externo, o `src/a.ts` de 1 linha passou a ter 3, porque a ficha aponta a linha 3. Pacote externo: +2 testes (os trechos na ficha do pacote; a faixa fora do arquivo antes do pacote).
- Testes do acompanhamento (+7): as quatro seções vão ao `consumption.md`; a previsão de cada parte (74 h por dia estimado no caso de teste); o farol Adiantado e o Atrasado, com o "agora" fixo (`TEAM_SCHEDULE_NOW`); o Mermaid e a tabela; o `mark.ps1` e a R24 do `close.ps1 -Post` no `consumption.md`. Três testes antigos passam a ler o `consumption.md`. O do `-Init` tira o arquivo do caminho em vez de apagá-lo. Suítes: 536 conferências e 345 guardas, nenhuma falha; `release.ps1` (C3) ok.

6. **Plano externo também** (pergunta do stakeholder em 15/11: "essa mudança não afeta o planejador externo?"). O pacote levava a ficha com as linhas da Planning e os arquivos de hoje em `files/`, e o roteiro mandava ler "o trecho que a ficha aponta". No caso da T-092, isso abriria `migracoes.ts` 80 linhas acima do código certo.
   - A ficha do pacote ganha os mesmos trechos, nas linhas de hoje, com o deslocamento e o ⚠.
   - O roteiro (`external-plan.md`, passo 2) manda citar as linhas dos trechos e ler em `files/` só o que faltar.
   - A faixa fora do arquivo volta à correção da ficha antes de o pacote ser montado.
   - O modelo do plano continua indo inteiro, porque o planejador externo não gasta a cota da conta.

**Acompanhamento do sprint (pedido do stakeholder em 15/11, na mesma entrega):**

7. **O kanban.md fica para acompanhar.** A **Série**, o **Registro de transições**, a **Rodada a rodada** e a **Espera de comando** passam ao `consumption.md` do sprint. No garden, S6, o `kanban.md` caiu de 85 KB para 12 KB.
   - A Série e o Registro continuam nascendo na Planning (linha 0) e vão para lá na primeira regravação do `kanban.ps1` no `sprint run`. Isso vale também para sprint já aberto, uma vez e sob as duas travas.
   - Todo script que lê ou grava esses dados (`mark`, `close`, `kanban`, `plain`, `team-view`, `run`, R24) os acha onde estiverem (`Get-RecordPath`).
   - O `consumption.ps1` passa a regravar sob a trava do arquivo, e o `## Registro` dele não confunde mais o Registro de transições.
   - Os Bloqueios continuam no `kanban.md`.
   - **Atenção:** a partir daqui, o `consumption.md` de um sprint aberto guarda o histórico do burndown. Apagá-lo (para recriar o consumo, por exemplo) apaga a Série e o Registro. O `kanban.ps1 -Init` só o cria quando falta e nunca o sobrescreve.
8. **Previsão de cada parte e do sprint, com farol.** O ritmo é medido no próprio sprint: horas de relógio desde a abertura ÷ unidades estimadas prontas.
   - Cada parte aberta no Kanban mostra "falta ~3,8 h · termina por volta de 15/11 às 15:50", na ordem da fila. A que está em construção desconta o tempo que já correu.
   - O Resumo (e o `/team-status`) ganha a linha **Prazo**: 🟢 No prazo · 🔴 Atrasado · 🔵 Adiantado, com a previsão de término.
   - O prazo vem, nesta ordem, do fim da Janela, da duração do sprint no README ou, com a estimativa em dias, da própria estimativa (o garden não tem data fixa).
   - Previsão depois do prazo é atraso. Folga acima de 15 % da janela é adiantamento. Sem parte pronta não há ritmo (⚪).
9. **Burndown visual.** Nova seção `## Burndown` no `kanban.md`, logo depois do Kanban, com o farol e o ritmo.
   - O gráfico é um Mermaid xychart: a linha real em azul (`#2a78d6`, primeira cor da paleta validada) e a ideal em cinza, do planejado a zero no prazo. Como o xychart não tem legenda própria, ela vai em texto acima.
   - Uma tabela traz a mesma conta (restante, ideal e uma barra por dia), que se lê no terminal e serve de versão acessível.
   - O ponto de hoje usa o restante do quadro. No garden, a Série marcava 0 com 2 partes abertas.
   - Conferido numa cópia do garden: 🔵 Adiantado, previsão 15/11 às 21:30 contra o prazo de 25/11 pela estimativa; o `consumption.ps1` e o `mark.ps1` gravaram no lugar novo.

Não muda: o dev recebe uma Task por vez, com até 6 arquivos; a Task sem ficha segue planejada numa instância por História.

---

## v3.59.2 — 2026-11-14

**Branch:** `fix/v3.59.2` a partir de `develop` (`b63e828`, v3.59.1 mesclada) · **Processo:** addendum v3.59.2 (R12: a consolidação dos documentos vivos é conferida, chega aos donos e é versionada)

Origem: pergunta do stakeholder em 14/11/2026, "toda tarefa gera a atualização do SDD? Quem faz? Sempre a documentação está atualizada?", e depois "faça as três correções no plugin". Medido no garden:
- a consolidação do sprint 5 está "feita" desde 09/11, mas `architecture.md`, `data-model.md` e os ADRs 0001 e 0011 continuam sem commit;
- a parte do `api-spec.md` entrou no commit da T-079;
- os 4 pedidos ao PO nunca foram aplicados. O `requirements.md` não muda desde 31/10, e o RF-MAN-02 ainda diz "um canteiro por vez", com o manejo em vários canteiros construído no sprint 5.

A Review conferia só a linha `**Estado:** feita`.

1. **"Feita" conferida no git.** O `run.ps1 next` lê a tabela `## Aplicado pelo Arquiteto`, no modelo novo `roles/architect/templates/docs-consolidation.md`. Cada documento citado precisa ter alteração pendente ou commit desde a 1ª linha do `run-log.md`. Sem mudança, o Arquiteto volta uma vez para aplicar ou mover para `## Sem mudança`; depois disso, vira pendência da Review. Um registro fora do modelo também leva o Arquiteto a reescrevê-lo, uma vez.
2. **Pedidos aos donos disparados.** A tabela `## Pedidos aos donos` leva cada dono (PO, UX, SM, QA) a ser disparado uma vez, com os documentos dele. "Aplicado" quer dizer que a impressão do documento (`git hash-object`) mudou desde que o pedido apareceu. O pedido não aplicado vai ao formulário da Review e ao `run-log.md`.
3. **Commit próprio da consolidação.** O script versiona só os documentos das duas tabelas, nunca `.team-project/`, em `docs(sdd): consolidação dos documentos vivos do sprint <n>`, separado dos commits das Tasks. O Arquiteto e os donos não fazem commit.
- O estado mecânico fica em `sprints/<n>/.docs-check.json` (do script), e cada passo acontece uma vez só.
- Testes: conferências +7 (fora do modelo, documento sem mudança, PO, SM, commit com a pendência na Review, sem repetição).

Não muda: a consolidação continua uma vez por sprint, no fim do `sprint run` (o SDD fica até um sprint atrás do código durante o sprint), e a trilha `fix` segue o ciclo de antes.

---

## v3.59.1 — 2026-11-14

**Branch:** `fix/v3.59.1` a partir de `develop` (`dc583d0`, v3.59.0 mesclada) · **Processo:** sem mudança de regra (correção do registro de agentes e do `verify` full)

Origem: análise do stakeholder em 14/11/2026 sobre "a Task demora muito para fechar", medida no sprint 6 do garden. A T-069b levou 77 min para 3 arquivos. Dois defeitos do registro de agentes custaram 32 min nela, e o `verify` full repetia a suíte de 10 a 25 min sem necessidade.

- **Executor "aguardando filho" de um dev que já tinha parado** (T-069b, 19:27–19:47: 20 min parados, 4 watchers seguidos). O `.active-agents` era lido, alterado e regravado por vários hooks ao mesmo tempo, sem trava. Às 19:25:26, a SubagentStop do dev e a PreToolUse do executor rodaram no mesmo segundo, e o dev voltou ao registro. O executor, ao parar de vez, ficou "aguardando filho", e o `run.ps1 next` esperou os 20 min do prazo. Depois, às 19:56, a parada de outro executor casou o velho pelo tipo e o remarcou com hora nova. Correção em `hooks/common.ps1`:
  - mutex nomeado por projeto em toda leitura-e-gravação do registro;
  - a remoção pelo tipo só toca registro ainda sem `agent_id`;
  - filho cuja última linha do `usage.jsonl` é posterior ao último sinal dele já parou: não segura o pai e sai junto;
  - no `Get-LiveAgents`, "aguardando filho" sem filho de rodada aberta vale só nos 3 min depois do fim do último filho. A exceção é o filho que parou com `ESPERANDO <comando>`: a SubagentStop grava `waiting: true` na linha dele, e o pai segue vivo como antes, porque o comando em segundo plano ainda acorda o filho.
- **Dois executores na mesma Task** (T-069b, 19:15–19:27). O dev encerrou o turno esperando o verify em segundo plano e saiu do registro. Acordado pelo fim do comando, voltou a agir fora do registro. O executor parou sem filho, o `run.ps1 next` não viu ninguém e mandou um segundo executor; os dois abriram GAPs em paralelo. Agora a primeira ação de um `agent_id` que já tem rodada no `usage.jsonl` o devolve ao registro, com a descrição, o item e o pai (`Update-ActiveAgent`, a PreToolUse passa o `session_id`).
- **`verify -Mode full` sem repetir a suíte à toa.** No garden, a suíte executa 2.935 testes em ~10 min (execução, não compilação). O sprint 6 teve 35 rodadas em 13 Tasks, ~950 min de verify. Mudanças em `scripts/checks/verify.ps1`:
  - build, lint, comando do plano e **ids de teste** rodam antes da suíte. Um deles reprovado, a suíte e a cobertura não rodam ("não rodou: …"). Na T-081, a suíte de 620 s rodou e o full reprovou só pelo testids;
  - full de novo na **mesma árvore e com o mesmo comando** reaproveita os comandos que saíram verdes e roda só os que falharam; a suíte que roda de novo leva a cobertura junto. Isso cobre o dev em instância nova só para a evidência e a segunda rodada do K-12, que antes refazia build e lint;
  - `-Fresh` roda tudo; o `result.json` grava `reused`, `reused_from` e `skipped`.
- Testes: guardas +5 (registro), conferências +9 (next com o filho parado há 6 min, há 1 min e com `ESPERANDO`; full com falha curta, reaproveitamento, check, `-Fresh`, árvore nova).
- Medido no sprint 6, o que a entrega teria poupado:
  - reaproveitamento na mesma árvore: a T-069a rodou 5 suítes sobre a mesma árvore (69 min), a T-079 3 verdes (41 min), e a T-081, a T-089, a T-092 e a T-067 também repetiram full verde. Estimativa de 130 a 150 min dos ~950 de verify;
  - registro de agentes: 20 a 40 min de espera parada (T-069b, T-089) e o único executor duplicado do sprint.

Não muda: o tempo de cada rodada da suíte (é do projeto) nem a instabilidade dos specs de Manejo que reprovavam em rodadas diferentes (K-12).

---

## v3.59.0 — 2026-11-14

**Branch:** `feat/v3.59.0` a partir de `develop` (`3d84ae5`, v3.58.4 mesclada) · **Processo:** v3.59 (a fala da sessão no `sprint run`, a ordem do `kanban.md`, a coluna **Para o stakeholder** na Planning)

Origem: pedido do stakeholder em 14/11/2026: "frases de conversação e posicionamento na sessão do orquestrador e no kanban … simples e mais diretas, que deem clareza do que está acontecendo para alguém de negócio entender, sem termos técnicos, que podem ser solicitados caso necessário". A avaliação foi aprovada por inteiro. Medido no sprint 6 do garden:
- o quadro do `kanban.md` mostrava só códigos (`T-069b`, `T-070a`);
- os bloqueios e as decisões ficavam no fim de 58 KB, depois das tabelas de tokens;
- o "## Agora" chegou a mostrar `QA | — | trabalhando`;
- o `/team-status` mostrava a T-069a "em execução" e PARADA, e na mesma tela "Fechada". Também contava "131 decisões" esperando o stakeholder, 98 delas já resolvidas;
- a sessão repetia o vocabulário do `run.ps1 next` (PRÓXIMA AÇÃO, R12, `.scn`, executor de Task, GAP).

Mudanças:
- **`scripts/checks/plain.ps1` (novo):** fonte única das frases para quem acompanha. Dá o nome de cada parte do sprint pela ordem: a coluna **Para o stakeholder** do quadro; sem ela, o título da História, com "parte k de m" quando há mais de uma Task; na correção do portão, "ajustes pedidos na revisão final". O código vai sempre no fim (`Geral: filtro Estado responde ao toque (T-081)`). Também traduz o papel (Desenvolvedor, Coordenador da tarefa, Qualidade (QA)…), a ação, a etapa e o motivo de parada em frase simples. As pendências do README §7 que ainda esperam o stakeholder saem sem as resolvidas, as guardadas, as em andamento e as repetidas.
- **`kanban.md` (`kanban.ps1`):**
  - abre pelo **`## Resumo`**, em palavras simples: objetivo, andamento ("12 de 22 partes prontas, cerca de 51% do trabalho estimado"), o que está em andamento, o que parou e por quê, o que precisa do stakeholder e o que vem a seguir;
  - o quadro passa a ser uma lista por etapa (em construção · em teste · paradas · sendo planejadas · na fila · prontas), com o nome de cada parte;
  - a ordem fica Resumo · Agora · Kanban · Controle · Fechamento. O registro técnico vai para o fim, sob **`## Detalhe técnico`** (Linha de base, Série, Registro de transições, Rodadas). Só se movem seções inteiras: os scripts acham cada uma pelo título, e o conteúdo fica igual (conferido na cópia do sprint 6 do garden: Controle, Série e Registro byte a byte, e a segunda gravação não muda nada).
- **"## Agora" (`hooks/common.ps1`):** coluna "Em quê" com o nome da parte e o papel com nome de gente.
- **`/team-status`:**
  - abre em palavras simples: andamento, quem do time trabalha agora e fazendo o quê, em andamento, parado, o que precisa de você e a seguir, e o quadro com os nomes;
  - `/team-status detalhe` (ou `técnico`, em qualquer ordem com o número do sprint) mostra a visão técnica de antes, respondida pelo hook sem token;
  - corrigido: a Task do registro (`.active-task`) que já está ✅ ou 🔴 não aparece mais "em execução" nem PARADA;
  - corrigido: "Esperando você" não conta mais as pendências resolvidas, guardadas, em andamento ou repetidas.
- **`run.ps1 next`:**
  - cada `PRÓXIMA AÇÃO` vem com a linha **`PARA O STAKEHOLDER:`**, por exemplo "Construindo …", "Planejando …", "Revisão final: …" e "Um teste de … travou; o time vai encerrá-lo e recomeçar sozinho";
  - o que ficou pronto ou parou desde o `next` anterior abre a linha ("Pronto: …", "Parou: … — <motivo>"), uma vez cada, pelo `.team-project/.stakeholder-seen`;
  - a sessão do `sprint run` passa a falar por essa linha, copiada (`sprint-run.md` §Fala ao stakeholder). O técnico só aparece quando o stakeholder pede.
- **`run.ps1 done`:** a Task fechada roda o `dispatch.ps1 -Clear` (passo 8). Antes, dependia de o executor de Task rodá-lo, e foi assim que o registro da T-069a sobrou.
- **Planning (`workflow-sprint.md` §5e passo 4, `templates/sprint-backlog.md`):** o PO escreve, na última coluna do Sprint Backlog (**Para o stakeholder**), o nome de cada Task como quem é de negócio a reconhece no app. A coluna é a última para os scripts que leem o quadro por posição não mudarem. Quadro sem ela: vale o título da História.
- **Textos:** `templates/kanban.md` (estrutura nova), `sprint-run.md` (§Fala ao stakeholder, verificação do SM, passo 8, §Marcador), `commands/sm.md`, `commands/team-status.md`, `how-to.md` (as duas visões do `/team-status` e a fala da sessão), `hooks/COVERAGE.md`.
- **Testes:**
  - `run-check-tests.ps1`: casos novos para a visão simples e o `-Detail`, a Task já ✅ fora de "em execução", as pendências resolvidas e repetidas, a ordem e o Resumo do `kanban.md`, o nome das partes pela coluna, pela História e pela correção do portão, e o `PARA O STAKEHOLDER:` com o "Parou" dito uma vez. Os casos que fixavam os textos antigos foram atualizados;
  - `run-guard-tests.ps1`: `/team-status 7 detalhe` e `/team-status técnico`.

**Não coberto:** o `fix run` segue sem a linha `PARA O STAKEHOLDER:`, porque não passa pelo `run.ps1 next`. O "Precisa de você" mostra as pendências do README §7 como estão escritas: pendência resolvida e não marcada como `[RESOLVIDO …]` continua contando (no garden, 22 abertas, várias já superadas — é a R34 do lado do projeto).

---

## v3.58.4 — 2026-11-14

**Branch:** `fix/v3.58.4` a partir de `develop` (`0519303`, v3.58.3 mesclada) · **Processo:** nenhum (a prova no alvo e o verify seguem os mesmos; muda quando o emulador fica ligado e o que o verify faz com pouca memória)

Origem: sprint 6 do projeto, pedida pelo stakeholder ("o motivo do problema de falta de memória, quais processos estão gerando essa situação"). Às 14:01 de 14/11, o Claude Code encerrou o `verify` full da T-081 em segundo plano, com a sessão ociosa ("stopped because the system is running low on memory"). A suíte do Karma estava no teste **2925 de 2926**, com 9 min 53 s: 10 min perdidos e a Task parada, e o dev não repetiu porque o aviso pede para não repetir. O Windows estava longe do limite de alocação: nenhum evento de falta de memória em 10 dias, e o arquivo de paginação de 22 GB com pico de uso de 179 MB. O que acabou foi a memória física livre.

Medido na máquina, cada etapa isolada: teste focado com pico de 2,0 GB em 24 s · lint 1,6 GB · build 2,3 GB · **suíte com cobertura: 12,8 min, média de 4,4 GB e pico de 6,6 GB** (o Node fica em 1,5 GB e o Chrome cresce de 1,3 para 5,0 GB) · build do APK: a VM do Docker foi de 1,4 para 4,8 GB e só devolveu a memória ~10 min depois · **emulador: 4,1 GB reservados o dia todo**. O `verify` já roda um comando por vez e encerra a árvore de processos de cada um. O que se somava à suíte era o que não é dela: o emulador ligado desde o accept das 11:55, que o primeiro accept da Task seguinte reiniciaria de qualquer jeito (`freshStart`), e a VM do Docker depois do build do APK.

Mudanças:
- **`target.ps1 -Release` (`targets/android.ps1` → `Get-AndroidReleaseBlock`, `Get-LocalEmulatorProcs`, `Stop-AndroidEmulator`):** desliga o emulador local do serial, achado pelo dono da porta do console (`emulator-5554` → 5554), porque o reparo do garden sobe o emulador pelo WMI, fora do registro do `-Kill`. Primeiro tenta `adb emu kill` (20 s); se não sair, encerra a árvore. Também encerra o que o próprio run registrou. Respeita a trava do alvo, então nunca roda no meio de um accept ou de um reparo. Não desliga emulador em container (serial de rede) nem emulador sem `repair`/`avd` declarado, porque o plugin não saberia religá-lo. Nesses casos sai com exit 4 e quem chama segue.
- **`run.ps1 start`:** desliga o emulador que sobrou da Task anterior quando o primeiro accept da Task ainda vai reiniciá-lo, ou quando a Task não tem cenário. Ele fica ligado na retomada de uma Task que já fez o primeiro accept. `targets.android.releaseBetweenTasks: false` desliga o comportamento. O prompt do dev diz para subir o emulador com `target.ps1 -Repair` só quando um comando do projeto precisar do aparelho (instalar o APK).
- **`accept.ps1` (`freshStartMinutes`, padrão 30):** no primeiro accept da Task, um emulador ligado há menos que esse tempo (o `-Repair` do dev, antes do `alvo:apk`) já conta como reiniciado. Sem isso, seriam dois boots (~2 min cada) por Task.
- **`verify.ps1` full, antes da suíte:** com memória física livre abaixo de `verify.minFreeMB` (padrão 6144; `0` desliga), desliga o emulador (`-Release`). Se ainda faltar memória, a suíte roda com uma linha `atenção:` que lista os maiores consumidores, no console e no parcial.
- **Encerramento por memória baixa:** o prompt do dev (`run.ps1 start`) e o `agents/developer.md` autorizam rodar o mesmo comando uma vez de novo. O `verify` full desliga o emulador e continua do parcial. Encerrado de novo, o dev para como exit 4 (ambiente: memória).
- **Textos:** `how-to.md` (emulador desligado durante a construção; memória antes da suíte, com a VM do Docker e o `.wslconfig` como responsabilidade do stakeholder); `deliverables/team-project/guards.json` (`verify.minFreeMB`, `releaseBetweenTasks`, `freshStartMinutes`).
- **Testes (`run-check-tests`):** pré-voo de memória com `TEAM_TEST_FREE_MB` (tenta liberar e avisa; `minFreeMB: 0` desliga; sem alvo android, só o aviso); `target.ps1 -Release` recusando sem reparo, com serial de rede e no alvo web; adaptador (bloqueios, porta do console, `freshStartMinutes`, uptime pelo `/proc/uptime`, porta vazia). Nenhum teste desliga emulador de verdade.

Fica no projeto, fora do plugin: o relatório `html` da cobertura no `karma.conf.js` (o gate só lê `coverage-summary.json` e `lcov.info`) e o crescimento do Chrome ao longo da suíte (H2 da investigação do sprint 5: sobras do Ionic entre os testes).

## v3.58.3 — 2026-11-14

**Branch:** `fix/v3.58.3` a partir de `develop` (`b629732`, v3.58.2 mesclada) · **Processo:** addendum v3.58.3 (R25 c ganha instrumento, a G24; o travamento segue a regra 5 do protocolo de espera; correção do plugin pedida pelo próprio stakeholder sai sem formulário)

Origem: avaliação do sprint 6 do projeto, pedida pelo stakeholder — "questões que poderiam ter sido decididas sozinhas subiram para minha decisão, parando o processo". Nos transcripts de 11/11 a 14/11, **22 formulários** chegaram a ele (sem contar as repetições que a G3 barrou). **12 contrariavam a regra vigente:** o cenário que só se prova por teste, que o `run.ps1` manda marcar "sem formulário"; o nome de teste que falta, que é 🔺 GAP do Arquiteto; a Task bloqueada com a fila andando, que vai ao par PO + Arquiteto (R25 c) — sozinha, a T-089 gerou 6 formulários e ~2h30 de espera por uma linha de teste, duas delas nascidas de uma premissa errada da sessão; "tento de novo?"; "retomo o sprint?" perguntado duas vezes dentro do `/team version`; dois planos para a mesma Task, que a conferência já recusava. **3 seguiam a regra, mas a regra perguntava cedo demais:** o POSSÍVEL TRAVAMENTO da T-067, 3 formulários em 15 min e 2 h parada à espera da resposta. **6 eram atualizações do plugin** (3.57.4 a 3.58.2), todas pedidas pelo próprio stakeholder e respondidas em segundos na opção recomendada. A G3 conferia a forma de cada pergunta; nenhuma guarda conferia se ela cabia na janela de R25 (c).

Mudanças:
- **G24 (nova, `hooks/pre-tool.ps1`):** na sessão que conduz o `sprint run` (a última que rodou `run.ps1 next`, registrada em `.team-project/.run-session` pela própria PreToolUse), o `AskUserQuestion` só passa com `.team-project/.ask-route` gravado há menos de 24 h. A negação diz o caminho do roteiro para cada caso do sprint 6, e a saída para a interrupção do stakeholder: a parada (d) apaga o `.active-run`. Outra sessão no mesmo projeto, a trilha `fix`, os papéis e o projeto com `G24` em `disabled` não passam por ela.
- **`run.ps1` → `.ask-route` (`Set-AskRoute`, `lib.ps1`):** gravada em cada saída que já mandava levar a decisão ao stakeholder — fim da fila (Review), nenhuma Task elegível (bloqueio, depois do degrau 1), GAP de produto, estado de partida e ids não publicados, ambiente sem reparo, vaivém do alvo, SEM AVANÇO, travamento repetido, comandos dos planos (no `next` e no `start`), portão ⚠️. Apagada no `start` e no `construir` do `next`.
- **POSSÍVEL TRAVAMENTO (`run.ps1 next`, regra 5 do protocolo de espera — uma tentativa automática por causa):** na primeira vez da Task, `PRÓXIMA AÇÃO: encerrar e retomar`, com o comando de encerrar só o que o run iniciou (`verify.ps1 -Task <ID> -Kill` ou `target.ps1 -Target <alvo> -Kill`, de `Get-TaskWait → Kill`), linha no `run-log.md` e contador `stall` no `handoff/<ID>.json`, sem formulário. Na segunda, a rota `travamento` e o formulário. Vale também com o agente da Task vivo (antes só o watcher acusava esse caso).
- **SessionStart:** a retomada do run vale quando o pedido da sessão é o comando do run; outro comando faz só o pedido e diz em uma linha que o run segue parado. A linha da conversa ganha: decidida, a pendência sai da §7 na mesma resposta (R34) — no sprint 6, os itens 18 a 23 ficaram lá respondidos, e a sessão seguinte os deu como abertos.
- **`rituals/team-update.md` passo 5:** com o `/team update` digitado pelo stakeholder e todas as entradas da mesma linha com `**Processo:** nenhum`, aplica sem formulário e diz em três linhas o que mudou; processo, migração ou `MINOR` novo mantêm a confirmação.
- **Textos:** `stakeholder-question.md` ganha "Antes de perguntar — a decisão é dele?" (a tabela dos casos do sprint 6); `sprint-run.md` (paradas, item 5 da espera, contrato do watcher); `agents/watcher.md`; R25 e R34 citam a G24 como instrumento; `external-plan.ps1` diz que a devolução recusada não é decisão do stakeholder; `how-to.md` e `hooks/COVERAGE.md` com a G24.
- **Testes:** `run-guard-tests` com 10 casos (a sessão do run registrada, negado sem rota, passa com rota, rota vencida, outra sessão, papel, trilha `fix`, sem `.active-run`, desligada, SessionStart). `run-check-tests`: o travamento da primeira vez encerra sem formulário, o da segunda grava a rota e espera, o "nenhuma Task elegível" grava `bloqueio` e o `construir` apaga a rota.

`agents/watcher.md` e o ritual são do stakeholder: propostos aqui, aplicados com a aprovação do PR.

## v3.58.2 — 2026-11-13

**Branch:** `fix/v3.58.2` a partir de `develop` (`b919e6f`, v3.58.1 mesclada) · **Processo:** nenhum (a prova de falha continua a mesma — linha de base, mutante, restauração byte a byte, árvore igual; muda onde o teste roda)

Origem: sprint 6 do projeto. A mutação da T-086 (6 mutantes, um spec de 9 testes) levou **1029 s** para **~3 s de teste**: o precheck automático rodou o `verify.compile` do projeto (`npx ng build`, ~90 s) uma vez por mutante (~9 min), e a linha de base e cada mutante foram um `ng test --include` **a frio** (~62 s de CLI, bundle webpack e Chrome para 0,3–0,7 s de teste; ~7 min). Medido numa cópia do projeto: com UM Karma em observação (`ng test --watch=true`), trocar o arquivo custa **3–9 s** por mutante e 2–4 s por restauração, com os mesmos veredictos (todo mutante reprovou, toda restauração voltou verde); o mutante que não compila aparece em menos de 1 s (`error TS2304` no webpack, `✘ [ERROR] TS2304:` no esbuild), sem rodada de teste.

Ponta a ponta, com o `verify.ps1` novo numa cópia do projeto: as 6 mutações da T-086 mais uma que não compila em **147 s de parede** (precheck só do trecho, partida do Karma, ~10 s por mutante com a restauração), contra 1029 s para as 6 no sprint. Mesmos veredictos (M1–M6 pegas), o mutante que não compila inconclusivo pelo `TS2304`, a árvore igual, nenhum processo sobrando.

Fora desta entrega: o Karma com o builder esbuild (`builderMode: "application"`) parte a frio em ~19 s contra ~62–86 s, mas não é troca direta no projeto: na suíte inteira, 25 testes caem em `JSZip is not a constructor` (`import * as JSZip` + `new JSZip()`, interop CommonJS mais estrito que o do webpack). Fica como recomendação ao projeto, com a correção do import e uma suíte completa comparando a cobertura com a baseline.

Mudanças:
- **`verify.ps1` → `verify.watch`** (ou `"watch"` num objeto de `verify.focused`): o comando do teste focado em modo de observação, com `{tests}` — string, ou objeto com `command`, `runStart`, `runEnd`, `failed` (regex; os padrões são os do Karma: `Executed N of N` fecha a rodada, `(k FAILED)` ou `ERROR` reprova). Na mutação, as mutações do mesmo teste rodam numa sessão: a 1ª rodada é a linha de base; cada mutante é uma rodada; a restauração dispara outra, que **tem de voltar verde** antes do próximo mutante (senão o "pegou" vira inconclusivo e o resto daquele teste roda a frio). Mutante que não compila: a rodada para no erro e sai inconclusiva, sem esperar o prazo. A observação que não chega à 1ª rodada, estoura o prazo ou perde o runner cai para a frio, com a nota na saída. A sessão nasce pelo `lib.ps1` (`Start-ProjectWatch`, ao lado do `Invoke-ProjectCommand`: a mesma higiene de ambiente, saída em arquivo, o guarda de processo solto do protocolo de espera continua valendo), é registrada em `running.json` (o `-Kill` e a rodada seguinte a encerram se o verify cair) e sai no fim, com a árvore de processos (Node, Chrome). O `result.json` marca `watch: true` nas mutações que rodaram em observação; o log da sessão fica em `mutation-watch-<n>.log`.
- **Precheck automático com tudo em observação:** confere só o trecho único, sem o build de `verify.compile` por mutante — o mutante que não compila aparece na própria rodada, em segundos. O `-Precheck` pedido de propósito segue compilando.
- **Tempo esgotado na mutação a frio é inconclusivo:** o exit 124 do comando que estourou o prazo contava como "o teste reprovou com a regra removida" (`ok`). Os padrões de inconclusivo ganham `TEMPO ESGOTADO:`, `OBSERVAÇÃO ENCERRADA:` e `bundle generation failed`.
- **Documentação:** modelo `deliverables/team-project/guards.json` (`verify.watch` vazio e o exemplo do Karma; `verify.compile` do Angular com `ngc --noEmit`), `standards/stacks/angular/quality.md` e `roles/developer/README.md`.
- **Testes:** `run-check-tests` caso 5d3c — sessão em observação com runner falso (base, mutante pego, mutante que não compila, decorativo, uma sessão, precheck só do trecho, nenhum processo sobrando, `watch` no `result.json`), restauração vermelha (inconclusivo e o resto a frio), observação que não sobe (a frio) e tempo esgotado a frio (inconclusivo).

---

## v3.58.1 — 2026-11-12

**Branch:** `fix/v3.58.1` a partir de `develop` (`e3d3528`, v3.58.0 mesclada) · **Processo:** nenhum (as seis regras do protocolo de espera continuam as mesmas; mudam a constante medida errada, o comando do watcher e o sinal de vida da sonda)

Origem: sprint 6 do projeto. A espera do watcher não esperava. O `run.ps1 wait -For 150` conferia a cada 30 s até 150 s, mais ~0,5–1 s por conferência (`Get-CimInstance`) e a partida do `powershell`: cada chamada durava ~155–170 s. A ferramenta de comando corta em **120 s** sem `timeout` explícito e move a chamada para segundo plano. O roteiro dizia **180 s** ("medido no teste do watcher, 07/11"), e o `-For 150` foi escolhido para caber nesse limite que não existia. Toda chamada estourou, nas três rodadas (`aa041…`, `ab6d…`, `af84…`), e em duas a notificação voltou com `exit code 3` e a saída vazia. O exit 3 só sai da última linha do `wait` (vivo), então o estado era conhecido e só o texto se perdeu; mas o watcher não tinha regra para saída vazia, e a sessão redisparou o watcher em vez de parar.

Junto, a CPU "inconsistente para o mesmo pid" foi medida: o `Get-WaitPulse` soma a CPU dos processos **vivos** da árvore, e o filho que termina leva a dele. No experimento (pai com 6 filhos de ~3 s de CPU cada), a soma oscilou 0,7 → 3,5 → 2,3 → 0,9 → 3,2 → 4,0 s e nunca passou de 4 s dos ~18 s gastos. Um build de filhos curtos (node, gradle, tsc) com 15 min e sem arquivo novo caía em POSSÍVEL TRAVAMENTO falso.

Mudanças:
- **`run.ps1 wait`:** `-For` acima de 90 é cortado para 90 (`$script:waitMaxFor`), e a saída é descarregada antes do `exit`. O exit code é o veredito (0 · 3 · 5).
- **`agents/watcher.md`:** `wait -For 90` com `timeout: 300000`, até 6 chamadas (~9 min, como antes), regra para saída vazia (o exit code decide; outro código = `falha da sonda`), e nunca uma segunda chamada enquanto a anterior está em segundo plano.
- **`sprint-run.md` §Protocolo de espera:** a constante passa a 120 s (e 90 s, o teto do `-For`), o contrato do watcher ganha a linha `falha da sonda` (a sessão redispara uma vez; na segunda seguida, leva ao stakeholder), e o item 5 e o `operator.md` passam de "~3 min" para "~2 min".
- **`lib.ps1` → `Get-WaitPulse`:** um descendente criado há menos de 10 min é sinal de vida (o texto mostra `processo filho novo há N min`). Sem estado: a sonda continua só de leitura. O travamento real do garden (um `adb emu kill` parado 81 min, sem filho novo) segue acusado. Limite: um laço que recria o mesmo filho para sempre nunca cai em travamento, mas ele gasta CPU e anda, e por isso não é a espera parada que a regra caça.
- **Testes:** `run-check-tests` com o caso 12 do `wait` (filho recém-criado, 15 min, CPU baixa = vivo) e uma checagem que amarra o `-For` do watcher ao teto do script, o `timeout` e o roteiro. O `run-guard-tests` libera o comando novo pela G14.

Os `agents/*` são do stakeholder: propostos aqui, aplicados com a aprovação do PR.

## v3.58.0 — 2026-11-12

**Branch:** `feat/v3.58.0` a partir de `develop` (`4ca7a1a`, v3.57.7 mesclada) · **Processo:** v3.58 (SM + Arquiteto + Security Engineer)

Papel novo **Security Engineer** (`/sec`), **sob demanda** — fora da cadência do sprint, não é um dos seis dos rituais. Três modos de engajamento, cada um com seu playbook em `roles/security-engineer/playbooks/`: `blackbox` (pentest externo), `graybox` (pentest dinâmico com contas de teste) e `whitebox` (secure code review). Dono do escopo autorizado, das fases e do relatório; **reporta, não corrige**. A checagem leve de segurança por Task continua no QA (frente 3); os dois não se sobrepõem.

Os playbooks saíram de `melhorias/PromptPenTest*.md`, **generalizados**: o que era cravado no `marcador-next` (URLs, header de auth, stack, LGPD-saúde) virou referência a `.team-project/security-engineer/context.md`, que o papel lê antes de tudo — **sem a autorização por escrito (§1), o papel para e pede ao stakeholder**.

**Laço shift-left.** O que o pentest valida no fim, o standard passa a exigir no começo: achado cujo causa-raiz é standard ausente/fraco vira achado de processo ao `/review` → Arquiteto complementa `standards/`, como o QA já faz (R16). A análise de lacuna mostrou identidade/autorização/LGPD já cobertas pelo `implementation-security-lgpd-copyright.md`; a superfície web/API dinâmica não — virou o novo standard transversal **`implementation-appsec-web-api.md`** (validação, injeção, saída/XSS, mass assignment, token na borda, CORS, cabeçalhos/HSTS, rate limiting, SSRF, erros, SCA).

Mudanças:
- **Agente e comando:** `agents/security-engineer.md` (Sonnet), `commands/sec.md`.
- **Papel:** `roles/security-engineer/` — README, skills, 3 playbooks, templates de `context.md` e de relatório.
- **Standard:** `standards/implementation-appsec-web-api.md` (novo) + linha no `standards/README.md`.
- **Hooks:** `common.ps1` (chamador, modelo, nome do papel), `pre-tool.ps1` (G7 — o papel dispara o `operator`), `ownership.json` (G8 — propriedade dos relatórios e da pasta do papel).
- **Matriz e manifesto:** `artifact-ownership.md` §1 (linha dos relatórios de segurança), `deliverables/team-project/README.md` e `models.json`, `rituals/review-contract.md`, `README.md`, `how-to.md`, `.claude-plugin/*`.

Os `agents/*`, `commands/*` e `.claude-plugin/*` são do stakeholder: propostos aqui, aplicados com a aprovação do PR.

## v3.57.7 — 2026-11-12

**Branch:** `fix/v3.57.7` a partir de `develop` (`72ab30c`, v3.57.6 mesclada) · **Processo:** nenhum (as regras 21, 23, 26 e 33 continuam as mesmas; muda quem mede o ambiente do pacote, o texto do roteiro e duas leituras da conferência)
Origem: sprint 6 do projeto. O plano externo da T-067 (História H-Y, layout novo) voltou reprovado em cenários, render, premissa e envelope. Dessas, render e premissa não tinham como passar. O `environment.md` do pacote era a §3 do plano mais recente, e esse plano também tinha vindo de fora, sem medição: T-080 → T-081 → T-067, todas as linhas "sem medição no pacote". Com **Layout novo:** sim, a conferência exige o navegador headless medido e ao menos uma premissa `medido:`. O assistente de fora não roda comando e, corretamente, não inventou saída. O pacote de correção H-Y-fix1 voltaria reprovado nas mesmas duas linhas. As outras duas falhas vieram do roteiro: a lista "O que a conferência recusa" não falava das regras 21, 26 (com layout novo) e 33, e não dizia para manter o sufixo `(teste)` dos cenários. É a terceira entrega seguida em que essa lista fica atrás do `plan.ps1` (v3.57.5, v3.57.6).

Mudanças:
- **O run mede o ambiente ao montar o pacote** (`scripts/checks/external-plan.ps1`, `Write-PackEnv`). Sondas curtas com prazo (`Invoke-Bounded`), sem instalar nada:
  - Node, npm, as dependências e o Angular, pela pasta do `package.json` (a raiz ou a primeira subpasta);
  - o navegador headless, aberto de verdade (`--headless=new --dump-dom about:blank`), com esta ordem: `CHROME_BIN`, senão o Chrome instalado, senão o Chromium do Playwright;
  - `adb version` e `adb devices`, com alvo android;
  - `dotnet` e `python`, pelo arquivo de projeto.

  O `environment.md` traz a tabela no formato da §3 (**sim**/**não**) e as **Premissas prontas** (`- P<k> · ambiente: … · medido: `…` → …`), e a saída bruta vai a `pack/environment.log`. No garden, as 7 sondas levam ~14 s. Vale também para o pacote da decisão de 🔺 GAP.
- **A referência não vem mais de plano externo** (`Get-SprintEnv`). A §3 de plano de Task que está no `state.json` do pacote é ignorada. O que sobra, a §3 do último plano escrito no Claude, entra como referência, abaixo da medição.
- **O roteiro cobre todas as regras** (`roles/architect/templates/external-plan.md`). Cada item leva o nome da linha da tabela do `plan.ps1` entre colchetes (`[cenários]`, `[render]`, `[envelope]` …), para o assistente casar o `falhou` do `check.txt` com a instrução. Entraram:
  - o bloco **Com Layout novo: sim**: headless na §3, tabela **Render real** com mutação sobre o teste de render, uma premissa `medido:` das prontas, geometria não se mede lendo código, formato do envelope e **Documentos vivos:**;
  - o `(teste)` copiado literalmente;
  - `[tamanho]`, `[comandos]`, `[aceite]`, `[herdados]` e `[leve]`.
- **Cenários** (`plan.ps1`, regra 23). O ID citado sem `(teste)` vale como provado por teste quando o `.scn` o declara num comentário `# SC-224 (teste) …`, que é a declaração do QA. A linha diz isso. O ID sem definição e sem a declaração continua reprovando. O modelo do plano (regra 23) diz o mesmo.
- **Envelope** (`plan.ps1`, regra 33). `(a) se …` e `(b) se …` valem sem a palavra "medir": "(a) se `scrollWidth ≤ clientWidth` …" é a mesma árvore. Continua exigindo a `sonda:` entre crases, e por isso E3 e E4 da T-067 seguem reprovando: a sonda delas é prosa.
- **Testes** (`run-check-tests.ps1`):
  - toda regra que o `plan.ps1` pode reprovar (`Add-Result '<regra>' 'falhou'`) tem `[<regra>]` no roteiro externo: regra nova sem instrução quebra o teste, não o sprint;
  - o `environment.md` medido, com headless **sim**, Angular lido do `node_modules`, premissa pronta e log;
  - `CHROME_BIN` inexistente dá **não**;
  - a referência vem do plano do Claude, não do externo;
  - o ID sem `(teste)` declarado no `.scn` passa, e o ID sem nada reprova;
  - o envelope com `(a) se` passa.
- **Não muda:** o pacote já gerado, como o `H-Y-fix1` do sprint 6. Ele só recebe a medição e o roteiro novos quando o pacote for gerado de novo.

---

## v3.57.6 — 2026-11-12

**Branch:** `fix/v3.57.6` a partir de `develop` (`7792f59`, v3.57.5 mesclada) · **Processo:** nenhum (a regra 18 já pedia o caminho; muda a mensagem da conferência e o texto dos modelos)
Origem: sprint 6 do projeto. O plano externo da T-081 voltou duas vezes pelo mesmo motivo. As linhas M1 e M2 traziam `` teste `…/filtro-pilulas.component.spec.ts::FiltroEstado_…` ``, com o nome do teste grudado no caminho. O `plan.ps1` compara esse campo inteiro com **Arquivos tocados:**, que só tem o caminho, e respondia apenas "teste … fora de **Arquivos tocados:**". Os dois arquivos estavam na lista. O pacote de correção só repassa a tabela, então o chat externo não tinha como ver o motivo. O modelo, que dizia `` teste `<teste>` ``, deixava entender que o nome do teste também servia.

Mudanças:
- **A conferência diz o motivo** (`scripts/checks/plan.ps1`, §18). Quando o campo teste traz `::`, a linha diz que ali vai só o caminho do arquivo, que o nome do teste vai no texto da regra e se o caminho está em **Arquivos tocados:**. Ela continua recusando: o `verify.ps1` usa esse campo como caminho para casar com `verify.focused` e para passar ao runner, e com o `::` a mutação não roda. Depois disso, a comparação com a lista segue só com o caminho, e a mensagem vaga não aparece mais.
- **O mini-plano do fix também confere** (`scripts/checks/fix.ps1 -PlanOnly`). A mesma recusa, com o mesmo motivo, vale para as linhas `**Mutações:**` de cada F-ID.
- **Os modelos dizem o formato** (`roles/architect/templates/external-plan.md`, `external-fix-plan.md`, `implementation-plan.md`, `fix-plan.md`). Depois de "teste" vai só o caminho do arquivo, igual ao de **Arquivos tocados:**, nunca `<arquivo>::<NomeDoTeste>`. O nome do teste vai no texto da regra. Os cabeçalhos dos dois modelos externos passam a citar a v3.57.6.
- **Testes:** dois casos em `run-check-tests.ps1`, um para o `plan.ps1` e um para o `fix.ps1 -PlanOnly`.
- **Não muda:** o pacote já gerado, como o `H-W2-fix2` do sprint 6, que só recebe o texto novo quando o pacote for gerado de novo.

---

## v3.57.5 — 2026-11-11

**Branch:** `fix/v3.57.5` a partir de `develop` (`fdef17f`, v3.57.4 mesclada) · **Processo:** nenhum (as regras 29 e 35 já existiam; muda só o texto do pacote)
Origem: sprint 6 do projeto. O plano externo da T-079 voltou reprovado pela regra 29 porque a decisão do 🔺 GAP veio sem as linhas `**Origem:**` e `**Lição:**`. O assistente de fora seguiu a lista "O que a conferência recusa" do `INSTRUCTIONS.md`, e essa lista não citava a exigência.

Mudanças:
- **A lista do pacote externo cobre as regras 29 e 35** (`roles/architect/templates/external-plan.md`). A lista passa a dizer três coisas. As decisões D-<k> e K-<n> se citam em `**Decisões:**` e não se copiam. Toda `**Decisão do GAP …:**` traz, logo abaixo e sem linha em branco no meio, `**Origem:**` e `**Lição:**` com os valores da lista, porque o `Get-PlanGapDecisions` encerra o bloco na primeira linha em branco. A linha `**Verificação:**` da regra 35 é opcional e tem formato fixo. O cabeçalho do modelo passa a citar a v3.57.5.
- **Não muda:** o pacote já gerado com o modelo antigo, como o `T-079-gap2` do sprint 6. Ele só recebe a lista nova quando o `run.ps1 next` gerar o pacote de novo.

---

## v3.57.4 — 2026-11-11

**Branch:** `fix/v3.57.4` a partir de `develop` (`5ca1b30`, v3.57.3 mesclada) · **Processo:** nenhum
Origem: relato do stakeholder em 11/11. Depois de `/clear` e `/sm sprint run`, o `run.ps1 next` respondia sempre "A sessão está com 151 mil de contexto, acima do teto de 150 mil", e o laço não saía.

Mudanças:
- **A linha `SESSÃO:` e o teto da v3.57.2 medem a sessão em curso** (`hooks/prompt-submit.ps1`, `run.ps1`). Antes, o transcript medido vinha da última linha do `usage.jsonl`, que aponta para a sessão que disparou o último agente terminado. Depois do `/clear` ainda era a sessão antiga. A sessão nova recebia "reiniciar" antes de disparar qualquer agente, então o registro nunca mudava. Agora o `UserPromptSubmit` grava a cada prompt o `transcript_path` da sessão em `.team-project/.session-transcript`, antes da G21 e mesmo que o arquivo ainda não exista. O `next` mede esse caminho, e a sessão nova sem transcript em disco fica sem a linha `SESSÃO:`, sem cair no registro antigo. O `usage.jsonl` só vale sem o marcador (hook anterior à 3.57.4).
- **Testes:** `run-check-tests.ps1` 12g cobre o `usage.jsonl` antigo com 170 mil e o `.session-transcript` com 50 mil (mede 50 e não reinicia), e o transcript novo ainda sem arquivo (cala). `run-guard-tests.ps1` cobre o primeiro prompt da sessão nova, que grava o marcador.

---

## v3.57.3 — 2026-11-10

**Branch:** `feat/v3.57.3` a partir de `develop` (`6284017`, v3.57.2 mesclada) · **Processo:** regra 35 do plano (`**Verificação:**`); a G7 cobra a linha `Chamador:` no pedido ao `operator`; o formulário da entrada fora da Planning traz a conta da capacidade; bloco `## v3.57` no `process-changelog.md` (a v3.54 foi para o arquivo)
Origem: o `melhorias/plugin-report.md` final do sprint 5 do garden (plugin 3.57.0), conferido contra a v3.57.2 em 10/11. Os itens que nenhuma versão tinha tratado foram ao stakeholder em dois formulários (10/11), com explicação e solução sugerida; ele escolheu as oito decisões e mandou fazer todas na mesma entrega.

Mudanças:
- **Suíte, node e navegador que sobram saem pelo `verify.ps1 -Kill`** (§3 item 10 e §4 item 16; `verify.ps1`, `lib.ps1` `Invoke-ProjectCommand -PidFile`): no sprint 5 sobraram 3 suítes ao mesmo tempo e o classificador de permissões negou o `taskkill` mesmo com o stakeholder pedindo — só passou na segunda ordem. Cada comando do `verify` agora roda registrado em `verify/<seg>/<ID>/running.json` (pid e hora de criação) e o registro sai quando o comando termina. `verify.ps1 -Task <ID> -Kill` encerra a rodada viva da trava (o `verify` e os filhos dele) e o órfão registrado de uma rodada que morreu, restaura a mutação interrompida e tira a trava — só processo que o `verify` iniciou; PID reaproveitado não é tocado. A rodada nova da mesma Task encerra sozinha o órfão da anterior (o Chrome órfão do "Failed to create a temp dir"; a mensagem do `tool-hygiene.json` agora aponta o `-Kill`). `operator.md` e `sprint-run.md` trazem a rota.
- **Q11 reaproveita o verify e não reprova por medida vazia** (§3 item 8 e §4 item 10; `quality.ps1`): a cobertura do portão vem do `verify full` mais recente feito sobre a **mesma árvore** (chaves `coverage…`), sem rodar a suíte outra vez; sem ele, roda o `quality.coverage`, e a saída que não mediu nada ("Unknown%", "( 0/0 )" — o comando apontava para outro gate) vira **não medido**, com a causa, em vez de reprovar o portão. O QA julga, como na regra não configurada. Medida abaixo do limiar segue reprovando.
- **Regra 35 — como a Task se verifica quando o verify full não serve** (lições de GAP 1, 5, 7, 8/9 e 11; `plan.ps1`, `lib.ps1` `Get-PlanVerification`/`Get-TaskPlanPath`, `verify.ps1`, `close.ps1`, `run.ps1`, `implementation-plan.md`, `plan-rules-why.md`): a linha `**Verificação:**` do cabeçalho do plano. `dispensada — <motivo>` (laudo sem código, Task que só mexe em configuração de teste): o `close.ps1` dá R7-verify n-a e o QA revisa a dispensa no portão; não combina com `**Mutações:**`. ``comando — `<comando>` `` (runner fora do framework principal, como o `node --test`): o `verify.ps1` o roda como o passo `plano` — no focused sem `-Tests` só ele e o lint, no full depois da cobertura —, com a trava, a árvore e o `result.json` de sempre. O cartão do dev diz qual vale. Fora dos formatos, dispensa com mutação ou comando de instalação, rede, push ou destrutivo reprovam no `plan.ps1`.
- **A conta da capacidade na frente de quem decide** (§3 item 13; `kanban.ps1 -Capacity [-Add <est>]`, `lib.ps1` `Get-SprintCapacity`, `close.ps1` R4, `workflow-sprint.md` §5e, `templates/kanban.md`): no sprint 5 entraram 11 Tasks fora da Planning, todas com "nada saiu para caber", e o quadro fechou em 16,0 d contra 11,83 d (+35 %). O formulário da entrada traz a linha do `kanban.ps1 -Capacity -Add <estimativa>` (capacidade, planejado na Planning, soma do quadro e com a entrada, em %) e, acima da capacidade, pede o que sai ou a confirmação do estouro. O R4 do `close.ps1` repete a conta quando o quadro passa da capacidade (informa, não reprova).
- **O pedido ao `operator` diz quem chama** (§4 item 15; `hooks/pre-tool.ps1` G7, `hooks/subagent-stop.ps1`, `consumption.ps1`, `dispatch.ps1`, `run.ps1`, agentes): 27 % das instâncias do `operator` saíam com chamador "?" pelo 5º sprint. Todo pedido ao `operator` começa por `Chamador: <papel> <ID>`; a G7 nega sem a linha ou quando o papel não é o de quem dispara (a sessão inclusive, como `sessão`; o executor vale como `task-runner` ou `executor`), a G16 grava o `caller` no `usage.jsonl` e o `consumption.ps1` o usa antes da descoberta pelo horário. Os prompts que o `run.ps1` imprime já trazem a linha.
- **G14: `Set-Location` dentro do projeto** (§3 item 9; `hooks/pre-tool.ps1`): `Set-Location source; node scripts/alvo/prova-cdp.mjs` era negado mesmo com `node source/scripts/alvo/prova-cdp.mjs` no `runCommands` — o diretório não persiste entre chamadas e o script do projeto só rodava escrito a partir da raiz. Depois de um `Set-Location`/`cd`/`Push-Location` para uma pasta **dentro** do projeto, o caminho relativo do trecho é lido a partir dela; nada novo é liberado (fora do projeto ou sem resolver, vale a regra de antes).
- **R17 volta a passar** (`process-changelog.md`): bloco `## v3.57` (v3.57.0 a v3.57.3) e a v3.54 relocada para o arquivo, com a linha no índice.

Decidido não mexer agora: o cenário de tela provado fora do `accept` (lição 6) espera o garden espelhar o id no `aria-label` (decisão de 09/11 mantida). Fora do plugin, como antes: o preço do Haiku (faixa por tamanho de prompt, não é defeito) e o rótulo `S<n>` do `prova-cdp.mjs` (script do projeto).

Testes novos: a regra 35 (leitor, `plan.ps1`, focused e full com o passo `plano`, `close` com e sem a dispensa); o `verify -Kill` (rodada viva, órfão, processo de fora intocado, de novo = nada) e o órfão encerrado pela rodada nova; a Q11 reaproveitada, "não medido" e abaixo do limiar; a conta da capacidade (acima, dentro, R4); a G7 do chamador (sem a linha, papel errado, sessão, executor, Agent a outro papel) e o `caller` no `usage.jsonl`; a G14 com `Set-Location` (dentro, sem, fora, com `-Path` e aspas). Os 4 casos antigos de Agent ao `operator` ganharam a linha `Chamador:`. Conferências 468/0, guardas 322/0. C3: R18, R17 (de volta ao verde: bloco v3.57 com 4,2 KB), ps1-5.1, ownership e órfãos ok. **Não testado em sessão real:** o `-Kill` numa suíte do Karma de verdade; a G7 do chamador no fluxo do run (quantas negações até os papéis escreverem a linha de primeira); a dispensa e o passo `plano` num plano real; a conta da capacidade num formulário de entrada.
## v3.57.2 — 2026-11-09

**Branch:** `feat/v3.57.2` a partir de `develop` (`251b097`, v3.57.1 mesclada) · **Processo:** a G14 passa a barrar a suíte fora do `verify.ps1` para o dev e o executor; a sessão reinicia por teto de contexto (`sprint-run.md` §Sessão enxuta)
Origem: o relatório de ocorrências do sprint 5 do garden (`melhorias/plugin-ocorrencias.md`, gravado pela sessão do garden em 09/11 a pedido do stakeholder), analisado contra a v3.57.1 — `note.md` itens 14 a 23, e as decisões do stakeholder de 09/11 (formulário) para os itens 23 (contexto enxuto) e 24 (`aria-label` no app — trabalho do garden; o plugin já lê o `content-desc` desde a v3.57.1).

Mudanças:
- **A Task em curso respeita o "Depende de"** (item 14, `run.ps1 next`): com duas Tasks em 🟨, o `next` mandava construir a primeira do quadro mesmo dependendo da outra (quatro "construir Q-S5" com a Q-S5b em construção). Agora a dependência é a Task em curso.
- **"nenhum aplicável — motivo" na linha `**Cenários:**`** (item 15, `lib.ps1` `Get-PlanScenarios`, `plan.ps1`): vale como "nenhum — motivo", a forma que o `close.ps1` já aceitava na coluna do quadro (a T-046 reprovou no R7-aceite até trocar o texto).
- **Q9 sem falso positivo em português** (item 16, `quality.ps1`): TODO/FIXME só em maiúsculas — a busca ignorava a caixa e casava "todo o card" (59 achados falsos no portão do sprint 5).
- **Armadilha do Karma** (item 17, `standards/stacks/angular/pitfalls.md` NG-P1): o `browserNoActivityTimeout` padrão de 30 s derruba a suíte completa em ~1 de cada 2 rodadas com specs de render; `120000` e `browserDisconnectTolerance: 1`.
- **Chrome órfão não é "navegador não instalado"** (item 18, `tool-hygiene.json`): "Failed to create a temp dir" / perfil em uso ganha assinatura própria, antes da genérica.
- **O `accept` instala por cima** (item 19, `targets/android.ps1` `Install-AndroidApk`, `accept.ps1`): desinstalava o app antes de instalar e cada accept apagava a base (o garden proibiu o accept nas Tasks por isso — D-5). Agora `install -r` mantém os dados; só desinstala quando o Android recusa a atualização (assinatura diferente, versão menor) e avisa que a base foi apagada.
- **A suíte e a cobertura só pelo `verify.ps1`** (item 20, `hooks/pre-tool.ps1` G14): o dev e o executor de Task não rodam direto o comando de `verify.suite`, `verify.coverage` ou `quality.coverage` do `guards.json` — no sprint 5 do garden, a suíte rodada direto (liberada pelo `runCommands`) não deixou `verify.lock`, o `next`/`start`/`done` não viram a espera e dispararam 3 devs e 3 suítes completas na Q-S5b (Chrome órfão, resumo de cobertura sobrescrito, 391 rodadas vazias do executor). O `verify` tem trava única por Task, retoma do ponto e é o que a espera enxerga. Fica de fora o núcleo igual ao do `verify.focused` e o `operator`.
- **Sessão principal: medida a cada Task e reiniciada pelo teto** (item 21, `run.ps1`, `stop.ps1`): o `consumption.ps1 -Session` existia, mas nenhum script o chamava — agora o `done` o roda a cada Task fechada (a sessão do sprint 5, ≈ 1/3 do custo, ficou fora da conta). Acima de `guards.json → run.sessionContextCap` (padrão 150 mil; 0 desliga) e sem agente em voo, o `next` responde **reiniciar a sessão** (`/clear` e `/sm sprint run`, que retoma do quadro) e a G20 aceita o veredito "reiniciar". A maior sessão do sprint foi de 56 mil a 409 mil de contexto; a simulação do relatório dá −35 % a −60 %.
- **Evidência que falta vai ao cartão** (item 22, `run.ps1 done`): reprovado por evidência, o `done` grava `handoff/<T>-evidencia.md`, registra a rota no run-log e o cartão do dev novo traz **Só completar a evidência** (sem mudar código); o arquivo sai quando a Task fecha.
- **Arquiteto com contexto enxuto** (item 23, decisão do stakeholder; `run.ps1 done -Result gap` `Write-GapCut`, `hooks/pre-tool.ps1` G14, `architect.md`): o GAP é decidido pelo recorte `handoff/<T>-gap.md` — o bloco do GAP, o cabeçalho do plano e os passos que ele cita (2,7 KB contra 19,6 KB do plano da T-043 do garden) — e o plano inteiro só se o recorte não bastar; a decisão entra por delta (`Edit`): regravar inteiro um plano que já existe (acima de 2 KB) é negado ao Arquiteto durante o run. No sprint 5 o Arquiteto em Opus foi 69 % do custo dos subagentes, com planos refeitos inteiros (T-071 ×5).

Conferências 451/0, guardas 312/0 (testes novos para cada item; a G14 da suíte e o recorte do GAP também conferidos sobre o `guards.json` e os planos reais do garden). C3: R17 segue falhando desde a v3.57.0 (sem bloco `## v3.57` no `process-changelog.md`). **Não testado em sessão real:** o reinício da sessão pelo teto num run de verdade; a G14 da suíte sem atrapalhar o fluxo normal do dev; o Arquiteto decidindo pelo recorte (quantas vezes abre o plano inteiro); a sessão principal no `consumption.md` a cada Task fechada.
## v3.57.1 — 2026-11-09

**Branch:** `feat/v3.57.1` a partir de `develop` (`bdac907`, v3.57.0 mesclada) · **Processo:** sem regra nova; o contrato do watcher em `sprint-run.md` §Protocolo de espera muda de comando e de nome
Origem: análise do sprint 5 do garden (09/11, plugin 3.57.0 em uso desde 07/11), `note.md` itens 1, 3, 4, 5, 6, 7, 9, 10, 11, 12 e 13.

Mudanças:
- **O watcher da espera passa a conferir de verdade** (`note.md` item 12): os 5 disparos reais do sprint 5 do garden (08/11) tiveram a primeira chamada negada pela G14 — o roteiro mandava um laço com `Start-Sleep` no texto do comando — e voltaram em ~8 s sem conferir nada. A espera foi para dentro do script: `run.ps1 wait -For <s> [-Every <s>]` confere, dorme e confere de novo, e para no primeiro "terminou" ou "travado" ou quando a próxima espera passaria do prazo (`-For 0`, o padrão, é a conferência única de antes). O roteiro roda só `run.ps1 wait -For 150`, que a G14 já libera como conferência do plugin; nenhuma exceção nova na guarda.
- **`vigia` → `watcher`** (`note.md` item 9): `agents/watcher.md`, `team:watcher`, a linha de volta `watcher: terminou|vivo|travado` e a linha de disparo do `next` (`Get-WatcherLine`), no padrão em inglês dos outros agentes. O "vigia de ~600 s do harness" (o limite de tempo da ferramenta, em `working-rules.md`, `how-to.md`, `COVERAGE.md` e `verify.ps1`) é outra coisa e não mudou.
- **Categoria do watcher no consumo** (`note.md` item 10): `cerimônia`, como o executor de Task (`consumption.ps1`; as linhas antigas com o papel `vigia` também); o modelo `consumption.md` lista o papel.
- **Cobertura depois da suíte** (`note.md` item 3, `verify.ps1`): no `verify full`, a suíte que não cabia na chamada ficava para a seguinte, mas a cobertura rodava antes dela e lia o resumo da rodada anterior — "não medido" sem resumo, ou verde com o dado velho. No garden era todo full (suíte de 540–820 s; `verify/5/T-066a/time.jsonl`: build, lint, suite2, **coverage**, e só então **suite**). Agora a cobertura espera a suíte pendente, e a cobertura curta pela história (≤ 60 s) roda logo depois dela mesmo fora do orçamento, sem custar outra chamada. Reproduzido com o `verify.ps1` do `develop` antes da correção.
- **APK fora de `build/outputs` e app híbrido** (`note.md` item 4, `lib.ps1` `Find-ConfiguredApk`/`Get-ProjectApk`/`Get-ApkStaleness`, `targets/android.ps1`, `accept.ps1`, `verify.ps1`): `targets.android.apk` aceita máscara no nome (vale o mais novo — o garden gera `source/dist/garden-management-<T-ID>-debug.apk` com o build num container e `android/app/build` em volume do Docker, e a conferência de APK velho nunca rodou); `targets.android.apkSources` declara as fontes que entram no APK (no híbrido, o código web; `*.spec.*`, `*.test.*` e `node_modules` não contam); sem a chave e com o APK fora de `build/outputs`, o `verify full` e o `accept` avisam que a idade não foi conferida. O `verify full` passa a usar o mesmo APK que o `accept` instala.
- **"## Agora" em linguagem de funcionalidade** (`note.md` item 11, `hooks/common.ps1`): quem (Dev, Executor da Task, Arquiteto…), a Task com o título do backlog, o que faz numa frase simples traduzida do comando ("rodando os testes com cobertura", "gerando o APK do app", "alterando o arquivo x") e horários fixos — o "Há N min" era calculado ao gravar e ficava "0 min" até a próxima ação. O comando cru segue no `.active-agents` e no `/team-status`.
- **Regra 33 reprova** (`note.md` item 7, `plan.ps1`): plano com `**Layout novo:** sim` sem `**Envelope de medidas**` (ou com linha sem sonda e casos) reprova — com o aviso, nenhum dos 7 planos de layout novo do sprint 5 do garden trouxe o envelope. Saída declarada: `**Envelope de medidas:** nenhum — <motivo>`, para a tela sem medida a decidir e o plano antigo que volta num GAP.
- **Regra 34 — a dispensa do aceite num lugar só** (`note.md` item 5, `plan.ps1`): plano que diz em qualquer frase que o aceite não roda, sem a linha `**Aceite:**` do cabeçalho, reprova (16 planos do garden dispensaram o aceite e a leitura da v3.57.0 reconheceu 7 — o cartão contradizia o plano). `**Cenários:** nenhum` = n-a; `**Aceite:** roda — <quem>` quando a frase fala de outra coisa. Rodado sobre os planos do sprint 5: reprova T-041, T-042, T-060, T-061, T-062, T-066, T-066b; os com a linha passam.
- **Natureza do GAP obrigatória** (`note.md` item 6, `run.ps1 done -Result gap`, `gap.md`, `developer.md`, `task-runner.md`): no sprint 5 do garden a linha `**Natureza:**` veio em 2 de 22 GAPs — a lista (aparência | desenho | produto) não tinha o que a maioria era — e sem ela não se mede quantos GAPs de aparência poderiam ir a um modelo mais barato. Entram `processo` e `ambiente` (ciclo completo, como antes); vale a linha `**Natureza:**`, senão a palavra na linha do 🔺 (como os devs escreviam: "🔺 GAP (ambiente / massa)"); sem nenhuma, o `done` recusa (exit 2) antes de qualquer efeito e o executor classifica com `-Nature` (sem acento). O run-log grava `🔺 GAP [<natureza> · <quem deu>]` — a contagem para a decisão do modelo, que é do stakeholder (`models.json`).
- **O accept acha o id pelo nome acessível e não confunde "ids não publicados" com estado de partida** (`note.md` item 13, `targets/android.ps1` `Find`, `accept.ps1` `Test-IdsHidden`, `run.ps1 done -Result env`): no emulador do garden (Android 15, WebView 124) o `uiautomator` não publica o id HTML como `resource-id` e o `accept` não chegou a nenhum critério no sprint 5 — a captura mostra o app na tela certa, mas o diagnóstico dizia "ESTADO DE PARTIDA" e mandava declarar `baseline` (o projeto já tinha `reset`/`seed base`). Agora o `Find` aceita o `content-desc` igual ao id (o `aria-label` da WebView; o `resource-id` vale primeiro) — é a condição que o stakeholder pôs em 08/11 para baixar o desvio da prova pelo CDP —, e com "tag ausente" e o dump só com ids do Android o `accept` diz **IDS NÃO PUBLICADOS** e o `done` bloqueia com esse motivo, sem reparo. Falta o lado do app: espelhar o id no `aria-label` só no build de prova (Task do garden).
- **Sinal de vida declarado pelo projeto** (`note.md` item 1, `lib.ps1` `Get-ProjectWaitSignal`, `run.ps1 wait`): `guards.json → waitSignals` — `when` (trecho do comando do agente), `paths` (o que o trabalho grava) e `alive` (comando que imprime algo enquanto ele roda, com prazo de 20 s). O `wait` mostra o último arquivo e o alive; 10 min sem ação do agente, sem arquivo novo e sem alive = POSSÍVEL TRAVAMENTO. Para o build do APK no container, que o plugin não mede.

Testes novos: a G14 libera o comando exato do roteiro do watcher e continua negando o laço da v3.57.0; `run.ps1 wait -For` (vivo o prazo todo, terminou no meio) e o `waitSignals` (alive rodando, sem sinal há 15 min, arquivo novo); a cobertura que espera a suíte pendente (reproduzido com o `verify.ps1` do `develop`: "módulo não medido" com a suíte verde); o APK por máscara e a idade pelo `apkSources`; o "## Agora" novo; as regras 33 e 34 do `plan.ps1` (rodadas também sobre os planos reais do sprint 5 do garden); a natureza do GAP (recusa, `-Nature`, palavra na linha do 🔺); o `Find` pelo `content-desc` e o IDS NÃO PUBLICADOS. Conferências 442/0, guardas 306/0. C3: R18, ps1-5.1, ownership e órfãos ok; **R17 falha desde a v3.57.0** (sem bloco `## v3.57` no `process-changelog.md` — o `develop` já reprova; a entrada da v3.57.0 diz "C3 ok"). **Não testado em sessão real:** o watcher numa espera do garden; o `waitSignals` com o build no container; o `apkSources` no garden (pede `apk` e `apkSources` no `guards.json`, do stakeholder); o "## Agora" lido por quem acompanha; a natureza em todos os GAPs de um sprint; o `content-desc` no `horta-api35` (depende de o app espelhar o id no `aria-label` do build de prova).

---
## v3.57.0 — 2026-11-07

**Branch:** `feat/v3.57.0` a partir de `develop` (`d88cb45`, v3.56.0 mesclada) · **Processo:** sem regra nova de trabalho dos papéis; o protocolo de espera é a fonte única em `sprint-run.md` §Protocolo de espera
Origem: `melhorias/plugin-report.md` (relatório intermediário do sprint 5 do garden, 07/11) e `melhorias/decisoes-plugin-report.md` (as escolhas do stakeholder, item a item). A causa comum de 11 dos sintomas: o plugin foi escrito e testado para o caminho em que tudo dá certo; o sprint real é feito de emulador lento, processo que não termina, notebook que dorme e plano que muda no meio.

Mudanças:
- **Protocolo de espera — as seis regras de todo ponto que espera** (`sprint-run.md` §Protocolo de espera; `fix-run.md`, `task-runner.md` e `operator.md` apontam para ele): verificar, prazo, morte, retomada, reinício, espera da sessão. Constantes medidas: 180 s (o ambiente move para segundo plano o comando que passa disso), 600 s (reparo do alvo), 10 min (POSSÍVEL TRAVAMENTO).
  - **`Invoke-Bounded`** (`lib.ps1`): saída em arquivo, nunca em pipe; prazo obrigatório; exit 124 no estouro; `-KeepDescendants` para o filho que deve sobreviver. Migrados para ele os três pontos com o mesmo defeito: `Repair-Android` (prazo `targets.android.repairTimeoutSec`, padrão 600 s — o reparo ficou ~2 h preso a um pipe herdado por um filho de longa duração; reproduzido: 26 s no caminho antigo, 4 s no novo), `Invoke-TargetSeed` (`WaitForExit()` sem prazo) e `Measure-CutAgent` (`ReadToEnd()` antes do `WaitForExit(60000)`, prazo decorativo).
  - **Guarda de processo solto** (`run-check-tests.ps1`): `Start-Process`, `Process::Start` e `ReadToEnd` de pipe fora do `lib.ps1` só com a marca `# protocolo: adb` ou `# protocolo: desprendido`. Provada nos dois sentidos, com injeção numa cópia.
  - **Modo desprendido e `target.ps1 -Kill`**: o processo que o run inicia e que deve sobreviver (emulador pelo AVD, filhos que o reparo declarado deixa vivos, servidor web) grava PID e hora de criação em `.team-project/.target-<alvo>.json`; `-Kill` encerra só o registrado, sem pedir ao stakeholder, e reconhece PID reaproveitado pelo Windows. `ownership.json` e `artifact-ownership.md` ganharam `.target-android.json`.
  - **O vigia** (`agents/vigia.md`, `run.ps1 wait`): agente barato (Haiku, só PowerShell, prompt fixo sem ID de Task) que confere a espera por até 10 min e devolve uma linha; só a sessão o dispara (G7); entra em `.active-agents`, e é isso que deixa a G20 liberar o fim do turno. `run.ps1 wait` é a sonda só de leitura (0 terminou · 3 vivo · 5 POSSÍVEL TRAVAMENTO); o `next` imprime a linha de disparo nos dois ramos "esperar". Teste real do desenho: o aviso do agente reabriu a sessão ~68 s depois; o ambiente move comando que passa de 180 s para segundo plano e o agente avisa de novo ao terminar.
  - `operator` bloqueia até o resultado do reparo e nunca deixa processo sem prazo. A G14 ganhou mensagem própria para `-ExecutionPolicy` (a negação não mudou).
- **O cartão obedece ao plano** (`lib.ps1` `Get-PlanScenarios`, `run.ps1`): a linha `**Aceite:** não roda — <motivo>` (ou uma linha de Aceite/Decisão que diga que o aceite não roda) esvazia os cenários no alvo e os passa a prova por teste; o cartão, o `start` e o `next` deixam de mandar o `accept.ps1`. Linha `**Aceite:**` no modelo de plano.
- **`# aguarda` em ciclo** (`run.ps1`, `lib.ps1` `Find-WaitCycle`): a Task que cria os nomes de teste do próprio cenário não espera por si mesma; sem Task elegível, o `next` mostra o ciclo e a espera por Task fora do quadro (mãe dividida em A/B).
- **`verify`**: suspensão do sistema detectada por salto de relógio — a rodada é repetida uma vez e registrada (`atenção: … rodada repetida e válida`); `verify.buildTimeoutMinutes` (teto próprio do build); `full` verde com alvo android e APK mais velho que o código avisa "o comando 'build' não regerou o APK" (antes só o accept recusava); `Get-ApkStaleness` e `Get-LatestApk` foram para o `lib.ps1`.
- **Mutação**: com `verify.compile` declarado, a mutação roda o Precheck sozinha antes (quando não há um verde registrado para a árvore, `precheck.json`) e para cedo com a lista; sem `verify.compile`, aviso alto de que a compilação dos mutantes não foi conferida. O Precheck "obrigatório na entrega do plano" não é possível (antes do código não há o que compilar).
- **Gate de ids de teste**: `testIds.dynamic` (ou `// testid-dinamico: <padrão> — <motivo>`) declara ids que só existem em tempo de execução — não reprovam, ficam listados como não conferidos; o aviso de atributo divergente (os controles têm `id`, o gate assumiu `data-testid`) diz que quem declara `testIds.attribute` é o stakeholder.
- **GAPs de aparência** (`implementation-plan.md` regra 33, `plan.ps1`, `gap.md`, `run.ps1`): `**Envelope de medidas**` no plano (o `plan.ps1` avisa, não reprova, nesta versão); o cartão traz o envelope; o dev marca `**Natureza:** aparência | desenho | produto` e o `done -Result gap` roteia (produto → stakeholder, aparência → parecer curto, desenho → ciclo completo); um GAP de aparência por Task.
- **Suíte**: o tempo de cada caso entra na linha e os 12 mais lentos saem no fim.

Fora desta versão (decisão do stakeholder ou dependência): a sonda de progresso do build para o vigia (depende do comando de build do projeto, ainda não informado); o accept confirmar o id dinâmico em tempo de execução (liga o `verify` ao aceite; só se prova em sessão real); o item "cobertura 'não medido' com suíte verde" (causa não verificada); a troca do modelo do Arquiteto para GAP de aparência (é `models.json`, do stakeholder — o parecer curto é por tamanho de resposta).

Conferências 429/0, guardas 304/0, C3 ok. **Não testado em sessão real:** o `SubagentStop` real do vigia, a linha `vigia` na tabela do `consumption.md` e o `next` completo com um vigia em voo (só simulados nos hooks e no `run.ps1 wait`); o `target.ps1 -Kill` e o registro do emulador num emulador real; o `Repair-Android` pelo `Invoke-Bounded` com o `repair` do container Docker (o filho do emulador sobrevivendo); o aceite declarado "não roda" com a redação do plano real do garden (cobertas a forma estruturada e duas frases); o ciclo de espera numa fila real; a suspensão do sistema de verdade (só o salto de relógio simulado); o Precheck automático com o `verify.compile` de um projeto real; o aviso de APK velho em app híbrido (o código web copiado para `src/main/assets/public` não entra na conferência); `testIds.dynamic` num projeto real; a natureza do GAP e o envelope com Arquiteto e dev reais.

---

## v3.56.0 — 2026-11-06

**Branch:** `feat/v3.56.0` a partir de `develop` (`b4d8f8d`, v3.55.0 mesclada) · **Processo:** v3.56 (a lição de cada GAP no lugar certo; o SM atualiza o lado do projeto no fechamento)
Origem: `melhorias/plano-v3.56.0.md`, aprovado pelo stakeholder em 06/11 com as recomendações do §9. Base: a classificação dos 117 GAPs do garden, sprints 1 a 5 (`melhorias/gaps-garden-s1-s5.md`).

Mudanças:
- **H · os três defeitos do plugin ainda abertos (10 dos 31 GAPs de defeito):**
  - **H1** (`accept.ps1`): cada erro do `Read-Scenarios` leva o id do cenário. Com `-Only`, contam só os erros dos cenários pedidos e os do arquivo; os outros saem num aviso de uma linha. De quebra: o "passo antes do primeiro `scenario`" passou a valer por arquivo; antes, caía no último cenário do arquivo anterior.
  - **H2** (`lib.ps1` `Get-SprintTasks`/`Get-PlanScenarios`/`Get-ScenarioFiles`, `run.ps1`, `close.ps1`): com plano legível, os cenários da Task são os da linha `**Cenários:**` do plano, ou nenhum com "nenhum — motivo". O backlog só vale antes do plano. O cartão, o `start` e o `next` dão `accept.ps1 -Scenarios <.scn da História> -Only <os do plano>`. A divergência com o backlog vira uma linha `cenários: o plano manda` no `run-log.md`, uma vez, sem formulário. O prompt do dev diz que ordem do cartão contra o plano é GAP de processo. O `close.ps1` (R30) também confere a lista do plano.
  - **H3** (`hooks/pre-tool.ps1` G9): um caminho que o `git check-ignore -q` diz estar ignorado (saída de build) é liberado, com a linha `G9 liberado (ignorado pelo git)` no `guards.log`. A G5 roda antes, então um segredo ignorado e protegido continua negado. Sem git, nada muda.
- **A · o GAP declara origem e destino** (`gap.md`, `technical-decision.md` §Origem e Lição, `implementation-plan.md` e `plan-rules-why.md` regra 29, prompt do GAP no `run.ps1`, `plan.ps1`):
  - toda decisão de 🔺 GAP tem as linhas `**Origem:**` (previsão · conhecimento · requisito · ambiente · processo) e `**Lição:**` (projeto · stack:<nome> · plugin · nenhuma). No plano, a decisão é escrita como `**Decisão do GAP <T-ID> (<data>):**`;
  - a regra 29 foi ampliada: reprova a decisão sem as duas linhas e o valor fora da lista. Num sprint anterior ao `**Classificação desde:**` do `knowledge.md`, ou sem o arquivo, a falta das linhas só gera aviso. Assim, as D antigas do garden S5 não travam o fim do sprint;
  - a D passa a ser gravada quando vale para mais de uma Task **ou** quando a lição é de projeto ou de stack.
- **B · conhecimento do projeto que atravessa sprints** (`roles/architect/templates/knowledge.md` novo, `lib.ps1`, `run.ps1`, `external-plan.ps1`, `plan.ps1`, `ownership.json`, `artifact-ownership.md` §1, manifesto do `.team-project`, `agents/developer.md`, `agents/architect.md`):
  - `architect/knowledge.md` guarda entradas `## K-<n>`. O **Vale para** aceita `todas`, T-ID ou glob de caminho. A entrada traz **Origem**, **Desde** e, quando é remédio temporário, **Até**. O teto é 15 KB;
  - o cartão do dev traz o bloco **Conhecimento do projeto**. O recorte da ficha e o pacote externo trazem o resumo das entradas (`Get-KnowledgeDigest`);
  - a linha do plano passou a `**Decisões:** D-<k>, K-<n>`. Citar uma K que não existe, ou copiar o texto de uma K, reprova;
  - o casamento usa os arquivos de `**Código a ler:**`/`**Fontes:**` da ficha e os de `**Arquivos tocados:**` do plano. O `**Arquivos previstos:**` da ficha é uma contagem, não uma lista;
  - dono: Arquiteto. O SM também escreve, mas só pela promoção do fechamento (G8).
- **C · camada de stack extensível** (`standards/stacks/ionic-capacitor/{guide,pitfalls}.md` novos, com 18 armadilhas do garden marcadas "confirmar em segundo projeto"; `pitfalls.md` vazio, com o formato, nas outras quatro stacks; `standards/README.md`; `lib.ps1` `Get-Stacks`/`Get-StackPitfallLines`; `common.ps1` `Get-InferredStacks`; G13):
  - o projeto declara as stacks em `guards.json` → `"stacks"`. Sem a chave, o plugin infere pelos arquivos da raiz e do primeiro nível, e o SessionStart avisa;
  - a camada local `.team-project/standards/stacks/<stack>/pitfalls.md` (`<STACK>-L<n>`) soma à do plugin. Uma entrada com `**Promovida:**` deixa de ser lida;
  - o cartão traz até 6 armadilhas que casam com a Task.
- **E · o SM atualiza o lado do projeto no fechamento** (`scripts/checks/knowledge.ps1` novo, `sm.md`, `workflow-sprint.md`, `retrospective.md` §Lições do sprint, `agents/scrum-master.md`, R6 e R16 com o índice):
  - `knowledge.ps1 -Sprint <n> -Check|-Apply` monta a tabela origem × destino em `sprints/<n>/lessons.md` e faz a promoção por cópia: D → K e D → `<STACK>-L`. Rodar de novo não duplica;
  - a lição de plugin vira ocorrência (iii). Um remédio com `**Até:**` também vira K;
  - o script aponta a **repetição com registro**: um GAP de conhecimento cuja decisão cita uma K, D ou armadilha que já existia, e diz se o registro chegou à Task ou não;
  - o script aponta como achado a decisão sem Lição (exit 1) e o teto estourado (`architect/consolidation.md`, primeiro item do próximo `prepare`);
  - o script levanta propostas de configuração: `stacks`, comandos liberados, reparos e GAPs de ambiente.
- **D · lição de plugin** (`workflow-sprint.md` critério iii, `plugin-report.md` §GAPs de processo, R25): entra no mesmo formulário investigar × ignorar e vai ao relatório sem o contexto do projeto.
- **F · migração** (`team-update.md` 7m, `team-init.md` 4a, `knowledge.ps1 -Migrate [-Apply] [-Classify] [-Retire]`):
  - o update cria o `knowledge.md` com `**Classificação desde:**` igual ao sprint seguinte ao aberto e cria a pasta local de stacks;
  - pergunta as stacks e o destino de cada D sem classificação. Para o garden S5, as respostas de 06/11 ficam escritas no ritual;
  - grava as linhas nas D e retira uma K quando a correção prevista no **Até** chegou;
  - não promove nada do sprint aberto: isso acontece no close dele. A semente das 25 lições do garden fica para o primeiro `prepare`.
- **Documentos:** `how-to.md` (seção Conhecimento do projeto), `sprint-run.md`, README do QA, `hooks/COVERAGE.md` (G9), entrada v3.56 no process-changelog (a v3.53 foi arquivada, R17).

Conferências 404/0 (+24), guardas 297/0 (+10), C3 ok.

**Não testado:**
- a escolha da Lição por um Arquiteto real;
- o casamento por glob em Tasks reais do garden (os testes usam árvores pequenas);
- o formulário do fechamento numa sessão real (lições de plugin e propostas de configuração no formulário único);
- a H2 numa Task do garden com o plano diferente do backlog;
- o `-Migrate` no `decisions/S5.md` real (o teste usa um arquivo com a mesma forma);
- a G9 com o `.gitignore` de uma subpasta (`source/.gitignore`) num repositório real.

**Riscos:**
- a repetição com registro só aparece quando a decisão cita o ID que já existia (K-, D-, `<STACK>-P/L`). Se o Arquiteto não citar, a repetição passa sem aviso;
- a inferência de stacks só olha a raiz e o primeiro nível;
- a G9 chama o `git` uma vez por escrita fora do plano;
- as 18 armadilhas do Ionic vêm de um projeto só.

## v3.55.0 — 2026-11-05

**Branch:** `feat/v3.55.0` a partir de `develop` · **Processo:** v3.55 (fechamento da margem, verificador por caminho, padrão de ids de teste, comandos do run declarados antes da construção)
Origem: carta 2 da sessão do sprint 5 do garden (fechamento R7-margem) e padrão de ids decidido pelo stakeholder em 05/11; itens 10 e 11 da fila do `/review`.

Mudanças:
- **A · fechamento e margem do dev** (`lib.ps1` `Get-MarginAdjustments`, `close.ps1`, `agents/developer.md`, `delivery-report.md`):
  - **A1:** linha de ajuste fora do formato (sem crases, espaços diferentes) tem leitura tolerante; o `close` registra o formato **e segue** com as travas do ajuste, numa única saída `R7-margem falhou`. O `run.ps1 done` já repassava todas as linhas `R7*`.
  - **A2:** plano com `sem prova:` + ajuste de teste → mensagem "abra 🔺 GAP com esta linha, sem nova rodada de `done`".
  - **A3:** margem `- A<k> · fixture · <arquivo de teste> · … · regra: <standards/… § do padrão de ids | dump .xml>`: arquivo em **Arquivos tocados:**, regra obrigatória, dump citado existente; vale com o plano em `sem prova`.
  - **A4:** campo `**Corrige:** T-nnn` e `### Testes herdados` na §6 (regra 31 do plano); o `plan.ps1` reprova plano de correção sem a seção, aceita `nenhum — <motivo>`; plano comum não é afetado.
- **B · verificador** (`verify.ps1`, `guards.json` modelo, `team-update.md` 7h):
  - **B1:** `verify.focused` aceita lista de objetos `{ command, paths, testRoot, testItem }`; o comando sai do caminho do teste (casamento de glob dos hooks), no focused e na mutação (linha de base e mutantes). `guards.json` antigo (texto ou lista de textos) se comporta como antes.
  - **B2:** `tests 0` do `node:test` (TAP e `ℹ`) e `Could not find '…'` são inconclusivo.
- **C · padrão de ids** (`standards/test-ids.md` novo, perfis Angular, React e Kotlin/Android, `lib.ps1`, `web.ps1`, `android.ps1`, `ids.ps1` novo):
  - **C1:** gramática única (kebab-case com `.`, `primeiro`/chave, nunca índice, nenhum id de linha prefixo de outro), tabela de padrões, quais elementos levam id; o atributo muda por alvo (`id` no híbrido, `data-testid` na web, `testTag` no Compose).
  - **C2:** `guards.json → testIds.attribute` (precedência: ele, `targets.web.testIdAttribute`, `data-testid`); o alvo web o usa; o android já localiza pelo `resource-id` puro do WebView.
  - **C3:** `Find-UntaggedUi` enxerga os controles do Ionic (`ion-tab-button` isento), `ion-item`/`li`/`tr` de lista (`*ngFor`/`@for`) e a raiz de `*.page.html`; reconhece `id=`, `[id]=`, `[attr.id]=`. React e Compose: raiz fica ao QA.
  - **C4:** plano (P3 `medido: dump`, ids pelo mapa) e README do QA (cenário por id, texto só em tela de fora).
  - **C5:** `ids.ps1 -Map` grava `.team-project/architect/ids-map.md` (gerado do código; dono Arquiteto em `ownership.json` e `artifact-ownership.md` §1).
- **D · cliente:** `ids.ps1 -Audit` (só leitura, sempre exit 0; seis seções) e `team-update.md` 7l (resume em até 6 linhas, dois formulários: atributo e retrofit como Habilitadora; não edita código, plano aprovado nem `.scn`); `team-init.md` 4a escolhe o atributo.
- **F · comandos do run** (`plan.ps1`, `run.ps1`, `lib.ps1`, `hooks/common.ps1`, `pre-tool.ps1`):
  - **F1:** `### Comandos da Task` na §7 (regra 32); `plan.ps1` confere cada trecho contra a lista base da G14 + `runCommands` + reparo (o mesmo casamento por prefixo, que passou do `pre-tool.ps1` para o `common.ps1`); instalação, rede, push e destrutivo reprovam.
  - **F2:** `run.ps1 next`/`start` param **uma vez** com os faltantes de todos os planos da História; `run.ps1 allow -Commands … [-Deny …] -By …` grava em `runCommands` (resto do arquivo intacto) e no `run-log.md`; o decidido não é perguntado de novo; negado volta ao Arquiteto.
  - **F3:** a mensagem da G14 aponta o formulário único (`<ID> 🔺 comando: <prefixo>`). A lista da G14 não muda.
- **G · app híbrido em emulador de container:** caminho documentado (serial de rede, `id`, `baseline`) em `standards/test-ids.md` §6, README do QA e `how-to.md`; limite: WebView sem `id` no dump fica `[PARCIAL]`, sem `adb input` livre. Sem driver por CDP.
- **Documentos:** `working-rules.md` R4, `sprint-run.md`, `fix-run.md`, `task-runner.md`, `how-to.md`, `hooks/COVERAGE.md`, `implementation-plan.md` (regras 31 e 32, P3), `plan-rules-why.md`, entrada v3.55 no process-changelog (a v3.52 foi arquivada, R17).
- **Recusados (decisão do stakeholder):** mutação manual do dev como evidência de R7-margem; dispensar a trava para teste da própria Task. A ida da T-072b ao Arquiteto foi correta pelo processo.

Conferências 380/0 (+33), guardas 287/0 (+1), C3 ok. **Não testado:** o `accept` num emulador real com `testIds.attribute = "id"` (o item G só fecha na fila quando essa prova rodar); o `ids.ps1 -Audit` no garden real (os testes usam uma árvore de teste); o formulário único do `run.ps1` numa sessão real (os testes cobrem `start` e `allow`). **Riscos:** a heurística de lista web limita-se a `ion-item`/`li`/`tr` com `*ngFor`/`@for` (card em `div` fica ao QA); a raiz da tela só é conferida em `*.page.html`; o prefixo que o `run.ps1` sugere para `runCommands` (até 3 palavras) pode ser mais largo que o desejado (`node`) e o stakeholder o ajusta no formulário; o `marketplace.json` não traz versão, então só `plugin.json`, CHANGELOG e README foram atualizados.
## v3.54.2 — 2026-11-05

**Branch:** `fix/v3.54.2` empilhada sobre `fix/v3.54.1` (ainda não mesclada) · **Processo:** addendum v3.54.2 (accept que para no estado de partida, progresso visível, quadro em dia)
Origem: pontos 3 e 4 da carta da sessão do sprint 5 do garden (T-063 e o quadro, 05/11); o stakeholder aprovou D, E, F e G em 05/11.

Mudanças:
- **D · accept para no estado de partida** (`accept.ps1`, `run.ps1 done`, `mark.ps1`):
  - os 2 primeiros cenários falham na mesma tela (tela e textos do `[tela: …]`) e nenhum passa: o accept para com exit 4, "ESTADO DE PARTIDA" e `startState` no `result.json`; o resto não roda. Na T-063, 7 cenários × ~7 min falharam na introdução;
  - o `done -Result env` lê o `startState`: sem reparo do emulador e com bloqueio "estado de partida — <tela>", sem a etiqueta da prova pendente, então o `next` não o reabre; o formulário ao stakeholder traz a captura e oferece o `baseline` ou o ajuste do cenário.
- **E · progresso durante o accept** (`accept.ps1` `progress.json`, `lib.ps1` `Get-AcceptProgress`/`Get-TaskWait`, `run.ps1 next`):
  - a cada cenário, o accept grava quantos passaram, quantos falharam seguidos e o último (detalhe com a tela em texto e a captura);
  - a espera no `next` e no `/team-status` mostra isso. Nenhum passou em 15 min, com 2 falhas ou mais: **SEM AVANÇO**, com o mesmo tratamento do POSSÍVEL TRAVAMENTO. Antes, a captura de falha contava como sinal de vida.
- **F · estado de partida declarável** (`targets.android.baseline`): o nome de uma massa de `seeds`, aplicada depois de instalar o APK e depois de cada `reset`; o `-ParseOnly` reprova baseline que não é massa declarada.
- **G · quadro em dia** (`kanban.ps1`, `lib.ps1` `Get-BlockLines`/`Get-TargetRetakeCount`, `run.ps1 next`):
  - Task sem marcador (entrada fora da Planning, divisão) aparece em ⬜ A fazer; antes, sumia até a primeira transição;
  - a 🔴 mostra o motivo curto ao lado (a última linha dela em Bloqueios);
  - reabertura automática pelo alvo de volta **uma vez**: a Task já reaberta (linha "prova no alvo retomada") que cai de novo fica 🔴 e vai ao stakeholder com a última falha do accept. A T-063 foi e voltou duas vezes, um operator em cada.
- **Documentos:** `how-to.md` (serial de rede, baseline, accept que para cedo, reabertura uma vez), `sprint-run.md`, `agents/task-runner.md`, README do QA, addendum no process-changelog.
- **Recusados:** tipos de bloqueio (a dependência vai na coluna "Depende de") e a sessão abrir a captura (a tela vai em texto no `next`).

Conferências 347/0 (+10), guardas 286/0, C3 ok. **Não testado:** o accept num emulador real. O teste extrai as funções do `accept.ps1` e simula os cenários; o `baseline` aplicado de fato e o `progress.json` foram vistos só por esse teste. **Riscos:** um defeito real do app que deixe a tela inicial sem o id esperado também cai em "estado de partida", e vai ao stakeholder com a captura em vez de ir ao dev. A tela em texto (`[tela: …]`) só existe nas falhas do Android que procuram um id: `assert-text` e o alvo web não acionam a parada cedo.

## v3.54.1 — 2026-11-05

**Branch:** `fix/v3.54.1` a partir de `develop` (com a v3.54.0 mesclada pelo PR #119) · **Processo:** addendum v3.54.1 (alvo que se religa, margem stub, plano reconferido no meio da construção)
Origem: carta da sessão do sprint 5 do garden ao dono do plugin (T-063, 04–05/11); o stakeholder aprovou os itens A, B e C em 05/11.

Mudanças:
- **A · emulador de rede se religa** (`targets/android.ps1`; `sprint-run.md`):
  - serial `host:porta` fora do `adb devices`: o pré-voo roda `adb connect` antes de reprovar. Porta recusada → "o emulador (ou o container dele) está fora"; conexão aceita com o aparelho `offline` → "iniciando ou travado"; religado → segue a conferência (tempo ligado, memória). Na T-063, o container estava no ar havia 9 h e só a conexão do `adb` tinha caído;
  - o reparo declarado espera com um laço de `adb connect`, porque o `wait-for-device` não religa serial de rede (era o "não voltou em 180 s"); a espera do boot religa se a conexão cair;
  - antes do formulário de bloqueio de ambiente, a sessão roda `target.ps1 -Target <alvo>` e cita a linha dele.
- **B · plano reconferido no meio da construção** (`plan.ps1`, `run.ps1`):
  - a `- Contagem:` vale pela árvore de trabalho **ou** pelo último commit (HEAD). Antes, reconferir o plano com o código no meio reprovava sempre;
  - `run.ps1 start` recusa plano acima de 30 KB. Com a construção começada, o Arquiteto substitui o trecho que a decisão derrubou e a Task não se divide; antes dela, divisão pelo `next`. O prompt do GAP manda substituir, não acrescentar, e rodar o `plan.ps1`.
- **C · margem stub** (`hooks/test-files.ps1` `Test-MountingSpec`, G9, `close.ps1` R7-margem, `lib.ps1` `Get-MarginAdjustments`, commit da Task):
  - teste que já existe, fora da lista, que cita um arquivo de produção do plano: a G9 libera a edição; o dev acrescenta o stub da dependência nova e registra `- A<k> · stub · `<teste>` · <a dependência>`;
  - o `close` reprova teste assim alterado sem a linha e o stub em teste que não monta nada do plano; o commit da Task inclui os testes da margem stub; o QA confere que só o stub mudou. Na T-063, 29 casos em dois specs foram ao Arquiteto por isso.
- **Documentos:** `implementation-plan.md` (regras 22 e 30: substituir no GAP; `- Contagem:` dos testes que montam o componente com dependência nova), `agents/developer.md` (regra 1), `delivery-report.md`, `working-rules.md` R4, README do QA, `sprint-run.md`, addendum no process-changelog.

Conferências 337/0 (+13), guardas 286/0 (+4), C3 ok. **Não testado:** `adb connect` contra um emulador real em container (o teste usa adb falso), o fluxo de stub numa sessão real. **Riscos:** a G9 reconhece "teste que monta" pelo nome do arquivo de produção citado no teste; import por barril (`'../pages'`) não é reconhecido e continua indo a 🔺 GAP. O teste do garden que passava sozinho e falhava na suíte (152 × 160 px) sugere estado vazando entre testes; isso é do projeto, não do plugin.

## v3.54.0 — 2026-11-04

**Branch:** `fix/v3.54.0` a partir de `develop` (com a v3.53.7 mesclada pelo PR #117) · **Processo:** v3.54 (mutação pela regra e margem do dev; R4 ganha a margem; bloco v3.51 arquivado)
Origem: os dois pontos do relatório de encadeamento do sprint 5 do garden que ficaram para decisão na v3.53.7; o stakeholder decidiu em 04/11 seguir com os dois.

Mudanças:
- **Mutação pela regra, trecho do dev** (`lib.ps1` `Get-Mutations`/`Get-DeliveryText`/`Get-TaskMutations`, `verify.ps1`, `plan.ps1`, `fix.ps1`):
  - o plano declara `- M<k> · teste `<t>` · `<produção>` · regra: <o que a mutação quebra>`; o dev escreve `- M<k> · … · `<trecho>` → `<mutante>`` no bloco `**Mutações:**` do relatório de entrega (sprint: `delivery/<T-ID>.md`; fix: a seção `## F-<nnn>`), e a última linha com o mesmo M<k> vale;
  - `verify -Mode mutation` (e `-Precheck`) roda a linha do dev; sem ela, ou com outro teste/arquivo, a mutação sai `inconclusivo` dizendo o que escrever; trocado o trecho na mesma árvore, a mutação roda de novo; o registro guarda `rule`, `find` e `replace` para o QA;
  - o `plan.ps1` reprova o trecho literal que ainda não existe no código (arquivo novo ou trecho que a Task vai escrever) — no maior plano do sprint 5 eram 19, adivinhados — e a `regra:` vazia; literal com trecho que já existe uma vez continua valendo.
- **Margem do dev** (`close.ps1` R7-margem, bloqueante; `lib.ps1` `Get-MarginAdjustments`):
  - o dev corrige sem 🔺 GAP o defeito mecânico do próprio teste e o CSS cujo valor uma regra do projeto já define, e registra em `### Ajustes na margem` (`- A<k> · teste · `<arquivo>` · <o que mudou>` / `- A<k> · css · `<arquivo>` · <o que mudou> · regra: <onde>`);
  - o `close` só fecha com as travas: arquivo em **Arquivos tocados:**; teste ajustado com mutação no plano, pega na árvore do verify full; CSS com a regra citada; linha fora do formato reprova. Na maior Task do sprint 5, 3 das 4 decisões de GAP eram desses dois tipos.
- **Documentos:** `implementation-plan.md` (§6, regras 18 e 30, exemplo), `plan-rules-why.md`, `fix-plan.md`, `external-plan.md`, `external-fix-plan.md`, `delivery-report.md`, `agents/developer.md` (regras 1 e 6), `working-rules.md` R4 e o índice, README do QA (frente 2), process-changelog v3.54 (v3.51 arquivada).

Conferências 324/0 (+7), guardas 282/0, C3 ok. **Não testado:** o fluxo numa sessão real (dev escrevendo a linha da mutação e o ajuste na margem). **Riscos:** o QA é quem julga se a mutação do dev ataca a regra declarada — uma mutação "pega" que muda outra coisa passa pelo script; a margem de teste vale só em teste com mutação, então teste de `interface simples` sem mutação continua indo a 🔺 GAP.

## v3.53.7 — 2026-11-04

**Branch:** `fix/v3.53.7` a partir de `develop` (com a v3.53.6 mesclada pelo PR #115) · **Processo:** addendum v3.53.7 (prova pela camada certa, premissa de layout medida, decisão do sprint num lugar só)
Origem: relatório "Encadeamento plano, construção e QA — sprint 5" do garden, 04/11, e as decisões do stakeholder de 04/11 (resolver: matriz de prova, premissa de layout lida, decisão colada em vários planos, checagem do alvo antes do accept; manter: teto do plano em 30 KB e a QA do fim como está). O contrato de ids "feito uma vez" já não tem voltas desde a v3.53.6 (o id do `.scn` é o pedido ao dev, e o `verify` reprova o que falta); a checagem do alvo já tinha memória, idade do APK, reinício no 1º accept e launch do zero — faltava a massa de dados.

Mudanças:
- **Escolher opção e carregar massa no cenário** (`accept.ps1`, `targets/android.ps1`, `targets/web.ps1`, `web-runner.js`, `lib.ps1` `Get-TargetSeeds`/`Invoke-TargetSeed`):
  - `select <id> = <opção>`: toca o combo, a lista suspensa ou o seletor, escolhe pelo texto visível (fora do próprio controle; rola a lista aberta se preciso) e confirma se o seletor abriu um diálogo com botão (`targets.<alvo>.selectConfirm`, padrão `^(OK|Ok|Confirmar|Concluir|Pronto|Aplicar|Done)$`); na web, `<select>` nativo pelo rótulo. No sprint 5, o caso central da Task de canteiros ficou sem cenário porque a linguagem não escolhia opção;
  - `seed <nome>`: roda o comando de `targets.<alvo>.seeds.<nome>` (PowerShell, na raiz, prazo `seedTimeoutSec` 300 s, com `ACCEPT_TARGET`, `ACCEPT_SEED` e `ACCEPT_SERIAL`/`ACCEPT_PACKAGE` ou `ACCEPT_URL`); falhou = FALHA DE AMBIENTE (exit 4), não defeito do app. O `reset` zerava a base e o cenário rodava sem os dados;
  - pré-avaliação: o `accept -ParseOnly` do QA reprova `select` sem `=`, `seed` sem nome e **massa não declarada** no alvo — antes de qualquer aparelho.
- **Prova pela camada mais barata** (README do QA): antes do cenário de aparelho, o QA decide a camada que prova o critério (unidade, serviço ou render vão `(teste)`); o que fica no aparelho diz o estado de partida e a massa (`reset`, `seed`, `launch`); gesto que a linguagem não tem desce para `(teste)` na hora.
- **Premissa de layout medida executando** (`plan.ps1` regra 26, `implementation-plan.md`, `plan-rules-why.md`): com `**Layout novo:** sim`, premissa de geometria (posição, tamanho, sobreposição, margem, rolagem, popover…) cujo `medido:` não executou nada — `Grep`/leitura, inclusive de `node_modules` — reprova; a saída é a sonda de render do operator (`operator/<n>/<T-ID>-plano/`) ou `não exercitada … · verifica: dev em <passo do render>`. No maior plano do sprint 5, 9 premissas saíram da leitura do código do Ionic e as 4 decisões de GAP da Task vieram do render real.
- **Decisão do sprint num lugar só** (`plan.ps1` regra 29, `lib.ps1` `Get-SprintDecisions`/`Get-TaskDecisionLines`/`Get-DecisionsDigest`, `run.ps1`, `external-plan.ps1`, `implementation-plan.md`, `technical-decision.md`, `architect.md`, `developer.md`):
  - decisão de 🔺 GAP que vale para mais de uma Task vai **uma vez** em `.team-project/architect/decisions/S<n>.md` (`## D-<k> — <título>`, `**Vale para:** todas | T-…`); o plano a cita em `**Decisões do sprint:**`;
  - o `plan.ps1` reprova citação de D inexistente e a linha da decisão copiada no plano;
  - o cartão do dev traz as que valem para a Task (todas, as que a citam e as que o plano cita), uma linha cada; o recorte da ficha e o pacote do plano externo trazem todas ao Arquiteto, para citar;
  - o prompt do GAP no `run.ps1 done` deixou de mandar "registrar também no plano" de cada Task afetada — era a origem das cópias: a mesma regra sobre emulador fora e teste instável estava em 8 planos.

Conferências 317/0 (+10), guardas 282/0, C3 ok. **Não testado:** `select` e `seed` num emulador ou navegador real (só o -ParseOnly e a função da massa); a sonda de render do operator numa sessão real. **Riscos:** a premissa de layout é reconhecida por vocabulário (px, margem, sobreposição, popover…) — afirmação de geometria com outras palavras passa; o botão de confirmação do `select` é achado pelo texto, e um "OK" de outra parte da tela só é tocado se o seletor ainda estiver aberto.

## v3.53.6 — 2026-11-04

**Branch:** `fix/v3.53.6` a partir de `develop` (com a v3.53.5 mesclada pelo PR #113) · **Processo:** addendum v3.53.6 (Task grande se divide, prova pendente bloqueia, cota em vez de US$)
Origem: relatório do sprint 5 (parcial) do garden ao dono do plugin, 03/11, e as decisões do stakeholder de 04/11 sobre cada item. Do relatório, três itens não viraram mudança: o item 8 (executor devolvendo antes do dev) já estava corrigido na v3.53.3; o item 7 tinha a causa errada (o `accept` já reinstala o APK mais novo do disco — o APK em disco é que era mais velho que o código); o item 10 usou preços de outros modelos (Opus 5, Sonnet 4.6, Haiku 4.5) e o `consumption.ps1 -Session` já mede a sessão principal.

Mudanças:
- **Plano acima de 30 KB reprova e a Task se divide** (item 1; `plan.ps1`, `lib.ps1` `$PlanMaxKb`/`Get-PlanKb`, `run.ps1`, `external-plan.ps1`):
  - desde a v3.53.2 o tamanho só avisava, e os 4 planos acima de 30 KB do sprint (60, 46, 34 e 33 KB) foram inteiros ao dev — os dois maiores tiveram 6 cortes da G23 e 3 GAPs;
  - a regra 22 agora reprova acima de 30 KB, com a mensagem de **não cortar, não encurtar nem corrigir as outras linhas** (o corte da v3.53.2 custou metade do plano da T-042);
  - o `run.ps1 next` leva a Task à mesma divisão da ficha grande (instância curta do Arquiteto, IDs com sufixo), com os blocos do plano grande como base: cada ficha nova leva `**Base:** \`<plano>\` — <blocos/passos>` e o Arquiteto da Task nova reaproveita esse trecho;
  - no plano externo, o plano grande devolvido vai à divisão, não a um pacote de correção, e o plano de origem vai junto no pacote seguinte.
- **Cartão da G23 com os passos que faltam** (item 2; `run.ps1` `Get-RemainingSteps`/`Write-Handoff`, `developer.md`, `task-runner.md`): com `### Parei no passo`, o cartão da instância nova traz o que já está provado (até 2 KB) e os passos do plano do ponto de parada até o fim do bloco (até 8 KB; acima, o ponteiro para o resto). O prompt manda seguir pelo cartão e não reabrir o plano.
- **Ids de teste são padrão de código** (item 4; `verify.ps1`, `lib.ps1` `Get-TestIdFindings`, `standards/stacks/*/guide.md` e `quality.md`, README do QA). Pedido do stakeholder: "nunca mais termos problema durante as rotinas de QA". No fim do `verify -Mode full`, a chave `testids` reprova (exit 1) quando:
  - (a) um id citado pelos cenários de tela da Task (sem `(teste)` e sem `# aguarda` de outra Task) não existe no código de produção — constante e prefixo de id dinâmico valem; a saída traz o id, o cenário e o `.scn:linha`;
  - (b) um controle interativo dos arquivos da Task não tem id — Compose (`Button(`, `TextField(`, `Checkbox(`, `.clickable`, `items(` de lista…) sem `testTag(`, web (`<button`, `<input`, `<select`, `<textarea`, `<a` com ação) sem `data-testid`; a saída traz `arquivo:linha`;
  - exceção explícita na linha ou na anterior: `// sem-testid: <motivo>` (ou `{/* … */}`, `<!-- … -->`), com motivo obrigatório.
- **Emulador em container mais limpo** (item 5; `targets/android.ps1`, `accept.ps1`):
  - `targets.android.memoryCmd` + `maxMemoryMB`: o pré-voo lê a memória do emulador por um comando do projeto (ex.: `docker stats`) e, acima do limite, o reparo roda — no sprint 5, o qemu chegou a 13,5 GB de RSS após 5h20;
  - **reinício no primeiro `accept` de cada Task** (decisão do stakeholder): com `targets.android.repair` declarado, o primeiro `accept` da Task roda o reparo antes da rotina (marca `fresh-start.json` na pasta do accept da Task); `freshStart: false` ou `-NoRepair` desligam.
- **G14 libera o alvo** (item 6; `hooks/pre-tool.ps1`): os scripts de conferência do plugin passam também nas formas `& <caminho>\x.ps1` e `<caminho>\x.ps1` (e com `$env:CLAUDE_PLUGIN_ROOT`), e cada trecho do comando declarado em `targets.<alvo>.repair` entra na lista operacional do run — no sprint 5, o operator fez o reparo à mão e a Task voltou sem prova.
- **APK mais velho que o código reprova o `accept`** (item 7; `Get-ApkStaleness`): antes de instalar, o `accept` compara o APK com o fonte mais recente do módulo (`src/`, `res/`, manifesto, `build.gradle`); fonte mais novo → exit 2 "reconstrua (assembleDebug) antes do accept". Módulo que não se infere: só a nota.
- **Prova no alvo pendente bloqueia a Task** (item 9; `close.ps1`, `mark.ps1 -Reason`, `lib.ps1` `Get-TargetPendingIds`, `run.ps1`): "nenhum aplicável" por alvo fora do ar reprova a R30 e a R7-aceite no `close`; o `done -Result env` com o accept parado por ambiente imprime `mark.ps1 -To blocked -Reason "prova no alvo pendente — <motivo>"`, que grava a linha em Bloqueios; a cada `next` sem Task em construção, o alvo é conferido e, de volta, a Task sai de 🔴 para 🟪 e o operator roda o accept pendente (a linha vira "prova no alvo retomada"). No sprint 5, 3 Tasks fecharam ✅ sem prova no aparelho.
- **Consumo pela cota da assinatura, sem US$** (item 10; `scripts/statusline/quota-statusline.ps1`, `consumption.ps1`, `team-view.ps1`, `templates/consumption.md`):
  - a status line do plugin mostra `<modelo> · 5h 37% (reinicia 14:20) · semana 12%` e grava cada mudança da cota em `%USERPROFILE%\.claude\quota-log.jsonl` (global: a cota é da conta). É o único lugar documentado do Claude Code que expõe a cota (`rate_limits` do JSON da status line); hooks, OTEL e CLI não a expõem;
  - o `consumption.ps1` tira o US$ e rateia a subida da cota (5h e semanal) entre as rodadas ativas em cada intervalo, pelos tokens ponderados por modelo (pesos iniciais = razão de preço da API, só como aproximação; `.team-project/quota-weights.json` troca); saem a coluna Cota 5h / Cota semana nos Totais, a nota `cota 5h +x% · semana +y%` por rodada e a seção **Cota da assinatura** (por modelo, por Task, total da semana no sprint e a calibração % por milhão de tokens nos intervalos com um modelo só);
  - o `/team-usage` mostra tokens, tempo, % dos tokens por papel e a cota atual com a subida da semanal desde a 1ª rodada do sprint.

Conferências 307/0, guardas 282/0, C3 ok. **Não testado:** divisão por plano grande e cartão de retomada numa sessão real; reinício do container, memória e idade do APK num emulador real (só as funções puras); a status line numa sessão real (os campos de `rate_limits` vêm da documentação). **Riscos:** a detecção de controle sem id é por padrão de texto (componente que repassa o `modifier` do chamador e `@Preview` pedem a exceção; template inline do Angular não é lido); a cota rateada fora do close/retro inclui a sessão principal nas rodadas; uso da conta fora do plugin cai nos mesmos intervalos.

## v3.53.5 — 2026-11-02

**Branch:** `fix/v3.53.5` a partir de `develop` (com a v3.53.4 mesclada pelo PR #111) · **Processo:** addendum v3.53.5 (espera com sinal de vida)
Pedido do stakeholder, no sprint 5 do garden: acompanhar as paradas longas para saber se são travamentos, e mostrar no `/team-status` a Task em execução e há quanto tempo ela roda. O que estava acontecendo, medido no projeto:
- o reparo do alvo (`target.ps1 -Repair`, pid 2032) ficou **81 min parado, com 1 s de CPU**, à espera de `adb emu kill`;
- a causa eram **dois emuladores nas mesmas portas 5554/5555**: o AVD local `horta-api35`, aberto por um reparo anterior, e o container `horta-emulador`;
- a trava do alvo tinha dono `target.ps1 android`, que o `Get-TaskBusy` não via, então o `next` mandava disparar outro executor, cujo `accept` ficaria até 3 h barrado;
- a G20 barrou **43 fins de turno num dia, todos na T-042** (a primeira elegível do quadro), enquanto o `next` mandava esperar a T-061.

Mudanças:
- **`adb` com prazo** (`targets/android.ps1`):
  - toda chamada passa por `AdbT` com tempo máximo: 90 s por padrão, 30 s no `devices`, 20 s no `emu kill`, 600 s no `install`, 180 s para o aparelho voltar depois do reparo e 15 s por consulta do boot;
  - ao estourar, o `adb` é encerrado e o comando fica em `$script:AdbTimeout`;
  - a saída vem em UTF-8;
  - no pré-voo, um `adb` que não responde vira "servidor do adb travado".
- **Um emulador só:**
  - no reparo pelo AVD local, se as portas 5554/5555 estão com outro processo (Docker), o plugin recusa abrir um segundo emulador e manda declarar `targets.android.repair` sem o `avd`;
  - `targets.android.serial` (opcional) fixa o aparelho de trabalho;
  - sem `serial` e com mais de um aparelho no `adb devices`, o pré-voo pede o `serial` em vez de falhar com "more than one device".
- **Sinal de vida da espera** (`lib.ps1`):
  - `Get-WaitPulse` lê, sem gravar nada, há quanto tempo o comando roda, a CPU da árvore de processos, o processo mais fundo (onde de fato espera) e a última gravação na pasta do job;
  - 10 min ou mais sem CPU nem arquivo novo = `POSSÍVEL TRAVAMENTO`.
- **`Get-TaskWait` / `Get-TaskBusy`:**
  - além do `verify` e do `accept` da Task, o reparo do alvo também segura a Task: vale qualquer dono da trava, menos o `accept` de outra Task;
  - o texto traz o sinal de vida;
  - o `Enter-TargetLock` também traz o sinal de vida e, se o dono parece travado, diz como sair em vez de "espere" por até 3 h.
- **`run.ps1`:**
  - o `next` mostra o sinal de vida em cada espera e, com `POSSÍVEL TRAVAMENTO`, manda levar ao stakeholder: encerrar o processo (decisão dele) e retomar por dev novo, ou seguir esperando;
  - a decisão de esperar vai em `.team-project/.next-verdict`, que cada `next` apaga ao começar;
  - o `done` com `ESPERANDO` também grava a decisão.
- **G20** (`hooks/stop.ps1`): segue a decisão "esperar" do `next` por 30 min. Mais velha que isso, barra de novo e a sessão roda o `next`. A Task citada é a do `.active-task` quando ela está elegível.
- **`/team-status`** (`team-view.ps1`) ganhou a seção **Em execução**:
  - a Task do `.active-task` e há quanto tempo roda desde o último `start`;
  - o último sinal de vida (agente, `verify`, `accept`, relatório);
  - o comando em espera, com o sinal de vida;
  - `⚠ PARADA` quando o run está em andamento e nada roda para a Task há 20 min, ou `run pausado`;
  - sem Task em construção, a última Task trabalhada.
- **Documentos:**
  - `how-to.md`: exemplo e leitura do "Em execução", um emulador só, `serial`, prazo do `adb`, e um exemplo de `repair` que não duplica o aparelho (o `adb connect localhost:5555` do exemplo anterior punha o mesmo emulador duas vezes no `adb devices`);
  - `sprint-run.md` passo 5 da construção;
  - `COVERAGE.md` (G20);
  - addendum v3.53.5 no `process-changelog.md`.
- **Testes:** conferências (blocos 16e e 16f: reparo do alvo segura a Task, `POSSÍVEL TRAVAMENTO` com 25 min e sem ele com 1 min, `.next-verdict` gravado e apagado, "Em execução", `PARADA` e run pausado, `adb` encerrado no prazo) e guardas (G20 com a decisão de 2 min e de 45 min, Task em construção citada).
- **No garden, fora do plugin** (pedido do stakeholder):
  - o AVD local `horta-api35` foi removido e o container `horta-emulador` ficou como o único emulador;
  - `docker/emulator-repair.ps1` e `docker/emulator-fix.sh` corrigem três defeitos da imagem `budtmo/docker-android` que impediam o emulador de subir depois de um `docker restart`: o `sed '1d' /etc/passwd` que apaga o root, a trava `/tmp/.X0-lock` do Xvfb e as travas do AVD;
  - medido: três partidas seguidas em 52 a 69 s.
- **Não testado:** o `POSSÍVEL TRAVAMENTO` de um `verify` que trava depois de muita CPU, porque a média da CPU no período inteiro o esconde (o último arquivo gravado ainda aparece); e a sessão real levando o formulário ao stakeholder.

## v3.53.4 — 2026-11-02

**Branch:** `fix/v3.53.4` a partir de `develop` (com a v3.53.3 mesclada pelo PR #109) · **Processo:** addendum v3.53.4 (plano externo)
Pedido do stakeholder: tirar do limite da conta Claude o trabalho que mais pesa, aproveitando os controles, as guardas e os scripts que o time já tem. No sprint 5 do garden, o Arquiteto (Opus) custou US$ 66,77 de ~US$ 100 (planos 38,2 · retrabalho 28,6), contra US$ 3,13 do dev. O plano é o trabalho que mais pesa e o que mais fácil se separa: entra um recorte pequeno (a ficha), sai um arquivo, e o `plan.ps1` o confere sem saber quem o escreveu.
- **Opção do projeto:** `guards.json` → `"run": { "planner": "external", "tasks": [] }`, desligada por padrão (`"claude"`, também no modelo do `guards.json`). `tasks` vazio = todas as Tasks com ficha; com IDs = só elas, para o piloto (`Get-RunPlanner`, `Test-ExternalTask` no `lib.ps1`).
- **Pacote por História** (`run.ps1 next`, funções em `scripts/checks/external-plan.ps1`): no preparo, a Task com ficha não vai ao Arquiteto Opus. A ficha se confere antes, como antes do Opus (Task grande se divide, caminho que não existe se corrige). O `next` monta `sprints/<n>/pack/out/<H-ID>/` e o `<H-ID>.zip` (nomes com `/`):
  - `INSTRUCTIONS.md`, do modelo novo `roles/architect/templates/external-plan.md`: o papel, o nome exato de cada retorno, a ordem pelas dependências e o que o `plan.ps1` recusa;
  - as fichas, com o resumo do plano das dependências de fora do pacote;
  - o modelo do plano, o contexto do Arquiteto, a §3 do plano mais recente do sprint como ambiente medido (quem está de fora não roda comando: o que não foi medido vira premissa, nunca saída inventada), os `.scn` e a História;
  - os arquivos que a ficha aponta (`files/`, `files/plugin/`).
- **Espera sem custo:** a Task que já estava em construção segue. Sem ela, o `next` sai com exit 3 `PRÓXIMA AÇÃO: external plan`, dizendo onde pegar (`out/`) e onde devolver (`in/`), e grava `.team-project/.external-plan`, que libera a G20 (`hooks/stop.ps1`). O próximo `next` apaga a marca.
- **Retorno conferido:** o `next` lê `pack/in/` (zip ou `<T-ID>-plan.md` solto, também `T-ID-plan (1).md` do navegador):
  - cada plano passa pelo `plan.ps1` no lugar dele (`plan/`, com o nome que a Planning pôs na coluna Plano);
  - aprovado: o link vai à coluna Plano do quadro e a Task segue à construção;
  - reprovado: sai de `plan/`, vai a `pack/review/` com a tabela, e o pacote de correção (`<H-ID>-fix1.zip`) leva só as Tasks recusadas;
  - qualquer outro arquivo é ignorado, e nada entra no projeto além do plano;
  - o arquivo lido vai a `pack/done/`, e o run-log registra o pacote, a recusa e o aceite.
- **🔺 GAP da Task do plano externo:** o `run.ps1 done -Result gap` monta `<T-ID>-gap.zip` (plano atual, relatório do dev, diagnóstico do alvo) em vez de chamar o Arquiteto. A Task não se constrói nem se retoma até a decisão voltar no plano e passar pelo `plan.ps1`. O executor devolve `<T-ID> 🔺 GAP → external plan <pacote>` (`agents/task-runner.md`).
- **Trilha fix, sem mudar a estrutura** (pedido do stakeholder; refazer o fix como o sprint, com o plano dentro do run, foi descartado: no modo `claude` ele dobraria o uso do Opus por Correção e levaria as promoções de C5–C8 para o meio do run):
  - `scripts/checks/fix-pack.ps1`: no passo 4 do `/sm fix plan`, monta `fixes/B-<nnn>/pack/out/B-<nnn>.zip`. Leva o roteiro novo `roles/architect/templates/external-fix-plan.md`, as fichas, os arquivos que a reprodução aponta, o `pending.md`, o modelo `fix-plan.md` e os comandos do `developer/context.md`;
  - o retorno (`B-<nnn>-plan.md`) passa pelo `fix.ps1 -PlanOnly`, um modo novo do C4 que confere o mini-plano pelas regras do `fix-plan.md`: data, seção por F-ID ou `**Devolvida:**`, 60 linhas, C5–C8, promoção com o critério, arquivos existentes, teste de regressão, mutação, 2 a 5 passos, Verificação do bloco e teto;
  - o `/sm fix plan` de novo retoma no passo 4. O 🔺 GAP no `fix run` vai em `F-<nnn>-gap.zip` e volta como `F-<nnn>-plan.md`: só a seção da F-ID muda, e as outras Correções seguem;
  - `run.tasks` aceita `B-<nnn>` e `F-<nnn>`. Atualizados: `fix-run.md` §Plan passo 4 e §Run passo 2, `commands/sm.md`, `fix-plan.md` (cabeçalho e regra 11), `agents/task-runner.md`, `how-to.md`, a matriz de donos (`fixes/B-<nnn>/pack/`) e o modelo do `guards.json`.
- **Documentos:**
  - `how-to.md` §Plano externo (ligar, o ciclo, o GAP, a trilha fix; o Claude na web na mesma conta usa o mesmo limite);
  - `sprint-run.md` §Disparo e espera, item 6;
  - `artifact-ownership.md` e `hooks/ownership.json`, com a pasta `pack/` (dono SM, gerada pelo script);
  - `hooks/COVERAGE.md`, com a G20 liberando a espera;
  - `note.md` item 14, para medir o piloto.
- **Testes:** guardas 270/0 (+1, G20 com `.external-plan`). C3 ok (R17 12.488 de 15.360 B). Conferências 268 casos (+22, seção 17):
  - **sprint:** o pacote e o conteúdo do zip; a espera com a marca; o retorno reprovado com arquivo estranho; a correção; o retorno aprovado no nome da Planning, com o link no quadro; o run-log; o GAP em pacote com a Task esperando; a decisão aceita; o piloto por lista; `planner: claude`.
  - **fix:** a recusa sem a chave; o pacote só com as F-IDs em bloco; a espera; o plano do bloco reprovado, com o código de fora ignorado; o aprovado; o GAP em pacote; a espera da F-ID; a decisão que troca só a seção dela; o `-PlanOnly` com promoção válida e com ✘ sem critério.
- **Não testado:** o pacote num assistente real (app do Codex ou chat na web) e o retorno dele. Os testes montam o retorno à mão.

---

## v3.53.3 — 2026-11-02

**Branch:** `fix/v3.53.3` a partir de `fix/v3.53.2` (mesclada em `develop` pelo PR #107) · **Processo:** addendum v3.53.3 (construção e prova sem retrabalho; o título do bloco v3.53 passa a declarar Dev e QA)
Avaliação do meio do sprint 5 do garden, em 02/11/2026, com 4 de 16 Tasks fechadas. Até ali o sprint custou ~US$ 100: US$ 79,81 nos subagentes e US$ 20,34 na sessão. O Arquiteto ficou com 84 % do gasto dos subagentes (US$ 38,2 em planos e US$ 28,6 em retrabalho). O stakeholder via um conflito contínuo entre construção e QA. A QA custou só US$ 5,14; o custo veio de três ciclos de retrabalho em volta da prova. Os itens 1 a 5 foram aceitos:

- **1. O aceite no Android abre o app do zero:** as capturas de falha do sprint mostravam a **tela inicial do Android** (SC-146) e a **página Alertas** deixada pelo cenário anterior (SC-127). O `launch` usava o `monkey`, que só traz o app à frente na tela em que ele ficou; sem o app na frente, ele apertava HOME e saía sem erro. Todo passo dava "tag não encontrada", e o time leu isso como "APK sem os ids". Foram 3 GAPs ao Opus e 8 rodadas da QA na T-041, a T-059 parou no mesmo ponto e o SC-146 saiu da prova.
  - `launch`, `open` e `restart` agora fecham o app (`am force-stop`) e o abrem do zero. Os dados ficam, porque quem apaga é o `reset`.
  - O passo espera até 15 s o app ficar na frente, em 3 tentativas, sem apertar HOME. Se não ficar, o cenário para com **AMBIENTE** (exit 4). Uma janela de erro do próprio app ao abrir é falha do app.
  - "Tag não encontrada" e "tag ausente" trazem `[tela · ids · textos]` visíveis (`targets/android.ps1`, cabeçalho do `accept.ps1`).
- **2. GAP da prova no alvo vai ao operator antes do Arquiteto:**
  - O `run.ps1 done -Result gap` com GAP de aceite, alvo ou tag imprime o **operator** (Haiku). Ele abre o `result.md` e as capturas `*-falha.png` e grava `operator/<n>/<T-ID>-alvo/diagnostico.md` com `Veredito: AMBIENTE | APP | PLANO`.
  - O `done -Result gap` de novo segue o veredito: AMBIENTE vai à rota de queda de ambiente (reparo e dev novo); APP vai a um dev novo, com o diagnóstico no cartão; PLANO vai ao Arquiteto, com o diagnóstico no prompt.
  - GAP de desenho segue direto ao Arquiteto (`run.ps1`, `agents/operator.md` item 9, `agents/task-runner.md`).
- **3. Preparo de uma História por vez:** antes, o `next` só construía depois de preparar todas as Histórias, e as 15 Tasks estavam em 🟦 antes da primeira construção normal. A QA escreveu os `.scn` de quatro Histórias antes de existir a Task que cria os nomes de teste. O contrato dela cresceu 3× (~US$ 19 de Opus), e os planos já escritos ficaram velhos.
  - Agora a História preparada que tem Task a construir é construída antes de preparar a seguinte. A construção só pega Task de História já preparada.
  - A História com Task que depende de Task aberta de **outra** História vem depois dela. A ficha continua dando a sequência, e o plano de quem depende lê o resumo do plano da dependência e o código já construído (`run.ps1 next`, `sprint-run.md` passo 1).
- **4. Dev que espera um comando não ganha um segundo dev ao lado:** um comando que passa de ~180 s vai para segundo plano, e o dev encerra o turno esperando por ele. Para o executor, isso parecia a volta do dev, e ele rodava `done`/`start`. Na T-058 houve 3 devs; na T-059, o `accept` de uma instância anterior prendeu o emulador e o run pausou.
  - O dev volta com `ESPERANDO <comando>` na primeira linha, e o executor só encerra o turno.
  - `Get-TaskBusy` (lib) vê o `verify.lock` e a trava do alvo `accept <T-ID>` com processo vivo. Enquanto um deles existir, o `done` sai com exit 3 `ESPERANDO`, o `start` recusa com exit 2 e o `next` manda esperar (`agents/developer.md` regra 6, `agents/task-runner.md`, `sprint-run.md`).
- **5. Medir no sprint 6:** `note.md` item 13. Fica com os números de referência do sprint 5 (formulários de nomes de teste, ampliações do contrato, cenários tirados da prova, GAPs ao Arquiteto e devs duplicados), a fonte de cada um e o alvo. Nenhum agente novo.
- **Testes:** conferências 246 casos (+16), guardas 269/0, C3 ok.
- **Não testado:** o `launch` novo num emulador real (testado com `adb` falso, porque nenhum aparelho estava conectado) e o operator abrindo as capturas num run real.

---

## v3.53.2 — 2026-11-01

**Branch:** `fix/v3.53.2` a partir de `develop` · **Processo:** addendum v3.53.2 (R22: toda pergunta ao stakeholder em formulário; plano do Arquiteto sem corte por tamanho)
Três pedidos do stakeholder:
- Acompanhar o sprint pelo console ou pelo celular (Remote Control) sem gastar token. Até aqui, olhar o andamento passava pelo modelo (`/sm board`, `/po status`).
- Toda pergunta do time chega como formulário simples.
- Baixar o custo do Arquiteto, a partir do relatório prévio do sprint 5 do garden.

- **Plano do Arquiteto mais barato (relatório prévio do sprint 5 do garden):** até o início da construção, o Arquiteto já tinha gastado US$ 34,7 de US$ 41,3 do sprint (84%). Foram medidas as conversas de cada plano. As quatro respostas do stakeholder viraram estas mudanças:
  - **Sem corte por tamanho:** o teto de 20 KB virou alvo. Quatro planos saíram acima dele e foram cortados em dezenas de edições, cada uma relendo até 290 mil tokens. Isso custou ~US$ 9 do sprint e metade do plano da T-042 (US$ 4,39 de 8,70). O `plan.ps1` (regra 22) agora só informa o tamanho. Acima de 30 KB ele avisa **Task grande**, a dividir na quebra, e nunca pede corte. A correção que ele pedir sai numa reescrita só.
  - **Task grande se divide antes do Opus:** a ficha ganha `**Arquivos previstos:**`, com até 6 por Task (`breakdown.md` regra 7, `workflow-sprint.md` passo 4). Acima disso, o `run.ps1 next` não dispara o plano: ele pede a divisão a um Arquiteto curto, com IDs livres do quadro, e a sessão troca a linha do Sprint Backlog. O `plan.ps1` mostra o número previsto ao lado do número que está no plano.
  - **Ficha conferida antes:** o `run.ps1 next` confere os caminhos da ficha antes de chamar o Arquiteto do plano e pede a correção numa instância curta. Em **Fontes:**, um nome de classe entre crases deixou de contar como caminho (`Get-Ficha`). Rodada sobre o garden, a conferência já acha a ficha da T-062 com um arquivo citado sem a pasta.
  - **Ler o trecho, não o arquivo:** o resumo do plano da dependência (cabeçalho, arquivos e passos; ~1,5 KB contra ~20 KB, `Get-PlanSummary`) vai no fim do recorte da ficha. O prompt e a regra 28 mandam ler só o trecho apontado. Na T-042, três planos inteiros (~60 mil caracteres) eram relidos em todas as 69 chamadas.
  - **Estimativa:** o Arquiteto deve gastar 35–40% menos num sprint como o 5. A medição fica para o próximo sprint, junto com os GAPs de plano.

- **O que travou o run do sprint 5 do garden:** em ~8 h, 1 de 16 Tasks fechou, e era só a habilitadora. Das 19 decisões pedidas ao stakeholder, 11 vieram dos nomes de teste (D-S4-02 combinado e não feito). A T-071 entrou fora da Planning, subiu de 1,0 para 2,0 dias e foi planejada duas vezes. Mudanças:
  - **Modo de prova do cenário:** `SC-nnn (teste)` na coluna Cenários é provado pelos testes do plano (serviço, render, processo, gate). Ele não pede `.scn` ao `run.ps1 next`, nem `accept` ao `close.ps1` (R30 ok, R7-aceite n-a), e o `plan.ps1` (regra 23) não o procura no `.scn`. O cartão de passagem lista esses cenários à parte. O QA aponta o caso e a sessão marca, sem formulário (`Get-ScenarioIds`).
  - **Cenário que aguarda uma Task:** a linha `# aguarda <T-ID>: SC-…` no `.scn` faz o `next` adiar o cenário até a Task que cria os nomes de teste fechar, e segura só a Task que cita esse cenário (`Get-DeferredScenarios`). O `plan.ps1` conta esse cenário como declarado. Antes, o `next` exigia o `.scn` antes da Task que cria os nomes, e a sessão teve de pular a ordem à mão.
  - **Nomes de teste na Planning:** no `prepare` (passo 4), o QA marca o modo de prova e confere no código os nomes de teste dos cenários de tela. Na quebra da Planning, os nomes que faltam viram Task estimada, da qual dependem as Tasks que os usam (`workflow-sprint.md`, `sprint-backlog.md`, README do QA, `sprint-run.md`).
  - **`verify.ps1 -WaitBusySeconds <n>`:** com "OCUPADO" (uma rodada da Task ainda viva, de um dev que caiu), a mesma chamada espera a rodada acabar e segue. Antes, o executor pausava o run e o stakeholder tinha de retomar à mão (duas vezes no sprint 5). Atualizados `agents/developer.md` e o README do dev.
  - **`targets.android.repair`:** comando de reparo declarado pelo projeto, para emulador em container. O `target.ps1 -Repair` o roda, espera o aparelho e confere de novo. Antes, o reparo só conhecia o AVD local, e recriar o container pediu autorização (`how-to.md`).
  - **Não testado:** o `repair` com um container Docker real.

- **Toda pergunta em formulário (R22):** dado, confirmação e próximo passo agora também saem como formulário, na mesma resposta, e não só a decisão. Na pergunta aberta, as respostas prováveis viram opções e o campo "Outro" serve para digitar. "Pedir mais contexto" traz a explicação curta junto com o mesmo formulário. A linguagem é simples (termo técnico só quando é indispensável). A forma entra no contexto de toda sessão pelo `hooks/session-start.ps1`, mesmo com a G13 desligada. Assim a pergunta nasce certa, sem a volta a mais que uma guarda no fim do turno custaria. Mudaram `working-rules.md` R22, `templates/stakeholder-question.md` (exemplo de pergunta aberta) e `how-to.md`.

- **`/team-status [<n>]`:** mostra o placar do sprint por marcador, a estimativa restante (Série), o estado do run, o limite de conta e os agentes em voo, com o tempo desde a última ação. Também traz as Tasks por coluna (as em andamento primeiro), a última transição do Registro e as decisões pendentes do stakeholder (README §7, até 3).
- **`/team-usage [<n>]`:** mostra tokens, US$ e tempo das rodadas medidas pela G16 no sprint, com o total, por Task (com o mesmo rateio do `kanban.ps1`) e por papel e modelo, com a fatia do custo. A rodada sem preço aparece como "sem preço", nunca como US$ 0. Só agentes: a sessão principal continua medida no close e na retrospectiva.
- **Sem token:** o hook `prompt-submit.ps1` reconhece os dois comandos (também na forma `/team:`), roda o `scripts/checks/team-view.ps1` e devolve o texto com `decision: block`. O prompt não chega ao modelo nem entra no contexto. Medido com `claude -p "/team-status"`: `num_turns` 0, tokens 0, `total_cost_usd` 0, em cerca de 2,5 s. O texto sai em linhas curtas, sem tabela, para caber na tela do celular. Se o hook falhar (falha aberta), o `commands/team-status.md` (ou `team-usage.md`) roda o mesmo script pelo modelo e diz que passou por ele.
- **`how-to.md`:** os dois comandos ganham a seção própria "Acompanhar o sprint sem gastar token", com um exemplo de cada tela e como ler cada linha. Eles também entram na tabela "o que você quer fazer" e em "Responder pelo celular". Entra também a seção "Quando a extensão do VS Code usa uma conta e o terminal usa outra" (`CLAUDE_CONFIG_DIR`).
- **Ainda não medido:** a resposta pelo app do celular (Remote Control) e o comando digitado no meio de um `sprint run`.
- **Testes:** conferências 230 casos (+16), guardas 269 casos (+5), 0 falhas.

## v3.53.1 — 2026-11-01

**Branch:** `fix/v3.53.1` a partir de `develop` · **Processo:** addendum v3.53.1 (`process-changelog.md`, `plugin-report.md` do sprint 4 do garden, itens 1, 3, 7, 8, 14, 15, 16 e 17)
Avaliação do relatório de fim do sprint 4 do garden (3.52.2 → 3.53.0 em 30/10). Os itens 4, 9 e o grosso do 8 repetiam ocorrências da janela 3.52.2 já tratadas na 3.52.3; o item 10 (Task fechada sem o QA) é o desenho da v3.51 A3. Esta entrega trata os defeitos que seguiam abertos e a medição que o piloto da ficha (v3.53.0) precisa. Seis instâncias de dev com 61 a 159 chamadas somaram 34 % do US$ dos subagentes.

- **Agente vivo de outra sessão (item 3):** o registro do `Agent` leva o processo do Claude Code que o hospeda (`host_pid`, `host_start`). O `SessionStart` só manda ao `.interrupted` o agente de processo encerrado; o vivo fica, e a sessão é avisada ("AGENTE VIVO EM OUTRA SESSÃO … não redispare"). O `run.ps1 next` responde "esperar" (exit 3) para a Task com executor ou dev vivo, o `run.ps1 start` recusa outro dev para ela (exit 2) e a G20 libera o fim de turno. Antes, uma segunda sessão aberta no mesmo projeto punha dois devs no mesmo emulador.
- **Teto de contexto do dev (item 15, G23 nova):** com o run ativo, o dev cuja última chamada passou de `guards.json → devContextCap` (padrão 100 mil; 0 desliga) não roda mais comando nem edita código. Ele grava `### Parei no passo` no relatório e volta com `TETO`; `run.ps1 done -Result teto` registra no `run-log.md` e abre instância nova pelo cartão, sem Arquiteto e sem contar para o escalonamento. A leitura do contexto vem só do fim do transcript (256 KB). `agents/developer.md` regra 11 e `agents/task-runner.md`.
- **Aceite honesto (item 1, parte):** no `accept.ps1`, cenário sem nenhum `assert-*` é malformado (exit 2), em vez de passar só por instalar e abrir o app (eram "18 de 18" numa WebView opaca). Isso também vale no README do QA e no prompt dos `.scn`. O modo de prova por CDP e o emulador em container ficam no `note.md`.
- **Git de leitura no run (item 7, parte):** a G14 libera `git cat-file`, `ls-tree`, `rev-list`, `show-ref`, `merge-base`, `describe`, `name-rev`, `worktree list`, `remote -v`, `tag -l`, `config --get/--list` e `stash show`.
- **Medição:** `works` do dev e do executor só com a Task do disparo (item 17: a Task citada como referência recebia metade do custo). No `kanban.ps1`, o empate de minuto no Registro passa a valer pela ordem do arquivo (item 16: 17,1 mi de construção tinham caído em Plano). Cada rodada do `usage.jsonl` grava a versão do plugin (`plugin`), que vai à Nota do `consumption.md` (item 14). O agente parado no limite de uso é medido pelo `run.ps1 next` também quando a mesma sessão segue depois do reset (item 8).
- **Troca de sessão com o run em andamento (item 2, orientação):** `rituals/team-remote.md` §1a e `sprint-run.md` §Retomada após queda. A ordem é pausa no ponto seguro, fechar a sessão da extensão e abrir a do terminal com `/sm sprint run`.
- **Testes:** conferências 214 casos (+8), guardas 264 casos (+11), 0 falhas.

## v3.53.0 — 2026-10-28

**Branch:** `fix/v3.53.0` a partir de `develop` · **Processo:** v3.53 (`process-changelog.md`, `note.md` itens 7 e 8)
O plano do Arquiteto foi o maior custo do sprint 4 do garden: a instância que planejava a H-K1 custou ≈ US$ 16,3 (63 % dos subagentes), porque cada chamada reenvia a conversa acumulada. Esta entrega é o piloto da primeira opção do item 8: a ficha por Task na Planning + um Arquiteto por Task, com o template enxuto do item 7 (um sem o outro rende pouco). Estimativa, não medição: ≈ −55 % no plano.

- **Ficha por Task (item 8):** modelo novo `roles/architect/templates/breakdown.md` — no `breakdown/S<n>.md`, as decisões comuns da História e uma ficha por Task (código a ler, fontes, nomes comuns), escritas na quebra da Planning. Passo 4 da Planning, roteiro do Arquiteto e `deliverables/team-project/README.md`.
- **Um Arquiteto por Task (`run.ps1 next`):** Task com ficha → recorte em `sprints/<n>/handoff/<T-ID>-ficha.md` e o prompt de um plano só, que abre a ficha, o template, o plano da dependência e o `architect/context.md`; primeiro a Task cujas dependências já têm plano. Sem ficha, a História segue numa instância. `sprint-run.md`, `commands/sm.md` e `agents/architect.md`.
- **Conferência da ficha (`plan.ps1`, regra 28):** plano com ficha precisa de `**Li além da ficha:**` e dos nomes comuns literais, e a ficha só pode apontar caminho que existe. Função `Get-Ficha` no `lib.ps1`.
- **Template enxuto (item 7):** "Regras do formato" só com o operativo, numeração mantida, ✓ nas que o `plan.ps1` confere e "não abra o script"; o texto antigo, íntegro, em `roles/architect/plan-rules-why.md`. Template de 33,6 → 22,7 KB.
- **Consumo (G16, `hooks/subagent-stop.ps1`):** ID dentro de caminho não entra em `works` — o plano da dependência citado no prompt rateava a rodada entre duas Tasks e falseava a medida do piloto.
- **Processo:** v3.53 no `process-changelog.md`; a v3.50 foi para o arquivo (três entradas vivas).
- **Testes:** conferências 206 casos (+6), guardas 253 casos (+1), 0 falhas.

## v3.52.3 — 2026-10-27

**Branch:** `fix/v3.52.3` a partir de `develop` · **Processo:** addendum v3.52.3 (`process-changelog.md`, `/review note`, itens 1 a 5, 9 e 10)
Avaliação do sprint 4 do garden (3.52.2), conferida nos transcripts e revista com as respostas do cliente. Em US$ (preço por modelo), os subagentes custaram ≈ US$ 25,9: o plano da H-K1 ≈ US$ 16,3 (63 %), os devs Haiku ≈ US$ 3,3. Esta entrega trata as correções diretas e a espera da verificação; o plano do Arquiteto (itens 7 e 8) e o contexto do dev Haiku (item 6) seguem no `note.md`.

- **Cartão sem aceite quando não há alvo (item 1, `run.ps1`):** a linha **Cenários:** só traz o `accept.ps1` com `guards.json → targets` — 4 de 5 Tasks pararam no mesmo 🔺 GAP "accept sem .scn". De quebra, o cartão não abre mais linha em branco (a vírgula prende antes do `+` no PowerShell).
- **Verificação que cabe nos 600 s (item 2, `verify.ps1`):** o orçamento do `-Mode full` estima cada comando pela história da chave (o maior tempo das últimas 5 rodadas em `verify/**/result.json`), não pela duração do comando anterior (lint de 20 s → suíte de 500 s → 630–709 s).
- **Espera pelo aviso (item 3):** prompt do dev no `run.ps1 start`, `agents/developer.md` e `roles/developer/README.md`: comando movido para segundo plano → encerre o turno, o aviso traz a saída, não sonde o log. G14 nega também `Wait-Process`, com essa rota.
- **Uma rodada por Task (item 4, `verify.ps1`):** `verify.lock` na pasta da Task; outra rodada viva → **exit 5** (OCUPADO); trava de processo morto sai sozinha.
- **Suíte perto do teto (item 5, `verify.ps1`):** comando acima de 80 % do teto por comando sai com `atenção:` e a ação (dividir `verify.suite`).
- **Consumo (item 9):** G16 grava `usd` por rodada (`scripts/checks/prices.ps1`, tabela 2026-10, Haiku 5.5 com a faixa acima de 100 mil); `consumption.ps1` põe a coluna **US$** nos Totais e na Nota; agente cortado pelo limite (sem SubagentStop) é medido pelo `run.ps1 next` a partir do transcript que o SessionStart guarda no `.interrupted`.
- **GAP no registro (item 10, `run.ps1`):** `done -Result gap|env` grava a rota no `run-log.md`; o prompt do Arquiteto pede estender a decisão aos planos das Tasks abertas. `agents/task-runner.md` e o modelo `run-log.md` dizem o que fica para o executor.
- **Testes:** guardas 252 casos (+3), conferências 200 casos (+10), 0 falhas.

## v3.52.2 — 2026-10-26

**Branch:** `fix/v3.52.2` a partir de `develop` · **Processo:** addendum v3.52.2 (`process-changelog.md`, `/review note`, itens 1 a 17)
Avaliação do sprint 3 do piloto (v3.52.0). A sessão do `run` medida por `message.id` (a análise somava por linha do transcript, ~1,8× a mais): orquestração 207 → 228 mi (+10 %), total ~412 → ~408 mi, respostas sem ferramenta 27 → 259. Causa: o `Agent` não tem mais `run_in_background` — todo subagente é assíncrono — e a G20 só aceitava espera de agente marcado em segundo plano. Spike de 2026-10-26 aprovou o executor de Task (subagente espera o filho encerrando o turno; três níveis; a sessão recebe um aviso só no fim).

- **Executor de Task (`agents/task-runner.md`, novo, sonnet):** a sessão dispara um executor por Task (`sprint run`) ou por F-ID (`fix run`), que conduz dev → GAP → Arquiteto → dev → fechamento pelos scripts e devolve uma linha. É a sessão curta por Task, sem `/clear` manual (R29). G7: dispara só dev, Arquiteto, operator e QA; G8/`ownership.json`: escreve só as linhas dele no `run-log.md`.
- **Agente assíncrono (G20, `run.ps1`, `dispatch.ps1`, roteiros, `commands/*`):** espera legítima é qualquer agente da sessão em voo (sem o filtro `bg`); "dispare e encerre o turno; o aviso traz a volta"; `run_in_background` sai dos disparos.
- **Retomada após queda:** `.active-agents` com `session` e `parent`, registro de todo `Agent` (sessão e papel), SubagentStop preserva quem tem filho vivo; SessionStart `startup`/`resume` move o registro para `.interrupted` e avisa; `run.ps1 next` diz de onde retomar. Mesmo comando inicia e retoma (`/sm sprint run`, `/sm fix run`).
- **Plano que prova (`plan.ps1`, template e roteiro do Arquiteto):** `- Contagem: `regex` em `glob` → n` recontada pelo script; `### Premissas` (medida ou "não exercitada · verifica"); "não validado" solto reprova; `Layout novo: sim` exige premissa medida e a linha `**Documentos vivos:**` — o SDD fica fora de **Arquivos tocados** (o Arquiteto consolida, decisão do stakeholder); medição em execução pelo `operator`.
- **Scripts:** `Get-Mutations` único (o bloco não acaba em linha em branco) e `Get-PlanScope` no `lib.ps1`; `"targets": {}` não é alvo; `run.ps1 start` com Task em 🟨; commit por `git commit -F` só com o escopo do plano; veredito `**Veredito (rodada N):**` (vale o último) e `**Decisão do PO:** aceito com dívida`; R24 ignora a linha de abertura; árvore do `verify` sem `docs/`; escalonamento do dev conta só falha de papel (`handoff/<ID>.json`); linha `SESSÃO:` no `next` (aviso acima de 150 mil).
- **Correção do portão = Task `Q-S<n>`** (seção do quadro "Correção do portão", R25 mantida) e **Review adiada** (`**Estado:** adiada para o sprint <n>`, R21 no `project.ps1`; ocorrência de plugin no `close`) — decisões do stakeholder.
- **`/team init` e `/team update` §7k** propõem `quality` e `verify.compile`; `guards.json` modelo com as chaves vazias e `_exemplos`. `/ux prototype` com abertura e fecho de sessão (R29).
- **Testes:** guardas 249 casos (+20), conferências 190 casos (+27), 0 falhas; C3 ok.

## v3.52.1 — 2026-10-24

**Branch:** `fix/v3.52.1` a partir de `develop` · **Processo:** sem mudança
Itens do relatório do garden (sprint 2, `plugin-report.md`) que a v3.51.4 não fechou: o 28 (novo no relatório), o 15 e o 24 (parciais). Os outros 25 itens do relatório já estavam atendidos na v3.51.4.

- **`verify.ps1` (item 28):** mutante que não compila no TypeScript não conta mais como "pego pelo teste". Entram nos sinais de "o teste não rodou de verdade" o código `TS####:` **sem** a palavra "error" na frente (ts-jest, Karma, Angular), `Test suite failed to run`, `Module build failed`, `Failed to compile`, `Transform failed`, `Build failed with N errors`, `Tests: 0 total` e o erro de `javac`. A mutação vira "inconclusivo" e o R7-mutação não fecha.
- **`mark.ps1` (item 15):** o Evento da Série e a linha do Registro de transições apontam a **última rodada medida da Task** (papel, agente, hora do fim), lida do `usage.jsonl`: `T-041 🟨 → 🟪 · QA ← developer dev98765 10:40`. O stakeholder não cruza mais o Registro com as Rodadas do `kanban.md`.
- **G16 (`subagent-stop.ps1`, item 24):** o relatório do `operator` chamado sem pasta de job citada também é gravado no **bloco de fix**: `operator/B-<nnn>/<F-ID>-<agente>/report.md` (antes só em sprint, por Task).
- **Testes:** guardas 229 casos (+1), conferências 163 casos (+2), 0 falhas.

## v3.52.0 — 2026-10-24

**Branch:** `feat/v3.52.0` a partir de `develop` · **Processo:** v3.52 (`process-changelog.md`, `/review note`, itens 1 a 9)
Orquestrador enxuto. No braço `sunscape-P-r1` (v3.51.3), 67 % do custo do `run` foi a sessão que orquestra relendo o próprio contexto: mediana de 376 mil tokens por chamada, ~200 mil herdados das etapas anteriores, que correram na mesma sessão. Mais 48 chamadas só de espera (US$ 3,68). A construção custou o mesmo que no N-forte.

- **R29 ampliada:** cada ritual começa em sessão nova e lê só o disco. Vale também na passagem do sprint para o fix e em cada Task do `run`. Os roteiros ganham uma lista curta de leitura na abertura e o fecho "`/clear` e o comando". O brainstorm grava o brief ao fechar (exceção da R15), e o `sdd` o retoma.
- **Ponto seguro (parada (f)):** o `run.ps1 done` que fecha a Task grava `.team-project/.safe-point` e a **G20** libera o fim de turno sem apagar o `.active-run`. O `next` e o `start` seguintes apagam o marcador.
- **Commit por Task:** o `run.ps1 done` versiona o código da Task fechada (`T-<nnn>: <título>`, sem `.team-project/`, R31). Sem git, o checkpoint é por cópia.
- **Espera sem custo:**
  - Todo agente vai em primeiro plano (`run.ps1`, `dispatch.ps1`), e a retomada no run é sempre instância nova com o cartão.
  - **G19** nega `SendMessage` com run ativo, inclusive ao Haiku.
  - **G22 (nova)** nega à sessão `Start-Sleep` e comando em segundo plano durante o run.
  - O toque de cache saiu.
- **G21 (nova, `hooks/prompt-submit.ps1`, `UserPromptSubmit`):** avisa sem bloquear quando um ritual abre numa sessão que já rodou outro. Lê o transcript interativo e o do `claude -p`.
- **Registro de decisões:** novo modelo `templates/run-log.md` (`sprints/<n>/run-log.md`, `fixes/B-<nnn>/run-log.md`), com o que não está no quadro nem no cartão.
- **Comandos (`commands/sm.md`, `dev.md`):** sessão nova por ritual, primeiro plano em todo modo, `SendMessage` só fora do run.
- **`hooks/COVERAGE.md`:** seção v3.52.
- **Testes:** guardas 228 casos, conferências 161, 0 falhas.
- **Pendente:** a regra de sessão nova no roteiro do `/ux prototype` (do UX). O driver do benchmark, no repositório do experimento, já roda cada passo em sessão nova para braços com plugin ≥ 3.52.

## v3.51.5 — 2026-10-23

**Branch:** `fix/v3.51.5` a partir de `develop` · **Processo:** addendum v3.51.5 do changelog do processo (decisão do stakeholder)
Decisão pendente da v3.51.4 (garden item 20): Task habilitadora sem História. O stakeholder manteve a R20.

- **Planning (`workflow-sprint.md` §5e, passo 4) e modelo do Sprint Backlog:** a Task habilitadora (scaffold, ambiente, base comum) entra sob a **primeira História que depende dela**; as Tasks das outras Histórias a citam em "Depende de". Não há seção `## Habilitadora`.
- **`close.ps1` (R20):** a mensagem de Task sob `## Habilitadora` diz como corrigir o quadro.
- **Testes:** conferências e guardas sem caso novo (a reprovação da R20 já era testada); C3 ok.

## v3.51.4 — 2026-10-23

**Branch:** `fix/v3.51.4` a partir de `develop` · **Processo:** addendum v3.51.4 do changelog do processo (`/review note`)
Relato do braço P+ no SunScape (`note.md`, itens 1–16; v3.51.3 — o 16, terceiro corte por limite de conta no mesmo run, reforça o 11) e do sprint 2 do garden (`plugin-report-garden.md`, itens 1–27; v3.51.2): 30 negações da G14 em ~3 h de run, o run cortado duas vezes pelo limite de uso da conta sem sinal legível, rodadas e transições registradas no lugar errado ou sumindo, e fechamentos que reprovavam por formato.

- **G14 (`hooks/pre-tool.ps1`):** texto entre aspas com `$( … )` não vira mais trecho recusado (cada subexpressão é conferida); `if`/`param`/atribuição/`[xml]` em cadeia; propriedade com os argumentos do comando de fora; leitura por `[array]`, `[Text.Encoding]`, `[xml]`, `[IO.Directory]`; escrita por .NET com destino resolvido (passa pela G5/G8/G9); `"$root\…"` resolvido; caminho do script do plugin em variável; função do próprio comando; `cmd /c "<comando>"` lido por dentro; **script que o papel gravou** (scratchpad ou `.team-project/`) roda quando o conteúdo passaria pela G14; `Get-CimInstance`; `Stop-Process -Id` só ao operator; `adb` e `Start-Sleep` negados com a rota do `target.ps1` e do exit 3.
- **G8:** `pasta/**` casa a própria pasta — `stories/` (PO) e `delivery/` (dev) não caem mais em "dono ambíguo".
- **Limite de uso da conta:** a G16 e o `Stop` gravam `.team-project/.usage-limit`; a G20 não barra o turno cortado; o `run.ps1 next` diz que o run parou por limite e apaga o sinal; roteiro §Retomada após limite de uso. A G16 tira da duração as lacunas acima de 20 min (`paused_s`) e ignora a resposta `<synthetic>`.
- **Ponto seguro e estimativa:** o `run.ps1 next` imprime o consumo medido do sprint e a estimativa das Tasks abertas; parada **(e)** "pausa pedida pelo stakeholder" no ponto seguro (logo depois de uma Task fechada).
- **Sinal de vida:** seção **"## Agora"** no `kanban.md` — papel, item, última ação e há quanto tempo de cada agente, regravada pelos hooks a cada disparo e ação. A G20 só conta agente em segundo plano; o registro não depende mais do `.active-run`.
- **Quadro e Kanban:** parser do Sprint Backlog só lê tabelas sob "## História" (sem Tasks-fantasma nem IDs repetidos; "## Habilitadora" vira grupo próprio, R20 segue valendo); "Sprint corrente" aceita `sprint **2**`; `run.ps1 next` marca 🟦 no preparo e não pede `.scn` sem `targets`; `run.ps1 done` confere antes, marca 🟪 e só então fecha (R24 ok), e devolve a 🟨 num GAP; quadro, Registro e Série sob a trava do `kanban.md` (a G16 apagava uma linha da Série); Evento da Série com "por quem"; tipo do agente com `team:`.
- **Rodadas:** `consumption.md` do sprint criado pelo `kanban.ps1 -Init` (G16/`run.ps1 next`) quando a Planning não o criou; rodada de plano por História rateada entre as Tasks citadas; fase pelo marcador no início da rodada; o `operator` filho no destino do pai; coluna Pausa; "Espera de comando" por Task (`verify/<n>/<T-ID>/time.jsonl`).
- **Fechamento (`close.ps1`):** R7 do dev aceita o comando em qualquer linha do bloco; R28 não cobra de uma Task a medição de outra Task/História reaproveitada; relatório do `operator` sem pasta citada vai a `operator/<n>/<T-ID>-<agente>/`.
- **Plano (`plan.ps1`):** §3 em tabela e §9 com "Pré-requisito ausente" cobradas no plano (antes só no fechamento); trecho de mutação duplicado no arquivo existente reprova; cenários sem `.scn` e sem alvo = n-a.
- **`verify.ps1`:** `-Mode full` em fatias (exit 3, o mesmo comando continua); `verify.daemon: true` liga o daemon do Gradle só durante a chamada e o encerra no fim (opcional); `-Mode mutation -Precheck` (trecho único e, com `verify.compile`, mutante que compila).
- **Roteiros:** `sprint-run.md`, dev, Arquiteto, UX (a linha do protótipo no pacote é do SM), modelos `kanban.md` e `sprint-backlog.md`, `standards/stacks/kotlin-android/quality.md`, `hooks/COVERAGE.md`.
- **Testes:** guardas 217 casos (+28), conferências 159 casos (+19), 0 falhas.

## v3.51.3 — 2026-10-22

**Branch:** `fix/v3.51.3` a partir de `develop` · **Processo:** addendum v3.51.3 do changelog do processo (`/review note`)
O kanban do bloco de fix só mudava o estado da F-ID depois que a rodada terminava; durante a rodada do dev a F-ID seguia em ⬜.

- **`kanban.ps1 -Block B-<nnn> -Fid F-<n> -To plan|build|qa`:** marca a F-ID na entrada da fase (`fixes/B-<nnn>/.marks`) e regrava o `kanban.md` na hora; as rodadas (G16) só confirmam o estado e somam custo.
- **Roteiro (`fix-run.md`) e modelo (`templates/kanban.md`):** a sessão marca a fase antes de acionar dev, Arquiteto ou QA numa F-ID.
- **Testes:** guardas 189 casos, conferências 140 casos, 0 falhas. Sem caso novo para o `-Fid`/`-To` (verificado à mão).

## v3.51.2 — 2026-10-22

**Branch:** `fix/v3.51.2` a partir de `develop` · **Processo:** entrada v3.51.2 do changelog do processo (`/review note`, itens 1–10)
Relato de uso da trilha `fix` na v3.51.1: oito comandos barrados por guardas do próprio plugin e uma conferência que reprovou por formato. Mais dois pedidos de acompanhamento (Kanban só em Markdown, com o gasto por rodada; Kanban do bloco de fix).

- **G14 (`hooks/pre-tool.ps1`):** a conferência do plugin (`verify.ps1` e as demais de `scripts/checks/`) passa também dentro de comando composto e com `-ExecutionPolicy Bypass`, mas **só dentro da pasta do plugin** (antes passava qualquer caminho terminado em `scripts/checks/*.ps1`, inclusive do projeto). `$env:TEMP` no destino se resolve (criar pasta no scratchpad). A negação de `cmd /c` diz para rodar o comando direto. Executar arquivo do scratchpad continua negado: contornaria a G8 e a G9.
- **Kanban em Markdown (`scripts/checks/kanban.ps1`, novo; sai o `kanban-html.ps1` e o `kanban.html`):** o `kanban.md` do sprint ganha a seção `## Rodadas`, regravada ao fim de cada rodada de agente (hook G16): por tarefa e fase (Plano · Construção · Verificação · Outros, em tokens e tempo, com o consolidado), por papel e modelo, e rodada a rodada. O bloco de fix ganha `fixes/B-<nnn>/kanban.md`, com as colunas do sprint, o Registro de transições e as mesmas Rodadas. Script: não custa token.
- **`consumption.md` do bloco:** nasce com `kanban.ps1 -Block B-<nnn> -Init` no fix plan e, como rede, na primeira rodada do bloco (G16).
- **`verify.ps1 -Mode mutation`:** lê os blocos **Mutações:** de todas as F-IDs do mini-plano e usa `- produção:`/`- teste:` como escopo. O `fix-plan.md` ganha o campo.
- **Roteiros:** dev com o comando completo do `verify.ps1`; o Arquiteto não executa nada no run (valida lendo, ou "não validado — o dev confirma"); promoção sem escrita na ficha fora do PO; modelo do veredito com o formato que o C4 lê. Detalhe no changelog do processo.
- **Testes:** guardas 189 casos, conferências 140 casos, 0 falhas.

## v3.51.1 — 2026-10-21

**Branch:** `fix/v3.51.1` a partir de `develop` · **Processo:** sem mudança
Achado no preparo do P+ do benchmark (SunScape): o pedido não fixa o `applicationId` e o `guards.json` é do stakeholder — nenhum papel o preenche durante o run. Sem `targets.android.package`, o executor de cenários não abria o app e a Task não fechava (R7-aceite).

- **`accept.ps1` e `targets/android.ps1`:** sem `targets.android.package`/`apk`, o executor acha o APK mais recente do projeto (`**/build/outputs/apk/{release,debug}/`) e lê o `applicationId` dele (`aapt2 dump packagename`, ou `aapt dump badging`). Validado no emulador com o APK do SunScape, sem nada configurado além do AVD.
- **Primeira abertura depois de instalar:** `assert-exists` e o alcance de elemento esperam o tempo inteiro antes de rolar a tela (a primeira tentativa falhava com o app ainda abrindo).
- **Reparo do emulador:** espera 25 s depois do boot (launcher e serviços) e sobe o emulador na pasta do SDK, sem prender a pasta do projeto.
## v3.51.0 — 2026-10-21

**Branch:** `feat/v3.51.0` a partir de `develop` · **Processo:** v3.51 (`process-changelog.md`)
O plugin otimizado com o que o benchmark mostrou (P × N-forte × protótipo Coordenador–Operador; plano em `plano-plugin-p-plus.md`, aprovado pelo stakeholder em 21/10/2026). Mantém o processo e a documentação antes e depois da Sprint e aproxima a construção do N-forte: o dev constrói, verifica e corrige sozinho; o plano e os cenários ficam prontos antes; o QA é o portão do sprint, com prova no alvo real; a sessão orquestra por script; o contexto passa por um cartão curto.

- **Sprint (A1–A6):** preparo por História (QA escreve `.scn`, Arquiteto planeja a História numa instância); plano enxuto (regras 22–25 do template; `plan.ps1` confere tamanho, cenários, risco e render); Task fecha pela evidência do dev (`close.ps1`: R7-aceite, R12 "a consolidar"); portão do QA no fim (`/qa sprint`, `templates/sprint-validation.md`); consolidação R12 única (`docs-consolidation.md`); teste pelo risco com a cobertura medida como freio.
- **Scripts novos:** `run.ps1` (próxima ação, `start`, `done`, `handoff` com o cartão de passagem), `accept.ps1` + `targets/android.ps1`, `targets/web.ps1`, `targets/web-runner.js` (cenários no alvo real com captura; Edge/Chrome de reserva no web), `target.ps1` (pré-voo e reparo), `quality.ps1` (as regras Q do nível 1), `kanban-html.ps1` (Kanban visual, sem token), `tool-hygiene.json` (higiene e assinaturas de ambiente por ferramenta).
- **Scripts alterados:** `verify.ps1` (tempo limite próprio, árvore de processos encerrada — o daemon do Gradle não prende mais —, higiene por ferramenta, `verify.env`, exit 4 = ambiente); `lib.ps1` (executor de comando comum, trava do alvo, leitura do quadro, `kanban.md`); `mark.ps1` e `close.ps1` (`kanban.md`, Kanban regravado; R16 com `stacks/` e identificadores); `transcript-metrics.js activity` (custo por atividade).
- **Guardas:** G19 (sem retomar papel caro parado há mais de 5 min), G20 (hook `Stop`: sem fim de turno com Task elegível no run; `.active-agents`), G3 com o exemplo prático (H1); `SessionStart` retoma o run e avisa perfil com acento.
- **Fix (§3a):** cenário `FX-<nnn>` antes e depois, métricas só dos arquivos tocados, formulário H1.
- **Organização:** `kanban.md` no lugar do `burndown.md` (controle das Tasks embaixo) e `kanban.html`; `standards/stacks/<tecnologia>/` (.NET + `desktop.md`, Kotlin/Android, React, Angular) com Ficha pré-preenchida e identificadores; agentes leem só o que usam.
- **`note.md`:** itens 1 a 5 e os três pedidos de "Outros" aplicados. **`proposals-pending.md`:** propostas a, b, c e d aplicadas; arquivo apagado.
## v3.50.1 — 2026-10-16

**Branch:** `fix/v3.50.1` a partir de `develop` · **Processo:** sem mudança
Defeito achado no ensaio do braço P do benchmark (`mente-ativa-P-r3`): sob `claude -p` a ferramenta `AskUserQuestion` não é oferecida à sessão (testado com `--tools`, `--allowedTools`, `--permission-prompts host` e `stream-json`; o ambiente limpo também não a expõe), então a G18, que nega a ferramenta e devolve a resposta do dossiê, nunca disparava. O brainstorm tratou as recomendações como premissas e o `sdd` recusou-se a rodar.

- **`scripts/checks/bench-answer.ps1`:** a sessão informa pergunta, cabeçalho e rótulos (`-Options "A|B"`) e recebe `[bench] resposta do stakeholder: <rótulo>`, pela mesma lógica da G18 e com a mesma linha em `questions.log`. Sem bench ou sem dossiê, exit 2 (a pergunta é do stakeholder).
- **`hooks/common.ps1`:** a resolução do dossiê (`Get-BenchAnswers`, `Write-BenchLog`, `Format-BenchAnswers`) saiu do `pre-tool.ps1` para ser comum à G18 e ao script; o comportamento da G18 não muda.
- **G13 (`session-start.ps1`):** com `bench` ligado, a abertura manda usar o `bench-answer.ps1` quando o `AskUserQuestion` não existir, em vez de parar ou assumir premissa.
- **`/team init` com configuração semeada (`rituals/team-init.md` §1):** pasta `.team-project/` com **só** `guards.json`, `models.json` e/ou `usage.jsonl` não é contexto existente. O `init` segue e preserva esses arquivos (o driver do benchmark os semeia para ligar o `bench` antes da primeira pergunta; antes o `init` parava e o `sdd` recusava-se a rodar).
- Suítes: 168 guardas e 108 conferências.

---

## v3.50.0 — 2026-10-16

**Branch:** `feat/v3.50.0` empilhada sobre `feat/v3.49.0` (não mesclada) · **Processo:** [`v3.50`](roles/scrum-master/process/process-changelog.md)
Dois itens de `note.md` vindos do primeiro sprint do piloto: a regressão de UI que passou por todos os portões e as paradas do `run` fora do contrato. A entrega abre a v3.50 porque o bloco v3.49 do changelog do processo chegou à barreira R17.

- **Mudança de layout se prova em render real:** o plano de Task com interface traz a tabela **Render real** (medição de caixas em navegador headless, 3 tamanhos de fonte × telas), o navegador na §3 e uma mutação que quebra a medição. Prova só por estrutura (CSSOM, seletor) não basta, e Task com interface nunca vai para a trilha leve (`implementation-plan.md` regra 21, `fix-plan.md` regra 15). Sem headless no projeto, a falta vira GAP.
- **`standards/implementation-principles.md`:** nível Render, V22 (navegador ou driver e comando) e linha 23 do quadro; a Ficha do SDD passa a V1–V22. O relatório de entrega do dev traz a saída do render.
- **QA:** decide se a Task tem interface, executa ou reexecuta a medição e reprova, ou abre GAP, sem ela. Veredito, evidência e cenário ganham a tabela e a regra.
- **Paradas do `run` (`sprint-run.md`, R25(c)):** "sigo?", "parei num marco natural", pergunta sobre defeito do plugin e formulário com Task elegível não são paradas. O formulário de bloqueio só abre com a Task 🔴 e a fila esgotada, e a sessão que reabre com `.active-run` retoma a fila.
- **Propostas pendentes** em `roles/scrum-master/process/proposals-pending.md`: hook `Stop` (G20), `session-start` com retomada, orientação de energia no `how-to.md` e conferência `render` no `plan.ps1`.
- v3.47 do changelog do processo arquivada. Itens 1, 3 e 5 de `note.md` esperam o benchmark.

---

## v3.49.0 — 2026-10-16

**Branch:** `feat/v3.49.0` a partir de `develop` (v3.48.1 mesclada) · **Processo:** [`v3.49`](roles/scrum-master/process/process-changelog.md)
Os itens de `note.md` medidos nos transcripts do primeiro sprint do piloto, aplicados antes do benchmark. O sprint custou ~US$ 282 em preço de API: a sessão principal 40 %, o Arquiteto 38 %, as quebras de cache 34 %.

- **Retorno curto à sessão (R28):** no `sprint run` e no `fix run`, cada papel grava o artefato e devolve até 15 linhas (estado, arquivo, próximo passo, execução delegada); a sessão passa caminhos, não conteúdo. O **relatório de entrega do dev passa a ser arquivo**: `sprints/<n>/delivery/<T-ID>.md` e, no `fix`, `fixes/B-<nnn>/delivery.md`.
- **Arquiteto novo quando o cache venceu (R27, `sprint-run.md` §Retomada):** parado há mais de 5 min, o Arquiteto que vai responder um GAP ou corrigir o plano é uma instância nova, que lê o plano e o GAP. O cache de 1 h para subagentes foi simulado e descartado: sairia mais caro.
- **Toque de cache da sessão** (em avaliação): `CronCreate` a cada 30 min enquanto o `.active-run` existe, fora do modo benchmark.
- **Nada se perde numa interrupção:** o Arquiteto grava o plano seção a seção e a quebra em Tasks em `architect/breakdown/S<n>.md`; o QA grava a evidência frente a frente.
- **`fix run`:** uma instância do dev por F-ID.
- **`scripts/metrics/transcript-metrics.js`** (novo): `cost`, `breaks`, `growth`, `session`, `waits`, medidos nos transcripts, para o sprint real e para todos os braços do benchmark.
- Matriz de propriedade e `hooks/ownership.json` com os caminhos novos (5 casos novos da G8); `agents/*`, `commands/dev.md`, `team-update.md` 7j. Suítes: guardas **167**, conferências **105**.
- **Registro de consumo que fecha:** o `consumption.ps1` grava o modelo servido com a versão (`haiku 4.5`), os Totais têm uma linha por papel e modelo, com **Instâncias** e **Rodadas** em colunas separadas e `não medido` onde só há notificação, e o `operator` sem chamador ganha o chamador pelo horário. A **G16 roda o script** ao fim de cada rodada; a sessão só o roda antes de uma conferência.
- **Escritas mecânicas da sessão em script:** `mark.ps1` (marcador, Registro e Série numa chamada), `dispatch.ps1` (`.active-task` em JSON, marcador, parâmetros do `Agent`, `-Clear`) e `consumption.ps1 -Session`, que mede a sessão principal no `close` pelo transcript cujo caminho a G16 grava em cada linha.
- **`scripts/metrics`** descarta evento repetido do transcript (a "parada de 68 h" do piloto não existiu). As paradas do `run` foram reclassificadas em `note.md`: ~24,5 h fora do contrato, ~122 h de máquina suspensa, ~6,8 h de decisão do stakeholder.
- **`commands/sm.md`:** a `description:` passa a ir entre aspas. O `sprint: prepare` dentro do texto quebrava o YAML do cabeçalho, e o `/sm` carregava sem descrição nem `argument-hint`, desde a v3.47.0 ou antes. Agora `claude plugin validate . --strict` passa.

---

## v3.48.1 — 2026-10-14

**Branch:** `fix/v3.48.1` a partir de `develop` (v3.48.0 mesclada) · **Processo:** [`v3.48` — addendum v3.48.1](roles/scrum-master/process/process-changelog.md)
Preparação do ensaio do benchmark (modo projeto): os três projetos-padrão são Android/Gradle, e o `verify` só sabia entregar **caminho de arquivo** no `{tests}`.

- **`verify.testItem`** no `guards.json`: o molde de cada teste no `{tests}` — `{path}` (padrão, comportamento de antes) ou `{class}`, o nome qualificado da classe (`src/<conjunto>/java|kotlin/a/b/FooTest.kt` → `a.b.FooTest`). Gradle: `"focused": "./gradlew testDebugUnitTest {tests}"` + `"testItem": "--tests {class}"` → um `--tests` por classe. Vale para o `focused`, a linha de base e cada mutação. Sem isso, `--tests <caminho>` dava "No tests found" e toda prova de falha saía `inconclusivo`.
- Modelo do `guards.json` e `team-update.md` 7h com a chave. Suíte de conferências **91** (2 novos); guardas **161**.

---

## v3.48.0 — 2026-10-14

**Branch:** `feat/v3.48.0` a partir de `develop` (v3.47.1 mesclada) · **Processo:** [`v3.48`](roles/scrum-master/process/process-changelog.md)
Grupos A e B de `avaliacao-first-result.md` — o primeiro sprint completo do projeto-piloto (04 a 13/10/2026, plugin 3.46.0), com o `guards.log` reexecutado contra o hook da v3.47.1.

- **Sem falha aberta silenciosa:** `.active-task` ilegível faz a G9 negar com o formato certo — antes o hook caía e 9 edições do dev passaram sem G6/G8/G9.
- **Texto entre aspas não é destino:** `Select-String -Pattern 'ion-item > ion-label'` deixa de dar G8/G9; variável atribuída a literal no mesmo comando (`$d = "…"`, `Join-Path (Get-Location) "…"`) se resolve para G5/G8/G9/G14.
- **G14 sem os falsos negados medidos:** escrita com caminho entre aspas, conferência com `2>&1`, `Get-Process`, `npm --prefix`, `[Math]::…`/`[IO.File]::Read*`; `*>` confere o destino; `Start-Sleep` e `robocopy` negados com a rota do `operator`. G11 só no segmento canônico (`operator/sprint-1/` negado com o nome certo). G15 ignora o `AskUserQuestion`. `guards.log` com alvo numa linha.
- **Relatório do `operator` gravado pelo hook G16** a partir da resposta (o harness recusa relatório de subagente); C1 conta todo `report*.md` das pastas citadas.
- **C1:** R7/R12/R4/R30 leem a última rodada com veredito; R4 aceita "Decisão do stakeholder" datada (coluna nova no Sprint Backlog); `-Apply` grava o Registro no `sprint-backlog.md` do quadro antigo. **`plan.ps1`:** arquivo de outro papel ou de gate na lista reprova (linha `dono`).
- `agents/operator.md`, R28, modelos do consumo, do Sprint Backlog e do plano, `sprint-run.md`, `team-update.md` 7i, `COVERAGE.md`; v3.45 arquivada no changelog do processo. Suítes: guardas **161** (21 novos), conferências **89** (8 novos).

---

## v3.47.1 — 2026-10-12

**Branch:** `fix/v3.47.1` a partir de `develop` (v3.47.0 mesclada) · **Processo:** [`v3.47` — addendum v3.47.1](roles/scrum-master/process/process-changelog.md)
Itens 1 a 3 da avaliação de `relatorio-processo-sprint-1-parte-2.md` (projeto-piloto, 07 a 12/10/2026), antes do ensaio do benchmark.

- **Prova de falha só conta com o teste rodando** (`verify.ps1 -Mode mutation`): linha de base por teste (sem mutação, passa e executa teste); exit ≠ 0 com mutante que não compila, zero teste ou runner caído vira `inconclusivo` (padrões embutidos + `guards.json` → `verify.inconclusive`; `verify.caught` opcional). Trecho vazio não estoura mais (`plan.ps1` o reprova).
- **Mutação em fatias:** `-MaxMinutes` (padrão 8) para antes do vigia de 600 s com exit 3; o mesmo comando, na mesma árvore, continua de onde parou.
- **`-Tests` e `-Only` em lista por vírgula** (como chegam pelo `powershell -File`) e `verify.testRoot` (comando focado que roda numa subpasta).
- **G14:** `(Get-Content f).Count` e afins liberados (método sobre o resultado continua negado); `git branch` de listagem; `<ferramenta> --version`; a negação cita o trecho recusado do comando composto.
- Dev, QA, `sprint-run.md`, modelo do plano, `team-update.md` 7h, modelo do `guards.json`, `COVERAGE.md`. Suítes: conferências **81** (7 novos), guardas **140** (8 novos).
- **Não entrou:** o `report.md` do `operator` — o harness recusa relatório gravado por subagente; muda o contrato da R28 em entrega própria.

---

## v3.47.0 — 2026-10-10

**Branch:** `feat/v3.47.0` a partir de `develop` (v3.46.0 mesclada) · **Processo:** [`v3.47`](roles/scrum-master/process/process-changelog.md)
M1 a M4 de `proposta-benchmark-projeto.md`: o modelo de cada papel configurável e o plugin pronto para o experimento de benchmark em modo projeto, sem intervenção. Dois commits: **M1** (modelo por papel) e **M2–M4**.

- **M1 — `.team-project/models.json`** (opcional, do stakeholder): `{ "developer": "sonnet", "architect": "opus" }`. Chaves = os 7 agentes (ou o apelido do comando: `arc dev po qa sm ux`); valores `opus` · `sonnet` · `haiku` · `fable`. **Chave ligada vence** o `model:` do agente **e** as exceções do processo (trilha leve, 3ª instância do bloco); sem a chave, nada muda. **G17** nega o disparo com outro modelo (sessão e `operator` disparado por papel); `scripts/checks/models.ps1` resolve e valida; o `SessionStart` mostra os modelos em vigor. Modelo em `deliverables/team-project/models.json`.
- **M2 — perfil Arquiteto executor:** `models.json` → `"executor": "architect"` + o marcador `.team-project/.active-executor` (gravado pela sessão no passo 3 do `sprint run`, junto do `.active-task`) fazem o **Arquiteto implementar o próprio plano**, sem dev. A **G8** libera o código ao Arquiteto, a **G9** o limita aos arquivos de `**Arquivos tocados:**` e a **G6** proíbe teste ignorado; G5 e G7 valem como sempre. Não há 🔺 GAP a si mesmo: **plano errado se corrige** e a correção vira linha em `**Plano corrigido durante a execução:**` (indicador de precisão do plano). Modo `/arc execute <ID>` no cartão e no README do Arquiteto; o Arquiteto não planeja a próxima Task durante a construção. O marcador sem o perfil é ignorado.
- **M3 — modo benchmark (G18):** `guards.json` → `"bench": { "arm", "answers", "foreground" }`. O **`AskUserQuestion` é respondido pelo dossiê** (`[bench] resposta do stakeholder: <opção>`, por regra no `answers.json`; sem regra, a opção recomendada, nunca "Pedir mais contexto") e cada pergunta vai para `.team-project/benchmark/<arm>/questions.log`; `foreground` nega agente em segundo plano (o `claude -p` encerra antes da notificação). O **C2** aceita `n/a — navegação simulada (benchmark)` **só com `bench` ligado**; fora dele, R15 falha. O `SessionStart` avisa o modo ligado.
- **M4 — ritual "modo projeto":** `rituals/benchmark.md` §7 (projeto-padrão, braços P · N · N-forte, escopo de 1 sprint com cauda de `fix`, oráculo oculto, avaliação cega com rubrica de documentação e sonda de manutenibilidade, regra datada, laço de melhoria) e o modelo do `result.md` do modo projeto em `templates/benchmark.md`. O driver e o avaliador (M5) ficam no repositório do experimento.
- Matriz de propriedade (`models.json`; `.active-executor` junto de `.active-run`/`.active-spike`), manifesto, `how-to.md`, `COVERAGE.md` (G17, G18, perfil executor), `sprint-run.md` (§Modelo por papel, §Modo benchmark, passos 3, 4 e 8, pré-condição 1). v3.44 arquivada. Suítes: guardas **132 casos**, conferências **74**.
- **Não exercitado:** um `sprint run` real com `models.json`, com o perfil executor ou com `bench` ligado sob `claude -p`; o modelo **servido** pelo harness (conferido pelo `usage.jsonl`, G16); se o harness honra a negação do `AskUserQuestion` como resposta (o ensaio do P0 é o primeiro teste real).
---
## v3.46.0 — 2026-10-06

**Branch:** `feat/v3.46.0` empilhada sobre `feat/v3.45.1` · **Processo:** [`v3.46`](roles/scrum-master/process/process-changelog.md)
Terceiro e último pacote de `proposta-custo-run.md` (M2, M3, M5, M6, M7; decisões D2, D3, D5, D6, D7).

- **Plano em contrato**: regra 7 qualificada (o dev escolhe o corpo; o plano fecha comportamento, contrato, camada e standard); trecho literal até 15 linhas ou `**Validado em:**`; `**Mutações:**` por teste. **`scripts/checks/plan.ps1`** confere o plano antes do dev (lista, protegidos, blocos, trecho, mutações, trilha leve) — reprovado volta ao Arquiteto sem custo de dev.
- **Prova de falha por script**: `verify.ps1 -Mode mutation -Plan` troca o trecho declarado, roda o teste focado, espera exit ≠ 0 e restaura byte a byte; a árvore tem de voltar igual. C1 `R7-mutação` não fecha com mutação não pega. O QA amostra uma (`-Only`).
- **Trilha leve por Task** (R23): coluna `Trilha` no Sprint Backlog, critério mecânico, plano curto em Sonnet, QA nas frentes que a Task toca, mesma evidência.
- **Fechamento pela sessão**: `close.ps1 -Apply` marca ✅, grava Registro e Série, roda o `-Post` e imprime a entrada de status; o Agent `scrum-master` só quando o fechamento pede julgamento.
- **Arquiteto um passo à frente** (R1): planeja a Task independente seguinte durante a construção; lê o índice de `standards/` e só as seções da Task.
- v3.43 arquivada. Suítes: conferências 52 casos (11 novos), guardas 85.

---
## v3.45.1 — 2026-10-06

**Branch:** `feat/v3.45.1` empilhada sobre `feat/v3.45.0` · **Processo:** [`v3.45` — addendum v3.45.1](roles/scrum-master/process/process-changelog.md)
Segundo pacote de `proposta-custo-run.md` (M1): a verificação roda uma vez e quem confere não a repete.

- **`scripts/checks/verify.ps1`**: `focused` (teste do bloco) · `full` (build, lint, suíte, cobertura de `guards.json` → `verify`) · `check` (só compara). Log por comando e `result.json` em `.team-project/verify/<n>/<ID>/`, com código de saída real e a **impressão digital da árvore** (tree do git num índice temporário — arquivo novo não rastreado muda a impressão; o índice do projeto não é tocado).
- **QA** começa por `-Mode check`: árvore igual e verde → cita sem reexecutar; diferente → roda `full` uma vez. **Sessão** não reexecuta verificação de papel.
- **C1 `R7-verify`** (com `verify` configurado): não fecha com o `full` vermelho, ausente ou de uma árvore que mudou depois dele.
- R7 e R28 alinhadas; `team-update.md` 7h e `team-init.md` 4a preenchem `verify`; modelo do `guards.json`. Suítes: conferências 41 casos (8 novos), guardas 85 (1 novo).

---
## v3.45.0 — 2026-10-06

**Branch:** `feat/v3.45.0` a partir de `develop` (v3.44.2 mesclada) · **Processo:** [`v3.45`](roles/scrum-master/process/process-changelog.md)
Primeiro pacote de `proposta-custo-run.md` (relatório do primeiro `sprint run` do projeto-piloto: ~620 mil tokens por Task fechada, ~34 h corridas): medir certo antes de mudar o resto.

- **G16 — consumo medido** (`hooks/subagent-stop.ps1`, evento `SubagentStop`): cada rodada de subagente vira uma linha em `.team-project/usage.jsonl`, somada no transcript dele — tokens processados, contexto da 1ª chamada (carga fixa), pico e final, modelo servido, duração, Task, subagentes disparados. **Medido:** o número da notificação é o contexto da última chamada, não o processado (49 004 × 273 190; 53 245 × 322 194).
- **`scripts/checks/consumption.ps1`**: escreve as linhas medidas e os Totais do `consumption.md` aberto; a sessão não transcreve mais número. Coluna Tokens = processado; "Σ notificação" ao lado.
- **C1 R28 por Task**: jobs `operator/<n>/<T-ID>…/` e os citados no plano e na evidência × linhas `operator` daquela Task (antes: o sprint inteiro, e uma divergência reprovava todo fechamento seguinte).
- **Plano em blocos** acima de 8 arquivos (`### Bloco <k>` com Pronto objetivo), **uma instância de dev por bloco**, terceira instância do mesmo bloco em Sonnet.
- "Execução delegada" vira índice dos jobs nos relatórios e modelos; `team-update.md` 7g; `COVERAGE.md` (G16 e o que não cobre). Suítes: guardas 84 casos (3 novos), conferências 33 (5 novos).

---
## v3.44.2 — 2026-10-06

**Branch:** `feat/v3.44.2` a partir de `develop` (v3.44.1 mesclada) · **Processo:** [`v3.44` — addendum v3.44.2](roles/scrum-master/process/process-changelog.md)
Dois defeitos da heurística de escrita pelo `PowerShell`, achados no `guards.log` do primeiro `sprint run` de um projeto-piloto (04 a 06/10/2026).

- **Linha `erro` "IsPathRooted … Caracteres inválidos no caminho"** (7× no run: QA, `operator`, Arquiteto): um texto de string (`"List<T>"`, `"<td>"`) era lido como destino de redirecionamento e derrubava o hook — falha aberta, **sem G5/G8/G9 avaliadas no comando**. `Get-WriteTargets` descarta alvo com caractere inválido em caminho.
- **Falso positivo da G9** em `Env:MIG02_PROVA` (2×): drive do PowerShell que não é de arquivo (`Env:`, `Variable:`, `HKCU:`, `Cert:`…) era juntado à raiz do projeto. Sai da checagem de G5/G8/G9; na G14, drive da sessão (`Env:`, `Variable:`, `Function:`, `Alias:`) é liberado e outro drive (registro, certificados) é negado.
- `hooks/COVERAGE.md` (heurística do `PowerShell`, G14, `team:developer`/`team:operator` confirmados, custo do disparo em `Agent`, sonda desligada) · `proposta-guards-fase2.md` reduzida ao que fica pendente. Suíte de guardas: 81 casos (6 novos, todos reprovados pelo código anterior).

---

## v3.44.1 — 2026-10-06

**Branch:** `feat/v3.44.1` a partir de `develop` (v3.44.0 mesclada) · **Processo:** [`v3.44` — addendum v3.44.1](roles/scrum-master/process/process-changelog.md)
Burndown parado até o fim da Task (item do `note.md`): o Registro de transições sai do Sprint Backlog e passa a viver no `burndown.md`, ao lado da Série.

- **`templates/burndown.md`** ganha o **Registro de transições**; cada transição = uma linha no Registro + uma na Série, com o Evento citando a passagem (`T-041 🟦 → 🟨`). Saem os trechos anteriores ao `run` (granularidade só do `/sm board`, "fino fora do escopo", exemplo sem as passagens). **`templates/sprint-backlog.md`** fica só com o marcador vigente.
- **C1 (`close.ps1 -Post`) — R24** passa a exigir, além da linha → ✅, as passagens → 🟦/🟨/🟪 da Task no Registro e uma linha da Série por transição dela: Série com menos linhas é o burndown parado. O Registro é lido do `burndown.md`, e do `sprint-backlog.md` em sprint aberto antes desta versão (`Get-TransitionLog`, `lib.ps1`); o R20 do C1 e o R33/8 do C4 leem pelo mesmo caminho.
- R24, `workflow-sprint.md` §5f (reescrito com o `run`), `sprint-run.md` §Marcador, `artifact-ownership.md` §1, `workflow.md`, índice das regras, README do SM, `retrospective.md`, `project-context.md`, `deliverables/team-project/README.md`. Suíte de conferências: 28 casos (3 novos).

---

## v3.44.0 — 2026-10-06

**Branch:** `feat/v3.44.0` a partir de `develop` · **Processo:** [`v3.44`](roles/scrum-master/process/process-changelog.md)
`sprint run` e `fix run` sem trava: nenhuma guarda pergunta, e o pedido de permissão do harness deixa de parar um papel no meio da fila. Aplica `proposta-run-sem-travas.md`, com as decisões D1–D3 do stakeholder.

- **G8 nega código-fonte ao Arquiteto** fora de spike declarado em `.team-project/.active-spike`, com a rota na mensagem (scratchpad · `operator` no sprint · prova do teste com o dev); passa a valer também para escrita pelo shell. O Arquiteto decide a questão técnica e devolve a resposta; ao stakeholder sobem só mudança funcional, impacto significativo ou arquitetura fora do SDD (Arquiteto e PO).
- **G14 — run sem trava:** com `.team-project/.active-run` (gravado pela sessão no `sprint run` e no `fix run`), o operacional dos papéis já conferido pelas guardas sai liberado (`allow`) e o que está fora da lista é negado com a rota. Nova chave `runCommands` no `guards.json`.
- **G15:** todo pedido de permissão do harness vai ao `guards.log` (hook `Notification`, novo `hooks/notification.ps1`). A R27 ganha a segunda conferência: o transcript do subagente.
- **`/team init` e `/team update` (7f):** `runCommands` no `.team-project/guards.json` a partir do `developer/context.md`, só acrescentando. O plugin não escreve permissão nas configurações do Claude Code: a lista vive no `.team-project` e a G14 a aplica.
- G13 avisa marcador sobrando. Suíte de guardas: 75 casos (21 novos).
- **Addendum (segundo relato, mesmo dia):** todo agente do `sprint run` e do `fix run` em segundo plano, com a sessão aguardando a notificação (antes, só a Task pesada); os seis `commands/` deixam de fixar `run_in_background: false` no run; a G14 nega comando em segundo plano aos papéis (fora o `operator`); a R27 lê o transcript pelas três assinaturas do "interrupted" (permissão fechada, vigia de ~600 s, notificação coincidente).

---

## v3.43.0 — 2026-10-05

**Branch:** `feat/v3.43.0` a partir de `develop` · **Processo:** [`v3.43`](roles/scrum-master/process/process-changelog.md)
`sprint run` e `fix run` rodam a fila inteira sem parar fora do contrato — pré-requisito do benchmark de projeto sem intervenção. Aplica `proposta-run-interrupcoes.md` (P1–P5).

- **Paradas legítimas em lista fechada** (`sprint-run.md`): fim da fila, bloqueio de R22 sem Task elegível, pré-condição, interrupção do stakeholder. Fim de Task não é parada; "sigo?" e "parar na fronteira de História" são achado. Task 🔴 não para o `run`. O `fix run` segue as mesmas regras.
- **Gate protegido com rota:** o plano ganha `**Arquivos protegidos:**` e a §12 com o diff exato; a sessão principal aplica antes do dev (pedido de permissão do harness). A mensagem da G5 cita a rota.
- **Negação de guarda ao dev é 🔺 GAP**, nunca pergunta ao stakeholder; o plano lista o teste de cada arquivo de produção (regra 15). Timeout não é "limpo" (card do dev).
- **Interrupção pelo stakeholder:** sem reexecução, disco consistente, uma linha dizendo onde parou.
- **Marcador acompanha a Task:** no `run`, a sessão marca ⬜→🟦→🟨→🟪 (e →🔴) na hora — quadro, Registro de transições e burndown com data e hora; o `run` não aciona mais `board`.
- Suíte de guardas: 54 casos (3 novos, `ExpectErr`).

### Addendum (`/review note`, mesmo dia)
- **C1 e C4 leem o primeiro marcador** da linha `**Veredito:**` (`Get-VerdictMark` em `lib.ps1`): "✅ na 3ª rodada — antes ⚠️ e ❌" fecha; toda rodada do QA é um bloco `##` completo.
- **`**Desvio aceito:**`** na evidência e no veredito: arquivo fora do plano com decisão datada (Arquiteto ou stakeholder) deixa de reprovar o R4 no C1.
- **`operator`**: código de saída do próprio comando (`$LASTEXITCODE` → `EXIT=<n>` no log), prova que deve reprovar comparada ao esperado, `report` conferido em disco antes de responder; pasta do job com o número do sprint (`operator/1/`) — o C1 aponta `operator/sprint-<n>/`.
- Suíte de conferências: 25 casos (5 novos).

---

## v3.42.0 — 2026-10-04

**Branch:** `feat/v3.42.0` a partir de `develop` · **Processo:** [`v3.42`](roles/scrum-master/process/process-changelog.md) e o addendum da [`v3.41`](roles/scrum-master/process/process-changelog.md) (antes previsto como v3.41.1, entregue aqui)
Fase 2 das guardas: as regras de papel deixam de depender só do texto que o agente lê. A sonda num `/sm sprint plan` real confirmou que o hook recebe `agent_type` = `team:<papel>` dentro do subagente e nada na sessão principal.

- **Seis guardas por papel** em `hooks/pre-tool.ps1`: **G5** nenhum subagente edita arquivo de gate (`guards.json` → `protectedPaths`) · **G6** o dev não acrescenta teste ignorado (`testSkipPatterns`) · **G7** Arquiteto, QA, dev e UX só disparam o `operator` (R28; `Agent` entra no matcher) · **G8** matriz de propriedade — `hooks/ownership.json`, derivado de `artifact-ownership.md` §1, nega escrita no arquivo de outro dono; **pergunta** ao stakeholder quando o Arquiteto vai escrever código · **G9** o dev só escreve no produto os arquivos do plano ativo (R4 · R8) · **G11** o `operator` só escreve na pasta do job.
- **`.team-project/.active-task`** (novo, SM, escrito pela sessão): Task ou bloco `fix` em execução e o caminho do plano — gravado antes de todo disparo do dev (`sprint run`, `fix run`, `/dev`) e apagado quando ele sai.
- **Plano de Implementação:** `**Arquivos tocados:**` vira lista fechada, um caminho por linha entre crases (regra 15 do modelo) — é o que a G9 lê. O `fix-plan.md` já usava `- produção:`/`- teste:`.
- **`guards.json`** ganha `protectedPaths`, `sourceRoots`, `testSkipPatterns` (o `/team update`, passo 7e, acrescenta sem sobrescrever).
- **C3** confere `hooks/ownership.json` × matriz (linha e dono de cada regra). Suítes: 51 casos de guarda (30 novos), 20 de conferência.
- **Cards** (`developer`, `architect`, `quality-assurance`, `user-experience`, `operator`) citam a guarda que garante a frase; `hooks/COVERAGE.md` declara o que cada uma não cobre. Custo medido: ~0,8–1,2 s por disparo.

### Antes previsto como v3.41.1 — decisão em formulário no fim de qualquer modo (R22)
Decisões do stakeholder no fim de um modo chegavam em prosa, não em formulário (R22) — achado no `/sm sprint prepare`.

- **`prepare` ganha o passo 7:** a sessão consolida as decisões que só o stakeholder toma e chama `AskUserQuestion` (até 4 por chamada, várias chamadas) antes de encerrar. "Não sobe ao stakeholder" passou a "não cria portão nem aprovação".
- **R22 estendida a qualquer modo** (`plan`, `run`, `fix plan`…): resumo com "responda ou aceite as recomendações" é achado contra a orquestração.
- **`commands/`** `sm`, `po`, `arc`, `ux`, `team`: "destaque a decisão" virou "leve em `AskUserQuestion`".
- **Guia rápido do `/team version`:** `fix` agrupado com pipe como o `sprint` (`fix [plan \| run]`) na tabela do `how-to.md` e no `argument-hint` do `sm.md`; `team.md` ganha a rota do `fix`.

**Como verificar:** `Select-String 'destaque' commands/*.md` sem resíduo sobre decisão; `scripts/checks/release.ps1` ok. Vale após atualizar o plugin e reiniciar a sessão.

---

## v3.41.0 — 2026-10-03

**Branch:** `feat/v3.41.0` a partir de `develop` · **Processo:** [`v3.41`](roles/scrum-master/process/process-changelog.md)
Contato remoto pelo celular — proposta `remote`, com o spike concluído (M1–M21) (SM + UX). Regra nova **R34** (34 regras); emendas em R15, R22, R25 e R27.

- **Novo modo `/team remote`** (`rituals/team-remote.md`): identificador do projeto (3–8 letras) e conta remota (pessoal ou organização, por projeto), pré-requisitos medidos (versão, conta, suspensão da máquina, política da organização), comando de abertura `claude --remote-control "<ID> · <produto>"` e verificação de ponta a ponta pelo celular. A sessão roda na máquina, por **Remote Control**; o app do Claude conecta-se a ela.
- **Identidade e pendência:** em projeto remoto, toda pergunta começa com `[<ID> · <onde> · <ponto>]` e a pendência é gravada na §7 do `README.md` antes do formulário. "Pular" (`[No preference]`) ou expirar nunca é decisão. A **guarda G3** passa a conferir prefixo e pendência; o **C2** ganha a linha R34.
- **① e ③ pelo celular:** "aprovar" declara a navegação do protótipo (a responsabilidade é do stakeholder); a pergunta leva o link do protótipo publicado como **artifact privado** pela conta remota, e o registro anota canal, URL e rótulo da versão. O protótipo passa a ser um **`index.html` único** e autocontido.
- **Fim do `sprint run`** termina em formulário de autorização da Review — iniciar agora · depois · resolver bloqueio antes · pedir mais contexto —, nos dois canais. O fim do `fix run` continua sem formulário (R33).
- **Limitações medidas:** sem notificação *push* no Android (abrir **App → Code**); Remote Control não roda na extensão do VS Code; a suspensão da máquina derruba a sessão (a pendência fica em disco).
- **Aplicado em** `commands/team.md` (modo `remote`), `sm.md`, `po.md`, `ux.md`, `agents/user-experience.md`, `how-to.md` (seção "Responder pelo celular"), `rituals/team-update.md` (passo 7d), `hooks/COVERAGE.md`.

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` → 34; `run-guard-tests.ps1` (21 casos) e `run-check-tests.ps1` (19 casos) verdes; `scripts/checks/release.ps1` ok.

**Pendente (stakeholder):** reiniciar a sessão; `/team update` nos projetos (passo 7d: campos remotos vazios); `/team remote` em cada projeto que for responder pelo celular; consolidar protótipos antigos com `flows/`/`assets/` num `index.html` no próximo ciclo do UX.

---

## v3.40.0 — 2026-10-03

**Branch:** `feat/v3.40.0` empilhada sobre `feat/v3.39.0` · **Processo:** [`v3.40`](roles/scrum-master/process/process-changelog.md)
Trilha **Correção** (`fix`) ao lado da trilha Sprint — proposta `fix`, terceira da rodada evaluation → guards → fix (SM + PO + Arquiteto + QA + UX). Regra nova **R33** (33 regras); emendas em R15, R20 e R25; R23 mantida.

- **Novos modos `/sm fix` · `fix plan [<F-ID> …]` · `fix run`:** o stakeholder anota o sintoma em `note.md`; o `fix plan` faz a triagem (PO classifica; QA reproduz os defeitos em lista), monta o **bloco** `B-<nnn>` (até 5 Correções e 2N arquivos), leva os **ajustes** a um formulário e o Arquiteto escreve um mini-plano por Correção (C5–C8). O `fix run` corrige uma Correção por vez, com teste que **falha antes e passa depois**, e o QA dá veredito **por Correção**. Uma invocação por papel para o bloco inteiro.
- **Elegibilidade C1–C8:** nada de requisito, tela ou contrato novos, dado sensível, mais de N=5 arquivos, dependência ou causa desconhecida. Critério que cai **promove** aquela Correção à trilha Sprint; o resto do bloco segue. O ✅ do QA encerra a Correção — sem aceite na Review; reabrir é anotar no `note.md` citando a F-ID.
- **Consumo próprio:** o bloco tem `fixes/B-<nnn>/consumption.md` — terceiro destino do registro, com prioridade, fora do sprint e do burndown; a triagem fica nos destinos de hoje (Nota `triagem;`).
- **C4 `scripts/checks/fix.ps1`:** `-Pre` no início do `fix run` (bloco planejado, nenhuma Task em construção, teto); no fechamento, critérios assinados, reprodução, teste antes/depois, veredito, arquivos, promoção com motivo — exit 1 impede só as Correções que falharam de fechar.
- **Modelos novos:** `fix-run.md` e `fix-log.md` (SM), `fix-card.md` (PO), `fix-plan.md` (Arquiteto), variante trilha fix do `verdict.md` (QA); modo "texto de tela" do UX (só com citação literal). Aplicado em `commands/sm.md`, `po.md`, `qa.md`, `how-to.md` (cenário D reescrito) e `README.md`.

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` → 33; `run-check-tests.ps1` com os casos do C4 verdes; `scripts/checks/release.ps1` com R17 e R18 ok.

**Pendente (stakeholder):** reiniciar a sessão (comandos novos); `/team update` nos projetos (rótulos N e teto no `README.md` do projeto); primeiro bloco real para calibrar N, teto e o indicador de custo por Correção.

---

## v3.39.0 — 2026-10-02

**Branch:** `feat/v3.39.0` empilhada sobre `feat/v3.38.0` · **Processo:** [`v3.39`](roles/scrum-master/process/process-changelog.md)
Regra mecânica vira guarda ou conferência; o LLM fica com o julgamento — proposta `guards`, **fase 1**, segunda da rodada evaluation → guards → fix (SM + QA). Sem regra nova.

- **Guardas (hooks do plugin, `hooks/`):** **G1** nega commit com arquivo de `.team-project/` no stage, inclusive remoção (R31); **G2** nega escrita na cópia instalada do plugin; **G3** nega formulário cuja última opção não é "Pedir mais contexto" (R22, toda pergunta); **G4** avisa saída de comando acima de 300 linhas, exceto dentro do `operator` (R28); **G13** abre a sessão com as guardas ativas. Falha aberta: erro de script nunca bloqueia. Custo medido: 0,6–0,8 s por disparo. Limites de cada uma em `hooks/COVERAGE.md`.
- **Conferências (`scripts/checks/`):** **C1** `close.ps1` abre o `/sm close` e confere R1, R4, R7, R8, R12, R16, R20, R24 (`-Post`), R25, R26, R28 e R30 — **exit 1 (não fecha) se R7 ou R12 falharem**; **C2** `project.ps1` (R14, R15, R21, R31) na retrospectiva e no onboarding; **C3** `release.ps1` (R17, R18, modelos órfãos) antes do PR e no `/review audit`.
- **Formatos que os scripts leem:** a evidência do QA ganha `### Documentos vivos (R12)` e `### Escopo` (`**Fora do plano:**`); o pacote de abertura ganha `**Aprovado em**`. `working-rules-index.md` ganha a coluna "Instrumento"; as linhas "SM verifica" citam G/C.
- **`.team-project/guards.json`** (liga/desliga por projeto, sonda da fase 2) e **`guards.log`**; criados pelo `/team init` e pelo `/team update` (passo 7c). O passo 7b desliga a G1 durante a migração do R31.
- **Critério de entrada no `/review`:** regra de verificação mecânica só entra com a guarda ou a conferência junto. `hooks/` e `scripts/` são do stakeholder.
- **Fora desta versão:** fase 2 (guardas por papel, G5–G11) depende do `agent_type` de agente de plugin, não documentado — a sonda (`"probe": true`) registra o valor real; fase 3 (`close` bloqueado pelo hook) só depois de 2 sprints de C1 sem divergência.

**Como verificar:** `powershell -NoProfile -File scripts/checks/tests/run-guard-tests.ps1` (17 casos) e `run-check-tests.ps1` (12 casos) verdes; `scripts/checks/release.ps1` com R17 e R18 ok; depois de reiniciar, `/hooks` lista os três eventos do plugin.

**Pendente (stakeholder):** reiniciar a sessão (hooks e comandos); `/team update` nos projetos (passo 7c cria o `guards.json`); disparo real de G1–G4 numa sessão de teste; uma sessão com a sonda ligada (`/po status` + `/dev` de calibração) e o `guards.log` levado ao `/review` da fase 2; rodar o C1 contra uma Task já fechada de um projeto real e comparar com o fechamento manual.

---

## v3.38.0 — 2026-10-02

**Branch:** `feat/v3.38.0` a partir de `develop` · **Processo:** [`v3.38`](roles/scrum-master/process/process-changelog.md)
Medir custo **e** resultado do time, e comparar com o Claude sem o plugin — proposta `evaluation`, primeira da rodada evaluation → guards → fix (SM + PO + QA). Sem regra nova; carga fixa só nas linhas de `commands/po.md` e `qa.md`.

- **Registro de consumo com Categoria e Unidade:** cada invocação é classificada em `especificação · produção · verificação · retrabalho · cerimônia` (retrabalho = depois do primeiro ⚠️/❌ ou de 🔺 GAP) e ligada a uma unidade (`H-nnn`, `F-nnn`, `sprint-<n>`). **Linha de sessão** a partir do `/usage` colado pelo stakeholder — o único custo em US$ observado —, lida **à parte** até a verificação no projeto-piloto.
- **Retrospectiva com "Custo × resultado":** tokens e US$ por História aceita, % por Categoria, aprovação na 1ª passada do QA, GAPs por Task, defeitos que escaparam (janela de 2 sprints) e toques no stakeholder.
- **Defeito que escapou:** `/po bug` e `/po note` registram a **História do aceite** (`H-nnn + sprint do aceite` · `H-nnn · fora da janela` · `não identificada` · `não aplicável`); o QA a grava em `pending.md` sem reinterpretar.
- **Experimento A/B/C (`rituals/benchmark.md`, sob demanda):** plugin × Claude direto com a especificação × Claude direto só com o pedido (+ B′ com guarda-corpos, quando `guards` existir), avaliação cega, regra de decisão **datada antes da 1ª execução** — padrão 50% · 3× · 25%, mínimo de 3 defeitos de diferença, faixa "inconclusivo → ampliar a amostra". Modelo `benchmark.md` (SM); pasta `.team-project/benchmark/`, não semeada.
- **Aplicado em `commands/po.md`, `commands/qa.md`, `how-to.md` (cenário H), `README.md` (estrutura, banner).**

**Como verificar:** `Select-String 'Categoria \| Unidade' roles/scrum-master/templates/consumption.md` → 2 linhas (variante fora de sprint e modelo do sprint); `grep "História do aceite"` em `roles/` e `deliverables/` com os mesmos quatro valores; `rituals/benchmark.md` apontado por `how-to.md`, `README.md`, `artifact-ownership.md`, `deliverables/team-project/README.md` e `templates/benchmark.md`.

**Pendente (stakeholder):** reiniciar a sessão (comandos `po` e `qa` mudaram); `/team update` nos projetos — o passo 8 mostra as colunas novas do `consumption.md` e pede aprovação (sprint fechado não muda); verificar no projeto-piloto se o `/usage` inclui os subagentes (um `/po status` com `/usage` antes e depois) e levar o resultado ao `/review`.

---

## v3.37.0 — 2026-10-02

**Branch:** `feat/v3.37.0` a partir de `develop` · **Processo:** [`v3.37`](roles/scrum-master/process/process-changelog.md)
Consultoria externa especializada (R32), conduzida pelo SM, aplicada a partir da proposta do stakeholder (SM + PO + Arquiteto + QA + UX).

- **Novo modo `/sm consulting <domínio> <tema>`:** segunda opinião **externa** — técnica (`database`, `security`, `design`, `architecture`, `infrastructure`) ou de negócio (`business:<área>`). O plugin não chama consultor: produz e consome Markdown, e o stakeholder transporta cada rodada a um consultor (humano ou IA) do **registro do projeto** (`.team-project/README.md` §7a, lista de áreas livre).
- **Fluxo:** SM abre o caso em `.team-project/consulting/C-<nnn>-<slug>/` · papéis do domínio escrevem a carta · **QA assina a sanitização de toda rodada que sai** (+ PO no `business`) · validadores conferem o contrato e o critério de consenso · **até 3 réplicas** · Arquiteto escreve `adr-proposal.md` (técnico) ou PO `business-proposal.md` (negócio) · stakeholder escolhe em formulário R22 · ADR em `docs/` ou regra no SDD funcional, **sem citar `consulting/`** (R31) e, no negócio, sem solução técnica (R20).
- **Só fora do `sprint run`** (R25 intacta): caso aberto quando o sprint arranca fica suspenso até o `sprint close`.
- **Modelos novos:** `consulting-case`, `service-letter`, `consultant-response`, `reply` (SM) · `adr-proposal` (Arquiteto) · `business-proposal` (PO). `project-context.md` ganha o §7a com uma lista de exemplo comentada, não vinculante.
- **Aplicado em `commands/sm.md`** (modo na tabela, `argument-hint` e pré-condição), `how-to.md` (cenário G), `README.md` (modo, banner) e contagem de regras (31 → 32).

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` → 32; `/sm consulting security <tema>` num projeto com sprint em `run` → para e reporta; fora dele, abre `consulting/C-001-…/case.md`.

**Pendente (stakeholder):** reiniciar a sessão (comando novo); `/team update` nos projetos para trazer o §7a e os modelos.

---

## v3.36.0 — 2026-10-01

**Branch:** `feat/v3.36.0` a partir de `develop` · **Processo:** [`v3.36`](roles/scrum-master/process/process-changelog.md)
Rodada de `/review note` sobre falha de ambiente, execução em segundo plano e relatório ao dono do plugin (SM), com a fusão de um guia de raiz e a mudança dos guias de ritual para `rituals/`.

- **R27 confere a energia e retoma o mesmo agente:** antes de retentar uma invocação interrompida sem ação do stakeholder, a orquestração confere os eventos de energia/suspensão do SO na janela da falha e classifica **falha de ambiente com causa e horário** (suspender o PC é decisão do stakeholder, não defeito do plugin). A retentativa é **retomada por `SendMessage`**; instância nova só se o agente não existe mais, depois de ler o disco (R5).
- **Task pesada em segundo plano:** no `/sm sprint run`, Task com estimativa ≥ 2× a mediana do sprint (ou que já acionou o `operator`) dispara `architect` e `quality-assurance` com `run_in_background: true`; a série (R1) se mantém.
- **Ocorrência de plugin:** ≥ 2 falhas R27 persistentes ou consumo de um papel > 2× a média dos últimos sprints. O `run` **só registra**; a **Review** abre, uma vez no sprint, o formulário **investigar · ignorar e seguir · pedir mais contexto**. `plugin-report.md` passa a existir **só com "investigar"**.
- **`replicate-in-new-project.md` removido**, fundido no `how-to.md` (nova seção "Calibrar a instalação", com composição de modelos, validação inicial e checklist). Ponteiros repontados; índice do `README.md` ganha `team-version.md`.
- **Guias de ritual em `rituals/`:** `review-contract.md`, `team-init.md`, `team-update.md` e `team-version.md` saem da raiz. Ponteiros repontados em `commands/team.md`, `commands/review.md`, nos quatro `agents/` que citam o contrato, `README.md`, `artifact-ownership.md`, `workflow-processo.md`, `working-rules.md` e `deliverables/team-project/README.md`. **Migração:** projeto instalado em versão anterior lê esses guias pela raiz do plugin; o `/team update` traz as duas mudanças juntas e elas só valem **depois do reinício da sessão**.
- **Descartado:** aviso para impedir a suspensão do PC (decisão do stakeholder: é dele, não do plugin).

- **Propostas de `commands/` aprovadas e aplicadas:** `commands/sm.md` (R27 com energia e retomada por `SendMessage`) e `commands/arc.md`/`commands/qa.md` (`run_in_background: false` salvo no `sprint run` de Task pesada).

**Pendente (stakeholder):**
- **Verificar:** reinício da sessão (comportamento de agente) e, na primeira falha de invocação, o relato com energia e forma de retomada.

---

## v3.35.0 — 2026-09-30

**Branch:** `feat/v3.35.0` a partir de `develop` · **Processo:** [`v3.35`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre o log do `operator` no git e o consumo fora de sprint (SM + PO + Arquiteto/Dev + QA + UX), com as mudanças de `agents/`, `commands/` e dos guias de raiz autorizadas pelo stakeholder. **Quebras de compatibilidade:** o `.team-project/` deixa de ser versionado e o modo `/arc comply` deixa de existir.

- **`.team-project/` inteiro fora do git (R31, nova):** `.gitignore` com `.team-project/` na raiz. O repositório do projeto recebe só o produto — código e `docs/` —, e o estado da gestão (backlog, sprints, evidências, consumo, logs do `operator`, protótipos) fica local. **Documento de produto nunca referencia `.team-project/`**: os modelos de SDD, ADR e implementação foram ajustados pelos donos.
- **R28 enxuta:** cada chamada ao `operator` deixa um `report.md` (trecho decisivo, contagens, ponteiro) com **teto de 200 linhas e 20 KB**; várias chamadas na mesma pasta de job → um `report-<log>.md` por chamada; o build de fim de passo do dev continua dele, isento de `report`. No aceite, `report` ausente é rejeição e acima do teto é achado de processo. A poda do log bruto é gestão de disco local; log podado não é achado. Em documento de produto, só o trecho — o ponteiro fica no artefato de processo que o cita.
- **Consumo fora de sprint:** `.team-project/consumption.md` na raiz, no mesmo modelo do do sprint, Nota `pre-sprint;`/`entre-sprints;`, sem rotação e sem transcrição. Substitui a subseção "Consumo pré-sprint" de `context.md` e o passo 9 da Planning. Os comandos de papel gravam no do sprint quando há sprint aberto, senão no da raiz.
- **`operator`:** `report` com teto conferido antes de devolver; `report-<log>.md` por chamada na mesma pasta; `pre-sprint/` vale para "sem sprint aberto". O dono de `.team-project/operator/**` é declarado: o SM verifica e poda, o papel chamador cita.
- **`/team init`:** acrescenta `.team-project/` ao `.gitignore` (só acrescenta) e cria o `consumption.md` vazio.
- **`/team update` — passo 7b (migração, com passos destrutivos):** (a) `.gitignore`; (b) `git rm -r --cached .team-project` + commit; (c) limpeza do histórico com backup obrigatório (cópia local e `git clone --mirror`), `git filter-repo --path .team-project --invert-paths` e `git push --force` de branches e tags; (d) verificação por `git log --all -- .team-project` vazio e `git count-objects -vH`. **Cada passo destrutivo exige a confirmação explícita do stakeholder no momento da execução.** Projeto que não é repositório git pula o bloco.
- **Reavaliação do conjunto (rodada 4):**
  - **`/arc comply` removido** (**quebra**): o modo e o modelo `compliance-review.md` deixam de existir. A aderência de execução ao plano e a de standard ficam só na frente 2 do `/qa`, em toda Task. Pedido `/arc comply` agora cai no roteamento normal.
  - **`standards/` passam a "Vigente".**
  - **`01-scope-and-criteria.md` migra para Sprint/História:** Histórias (H-nnn) por sprint, `[x]` só com o aceite na Review (R21) e congelamento por R4/R25.
  - **Carga fixa restaurada a 61,8 KB** (agente + comando dos seis papéis; `/sm` em 13,4 KB, dentro da meta de 13,5 KB). R28 enxuta (8,9 → 6,1 KB); o consumo fora de sprint tem fonte única em `templates/consumption.md`.
  - **Fontes únicas e limpeza nos documentos dos papéis** (PO, QA, UX, Arquiteto/Dev): critérios do protótipo, gatilhos de GAP, R16, checklist de segurança e ADR; citações de passo nomeadas ("prepare, passo N" · "Planning, passo N"); "ponteiro do `report`" em todo o alcance.
- **R31 no índice das regras:** 31 regras (R1–R31).

**Verificar:** depois de atualizar, reinicie a sessão, porque as mudanças de `agents/` e `commands/` só valem depois disso. Em cada projeto: rode o passo 7b do `/team update` e confira `git ls-files .team-project` vazio e `git log --all -- .team-project` vazio. Colaboradores precisam re-clonar ou rebasear depois do `push --force`; o GitHub pode manter objetos em cache e em PRs antigas. No primeiro sprint após a atualização: nenhum `report` acima de 20 KB, nenhum `report` sobrescrito por segunda chamada na mesma pasta, e `.team-project/consumption.md` com uma linha por invocação fora de sprint.

---

## v3.34.0 — 2026-09-29

**Branch:** `feat/v3.34.0` a partir de `develop` · **Processo:** [`v3.34` e `v3.34 (parte 2)`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre a cadência do sprint e os comandos de execução (SM + PO + Arquiteto/Dev + QA + UX), seguida de verificação de gaps, inconsistências, redundâncias e tokens. As mudanças de `agents/` e `commands/` foram autorizadas pelo stakeholder.

- **Cadência do sprint no `/sm`:** `sprint prepare → sprint plan → sprint run → sprint review → sprint close`. O `prepare` (novo) leva as candidatas até a DoR antes da Planning, sem aprovação do stakeholder. O `/sm review` continua como alias de `sprint review`.
- **`/sm sprint run`** substitui o `/team cycle`. O roteiro fica em `roles/scrum-master/process/sprint-run.md`. O run retoma pelo marcador da Task, sem replanejar, e fecha a Task quando o veredito é ✅ e marca "Documentos vivos (R12): atualizados". Não aciona o stakeholder por Task.
- **`/sm brainstorm`** substitui o `/team brainstorm`. PO, UX e Arquiteto ganham roteiro próprio para as fases 1 e 2.
- **`/team`** fica só com `init · update · version`. Saem `cycle`, `plan`, `build`, `qa` e `brainstorm`, sem alias.
- **Formulário nos portões ①②③④ (R22):** aprovar · aprovar com ajuste · reprovar · pedir mais contexto. O ③ é um formulário único, registrado na linha "Decisão do stakeholder" do Sprint Backlog. O ④ é uma pergunta por História, com ponteiro para o dossiê `review.md#aceite--h-<nnn>`. O SDD técnico é escrito pelo `/arc`, e a sessão que o chamou abre o formulário do ②.
- **DoR dividida:** a DoR-a é verificada no `prepare`, e a DoR-b é a varredura de bloqueios na Planning. As candidatas ficam gravadas em `context.md`.
- **Plano fora de sprint** (calibração antes da 1ª Planning): `.team-project/architect/plans/`.
- **Normativos divididos:** `workflow.md` (94 KB) vira um núcleo de 39 KB mais `workflow-ritos.md`, `workflow-sprint.md` e `workflow-processo.md`, com a numeração de seção mantida. `working-rules-index.md` indexa R1–R30 para o `/sm close`.
- **Carga fixa (agente + comando):** cai de 95,0 KB para 61,8 KB nos seis papéis (−35%) e de 12,4 KB para 2,9 KB no `/team`. Consumo e formulário R22 passam a ter fonte única (`templates/consumption.md` §Como gravar e `working-rules.md` R22).
- **`/sm sdd`** (novo): depois do `brainstorm` (ideia nova) ou do `/po analyze` com decisão (evolução de área documentada), orquestra SDD funcional + jornadas + protótipo → ① → SDD técnico da fatia → ② → Histórias no backlog. Os formulários de ① e ② são do próprio `sdd` (avulso não decide portão); no caso B, só as seções afetadas, com dispensa de portão por delta nulo declarado com motivo. Retoma na etapa em que parou. O `prepare` só aceita Histórias de SDD aprovado. Roteiro em `roles/scrum-master/process/workflow-sdd.md`.
- **Plano de calibração** (antes da 1ª Planning) em `.team-project/architect/calibration/` — não colide com o caminho legado `architect/plans/` que o `/team update` migra.
- **`how-to.md` reescrito por uso:** mapa "o que você quer → comando", seis cenários (projeto novo · retomada · evolução · correção · pedido no meio do sprint · trabalho interrompido), os quatro portões numa tabela e a solução de problemas de instalação no fim. O caminho de correção pontual passa a ser `/sm board` → `/sm sprint run <T-ID>`.

**Verificar:** depois de atualizar, reinicie a sessão, porque as mudanças de `agents/` e `commands/` só valem depois disso. Na primeira elaboração de SDD, ① e ② saem em formulário do `/sm sdd` e ficam registrados em `.team-project/scrum-master/context.md`. No primeiro sprint:
- o `prepare` grava as candidatas;
- nenhum plano tem data anterior ao ③;
- todo portão sai em formulário;
- nenhuma Task fecha sem "Documentos vivos: atualizados".

Remedir a tabela de custo em `workflow-processo.md` §5c (meta: `/sm` ≤ 13,5 KB).

---

## v3.33.1 — 2026-09-29

**Branch:** `feat/v3.33.1` a partir de `develop` · **Processo:** [`v3.33.1`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review` sobre o consumo do `operator` (SM + Arquiteto/Dev + QA + UX), com as mudanças de `agents/`/`commands/` autorizadas pelo stakeholder.

- **O chamador retrata o `operator`:** Arquiteto, Dev, QA e UX fecham o relatório com a seção **"Execução delegada"**, com uma linha por chamada ao `operator` (job · Task/História · Modelo · Tokens · Duração). Sem número: "não disponível — motivo", nunca estimado. O `operator` não relata o próprio consumo.
- **A sessão grava:** `/arc` `/qa` `/ux` `/dev` `/team` transcrevem cada linha da seção para `consumption.md` como papel `operator`, com a Nota `chamado por <papel>; job <caminho>`. Continua um escritor só por registro.
- **Totais com o `operator`:** o total do sprint soma os papéis e o `operator`, exposto em linhas `operator ← <chamador>` com o modelo dele. A premissa é que o número do papel não inclui o do `operator` aninhado; se uma medição mostrar o contrário, a regra volta ao `/review`.
- **Retro e `plugin-report.md`:** por Task/História, consumo do chamador × consumo do `operator` que ele chamou, como candidato a investigar, sem afirmar economia não medida.
- **R28:** o SM passa a verificar as chamadas ao `operator` × linhas `operator` no registro. Chamada sem linha é achado contra o chamador.
- **Jobs pré-sprint:** jobs em `.team-project/operator/pre-sprint/` (onboarding, brainstorm, portão ①) entram no primeiro `consumption.md` do projeto, lançados pelo SM no `/sm sprint plan`, com a Nota `pre-sprint;`, e são contados uma vez.
- **Arquiteto com modelo verificável:** a seção "Execução delegada" do Arquiteto vai para a seção 11 do Plano de Implementação ou para o novo modelo `roles/architect/templates/spike-checkpoint.md`, e é repetida na resposta.
- **Evidência do QA:** as seções de `evidence.md` viram títulos `###`, iguais aos do veredito.

**Verificar:** no primeiro sprint após a atualização, todo relatório de papel que delegou traz "Execução delegada", e o número de linhas `operator` em `consumption.md` bate com o de jobs do sprint. Mudança em `agents/`/`commands/` só vale após reiniciar a sessão.

---

## v3.33.0 — 2026-09-29

**Branch:** `feat/v3.33.0` a partir de `develop` · **Processo:** [`v3.33`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre consumo e melhoria de processo na retrospectiva (SM), com as propostas de `commands/` aprovadas pelo stakeholder.

- **Modelo no registro de consumo:** coluna **Modelo** por invocação — o configurado no cartão do agente (ou o override passado ao disparar), não o servido; sem leitura, "não disponível — motivo". Os comandos `/sm` `/po` `/arc` `/ux` `/qa` `/dev` `/team` passam a gravá-lo.
- **Retro analisa ineficiência:** repetição do mesmo papel na mesma Task, Task cara, papel desproporcional à carga fixa, modelo × trabalho, consumo × falha.
- **`plugin-report.md`:** relatório ao dono do plugin, sem contexto do projeto, escrito pelo SM no `/sm sprint close`; o stakeholder lê e encaminha, e o `/review` no clone-fonte transforma em mudança.

## v3.32.0 — 2026-09-25

**Branch:** `fix/v3.32.0` a partir de `develop` · **Processo:** [`v3.32`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre teste funcional do QA (SM + QA + PO), com as propostas de `agents/`/`commands/` aprovadas pelo stakeholder.

- **R30 — cenário de teste funcional e regressivo:** na Planning, o QA mapeia por Task os cenários novos e os regressivos afetados, a partir do critério de aceite do PO e do protótipo funcional; Task não constrói sem cenários mapeados (DoR) e o veredito não fecha sem executá-los (DoD).
- **Suíte de cenários** em `.team-project/quality-assurance/scenarios/` (`SC-nnn`), dono QA, acumulada fora da pasta do sprint; a Task do Sprint Backlog só referencia os IDs (coluna nova **Cenários**). Modelos novos: `scenario.md` e `scenarios-index.md`.
- **GAP de cenário:** bloqueante vira Task no sprint corrente (R25); não bloqueante vai de `pending.md` ao PO, que abre a linha no Product Backlog citando o ID. Isso fecha a lacuna geral de GAP fora da Sprint Review.
- **Navegador:** `agents/quality-assurance.md` e `agents/operator.md` ganham `mcp__claude-in-chrome`. Cenário isolado roda no QA; grupo e suíte, no `operator` (R28). Sem a extensão conectada, o cenário fica ⚠️ não executado — sem ferramenta.
- **`/qa scenarios create`** e **`/qa scenarios run <SC-nnn|grupo|all>`** em `commands/qa.md`.
- `v3.29` arquivada no `process-changelog-archive.md` (R17).

**Verificar:** a Planning produz a coluna Cenários preenchida; `/qa <Task>` traz a tabela de resultado por cenário; `/qa scenarios run all` delega ao `operator`. Mudança em `agents/`/`commands/` só vale após reiniciar a sessão, e o navegador exige a extensão Claude in Chrome conectada.

---

## v3.31.0 — 2026-09-23

**Branch:** `feat/v3.31.0` a partir de `develop` · **Processo:** [`v3.31`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review` sobre a reavaliação do conjunto: decisão do stakeholder de que **o QA confere a aderência do código ao Plano de Implementação**, e não o Arquiteto — a conferência é mecânica contra um plano escrito, e o Arquiteto é o papel mais caro.

- **Frente 2 do QA cobre os dois objetos, sempre, em todo `/qa <Task>` ao fim de cada Task do dev:** aderência de execução (tabela passo do plano × conforme, pelo novo campo **Conferência** de cada passo do plano) e completude/correção do standard citado (tabela seção exigida × citada). Task não fecha sem as duas (`workflow.md` §2a, §4a, §4a-i, §8).
- **Rota de volta:** código ≠ plano volta direto ao dev (`/dev resume`); defeito do plano vai ao Arquiteto (🔺 GAP/`/arc question`) e à fila do `/review`; defeito do standard, só ao `/review`.
- **`/arc comply` sai do ciclo e da rota de volta** — só roda como exceção pedida nomeadamente pelo stakeholder (`commands/arc.md`, `commands/team.md`, `commands/qa.md`, `roles/architect/*`).
- **Template do plano** ganha o campo **Conferência** por passo (regra 13) — critério objetivo para o QA; passo inconferível sem decidir é 🔺 GAP.
- `workflow.md:53` corrigido: `cycle sprint` já está implementado em `commands/team.md`.

**Verificar:** `/qa <Task>` produz as duas tabelas da frente 2; `/team cycle` devolve achado de execução direto ao dev, sem acionar o Arquiteto. Mudança em `agents/`/`commands/` só vale após reiniciar a sessão.

---

## v3.30.0 — 2026-09-22

**Branch:** `feat/v3.30.0` a partir de `develop` · **Processo:** [`v3.30`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre o relatório da sessão garden-management (21/09): 911 linhas / 360 turnos / 86M tokens numa única sessão sem `/clear` entre fases de natureza diferente — triagem, implementação, build nativo travado e resolução de conflito de merge —, com `cache_read` crescendo de 25K a 363K tokens turno a turno só pelo reenvio do histórico acumulado.

- **R29 nova — fase heterogênea começa em sessão nova.** Quando uma fase de trabalho chega a um estado verde (lint/build/teste passando) e a próxima etapa muda de natureza — por exemplo, entrar no build nativo/release —, a sessão que orquestra fecha ou `/clear` antes de abrir a etapa seguinte: ela não precisa herdar o histórico de diagnóstico de uma fase que já fechou. Cross-reference em `workflow.md` §2a (fecho da cadeia de Task) e na abertura do "Ciclo de uma entrega" (§5d).
- **Item sobre build em background fechado sem mudança normativa** — já coberto, de forma mais forte que a sugestão, pela R28/`agents/operator.md` (v3.29): a execução pesada já é delegada inteiramente ao `operator`, sem polling em primeiro plano.
- **Item sobre sequenciamento de branch do projeto-cliente fechado fora do alcance** — `/review` não prescreve convenção de git para o código do projeto-cliente, só para a entrega do próprio plugin (`review-contract.md` §Limites).
- **Curadoria de coerência de referência cruzada:** contagem de regras desatualizada ("25 regras… R13-R25") corrigida em `agents/scrum-master.md` e neste `README.md` para "29 regras… R13-R27".
- **`note.md` volta à fila vazia** — os três itens saem, tratados.

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` devolve **29**. `Select-String '25 regras|R13-R25' -Path README.md,agents/scrum-master.md` devolve **zero**. `note.md` tem a seção **Abertas** vazia.

## v3.29.0 — 2026-09-22

**Branch:** `fix/v3.29.0` a partir de `develop` · **Processo:** [`v3.28`](roles/scrum-master/process/process-changelog.md) e [`v3.29`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre um incidente de custo: uma sessão consumiu **~303M tokens** em 20 subagentes, com o Arquiteto respondendo pela maior fatia. O mecanismo não era "muitas chamadas" — era a integral do contexto ao longo dos turnos: um log de build que entra na chamada 50 de 200 é relido nas 150 seguintes.

- **R28 troca um mecanismo impossível pelo implementável.** A regra mandava "descartar o log **do próprio contexto**" depois de extrair a falha — nenhum agente consegue, porque o histórico da conversa já recebeu os tokens. Agora a saída é **redirecionada para arquivo na origem** e só o trecho decisivo volta ao contexto. Era por isso que o incidente aconteceu **apesar** da regra: a metade verificável vinha sendo cumprida, e o custo queimava igual.
- **`agents/operator.md` novo — instrumento, não papel.** Agente descartável em `haiku` que roda a execução cara (build limpo, suíte completa, medição de toolchain, prova de gate), grava o log em disco e devolve só o relatório: comando · código de saída · veredito · contagens · versões · linhas decisivas verbatim · caminho e total de linhas do log. Uma invocação, um trabalho, um relatório. Não entra em cerimônia, não possui artefato, não aparece no quadro — as enumerações de "os seis papéis" seguem corretas.
- **Arquiteto, Dev, QA e UX ganham a ferramenta `Agent`**, restrita por contrato a **um único destino: o `operator`**. Sem a restrição, um papel poderia disparar outro e atropelar o fluxo plano→dev→QA e a propriedade de artefatos.
- **R26 aceita medição do `operator`** como a medição que exige — com comando, código de saída, versões e caminho do log —, caducando quando a toolchain muda ou o log some. Veredito `inconclusivo` nunca vale. Sem essa emenda, delegar seria ilegal pelo próprio processo.
- **A delegação que R28 fazia desde a v3.28 e ninguém cumpriu** foi escrita nos quatro papéis: tabela do que extrair por tipo de verificação, específica de cada um. O plugin estava em violação da própria regra.
- **Os quatro gatilhos de aprofundamento viram lista canônica dentro de R28**, e os `skills.md` passam a apontar em vez de redeclarar — redeclarar virou achado de processo. A duplicação já tinha divergido na prática: a redação do UX trazia uma glosa que nenhum outro papel tinha, e o Dev ficou sem a lista até uma segunda passada.
- **Trecho *e* ponteiro, nunca um sozinho**, em todo registro de evidência — definido uma vez em `standards/implementation-principles.md` §5.4 e referenciado pelos demais. Os modelos de entrega, veredito, evidência e aceite ganharam campo para o caminho do log, que antes não existia em nenhum.
- **O log vive em `.team-project/operator/<sprint>/<job>/`**, ou em `pre-sprint/<job>/` para o que roda antes do sprint 1 (onboarding, brainstorm, portão ①, linha de base). Retenção até o aceite do PO — ele é o último a precisar que o ponteiro resolva.
- **R26(i) alinhada nos ecos**: `agents/architect.md` e `roles/architect/README.md` ainda diziam "o primeiro passo exige"; a regra cobre o plano inteiro desde a v3.28.
- **R17 ganha a régua de contagem**: papel "movido" conta pelo **documento que mudou**, não por quem segurou a caneta — esta rodada moveu 6.

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` devolve **28** (nenhuma regra nova — R28 foi reescrita, não duplicada). `Select-String -Pattern 'contagens não fecham' -Path roles/**/skills.md` devolve **zero** — a lista só existe em R28. `agents/` tem **7** arquivos. `note.md` tem a seção **Abertas vazia**.

## v3.27.0 — 2026-09-20

**Branch:** `feat/v3.27.0`, empilhada sobre `feat/v3.26.0` · **Processo:** [`v3.27`](roles/scrum-master/process/process-changelog.md)

Os três pontos que sobraram em `note.md` foram levados ao stakeholder em formulário (R22) e fechados. A fila fica vazia.

- **R17 — o teto por entrada passa a escalar com a rodada**: 10 KB para até dois papéis, **+2,5 KB por papel adicional**, teto absoluto de 20 KB. O que a regra combate é deliberação repetida, que não cresce com o número de papéis; registro de decisão cresce. A entrada passa a declarar quantos papéis moveu.
- **R17 — a medição ganha método**: bytes UTF‑8 com **decodificação explícita**. `Get-Content` sem `-Encoding utf8` infla ~7,5% e acusa estouro inexistente; a conferência é o total bater com o tamanho em disco.
- **R27 nova — falha de invocação não vira culpa do stakeholder**: chamada que volta interrompida/cancelada/recusada sem ação dele é retentada uma vez; persistindo, reporta-se **falha de ambiente** com o texto literal do harness, nunca "o usuário interrompeu".
- **R5 ganha o lado de quem orquestra**: relatório final que não chega obriga a **ler o estado em disco antes** de reinvocar o papel ou declarar perda.
- **`commands/team.md`** — seção "Quando uma invocação falha", com as duas obrigações onde quem orquestra as lê.
- **`v3.24` do changelog do processo arquivada**, íntegra, com o addendum datado que registra seu estouro da barreira antiga.

**Como verificar:** `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` devolve **27**. `/review history` mostra `v3.27`, `v3.26` e `v3.25`. `note.md` tem a seção **Abertas vazia** e nenhuma pendência parada.

## v3.26.0 — 2026-09-20

**Branch:** `feat/v3.26.0` a partir de `develop` · **Processo:** [`v3.25`](roles/scrum-master/process/process-changelog.md) e [`v3.26`](roles/scrum-master/process/process-changelog.md)

Rodada de `/review note` sobre o incidente T‑001, mais a descida do UX para Sonnet.

- **R26 nova** — o Plano de Implementação **mede o ambiente** antes de sair: comando e saída dos pré-requisitos, cada comando citado validado na versão medida, e parada incondicional para **pré-requisito ausente**, não só versão errada. Gate correspondente em `workflow.md` §8; seção **§3** nova no modelo de plano (§4–§10 renumeradas).
- **R9 ampliada** — quem recebe um 🔺 GAP **decide e registra a decisão no documento que governa a execução**, e devolve a execução a quem a tinha. Não reproduz na máquina, não roda a verificação do outro, não replaneja. Conferir afirmação verificável segue do QA, no veredito (R7). Reflexos em `/arc question`, na linha "Escala para" do dev, em `technical-decision.md`, nos dois `agents/` e nos dois `commands/`.
- **Gate não se mexe** — desligar, afrouxar, remover do build, trocar ou contornar um gate de qualidade é 🔺 GAP, nunca entrega; gate não exercitado **não conta como verificado**. No contrato do dev (item 6 endurecido, segue com 8 itens), no relatório de entrega e no `/arc comply`.
- **UX passa de Opus para Sonnet** — o papel mais caro por invocação do time (carga fixa ponderada 67 → 26,8; **2,5× mais barato por invocação**), mantendo a janela de 1M que o protótipo navegável exige. Haiku foi avaliado e descartado: 200K não sustenta o `index.html` ponta a ponta, e truncar quebra um portão. Indicador: o registro de verificação do próximo protótipo de sprint.
- **`consumption.md`** — notificação parcial de `SendMessage` na mesma invocação não abre linha nova.
- **`how-to.md`** — nota de troubleshooting do prefixo `/team:<comando>` quando há colisão de nome entre plugins instalados.
- **Addendum na `v3.24` do changelog do processo** — a entrada foi registrada acima da barreira de 10 KB da R17; registrada como addendum datado, sem reescrita, com o que isso expõe na regra em aberto para decisão.

**Como verificar:** `/review history` mostra as entradas `v3.26` e `v3.25`. `Select-String '^### R\d+\.' roles/scrum-master/process/working-rules.md` devolve **26**. `Select-String '^model:' agents/*.md` devolve opus 1 (architect), sonnet 4, haiku 1. A mudança de modelo do UX **só vale depois de reiniciar a sessão**.

## v3.24.0 — 2026-09-20

**Branch:** `feat/v3.24.0` a partir de `develop` (v3.23.0 já mesclada — PR #21). **PR** para `develop`.

**MINOR de processo.** Carrega a entrada nova [`v3.24`](roles/scrum-master/process/process-changelog.md) — `vX.Y.0` (R18). Fecha os **cinco** itens de `RAIZ/note.md` sobre modos de trabalho, num desenho diferente do pedido literal e decidido assim pelo stakeholder: em vez de o time sumir do portão ① até o MVP, os gates são **agregados na fronteira do sprint**. O termo "automode" não existe — há um jeito só de trabalhar.

### O que entrou

- **R25 (nova):** o sprint é a unidade de aprovação e de entrega. O stakeholder tem **dois compromissos por sprint** e nenhum acionamento entre eles.
- **Portão ③ em lote, depois da Planning**, sobre um **pacote navegável**: Sprint Backlog + critérios de aceite + **protótipo costurado do sprint** + `planning.md` (que declara o que veio da Review anterior e **não** entrou, com o motivo). **R20 reescrita**; o guarda-corpo passa a ser "nenhuma Task em construção antes do pacote aprovado".
- **R21 restaurada.** O portão ④ sempre foi do stakeholder: o PO **conduz** o aceite e escreve o dossiê, ele **decide**, por História.
- **Bloqueio em dois degraus:** varredura na Planning; no sprint, **PO e Arquiteto conversam**; só o que eles não fecham sobe ao stakeholder (R22). Decisão estratégica escala direto.
- **Valor real por sprint:** critério de seleção do PO, verificado pelo protótipo — se nenhum fluxo se atravessa, o corte é refeito antes de o sprint arrancar.
- **Registro de execução por sprint:** `.team-project/sprints/<n>/` com **dono declarado por subpasta** (§1e) — `stories/` PO, `plan/` Arquiteto, `evidence/` QA, o resto SM. `sprint-backlog-snapshot.md` e o par vivo+archive do consumo deixam de existir.
- **Retrospectiva** ganha o consumo por papel em seção própria e os **sintomas de processo** para o `note.md` do plugin.
- **Comandos:** `/team cycle sprint` e `/ux prototype sprint <n>` novos; `team-init.md` deixa de semear a estrutura antiga; `team-update.md` ganha o **passo 7a** de migração estrutural; `how-to.md` ganha a seção do ciclo do sprint; 31 ponteiros de caminho corrigidos.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.24.0`. Contagem de regras **24 → 25** nos três lugares (`working-rules.md`, resumo, `agents/scrum-master.md`); gates do §8 **19 → 21**. Arquivamento de `v3.21` (teto de 3 entradas, R17). Bloco de evidência R19 completo na entrada `v3.24`, incluindo o **desvio declarado**: o trabalho foi aplicado sobre `develop` em v3.19 sem conferir as branches remotas, e o rebase sobre `origin/develop` preservou integralmente os dois giros Act das `v3.22`/`v3.23`.

**Mudança de comportamento de agente/comando se aplica** — `agents/` e `commands/` foram tocados: só valem depois de reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

**Migração obrigatória nos projetos que já usam o time:** o passo **7a** de `team-update.md` move o registro de execução para `.team-project/sprints/<n>/`. Sprint fechado migra o caminho sem alterar conteúdo; sprint em andamento termina no formato antigo.

---

## v3.23.0 — 2026-09-18

**Branch:** `fix/v3.23.0` — a mesma branch das entradas `v3.22.0`, `v3.21.0` e `v3.20.0` abaixo, renomeada a cada giro absorvido. **PR** para `develop`. A entrega carrega **quatro** entradas de processo; a `version` acompanha a mais recente (R18).

**MINOR de processo.** Carrega a entrada nova [`v3.23`](roles/scrum-master/process/process-changelog.md) — **segundo giro Act** consecutivo, pedido pelo stakeholder depois de ler o saldo do primeiro.

### O que entrou

- **A tabela de indicadores da retrospectiva parava de dizer algo novo em 13 das 23 linhas.** Cada regra de `working-rules.md` já traz a própria linha `**SM verifica:**`; a tabela "Como o SM aplica" repetia essa verificação regra a regra, e em 13 linhas a coluna "Alerta" era tautológica — *"qualquer ocorrência → Rnn ignorada"*, que não é limiar, é a definição de violar a regra. As 13 foram **colapsadas numa linha** que nomeia as regras cobertas e aponta para a verificação onde ela é escrita. As outras 10, que têm limiar de verdade (`> 2`, `> 30%`, `> 2×`, `recorrente`), ficaram intocadas.
- **Verificado antes de cortar, uma a uma:** cada uma das 13 está integralmente coberta pela linha "SM verifica" da sua regra — inclusive a cláusula que a `v3.21` acabara de acrescentar a R20. Nenhuma verificação perdida; saiu a segunda cópia.
- **A carga fixa foi varrida primeiro** (é o primeiro lugar da lista de §5c) e sobraram só dois blocos duplicados em 3+ arquivos, ambos legítimos — viraram proposta ao stakeholder, não corte, conforme §5c.

### Saldo do giro

| Medida | Antes | Depois | Δ |
|---|---:|---:|---:|
| `working-rules.md` | 40,20 KB | **37,74 KB** | **−2,46 KB (−6,1%)** |
| Tabela "Como o SM aplica" | 5,90 KB | **3,31 KB** | −2,59 KB (−44%) |
| `roles/scrum-master/` (sem changelogs) | 198,6 KB | **196,2 KB** | −2,4 KB |

O corte é **4,6× o do giro anterior** (−2,46 contra −0,54 KB), e veio de procurar redundância estrutural em vez de texto obsoleto.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.23.0`. Integridade estrutural conferida: `^### R\d+\.`, `^\| R\d+ \|` e `^\*\*SM verifica` continuam dando **24, 24, 24**. Arquivamento de `v3.20` para `process-changelog-archive.md` (teto de 3 entradas). Bloco de evidência R19 completo na entrada `v3.23`.

**Desvio corrigido no fecho:** as edições por script deste giro e do anterior usaram `Set-Content -Encoding utf8`, que no PowerShell 5.1 grava BOM — três arquivos de `process/` ficaram com BOM enquanto os outros 16 não tinham. Removido, conteúdo conferido intacto. Registrado na entrada `v3.23` com a lição de método.

**Mudança de comportamento de agente/comando não se aplica** — nenhum `agents/`/`commands/` foi tocado nesta entrada.

**Pendente, registrado e não aplicado:** dois blocos duplicados na carga fixa — o ponteiro do `review-contract.md` (421 chars × 5 `agents/*`) e o gancho do formulário de R22 (403 chars × 4 `commands/*`, criado na `v3.20`). ~1,3 KB somados. §5c manda propor, não aplicar; texto na entrada `v3.23`.

---

## v3.22.0 — 2026-09-18

**Branch:** `fix/v3.23.0` (aberta como `fix/v3.21.0`, renomeada) — a mesma branch das entradas `v3.21.0` e `v3.20.0` abaixo. **PR** para `develop`. **Esta entrega carrega três entradas de processo** — `v3.20`, `v3.21` e `v3.22` —, cada uma com entrada própria aqui; a `version` acompanha a mais recente (R18).

**MINOR de processo.** Carrega a entrada nova [`v3.22`](roles/scrum-master/process/process-changelog.md) — o **giro Act do ciclo de eficiência** (`workflow.md` §5c), disparado por `/review metrics`.

### O que entrou

- **Footprint remedido.** Primeira remedição desde a `v3.16` (14/09/2026). Carga fixa do grupo: **71,9 → 76,7 KB (+6,7%)** em quatro dias e cinco versões de processo, **sem nenhuma remoção registrada** — foi esse o gatilho de Act fora de cadência, não o limiar de 20% por papel (que ninguém cruzou). Por papel: PO 17,7 · SM 16,4 · UX 11,8 · QA 11,7 · Arquiteto 11,4 · dev 7,7. O **conjunto sob demanda** ganhou a primeira medição por papel, que vira linha de base: SM 198,3 · PO 54,2 · UX 47,1 · Arquiteto 44,1 · QA 39,1 · dev 22,0 KB.
- **A remoção do giro: a arqueologia do `consult` sai de `workflow.md` §5c.** §5c era a maior seção do arquivo (9,2 de 59,4 KB) e carregava três parágrafos sobre um comando que não existe mais em lugar nenhum do repositório — a seção que existe para impedir inchaço era a mais inchada dele. A regra viva que essa história produziu ("chame só quem a questão toca", passo 1 do `/sm agreement`) foi preservada e reescrita como norma; o resto saiu.
- Arquivamento de `v3.19` para `process-changelog-archive.md` (teto de 3 entradas), verificado: 57 linhas relocadas, zero fora do separador.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.22.0`. Nenhuma regra nova — a contagem segue em **24**. Nenhum comportamento mudou: a entrada é remoção de texto morto, sem regra, gate ou verificação alterados. Bloco de evidência R19 completo na entrada `v3.22` do changelog do processo.

- **Segunda remoção, autorizada pelo stakeholder: o parágrafo "Registro de consumo" comprimido nos 7 arquivos de `commands/`.** Estava duplicado quase palavra por palavra; a instrução inteira foi preservada e saiu a explicação repetida. Por arquivo: ~516 → ~316 chars (−39%). **Carga fixa do grupo: 76,7 → 75,3 KB (−1,4 KB, −1,8%).**

### Saldo do giro

| Medida | Início | Fecho | Δ |
|---|---:|---:|---:|
| Carga fixa do grupo | 76,7 KB | **75,3 KB** | **−1,4 KB** |
| `workflow.md` §5c | 9,20 KB | **9,00 KB** | −0,20 KB |
| `roles/scrum-master/` (sem changelogs) | 198,8 KB | **198,6 KB** | −0,2 KB |

### Verificação adicional

A proposta levada ao stakeholder projetava "~1,1 KB por arquivo, −70%, ~5 KB no total". **O número estava inflado em ~2×** — o recorte automático do bloco ia até o fim do arquivo e arrastava o gancho de R22 e a linha de fecho junto. O ganho real é −1,4 KB. O desvio está registrado na entrada `v3.22` conforme R19, com a lição de método; a decisão não muda com o número certo, mas o número que a sustentou estava errado.

**Mudança de comportamento de agente/comando se aplica** — os 7 arquivos de `commands/` foram tocados: só valem depois de reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`. Nenhuma instrução mudou de sentido; o que saiu foi texto explicativo repetido.

**Contradição de §5c fechada, por decisão do stakeholder.** §5c mandava cortar prioritariamente na carga fixa (`agents/`+`commands/`) e esses são justamente os grupos que o `/review` não edita. Das três saídas escaladas, o stakeholder escolheu **manter como está e tornar explícito**: §5c ganha o parágrafo *"O corte de maior valor é proposta, nunca aplicação direta"* — o Act mede, encontra e propõe com texto pronto; o stakeholder autoriza item a item no fecho; a exceção de curadoria do SM não cobre remoção nesses arquivos. **Nenhum poder foi alargado** — o que já era prática passou a estar escrito.

---

## v3.21.0 — 2026-09-18

**Branch:** `fix/v3.22.0` (aberta como `fix/v3.21.0`) a partir de `develop` (`fix/v3.19.0` já foi mesclado — PR #19 — antes desta entrega abrir; sem empilhamento). **PR** para `develop`. **Esta entrega carrega duas entradas de processo** — `v3.20` e `v3.21` —, aplicadas na mesma rodada de `/review note`; cada uma tem entrada própria aqui, e a `version` acompanha a mais recente (R18).

**MINOR de processo.** Carrega a entrada nova [`v3.21`](roles/scrum-master/process/process-changelog.md) do changelog do processo — `vX.Y.0` (R18). Fecha o segundo item de `RAIZ/note.md`: o **Product Backlog deixa de conter as Histórias e passa a ser o índice ordenado delas**, com o conteúdo de cada uma em arquivo próprio. Sintoma que originou: o backlog crescia sem limite porque acumulava o texto de todas as Histórias, não só a lista.

### O que entrou

- **Product Backlog = índice (SM, normativo).** Matriz de propriedade (`artifact-ownership.md` §1, linhas "Histórias" e "Product Backlog"), **§1d nova** com o critério explícito do que fica × do que sai e a forma de verificação, e §4 com a convenção de nome `<H-ID>-<slug>.md`. **R20** reescrita: "A História vive no Product Backlog" → vive em arquivo próprio, indexada pelo backlog. O dono não muda — índice e arquivos são os dois do PO.
- **Conteúdo da História em `.team-project/product-owner/stories/<H-ID>-<slug>.md`.** Regras funcionais, protótipos, critérios de aceite e o registro do portão ③ saem do backlog. Nenhuma outra seção foi extraída — só as Histórias foram nomeadas pelo stakeholder.
- **Modelos e roteiro do PO alinhados.** `templates/product-backlog.md` (cabeçalho, tabela linkando por ID, fim da opcionalidade, "Como manter"), `templates/user-story.md` e `roles/product-owner/README.md` (o modo `/po story`). O PO decidiu, e escreveu, que **o arquivo nasce já no esboço** — ID sem arquivo por trás seria link morto no índice, e "linkar quando detalhar" reabriria a opcionalidade recém-fechada.
- **Coerência nos índices transversais do SM** — `deliverables/README.md`, `deliverables/team-project/README.md`, `templates/project-context.md`, `workflow.md` (§"Duas unidades", diagrama, saída da etapa 1).
- **`commands/po.md:13,20`** — "o **conjunto** das Histórias" → "o **índice** das Histórias", aprovado pelo stakeholder no fecho do `/review` (addendum datado na entrada `v3.21`).
- Arquivamento de `v3.18` para `process-changelog-archive.md` (pré-condição do teto de 3 entradas).

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.21.0`. Padrão antigo (`conjunto das Histórias`, `escolha é do projeto`, `seção própria`) zerado nos arquivos do PO; as ocorrências remanescentes no repositório foram lidas no contexto e são legítimas — `artifact-ownership.md` §1d cita o texto antigo para explicar o que mudou, e as entradas históricas deste changelog não se reescrevem. Bloco de evidência R19 completo na entrada `v3.21` do changelog do processo.

**Mudança de comportamento de agente/comando se aplica** — `commands/po.md` foi tocado: só vale depois de reiniciar a sessão, e só chega aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

**Pendente, registrado e não aplicado:** `commands/po.md:19` ainda diz que o esboço "entra no Product Backlog sem detalhar" — pela decisão do PO, ele passa a criar o arquivo **e** a linha de índice. É mudança de comportamento de comando, não coerência de referência cruzada; texto pronto no addendum da entrada `v3.21`, para o `/review` seguinte.

---

## v3.20.0 — 2026-09-18

**Branch:** `fix/v3.21.0` — entregue junto com a `v3.21.0` (mesma rodada de `/review note`, mesmo PR para `develop`).

**MINOR de processo.** Carrega a entrada nova [`v3.20`](roles/scrum-master/process/process-changelog.md) do changelog do processo — `vX.Y.0` (R18). Fecha o primeiro item de `RAIZ/note.md`: **pendência do stakeholder resolve-se em formulário**, com a via de pedir mais contexto sempre como última opção.

### O que entrou

- **R22 ganha o meio de apresentação.** A regra já exigia forma fixa (pergunta + por que bloqueia, alternativas descritas, recomendação, via de mais contexto); faltava dizer **como** a pergunta chega ao stakeholder. Agora chega como formulário de escolha, nunca em texto corrido.
- **A responsabilidade é dividida, porque a restrição técnica obriga.** Os seis `agents/*.md` declaram `tools: Read, Grep, Glob, Write, Edit, PowerShell, ToolSearch` — **nenhum tem `AskUserQuestion`**. O **papel** entrega a estrutura fixa; a **sessão que orquestra** a renderiza. Papel que devolve prosa é achado contra ele; orquestração que despeja a estrutura como texto corrido é achado contra ela — nunca contra o papel, que já entregou o que devia.
- **Fronteira registro × resolução.** Pendência ainda aberta continua registrada em tabela — "Decisões funcionais pendentes" do Product Backlog, `.team-project/README.md` §7, campo `Aguarda decisão do stakeholder` de `pending.md` — e nada nisso muda. O formulário entra quando, e só quando, a pergunta é de fato levada ao stakeholder para decidir.
- **Pontos de escalação alinhados** — `workflow.md` (§5a passo 5 e "O que o SM escala", §6 diagrama e texto pós-diagrama), `roles/scrum-master/skills.md` e `roles/scrum-master/README.md`.
- **Gancho nos comandos que orquestram**, aprovado pelo stakeholder no fecho do `/review` (addendum datado na entrada `v3.20`): `commands/sm.md`, `commands/po.md`, `commands/arc.md`, `commands/team.md` ganham a instrução de chamar o formulário; `commands/review.md:54` passa a resolver conflito de regra em formulário, não em texto corrido.
- Arquivamento de `v3.17` para `process-changelog-archive.md` (teto de 3 entradas).

### Verificação

Nenhuma regra nova nasceu — R22 evoluiu, e a contagem segue em **24** em `working-rules.md`, `README.md` e `agents/scrum-master.md`. Ausência de `AskUserQuestion` no frontmatter dos seis agentes reexecutada na curadoria. Bloco de evidência R19 completo na entrada `v3.20` do changelog do processo.

**Mudança de comportamento de agente/comando se aplica** — cinco arquivos de `commands/` foram tocados: só valem depois de reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

**Roteamento aberto** (fora do alcance do SM, para o `/review` seguinte): `roles/product-owner/README.md:16,115`, `roles/product-owner/templates/functional-analysis.md:38,46`, `roles/architect/README.md:48` e `commands/po.md:25` descrevem a escalação ao stakeholder sem citar R22 nem a via de mais contexto — pendente desde a `v3.6`.

---

## v3.19.0 — 2026-09-16

**Branch:** `fix/v3.19.0` a partir de `develop` (`fix/v3.18.0` já foi mesclado — PR #17 — antes desta entrega abrir; sem empilhamento). **PR** para `develop`.

**MINOR de processo.** Carrega a entrada nova [`v3.19`](roles/scrum-master/process/process-changelog.md) do changelog do processo — `vX.Y.0` (R18). Fecha o item de `RAIZ/note.md` sobre onde vivem os documentos de execução do sprint: **(1)** Review, Retrospectiva e o snapshot fechado do Sprint Backlog ganham lugar persistido em `.team-project/scrum-master/sprints/<n>/`; **(2)** o burndown do sprint é desenhado de ponta a ponta — o que mede, de onde sai o dado (Registro de transições novo no Sprint Backlog), onde persiste, modelo (`templates/burndown.md`) e regra de verificação nova (**R24**); **(3)** duas contagens de regras desatualizadas (`README.md`, `agents/scrum-master.md`) corrigidas de 23 para 24, com varredura completa da RAIZ; **(4)** contradição entre `review-contract.md` e `commands/review.md` sobre o alcance da exceção de coerência de referência cruzada do SM, resolvida a favor da leitura ampla, autorizada explicitamente pelo stakeholder nesta rodada. Ver [`v3.19` do changelog do processo](roles/scrum-master/process/process-changelog.md).

### O que entrou

- **Pasta por sprint (SM).** `.team-project/scrum-master/sprints/<n>/` — `review.md`, `retrospective.md`, `sprint-backlog-snapshot.md`, `burndown.md` — aberta no `/sm sprint plan`, fechada no `/sm sprint close`. Critério de quando usar pasta numerada em vez do padrão vivo+archive do `consumption-log` documentado em `artifact-ownership.md` §1c.
- **Burndown do sprint (R24).** Sprint Backlog ganha o "Registro de transições" (dado bruto); `sprints/<n>/burndown.md` é a série derivada; granularidade declarada (exata na abertura/fechamento, por rodada de `/sm board` nos estados intermediários).
- **Duas contagens de regras corrigidas**, com varredura completa da RAIZ por outras ocorrências.
- **`commands/review.md` alinhado a `review-contract.md`**, sob autorização explícita do stakeholder: a exceção de coerência de referência cruzada do SM vale para os quatro grupos (`agents/`, `commands/`, `.claude-plugin/`, guias de raiz), nunca para mudança de comportamento, roteiro ou regra nova.
- Arquivamento de `v3.16` para `process-changelog-archive.md` (pré-condição do teto de 3 entradas), verificado por `Compare-Object`: zero diferenças.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.19.0`. Detalhe completo (triagem, o que mudou, bloco de evidência R19, a autorização do stakeholder sobre `agents/`/`commands/`) na entrada `v3.19` do changelog do processo.

**Mudança de comportamento de agente/comando se aplica** — `agents/scrum-master.md` e `commands/review.md` foram tocados nesta entrega: só valem depois de reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

---

## v3.18.0 — 2026-09-15

**Branch:** `fix/v3.18.0` · **Base:** `fix/v3.17.0` (empilhada) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega a entrada nova [`v3.18`](roles/scrum-master/process/process-changelog.md) do changelog do processo — `vX.Y.0` (R18). Fecha as três decisões que ficaram escaladas na `v3.17` sobre o **registro de consumo do time**: **(1)** retenção — arquivar por sprint no `/sm sprint close`, mesmo padrão de R17; **(2)** granularidade — toda invocação vira linha, deixa de ser provisório; **(3)** as duas propostas de texto pronto (gravação em `commands/*`, exibição em `team-version.md`) **aplicadas**, com a restrição explícita de que a gravação só ocorre onde `.team-project/` existe — nunca no clone-fonte do plugin, onde `/review` roda. Ver [`v3.18` do changelog do processo](roles/scrum-master/process/process-changelog.md).

### O que entrou

- **Retenção do registro de consumo (SM).** `consumption-log.md` passa a arquivar por sprint fechado (`consumption-log-archive.md`, sob `## Sprint <n>`) no `/sm sprint close` — passo amarrado à cerimônia já existente, sem cerimônia nova (`workflow.md` §5e, `roles/scrum-master/README.md`, `templates/retrospective.md`). O vivo guarda o sprint corrente mais os totais acumulados.
- **Granularidade decidida.** Toda invocação de subagente de papel vira linha — com Task/História quando houver, `n/a` quando não. As duas marcações de "pendente de decisão" saem de `consumption-log.md` e `artifact-ownership.md`.
- **Gravação aplicada em `commands/sm.md`, `commands/po.md`, `commands/arc.md`, `commands/ux.md`, `commands/qa.md`, `commands/dev.md`, `commands/team.md`.** Ao subagente retornar, a sessão que orquestrou grava uma linha — só se `.team-project/scrum-master/consumption-log.md` existir. `commands/review.md` ganha nota explícita de que **nunca** grava — roda no clone-fonte, sem `.team-project/`.
- **Exibição aplicada em `team-version.md`.** Item novo `e) O que o time gastou de fato`, condicionado à existência do registro.
- Item 3 de `.team-project/note.md`/`note.md` resolvido por esta entrega — sai da fila.
- Arquivamento de `v3.15` para `process-changelog-archive.md` (pré-condição do teto de 3 entradas), verificado por `Compare-Object`: zero diferenças.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.18.0`. Detalhe completo (triagem, o que mudou, bloco de evidência R19, o texto exato aplicado) na entrada `v3.18` do changelog do processo.

**Mudança de comportamento de agente/comando se aplica** — `commands/*` e `team-version.md` foram tocados nesta entrega: só valem depois de reiniciar a sessão, e só chegam aos projetos depois de `git push` + `claude plugin marketplace update` + `claude plugin update`.

---

## v3.17.0 — 2026-09-15

**Branch:** `fix/v3.17.0` · **Base:** `fix/v3.16.0` (empilhada) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega a entrada nova [`v3.17`](roles/scrum-master/process/process-changelog.md) do changelog do processo — `vX.Y.0` (R18). Fecha os três itens de `note.md` sobre "não há contabilidade de custo do time": propriedade e modelo de um **registro de consumo** (`.team-project/scrum-master/consumption-log.md`, SM) e o gancho desse número real no ciclo de eficiência (`workflow.md` §5c, `templates/retrospective.md`) foram **aplicados**; a gravação da linha (`commands/*`) e a consulta agregada (`team-version.md`) ficam como **propostas com texto pronto**, pendentes de aprovação — os dois são do stakeholder. Duas decisões de desenho (retenção e granularidade do registro) foram **escaladas**, não decididas em silêncio. Ver [`v3.17` do changelog do processo](roles/scrum-master/process/process-changelog.md).

### O que entrou

- **Registro de consumo do time (SM).** Novo artefato de projeto — `artifact-ownership.md`, modelo em `roles/scrum-master/templates/consumption-log.md`, linha no manifesto de `/team init` (`deliverables/team-project/README.md` + `team-init.md`). Uma linha por invocação de papel, escrita por **quem orquestra** (a sessão que disparou o subagente) — nunca pelo papel, que não vê o próprio consumo.
- **Gancho no ciclo de eficiência (`workflow.md` §5c, `templates/retrospective.md`).** A pegada estática de `/review metrics` (proxy de custo do processo) e o consumo real do registro novo passam a conviver lado a lado nas fases Check/Act, **sem se somar nem se substituir** — evitando duas verdades sobre "custo".
- **Duas propostas de texto pronto, não aplicadas:** gravação da linha em `commands/*` (após cada subagente retornar) e um item novo "O que o time gastou de fato" em `team-version.md`. O item 3 de `note.md` (consulta agregada) permanece na fila — sua resolução inteira é esta segunda proposta.
- **Duas decisões escaladas ao stakeholder, não fechadas:** retenção/arquivamento do registro (cresce sem fim, sem política) e granularidade do que entra (toda invocação, ou só as ligadas a Task/História).
- Arquivamento de `v3.14` para `process-changelog-archive.md` (pré-condição do teto de 3 entradas), verificado por `Compare-Object`: zero diferenças fora do separador.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.17.0`. Detalhe completo (triagem, o que mudou, decisões escaladas, texto das propostas, bloco de evidência R19) na entrada `v3.17` do changelog do processo.

**Mudança de comportamento de agente/comando não se aplica** — nenhum `agents/`/`commands/` foi tocado; as duas propostas só valem, se aprovadas, após reiniciar a sessão.

---

## v3.16.0 — 2026-09-14

**Branch:** `fix/v3.16.0` · **Base:** `fix/v3.15.0` (empilhada) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega a entrada nova [`v3.16`](roles/scrum-master/process/process-changelog.md) do changelog do processo — por isso a numeração é `vX.Y.0` (R18), não um PATCH sobre a linha `3.15`. Duas mudanças, ambas do alcance do SM (normativos que governam todos): a tabela de custo de `workflow.md` §5c, que trazia números medidos na v3.4 e nunca remedidos, foi remedida; e R18, que descrevia um modelo de branch (`fix/`/`feat/` a partir de `main`, PR para `main`) que **nenhuma entrega real segue** desde a v3.6.0, foi realinhado à prática (`develop` como linha de integração das entregas, `main` como linha estável que a recebe por decisão do stakeholder, e o caso de branch empilhada — já com dois precedentes — passa a ter forma escrita). Ver [`v3.16` do changelog do processo](roles/scrum-master/process/process-changelog.md).

### O que entrou

- **Tabela de custo por comando remedida (`workflow.md` §5c).** Os números da v3.4 viraram folclore, como o próprio `workflow.md:251` avisava. Remedição real: SM 15,4 KB (+3%), **PO 16,7 KB (+28%, o maior salto do grupo)**, UX 11,2 KB (+2%), Arquiteto 10,4 KB (+4%), QA 11,1 KB (+11%), dev 7,1 KB (+1%) — total do grupo 66 → 71,9 KB (+9%). `/team brainstorm` (~37 → ~39 KB) e `/team cycle` (~26 → ~27 KB) remedidos junto, por derivarem dos mesmos arquivos; `/review` corrigido de ~15 para ~14 KB de base (a soma real de `commands/review.md` + `agents/scrum-master.md`). A tabela agora anexa o comando de medição e a data, para a próxima remedição ser mecânica.
- **R18 realinhada à prática de branch (SM, `working-rules.md` + `workflow.md` §5d).** O normativo dizia "a partir de `main`, PR para `main`"; toda entrega desde a `v3.6.0` (evidência: esta própria série de `CHANGELOG.md`) sai de `develop`, com PR para `develop` — e o stakeholder confirmou a prática explicitamente ao abrir esta mesma entrega. R18 passa a descrever `develop` como a linha de integração das entregas e `main` como a linha estável que a recebe por decisão do stakeholder, fora do ciclo por-entrega; cobre também o caso de **branch empilhada** (base numa entrega anterior ainda não mesclada — precedentes `v3.14.0` e esta `v3.16.0`), sem forma escrita até agora. `workflow.md` §5d (roteiro do ciclo de entrega) e o cabeçalho do ritual em `CHANGELOG.md:6-10` corrigidos junto, por coerência de referência cruzada; mesma correção em três outros pontos achados na reavaliação do conjunto — `workflow.md` §8 (linha do gate de entrega), `working-rules.md` ("Como o SM aplica"), `templates/retrospective.md` e o banner de branch do próprio `README.md`.

### Divergência registrada

A proposta de remover a seção "Evolução dos seus documentos — `/review`" dos 5 `agents/*.md` (economia de ~2,4 KB de carga fixa por papel) foi **recusada na condução do `/review`** — não pelo stakeholder, que autorizou a entrega com a recusa já dentro dela. Motivo: aquele bloco é o resultado da compressão já feita na v2.7 (`process-changelog-archive.md:1031`) e carrega duas salvaguardas ausentes de `commands/review.md:57` — "nunca escreva em `${CLAUDE_PLUGIN_ROOT}`" e "sem a RAIZ, pare e peça" — que corrigem um defeito observado em campo (`process-changelog-archive.md:869`: quatro papéis lendo o contrato da cópia instalada). Cortar reabriria esse modo de falha. Não aplicada.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.16.0`. Arquivamento de `v3.13` para `process-changelog-archive.md` (pré-condição do teto de 3 entradas — `process-changelog.md:10`) verificado por `Compare-Object` do bloco extraído contra o relocado: zero diferenças fora do separador. Detalhe completo de diffs e o bloco de evidência (R19) na entrada `v3.16` do changelog do processo.

**Mudança de comportamento de agente/comando não se aplica** — nenhum `agents/`/`commands/` foi tocado.

---

## v3.15.0 — 2026-09-14

**Branch:** `fix/v3.15.0` · **Base:** `develop` (v3.14.1) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega a entrada nova [`v3.15`](roles/scrum-master/process/process-changelog.md) do changelog do processo — por isso a numeração é `vX.Y.0` (R18), não um PATCH sobre a linha `3.14`. Aplica os achados do `/review audit` desta sessão: `/po accept` mirando Task contra R21 em dois comandos, um vão de roteamento no `review-contract.md` que não cobria por inteiro os índices transversais do SM, e resíduo de find-replace (`item`→`Task`) espalhado em quatro documentos, dos papéis SM e Arquiteto. Uma segunda rodada, a partir de um code review independente sobre o trabalho ainda não commitado, corrigiu 9 achados na própria aplicação (afirmação falsa sobre dono declarado, contagem de arquivos, evidência de arquivamento ausente, evidência de R19 não reproduzível, ponteiro de linha obsoleto, escopo subdeclarado nesta seção, dois índices transversais que não tinham fechado por inteiro, uma metade de frase residual em `commands/team.md`, e a numeração desta própria entrega — inicialmente `v3.14.2`, três partes, quando o par no changelog do processo usa `vX.Y`). Ver [`v3.15` do changelog do processo](roles/scrum-master/process/process-changelog.md).

### O que entrou

- **`/po accept` alinhado a R21 (SM, `commands/qa.md` e `commands/team.md`).** Os dois comandos indicavam `/po accept <ID>` mirando a Task, na ordem errada (antes do fechamento técnico). Corrigido para `/sm close <ID>` no veredito ✅, com o aceite da História explicado como posterior, na Sprint Review — a regra já valia desde a v3.3, só não tinha chegado aos dois comandos. `commands/team.md:70` tinha ainda a metade ⚠️/❌ da mesma frase preservando o modelo antigo ("não siga para o aceite", que sugere o aceite logo após o fechamento) — alinhada para "não siga para o fechamento".
- **Vão de alcance do `/review` fechado por inteiro (SM, `review-contract.md` + `artifact-ownership.md`).** `deliverables/implementation/02-status.md` já tinha dono (SM) declarado na matriz de propriedade, mas não aparecia na tabela de alcance do `/review`; `deliverables/README.md`, `deliverables/implementation/README.md` e `deliverables/team-project/README.md` não tinham dono declarado **em nenhum dos dois documentos**. Os quatro entraram: os três índices transversais ganharam linha própria na matriz de propriedade (`artifact-ownership.md`), e a linha do Scrum Master na tabela de alcance do `/review` passou a citá-los.
- **Resíduo de find-replace corrigido (SM + Arquiteto).** "permTask"/"é fechado" sobreviveram à varredura da v-anterior em `agents/developer.md`, `deliverables/README.md`, `deliverables/implementation/02-status.md` (SM) e `standards/implementation-quality.md` (Arquiteto, R16).

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.15.0`. `git --no-pager diff --stat` confirma **14 arquivos** no total: os 13 nossos — os citados acima, a tríade de versão (`plugin.json`, `CHANGELOG.md`, `README.md`), `roles/scrum-master/process/process-changelog.md` (este bloco) e `roles/scrum-master/process/process-changelog-archive.md` (arquivamento da entrada `v3.12`, pré-condição do teto de 3 entradas quentes — `process-changelog.md:10` — para a entrada `v3.15` caber) — mais `note.md`, modificado pelo stakeholder desde antes desta sessão e **não tocado** por nenhuma das duas rodadas desta entrega.

**Mudança de comportamento de agente/comando só entra em vigor após reiniciar a sessão.**

---

## v3.14.1 — 2026-09-12

**Branch:** `fix/v3.14.1` · **Base:** `develop` (v3.14.0) · **PR** para `develop`.

**PATCH sobre a mesma linha — sem mudança de processo.** Não carrega entrada nova de `process-changelog.md`: aplica as duas propostas de texto pronto que as entradas [`v3.12`](roles/scrum-master/process/process-changelog.md) e [`v3.13`](roles/scrum-master/process/process-changelog.md) deixaram para o stakeholder, em arquivos que são dele (`commands/` e `agents/`). O comportamento já estava desenhado e registrado na entrega anterior; o que faltava era ligá-lo aos arquivos que o Claude Code lê.

### O que entrou

- **Modo `bug <descrição>` no `/qa`.** Acionado pelo **PO**, nunca direto pelo stakeholder, com o defeito já classificado. É o **único modo do `/qa` que entra sem Task** — `<ID>` e `security <ID>` exigem uma Task, `baseline` e `audit` varrem o projeto inteiro, e nenhum deles aceitava "investigue este defeito descrito, que ainda não é Task". Era a lacuna no handoff PO→QA. Investiga e tenta reproduzir; confirmado, registra em `pending.md` com `Origem: stakeholder`; não reproduzido, reporta como suspeita — nenhuma entrada sem evidência.
- **Card do PO (`agents/product-owner.md`) alinhado ao roteiro.** `description`, lista de leitura obrigatória (inclui `.team-project/note.md` nos modos `bug` e `note`), responsabilidade nova com a classificação em três casos e a fronteira explícita (não investiga código, não confirma com evidência, não escreve no registro da QA), e `.team-project/note.md` nos arquivos que ele pode escrever — **só para remover item já tratado**.

### Decisão registrada

A `v3.14.0` deixou em aberto se o modo `/qa bug` teria ficado **redundante** depois da decisão de bifurcar o caminho do bug por origem do achado. Verificado contra os modos existentes: **não ficou**. A bifurcação manda o defeito achado pelo time seguir pelos canais que já existem — mas esses nascem dentro de uma Task (dev construindo abre 🔺 GAP; QA validando abre achado próprio). O relato do stakeholder é justamente o que chega **sem Task**, e nenhum modo o aceitava. O texto aplicado diz isso explicitamente, para os dois caminhos não se confundirem.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.14.1`. Nenhum arquivo de `roles/`, `deliverables/` ou `standards/` foi tocado — a entrega é só `commands/qa.md` e `agents/product-owner.md`, mais os três arquivos de versão.

**Mudança de comportamento de agente/comando só entra em vigor após reiniciar a sessão.**

---

## v3.14.0 — 2026-09-12

**Branch:** `fix/v3.14.0` · **Base:** `fix/v3.10.0` (branch empilhada — esta entrega depende das entradas de processo da anterior) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega as entradas [`v3.12`](roles/scrum-master/process/process-changelog.md), [`v3.13`](roles/scrum-master/process/process-changelog.md) e [`v3.14`](roles/scrum-master/process/process-changelog.md) do changelog do processo, fechadas numa sessão de `/review note` com seis itens sobre o mesmo tema: onde o projeto registra pendências e bugs, e por onde um defeito entra. A triagem levantou quatro conflitos com regra vigente e **todos foram decididos pelo stakeholder antes da aplicação** — nenhum resolvido por conta própria.

### O que entrou

- **Um registro só para pendências e bugs, distinguidos por campo.** `pending.md` continua sendo o único registro de itens abertos; a entrada ganha `Origem: time | stakeholder` e `Aguarda decisão do stakeholder: não | sim`. O pedido original era de quatro arquivos (`pendings.md`, `bugs.md` e os dois `-resolved`); a decisão foi resolver por campo, porque origem e estado são dois bits e quatro arquivos seriam quatro cargas fixas de leitura.
- **Leitura filtrada do stakeholder (§2.1 de `pending.md`).** Só as entradas que ele reportou, com a coluna "aguarda decisão dele?" — sem atravessar a lista técnica, e sem sair do mesmo arquivo.
- **Dono único da escrita preservado.** Só o QA escreve em `pending.md`; os demais papéis reportam pelos canais que já existem (🔺 GAP, achado, relato pelo PO) e o QA transcreve com evidência `arquivo:linha`. Era um dos conflitos: o pedido original abria escrita a todos os papéis.
- **Resolvido continua no `02-status.md` do SM** (R12 preservada) — o outro conflito decidido: não há arquivo de resolvidos da QA.
- **O bug entra pelo PO, com bifurcação por origem do achado.** Defeito que o **stakeholder** reporta entra pelo PO (`/po bug <relato>`), que classifica em defeito · mudança de escopo disfarçada · dúvida de uso e aciona a QA quando é defeito. Defeito que o **time** acha durante o trabalho vai direto ao registro da QA pelos canais próprios — o PO não é gargalo de achado técnico interno.
- **Fila de relatos do projeto: `.team-project/note.md`.** O stakeholder anota problemas ao longo do uso, como sintoma; **`/po note`** trata a fila inteira em lote, item a item, e remove da fila o que foi tratado — que passa a viver só no destino. Semeado pelo `/team init` e explicado no `how-to.md`, que é copiado para dentro do projeto.
- **O homônimo `note` foi tratado antes de virar defeito.** Agora há três coisas com esse nome (a fila do `/review` na raiz do plugin, a fila do projeto, e o modelo dela). Entraram na tabela de homônimos e na matriz de propriedade de `artifact-ownership.md`; as listas "Não faz" dos seis papéis e "Proibido" dos seis agentes foram lidas uma a uma procurando a palavra crua — nenhuma ocorrência, nada a corrigir. É a régua nascida da `v3.4`, quando um papel recusou o próprio modo por causa disso.
- **Nascimento dos documentos de implementação declarado.** `01-scope-and-criteria`, `02-status`, `03-code-map` e `pending` não são semeados pelo `init` — nascem quando o projeto precisa. O onboarding agora exige declará-los em `.team-project/README.md` §4 na mesma sessão em que nascem, e rastreia pendências e bugs já conhecidos.

### Pendências abertas por esta entrega

- `commands/qa.md` — o modo `/qa bug <descrição>` foi proposto pela QA **antes** da decisão de bifurcar o caminho do bug. Com achado interno indo direto ao registro por canais que já existem, o modo pode ter ficado redundante. Fica como proposta no changelog do processo (`v3.12`), para reavaliação.
- `agents/product-owner.md` — proposta de texto pronto em `v3.13`, não aplicada.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.14.0`. Detalhe completo de diffs e evidência (R19) nas entradas `v3.12`–`v3.14` do changelog do processo.

---

## v3.10.0 — 2026-09-12

**Branch:** `fix/v3.10.0` · **Base:** `main` (v3.6.0) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega as entradas [`v3.7`](roles/scrum-master/process/process-changelog-archive.md), [`v3.8`](roles/scrum-master/process/process-changelog-archive.md), [`v3.9`](roles/scrum-master/process/process-changelog.md) e [`v3.10`](roles/scrum-master/process/process-changelog.md) do changelog do processo, fechadas na mesma sessão de `/review note` a partir de um relato de campo: sessão real de uso intensivo do plugin que bateu o limite de taxa da conta Anthropic repetidas vezes (`feedback-plugin-team-consumo-sessao.md`, não versionado). A entrada [`v3.11`](roles/scrum-master/process/process-changelog.md) da mesma sessão **não** tem par aqui — é o registro de uma proposta avaliada e descartada (delegar tarefa simples de PO/SM/UX/QA ao dev em Haiku), sem mudança de nenhum documento de processo; divergência registrada conforme R18.

### O que entrou

- **Releitura incremental entre invocações do mesmo papel (R3 estendida).** Reinvocar o mesmo papel sobre o mesmo tópico agora relê só o delta desde a última leitura, não o documento inteiro.
- **Checkpoint de progresso em verificação pesada (R5 estendida).** Spike do Arquiteto e harness completo do UX salvam resultado parcial em disco a cada etapa — um corte de sessão não descarta mais o trabalho já produzido.
- **Modo "leve" de verificação (R23, nova).** Primeira entrega de uma Task paga verificação plena; follow-up pequeno pode reduzir o **escopo** verificado, nunca a evidência real nem os portões de qualidade. Arquiteto e UX definem, cada um no próprio `skills.md`, o que conta como "leve".
- **Limite de paralelismo pesado na orquestração** (`workflow.md` §7): evitar disparar 3+ papéis pesados simultâneos fora de fluxo que já prevê isso por desenho — o paralelismo intencional do `/team brainstorm` foi mantido como está.
- **Spike do Arquiteto para de travar sem relatar.** Chamada externa de spike agora exige timeout curto e backoff limitado no código; etapa que esgota tentativas fecha como "inconclusiva por causa externa" em vez de travar 600s em silêncio (`agents/architect.md`, `commands/arc.md`, `roles/architect/skills.md` §11–§13).
- **Verificação do protótipo citada no comando `/ux prototype`**, não só no roteiro do UX — exercitar com o escopo certo (R23) e gravar o parcial a cada tela (R5).
- **Retomada nativa entre invocações do mesmo papel.** `/po`, `/arc`, `/ux`, `/qa` e `/sm` agora checam, antes de abrir uma instância nova do Agent, se já existe uma thread recente do mesmo papel na sessão sobre a mesma Task/tema — e a retomam em vez de reconstruir o contexto do zero.
- **Duas correções de coerência de referência cruzada**: contagem de regras do README/`agents/scrum-master.md` (21→23) e a linha do UX em `review-contract.md`, que não citava `deliverables/prototype/` como PO e QA já citam os próprios entregáveis.

### Pendências abertas por esta entrega

Nenhuma — as duas propostas que ficaram pendentes ao fechar `v3.8`/`v3.9` (texto para `commands/ux.md` e para `agents/architect.md`/`commands/arc.md`) foram aplicadas nesta mesma entrega, a pedido explícito do stakeholder (`v3.10` do changelog do processo).

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.10.0`. Detalhe completo de diffs e evidência (R19) nas entradas `v3.7`–`v3.11` do changelog do processo (as duas primeiras já arquivadas, por teto de leitura — R17).

---

## v3.6.0 — 2026-09-10

**Branch:** `fix/v3.6.0` · **Base:** `main` (v3.4.0) · **PR** para `develop`.

**MINOR de processo, sem defeito de produto.** Carrega as entradas [`v3.5`](roles/scrum-master/process/process-changelog.md) e [`v3.6`](roles/scrum-master/process/process-changelog.md) do changelog do processo, fechadas na mesma sessão de `/review note`. Nasceu de um sintoma de campo (README desatualizado após a `v3.4.0`) e, a partir dele, endereçou mais dois itens da fila.

### O que entrou

- **Gate de fechamento de entrega ganha uma terceira checagem.** R18 já conferia `plugin.json` == topo do `CHANGELOG.md`; agora também confere o banner "Versão atual" do `README.md`. É a régua que teria pego o próprio defeito que abriu esta entrega.
- **Mensagem de bloqueio do `/review` fora do clone-fonte, simplificada.** Deixou de expor `git rev-parse`/`.claude-plugin/marketplace.json`; agora diz só "Comando não permitido nesse contexto. Entre em contato com o fornecedor do plugin." — decisão editorial do stakeholder, registrada com ressalva no changelog do processo (perde a indicação de onde rodar e o que fazer).
- **`/team update` ganha um passo novo (6 de 9)** para avaliar se uma mudança de processo do plugin invalida deliverables já escritos num projeto, e onde registrar a decisão de manter uma versão antiga (`.team-project/README.md` §7).
- **R22 — pergunta ao stakeholder ganha forma fixa.** Toda pergunta que qualquer papel escala ao stakeholder passa a trazer: por que bloqueia, cada alternativa descrita, recomendação do time (R9) e uma via fixa de pedir mais contexto antes de decidir.

### Pendências abertas por esta entrega

- Roteamento ao PO e ao Arquiteto: a convenção antiga ("até 3 opções e recomendação") ainda aparece em `roles/product-owner/README.md`, `roles/product-owner/templates/functional-analysis.md` e `roles/architect/README.md` — fora do alcance do SM, fica para o próximo `/review` de cada papel.

### Verificação

`README.md`, `.claude-plugin/plugin.json` e o topo deste changelog nomeiam `v3.6.0`; o gate novo de R18, aplicado ao estado desta entrega, passa. Detalhe completo de diffs e evidência (R19) nas entradas `v3.5`/`v3.6` do changelog do processo.

---

## v3.4.0 — 2026-09-09

**Branch:** `fix/v3.4.0` · **Base:** `main` (v3.3.0) · **PR** para `develop`.

**PATCH de comportamento com uma regra de redação nova.** Carrega a entrada `v3.4` do [changelog do processo](roles/scrum-master/process/process-changelog.md). Nasceu de um defeito visto em campo, não de planejamento.

### O defeito

`/po status` numa instalação v3.3.0 entregava a leitura de produto e **em seguida se desautorizava**: dizia que status "é tipicamente papel do Scrum Master" e oferecia ao stakeholder um `/sm status` **extinto na própria v3.3**. O papel recusava o seu modo mais usado.

A causa não era a instalação — plugin na versão certa, `.team-project/` correto. Era uma palavra: a célula "Não faz" da ficha do PO listava `status` **cru**, sem dizer qual status nem de quem era, contradizendo a célula "Responde por" da **mesma tabela**. Entre a linha que concede e a linha que proíbe, venceu a que proíbe.

### A regra que saiu disso — `artifact-ownership.md` §1b

Substantivo que nomeia **dois artefatos de donos diferentes** nunca entra cru numa lista de "Não faz" / "Proibido". Toda menção traz **qualificador + dono + verbo**. O verbo entrou depois, quando o caso do QA mostrou que dizer *qual* artefato ainda não basta: era preciso dizer se o vedado é **escrever** ou também **validar contra** — e validar contra é a frente 2 do papel.

Por que essas listas e não qualquer menção: elas são lidas como a fronteira do papel e, na prática, **vencem a linha que concede o modo** — são mais curtas, estão mais perto do fim e costumam ser a última coisa que o agente lê antes de agir. Quando o prior do domínio empurra na mesma direção (*"status é do Scrum Master"*), a palavra crua não precisa convencer: basta não contradizer.

### As cinco correções

| Arquivo | Palavra crua | Modo que ela derrubava |
|---|---|---|
| `roles/product-owner/README.md` · `agents/product-owner.md` | `status` | `/po status` — **defeito confirmado em campo** |
| `roles/quality-assurance/README.md` · `agents/quality-assurance.md` | `especificação` | frente 2 do QA, chamada "Especificação técnica" |
| `roles/developer/README.md` · `agents/developer.md` | `documentação` | relatório de entrega e 🔺 GAP, as saídas obrigatórias do dev |

Varredura completa das seis fichas e dos seis cards: SM, Arquiteto e UX estão limpos — o SM é o **controle positivo**, e é dele a forma que as outras copiaram.

### Comando novo — `/team version`

Versão instalada, o que ela trouxe, guia rápido de comandos e o que o time custa em contexto. Fica na família **meta** de `init` e `update` — fala da instalação, não do produto — e por isso não colide com a regra de que `/team` não é canal de conversa. **Não usa rede:** quem verifica se há versão nova continua sendo o `update`, e assim o `version` nunca afirma que a instalação está atualizada sem ter olhado a origem.

### Tabela de custo do §5c remedida

A remedição achou drift que ninguém tinha visto: `/sm` declarava 13 KB e pesa **15,1**; `/po` declarava 10 e pesa **13,0** — é o mandato que a v3.3 moveu entre os dois papéis e que ninguém remediu depois. Também `/team cycle` 28 → 26 e `/review` 14 → 15. Onde o delta não era derivável da própria tabela, ficou escrito que **não é** em vez de estimado.

### Ressalva de processo, registrada e não normalizada

O limite de sessão derrubou os três agentes de papel no meio da aplicação, e as fichas de PO, QA e dev foram corrigidas pela sessão principal, não pelos donos. O texto passa no critério do §1b, mas **não passou pelo papel dono**. Está escrito na entrada `v3.4` do changelog do processo, com o motivo: sem esse registro, quem lesse o diff veria três papéis "concordando" com uma correção que nenhum escreveu.

---

## v3.3.0 — 2026-09-08

**Branch:** `feat/v3.0.0` · **Base:** `main` (v2.9.0) · **PR** para `main`.

**MAJOR — redesenho do modelo de trabalho e da governança.** Carrega **quatro** entradas do [changelog do processo](roles/scrum-master/process/process-changelog.md): `v3.0` (o redesenho), `v3.1` (protótipo funcional e o nome do Sprint Backlog), `v3.2` (otimização de custo de contexto) e `v3.3` (o canal do stakeholder) — daí a entrega sair como `v3.3.0`. É a primeira entrega que **quebra vocabulário e superfície de comandos**: projetos instalados precisam de leitura antes de aplicar.

### Governança — com quem você fala

- **O canal do stakeholder é o PO.** Demanda, valor, escopo, prioridade, **prazo, plano de entrega e status** são dele. Questão técnica vai direto ao **Arquiteto**; de tela, ao **UX**. O **SM não é canal de demanda**: é **processo, organização e eficiência**, gere os **rituais do Scrum** e o `/review`, e você o encontra nos rituais, no `/sm agreement` e quando ele cobra um portão que depende de você.
- **Prazo mudou de dono — e isso corrigia uma contradição.** O processo dizia em três lugares que prazo era do SM, enquanto o PO ordenava o backlog por valor × risco e era dono das Histórias: **duas cabeças respondendo quando o valor chega**. Agora o **PO diz o que entra e quando sai** (plano de entrega, seção nova do Product Backlog); o **SM diz quanto cabe** (capacidade observada, fila, dependência, bloqueio). Na Planning: o SM facilita e apresenta a conta, o PO seleciona e corta.
- **Não existe mais broadcast.** `/team <mensagem>` e `/team agreement` — os dois comandos mais caros do time, 48 e 55 KB — **foram removidos**. `/team` passa a orquestrar o time trabalhando; mensagem solta é **roteada sem disparar agente**.
- **`/sm agreement <questão>` no lugar do acordo por broadcast**: o SM chama **só os papéis que a questão toca** (2–3, não 6), consolida uma recomendação e registra a divergência. Ele facilita **porque não é dono de requisito, desenho nem evidência** — o mesmo princípio da frente 2 do QA.
- **`/po status` no lugar de `/sm status`**, e ele **fala em Histórias**: "entregue" é História **aceita na Sprint Review**, não Task fechada nem soma de Tasks fechadas.
- **O QA roteia o achado pelo objeto da dúvida**, sem orquestrador: regra e critério ao PO, desenho e standard ao Arquiteto, tela ao UX. Quem recebe e não é dono devolve. Só o achado que ele **não consegue classificar** vai a `/sm agreement`.

### Renomeações que quebram compatibilidade *(além das da v3.0)*

| Antes | Agora |
|---|---|
| `/team <mensagem>` (broadcast dos seis) | **removido** — roteie ao dono |
| `/team agreement <questão>` | `/sm agreement <questão>`, sem broadcast |
| `/sm status` | `/po status`, em Histórias |
| `roles/scrum-master/templates/status.md` | `roles/product-owner/templates/status.md` |
| "prazo é do SM" | prazo, plano de entrega e status são do **PO** |

### Custo de contexto — o que ficou mais barato

- **Carga fixa por invocação: 63,6 KB → 59,7 KB (−6%)**, sem perder uma linha de informação. A seção "Evolução dos seus documentos" dos 5 agents era **duplicação literal** de `review-contract.md`, e o parágrafo equivalente dos 6 comandos repetia o mesmo — os dois foram reduzidos a um ponteiro e a uma linha de roteamento. O conteúdo continua inteiro no `review-contract.md`, que só é lido quando o `/review` roda.
- **A métrica de eficiência (§5c) parou de medir história fria.** Ela somava `roles/<papel>/` inteiro, e no caso do SM **50% disso é changelog arquivado** — frio por construção e crescente por decisão de R17. O SM aparecia dez vezes mais pesado que os outros por causa de história que ninguém carrega, e o ciclo PDCA apontaria sempre para o documento errado. Agora são **dois números separados**: carga fixa (paga sempre) e conjunto sob demanda (pago por leitura, sem os changelogs).
- **Custo por comando declarado em §5c**, com a distinção que faltava: `commands/<x>.md` carrega no **contexto principal**, `agents/<papel>.md` no do **subagente**. `/team <mensagem>` custa **47,9 KB** de carga fixa; `/team agreement`, 55,1 KB; um comando de papel só, 7–13 KB. E as três coisas que a carga fixa **não** mostra: o **modelo** de cada agente (`/arc` e `/ux` em Opus, `/dev` em Haiku), a **leitura em tempo de execução** (que costuma superar a carga fixa) e o **retorno das respostas** ao contexto principal num broadcast.

**Nenhum controle de qualidade foi removido.** Auditoria da entrega: 21/21 regras com forma de verificação · 0 modelos órfãos · 0 links quebrados · portões, gates, DoR/DoD, escada de falha e as seis frentes do QA inalterados.

### O que muda para quem usa o time

- **Duas unidades onde havia uma.** A **História** é a unidade de valor (dona: PO, conteúdo **só funcional** — regra, protótipo, critério de aceite); a **Task** é a unidade de trabalho, no Sprint Backlog do SM, com o **Plano de Implementação** do Arquiteto dentro dela. Toda Task pertence a exatamente uma História (**R20**). O que se chamava `item` **deixou de existir**.
- **O sprint virou caixa de tempo.** Duração e unidade de estimativa são declaradas por projeto no `.team-project/README.md` §2a e respondidas no onboarding. A Planning Meeting (`/sm sprint plan`) quebra as Histórias aprovadas em Tasks, o time estima, e a soma é cortada na **capacidade observada** — a média entregue, não o desejo. O Sprint Backlog **não cresce** depois disso.
- **O aceite mudou de alvo e de lugar** (**R21**). O `/sm close <T-ID>` passa a ser **fechamento técnico** (veredito ✅ do QA); quem diz que o valor chegou é o PO, **por História, na Sprint Review**. Consequência aceita conscientemente: **História rejeitada devolve todas as Tasks, inclusive as aprovadas pelo QA**.
- **Quatro portões de aprovação do stakeholder**, onde antes havia zero: ① SDD funcional (`00`,`01`,`02`) antes do técnico · ② SDD técnico (`03`,`04`,`05`) antes da primeira História · ③ detalhamento da História antes da Planning · ④ aceite na Sprint Review.
- **O portão ① exige protótipo funcional em HTML, navegado.** Entregável novo, do UX: HTML navegável cobrindo **todo fluxo principal de `02-flows-and-roles`**, sem build, sem servidor, sem back-end, com estados de exceção, dados plausíveis e o "fora do escopo" escrito na própria página. **Você não aprova o SDD funcional lendo — você navega**; print, gravação e apresentação não abrem o portão. Critérios em `deliverables/prototype/README.md`, modelo em `roles/user-experience/templates/functional-prototype.md`, comando `/ux prototype`.
- **O Sprint Backlog passou a se chamar Sprint Backlog no disco.** O arquivo em `.team-project/scrum-master/` era `work-board.md`; agora é `sprint-backlog.md`.
- **Três comandos novos:** `/po story <H-ID>` (escrever e detalhar História) · `/sm sprint plan|close` (abrir e encerrar sprint) · `/sm review` (Sprint Review). **`/sm review` não é `/review`** — o primeiro roda no projeto e aceita Histórias; o segundo evolui o processo do time e roda só no repositório-fonte.
- **O `/team update` passou a reconciliar o `.team-project/`** (passo 7 novo, 7 → 8 passos). Antes ele atualizava só `${CLAUDE_PLUGIN_ROOT}` e **tudo que o `init` havia instanciado derivava em silêncio** — `.team-project/how-to.md` incluído. Agora compara contra o manifesto de `deliverables/team-project/README.md` e **propõe** o delta, sem nunca apagar conteúdo do projeto sem aprovação.

### Renomeações que quebram compatibilidade

| Antes | Agora |
|---|---|
| `item` / `<ID>` | `Task` / `<T-ID>` — e `<H-ID>` para História |
| `Plano de Execução` · `templates/execution-plan.md` | `Plano de Implementação` · `templates/implementation-plan.md` |
| `/sm plan` | `/sm sprint plan` |
| `/po accept <ID>` (por item, após o QA) | `/po accept <H-ID>` (por História, na Sprint Review) |
| Quadro de trabalho · `work-board.md` | Sprint Backlog · `sprint-backlog.md` |
| Product Backlog = lista de itens | Product Backlog = **conjunto das Histórias** |

### Arquivos novos

- `roles/product-owner/templates/user-story.md` — a História em dois estados, com o portão ③
- `roles/scrum-master/templates/sprint-review.md` — registro da Review
- `roles/user-experience/templates/functional-prototype.md` — estrutura e ficha do protótipo funcional
- `deliverables/prototype/README.md` — o protótipo funcional como entregável e pré-condição do ①
- `deliverables/team-project/README.md` — manifesto do `.team-project/` e as três classes de reconciliação

### Regras

**19 → 21.** R20 (História é valor, Task é trabalho) e R21 (aceite por História, na Review) são novas; R1–R2, R4–R8 e R11–R17 foram reescritas sobre o novo modelo. R14 passa a bloquear a **primeira Planning Meeting**; R15 ganha os portões ① e ② **e a exigência de protótipo navegado no ①**.

### Como verificar

- `claude plugin details team@team` mostra **v3.3.0** e continua listando **8 comandos** (`sm po arc ux dev qa team review`) e 6 agents — após reiniciar a sessão.
- `/help` mostra os modos novos no `argument-hint` de `/sm` e `/po`.
- `grep -r "Plano de Execução" --include=*.md .` → só nos changelogs, que por R17 não se reescrevem.
- A entrada `v3.0` do changelog do processo traz o bloco de evidência exigido por R19, incluindo a checagem semântica que pegou 4 falsos positivos da substituição `item` → `Task`.

### Migração de um projeto já instalado

1. `/team update` — ele agora mostra o delta dos modelos e pede aprovação por arquivo.
2. Reiniciar a sessão.
3. `/sm onboarding` para registrar **duração do sprint** e **unidade de estimativa** no `.team-project/README.md` §2a.
4. Renomear `.team-project/scrum-master/work-board.md` para `sprint-backlog.md`.
4b. Acrescentar a seção **Plano de entrega** ao `product-backlog.md` do projeto, e parar de pedir prazo ao SM.
5. O backlog existente precisa virar Histórias (`/po story`) antes da primeira `/sm sprint plan` — Task sem História não entra no quadro (R20).
6. Se a fatia em andamento ainda não passou pelo ①, `/ux prototype` antes de o Arquiteto tocar em `03`/`04`/`05`.

---

## v2.9.0 — 2026-09-07

**Branch:** `fix/v2.9.0` · **Base:** `main` (v1.0.0) · **PR** para `main`.

Primeira entrega a chegar em `main` desde a v1.0.0. O lote **v2.8.0 nunca foi mergeado** (ver a entrada abaixo — "ainda não estava em `main`"), então este PR entrega o conteúdo das duas: v2.8.0 (comando `/review` único, `/team update`, normativo de lançamento) **e** v2.9.0 (o que vem a seguir).

> **Numeração.** O lote carrega mudança de processo até [`process-changelog.md` v2.11](roles/scrum-master/process/process-changelog.md). Por [`workflow.md` §5d](roles/scrum-master/process/workflow.md) uma entrega assim sairia como `v2.11.0`; **por decisão do stakeholder o lote permanece `v2.9.0`** — é a continuação direta da v2.8.0 (que também não seguiu a regra, pelo mesmo motivo) e ainda não havia entrega em `main` pareando com o changelog do processo. A regra §5d passa a valer para a **próxima** entrega, que já parte de um `main` versionado.

### Entregue

**1 · Pré-condição do `/review` pelo diretório atual** *(commit `6bf8f7c`)*

- `/review` descobre o repositório-fonte por `git rev-parse --show-toplevel` (→ **RAIZ**), não por `${CLAUDE_PLUGIN_ROOT}` — que no Windows nunca aponta para o working tree e é sempre a cópia instalada descartável.

**2 · Modelo RAIZ + R19 + extração do modo `update`** *(process-changelog v2.10 · commit `450adce`)*

- **`review-contract.md` e os 5 agents que rodam `/review`** passam a escrever na **RAIZ recebida**, nunca em `${CLAUDE_PLUGIN_ROOT}`. O contrato mandava registrar o changelog do processo na cópia instalada, que o próximo `claude plugin update` sobrescreve.
- **Nova regra R18 → R19** ("O `/review` produz evidência do que aplicou"): quinto passo no contrato, bloco `### Evidência` no template `process-change.md`, indicador em `working-rules.md`. Entrada de changelog sem bloco de evidência não fecha o `/review`.
- **`## Modo update` extraído** de `commands/team.md` para `team-update.md` (lido só nesse modo) — mesmo movimento que a v2.7 fez com `team-init.md`. `commands/team.md` 125 → 111 linhas.
- Correções de coerência: `agents/scrum-master.md` "17 regras" → 18 → 19; `argument-hint` do `/team` com `plan/build/qa`; linha de R18 na `retrospective.md`; `/team update` no template de contexto; "sete documentos de conteúdo" no índice do SDD. `process-changelog.md` v2.7 rearquivada.

**3 · Guias de raiz ganham dono; roteiro de instalação endurecido** *(process-changelog v2.11 · commit `033dddb`)*

- **`artifact-ownership.md`** ganha linha para os guias e rituais de raiz (`README.md`, `how-to.md`, `replicate-in-new-project.md`, `review-contract.md`, `team-init.md`, `team-update.md`): dono **stakeholder**, com curadoria de referência cruzada pelo SM. Eram os únicos arquivos do plugin sem dono declarado.
- **`how-to.md` §"Instalar em um projeto" reescrito em 5 passos** a partir de um relato de campo (instalação Windows que falhou em silêncio): URL `.git` completa obrigatória, bloco esperado do `.claude/settings.json`, verificação de escopo *project* × *user*, reinício como passo verificável, e a afirmação de que o projeto-alvo não precisa ser repo git. Nova subseção **"Windows e múltiplos perfis"** (um `CLAUDE_CONFIG_DIR` por vez, caixa da letra do drive, `git clone` no PS 5.1, `plugin list` duplicado — os três últimos marcados como contorno de bug externo).
- **R19 ganha checagem semântica**: `grep` zerado prova que a string sumiu, não que o sentido fechou — a classe "substituição de padrão" passa a exigir ler cada ocorrência nova no contexto (contagem enumerada, lista adjacente, total citado noutro documento). A própria v2.10 seria pega hoje.
- Resíduo da v2.10 fechado: "cinco passos" com enumeração de quatro em três resumos; linha de R19 na retrospectiva; `team-update.md` no índice do `README`; ponteiro de `workflow.md` §5d.

**Changelog do processo:** entradas `v2.9`, `v2.10` e `v2.11` no arquivo vivo; `v2.7` e `v2.8` arquivadas (teto de 3 — R17).

### Verificação

- `claude plugin validate . --strict` deve passar.
- `.claude-plugin/plugin.json` `version` == a versão da entrada do topo deste arquivo (`2.9.0`) — R18.
- `claude plugin details team@team` continua listando **8 comandos** (`sm po arc ux dev qa team review`) e 6 agents — após reiniciar a sessão.
- `git grep -n 'CLAUDE_PLUGIN_ROOT.*review-contract'` em `agents/` retorna **zero** — os 5 agents leem o contrato da RAIZ.
- Toda entrada nova de `process-changelog.md` (v2.9, v2.10, v2.11) tem par nesta entrada; a divergência de numeração está declarada acima — R18.
- `/team update` numa instalação `v1.0.0`: o bump `1.0.0` → `2.9.0` dispara a atualização.

### Proposto ao stakeholder (não aplicado — `commands/` e os guias de raiz são seus)

- `commands/team.md` modo `cycle`: nota de que a numeração 0–6 é índice local, para não colidir com a numeração global de `workflow.md` §2 *(herdado da v2.8.0, ainda aberto)*.
- Extrair `## Modo update` … **feito** nesta entrega; extrair blocos frios análogos de outros `commands/*` fica para uma `/review metrics` futura.

---

## v2.8.0 — 2026-09-06

**Branch:** `fix/v2.8.0` · **Base:** `main` (v1.0.0) · **PR** para `main`.

Primeira entrega versionada. Introduz o versionamento de entregas, consolida a centralização da evolução do processo, e traz o modo `/team update` com o normativo do processo de lançamento. Usuários com o plugin já instalado atualizam por `claude plugin marketplace update team` + `claude plugin update team@team` (o bump `1.0.0` → `2.8.0` dispara a atualização); da v2.8.0 em diante, **`/team update`** faz isso.

> Esta entrega carrega mudança de processo até [`process-changelog.md` v2.9](roles/scrum-master/process/process-changelog.md). Pela regra de numeração de [`workflow.md` §5d](roles/scrum-master/process/workflow.md) uma entrega assim sairia como `v2.9.0`; por decisão do stakeholder o lote permanece **v2.8.0** (a v2.8.0 é a primeira entrega e ainda não estava em `main`) — a regra §5d passa a valer a partir da próxima entrega.

### Entregue

**1 · Comando `/review` único + versionamento de entregas** *(process-changelog v2.7–v2.8)*

- **Comando `/review` único** para evolução do processo do time — substitui os cinco modos `review` de papel (`/sm review`, `/arc review`, `/po review`, `/ux review`, `/qa review`). Triagem e curadoria no Scrum Master; a edição de cada documento continua sendo do papel dono (invariante de dono único preservado).
- **Guarda de repositório-fonte** — `/review` recusa rodar contra a cópia instalada num projeto, que o `claude plugin update` sobrescreve.
- **`note.md`** vira a fila de entrada do `/review` (sintoma → triagem → roteamento pelo SM).
- **`review-contract.md`** passa a ser o contrato do `/review`, com a tabela de alcance por papel centralizada.
- Modo `review` removido de `commands/{sm,po,arc,ux,qa,dev}.md` e `agents/*.md`; referências a `/<papel> review` reapontadas em todo o plugin. Contagem de comandos **7 → 8**.
- **`replicate-in-new-project.md`:** deduplicação do bloco de instalação (fonte única: `how-to.md`) e da árvore `.team-project/` (fonte única: `roles/scrum-master/templates/project-context.md`).
- **Versionamento de entregas** — este `CHANGELOG.md`, a linha de versão no `README.md` e `.claude-plugin/plugin.json` em `2.8.0`.

**2 · Modo `/team update` — autoatualização do plugin**

- Novo modo de `/team`, rodado a partir de um projeto onde o time está **instalado** (o oposto do `/review`, que só roda no repositório-fonte). Compara a `version` instalada com a do `main` da origem canônica (`https://github.com/wtlmarco/scrum-team-plugin`), mostra o CHANGELOG do delta e, após confirmação, aplica `claude plugin marketplace update team` + `claude plugin update team@team`. Guarda: recusa se `${CLAUDE_PLUGIN_ROOT}/.git/` existir. Reiniciar a sessão continua manual.
- `commands/team.md`: `argument-hint` ganha `update`; nova seção `## Modo update` (sete passos: guarda · versão instalada · origem registrada · versão corrente · comparação semver · aplicação · fecho).
- `how-to.md`: bloco "Manter atualizado" reescrito em torno de `/team update`, com os comandos nativos mantidos como alternativa manual; linha `/team` da tabela de comandos ganha `update`.
- `README.md`: assinatura de `/team` e seção "Como o time é carregado" atualizadas.
- Origem: item da fila **Abertas** de [`note.md`](note.md), triado pelo `/review` — consumido.

**3 · Processo de atualização e lançamento ganha normativo** *(process-changelog v2.9)*

- **Nova `workflow.md` §5d "Atualização e lançamento do plugin"** — distingue os dois registros (`process-changelog.md` `vX.Y` × este `CHANGELOG.md` `vMAJOR.MINOR.PATCH`), descreve o ciclo de entrega (branch → PR → bump → entrada → `/team update`) e a regra de numeração.
- **Nova regra R18** ("Entrega do plugin é ramificada, versionada e registrada") em `working-rules.md`, com verificação por `git log main` + `CHANGELOG.md` + `plugin.json`.
- **`artifact-ownership.md`**: `CHANGELOG.md` (raiz) e o processo de lançamento passam a ter dono declarado — **stakeholder**; o SM reconcilia na curadoria do `/review`.
- Nova cerimônia "Lançamento de entrega" (`workflow.md` §5) e novo gate no merge do PR (`workflow.md` §8).
- Correções de coerência arrastadas junto: comando fantasma da retrospectiva (`/sm impact retro` → `/sm close`), numeração de ciclo colidente em `workflow.md` §4a, "7 comandos" → "8" em `replicate-in-new-project.md`, "cerimônia" e `/review note` no roteiro do SM, "17 regras" → "18" no `README.md`.

**Changelog do processo:** entradas `v2.7`, `v2.8` e `v2.9`; `v2.4`, `v2.5` e `v2.6` arquivadas (teto de 3 — R17).

### Verificação

- `claude plugin validate . --strict` deve passar.
- `claude plugin details team@team` deve listar **8 comandos** (`sm po arc ux dev qa team review`) e 6 agents — `update` é modo de `/team`, não comando novo — após reiniciar a sessão.
- `/team update` numa instalação desatualizada: detecta o delta, mostra o CHANGELOG, aplica após confirmação. Numa instalação em dia: responde "já está na versão mais recente". No repositório-fonte: recusa com a mensagem de `git pull`.
- `.claude-plugin/plugin.json` `version` == a versão da entrada do topo deste arquivo (`2.8.0`) — R18.

### Proposto ao stakeholder (não aplicado — `commands/` e `agents/` são seus)

- `commands/team.md` modo `cycle`: nota de que a numeração 0–6 é índice local, para não colidir com a numeração global de `workflow.md` §2.
- `commands/sm.md`: o resumo dos modos de `/review` passa a incluir `note`.
- `agents/scrum-master.md`: "17 regras / R13-R17" → "18 / R13-R18"; a lista de modos auxiliares de `/review` inclui `note`.
- Para um `/review note` futuro: os modos parciais `plan`/`build`/`qa` de `/team` estão fora do `argument-hint` do comando.
