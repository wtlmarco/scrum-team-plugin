# Plano v3.80.0 — a fila sem parada evitável

> Origem: análise do sprint 9 do garden em 19/12/2026, com 11 Tasks 🔴 ao mesmo tempo. Fontes: `kanban.md` (Bloqueios),
> `run-log.md`, `sprint-backlog.md`, os planos e `architect/decisions/S9.md` do sprint, e o `git log` da `feat/sprint-9`.
> Decisões do stakeholder em 19/12/2026 (formulário): D1–D6 na §7, todas nas recomendadas. **Plano fechado; falta implementar.**

## 1. O problema em uma frase

Das 11 paradas, só uma esperava outra Task. As outras 10 esperavam um passo que **o time já sabia antes de começar**: a
exceção da régua que o Arquiteto tinha previsto, ou um plano que a versão nova do plugin passou a recusar. O run só
descobre isso no meio da Task. Enquanto isso, a fila segue e deixa mais Tasks pela metade.

## 2. O que aconteceu (com prova)

| Grupo | Tasks | O que travou | Prova |
|---|---|---|---|
| Dependência fora da fila | T-162 | O plano diz que o carregador "nasce na T-155", mas o cartão só cita a T-143. O `next` respeita a coluna, só que a coluna estava errada. O dev começou, parou no passo 0 e o GAP foi ao Arquiteto. | `plan/T-162…md:35,43-45` (o Arquiteto registra a lição como **plugin**); `sprint-backlog.md:154`; run-log 18/12 23:34 |
| Exceção prevista e não registrada | T-151, T-173, T-175, T-180, T-182, T-183, T-199, T-202 | O `verify full` reprova a Q1 ou a Q27 numa aresta ou ciclo que **não é novo**. O Arquiteto decide que vira exceção do DT e manda "a sessão ou o SM rodar o `quality.ps1 -Debt`". O run não tem passo para isso, então o GAP volta ao Arquiteto. | D-15, D-21 e D-23 com **Origem: previsão**; D-24 com **Origem: processo**; a T-172 levou 9 GAPs ao Arquiteto entre 15/12 06:30 e 18/12 21:53 (run-log, linhas 103–163); a T-151 levou 3 em 6 minutos (18/12 23:24–23:30) |
| Plano velho depois do update | T-147, T-150 | O plano escrito sob a 3.78.1 manda `git checkout --` (D-18). A v3.79.0 recusa isso no `start` (exit 2), e o Arquiteto precisa reescrever. | Bloqueios 9 e 10 (18/12); `run.ps1:2241-2251` reabre o 🔴 na versão nova, mas não confere os 82 planos 🟦 |
| Efeito em cadeia | — | Cada 🔴 sai da fila (`run.ps1:2398`) e o `next` abre a Task seguinte. Cada uma que para deixa um commit "(checkpoint, sem fechar)". O resíduo de uma delas é o que travou a T-147 (D-18). | 12 dos últimos 15 commits da `feat/sprint-9` são checkpoint |

## 3. Onde cada protocolo falhou

| Passagem | Protocolo hoje | Brecha |
|---|---|---|
| Plano → quadro | `plan.ps1` regra 38: o `split-by` exige a Task em **Depende de:** (`plan.ps1:328`) | o pré-requisito da §3 que "nasce na T-n" não passa por conferência nenhuma |
| Plano → régua | a §2a declara `split`, `split-by` e `debt` para o arquivo grande (regra 38) | a aresta ou o ciclo que a Task **leva** de um arquivo a outro (movimento, divisão, sub-ciclo) não tem onde ser declarada; a régua só a vê no `verify full` |
| Decisão do GAP → execução | a decisão fica no plano (R9) e o dev a segue | decisão cuja ação **não é do dev** (o `-Debt`, que é "só do script", `artifact-ownership.md:26`) não tem executor no run |
| Versão nova → planos | o `next` reabre o 🔴 uma vez (v3.68.2) e o `start` confere o plano | os planos 🟦 só são conferidos um a um, quando a Task começa |
| 🔴 → fila | a fila segue nas independentes (v3.53.6) | a mesma causa trava Task atrás de Task, e ninguém pergunta uma vez só |

## 4. Os quatro ajustes

### Ajuste 1 — A dependência do plano vai para a fila

**Garante:** toda Task que o plano cita como origem de um pré-requisito está em **Depende de:** no quadro antes de o dev
começar.

**Mudanças:**
1. Regra 42 do `plan.ps1`: lê a tabela da §3. Uma linha com `T-<nnn>` na coluna **Saída real** ou **Atende ao plano?**
   (o "ausente hoje, nasce na T-155", o "sim, depois da T-155") **e** essa Task ainda aberta no quadro exige a
   Task em **Depende de:** da Task do plano. Sem isso, o plano reprova com a mesma saída da regra 38: dentro da História,
   a sessão acerta o quadro; fora dela, o Arquiteto pede ao PO (D1).
2. Vale também para os planos **em lote** (v3.76.0). É lá que mais acontece, porque o plano é escrito antes de a Task
   citada existir no disco.
