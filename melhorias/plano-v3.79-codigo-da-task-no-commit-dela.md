# Plano v3.79.0 — os contratos de entrada e saída do código da Task

> Origem: bloqueio da T-147 no sprint 9 do garden (16/12/2026), rastreado até 13/12 pelos registros das sessões, o
> run-log, o `T-147-bloqueio.json` e o `git log`.
> Decisões do stakeholder em 18/12/2026 (formulário): D1–D7 na §7. **Plano fechado; falta a ordem de implementar.**

## 1. O problema em uma frase

Cada etapa da Task tem protocolo de entrada e saída, mas vários deles **veem o problema e só avisam**, e nenhum diz o
que precisa ser verdade na passagem para a etapa seguinte. Uma brecha na saída de uma etapa vira a entrada da próxima.

## 2. O que aconteceu (com prova)

| Quando | O quê | Prova |
|---|---|---|
| 13/12 05:48 | A T-142a fecha. Uma conferência de contabilidade do quadro reprova (o R24: "Registro sem a linha → 🟦", de Task nascida da divisão). O `done` cai no ramo "o -Apply gravou, mas o -Post não confirmou", que **sai sem commit**. A Task fica ✅ com o código só no disco. | transcrição `agent-ab808c67…`; `git log --all --grep T-142a` vazio |
| 13/12 | A T-142b passa pelo mesmo ramo. A funcionalidade inteira dela (aviso "Transformando...") fica sem commit. | transcrição `agent-a4493b7f…` |
| 13–16/12 | Cada `start` diz "sobra sem dono" (o dono está ✅, então não conta como "aberta") e cada commit diz "fora do escopo, ficou fora". É só aviso. | run-log; transcrições (T-125, T-143, T-144, T-178) |
| 15/12 06:14 | O `start` de outra Task faz checkpoint do pendente "em nome" de Tasks abertas que o listam no plano: o código da T-142a entra em **`T-207 (checkpoint)`**, e a T-207 nunca começou. | `a231ff6` |
| 16/12 10:16–11:20 | A T-146 move pastas com um script. O plano lista 3 arquivos, e o commit final leva **2**. As telas movidas ficam soltas. | `81a5afb` |
| 16/12 11:22–23 | No `start` da T-147, as telas movidas pela T-146 viram **checkpoint da T-187 e da T-204** (🟦, nunca começadas). O resto vira "sobra sem dono", e o dev é disparado. | `355cba5`, `4d1f426`; run-log |
| 16/12 11:25 | O dev da T-147 para: o trecho da T-142a está dentro da pasta que ele vai mover. | `delivery/T-147.md` |
| 16/12 ~11:27 | O Arquiteto decide a D-18 e manda `git checkout --` no arquivo alheio, comando destrutivo que a guarda (G14) nega no run. O `plan.ps1` só confere a seção `### Comandos da Task`. | `plan/T-147-…md:61` |
| 16/12 ~11:29 | O dev novo para no `checkout` com um 2º 🔺 GAP, sem contornar a guarda. O executor encerra sem rodar o `done`. | transcrição `agent-a3adfa42…` |
| 16/12 11:31 | O executor novo, que não viu a volta do dev, roda `done -Result ok`. O `done` não lê o relatório e trata o caso como **prova não rodada**: manda ao operator. | `T-147-bloqueio.json` |
| 16/12 11:32–12:10 | O operator roda a suíte inteira (1914 s) numa árvore intocada e uma mutação impossível. Sai "a mesma reprovação" e vai ao Arquiteto com a pergunta errada. A sessão resume como "a mutação reprovou", e não foi isso. | `operator/9/T-147*`; run-log 12:10 |

## 3. Onde cada protocolo falhou

