# Template — Sprint Retrospective (`/sm sprint close`)

Roda **depois da Sprint Review**, com o resultado dela à vista, e encerra o sprint. Curta e acionável: uma retrospectiva que não gera **uma** ação concreta foi tempo perdido.

> **Persistido em** `.team-project/sprints/<n>/retrospective.md`. No mesmo `/sm sprint close`, o SM **fecha** `sprint-backlog.md` e `kanban.md` — sem cópia nem snapshot. Com `planning.md`, `stories/`, `plan/`, `evidence/`, `consumption.md`, `review.md` e — se houve "investigar" — `plugin-report.md`, a pasta forma o registro completo e imutável do sprint ([`../process/artifact-ownership.md` §1e](../process/artifact-ownership.md)).

```markdown
## Retrospectiva — Sprint <n> — <data>

**Objetivo do sprint:** <a frase declarada na Planning> — **atingido?** <sim | parcial | não>
**Histórias:** <n aceitas · n com ressalva · n rejeitadas · n não terminadas>
**Tasks:** <n fechadas de n planejadas> · **Estimado × entregue:** <n> / <n> (<Δ%>)
**Pacote de abertura:** aprovado em <data> · <sem ajustes | ajustes pedidos: quais> · **bloqueios que chegaram ao stakeholder:** <n | nenhum>

### Métricas do sprint
| Indicador | Valor | Alerta | Regra |
|---|---|---|---|
| Gaps por plano | <n> | > 2 | R8 |
| Reprovações no QA | <n>/<total> | > 30% | R2/R8 |
| Tasks reabertas | <n> | > 1 | R7 |
| Lead time × estimativa | <n>× | > 2× | R2 |
| Tasks fechadas sem evidência | <n> | qualquer | R7/R12 |
| Violações de escopo (inclui entradas fora da Planning) | <n> | recorrente | R4 |
| Soma estimada × entregue no sprint | <Δ%> | > 25% dois sprints seguidos | §5e |
| História > 3× a unidade sem dimensionamento formal nem justificativa | <n> | qualquer | R13 |
| Projeto planejado sem registro de onboarding | <n> | qualquer | R14 |
| Requisito do SDD sem `brainstorm` nem `/po analyze`; `03`/`04`/`05` antes do portão ①; História antes do portão ② | <n> | qualquer | R15 |
| Task sem História de origem (fora de `## Itens sem História`), ou Task em construção antes da data do pacote de abertura aprovado | <n> | qualquer | R20 |
| Detalhamento de História com decisão técnica (arquivo, classe, endpoint, dados) | <n> | qualquer | R20 |
| História aceita fora da Sprint Review, ou aceite mirando uma Task | <n> | qualquer | R21 |
| Plano/veredito de engenharia sem citar a seção de `${CLAUDE_PLUGIN_ROOT}/standards/` aplicável | <n> | recorrente | R16 |
| Defeito em `${CLAUDE_PLUGIN_ROOT}/standards/` sem chegar ao `/review` seguinte | <n> | qualquer | R16 |
| **Carga fixa** por invocação (KB) — `agents/` + `commands/` — fase Check do PDCA (workflow §5c) | <atual> / <retro anterior> / <Δ> · causa se cresceu · ação: nenhuma \| corte candidato para `/review metrics` | crescimento sem regra ou cerimônia nova | §5c |
| **Conjunto sob demanda** (KB) — `roles/<papel>/` **sem os changelogs** | <atual> / <retro anterior> / <Δ> | idem | §5c |
| Entrada de changelog acima do teto | maior bloco `## vX.Y` de `process-changelog.md` | > 10 KB | R17 |
| Entrega sem bump: merge em `develop` sem `version` + entrada no `CHANGELOG.md`, ou `plugin.json` ≠ topo do `CHANGELOG.md`, ou entrada de `process-changelog.md` sem par — *só quando a retro roda sobre o repositório-fonte do plugin; num projeto consumidor, `n/a`* | <n> \| n/a | qualquer | R18 |
| Entrada de `process-changelog.md` sem bloco de evidência, ou com comando cuja reexecução dá saída diferente da registrada — *idem: só no repositório-fonte* | <n> \| n/a | qualquer | R19 |
| `/sm close` sem linha correspondente no Registro de transições, transição sem linha na Série, ou `kanban.md` com estimativa restante caindo sem fechamento que explique | <n> | qualquer | R24 |
| Sprint sem pacote de abertura aprovado antes da primeira Task em construção; ou `planning.md` sem a lista do que não entrou, com o motivo; ou protótipo do sprint sem fluxo ponta a ponta; ou bloqueio sem degrau nomeado; ou arquivo de `stories/` alterado depois da aprovação | <n> | qualquer | R25 |
| Correção da trilha `fix` fechada sem C1–C8 assinados, sem teste antes/depois, sem ✅ na linha dela ou acima de N arquivos; bloco acima do teto; `fix run` com Task em 🟨 — *saída de C4; `n/a` sem bloco no período* | <n> \| n/a | qualquer | R33 |

