# Guia de Implementação — Desenho de API HTTP

**Versão:** 1.0
**Data:** 2026-12-11
**Status:** Vigente
**Nível:** transversal — vale para qualquer stack com borda HTTP
**Escopo:** Agnóstico de produto

> Guia normativo, **agnóstico de produto**, para o **desenho e o contrato** de uma API HTTP/JSON: rotas, versão, verbos, idempotência, respostas, erro, coleções, JSON, cache, controller, log de acesso e documentação. Todas as regras são obrigatórias salvo decisão explícita em ADR.
>
> **A quem se aplica:** à unidade implantável com **borda HTTP** declarada no SDD técnico (`03`). Unidade sem borda HTTP (app sem backend próprio, biblioteca) registra "não aplicável — sem borda HTTP" na Ficha (V23, [`implementation-principles.md`](implementation-principles.md) §6). O cliente que consome uma API segue a API-8 ao serializar.
>
> **O que este guia não repete:** validação de entrada, CORS, rate limit, token e mass assignment estão no [`implementation-appsec-web-api.md`](implementation-appsec-web-api.md), e identidade, autorização e log de dado pessoal no [`implementation-security-lgpd-copyright.md`](implementation-security-lgpd-copyright.md) (tabela de remissões no fim). O **mecanismo** por stack fica no perfil (`stacks/<stack>/guide.md`); este guia diz o que precisa ser verdade.
>
> **Precedência:** onde o perfil de stack divergir deste guia, o guia vale; o perfil pode acrescentar obrigação, nunca afrouxar. **Leia a seção citada** (`API-<n>`), não o arquivo inteiro ([`README.md`](README.md), Identificadores).

---

## Sumário

API-1 Rotas · API-2 Versionamento · API-3 Verbos e semântica · API-4 Idempotência · API-5 Resposta de sucesso · API-6 Erro: formato único e tabela canônica · API-7 Coleções · API-8 Contrato JSON · API-9 Cache HTTP · API-10 Controller fino · API-11 Log de acesso e correlação · API-12 Documentação · Remissões · Adoção

---

### API-1 · Rotas

- O recurso é um substantivo **no plural** em **kebab-case**: `/v1/pedidos-de-compra/{id}`.
- **Não há verbo na URL.** Uma ação que não cabe em CRUD vira sub-recurso com POST: `POST /v1/pedidos/{id}/cancelamento`.
- O aninhamento vai até **dois níveis** (`/clientes/{id}/pedidos`). Mais fundo que isso, o recurso ganha rota própria com filtro.
- O identificador na rota é **opaco** (sem nome nem e-mail). Filtro, ordenação e paginação vão na query, nunca no caminho. Sem extensão (`.json`) e sem barra no fim.
- **Verifica:** Q31 confere o mecânico nos caminhos da OpenAPI (kebab-case, `/v<n>/`, aninhamento, extensão, barra final). **Plural e "sem verbo" são da frente 2 do QA**: dependem da língua, e uma lista de palavras erra ("status", "análise").

### API-2 · Versionamento

- A versão vai na URL (`/v1/`). **Mudança incompatível pede versão nova**: tirar ou renomear campo, rota ou valor de enum; mudar tipo, obrigatoriedade, formato de erro ou status de uma situação. Acrescentar campo opcional, rota ou valor de enum que o cliente tolera não pede.
- No máximo **duas versões vivas**. A que vai sair é avisada pelos cabeçalhos `Deprecation`, `Sunset` e `Link` (para a versão nova).
- **Verifica:** frente 2. Toda linha "Compatível? não" do Delta técnico tem uma versão nova no `05`.

### API-3 · Verbos e semântica

| Verbo | Uso | Seguro | Idempotente | Caso de uso |
|---|---|---|---|---|
| GET / HEAD | ler | sim | sim | **Consulta** |
| POST | criar ou disparar ação | não | não (ver API-4) | Comando |
| PUT | substituir inteiro | não | sim | Comando |
| PATCH | alterar em parte | não | declarado no `05` | Comando |
| DELETE | remover | não | sim (repetir dá 204 ou 404, decidido no `05`) | Comando |