| Passagem | Protocolo hoje | Brecha |
|---|---|---|
| Saída da Task (`done` → `close` → commit) | confere quadro, provas e Registro | o commit é o **último** passo do caminho feliz: qualquer desvio depois do ✅ sai sem commit, e isso não fica gravado |
| Saída da Task (o que entra no commit) | **Arquivos tocados:** do plano | movimento por ferramenta muda arquivos que ninguém lista, e o retrato do que já estava solto (`alheios.json`) não é usado |
| Entrada da Task (`start`) | vê o pendente | **só avisa**; o dono é adivinhado pelo plano, até Task que nunca começou; Task ✅ não conta como dona |
| Saída do Arquiteto (`plan.ps1`) | comandos de `### Comandos da Task` pela G14 | a decisão de GAP manda comando sem passar pela guarda |
| Entrada do `done` (executor → `done`) | confere as provas | o resultado vem da **palavra do executor**; o relatório do dev não é lido |
| Saída do dev | G14, relatório | **funcionou**: a guarda barrou, o dev parou e explicou |

Os dois padrões que se repetem: **detectar e só avisar**, e **confiar na palavra de quem entrega**.

## 4. Os quatro contratos

Cada contrato diz o que a etapa garante ao sair e o que a seguinte confere ao entrar. Quem confere é o script, nunca o
agente. Contrato descumprido **barra** e leva a quem resolve. Não existe "aviso" no lugar de um contrato.

### Contrato 1 — Saída da Task: o código dela está guardado com o nome dela

**Garante:** Task ✅ ⇒ existe um commit `<ID>: <título>` (ou `<ID> (complemento): …`) com tudo o que a Task mudou.
**O que entra no commit (D1):** o escopo do plano (**Arquivos tocados:**, a pasta do **Movimento:**, os testes de
mutação e os stubs da margem) **mais tudo o que está pendente e não estava no retrato do início** (`alheios.json`) com o
mesmo conteúdo. Ficam de fora `.team-project/`, `treeIgnore` e o documento de desenho (`docs/`), que o Arquiteto
consolida no sprint. O R4 continua apontando ao QA o que ficou fora da lista, mas o arquivo vai no commit certo.

**Mudanças:**
1. `done`: o commit vem **logo depois do `-Apply` que gravou o ✅**, antes de olhar o `-Post`. O ramo "-Post não
   confirmou" continua pedindo o conserto do Registro, já com o commit feito. O R24 segue conferindo: é contabilidade e
   não impede guardar o código.
2. O resultado do commit vai **sempre** ao run-log.
3. Commit que falha com código a guardar grava `handoff/<ID>-uncommitted.json`, e o `next` seguinte repete o commit pelo
   script, sem agente. Se falhar de novo, segue a rota de ambiente que já existe.
4. `Save-TaskCommit` e `Save-TaskCheckpoint` usam a mesma regra de "o que entra" (uma função só).

### Contrato 2 — Entrada da Task: a área dela está limpa, ou a sobra tem dono

**Garante:** quando o dev começa, nada pendente de outra Task está na área que ele vai mexer.
**Área da Task:** **Arquivos tocados:** mais as pastas de **Movimento:** (D2: `**Movimento:** \`<origem>/\` →
\`<destino>/\``, uma por linha, lida como prefixo pelo `Get-PlanScope`; vale também para a guarda de edição G9 e para o
R4).

**Quem é dono de um pendente** (uma função só, `Resolve-PendingOwner`, na ordem):
1. **Task aberta que já começou** (tem `alheios.json`) e lista o arquivo → checkpoint dela (como hoje, só que **Task
   🟦 nunca começada não é mais dona**);
2. **Task ✅ do sprint** que lista o arquivo, e o arquivo mudou depois do fechamento dela → commit
   `<ID> (complemento): <título>`, pelo script;
3. mais de um candidato, ou nenhum → **sobra sem dono**.