### Guardas e conferências do projeto

> Fonte: `.team-project/guards.log` (uma linha por disparo) e a saída de C2 (`project.ps1`), rodada **na retrospectiva** — sem regra nova. Log ausente: `n/a`.

- **Guardas:** deny legítimo <n> · falso positivo <n> · desligadas (`guards.json` → `disabled`) <IDs | nenhuma> · latência <média s por disparo>. **Falso positivo** = deny que o stakeholder ou o papel contestou com razão — vira ajuste de guarda no `/review`, nunca desligamento silencioso.
- **`project.ps1` (C2):** <tabela colada — R14, R15, R21, R31> · falhas: <IDs | nenhuma>.

### Régua de qualidade e achados repetidos

> Fonte: `${CLAUDE_PLUGIN_ROOT}/scripts/checks/quality.ps1 -Repeated` (v3.69.2) — o achado com a mesma causa e a mesma regra (Q<n> ou §<n.n>) em dois sprints ou mais, nos `validation.md` dos 4 últimos. Sem régua no projeto ou sem repetição: "nenhum".

- **Achados repetidos:** <causa · regra · sprints · IDs | nenhum>. Cada um vira **proposta de verificação automática** (regra de lint, teste de arquitetura, conversor) no formulário do fechamento; a aprovada entra como Task própria — o julgamento do QA encolhe a cada sprint.
- **Débito técnico:** <DT abertos no `## Débito técnico` do Product Backlog · os que passaram de 2 sprints | nenhum> · reserva usada no sprint: <n %> de <`quality.debtReserve`>.

### Lições do sprint

> Fonte: `sprints/<n>/lessons.md`, gerado por `${CLAUDE_PLUGIN_ROOT}/scripts/checks/knowledge.ps1 -Sprint <n> -Apply` **antes** do fechamento da pasta (v3.56.0). O SM copia os números e a decisão; não reescreve o conteúdo técnico (é do Arquiteto). Sem decisão de 🔺 GAP no sprint: "nenhuma decisão de GAP".

- **Origem × destino:** <a tabela do `lessons.md` — previsão · conhecimento · requisito · ambiente · processo × projeto · stack · plugin · nenhuma> · sem classificação: <n> (decisões anteriores à 3.56.0).
- **Promoções feitas:** <D-<k> → K-<n> · D-<k> → <STACK>-L<n> | nenhuma>.
- **Repetições com registro:** <n> — <qual registro existia e por que não chegou à Task (o Vale para não casava, ou chegou e não foi seguido) · a ação: alargar o Vale para, citar na ficha | nenhuma>. Alvo: zero.
- **Ocorrências de plugin (iii):** <n> — entraram no formulário único investigar × ignorar (Review, ou este `close` com a Review adiada).
- **Propostas de configuração e a decisão:** <proposta → aprovada e gravada · recusada | nenhuma>. Vão no **mesmo** formulário do fechamento (R25); o SM só grava o aprovado. A **Configuração para acompanhar** do `lessons.md` (comandos que ficam, reparos do alvo) é citada aqui, sem formulário.
- **Teto:** `knowledge.md` com <n> KB · <n> entradas locais de stack · <dentro do teto | consolidação aberta em `architect/consolidation.md` — primeiro item do próximo `prepare`>.

