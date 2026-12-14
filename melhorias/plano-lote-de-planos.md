# Plano: o trabalho agrupado pelo que tem em comum — fichas semelhantes planejadas juntas e mudança repetida numa Task só

> **Versão base:** v3.75.0 do `scrum-team-plugin`
> **Status:** proposto e revisto em 14/12/2026; **aprovado em 14/12/2026**, D1 a D6 pela recomendação. A = v3.76.0 em `feat/v3.76.0` (o grupo sai da Task semente, a primeira pronta; ligação de Dice ≥ 0,3; contexto calibrado em 35 planos do S8–S9: 80 mil de base + 72 tokens por linha + 4 mil por plano; e o achado de campo: o `Get-Ficha` não lia `S<n>-*.md`, e por isso as 104 Tasks do `S9-debitos.md` caíram no fallback sem ficha). B = v3.77.0 na mesma branch, em commit próprio (a pedido do stakeholder: um PR só): **Série:** com critério por comando conta 1 no teto, `quality.seriesMax` 30, regra 41 do plano.
> **Versão-alvo:** Entrega A = próxima **minor** livre (v3.76.0); Entrega B = a **minor** seguinte (v3.77.0)
> **Rota:** `/review`. O SM é dono do run (`run.ps1 next`, `sprint-run.md`); o Arquiteto, da quebra (`breakdown.md`), do modelo do plano (regras 25 e 28) e do `agents/architect.md`
> **Base da medição:** `usage.jsonl` do garden, sprints 7 a 9 (652 rodadas), custo recalculado chamada por chamada pelos transcripts e pelo `prices.json` atual; `architect/breakdown/S9-debitos.md`. Sprint 9 ainda aberto (até 14/12 09:13)

---

## 0. Roteiro de execução

### 0.1 Antes de começar (conferir, não presumir)

- [ ] O stakeholder decidiu a §8.
- [ ] `develop` atualizada; as branches saem dela (R18).
- [ ] **Os trechos citados ainda estão onde o plano diz** (linhas da v3.75.0):
  - `run.ps1 next`: o caminho com ficha (`$withF`, ~l. 2367–2470), o das fichas que faltam e o plano por História (~l. 2471–2506), `Assert-NoPrepAgent`, `Write-SplitAction`;
  - `lib.ps1`: `Get-Ficha` (`Read`, `Planned`, `Body`), `Get-FichaBaseRef`, `$script:FichaMaxFiles = 6` (~l. 3812) e quem o lê;
  - modelo `implementation-plan.md` (regras 22, 25 e 28) e `breakdown.md` (Regras da ficha 1 a 10).
- [ ] **A rodada cortada pela cota libera o preparo:** depois de um agente que parou em "You've hit your 5-hour limit", o `Assert-NoPrepAgent` não o vê mais em voo. Confirmar pelo registro do S9.
- [ ] **Por que 6 arquivos:** reler a origem do `FichaMaxFiles` (v3.53.2) e as falhas do dev que ele evitou, antes de mexer na contagem (Entrega B).
- [ ] Ler `rituals/review-contract.md` (R17–R19) e conferir o bloco vivo do `process-changelog.md` contra a barreira R17.

### 0.2 Ordem das entregas

| Entrega | Versão | O que entra | Processo |
|---|---|---|---|
| **A** | minor (v3.76.0) | o `next` agrupa as fichas semelhantes e planeja cada grupo numa instância, com o teto pelo contexto do grupo | sim (SM + Arquiteto) |
| **B** | minor seguinte (v3.77.0) | a quebra junta numa Task a mudança que repete a mesma receita em muitos arquivos; o limite de arquivos conta receitas, não arquivos | sim (SM + Arquiteto + Dev) |

A Entrega A vem primeiro: mexe só no preparo, não muda o que o dev recebe, e já acaba com o lote sem teto. A B mexe no tamanho da Task, no que o dev constrói e no que o `verify` confere, por isso sai com medição própria.

### 0.3 Em cada entrega

1. Escrever as mudanças (§4 e §5).
2. R18: a mesma versão no `plugin.json`, no banner do `README.md` e no topo do `CHANGELOG.md`.
3. Entrada do `process-changelog.md` com o bloco de evidência (R19).
4. Suíte `run-all-tests.ps1 -Full -Detach` e `-Wait`: `0 falharam` e `FIM exit=0`, C3 incluído.
5. Commit e push só a pedido do stakeholder; PR para `develop`.
6. Atualizar a memória do plano com a branch, o commit e o que falta medir.

