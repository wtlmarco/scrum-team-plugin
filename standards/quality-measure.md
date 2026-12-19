# Medida de qualidade — o formato comum

**Versão:** 1.1
**Data:** 12/12/2026 (v3.73.1: a borda HTTP, linhas 30 e 31; e o que a v3.73.0 mudou na Task e na régua)
**Status:** Vigente
**Escopo:** agnóstico de produto **e** de linguagem/plataforma (nível 1)

> Os limites de [`implementation-principles.md`](implementation-principles.md) §4.4 e a régua de §4.9 valem para qualquer tecnologia porque são conferidos sobre **um formato só**. Cada stack entrega a medida neste formato; plano, construção, portão e correção leem o mesmo número. Este documento não cita ferramenta: quais ferramentas preenchem cada parte é do perfil de stack (`stacks/<tecnologia>/quality.md`, bloco `measure`).

---

## 1. As três camadas

```
 1. REGRAS        implementation-principles.md §4.4, §4.9 e §7 (linhas 1, 6, 8, 25–31)
        ▲ mede
 2. ADAPTADOR     guards.json → quality.measure — as ferramentas da stack, convertidas
                  → .team-project/quality/<sprint|B-nnn>/<Id>/measure.json
        ▼ lê
 3. RÉGUA         .team-project/quality/baseline.json — o estado aceito de cada arquivo e módulo
```

## 2. A medida — `measure.json`

```json
{
  "schema": 1, "at": "2026-12-05 10:00:00", "tree": "<impressão da árvore>",
  "limits": { "fileLoc": 300, "fanOut": 9, "cloneLines": 30, "cloneTokens": 100, "complexity": 10 },
  "modules": { "source": "docs/sdd/03-architecture.md", "provisional": 1,
               "map": [ { "path": "src/vendas/", "module": "vendas", "provisional": false, "dt": "" } ] },
  "layers":  { "dominio": ["src/domain/"], "aplicacao": ["src/application/"], "adaptadores": ["src/infra/"], "borda": ["src/web/"] },
  "files": [
    { "path": "src/vendas/PedidoService.ts", "module": "vendas", "layer": "aplicacao", "loc": 280,
      "functions": [ { "name": "calcular", "line": 40, "complexity": 8, "loc": 32, "params": 3 } ] }
  ],
  "edges":  [ { "from": "src/vendas/PedidoService.ts", "to": "src/estoque/Saldo.ts" } ],
  "clones": [ { "lines": 42, "tokens": 180,
                "a": { "path": "src/a.ts", "start": 10, "end": 52 },
                "b": { "path": "src/b.ts", "start": 3, "end": 45 } } ],
  "duplication": { "pct": 2.1 },
  "http": { "doc": "docs/sdd/05-api-model.md",
            "operations": [ { "method": "GET", "path": "/v1/pedidos", "key": "GET /v1/pedidos", "status": ["200", "400"],
                              "list": "items", "query": ["page", "pageSize"], "unit": "" } ],
            "docRoutes":  [ { "method": "GET", "path": "/v1/pedidos", "key": "GET /v1/pedidos" } ] },
  "tools":  [ { "tool": "eslint", "exit": 0, "log": "<caminho>", "out": "<caminho>", "read": true } ]
}
```

