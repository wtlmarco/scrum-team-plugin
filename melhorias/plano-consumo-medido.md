# Plano: cortar consumo onde a medição dos sprints 7 a 9 do garden mostrou

> **Versão base:** v3.70.3 do `scrum-team-plugin`
> **Status:** **Aprovado em 11/12/2026** (D1, D2, D6 e D7 decididas pela recomendação; congelamento D2 liberado). D3–D5 ficam para antes das Entregas 3 a 5. Entrega 1 em execução
> **Versão-alvo:** Entrega 1 = **v3.71.0** (D6: consumo antes do `plano-api-design.md`); as demais, as próximas livres, conforme a §0.2
> **Rota:** `/review`. O SM é dono do processo do run (`sprint-run.md`, `run.ps1`); o Arquiteto, do modelo do plano e do `plan.ps1`; o stakeholder, de `hooks/` e `scripts/metrics/`
> **Data de elaboração:** 08/12/2026
> **Base da medição:** transcripts do garden de 23/11 11:36 a 08/12 07:49 (sprints 7, 8 e 9; plugin 3.65.14 a 3.70.3), perfil `.claude-pessoal`, preço de API da tabela do `transcript-metrics.js`. **US$ 259,6 na janela**, Arquiteto Opus 56 %

---

## 0. Roteiro de execução

### 0.1 Antes de começar (conferir, não presumir)

- [x] O stakeholder liberou o congelamento D2 e decidiu a §8 (11/12: D1, D2, D6, D7).
- [x] `develop` atualizada. As branches saem dela (R18). Entrega 1: `feat/v3.71.0` de `ca4d88a`.
- [x] **Os trechos citados ainda estão onde o plano diz** (11/12, na v3.70.4: as linhas do `run.ps1` andaram ~3). O plano foi escrito sobre a v3.70.3 e cita linhas aproximadas. Conferir: `run.ps1` `Update-DevCounter` (~l. 325) e as chamadas com `'fail'` (~l. 1381, 1416, 1548, 1813), o escalonamento no `start` (~l. 1225–1232), a montagem da ficha (~l. 2335–2354), `lib.ps1` `Get-PlanGuide` (~l. 3695) e `Get-KnowledgeDigest` (~l. 4127), `plan.ps1` regra 26 (~l. 470–535), `common.ps1` `$script:ModelRoles` (~l. 697).
- [x] **Medição de referência reproduzível** (11/12: bate, menos as reprovações do `plan.ps1`, 95 e não 46, já corrigidas na §2): a Entrega 1 traz os comandos `reads` e `ops` para o `transcript-metrics.js` (M8). Rodar os dois na janela da §2 e conferir que dão os números da §2, com diferença de até 5 %. A §6 compara com eles.
- [x] Ler `rituals/review-contract.md` (R17–R19) e o modelo `roles/scrum-master/templates/process-change.md`. Conferir o tamanho do bloco vivo do `process-changelog.md` contra a barreira R17.

### 0.2 Ordem das entregas

| Entrega | Versão | O que entra | Changelog do processo | Economia estimada na janela |
|---|---|---|---|---|
| **1** | próxima **minor** livre | M1 escalonamento do dev · M2 task-runner em Haiku · M8 medição | **sim** (SM) | ~US$ 41 (16 %) |
| **2** | **patch** seguinte | M3 ficha enxuta · M5 causa do template relido | não | ~US$ 3 a 4, e a ficha volta a caber numa leitura |
| **3** | próxima **minor** | M4 esqueleto do plano e contagem gravada pelo `plan.ps1` | **sim** (Arquiteto) | ~US$ 5 a 8 no Opus |
| **4** | próxima **minor** | M6 o `verify full` sai do dev | **sim** (SM + Dev) | ~US$ 1,3 depois da M1, e menos espera com contexto grande |
| **5** | **patch**, só depois de medir a 3 | M7 índice dos documentos do time | não | ainda não estimada (§5) |

A Entrega 1 vem antes porque é a de maior retorno, com a menor mudança. As outras saem em série: cada uma é medida num sprint do garden antes da próxima, salvo decisão contrária do stakeholder.

