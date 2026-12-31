# Matriz de impasses — quem resolve cada impasse (R36)

> **Dono:** SM · **Fonte única** da regra "a decisão é de quem?" (v3.66.0). O [`hooks/impasses.json`](../../../hooks/impasses.json) é o derivado que os scripts e as guardas leem; o C3 (`scripts/checks/release.ps1`) confere os dois e confere que toda rota gravada pelo `run.ps1` e pelo `gate.ps1` existe aqui. Mudou a matriz, muda o JSON no mesmo ciclo.

**Por que existe.** Até a v3.65 a mesma regra morava em nove lugares — o `run.ps1`, o `gate.ps1`, as guardas G3, G20 e G24, a tabela "a decisão é dele?" do [`stakeholder-question.md`](../templates/stakeholder-question.md), a escada da R25 ([`workflow-sprint.md`](workflow-sprint.md) §Bloqueio), o §6b do [`workflow.md`](workflow.md) e os prompts do executor de Task e do PO — e cada correção tapava um deles. Na preparação do sprint 7 do projeto piloto (23/11), 15 de 22 chamadas ao stakeholder eram do time.

**Como se usa.** Quem trava (papel ou sessão) não pergunta direto ao stakeholder: declara o impasse no `impasse.ps1 raise` (§2), que diz o dono e grava o caso no registro da trilha (§3). Só os tipos que sobem gravam a rota ao stakeholder — e a G24 só deixa sair formulário com ela.

## 1. Matriz

| Tipo (`type`) | Dono (`owner`) | Sobe ao stakeholder (`reachesStakeholder`) | Evidência (`evidence`) | Só por script (`scriptOnly`) | Rotas antigas (`legacyRoutes`) | Exemplos |
|---|---|---|---|---|---|---|
| `scope` | `stakeholder` | `direct` | `detail` | não | — | entra, sai ou muda o que a História entrega; a reversão de um corte |
| `stored-data` | `stakeholder` | `direct` | `detail` | não | — | arredondar valores já gravados; migração que apaga ou reescreve dados |
| `schedule` | `stakeholder` | `direct` | `detail` | não | — | entrada fora da Planning acima da capacidade; prazo do sprint |
| `contradicts-acceptance` | `stakeholder` | `direct` | `consulted` | não | — | o relato pede outro formato para uma tela já aceita na Review |
| `gate` | `stakeholder` | `direct` | `gate` | não | `portao`, `review` | ① SDD, ③ pacote, aceite da Review, aceite do sprint 0, ajustes do `fix plan` (R33), ⚠️ aceito como dívida |
| `strategic` | `stakeholder` | `direct` | `detail` | não | — | trocar de stack ou de provedor, serviço pago, licença, ADR |
| `accepted-risk` | `stakeholder` | `direct` | `detail` | não | — | conviver com um gap conhecido sem corrigir |
| `external-action` | `stakeholder` | `direct` | `detail` | não | — | push, publicação, rede, dependência nova que nenhuma decisão cobre; comando que o classificador negou (uma vez por sessão) |
| `configuration` | `stakeholder` | `direct` | `detail` | não | — | chave do `guards.json` ou do `models.json` (arquivos dele no `ownership.json`) |
| `authorization` | `stakeholder` | `direct` | `detail` | não | — | escopo do engajamento de segurança, credencial de teste |
| `plugin-update` | `stakeholder` | `direct` | `detail` | não | — | o `/team update` com mudança de processo |
| `stakeholder-request` | `stakeholder` | `direct` | `quote` | não | — | "apresente em formulário e eu escolho" — a frase dele, citada |
| `blocked` | `stakeholder` | `afterLadder` | `ladder` | não | `bloqueio` | bloqueio que o par PO + Arquiteto não fechou (R25, degrau 2) |
| `product-gap` | `stakeholder` | `afterLadder` | `ladder` | não | `gap-produto` | o PO subiu o que muda para o usuário |
| `environment` | `stakeholder` | `afterLadder` | `none` | sim | `ambiente` | o reparo do ambiente não resolveu |
| `environment-repeated` | `stakeholder` | `afterLadder` | `none` | sim | `ambiente-repetido` | ambiente diagnosticado pela 2ª vez |
| `stalled` | `stakeholder` | `afterLadder` | `none` | sim | `travamento` | a mesma etapa travou de novo |
| `no-progress` | `stakeholder` | `afterLadder` | `none` | sim | `sem-avanco` | o portão não avança |
| `target-flapping` | `stakeholder` | `afterLadder` | `none` | sim | `vaivem-alvo` | o aparelho cai e volta sem parar (a massa que falhou com o alvo de pé não é vaivém: §6, FERRAMENTA DO PROJETO) |
| `starting-state` | `stakeholder` | `direct` | `none` | sim | `estado-de-partida` | a prova no aparelho não tem como começar e não há política; antes, o QA confere o começo do cenário (v3.78.1) |
| `target-configuration` | `stakeholder` | `direct` | `none` | sim | `configuracao-do-alvo` | APK sem depuração, `cdp.pageUrl` que não casa |
| `commands` | `stakeholder` | `direct` | `none` | sim | `comandos` | comando do plano que a G14 não libera (formulário único) |
| `technical` | `architect` | `never` | `none` | não | — | biblioteca da stack, padrão de projeto, estimativa, plugin oficial da plataforma; vira `strategic` só se mudar stack, provedor, custo ou licença |
| `design` | `user-experience` | `never` | `none` | não | — | mínimo legível, altura de card vizinho, comportamento em letra grande |
| `product-rule` | `product-owner` | `never` | `none` | não | — | texto de alerta, regra dentro do escopo aprovado, o que fazer fora da cobertura de dados |
| `proof` | `quality-assurance` | `never` | `none` | não | — | conferir um defeito no código; o relato do stakeholder **vale como evidência observada** — não se pede que ele confira de novo |
| `board` | `scrum-master` | `never` | `none` | não | — | qual passo vem primeiro, conversa nova ou não, a ordem da fila |
| `routine` | `routine` | `never` | `none` | não | — | "aciono a QA?", "anoto no documento?", "sigo?", "rodo a triagem antes?", ler estado ou log — quem perguntou executa |
| `record` | `file-owner` | `never` | `none` | não | — | anotar no `gaps.md`, no backlog, numa ficha — o dono vem do `hooks/ownership.json` |
| `plugin-failure` | `operator` | `never` | `detail` | não | — | permissão negada a passo do roteiro, script ou modelo do plugin com defeito — vai a `note.md` como ocorrência de plugin |

