# Template — Kanban do Sprint (Kanban · Burndown · Controle)

> **Dono:** SM · Vive em `.team-project/sprints/<n>/kanban.md` (sprint aberto antes da v3.51 continua com `burndown.md`, e os scripts leem os dois).
> **Um arquivo para acompanhar o sprint** (pedido do stakeholder, 2026-10-21), **na ordem de quem acompanha** (v3.59.0, pedido do stakeholder em 14/11/2026: "frases simples e diretas, que alguém de negócio entenda; o técnico, só quando pedir"): primeiro o **Resumo** em palavras simples, com **quem trabalha agora** (a linha Agora), **onde cada parte está** (o Kanban, com o nome de negócio de cada parte e, nas abertas, quanto falta e quando termina), o **Burndown** (farol do prazo, ritmo medido e o gráfico) e **o controle** — o que entrou fora da Planning, o que está bloqueado e o que espera o stakeholder; depois, sob **Detalhe técnico**, a linha de base e as Rodadas por tarefa e por papel. O `sprint-backlog.md` fica só com as Histórias e as Tasks.
> **v3.60.0 (pedido do stakeholder, 15/11/2026):** a **Série**, o **Registro de transições**, a **Rodada a rodada** e a **Espera de comando** moram no [`consumption.md`](consumption.md) do sprint. A Série e o Registro nascem aqui na Planning (linha 0) e o `kanban.ps1` os leva para lá na primeira regravação do `sprint run`; os scripts os acham onde estiverem (`Get-RecordPath`). **v3.78.0 (pedido do stakeholder, 15/12/2026):** levados sempre, também quando o `consumption.md` já tem as duas seções vazias do modelo — as linhas que faltam entram no começo da tabela de lá e a seção sai daqui; o `mark.ps1` faz o mesmo antes de gravar a transição.
> **v3.78.0 — para ler o andamento:** o **Agora** é uma linha do Resumo, em frase, regravada pelo hook a cada ação do time (a seção "## Agora" saiu); o **Burndown** é só o gráfico, com o restante de cada dia contado pelo Registro de transições (a parte sai do restante no dia em que fica ✅); a tabela **Decisões pendentes do stakeholder** é gerada da lista do README §7, a mesma do "Precisa de você".
> Nasce no `/sm sprint plan` (linha de abertura, dia 0 — **a data da aprovação do pacote de abertura**, não a do fechamento da Planning · R25), ganha **uma linha na Série e uma no Registro a cada transição de marcador** — no `sprint run`, gravadas pelo `mark.ps1` e pelo `close.ps1 -Apply` no momento da passagem ([`sprint-run.md`](../process/sprint-run.md) §Marcador); fora dele, no `/sm board` e no `/sm close <T-ID>` (R24) —, e **fecha** — sem mais edição — no `/sm sprint close`.
> **Só Markdown:** não há página HTML. `scripts/checks/kanban.ps1` regrava o `## Resumo`, o `## Kanban` e a `## Rodadas` **a cada transição** (`mark.ps1`, `close.ps1`) **e ao fim de cada rodada de agente** (hook G16, que confirma o estado e soma o custo), e põe as seções na ordem acima (v3.59.0: só move seções inteiras; os scripts acham cada uma pelo título). É script: **não custa token**. O nome de cada parte vem de `scripts/checks/plain.ps1` — a coluna **Para o stakeholder** do Sprint Backlog ou, sem ela, o título da História com "parte k de m".
> **v3.66.0:** o quadro da abertura sai do `kanban.ps1 -Sprint <n> -Init -Opened <aaaa-mm-dd>` no passo 11 da Planning, com a linha 0 da Série, o Registro, o Controle e a subseção **Decisões do time** — não se escreve à mão (no sprint 7 do projeto piloto, o quadro feito à mão saiu sem Série e parou o executor). Com o `kanban.md` já lá e sem Série, o mesmo comando só a acrescenta. A subseção **Decisões do time** (no Controle) é gerada do registro da trilha (`team-decisions.jsonl`, [`impasse-matrix.md`](../process/impasse-matrix.md)) a cada impasse aberto ou fechado.
> **Bloco de fix:** `fixes/<B-nnn>/kanban.md`, gerado **inteiro** por `kanban.ps1 -Block B-<nnn>` (`-Init` no `fix plan`) — ver a variante no fim.