- **GET nunca muda estado.** É a Q4 (consulta não escreve) vista da borda.
- **Verifica:** Q32, teste de arquitetura da stack: a ação de GET só despacha consulta, e a de escrita só despacha comando.

### API-4 · Idempotência

- O POST que cria ou cobra algo, marcado no `05` como "idempotente", aceita o cabeçalho `Idempotency-Key`. A repetição com a mesma chave, dentro da janela declarada no `05`, devolve a mesma resposta sem efeito novo. A mesma chave com corpo diferente dá 422.
- `Idempotency-Key` ainda é rascunho do IETF: o `05` registra a versão adotada.
- **Verifica:** frente 2, com um teste de integração que repete a chamada.

### API-5 · Resposta de sucesso

- **200** traz corpo. **201** traz `Location` e o recurso criado. **202** traz `Location` do acompanhamento. **204** não traz corpo.
- **Verifica:** frente 2 e Q30 (a OpenAPI declara o status de sucesso de cada operação, conferido contra o `05`).

### API-6 · Erro: formato único e tabela canônica

- **Um formato de erro** para a API inteira: **RFC 9457 (Problem Details)**, como `application/problem+json`. Campos `type`, `title`, `status`, `detail` e `instance`, mais duas extensões obrigatórias: `errors` (lista de `{ field, issue }`, presente no 400) e `traceId`. Nada de detalhe interno (appsec §11).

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

  O `type` é um URI estável por tipo de erro, com o catálogo no topo do `05`; sem tipo específico, `about:blank`. O `traceId` é o trace-id do W3C `traceparent` (API-11). **Projeto que já publicou outro formato** o mantém naquela versão por ADR; a troca só vem em versão nova (API-2).

- **Tabela canônica** (a única: o `05`, o appsec e os perfis remetem a ela):

  | Situação | Status |
  |---|---|
  | Entrada inválida (formato ou regra de campo, vinda do validador) | 400 |
  | Sem autenticação ou token inválido, com `WWW-Authenticate` | 401 |
  | Autenticado sem permissão | 403 |
  | Inexistente ou de outro escopo (não vaza existência) | 404 |
  | Verbo não suportado na rota, com `Allow` | 405 |
  | Conflito com o estado atual (duplicata) | 409 |
  | Versão desatualizada (`If-Match`) | 412 |
  | `Content-Type` do corpo não aceito | 415 |
  | Regra de negócio violada (exceção de domínio) | 422 |
  | Limite de requisições atingido, com `Retry-After` | 429 |
  | Erro inesperado | 500 |
  | Dependência fora do ar | 503 |

  Exemplos: e-mail sem `@` é 400; saldo insuficiente é 422; CPF já cadastrado é 409; duas pessoas editando o mesmo pedido é 412. **Erro de negócio nunca é 500.**
- **O erro é traduzido num ponto só** (middleware ou filtro global). Não há try/catch por ação (API-10).
- **Verifica:** frente 2 e Q30 (respostas de erro declaradas na OpenAPI).

### API-7 · Coleções

- **Toda listagem é paginada**, com limite padrão e máximo declarados uma vez no `05`. Sem declaração, **20** e **100**; pedido acima do máximo dá 400.
- **Padrão: offset**, com `page` (começa em 1) e `pageSize`. A resposta traz `items`, `page`, `pageSize` e `total`.
- **Cursor é obrigatório** em lista que cresce sem fim ou que o cliente percorre inteira (histórico, feed, sincronização), com `cursor` e `limit`. A resposta traz `items` e `nextCursor` (nulo no fim). O `05` marca quais listas são assim.
- Filtro e ordenação passam por uma **allow-list de campos**. Campo fora dela dá 400, nunca é ignorado em silêncio.
- **Verifica:** Q31 (a OpenAPI declara os parâmetros de paginação em toda operação que devolve lista) e frente 2.

### API-8 · Contrato JSON