**Leitura das colunas.**
- **`reachesStakeholder`:** `never` = fica no time; `direct` = vai ao stakeholder; `afterLadder` = só depois do degrau 1 da R25 (o par PO + Arquiteto).
- **`evidence`:** o que o `raise` exige além do básico (§2):
  - `detail`: o `-Detail`, com o rótulo do JSON;
  - `consulted`: o `-Consulted` aponta a decisão aceita (§7 N, D-k ou o impasse);
  - `quote`: o `-Quote` com a frase do stakeholder, que a G24 confere no transcrito da sessão;
  - `gate`: o `-Gate` (① · ③ · review · sprint0 · fix-adjust · debt);
  - `ladder`: o `-Detail` com o que o degrau 1 concluiu.
- **`scriptOnly`:** a rota só é gravada pelo `run.ps1` ou pelo `gate.ps1`, e o `raise` recusa.
- **`legacyRoutes`:** o identificador que a `.team-project/.ask-route` já usava. Continua valendo, e a G24 e o `plain.ps1` o leem.
- **Encadeamento:** o dono de um tipo do time que conclui que a decisão muda escopo, dado, prazo ou aceite abre outro impasse, do tipo que sobe, com `-From <id do primeiro>`. O kanban mostra a cadeia.
- **Projeto:** `guards.json → impasses.extra` acrescenta tipos. Não muda dono nem subida de tipo que já está aqui.

### 1a. As causas do 🔺 GAP e do achado do portão
O `run.ps1 done -Result gap -Cause <causa>` e o `gate.ps1` (o achado do `validation.md`) acham o dono **por aqui**: a causa diz o tipo, e o tipo diz o dono (§1). Antes, cada script tinha um mapa próprio. A causa `code` não está aqui: no portão ela vira a Task de correção, e no GAP do dev vale como `design`. A `environment` também não: segue a escada de ambiente do `run.ps1`.

| Causa (`causes`) | Tipo (`type`) | Rótulo (`label`) | Sequência do executor (`sequence`) |
|---|---|---|---|
| `requirement` | `product-rule` | requisito | `product-owner` → `architect` → `developer` |
| `screen` | `design` | tela | `user-experience` → `architect` → `developer` |
| `design` | `technical` | desenho | `architect` → `developer` |
| `appearance` | `technical` | aparência | `architect` → `developer` |
| `process` | `technical` | processo | `architect` → `developer` |
| `scenario` | `proof` | cenário | `quality-assurance` → `developer` |
| `executor` | `proof` | executor do plugin | `quality-assurance` |

**A sequência do executor de Task (G7):** o `run.ps1 done -Result gap` grava em `.team-project/.gap-route` a sequência da causa. Enquanto o GAP daquela Task está aberto, a G7 deixa o executor disparar, para ela, só os papéis da sequência, mais o `operator`, que mede. Num GAP de requisito, o PO decide, o Arquiteto registra a decisão no plano e o dev volta; o executor não leva um GAP técnico ao PO nem pula o Arquiteto num GAP de tela. A rota sai quando a Task fecha ou com o GAP seguinte.