**Sobra sem dono fora da área da Task:** segue como hoje (aviso e run-log, uma vez por Task).
**Sobra sem dono dentro da área da Task (D3, escada de responsabilidade):**
1. o `start` **não dispara o dev**. A Task espera, e a fila segue nas independentes;
2. **degrau 0, o Scrum Master** (`/sm`, o dono da fila e do processo) recebe a lista e decide: dar a sobra a uma Task
   (commit de complemento ou checkpoint em nome dela), guardar como `chore: pendência sem dono` ou declarar em
   `treeIgnore`. **Descartar não é decisão dele**: apagar trabalho é destrutivo e sobe;
3. se o SM não fecha → **degrau 1, PO + Arquiteto** (`mark.ps1 -To blocked -Cause outside`, o caminho que já existe);
4. se o par não fecha → **o stakeholder**, pela porta única (`impasse.ps1 ladder`), com as opções e o que cada uma faz
   com o código.

**Como ficou na implementação:** sem causa nova na matriz. O start grava `handoff/<ID>-sobra.json` e sai com `⏸ sobra na área → SM`
(como o `⏸ replanejar`); o `next` dispara o SM uma vez; o SM grava a decisão com `run.ps1 leftover -Task <ID> -Owner <T-ID | chore>`;
se a sobra segue no `next` seguinte, a Task vai a 🔴 com a causa `outside` que já existe (degrau 1 → ladder).

### Contrato 3 — Saída do Arquiteto: todo comando que o plano manda passa pela guarda do dev

**Garante:** o dev nunca recebe uma ordem que a G14 vai negar.

**Mudanças:**
1. O `plan.ps1` confere com `Get-ForbiddenCommandReason` (a mesma função do `run.ps1 allow`) e com a leitura da G14
   todo comando que o plano **manda rodar**: `### Comandos da Task`, os blocos de **Assinatura exata** e o código entre
   crases dos parágrafos de decisão (`**Decisão…:**`). Ficam de fora as linhas **NÃO fazer:**, porque proibir é o
   contrário de mandar. Comando proibido reprova o plano, com o motivo; comando fora da lista entra no formulário único
   de comandos que já existe (v3.78.1).
2. O modelo do Arquiteto (`implementation-plan.md`) ganha a regra: trabalho de outra Task na árvore **nunca se
   descarta**. O plano assume a árvore que o `start` entrega, já limpa pelo Contrato 2.

### Contrato 4 — Entrada do `done`: o resultado vem do relatório do dev

**Garante:** o `done` decide pelo que o dev escreveu, não pelo que o executor disse (D4).

**Mudanças:**
1. O `done` lê a **seção mais recente** de `delivery/<ID>.md` (a mesma leitura do "Parei no passo", `run.ps1:440`).
   Com 🔺 GAP aberto ali, `-Result ok` vale `gap`, com a causa do **Cause:** do relatório, e o run-log grava "o
   relatório traz 🔺 GAP: vale gap (o executor disse ok)".
2. A rota do GAP lê a linha do 🔺 e a **Cause:** só da seção mais recente (hoje é "a última do arquivo", que pode ser de
   um GAP já decidido).
3. No `task-runner.md`: quem não viu a volta do dev roda `done -Result ok`, e o `done` lê o relatório.

### E a régua, que dependia do nome do commit

A "linha da Task" da v3.73 (`git blame`) passa a ser a de commit com o id dela **feito depois do primeiro `start`** (a
data do `alheios.json`). Os commits com nome errado que já existem (`a231ff6`, `355cba5`, `4d1f426`, `c8d419d`) deixam
de pesar na régua, sem reescrever o histórico.

## 5. O que fica como está, e por quê

- **O R4 continua não bloqueando.** O defeito era o arquivo ficar fora do commit, e o Contrato 1 resolve isso.
- **O R24 continua reprovando o Registro malformado.** Só deixa de impedir o commit.
- **O histórico fica como está.** Reescrever a `feat/sprint-9` custa mais do que o dano, e a régua já ignora os commits
  errados.
- **O registro do bloqueio (v3.73) não muda.** Com o Contrato 4, o 2º GAP da T-147 teria ido ao Arquiteto, e com a
  pergunta certa.