### 0.3 Em cada entrega

1. Escrever as mudanças (§4).
2. R18: `version` em `.claude-plugin/plugin.json`, o banner "Versão atual" do `README.md` e a entrada no topo do `CHANGELOG.md`, os três na mesma versão.
3. Nas minors: entrada do `process-changelog.md` no modelo, com o bloco de evidência (R19), citando os números da §2.
4. Suíte: `powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach` e depois `... -Wait '<pasta>'`. Passou com `0 falharam` e `FIM exit=0`, com o C3 incluído.
5. Commit e push só a pedido do stakeholder. PR para `develop`.
6. Atualizar a memória `medicao-leituras-s7-s9` com a branch, o commit e o que falta medir.

---

## 1. Contexto e objetivo

O stakeholder perguntou onde mais o plugin pode economizar token. A hipótese inicial era que os documentos grandes de processo (`working-rules.md` 108 KB, `sprint-run.md` 75 KB, `artifact-ownership.md` 72 KB) pesavam. **A medição a refutou:** somados, os arquivos do plugin custaram US$ 5,4 na janela. O `working-rules.md` não foi lido nenhuma vez, e o `sprint-run.md` custou US$ 0,04.

O custo está em quatro lugares, todos medidos:

1. **modelo mais caro que o trabalho pede:** o dev escalado para Sonnet por GAPs que não são dele, e o executor de Task em Sonnet fazendo trabalho mecânico;
2. **a ficha do Arquiteto:** maior que o template que ela veio substituir, e lida em partes;
3. **o laço do plano:** voltas de escrever, rodar o `plan.ps1` e consertar no Opus, por falta de estrutura;
4. **esperas com contexto grande:** o dev chamando o `verify full` de novo até ele terminar, e o executor regravando o cache a cada volta de agente.

**Objetivo:** cortar esses quatro custos sem mudar o que o processo prova. Nenhuma regra de evidência, de portão ou de qualidade fica mais fraca.

**Fora do escopo:** os documentos de processo (refutados); o nível de raciocínio (`effort`) por agente e o tamanho do prompt de cada agente (não medidos, §7); a questão estrutural do benchmark (P-r2 contra N-forte, ainda sem rodar).

---

## 2. Diagnóstico medido (base da comparação)

### 2.1 Custo por papel na janela

| Papel · modelo | Chamadas | US$ | % |
|---|---|---|---|
| Arquiteto · Opus | 2.384 | 145,5 | 56 % |
| dev · Sonnet | 711 | 29,4 | 11 % |
| QA · Sonnet | 669 | 22,6 | 9 % |
| task-runner · Sonnet | 736 | 21,8 | 8 % |
| PO · Sonnet | 333 | 12,9 | 5 % |
| dev · Haiku | 2.223 | 5,7 | 2 % |
| sessão · Haiku | 2.330 | 4,8 | 2 % |
| demais | — | 17,0 | 7 % |

### 2.2 Os achados que viram mudança