### 1b. Os papéis: o comando e o nome curto
| Papel (`roles`) | Comando (`command`) | Nome curto (`short`) |
|---|---|---|
| `product-owner` | `/po` | o PO |
| `user-experience` | `/ux` | o UX |
| `architect` | `/arc question` | o Arquiteto |
| `quality-assurance` | `/qa` | o QA |
| `scrum-master` | `/sm` | o SM |

### 1c. As causas do bloqueio (`mark.ps1 -To blocked -Cause`)
Desde a v3.68.2, a Task que para em 🔴 com linha em "Bloqueios e riscos abertos" leva a causa como campo, não como palavra no texto. O `mark.ps1 -Reason "<motivo>" -Cause <causa>` grava, na coluna Degrau, `causa <causa> · v<versão do plugin>`. O dono e a subida vêm do tipo (§1):
- **o portão (`gate.ps1`)** leva cada Task parada ao dono da causa dela, e não ao stakeholder por palavra-chave;
- **o `run.ps1 next`** reabre uma vez a Task que parou numa versão anterior do plugin.

Sem `-Cause`, o `mark.ps1` só aceita os motivos com etiqueta do próprio script: "prova no alvo pendente" (`environment`), "estado de partida" (`starting-state`) e "configuração do alvo" (`target-configuration`). Linha antiga, sem causa, vai à triagem do Arquiteto e nunca direto ao stakeholder.

| Causa (`blockCauses`) | Tipo (`type`) | Rótulo (`label`) |
|---|---|---|
| `environment` | `environment` | o ambiente de teste (alvo, máquina, serviço) que o reparo não trouxe de volta |
| `ceiling` | `technical` | o comando andava e chegou ao teto de tempo do projeto |
| `executor` | `proof` | o executor de prova do plugin (toque, leitura de tela) |
| `plugin` | `plugin-failure` | script, modelo ou permissão do plugin |
| `design` | `technical` | decisão técnica que o plano não cobre |
| `requirement` | `product-gap` | regra de produto que muda o que o usuário vê |
| `outside` | `blocked` | fora da Task: teste vermelho de outra parte, premissa, ordem da fila |
| `repeated` | `blocked` | o mesmo bloqueio voltou depois da resposta do dono: o time não o resolve sozinho |
| `starting-state` | `starting-state` | o estado de partida do app no aparelho |
| `target-configuration` | `target-configuration` | a configuração do aparelho de teste ou do build de debug |

### 1d. A rota em espera (v3.68.2)
A rota que o `run.ps1` e o `gate.ps1` gravam passa pela matriz como as outras: o tipo e a evidência dele. A rota gravada **antes** da condição dela fica em espera (`.ask-route` com `ready: false` e `waitsFor`), e a G24 recusa o formulário até a condição chegar:

| `waitsFor` | Espera | Quem passa a rota a `ready` |
|---|---|---|
| `repair` | o reparo do alvo falhar | o `target.ps1 -Repair` que sai com exit 4 |
| `ladder` | o par PO + Arquiteto concluir (degrau 1, R25) | `impasse.ps1 ladder -Summary "<o que o par concluiu>"` |
| `po` | o PO decidir o achado de requisito do portão | `impasse.ps1 ladder -Summary "<o que o PO subiu>"` |

**O degrau 1 não sobe causa do time.** Quando as Tasks da rota têm causa cujo tipo é `never` (`technical`, `proof` ou `plugin-failure`), o `ladder` só passa a rota a `ready` com `-Type` de um tipo que sobe, normalmente `accepted-risk` (conviver sem a prova), e o `-Detail` do que muda para o usuário. Sem isso, a causa fica com o dono dela, e a falha do plugin vai a `note.md`. No garden (S8, T-104), o par concluiu "decisão do PO/stakeholder" para uma falha do executor de toque, que o plugin já tinha corrigido.

**A trilha diz o que houve.** A rota apagada fecha os impasses do run como "respondido" só se a pendência da §7 foi resolvida. Senão, fecha como "superado: <o que mudou>".

**Porta única (v3.70.0).** O `Set-AskRoute` (`lib.ps1`) é o único que grava a `.ask-route`; a C3 reprova a entrega que a grave em outro lugar. A regra fica nele, não em cada ponto do `run.ps1` e do `gate.ps1`:
- **Tipo `afterLadder` ou `never` sem `waitsFor`:** a rota grava em espera do degrau 1 (`ladder`).
- **Saída do `next`:** a primeira linha depois da rota vira o disparo do Arquiteto, no lugar do formulário. As linhas seguintes viram contexto para ele.
- **Fala:** a linha PARA O STAKEHOLDER diz que o time está resolvendo.

**Os tipos técnicos do run sobem só pelo degrau.** São `environment`, `environment-repeated`, `stalled`, `no-progress` e `target-flapping`. O `ladder` deles exige `-Type` de um tipo da lista, com o `-Detail`:
- `external-action`: ação física ou fora da máquina;
- `configuration`: chave do stakeholder;
- `accepted-risk`: conviver sem a prova.

