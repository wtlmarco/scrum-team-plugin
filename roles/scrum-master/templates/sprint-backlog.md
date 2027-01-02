# Sprint Backlog

> **DOCUMENTO VIVO** · **Dono:** SM · **Atualizado em:** <data> · **Estado:** <proposta | vigente | **fechado** em <data>>
> Vive em `.team-project/sprints/<n>/sprint-backlog.md` — dentro da pasta do sprint a que pertence ([`../process/artifact-ownership.md` §1e](../process/artifact-ownership.md)). As Tasks saem da quebra das Histórias candidatas, na Planning Meeting ([`../process/workflow-sprint.md` §5e](../process/workflow-sprint.md)).
> **Vive e fecha no mesmo lugar:** no `/sm sprint close` este arquivo é **fechado**, não copiado — não existe `sprint-backlog-snapshot.md`.
> O caminho não é fixo: `.team-project/README.md` §2 declara **qual é o sprint corrente**, e é por lá que qualquer papel acha este quadro.

## Sprint <n>

| | |
|---|---|
| **Objetivo do sprint** | <uma frase, derivada das Histórias que entraram> |
| **Janela** | <início> → <fim> · duração declarada em `.team-project/README.md` |
| **Capacidade** | <n> · média entregue nos 3 sprints anteriores: <n> |
| **Somatório planejado** | <n> — <dentro da capacidade \| acima, com a justificativa em nota> |
| **Versão da entrega** | <2ª casa, a padrão \| 1ª casa — <motivo>, decidida pelo stakeholder em <data> \| n/a — o projeto não declara `release` no `guards.json`> |
| **Decisões da Planning** | [`planning.md`](planning.md) — o corte, a varredura de bloqueios e **o que veio da Review anterior e não entrou** |

### Pacote de abertura — o portão ③ deste sprint (R25 · [`../process/workflow-sprint.md` §5g](../process/workflow-sprint.md))

| | |
|---|---|
| **Decisão do stakeholder (formulário — R22)** | <aprovar · aprovar com ajuste · reprovar — **registro único do ③**; a ficha do protótipo do sprint (UX) só aponta para esta linha> |
| **Aprovado por** | <stakeholder — nome> |
| **Aprovado em** | <aaaa-mm-dd — data do formulário; é a data que o `close.ps1` (C1) compara com a entrada da Task em 🟨 — R20 · R25> |
| **Protótipo navegável do sprint** | <caminho/URL do protótipo costurado com as telas das Histórias que entraram> · **navegação declarada pelo stakeholder em** <data> (aprovar a declara — R15 · R34) · **fluxo ponta a ponta coberto:** <qual> |
| **Canal da decisão** | <celular \| terminal — por onde o stakeholder respondeu o formulário do ③ (R34); lido pelo C2> |
| **Protótipo (URL · rótulo)** | <https://claude.ai/artifact/<id> · ③ v<n> \| n/a — <motivo> — artifact privado publicado pela conta remota do projeto; o rótulo é o da versão que o stakeholder viu (R15 · R34); lido pelo C2> |
| **O que foi submetido** | Sprint Backlog fechado (abaixo) + critérios de aceite das Histórias que entraram + o protótipo acima + `planning.md` |
| **Ajustes pedidos na aprovação** | <o que mudou antes do aceite \| nenhum> |
| **`stories/` congelado em** | <data — as Histórias como foram aprovadas; alterar depois é violação de escopo (R4)> |

> Sem esta seção preenchida — **inclusive a data em `Aprovado em`** —, **o sprint não arrancou**: esta aprovação é o portão ③ de **todas** as Histórias abaixo, de uma vez (R20 · R25).

**Capacidade:** <n> desenvolvedor(es). Com um só dev, este quadro é uma **fila** — uma Task em 🟨 por vez (R1). *Est.* é na unidade declarada no contexto do projeto.

Legenda de estado: ⬜ a fazer · 🟦 plano · 🟨 construção · 🟪 QA · ✅ fechada (técnica) · 🔴 bloqueada

> **Fechada ≠ aceita.** ✅ significa veredito ✅ do QA e `/sm close`. O aceite é da **História**, na Sprint Review — o PO conduz, o **stakeholder decide** (R21).

