# Plano v3.68.2 — toda subida ao stakeholder passa pela matriz, pela causa

> Origem: garden, sprint 8 (05/12, depois do `/team update` para a 3.68.1). Às 14:24 a revisão final levou ao stakeholder duas perguntas que não eram dele: "autorizar fechar o app no celular de teste" e "provar a regra só pelo teste de página ou corrigir o passo de toque". As seis Tasks paradas que as originaram tinham causas que a própria matriz de impasses manda ao time, e duas delas já tinham sido corrigidas pelo plugin.
> Estado: plano. Nada implementado.

## 1. O que aconteceu

### 1.1 As Tasks paradas e o que a matriz diz delas

| Task | Motivo em "Bloqueios e riscos abertos" | Desde | Na versão instalada (3.68.1) | Tipo que a matriz prevê |
|---|---|---|---|---|
| T-108, T-111, T-113, T-114, T-122 | "ambiente: suíte estoura o teto de 40 min (exit 124)" | 02 a 05/12 | A v3.68.0 estende o prazo enquanto a suíte anda e manda o teto duro ao Arquiteto (`cause ceiling`, [run.ps1:1537-1550](../scripts/checks/run.ps1#L1537-L1550)) | `technical` → Arquiteto, `never` |
| T-104 | "o executor do accept refaz o tap e cai no toast (cdp-verbs.js tapId/pressId). Decisão do PO/stakeholder: …" | 03/12 | A v3.67.12 corrigiu o toque duplo ([dom-probe.js:163-166](../scripts/checks/targets/dom-probe.js#L163-L166)) | `plugin-failure` → operator, `never` (causa `executor` → QA) |
| T-115 | "force-stop negado pelo classificador (K-55)" | 05/12 02:52 | A v3.68.1 trouxe `target.ps1 -RestartApp`; a T-115 fechou às 14:23 | `plugin-failure`, `never` |

- A T-113 também registra falhas fora da Task (`lancamento-em-varios` H4, `no such table: canteiro`). Ao rodar de novo, esse caso vai ao par PO + Arquiteto, não ao stakeholder.
- Nenhuma das seis voltou a rodar depois da atualização. Os motivos gravados continuaram valendo.

### 1.2 O que chegou ao stakeholder

- **Pergunta 1** ("autorizar fechar o app"): é a pendência 234 da §7, aberta às 02:59 por causa da T-115, refeita às 14:24. A T-115 já estava pronta.
- **Pergunta 2** ("teste de página ou corrigir o toque"): é a rota `bloqueio` do impasse S8-I40, gravada pelo [gate.ps1:138](../scripts/checks/gate.ps1#L138) com `type blocked`, `owner stakeholder`, `consulted "run.ps1 next"`.
- As duas foram no mesmo formulário. A G24 só confere a primeira pergunta.

## 2. Os furos

A matriz ([impasse-matrix.md](../roles/scrum-master/process/impasse-matrix.md), `hooks/impasses.json`) só barra o que um papel ou a sessão declara pelo `impasse.ps1 raise`. As rotas que o `run.ps1` e o `gate.ps1` gravam passam por um canal paralelo, que não confere nada.

| # | Furo | Onde | Efeito no garden |
|---|---|---|---|
| F1 | **A rota gravada por script entra na trilha sem conferência.** `Register-ImpasseRoute` grava toda rota com `owner stakeholder` e `consulted "run.ps1 next"`, e não confere evidência nem degrau 1. O comentário diz: "Não recusa nada". | [impasse-lib.ps1:83-98](../scripts/checks/impasse-lib.ps1#L83-L98) | S8-I38 e S8-I40 do tipo `blocked` (`afterLadder`) sem degrau 1 para cinco das seis Tasks |
| F2 | **A revisão final junta todas as Tasks paradas num impasse só e classifica por palavra.** Uma regex no motivo (`alvo\|ambiente\|…`) decide entre `ambiente` e `bloqueio`, e os dois sobem. Nenhuma Task vai à matriz com o tipo da causa dela. | [gate.ps1:133-142](../scripts/checks/gate.ps1#L133-L142) | seis Tasks, três causas diferentes, uma pergunta |
| F3 | **A causa do bloqueio é texto livre e fica congelada.** O `mark.ps1 -To blocked -Reason` grava o que o dev ou o executor escreveu. O dono sai de palavra-chave ("ambiente" vira "stakeholder (ambiente)"). Ninguém relê o texto depois de uma atualização do plugin. | [mark.ps1:227](../scripts/checks/mark.ps1#L227) | cinco Tasks "de ambiente" que eram de prazo |
| F4 | **A rota é gravada antes da condição dela.** A G24 libera o formulário assim que a rota existe. | [run.ps1:1634](../scripts/checks/run.ps1#L1634): `ambiente` antes do reparo ("o formulário só se o reparo não resolver"). [run.ps1:2000](../scripts/checks/run.ps1#L2000) e [run.ps1:2425](../scripts/checks/run.ps1#L2425): `bloqueio` antes do degrau 1. [gate.ps1:619](../scripts/checks/gate.ps1#L619): `portao` antes de o PO decidir o achado de requisito. | S8-I37: subiu às 02:52 e foi fechado 35 s depois |
| F5 | **A G24 não confere a pergunta contra a rota.** Ela só olha a primeira pergunta. Com uma rota não usada, passa qualquer assunto, inclusive uma pendência antiga da §7 cuja Task já saiu de parado. | [pre-tool.ps1:175-193](../hooks/pre-tool.ps1#L175-L193) | pendência 234 (T-115, pronta) na rota S8-I40 |
| F6 | **Uma pendência da §7 não vence quando a causa some.** A Task sai de 🔴, mas a pendência continua aberta e a sessão a refaz. | `pending.ps1`, §7 do README | pendência 234 |
| F7 | **Uma Task parada não volta a rodar depois de uma atualização do plugin.** Só a etiqueta "prova no alvo pendente" reabre sozinha ([gate.ps1:152](../scripts/checks/gate.ps1#L152)). | `run.ps1 next`, `team update` | as seis Tasks |
| F8 | **Um ciclo do time que falhou sobe como portão.** A correção que não se sustentou depois de dois disparos de um papel e o `/qa` que não aplica o `.scn` gravam `portao` (`gate`, `direct`). O tipo certo é `blocked` (`afterLadder`) ou `plugin-failure`. | [gate.ps1:604](../scripts/checks/gate.ps1#L604) (ramo sem `$askA`), [gate.ps1:642](../scripts/checks/gate.ps1#L642) | — (ainda não visto no garden) |
| F9 | **A trilha marca "respondido" sem resposta.** Apagar a rota fecha todos os impasses do run com "respondido; o run seguiu com a decisão", tenha o stakeholder respondido ou não. | [impasse-lib.ps1:103-110](../scripts/checks/impasse-lib.ps1#L103-L110) | S8-I38 "respondido" às 13:56: a única resposta naquele momento foi a da atualização (S8-I39) |
| F11 | **O degrau 1 pode mandar ao stakeholder uma causa que a matriz não deixa subir.** O par PO + Arquiteto fechou a T-104 com "decisão do PO/stakeholder" numa falha do executor do plugin (`plugin-failure`, `never`). O tipo `blocked` sobe depois do degrau 1 qualquer que seja a causa, e o encadeamento (`-From`, com um tipo que sobe) não é exigido. | [impasse-matrix.md](../roles/scrum-master/process/impasse-matrix.md) §1 (encadeamento), linha da T-104 em Bloqueios | pergunta 2 do formulário de 14:24 |
| F10 | **O "sem avanço" oferece ao stakeholder trabalho da QA.** Preparar o cenário é da QA; o estado de partida só é dele quando não há política (`starting-state`). | [run.ps1:2361](../scripts/checks/run.ps1#L2361), [run.ps1:2377](../scripts/checks/run.ps1#L2377) | — |

## 3. A decisão

**Uma rota ao stakeholder só existe quando a matriz diz que o tipo sobe e a evidência do tipo está gravada. A causa é um campo, não uma palavra no texto. Quem grava a rota, script ou papel, passa pelo mesmo ponto.**

## 4. As mudanças

### 4.1 Um ponto só para a rota ao stakeholder (F1, F4, F8)

- `Set-AskRoute` passa a receber o **tipo da matriz**, não a rota antiga, mais a **evidência**:
  - `afterLadder` (`blocked`, `product-gap`): o id do impasse de degrau 1 da mesma parte, fechado pelo Arquiteto ou pelo PO com uma conclusão (`impasse.ps1 close -Ladder`), ou o `gate/<ID>.md` do Arquiteto;
  - `environment`: a linha do run-log com o `target.ps1 -Repair` que falhou **depois** da última queda;
  - `gate` com requisito: a decisão do PO gravada no `validation.md`.
- Sem a evidência, a rota é gravada como **`waiting`**: o `.ask-route` leva `ready:false` e `waitsFor` (`ladder`, `repair` ou `po`). A G24 recusa o formulário e mostra quem falta. O `next` imprime o disparo desse dono, não o formulário.
- `Register-ImpasseRoute` deixa de "não recusar nada": grava o tipo, a causa, a evidência e o `waitsFor`, e o dono passa a vir da matriz.
- Os três pontos de F4 passam a gravar `waiting`. O `target.ps1 -Repair` que falha e o `impasse.ps1 close -Ladder` sem solução passam a rota a `ready`.
- F11: o degrau 1 não abre a subida de uma causa cujo tipo é `never`:
  - O `impasse.ps1 close -Ladder` sem solução só passa a rota a `ready` se trouxer `-From` com um impasse novo de tipo que sobe (`accepted-risk`, `scope`, `schedule`…), com o que muda para o usuário. "Provar só pelo teste de página" é `accepted-risk`: conviver sem a prova no aparelho.
  - Causa `plugin-failure` ou `executor`: o degrau 1 grava a ocorrência em `note.md` e a Task segue a sequência da causa (QA → operator). Ela só sobe como `accepted-risk`, se o time não tiver contorno.
- F8: os dois ramos do portão passam a `blocked` com `waitsFor ladder`. O `/qa` que não aplica o `.scn` duas vezes vira `plugin-failure` e vai a `note.md`, junto com o degrau 1.
- C3: o `release.ps1` passa a conferir que toda chamada de `Set-AskRoute` no `run.ps1` e no `gate.ps1` leva tipo e evidência (o mesmo teste que hoje confere que a rota existe na matriz).

### 4.2 A causa do bloqueio como campo (F3)

- `mark.ps1 -To blocked` passa a exigir `-Cause <causa da matriz §1a>` (inclusive `environment`, `ceiling`, `executor`, `plugin` e `external`). A linha de "Bloqueios e riscos abertos" grava a causa e a versão do plugin (`cause: ceiling · v3.68.1`).
- O dono ("Quem") sai da matriz, não de palavra-chave. A regex de [mark.ps1:227](../scripts/checks/mark.ps1#L227) sai.
- O `run.ps1 done` já conhece a causa (o `cause` do `result.json`, o veredito do operator) e a passa ao `mark.ps1`. O dev não escolhe a causa.
- Linha antiga sem `cause:` é tratada como "sem causa": vai à triagem do Arquiteto (`/arc question` com a linha e as provas), nunca direto ao stakeholder.

### 4.3 A revisão final por Task (F2)

- `$redRoute` deixa de juntar: para cada Task em 🔴, o dono vem da causa (4.2), pela matriz.
- As Tasks do time são despachadas ao dono, agrupadas por dono (um `/arc question` com as cinco de prazo, por exemplo).
- Ao stakeholder vai um formulário só para as Tasks cujo tipo sobe e cuja evidência existe (4.1), com uma pergunta por rota.
- O `Say` diz o que o time está fazendo e só pede a decisão quando há rota `ready`.

### 4.4 Retomar depois de atualizar (F7)

- O `run.ps1 next` compara a versão gravada na causa (4.2) com a versão instalada. Uma Task em 🔴 parada em versão anterior é reaberta **uma vez** (`mark.ps1 -To build -Reopen resume`), com linha no run-log: "reaberta pela versão nova (3.67.10 → 3.68.2)".
- Se ela parar de novo na versão nova, segue o caminho da causa nova. Não há reabertura em laço: a marca de "já reaberta na versão X" fica na linha de Bloqueios.
- Linha sem versão (anterior à 3.68.2) conta como versão anterior: é reaberta uma vez.
- O `/team update` lista na linha ao stakeholder quantas Tasks paradas vão ser retomadas.

### 4.5 Pergunta casada com a rota e pendência que vence (F5, F6)

- A G24 confere **cada** pergunta do formulário. Cada uma tem de começar com o prefixo da rota `ready` (`.ask-route → prefix`) ou com o de uma pendência da §7 ligada a um impasse aberto e `ready`. Pergunta sem rota recusa o formulário inteiro e diz qual delas.
- Pendência da §7 ganha o id do impasse (`{impasse: S8-I40}`). O `run.ps1 next` dá como vencidas as pendências cujo impasse fechou ou cujas Tasks saíram de 🔴 (`pending.ps1 resolve -Summary "vencida: <Task> saiu de parado em <data>"`). A G3 recusa a pergunta de pendência vencida.

### 4.6 A trilha diz o que houve (F9)

- `Close-ImpasseRoutes` grava o motivo real: "respondido" só com a resposta do stakeholder (a pendência resolvida ou o `close` com `-Summary`). Rota apagada sem resposta grava "superado: <o que mudou>" (o dev começou, a Task saiu de 🔴, nova versão).
- O kanban mostra "superado" igual a hoje mostra "respondido".

### 4.7 O "sem avanço" com as opções do dono (F10)

- O formulário do `sem-avanco` oferece só o que é do stakeholder: encerrar o accept ou seguir esperando, e o estado de partida quando não há política.
- O cenário vai à QA pela sequência da causa `scenario`, sem formulário.

## 5. Testes

Na suíte de conferências (`run-check-tests.ps1`), pelo `run-all-tests.ps1`:

1. O portão com três Tasks em 🔴, uma por causa (`ceiling`, `executor`, `environment` com reparo falho): sai o disparo do Arquiteto e da QA, e o formulário só da de ambiente.
2. O portão com Task em 🔴 de linha antiga sem `cause:`: triagem do Arquiteto, sem `.ask-route`.
3. O `next` depois de uma troca de versão: a Task parada em 3.67.10 é reaberta uma vez. Parada de novo em 3.68.2, não é reaberta.
4. `ambiente` sem reparo: `.ask-route` com `ready:false`, e a G24 recusa. Depois do `target.ps1 -Repair` que falha, `ready:true`, e a G24 deixa passar.
5. `bloqueio` sem degrau 1: a G24 recusa e cita o par PO + Arquiteto. Com `impasse.ps1 close -Ladder` sem solução, passa.
6. Formulário com duas perguntas, a segunda de uma pendência vencida: a G24 recusa e cita a segunda.
7. Pendência ligada a uma Task que saiu de 🔴: o `next` a dá como vencida.
8. Rota apagada sem resposta: a trilha grava "superado", não "respondido".
9. `mark.ps1 -To blocked` sem `-Cause`: recusado (exit 2).
10. Degrau 1 fechado "sem solução" numa Task de causa `executor`, sem `-From`: a rota fica `waiting`, a ocorrência vai a `note.md`. Com `-From` de um `accepted-risk`, passa a `ready`.
11. C3: uma chamada de `Set-AskRoute` sem tipo ou evidência num script de teste faz o `release.ps1` falhar.

Na suíte de guardas (`run-guard-tests.ps1`): os casos 4, 5 e 6 pela G24.

Antes do PR: `run-all-tests.ps1 -Full -Detach` e `-Wait`.

## 6. Fora deste plano

- A rota `comandos` e a `configuracao-do-alvo`: elas já sobem pela matriz com o dono certo (o stakeholder é dono do `guards.json` e do build).
- Formulário fora do run (prepare, plan, `/po analyze`): já passa pelo `impasse.ps1 raise` desde a v3.66.0.
- A causa das falhas da T-113 fora da Task (`no such table: canteiro`): é do projeto, e vai ao par PO + Arquiteto ao rodar de novo.

## 7. Para destravar o garden antes da versão

1. Não responder as duas perguntas. Resolver a pendência 237 como "superada: Tasks retomadas na 3.68.1", e a 234 como "superada: a T-115 fechou às 14:23".
2. Reabrir as seis Tasks: `mark.ps1 -Task <ID> -To build -Reopen resume` para T-104, T-108, T-111, T-113, T-114 e T-122.
3. `run.ps1 next`. Com a 3.68.1, a suíte das cinco de prazo tem prazo estendido, e o teto duro vai ao Arquiteto. A T-104 roda com o toque corrigido da v3.67.12.

## 8. Riscos

- **Mais disparos do time antes de chegar ao stakeholder.** É o propósito, mas um `waiting` cujo dono não destrava deixa a Task parada. Mitigação: o degrau 1 sem solução vira `ready` (4.1), e o `waiting` aparece no `team-status`.
- **Reabrir depois de atualizar gasta uma rodada quando a versão nova não mexeu naquela causa.** Uma vez só por Task e por versão; o custo é uma rodada.
- **Projetos com quadro antigo.** A linha sem `cause:` vai à triagem do Arquiteto. Nada sobe ao stakeholder sem passar por ele.
- **A G24 mais estrita pode recusar formulário legítimo de quem ainda grava rota no formato antigo.** O C3 (4.1) pega as chamadas do plugin. A rota sem tipo é lida pelo `legacyRoutes` e conta como `ready` só nos tipos `direct` com `scriptOnly`.

## 9. O que mudou na implementação

- **A causa fica na coluna Degrau** (`causa X · vY`), não num campo `cause:` à parte. Quadro sem a coluna Degrau grava `(causa X · vY)` no fim da Natureza.
- **A falha do plugin vai ao Arquiteto**, não ao operator: o operator mede e não decide; o Arquiteto decide o contorno e registra em `note.md` com `[plugin]`.
- **A pendência vencida** é só a que a rota gravou (material começando por "rota "). A pendência escrita à mão não é tocada.
- **A G24 só confere a pergunta com outro prefixo.** A pergunta sem prefixo nenhum fica com a G3 (R34), que recusa com o prefixo pronto para copiar.
- **Não implementado:** a contagem, no `/team update`, das Tasks que seriam retomadas. A retomada acontece no `run.ps1 next` seguinte, uma vez por Task e por versão.
- **Corrigido de passagem:** `Get-BlockLines` e `Get-BuildStarts` liam a tabela de uma linha só como as células dela (`@(Get-Tables …)` embrulhava a lista).