O reparo que falhou (`waitsFor: repair`) também passa ao degrau, não ao formulário.

**Origem.** No garden (S7–S8), 32 de 55 subidas eram desses tipos. A v3.68.2 já tinha a matriz, mas os 36 pontos que gravavam a rota não passavam por ela.

**Laço (v3.70.1, R-B).** Toda primeira PRÓXIMA AÇÃO do `run.ps1 next` passa pelo histórico (`.team-project/next-history.jsonl`, `Test-NextLoop` da `lib.ps1`):
- **Chave:** o texto da ação sem horas, PIDs, hashes e durações. O item continua na chave.
- **Retrato:** os arquivos do `.team-project` (fora os voláteis: marcadores com ponto, `run-log.md`, `*.jsonl`, `*.log`, `gate.json` e, desde a v3.70.4, o registro das rodadas em `runs/`) e o código do projeto (HEAD, diff e arquivos novos). Desde a v3.70.4, o `.md` e o `.json` entram sem os carimbos da rodada (data, hora, PID, id do registro e duração). A medição que reprova igual conta como a mesma ação; percentual, contagem e resultado continuam mudando o retrato.
- **Regra:** a mesma chave com o mesmo retrato sai uma vez (v3.81.0, D-3; até a v3.80, duas). A 2ª vai ao Arquiteto, a 3ª ao PO e a 4ª à porta única (rota `sem-avanco` retida).
- **O `kanban.md` no retrato (v3.81.0):** só o quadro (`## Kanban`, sem a previsão "falta ~… · termina às …") e os **Bloqueios e riscos abertos**. O Resumo, as Rodadas e o custo mudam a cada chamada pelo relógio e escondiam o laço. O disparo que o `next` mandaria de novo vira contexto, e a fala diz que o time resolve.
- **Isentas:** espera, reinício da sessão, fim da fila, formulário e o próprio degrau. Repetem de propósito.

Os contadores de cada caso que contam "rodou e falhou de novo" ficam quando o resultado muda entre as rodadas (aí a R-B não os cobre); a rodada que falha com o mesmo resultado já é laço desde a v3.70.4. A v3.70.3 tirou os contadores que a R-B e o registro cobrem.

**Estado gravado (v3.70.2, R-C).** O portão lê o estado registrado, em vez de deduzir:
- **Registro da rodada** (`.team-project/runs/<id>.json`): gravado pelo accept e pelo target (na trava do alvo, que aponta o registro) e pelo `quality.ps1`. Guarda o dono, o PID, a hora de criação do processo e o estado (rodando, terminou, encerrada). O "rodando" com o processo morto é a rodada **interrompida**.
- **Dono da trava:** a trava com o registro do mesmo PID e da mesma hora de criação é do plugin, mesmo rodando no shell do agente. A heurística da v3.69.7 (linha de comando, `progress.json`, filhos) fica só para a trava sem registro.
- **Motivo de medir de novo:** a rodada anterior interrompida ou encerrada aparece no motivo.
- **Coluna Fecha com** (`validation.md`): em cada achado `environment`, o QA escreve o comando ou a prova que o fecha. `quality.ps1` mede, `accept.ps1` ou `target.ps1` repara e repete, e outro comando o operator roda. Sem a coluna (formato anterior), o texto do achado não decide mais a rota (v3.70.3): o achado segue o caminho geral de `environment`.

**Continuam diretos** (decisão do stakeholder, 06/12/2026): `configuration`, `target-configuration`, `starting-state` (a política do `guards.json`), `commands` (o que a G14 não libera), `external-action`, `plugin-update` e os de produto e aprovação.

**Direto só com a pergunta que é dele (v3.78.1).** Tipo direto aberto por script só sai quando sobra uma decisão que nenhum papel toma — a porta é a mesma; o que muda é quem classifica:
- `commands`: o que falta se lê pela **mesma** G14 (`Get-RunListMisses`, o `pre-tool.ps1` em modo biblioteca), não por uma leitura própria; o script do plugin nunca falta. Antes, o `quality.ps1` do plugin virou formulário, o `run.ps1 allow` recusou gravá-lo e o formulário voltou (garden S9, T-144).
- `starting-state`: a rota espera o QA (`waitsFor qa`), dono do cenário. O QA ajusta o `.scn` sem formulário, ou conclui que o cenário está certo (`impasse.ps1 ladder`), e o formulário leva só o estado de partida ou a prova por teste.
- Proposta de configuração do fechamento sem mudança a decidir (comandos que ficam, contagem de reparos) não entra no formulário: vai a **Configuração para acompanhar** no `lessons.md`.

## 2. Declarar o impasse — `impasse.ps1`

```
powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/impasse.ps1" raise -Type <type> -Part <H-Z|T-098|F-010|S7|projeto> -Subject <chave-curta> -Origin <papel ou modo> -Consulted "<§7 N | D-k | S7-I3 | none>" -Text "<o impasse numa frase>" [-Detail "<…>"] [-NewFact "<o que mudou>"] [-From <id>] [-Distinct "<por que é outro assunto>"] [-Quote "<a frase do stakeholder>"] [-Gate <①|③|review|sprint0|fix-adjust|debt>] [-Path <arquivo, no tipo record>]
```

