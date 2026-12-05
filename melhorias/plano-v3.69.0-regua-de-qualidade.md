# Plano v3.69 — a régua de qualidade: o sistema cresce dentro do padrão, em qualquer tecnologia

> Origem: conversa com o stakeholder em 05/12/2026 sobre como garantir que plano, construção e QA respeitem `standards/` e que o sistema não cresça fora do padrão (duplicação, tamanho, complexidade, dependências), em .NET, Java, Angular, React ou qualquer outra stack.
> Estado: proposto, com as decisões do stakeholder de 05/12/2026 (seção 8). Nada implementado. Dividido em quatro entregas (v3.69.0 a v3.69.3), cada uma com PR próprio.

## 1. O que existe hoje

### 1.1 O que já funciona

| Fase | O que barra | Onde |
|---|---|---|
| Antes do plano | Projeto sem a Ficha de Vinculação de Stack não recebe plano | [implementation-principles.md §6](../standards/implementation-principles.md#L366), §7 linha 16 |
| Plano | §2a *Reuse and patterns* (`reuses:` · `extends:` · `new:` com motivo · `pattern:` com problema e alternativa) | regra 36 do [implementation-plan.md](../roles/architect/templates/implementation-plan.md#L242), [plan.ps1:220](../scripts/checks/plan.ps1#L220) |
| Plano | Testes com "Deve falhar se…", mutação pelo risco, render real, 80 % de cobertura citado | regras 18, 21 e 24 |
| Construção | `verify` full verde, mutações pegas, árvore igual | [close.ps1](../scripts/checks/close.ps1) (R7-verify, R7-mutação) |
| Portão do sprint | Q1, Q6, Q7, Q8, Q9, Q11 e Q17 por comando, com exit ≠ 0 | [quality.ps1](../scripts/checks/quality.ps1) |
| QA | SOLID, nomes, responsabilidade, aderência ao plano: julgamento com `arquivo:linha` | [quality-assurance/README.md:112](../roles/quality-assurance/README.md#L112) |
| Trilha `fix` | As regras Q só nos arquivos tocados (frente 4) | [fix-run.md:97](../roles/scrum-master/process/fix-run.md#L97) |
| Dívida | O sprint 0 não refatora e registra a dívida; no portão, o PO decide `done` · `code` · `debt` | [workflow-sprint0.md:10](../roles/scrum-master/process/workflow-sprint0.md#L10), [product-owner/README.md:34](../roles/product-owner/README.md#L34) |

### 1.2 Onde a corrente quebra

1. **Regra sem ferramenta configurada não reprova nada.** O [guards.json](../deliverables/team-project/guards.json#L11) instalado vem com todas as chaves de `quality` vazias. Vazio vira "não configurado" e a regra cai no julgamento do QA ([quality.ps1:105](../scripts/checks/quality.ps1#L105)). O §2.3 do standard diz que a falta do teste de camadas é achado bloqueante, mas nenhum script aplica isso.
2. **Todo limite do §4.4 é por função.** Não há limite de linhas por arquivo, de dependências por módulo nem regra contra ciclo entre módulos. Um componente de 1.500 linhas, com 40 funções de 30 linhas e 25 imports, passa em todas as regras.
3. **Acoplamento (≤ 9) e profundidade de herança (≤ 5) não são medidos** nos perfis React, Angular e Kotlin.
4. **A duplicação é medida em percentual do repositório inteiro** (`jscpd --threshold 3`). Num projeto grande, um componente inteiro copiado fica abaixo de 3 % e passa.
5. **Camadas, métricas e duplicação só são medidas no portão do sprint.** Uma violação nascida na T-101 aparece com mais 8 Tasks construídas por cima.
6. **Não há régua.** Só a cobertura tem "o limiar só sobe". O resto é passa ou não passa contra um limite fixo. O código pode piorar um pouco a cada sprint, sem nunca cruzar o limite.
7. **Cada stack fala a língua da sua ferramenta.** O `quality.ps1` só lê o exit de cada comando. Ele não sabe *qual* arquivo violou *qual* regra; por isso não consegue medir o diff de uma Task, comparar com o sprint anterior nem alimentar o plano.
8. **O plano confere o formato, não o conteúdo.** O `plan.ps1` aceita qualquer motivo em `new:`. As regras 8 (anel por passo) e 10 (standard citado com número) não são conferidas por script.
9. **A dívida não tem forma.** O `debt` do portão cria uma linha no backlog, sem a regra violada, sem a medida e sem prazo. Nada impede que o arquivo endividado continue crescendo.

## 2. A decisão

**O plugin passa a conhecer a regra e um formato de medida comum a todas as tecnologias. Cada stack só entrega a medida nesse formato. Plano, construção, QA e `fix` usam o mesmo número, comparado com uma régua gravada no projeto.**

```
 1. REGRAS        standards/ nível 1 — iguais para toda tecnologia (§4.4 ampliado, §7 Q25–Q29)
        ▲ mede
 2. ADAPTADOR     standards/stacks/<stack>/quality.md — as ferramentas da stack
                  → todas geram o MESMO .team-project/quality/<id>/measure.json
        ▼ lê
 3. RÉGUA         .team-project/quality/baseline.json — o estado aceito de cada arquivo e módulo
                  código novo dentro do limite; código acima do limite nunca cresce
```

Três princípios:

1. **Regra sem medida bloqueia.** Ou o adaptador mede, ou a Ficha declara "não aplicável" com o substituto (o V13 de hoje). Vazio não passa.
2. **Novo cumpre o limite; antigo não piora.** O legado entra sem precisar ser corrigido antes e a dívida não cresce. Melhorar o antigo é Task própria.
3. **Mede-se cedo e no pedaço.** O plano lê a medida dos arquivos que vai tocar, o dev mede o diff e o QA mede o todo.

O plugin calcula o que puder a partir de dados brutos, para depender o mínimo de cada ferramenta. Linhas por arquivo, dependências por módulo, ciclos e violação de camada saem de duas coisas que qualquer stack consegue produzir: a lista de arquivos e a lista de arestas de import.

## 3. As regras (standards nível 1)

### 3.1 Limites novos no §4.4

| Métrica | Limite proposto | O que evita | Calculado por |
|---|---|---|---|
| Linhas de código por arquivo (sem linhas vazias) | ≤ 300 | Componente ou classe que virou um sistema | **plugin** (conta sozinho) |
| Dependências de saída por módulo (módulos distintos que ele importa) | ≤ 9 | Módulo que sabe demais (é o "acoplamento ≤ 9" de hoje, agora medível) | **plugin**, pelas arestas |
| Ciclos entre módulos | 0 | Módulos que não se separam mais | **plugin**, pelas arestas |
| Bloco duplicado **no diff da Task** | nenhum acima de 30 linhas ou 100 tokens | A cópia que o percentual global esconde | ferramenta de clones, filtrada pelo plugin |
| Percentual de duplicação do projeto | **não sobe** em relação à régua | Duplicação crescendo devagar | ferramenta de clones |

Números decididos pelo stakeholder (seção 8, decisão 1). O projeto pode **apertar** um limite no `guards.json`, nunca afrouxar (a precedência do nível 1 que já vale).

### 3.2 Linhas novas no Quadro de Verificação (§7)

| # | Regra | Como se verifica | Estágio | Consequência |
|---|---|---|---|---|
| 25 | Linhas por arquivo (§4.4) | `measure.json` × limite × régua | Task e portão | Task não fecha |
| 26 | Dependências por módulo (§4.4) | arestas do `measure.json` | Task e portão | Task não fecha |
| 27 | Ciclo entre módulos (§4.4) | arestas do `measure.json` | Task e portão | Task não fecha |
| 28 | Bloco duplicado no diff (§4.3) | clones do `measure.json` ∩ arquivos da Task | Task | Task não fecha |
| 29 | Régua: arquivo ou módulo acima do limite cresceu; duplicação do projeto subiu (§4.9) | `measure.json` × `baseline.json` | Task, portão e `fix` | Task não fecha; no portão, ❌ ou `debt` |

### 3.3 Seções novas

- **§4.8 Responsabilidade e substituição.** Escreve o que falta do SOLID com verificação:
  - **responsabilidade única:** toda peça nova tem uma frase de responsabilidade no plano (§2a, `responsabilidade:`); o QA confere a peça contra a frase;
  - **substituição (Liskov):** a implementação de uma porta ou classe base não restringe a pré-condição nem lança exceção que o contrato não declara; verificação: o teste do contrato roda contra cada implementação;
  - **segregação de interface:** porta com método que alguma implementação deixa sem efeito ou lança "não suportado" é achado; verificação: revisão do QA na frente 2 e busca por padrão (`NotImplemented`, `NotSupported`, `TODO` em implementação de porta).
- **§4.9 A régua.** Os princípios 1 e 2 da seção 2, quem atualiza a régua (só o portão aprovado e o fechamento do `fix`) e a exceção presa a um item de débito.
- **`standards/quality-measure.md` (nível 1, novo).** O formato do `measure.json` (seção 4.1), sem citar nenhuma ferramenta.

### 3.4 Módulos pelo SDD (decisões 3 e 10)

- O modelo `deliverables/sdd/03` ganha a seção **Módulos**: uma linha por módulo, com o nome, a pasta e a responsabilidade em uma frase. É a mesma fonte de verdade do desenho; o plugin não inventa módulo.
- **A pasta reflete o módulo.** Regra nova no §2 do nível 1: o código de cada módulo mora na pasta que o `03` declara. Arquivo novo fora da pasta do seu módulo reprova o plano (o `plan.ps1` confere o caminho de cada `new:` e de cada `CRIAR` contra o mapa).
- **Mapa provisório.** Num sistema existente cujas pastas não batem, o `03` traz uma tabela **Mapa provisório** (pasta ou arquivo atual → módulo). Cada linha aponta o `DT` de reorganização que a resolve. A medição usa o mapa provisório até o `DT` fechar; o `foundation.ps1 check` reprova linha do mapa sem `DT`.

## 4. As peças

### 4.1 O formato comum — `measure.json`

```json
{
  "schema": 1, "at": "<iso>", "tree": "<hash>",
  "modules": { "source": "docs/sdd/03 §Módulos", "provisional": 4,
               "map": [ { "path": "src/vendas/", "module": "vendas" } ] },
  "files": [
    { "path": "src/vendas/PedidoService.ts", "module": "vendas", "loc": 280, "layer": "aplicacao",
      "functions": [ { "name": "calcular", "line": 40, "complexity": 8, "loc": 32, "params": 3 } ] }
  ],
  "edges":  [ { "from": "src/vendas/PedidoService.ts", "to": "src/estoque/Saldo.ts" } ],
  "clones": [ { "lines": 42, "tokens": 180,
                "a": { "path": "src/a.ts", "start": 10, "end": 52 },
                "b": { "path": "src/b.ts", "start": 3, "end": 45 } } ],
  "tools":  [ { "tool": "eslint", "exit": 0, "log": "<caminho>" } ]
}
```

- `loc`, `module` e `layer` o plugin preenche sozinho: `loc` contando as linhas, `module` pelo mapa de módulos do `03` (seção 3.4, com o mapa provisório quando houver; arquivo fora do mapa vai como `module: null` e é achado) e `layer` pelos nomes reais dos anéis da Ficha (V1–V4).
- `functions`, `edges` e `clones` vêm do adaptador. A partir de `edges` + `layer`, o plugin calcula **sozinho** dependências por módulo, ciclos e a regra de camadas (Q1). O teste de arquitetura da stack continua valendo; esta é a verificação comum a todas.

### 4.2 O adaptador por stack

`guards.json → quality.measure` lista as ferramentas e o formato de saída de cada uma:

```json
"measure": [
  { "tool": "eslint",    "command": "npx eslint src -f json -o {out}" },
  { "tool": "depcruise", "command": "npx depcruise src -T json > {out}" },
  { "tool": "jscpd",     "command": "npx jscpd src --reporters json --output {dir}" }
]
```

- O plugin traz **conversores por formato de ferramenta** (`scripts/checks/quality-formats/<tool>.ps1`), não por projeto. Cada um lê a saída e preenche a parte do `measure.json` que lhe cabe. Formatos da primeira leva: `eslint` (JSON), `depcruise` (JSON), `jscpd` (JSON), `sarif` (genérico: detekt, analisadores do .NET, PMD e outros emitem SARIF), `pmd-cpd` (XML), `jdeps` (texto), `roslyn-metrics` (XML).
- **Saída de escape:** `{ "tool": "custom", "command": "..." }` é um comando do projeto que já grava o `measure.json` no formato. Qualquer tecnologia sem conversor entra por ele, sem mudar o plugin.
- **Arestas sem ferramenta:** o perfil da stack pode declarar o padrão de import (`import … from`, `using`, `import`, `require`). O plugin varre e monta as arestas. É menos preciso que a ferramenta, mas mantém a regra mensurável em qualquer linguagem.
- Os perfis em `standards/stacks/<stack>/quality.md` ganham o bloco `measure` pronto para copiar, como já fazem com as outras chaves.

### 4.3 A régua — `baseline.json`

```json
{
  "schema": 1, "at": "<iso>", "tree": "<hash>", "sprint": 7,
  "files":   { "src/vendas/PedidoService.ts": { "loc": 280, "maxComplexity": 8 } },
  "modules": { "vendas": { "fanOut": 7 } },
  "project": { "duplicationPct": 2.1, "cycles": 0 },
  "exceptions": [
    { "dt": "DT-012", "rule": "Q25", "path": "src/legado/Relatorio.ts", "value": 420, "limit": 300, "since": "S0" }
  ]
}
```

A comparação, por arquivo ou módulo:

| Situação | Resultado |
|---|---|
| Arquivo novo | precisa cumprir o limite |
| Arquivo existente dentro do limite | pode crescer até o limite |
| Arquivo existente acima do limite (legado do sprint 0 ou `DT` aberto) | **não pode crescer**; diminuir é melhora |
| Duplicação do projeto | não sobe |
| Ciclo novo | reprova sempre |

A régua só é atualizada em dois momentos: **portão do sprint aprovado** (vira a nova base) e **fechamento do `fix`** (só melhora). Nenhuma Task mexe nela. A régua mora em `.team-project/quality/`, é versionada e entra no commit do portão.

## 5. As fases

### 5.1 Sprint 0 — montar o modelo, medir o projeto e propor a adequação

O sprint 0 hoje entrega a documentação conforme e o ambiente de testes provado ([workflow-sprint0.md](../roles/scrum-master/process/workflow-sprint0.md)). Num **projeto existente** (tipo **retomada** no `foundation.ps1 assess`), ele ganha uma terceira entrega: **o retrato da qualidade e o plano de adequação estimado**. Continua sem refatorar: mede, relata, estima e deixa a decisão ao stakeholder.

#### 5.1.1 A frente `qualidade` no quadro do sprint 0

O `foundation.ps1 init` cria, num projeto existente, três itens a mais em `sprints/0/foundation.md`, na ordem:

| Item | Dono | Depende de | Sai quando |
|---|---|---|---|
| `QUA-medida`: adaptador da stack configurado e régua inicial | Arquiteto escreve o bloco `quality.measure` no plano de ambiente; o `operator` roda | os itens de ambiente (`AMB-verify`) e a Ficha (V1–V22) no `03` | `measure.json` válido (schema, arquivos > 0, arestas > 0) e `baseline.json` gravado pela árvore do sprint 0 |
| `QUA-diagnóstico`: relatório de desacordo com os padrões | script gera; QA completa e confere | `QUA-medida` | `sprints/0/quality-diagnosis.md` com as seis seções de 5.1.2 e o veredito do QA |
| `QUA-adequação`: tarefas de adequação com estimativa | script propõe; Arquiteto revisa | `QUA-diagnóstico` | `sprints/0/quality-adequacy.md` com todo `DT` estimado e a régua (`foundation.ps1 check`) passando |

O inventário de componentes (`inventory.ps1`) é gerado junto com o `QUA-medida`. Num projeto novo, a frente não existe: a régua nasce vazia e não há o que adequar.

#### 5.1.2 O relatório — `sprints/0/quality-diagnosis.md`

Gerado por `quality.ps1 -Diagnose` a partir do `measure.json`, das saídas das regras Q e do histórico do git. O QA acrescenta o que ferramenta não mede, por amostra, com `arquivo:linha`.

1. **Resumo.** Uma linha por regra do Quadro de Verificação (§7): conforme · em desacordo (quantos casos, o pior valor × limite) · sem medida (a ferramenta que falta).
2. **Gates ausentes.** O que a Ficha exige e o projeto não tem: teste de camadas, cobertura por unidade implantável, detector de duplicação, métricas, formatter. É o item mais importante: sem esses gates, nada do resto fica protegido.
3. **Mapa por módulo.** Uma linha por módulo: linhas, cobertura, maior complexidade, dependências de saída, ciclos, duplicação, violações de camada. As células fora do limite vêm marcadas.
4. **Pontos críticos.** Os arquivos em desacordo ordenados por **tamanho da violação × quantas vezes mudaram nos últimos 6 meses** (`git log`). O arquivo ruim que ninguém toca pesa pouco; o arquivo ruim que muda toda semana é onde a dívida cobra juros.
5. **O que ferramenta não mede (QA).** Amostra das peças maiores e mais alteradas: responsabilidade, regra de negócio fora do domínio, Liskov e segregação de interface (§4.8), nomes (§4.1). Cada achado com `arquivo:linha` e a seção do standard.
6. **Sem medida.** O que não pôde ser medido e por quê (ferramenta ausente na stack, unidade sem testes). "Não medido" é escrito, nunca omitido.

#### 5.1.3 As tarefas de adequação — `sprints/0/quality-adequacy.md`

As violações não viram uma Task cada: o script as agrupa em **pacotes de adequação** (`DT-<nnn>`), **por módulo e por tipo de ação**. Assim cada pacote é uma unidade de trabalho que cabe num plano (regra 2 do plano: até ~10 passos ou duas áreas do sistema).

| Tipo de ação | Agrupa | Por que nesta ordem |
|---|---|---|
| **1. Ligar gate ausente** | uma por gate × unidade implantável | sem o gate, a adequação seguinte não se prova e o código volta a piorar |
| **2. Rede de testes** | cobertura abaixo de 80 % nos pontos críticos que as ações 3–5 vão mexer | refatorar sem teste troca um defeito de qualidade por um defeito de comportamento |
| **3. Camadas e ciclos** | por módulo | é o que mais limita mudanças futuras |
| **4. Tamanho e complexidade** | por arquivo grande ou por módulo | dividir arquivo e quebrar função |
| **5. Duplicação** | por grupo de clones | extrair para um lugar só (§4.6) |

Cada `DT` traz: o tipo de ação, a regra violada, os arquivos, a medida atual × limite, a posição nos pontos críticos, as dependências entre pacotes (um `DT` de ação 4 depende do `DT` de ação 2 do mesmo módulo) e a **estimativa**.

A ordem 1–5 é **dependência técnica**, do Arquiteto: diz o que precisa vir antes de quê. **A prioridade entre os `DT` é do PO**, que pode adiar um módulo inteiro, mas não pode pôr a ação 4 de um módulo antes da ação 2 do mesmo módulo.

#### 5.1.4 A estimativa

Em dois passos:

1. **O script calcula uma estimativa de partida** por uma tabela de esforço por tipo de violação, na unidade do projeto (`.team-project/README.md`). Tabela padrão decidida (seção 8, decisão 6), com os valores revistos depois do primeiro projeto real; configurável em `guards.json → quality.effort`:

   | Violação | Esforço de partida |
   |---|---|
   | Gate ausente (por unidade implantável) | 1 un |
   | Cobertura abaixo de 80 % | 0,5 un por 200 linhas descobertas no módulo |
   | Violação de camada | 0,5 un por aresta proibida |
   | Ciclo entre módulos | 1 un por ciclo |
   | Arquivo acima do limite | 0,5 un + 0,25 un por 100 linhas acima |
   | Função acima da complexidade | 0,1 un por ponto acima de 10 |
   | Grupo de clones | 0,25 un por grupo |

   O script soma por `DT` e aplica uma faixa (mínimo = −30 %, máximo = +50 %). A faixa existe porque o número sai da medida, não da leitura do código.

2. **O Arquiteto revisa cada `DT`.** Ele lê os arquivos dos pontos críticos e confirma ou ajusta a estimativa, com o motivo numa linha (por exemplo: "a classe de 900 linhas tem 3 responsabilidades claras; a divisão é mecânica: 2 un em vez de 2,75"). Um ajuste acima de 50 % do valor de partida exige o motivo; sem ele, a régua do item reprova.

**Estimativa em tempo.** A unidade vira tempo pela relação do projeto: o `.team-project/README.md` declara quanto vale uma unidade. Depois do primeiro sprint, o `team-usage` mede o tempo real por unidade e a relação é recalibrada. O relatório mostra os dois números (unidades e tempo, com a faixa) e diz de onde veio a relação: declarada ou medida.

**Totais no fim do `quality-adequacy.md`**: por tipo de ação e no geral, em unidades e em tempo.

**Quem decide o quê na estimativa** ([artifact-ownership.md:32](../roles/scrum-master/process/artifact-ownership.md#L32)):
- a estimativa do Arquiteto é **insumo técnico** do `DT`. Quando um `DT` entra num sprint, vale a estimativa do time na Planning (passo 5 de [workflow-sprint.md](../roles/scrum-master/process/workflow-sprint.md#L50)), como para qualquer Task;
- **a capacidade é do SM**: observada, não negociada;
- **o prazo é do PO**: com a estimativa e a capacidade, ele monta no plano de entrega quantos sprints cada estratégia de 5.1.5 ocupa. Nem o script nem o Arquiteto prometem prazo.

#### 5.1.5 A review do sprint 0

O PO apresenta, além do que já apresenta hoje, o relatório e o plano de adequação. O formulário único de aceite (R22) ganha uma pergunta: **como pagar a adequação**.

| Estratégia | Como funciona | Quando escolher |
|---|---|---|
| **Sprint de adequação** (recomendada — decisão 7) | um ou mais sprints só de `DT` antes do primeiro sprint funcional, na ordem de 5.1.3; o que não couber segue pela reserva | o padrão: o produto passa a evoluir sobre uma base já adequada |
| **Reserva por sprint** | 20 % da capacidade de cada sprint para os `DT` (decisão 5), na ordem de 5.1.3 | o produto não pode parar de evoluir |
| **Só os gates agora, o resto ao tocar** | ações 1 e 2 já no primeiro sprint; as outras entram pela regra 38 quando uma Task tocar o arquivo | dívida grande e pouco alterada |

Aprovado: o `foundation.ps1 close` grava a estratégia, o PO lança os `DT` em `## Débito técnico` do Product Backlog (seção 6.2), e a régua ganha a exceção de cada violação, presa ao seu `DT`. O **Gate ausente** não ganha exceção: a partir do fechamento do sprint 0, regra sem ferramenta reprova (decisão 2). Por isso as ações 1 e 2 entram no sprint de adequação, ou no primeiro sprint em qualquer outra estratégia.

#### 5.1.6 Módulos no sprint 0 (decisões 3 e 10)

Ao revisar o `03`, o Arquiteto escreve a seção **Módulos** a partir do desenho do sistema, não das pastas. Onde as pastas não batem, escreve o **Mapa provisório** e o `QUA-adequação` gera um `DT` de reorganização por módulo, com ação do tipo 3 (camadas e ciclos), porque mover arquivos mexe nas dependências. O `QUA-medida` só fecha com todo arquivo de produção num módulo, pelo mapa definitivo ou pelo provisório.

#### 5.1.7 Projeto que já passou pelo sprint 0 (decisão 9)

`/sm sprint0 quality` reabre o quadro do sprint 0 só com a frente `qualidade` e o item de **Módulos** do `03`, reaproveitando o mecanismo do `/sm sprint0 area` (`foundation.ps1 quality -By "<quem>"`). Segue o mesmo `run` e a mesma `review`, menores. O `close` grava a data, e daí começa o sprint de aviso: no portão seguinte, regra sem ferramenta só avisa; no outro, reprova. O sprint funcional segue aberto durante a frente. O SM propõe o comando no primeiro `/sm sprint prepare` depois da atualização do plugin.

### 5.2 Plano (Arquiteto)

1. **O recorte da ficha** (`handoff/<T-ID>-ficha.md`, gerado pelo `run.ps1`) passa a trazer, para cada arquivo previsto: as linhas, a maior complexidade, o módulo e as dependências dele, contra o limite e a régua. Traz também o `DT` aberto do arquivo, se houver.
2. **Regra 38 do plano (nova, ✓):** arquivo da lista acima do limite, ou que o plano fará passar do limite, pede uma de três saídas: um passo de divisão na própria Task, uma Task de divisão citada em **Depende de:**, ou o `DT-<nnn>` que já o cobre. Sem nenhuma das três, o `plan.ps1` reprova. A Task de divisão fora da História corrente **não é criada pelo Arquiteto**: ele a pede ao PO, que a lança como `DT` (regra 9 do plano, R20); se ela entra no sprint ou não, quem decide é o PO, com a capacidade do SM.
3. **§2a ganha `responsabilidade:`.** Cada `new:` de classe, serviço ou componente traz uma frase. O `plan.ps1` reprova `new:` sem ela.
4. **Inventário.** O `plan.ps1` compara o nome de cada `new:` com o `inventory.md`. Nome parecido com o de uma peça existente (mesmo sufixo e raiz parecida, por exemplo `PedidoFormatter` × `PedidoFormatador`) pede `new: … — <por que não serve o <existente>>`, citando a peça existente.
5. **As regras 8 e 10 passam a ser conferidas.** Todo passo tem `**Anel:**` com um dos quatro valores e `**Standard aplicável:**` com `§<n>` ou `n/a`.

### 5.3 Construção (dev)

1. O `verify -Mode full` roda o adaptador (`quality.ps1 -Measure -Files <Arquivos tocados>`) depois da suíte, **só quando a Task muda código de produção** (decisão 4: a árvore de produção mudou, sem contar teste nem `quality.toolingPaths`). Nas outras, o R7-qualidade sai `n-a` com o motivo. Ferramenta que aceita lista de arquivos recebe só os da Task; as arestas e os clones são filtrados pelo plugin.
2. **`close.ps1`, R7-qualidade (novo):** compara a medida da Task com a régua e com os limites (Q25–Q29). Violação nova, arquivo acima do limite que cresceu ou ciclo novo: a Task não fecha.
3. Corrigir uma violação dentro do plano é do dev. Se a correção muda o desenho (dividir um componente que o plano não previa), é 🔺 GAP ao Arquiteto, que emenda o plano. Afrouxar o limite, suprimir a regra ou mexer na régua nunca é do dev.

### 5.4 QA (portão do sprint)

1. O `quality.ps1` do portão roda o adaptador na árvore inteira, compara com a régua e gera `quality/<sprint>/S<n>/growth.md`, o **relatório de crescimento**: por módulo, a diferença de linhas, a maior complexidade, as dependências de saída, a duplicação e os ciclos, mais os 10 arquivos que mais cresceram.
2. O QA julga só o que ferramenta não mede: a peça contra a frase de `responsabilidade:`, Liskov e segregação de interface (§4.8), nomes (§4.1).
3. O que escapou às Tasks (duplicação entre duas Tasks, um módulo que cresceu somando várias) é achado com causa. O PO decide, como hoje: `code` abre uma `Q-S<n>` neste sprint; `debt` aceita com o ⚠️ e a linha `**Decisão do PO:**`.
4. **Portão aprovado → régua atualizada.** O `gate.ps1` grava o `baseline.json` da árvore validada.

### 5.5 Trilha `fix`

1. O `plan.md` do bloco recebe as medidas dos arquivos de cada Correção, como o recorte da ficha.
2. **Critério de elegibilidade novo:** a Correção não pode piorar um arquivo que já está acima do limite. Se piora, a Correção não é Correção e vai à trilha Sprint pela §Promoção que já existe.
3. A frente 4 do QA passa a usar a régua (Q29) além das regras Q de hoje.
4. Achado em código antigo, fora do que a Correção toca: a Correção não o arruma; o PO o registra como `DT`.
5. **Fechamento:** arquivo que ficou melhor que a régua tem o número novo gravado.

## 6. O débito técnico

### 6.1 Quando a violação é encontrada

| Momento | Para onde vai | Vira débito? |
|---|---|---|
| 1. No plano | Passo na própria Task ou Task de divisão no sprint (regra 38) | Não |
| 2. Na construção | A Task não fecha até corrigir (R7-qualidade); se muda o desenho, 🔺 GAP e plano emendado | Não |
| 3. No portão | `code` → `Q-S<n>` neste sprint; `debt` → `DT` e exceção na régua | Só com `debt` |
| 4. Depois (regra nova do `/review`, achado tardio) | `DT` e exceção na régua | Sim |

### 6.2 A forma do débito

- **No Product Backlog**, seção nova `## Débito técnico`, ao lado das "Ressalvas e débitos vindos da Sprint Review" ([product-backlog.md:40](../roles/product-owner/templates/product-backlog.md#L40)):

  | ID | Regra | Arquivo ou módulo | Medida × limite | Origem | Entrou em | Vira |
  |---|---|---|---|---|---|---|
  | DT-012 | Q25 | `src/legado/Relatorio.ts` | 420 × 300 | sprint 0 | S0 | H-<nnn> / Task na próxima Planning |

- **Na régua**, a exceção com o mesmo `DT`. Ela impede que o débito trave as Tasks seguintes e também que o arquivo cresça. Quando a Task do `DT` fecha, a exceção sai e o limite normal volta a valer.
- **Na Planning**, o SM apresenta a conta da capacidade com uma **reserva para débito** (padrão 20 %, decisão 5; configurável em `guards.json → quality.debtReserve`). O PO escolhe quais `DT` entram. `DT` com mais de 2 sprints sobe para o topo da lista apresentada. O PO pode recusar, com a linha de motivo que já existe em "O que não entrou na priorização".
- **Quem escreve:** a exceção na régua, só o script (`gate.ps1` no `debt`, `foundation.ps1` no sprint 0, `quality.ps1 -Debt` no momento 4); a linha `DT` no backlog, o PO.
- **O `DT` no sprint (R20).** O `DT` não tem História de usuário. Quando entra num sprint, a Task dele vai em `## Itens sem História` do Sprint Backlog, com a linha do Product Backlog (o caminho da v3.67.2), e passa pela quebra, pelo plano e pelo portão como qualquer Task. O `DT` grande, que vira várias Tasks, ganha uma História técnica escrita pelo PO.

### 6.3 Quem faz o quê

| Papel | Na régua de qualidade | Não faz |
|---|---|---|
| **Arquiteto** | dono editorial das regras (§4.4, §4.8, §4.9, `quality-measure.md`) pelo `/review`; escreve os **Módulos** e o **Mapa provisório** no `03`; escreve o bloco `quality.measure` no plano de ambiente; revisa a estimativa técnica de cada `DT` e a ordem de dependência; aplica a regra 38 e a `responsabilidade:` no plano; decide o 🔺 GAP de qualidade | não prioriza `DT`, não promete prazo, não grava a régua, não cria Task fora da História |
| **Dev** | constrói dentro do limite; corrige a violação do diff dentro do plano | não afrouxa limite, não suprime regra, não mexe na régua; mudança de desenho é 🔺 GAP |
| **QA** | dono do `quality-diagnosis.md` e do veredito; julga o que ferramenta não mede (responsabilidade, §4.8, nomes); lê o relatório de crescimento no portão; frente 4 do `fix` com a Q29 | não decide `code` × `debt`, não estima |
| **PO** | lança e prioriza os `DT`; decide `done` · `code` · `debt` no portão; monta o plano de entrega (prazo) com a estimativa e a capacidade; recomenda a estratégia de pagamento ao stakeholder; escreve a História técnica do `DT` grande | não muda a ordem de dependência técnica, não muda limite |
| **SM** | apresenta a capacidade com a reserva de débito na Planning e destaca os `DT` antigos; cobra o prazo do gate ausente | não escolhe quais `DT` entram |
| **Stakeholder** | aprova o plano de adequação e a estratégia de pagamento na review do sprint 0; decide os impasses (afrouxar limite, adiar gate ausente) | — |
| **Operator** | roda o adaptador e as medições longas | não decide |
| **Scripts** | medem, comparam, gravam a régua e as exceções, reprovam | não julgam |
| **Sessão** | grava o `guards.json` autorizado e as respostas dos formulários | — |

### 6.4 Achado repetido vira regra

O `/review` lê os `validation.md` dos últimos sprints. Achado com a mesma causa em dois sprints vira proposta de verificação automática (regra de lint, teste de arquitetura, conversor novo), aplicada como Task própria. O julgamento do QA encolhe a cada ciclo.

## 7. Entregas

### v3.69.0 — Formato, adaptador de referência e régua

| # | O quê | Onde |
|---|---|---|
| A1 | §4.4 ampliado, §4.8, §4.9 e linhas 25–29 do §7 | `standards/implementation-principles.md` |
| A2 | Formato `measure.json` | `standards/quality-measure.md` (novo) |
| A3 | `quality.ps1 -Measure [-Files]`: roda `quality.measure`, chama os conversores, conta `loc`, aplica `modules` e `layer`, grava `measure.json` | `quality.ps1`, `lib.ps1` |
| A4 | Conversores `eslint`, `depcruise`, `jscpd`, `sarif`, `custom` e a varredura de import | `scripts/checks/quality-formats/` (novo) |
| A5 | Q25–Q29 calculadas a partir do `measure.json`; Q1 também pelas arestas e camadas | `quality.ps1` |
| A6 | `quality.ps1 -Baseline -Init` e a comparação com a régua | `quality.ps1`, `lib.ps1` |
| A7 | **"Não configurado" reprova** Q1, Q6, Q8 e Q25–Q28, salvo "não aplicável" com o substituto na Ficha, no calendário da decisão 2 (novo: sempre; existente: depois do sprint 0; já passou pelo sprint 0: um sprint de aviso depois do `/sm sprint0 quality`) | `quality.ps1`, `gate.ps1` |
| A7a | Seção **Módulos** e **Mapa provisório** no modelo do `03`; leitura do mapa pelo `quality.ps1`; regra da pasta no §2 do nível 1 | `deliverables/sdd/03-*.md`, `implementation-principles.md`, `lib.ps1` |
| A8 | Relatório de crescimento no portão; régua atualizada com o portão aprovado | `gate.ps1` |
| A9 | Perfis React e Angular com o bloco `measure` | `standards/stacks/react/quality.md`, `angular/quality.md` |

### v3.69.1 — As três fases e o `fix`

| # | O quê | Onde |
|---|---|---|
| B1 | Medidas dos arquivos previstos no recorte da ficha | `run.ps1` (geração de `handoff/<T-ID>-ficha.md`) |
| B2 | Regra 38; `responsabilidade:` na §2a; conferência das regras 8 e 10; arquivo novo na pasta do seu módulo (3.4) | `implementation-plan.md`, `plan.ps1` |
| B3 | `inventory.ps1` e a comparação de nomes do `new:` | `scripts/checks/inventory.ps1` (novo), `plan.ps1` |
| B4 | Medida da Task no `verify full` | `verify.ps1` |
| B5 | R7-qualidade | `close.ps1` |
| B6 | Medidas no `plan.md` do `fix`, critério de elegibilidade, Q29 na frente 4, melhora na régua no fechamento | `fix-run.md`, scripts do `fix` |
| B7 | Frentes do QA: responsabilidade, §4.8 e o relatório de crescimento | `quality-assurance/README.md`, `sprint-validation.md` |

### v3.69.2 — Sprint 0 e débito

| # | O quê | Onde |
|---|---|---|
| C1 | Frente `qualidade` (`QUA-medida`, `QUA-diagnóstico`, `QUA-adequação`) no `init` de projeto existente, com a régua de cada item no `check` | `workflow-sprint0.md`, `foundation.ps1` |
| C1a | `quality.ps1 -Diagnose`: as seis seções do relatório, os pontos críticos pelo `git log` | `quality.ps1`, modelo `quality-assurance/templates/quality-diagnosis.md` (novo) |
| C1b | `quality.ps1 -Adequacy`: agrupa em `DT` por módulo e tipo de ação, ordena, calcula a estimativa de partida pela `quality.effort` e a faixa | `quality.ps1`, modelo `architect/templates/quality-adequacy.md` (novo) |
| C1c | Revisão da estimativa pelo Arquiteto (motivo obrigatório acima de 50 %) e a conversão em tempo (declarada ou medida pelo `team-usage`) | `foundation.ps1 check`, `team-usage` |
| C1d | Pergunta da estratégia no formulário da review; `close` grava a estratégia e as exceções da régua | `workflow-sprint0.md`, `foundation.ps1 close` |
| C1e | `/sm sprint0 quality` (`foundation.ps1 quality`): só a frente `qualidade` e o item Módulos do `03`; a data do `close` abre o sprint de aviso | `workflow-sprint0.md`, `foundation.ps1`, `commands/sm.md`, `sprint prepare` (o SM propõe) |
| C2 | `## Débito técnico` com `DT-<nnn>` | `product-owner/templates/product-backlog.md`, `product-owner/README.md` |
| C3 | `debt` no portão grava a exceção na régua com o `DT` | `gate.ps1` |
| C4 | `quality.ps1 -Debt` para o achado tardio | `quality.ps1` |
| C5 | Reserva de capacidade e idade do `DT` na Planning | `workflow-sprint.md` (passos 6 e 7), `guards.json` |
| C6 | Achado repetido como proposta no `/review` | `commands/review.md` ou o roteiro do `/review` |

### v3.69.3 — As outras stacks

| Stack | Ferramentas | Conversores |
|---|---|---|
| .NET | analisadores do compilador (SARIF), métricas do Roslyn, CPD ou jscpd | `sarif`, `roslyn-metrics`, `jscpd` |
| Java | PMD (SARIF), CPD, jdeps | `sarif`, `pmd-cpd`, `jdeps` |
| Kotlin/Android | detekt (SARIF), CPD, varredura de import | `sarif`, `pmd-cpd`, varredura |
| Python e Go | varredura de import + ferramenta de complexidade com saída SARIF ou `custom` | `sarif`, `custom` |

Cada perfil ganha o bloco `measure` e um projeto de teste mínimo nas fixtures.

## 8. Decisões do stakeholder (05/12/2026)

| # | Decisão | Onde se aplica |
|---|---|---|
| 1 | **Limites:** 300 linhas por arquivo · 9 módulos de dependência por módulo · nenhum bloco duplicado acima de 30 linhas (ou 100 tokens) no diff da Task · ciclos: zero | 3.1 |
| 2 | **"Não configurado" reprova:** projeto novo, desde o início; projeto existente, a partir do fechamento do sprint 0 (o sprint 0 configura as ferramentas); projeto que já passou pelo sprint 0, depois do `/sm sprint0 quality` (decisão 9) e de **um sprint só de aviso**. "Não aplicável" com o substituto na Ficha sempre passa | A7, 5.1 |
| 3 | **Módulos vêm do SDD técnico.** O `03` declara os módulos e a pasta de cada um, e as pastas do código refletem essa organização. O plugin lê o mapa do `03`, não do `guards.json`. Arquivo fora de qualquer módulo declarado é achado | 3.4, 4.1, 5.1.6 |
| 4 | **Medida por Task só quando a Task muda código de produção.** Task só de teste, documentação ou configuração não roda o adaptador | 5.3 |
| 5 | **Reserva de 20 %** da capacidade para débito; **`DT` com mais de 2 sprints** sobe ao topo da lista que o PO recebe | 6.2 |
| 6 | **Tabela de esforço padrão, ajustável pelo projeto**, com faixa de −30 % a +50 %; ajuste do Arquiteto acima de 50 % com motivo | 5.1.4 |
| 7 | **Estratégia recomendada no formulário da review do sprint 0: sprint de adequação antes** do primeiro sprint funcional | 5.1.5 |
| 8 | **Pontos críticos pelos últimos 6 meses** de `git log` | 5.1.2 |
| 9 | **Projeto que já passou pelo sprint 0** recebe a frente `qualidade` por um comando próprio, `/sm sprint0 quality` (medir, diagnosticar, estimar, aprovar o pagamento); o sprint de aviso da decisão 2 começa depois dessa aprovação | 5.1.7 |
| 10 | **Pastas que não batem com o SDD:** no sprint 0, o `03` ganha um **mapa provisório** (arquivo ou pasta atual → módulo), para a medição já funcionar, e a reorganização das pastas vira `DT` estimado. Arquivo novo já nasce na pasta do seu módulo | 5.1.6 |

Fica em aberto só a revisão dos valores da tabela de esforço depois do primeiro projeto real (5.1.4).

## 9. Testes

- **Formato:** cada conversor, com a saída real gravada da ferramenta nas fixtures → `measure.json` esperado.
- **Cálculo:** arestas → dependências por módulo, ciclo detectado (A → B → A), violação de camada pelas pastas V1–V4.
- **Régua:** arquivo novo acima do limite reprova; existente dentro do limite cresce sem reprovar; existente acima do limite que cresce 1 linha reprova; exceção `DT` permite o valor gravado e reprova acima dele; duplicação do projeto subindo reprova.
- **"Não configurado":** reprova sem "não aplicável" na Ficha; passa com ele.
- **Plano:** regra 38 sem as três saídas reprova; `new:` sem `responsabilidade:` reprova; nome parecido com o inventário sem justificativa reprova; passo sem `**Anel:**` reprova.
- **Close:** R7-qualidade com violação no diff → exit 1; fora do diff → não conta.
- **Portão:** relatório de crescimento gerado; régua atualizada só com aprovação; `debt` grava a exceção.
- **Fix:** Correção que piora arquivo acima do limite não é elegível; melhora atualiza a régua.
- **Sprint 0:** projeto existente ganha os três itens `QUA-*`, projeto novo não; diagnóstico com as seis seções a partir de um `measure.json` de fixture; pontos críticos ordenados pelo `git log` de um repositório de teste; violações agrupadas por módulo e tipo, na ordem 1–5, com as dependências; estimativa de partida pela tabela, com a faixa; ajuste acima de 50 % sem motivo reprova o `check`; `close` grava a estratégia e uma exceção por violação, nenhuma para gate ausente.
- **Módulos:** arquivo fora do mapa do `03` é achado; linha do mapa provisório sem `DT` reprova o `check`; `new:` fora da pasta do módulo reprova o `plan.ps1`.
- **Calendário do "não configurado":** projeto novo reprova; existente antes do fechamento do sprint 0 só avisa; depois do `/sm sprint0 quality`, o 1º portão avisa e o 2º reprova.
- **Medida por Task:** Task só de teste ou documentação → R7-qualidade `n-a`; Task com produção → mede.
- **Suíte:** `run-all-tests.ps1 -Full -Detach` / `-Wait` com `0 falharam` antes de cada PR.

## 10. Fora deste plano

- Medir desempenho (§5.6): já tem as próprias regras.
- Segurança: continua no QA (frente 3) e no `/sec`.
- Corrigir o débito de qualquer projeto: o plano cria o caminho; a correção é Task de cada projeto.
- Detectar duplicação semântica (mesma função, código diferente) por ferramenta. O plano cobre isso pelo inventário, pela `responsabilidade:` e pelo QA; uma ferramenta para isso seria outra entrega.