| Parte | Quem preenche | Como |
|---|---|---|
| `files[].path`, `loc` | o plugin | os arquivos de produção das `sourceRoots` (sem teste, sem `quality.toolingPaths`); `loc` = linhas não vazias |
| `files[].module` | o plugin | pelo mapa do SDD técnico (`03` §Módulos e §Mapa provisório), o prefixo mais longo vence; arquivo fora do mapa = `null`, e é achado |
| `files[].layer` | o plugin | pelos nomes reais dos anéis na Ficha (V1–V4) |
| `files[].functions` | o adaptador | complexidade, linhas e parâmetros por função |
| `edges` | o adaptador, ou a varredura de import | uma aresta por import entre dois arquivos de produção; import externo não entra |
| `clones`, `duplication.pct` | o adaptador | blocos duplicados e o percentual do projeto |
| `http.operations` | o adaptador (`openapi`, v3.73.1) | uma operação por verbo e caminho da OpenAPI 3.x (com o caminho do primeiro `servers`), os status declarados, se a resposta 2xx é lista (`array` solto ou objeto com `items`) e os parâmetros de query. `key` é a operação normalizada: o verbo em maiúsculas e o caminho sem barra final, com todo parâmetro como `{}` |
| `http.docRoutes`, `http.doc` | o plugin | as rotas do `05` (só as linhas `VERBO /caminho` dos blocos ` ```http `; a com placeholder `<…>` não conta), achado em `quality.apiDoc` ou no `05-*.md` da pasta do `03`. Sem rota no `05` e sem a entrada `openapi`, não há `http`: o projeto não tem borda HTTP e as linhas 30 e 31 não saem |
| `tools` | o plugin | o que rodou, com o código de saída e o log — prova da medida |

A partir de `files`, `edges` e `clones` o plugin calcula sozinho, igual em toda stack: dependências de saída por módulo, ciclos entre módulos, aresta que aponta para fora nos anéis (§2.2) e blocos duplicados no diff de uma Task.

## 3. O adaptador — `guards.json → quality.measure`

```json
"quality": {
  "measure": [
    { "tool": "eslint",    "command": "npx eslint src -f json -o {out}" },
    { "tool": "depcruise", "command": "npx depcruise src -T json > {out}" },
    { "tool": "jscpd",     "command": "npx jscpd src --reporters json --output {dir}" }
  ],
  "imports": { "pattern": "<regex com o caminho importado no grupo 1>", "aliases": { "@/": "src/" } },
  "limits":  { "fileLoc": 250 }
}
```

- **`tool`** escolhe o conversor do plugin, um por **formato de saída**, não por projeto: `eslint` (JSON), `depcruise` (JSON), `jscpd` (JSON), `sarif` (o formato comum de analisadores de várias linguagens — analisadores do .NET, detekt, PMD, ruff, golangci-lint; desde a v3.69.6 a regra conta pelo nome sem a categoria, e o número é o medido, não o limite), `custom`; desde a v3.69.3, `roslyn-metrics` (XML do Microsoft.CodeAnalysis.Metrics: as funções de todos os `*.Metrics.xml` da pasta), `pmd-cpd` (XML do CPD: os clones, sem percentual) e `jdeps` (texto ou DOT: as arestas entre classes compiladas, com o nome com ponto resolvido para o arquivo pelo caminho); desde a v3.73.1, `openapi` (a OpenAPI 3.0 ou 3.1 em JSON, gravada em `{out}` ou num `.json` em `{dir}`; o Swagger 2.0 é recusado e pede a conversão). Comando que não grava o documento é falha da medida, não "não aplicável".
- **`{out}`** é o arquivo que a ferramenta grava; **`{dir}`**, uma pasta só dela. O plugin cria os dois e lê o que ficou.
- **`dir`** (v3.69.5, opcional): a pasta do projeto onde a ferramenta roda — o app em `source/`, um pacote de monorepo. O comando roda dentro dela, sem `Set-Location`; `{out}` e `{dir}` vão como caminho absoluto; `{files}` perde o prefixo da pasta; e o caminho relativo que a ferramenta grava (o dependency-cruiser e o jscpd gravam relativo à pasta onde rodaram) ganha o prefixo, para casar com os arquivos da medida. Pasta fora do projeto (`..`, caminho absoluto) é falha da medida. Ex.: `{ "tool": "eslint", "dir": "source", "command": "npx eslint src -f json -o {out}" }`.
- **`custom`** é a saída de escape: um comando do projeto que já grava em `{out}` um JSON com `files[].functions`, `edges`, `clones` e `duplication` neste formato. Qualquer tecnologia sem conversor entra por ele, sem mudar o plugin.
- **Arestas sem ferramenta:** sem conversor que traga `edges`, o plugin varre os imports dos arquivos. A varredura é nativa para JavaScript e TypeScript (`import … from`, `require(…)`, `import(…)`, pelo caminho), Java, Kotlin e Scala (`import`), C# (`using`) e Python (`import`, `from … import`) — o nome com ponto resolve para o arquivo ou a pasta pelo caminho (`.` vira `/`) — e Go (v3.69.3: o caminho importado, sem o `module` do `go.mod`, é a pasta do pacote). Para outra linguagem, `quality.imports.pattern` declara o padrão. Menos precisa que a ferramenta, mas mantém a regra medida.
- **`limits`** só aperta: valor maior que o de §4.4 é ignorado.
- **`apiDoc`** (v3.73.1, opcional): o caminho do `05` quando ele não está na pasta do `03` nem se chama `05-*.md`.
- **Perfis com o bloco `measure` pronto:** React e Angular (v3.69.0); .NET, Kotlin/Android, Java, Python e Go (v3.69.3), em `stacks/<stack>/quality.md`. A entrada `openapi` está nos perfis de back-end (.NET, Java, Python e Go) desde a v3.73.1.

## 4. A régua — `baseline.json`

```json
{
  "schema": 1, "at": "2026-12-05 10:00:00", "tree": "<impressão>", "sprint": 7, "enforceFrom": 8,
  "sources": { "functions": "eslint", "edges": "depcruise", "clones": "jscpd", "http": "openapi" },
  "files":   { "src/vendas/PedidoService.ts": { "loc": 280, "maxComplexity": 8 } },
  "modules": { "vendas": { "fanOut": 7, "files": 12, "loc": 2210 } },
  "project": { "duplicationPct": 2.1, "cycles": [], "clonePairs": [], "layerEdges": [] },
  "http": { "operations": { "GET /v1/pedidos": { "Q30": [], "Q31": [] }, "GET /v1/Relatorio": { "Q30": [], "Q31": ["kebab"] } } },
  "exceptions": [
    { "dt": "DT-012", "rule": "Q25", "path": "src/legado/Relatorio.ts", "value": 420, "limit": 300, "since": "S0" }
  ]
}
```

| Situação | Resultado |
|---|---|
| Arquivo novo (fora da régua) | cumpre o limite |
| Arquivo da régua dentro do limite | pode crescer até o limite |
| Arquivo ou módulo da régua acima do limite | **não cresce** (Q29); diminuir é melhora |
| Exceção com `DT` | permite o valor gravado e nada acima |
| Duplicação do projeto | não sobe |
| Ciclo, clone ou aresta de anel que não está na régua | reprova |
| Divergência da borda HTTP (Q30, Q31) que a régua já tinha para a operação | não piora e passa (contada na linha ok) |
| Divergência nova da borda HTTP, ou operação nova que diverge | reprova |
| Régua sem `sources.http` (gravada antes da v3.73.1) | a divergência da borda é aviso, com a ordem de regravar a régua: sem a medida dela não se separa a nova da antiga |

- **Quem grava:** `quality.ps1 -Baseline -Init` (a primeira vez), o portão do sprint aprovado (vira a nova base) e o fechamento de uma correção do `fix` (só melhora). Nenhuma Task grava a régua.
- **`enforceFrom`**: o primeiro sprint em que o que falta medir e a violação **reprovam**; antes dele, avisam.
- **`sources`** (v3.73.0): o que a medida trouxe em cada dimensão. A régua que não mediu uma dimensão não a julga como se o legado fosse novo: sem `sources.functions` (e sem `maxFnLoc` em nenhum arquivo), a função antiga que a Task tocou acima do limite é aviso; sem `sources.http`, a divergência da borda é aviso. Nos dois casos, a ordem é regravar a régua no portão (`quality.ps1 -Baseline`).

## 5. Quando "não configurado" reprova

Uma regra sem medida (chave vazia em `guards.json → quality` e nada no `measure` que a preencha) não vira "não se aplica":

| Projeto | Regra sem medida e violação |
|---|---|
| Novo (o sprint 0 é do tipo **novo**) | reprovam desde o primeiro portão |
| Existente, antes do fechamento do sprint 0 | avisam — o sprint 0 configura as ferramentas e grava a régua |
| Existente que já passou pelo sprint 0 sem a régua | avisam até a régua existir; depois, **um sprint de aviso** (`enforceFrom`) e então reprovam |

**"Não aplicável" com o substituto na Ficha sempre passa:** a linha da Ficha (V6 para as regras 1, 26 e 27; V9 para 8 e 28; V13 para 6 e 25; V23 para 30 e 31, v3.73.1) diz "não aplicável" e o que substitui. A V23 "não aplicável — sem borda HTTP" dispensa o substituto.

## 6. Onde cada linha do Quadro (§7) lê a medida

| Linha | Lê | Com `-Files` (Task, correção) |
|---|---|---|
| 1 | `edges` × `layers` | só arestas que saem dos arquivos dados |
| 6 | `files[].functions` (ou o comando `quality.metrics`) | só os arquivos dados |
| 8 | `duplication.pct` × régua (ou o comando `quality.duplication`) | — |
| 25 | `files[].loc` × limite × régua | só os arquivos dados |
| 26 | `edges` → módulos | só os módulos dos arquivos dados |
| 27 | `edges` → ciclos | só ciclos que passam pelos módulos dos arquivos dados |
| 28 | `clones` × limite | clones com uma ponta nos arquivos dados; sem `-Files`, os que não estão na régua |
| 29 | tudo × `baseline.json` | só os arquivos e módulos dados |
| 30 | `http.operations` × `http.docRoutes` pela `key`, nos dois sentidos, e um status 2xx em cada operação × `baseline.json` → `http` | a borda inteira: a OpenAPI não aponta arquivo, e a régua separa a divergência nova da que já havia |
| 31 | `http.operations`: barra no fim, sem segmento `v<n>`, mais de dois parâmetros no caminho (aninhamento), segmento fixo fora de `^[a-z0-9]+(-[a-z0-9]+)*$` ou com extensão, e GET que devolve lista sem `page`+`pageSize` ou `cursor`+`limit` (o `array` solto sempre) × régua | igual à 30. Plural e "sem verbo na URL" são da frente 2 do QA |

## 7. A régua no plano, na Task, no fix e no portão (v3.69.1)

A mesma medida, lida em três momentos — quem lê cada fase não precisa medir de novo à mão:

| Fase | Quem | O que a régua faz |
|---|---|---|
| **Plano** | o `run.ps1 next` (recorte da ficha) e o `plan.ps1` | o recorte traz **Medidas — régua de qualidade**: linhas × limite, maior complexidade, módulo, dependências do módulo e débito de cada arquivo da ficha. O `plan.ps1` reprova arquivo acima do limite sem saída na §2a (`split:`, `split-by: T-<nnn>`, `debt: DT-<nnn>` — regra 38), `new:` fora da pasta de um módulo definitivo, `new:` sem `· responsabilidade:` ou com nome parecido a uma peça do inventário sem o porquê (regra 36), e passo sem anel ou sem standard (regras 8 e 10). **v3.74.0:** o recorte também traz a **Folga** (limite − linhas) e marca **perto** o arquivo com linhas ≥ `guards.json → quality.headroomPct` do limite (padrão 80; `0` desliga); arquivo perto que o plano toca pede `- headroom: … — +<n> previstas; se passar: split: → … | debt: DT-<nnn>` (regra 38c), saída que o dev executa sem GAP. A 38a e a 38c valem também no plano leve |
| **Task** | o `verify.ps1` full e o `close.ps1` (R7-qualidade) | com o verify verde, mede **só os arquivos de produção do plano** contra a régua, e desde a v3.73.0 julga **só as linhas da Task** neles, pelo `git blame` (a linha de commit cujo assunto começa pelo id da Task, a linha ainda sem commit salvo em arquivo alheio, e o arquivo fora do git; gravadas em `owned` no `quality.json`). A função sem linha da Task não reprova; a nova vale pelo limite cheio; a antiga tocada, pelo teto da régua e pela exceção, sem passar do valor dela. **Nova (v3.74.0)** é a função cujo nome não estava no arquivo antes da Task (a versão do pai do primeiro commit dela no arquivo, ou a do HEAD sem commit dela); mudar a assinatura de uma função que já existia não a torna nova. A linha da Q6 diz a regra que valeu (`— nova, limite …` ou `— tocada, teto … · exceção até …`). Sem git, como antes. Sem linha da Task nos arquivos de produção, a medida é n-a. A borda HTTP (30, 31) entra na mesma medida, pela régua da operação (`quality.json` ao lado do `result.json`); violação medida no diff não fecha a Task — o dev corrige dentro do plano, ou abre 🔺 GAP se a correção muda o desenho. Regra sem medida na Task fica para o portão. Com a régua em aviso (`enforceFrom`), vira aviso. Plano sem código de produção (só teste, documento, ferramenta) é n-a |
| **Correção (fix)** | o `fix.ps1` (C4) | a C9 (arquivo acima do limite não cresce) no `-PlanOnly`; no fechamento, o item 11 barra a F-ID que passou da régua, e o arquivo que diminuiu grava o número novo |
| **Portão** | o `quality.ps1 -Id S<n>` e o QA | o `growth.md` mostra o que escapou às Tasks (duplicação entre Tasks, módulo que cresceu somando várias); o QA julga o que a ferramenta não mede — a peça nova contra a frase de responsabilidade, substituição e segregação de interface (`implementation-principles.md` §4.8) e nomes (§4.1) |

- **Inventário:** `scripts/checks/inventory.ps1` grava `.team-project/architect/inventory.md` (peças por módulo, gerado — nunca à mão); `-Name <nome>` lista as peças de nome parecido, a mesma conferência do `plan.ps1` (distância de edição até 20 % do nome, nomes de 6 letras ou mais).
- **Sprint antigo:** o sprint com o ③ aprovado antes da v3.69.1 fica n-a nas regras novas do plano e da Task; o portão já mede desde a v3.69.0.

## 8. Projeto existente e débito técnico (v3.69.2)

- **Sprint 0, frente `qualidade`** (retomada, ou depois pelo `/sm sprint0 quality`): QUA-medida (adaptador, `-Measure`, `-Baseline -Init`, inventário) → QUA-diagnóstico (`quality.ps1 -Diagnose`, seis seções; a 5 e o veredito são do QA) → QUA-adequação (`quality.ps1 -Adequacy`: DT em cinco ações, estimativa pela tabela `quality.effort`, faixa −30 %/+50 %, conversão pela linha **Valor da unidade** do README §2a; o Arquiteto revisa). O `close -Strategy adequação|reserva|gates` grava a estratégia e a exceção de cada DT das ações 3–5 em `exceptions`.
- **No portão:** o achado da régua resolvido como `debt` com o DT na resolução vira exceção pelo `gate.ps1`; a aresta ou o ciclo antigo que a Task leva de um arquivo a outro, pela linha `` - exceção: DT-<n> · Q<n> · `<chave>` — D-<k> `` do plano, que o `run.ps1 start` grava antes do dev (v3.80.0); fora disso, `quality.ps1 -Debt DT-<n> -Rule Q<n> -Path <arquivo|módulo> [-Value <n>]`. Exceção nunca se escreve à mão.
- **Toda regra da régua lê a exceção** (v3.70.4): Q1, Q6 e Q25–Q28, e a Q30 e a Q31 desde a v3.73.1. O `-Path` é a chave da violação: a operação `VERBO /caminho` (Q30, Q31; normalizada, e sem `-Value` vale 1, o número de divergências novas que a exceção permite), o arquivo (Q6, Q25), o módulo (Q26), o ciclo `a ↔ b` (Q27, em qualquer ordem; `<->` também serve), a aresta `origem → destino` (Q1) ou o par `a ⇄ b` (Q28). Sem `-Value`, a Q27 e a Q1 valem 1. A exceção da Q6 cobre a complexidade até o valor gravado; linhas e parâmetros da função seguem pela régua.
- **No sprint:** a Planning reserva `quality.debtReserve` % da capacidade para o `## Débito técnico` do Product Backlog (estratégia `reserva`) e põe no topo o DT com mais de 2 sprints. Pago o DT (o arquivo da Q25 ou o módulo da Q26 de volta ao limite), a exceção sai na próxima gravação da régua.
- **Na retrospectiva:** `quality.ps1 -Repeated` — o achado com a mesma causa e a mesma regra em dois sprints vira proposta de verificação automática.
