# Template — Plano de Implementação

Salvo em `.team-project/sprints/<n>/plan/<T-ID>-<slug>.md` (sem sprint corrente, plano de calibração: `.team-project/architect/calibration/`), na subpasta do Arquiteto ([`artifact-ownership.md` §1e](../../scrum-master/process/artifact-ownership.md)). **É o conteúdo técnico da Task** e o contrato entre o Arquiteto e o dev: **o que não estiver aqui vira 🔺 GAP, nunca improviso.** O sprint corrente está em `.team-project/README.md` §2; a coluna Plano do `sprint-backlog.md` aponta para o plano.

> **Enxuto pelo conteúdo (regra 22)**, escrito para quem constrói; não se corta por tamanho. SDD e `standards/` são **citados** (seção e linha), nunca copiados. **O dev lê o cabeçalho, a §6 e o seu bloco.** A fronteira funcional × técnica passa aqui (R20): o "o quê" foi decidido na História e aprovado no ③; este plano é o primeiro e único lugar de decisão técnica.

```markdown
# Plano de Implementação — <T-ID> <título da Task>

**História:** H-<nnn> <título> · **Dono:** dev · **Origem:** GAP <ID> / critério de aceite <n> da História
**Estimativa:** <n> unidade(s) · **Trilha:** plena | leve *(a do Sprint Backlog; leve → "Variante leve")*
**Planejado durante:** <T-ID> em 🟨 *(só quando outra Task estava em construção — regra 20)*
**Li além da ficha:** nenhum | `<arquivo>` — <porquê> · `<arquivo>` — <porquê> *(só Task com ficha — regra 28)*
**Decisões:** D-<k>, K-<n> *(só quando alguma decisão do sprint — `architect/decisions/S<n>.md` — ou do conhecimento do projeto — `architect/knowledge.md` — vale para a Task; regra 29. O rótulo antigo `**Decisões do sprint:**` continua aceito)*
**Decisão do stakeholder (<data> · replan | portão):** <a decisão que emenda o plano> *(só plano emendado; logo abaixo, **Origem:** e **Lição:** — regra 29; erro do próprio plano não vem aqui)*
**Cenários:** SC-<nnn>, SC-<nnn> *(regra 23)* | nenhum — <motivo>
**Aceite:** não roda — <motivo> *(só quando o accept não roda nesta Task, por decisão registrada — v3.57.0: o cartão, o start e o next não mandam rodar o `accept.ps1` e os cenários da linha **Cenários:** se provam pelos testes do plano; sem esta linha, vale a lista de **Cenários:** acima. v3.57.1, regra 34: é o **único** lugar da dispensa — plano que diz em qualquer outra frase que o aceite não roda, sem esta linha, reprova; `**Aceite:** roda — <quem roda>` quando a frase fala de outra coisa. v3.62.3: `não roda` é só para cenário provado pelos testes do plano — o que cita um script do projeto reprova. v3.65.3: `roda` é o executor do plugin — o `roda` que prova pelo script do projeto também reprova, e a linha fora das três formas (`roda`, `não roda`, `comando`) reprova)*
**Aceite:** comando — `<comando do executor do projeto com {scn} e {out}>` *(v3.62.3, no lugar do `não roda`: o projeto tem executor de cenários próprio — o `accept.ps1` continua sendo o caminho do aceite (trava do alvo, pré-voo, APK, instalação, estado de partida, progresso, `result.json`) e chama o comando um `.scn` por vez; {scn} o arquivo, {out} a pasta da prova, {only} os cenários da Task nele, {task} o ID, cada um um argumento inteiro (sem aspas em volta). O executor imprime uma linha por cenário — `<SC-ID> PASSOU|FALHOU|NÃO EXERCITADO [detalhe]` — e sai 0/1, 2 (uso) ou 4 (ambiente). Contrato: `standards/scenario-language.md` §Executor do projeto)*
**Verificação:** dispensada — <motivo> | comando — `<comando>` *(só quando o verify full padrão não serve — v3.57.3, regra 35: Task de laudo ou que só mexe em configuração de teste → dispensada, o QA revisa no portão; prova por comando fora do framework principal → o `verify.ps1` o roda como o passo "plano" no focused e no full; sem a linha, vale o verify full)*
**Risco:** regra de negócio | integração | interface simples | infraestrutura *(regra 24)*
**Layout novo:** sim | não *(só Task com interface — regras 21, 26 e 27)*
**Documentos vivos:** `<documento de desenho>` §<seção> — <o que muda> *(só com **Layout novo:** sim — regra 27)*
**Retomada de:** `sprints/<n-1>/plan/<T-ID>-<slug>.md` — parou no passo <n> de <m>, repositório <estado> *(só Task de sprint anterior — regra 12)*
**Corrige:** T-<nnn> *(só Task que corrige outra, ex.: T-072b → T-072 — v3.55.0, regra 31; pede `### Testes herdados` na §6)*
**Movimento:** `<pasta de origem>/` → `<pasta de destino>/` *(só Task que move pasta por ferramenta — script, refatoração da IDE; uma linha por movimento, antes da lista — regra 15)*
**Arquivos tocados:** `<caminho relativo à raiz do repositório>`
`<um por linha, entre crases — produção e teste>`

**Arquivos protegidos:** nenhum | ver §12

## 1. Objetivo e fora de escopo
<Um parágrafo: o que passa a funcionar depois desta Task, e a que critério de aceite da História ela serve.>

**Fora do escopo:** <o que explicitamente NÃO se faz aqui — R4>

## 2. Contexto de código a ler antes de escrever
| Arquivo | Por que |
|---|---|
| <caminho:linha> | <o que observar — assinatura, padrão a espelhar, invariante> |

## 2a. Reuse and patterns *(plano pleno — regra 36; régua: `standards/implementation-principles.md` §4.6 e §4.7)*
- reuses: `<arquivo>` — <o que reaproveita, sem mudar>
- extends: `<arquivo>` — <o que acrescenta: parâmetro, variante, slot>
- new: `<arquivo>` — <por que nada existente serve; onde procurou; a peça de nome parecido do inventário, se houver, e por que ela não serve> · responsabilidade: <a única coisa que a peça faz, numa frase>
- split: `<arquivo acima do limite>` → `<arquivo novo>` — <o que sai dele> *(regra 38; o novo entra em **Arquivos tocados:**)*
- split-by: `<arquivo acima do limite>` — T-<nnn> *(a Task que o divide, no Depende de do quadro)*
- debt: `<arquivo acima do limite>` — DT-<nnn> *(o débito registrado: exceção da régua ou linha do Product Backlog)*
- headroom: `<arquivo perto do limite>` — +<n> previstas; se passar: split: → `<arquivo novo>` | debt: DT-<nnn> *(regra 38c, v3.74.0: arquivo marcado **perto** na ficha; `+0 previstas` dispensa a saída; o dev executa a saída sem 🔺 GAP se o arquivo passar)*
- pattern: <Name> — <o problema que ele resolve aqui> — <a alternativa mais simples descartada>
- none: <por que a Task não cria peça nova> *(só quando é o caso: a Task só muda código que já existe)*