| # | Achado | Número | Mudança |
|---|---|---|---|
| A1 | O escalonamento conta **todo 🔺 GAP** como falha de papel e **nunca zera** | 64 GAPs do dev: design 26, scenario 23, environment 7, process 5, appearance 3, **nenhum de capacidade do dev**. 17 de 30 Tasks escalaram, com 52 instâncias em Sonnet (US$ 25,75 no `usage.jsonl`) que em Haiku custariam ~US$ 4. A T-120 teve 13 "falhas" e continuou com GAP no Sonnet | M1 |
| A2 | O executor de Task faz trabalho mecânico em Sonnet | 71 instâncias, US$ 21,78. **68 % é cache gravado**: cada volta de agente passa do TTL de 5 min. Saída média de 386 tokens por chamada. 326 `run.ps1` e 242 `Agent`. A sessão principal do run já roda em Haiku | M2 |
| A3 | A ficha tem 64 a 100 KB, e ~40 KB são iguais em toda Task | guia de escrita e esqueleto 15,3 KB, regras 6,6 KB, `knowledge.md` inteiro 9,9 KB (sem filtro, embora as armadilhas ao lado sejam filtradas), `test-ids.md` inteiro 7,7 KB, História inteira 5 a 13 KB. 18 das 38 leituras foram em partes (acima de ~55 mil caracteres o Read não lê de uma vez). US$ 5,2 só para manter a ficha no contexto | M3, M4 |
| A4 | O Arquiteto relê o template mesmo com o guia na ficha | `implementation-plan.md` lido 13 vezes, US$ 1,45 | M5 |
| A5 | O laço do plano é por estrutura | 191 execuções do `plan.ps1` em 79 instâncias, **95 reprovadas** (exit ≠ 0, conferido pelo `ops` em 11/12; os "46" da primeira medição vinham de uma heurística), duas instâncias com 21. Linhas reprovadas: contagem 28, blocos 20, render 17, envelope 16, desenho 8, ambiente 8, premissa 5, risco 5. Regras citadas nelas: 26 ×29, 21 ×15, 33 ×14. Execuções do `plan.ps1` custaram US$ 8,7 e Edits do plano US$ 6,7 | M4 |
| A6 | O dev espera o `verify full` chamando de novo | 258 chamadas voltaram RODANDO: 87 em Sonnet (US$ 8,67) e 171 em Haiku (US$ 1,32). Cada uma reprocessa o contexto do dev, de 50 a 100 mil tokens | M6 |
| A7 | O Arquiteto usa o Grep para navegar nos documentos do time | 1.812 Greps. Cerca de 500 em `.team-project` procurando cabeçalhos (`^## D-`, `^#{2,3}`), mutações (`M1\|M2`) e cenários (`SC-34[45]`), 159 no plugin (seções de standards) e ~630 no código | M7 |

Custo da leitura = o resultado carregado no contexto (cache gravado mais o lido nas chamadas seguintes), calibrado em ~2,1 a 2,2 caracteres por token.

---

## 3. Decisões de desenho

1. **O modelo sobe pela falha de quem executa, não pela de quem planejou.** GAP é o comportamento que o plugin pede do dev (R4, R9), e ele não pode empurrar o dev para um modelo mais caro.
2. **Script faz o que é estrutura; o modelo faz o que é julgamento.** Seções e campos obrigatórios, contagens e espera vão ao script. Conteúdo do plano, cenários e decisões de GAP continuam com o modelo.
3. **Quem espera deve ser barato e ter contexto pequeno.** A espera vai ao watcher (Haiku), não ao dev nem ao Arquiteto.
4. **Tudo pode ser desfeito por configuração**, sem editar o plugin: chave no `models.json` (M2) e chave no `guards.json` nos limites novos (M3).
5. **Cada entrega tem número de campo.** Sem a medição da §6, a entrega seguinte não começa, salvo decisão do stakeholder.

---

## 4. Mudanças por entrega

### Entrega 1 (minor): escalonamento, executor em Haiku e medição

#### M1 · Escalonamento do dev pela falha do dev

**Hoje** (`run.ps1`): o `start` sobe o dev para Sonnet com `fail ≥ 2` no bloco. O `fail` soma no `done -Result gap` (~l. 1416), na evidência reprovada (~l. 1813) e no veredito APP (~l. 1381, ~l. 1548), e nunca zera.

**Muda:**
1. `done -Result gap` deixa de somar `fail`. Soma num campo novo, `gap`, que vai ao relatório e não decide modelo.
2. Cada `fail` grava a assinatura do plano: `planSig` = SHA-256 do arquivo do plano naquele momento, no `handoff/<ID>.json`. No `start`, se o plano mudou desde a última falha, `fail` volta a 0 e o `run-log.md` ganha a linha "plano emendado: o escalonamento recomeça".
3. *(D1)* O Sonnet vale para **uma** instância: o `start` que dispara em Sonnet zera o `fail` depois de gravar a decisão. Uma nova escalada pede duas novas falhas.
4. A chave `developer` do `models.json` continua vencendo, como hoje.

