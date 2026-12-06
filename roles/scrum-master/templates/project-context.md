# Template — Contexto do Projeto (`.team-project/`)

Este é o modelo do **diretório de contexto** que o time lê para trabalhar num projeto concreto. O plugin `team` é agnóstico; sem este diretório, nenhum papel opera.

## Estrutura a criar

```
.team-project/
├── README.md                 ← este modelo · declara o SPRINT CORRENTE (§2)
├── how-to.md                 cópia de `${CLAUDE_PLUGIN_ROOT}/how-to.md` — guia de uso, não editar aqui
├── note.md                   fila de relatos do stakeholder — escrita por ele, tratada pelo PO via `/po analyze`
├── consumption.md            consumo fora de sprint (Nota pre-sprint;/entre-sprints;) — nasce vazio, sem rotação
├── operator/                 jobs do `operator` (report + log) — nasce sob demanda; SM verifica e poda
├── consulting/               casos de consultoria externa, C-<nnn>-<slug>/ — nasce sob demanda (R32)
├── fixes.md                  índice das Correções (trilha fix, R33) — nasce na primeira Correção; modelo `templates/fix-log.md`
├── fixes/                    F-<nnn>.md (ficha, PO) e B-<nnn>/ (bloco: plan.md · consumption.md · verdict.md) — nasce na primeira Correção
├── sprints/                  registro de execução, um subdiretório por sprint
│   └── <n>/                  planning.md · sprint-backlog.md · stories/ · plan/ · evidence/
│                             consumption.md · kanban.md · review.md · retrospective.md · plugin-report.md
├── scrum-master/             context.md
├── product-owner/            context.md · product-backlog.md
├── architect/                context.md · spikes/ · calibration/ *(sob demanda: plano de calibração, sem sprint corrente)*
├── user-experience/          context.md · prototype/ (+ prototype/sprint-<n>/) · journeys/ · screens/
├── developer/                context.md
└── quality-assurance/        context.md · baseline.md
```

> **`.team-project/` inteiro fica fora do git (R31):** `/team init` acrescenta a linha `.team-project/` ao `.gitignore` da raiz (só acrescenta). O git recebe só o produto — código e o **diretório de produto** declarado no §4.
>
> As pastas de papel usam o **nome completo do papel**, igual a `${CLAUDE_PLUGIN_ROOT}/roles/`. **`sprints/` não é pasta de papel:** o registro de execução é organizado **por sprint**, porque contém artefatos de quatro donos — Histórias (PO), planos (Arquiteto), evidências (QA) e os documentos do SM. O **dono de cada subpasta** está declarado em [`artifact-ownership.md` §1e](../process/artifact-ownership.md); pasta com dono ambíguo é achado de auditoria.

**O que fica FORA de `sprints/<n>/`, e por quê:** registro de GAPs, mapa de código, **baseline de verificação** (nasce antes do sprint 1), Product Backlog, SDD, ADRs, protótipo funcional do ①, **protótipo do sprint** (é do UX; o quadro guarda o ponteiro), **checkpoints de spike**, **casos de consultoria externa** e **as Correções da trilha `fix`** (`fixes.md`, `fixes/`) — todos **somam, evoluem ou nascem fora** do recorte de um sprint, e fatiá-los quebraria a leitura que o time faz deles (§1c · §1e).