### Exceções da régua *(só quando a Task leva de um arquivo a outro uma aresta ou um ciclo antigo que um DT já cobre — regra 43, v3.80.0)*
- exceção: DT-<nnn> · Q<nn> · `<aresta a → b | ciclo a ↔ b | arquivo | VERBO /caminho>` — D-<k> *(Q1, Q25, Q27, Q30 ou Q31; o DT em `## Débito técnico` do Product Backlog e a D-<k> no `decisions/S<n>.md`; o `run.ps1 start` a grava pelo `quality.ps1 -Debt` antes do dev — nunca "a sessão ou o SM roda o -Debt")*

## 3. Ambiente medido e comandos validados (antes dos passos — R26)
**Medição do `operator` (quando foi ela):** `.team-project/operator/<sprint|pre-sprint>/<job>/report.md` — trabalho `<nome>`, código de saída `<n>`, veredito `<ok | falhou>` *(`inconclusivo` não preenche; medição feita antes de mudar o arquivo da toolchain, ou sem o `report`, caduca — R28)*

| Pré-requisito | Comando de medição | Saída real (recortada) | Log bruto | Atende ao plano? |
|---|---|---|---|---|
| <o que o passo exige> | `<comando que imprime a versão>` | `<o que o comando devolveu, literal>` | `<caminho>.log` — <n> linhas | sim / **não — <o que falta>** |
| *(Task com interface)* navegador headless do teste de render | `<comando de versão>` | `<literal>` | `<caminho>.log` — <n> linhas | sim / **não — 🔺 GAP (§9)** |

| Comando citado | Onde aparece | Como confirmei que existe nesta versão | Saída |
|---|---|---|---|
| `<comando literal>` | Passo <n> / seção 7 | `<--version, --help ou equivalente>` | `<literal>` |

**Pré-requisito que nasce em outra Task** (regra 42, v3.80.0): o T-ID dela vai em **Saída real** ou **Atende ao plano?** (`ausente hoje — nasce na T-<nnn>` · `sim, depois da T-<nnn>`) — o `run.ps1 next` grava a coluna **Depende de** do quadro antes do executor (v3.81.0), sem ninguém editar o quadro. A Task que não espera escreve `não: <o contorno>` em **Atende ao plano?**. A decisão do 🔺 GAP que passa a esperar outra Task diz isso num campo fixo, logo abaixo dela: `**Depende de (decisão do GAP):** T-<nnn>[, T-<nnn>]` — é a mesma espera da §3 (v3.81.0, D-2).

**Parada incondicional.** Pré-requisito da primeira tabela **ausente** (não instalado, fora do caminho, medição falhando) ou fora da faixa ao iniciar o passo 1: o dev **para e abre 🔺 GAP** — não instala, não troca por equivalente, não segue.

## 4. Passos, em ordem de execução
*(Mais de 8 arquivos: passos dentro de `### Bloco <k> — <título>`, cada um aberto por `**Arquivos do bloco:**`, `**Depende de:**` e `**Pronto do bloco:**` — regra 2.)*

### Passo 1 — <título>
- **Arquivo:** <caminho completo>
- **Anel:** domínio | aplicação | adaptador/infraestrutura | borda
- **Ação:** CRIAR | ALTERAR | REMOVER
- **Assinatura exata:**
  ```
  <classe / método / propriedade / rota / DTO — literal>
  ```
- **Modelo a espelhar:** <arquivo concreto do projeto>
- **Standard aplicável:** `${CLAUDE_PLUGIN_ROOT}/standards/<arquivo>.md` §<n> (no de API, `API-<n>`) — <a obrigação em uma linha> *(ou "n/a" — regra 10)*
- **NÃO fazer:** <o desvio previsível que este passo tende a provocar>
- **Conferência:** <o que o QA observa para marcar "conforme" sem julgar desenho — regra 13>

### Passo 2 — …

## 5. Registros de infraestrutura (explícito — nunca "se necessário")
- **Injeção de dependência / registro de componente:** <o registro literal e onde>
- **Migration de banco:** <nome exato> — <tabelas/colunas>
- **Configuração:** <chave, onde declarar, se é obrigatória no start>
- **Contrato HTTP** *(regra 39: obrigatório quando um passo tem **Anel:** borda; `standards/implementation-api-design.md`)*: uma linha por operação que a Task cria ou muda — ou `**Contrato HTTP:** n/a — <motivo>` (borda de interface, sem rota HTTP).
  | Rota | Verbo | Sucesso | Erros (API-6) | Cache · idempotência | Regras |
  |---|---|---|---|---|---|
  | `/v1/<recursos>/{id}` | GET | 200 | 404 | `no-store` · — | API-1, API-5, API-9 |

## 6. Testes obrigatórios
| Arquivo | Nome do teste | Caso coberto | Deve falhar se… |
|---|---|---|---|

**Mutações:**
- M1 · teste `<arquivo de teste>` · `<arquivo de produção>` · regra: <o que a mutação quebra — ex.: aceitar valor igual ao limite>
- M2 · teste `<arquivo de teste>` · `<arquivo de produção>` · `<trecho que JÁ existe no código>` → `<trecho mutante>`
*(regra 18 — pela regra é o padrão: o dev escreve o trecho sobre o código real; literal só com trecho que já existe uma vez no arquivo. Depois de "teste", só o caminho do arquivo, como em **Arquivos tocados:** — nunca `<arquivo>::<NomeDoTeste>`; o nome do teste vai no texto da regra. Teste sem regra a remover: `sem prova: <arquivo> — <motivo>`)*

**Render real** *(só com **Layout novo: sim** — regra 21)*:
| Teste de render | Tela (largura × altura) | Fontes | Caixas medidas | Deve falhar se… |
|---|---|---|---|---|
| `<arquivo de teste>` | `<cada tamanho relevante da spec de tela>` | `<padrão · menor · maior>` | `<elementos: posição, tamanho, sobreposição, transbordamento>` | `<a geometria que quebra>` |

**Envelope de medidas** *(só com **Layout novo: sim** — regra 33, v3.57.0; v3.57.1: obrigatório — sem medida visual a decidir, a linha `**Envelope de medidas:** nenhum — <motivo>` no lugar da lista)*:
- E1 · <medida: espaçamento | alinhamento | quebra de linha | tamanho | rótulo acessível — o elemento> · sonda: `<comando que mede>` · (a) se medir <X> → aplique <Y> · (b) se medir <Z> → aplique <W> · fora disso → 🔺 GAP `aparência`
*(o dev mede, aplica o caso medido e registra a medida e a escolha no relatório — R9. GAP só fora do envelope ou se a decisão mexer em regra de produto)*