```markdown
# Kanban — Sprint <n>

## Resumo
*(Para quem acompanha, em palavras simples. Atualizado às <hh:mm>: a linha Agora muda a cada ação do time; o resto, a cada mudança de etapa e a cada rodada. Não editar à mão. Detalhe técnico: `/team-status detalhe` e o fim deste arquivo.)*

- **Objetivo:** <o objetivo do sprint, do Sprint Backlog>
- **Andamento:** <k> de <n> partes prontas (cerca de <p>% do trabalho estimado); a última pronta foi <nome> (T-<nnn>) às <hh:mm>
- **Prazo:** <o farol, como no Burndown>
- **Agora:** <nome da parte> (T-<nnn>), <em construção | em teste | sendo planejada>: o <Desenvolvedor · Arquiteto · Qualidade (QA) · Operador de testes · …> está <rodando os testes do que mudou · conferindo tudo: compilação, testes e cobertura · alterando o arquivo <x> · trabalhando · …> desde <hh:mm> (chamado pelo <Coordenador da tarefa>, que começou às <hh:mm>); última ação às <hh:mm>. · ou: ninguém do time está trabalhando neste momento; <nome> (T-<nnn>) está em construção, à espera da próxima rodada. *(Regravada pelo hook a cada ação, v3.78.0; o coordenador que só espera quem ele chamou não aparece sozinho.)*
- **Parado (<k>):** <nome> (T-<nnn>) — <motivo em frase simples, pela causa do bloqueio>; quem destrava: <papel>, desde <dd/mm> *(só se houver parte 🔴)*
- **Precisa de você:** <responder a pergunta aberta na conversa do sprint · <k> decisões na lista de pendências (README §7, listadas em Controle › Decisões pendentes do stakeholder), de qualquer sprint; a mais recente: "…" · nada agora.>
- **A seguir:** <nome> (T-<nnn>); depois, <nome> (T-<nnn>)

## Kanban
*(Onde está cada parte do sprint. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*

**🟨 Em construção (<k>)**
- <nome da parte> (T-<nnn>)

**🔴 Paradas (<k>)**
- <nome da parte> (T-<nnn>) — <motivo em frase simples>

**🟦 Com plano pronto (<k>)** · **🟦 Sendo planejadas (<k>)** · **⬜ Na fila (<k>)** · **✅ Prontas (<k>)** — *(a mesma forma; a ordem é 🟨 · 🟪 Em teste · 🔴 · 🟦 com plano · 🟦 sem plano · ⬜ · ✅, e etapa vazia não aparece. v3.77.1: o 🟦 se divide pelo arquivo do plano em `plan/`; a marca é a mesma)*
*(v3.60.0: cada parte aberta leva ` · falta ~<tempo> · termina por volta de <dd/mm às hh:mm>`, pelo ritmo medido no sprint, na ordem da fila.)*

## Depois das Tasks
*(v3.67.2 — as etapas do sprint depois que todas as partes ficam prontas. O sprint só está pronto com as três. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*

- ⬜ revisão final (todos os testes do app, pela qualidade) — *🟨 com a rodada; ✅ com o veredito ✅, ou ⚠️ com a Decisão do PO*
- ⬜ atualização dos documentos do sistema — *✅ com o `docs-consolidation.md` em **Estado:** feita*
- ⬜ apresentação do que foi feito (Review) — *✅ com o sprint fechado ou a Review adiada*

*(Com as partes prontas e alguma etapa aberta, o Prazo do Resumo e do Burndown diz "🟨 Partes prontas — falta …", nunca "✅ Tudo pronto".)*

## Burndown
*(v3.60.0. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*

- **Prazo:** <🟢 No prazo | 🔴 Atrasado | 🔵 Adiantado> — previsão de término <dd/mm às hh:mm> (faltam <tempo> de relógio); prazo <dd/mm às hh:mm>, <o fim do sprint | pela duração do sprint | pela estimativa (<n> dias desde a abertura)>.
- **Ritmo medido:** <n> <unidade> estimados prontos em <tempo> de relógio desde a abertura — <tempo> por <unidade>. Faltam <n> (<tempo>).

**Legenda:** linha azul = restante real · linha cinza = ritmo ideal até o prazo.

<bloco mermaid xychart-beta: x = dias, y = restante; a linha ideal (cinza) do planejado a zero no prazo; a real (azul) até hoje — o restante de cada dia pelo Registro de transições (v3.78.0: sem a tabela por dia embaixo)>

## Controle

### Entradas fora da Planning

> O Sprint Backlog **não cresce** durante o sprint (R4). A única exceção é o GAP que bloqueia uma História já no sprint. Toda entrada declara **o que saiu para caber** — ou a **Decisão do stakeholder** com data e onde ela está. Sem uma das duas, o C1 reprova a R4. O formulário da entrada traz a conta da capacidade (`kanban.ps1 -Capacity -Add <estimativa>`, v3.57.3).

| Task | História | Por que entrou fora da Planning | O que saiu para caber | Data | Decisão do stakeholder |
|---|---|---|---|---|---|

### Bloqueios e riscos abertos

> **Todo bloqueio nomeia o degrau em que está** (R25 · [`../process/workflow-sprint.md` §5g](../process/workflow-sprint.md)). Bloqueio de ambiente (v3.51: `verify` ou `accept` com exit 4 que o reparo não resolveu) traz a ação para o stakeholder.

| # | Task / História | Natureza | Degrau | Quem destrava | Desde |
|---|---|---|---|---|---|
| 1 | <T-nnn / H-nnn> | <dependência · lacuna funcional · risco técnico · qualidade · ambiente> | <par PO+Arquiteto desde <data> \| escalado ao stakeholder em <data> \| estratégico — direto> | <papel ou stakeholder> | <data> |

### Decisões pendentes do stakeholder

> Gerada pelo `kanban.ps1` (v3.78.0) a cada mudança de etapa e a cada rodada, das pendências abertas da lista do README §7 (de qualquer sprint) — não editar à mão. É a mesma conta do "Precisa de você" do Resumo. Sobe à lista **só o que o degrau 1 não fechou** (PO + Arquiteto), mais a **decisão estratégica**, pelo `pending.ps1 add`, na forma de **R22** e do **H1** ([`stakeholder-question.md`](stakeholder-question.md)); decidida ou superada, sai com `pending.ps1 resolve -N <n> -Summary "<a decisão>"`.

| §7 | Decisão pendente | Onde | Desde |
|---|---|---|---|

### Decisões do time
> Gerada pelo `kanban.ps1` a partir do registro da trilha (`team-decisions.jsonl`) a cada impasse aberto ou fechado — não editar à mão. O que o time resolveu sem você, o que subiu a você e por quê; qualquer linha pode ser revertida (a reversão volta como "contradiz uma decisão aceita").

| Quando | O que foi decidido | Quem decidiu | Por que não precisou de você | Onde está |
|---|---|---|---|---|
| <dd/mm hh:mm> | <a decisão em frase simples> | <Arquiteto · UX · PO · QA · Scrum Master · o roteiro · você> | <decisão técnica · desenho de tela · já decidido · subiu a você: muda o que a parte entrega> | <documento (código da parte)> |

## Fechamento *(preenchido só no `/sm sprint close`)*
- **Estimativa restante final:** <n> — <zero, se o sprint fechou todas as Tasks | o que ficou, e para onde foi (Product Backlog, com a História — R5)>
- **Objetivo do sprint atingido?** <ver Sprint Review — não é este documento que decide>

## Detalhe técnico
*(Daqui para baixo, o registro técnico do sprint: linha de base, série do burndown, cada passagem de etapa e o custo de cada rodada do time. Quem acompanha não precisa ler.)*

## Linha de base

| | |
|---|---|
| **Sprint** | <n> |
| **Janela** | <início> → <fim> |
| **Estimativa total planejada** | <n> <unidade> — soma de todas as Tasks na abertura |

## Série
*(Só na Planning: a linha 0. No `sprint run`, o `kanban.ps1` leva a Série e o Registro ao `consumption.md`, onde o `mark.ps1` e o `close.ps1 -Apply` gravam cada transição — v3.60.0.)*

| Dia | Data | Evento | Est. restante | Tasks restantes | ⬜ | 🟦 | 🟨 | 🟪 | ✅ | 🔴 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | <data> | Abertura do sprint — **pacote aprovado** | <n> | <n> | <n> | 0 | 0 | 0 | 0 | 0 |
| 0 | <aaaa-mm-dd hh:mm> | T-<nnn> ⬜ → 🟦 | <n> | <n> | <n> | 1 | 0 | 0 | 0 | 0 |

## Registro de transições (R24)

| Task | De → Para | Quando | Por quem |
|---|---|---|---|
| T-<nnn> | ⬜ → 🟦 | <aaaa-mm-dd hh:mm> | Arquiteto |

## Rodadas
*(Regravada pelo `kanban.ps1` ao fim de cada rodada — não editar à mão. Custo = preço de API do modelo (`scripts/checks/prices.json`), não o que a assinatura cobra.)*

- **v3.73.3 — o que foi cache e o que foi custo.** Até a v3.73.2 a tabela mostrava só os tokens processados, que são ~90 % **cache lido** (contexto relido, ~1/20 do preço). No garden S9, pela tabela, o Arquiteto (42,2 M) e o dev (38,4 M) pareciam custar o mesmo; pelo preço, US$ 42,44 × US$ 2,63. Agora a tabela mostra o **Custo** (o `usd` que a G16 grava) e separa **Novos** (entrada + cache gravado + saída) de **Cache lido**. Rodada gravada antes dos campos sai com "—" e é contada na nota da seção.
- **Por tarefa e fase:** Plano e preparo · Construção · Verificação · Outros (PO, SM, UX) — `custo · tempo`, a coluna **Pausa** e a linha Consolidado. v3.51.4: a fase é a do **marcador da Task no início da rodada** (⬜/🟦 → Plano · 🟨 → Construção · 🟪 → Verificação; sem Registro, pelo papel); rodada que cita várias Tasks (plano por História) entra **rateada** em cada uma; lacuna acima de 20 min (limite de conta, máquina parada) fica fora do tempo, na coluna Pausa.
- **Por papel e modelo:** uma linha por par, ordenada pelo custo — Rodadas · Custo · Novos · Cache lido · Tempo —, com o Total.
- **Rodada a rodada** e **Espera de comando** (v3.51.4): no `consumption.md` do sprint desde a v3.60.0 (aqui só enquanto ele não existe).

```

