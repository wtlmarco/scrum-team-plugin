# Plano v3.73 — o bloqueio que se repete sobe, e a Task responde só pelo que mudou

> Origem: `plugin-report.md` do sprint 9 do garden (T-130, 11–12/12/2026), o mesmo defeito da T-141 (S9) e da T-111 (S8).
> Aprovado pelo stakeholder em 12/12/2026 ("escreva o plano e execute até o final").

## 1. O problema em uma frase

A T-130 travou numa função antiga que ela nem tocou, e o run girou "executor → GAP → Arquiteto → executor" sem nunca
subir, até a sessão pausar.

## 2. As duas causas de fundo

**Causa 1 — o plugin não sabe o que é culpa da Task.**
A régua (`baseline.json`) é uma fotografia. A do garden foi gravada no S8 sem a medida de funções: 176 arquivos, nenhum
com `maxFnLoc`. Sem teto por arquivo, toda função grande e antiga parece nova. E a medida da Task olha os arquivos
inteiros de **Arquivos tocados** do plano, não o que a Task mudou — a mensagem "nenhuma violação no diff" não diz a
verdade. A exceção com DT só cobre a complexidade, não o tamanho da função.

**Causa 2 — o plugin não percebe o círculo.**
"Quando um bloqueio sobe" está espalhado em contadores com regras próprias de zerar: o `fail` do
`handoff/<ID>.json` (zerado pela emenda do plano, `planSig`), o `gap` (que não leva a degrau nenhum), a "mesma
reprovação na mesma árvore" (`<ID>-evidencia.json`) e o detector geral do `next`, que compara a fotografia dos arquivos
(e o ciclo do executor sempre grava um relatório novo, então a fotografia sempre muda). Nenhum deles vê "o dono já
respondeu e o bloqueio voltou igual". E o caminho central que já existe para isso — a Task em 🔴 com causa, que o portão
leva ao dono, ao degrau 1 (PO + Arquiteto) e ao stakeholder — nunca é usado pelo run.

## 3. A correção

### Parte A — a Task responde só pelo que mudou (régua)

1. **As linhas da Task.** `git blame` dos arquivos de produção do escopo: é da Task a linha de commit cujo assunto começa
   pelo id dela (`T-130: …`, `T-130 (checkpoint, sem fechar): …`, o formato do run) e a linha ainda sem commit — salvo
   em arquivo "alheio" (pendente antes da Task começar, `handoff/<ID>-alheios.json`) que segue igual.
2. **O que reprova.** Q25 e as regras por módulo (Q26, Q27, Q1, Q28) só olham os arquivos em que a Task tem linha. Q6 olha
   função por função:
   - função sem linha da Task → antiga, fora do que a Task mudou: não reprova (fica para o portão do sprint);
   - função cuja primeira linha é da Task → nova: limite cheio;
   - função antiga que a Task tocou → o teto da régua (e a exceção com DT, que segue só para a complexidade);
     se a régua **não mediu funções**, vira aviso, com a ordem de regravar a régua.
3. **A régua guarda o que mediu** (`sources` no `baseline.json`). Régua antiga sem esse campo: "mediu funções" = algum
   arquivo tem `maxFnLoc`.
4. Sem git (ou sem id de Task), a medida segue como hoje.

### Parte B — o mesmo bloqueio depois da resposta do dono sobe (run)

1. **Uma régua de progresso só.** Cada `done` que não fecha grava um passo em `handoff/<ID>-bloqueio.json`: a
   **assinatura do bloqueio** (as linhas do close que reprovaram, sem data e hash; no GAP, mais a causa dele), a árvore e
   para quem foi (dev, operator ou o dono). No GAP o `done` passa a rodar o close sem `-Apply` para saber a assinatura.