**Arquivos:** `scripts/checks/run.ps1` (contador, `start`, `done`), `roles/scrum-master/process/sprint-run.md` (l. ~226, "Escalonamento do dev"), `roles/scrum-master/process/fix-run.md` (se citar o escalonamento), `CHANGELOG.md`, `process-changelog.md`.

**Suíte** (`run-check-tests.ps1`):
- 3 GAPs seguidos → o `start` dispara sem `-Model sonnet`;
- 2 reprovações no `done` → Sonnet;
- 2 reprovações, plano emendado, `start` → sem Sonnet;
- *(D1)* Sonnet, depois 1 reprovação → sem Sonnet;
- `models.json` com `developer` → a chave vence;
- `handoff/<ID>.json` antigo, sem `planSig` nem `gap`, é lido sem erro.

#### M2 · Executor de Task em Haiku, com volta pela configuração

**Hoje:** `agents/task-runner.md` traz `model: sonnet`. O `task-runner` não é chave do `models.json` (`common.ps1` `$script:ModelRoles`), e a G17 não o confere.

**Muda:**
1. `agents/task-runner.md`: `model: haiku`.
2. `task-runner` entra em `$script:ModelRoles` (`hooks/common.ps1`). A chave nova é `"task-runner"`, **não** `"executor"`: `executor` já é a chave do perfil Arquiteto executor.
3. A linha de disparo que o `run.ps1 next` imprime (`Get-AgentDispatchText`) leva o modelo do `models.json` quando a chave está ligada, e a G17 confere.
4. `deliverables/team-project/models.json`: chave `"task-runner": ""` e a frase no `_comentario`. O `models.ps1` mostra o modelo em vigor.

**Arquivos:** `agents/task-runner.md`, `hooks/common.ps1`, `hooks/pre-tool.ps1` (G17, se a lista de papéis estiver lá também), `scripts/checks/models.ps1`, `deliverables/team-project/models.json`, `roles/scrum-master/process/sprint-run.md` (l. ~155, "`model: sonnet`"), `how-to.md` (linha da G17: "vale para 8 papéis" passa a 9), `README.md` (se listar o modelo do executor).

**Suíte** (`run-guard-tests.ps1`):
- G17 nega o disparo do task-runner com modelo diferente do `models.json`;
- G17 cala sem a chave;
- `models.ps1` lista o task-runner.

**Risco e volta:** se o Haiku escolher mal a rota, `"task-runner": "sonnet"` no `models.json` do projeto desfaz a troca sem versão nova. O que conferir no campo está na §6.

#### M8 · Medição reproduzível

**Muda:** dois comandos novos no `scripts/metrics/transcript-metrics.js`:
- `reads`: custo de cada leitura (Read) carregada no contexto, por papel e por arquivo, com o número de leituras em partes e a calibração de caracteres por token;
- `ops`: custo por operação e papel (script chamado no PowerShell, arquivo editado, tipo de Grep), os modos e resultados do `verify` do dev, as execuções e reprovações do `plan.ps1` por regra e os pares de subcomandos do `run.ps1` no executor.

A origem são os scripts da sessão de 08/12 (`reads.js`, `ops.js`, `ops2.js`, `tr.js`). Atualizar o `scripts/metrics/README.md`.

**Arquivos:** `scripts/metrics/transcript-metrics.js`, `scripts/metrics/README.md`. Não roda dentro do time e não muda processo.

### Entrega 2 (patch): ficha enxuta

#### M3 · Só o que vale para a Task entra na ficha

**Muda:**
1. **Conhecimento filtrado:** `Get-KnowledgeDigest($Root)` passa a receber a Task e os arquivos da ficha. Entram só os K-<n> com "vale para" `todas`, o T-ID ou um glob que case os arquivos, com a mesma lógica das armadilhas (`run.ps1` ~l. 914). Abaixo da lista vai uma linha "outros N K-<n> em `architect/knowledge.md`".
2. **Teto por trecho:** em `Get-FichaExcerpts`, um trecho acima de `guards.json` → `run.fichaExcerptMaxLines` (padrão 80) é cortado, com a linha "… linhas a–b omitidas: abra com offset e limit".
3. **Standards do plugin por seção:** um trecho de arquivo do plugin (`standards/…`) entra só pela seção que a faixa da ficha aponta. Se a faixa cobre o arquivo inteiro, entra o índice de seções com as linhas.
4. **História pelos critérios:** o modelo do breakdown (`roles/architect/templates/breakdown.md`) pede a faixa dos critérios da História que a Task cobre, não a História inteira.
5. **Aviso de tamanho:** o `run.ps1 next` registra no `run-log.md` a ficha acima de 50 KB, porque o Read a leria em partes.