| Arquivo | Modelo de origem |
|---|---|
| `README.md` | este documento |
| `how-to.md` | cópia literal de `${CLAUDE_PLUGIN_ROOT}/how-to.md` |
| `note.md` | `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/note.md` *(fila de relatos do stakeholder, tratada por `/po analyze`)* |
| `sprints/<n>/planning.md` | `templates/planning.md` — **SM** *(decisões da Planning + o que não entrou, com o motivo — R25)* |
| `sprints/<n>/sprint-backlog.md` | `templates/sprint-backlog.md` — **SM** *(vivo no sprint, com o pacote de abertura e o marcador de cada Task; fecha no `/sm sprint close`, sem cópia)* |
| `sprints/<n>/stories/` | `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/user-story.md` — **PO** *(uma História por arquivo, congelada na aprovação do pacote)* |
| `sprints/<n>/plan/` | `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/implementation-plan.md` — **Arquiteto** *(um plano por Task)* |
| `sprints/<n>/evidence/` | `${CLAUDE_PLUGIN_ROOT}/roles/quality-assurance/templates/evidence.md` — **QA** *(evidência por Task do sprint)* |
| `sprints/<n>/consumption.md` | `templates/consumption.md` — **SM** *(uma linha por invocação; nasce e fecha no sprint — §1c)* |
| `sprints/<n>/kanban.md` | `templates/kanban.md` — **SM** *(Registro de transições e Série — R24; dia 0 = aprovação do pacote)* |
| `sprints/<n>/review.md` · `retrospective.md` | `templates/sprint-review.md` · `templates/retrospective.md` — **SM** |
| `sprints/<n>/plugin-report.md` | `templates/plugin-report.md` — **SM** *(só se "investigar"; sem contexto do projeto; o stakeholder encaminha ao dono do plugin)* |
| `product-owner/product-backlog.md` | `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/product-backlog.md` *(o índice ordenado das Histórias, com ponteiro para o arquivo de cada uma — v3.21)* |
| `product-owner/stories/` | pasta vazia; cada História nasce de `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/user-story.md`, um arquivo por História (`<H-ID>-<slug>.md`) — a fonte **viva**; `sprints/<n>/stories/` é a cópia congelada do que foi aprovado |
| `quality-assurance/baseline.md` | `${CLAUDE_PLUGIN_ROOT}/roles/quality-assurance/templates/evidence.md` *(linha de base do `/qa baseline`; nasce no onboarding, antes do sprint 1)* |
| `architect/spikes/` | pasta vazia; os checkpoints de spike (modelo: `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/spike-checkpoint.md`) nascem fora do recorte do sprint (§1c) |
| `user-experience/prototype/` | pasta vazia; o **protótipo funcional em HTML** nasce de `${CLAUDE_PLUGIN_ROOT}/roles/user-experience/templates/functional-prototype.md` — entregável e pré-condição do portão ①. O **protótipo navegável de cada sprint** (R25) também vive aqui, em `prototype/sprint-<n>/`, preservado por sprint; o Sprint Backlog carrega só o ponteiro |
| `consulting/C-<nnn>-<slug>/` | **não semeada**; nasce no `/sm consulting` — `case.md` de `templates/consulting-case.md`, carta de `templates/service-letter.md`, réplica de `templates/reply.md` (contrato em `templates/consultant-response.md`), proposta de `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/adr-proposal.md` ou `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/business-proposal.md` (R32) |
| `fixes.md` · `fixes/F-<nnn>.md` · `fixes/B-<nnn>/` | **não semeados**; nascem na primeira Correção (R33) — `fixes.md` de `templates/fix-log.md` (**SM**, escritor a sessão), ficha de `${CLAUDE_PLUGIN_ROOT}/roles/product-owner/templates/fix-card.md` (**PO**), `plan.md` de `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/fix-plan.md` (**Arquiteto**), `verdict.md` da variante "trilha fix" de `${CLAUDE_PLUGIN_ROOT}/roles/quality-assurance/templates/verdict.md` (**QA**) e `consumption.md` da variante "bloco" de `templates/consumption.md` |
| `user-experience/journeys/` · `screens/` | pastas vazias; nascem dos modelos de `${CLAUDE_PLUGIN_ROOT}/roles/user-experience/templates/` |
| `<papel>/context.md` | ver "O que vai em cada context.md", abaixo |

> Os modelos sem caminho completo acima vivem em `${CLAUDE_PLUGIN_ROOT}/roles/scrum-master/templates/`.

## Modelo do `README.md`