**Cobertura:** 80 % mínimo por módulo na unidade implantável tocada (back-end, worker ou front-end); o dev leva ao relatório o código de saída, o pior módulo × limiar e o `report` do job (R28 · `${CLAUDE_PLUGIN_ROOT}/standards/implementation-principles.md` §5.4 e §5.5).

### Premissas
*(regra 26 — uma linha por afirmação sobre código ou ambiente que algum passo assume; substitui prosa, não soma)*
- Contagem: `<regex>` em `<glob>` → <n>
- P1 · <afirmação> · medido: `<comando ou job do operator>` → <resultado literal>
- P2 · <afirmação> · não exercitada: <motivo> · verifica: <papel> em <passo>
- P3 · <o elemento de tela de fora do app — seletor de arquivos do Android, outro aplicativo — existe com este `resource-id`/`text`/`content-desc`> · medido: dump `<.team-project/operator/…/dump.xml>` → <o nó literal> *(v3.55.0: a fixture do teste dessa tela sai do dump real; elemento do próprio app não entra aqui — é citado por id)*

### Testes herdados *(só com **Corrige:** — regra 31)*
- `<teste da Task original>` · <o que muda nele: fixture, premissa ou asserção que depende do que esta Task corrige>
- nenhum — <por que nenhum teste da Task original depende do que se corrige>

**Ids de tela (v3.55.0):** elemento do próprio app que o plano cita (cenário, teste, passo) é citado **pelo id**, conforme `.team-project/architect/ids-map.md` (gerado do código por `ids.ps1 -Map`) e a gramática de `${CLAUDE_PLUGIN_ROOT}/standards/test-ids.md` §3 — nunca por texto, `content-desc` ou `aria-label`. Id novo que a Task cria entra no plano com o nome já na gramática. **App híbrido (v3.62.0):** o id é lido pelo CDP (`targets.android.locator = "cdp"`, `test-ids.md` §6) e o `result.json` do `accept` é a prova do cenário — o plano não prevê outro meio de prova nem premissa `não exercitada` por id; com o `uiautomator` o `accept` para em CONFIGURAÇÃO DO ALVO, que é do stakeholder.

## 7. Comandos de verificação
<Com `verify` no `.team-project/guards.json`: os testes do Pronto de cada bloco e "`verify.ps1 -Mode full` no fim" — os comandos vivem no `guards.json`. Sem `verify`: os do `.team-project/developer/context.md`, validados na §3. **Sempre** o gate de cobertura da unidade tocada; sem comando de cobertura, é gap de configuração na §9.>

### Comandos da Task *(v3.55.0 — regra 32)*
- `<comando de build, teste, lint ou leitura>` · <para que a construção ou a verificação o roda>
- nenhum além da lista base

*(v3.78.1)* Script do plugin (`quality.ps1`, `verify.ps1`, `accept.ps1`…) não precisa estar aqui: a G14 o libera pelo caminho `${CLAUDE_PLUGIN_ROOT}/scripts/checks/<script>.ps1`, e ele nunca vai ao formulário.

## 8. Critérios de aceite técnicos
- [ ] <checklist binário, verificável>

## 9. Onde parar e perguntar 🔺
- <ponto em que o dev deve levantar GAP em vez de decidir>
- *(fixo)* Seção de standard citada que **se contradiz, tem lacuna ou não diz como se verifica**: 🔺 GAP ao Arquiteto (R16)
- *(fixo)* **Pré-requisito ausente** — item da §3 que não existe no ambiente, além de versão incompatível: 🔺 GAP, sem instalar nem substituir (R26)
- *(fixo)* **Gate de qualidade que não roda, não resolve ou reprova**: 🔺 GAP — desligar, afrouxar limiar, tirar do build ou contornar **nunca** é decisão do dev (R4 · R7)
- *(fixo em Task com interface)* **Navegador headless ausente, ou teste de render que não abre a tela ou não mede**: 🔺 GAP (regra 21 · R23 · R26)

## 10. Segurança (obrigatório se a Task toca autenticação, autorização, escopo, dado pessoal ou conteúdo de terceiro)
- [ ] Identidade/escopo do contexto autenticado, nunca do request
- [ ] Autorização declarada com permissão <nome> (existe no catálogo? senão, cadastro nesta migration)
- [ ] Teste de isolamento entre escopos
- [ ] Auditoria, se a ação é sensível
- [ ] Segredo validado no start, sem default vazio
- [ ] Recurso de outro escopo → 404, não 403
- **Regra aplicável:** `${CLAUDE_PLUGIN_ROOT}/standards/implementation-security-lgpd-copyright.md` §<n>

## 11. Execução delegada (registro do Arquiteto — não é passo)
*(uma linha por chamada minha ao `operator` para este plano — regra 14; sem chamada: "nenhuma")*

| Operator job | Task/História |
|---|---|
| `.team-project/operator/<sprint\|pre-sprint>/<T-ID>[-<slug>]/` *(+ ` — <log>` se mais de uma chamada na pasta)* | <T-ID / H-ID> |

## 12. Arquivos protegidos — a sessão aplica antes do dev *(só quando o cabeçalho diz "ver §12")*
| Arquivo | Por que a Task precisa mudá-lo |
|---|---|
| `<caminho>` | <motivo, ligado ao passo que depende dele> |

