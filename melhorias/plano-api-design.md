# Plano: padrão de desenho de API nos standards e na régua de qualidade

> **Versão base:** v3.71.0 do `scrum-team-plugin` (revalidado em 11/12/2026 contra a régua de qualidade da v3.69.2 à v3.70.4; ver §11)
> **Status:** **Aprovado para execução.** As decisões P1–P5 foram colhidas em 07/12/2026 e já estão no corpo do plano. O congelamento D2 de 06/12/2026 foi liberado em 11/12/2026 (decisão D7 do `plano-consumo-medido.md`). Pela D6 daquele plano, este sai depois da Entrega 1 de consumo (v3.71.0, já mesclada)
> **Versão-alvo:** v3.72.0 e v3.72.1 entregues (PR #291 e #293). A v3.73.0, de outra tarefa, entrou antes da etapa 3, que passa a **v3.73.1** (`PATCH` sobre a linha vigente, R18)
> **Rota:** `/review`. O Arquiteto é o dono editorial de `standards/` (R16); o QA e o modelo do plano mudam na mesma rodada
> **Data de elaboração:** 07/12/2026 · **atualizado para execução:** 07/12/2026 · **revalidado:** 11/12/2026

---

## 0. Roteiro de execução

Esta seção é o que se segue no dia da execução. O resto do documento é o conteúdo e o porquê.

### 0.1 Antes de começar (conferir, não presumir)

- [x] O stakeholder liberou o congelamento D2 (11/12/2026, D7 do `plano-consumo-medido.md`).
- [ ] `develop` atualizada, com a v3.71.0 mesclada. As branches saem dela (R18).
- [ ] **Números ainda livres** (conferidos em 11/12/2026 na v3.71.0: Q29, V22 e caso 4 continuam os últimos; conferir de novo), porque entregas entre hoje e a execução podem ter usado algum:
  - última linha do Quadro em `standards/implementation-principles.md` §7 (hoje Q29, então as novas são **Q30–Q33**);
  - última linha da Ficha em §6 (hoje V22, então a nova é **V23**);
  - último caso do teste de arquitetura em §2.3 (hoje 4, então o novo é o **5**).
  Se mudou, renumerar em todo este plano antes de escrever.
- [ ] **Os trechos citados na §2 e na §3 ainda dizem o que este plano diz** (o `05` linha 21, o .NET §10, §11 e §7, o appsec §6, §7, §8 e §11). Se algum já mudou, ajustar a etapa 1.
- [ ] Ler `rituals/review-contract.md` (R17–R19) e o modelo `roles/scrum-master/templates/process-change.md`.

### 0.2 Ordem das entregas

| Entrega | Branch | O que entra | Changelog do processo |
|---|---|---|---|
| **v3.72.0** | `feat/v3.72.0` a partir de `develop` | Etapa 1 da §6: o standard, o nível 1, o appsec, o `05`, o **.NET §11** (para a contradição sumir de uma vez), o modelo do plano com a **regra do `plan.ps1`** que confere o Contrato HTTP, o Delta técnico e o QA | **sim**, uma entrada (Arquiteto e QA, barreira de 10 KB) |
| **v3.72.1** | `fix/v3.72.1` a partir de `develop` (ou empilhada na v3.72.0, se esta ainda não estiver mesclada) | Etapa 2 da §6: o resto dos perfis de stack e o complemento de rate limit no appsec | não (`PATCH`) |
| **v3.73.1** (era v3.72.2) | `fix/v3.73.1` a partir de `develop` (`99beaf3`, com a v3.73.0) | Etapa 3 da §6: o conversor `openapi` do `quality.measure`, a parte `http` do `measure.json` e da régua, Q30/Q31 no `quality.ps1`, a leitura do `05` no `lib.ps1` e os casos da suíte | não (`PATCH`) |

### 0.3 Em cada entrega

1. Escrever as mudanças da etapa (§6).
2. R18: `version` em `.claude-plugin/plugin.json`, o banner "Versão atual" no `README.md` e a entrada no topo de `CHANGELOG.md`, os três na mesma versão.
3. Só na v3.72.0: a entrada de `process-changelog.md` no modelo, com o bloco de evidência (R19). Se o arquivo vivo já tiver três entradas, mover a mais antiga, íntegra, para o arquivo morto.
4. Suíte: `powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach` e depois `... -Wait '<pasta>'`. Passou com `0 falharam` e `FIM exit=0`, com o C3 incluído.
5. Commit e push só a pedido do stakeholder. O PR vai para `develop`.
6. Atualizar a memória do plano (`plano-api-design`) com a branch, o commit e o que falta.

---

## 1. Contexto e objetivo

O stakeholder pediu que os standards do Arquiteto e a avaliação de qualidade de código cubram os critérios de bom desenvolvimento de API: **rotas, verbos (REST), cache, CORS, rate limit, token, validação, controller, services, model, resposta HTTP, log e documentação das APIs**.

O levantamento de 07/12/2026 mostrou duas metades desiguais:

- **Segurança da superfície** (token, CORS, validação, rate limit) está bem coberta em [`implementation-appsec-web-api.md`](../standards/implementation-appsec-web-api.md) e [`implementation-security-lgpd-copyright.md`](../standards/implementation-security-lgpd-copyright.md).
- **Desenho e contrato** (rotas, verbos, cache HTTP, resposta de sucesso, convenção do JSON, controller, log de acesso, documentação gerada) estão fracos ou espalhados. O que existe está em [`deliverables/sdd/05-api-model.md`](../deliverables/sdd/05-api-model.md), que é um **modelo de entregável** e não uma regra, e nas §7, §10 e §11 do [perfil .NET](../standards/stacks/dotnet/guide.md), que **só valem para .NET**.

**Objetivo:** um standard de nível 1, agnóstico de stack, com uma regra verificável por critério. As regras que dão para medir entram no Quadro de Verificação, e as outras entram na frente 2 do QA com um identificador que o plano e o veredito possam citar.

**Fora do escopo:** GraphQL, gRPC e mensageria. Elas ficam para um plano próprio se aparecer projeto que as use. O escopo é a borda HTTP/JSON.

---

## 2. Diagnóstico (base v3.70.3, conferido na v3.71.0 em 11/12/2026)

| Critério | Onde está hoje | Aderência | Lacuna |
|---|---|---|---|
| Rotas | Exemplo `/api/<recurso>/{id}` no `05`; `/v1/` no .NET §10 | ~40% | Não há regra para plural, kebab-case, verbo na URL, aninhamento nem parâmetros de coleção. O versionamento só existe no .NET |
| Verbos (REST) | POST, GET, PATCH e DELETE no `05`; 202 com acompanhamento | ~35% | Falta a semântica (seguro, idempotente), PUT × PATCH, `Idempotency-Key`, 201 com `Location` e 204 |
| Cache | Só a porta de infraestrutura (`Cache/InMemory`) | ~10% | Nada de `Cache-Control`, `ETag`, 304 nem `If-Match`/412. **Falta `no-store` em resposta autenticada** (lacuna de segurança) |
| CORS | appsec §6 | ~80% | Falta como fazer por stack e o teste da recusa |
| Rate limit | appsec §8; 429 no .NET §11.2 | ~70% | Falta limite geral por cliente e cabeçalhos `RateLimit-*` |
| Token | appsec §5; security-lgpd §2–3 | ~90% | — |
| Validação | appsec §1; FluentValidation no .NET | ~85% | Códigos de status contraditórios (ver §3) |
| Controller | Pasta `Controllers/`; "borda sem regra de negócio" no nível 1 §2.1 | ~50% | Falta a regra do controller fino. O teste de arquitetura (§2.3) não tem o caso borda → infraestrutura, embora a §2.2 o proíba |
| Services | CQRS no nível 1 §3; Q4, Q5 | ~85% | — |
| Model | DTO × entidade (nível 1 §3.1); mass assignment (appsec §4) | ~80% | Falta convenção do JSON (nomes, datas, enum, nulo, dinheiro) |
| Resposta HTTP | Erro no .NET §11 e no `05` | ~55% | Falta o lado do sucesso. Formato de erro próprio, sem ADR contra a RFC 9457 |
| Log | .NET §7 (forte); security-lgpd §10 | ~60% | **Só no .NET.** No nível 1 faltam log de acesso, `traceparent` e a proibição de logar o corpo |
| Documentação | `05` como intenção; frente 5 do QA por amostra | ~50% | Falta OpenAPI gerada e uma conferência mecânica de rota contra documento |

**O que vale para todos os itens:**
1. Nenhum critério de API está no Quadro §7 (Q1–Q29).
2. O QA põe "borda HTTP" entre as áreas da Task ([`skills.md` §10](../roles/quality-assurance/skills.md)), mas para desenho de API não há seção que ele possa citar.
3. Nenhum script confere rota contra documento.
4. Java, Python e Go só têm `quality.md`, e Node como backend não tem perfil.

---

## 3. Defeito atual a corrigir na mesma rodada

Três documentos dão códigos diferentes para "regra de negócio violada":

| Documento | Regra de negócio | Validação |
|---|---|---|
| [`05-api-model.md:21`](../deliverables/sdd/05-api-model.md) | **422** | 400 |
| [.NET §11.2](../standards/stacks/dotnet/guide.md) | **409** | 400 (sintaxe) · 422 (semântica) |
| [appsec §11](../standards/implementation-appsec-web-api.md) | "400, 409 ou 422", sem critério | — |

A tabela canônica passa a morar só na regra API-6 (§5). O `05`, o .NET e o appsec passam a remeter a ela. Pela **P2**, o que vale é:

| Situação | Status | Exemplo |
|---|---|---|
| Entrada inválida (formato ou regra de campo, vinda do validador) | **400** | e-mail sem `@` |
| Regra de negócio violada (exceção de domínio) | **422** | saldo insuficiente |
| Conflito com o estado atual | **409** | CPF já cadastrado |
| Versão desatualizada (`If-Match`) | **412** | duas pessoas editando o mesmo pedido |

Com isso, o `05` fica como está para 422, **o .NET §11.2 muda** (409 deixa de ser "regra de negócio" e 422 deixa de ser "semanticamente inválido") e o appsec §11 deixa de dar a escolha "400, 409 ou 422".

---

## 4. Decisões de desenho

| # | Decisão | Por quê |
|---|---|---|
| D-1 | Criar o arquivo **`standards/implementation-api-design.md`** como **transversal** (como o appsec), com regras `API-1`…`API-12` | O nível 1 (`implementation-principles.md`) já tem 508 linhas, e o leitor lê a seção citada, não o arquivo (identificadores, `standards/README.md`). Um arquivo próprio mantém o cartão do dev curto |
| D-2 | **Não repetir** o que o appsec e o security-lgpd já dizem. CORS, rate limit, token, validação de entrada e mass assignment ficam onde estão, com uma linha de remissão | Uma regra, um lugar. O appsec é o eixo que o `/sec` valida |
| D-3 | Promover ao nível 1 o que hoje só vale para .NET: versionamento (§10), formato de erro e status (§11), contexto de log (§7.5). O perfil .NET fica com o **mecanismo** | O plugin é genérico ([[feedback-plugin-generico]]): regra no nível 1, sintaxe no perfil |
| D-4 | O standard só se aplica à **unidade com borda HTTP** declarada no `03`. Unidade sem borda HTTP registra "não aplicável" na Ficha | Não reprovar um app mobile sem backend por falta de OpenAPI |
| D-5 | O que é mecânico vira **linha nova no Quadro §7** (Q30–Q33). O resto vira item da frente 2 do QA, citado por `API-<n>` | "Regra sem verificação não é regra" (nível 1 §7) |
| D-6 | A conferência mecânica lê a **OpenAPI gerada** pelo projeto, por um conversor `openapi` do `guards.json → quality.measure` (revalidação de 11/12: entra na régua que já existe), nunca o código-fonte de cada framework | Um leitor só para todas as stacks. Ler controller de .NET, Spring, Express e FastAPI seria um adaptador por framework |
| D-7 | Endpoint **existente** fora do padrão não reprova a Task que não o tocou. Vira débito (`DT`) pela régua, como na §4.9 | A mesma lógica de adoção da régua (v3.69) |

---

## 5. Conteúdo do standard (`implementation-api-design.md`)

Cada regra traz **o que precisa ser verdade**, **como se verifica** e **onde está o mecanismo** (perfil de stack).

### API-1 · Rotas
- O recurso é um substantivo **no plural** em **kebab-case**: `/v1/pedidos-de-compra/{id}`.
- **Não há verbo na URL.** Uma ação que não cabe em CRUD vira sub-recurso com POST: `POST /v1/pedidos/{id}/cancelamento`.
- O aninhamento vai até **dois níveis** (`/clientes/{id}/pedidos`). Mais fundo que isso, o recurso ganha rota própria com filtro.
- O identificador na rota é opaco (sem nome nem e-mail). Filtro, ordenação e paginação vão na query, nunca no caminho.
- **Verifica:** Q31 confere o que é mecânico nos caminhos da OpenAPI: kebab-case nos segmentos literais, prefixo `/v<n>/`, aninhamento até dois níveis, sem extensão nem barra final. **Plural e "sem verbo na URL" ficam na frente 2**, porque dependem da língua (em português, "status" e "análise" enganam qualquer lista de palavras), e uma regra mecânica que erra vira ruído.

### API-2 · Versionamento
- Sobe do .NET §10 para o nível 1: a versão vai na URL (`/v1/`), com a tabela de mudança incompatível e no máximo duas versões vivas.
- A deprecação é avisada pelos cabeçalhos `Deprecation`, `Sunset` e `Link`.
- **Verifica:** frente 2. Toda mudança incompatível no Delta técnico (coluna "Compatível?") tem uma versão nova no `05`.

### API-3 · Verbos e semântica
| Verbo | Uso | Seguro | Idempotente | Caso de uso |
|---|---|---|---|---|
| GET / HEAD | ler | sim | sim | **Consulta** |
| POST | criar ou disparar ação | não | não (ver API-4) | Comando |
| PUT | substituir inteiro | não | sim | Comando |
| PATCH | alterar em parte | não | declarado no `05` | Comando |
| DELETE | remover | não | sim (repetir dá 204 ou 404, decidido no `05`) | Comando |

- **GET nunca muda estado.** É a mesma regra da Q4 (consulta não escreve) vista da borda.
- **Verifica:** Q32, um teste de arquitetura da stack. A ação de GET só despacha consulta, e a de escrita só despacha comando.

### API-4 · Idempotência
- O POST que cria ou cobra algo marcado no `05` como "idempotente" aceita o cabeçalho `Idempotency-Key`. A repetição com a mesma chave devolve a mesma resposta, sem efeito novo.
- **Verifica:** frente 2, com um teste de integração que repete a chamada.

### API-5 · Resposta de sucesso
- **200** traz corpo. **201** traz `Location` e o recurso criado. **202** traz `Location` do acompanhamento (regra que já está no `05`). **204** não traz corpo.
- **Verifica:** frente 2. A OpenAPI declara o status de sucesso de cada operação (Q30 confere contra o `05`).

### API-6 · Erro: formato único e tabela canônica
- Há **um formato de erro** para a API inteira, a **RFC 9457 (Problem Details)**, servida como `application/problem+json` (P1). Os campos padrão são `type`, `title`, `status`, `detail` e `instance`, mais duas extensões obrigatórias: `errors` (lista de `{ field, issue }`, presente no 400) e `traceId`. Nada de detalhe interno (appsec §11).

  ```json
  {
    "type": "https://<dominio>/erros/entrada-invalida",
    "title": "Entrada inválida",
    "status": 400,
    "detail": "A quantidade deve ser maior que zero",
    "instance": "/v1/pedidos",
    "errors": [ { "field": "quantidade", "issue": "deve ser maior que zero" } ],
    "traceId": "4bf92f3577b34da6a3ce929d0e0e4736"
  }
  ```

  O `traceId` é o trace-id do W3C `traceparent` (32 dígitos hexadecimais), e não o cabeçalho inteiro. Sem `type` específico, vale `about:blank` (RFC 9457 §4.2).

  O `type` é um código estável por tipo de erro, e o catálogo fica no topo do `05`. **Projeto que já publicou outro formato** o mantém naquela versão da API por ADR. A troca só acontece em versão nova (API-2).
- A **tabela canônica** de status fica aqui (P2):

  | Situação | Status |
  |---|---|
  | Entrada inválida (formato ou regra de campo) | 400 |
  | Sem autenticação ou token inválido, com `WWW-Authenticate` | 401 |
  | Autenticado sem permissão | 403 |
  | Inexistente ou de outro escopo (não vaza existência) | 404 |
  | Verbo não suportado na rota, com `Allow` | 405 |
  | `Content-Type` do corpo não aceito | 415 |
  | Conflito com o estado atual (duplicata) | 409 |
  | Versão desatualizada (`If-Match`) | 412 |
  | Regra de negócio violada | 422 |
  | Limite de requisições atingido, com `Retry-After` | 429 |
  | Erro inesperado | 500 |
  | Dependência fora do ar | 503 |

  **Erro de negócio nunca é 500.**
- **O erro é traduzido num ponto só** (middleware ou filtro global). Não há try/catch por ação.
- **Verifica:** frente 2 e a Q30 (respostas de erro declaradas na OpenAPI).

### API-7 · Coleções
- **Toda listagem é paginada**, com limite padrão e limite máximo declarados uma vez no `05`. Sem declaração, o padrão é **20** e o máximo **100**, e pedido acima do máximo dá 400.
- **Padrão: offset** (P3), com `page` (começa em 1) e `pageSize`. A resposta traz `items`, `page`, `pageSize` e `total`.
- **Cursor é obrigatório** em lista que cresce sem fim ou que o cliente percorre inteira (histórico, feed, sincronização), com `cursor` e `limit`. A resposta traz `items` e `nextCursor` (nulo no fim). O `05` marca quais listas são assim.
- Filtro e ordenação passam por uma **allow-list de campos**. Campo fora da lista dá 400, nunca é ignorado em silêncio.
- **Verifica:** frente 2. A OpenAPI declara os parâmetros de paginação em toda operação que devolve lista (Q31).

### API-8 · Contrato JSON
- Os nomes ficam em **camelCase**. As datas seguem **ISO-8601 com fuso** (UTC na escrita). O **enum vai como texto**. **Dinheiro não usa ponto flutuante** (decimal em texto ou inteiro em centavos, declarado no `05`). Um identificador acima de 2^53 vai como texto.
- A diferença entre nulo e ausente é declarada (no PATCH, ausente significa "não mexe"). O PATCH usa `application/merge-patch+json` (RFC 7396), que já tem essa semântica, salvo outro formato declarado no `05`.
- **Verifica:** frente 2, com um teste de serialização na stack.

### API-9 · Cache HTTP
- **Toda resposta declara `Cache-Control`.**
- Resposta **autenticada ou com dado pessoal** leva **`no-store`**. Isto também entra no appsec §7 como controle de segurança.
- Recurso público e cacheável leva `max-age` e `ETag`. O GET condicional (`If-None-Match`) responde **304**.
- A escrita concorrente sobre o mesmo recurso usa `If-Match` e responde **412** quando a versão mudou (concorrência otimista). Só onde o `05` marca.
- **Verifica:** Q33, um teste de integração por unidade que confere `Cache-Control` numa resposta autenticada (o comando entra na Ficha).

### API-10 · Controller fino
- A ação só faz isto: **lê o request → monta o comando ou a consulta → despacha → traduz o resultado em HTTP.**
- Na ação, é **proibido**: injetar repositório, contexto de banco ou cliente HTTP, ter regra de negócio, ter try/catch (a API-6 cuida), devolver entidade de domínio (nível 1 §3.1) e montar DTO de saída à mão quando há mapeador.
- **Verifica:** um caso novo no teste de arquitetura do nível 1 §2.3, "a borda não importa os adaptadores fora da composição" (vira linha 1 do Quadro). Os limites numéricos (Q6) já pegam a ação gorda.

### API-11 · Log de acesso e correlação
- É **uma linha estruturada por requisição**, com método, **template** da rota (não a URL com ids), status, duração, `traceId` e o identificador do usuário pseudonimizado.
- O **W3C `traceparent`** é propagado nas chamadas para fora. O `traceId` volta no corpo do erro (API-6).
- **Nunca se loga** corpo de requisição ou de resposta, `Authorization`, cookie, nem query com token (security-lgpd §10).
- O nível 1 traz a regra. O perfil .NET §7 continua como mecanismo (`[LoggerMessage]`, `BeginScope`).
- **Verifica:** frente 2 e uma busca por padrão (log de `Authorization` ou do corpo) no diff.

### API-12 · Documentação
- O `05` é a **intenção** (já é a regra "documentar não é gerar"). A **OpenAPI gerada pelo código** é o que existe. As duas são conferidas entre si.
- A OpenAPI é **3.0 ou 3.1, em JSON** (o conversor da Q30 lê as duas).
- Cada operação na OpenAPI declara o resumo, o esquema de entrada e de saída, **um exemplo**, as respostas de erro da API-6 e a **segurança** exigida (o `05` já pede autorização por operação).
- O **arquivo** da OpenAPI é gerado em toda build e guardado como artefato. A **interface navegável** (Swagger UI, Scalar, Redoc) só existe **fora de produção** (P4). Abrir em produção, com ou sem login, exige decisão registrada no `03`.
- **Verifica:** Q30, rota da OpenAPI contra rota do `05`, nos dois sentidos.

### Remissões (sem regra nova)
| Critério | Onde está a regra |
|---|---|
| Validação | appsec §1 e a validação da stack (FluentValidation no .NET) |
| CORS | appsec §6 |
| Rate limit | appsec §8 (mais o complemento da §6, etapa 2) |
| Token | appsec §5 e security-lgpd §2–3 |
| Services | nível 1 §3 (CQRS) |
| Model | nível 1 §3.1 e appsec §4 |

---

## 6. Mudanças por arquivo

### Etapa 1: v3.72.0, o standard e a ligação com os papéis (`/review`, entrada de `process-changelog.md`)

| Arquivo | Mudança |
|---|---|
| `standards/implementation-api-design.md` | **novo**, com o conteúdo da §5 |
| `standards/README.md` | linha no índice; na tabela de identificadores, o `API-<n>` e a faixa `Q1`–`Q29` passa a `Q1`–`Q33` |
| `standards/implementation-principles.md` | §2.3: caso 5 do teste de arquitetura (a borda não importa adaptadores fora da composição). §7: linhas **Q30–Q33** como na tabela abaixo, com "até a medida existir, frente 2 do QA" nas linhas 30 e 31 (a nota "Regra sem medida" só passa a citá-las na etapa 3, quando a medida existe: citar antes faria a chave vazia reprovar o portão sem conversor que a preencha). §6: linha **V23** da Ficha, abaixo. §8 (adoção), passo 3: "medir a baseline" inclui as operações HTTP de cada unidade com borda |
| `standards/implementation-appsec-web-api.md` | §7: `no-store` em resposta autenticada, com remissão à API-9. §11: a escolha "400/409/422" sai e passa a remeter à API-6; o corpo de erro remete ao Problem Details. §13: os itens novos no checklist |
| `standards/stacks/dotnet/guide.md` §11 | **nesta etapa, não na 2**, para a contradição não sobreviver entre entregas: §11.1 vira o Problem Details da API-6 (`AddProblemDetails` e `IExceptionHandler`); §11.2 passa a remeter à tabela da API-6 (409 = conflito, 422 = regra de negócio) |
| `deliverables/sdd/05-api-model.md` | o "Contrato de erro" passa a ser o Problem Details, com o catálogo de `type` e a tabela da API-6 (resolve a §3). Uma seção "Convenções" no topo: paginação (padrão e máximo), quais listas usam cursor, dinheiro, onde fica a OpenAPI. Por área: idempotência, cache e concorrência quando se aplicarem. A falha comum "OpenAPI × 05 divergente" |
| `roles/architect/templates/implementation-plan.md` · `fix-plan.md` · `external-plan.md` | o bloco "Mapeamento de erro" vira **Contrato HTTP**, preenchido quando a Task toca a borda: rota, verbo, status de sucesso e de erro, cache e idempotência, com as `API-<n>` citadas. A Correção (F-ID) e o plano externo que tocam a borda levam o mesmo bloco. Se o esqueleto gerado do `plano-consumo-medido.md` (M4a) já existir, ele traz o bloco com `<<preencher>>` quando a ficha tem arquivo da borda |
| `scripts/checks/plan.ps1` | **regra nova:** plano com passo de **Anel:** `borda` (o campo já é obrigatório, regras 8 e 10) e sem o bloco **Contrato HTTP** reprova. Bloco que cita `API-<n>` inexistente também reprova. Sem isso, o indicador da §8 não teria verificação ("regra nova sem verificação não entra", `process-change.md`). Casos na suíte: com borda sem bloco, com bloco, sem borda (n-a) e `API-99` |
| `roles/architect/templates/technical-delta.md` | a coluna "Compatível?" passa a citar a API-2 |
| `roles/quality-assurance/skills.md` §10 | a área "borda HTTP" passa a ter a régua `implementation-api-design.md` mais o appsec |
| modelo do veredito do QA | as linhas `API-<n>` no objeto 2 quando a Task toca a borda |
| `roles/scrum-master/process/process-changelog.md` | a entrada da rodada. Move **Arquiteto e QA**, então a barreira é 10 KB (R17) |

**As linhas novas do Quadro §7**, no formato das que já existem (estágio e consequência iguais aos das linhas da mesma família):

| # | Regra | Como se verifica | Estágio | Consequência |
|---|---|---|---|---|
| 30 | Rota da OpenAPI × rota do `05`, nos dois sentidos, e status declarados (API-5, API-6, API-12) | parte `http` do `measure.json` × `05` × régua (§4.9) | Task · portão | Task não fecha; no portão, ❌ ou débito (`DT`) aceito pelo PO |
| 31 | Gramática mecânica da rota e paginação de toda lista (API-1, API-7) | parte `http` do `measure.json` × régua | Task · portão | Task não fecha; no portão, ❌ ou débito (`DT`) aceito pelo PO |
| 32 | GET só despacha consulta (API-3; a linha 4 vista da borda) | teste de arquitetura (V6) | testes | **Bloqueia o merge** |
| 33 | `Cache-Control: no-store` em resposta autenticada (API-9) | teste de integração da unidade, com o comando na Ficha (V23) e a saída no relatório de entrega | testes | **Bloqueia o merge** |

**A linha V23 da Ficha**, por unidade implantável: com borda HTTP, a ferramenta que gera a OpenAPI (ela entra no `quality.measure` como `tool: "openapi"`, etapa 3) e o comando do teste da linha 33. Sem borda HTTP, "não aplicável — sem borda HTTP", o que dispensa substituto (D-4). Com borda e sem gerador, "não aplicável" só com o substituto escrito (por exemplo, o arquivo OpenAPI mantido à mão mais um teste de contrato), como as V6, V9 e V13 (`quality-measure.md` §5).

### Etapa 2: v3.72.1, os perfis de stack

| Arquivo | Mudança |
|---|---|
| `standards/stacks/dotnet/guide.md` | §10 vira **mecanismo** com remissão à API-2 (a §11 já mudou na etapa 1). Entram também: `Asp.Versioning`, `OutputCache` com `ETag`, `RateLimiter` com política global e por endpoint, política de CORS nomeada, `Microsoft.AspNetCore.OpenApi` (ou Swashbuckle/NSwag) e o middleware de log de acesso. O teste de arquitetura da Q32 (GET → `IQuery`) com NetArchTest |
| `standards/stacks/dotnet/quality.md` | a Ficha pré-preenchida ganha a V23 e as linhas Q30–Q33. **Feito na v3.72.1 sem a entrada `openapi` no bloco `measure`:** sem o conversor (etapa 3), o `quality.measure` gravaria "conversor desconhecido" como falha da medida. A entrada entra nos quatro perfis de back-end junto com o conversor, na v3.72.2 |
| `standards/stacks/java/quality.md` · `python/quality.md` · `go/quality.md` | um bloco "borda HTTP": a ferramenta que gera a OpenAPI (springdoc, FastAPI ou `drf-spectacular`, `swag`/`ogen`), a entrada `openapi` no bloco `measure`, a V23 e as Q30–Q33 na Ficha |
| `standards/stacks/react/` · `angular/` · `kotlin-android/` · `ionic-capacitor/` | uma linha só: o cliente segue a API-8 ao serializar. A V23 fica "não aplicável" quando não há borda HTTP própria |
| `standards/implementation-appsec-web-api.md` §8 | limite geral por cliente ou chave, além dos endpoints sensíveis, e os cabeçalhos `RateLimit-Policy`/`RateLimit` |

Node como backend continua sem perfil. Projeto Node segue o nível 1 e preenche a Ficha (como já acontece hoje com qualquer stack sem perfil).

### Etapa 3: v3.73.1 (era v3.72.2), a conferência mecânica

> **Revisto em 12/12/2026 depois da v3.73.0.** Aquela entrega mudou a medida da Task: o `verify full` julga só as **linhas da Task**, pelo `git blame` dos arquivos de produção do plano (`quality-phases.ps1` `Get-QmTaskLines`, `Invoke-QmTaskMeasure`), a Q6 julga função por função (nova pelo limite cheio, antiga tocada pelo teto da régua, intocada não reprova) e o baseline grava `sources` (o que a medida trouxe, `Test-QmBaselineMeasured`). A etapa 3 segue o mesmo modelo, nas três linhas abaixo marcadas **v3.73**.

| Arquivo | Mudança |
|---|---|
**A conferência entra na régua que já existe** (`quality-measure.md`: regras → adaptador → `measure.json` → `baseline.json`), e não numa chave nem numa lista à parte. Assim a Q30 e a Q31 herdam, sem código novo para cada coisa, o calendário do "não configurado" (§5), o `enforceFrom`, a exceção presa a `DT` (§8, v3.70.4) e os três momentos de leitura (plano, Task e portão, §7).

| Arquivo | Mudança |
|---|---|
| `scripts/checks/quality-lib.ps1` | **conversor `openapi`** do `guards.json → quality.measure` (um conversor por formato de saída, como o `eslint` e o `sarif`): `{ "tool": "openapi", "dir": "<unidade>", "command": "<gera o JSON em {out}>" }`. Lê a OpenAPI 3.0 ou 3.1 e preenche a parte **`http`** do `measure.json`: uma operação por `VERBO /caminho` normalizado (`{id}` = qualquer parâmetro), com os status declarados, os parâmetros e se a resposta é lista. O comando que falha (exit ≠ 0) é falha da medida (`tools[].exit`), não "não aplicável" |
| `scripts/checks/lib.ps1` | leitura das rotas do `05` (só os blocos ` ```http `), reaproveitada pelo QA na frente 5 |
| `standards/implementation-principles.md` §7 | a nota "Regra sem medida" passa a citar as linhas 30 e 31, e a coluna "Como se verifica" delas perde o "até a medida existir, frente 2 do QA" (adiado da etapa 1) |
| `scripts/checks/quality.ps1` · `quality-lib.ps1` `Get-QmRows` | regras **Q30** (OpenAPI × `05`, nos dois sentidos, e status) e **Q31** (gramática mecânica e paginação). Sem a entrada `openapi` e sem a V23 "não aplicável", vale o calendário do `quality-measure.md` §5: **reprova** no projeto novo e **avisa** no existente até o sprint 0 e o `enforceFrom`. Não reprova de imediato |
| `baseline.json` (P5: bloqueia o novo, avisa o antigo) | a régua ganha `http.operations`, gravada pelos mesmos escritores de sempre (`-Baseline -Init`, o portão aprovado e o fechamento do `fix`; nenhuma Task). Operação **fora** da régua, ou alterada desde ela, cumpre a regra e **reprova** se divergir. Operação da régua que já divergia **não piora** e sai como aviso, como a Q29. O débito aceito vira **exceção** com `rule: "Q30"` ou `"Q31"` e `path: "VERBO /caminho"`, pelo `gate.ps1` ou pelo `quality.ps1 -Debt` (nunca à mão). **Substitui a lista `api.routes`** desta versão do plano |
| `scripts/checks/gate.ps1` | o achado da Q30 ou da Q31 resolvido como `debt` vira exceção, como as Q1, Q6 e Q25–Q28 |
| Task (`verify.ps1` full, `close.ps1`, R7-qualidade) | a OpenAPI não aponta arquivo. Por isso, na Task, a Q30 e a Q31 medem as **operações novas ou alteradas em relação à régua**, e não os arquivos do plano. **v3.73:** a medida da Task só roda quando ela tem linha nos arquivos de produção do plano (`Invoke-QmTaskMeasure`, `applies`); a parte `http` entra nessa mesma medida, sem caminho próprio. Operação **nova** (fora da régua) cumpre a regra inteira, como a função nova da Q6; operação da régua não pode ganhar divergência que não tinha. **Feito assim na v3.73.1:** a OpenAPI não diz qual operação a Task tocou, então a régua guarda, por operação, os códigos de divergência de cada regra, e só o código novo reprova — a operação intocada tem os mesmos códigos e passa |
| `baseline.json` · `New-QmBaseline` · `Test-QmBaselineMeasured` | **v3.73:** `sources.http` grava o conversor que mediu as operações. Régua sem `sources.http` (gravada antes da v3.73.1): a Q30 e a Q31 da Task saem como **aviso** com a ordem de regravar a régua no portão (`quality.ps1 -Baseline`), como a Q6 sem `maxFnLoc`; sem isso, toda operação existente pareceria nova e reprovaria |
| `standards/quality-measure.md` (v3.73) | registrar também o que a v3.73.0 não registrou: o `sources` do baseline, o `owned` da medida da Task e a regra "a Task julga só as linhas dela" (§4 e §6) |
| `standards/quality-measure.md` | §1 (linhas 30 e 31 nas regras), §2 (a parte `http`), §3 (o conversor `openapi`), §4 (`http.operations` na régua), §5 (V23 para as linhas 30 e 31), §6 (onde as linhas 30 e 31 leem a medida), §8 (a chave `VERBO /caminho` do `-Path`) |
| `guards.json` de referência dos perfis | a entrada `openapi` no bloco `measure` (etapa 2 traz o comando de cada stack). Nos quatro perfis de back-end (`dotnet`, `java`, `python`, `go` `quality.md`), o texto "até a v3.72.2, frente 2 do QA" passa a dizer que a Q30 e a Q31 vêm da medida |
| `scripts/checks/tests/` | casos: rota só na OpenAPI, rota só no `05`, verbo divergente, segmento fora de kebab-case, aninhamento de três níveis, lista sem paginação, V23 "não aplicável — sem borda", sem entrada `openapi` (reprova no novo, avisa no existente), comando que não gera (falha da medida), operação da régua que já divergia (aviso), operação nova que diverge (reprova), exceção `Q30` com `VERBO /caminho` (passa até o valor gravado) |
| `hooks/` | nada. A conferência roda na Task e no portão, não no hook |

A Q32 (GET só despacha consulta) e a Q33 (`Cache-Control` em resposta autenticada) são **testes da stack**. O plugin confere que o comando está na Ficha e que a saída veio no relatório de entrega, como já faz com a V22. **Feito na v3.73.2:** nenhum script confere a V22 — ela é cobrada pela regra 21 do plano e pela seção "Render real" do veredito do QA. A Q32 e a Q33 seguem o mesmo caminho: a seção "Borda HTTP" no veredito e na evidência do QA, e a regra "Task na borda sem a Q32 e a Q33 rodadas é ❌".

---

## 7. Adoção em projeto existente

- **Endpoint novo ou alterado** na Task segue as API-1 a API-12. Desvio é reprovação (frente 2) ou falha da Q30/Q31.
- **Endpoint existente não tocado** não reprova a Task. Ele está em `http.operations` da régua, a Q30/Q31 avisam, e o débito aceito vira exceção com `DT`, que vai ao Product Backlog pelo PO (§4.9 do nível 1).
- **Mudar o formato de erro ou o código de status de uma API publicada é mudança incompatível** (API-2). Só acontece com versão nova ou com ADR que aceite manter o formato antigo naquela versão. Nunca é uma migração imposta pela atualização do plugin.
- O **sprint 0** de um projeto existente segue a frente `qualidade` que já existe (`quality-measure.md` §8), sem passo novo: na **QUA-medida**, a entrada `openapi` no adaptador e o `-Baseline -Init` gravam `http.operations`; no **QUA-diagnóstico**, as divergências entram nos pontos críticos e a unidade sem gerador entra em "Sem medida" (`quality-diagnosis.md` §4 e §6); na **QUA-adequação**, cada divergência que fica vira `DT` com exceção, pelo `close -Strategy`.

---

## 8. Verificação da entrega

- Cada etapa: `run-all-tests.ps1 -Full -Detach` e depois `-Wait`, com `0 falharam` e `FIM exit=0`. O C3 passa (R17 com a entrada da etapa 1 abaixo de 10 KB, R18 e ownership).
- Etapa 1: `grep` por `409`/`422` em `standards/` e `deliverables/` mostra a tabela só na API-6 e remissões nos outros lugares (R19: ler cada ocorrência no contexto).
- Etapa 1: `grep` por `"error":` e `snake_case_code` em `standards/` e `deliverables/` não acha mais o corpo de erro antigo como regra (só como exemplo de "formato publicado antes", se houver).
- Etapa 1: os casos do `plan.ps1` (Contrato HTTP) passam.
- Etapa 3: os casos novos da suíte cobrem os doze cenários da §6.
- **Prova de campo:** um projeto com borda HTTP. Se o garden não tiver API própria, ele só confirma que a V23 "não aplicável" não reprova o portão. A prova da Q30/Q31 fica para o primeiro projeto com API.

**Indicador de sucesso:** planos de Task que tocam a borda HTTP passam a ter o bloco **Contrato HTTP** com `API-<n>` citadas, e o veredito do QA passa a ter as linhas `API-<n>` no objeto 2.

---

## 9. Decisões do stakeholder

**Decididas em 07/12/2026 (formulário): as cinco pela recomendação.** Já estão aplicadas no corpo do plano (§3, API-6, API-7, API-12 e §6, etapa 3). Esta seção é só o registro. **Não perguntar de novo na execução.**

| # | Decisão |
|---|---|
| P1 | **RFC 9457 (Problem Details)**, com as extensões `errors` e `traceId`. Quem já publicou o formato antigo o mantém por ADR naquela versão |
| P2 | **400** para entrada inválida · **422** para regra de negócio · **409** só para duplicata ou conflito de estado · **412** para versão desatualizada. O .NET §11.2 muda |
| P3 | **Offset** (`page`, `pageSize`) como padrão; **cursor** para lista que cresce sem fim ou é percorrida inteira |
| P4 | A interface da OpenAPI **só fora de produção**; abrir em produção exige decisão no `03` |
| P5 | Q30/Q31 **bloqueiam** endpoint novo ou alterado e **avisam** (viram `DT`) no existente |

Alternativas recusadas: manter o corpo de erro próprio do .NET (P1); manter 409 para toda regra de negócio (P2); só offset ou só cursor (P3); interface aberta em produção, com ou sem login (P4); bloquear tudo ou só avisar (P5).

**Decidido na atualização do plano, sem pergunta (o Arquiteto pode mudar no `05` de cada projeto):** paginação padrão de 20 e máxima de 100; a forma da resposta paginada (`items`, `page`, `pageSize`, `total` · `items`, `nextCursor`); a §11 do .NET entra na etapa 1, não na 2.

---

## 10. Riscos

| Risco | Mitigação |
|---|---|
| A OpenAPI gerada difere do código por configuração do gerador (rota excluída, versão agrupada) | A Q30 mostra o comando de geração e o caminho do arquivo na saída. A divergência por configuração é achado da Ficha (V23), não do dev |
| O `05` escrito à mão com caminho fora do bloco ` ```http ` | A leitura só aceita o bloco. O modelo do `05` já usa esse formato, e linha fora dele vira aviso da Q30 |
| Mais um arquivo para o dev ler | O cartão traz só as `API-<n>` citadas pelo plano (regra de identificadores), não o arquivo inteiro |
| A entrada do `process-changelog` estourar o teto da R17 | A etapa 1 move só Arquiteto e QA. As etapas 2 e 3 são `PATCH` sem entrada nova de processo |
| Choque com o congelamento D2 | Liberado em 11/12/2026 (§0.1) |
| Choque com o `plano-consumo-medido.md` | As Entregas 2 a 5 daquele plano mexem no `run.ps1`, no `lib.ps1` e no `plan.ps1` (ficha, esqueleto, `-Fill`). Cada etapa daqui sai de `develop` atualizada, e a regra nova do `plan.ps1` (etapa 1) entra no esqueleto da M4a se ela já existir. A regra do Contrato HTTP ficou com o número **39**; a da M4a passa a ser a **40** |
| Rascunho do IETF tratado como norma | `RateLimit-Policy`/`RateLimit` (API, etapa 2) e `Idempotency-Key` (API-4) ainda são rascunhos do IETF. O standard os cita como o formato adotado, e o `05` registra a versão usada |
| Números (Q, V, caso do teste) já usados por outra entrega até a execução | A conferência da §0.1 renumera antes de escrever |
| Projeto já em produção com o corpo de erro antigo ou 409 para regra de negócio | A API-6 aceita o formato publicado por ADR naquela versão. A troca só vem com versão nova (API-2), nunca imposta pela atualização do plugin (§7) |

---

## 11. Revalidação contra a régua de qualidade (11/12/2026)

O plano foi escrito em 07/12, sobre a v3.70.3. Entre essa data e a v3.71.0, a régua de qualidade ganhou três coisas: exceção presa a débito em toda regra (v3.70.4), sprint 0 com a frente `qualidade` (v3.69.2) e régua no plano e na Task (v3.69.1). A revalidação conferiu o plano contra `implementation-principles.md` §2.3, §4.9, §6 e §7, contra o `quality-measure.md` inteiro e contra o `standards/README.md`. As decisões P1–P5 **não mudam**. O que mudou foi a forma de cumprir cada uma.

**O que continua valendo:** os trechos citados na §2 e na §3 (o `05` linha 21 com 422, o .NET §11.2 com 409 para regra de negócio, o appsec §11 com "400/409/422") e os números livres (linha 29 do Quadro, V22 e caso 4 do teste de arquitetura).

| # | Achado | Regra de qualidade que o plano contrariava | Correção no plano |
|---|---|---|---|
| R1 | A etapa 3 criava a chave `guards.json → api.openapi` e a lista `baseline.json → api.routes`, paralelas à régua | `quality-measure.md` §1–§4: um formato só, com o adaptador por formato de saída; §8: o débito é exceção com `DT`, gravada pelo `gate.ps1` ou pelo `-Debt`, nunca à mão | Conversor `openapi` no `quality.measure`, parte `http` no `measure.json`, `http.operations` na régua e exceção `Q30`/`Q31` com `VERBO /caminho` (§6, etapa 3) |
| R2 | "Sem `api.openapi`, **reprova**" de imediato | `quality-measure.md` §5: o "não configurado" reprova no projeto novo e avisa no existente até o sprint 0 e o `enforceFrom` | O calendário do §5 vale para as linhas 30 e 31 |
| R3 | Um "não aplicável" só para dois casos diferentes | `quality-measure.md` §5: "não aplicável" passa **com o substituto escrito** | A V23 separa "sem borda HTTP" (sem substituto, D-4) de "com borda e sem gerador" (só com substituto) |
| R4 | As Q30–Q33 sem estágio nem consequência ("com estágio e consequência") | §7: toda linha diz como se verifica, o estágio e a consequência | Tabela das linhas 30–33 na etapa 1, no padrão das linhas 4 e 25–29 |
| R5 | Q31 conferia plural e "sem verbo" por máquina | §7, "regra sem verificação não é regra", e o inverso: verificação que erra vira ruído e exceção sem motivo | Q31 fica com kebab-case, `/v<n>/`, aninhamento, extensão e paginação. Plural e verbo vão à frente 2 (API-1) |
| R6 | O bloco **Contrato HTTP** do plano não tinha quem o conferisse, e o indicador de sucesso (§8) dependia dele | `process-change.md`: "regra nova sem verificação não entra" | Regra nova do `plan.ps1`: passo com **Anel:** `borda` sem o bloco reprova (etapa 1). O bloco vale também para o `fix-plan.md` e o `external-plan.md` |
| R7 | A Task conferiria a Q30 "pelos arquivos do plano", e a OpenAPI não aponta arquivo | `quality-measure.md` §7: na Task, a régua mede só o que a Task muda | Na Task, a Q30/Q31 medem as operações novas ou alteradas em relação à régua |
| R8 | O sprint 0 ganhava "um passo" genérico | `quality-measure.md` §8: a frente `qualidade` já tem medida, diagnóstico e adequação | A adoção segue a QUA-medida, a QUA-diagnóstico e a QUA-adequação, sem passo novo (§7) |
| R9 | A tabela de identificadores continuaria dizendo `Q1`–`Q29` | `standards/README.md`, "leia a seção, não o arquivo": o identificador é o caminho até a regra | `Q1`–`Q33` e `API-<n>` na mesma linha da etapa 1 |
| R10 | O `quality-measure.md` não estava na lista de arquivos | é o documento que diz onde cada linha do Quadro lê a medida (§6) | Entra na etapa 3, §1 a §8 |

**Conteúdo de API (boas práticas de HTTP), corrigido de passagem:** o `traceId` do exemplo era um `traceparent` inteiro, e agora é o trace-id de 32 dígitos. Sem `type` específico, vale `about:blank`. A tabela canônica ganha 405 (com `Allow`) e 415, e o 401 leva `WWW-Authenticate`. O PATCH usa `merge-patch+json`, que já tem a semântica de "ausente não mexe". A OpenAPI é 3.0 ou 3.1, em JSON. `RateLimit-*` e `Idempotency-Key` são rascunhos do IETF e estão nos riscos.

**Versões:** a v3.71.0 foi usada pela Entrega 1 do `plano-consumo-medido.md`. Este plano saiu como v3.72.0 e v3.72.1; a etapa 3 passa a v3.73.1, porque a v3.73.0 entrou antes (12/12/2026).