**O que o `raise` faz:**
- **Já decidido:** procura decisão para a mesma parte e o mesmo assunto, no registro de qualquer trilha e na §7 do README (linha `[RESOLVIDO …]` com `{subject: <chave>}`). Achou e não há `-NewFact`: **recusa** (exit 3), mostra a decisão e registra a recusa. O kanban a mostra como "não perguntou de novo".
- **Assunto novo numa parte que já tem decisões:** mostra os assuntos dela e exige `-Distinct`. Trocar a palavra não escapa do "já decidido".
- **Evidência:** confere a do tipo (§1).
- **Tipo do time:** imprime o dono e a linha `Agent` pronta. Não grava rota.
- **Tipo que sobe:** grava a rota (`.team-project/.ask-route`) com o texto simples, de onde o formulário parte (R22, H1). Em projeto com Identificador remoto, grava também a pendência **dentro** da §7 do README, com o prefixo R34 e o `{subject:}`, e diz com que prefixo a pergunta começa; o `close` a marca como resolvida.
- **Uma pergunta por vez (v3.81.4):** com Identificador remoto, se a pergunta da rota gravada ainda não saiu, o `raise` seguinte é recusado (exit 3, nada gravado): faça o formulário dela, feche e repita. O `stakeholder-request` passa à frente.
- **Impasse aberto que perdeu a rota (v3.81.4):** o mesmo `raise` (mesma parte e assunto) regrava a rota, com o mesmo id e a mesma pendência, em vez de recusar. Se a pendência já foi respondida na §7, ele manda fechar.
- **As rotas do `run.ps1` e do `gate.ps1`:** entram no mesmo registro pelo `Set-AskRoute` (`lib.ps1`), com o tipo pela rota antiga, a evidência e o `waitsFor` (§1d). A rota apagada fecha os impasses que o run abriu: "respondido" com a pendência resolvida, "superado" sem ela.
- **Durante o `sprint run`:** só o `run.ps1` e o `gate.ps1` levam ao stakeholder (R25 c). O `raise` de tipo que sobe é recusado, com uma exceção: o `stakeholder-request`, quando o stakeholder interrompeu, e nesse caso a parada (d) é `run.ps1 pause` antes. Os tipos do time seguem registrados.

**`close -Id <id> -Summary "<a decisão em frase simples>" -Ref "<arquivo>#<âncora>" [-Allow "<cmd>;<cmd>"]`:** fecha o caso, ligando-o ao lugar onde o dono gravou a decisão. O `-Allow` traz os comandos que a decisão aprovou:
- os que vão a `runCommands` passam pelo `run.ps1 allow`;
- os de instalação, rede ou push, que a G14 nunca libera ao papel, ficam no registro, e a sessão os roda em nome da decisão citada.

**`ladder -Summary "<o que o degrau concluiu>" [-Type <tipo que sobe> -Detail "<…>"] [-Ref "<arquivo>"]`** (v3.68.2): passa a rota em espera (`ladder` ou `po`, §1d) a `ready`, grava a conclusão no registro e a pendência na §7. Recusa sem rota em espera, e recusa a causa do time sem `-Type` de um tipo que sobe.

**`owner -Path <arquivo>`:** o dono do arquivo pelo `hooks/ownership.json`, com a linha `Agent`.

**`list [-Trail S7|B-002] [-Format plain|review]`:** o registro da trilha. O `review` sai pronto para a seção "Decidido pelo time sem você" da Review.

## 3. Onde fica o caso — o registro da trilha

| Situação | Arquivo |
|---|---|
| sprint aberto | `.team-project/sprints/<n>/team-decisions.jsonl` |
| bloco de fix do run ativo, ou aberto | `.team-project/fixes/B-<nnn>/team-decisions.jsonl` |
| fora dos dois (prepare, plan, triagem do `note.md`) | o sprint em preparação, `.team-project/sprints/<n+1>/team-decisions.jsonl`; a Planning herda |

- **O formato:** uma linha JSON por evento (`raise`, `close`, `refused`, `ladder`, `route`), só acrescentada; o estado é a dobra dos eventos do mesmo id. O id tem a trilha na frente: `S7-I3`, `B-002-I1`.
- **A decisão em si** fica no lugar do dono: a resposta técnica do Arquiteto, a spec do UX, a História ou o backlog do PO, o cenário da QA, a §7 do README para a do stakeholder. O registro é o índice.
- **A pasta do sprint em preparação** só com esse arquivo não abre o sprint: o número corrente vem do README §2.

