# Modelo — `05-api-model.md`

> **Dono:** Arquiteto · **Muda quando:** endpoint, contrato ou formato de erro · **Revisa:** QA (rota × documento)
> **Régua:** [`standards/implementation-api-design.md`](../../standards/implementation-api-design.md) (`API-1` a `API-12`, v3.72) — este documento declara o que lá fica "declarado no `05`".

É o contrato exposto ao mundo. Rota documentada que não existe é tão defeituosa quanto rota que existe e não está documentada.

## Estrutura

```markdown
# 05. Modelagem de APIs

## Convenções
- **Versão em vigor:** /v<n>/ · versão em saída: <nenhuma | /v<n-1>/ até <data>, com Deprecation e Sunset> (API-2)
- **Paginação:** offset (`page`, `pageSize`), padrão <20> e máximo <100>; listas com cursor: <quais, ou "nenhuma"> (API-7)
- **Dinheiro:** <decimal em texto | inteiro em centavos> (API-8)
- **OpenAPI gerada:** <onde fica o arquivo e o comando que a gera> · interface navegável só fora de produção (API-12)

## Contrato de erro
Problem Details (RFC 9457), `application/problem+json`, com as extensões `errors` (no 400) e `traceId` (API-6).

```json
{ "type": "https://<dominio>/erros/<slug>", "title": "<título>", "status": 400, "detail": "<o que houve>",
  "instance": "/v1/<recurso>", "errors": [ { "field": "<campo>", "issue": "<violação>" } ], "traceId": "<trace-id>" }
```

| Situação | `type` | Status |
|---|---|---|
| Entrada inválida | <slug> | 400 |
| Não autenticado | <slug> | 401 |
| Sem permissão | <slug> | 403 |
| Inexistente (ou de outro escopo) | <slug> | 404 |
| Conflito com o estado atual (duplicata) | <slug> | 409 |
| Versão desatualizada (`If-Match`) | <slug> | 412 |
| Regra de negócio violada | <slug> | 422 |

*(Os status são os da tabela canônica da API-6; aqui entram só os `type` do produto.)*

## <Área funcional>

```http
POST   /v1/<recursos>              # <o que faz>
GET    /v1/<recursos>/{id}         # <o que faz>
GET    /v1/<recursos>              # <o que faz — filtros e paginação>
PATCH  /v1/<recursos>/{id}         # <o que faz>
DELETE /v1/<recursos>/{id}         # <o que faz>
```

Exemplo — <operação>:

```json
{ "campo": "valor" }
```

**Autorização:** <permissão exigida por operação>
**Assíncrono:** <quais operações retornam 202 e como acompanhar o resultado>
**Idempotência · cache · concorrência:** <POST idempotente com `Idempotency-Key` (janela) · `Cache-Control` público com `ETag` · `If-Match`/412 — ou "nenhum"> (API-4, API-9)
**Requisitos atendidos:** <RF-nnn>

## <Próxima área funcional>
…
```

## Regras

- **Um contrato de erro para toda a API**, declarado uma vez no topo, no formato da API-6. Endpoint com formato próprio de erro é defeito. Projeto que já publicou outro formato o mantém naquela versão por ADR.
- **Recurso de outro escopo responde 404, não 403** — não vazar existência.
- **Operação assíncrona declara como acompanhar.** Retornar 202 sem dizer onde consultar o resultado deixa o cliente sem saída.
- **Cada área cita os requisitos que atende.** É o que permite rastrear do RF ao endpoint e vice-versa.
- **Autorização documentada por operação.** "Endpoint autenticado" não basta: qual permissão, e o que acontece sem ela.
- **Rotas só nos blocos ` ```http `.** É onde a conferência rota × OpenAPI (Q30) as lê.
- **Documentar não é gerar.** A OpenAPI gerada pelo código confere este documento, não o substitui (API-12).

## Falhas comuns

| Falha | Como detectar |
|---|---|
| Rota documentada e inexistente | Chamada retorna 404 — verificação mais barata da auditoria |
| Rota existente e não documentada | Aparece no diff e não no documento; scope creep silencioso |
| OpenAPI × `05` divergente | Rota, verbo ou status num e não no outro (Q30) |
| Endpoint sem autorização declarada | O dev não implementa a verificação, e ninguém percebe até a auditoria de segurança |
| Formato de erro divergente entre áreas | O cliente precisa tratar N formatos; cada área inventa o seu |