### Consumo real do sprint (tokens e duração)

> Lê [`consumption.md`](consumption.md) da **mesma pasta do sprint**, e só existe quando o projeto registra consumo — sem o arquivo, escreva `n/a` e siga. **Não é footprint** e **não se soma** às duas linhas de KB acima: aquelas medem a pegada estática do processo, esta mede o gasto real do trabalho dos papéis ([`../process/workflow-processo.md` §5c](../process/workflow-processo.md)).

| Papel | Modelo | Σ tokens | Instâncias · rodadas | Duração total | Leitura em uma linha |
|---|---|---|---|---|---|
| SM · PO · Arquiteto · UX · dev · QA · executor de Task (`task-runner`) | <modelo servido, com versão, do registro> | <n> | <n · n> | <mm:ss> | <o que explica o número — sprint de spike, retrabalho, harness completo> |
| operator ← <arc\|qa\|dev\|ux\|task-runner> *(uma linha por chamador)* | <modelo do `operator`> | <n> | <n chamadas> | <mm:ss> | <o que o chamador delegou — build, suíte, réplica> |
| **Total do sprint** (papéis + `operator`) | — | **<n>** | **<n>** | **<mm:ss>** | — |
| sessão principal *(linha do `consumption.ps1 -Session`, por `message.id` — v3.52.2)* | <modelo> | <n> | <n sessões · n chamadas> | <mm:ss> | <contexto da última chamada; acima do teto (padrão 100 mil), trabalho do executor de Task feito na sessão> |

- **Delegação ao `operator` — economia a investigar** (R28; lida das linhas `operator` e da seção "Execução delegada" dos relatórios). Por Task/História que delegou: consumo do **papel chamador** × consumo do **`operator`** que ele chamou, cada um com o seu modelo — <ID · papel · Σ · modelo × operator · Σ · modelo> \| nenhuma delegação. **Candidato a investigar, nunca economia afirmada:** sem a linha do papel *sem* delegar para comparar, o registro não mede a economia absoluta.
- **Contagem (R28):** chamadas em `.team-project/operator/<sprint>/` (um `report.md` ou `report-<log>.md` por chamada) = <n> × linhas `operator` do registro do sprint = <n> **·** `operator/pre-sprint/` nascidas desde o fechamento anterior = <n \| 0> × linhas `operator` de `.team-project/consumption.md` na mesma janela = <n \| 0> (exponha à parte as linhas `pre-sprint;`/`entre-sprints;` da janela) · divergência: <nenhuma \| jobs sem linha — o papel chamador não retratou>.

- **Contra o sprint anterior:** <Δ% e a causa, ou "primeiro sprint com registro">
- **Divergência contra a carga fixa** (§5c fase Act): <papel com carga fixa pequena e consumo alto, ou o oposto — candidato a investigar, nunca a cortar às cegas | nenhuma>
- **Ineficiência de consumo** (lida em `consumption.md`; as colunas de fonte são **Task/História** e **Nota**). Cada verificação é contagem sobre o registro, não impressão — sem linha que a sustente, escreva "nenhuma":