**Diff exato de `<caminho>`:**
~~~diff
<trecho antes/depois, literal — sem "algo como">
~~~
```

## Regras do formato

> **Só o operativo.** O porquê e a versão de cada regra estão no changelog do plugin, que não é leitura do plano. **✓ = o `plan.ps1` confere**; as mensagens dele dizem o que corrigir — **não abra o script**.

1. **Sequência linear** com um único dev; sem faixas paralelas.
2. ✓ **Cabe numa unidade de trabalho.** Acima de ~10 passos ou duas áreas do sistema, quebre em `<T-ID>a`/`<T-ID>b`, na mesma História (R2 · R20). **Acima de 8 arquivos** em `**Arquivos tocados:**` (produção + teste), os passos vão em `### Bloco <k> — <título>`, até 8 arquivos cada, abertos por `**Arquivos do bloco:**` (subconjunto do cabeçalho, entre crases), `**Depende de:** bloco <j> | nenhum` e `**Pronto do bloco:** <comando focado — com `verify`, "`verify.ps1 -Mode focused -Tests <testes do bloco>`"> → exit 0 · <n> teste(s) passando`. Cada bloco deixa o repositório compilando; o dev recebe um bloco por instância.
3. **Ordem preserva o repositório íntegro** no maior número de pontos intermediários.
4. **Uma migration de banco por Task** — Tasks da mesma migration viram uma só.
5. **Nomes exatamente como na especificação** — grafia é contrato.
6. **Nada de "siga o padrão"** — aponte o arquivo concreto a espelhar.
7. **Contrato, não código.** Se o dev puder escolher entre duas formas que **mudam comportamento, contrato, camada ou o que um standard exige**, o plano está incompleto. O corpo é do dev: assinatura, Conferência, teste com "Deve falhar se…" e mutação fecham o resultado.
8. ✓ **Todo passo declara o anel.** Domínio dependendo de fora, ou regra de negócio na borda, é erro de plano (`${CLAUDE_PLUGIN_ROOT}/standards/implementation-principles.md` §2).
9. **Sem refatoração "de passagem".** Melhoria fora do objetivo vira Task própria; sem História que a cubra, o PO a escreve (§4.5 do mesmo normativo · R20).
10. ✓ **Passo com regra de engenharia cita a seção de `${CLAUDE_PLUGIN_ROOT}/standards/`, com número** (R16) — o dev lê só o citado; "seguir os standards" não é citação. Regra ausente ou contraditória no normativo: resolver por `/review` antes de liberar o plano. O `plan.ps1` (linha `passos`, v3.69.1) reprova o `### Passo` sem `**Anel:**` (domínio, aplicação, adaptador/infraestrutura, borda) ou sem `**Standard aplicável:**` com `§<n>`, `API-<n>` (v3.72) ou `n/a` — regras 8 e 10.
11. ✓ **Ambiente medido antes dos passos** (R26 · R28). A §3 traz comando, saída real, código de saída e o `report` do job (meu ou do `operator`; nunca `inconclusivo`); nenhum passo cita comando que eu não vi existir na versão medida; a parada cobre **ausência**, não só versão fora da faixa. Plano sem a §3 não entra em construção.
12. **Task retomada de outro sprint ganha plano novo**, com `Retomada de:`. O antigo é registro fechado: não se edita, não se copia, não se referencia. O novo declara o feito (pelo "Parei no passo" do relatório) e **reconfere no código** as assinaturas dos passos restantes.
13. **Todo passo é conferível pelo QA sem julgar desenho** (frente 2, [`workflow.md` §4a](../../scrum-master/process/workflow.md)): a **Conferência** diz o que se observa no código; o standard citado, contra o quê. Passo que o QA não marca sem decidir volta a mim (🔺 GAP → `/arc question`); divergência de execução volta ao dev.
14. **§11 sempre presente** (R28): uma linha por chamada minha ao `operator` para este plano, inclusive remedição; "nenhuma" quando zero; plano retomado lista só as do plano novo. Os números vêm do G16, não daqui.
15. ✓ **`**Arquivos tocados:**` é lido pela G9** (R4 · R8): lista **fechada e completa** — produção e teste, inclusive arquivo novo —, um caminho por linha, entre crases, relativo à raiz, com `/`, sem linha em branco no meio, sem diretório, curinga nem "e afins"; rótulo com outra grafia não é lido. Arquivo que um 🔺 GAP acrescentar entra aqui. **Todo arquivo de produção leva o seu teste na lista**, ou a linha `sem teste: <arquivo> — <motivo>` na §6. Pasta movida por ferramenta vai em `**Movimento:**` (as duas pastas viram área da Task: G9, commit e R4), não arquivo por arquivo. O commit da Task leva a área dela e o que ela mudou (`run.ps1`); o que estava pendente antes é de outro dono — **nenhuma decisão manda descartar, desfazer ou guardar à parte o trabalho alheio** (`git checkout --`, `git restore`, `git stash`): a sobra vai ao SM pelo `run.ps1 next`, e o `plan.ps1` reprova a decisão com comando que a G14 nega.
16. ✓ **Só arquivo do executor na lista.** Documento de `.team-project/` de outro papel (G8) sai — vai como pedido ao dono. Arquivo de gate (`guards.json` → `protectedPaths`; a G5 o nega a todo subagente) vai em `**Arquivos protegidos:** ver §12`, com o diff exato, **separado por linha em branco** de `**Arquivos tocados:**`; a sessão aplica antes do dev ([`sprint-run.md`](../../scrum-master/process/sprint-run.md) passo 3). Sem protegido: `**Arquivos protegidos:** nenhum`. Descoberto no meio da Task: 🔺 GAP e §12 nova.
17. ✓ **Trecho literal até 15 linhas por bloco de código**, só onde a forma é a decisão (expressão regular, consulta, configuração, mensagem de erro). Acima disso, `**Validado em:** <scratchpad: caminho> | <job do operator>` no passo, ou encurte para contrato. Teste não vai escrito: vai a linha da §6.
18. ✓ **Prova de falha** (pelo risco, regra 24). Cada teste com "Deve falhar se…" ganha uma linha em `**Mutações:**`. **Pela regra (o padrão):** `- M<k> · teste `<arquivo de teste>` · `<arquivo de produção>` · regra: <o que a mutação quebra>` — eu digo **o que** quebrar; o dev, com o código real escrito, põe o trecho e o mutante no bloco `**Mutações:**` do relatório de entrega, o `verify` roda a linha dele e o QA confere que ela ataca a regra declarada. **Literal** (`· `<trecho>` → `<mutante>``) só quando o trecho **já existe uma vez** no arquivo hoje (o `plan.ps1` reprova o trecho que ainda não existe — eu estaria adivinhando o código do dev); ele não é vazio, não tem crase e o mutante **compila** (confiro pelo `operator` ou por `verify.ps1 -Mode mutation -Plan <plano> -Precheck`). Os dois arquivos estão em `**Arquivos tocados:**`. Teste sem regra a remover: `sem prova: <arquivo de teste> — <motivo>`.
19. **Conferência antes do dev:** `scripts/checks/plan.ps1 -Plan <caminho>`; reprovado, corrijo na mesma instância.
20. **Plano escrito com outra Task em construção** (R1): `**Planejado durante:** <T-ID> em 🟨`, só para Task que não depende dela.
21. ✓ **Layout novo se prova em render real.** Task com interface declara `**Layout novo:** sim | não`. Com **sim** (muda posição, tamanho ou fluxo visível), a §6 tem ao menos um **teste de render**: navegador headless, caixas dos elementos afetados medidas (posição, tamanho, sobreposição, transbordamento) em **3 tamanhos de fonte** (padrão, menor, maior suportados) × **cada tela relevante** da spec (sem lista: a menor e a maior); a tabela **Render real** declara a matriz e o "Deve falhar se…" descreve a geometria. Prova só por estrutura (CSSOM, seletor, snapshot) não basta (`implementation-principles.md` §5.1). Ao menos uma `M<k>` tem o teste de render e reverte a declaração de estilo ou marcação da Task — **tem de quebrar a medição**. Navegador headless é pré-requisito da §3: ausente, a linha sai "não", a §9 leva o GAP e a Task não entra em construção até a decisão do stakeholder. A Conferência do passo de teste diz que o render existe e mede a matriz.
22. ✓ **Enxuto pelo conteúdo, não pelo tamanho.** Sai já na escrita: trecho do SDD e do `standards/` copiado (cite), por que o padrão existe, contexto que o dev não usa. Fica: cada arquivo, cada passo com a Conferência, cada teste com o que afirma, os comandos e o "pronto" de cada bloco. **Não corto o plano para caber num tamanho:** cortar depois relê a conversa inteira por edição e não traz informação nova. Correção que o `plan.ps1` pedir sai numa reescrita só. **Acima de 30 KB o `plan.ps1` reprova** (linha `tamanho`; os blocos `**Decisão do GAP …:**` e `**Decisão do stakeholder …:**` não contam):
    - **(a) antes da construção — Task grande:** não corto, não encurto e não corrijo as outras linhas; volto dizendo `tamanho`, e o `run.ps1 next` divide a Task pelos blocos deste plano (cada ficha nova leva `**Base:** `<plano>` — <blocos/passos>`; cada Task nova ganha plano próprio, que reaproveita esse trecho). A contenção de antes continua na quebra (`breakdown.md`, `**Arquivos previstos:**`).
    - **(b) construção começada** (plano emendado por decisão do stakeholder, Q-S ou 🔺 GAP): a Task não se divide (o código dela está no meio). Substituo no plano o texto que a decisão derrubou (passo, premissa, teste ou arquivo superado) pela decisão — sem acrescentar ao lado e sem cortar o que segue valendo — e rodo o `plan.ps1` até passar; o `run.ps1 start` recusa o plano acima do teto. Reprovação repetida sai para o degrau 1 (R25). A `- Contagem:` escrita antes da construção vale também pelo último commit.
