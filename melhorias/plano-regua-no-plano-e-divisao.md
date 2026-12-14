# Plano: a régua de qualidade decidida no plano, e a divisão que reaproveita o plano pai

> **Versão base:** v3.73.2 do `scrum-team-plugin`
> **Status:** **Aprovado em 13/12/2026**, D1 a D7 pela recomendação. C = v3.73.3 (mesclada, PR #301); A = v3.74.0 (mesclada, PR #303: R1 a R4; a R5 não entra, D2; a árvore do início vem do git, pelo primeiro commit da Task, sem gravar nada no `start`); B = v3.75.0 (`feat/v3.75.0`: D-1 e D-2, regra 40, `run.splitPlanCopy`; a Base: fora da forma volta ao Arquiteto antes do plano)
> **Versão-alvo:** Entrega A = próxima **minor** livre (v3.74.0); Entrega B = a **minor** seguinte (v3.75.0, recomendação da D5), ou patch se a D5 dispensar o changelog do processo
> **Rota:** `/review`. O Arquiteto é dono do modelo do plano, do `plan.ps1` e da régua no plano; o SM, do run (`sprint-run.md`, `run.ps1`); a régua (`quality-lib.ps1`, `standards/quality-measure.md`) é do QA com o Arquiteto
> **Base da medição:** transcripts do garden de 08/12 07:49 a 13/12 08:31 (trecho do sprint 9 depois da medição do `plano-consumo-medido.md`; plugin 3.71.0 a 3.73.1), perfil `.claude-pessoal`, preço de API da tabela do `transcript-metrics.js`. **Arquiteto: US$ 19,2 de 23,1 (83 %), 23 instâncias**

---

## 0. Roteiro de execução

### 0.1 Antes de começar (conferir, não presumir)

- [x] O stakeholder decidiu a §8 (13/12: D1 a D7 pela recomendação).
- [ ] `develop` atualizada. As branches saem dela (R18).
- [ ] **Os trechos citados ainda estão onde o plano diz** (linhas da v3.73.2):
  - `quality-lib.ps1` Q6, `$isNew = $ol.Contains($a)` (~l. 655);
  - `quality-phases.ps1` `Get-QmTaskLines` (~l. 189);
  - `plan.ps1`: `$light` (~l. 48), regra 38 (~l. 265–319), regra 22 (~l. 428);
  - `run.ps1`: `Write-SplitAction` (~l. 762–783), o prompt do plano com **Base:** (~l. 2425–2427), a seção "Medidas — régua de qualidade" da ficha;
  - modelo `implementation-plan.md`: regras 22 e 38 e a §9.
- [ ] **Onde o run grava a árvore do início da Task** (`handoff/<ID>.json` ou o registro do `start`). A D1 precisa dela. Se não grava, o `start` passa a gravar, e isso entra na Entrega A.
- [ ] **A regra 39 do `plan.ps1` já é a do Contrato HTTP** (`plano-api-design`). As regras novas deste plano são a 38c, a 38d e a 40. A M4 do `plano-consumo-medido.md` (marca `<<preencher`) passa a usar a mesma regra 40 quando sair.
- [ ] Ler `rituals/review-contract.md` (R17–R19). Conferir o bloco vivo do `process-changelog.md` contra a barreira R17.

### 0.2 Ordem das entregas

| Entrega | Versão | O que entra | Changelog do processo | Economia medida no trecho |
|---|---|---|---|---|
| **A** | próxima **minor** | R1 a função "nova" pela árvore do início · R2 régua do plano também na trilha leve · R3 folga do arquivo · R4 saída prevista que o dev executa | **sim** (Arquiteto) | até ~US$ 5,0 (26 % do Arquiteto) e horas do dev |
| **B** | **minor** seguinte (D5) | D-1 a divisão grava os planos filhos a partir do plano pai · D-2 o Arquiteto só ajusta o recorte | **sim** (SM + Arquiteto), pela D5 | ~US$ 2,5 a 3 (13 a 16 % do Arquiteto) |
| **C** | **patch** (pode sair antes de A e B, D7) | K1 a tabela de consumo do kanban separa o cache lido do que foi processado de novo e mostra o custo · K2 a mesma separação no `consumption.md` e no `/team-usage` · K3 uma tabela de preço só | não | nenhuma: é para enxergar o custo (e medir A e B) |

A Entrega A vem antes porque é a de maior retorno e a que tira mais tempo do dev. As duas são independentes: a B pode sair primeiro se o stakeholder preferir (D4).

### 0.3 Em cada entrega

1. Escrever as mudanças (§4).
2. R18: `version` em `.claude-plugin/plugin.json`, o banner "Versão atual" do `README.md` e a entrada no topo do `CHANGELOG.md`, os três na mesma versão.
3. Nas minors: entrada do `process-changelog.md` no modelo, com o bloco de evidência (R19), citando os números da §2.
4. Suíte: `powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach` e depois `... -Wait '<pasta>'`. Passou com `0 falharam` e `FIM exit=0`, com o C3 incluído.
5. Commit e push só a pedido do stakeholder. PR para `develop`.
6. Atualizar a memória `medicao-leituras-s7-s9` com a branch, o commit e o que falta medir.

---

## 1. Contexto e objetivo

As Entregas 1 a 3 do `plano-consumo-medido.md` fizeram efeito no garden: depois de 08/12, o plano médio do Arquiteto caiu de US$ 1,98 para 1,29 e a decisão de GAP, de 0,69 para 0,55. O dev quase não sobe mais para Sonnet, e o executor de Task em Haiku custa centavos. Por isso o Arquiteto passou a ser **83 % do custo**, e dois gastos dele, que o plano de consumo não previa, ficaram visíveis:

1. **A régua de qualidade só aparece no `verify full`, depois da construção.** O plano não a enxerga a tempo, o dev bate nela e abre GAP, e o Arquiteto decide em instância nova. Às vezes é preciso mais de uma volta.
2. **A divisão pela regra 22 joga fora o plano pai.** O plano grande é reprovado só pelo tamanho, e cada metade é replanejada do zero no Opus, embora o conteúdo já esteja decidido e escrito.

3. **A tabela de consumo do kanban não deixa ver o custo.** A coluna Tokens soma, com o mesmo peso, a entrada, o cache gravado, o cache lido e a saída. O cache lido é ~90 % desse número e é a parte mais barata. No S9, pela tabela, o Arquiteto (42,2 M) e o dev (38,4 M) parecem custar quase o mesmo; pelo preço, o Arquiteto custou US$ 42,44 e o dev US$ 2,63, 16 vezes menos (§2.4).

**Objetivo:** levar a decisão da régua para o plano e reaproveitar o plano pai na divisão, sem afrouxar nenhum limite da régua nem o teto de 30 KB; e mostrar no kanban o que foi cache e o que foi custo.

**Fora do escopo:** a ficha enxuta (Entrega 2 do plano de consumo), o esqueleto do plano (M4), o índice dos documentos (M7), o `effort` do Arquiteto e a investigação do prefixo gravado a cada instância (13,8 mil tokens na 1ª chamada, US$ 1,6 no trecho), que fica para um plano próprio se a medição pedir.

---

## 2. Diagnóstico medido (base da comparação)

### 2.1 O Arquiteto no trecho, por tipo de disparo

| Tipo | Instâncias | US$ | % | Média |
|---|---|---|---|---|
| Plano | 9 | 11,65 | 61 % | 1,29 |
| Decisão de GAP, reprovação ou impasse | 9 + 2 | 6,68 | 35 % | 0,61 |
| Divisão | 2 | 0,74 | 4 % | 0,37 |
| Correção de ficha | 1 | 0,12 | 1 % | 0,12 |

Composição do custo do Arquiteto: cache gravado 44 %, saída 34 %, cache lido 22 %.

### 2.2 Achado A: pareceres pela régua

| Task | O que a régua reprovou | Pareceres do Arquiteto | US$ | Tempo do dev em `verify` |
|---|---|---|---|---|
| T-141 | Q29: `colheita.service.ts` 328 → 351 linhas (já acima de 300, "não cresce"). **Plano leve: a regra 38 não vale na trilha leve** | GAP · R7 repetido · impasse da régua | 2,00 | 51 min |
| T-109a | Q6: `criar` com complexidade 14 (limite 10). **A exceção DT-021 (14) não cobriu: a Task acrescentou um parâmetro, a linha da assinatura passou a ser dela no `git blame`, e a régua julgou `criar` como função nova** | 3 GAPs seguidos (o 3º só descobriu o porquê, lendo `quality-lib.ps1`) | 1,92 | 162 min |
| T-124 | Q25: `lote-sementeira.service.ts` 253 → 308 (o plano previu cerca de 40 linhas a mais e vieram 55). **O arquivo estava abaixo do limite, e a regra 38 só olha arquivo que já passou.** O próprio plano mandava "passou de 300: 🔺 GAP — não comprima" | 1 GAP | 0,67 | 36 min |
| T-130 | Q6 preexistente em arquivo fora do escopo | 1 GAP | 0,45 | 109 min |

**6 dos 9 GAPs decididos no trecho foram da régua: US$ 5,0, 26 % do Arquiteto.** A T-130 já é tratada pela v3.73.0 (régua pelo `git blame`) e fica fora das mudanças. As outras três mostram três furos da regra 38 e um efeito do `git blame` que ninguém previu:

- **F1:** a regra 38 não vale na trilha leve (`plan.ps1` ~l. 274).
- **F2:** a regra 38 só olha arquivo **já acima** do limite; arquivo perto dele, que o plano faz crescer, passa sem saída (`Get-QmFileFacts … .Over`).
- **F3:** a Q6 trata como **nova** a função cuja linha de assinatura é da Task (`$isNew = $ol.Contains($a)`). Mudar a assinatura de uma função que já existia tira dela o teto da linha de base e a exceção. A regra da v3.73.0 queria julgar só o que a Task mudou; aqui ela julga **mais** do que mudou.
- **F4:** quando a régua aperta, o plano só sabe mandar ao GAP. Ele não tem onde escrever a saída prevista para o dev executar.

A ficha da T-124 já trazia a seção "Medidas — régua de qualidade", com `253 × 300`. A informação estava lá, mas nenhuma regra pedia ao plano que decidisse com base nela.

### 2.3 Achado B: divisão que replaneja do zero

| Task | Plano pai (reprovado pela regra 22) | Divisão | Planos filhos, do zero | Total |
|---|---|---|---|---|
| T-142 | 34 KB · US$ 2,50 · 47 mil tokens de saída | 0,32 | a 0,69 · b 1,04 | 4,55 |
| T-138 | 32 KB · US$ 2,09 · 42 mil tokens de saída | 0,43 | a 1,15 · b 0,97 | 4,64 |
| **Soma** | 4,59 | 0,75 | **3,85** | **9,19 (48 % do Arquiteto)** |

O T-138a é o plano da T-138 sem o passo 4: as mesmas seções e quase as mesmas linhas (§1 na l. 20 contra 21, §2a na 37 nas duas, §4 na 63 nas duas). Mesmo assim foi reescrito no Opus, em 14 chamadas e 22 mil tokens de saída. Hoje o `run.ps1` (l. 781) manda explicitamente "Não escreva plano: cada Task nova ganha o seu no run.ps1 next", e o prompt do plano filho (l. 2427) pede "reaproveite os blocos e passos". A reaproveitação depende de o Arquiteto reescrever, e reescrever é o que custa: saída e cache gravado no Opus.

### 2.4 Achado C: a tabela do kanban esconde o custo

`usage.jsonl` do sprint 9 (todas as rodadas; o `usd` é o que a G16 grava, pela tabela do `prices.ps1`):

| Papel | Rodadas | Tokens (o que o kanban mostra) | Cache lido | Cache gravado | Saída | US$ |
|---|---|---|---|---|---|---|
| Arquiteto | 45 | 42,2 M | 38,6 M (91 %) | 3,0 M | 0,6 M | **42,44** |
| dev | 36 | 38,4 M | 31,0 M (81 %) | 6,8 M | 0,6 M | **2,63** |
| QA | 5 | 1,9 M | 1,6 M | 0,3 M | 0,02 M | 1,26 |
| task-runner | 19 | 4,9 M | 3,8 M | 1,0 M | 0,06 M | 1,07 |
| SM | 2 | 0,8 M | 0,7 M | 0,1 M | 0,01 M | 0,48 |

O `usage.jsonl` já grava as quatro partes e o `usd` desde a v3.52.3. O `kanban.ps1` (`Format-Rounds`, l. 135–160) só lê o `processed`. O `consumption.md` mostra o cache lido e a saída na Nota, mas não o cache gravado.

Há ainda **duas tabelas de preço que discordam**: o `prices.ps1` (G16) cobra o cache lido a 0,1× a entrada (Opus 5.5: US$ 0,40/M); o `transcript-metrics.js`, a US$ 0,20/M. Por isso o US$ do registro do time e o da medição dos transcripts não batem.

Também há uma decisão antiga em vigor: na **v3.53.6** o stakeholder decidiu medir o registro do time **pela cota da assinatura, não por US$**. As colunas de cota existem no `consumption.md`, mas saem "—" no garden. A D6 revê isso.

---

## 3. Decisões de desenho

1. **A régua continua com os mesmos limites e exceções.** Nenhum teto sobe. O que muda é **quando** o plano enxerga a régua e **o que** conta como função nova.
2. **O que é medida vem pronto na ficha, e o que é decisão fica no plano.** A ficha traz a folga de cada arquivo e as funções acima do limite; o Arquiteto decide a saída.
3. **Saída prevista é passo do plano, não GAP.** Se o plano diz "se passar de 300, mova X para Y", o dev executa sem abrir GAP. O GAP continua para o que o plano não previu.
4. **O plano pai é a base da divisão, e quem copia é o script.** O Opus não reescreve texto já decidido: ele só ajusta o recorte.
5. **Tudo pode ser ajustado por configuração:** a folga em `guards.json` → `quality.headroomPct`, e a geração dos planos filhos em `guards.json` → `run.splitPlanCopy` (padrão ligado).

---

## 4. Mudanças por entrega

### Entrega A (minor): a régua decidida no plano

#### R1 · Função nova é a que não existia no início da Task (F3, D1)

**Hoje** (`quality-lib.ps1`, Q6): `$isNew = $ol.Contains($a)`. Se a linha da assinatura é da Task, a função é julgada como nova: sem o teto da linha de base e sem a exceção do arquivo.

**Muda:**
1. A função é **nova** só se o nome dela não existe no arquivo na árvore do início da Task (`git show <árvore>:<arquivo>`, buscando o nome que a ferramenta de métricas devolve). Sem a árvore, ou sem o git, o comportamento é o de hoje.
2. Função que já existia e foi tocada (assinatura incluída) segue as regras de hoje para função tocada: teto da linha de base e exceção, sem crescer acima do valor da exceção.
3. A linha da Q6 diz qual regra aplicou: `criar (complexidade 14 — tocada, DT-021 até 14)` ou `(nova, limite 10)`.

**Arquivos:** `scripts/checks/quality-lib.ps1`, `scripts/checks/quality-phases.ps1` (a árvore do início ao `Invoke-QmTaskMeasure`), `scripts/checks/verify.ps1` (passa a árvore), `scripts/checks/run.ps1` (grava a árvore no `start`, se ainda não grava), `standards/quality-measure.md` (o que é função nova).

**Suíte:**
- função existente com assinatura mudada e complexidade igual à da exceção → ok, "pela exceção";
- a mesma função subindo acima da exceção → reprova;
- função nova (nome ausente na árvore do início) acima de 10 → reprova;
- sem a árvore do início → comportamento de hoje.

#### R2 · A regra 38a vale também no plano leve (F1)

**Hoje:** com `**Trilha:** leve`, as linhas `régua`, `responsabilidade` e `passos` saem n-a.

**Muda:** a **38a** (arquivo acima do limite com saída `split`, `split-by` ou `debt`) e a nova **38c** valem nas duas trilhas. A 38b e as linhas `responsabilidade` e `passos` continuam só no pleno. No leve, a saída pode vir numa linha do cabeçalho (`**Régua:** split-by: … / debt: … / se passar: …`), já que o leve não tem §2a.

**Arquivos:** `scripts/checks/plan.ps1`, modelo `implementation-plan.md` (trilha leve, regra 38), `roles/architect/README.md` (trilha leve).

**Suíte:** plano leve tocando arquivo acima do limite sem saída → reprova na linha `régua`; com `debt:` válido → passa.

#### R3 · Folga do arquivo na ficha e no plano (F2, D2)

**Muda:**
1. A seção "Medidas — régua de qualidade" da ficha ganha a coluna **Folga** (`limite − linhas`) e marca **perto** o arquivo com linhas ≥ `quality.headroomPct` do limite (padrão 80 %, ou seja, 240 de 300).
2. **Regra 38c:** arquivo de produção da lista marcado **perto** tem na §2a (ou no cabeçalho, no leve) a linha `- headroom: \`<arquivo>\` — +<n> previstas; se passar: <saída>`. A saída é `split: → <novo>` (o passo existe no plano) ou `debt: DT-<nnn>`. Sem a linha, reprova.
3. A previsão `+<n>` é julgamento do Arquiteto. O script não a confere; ela só registra o que o plano supôs, e o `knowledge.ps1` colhe a diferença real como lição de precisão do plano.

**Arquivos:** `scripts/checks/run.ps1` e `scripts/checks/lib.ps1` (seção de medidas da ficha), `scripts/checks/plan.ps1` (38c), `scripts/checks/quality-lib.ps1` (`Get-QmFileFacts` com `Near`), modelo `implementation-plan.md` (regra 38), `deliverables/team-project/README.md` (chave `quality.headroomPct`).

**Suíte:** ficha com 253 × 300 → "perto"; plano sem `headroom:` → reprova (38c); com `headroom:` e `split:` cujo arquivo novo está fora de **Arquivos tocados:** → reprova; `headroomPct: 0` → a 38c cala.

#### R4 · A saída prevista é passo do plano: o dev a executa (F4, D3)

**Hoje:** o modelo leva o plano a escrever na §9 "passou de 300: 🔺 GAP" (T-124).

**Muda:**
1. A linha `se passar:` da 38c é um **passo condicional**: o dev mede depois do passo que faz o arquivo crescer, e se passou, executa a saída como passo do plano, sem GAP.
2. O `agents/developer.md` (item sobre GAP) ganha a frase "saída prevista pelo plano (`se passar:`) não é GAP: execute-a e registre no relatório". O GAP continua quando a saída não basta (o arquivo continua acima depois dela).
3. O `close.ps1` não muda: a régua mede o resultado, como hoje.

**Arquivos:** `agents/developer.md`, `roles/developer/README.md`, modelo `implementation-plan.md` (§9 e regra 38), `rituals/working-rules.md` só se R4/R9 citar a régua (conferir).

**Suíte:** plano com `se passar:` — o `run.ps1 done` com régua verde depois da saída fecha sem GAP (o caminho já existe; o caso só confirma que nada o barra).

#### R5 (condicional à D2) · Funções acima do limite na ficha

**Só se a medida por função for barata.** No garden, a linha de base não mediu funções ("a régua não mediu funções do baseline"), e a ficha mostra "—" na coluna de complexidade. Primeiro medir o tempo do `Invoke-QmMeasure` restrito aos arquivos da ficha:
- **até 20 s:** o `run.ps1 next` mede ao montar a ficha e lista as funções acima de 10 com a exceção que as cobre. A **regra 38d** pede `- fn: \`<arquivo>:<função>\` — <saída>` para a função da lista que o plano muda;
- **acima disso:** a R5 não entra, e a R1 sozinha resolve o caso da T-109a.

### Entrega B (minor, pela D5): a divisão que reaproveita o plano pai

#### D-1 · **Base:** com a lista exata dos passos

**Hoje:** a ficha da Task nova leva `**Base:** \`<plano pai>\` — <os blocos ou passos que ela herda>` em texto livre.

**Muda:** o prompt da divisão (`run.ps1` l. 781) pede o formato `**Base:** \`<plano pai>\` — passos 1, 2, 3, 5` (ou `blocos 1-2`), que um script consegue ler. O `run.ps1 next` confere o formato ao ler a ficha. Se o formato estiver errado, o Arquiteto corrige a ficha, como já acontece com caminhos que não existem.

#### D-2 · O `run.ps1 next` grava o plano filho e o Arquiteto ajusta

**Muda:**
1. Função nova `New-ChildPlan` (`lib.ps1`): lê o plano pai e grava `sprints/<n>/plan/<ID novo>-<slug>.md` com:
   - o cabeçalho do pai, com o ID e o título da Task nova (do breakdown) e a marca `<<ajustar: Arquivos tocados, Cenários, Estimativa>>`;
   - as seções §1 a §3 e §5 a §11 inteiras, com a marca `<<ajustar: tire o que é só da outra Task>>` no topo da §1, da §2a, da §6 e das Premissas;
   - na §4, só os passos da lista **Base:**, renumerados, com uma linha "(passo <n> do plano pai)" em cada.
2. O prompt do plano filho (l. 2425–2427) passa de "escreva o plano" para **"ajuste o plano `<caminho>`, gerado do plano pai: em cada `<<ajustar`, tire o que é da outra Task e acerte o cabeçalho; não reescreva o que segue valendo; rode `plan.ps1` até passar"**.
3. **Regra 40 do `plan.ps1`:** plano com `<<ajustar` reprova e lista as linhas. A M4 do plano de consumo usa a mesma regra para `<<preencher`.
4. Com `run.splitPlanCopy: false` no `guards.json`, volta o comportamento de hoje.

**Arquivos:** `scripts/checks/lib.ps1` (`New-ChildPlan`), `scripts/checks/run.ps1` (`Write-SplitAction`, prompt do plano filho), `scripts/checks/plan.ps1` (regra 40), modelo `implementation-plan.md` (regra 40 e a nota sobre o plano gerado), `agents/architect.md` (modo "ajustar plano derivado", uma linha), `roles/scrum-master/process/sprint-run.md` (o passo da divisão), `scripts/checks/external-plan.ps1` (o plano externo já leva o pai em `files/`; conferir se precisa do filho gravado), `deliverables/team-project/README.md` (a chave).

**Suíte:**
- ficha com **Base:** `passos 1, 2, 3, 5` → plano filho com 4 passos renumerados e as marcas;
- o filho sem mexer reprova só pela regra 40;
- **Base:** fora do formato → o `next` pede a correção da ficha;
- `splitPlanCopy: false` → prompt de hoje;
- Task dividida de novo (filho acima de 30 KB) → o neto sai do filho, com a mesma lógica.

**Meta:** ajuste de plano filho ≤ US$ 0,40 em média (hoje 0,96), sem subir os GAPs de design dessas Tasks.

### Entrega C (patch): o kanban mostra o que foi cache e o que foi custo

#### K1 · Tabela de consumo do kanban com o cache separado e o custo

**Hoje** (`kanban.ps1` `Format-Rounds` e `Split-Rounds`): cada célula é `tokens · tempo`, e os tokens são o `processed`.

**Muda:** as tabelas "Por tarefa e fase" e "Por papel e modelo" passam a mostrar três números:

| Coluna | O que é | De onde vem |
|---|---|---|
| **Custo** | US$ pelo preço do modelo (ou a parte da cota, pela D6) | `usd` da rodada |
| **Novos** | entrada + cache gravado + saída: o que o modelo processou de novo | `input + cache_write + output` |
| **Cache lido** | o contexto relido do cache, a parte barata | `cache_read` |

- Exemplo da linha do Arquiteto no S9: `US$ 42,44 · novos 3,6 M · cache 38,6 M · 102:05`.
- Na tabela "Por tarefa e fase", a célula fica `US$ · tempo`. O detalhe de novos e cache vai na tabela "Por papel e modelo", para a célula não ficar ilegível.
- A tabela é ordenada pelo **custo**, e não mais pelos tokens.
- Rodada antiga, sem as quatro partes no `usage.jsonl`, mostra "—" nas colunas novas, e a nota da seção diz quantas rodadas ficaram sem medida.
- A frase do cabeçalho muda de "Custo = tokens processados e tempo" para "Custo = preço do modelo; cache lido é contexto relido, que custa ~1/20 do novo".

**Arquivos:** `scripts/checks/kanban.ps1`, `scripts/checks/tests/` (os casos do kanban que conferem o formato).

#### K2 · A mesma separação no `consumption.md` e no `/team-usage`

**Muda:**
1. A Nota de cada rodada no `consumption.md` ganha o cache gravado (`cache lido …; gravado …; saída …`), e o resumo por papel ganha as colunas Custo, Novos e Cache lido.
2. O `/team-usage` (`team-view.ps1`) usa as mesmas três colunas, para o stakeholder ver a mesma coisa no celular e no kanban.

**Arquivos:** `scripts/checks/consumption.ps1`, `scripts/checks/team-view.ps1`, `skills/team-usage/` (texto), `roles/scrum-master/templates/` (modelo do `consumption.md`, se citar as colunas).

#### K3 · Uma tabela de preço só

**Muda:** o `transcript-metrics.js` e o `prices.ps1` passam a ter os mesmos multiplicadores por modelo, conferidos na tabela de preço oficial na data da entrega. A tabela fica no `prices.ps1` (cópia única, como o próprio arquivo já diz), e o `transcript-metrics.js` a reproduz com a data e um teste que compara as duas.

**Arquivos:** `scripts/checks/prices.ps1`, `scripts/metrics/transcript-metrics.js`, `scripts/metrics/README.md`, um caso na suíte que compara as duas tabelas.

**Suíte (C):**
- rodada com as quatro partes → custo, novos e cache lido certos;
- rodada antiga sem as partes → "—" e a nota da contagem;
- ordenação pelo custo;
- as duas tabelas de preço iguais.

---

## 5. Estimativas e o que elas supõem

| Mudança | Estimativa no trecho | Suposição |
|---|---|---|
| R1 | −US$ 1,9 e ~2 h do dev | os 3 GAPs da T-109a somem: a DT-021 cobre `criar` tocada |
| R2 | −US$ 2,0 | o plano leve da T-141 teria decidido `split-by: T-178` ou `debt:` antes |
| R3 + R4 | −US$ 0,7 e ~40 min do dev | o plano da T-124 traz `se passar: split: …` e o dev o executa |
| D-1 + D-2 | −US$ 2,5 a 3 | os 4 planos filhos viram ajustes de ~US$ 0,30 a 0,40 |

Somado, ~US$ 7 a 7,5 de US$ 19,2 no trecho (36 a 39 % do Arquiteto). É um trecho curto (23 instâncias, 8 Tasks fechadas): o número serve para ordenar, não como promessa. As mudanças de régua também cortam tempo de relógio do dev, que o US$ não mostra.

---

## 6. Medição de campo (garden, sprint seguinte a cada entrega)

Rodar `transcript-metrics.js cost` e `ops` na janela do sprint. Por instância do Arquiteto, o script de classificação deste diagnóstico (tipo do pedido e componentes do custo) vira o comando `arc` (ou `--by-kind` no `cost`) do `transcript-metrics.js`, para a medição ser reproduzível.

| Indicador | Base (trecho do S9) | Meta | Entrega |
|---|---|---|---|
| GAPs ao Arquiteto pela régua (Q6, Q25, Q29) por Task fechada | 6 / 8 | ≤ 1 / 8 | A |
| Tempo do dev em `verify` por Task fechada (mediana) | ~50 min | não subir | A |
| Plano reprovado pela 38c sem saída (o Arquiteto teve de decidir) | — (regra nova) | contar | A |
| **Freio:** GAPs do dev por Task, todos os motivos | 64 / 30 (S7–S9) | não subir | A, B |
| Custo médio do plano filho de divisão | US$ 0,96 | ≤ 0,40 | B |
| **Freio:** GAPs de design em Task nascida de divisão | contar no S9 | não subir | B |
| US$ do kanban (soma das rodadas) contra o `transcript-metrics.js cost` dos subagentes, na mesma janela | não comparável (tabelas diferentes) | diferença ≤ 5 % | C |

Se um freio subir, a entrega correspondente é revista antes da próxima.

---

## 7. Fora do escopo, com o motivo

- **Prever o tamanho antes de escrever o plano pai:** a ficha já divide por número de arquivos (`FichaMaxFiles`). Com a D-2, o plano pai deixa de ser desperdiçado, e a previsão perde o retorno.
- **Decidir GAP de régua num modelo mais barato:** depois da Entrega A, o que sobrar desses GAPs é julgamento de desenho, que fica com o Arquiteto.
- **O prefixo gravado a cada instância** (13,8 mil tokens na 1ª chamada, US$ 1,6): investigar à parte o que muda no início do pedido entre instâncias.
- **A T-130** (Q6 preexistente fora do escopo): já tratada pela v3.73.0.

---

## 8. Decisões do stakeholder

| # | Pergunta | Recomendação |
|---|---|---|
| D1 | A função que já existia e só teve a assinatura mudada segue a exceção dela (R1), ou continua julgada como nova? | **Segue a exceção.** A v3.73.0 quis julgar só o que a Task mudou; tratar como nova julga mais que isso. O limite não sobe: a função não pode passar do valor da exceção |
| D2 | A folga "perto" começa em 80 % do limite? E a R5 (funções na ficha) entra se a medida custar até 20 s? | **80 %** (240 de 300; a T-124 estava em 84 %). **R5 só se for barata**; sem ela, a R1 cobre o caso medido |
| D3 | A saída prevista (`se passar:`) o dev executa sem GAP? | **Sim.** É passo do plano, como qualquer outro. O GAP continua quando a saída não basta |
| D4 | Ordem: A antes de B? | **A primeiro:** maior retorno e devolve horas ao dev. B é pequena e pode vir logo depois, ou junto se o stakeholder preferir |
| D5 | A Entrega B muda o processo do run (o Arquiteto ajusta em vez de escrever). Vai com changelog do processo (minor)? | **Sim, minor**, porque muda o pedido ao Arquiteto e a regra 40 entra no modelo |
| D6 | A coluna Custo do kanban mostra **US$ pelo preço de API** ou **a parte da cota da assinatura** (decisão da v3.53.6, que hoje sai "—" no garden)? | **US$ pelo preço de API**, com a frase "preço de API, não o que a assinatura cobra". É o número que existe em toda rodada e que compara papéis e modelos. A cota volta quando tiver medida |
| D7 | A Entrega C sai antes de A e B? | **Sim.** É pequena, não muda processo, e deixa medir o efeito de A e B direto no kanban |

---

## 9. Riscos

| Risco | Efeito | Como pegar | Volta |
|---|---|---|---|
| A R1 deixa passar uma função que mudou de sentido mantendo o nome | função "reescrita" herda a exceção | a exceção continua limitando o valor; QA na frente 2 | uma decisão do Arquiteto registra a função como nova no plano |
| A 38c faz o Arquiteto escrever `headroom:` por obrigação | linha vazia de sentido | GAPs de régua não caem | ajustar `headroomPct` no projeto |
| A saída prevista é executada sem o Arquiteto ver | divisão de arquivo diferente do que ele queria | o `split:` é escrito por ele no plano; o QA confere a aderência | GAP volta a ser o caminho (tirar a R4) |
| O plano filho gerado leva texto da outra Task e o ajuste não tira | plano confuso, GAP de design | freio de GAPs em Task de divisão; regra 40 | `run.splitPlanCopy: false` |
| Números citados com linha mudam até a execução | edição no lugar errado | §0.1 | — |