---

## 1. Contexto e objetivo

No sprint 9 do garden, o Arquiteto custou US$ 80,94, contra US$ 61,52 no 8 e US$ 23,59 no 7. Por Task, ficou **mais barato** (US$ 0,67 no S9, contra 2,80 e 1,12). O total cresceu porque o sprint teve 121 Tasks, contra 22: 104 itens sem História, os débitos de qualidade do sprint 0.

Esses itens mostraram três coisas:

1. **Planejar junto o que lê o mesmo código sai muito mais barato.** Uma instância escreveu ~62 planos por US$ 20,02 (US$ 0,32 por plano). Os 19 que faltaram saíram um por Task, a US$ 1,02 cada.
2. **Juntar sem teto quebra.** A instância recebeu as 104 Tasks num pedido só, chegou a 364 mil tokens de contexto e parou no limite de 5 horas da assinatura.
3. **A quebra cortou demais.** O limite de 6 arquivos por Task fez o Arquiteto partir trabalho que é uma coisa só. As 24 migrações, movidas byte a byte pela mesma receita, viraram 5 Tasks (T-157 a T-161, 5 arquivos cada). O próprio breakdown diz: "nenhuma divisão cabe em 6 arquivos editados" (`S9-debitos.md`, D-1). Cada Task partida paga de novo o plano, o dev, o `verify` e o fechamento.

**Objetivo:** o trabalho passa a ser agrupado pelo que tem em comum, em dois pontos:
- **no plano (A):** o `next` acha as fichas semelhantes e planeja cada grupo numa instância, com o tamanho do grupo dado pelo contexto que ele ocupa, e não por um número fixo;
- **na quebra (B):** a mudança que repete a mesma receita em muitos arquivos é uma Task só, e o limite passa a contar receitas, não arquivos.

**Fora do escopo:** o conteúdo do plano (regras 22 a 40), o plano externo (v3.53.4), a divisão e o plano filho (v3.75.0), e o prefixo da 1ª chamada (~21 mil tokens por instância).

---

## 2. Medição

### 2.1 O Arquiteto por sprint (custo recalculado)

| | S7 | S8 | S9 (aberto) |
|---|---|---|---|
| Tasks no backlog | 21 | 22 | 121 |
| Custo do Arquiteto | US$ 23,59 | US$ 61,52 | US$ 80,94 |
| **Por Task** | US$ 1,12 | US$ 2,80 | **US$ 0,67** |
| Planos (rodadas · custo) | 9 · US$ 13,27 | 5 · US$ 39,35 | 39 · US$ 64,15 |
| GAPs e decisões | 12 · US$ 5,67 | 27 · US$ 13,55 | 15 · US$ 8,72 |

### 2.2 O lote do S9 (T-143, 13/12 11:00 → 21:08)

- **Pedido:** as 104 Tasks numa instância, pelo fallback do plano por História (o Arquiteto voltou duas vezes sem as fichas, v3.67.11).
- **Medido:** 221 chamadas, pico de 364 mil tokens, US$ 20,02, ~62 planos de 12 KB em média.
- **Fim:** "You've hit your 5-hour limit". Os 19 planos que faltaram saíram um por Task: US$ 19,34, mais US$ 2,85 de fichas.

### 2.3 Juntar nem sempre compensou

| Quando | O quê | Por plano |
|---|---|---|
| S8 (v3.67.11) | 12 itens distintos numa instância: 126 chamadas, contexto até 463 mil, US$ 19,56 | ~US$ 1,63 (contra ~US$ 1,30 pela ficha no S7) |
| S9 | ~62 itens pequenos que liam os mesmos arquivos | ~US$ 0,32 |

**O que decide é a leitura comum**, não a História nem a quantidade. No S9: 3,5 chamadas por plano. No S8: 10 chamadas por plano, cada uma reenviando o contexto acumulado.

### 2.4 A quebra pela contagem de arquivos

O `FichaMaxFiles = 6` divide toda Task com mais de 6 arquivos previstos. No `S9-debitos.md` (70 Tasks):
- as 24 migrações (DT-011, uma receita: mover para um arquivo próprio, corpo igual, R9) viraram T-157 a T-161, 5 por Task, encadeadas por dependência;
- as mudanças de pasta em massa (4 a 175 arquivos) só couberam porque o Arquiteto as transformou em **Comando implicado** (D-1), e é aí que a quebra mostra o caminho certo: a receita uma vez e a aplicação em série;
- outras 4 Tasks estão marcadas "plena (6 arquivos)", no limite exato.