## Como preencher

- **Task de correção do portão** (`Q-S<n>`, `Q-S<n>b`… — v3.52.2): entra no Kanban, no Registro e na Série como qualquer Task, a partir da abertura dela na seção `## Correção do portão — sprint <n>` do Sprint Backlog; **não** vai a "Entradas fora da Planning" (não cresce o escopo — corrige o que o sprint entregou; [`sprint-run.md`](../process/sprint-run.md) §Validação do sprint). A estimativa dela soma ao restante na abertura e cai no ✅.
- **Prazo e previsão (v3.60.0).** O ritmo é **medido no sprint**: horas de relógio desde a abertura ÷ unidades estimadas já prontas. Cada parte aberta leva estimativa × ritmo (a em construção desconta o que já correu desde que entrou em 🟨), somadas na ordem da fila. O prazo é, na ordem: a data de fim da **Janela** (Linha de base) · a **Duração do sprint** do README (N dias ou semanas) · com a unidade em dias, a própria estimativa planejada desde a abertura. Farol: previsão depois do prazo → 🔴 Atrasado; folga acima de 15 % da janela → 🔵 Adiantado; senão 🟢 No prazo. Sem parte pronta não há ritmo: ⚪ até a primeira fechar (🔴 se o prazo passou ou mais de 25 % dele correu). Sem prazo nenhum, só a previsão (⚪ Sem prazo definido).
- **Uma transição = uma linha no Registro + uma linha na Série, no mesmo arquivo e no mesmo momento.** O **Evento** da Série cita a Task e a passagem (`T-041 🟦 → 🟨`). Sprint sem eventos num dia não gera linha vazia — o burndown é por evento.
- **Est. restante só cai quando uma Task fecha (✅).** Passar a 🟦/🟨/🟪 não reduz o restante — muda a composição das colunas de estado.
- **O dia 0 é a aprovação do pacote, não o fim da Planning** (R25 · [`../process/workflow-sprint.md` §5f](../process/workflow-sprint.md)).
- **O Resumo, o Kanban, o Burndown, as Decisões (pendentes e do time) e as Rodadas são gerados** — editar à mão é perder a edição na próxima rodada ou transição. As Entradas e os Bloqueios do Controle são do SM, escritos à mão. **Natureza do bloqueio em frase que o stakeholder entenda** (v3.59.0): o Resumo e o quadro traduzem as naturezas conhecidas (dependência, ambiente, estado de partida, prova no alvo pendente, capacidade, lacuna funcional, risco técnico) e, fora delas, mostram o começo da célula — escreva-o sem caminho de arquivo nem nome de regra.
- **Linguagem de quem acompanha** (v3.59.0): o Resumo (com a linha Agora) e o Kanban não usam sigla, nome de regra nem caminho de arquivo; o código da parte (`T-081`) vai no fim, entre parênteses, para quem quiser pedir o detalhe. O detalhe técnico fica sob **Detalhe técnico** e no `/team-status detalhe`.
- **Fechado no `/sm sprint close`.** A última linha da Série é a foto final; nenhuma edição depois.
- **Conferido no `close`.** O `close.ps1 -Post` (C1) exige a linha → ✅ no Registro, as passagens da Task e, na Série, uma linha para cada transição dela. Sprint aberto antes da v3.44.1, com o Registro no Sprint Backlog, é lido de lá; antes da v3.51, do `kanban.md`.