## 4. Onde o stakeholder vê
- **Kanban do sprint e do bloco:** a subseção **"Decisões do time"**, no `## Controle`, é gerada pelo `kanban.ps1` a cada `raise` e `close` e não se edita à mão. Colunas: quando · o que foi decidido · quem decidiu · por que não precisou de você · onde está.
- **Resumo do kanban e `/team-status`:** a linha "o time decidiu N coisas sozinho; M subiram a você".
- **`/team-usage`:** a seção "Impasses (matriz, R36)", com o registro do sprint por resultado e por tipo e as recusas da G3, da G24 e da G26 no `guards.log`: é a medida da meta (no máximo 1 chamada desnecessária e 2 recusas da G3 por preparação).
- **Review e fechamento do fix:** a seção "Decidido pelo time sem você" (`impasse.ps1 list -Format review`). Qualquer linha pode ser revertida, e a reversão volta como `contradicts-acceptance` com `-From`.

## 5. As guardas
- **G24** (`hooks/pre-tool.ps1`): todo formulário da sessão principal só sai com a rota gravada. No `sprint run`, a rota vem do `run.ps1` ou do `gate.ps1`; fora dele, do `impasse.ps1 raise`. Vale um formulário por rota, com refação em 10 min. No `stakeholder-request`, a citação tem de estar numa fala do stakeholder na sessão.
- **G26** (`hooks/stop.ps1`): fora do `sprint run` (dentro dele, a G20), barra o turno que termina oferecendo uma ação do roteiro ("Quer que eu…?", "Posso…?") sem rota gravada.
  - O padrão é `warn` (`guards.json → impasses.offerGuard`): registra no `guards.log` e no `/team-usage` sem barrar.
  - O `enforce` vem depois de medir o falso positivo em campo.
  - As frases ficam em `hooks/impasses.json → offerPhrases`.

## 6. Exemplos do roteiro — quem decide o caso que já aconteceu

Os casos medidos nos projetos piloto, que até a v3.65 viviam na tabela "a decisão é dele?" do [`stakeholder-question.md`](../templates/stakeholder-question.md), cada um com o tipo da matriz (§1). Um caso novo entra aqui, com o tipo, e não no modelo da pergunta.

