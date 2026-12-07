# Plano v3.70 — o portão por regras, não por casos

> Origem: o stakeholder, 06/12/2026, depois da v3.69.7: "o que me incomoda são diversos problemas que não acabam" e "isso está tornando o plugin uma colcha de retalho ou um modelo mais maduro?". A resposta foi: a camada de decisão (o `gate.ps1` e o `run.ps1 next`) virou retalho, e os instrumentos amadureceram. Decisão do stakeholder: "concordo com a abordagem, pode prosseguir". A v3.69.7 é o último retalho.

## 1. O que os números mostram

Levantamento do garden (`.team-project/sprints/*/team-decisions.jsonl` e `run-log.md`) e deste repositório, em 06/12/2026.

### 1.1 O que sobe ao stakeholder

Nos sprints 7 e 8 (desde que existe o registro de decisões), **55 subidas ao stakeholder**: 11 no S7 e 44 no S8.

| Tipo | Qtd | Era dele? |
|---|---|---|
| `environment` (queda de ambiente, alvo preso, APK) | 26 | **não**: ambiente da máquina é do time. A exceção é a ação física ou externa. |
| `plugin-update` (atualizar o plugin?) | 8 | decisão dele, mas **repetida**: é custo direto do ritmo de correções. |
| `gate` (portões ①②③, Review, dívida) | 6 | sim |
| `scope` (corte, critério, regra de produto) | 6 | sim |
| `blocked` (Task em 🔴, fila vazia) | 5 | **não** na origem: degrau 1 e 2 antes |
| `target-flapping`, `stakeholder-request`, `configuration`, `external-action` | 4 | 3 sim, 1 não |

**Resultado:** cerca de 32 das 55 (58%) eram do time. Só 15 eram decisão de produto ou de aprovação. No portão do S8 (06/12), três perguntas seguidas eram falsas: o alvo "preso" que andava, o "app velho" já regerado e o laço da régua.

### 1.2 Laços

Nos `run-log.md` de todos os sprints: **833 linhas, das quais 249 (30%) repetem 3 vezes ou mais a mesma ação para o mesmo item**. São 52 laços. Os maiores:

| Sprint | Vezes | Item | Ação repetida |
|---|---|---|---|
| 7 | 23 | git | branch do run com alteração pendente fora de `.team-project/` |
| 6 | 12 | Q-S6d | evidência incompleta → dev novo só para completar |
| 6 | 11 | Q-S6e | cenários: o plano manda (a mesma lista) |
| 5 | 9 | T-042 | GAP → Arquiteto |
| 8 | 7 | T-120 | GAP scenario/executor → QA |
| 8 | 3 | S8-F7 | reparo do alvo e aceite para um achado de régua |

### 1.3 O código

| Medida | Valor |
|---|---|
| Entregas desde a v3.60 | 59 |
| `gate.ps1` | 928 linhas, 36 saídas (`exit 0`), 26 comentários "caso do garden/piloto" |
| Pontos que gravam a rota ao stakeholder (`Set-AskRoute`) | **36** (gate 14, run 21, impasse 1), com 12 rotas diferentes |
| Linhas com contador de laço próprio (`routed`, `times -ge`, `2ª vez`…) | 73 |
| Entregas com "falta campo no garden" na memória | 32 |

### 1.4 Por que a v3.68.2 não segurou

A v3.68.2 pôs a escolha do dono na matriz (`hooks/impasses.json`), mas não pôs uma **porta única**. Os 36 pontos continuaram gravando a rota direto, e cada ramo novo (v3.69.x, os de 06/12) fez o mesmo. A regra era convenção, não trava. Os contadores de laço também são 73 contas locais, cada uma com seu limite. O achado que cai fora de todas (o S8-F7) não tem nenhuma.

## 2. Os furos (o que gera os problemas)