23. ✓ **Cenários ao lado do plano.** O QA escreve os `.scn` (`.team-project/quality-assurance/scenarios/`, linguagem do `accept.ps1`) antes do dev; `**Cenários:**` cita os da Task, que têm de existir nos `.scn`, ou `nenhum — <motivo>`. Cenário provado por teste vai com o sufixo, como no quadro (`SC-224 (teste)`); sem o sufixo, vale quando o `.scn` o declara num comentário `# SC-224 (teste) …`. O dev os roda no alvo (`accept.ps1 -Task <ID> -Only <cenários>`).
24. ✓ **Teste pelo risco** — `**Risco:**` escolhe o nível:

| Risco | Testes da §6 | Mutação (regra 18) | Render real (regra 21) |
|---|---|---|---|
| **regra de negócio** (domínio, cálculo, regra do SDD) | completos, com borda | obrigatória | se layout novo |
| **integração** (banco, API externa, arquivo, relógio) | contrato + falha da dependência | obrigatória | — |
| **interface simples** (tela que só mostra e navega) | teste de UI do contrato (identificadores e estados) + os cenários da Task | `sem prova:` | só com **Layout novo: sim** |
| **infraestrutura** (scaffold, configuração, build) | o que prova que sobe e compila | `sem prova:` | — |

  O freio é o portão do QA: cobertura medida com limiar de 80 % por unidade implantável (`implementation-principles.md` §5).
25. **Quem planeja.** Task com **ficha** no `.team-project/architect/breakdown/S<n>.md` (ou num `S<n>-*.md`) é planejada pela ficha (regra 28): as fichas que leem o mesmo código e as mesmas fontes vão **num grupo** de um Arquiteto só (v3.76.0) — o `run.ps1 next` agrupa, até o contexto estimado (`run.planGroup.context`, 150 mil) e o máximo de Tasks (`run.planGroup.max`, 20; `1` volta a uma por Task), a dependência antes; ficha sem par é planejada sozinha. Task sem ficha ganha antes a ficha, escrita por uma instância curta (v3.67.11); só se ela voltar sem a ficha as Tasks são planejadas em grupos pequenos, pelo mesmo teto de contexto, numa instância que lê o SDD, os standards e o código uma vez. Cada plano num arquivo próprio, com a sua lista fechada.
26. ✓ **O plano prova o que afirma**, na `### Premissas` da §6:
    - **Contagem:** toda contagem ou inventário é `- Contagem: `<regex>` em `<glob>` → <n>` (glob relativo à raiz, `;` separa vários, regex sensível a maiúsculas; o script reconta nos arquivos versionados). Número de ocorrências fora dessa forma não se escreve.
    - **Premissa:** `- P<k> · <afirmação> · medido: <comando ou job> → <resultado>` ou `- P<k> · <afirmação> · não exercitada: <motivo> · verifica: <papel> em <passo>`; "não validado" solto reprova.
    - **Quem mede:** leitura (contagem, busca, seletor contra o lint), eu, com comando curto e a saída colada; o que depende de executar (app, teste, build, contraste, compilar o mutante), o `operator`, job `operator/<n>/<T-ID>-plano/`, linha na §11.
    - Número de aceite da spec do UX entra como premissa **medida**. Com `**Layout novo:** sim`, ao menos uma `medido:`. A premissa substitui a prosa que afirmava o mesmo.
    - ✓ **Geometria não se lê.** Com `**Layout novo:** sim`, premissa sobre posição, tamanho, sobreposição, margem, rolagem ou o que um componente do framework faz na tela **não** se mede lendo código — nem o do framework em `node_modules`. Ou a sonda de render do `operator` mede (job `operator/<n>/<T-ID>-plano/`, minutos, linha na §11), ou a premissa sai `não exercitada … · verifica: dev em <passo do teste de render>`. O `plan.ps1` reprova a premissa de layout cujo `medido:` não executou nada.
27. ✓ **Mudança visível aponta o documento de desenho.** Com `**Layout novo:** sim`, a linha `**Documentos vivos:**` traz o documento (`docs/sdd/…`) e a seção que muda; ele **não** entra em `**Arquivos tocados:**` — o dev anota no relatório e eu consolido uma vez no sprint (A5, `docs-consolidation.md`).
28. ✓ **Plano pela ficha.** Task com ficha: abro a ficha (o recorte em `sprints/<n>/handoff/<T-ID>-ficha.md`) e o `architect/context.md`, na mesma chamada. **O recorte já traz** os trechos do código e das fontes que a ficha aponta, com o número da linha, o **resumo do plano da dependência** (cabeçalho, arquivos e passos) e o **guia de escrita** — o esqueleto deste template e a primeira frase de cada regra, com a linha dela aqui. Escrevo por eles: não abro este template inteiro nem releio arquivo já copiado; uma regra inteira, só pela linha que o guia dá. O que faltar peço **numa chamada só**, em paralelo, no trecho (`offset`/`limit`) — tudo o que leio fica na conversa e é relido a cada chamada. Ler além dela vale — cada arquivo vai em `**Li além da ficha:**`, numa linha (`nenhum` quando não li): é a medida da qualidade da ficha. Os **nomes comuns** da ficha aparecem literalmente no plano. Não abro o `plan.ps1` nem plano de outro sprint. No **grupo** (`sprints/<n>/handoff/<T-ID>-grupo.md`) vale o mesmo: a leitura comum vem uma vez, cada Task tem a sua seção, e cada plano segue no seu arquivo com o seu `**Li além da ficha:**` — a leitura é comum, as decisões não. Formato da ficha: [`breakdown.md`](breakdown.md).