3. O `implementation-plan.md` diz na §3: o pré-requisito que outra Task cria entra em **Depende de:**, e não só na tabela.

### Ajuste 2 — A exceção prevista é registrada antes de a Task começar

**Garante:** a Task não chega ao `verify full` com uma reprovação que o plano já previa como exceção.

**Mudanças:**
1. Seção nova na §2a do plano, `### Exceções da régua`, uma linha por exceção:
   `- exceção: DT-<nnn> · Q<nn> · <aresta 'a → b' | ciclo 'a ↔ b'> — D-<k>`.
   Regra 43 do `plan.ps1`: o DT precisa estar em `## Débito técnico` do Product Backlog, porque a linha do DT é do PO. A
   D-<k> citada precisa existir. A chave tem a forma que o `quality.ps1 -Debt` aceita.
2. O `run.ps1 start` grava essas exceções **pelo script**, antes do dev: chama o `quality.ps1 -Debt` uma vez por linha
   (D2). Exceção já gravada é pulada. Não é preciso apagar o `quality.json`: desde a v3.77.2, o `verify` não reaproveita a
   medida feita contra uma régua que mudou (`verify.ps1:1183`). O run-log registra "exceção prevista gravada: DT · Q · chave — D-<k>".
3. **A decisão de GAP com a mesma forma** (`**Decisão do GAP …:**` com linhas `- exceção:`) entra pelo mesmo caminho. O
   `done`, ao levar o GAP ao Arquiteto, confere se o plano voltou com linhas `- exceção:` novas. Se voltou, o `next`
   seguinte as grava e manda o dev rodar o `verify full`, sem novo GAP. Assim acaba o ciclo "Arquiteto decide, ninguém
   executa, volta ao Arquiteto".
4. **Sub-ciclo de ciclo já excetuado (Q27, D3):** a régua casa o ciclo pelo texto exato. Quando uma Task tira um nó do
   ciclo do DT-005 (a T-150 tirou a Composição), o que sobra reprova a Task seguinte como se fosse novo (D-24, que travou
   a T-183, a T-199 e a T-202). Com a D3 aprovada, a régua aceita o ciclo cujos nós estão todos num ciclo já excetuado,
   sob o mesmo DT, e o close lista isso para o QA.
5. O `implementation-plan.md` e o `architect.md`: aresta ou ciclo que a Task **leva** de um arquivo a outro (movimento,
   divisão, entidade que muda de pasta) é declarado em `### Exceções da régua`, nunca deixado para o GAP.

### Ajuste 3 — Plano conferido de novo quando o plugin muda de versão

**Garante:** a Task não começa com um plano que a versão instalada já recusa.

**Mudanças:**
1. No `next`, junto da reabertura dos 🔴 por versão nova: na primeira chamada numa versão nova, os planos ⬜/🟦 que
   ainda não começaram passam pelo que o `start` desta versão recusa (`Get-StartRefusals`): comando que o run nunca libera,
   comando negado pelo stakeholder, dependência (regra 42) e exceção (regra 43). Só pelo script, sem agente. O estado vai
   para `handoff/S<n>-planos-v<versão>.json`, e a lista para o `.md` ao lado. Depois disso, só os recusados se conferem de novo.
2. Só dependência → a sessão acerta **Depende de** (D1), sem agente. Outra recusa → o Arquiteto corrige todos **num
   pedido só**, com o motivo de cada um (D4). A mesma recusa depois da volta → 🔴 causa `repeated` (degrau 1).
3. O `team-update.md` §9 diz que o primeiro `next` da versão nova confere os planos que ainda não começaram.

**Mudança de desenho na implementação (19/12):** o plano dizia rodar o `plan.ps1` inteiro em todos os planos. No garden
(82 planos) isso levou 176 s, e 59 planos reprovaram na regra 28 (ficha), por causa anterior à versão e que não para o
dev. A conferência ficou só no que o `start` recusa: 82 planos em 4 s, 11 recusados, todos por dependência. O plano acima
do teto também fica fora: o `next` já o divide antes do `start` (v3.75.0).

### Ajuste 4 — A mesma causa para a fila e pergunta uma vez

**Garante:** quando várias Tasks param pelo mesmo motivo, a fila não abre outra Task pela metade.

**Mudanças:**
1. O `mark.ps1 -To blocked` grava, além da causa, uma **classe** derivada pelo script, nunca escrita pelo agente: a regra
   da régua (`régua:Q1`, `régua:Q27`), `comando-recusado`, `dependência:T-<nnn>`, `alvo` ou `outro`.
2. Antes de abrir uma Task nova (🟦 → 🟨), o `next` conta os 🔴 abertos por classe. Com **2 ou mais** na mesma classe
   (D5), não abre a Task nova. Leva **uma** pendência pela porta única (`impasse.ps1 ladder`), com as Tasks, a classe e
   o que destrava todas de uma vez. As classes `dependência:*` e `alvo` não contam: são esperas previstas, que já têm
   caminho próprio.