| Verificação | Como se mede | Achado | Regra ligada |
|---|---|---|---|
| **Papel repetido na mesma Task/História** | linhas com o mesmo papel **e** o mesmo ID; alerta a partir de **3** | <ID · papel · n · tokens · causa: plano raso, GAP, reprovação, bloqueio, comando refeito à mão> \| nenhuma | R2 · R7 · R8 |
| **Task ou História cara** | Σ tokens por ID contra a média das Tasks do sprint; alerta > **2×** | <ID · Σ · × a média · estimativa × entregue> \| nenhuma | R2 |
| **Papel desproporcional** | fatia do papel no total contra a **carga fixa** dele (§5c) e contra o trabalho que o quadro mostra | <papel · % do total · leitura> \| nenhum | §5c Act |
| **Modelo × trabalho** | Σ tokens por **modelo** do registro; o modelo mais caro concentra trabalho mecânico (leitura, repetição, formatação) ou o mais barato concentra retrabalho | <modelo · Σ · achado> \| nenhum — **candidato a investigar, nunca a trocar às cegas** | R3 |
| **Consumo × falha** | Tasks que também aparecem em "Reprovações no QA", "Tasks reabertas", "Gaps por plano" ou como bloqueio | <ID · indicador · Σ tokens> \| nenhuma | R7 · R8 · R25 |

- **O que este número não mede:** o custo da sessão principal — ele vem só da linha do `consumption.ps1 -Session`, que deduplica por `message.id` (v3.52.2); **nunca** some o `usage` linha a linha do transcript (cada resposta ocupa várias linhas: a análise à mão do sprint 3 do piloto inflou a orquestração ~1,8×). O total (papéis + `operator`) é um **piso**, não o gasto completo do projeto. **Premissa (`operator`):** o número devolvido pelo papel não inclui o do `operator` aninhado; medição em contrário volta ao `/review`. **Linha de sessão (`/usage`):** premissa própria, ainda **não verificada** no projeto-piloto — lida à parte, fora deste total ([`consumption.md`](consumption.md) §Regras).

### Custo × resultado

> Lê `consumption.md` (colunas Categoria e Unidade) e os vereditos, `pending.md` e formulários R22 do sprint; **sem regra nova**. Unidade de comparação: **História aceita** e Correção fechada — nunca o sprint nem a Task. Número indisponível: "não disponível — <motivo>" (R7); derivado (custo US$, rateio) é declarado como derivado, com a fórmula. **Linhas de sessão (`/usage`) são lidas à parte** — não entram na soma por invocação até a premissa delas ser verificada ([`consumption.md`](consumption.md) §Regras). Convive com a pegada estática, não se soma a ela (§5c).

| Indicador | Este sprint | Média dos 3 anteriores | Δ |
|---|---|---|---|
| Tokens por História aceita (com rateio de cerimônia em partes iguais — declare) | | | |
| Custo US$ por História aceita (observado `/usage` · ou derivado: fórmula e preço) | | | |
| % por Categoria — especificação · produção · verificação · retrabalho · cerimônia | | | |
| Aprovação na 1ª passada do QA | | | |
| GAPs por Task | | | |
| Defeitos que escaparam (janela de 2 sprints após o aceite) | | | |
| Toques no stakeholder por História (formulários R22 respondidos) | | | |
| Correções (fix): tokens por F-ID (linhas `F-<nnn>` + parte do bloco `B-<nnn>`, declarado) · promoção · reabertura *(`n/a` enquanto não houver Correção no sprint; detalhe no bloco "Trilha fix no período")* | | | |

**Leitura em 3 linhas:** onde o custo está · o que melhorou · o que piorou.
**Ação:** no máximo uma, roteada ao dono (mesma disciplina do §5c).

### Trilha fix no período

> Lê `.team-project/fixes.md` e `fixes/*/consumption.md`; `n/a` enquanto não houver bloco fechado desde a retrospectiva anterior. Fica **ao lado** do "Consumo real do sprint", **nunca somado a ele** — o consumo do bloco vive na pasta dele (R33). A saída de C4 (`fix.ps1`) de cada bloco é a evidência dos itens mecânicos; a leitura dos indicadores é julgamento do SM.