---

## História H-<nnn> — <título> (<criticidade>)

<Uma frase dizendo que valor esta História destrava e por que vem nesta posição.>

**Congelada em:** [`stories/H-<nnn>.md`](stories/) — a História como foi aprovada no pacote de abertura (dono: PO). A fonte **viva** continua sendo o Product Backlog.
**Portão ③:** aprovado no **pacote de abertura deste sprint**, na data acima. Sem ele, nenhuma Task desta História entra em construção.

| ID | Task | Est. | Trilha | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto | Para o stakeholder |
|---|---|---|---|---|---|---|---|---|---|---|
| ⬜ T-<nnn> | <o que é feito, em uma linha> | <n> | plena | dev | <IDs ou —> | [`plan/T-<nnn>-<slug>.md`](plan/) | [`delivery/T-<nnn>.md`](delivery/) | <SC-nnn (novo), SC-nnn (regressivo) \| nenhum aplicável — motivo> | <como se prova que ficou pronto> | <o que a pessoa reconhece no app, sem termo técnico, até ~8 palavras — ex.: "filtro de estado da tela Geral"> |

> Nota do SM: <serialização forçada, migration compartilhada, risco específico — só quando houver>

---

## Itens sem História

> *Só existe se a Planning puxou item sem História* (v3.67.2 · R20): correção da trilha `fix` promovida ao sprint, pendência de qualidade, arrumação técnica. **A origem é a linha do Product Backlog** (coluna Origem). Constrói, se prova e passa pelo portão do QA como as outras Tasks e entra no quadro e no burndown; **não entra no aceite por História** da Review, que a lista com o veredito do portão.

| ID | Task | Est. | Trilha | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto | Para o stakeholder | Origem |
|---|---|---|---|---|---|---|---|---|---|---|---|
| ⬜ T-<nnn> | <o que é feito, em uma linha> | <n> | plena | dev | <IDs ou —> | [`plan/T-<nnn>-<slug>.md`](plan/) | [`delivery/T-<nnn>.md`](delivery/) | <SC-nnn \| nenhum aplicável — motivo> | <como se prova que ficou pronto — é dele que o QA escreve o cenário, sem História> | <o que a pessoa reconhece no app> | <linha do Product Backlog — ex.: 19h (F-010)> |

---

## Correção do portão — sprint <n>

> *Só existe se o portão do QA deu ⚠️/❌ sem a decisão do PO* (v3.52.2 · [`../process/sprint-run.md`](../process/sprint-run.md) §Validação do sprint). **A sessão grava a linha** quando o `run.ps1 next` manda abrir a correção; o plano é do Arquiteto e o executor de Task a constrói. O ✅ das Tasks originais **não muda** (R25).

| ID | Task | Est. | Trilha | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto | Para o stakeholder |
|---|---|---|---|---|---|---|---|---|---|---|
| ⬜ Q-S<n> | <os IDs dos achados que ela corrige — S<n>-F<k> de causa `code` ou resolvidos como `code` — e o que corrigem, em uma linha (v3.63.0: é pelos IDs que o portão sabe o que ela corrige)> | <n> | plena | dev | <IDs ou —> | [`plan/Q-S<n>-<slug>.md`](plan/) | [`delivery/Q-S<n>.md`](delivery/) | <os cenários do sprint que o achado reprovou> | <o que o ajuste corrige, em palavras do produto — ex.: "títulos cortados na letra Grande"> |

---

> **Controle das Tasks** — Entradas fora da Planning, Bloqueios e riscos abertos, Decisões pendentes do stakeholder — vive no [`kanban.md`](kanban.md) da mesma pasta, embaixo do Burndown (v3.51, G1). Este quadro fica só com as Histórias e as Tasks.

---

*Atualizado pelo SM na Planning (`/sm sprint plan`), no acompanhamento (`/sm board`) e a cada `/sm close <T-ID>`. **Fechado** em `/sm sprint close` — sem cópia nem snapshot; este arquivo é o registro do sprint.*

---

## Como preencher

