# Plano — invariantes do run: menos regras, mais garantias

**Data:** 21/12/2026 · **Base:** v3.80.0 (`develop` 3c07454) · **Origem:** sprint 9 do garden, loop da T-132b (21/12 20:29–20:51)

Este plano não acrescenta recurso. Ele troca regras pontuais por cinco garantias que valem para todo o run, e remove o que elas tornam desnecessário. As decisões **D-1 a D-6** foram tomadas pelo stakeholder em 21/12/2026 (§8). Entrega única: v3.81.0.

---

## 1. O incidente que motivou o plano

O run do sprint 9 parou com a mensagem "next repete o disparo da T-132b". A sequência real:

1. O dev da T-132b achou o gate vermelho por código de outras Tasks (T-159 e T-203). O Arquiteto decidiu o GAP: esperar as duas. A decisão entrou na §3 do plano, mas a coluna **Depende de** do quadro continuou `T-132a, T-129`.
2. Pelo quadro, a T-132b estava em 🟨 com as dependências fechadas. O `next` a escolheu como Task em curso ([run.ps1:2578](../scripts/checks/run.ps1#L2578)) e despachou o executor.
3. O `start` recusou pela regra 42 ([run.ps1:1429-1434](../scripts/checks/run.ps1#L1429-L1434)) e mandou "a sessão acrescenta T-159, T-203 na coluna Depende de". A sessão não acrescentou.
4. A mesma recusa se repetiu às 20:29, 20:31, 20:46 e 20:49. Nenhum contador percebeu.
5. A T-159, que segurava tudo, estava em 🔴 com o motivo "o parser não reconhece `## Parei no passo`". **O motivo é falso**: o relatório tem `### Parei no passo` nas duas seções, e o `Get-StopStep` o lê. Um agente escreveu esse diagnóstico, o `mark.ps1` aceitou, e ele foi copiado em 9 linhas de Bloqueios.
6. Antes disso, a T-159 voltou por teto de contexto 6 vezes (4 entre 06:36 e 06:45) e só moveu 2 dos 5 blocos. Nenhuma regra limita voltas por teto.
7. As 9 Tasks paradas pela T-159 nunca subiram juntas ao par PO + Arquiteto. O motivo delas ("dependência: T-159 ainda parada") não bate com o regex do `Get-BlockClass` ([lib.ps1:5493](../scripts/checks/lib.ps1#L5493)), então caíram na classe `outro`, que a parada por mesma causa ignora ([lib.ps1:5507](../scripts/checks/lib.ps1#L5507)).

## 2. Por que o mesmo tipo de erro volta

### 2.1 Os números

| Medida | Valor |
|---|---|
| Versões desde o diagnóstico da virada (16/11) | 65 (v3.65 → v3.80) |
| Commits desde 1/11 | 309 |
| `run.ps1` | 3.145 linhas, 156 saídas, 53 variantes de "PRÓXIMA AÇÃO" |
| Comentários no `run.ps1` que citam um incidente do garden | 63 |
| Recusas do `run.ps1 start` | ~20 pontos |

Sprint 9 do garden (aberto em 7/12; 43 de 121 Tasks prontas), pelo run-log:

| Evento | Vezes |
|---|---|
| 🔺 GAP de processo (atrito do próprio plugin) | 45 |
| 🔺 GAP de desenho ou requisito (o produto) | 45 |
| Volta por teto de contexto | 41 |
| Task reaberta porque a versão do plugin mudou | 19 (6 atualizações no meio do sprint) |
| `start` recusado | 18 |

### 2.2 As cinco causas

**C1. A mesma informação mora em vários lugares, e cada script lê uma parte.** A dependência vive em seis lugares: coluna Depende de, §3 do plano, decisão do GAP no plano, `# aguarda` do .scn, ordem da ficha e o texto de Bloqueios. O `next` escolhe lendo dois; o `start` recusa lendo três. O `next` só aplica as conferências do `start` (regras 42/43 e comandos) uma vez por versão do plugin e só em plano que não começou (`Invoke-PlanRecheck`, [run.ps1:393](../scripts/checks/run.ps1#L393)). Um plano emendado por GAP no meio da construção nunca passa por elas no `next`. O mesmo tipo de erro já foi corrigido três vezes em pontos diferentes (v3.53.2, v3.57.2, v3.80.0).

**C2. O script acha o problema e manda o modelo corrigir, sem conferir que corrigiu.** Há 8 pontos no `run.ps1` em que a saída é "a sessão acrescenta/acerta/grava…" (tabela em §5.2). O `next` seguinte não confere se a correção foi feita e repete a mesma ação. Numa sessão longa, o modelo falha nesses passos e, quando falha, inventa uma explicação.

**C3. O script decide por regex sobre texto livre escrito por agente.** O motivo de Bloqueios é prosa. O `Get-BlockClass` a classifica por regex, e a classe decide se a fila para. Texto fora do padrão some da conta; diagnóstico falso entra como fato.

**C4. Cada laço tem sua própria trava, e as travas têm exceção.** Há 10 pontos marcados "não conta para o escalonamento" (teto, ambiente). Recusa do `start` não é contada por ninguém. Toda causa nova nasce sem proteção contra repetição.

**C5. Os testes conferem cada incidente, não as garantias.** A suíte tem 9.886 linhas e fica verde com o loop em campo, porque nenhum teste confere, por exemplo, "o `next` nunca despacha o que o `start` recusa". A v3.80.0 acrescentou uma recusa ao `start` e nada mostrou que o `next` ficou para trás.

O ciclo que se repete: incidente → versão nova com uma regra num ponto e um teste daquele cenário → caminho de recusa novo → atualização no meio do sprint → Tasks reabertas → incidente novo. A regra 42 nasceu para evitar uma parada e causou o loop desta noite.

## 3. As cinco garantias

| ID | Garantia | Hoje |
|---|---|---|
| **I1** | O `next` só despacha a Task que o `start` aceitaria. Os dois chamam a **mesma** função. | conferências diferentes; o `next` revê os planos só na troca de versão |
| **I2** | O estado de que um script depende para decidir é gravado por script. O modelo nunca é o único caminho de uma correção que o script vai conferir depois. | 8 pontos dependem da sessão |
| **I3** | Bloqueio é dado, não prosa: causa de uma lista fechada e, quando for espera, o ID de quem se espera. A prosa fica só para leitura. | regex sobre o motivo |
| **I4** | A mesma ação na mesma Task com o mesmo resultado, 2 vezes seguidas → degrau 1; 3 vezes → porta única. Vale para toda ação, sem exceção. | contadores por causa, 10 exceções |
| **I5** | Toda 🔴 tem quem a destrave disparado no mesmo `next` em que ela segura outra Task. | 🔴 `outro` espera o portão do fim do sprint |

## 4. Entregas

Tudo na v3.81.0 (D-6). Ordem de implementação: E5 primeiro (os testes de garantia reprovam no código de hoje), depois E1 → E2 → E3 → E4, e E6 por último.

### E1 — Uma conferência de "pode construir" (I1)

- `lib.ps1`: nova `Test-TaskStartable $T $S` que devolve a lista de recusas, cada uma com `Rule`, `Owner` (script, sessão-formulário, Arquiteto, operator, esperar), `Fix` (o que o script pode aplicar sozinho, se houver) e o texto. Ela reúne o que hoje está espalhado no `start` ([run.ps1:1405-1569](../scripts/checks/run.ps1#L1405-L1569)): 🔴, replan, sobra, comando nunca liberado, regra 42, regra 43, plano acima do teto, comando negado, comandos pendentes, agente vivo, comando em espera.
- `run.ps1 start`: passa a ser só "chama `Test-TaskStartable`; recusa pela primeira entrada; segue".
- `run.ps1 next`: antes de despachar o executor (tanto `$cur` quanto `$next`), chama a mesma função. Com recusa:
  - `Fix` aplicável pelo script (ex.: dependência da §3, ver E2) → aplica, grava a linha no run-log e recalcula a fila no mesmo `next`;
  - recusa com dono → imprime a ação do dono **no lugar** do disparo do executor;
  - espera (dependência aberta) → a Task sai da conta de "em curso" e a fila segue.
- `Invoke-PlanRecheck` sai (D-5): a conferência roda a cada despacho, e a passagem da troca de versão (§5) usa a mesma função sobre todas as Tasks abertas.

**Pronto quando:** o teste de garantia de E5 passa e o caso T-132b (fixture com §3 citando Task aberta, quadro sem ela, Task em 🟨) não imprime o disparo do executor.

### E2 — O script grava o que vai conferir (I2)

Os 8 pontos de hoje, um a um:

| Linha | Hoje "a sessão…" | Proposta |
|---|---|---|
| [436](../scripts/checks/run.ps1#L436), [447](../scripts/checks/run.ps1#L447) | acrescenta no quadro a dependência que a §3 diz (troca de versão) | o script grava (`Set-BoardDeps`, mesmo padrão do `Set-BoardTestScenarios`); sai com E1/D-5 |
| [1433](../scripts/checks/run.ps1#L1433) | acrescenta `$pqTxt` na coluna Depende de | o script grava, no `next`, pela `Fix` de E1 |
| [2663](../scripts/checks/run.ps1#L2663) | atualiza a coluna Plano (plano de correção do portão) | o script grava o link quando o `plan.ps1` aprova o arquivo (o `next` já faz isso para os outros planos desde a v3.77.1) |
| [2991](../scripts/checks/run.ps1#L2991) | grava as chaves do APK em `guards.json` | **fica**: o `guards.json` é do stakeholder; mas o `next` seguinte confere se gravou e, se não gravou, não repete o pedido: segue com o aviso (I4) |
| [967](../scripts/checks/run.ps1#L967), [2846](../scripts/checks/run.ps1#L2846), [2850](../scripts/checks/run.ps1#L2850) | (instrução em prompt de agente) | revisar na implementação: o que for estado conferido por script vai para o script; o resto entra na lista permitida da C3-I2 (E5) |

A decisão do GAP que cria dependência (caso T-132b) passa a ter forma fixa no plano: `**Depende de (decisão do GAP):** T-159, T-203`. O `plan.ps1` confere a forma; o `next` a copia para o quadro. Isso troca a leitura de prosa da §3 por um campo. Ver D-2.

### E3 — Bloqueio estruturado (I3, I5)

- `mark.ps1 -To blocked` passa a exigir `-Cause` de uma lista fechada (as que já existem: `environment · process · plugin · design · requirement · outside · repeated · starting-state · target-configuration`, mais `dependency`) e, com `dependency`, `-WaitsFor T-<nnn>`. O texto livre continua em `-Reason`, só para leitura.
- A linha de Bloqueios ganha as colunas **Causa** e **Espera** que o script lê. `Get-BlockClass` lê a coluna; o regex sai.
- `-Cause outside` só é aceita se citar a decisão (`-Decision D-<k>` ou a resposta do degrau 1). Sem isso, recusa. Isso barra o "o parser não reconhece" escrito como fato.
- `-To blocked` com causa `teto` deixa de existir: teto é repetição (E4), não bloqueio.
- 🔴 com `dependency` não fica 🔴: volta à fila como Task que espera (a dependência entra no Depende de) e sai sozinha quando a outra fecha.
- **I5:** a 🔴 que segura pelo menos uma Task (direta ou pelo Depende de) leva o `next` ao degrau 1 na hora, com a lista de quem ela segura. Não espera o portão nem um segundo 🔴 da mesma classe. Ver D-4.
- Migração: no primeiro `next` da versão, as linhas antigas de Bloqueios sem Causa ganham `outro` e entram em I5; as que citam `T-<nnn>` no motivo viram `dependency` com `-WaitsFor`.

### E4 — Uma regra única de repetição (I4)

- Registro `sprints/<n>/handoff/repeticoes.json`, gravado por `next`, `start` e `done`: chave = (Task, ação, assinatura do resultado). Exemplos de assinatura: `start:regra42:T-159,T-203`, `done:teto:<1ª linha do Parei no passo>`, `done:env:<causa do verify>`, `done:gap:<causa>:<passo>`.
- Mesma chave, 2ª vez seguida → degrau 1 (Arquiteto, e PO se a causa é de produto) com o histórico das duas. 3ª vez → `impasse.ps1 ladder` e o formulário. Nenhum caminho fica de fora.
- **Teto:** "não conta para o escalonamento" continua valendo **para o modelo do dev** (R27: teto e queda de ambiente não sobem o dev para modelo mais caro). Mas conta para a repetição: 2 tetos seguidos com o mesmo Parei no passo, ou 3 tetos na mesma Task, vão ao Arquiteto para dividir o passo ou trocar o jeito de fazer (no caso T-159: liberar o script de troca dos blocos, que a G14 recusou).
- **Ambiente:** o diagnóstico AMBIENTE × PROVA × FERRAMENTA (v3.65.14) continua; a regra de repetição só garante que ele tenha fim.
- Os contadores próprios que ficarem redundantes saem em E6.

Os 10 pontos de "não conta para o escalonamento" ([run.ps1:321](../scripts/checks/run.ps1#L321), [338](../scripts/checks/run.ps1#L338), [499](../scripts/checks/run.ps1#L499), [1811](../scripts/checks/run.ps1#L1811), [1940](../scripts/checks/run.ps1#L1940), [1992](../scripts/checks/run.ps1#L1992), [2001](../scripts/checks/run.ps1#L2001), [2002](../scripts/checks/run.ps1#L2002), [2021](../scripts/checks/run.ps1#L2021), [2024](../scripts/checks/run.ps1#L2024)) passam a dizer "não sobe o modelo do dev; conta para a repetição".

### E5 — Testes de garantia (as 5) · antes das outras

Testes que valem para todos os casos, não para um incidente:

- **T-I1:** para **cada** fixture de recusa do `start` que já existe na suíte, o `next` no mesmo estado não imprime `dispatch: task-runner` para aquela Task. Uma recusa nova no `start` sem o par no `next` reprova sozinha.
- **T-I2 (estático, no C3 / `release.ps1`):** nenhuma saída do `run.ps1` manda a sessão editar arquivo que um script lê para decidir (quadro, Bloqueios, plano), fora de uma lista permitida curta e comentada.
- **T-I3:** `mark.ps1 -To blocked` sem `-Cause` válida ou, com `dependency`, sem `-WaitsFor`, sai com exit 2. `Get-BlockClass` não usa regex sobre o motivo.
- **T-I4:** qualquer par (ação, resultado) repetido 2 vezes numa fixture leva ao degrau 1; 3 vezes, à porta única. Rodado sobre teto, env, gap e recusa do `start`.
- **T-I5:** fixture com 🔴 `outro` segurando uma Task: o `next` imprime o degrau 1 no mesmo turno.
- Os testes de incidente que estas garantias cobrem saem em E6.

### E6 — Poda

Remover o que E1–E5 tornaram redundante, com a suíte verde antes e depois:

- `Invoke-PlanRecheck` (D-5); o estado `S<n>-planos-v<ver>.json` passa a guardar a passagem da troca de versão de §5;
- contadores próprios de repetição (quedas seguidas, reaberturas por versão, `Get-TargetRetakeCount` onde o I4 cobre);
- os ramos do `next` que reconferem por conta própria o que `Test-TaskStartable` já confere;
- instruções do `run-loop.txt`, do `sprint-run.md` e do `task-runner.md` que mandam a sessão ou o executor fazer o que agora o script faz.

**Meta:** o `run.ps1` menor do que hoje (3.145 linhas) e o número de "PRÓXIMA AÇÃO" menor que 53. Se a poda não reduzir, E1–E4 acrescentaram em vez de unificar: revisar antes de seguir.

## 5. Atualização no meio do sprint (D-1)

**Decidido:** não congelar. A atualização no meio do sprint continua permitida, mas a versão nova tem de pôr sozinha as tarefas abertas no modelo novo. Hoje ela só reabre algumas e deixa o resto para a sessão (as 19 reaberturas do sprint 9, em 6 atualizações).

Como fica:

- No primeiro `next` de cada versão, o script passa **todas** as Tasks abertas por `Test-TaskStartable` (E1). Isso inclui as que já estão em construção, que hoje ficam de fora.
- O que o script consegue acertar sozinho (dependência que vai ao quadro, exceção da régua no formato, link do plano), ele acerta e registra no run-log.
- O que pede decisão vai ao Arquiteto **num pedido só** para todas as Tasks (como a v3.80.0 já faz para os planos não começados), e as Tasks esperam essa volta, em vez de cada uma recusar no seu `start`.
- A Task em construção cujo plano a regra nova invalida não volta do zero: o Arquiteto emenda o trecho e o dev segue pelo cartão.
- Toda versão que muda uma regra de plano, de quadro ou de `start` traz, no CHANGELOG, a linha "**Tarefas abertas:** o que o `next` acerta sozinho · o que vai ao Arquiteto". Sem essa linha, o `release.ps1` (C3) reprova.

Isso substitui o `Invoke-PlanRecheck` (D-5): a passagem na troca de versão usa a mesma função de E1 e cobre também as Tasks em construção.

## 6. Destravar o garden agora (fora do plugin, antes de E1)

1. Acrescentar `T-159, T-203` na coluna Depende de da T-132b.
2. Corrigir a linha 23 de Bloqueios da T-159: o motivo real é "3 tetos seguidos sem terminar o passo 1; a G14 recusou o script de troca dos blocos".
3. Levar a T-159 ao Arquiteto (`/arc question`): liberar o script de troca (`runCommands`) ou dividir o passo 1 por bloco. Depois `mark.ps1 -Task T-159 -To build -Reopen replan`.
4. `/sm sprint run`.

## 7. Medição de campo

No resto do sprint 9 e no sprint 10 do garden, com a v3.81.0 instalada:

| Medida | Sprint 9 até 21/12 | Meta |
|---|---|---|
| Mesma recusa do `start` repetida na mesma Task | 4 seguidas (T-132b) | 0 acima de 1 |
| 🔺 GAP de processo ÷ GAP de produto | 45 ÷ 45 | abaixo de 1 ÷ 2 |
| Tetos seguidos na mesma Task sem avanço | 6 (T-159) | no máximo 2 |
| 🔴 segurando outra Task sem degrau 1 disparado | 9 Tasks, horas | 0 |
| Tarefas que a atualização deixou fora do modelo novo (recusa no `start` depois da troca de versão) | 18 recusas | 0 |
| Parada do run por loop sem formulário | 1 (esta) | 0 |

## 8. Decisões (stakeholder, 21/12/2026)

- **D-1 — Não congelar; a atualização põe as tarefas no modelo novo** (§5). A atualização no meio do sprint segue permitida; a versão nova acerta sozinha o que é mecânico, leva o resto ao Arquiteto num pedido só e cobre também as Tasks em construção.
- **D-2 — O script grava a dependência no quadro.** Revoga a D1 da v3.80.0 ("o quadro é da sessão") para a coluna Depende de, e cria o campo fixo `**Depende de (decisão do GAP):**` no plano.
- **D-3 — Limite da repetição = 2** para toda ação: 2ª vez igual → degrau 1; 3ª → porta única. Sem exceção por tipo.
- **D-4 — 🔴 que segura outra Task vai ao degrau 1 na hora** (I5), sem esperar o portão nem um segundo 🔴.
- **D-5 — Remover `Invoke-PlanRecheck`.** A passagem na troca de versão (§5) e a conferência a cada despacho usam a mesma `Test-TaskStartable`.
- **D-6 — Uma versão só** (v3.81.0) com E1–E6. Para compensar o risco de isolar um problema no campo, a suíte de garantias (E5) entra antes do resto, e o run-log de cada passo novo cita a garantia (I1–I5) que o disparou, para o campo apontar a parte que falhou.