| Tipo | Se a pergunta é… | Quem decide | O que fazer |
|---|---|---|---|
| `routine` | cenário que só se prova por teste de código | o roteiro | o QA declara `# teste: SC-… — <por quê>` no `.scn`; o `run.ps1 next` marca `(teste)` na coluna Cenários e a linha no run-log (v3.67.4), sem formulário |
| `technical` | massa de dados (`seed`) ou id de teste que os cenários pedem e nenhuma Task do sprint cria; o QA voltou duas vezes sem escrever nem declarar os mesmos cenários (v3.67.4) | Arquiteto | `impasse.ps1 raise -Type technical` (o `next` imprime o comando): ele põe no plano ou na ficha a Task que cria o script da massa ou o id, e o QA declara `# aguarda <T-ID>`; ou decide a prova por teste (`# teste:`). A declaração da massa em `guards.json` → `targets.<alvo>.seeds` é da sessão quando a Task fecha |
| `technical` | nome de teste (id) que falta na tela | Arquiteto | 🔺 GAP: ele estende o plano ou o contrato de ids |
| `blocked` | teste vermelho fora da Task, premissa da sessão, em que commit entra uma correção, ordem da fila; o dono que recebeu o 🔺 GAP conclui que a decisão não é do time (v3.73.0) | par PO + Arquiteto (degrau 1) | `mark.ps1 -To blocked -Reason "<motivo>" -Cause outside -Decision "<quem concluiu e onde: D-<k>, a volta do degrau 1>"` (sem `-Decision` o mark recusa, v3.81.0); a fila segue nas independentes |
| `routine` | a Task espera outra Task aberta (o plano diz, ou o dev parou pela ordem) | o script | `mark.ps1 -To blocked -Reason "<motivo>" -Cause dependency -WaitsFor T-<n>`: a espera vai ao **Depende de** do quadro e a Task não fica 🔴 — a fila a segura até a outra fechar (v3.81.0). O `run.ps1 next` grava sozinho a dependência que o plano diz, antes do executor |
| `blocked` | a Task em 🔴 segura outra Task (está no **Depende de** dela) | par PO + Arquiteto (degrau 1) | o `run.ps1 next` leva ao degrau 1 na hora, sem esperar o portão; se ela segue em 🔴 depois do degrau 1, vai à porta única (`impasse.ps1 ladder`) (v3.81.0) |
| `blocked` | o mesmo bloqueio (as linhas do close que reprovam, e a causa do 🔺 GAP) volta depois que um dono o recebeu (v3.73.0) | par PO + Arquiteto (degrau 1) | o `run.ps1 done` marca a Task 🔴 com `-Cause repeated`, sem outro dev nem outro dono igual; a fila segue, e o portão a leva ao degrau 1 |
| `technical` | dois planos para a mesma Task, ajuste de lint previsto no plano | Arquiteto / o próprio plano | comparar e seguir; avisar em uma linha |
| `routine` | "sigo?", "tento de novo?", "retomo o sprint?" | o roteiro | `run.ps1 next` (ou, em outro comando, dizer em uma linha como retomar) |
| `routine` | estado de um processo, de um arquivo, de um log | quem pergunta | ler; nunca pedir ao stakeholder que rode um comando de leitura |
| `target-configuration` | o `accept` sai com exit 4 e `configuration` no `result.json` (APK sem depuração da WebView, Node < 22, várias páginas sem `cdp.pageUrl`, `cdp.pageUrl` que não casa nenhuma página carregada, app híbrido com `uiautomator`) | **o stakeholder**, dono do `guards.json` e do build — não é GAP, nem ambiente da Task, nem decisão do Arquiteto | formulário com a mensagem do `accept` e o que corrigir; sem reparo, sem dev, sem política de `deviceProofFallback` (não se aplica) |
| `technical` | FERRAMENTA DO PROJETO: a massa de dados (`seed`, `baseline`) ou o script de captura falhou com o alvo de pé — porta presa ou fixa, arquivo que falta, erro do script (v3.67.10) | Arquiteto | o `accept` grava `tooling` no `result.json`, e o `run.ps1 done -Result env` manda ao `/arc question`, que decide a correção no plano, e depois ao dev, sem reparo do alvo e sem contar queda. O diagnóstico das quedas repetidas tem o veredito `FERRAMENTA`, e o vaivém com a massa falhando e o alvo de pé sai de 🔴 pelo replan do roteiro. No garden (S8, T-119), o `capturar.mjs` com a porta 9222 fixa foi lido como ambiente: o reparo reiniciou um emulador sadio e o stakeholder recebeu "deixar bloqueado?" |
| `starting-state` | a prova no aparelho não roda (estado de partida; serviço fora do ar) | a política do projeto (`guards.json` → `run.deviceProofFallback`) ou, sem ela, o QA (o começo do cenário) e então o stakeholder **uma vez** | com a política, o `run.ps1 done` aplica a prova por teste sozinho; sem ela, o QA confere o `.scn` (ajustou: accept de novo, sem formulário) e, com o `impasse.ps1 ladder`, no formulário ofereça gravar a política, e a resposta se aplica com `run.ps1 prove -Task <T-ID>` — nunca editando plano ou quadro à mão |
| `routine` | a decisão já tomada não chegou ao plano ou ao quadro; "posso tirar de 🔴?" | o roteiro | prova por teste com `run.ps1 prove -Task <T-ID>`; a Task sai de 🔴 por `mark.ps1 -Task <ID> -To build -Reopen resume` (o reparo foi fora do repositório) ou `-Reopen replan -Decision "<a resposta>"` (a decisão muda o que o plano manda); nunca perguntar de novo o que já foi respondido |
| `technical` | plano acima de 30 KB numa Task em construção | Arquiteto | substitui o texto que a decisão derrubou, sem dividir a Task ([`sprint-run.md`](../process/sprint-run.md) §Plano acima de 30 KB); o `run.ps1 start` dá o prompt dele — nunca "encurtar ou dividir?" ao stakeholder |
| `routine` | arquivo alterado por outra Task trava o fechamento | o roteiro | o que já estava alterado quando a Task começou não é dela (`handoff/<T-ID>-alheios.json`); o close o ignora, siga |
| `technical` | id dinâmico que falta, comentário no HTML × lista no guards.json | Arquiteto | declara no código (`// testid-dinamico: <padrão>`), sem mexer no `guards.json` e sem formulário |
| `routine` | serviço do ambiente desligado (Docker…) | o roteiro | declarado em `guards.json` → `run.prereqs`, o `run.ps1 start` o sobe; formulário só se ele não subir |
| `routine` | "pode pausar?" / o stakeholder mandou parar | o stakeholder já decidiu | `run.ps1 pause` (apaga o `.active-run` e registra); nunca pedir que ele apague arquivo |
| `routine` | "quando posso atualizar o plugin?" | o roteiro | todo reinício por teto de contexto e todo intervalo entre Tasks é ponto seguro — a linha PARA O STAKEHOLDER já diz |
| `routine` | devolução de plano externo recusada | o roteiro | uma linha, sem formulário |
| `routine` | a medição, o teste ou o build ainda roda: "espero ou recomeço?" (v3.65.9) | o roteiro | esperar é o padrão: o `run.ps1 next` manda esperar com o watcher; travado na 1ª vez, encerrar e retomar sozinho (regra 5). Só a 2ª vez vai ao formulário |
| `plugin-failure` | a causa é um padrão do **próprio plugin** (valor que o plugin sugeriu ou gravou, regra dele) — "o plugin exige X e o app faz Y, como corrigir?" (v3.65.9) | o plugin | não é escolha do stakeholder: registre o defeito em `.team-project/note.md` (o `/review` o leva ao plugin) e siga com o padrão novo, se a versão instalada já o traz; o que o projeto **mudou por conta própria** continua dele. No garden (21/11, 08:50 → 17:30) o `readyExpr` do plugin esperava a rede inteira, e o stakeholder recebeu três formulários sobre como corrigir |
| `proof` | o achado de cenário voltou de novo depois da correção do QA (v3.65.9 · v3.65.13) | QA, depois o Arquiteto (degrau 1), depois o PO (degrau 2) | o portão conta só disparo real e zera quando a falha muda de passo; esgotado o QA, o Arquiteto revê a causa; voltando de novo, o PO decide o que é de produto (aceitar como dívida, mandar fazer de outro jeito). Formulário só com a pergunta que o PO subiu dizendo **o que muda para o usuário** (`**Stakeholder:** … — **Muda para o usuário:** …` no `gate/<ID>.md`), ou se o achado voltar **na mesma falha** depois do PO |
| `proof` | qual passo de teste usar, como o teste volta ao topo da lista, um contorno no cenário, a ferramenta de prova que falhou (v3.65.13) | QA; a ferramenta, o plugin | nenhuma opção muda o produto: o time decide e registra. O QA passa pelos contornos em ordem (a captura; voltar a tela ao estado inicial com `restart`, `back` ou outra aba; reordenar ou dividir o cenário; `seed`) antes de dizer que não há como, citando os verbos de [`scenario-language.md`](../../../standards/scenario-language.md) que conferiu. A falha da ferramenta é causa `executor` e vai como ocorrência em `.team-project/note.md`. No garden (22/11, 16:27) o stakeholder recebeu "o teste não consegue voltar ao topo da lista: como seguir?" — a sessão disse que a linguagem não tinha como, e a resposta (sair da aba e voltar) estava nos verbos que ela já tinha; a causa real era o executor rolando a faixa de filtros fora da tela |
| `routine` | instalar o app novo no aparelho, reiniciar ou reparar o emulador; "o adb foi negado à sessão" (v3.65.11) | o operator | a guarda nega o aparelho à sessão de propósito: é a rota, não um bloqueio. O reparo é `target.ps1 -Repair`; a instalação, o APK declarado em `targets.android.apk` (o accept instala). Formulário só se o app gerado de novo continuar o antigo **depois do Arquiteto** (o portão já diz) |
| `technical` | um comando foi negado pela ferramenta (o classificador de permissões negou o `adb shell am force-stop` que a nota do Arquiteto mandava rodar); "peço a permissão ao stakeholder?" (v3.68.1) | o Arquiteto | o `run.ps1 done -Result env` lê a negação no relatório do dev e manda o `/arc question`: o Arquiteto troca o passo pelo verbo do plugin (`target.ps1 -StopApp`/`-RestartApp`, `-Repair`, `accept.ps1`, `verify.ps1`) e corrige a nota de conhecimento. Sem reparo do alvo, sem contar queda e sem formulário. No garden (S8, T-115) a Task parou como "ambiente" e a pergunta ao stakeholder teve 4 recusas da guarda |
| `technical` | o build gerou o mesmo APK de antes; "o app está certo, sigo com o teste?"; investigar por que a geração não pega a mudança (v3.65.12) | o operator, depois o Arquiteto | o portão manda o operator gerar, instalar e repetir o aceite (o accept confere o app pelo conteúdo das fontes, não pela data); recusado de novo, o Arquiteto acha a causa e conserta o ambiente do build. A sessão não pausa nem pergunta: `run.ps1 pause` sem o pedido do stakeholder é recusado. No garden (22/11, 08:18 → 08:35) a sessão parou o run por conta própria e levou ao stakeholder cache, volume e hash. Depois, descobriu sozinha que o app estava certo e ainda perguntou se seguia |
| `routine` | "repito o aceite inteiro?" ou "o teste rodou com o app velho, refaço?" (v3.65.11) | o roteiro | o portão mede de novo quando a produção, os cenários **ou o app** mudaram (a correção que provou o cenário com outro app basta) e o `-Resume` reaproveita o que já passou com o mesmo app. Aceite completo por decisão do Arquiteto, só por causa estrutural |
| `technical` | a sessão discorda do `run.ps1 next` ("o script quer corrigir o código, mas o problema é outro") (v3.65.11) | o Arquiteto (degrau 1) | `/arc question` com as duas provas; a resolução dele (`gate/<ID>.md`) muda a rota. Nunca uma pergunta escrita ao stakeholder: a G20 barra o fim de turno que termina em pergunta sem formulário |
| `routine` | o APK do projeto não está declarado no `guards.json` (v3.65.11) | o roteiro | com uma pasta só de APKs no disco, o `next` (e o `/team update`, passo 7q) dá a declaração inferida: a sessão grava e diz em uma linha o que gravou e como desfazer. Formulário só com APKs em várias pastas ou nenhum |