- **ID** — segue a convenção do projeto (`.team-project/scrum-master/context.md`): `T-nnn` para Task, `H-nnn` para História; Task nascida de GAP reusa o ID do GAP; quebra usa sufixo (`T-012a`).
- **Toda Task fica sob a História a que pertence, ou em `## Itens sem História`** (v3.67.2, R20). O item sem História (correção promovida, pendência de qualidade) cita a linha do Product Backlog na coluna Origem. **Task habilitadora** (scaffold, ambiente, base comum): fica sob a primeira História que depende dela; as das outras Histórias a citam em "Depende de". Não há seção `## Habilitadora` (decisão do stakeholder, 23/10/2026).
- **Tabelas auxiliares** (rastreabilidade Task ↔ História, trilha por Task) podem vir depois da última História, sob um título `## ` próprio: os scripts (`run.ps1`, `kanban.ps1`, `close.ps1`, G20) leem como Task as linhas das tabelas sob `## História H-…`, `## Itens sem História` e `## Correção do portão — sprint <n>`. **Seção com outro título cuja tabela tem o formato do quadro** (1ª coluna ID e as colunas Task e Plano) **também é lida, como itens sem História** (v3.67.2: no garden, 14 Tasks em `## Itens de correção…` e `## Gaps de qualidade…` ficaram fora de todo script). A tabela auxiliar, sem as colunas Task e Plano, segue de fora (v3.51.4).
- **Correção do portão** (v3.52.2) — ID `Q-S<n>` (mais de uma: `Q-S<n>b`, `Q-S<n>c`), gravada pela sessão quando o portão do QA dá ⚠️/❌ sem a decisão do PO; mesma tabela das Histórias; não é entrada fora da Planning (não cresce o escopo). Sem a seção, a correção que toca código de Task ✅ fica sem registro (R24) — achado contra a orquestração.
- **A linha "Sprint corrente"** de `.team-project/README.md` §2 segue o modelo (`| **Sprint corrente** | **<n>** — …`); desde a v3.51.4 os scripts aceitam também o número sem negrito ou depois de "sprint" (`| **Sprint corrente** | sprint **2** …`).
- **As colunas Plano, Evidência e Cenários são ponteiros, não conteúdo.** O plano é do Arquiteto (`plan/`), a evidência é do QA (`evidence/`), e este quadro é o que **relaciona** História ↔ Task ↔ plano ↔ evidência ([`../process/artifact-ownership.md` §1e](../process/artifact-ownership.md)). Ponteiro que não resolve é achado de processo.
- **Cenários** — lista de IDs (`SC-nnn`) mapeados pela QA na Planning, novos e regressivos aplicáveis, ou "nenhum aplicável" com o motivo (R30, DoR da Task). **Modo de prova (v3.53.2):** `SC-nnn` puro se prova **na tela** (`.scn` + `accept` no alvo); `SC-nnn (teste)` se prova pelos testes do plano — serviço, render, processo, gate, ação irreversível — e não pede `.scn` nem `accept`. O conteúdo do cenário fica em `.team-project/quality-assurance/scenarios/`, dono da QA — esta coluna nunca copia o cenário, só referencia o ID.
- **O ponteiro do protótipo do sprint fica no pacote de abertura, não numa cópia.** O artefato é do UX e vive onde ele declara; duplicá-lo aqui criaria duas verdades.
- **Est.** — na unidade declarada no projeto, atribuída pelo time na Planning. Task acima de uma unidade é candidata a quebra (R2), sempre dentro da mesma História.
- **Depende de** — dependência real de execução, não de preferência. É o que define a ordem, mais do que a criticidade.
- **Trilha** (v3.46 · R23) — `plena` ou `leve`, decidida na Planning (passo 5). **Leve só se tudo for verdade:** estimativa ≤ 0,5; até 4 arquivos; sem migration; sem segurança (§10 do plano); sem interface; sem arquivo protegido — documentação pura é sempre leve. Na leve, plano curto disparado em Sonnet e QA nas frentes que a Task toca; a evidência não muda. Quadro anterior à v3.46 sem a coluna = plena. **`sdd`** (v3.67.0) — a **Task do SDD** da História de evolução (Origem `A-<nnn>` com "O que muda no SDD" não nulo, ou com Delta técnico): `SDD da H-<nnn>: <seções afetadas>`, Dono `PO + Arquiteto`, Depende de todas as outras Tasks da História, Plano `—`, Evidência `[docs-consolidation.md](docs-consolidation.md)`, Cenários `nenhum aplicável — documentação`. **Não vai ao dev:** a consolidação dos documentos vivos a executa depois do portão do QA, e o `run.ps1` a marca ✅ quando as linhas dela estão aplicadas e versionadas. Exemplo: `| ⬜ T-063 | SDD da H-031: 01 RF-044, 04 §3 | 0,25 | sdd | PO + Arquiteto | T-061, T-062 | — | [docs-consolidation.md](docs-consolidation.md) | nenhum aplicável — documentação | linhas da T-063 aplicadas no commit docs(sdd) | documentação da exportação em PDF |`.
- **Critério de pronto / evidência** — precisa citar o comando, teste ou passo de UI que prova a conclusão. "Funcionando" não é critério.
- **Para o stakeholder** (v3.59.0, última coluna) — o nome da parte como quem é de negócio a reconhece no app, em até ~8 palavras e sem termo técnico (sem nome de arquivo, de classe, de campo ou de regra): "filtro de estado da tela Geral", não "`opcoesFiltroStatus` vira campo calculado". Escrita pelo **PO** na Planning (passo 4 da [`workflow-sprint.md` §5e](../process/workflow-sprint.md)), junto com a quebra. É o nome que o `kanban.md` (Resumo, Agora e Kanban), o `/team-status` e a fala da sessão durante o `sprint run` mostram, com o código no fim (`… (T-081)`). Vazia ou ausente (quadro anterior à v3.59.0): vale o título da História, com "parte k de m" quando ela tem mais de uma Task. É a última coluna de propósito: os scripts que leem o quadro por posição não mudam.
- **Uma migration por Task.** Tasks que compartilham a mesma migration viram uma Task só.
- **No fechamento do sprint**, Task não concluída volta ao Product Backlog **junto com a História** — não fica pendurada no quadro do sprint seguinte (R5 · §5e).
- **Toda mudança de marcador aqui ganha linha no Registro de transições e na Série de [`kanban.md`](kanban.md)** (até a v3.50, `burndown.md`), na mesma pasta (R24) — o Registro vive lá, não neste quadro (v3.44.1). Rodada de `/sm board` sem mudança de marcador não escreve linha nenhuma; "sem transição" não é evento.
- **🔴 não para a fila do sprint.** A Task bloqueada ganha a linha de transição no `kanban.md` e entra em "Bloqueios e riscos abertos" (no `kanban.md`, §Controle) **com o degrau nomeado**; a fila segue nas Tasks cujas dependências estão satisfeitas. Só o que o degrau 1 (PO + Arquiteto) não fechar sobe a "Decisões pendentes do stakeholder" (R25) — pela lista do README §7 (`pending.ps1 add`), de onde o `kanban.ps1` gera a tabela (v3.78.0).

### Exemplo

```
## História H-014 — Exportar o resultado da análise (alta)

Destrava a saída do dado da plataforma: hoje o analista refaz o quadro no slide.
Congelada em: stories/H-014.md · Portão ③: pacote de abertura aprovado em 03/09/2026

| ⬜ T-041 | Endpoint de exportação respeitando o filtro aplicado | 1 | plena | dev | — | plan/T-041-export-endpoint.md | evidence/T-041.md | SC-014 (novo) | Teste de integração: 214 linhas na tela = 214 no arquivo | exportar a análise com o filtro da tela |
| ⬜ T-042 | Assinatura e expiração de 24h no link de download | 1 | plena | dev | T-041 | plan/T-042-signed-url.md | evidence/T-042.md | SC-015 (novo), SC-014 (regressivo) | Teste: assinatura válida (200), expirada (410), adulterada (403) | link de download que vale por 24 horas |
| ⬜ T-043 | Filtro de colunas por permissão do perfil | 1 | plena | dev | T-041 | plan/T-043-column-acl.md | evidence/T-043.md | SC-016 (novo), SC-014 (regressivo) | Teste de isolamento: perfil júnior não recebe a coluna de custo | cada perfil vê só as colunas permitidas |
```