29. ✓ **Decisão do sprint se cita, não se copia.** Decisão que vale para mais de uma Task — alvo, APK, teste instável, regra de processo, nome — fica **uma vez** em `.team-project/architect/decisions/S<n>.md`:

    ```markdown
    ## D-<k> — <título curto>
    **Vale para:** todas | T-<nnn>, T-<nnn> · **Do GAP:** T-<nnn> · <data>
    **Origem:** previsão | conhecimento | requisito | ambiente | processo
    **Lição:** projeto | stack:<nome> | plugin | nenhuma
    <a regra em até 5 linhas; seção do SDD ou do standard citada, não copiada>
    ```

    O plano a cita em `**Decisões:** D-<k>` e não repete o texto; o `plan.ps1` reprova a citação de D que não existe e a linha da decisão copiada no plano. O cartão do dev traz cada decisão que vale para a Task em uma linha, e o recorte da ficha traz todas para eu citar. Decisão que só vale para esta Task continua no plano (R9), em um de dois blocos, cada um seguido, logo abaixo e sem linha em branco, das mesmas duas linhas **Origem:** e **Lição:**:

    - `**Decisão do GAP <T-ID> (<data>):** <a decisão>` — resposta a 🔺 GAP;
    - `**Decisão do stakeholder (<data> · <origem>):** <a decisão>` — decisão do stakeholder ou da Q-S que emenda o plano; `<origem>` é `replan` (reabertura pelo `mark.ps1 -Reopen replan`) ou `portão` (achado da revisão final incluído na Q-S).

    Os dois blocos ficam fora do teto de 30 KB (regra 22) e o `knowledge.ps1` os colhe como lição do plano. **`**Plano corrigido durante a execução:**` não recebe decisão de ninguém:** é só para erro do próprio plano, no perfil executor, e conta em "precisão do plano".

    **A lição de cada decisão tem destino** ([`technical-decision.md`](technical-decision.md) §Origem e Lição). Toda decisão de 🔺 GAP ou do stakeholder, no plano ou como D-<k>, declara **Origem** e **Lição**; o `plan.ps1` reprova a decisão sem as duas linhas (a partir do sprint que o `architect/knowledge.md` dá em `**Classificação desde:**`) e o valor fora da lista. **Conhecimento do projeto:** o que sprints anteriores ensinaram sobre este sistema fica em `architect/knowledge.md` (`## K-<n>`, **Vale para** com glob de caminho). O recorte da ficha traz as K; a que vale para a Task vai em `**Decisões:** K-<n>` — citar K que não existe ou copiar o texto dela reprova, igual à D. O cartão do dev traz as K e as armadilhas da stack que casam com os arquivos da Task.

30. **Margem do dev (R4).** Sem 🔺 GAP, o dev corrige: (a) **defeito mecânico do próprio teste** — espera, referência de medida, leitura antes de renderizar — e (b) **CSS cujo valor uma regra do projeto já define** (standard, token, spec do UX) e (c) **o stub da dependência nova** num teste que já existe, fora da lista, e monta um arquivo do plano. Mesmo assim, dependência nova (`inject()`, argumento de construtor) em componente ou página pede a `- Contagem:` dos testes que o montam (`<nome do arquivo>` em `<glob dos specs>`) e esses testes em **Arquivos tocados:** — a margem é a rede, não o plano. Registra cada ajuste em `### Ajustes na margem` do relatório; o `close.ps1` (R7-margem) só fecha com as travas: o teste ajustado tem mutação neste plano e ela é pega na árvore final; o CSS cita a regra; o stub é teste existente que cita um arquivo de **Arquivos tocados:**. O "Deve falhar se…" é meu e não muda. Premissa errada que muda o desenho continua 🔺 GAP para mim; escopo, ao PO. Por isso **todo teste que o dev possa precisar ajustar tem mutação** — o de render, em layout novo, já tem (regra 21).

31. ✓ **Task que corrige outra lista os testes herdados.** O cabeçalho leva `**Corrige:** T-<nnn>` e a §6 traz `### Testes herdados`: cada teste da Task original cuja fixture ou premissa depende do que esta Task corrige, com o que muda nele — ou `- nenhum — <motivo>`. O `plan.ps1` reprova plano com `**Corrige:**` sem a seção; plano comum não é afetado.

32. ✓ **O plano declara os comandos da Task.** A §7 traz `### Comandos da Task`: cada comando de build, teste, lint ou leitura que a construção e a verificação vão rodar **além da lista base da G14** (`hooks/common.ps1`, `runBase`), um por linha entre crases, ou `- nenhum além da lista base`. O `plan.ps1` confere cada trecho contra a lista base + `guards.json → runCommands` + o reparo declarado (o mesmo casamento por prefixo da G14): o que falta o `run.ps1` pede ao stakeholder **uma vez**, num formulário, antes da construção, e grava em `runCommands` por script; comando de instalação, rede, push ou destrutivo **reprova o plano** (bloqueio da Task, degrau 1). Não se edita o guard padrão do plugin: `docker compose run`, `aapt` e afins são do projeto.

33. ✓ **Task de interface traz o envelope de decisão das medidas visuais.** Com `**Layout novo:** sim`, o `**Envelope de medidas**` (§6, ao lado do **Render real**) declara, por medida que a tela depende de (espaçamento, alinhamento, quebra de linha, tamanho, rótulo acessível), a sonda que mede e a árvore de decisão com limites — "se medir X, aplique Y; se medir Z, aplique W; fora disso, 🔺 GAP `aparência`". O dev decide **dentro** do envelope e registra a medida e a escolha (R9); o cartão traz o envelope e a regra de medir todos os casos antes de abrir um único GAP. Decisão de produto (empilhar botões, esconder controle, texto de tela) **não** entra no envelope: é do stakeholder. O `plan.ps1` **reprova** o plano com `**Layout novo:** sim` sem o envelope, ou com linha de envelope sem a sonda e os casos (a) e (b); a saída declarada é `**Envelope de medidas:** nenhum — <motivo>`.

