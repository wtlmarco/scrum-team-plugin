# Qualidade de Código — Perfil de Stack Python (PY-Q)

> **Nível 2** das regras verificáveis de [`../../implementation-principles.md`](../../implementation-principles.md) §7 (Q1–Q33) num serviço ou biblioteca Python: a ferramenta e o comando que vão no `.team-project/guards.json`. Perfil **só de qualidade** (v3.69.3): o guia de escrita da stack ainda não existe; a estrutura segue o nível 1 (§2, os quatro anéis em pacotes).

## PY-Q1 Ferramenta por regra

| Regra (nível 1) | Ferramenta | Comando | **Ecossistema restrito** |
|---|---|---|---|
| Q11 cobertura ≥ 80 % por módulo | pytest-cov (`--cov-fail-under=80`; por pacote com `coverage report` filtrado) | `pytest --cov=src --cov-fail-under=80` | `coverage` da biblioteca padrão do ecossistema, com o mesmo limite |
| Q1 regra de dependência | import-linter (contratos de camadas) | `lint-imports` | o teste de imports por pacote, em pytest puro |
| Q7 lint e formatação | ruff (lint) + ruff format (ou black) | `ruff check .` · `ruff format --check .` | `python -m pyflakes` + `.editorconfig` |
| Q6 limites numéricos (§4.4) | ruff: `C901` (complexidade 10), `PLR0913` (parâmetros 4), `PLR0915` | `ruff check --select C901,PLR0913,PLR0915 .` | sem ferramenta: o QA confere na revisão (V13 "não aplicável" + substituto) |
| Q8 duplicação | jscpd ou o CPD do PMD (`--language python`) | `npx jscpd src --format python` | revisão de aderência do QA (V9) |
| Tipos | mypy `--strict` (ou pyright) | `mypy src` | igual |
| Q9 TODO com ID · Q17 supressão justificada (`# noqa: X — motivo`) | `quality.ps1` | — | igual |

## PY-Q2 `guards.json` de referência

```json
"verify": {
  "focused": "pytest -q {tests}", "build": "python -m compileall -q src", "lint": "ruff check .",
  "suite": "pytest -q", "coverage": "pytest -q --cov=src --cov-fail-under=80", "timeoutMinutes": 9
},
"quality": {
  "coverage": "pytest -q --cov=src --cov-fail-under=80", "coverageThreshold": 80,
  "lint": "ruff check .", "format": "ruff format --check .", "architecture": "lint-imports",
  "sourceRoots": ["src"],
  "measure": [
    { "tool": "sarif", "command": "ruff check src --select C901,PLR0913 --config \"lint.mccabe.max-complexity = 10\" --config \"lint.pylint.max-args = 4\" --output-format sarif -o {out} --exit-zero" },
    { "tool": "jscpd", "command": "npx jscpd src --format python --reporters json --output {dir} --silent" },
    { "tool": "openapi", "command": "python -c \"import json; from app.main import app; print(json.dumps(app.openapi()))\" > {out}" }
  ]
}
```

- **`measure` (v3.69.3 — [`quality-measure.md`](../../quality-measure.md)):** o ruff grava o SARIF da complexidade e dos parâmetros (conversor `sarif`: "`calcular` is too complex (14 > 10)", "Too many arguments in function definition (6 > 4)"; só a função **acima** do limite aparece, o que basta para Q6 e a régua). O jscpd traz os clones e o percentual. As arestas vêm da varredura dos `import` e `from … import`, nativa para Python, com o módulo resolvido pela pasta (`app.vendas.pedido` → `src/app/vendas/pedido.py`).
- **Módulos:** da seção **Módulos** do SDD técnico (`03`), um por pacote de funcionalidade.

## PY-Q3 Ficha de Vinculação pré-preenchida

| # | Vinculação | Python |
|---|---|---|
| V1–V4 | Anéis | `app/dominio` · `app/aplicacao` (portas em `aplicacao/portas`) · `app/adaptadores` · `app/api` |
| V5 | Unidades implantáveis | o serviço (imagem ou pacote); testes e scripts não são implantáveis |
| V6 | Regra de dependência | PY-Q1, linha Q1 |
| V7 · V8 | Formatter · Linter | ruff format · ruff check |
| V9 | Duplicação | jscpd |
| V10 | Runner por nível | pytest (unidade, arquitetura, integração com contêiner) · cenários `accept.ps1` |
| V11–V12 | Cobertura e gate | pytest-cov, linhas ≥ 80 por pacote |
| V13 | Métricas | ruff `C901`, `PLR0913`, `PLR0915` |
| V14 | CI | lint → tipos → testes com cobertura → pacote → cenários |
| V15 | Exclusões de cobertura | `__main__.py` (composição), migrations geradas |
| V16 | Ponto de composição | a fábrica da aplicação (`create_app`) ou a `main` |
| V17 | Pipeline transversal | middleware HTTP (autenticação, correlação, log) |
| V18–V21 | Desempenho | latência p95 da operação de V18 e memória; ambiente = o de homologação |
| V22 | Render | não aplicável (sem interface) — ou o perfil da interface |
| V23 | Borda HTTP | FastAPI: `python -c "import json; from app.main import app; print(json.dumps(app.openapi()))" > openapi.json` · Django REST: `python manage.py spectacular --format openapi-json --file openapi.json`; teste da linha 33: `pytest -m cache_control` |

## PY-Q4 Borda HTTP (v3.72.1)

A regra é a [`implementation-api-design.md`](../../implementation-api-design.md). Por unidade com borda HTTP:

| Regra | Python | **Ecossistema restrito** |
|---|---|---|
| V23 · Q30 · Q31 OpenAPI gerada | FastAPI (`app.openapi()`) ou `drf-spectacular` (Django REST), em JSON 3.x, gravado na build. A entrada `openapi` do `measure` (PY-Q2; no Django REST, `python manage.py spectacular --format openapi-json --file {out}`) lê esse arquivo para a Q30 e a Q31 | a OpenAPI mantida à mão + teste de contrato (V23 "não aplicável" com o substituto) |
| Q32 GET só despacha consulta | as rotas de leitura num pacote só (`api.consultas`); o import-linter proíbe `api.consultas` → `aplicacao.comandos`, e um teste pytest percorre `app.routes` e confere que toda rota com `GET` tem o endpoint nesse pacote | o mesmo teste pytest, sem o import-linter |
| Q33 `no-store` em resposta autenticada | teste com `TestClient` (FastAPI) ou `APIClient` (DRF), marcado `cache_control`, que confere o cabeçalho; o `no-store` sai de um middleware do grupo autenticado | igual |
| API-6 erro | um tratador de exceção só (`app.exception_handler` ou `EXCEPTION_HANDLER` do DRF) devolvendo `application/problem+json` | — |
| appsec §8 limite geral | `slowapi` (FastAPI) ou o throttling do DRF, por usuário, chave ou IP | o limite do gateway |