3. A Task que já está em construção ou em QA continua, porque não deixa resíduo novo.
4. Com os ajustes 2 e 3, essa parada deve ser rara. Ela é a rede para a causa que nenhum ajuste previu.

**Na implementação (19/12):** a classe não se grava no `mark.ps1`. O `next` a deriva do motivo gravado em Bloqueios
(`Get-BlockClass`), e assim vale também para os 🔴 que já existem. Na 1ª vez da mesma classe com as mesmas Tasks, a parada
vai ao degrau 1 (PO + Arquiteto, uma instância para todas). Na 2ª, vai à porta única. Estado em `handoff/S<n>-mesma-causa.json`.

## 5. O que fica como está, e por quê

- **A fila segue nas Tasks independentes** quando há um 🔴 só, ou 🔴 de classes diferentes. A v3.53.6 tem motivo: o
  alvo fora do ar não deve parar o sprint.
- **A exceção continua presa a um DT do PO.** O ajuste 2 só muda **quem executa** e **quando**: o script, antes do dev.
  O Arquiteto continua sem poder criar DT.
- **O `start` continua conferindo o plano** (v3.79.0). O ajuste 3 só antecipa a conferência para todos de uma vez.
- **A régua continua reprovando a aresta nova de verdade.** A D-1 (a aresta nova se corrige na Task) não muda.

## 6. Remediação no garden (S9)

1. As 8 Tasks da régua: gravar as exceções já decididas nas D-15, D-21, D-23 e D-24 com `quality.ps1 -Debt` e apagar
   `verify/9/<T>/quality.json`. É decisão do stakeholder (pela sessão). Na v3.80.0 isso passa a ser feito pelo `start`.
2. T-162: a sessão acrescenta a T-155 em **Depende de:** no quadro. A Task sai de 🔴 quando a T-155 fechar.
3. T-147 e T-150: o Arquiteto reescreve o plano sem `git checkout --`. Com o ajuste 3, isso já sai no lote.
4. Os 12 commits de checkpoint vão ao `plugin-report.md` do sprint, como evidência do ajuste 4.

## 7. Decisões do stakeholder (19/12/2026)

| # | Decisão |
|---|---|
| D1 | Dependência que só aparece na §3: **o `plan.ps1` reprova** e a sessão acerta o quadro, igual à regra 38. O `next` não grava sozinho. |
| D2 | A exceção prevista é gravada **pelo script** (`run.ps1 start`), depois de conferir o DT do PO, a D-<k> e a forma da chave. Sem agente. |
| D3 | Sub-ciclo de ciclo já excetuado **passa sob o mesmo DT** e entra na lista do close para o QA. |
| D4 | Plano 🟦 reprovado na versão nova **volta ao Arquiteto em lote**, num pedido só. |
| D5 | **2** 🔴 abertos da mesma classe impedem o 🟦 → 🟨 (`dependência:*` e `alvo` não contam). |
| D6 | **Uma versão só**, a v3.80.0. |

## 8. Testes (fixtures neutras, sem nada do garden)

- **Ajuste 1:** §3 com "nasce na T-2", com a T-2 aberta e fora de **Depende de:**, reprova. Com a T-2 em **Depende de:**,
  passa. Com a T-2 ✅, passa. No lote, a regra vale para cada plano.
- **Ajuste 2:** `- exceção:` com DT ausente do Product Backlog reprova. D-<k> inexistente reprova. Chave malformada
  reprova. O `start` grava as exceções e pula a já gravada. A decisão de GAP com `- exceção:` nova é gravada no `next` sem
  novo GAP. A Q27 aceita o sub-ciclo de um ciclo excetuado e reprova o ciclo com um nó novo.
- **Ajuste 3:** versão nova com dois 🟦, um que passa e outro com `git checkout --`: só o segundo volta, num pedido só. A
  conferência roda uma vez por versão.
- **Ajuste 4:** dois 🔴 `régua:Q1` impedem o 🟦 → 🟨 e abrem uma pendência. Dois 🔴 `dependência:*` não impedem. Um 🔴
  `régua:Q1` mais um `comando-recusado` não impedem. A Task em 🟨 segue.
- Suítes pelo `run-all-tests.ps1 -Full -Detach` / `-Wait`, com o C3.

## 9. Riscos

- **O ajuste 2 abre um caminho para afrouxar a régua.** A trava é o DT, que é do PO. Mesmo assim, o close deve listar ao
  QA as exceções gravadas pela Task, com a D-<k> de cada uma, para que a revisão do sprint veja o que entrou.
- **A regra 42 depende do texto da §3.** Uma Task citada em prosa, fora da tabela, escapa. Fica como recomendação no
  `implementation-plan.md`, sem conferência.
- **O ajuste 3 custa um pedido grande ao Arquiteto** logo depois de um update que muda regra de plano. É o mesmo custo de
  hoje, só que concentrado, e o lote é mais barato que um GAP por Task.
- **A classe do ajuste 4 vem do motivo do `done`.** Uma reprovação nova, sem classe conhecida, cai em `outro` e não para
  a fila. É o comportamento de hoje.