```markdown
# Contexto do Projeto — <nome>

> **O que é este diretório:** tudo que o time precisa saber sobre este projeto específico.
> O processo de trabalho é genérico e vive em `${CLAUDE_PLUGIN_ROOT}/`.
> **Contrato:** cada papel lê este README e o `context.md` da sua pasta antes de agir.

## 1. O produto
<O que é, para quem, e as propriedades transversais que valem para toda decisão.>

**Identificador remoto:** <3–8 letras maiúsculas, único entre os projetos do stakeholder — vazio até o `/team remote`>
**Conta remota:** <pessoal | organização>
**Verificação remota:** <aaaa-mm-dd>

> As três linhas acima (R34) são **preenchidas pelo `/team remote`** e lidas pela guarda G3 e pelo C2 **com esta grafia**. Com o Identificador preenchido, todo formulário ao stakeholder leva o prefixo `[<ID> · <onde> · <ponto>]` e a pendência em §7 antes. A conta é decisão do stakeholder por projeto (LGPD: projeto com dado de cliente só na conta que o contrato permite). `Verificação remota` = data da verificação de ponta a ponta do `/team remote`; vazia, o projeto está configurado, não verificado. Sem Identificador, o projeto não é remoto e nada de R34 se aplica.

## 2. Situação atual
| | |
|---|---|
| **Estado** | <em construção / em manutenção / retomado após interrupção> |
| **Sprint corrente** | **<n>** — <objetivo em uma frase> · quadro vivo: `.team-project/sprints/<n>/sprint-backlog.md` |
| **Sprint 0 (fundação)** | <exigido — em andamento desde <data> · concluído em <data> — áreas documentadas: <…> · dispensado em <data> por <quem> — <motivo>> |
| **Critérios de sucesso** | <n de m confirmados> |
| **Pendências abertas** | <contagem por criticidade> |
| **Leitura de uma frase** | <onde estão os buracos> |

## 2a. Cadência — respondida pelo stakeholder no onboarding (R14)
| | |
|---|---|
| **Duração do sprint** | <n dias / semanas — fixa; não muda dentro do sprint> |
| **Unidade de estimativa** | <sessões de trabalho / pontos / dias — usada pelo time na Planning> |
| **Capacidade do sprint** | <n na unidade acima — média entregue nos 3 sprints anteriores, não o desejo> |
| **Valor da unidade** | <1 un = <n> h — declarada no onboarding; recalibrada pelo SM com o /team-usage (`medida`). O `quality.ps1 -Adequacy` converte a estimativa da adequação em tempo por esta linha> |
| **Capacidade de dev** | <quantos desenvolvedores; com um só, o Sprint Backlog é fila (R1)> |
| **Limite de arquivos por Correção (N)** | 5 |
| **Teto de Correções por bloco** | 5 |

> As duas últimas linhas (R33 · trilha `fix`) são lidas pelo C4 (`scripts/checks/fix.ps1`) **com esta grafia**; padrão 5 e 5, calibrados pela taxa de promoção e pelo tamanho médio do bloco. O teto de **arquivos do bloco** é 2N. Sem a linha, o C4 usa o padrão.

> **A linha "Sprint 0 (fundação)" (v3.61.0 · R35) é gravada só pelo `foundation.ps1`** (`init` → exigido; `close` → concluído; `dispense` → dispensado) e decidida no onboarding. Enquanto não diz **concluído** ou **dispensado**, a G25 devolve o `/sm sprint prepare` e o `plan`: o backlog funcional abre sobre documentação conforme e ambiente de testes provado. Projeto anterior à v3.61.0 não tem a linha, e nada se impõe.

> **A linha "Sprint corrente" é obrigatória e é o único caminho para o quadro vivo.** Com o Sprint Backlog dentro de `sprints/<n>/`, o caminho deixa de ser fixo; todo agente já lê este README, então o custo é ~zero — mas sem esta linha ninguém acha o backlog. Atualizada pelo SM no `/sm sprint plan` (R25).

## 3. Stack
<Tecnologias e a árvore de diretórios do código.>

## 4. Fontes da verdade
| Documento | O que contém | Dono |
|---|---|---|
<Um por documento do projeto, com o papel responsável.>

**Diretório de produto:** <caminho; padrão `docs/`> — SDD, ADR e documentos de implementação. Vai ao git, e **não referencia `.team-project/`** (R31). É o diretório que o SM verifica.

**Regra de confiança:** <qual fonte vence quando duas divergem.>

**Regra de nascimento.** `01-scope-and-criteria`, `02-status`, `03-code-map` e `pending` não são semeados pelo `/team init` ([`deliverables/team-project/README.md`](../../../deliverables/team-project/README.md)) — nascem quando o projeto os exige (retomada, primeiro fechamento de Task, primeira auditoria). Documento que nasce entra nesta tabela na mesma sessão (R12), com o dono — nunca fica implícito.

## 5. Ambiente de verificação
<Shell, comandos de build/teste/lint/execução.>

### Limitações conhecidas — declarar sempre que impedirem a verificação
| Limitação | Efeito |
|---|---|

## 6. O que cada papel lê aqui
| Papel | Contexto | Artefatos vivos |
|---|---|---|

## 7. Decisões pendentes do stakeholder
1. <decisão> — destrava <o quê>.

> Pendência levada ao stakeholder em projeto remoto (R34): item numerado, gravado antes do formulário — formato e regras no modelo, abaixo do bloco.

## 7a. Registro de consultores (R32 · `/sm consulting`)
| Domínio | Titular | Alternativo | Observação |
|---|---|---|---|
| database | <a definir> | <a definir> | assistente de fornecedor só após escolhida a plataforma |
| security | <a definir> | <a definir> | |
| design | <a definir> | <a definir> | |
| architecture | <a definir> | <a definir> | preferir família diferente da do Arquiteto |
| infrastructure | <a definir> | <a definir> | assistente de nuvem só para decisões dentro da nuvem escolhida |
| business:<área> | <a definir> | <a definir> | **uma linha por área de negócio** em que o projeto atua — lista livre, definida pelo projeto |

Titular e alternativo podem ser **humano** (especialista) ou **IA**, em qualquer domínio: o protocolo é o mesmo — a mesma carta sanitizada, a mesma resposta no mesmo contrato. Trocar de consultor é editar esta tabela.

**Critérios de escolha:** família diferente da do time quando possível · assistente de fornecedor nunca para escolher entre fornecedores · **guarda do dado que sai (obrigatório):** IA → ferramenta com contrato corporativo, sem uso dos dados para treino; humano → termo de confidencialidade · titular e alternativo por domínio — e, no `business`, por área.

<!-- Lista de exemplo — OPCIONAL, só ilustrativa. Não é recomendação vinculante e nenhum papel a lê.
     Nomes de produto mudam rápido: revisada no /review quando ficar velha, nunca fonte de verdade.
     A guarda do dado vale também aqui: IA só com contrato corporativo sem treino; humano só com termo de confidencialidade.

| Domínio | Titular (exemplo) | Alternativo (exemplo) | Depois de escolhida a plataforma (exemplo) | Por quê |
|---|---|---|---|---|
| database | GPT-5.5 | Gemini 3.1 Pro | assistente da plataforma escolhida — dbForge AI Assistant, Chat2DB, o otimizador nativo do banco (ex.: Snowflake) | IA generalista para escolher banco e modelar; ferramenta de SQL só para ajustar consulta e índice depois da escolha |
| security | Claude Fable | Gemini 3.1 Pro | — | |
| design | Claude Design | Figma | — | |
| architecture | GPT-5.5 | Gemini 3.1 Pro | — | família diferente da do Arquiteto (o time roda em Claude): a segunda opinião não repete o mesmo viés |
| infrastructure | Gemini 3.1 Pro | GPT-5.5 | Amazon Q Developer (AWS) · Azure Copilot (Azure) · Gemini Cloud Assist (GCP) | IA generalista para escolher nuvem e topologia; assistente da nuvem só para decisões dentro da nuvem escolhida |
| business:<área> | especialista humano da área | IA generalista com pesquisa na web | — | processo e regulação mudam por país e setor: o humano traz a prática; a IA, a varredura de alternativas |
-->

## 8. Como usar o time neste projeto

| Comando | Modos |
|---|---|
| `/sm` | `onboarding` · `sprint0 plan` · `sprint0 run` · `sprint0 review` · `sprint0 area <área>` · `brainstorm <ideia>` · `sdd [<tema>]` · `sprint prepare` · `sprint plan` · `sprint run [<T-ID>]` · `sprint review` *(alias: `review`)* · `sprint close` · `board` · `agreement <questão>` · `consulting <domínio> <tema>` · `close <T-ID>` |
| `/po` | `status` · `impact <mudança>` · `analyze [<pedido>]` · `requirement <ID>` · `story <H-ID>` · `prioritize` · `accept <H-ID>` |
| `/arc` | `plan <T-ID>` · `adr <tema>` · `question <dúvida>` |
| `/ux` | `prototype` · `prototype sprint <n>` · `prototype screen <tela>` · `journey <fluxo>` · `screen <nome>` · `review-ui <tela>` |
| `/dev` | `<T-ID>` · `resume <T-ID>` · `gap <resposta>` |
| `/qa` | `<T-ID>` · `baseline` · `audit` · `security <T-ID>` · `bug <descrição>` *(acionado pelo PO)* · `scenarios create` · `scenarios run <SC-nnn\|grupo\|all>` |
| `/team` | `init` · `update` · `version` · `remote` |

**O canal do stakeholder é o PO** — demanda, valor, escopo, prioridade, **prazo, plano de entrega e status**. Questão técnica vai ao **Arquiteto**, de tela ao **UX**, diretamente. O **SM não é canal de demanda**: é processo, organização e eficiência, gere os rituais e facilita acordo. **Não há broadcast** — `/team` só instala, atualiza, informa a versão e prepara o projeto para responder pelo celular (`remote`); **a descoberta é o `/sm brainstorm` e o time construindo é o `/sm sprint run`**, e não fala com os seis por precaução.

**`<H-ID>` é História (valor, dona: PO); `<T-ID>` é Task (trabalho, no Sprint Backlog).** Toda Task pertence a uma História (R20). O aceite é da História, na Sprint Review — `/sm close` fecha a Task tecnicamente e não aceita nada (R21).

**`/sm sprint review` (antes `/sm review`, ainda alias) é a Sprint Review, neste projeto.** A evolução do processo do time é pelo comando **`/review`**, executado num clone do repositório-fonte do plugin — **não neste projeto**.

**Por onde começar**

| Situação | Sequência |
|---|---|
| **Projeto novo** | `/sm onboarding` → `/sm brainstorm <ideia>` → `/sm sdd` (SDD funcional + protótipo → ① → SDD técnico → ② → Histórias) → `/sm sprint0 plan` → `/sm sprint0 run` → `/sm sprint0 review` (o SDD conferido e o ambiente de testes montado) → `/sm sprint prepare` → `/sm sprint plan` → ③ (pacote aprovado) → `/sm sprint run` → `/sm sprint review` |
| **Projeto retomado** | `/sm onboarding` (onde está a documentação, e ela serve?) → `/sm sprint0 plan` → `/sm sprint0 run` (o SDD do sistema como ele é, conferido pelo QA contra o código; ambiente de testes provado) → `/sm sprint0 review` (um aceite) → `/po story <H-ID>` → `/sm sprint prepare` → `/sm sprint plan` |
| **Bug** | Relatado pelo stakeholder: `/po analyze <relato>` ou `.team-project/note.md` via `/po analyze` (PO classifica, aciona a QA se for defeito). Achado pelo time: direto no registro da QA (🔺 GAP do dev · achado próprio da QA · §6b para Arquiteto/UX), sem passar pelo PO. Dos dois: `/arc question <dúvida>` (diagnóstico, se a causa não é óbvia) → `/arc plan <T-ID>` → `/dev <T-ID>` → `/qa <T-ID>` → `/sm close <T-ID>` → aceite na `/sm sprint review` |
| **Melhoria** | `/po analyze` (evolução ou capacidade nova num sistema existente; ② no `prepare` se estrutural) → `/sm sprint prepare` → `/sm sprint plan` (com a Task do SDD) → `/sm sprint run`. Produto novo, sem SDD: `/sm brainstorm` → `/sm sdd` |
| **Fim de sprint** | `/sm sprint review` (PO conduz o aceite, o stakeholder decide por História) → `/sm sprint close` (retrospectiva) → `/sm sprint prepare` → `/sm sprint plan` (abre o próximo, e o ③ do próximo pacote) |

Achado do QA volta pelo **degrau certo**: correção local → `/dev resume <ID>` · atravessa papéis → o QA roteia pelo dono, ou `/sm agreement` · o desenho não sustenta o requisito → `/arc question` · a dúvida é o critério → `/po`.

Guia completo — o que você quer fazer → qual comando, os cenários de uso (novo · retomada · evolução · correção · pedido no meio do sprint · trabalho interrompido · consultoria externa), os quatro portões, as regras e a referência dos comandos: [`how-to.md`](how-to.md), neste mesmo diretório (cópia literal do guia do plugin, criada pelo `/team init` e substituída pelo `/team update`). Para levar o time a outro projeto: `/team init`.
```