- Nomes em **camelCase**. Datas em **ISO-8601 com fuso** (UTC na escrita). **Enum como texto.** **Dinheiro sem ponto flutuante** (decimal em texto ou inteiro em centavos, declarado no `05`). Identificador acima de 2^53 como texto.
- A diferença entre nulo e ausente é declarada: no PATCH, ausente significa "não mexe". O PATCH usa `application/merge-patch+json` (RFC 7396), que já tem essa semântica, salvo outro formato declarado no `05`.
- **Verifica:** frente 2, com um teste de serialização na stack.

### API-9 · Cache HTTP

- **Toda resposta declara `Cache-Control`.**
- Resposta **autenticada ou com dado pessoal** leva **`no-store`** (também controle de segurança: appsec §7).
- Recurso público e cacheável leva `max-age` e `ETag`; o GET condicional (`If-None-Match`) responde **304**.
- Escrita concorrente sobre o mesmo recurso, onde o `05` marca, usa `If-Match` e responde **412** quando a versão mudou (concorrência otimista).
- **Verifica:** Q33, teste de integração por unidade que confere `Cache-Control: no-store` numa resposta autenticada (o comando entra na Ficha, V23).

### API-10 · Controller fino

- A ação só faz isto: **lê o request → monta o comando ou a consulta → despacha → traduz o resultado em HTTP.**
- Na ação é **proibido**: injetar repositório, contexto de banco ou cliente HTTP; ter regra de negócio; ter try/catch (API-6); devolver entidade de domínio (nível 1 §3.1); montar DTO de saída à mão quando há mapeador.
- **Verifica:** caso 5 do teste de arquitetura (nível 1 §2.3: a borda não importa adaptadores fora da composição), linha 1 do Quadro. Os limites numéricos (Q6) pegam a ação gorda.

### API-11 · Log de acesso e correlação

- **Uma linha estruturada por requisição**: método, **template** da rota (não a URL com ids), status, duração, `traceId` e o identificador do usuário pseudonimizado.
- O **W3C `traceparent`** é propagado nas chamadas para fora; o `traceId` volta no corpo do erro (API-6).
- **Nunca se loga** corpo de requisição ou de resposta, `Authorization`, cookie, nem query com token (security-lgpd §10).
- **Verifica:** frente 2 e uma busca por padrão no diff (log de `Authorization`, de cookie ou do corpo).

### API-12 · Documentação

- O `05` é a **intenção** ("documentar não é gerar"). A **OpenAPI gerada pelo código** é o que existe. As duas são conferidas entre si.
- A OpenAPI é **3.0 ou 3.1, em JSON**. Cada operação declara o resumo, o esquema de entrada e de saída, **um exemplo**, as respostas de erro da API-6 e a **segurança** exigida.
- O arquivo é gerado em toda build e guardado como artefato. A **interface navegável** (Swagger UI, Scalar, Redoc) só existe **fora de produção**; abrir em produção, com ou sem login, exige decisão registrada no `03`.
- **Verifica:** Q30, rota da OpenAPI contra rota do `05`, nos dois sentidos.

---

## Remissões (sem regra nova)

| Critério | Onde está a regra |
|---|---|
| Validação de entrada | appsec §1 e a validação da stack |
| CORS | appsec §6 |
| Rate limit (429, `Retry-After`) | appsec §8 |
| Token | appsec §5 e security-lgpd §2–3 |
| Services, comandos e consultas | nível 1 §3 (CQRS) |
| Model (DTO × entidade, mass assignment) | nível 1 §3.1 e appsec §4 |

## Adoção

- **Endpoint novo ou alterado** segue API-1 a API-12. Desvio é reprovação (frente 2) ou falha da Q30/Q31.
- **Endpoint existente não tocado** não reprova a Task: vira débito (`DT`) pela régua (nível 1 §4.9).
- **Mudar o formato de erro ou o status de uma API publicada é mudança incompatível** (API-2): só com versão nova ou com ADR que mantenha o formato antigo naquela versão. A atualização do plugin nunca impõe a migração.