**Arquivos:** `scripts/checks/lib.ps1`, `scripts/checks/run.ps1`, `roles/architect/templates/breakdown.md`, `deliverables/team-project/README.md` (chave nova do `guards.json`).

**Suíte:** a ficha de uma Task com 3 K-<n> (1 `todas`, 1 que casa, 1 que não casa) traz 2; trecho de 200 linhas sai cortado em 80, com a linha de omissão; faixa que cobre um standard inteiro vira índice de seções.

**Meta:** ficha ≤ 40 KB na mediana, nenhuma leitura em partes. Com a M4, o guia de 15 KB também sai.

#### M5 · Por que o template é relido

**Primeiro investigar, depois mudar.** Pelo comando `ops` (M8), listar as 13 leituras de `implementation-plan.md` (e as de `fix-plan.md`) com o que veio antes de cada uma: prompt de `/arc question`, plano do fix, mensagem do `plan.ps1` citando o template, ou o próprio `architect.md` mandando abrir. Para cada causa:
- mensagem do `plan.ps1` → a mensagem passa a trazer a regra inteira, sem mandar abrir o template;
- modo GAP ou fix sem guia → o recorte desses modos leva o guia, ou a M4 leva o esqueleto;
- instrução do `architect.md` → ajustar a abertura.

**Arquivos:** os que a investigação apontar. Registrar a causa no `CHANGELOG.md`.

### Entrega 3 (minor): esqueleto do plano e contagem gravada

#### M4a · O `run.ps1 next` escreve o esqueleto do plano

**Hoje:** a ficha traz o "Guia de escrita do plano" (15,3 KB de esqueleto mais 6,6 KB de regras), e o Arquiteto escreve o plano do zero. As reprovações estruturais (regras 36, 24, 21 e 33) fazem as voltas.

**Muda:**
1. Ao montar a ficha, o `run.ps1 next` grava `sprints/<n>/plan/<ID>-<slug>.md`, com o slug tirado do título da Task, contendo o **esqueleto do tipo da Task**:
   - plano pleno ou leve;
   - com tela: os campos `**Layout novo:** <<sim | não>>`, a tabela **Render real** e o **Envelope de medidas**;
   - o cabeçalho já preenchido com o que vem da ficha e do backlog: Task, História, **Arquivos tocados:** da ficha, **Cenários:**, **Decisões:** do sprint, **Comandos da Task** do `guards.json`;
   - a §2a com uma linha `- <<new | reuses | extends>>: \`<arquivo>\`` para cada arquivo da ficha;
   - cada campo de julgamento marcado `<<preencher: …>>`, com a frase da regra.
2. **Regra nova do `plan.ps1` (39):** um plano com `<<preencher` reprova, e a mensagem lista as linhas. O esqueleto sozinho nunca passa.
3. A ficha deixa de trazer o esqueleto e mantém só "Regras: a primeira frase de cada uma". O prompt do Arquiteto passa de "escreva o plano em…" para "complete o plano em <caminho>".
4. O plano externo (`external-plan.ps1`, pacote) leva o mesmo esqueleto.

**Arquivos:** `scripts/checks/run.ps1`, `scripts/checks/lib.ps1` (`New-PlanSkeleton`; `Get-PlanGuide` sem o esqueleto), `scripts/checks/plan.ps1` (regra 39), `roles/architect/templates/implementation-plan.md` (regra 39 e a nota de que o esqueleto é gerado), `agents/architect.md` (abertura pela ficha e pelo esqueleto), `roles/architect/README.md` (modo plano), `scripts/checks/external-plan.ps1`.