| Indicador | Período | Meta | Fonte |
|---|---|---|---|
| Blocos fechados desde a retrospectiva anterior · executados **durante** este sprint (coluna "Durante sprint") | <n · n> | — | `fixes.md` §Blocos |
| Σ tokens dos blocos (derivado) · custo por Correção fechada (Σ ÷ F-IDs fechadas; promovidas à parte) | <Σ · mediana> | ≤ 40% da mediana por Task de correção pontual (com a ponderação por modelo) | `fixes/*/consumption.md` |
| Tamanho médio do bloco | <n> | ≥ 2 Correções | `fixes.md` |
| Taxa de promoção | <%> | 10–40% (abaixo: critério frouxo; acima: triagem ruim) | `fixes.md` |
| Taxa de reabertura (F-ID citada em item novo do `note.md`, ou defeito no mesmo arquivo em 30 dias) | <%> | ≤ 10% — acima, reabre a decisão de não haver aceite na Review | `fixes.md` · `note.md` |
| Proporção de F-IDs revalidadas no `run` (D9) | <%> | alta e persistente = blocos planejados cedo demais | `plan.md` §Revalidação |
| Desvio: Correção fechada com arquivos acima de N · linha de consumo de bloco gravada no sprint | <n · n> | zero | C4 |

Revisão das metas depois das 10 primeiras Correções ou de 2 sprints, o que vier antes.

### O que funcionou (3)
1. <fato observável, não sensação>

### O que corrigir (3)
1. <problema> → <regra violada ou ausente>

### Ação única do próximo sprint
**<a mudança concreta>** — dono: <papel> — verificação: <como saberemos que pegou>

### Regras revisadas
- <nenhuma | R<n> ajustada porque ...>

### Relatório ao dono do plugin
Condicional a **ocorrência de plugin** (falha R27 persistente ≥ 2 · consumo de um papel por Task fechada > 2× a média dos últimos sprints — [`workflow-sprint.md` §5e](../process/workflow-sprint.md) "Ocorrência de plugin", fonte única). Com "investigar", os sintomas do processo, os números de consumo por papel e por modelo e as ineficiências acima saem em um **arquivo próprio**, [`plugin-report.md`](plugin-report.md), **sem contexto do projeto** — é ele que o stakeholder encaminha ao dono do plugin. Aqui só o ponteiro:

- **Ocorrência de plugin no sprint?** <nenhuma | <n falhas R27 · papel com consumo por Task fechada > 2× a média> — escolha do stakeholder na Review — **ou neste `sprint close`, quando a Review foi adiada** (v3.52.2) —, em <data>: investigar · ignorar e seguir>
- **`sprints/<n>/plugin-report.md` gerado?** <sim — <n> sintomas · <n> ineficiências | não — sem ocorrência ou "ignorar">
- **Encaminhado ao dono do plugin?** <sim, em <data>, pelo stakeholder | não — fica no arquivo para reincidência>