2. **A regra, uma para todos os caminhos:**
   - a mesma assinatura que um dono (Arquiteto, PO, UX, QA) já recebeu **duas vezes** (a conta do portão, `gate.ps1`; no GAP, só na mesma árvore) → **sobe**: o script marca a Task 🔴 com a causa
     nova `repeated` ("o mesmo bloqueio voltou depois da resposta do dono"), e a fila segue. O portão leva a Task ao
     degrau 1 (PO + Arquiteto) e, sem solução, `impasse.ps1 ladder` → formulário. Sem pausa, sem laço;
   - a mesma assinatura na mesma árvore depois do dev ou do operator → o Arquiteto (a regra D4 de hoje);
   - a mesma assinatura em três idas seguidas ao dev → o Arquiteto;
   - senão, quem a natureza manda (dev, operator, o dono da causa).
3. **O modelo do dev sai do mesmo registro.** Sonnet quando há duas falhas do código do dev desde a última resposta de
   um dono (e desde o último sonnet). Sai o `planSig` e o `fail`/`gap` do `handoff/<ID>.json` — a "resposta do dono" já
   é a fronteira que a emenda do plano fazia.
4. **O registro zera** quando a Task fecha ou sai de 🔴 (`mark.ps1 -Reopen`).
5. **Task em 🔴 não constrói:** o `run.ps1 start` recusa e manda devolver "🔴 · a fila segue".

### Parte C — o dono pode dizer "não é do time"

1. O prompt do Arquiteto no GAP ganha a terceira saída, a mesma que o portão já dá: a decisão não é do time →
   `mark.ps1 -Task <ID> -To blocked -Reason "<o que precisa ser decidido>" -Cause outside`, sem emendar o plano. O
   executor devolve "🔴 · a fila segue".
2. A recusa do `impasse.ps1 raise` durante o run diz o comando que leva a Task ao degrau 1 (o `mark.ps1 … -Cause outside`).

## 4. O que fica como está, e por quê

| Mecanismo | Fica porque |
|---|---|
| Quedas de ambiente e o diagnóstico AMBIENTE × PROVA | já termina no stakeholder (2ª vez AMBIENTE) — não é laço |
| Travamento (`stall`) | uma tentativa automática e depois o formulário — não é laço |
| Pedido repetido de cenários e de fichas (preparo) | antes da construção; já sobe ao Arquiteto na 2ª vez |
| Plano emendado que reprova igual no `plan.ps1` | já sobe ao degrau 1 na 2ª vez |
| Detector geral do `next` (v3.70.1) | rede de segurança das ações sem Task; o círculo da Task passa a ser pego no `done` |
| `.gap-route` e `.ask-route` | não são duplicados: um diz quem o executor pode disparar (G7), o outro, quando o formulário cabe (G24) |
| A régua no portão do sprint | o portão mede o projeto inteiro; a régua regravada na aprovação passa a trazer as funções |

## 5. O que sai do código

- `fail`, `gap` e `planSig` do `handoff/<ID>.json`, `Get-PlanSig`, `Reset-DevFail` e o "plano emendado: o
  escalonamento recomeça";
- `handoff/<ID>-evidencia.json` (a assinatura da D4 passa ao registro do bloqueio).

## 6. Efeito esperado no garden

- **T-130:** a Q6 de `carregar` deixa de reprovar (a T-130 não tem linha na função); com a v3.73 ela é reaberta uma vez
  pela versão nova e fecha sem pergunta, salvo o GAP de ambiente da mutação, que segue o caminho dele.
- **Próximo bloqueio que for mesmo do stakeholder:** chega a ele em duas voltas pelo degrau 1, não pela pausa.

## 7. Como saberemos que funcionou

No S9/S10 do garden: nenhuma pausa por "bloqueio sem rota"; nenhuma Task com o mesmo GAP três vezes no `run-log.md`;
nenhuma reprovação R7-qualidade por função sem linha da Task.

## 8. Entrega

Uma entrega, `feat/v3.73.0` a partir de `develop`: a régua (A), o bloqueio (B) e a saída do dono (C), com a entrada v3.73
do changelog do processo, os casos novos e os reescritos nas suítes e o `run-all-tests.ps1 -Full` verde.