#### M4b · Contagem medida pelo script

**Hoje:** o Arquiteto escreve `- Contagem: \`<regex>\` em \`<glob>\` → <n>` com o número à mão, e o `plan.ps1` reconta e reprova quando o número diverge.

**Muda:**
1. A linha aceita `→ ?`.
2. `plan.ps1 -Fill` mede as contagens `→ ?` e grava o número no plano. Isso vale **só** para `?`: um número escrito pelo Arquiteto continua sendo conferido.
3. O `run.ps1 next` manda o Arquiteto rodar `plan.ps1 -Fill -Plan <caminho>` em vez do `plan.ps1` simples.
4. As premissas `P<k> · medido:` **não** mudam: medir uma premissa é julgamento, e a regra 26 continua a mesma para elas.

**Arquivos:** `scripts/checks/plan.ps1`, `roles/architect/templates/implementation-plan.md` (regra 26), `scripts/checks/run.ps1` (texto do "depois:").

**Antes de escrever:** separar, pelo `ops`, quantas citações da regra 26 foram de contagem e quantas de premissa. Se a contagem for minoria, a M4b fica pequena, e a entrega diz isso no `CHANGELOG.md`. *Medido em 11/12 (janela da §2):* 28 linhas `contagem` reprovadas contra 5 de `premissa`, então a contagem é a maioria.

**Suíte:**
- o esqueleto gerado para Task com tela e sem tela reprova só pela regra 39;
- esqueleto preenchido passa;
- `→ ?` com `-Fill` grava o número e passa;
- número errado continua reprovando;
- `-Fill` não toca o que não é `?`;
- plano externo com esqueleto.

### Entrega 4 (minor): o `verify full` sai do dev

#### M6 · A espera do `full` e da mutação vai ao watcher

**Hoje** (`agents/developer.md` item 6): o dev roda o `focused` durante o bloco e, no fim, o `full` e a mutação, uma vez cada. O `verify` roda em processo próprio e volta exit 3 (RODANDO) depois de até 480 s, e o dev chama de novo até terminar.

**Muda (sprint run; D4 para o fix run):**
1. O dev termina o bloco no `focused` verde e fecha com `run.ps1 done -Result ok`. Ele não roda mais `-Mode full` nem `-Mode mutation` no run.
2. O `run.ps1 done`, sem `full` verde para a árvore atual, dispara `verify -Mode full` e depois `-Mode mutation` (os dois já rodam em processo próprio) e imprime a linha de espera do protocolo (watcher com `run.ps1 wait`). O executor encerra o turno.
3. Na volta, o `run.ps1 done` lê o `result.json`:
   - verde → segue como hoje (`close.ps1 -Apply`). Desde a v3.64.0, o R7 se decide pela prova no `result.json`, sem a saída colada;
   - vermelho → dev em instância nova, pelo cartão, com a falha no topo. Conta como `fail`, porque é falha real do código.
4. Fora do run (`/dev` à mão), nada muda.

**Arquivos:** `scripts/checks/run.ps1` (`done`, estado "verificando" no registro de espera), `agents/developer.md` (item 6), `roles/developer/README.md`, `agents/task-runner.md` (o estado novo), `roles/scrum-master/process/sprint-run.md` (ciclo da Task e protocolo de espera), `hooks/pre-tool.ps1` (a G14 nega ao dev no run o `verify -Mode full|mutation`, com a mensagem "o run.ps1 done roda"), `scripts/checks/close.ps1` (conferir se lê a prova do `result.json` também para a mutação; se não ler, ajustar).

**Suíte:**
- `done` sem `full` verde → dispara o `full`, grava a espera e imprime a linha do watcher;
- `done` com `full` verde para a árvore → fecha direto;
- `full` vermelho → instância nova com a falha no cartão e `fail + 1`;
- G14 nega o `full` ao dev no run e libera fora dele.

**Risco:** um `full` vermelho custa uma instância nova do dev, que relê o cartão, em vez de corrigir no mesmo contexto. Na janela foram 18 `full` vermelhos contra 59 verdes. Se a proporção subir, a M6 volta a valer só para a mutação.