### Encerramento
- **Tasks não concluídas devolvidas ao Product Backlog, com a História:** <IDs, ou "nenhuma">
- **Ressalvas e débitos da Review registrados no Product Backlog:** <sim — com dono | nenhum>
- **Consumo do sprint lido antes do fechamento:** <sim — seção acima preenchida, com modelo e ineficiências | n/a — o projeto não registra consumo>
- **`plugin-report.md` escrito e relido contra vazamento de contexto do projeto:** <sim | n/a — não houve "investigar">
- **Versão da entrega (v3.82.0):** <versão, reservada em `releases.md`; fecha no `git-flow.ps1 finish`, depois desta retrospectiva | sem pacote — <motivo> | n/a — o projeto não declara `release`>
- **`sprints/<n>/` fechado (R24 · R25):** `sprint-backlog.md` fechado, `kanban.md` fechado (seção "Fechamento" preenchida), `stories/`/`plan/`/`evidence/` com o que seus donos produziram — <sim | não, com o motivo>
```

## Regras

- **Roda depois da Sprint Review, nunca antes.** A retrospectiva olha o resultado do aceite; invertida, ela discute processo sem saber se o valor chegou. **Review adiada** (v3.52.2 · `review.md` com `**Estado:** adiada para o sprint <n+1> — <motivo>`): a retrospectiva roda assim mesmo, diz que o aceite ficou para a Review seguinte, e o **formulário de ocorrência de plugin** (investigar × ignorar), que viveria na Review, abre **aqui, no `sprint close`**, uma vez.
- No máximo **uma** ação por retrospectiva. Três ações = nenhuma ação.
- Todo "o que corrigir" aponta para uma regra de [`../process/working-rules.md`](../process/working-rules.md) — violada ou faltante. Se não aponta para nenhuma, ou é ruído, ou é regra nova a escrever.
- Métrica sem fonte não entra. As fontes são: relatórios do dev, `sprints/<n>/evidence/`, `sprints/<n>/sprint-backlog.md` e o registro de aceites de `sprints/<n>/review.md` — todas na pasta do próprio sprint. **Exceção do bloco "Custo × resultado":** lê também `consumption.md` e, para "Defeitos que escaparam", o `pending.md` (fora da pasta, porque a janela de 2 sprints atravessa sprints). Conta só a entrada `Origem: stakeholder` com `História do aceite` = `H-nnn + sprint do aceite` **dentro da janela**; `H-nnn · fora da janela`, `não identificada` e `não aplicável` ficam de fora da contagem e vão numa nota da linha (n de cada).
- **O sprint não encerra com pendência sem destino.** Task inacabada volta ao Product Backlog com a História (R5); ressalva da Review vira entrada com dono (R12 · R21).
- A linha de footprint (KB) é a fase **Check** do ciclo de eficiência ([`../process/workflow-processo.md` §5c](../process/workflow-processo.md)): mede `agents/` + `commands/` + `roles/<papel>/` do processo, compara com a retrospectiva anterior e alimenta o giro de `/review metrics`, que roda a cada 3 sprints. Crescimento sem regra ou cerimônia nova é candidato a corte, não a nota.
- **Consumo real ≠ footprint.** A seção de consumo soma o que a sessão que orquestra registrou por invocação de papel (e as linhas `operator` que o papel chamador retratou) — mede **o trabalho dos papéis**; a sessão principal entra só pela linha do `-Session` (por `message.id`), lida à parte. Não some as duas linhas de footprint com o total de consumo: são medidas diferentes, lado a lado, nunca um total único.
- **O consumo é lido antes do fechamento da pasta.** A seção acima lê `sprints/<n>/consumption.md` enquanto o sprint ainda está aberto; depois do `/sm sprint close` a pasta é registro imutável. Não há arquivamento a fazer — o registro já nasceu dentro do sprint a que pertence.
- **Sintoma de processo é sintoma, não proposta.** O `plugin-report.md` descreve **o que doeu**, com quantas vezes; quem transforma sintoma em mudança é o `/review`, no repositório-fonte. Retrospectiva que já traz a regra reescrita pulou o único lugar onde conflito com regra vigente é analisado.
- **A análise de consumo aponta onde olhar, não o que cortar.** Repetição, Task cara e modelo desproporcional são **candidatos a investigar** — a causa vem do registro (Nota, Task/História) e do quadro, e a decisão de mudar é do `/review`. Achado sem linha de `consumption.md` que o sustente não entra (R7). A divisão entrada/saída de tokens **não é observável** ([`consumption.md`](consumption.md)); não se calcula.
- **`sprints/<n>/` fecha por último, depois de tudo o resto estar decidido** (R24 · R25): fechar `sprint-backlog.md` e `kanban.md` antes de a Review decidir aceite/ressalva/rejeição, ou antes de Tasks inacabadas voltarem ao Product Backlog, congela um estado que ainda vai mudar. `review.md` é exceção: entra antes, no `/sm sprint review`, porque é o registro do próprio evento da Review.

## Exemplo de leitura

> Gaps por plano em 4 (alerta > 2): o Plano de Implementação está raso — nas duas vezes o dev parou por assinatura de método que o plano assumia e não existia no código.
> **Ação:** o passo 2 do Plano de Implementação ("contexto de código a ler") passa a exigir que o Arquiteto cole a assinatura real do método, não só o caminho do arquivo. Verificação: gaps por plano ≤ 1 no próximo sprint.