34. ✓ **A dispensa do aceite num lugar só.** O cartão, o `start` e o `next` só deixam de mandar o `accept.ps1` quando leem a dispensa. Ela vai na linha `**Aceite:** não roda — <motivo>` do cabeçalho; plano que diz em qualquer outra frase que o aceite não roda ("o dev não roda `accept.ps1`", "`accept.ps1`: não rodar", "`accept.ps1` dispensado") sem essa linha **reprova**. Com `**Cenários:** nenhum` não há o que dispensar; se a frase fala de outra coisa e o aceite roda, `**Aceite:** roda — <quem roda>`. O `não roda` ou o `roda` que prova os cenários por um script do projeto (`*.mjs`, `*.js`, `*.ps1`, `*.py`… — os do plugin não contam) **reprova**: é o aceite por outro executor, e o `close.ps1` exige o resultado do `accept.ps1` (v3.65.3: a Q-S6g do garden declarou `roda — … pelo executor do projeto (`prova-cdp.mjs`)` e travou no portão). Linha `**Aceite:**` fora das três formas — `roda — <quem roda>`, `não roda — <motivo>`, ``comando — `<cmd>` `` — **reprova**: nenhum script a lê. Plano **sem** a linha, com cenários, que cita (em **Decisões:**) ou é nomeado no **Vale para** de uma decisão do sprint que prova os cenários por script do projeto ou dispensa o aceite também **reprova** (v3.65.4): a decisão só chega ao portão pela linha. O executor próprio do projeto vai em ``**Aceite:** comando — `<cmd com {scn}>` ``, e o `accept.ps1` o roda; comando sem `{scn}`, com instalação, rede, push ou destrutivo, ou com `**Cenários:** nenhum`, reprova.

35. ✓ **Como a Task se verifica, quando o verify full não serve.** A linha `**Verificação:**` do cabeçalho tem duas formas: `dispensada — <motivo>` (Task de laudo, sem código; Task que só mexe em configuração de teste) — o `close.ps1` dá o R7-verify como n-a, a evidência é o comando colado no relatório e o QA revisa a dispensa no portão; não combina com `**Mutações:**` (use `sem prova: <motivo>`) — e ``comando — `<comando>` `` (prova por runner fora do framework principal, como o `node --test`) — o `verify.ps1` roda o comando como o passo `plano`: sem `-Tests`, o focused roda só ele e o lint; o full o roda depois da cobertura, com a trava e a árvore de sempre. Fora dos dois formatos, dispensa com mutação ou comando de instalação, rede, push ou destrutivo reprovam. Sem a linha, vale o verify full padrão.

36. ✓ **O plano pleno diz o que reaproveita e qual padrão usa.** A §2a (*Reuse and patterns*) traz uma linha por peça nova de código (componente, serviço, helper, estilo): `reuses:` o arquivo que serve como está, `extends:` o que ganha parâmetro, variante ou slot, `new:` o arquivo novo **com o motivo** de nada existente servir; e uma linha `pattern: <Name> — <problem> — <simpler alternative rejected>` por padrão de projeto usado. Sem peça nova, `- none: <motivo>`. Antes de escrever o passo, procure (§2): a regra que aparece em dois lugares vai para um lugar só (§4.6 do nível 1), e padrão "para o futuro" não entra (§4.7). O `plan.ps1` **reprova** o plano pleno sem a §2a, com `new:` sem motivo, `pattern:` sem o problema e a alternativa, `reuses:`/`extends:` sem o arquivo, ou `none:` sem motivo. A variante leve fica de fora; o plano de sprint aprovado antes da v3.66.0 também. No portão, a frente 2 do QA confere o `reuses:` e o `extends:` contra o diff: código novo onde o plano dizia `reuses:` é achado. Desde a v3.69.1 (linha `responsabilidade`), todo `new:` de código de produção termina com `· responsabilidade: <frase>` — a única coisa que a peça faz, que o QA julga contra o diff — e, quando o inventário (`inventory.ps1`, `.team-project/architect/inventory.md`) tem peça de nome parecido, a linha cita essa peça e diz por que ela não serve; sem isso, reprova.

37. ✓ **Mudança estrutural da evolução só com o ② aprovado** (v3.67.0). Na Task de uma História com Origem `A-<nnn>`, migration na lista (ou caminho de `guards.json` → `structural.paths`) pede o Delta técnico `.team-project/architect/deltas/A-<nnn>.md` com a linha `aprovado` da História no **Portão ②**; o plano cita o delta em **Fontes** em vez de redesenhar o modelo. Sem ele, o `plan.ps1` reprova (linha `estrutural`) e a Task volta ao delta e ao ② antes do dev.

38. ✓ **Arquivo acima da régua tem saída; arquivo novo vai no seu módulo** (v3.69.1; `standards/quality-measure.md`). A ficha traz as **Medidas — régua de qualidade**: linhas de cada arquivo da Task contra o limite, maior complexidade, módulo e débito. Arquivo de produção da lista **acima do limite** tem na §2a uma das saídas: `split:` (o novo entra na lista), `split-by: T-<nnn>` (a Task que divide, no Depende de do quadro) ou `debt: DT-<nnn>` (exceção da linha de base com o caminho, ou linha do Product Backlog com o DT e o caminho). Todo `new:` de código vai numa pasta de módulo definitivo do 03 §Módulos. O `plan.ps1` (linha `régua`) reprova o que falta; sprint com o ③ aprovado antes da v3.69.1 fica n-a. O `verify.ps1` full mede a Task e o `close.ps1` (R7-qualidade) não fecha com violação medida no diff. **38c (v3.74.0): arquivo perto do limite** — a ficha marca **perto** o arquivo com linhas ≥ `quality.headroomPct` do limite (padrão 80 %) e mostra a folga; se o plano o toca, a §2a traz "- headroom: `<arquivo>` — +<n> previstas; se passar: split: → `<novo>`" (o novo em **Arquivos tocados:** e o passo de divisão no plano) ou "…; se passar: debt: DT-<nnn>"; `+0 previstas` dispensa a saída. **A saída prevista é passo condicional do plano, não GAP:** o dev mede depois do passo que faz o arquivo crescer e, se passou, executa a saída e registra no relatório; o 🔺 GAP fica para quando a saída não basta. Não escreva na §9 "passou de N: 🔺 GAP" para arquivo que tem a linha. **Trilha leve (v3.74.0):** a 38a e a 38c valem também; as linhas `split:`/`split-by:`/`debt:`/`headroom:` vão logo abaixo de **Arquivos protegidos:** (o leve não tem §2a); a 38b, a responsabilidade e os passos continuam só no pleno.

39. ✓ **Task que toca a borda HTTP declara o contrato** (v3.72; [`standards/implementation-api-design.md`](../../../standards/implementation-api-design.md)). Plano com um `### Passo` de **Anel:** `borda` traz o bloco **Contrato HTTP** da §5: uma linha por operação criada ou mudada, com rota, verbo, status de sucesso e de erro, cache e idempotência e as `API-<n>` que a governam. Borda que não é HTTP (tela, componente, comando de terminal) escreve `**Contrato HTTP:** n/a — <motivo>`. O `plan.ps1` (linha `http`) reprova o plano com passo na borda sem o bloco, o bloco sem nenhuma `API-<n>`, e `API-<n>` que o standard não tem.