---

## 3. Diagnóstico

Dois limites medem **quantidade** quando o custo vem da **diferença**:

| Limite | Mede | O custo real vem de |
|---|---|---|
| Quem planeja: 1 Task, ou a História inteira (regra 25) | Tasks | quanta leitura **não** é comum entre elas |
| Tamanho da Task: até 6 arquivos (`FichaMaxFiles`) | arquivos | quantas **decisões distintas** a Task tem |

Os dois nasceram de casos reais:
- a v3.53 viu a História inteira cara e foi para 1 por Task;
- a v3.53.2 viu o plano crescer mais rápido que a Task e limitou os arquivos.

Nenhuma das duas tinha à vista trabalho repetitivo em volume, como o débito do S9. Acrescentar um caminho para o "lote médio", ou uma exceção para as migrações, seria remendo. **A troca é a unidade de medida** dos dois limites, mantendo os limites.

---

## 4. Entrega A — o `next` agrupa as fichas semelhantes

**Regra (substitui as unidades da regra 25):** uma instância do Arquiteto planeja **um grupo**, as Tasks prontas para o plano cujas fichas leem o mesmo código. O tamanho do grupo é dado pelo **contexto que ele ocupa**. A Task sozinha é um grupo de 1. A História deixa de ser a unidade.

### A1 · `Get-PlanGroups` (lib.ps1): todas as fichas pendentes, agrupadas de uma vez

1. **Leitura de cada ficha** (só o que ela já tem):
   - arquivos e faixas do **Código a ler** (com o número de linhas, `caminho:a-b`);
   - **Arquivos previstos**;
   - seções das **Fontes**;
   - pasta de módulo (03 §Módulos).
2. **Semelhança entre duas fichas:** a leitura de cada uma, em blocos de 20 linhas (não em arquivos), e a parte comum pela medida de Dice, 2 × comum ÷ (a + b), ligada a partir de 0,3. As Fontes nomeadas e as decisões comuns da seção também contam como blocos. Implementado (v3.76.0): Bloco lido por mais da metade das fichas, como um `shared/` usado por todos, não conta, para não juntar tudo (só com 8 fichas ou mais).
3. **Agrupamento:** os grupos saem de todas as fichas pendentes do sprint de uma vez, não de uma semente. Ficam juntas as que passam do limiar de semelhança (D1). A dependência junta: a Task e a que depende dela vão no mesmo grupo, nessa ordem.
4. **Teto variável, pelo contexto do grupo:**
   - **contexto estimado** = 80 mil de base (prefixo, guia, `context.md`, decisões) + 72 tokens por **linha única** a ler do grupo + ~4 mil por plano (medido no S9: 12 KB por plano). Calibrado em 35 planos sozinhos do S8–S9: pico ≈ 84 mil + 72 × linhas da ficha;
   - o grupo cresce enquanto o contexto estimado couber em `run.planGroup.context` (padrão 150 mil, D2), abaixo do pico que um plano sozinho já atinge hoje (104 a 176 mil).
   - **Efeito:** fichas parecidas somam pouco, porque a leitura é a mesma, e o grupo fica grande (pela conta do S9, ~15 a 20 planos de débito). Fichas diferentes somam tudo e o grupo fica com 1 a 3. **Esse é o teto variável.**
   - **Trava:** `run.planGroup.max` (padrão 20 Tasks), para a estimativa que erre.
5. **Ficam num grupo de 1, como hoje:**
   - Task com **Base:** (plano filho);
   - Task acima do limite de tamanho (divisão);
   - ficha a corrigir;
   - Task do plano externo.
6. **Sem ficha** (o fallback da regra 25): grupos pela mesma conta de contexto, contando só as Fontes. Acaba o pedido sem teto.

Os grupos são **calculados de novo a cada `next`**, pelas Tasks que ainda não têm plano. Não há estado novo.

### A2 · O pedido do grupo