## 6. Remediação no garden

1. ✅ **Feito em 18/12:** `8aaf552 T-142b (complemento)` (aviso-atrasado.ts, planejar-vendas.page.html/scss) e
   `d5e2ebc T-142a (complemento)` (o stub `listarComSaldo`), por caminho. A remoção de `versao.ts` que a T-150 tinha
   preparada ficou como estava.
2. T-147: o Arquiteto tira da D-18 o passo 0b e o `git apply` do fim, com **Origem:** e **Lição:**. A árvore da pasta já
   está limpa. Depois, dev novo pelo `start`.
3. Os 4 commits de nome errado vão ao `plugin-report.md` do sprint.

## 7. Decisões do stakeholder (18/12/2026)

| # | Decisão |
|---|---|
| D1 | O commit leva **tudo o que a Task mudou** desde o início, menos o que já estava solto, o `.team-project/` e o documento de desenho. |
| D2 | Movimento de pasta pela linha **`**Movimento:**` origem → destino**. |
| D3 | Sobra sem dono na área da Task **sobe pela escada de responsabilidade** (SM → PO + Arquiteto → stakeholder). Não é commit automático nem parada direta no stakeholder. |
| D4 | Quando o executor e o relatório divergem, **vale o relatório do dev**. |
| D5 | **Uma versão só**, a v3.79.0. |
| D6 | Guardar já o código solto da T-142a e da T-142b no garden (feito, §6). |
| D7 | Plano organizado **por contratos de entrada e saída**. |

## 8. Testes (fixtures neutras, sem nada do garden)

- **Contrato 1:** fechamento com o `-Post` reprovado deixa commit; commit que falha grava `uncommitted.json` e o `next`
  repete; arquivo mudado fora da lista entra; alheio igual fica de fora; alheio mexido entra; `docs/` fica de fora.
- **Contrato 2:** Task 🟦 sem `start` não recebe checkpoint; pendente de Task ✅ vira complemento; dois candidatos viram
  sobra; sobra fora da área só avisa; sobra dentro da lista ou do prefixo do **Movimento:** não dispara o dev e abre a
  rota ao SM (`handoff/<ID>-sobra.json`); SM sem decisão → 🔴 `outside` (degrau 1 → porta única); a G9 aceita edição sob a pasta de destino.
- **Contrato 3:** `git checkout --` numa decisão reprova; o mesmo comando em **NÃO fazer:** passa; comando fora da
  lista numa decisão vai ao formulário de comandos *(não entrou: a decisão cita comandos em texto corrido; só o proibido é conferido)*.
- **Contrato 4:** `done -Result ok` com 🔺 GAP aberto na seção mais recente vai à rota do GAP; GAP numa seção anterior
  não conta.
- **Régua:** commit com o id da Task anterior ao primeiro `start` não conta como linha dela.
- Suítes pelo `run-all-tests.ps1 -Full -Detach` / `-Wait`; o C3 inclusive.

## 9. Riscos

- **O Contrato 1 pode levar ao commit da Task algo que outro papel mudou durante ela** fora de `docs/` e de
  `.team-project/`. Hoje, durante a construção, só o dev escreve código. Se isso mudar, a regra precisa do retrato desse
  papel.
- **O `**Movimento:**` depende de o Arquiteto escrever a linha.** Sem ela, o Contrato 1 ainda guarda tudo certo, mas o
  Contrato 2 só enxerga a lista. O `plan.ps1` pode avisar quando um passo chama comando de mover sem a linha (fica como
  recomendação, não regra).
- **A escada da D3 custa tempo** quando há sobra na área. Depois do Contrato 1, sobra nova deve ser rara, e o custo
  recai sobretudo no legado.
- **No garden, a T-150 está parada desde 16/12 15:05** com uma remoção preparada (`versao.ts`). Não é deste plano, mas
  vale conferir antes do próximo `next`.