### Entrega 5 (patch, depois de medir a 3): índice dos documentos do time

#### M7 · Índice gerado antes de cada disparo do Arquiteto

**Muda:** um script novo, `scripts/checks/index.ps1`, grava `.team-project/sprints/<n>/index.md` com uma linha por entrada (`arquivo:linha — título`) para:
- as decisões `D-<k>` do sprint;
- os cabeçalhos de seção dos planos do sprint;
- as mutações `M<k>` de cada plano;
- os cenários `SC-<n>` → `.scn:linha`;
- os `K-<n>`;
- as seções dos standards da stack do projeto.

O `run.ps1 next` o refaz antes de disparar o Arquiteto, e a ficha e o cartão de GAP ganham uma linha apontando para ele.

**Antes de fazer:** medir pelo `ops` se, depois da Entrega 3, o Grep do Arquiteto em `.team-project` continua perto de 500 na janela equivalente. Se caiu com o esqueleto, a M7 não entra.

**Arquivos:** `scripts/checks/index.ps1` (novo), `scripts/checks/run.ps1`, `agents/architect.md` (uma linha), suíte.

---

## 5. Estimativas e o que elas supõem

| Mudança | Estimativa | Suposição |
|---|---|---|
| M1 | −US$ 21 | as mesmas 626 chamadas em Haiku. Parte das instâncias some, porque o Sonnet não resolvia GAP de plano. A estimativa não conta isso, então tende a ser conservadora |
| M2 | −US$ 20 | o mesmo perfil de chamadas em Haiku (1/20 do preço por token). Não conta chamadas a mais se o Haiku errar uma rota |
| M3 | −US$ 2 a 3 | ~20 KB a menos por ficha × 38 leituras, mais as leituras em partes que somem |
| M4 | −US$ 5 a 8 | metade das 46 reprovações some, com o Edit e a nova execução de cada uma no Opus, e a ficha perde 15 KB |
| M5 | −US$ 1,4 | as 13 leituras somem |
| M6 | −US$ 1,3 (depois da M1) | as 171 chamadas RODANDO em Haiku somem. O ganho maior é a cota e o relógio de contexto grande, que o US$ não mostra |
| M7 | não estimada | depende do que sobra de Grep depois da M4 |

Os números são de uma janela de três sprints com versões diferentes do plugin (3.65.14 a 3.70.3). Eles servem para ordenar as mudanças, não como promessa.

---

## 6. Medição de campo (garden, sprint seguinte a cada entrega)

Rodar `transcript-metrics.js cost`, `reads` e `ops` na janela do sprint e comparar por **Task fechada**, porque os sprints têm tamanhos diferentes.

| Indicador | Base (S7–S9) | Meta | Entrega |
|---|---|---|---|
| Instâncias de dev em Sonnet / instâncias de dev | 52 / 149 (35 %) | ≤ 10 % | 1 |
| US$ do task-runner por instância (mediana) | 0,248 | ≤ 0,03 | 1 |
| **Freio de qualidade:** GAPs do dev por Task | 64 / 30 ≈ 2,1 | não subir | 1 a 4 |
| **Freio de qualidade:** negações das guardas ao task-runner · pares `done→done` do executor (o mesmo `done` repetido) · Task parada sem motivo | G7 ×3, G8 ×3 · 34 em 182 `done` · (contar no `run-log.md`) | não subir | 1 |
| Ficha (mediana, KB) · leituras em partes | ~64 KB · 18 / 38 | ≤ 40 KB · 0 | 2, 3 |
| Leituras do template pelo Arquiteto | 13 | 0 | 2 |
| Execuções do `plan.ps1` por plano · reprovadas | 191 / 79 instâncias · 95 | ≤ 1,5 · −50 % | 3 |
| Chamadas do dev que voltam RODANDO | 258 | 0 no run | 4 |
| `full` vermelho → instância nova | 13 vermelhos / 55 com resultado (24 %); 21 de ambiente | ≤ 25 % dos `full` | 4 |
| Grep do Arquiteto em `.team-project` por plano | ~500 na janela (normalizar por plano no `ops`) | −50 % | 3, 5 |