- **Grupo de 1:** o prompt de hoje, sem mudar uma palavra.
- **Grupo de 2 ou mais:** "Escreva os Planos de Implementação de T-a, …, T-k, um arquivo por Task, cada um pela sua ficha em `<breakdown>` (a ficha é o contrato de cada plano). Leia uma vez o que é comum: `<arquivos e faixas comuns>`; o que é só de uma Task, abra quando chegar nela. Rode `plan.ps1` em cada plano e corrija até passar — menos o `tamanho`. Volte em até 15 linhas, uma por Task."
- O `next` imprime a lista do comum, calculada em A1, e o contexto estimado do grupo.

### A3 · Grupo cortado continua pelo mesmo caminho

Se a instância parar (cota, erro, sessão fechada), o `next` seguinte agrupa de novo só as Tasks que ainda não têm plano. No S9, os 19 restantes teriam saído em 1 ou 2 grupos.

### A4 · Documentação

- Modelo `implementation-plan.md`, regra 25 ("Quem planeja") reescrita; a regra 28 aponta para ela.
- `agents/architect.md`: o modo grupo, em uma linha.
- `sprint-run.md`: o preparo.
- `how-to.md`: `run.planGroup.context` e `run.planGroup.max`.

---

## 5. Entrega B — a mudança repetida é uma Task só

**Regra (troca a unidade do `FichaMaxFiles`):** o limite de 6 passa a contar **receitas**, não arquivos. Uma receita é a mesma mudança aplicada a vários arquivos, com o mesmo critério de pronto (mover sem mudar o corpo, trocar a mesma chamada, extrair a mesma porta por entidade).

### B1 · A ficha declara a série

Campo novo na ficha (`breakdown.md`, Regra da ficha 11):

`**Série:** <receita em uma frase> — <arquivos ou o glob> (<n>)`

Exemplo:

`**Série:** migração vN movida para versoes/vNN.ts, corpo igual (R9) — migracoes.ts:145-1473 → versoes/v01..v24.ts (24)`

- A série conta **1** no limite, mais os arquivos fora dela.
- A Task com série é planejada com a receita **uma vez**, mais a lista. O plano não repete o passo por arquivo, então não passa dos 30 KB.

### B2 · O que trava a série (para não virar porta larga)

- **Só receita mecânica:** a série tem um critério de pronto **verificável por comando** (teste que compara, `test:migracoes`, contagem por `Select-String`, diff vazio fora do padrão). Sem ele, não é série: conta arquivo por arquivo.
- **Teto da série:** `quality.seriesMax` (padrão 30 arquivos por Task, D5). Acima disso, a série vira **Comando implicado** (o script que aplica a receita, como a T-145 do S9) ou se divide em duas séries.
- **O dev aplica em blocos.** O plano manda aplicar a receita em blocos de até 6 arquivos, rodando o critério a cada bloco. O `verify` não muda.
- **R7:** a lista fechada continua listando todos os arquivos; nenhum arquivo entra sem estar nela.

### B3 · Onde muda

- `lib.ps1`: `Get-Ficha` lê a **Série:**; `Planned` passa a ser "receitas + arquivos fora da série". O `FichaMaxFiles` não muda de valor.
- `plan.ps1`, regra nova: plano de Task com série traz a receita, o critério por comando e a lista. Se faltar o critério, a linha `série` reprova.
- `breakdown.md` (Regra da ficha 11), `agents/architect.md` (quebra), `agents/developer.md` (aplicar em blocos), `standards/quality-measure.md`, se a série tocar arquivo da régua.

### B4 · No S9, como teria ficado

- T-157 a T-161 (24 migrações) → **1 Task**, uma série de 24.
- As portas por entidade (T-215 a T-228, de 1 a 2 portas cada) → 1 ou 2 Tasks com série, se a receita for a mesma (a conferir nas fichas).
- O que tem decisão própria (T-166 dividir `pacote-exportacao.ts`, T-175 `validarArquivo`…) continua como está.

---

## 6. Por que não é remendo nem quebra o modelo

| O que | Muda? |
|---|---|
| A ficha como contrato de cada Task | **Não.** A A só lê o que a ficha já tem; a B acrescenta um campo opcional |
| Um plano por arquivo, a lista fechada da Task (R7) | **Não** |
| `plan.ps1` (regras 22 a 40), conferido por plano | **Não.** A B acrescenta a linha `série` |
| O teto de 30 KB, a divisão, a **Base:**, o plano filho, o plano externo | **Não.** O que tem Base: ou é grande fica num grupo de 1 |
| O limite de 6 por Task | **O valor não muda.** Muda o que se conta: receitas, não arquivos |
| Quem planeja (regra 25) | **Sim:** "1 Task ou a História inteira" vira "o grupo que cabe no contexto". Dois caminhos viram uma regra |

