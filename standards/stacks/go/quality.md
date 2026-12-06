# Qualidade de Código — Perfil de Stack Go (GO-Q)

> **Nível 2** das regras verificáveis de [`../../implementation-principles.md`](../../implementation-principles.md) §7 (Q1–Q29) num serviço Go: a ferramenta e o comando que vão no `.team-project/guards.json`. Perfil **só de qualidade** (v3.69.3): o guia de escrita da stack ainda não existe; a estrutura segue o nível 1 (§2, os quatro anéis em pacotes, `internal/` para o que não é público).

## GO-Q1 Ferramenta por regra

| Regra (nível 1) | Ferramenta | Comando | **Ecossistema restrito** |
|---|---|---|---|
| Q11 cobertura ≥ 80 % por módulo | `go test -cover` por pacote (limite conferido pelo script do projeto) | `go test ./... -coverprofile=cover.out` | igual (é da ferramenta padrão) |
| Q1 regra de dependência | depguard (no golangci-lint) ou go-arch-lint | `golangci-lint run` | o teste de imports por pacote (`go list -deps`) |
| Q7 lint e formatação | golangci-lint · gofmt | `golangci-lint run` · `gofmt -l .` | `go vet ./...` + `gofmt -l .` |
| Q6 limites numéricos (§4.4) | golangci-lint: `gocyclo` (10), `funlen` (50 linhas) | `golangci-lint run --enable gocyclo,funlen` | sem ferramenta: o QA confere na revisão (V13 "não aplicável" + substituto) |
| Q8 duplicação | jscpd ou o CPD do PMD (`--language go`) | `npx jscpd . --format go` | revisão de aderência do QA (V9) |
| Q9 TODO com ID · Q17 supressão justificada (`//nolint:x // motivo`) | `quality.ps1` | — | igual |

## GO-Q2 `guards.json` de referência

```json
"verify": {
  "focused": "go test {tests}", "build": "go build ./...", "lint": "golangci-lint run",
  "suite": "go test ./...", "coverage": "go test ./... -coverprofile=cover.out", "timeoutMinutes": 9
},
"quality": {
  "coverage": "go test ./... -coverprofile=cover.out", "coverageThreshold": 80,
  "lint": "golangci-lint run", "format": "gofmt -l .",
  "sourceRoots": ["internal", "cmd"],
  "measure": [
    { "tool": "sarif", "command": "golangci-lint run --enable-only gocyclo,funlen --issues-exit-code 0 --output.sarif.path {out}" },
    { "tool": "jscpd", "command": "npx jscpd internal cmd --format go --reporters json --output {dir} --silent" }
  ]
}
```

- **`measure` (v3.69.3 — [`quality-measure.md`](../../quality-measure.md)):** o golangci-lint (v2; na v1, `--out-format sarif > {out}`) grava o SARIF do `gocyclo` e do `funlen` (conversor `sarif`: "cyclomatic complexity 14 of func `calcular` is high (> 10)", "Function 'calcular' is too long (60 > 50)"; só a função **acima** do limite aparece, o que basta para Q6 e a régua). O jscpd traz os clones e o percentual. As arestas vêm da varredura dos `import`, nativa para Go: o caminho importado resolve pelo `module` do `go.mod` (o resto é a pasta do pacote); a biblioteca padrão e a de fora ficam fora.
- **Módulos:** da seção **Módulos** do SDD técnico (`03`), um por pacote de funcionalidade (`internal/vendas`, `internal/estoque`).

## GO-Q3 Ficha de Vinculação pré-preenchida

| # | Vinculação | Go |
|---|---|---|
| V1–V4 | Anéis | `internal/<mod>/dominio` · `internal/<mod>/aplicacao` (portas como interfaces aqui) · `internal/<mod>/adaptadores` · `cmd/` e `internal/api` |
| V5 | Unidades implantáveis | cada binário de `cmd/` |
| V6 | Regra de dependência | GO-Q1, linha Q1 |
| V7 · V8 | Formatter · Linter | gofmt · golangci-lint |
| V9 | Duplicação | jscpd |
| V10 | Runner por nível | `go test` (unidade, arquitetura, integração com contêiner) · cenários `accept.ps1` |
| V11–V12 | Cobertura e gate | `go test -cover` por pacote, ≥ 80 |
| V13 | Métricas | `gocyclo`, `funlen` |
| V14 | CI | `go vet` → lint → testes com cobertura → build → cenários |
| V15 | Exclusões de cobertura | `cmd/` (composição), código gerado (`*_gen.go`, protobuf) |
| V16 | Ponto de composição | a `main` de cada binário em `cmd/` |
| V17 | Pipeline transversal | middleware HTTP (autenticação, correlação, log) |
| V18–V21 | Desempenho | latência p95 da operação de V18 e memória; ambiente = o de homologação |
| V22 | Render | não aplicável (sem interface) — ou o perfil da interface |