## Custo — declarado, não escondido

Este artefato **reaproveita** o que já acontece: no `sprint run`, os scripts gravam a transição sem disparar agente; fora dele, a leitura que o `/sm board` já faz. O Kanban e as Rodadas são gerados por script, sem modelo. **Rodar `/sm board` só para alimentar o gráfico inverte o custo-benefício.**

## Variante — bloco de fix (`fixes/B-<nnn>/kanban.md`)

Gerado **inteiro** pelo `kanban.ps1 -Block B-<nnn>` (`-Init` no `fix plan`, junto com o `consumption.md` do bloco; a G16 cria os dois na primeira rodada se faltarem). Seções: **Kanban** das F-IDs, **Decisões do time** (v3.66.0, do `fixes/B-<nnn>/team-decisions.jsonl`, quando há), numa tabela com as **etapas do sprint** (Na fila · Sendo planejadas · Em construção · Em teste · Prontas · Paradas — v3.59.0); **Registro de transições**, marcado **na entrada de cada fase** (`-Fid F-<n> -To plan|build|qa`, chamado pela sessão antes de acionar o papel: Arquiteto → 🟦, dev → 🟨, QA → 🟪; marcas em `fixes/B-<nnn>/.marks`); fechamento do `verdict.md` (→ ✅, com "(promovida)" ou "(devolvida)" como nota) e "Critério que caiu" (→ 🔴 "(promoção)") seguem derivados; **Rodadas**, como acima, só confirmam o estado e somam o custo. Sem Série, burndown nem Controle. Com `**Fechado em:**` no `verdict.md`, o script não regrava mais (a pasta é imutável).