Se um freio de qualidade subir, a entrega correspondente é revista antes da próxima.

---

## 7. Fora do escopo, com o motivo

- **Documentos grandes de processo:** custaram ~US$ 0,07 na janela. Refutado.
- **`effort` por agente:** não medido. Para entrar, precisa de um experimento com braço de controle, porque o efeito em GAP e retrabalho não se estima.
- **Prompt fixo de 13 a 15 KB por agente:** não medido, e provavelmente pequeno. Fica para depois da Entrega 3, quando o `architect.md` muda de qualquer jeito.
- **Exploração do código pelo Arquiteto** (~630 Greps e US$ 10 de Read em `.ts`): é julgamento, não estrutura. As M3, M4 e M7 tiram o que é navegação; o resto é o custo de planejar.
- **Benchmark (P-r2 contra N-forte):** continua sem rodar. Nada deste plano responde se o desenho multiagente compensa.

---

## 8. Decisões do stakeholder

| # | Pergunta | Recomendação |
|---|---|---|
| D1 | O Sonnet vale para uma instância só (o contador zera depois dela) ou para todas as seguintes, até o plano mudar? | **Uma só.** Se o Sonnet também falhar, a causa quase sempre está no plano ou no cenário |
| D2 | O executor vai direto para Haiku, com volta pelo `models.json`, ou fica um sprint em Haiku em modo piloto, com Sonnet como padrão? | **Direto para Haiku.** A sessão do run já orquestra em Haiku, e a volta é uma chave |
| D3 | O esqueleto do plano é escrito pelo `run.ps1 next` ou por um comando que o Arquiteto chama? | **Pelo `run.ps1 next`.** O Arquiteto abre um arquivo pronto, e o slug sai do título |
| D4 | A M6 vale também para o fix run? | **Primeiro só o sprint run.** O fix run entra depois de um sprint medido |
| D5 | A M7 (índice) entra só se o Grep não cair com a Entrega 3? | **Sim.** É a mudança com o ganho menos certo |
| D6 | Ordem com o `plano-api-design.md`, que também quer a v3.71.x | **Entrega 1 primeiro:** é pequena, mexe em consumo e não toca os standards. O plano de API segue depois, e as Entregas 3 e 4 saem depois dele ou entre as etapas dele |
| D7 | O congelamento D2 conta como liberado, já que a v3.70.3 roda no sprint 9 desde 07/12? | Decide o stakeholder |

**Decididas em 11/12/2026:** D1 uma só · D2 direto para Haiku · D6 Entrega 1 primeiro (v3.71.0) · D7 liberado. D3, D4 e D5 ficam em aberto até antes das Entregas 3 a 5.

---

## 9. Riscos

| Risco | Efeito | Como pegar | Volta |
|---|---|---|---|
| O Haiku no executor escolhe a rota errada | Task parada ou disparo errado | freios da §6; G17, G19 e G20 negando | `"task-runner": "sonnet"` no `models.json` |
| Sem escalar por GAP, o dev Haiku não entende um plano correto | mais GAPs "design" na mesma Task | GAPs por Task (freio) | a escalada por reprovação continua; se não bastar, um GAP repetido com o mesmo plano volta a contar |
| O esqueleto empurra o Arquiteto a preencher por obrigação (§2a, envelope) | plano maior, com campo vazio de sentido | tamanho do plano e GAPs de design | os campos do esqueleto seguem as regras que já existem: nada novo é exigido |
| `full` vermelho custa uma instância nova do dev | mais instâncias em Task com suíte instável | indicador "`full` vermelho → instância nova" | a M6 só para a mutação |
| A ficha cortada esconde um trecho que o Arquiteto precisava | mais leituras com offset | leituras do Arquiteto fora da ficha (`reads`) | aumentar `run.fichaExcerptMaxLines` no projeto |
| Números citados com linha mudam até a execução | edição no lugar errado | §0.1 | — |