40. ✓ **Plano gerado de outro não guarda marca** (v3.75.0). Na divisão com ficha, o `run.ps1 next` grava o plano da Task nova copiando do plano pai os passos (ou blocos) da linha `**Base:** \`<plano pai>\` — passos 1, 2, 3, 5` da ficha, renumerados, cada um com a linha "(passo N do plano pai)", e põe `<<ajustar: …>>` no cabeçalho, na §1, na §2a, nas Premissas e na §6. O Arquiteto da Task ajusta só o que é da outra Task e apaga a marca; o que segue valendo não se reescreve. O `plan.ps1` (linha `marcas`) reprova enquanto houver `<<ajustar` ou `<<preencher` no plano.
41. ✓ **Série: a mesma receita, uma vez** (v3.77.0). Ficha com `**Série:** <receita> — <arquivos ou glob> (<n>) · critério: \`<comando>\``: a mesma mudança mecânica em vários arquivos (mover sem mudar o corpo, trocar a mesma chamada, a mesma porta por entidade). O plano traz a linha `**Série:**` com a receita uma vez e o critério de pronto que um comando confere, e um passo que aplica a receita em blocos de até 6 arquivos, rodando o critério a cada bloco — não um passo por arquivo. A lista fechada (R7) continua com **todos** os arquivos da série. O `plan.ps1` (linha `série`) reprova a série sem critério, a série da ficha que não volta no plano e a lista menor que a série.
42. ✓ **O pré-requisito de outra Task está no quadro** (v3.80.0). A Task que a §3 cita como origem de um pré-requisito, ainda aberta, está no **Depende de** da Task (direto ou pela cadeia). O `plan.ps1` (linha `dependência`) reprova e diz a coluna a acertar; o `run.ps1 start` recusa o dev (`⏸ dependência`).
43. ✓ **A exceção da régua que o plano prevê se grava** (v3.80.0). Cada linha `- exceção:` tem o DT do Product Backlog, uma regra de Q1, Q25, Q27, Q30 ou Q31, a chave entre crases na forma da regra e a D-<k> que existe. O `plan.ps1` (linha `exceções`) reprova a linha errada; o `run.ps1 start` grava as certas antes do dev.

## Variante leve (R23)

Para Task com **`Trilha: leve`** no Sprint Backlog — decidida na Planning, só se tudo for verdade: estimativa ≤ 0,5; até 4 arquivos; sem migration; sem item da §10; sem interface (mudança visível de layout **nunca é leve**); sem arquivo protegido. Documentação pura entra sempre como leve. O `plan.ps1` confere o mecânico; o resto é da Planning. Disparado com `model: "sonnet"`.

```markdown
# Plano de Implementação — <T-ID> <título> · leve
**História:** H-<nnn> · **Trilha:** leve · **Estimativa:** <≤ 0,5>
**Arquivos tocados:** `<até 4>`

**Arquivos protegidos:** nenhum

- split: | split-by: | debt: | headroom: <arquivo> — … *(só com arquivo acima ou perto do limite na ficha — regra 38a e 38c, v3.74.0)*

## 1. Objetivo e fora de escopo
## 6. Testes obrigatórios (+ **Mutações:** ou `sem prova:` + `### Premissas`, regra 26)
## 7. Comandos de verificação — "verify.ps1 -Mode full no fim" (R26 por citação do `developer/context.md`; sem `operator`)
## 9. Onde parar e perguntar 🔺 (as três linhas fixas)
```

A leve reduz **escopo**, nunca evidência (R23): o `verify full`, a mutação e o veredito continuam. Critério que cai no meio da Task (arquivo a mais, migration, mudança visível) devolve a Task à trilha plena.

## Exemplo abreviado

```markdown
# Plano de Implementação — T-042 Chave de assinatura obrigatória

**História:** H-014 Exportar o resultado da análise
**Li além da ficha:** nenhum
**Cenários:** nenhum — configuração validada no start, coberta por teste unitário
**Risco:** regra de negócio
**Arquivos tocados:** `Infrastructure/Storage/StorageOptions.cs`
`Infrastructure/Storage/UrlSigner.cs`
`Api/appsettings.json`
`Tests/Unit/UrlSignerTests.cs`
`Tests/Unit/StorageOptionsTests.cs`

**Arquivos protegidos:** nenhum

## 4. Passo 1 — tornar a chave obrigatória
- **Arquivo:** `Infrastructure/Storage/StorageOptions.cs` · **Anel:** adaptador/infraestrutura · **Ação:** ALTERAR
- **Assinatura exata:** `[Required, MinLength(32)] public string SigningKey { get; set; } = string.Empty;`
- **Modelo a espelhar:** as opções de autenticação, que já validam no start
- **Standard aplicável:** `${CLAUDE_PLUGIN_ROOT}/standards/implementation-security-lgpd-copyright.md` §<n> — segredo validado no start, sem default vazio
- **NÃO fazer:** gerar chave automática em runtime — falhar no start é o comportamento desejado
- **Conferência:** `StorageOptions.cs` contém a assinatura literal; nenhuma atribuição a `SigningKey` fora da configuração

## 6. Testes
| Arquivo | Teste | Deve falhar se… |
|---|---|---|
| `UrlSignerTests.cs` | `Assinatura_ComCaminhoAlterado_DeveSerInvalida` | a mensagem assinada deixar de cobrir o caminho |
| `StorageOptionsTests.cs` | `Start_SemChaveDeAssinatura_DeveFalhar` | a chave voltar a aceitar valor vazio |

sem teste: `Api/appsettings.json` — configuração; o comportamento é o de `StorageOptionsTests.cs`

**Mutações:**
- M1 · teste `Tests/Unit/UrlSignerTests.cs` · `Infrastructure/Storage/UrlSigner.cs` · `$"{path}|{expires}"` → `$"{expires}"`
- M2 · teste `Tests/Unit/StorageOptionsTests.cs` · `Infrastructure/Storage/StorageOptions.cs` · regra: a chave volta a aceitar valor vazio no start *(o atributo nasce no passo 1 — o dev escreve o trecho)*

### Premissas
- Contagem: `SigningKey` em `Infrastructure/Storage/*.cs;Api/*.cs` → 4
- P1 · `UrlSigner` é o único leitor de `SigningKey` · medido: `Grep SigningKey Infrastructure/` → 1 arquivo (`UrlSigner.cs:18`)
- P2 · o mutante de M1 compila · medido: job `operator/<sprint>/T-042-plano/` → build da cópia mutada exit 0

## 11. Execução delegada
| Operator job | Task/História |
|---|---|
| `.team-project/operator/<sprint>/T-042-plano/` | T-042 |
```