- **F1 · O padrão é subir.** O estado que o plugin não reconhece vira formulário ao stakeholder. Deveria virar Arquiteto.
- **F2 · O estado é adivinhado.** O dono da trava pela linha de comando, a prova velha pela data de arquivo, o achado da régua por palavras no texto, o aceite que parou pela ausência de `result.json`. Agente que improvisa (o accept no próprio shell) cria um estado que nenhuma adivinhação cobre.
- **F3 · Laço sem regra geral.** Cada rota conta as próprias voltas. A rota que não conta gira para sempre.
- **F4 · Correção por caso.** Cada incidente vira um ramo com data. Os casos novos nascem do encontro entre ramos.
- **F5 · Sem prova de campo.** As correções se empilham sem o sprint real que mostraria as interações.

## 3. A decisão

Trocar casos por **quatro regras gerais** e **estado gravado**, e medir a maturidade.

| Regra | O que diz | Furo |
|---|---|---|
| **R-A · Porta única** | Só a função `Request-Stakeholder` (lib) grava `.ask-route`, e só para os tipos da lista de permissão (`impasses.json → stakeholderTypes`). Qualquer outro tipo vira degrau 1 (Arquiteto) e degrau 2 (PO). O stakeholder recebe só a pergunta que o PO gravar em **Stakeholder:**. | F1 |
| **R-B · Laço** | Toda `PRÓXIMA AÇÃO` do `next` tem chave (item + tipo de ação) e o retrato do estado relevante. A mesma chave com o mesmo retrato, 2 vezes, vai ao degrau seguinte (Arquiteto; depois PO; depois R-A). Uma regra só para todas as rotas. | F3 |
| **R-C · Estado gravado** | A rodada de comando (accept, verify, quality) grava o próprio registro: quem a lançou, PID, hora de criação, estado (rodando, terminou, encerrada) e pulso. O achado do portão traz a coluna **Fecha com** (o comando ou a prova que o fecha), escrita pelo QA. O portão lê o registro e a coluna, em vez de deduzir. | F2 |
| **R-D · Desconhecido é do time** | O ramo final do `next`, para o estado que nenhuma regra cobre, é o Arquiteto com o retrato. Nunca o formulário. | F1 |

**Lista de permissão inicial (`stakeholderTypes`):** `scope`, `gate` (portões ①②③, Review, dívida), `accepted-risk`, `external-action` (algo fora da máquina: aparelho físico, conta, pagamento), `configuration` do stakeholder (`guards.json`, quando o Arquiteto aponta), `plugin-update` (ver D1).

## 4. As mudanças, por entrega

### v3.70.0 — porta única e desconhecido é do time (R-A, R-D)
- `lib.ps1`: `Request-Stakeholder -Type -Part -Text -Plain`. Recusa o tipo fora da lista, devolve a linha do degrau 1 e registra a recusa em `team-decisions.jsonl` (`event: rerouted`).
- Os 36 `Set-AskRoute` passam por ela. O que não é da lista vira Arquiteto: alvo preso, app recusado, queda de ambiente repetida, bloqueio sem degraus.
- `release.ps1` (C3), regra nova **R-porta**: `Set-AskRoute` e gravação de `.ask-route` fora da `lib.ps1` reprovam a entrega. A trava que faltou na v3.68.2.
- `next`: ramo final R-D.
- **Testes:** cada fixture do portão e do `next` que hoje termina em "formulário ao stakeholder" é reclassificada: da lista, segue; fora dela, espera o Arquiteto. Teste de invariante: nenhuma saída das fixtures tem formulário com tipo fora da lista.

### v3.70.1 — o laço geral (R-B)
- `.team-project/next-history.jsonl`: `{ at, key, state, action }`. O retrato do estado é o hash dos arquivos que a ação deveria mudar: `result.json`, linha do quadro, `gate/<ID>.md`, `validation.md` do item.
- O `next` consulta antes de imprimir. A mesma chave e o mesmo retrato pela 2ª vez sobem ao degrau seguinte, com o histórico no prompt.
- **Testes:** os 52 laços do §1.2 viram fixtures de réplica, com a sequência de estados do garden. Nenhum passa de 2 repetições.
- Os contadores locais (§1.3, 73 linhas) **ficam** nesta entrega. Saem na v3.70.3, depois de a R-B provar que cobre.