- **Desligar volta ao de hoje:**
  - `run.planGroup.max: 1` deixa a A igual à v3.75.0 no caminho com ficha;
  - ficha sem **Série:** deixa a B igual a hoje.
- **O que sai do código:** o plano por História sem teto (caminho c da v3.67.11).

---

## 7. Suíte

### Entrega A
- **Semelhança:**
  - 4 fichas que leem `migracoes.ts:145-1473` e 1 que lê outro arquivo → um grupo de 4 e um de 1;
  - `shared/` citado por todas → não junta;
  - dependência → no mesmo grupo, na ordem.
- **Teto variável:**
  - 20 fichas que leem as mesmas 600 linhas → um grupo grande (até `max`);
  - 5 fichas que leem 3 mil linhas distintas cada → grupos de 1 ou 2 (contexto passa de `context`).
- **Grupo de 1:** o prompt de hoje, palavra por palavra (os casos v3.53 e v3.75.0 que já existem passam sem mudar).
- **Corte:** grupo de 5 com 2 planos gravados → o `next` agrupa as 3 restantes.
- **Sem ficha:** 104 Tasks → grupos pelo contexto, nenhum com 104.
- **Desligado:** `max: 1` → igual à v3.75.0.

### Entrega B
- Ficha com **Série:** de 24 e 2 arquivos fora → `Planned` = 3, não divide.
- Série sem critério por comando → a linha `série` do `plan.ps1` reprova.
- Série de 40 com `seriesMax` 30 → divide ou pede Comando implicado.
- Ficha sem série → igual a hoje.

---

## 8. Decisões

| # | Pergunta | Recomendação |
|---|---|---|
| D1 | Quem diz quais fichas são semelhantes: o script, pela leitura que a ficha já declara, ou o Arquiteto, com um campo `**Grupo:**`? | **O script.** Não cria campo, vale para as fichas que já existem, e a conta em linhas é a mesma que decide o custo. O campo pode vir depois, se o campo errar |
| D2 | Contexto-alvo do grupo | **150 mil tokens**, abaixo do pico de um plano sozinho hoje (104 a 176 mil), com a trava de 20 Tasks |
| D3 | Entrega A ligada por padrão? | **Sim**, com `run.planGroup.max: 1` para desligar |
| D4 | A Entrega B entra? | **Sim, depois da A e com medição própria.** Ela muda o que o dev recebe; a A não |
| D5 | Teto da série | **30 arquivos por Task.** Acima disso, Comando implicado, como a T-145 já faz no garden |
| D6 | Versões | **A = v3.76.0 e B = v3.77.0**, as duas com o changelog do processo |

---

## 9. Metas e freios (no próximo sprint do garden)

| Medida | Hoje | Meta |
|---|---|---|
| Custo por plano em grupo (Tasks ≤ 15 KB) | US$ 1,02 um por Task | ≤ US$ 0,50 |
| Instância de plano cortada pela cota | 1 (10 h) | 0 |
| Pico de contexto de uma instância de plano | até 364 mil | ≤ 200 mil |
| (B) Tasks de débito por receita repetida | 5 para 24 migrações | 1 |

**Freios** (se piorarem, o teto desce ou a entrega se desliga):
- **GAPs** das Tasks planejadas em grupo, contra as planejadas sozinhas: não sobem.
- **Reprovações do `plan.ps1`** na 1ª volta: não sobem.
- **(B) Voltas do dev** (`verify` reprovado) por Task com série, contra Task comum: não sobem.

---

## 10. Riscos

- **Plano raso no grupo:** o Arquiteto pode tratar Tasks semelhantes como iguais. Mitigação: cada plano segue a sua ficha e passa no `plan.ps1` sozinho; o freio de GAPs mede.
- **Estimativa de contexto errada:** a conta de linhas é aproximada. Mitigação: a trava de 20 Tasks, e o corte retoma sem perda (A3). A medição do 1º sprint recalibra os ~4 mil tokens por plano.
- **Série larga demais (B):** o Arquiteto pode chamar de série o que não é mecânico. Mitigação: o critério por comando é obrigatório e reprova no `plan.ps1`, e o teto de 30 vale.
- **Dev em Haiku numa Task com 24 arquivos (B):** a aplicação em blocos de 6, com o critério a cada bloco, mantém o passo do tamanho de hoje.