> **A seção 8 é fixa** — copie-a como está, é a mesma em todo projeto. O que muda de projeto para projeto são as seções 1 a 7 (inclusive a 7a: a **estrutura** da tabela vem do plugin, as **linhas** são do projeto). O guia completo não entra aqui: este `README.md` é lido pelos agentes em **toda** invocação, e documentação de uso nele é custo permanente.

> **Pendência em §7 e campos remotos (R34) — a explicação vive aqui, não no modelo:** o texto de uso fica fora do bloco acima de propósito, porque o C2 lê o `README.md` do projeto por padrões (§7 com item numerado ou `nenhuma`; "No preference" ou "expirado" em §7 = decisão inválida) e um comentário copiado para lá os dispararia em falso.
>
> **Item de §7 de pergunta levada ao stakeholder** (só em projeto com Identificador remoto): `N. [<ID> · <onde> · <ponto>] <pergunta> — material: <ponteiro> — aaaa-mm-dd hh:mm`, gravado **antes** do formulário; o prefixo é o mesmo que abre a pergunta, e a G3 o confere. Decidida a pergunta, a linha **sai** de §7 para o registro do ponto (Sprint Backlog no ③, `review.md` no ④, ficha do protótipo no ①, `context.md` no ②); com a lista vazia, a seção diz `nenhuma`. Pergunta que nasce de item de `pending.md` com `Aguarda decisão do stakeholder: sim` aponta para o item, sem copiá-lo. Formulário pulado ou que expirou não é decisão: a linha fica.
>
> **Linhas de §1:** `Identificador remoto` (3–8 maiúsculas), `Conta remota` (`pessoal` ou `organização`) e `Verificação remota` (data) — preenchidas pelo `/team remote`; com `<…>` ou vazias, o projeto não é remoto.