### v3.70.2 — estado gravado (R-C)
- Registro da rodada: `.team-project/runs/<id>.json`, gravado pelo `Invoke-ProjectCommand`, pelo accept e pelo quality. A trava do alvo aponta o `id` da rodada. O dono é reconhecido pelo registro, não pela linha de comando (substitui a heurística da v3.69.7). O `-Kill` marca `encerrada`. O portão sabe que "a medição depois do Arquiteto foi interrompida" sem deduzir.
- Coluna **Fecha com** na tabela de achados (`validation.md`): o QA escreve o comando ou a prova (`quality.ps1 -Id S8`, `accept.ps1 -Task S8 -Resume`, `code` → Q-S, `scenario` → QA). O portão roteia pela coluna. A expressão regular da régua (v3.69.7) sai.
- O formato antigo (sem a coluna) segue com a rota pela causa, como hoje.

### v3.70.3 — tirar os retalhos
- Remover do `gate.ps1` e do `run.ps1` os ramos e contadores que as R-A a R-D cobrem, um por vez, com o teste do ramo mantido verde.
- **Meta:** `Set-AskRoute` de 36 pontos para 1. Contadores locais de 73 linhas para os que a R-B não cobre (listados). `gate.ps1` menor que hoje.

## 5. Medida de maturidade

Registrada no `CHANGELOG.md` de cada entrega e conferida no fim de cada sprint do garden:

| Medida | Hoje | Meta depois da v3.70 |
|---|---|---|
| Subidas ao stakeholder fora da lista | ~32 de 55 (58%) | 0 (a C3 e a função barram) |
| Linhas de run-log em laço (≥3×) | 249 de 833 (30%) | < 5% |
| Incidente do garden que pediu **ramo novo** | quase todos | registrado por entrega: "regra nova? sim/não". Deve cair a cada sprint. |
| `Set-AskRoute` fora da lib | 36 | 0 |

Linha nova no modelo de entrega do `CHANGELOG.md`: **Regra nova:** não (coberto por R-x) | sim (por quê nenhuma regra cobria).

## 6. Congelamento e campo

- Até a v3.70.3 no garden, **nenhum recurso novo** (régua, stacks, papéis). Correção urgente do garden entra só se nenhuma regra R-A a R-D a cobre, com "Regra nova: sim" justificado.
- Campo: o sprint 9 do garden roda com a v3.70.x, e as 32 entregas com "falta campo" são conferidas nele. A conferência é pelo run-log e pelo `team-decisions.jsonl`, sem caso a caso.

## 7. Decisões do stakeholder (formulário, 06/12/2026)

- **D1 · Atualização do plugin: perguntar sempre.** O `plugin-update` fica na lista de permissão como hoje, sem política automática. A pergunta continua uma por versão, e a medida do §5 a conta à parte (não é subida indevida).
- **D2 · Congelamento: pausar novidades.** Vale o §6 até a v3.70.3 rodar no garden; corretivo urgente entra com "Regra nova: sim" justificado.
- **D3 · Ação física ou externa: continua com o stakeholder.** `external-action` fica na lista. Fora dela: só produto, escopo, aprovações, risco aceito, configuração dele e atualização do plugin.

## 8. Riscos

- **Mais trabalho do Arquiteto:** o que ia ao stakeholder vai a ele. A R-B limita a duas voltas, e o custo aparece no consumo do sprint.
- **Remover ramos regride casos antigos:** os 1.400 casos ficam verdes a cada remoção (v3.70.3). As fixtures de réplica do §1.2 cobrem os laços reais.
- **O retrato do estado (R-B) escolhe mal os arquivos:** a mesma ação com estado que mudou de verdade vira "laço" falso, ou o contrário. Mitigação: o retrato por tipo de ação fica em `impasses.json`, testado com as fixtures de réplica.
- **O QA não preenche "Fecha com":** o formato antigo cai na rota pela causa, e a R-B pega o laço. A G3 pode exigir a coluna nas rodadas novas.

## 9. Revisão final (06/12/2026): o limite deste plano

A análise [`regras-por-papel-vs-sem-plugin.md`](regras-por-papel-vs-sem-plugin.md) (06/11) classificou 76 regras do plugin. **58% são "problema do plugin"**: só existem por causa da estrutura dele. São três escolhas:

1. separar quem planeja de quem constrói;
2. o run autônomo com vários agentes assíncronos;
3. a cerimônia Scrum simulada.

Os três problemas do portão de 06/12 são dessa classe:
- **o alvo "preso":** o accept foi lançado por um agente e vigiado por outro processo, que não sabia quem o lançou;
- **o "app velho":** a passagem portão → Arquiteto → operator → accept, cada um sem ver o que o outro fez;
- **o laço da régua:** a causa escrita pelo QA e lida por um roteador que adivinha pelo texto.

Uma sessão única que roda o comando e lê a saída não encontra nenhum dos três.

**O que isso muda:**
- As regras R-A a R-D deixam a orquestração **coerente**, mas não tiram a costura que gera os problemas. Sem o passo abaixo, a v3.70 reduz o retalho, mas não o elimina.
- **Filtro obrigatório na v3.70.3** (critério §9.4 daquele documento). Antes de manter um ramo ou criar uma regra, perguntar se o problema nasce de uma fronteira criada pelo plugin. Se nasce, a correção é tirar a fronteira. Exemplos:
  - a sessão que dispara o comando o acompanha até o fim, em vez de entregá-lo a outro agente e deduzir depois;
  - o mesmo agente mede e lê a medição.
- **A decisão de quanto da estrutura fica vem do benchmark, não do garden.** O braço **NT** (um modelo, uma sessão, só as travas da classe T: `verify`, `accept`, `target`, saída real no `close`, G5, G6), comparado ao N-forte e ao plugin no mesmo oráculo, mede o que a estrutura paga. Se o NT empatar em qualidade a um custo menor, a v3.70.3 remove fronteiras em vez de só ramos.
- **Referência de custo:**

  | Onde | Resultado | Custo |
  |---|---|---|
  | Garden S8, plugin (medido pelo `run.ps1 next`) | 22 Tasks fechadas | 318 mi tokens, 4.073 min em 319 rodadas; ≈ 14,5 mi tokens e 185 min por Task |
  | Benchmark, N-forte (sem plugin) | SunScape 15/15 | US$ 8,90, 72 min |

  Projetos de tamanhos diferentes: não é comparação direta. Mas a ordem de grandeza pede a medição antes de mais estrutura.

## 10. Fora deste plano

A portabilidade (Codex, Antigravity), a régua de qualidade nova e os papéis novos ficam para depois do congelamento.

## 10. O que a v3.70.3 tirou e o que ficou (07/12/2026)

**Saiu:**
- o contador do "pedido 7" da v3.63.1 (o mesmo `result.json` pedindo reparo de novo). Era laço puro, e a R-B o leva ao Arquiteto na 3ª vez;
- a expressão da régua da v3.69.7 sobre o texto do achado. A coluna **Fecha com** decide, e sem ela o achado vai ao reparo, que a R-B corta se não andar;
- a heurística do dono da trava da v3.69.7 (`progress.json`, filhos do processo). O registro da rodada decide;
- a linha "→ stakeholder" do run-log quando a rota fica retida. A porta única reescreve a linha que a chamada gravou.

**Ficou, e por quê.** O levantamento contou 73 linhas de contador e 36 pontos de rota. Lidos um a um, quase todos contam outra coisa que a R-B não cobre: "rodou e falhou de novo" (o ambiente pela 2ª vez depois do reparo, o app recusado num aceite novo, o achado que volta depois da resolução), em que o estado **mudou** entre as vezes. Muitos também carregam o conhecimento do caso no prompt, como o diagnóstico do APK ao Arquiteto ou os contornos do cenário. Tirá-los perderia comportamento, não só código. Os 36 pontos de rota continuam, mas todos passam pela porta única: a regra mora no `Set-AskRoute`, e a C3 (regra **porta**) impede gravar a rota fora dele.

**O que decide os próximos cortes:**
- o campo (a v3.70.x no garden: subidas fora da lista e laços no run-log, metas do §5);
- o braço NT do benchmark (§9): se ele empatar em qualidade com menos estrutura, a remoção é de fronteiras, não de ramos.

O congelamento (§6, D2) vale até a v3.70.3 rodar no garden.