## O que vai em cada `context.md`

| Papel | Conteúdo |
|---|---|
| **SM** | Fontes de estado e sua confiabilidade; artefatos que mantém; capacidade do time e unidade de estimativa; convenção de IDs; bloqueios e riscos abertos; **§"Candidatas do próximo sprint"** — a lista que o `/sm sprint prepare` grava (História · DoR-a ✅/devolvida e por quê · data · varredura técnica feita? s/n) e que o `plan` lê. O consumo dos subagentes do `prepare`/`sdd` **não** vive aqui: vai para `.team-project/consumption.md` (projeto que ainda tem a subseção antiga "Consumo pré-sprint (prepare · sdd)" a migra para lá no `/team update`). Nasce no primeiro `prepare`; não é semeada no `init`. **§"SDD em elaboração"** — a seção que o `/sm sdd` abre: tema · caso (A ideia nova / B evolução) · origem · **brief funcional (≤15 linhas — único lugar declarado onde ele vive, R15)** · uma linha por etapa (1–5) com estado e data · decisão do ② (a do ① fica na ficha do protótipo funcional). É o estado que permite retomar o `sdd` em outra sessão |
| **PO** | Cadeia funcional do produto; tipos de validação e contrato de erro; diferença entre declarado e real nos critérios; régua de priorização; nomenclatura; fora de escopo já decidido |
| **Arquiteto** | A stack como está montada de fato; as armadilhas do código (o que o compilador não cobra); princípios do produto; padrões aplicáveis e limiares; dívida arquitetural conhecida |
| **UX** | Situação da interface; inventário de rotas e componentes existentes; ambiente de protótipo; convenções visuais e de conteúdo; jornadas principais do produto; limitações para revisão |
| **Dev** | Onde está cada coisa; comandos; as armadilhas do projeto; convenções de teste; particularidades de framework |
| **QA** | Comandos de verificação e limiares; checklist de segurança do produto, com o histórico do que já falhou; documentos de qualidade que mantém; limitações do ambiente |

## Regras

- **O contexto é do projeto, o processo é do time.** Nada de regra de trabalho aqui; nada de nome de entidade do produto no `${CLAUDE_PLUGIN_ROOT}/`.
- **As armadilhas valem mais do que a descrição da stack.** "Handler novo exige registro manual, senão devolve 500" evita mais retrabalho do que três parágrafos de arquitetura.
- **Declare as limitações do ambiente.** É o que permite ao QA dizer "não exercitado" em vez de omitir.
- **Mantenha vivo.** Armadilha nova descoberta em um 🔺 GAP entra aqui no mesmo ciclo (R12).
