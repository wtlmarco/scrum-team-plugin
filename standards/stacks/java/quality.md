# Qualidade de Código — Perfil de Stack Java (JV-Q)

> **Nível 2** das regras verificáveis de [`../../implementation-principles.md`](../../implementation-principles.md) §7 (Q1–Q33) num back-end Java (Maven ou Gradle): a ferramenta e o comando que vão no `.team-project/guards.json`. Perfil **só de qualidade** (v3.69.3): o guia de escrita da stack ainda não existe; a estrutura segue o nível 1 (§2, os quatro anéis em pacotes).

## JV-Q1 Ferramenta por regra

| Regra (nível 1) | Ferramenta | Comando | **Ecossistema restrito** |
|---|---|---|---|
| Q11 cobertura ≥ 80 % por módulo | JaCoCo com regra de limite por pacote (`element = PACKAGE`, `LINE` ≥ 0.80) | `mvn verify` · `./gradlew jacocoTestCoverageVerification` | igual (o JaCoCo é o padrão do ecossistema) |
| Q1 regra de dependência | ArchUnit (teste JUnit) | `mvn test -Dtest=*Arquitetura*` | o teste de imports por pacote, em JUnit puro |
| Q7 lint e formatação | Checkstyle + PMD · Spotless (google-java-format) | `mvn checkstyle:check pmd:check spotless:check` | o `-Xlint:all -Werror` do compilador + `.editorconfig` |
| Q6 limites numéricos (§4.4) | PMD (`CyclomaticComplexity` 10, `NcssCount`, `ExcessiveParameterList` 4) | `pmd check -d src/main/java -R category/java/design.xml` | sem ferramenta: o QA confere na revisão (V13 "não aplicável" + substituto) |
| Q8 duplicação | CPD do PMD | `pmd cpd --language java --minimum-tokens 100 --dir src/main/java` | revisão de aderência do QA (V9) |
| Q9 TODO com ID · Q17 supressão justificada (`@SuppressWarnings` com comentário) | `quality.ps1` | — | igual |

## JV-Q2 `guards.json` de referência

```json
"verify": {
  "focused": "mvn -q test -Dtest={tests}", "build": "mvn -q -DskipTests package", "lint": "mvn -q checkstyle:check pmd:check",
  "suite": "mvn -q test", "coverage": "mvn -q verify", "timeoutMinutes": 9
},
"quality": {
  "coverage": "mvn -q verify", "coverageThreshold": 80,
  "lint": "mvn -q checkstyle:check pmd:check", "format": "mvn -q spotless:check",
  "architecture": "mvn -q test -Dtest=*Arquitetura*",
  "sourceRoots": ["src/main/java"],
  "measure": [
    { "tool": "sarif", "command": "pmd check -d src/main/java -R category/java/design.xml/CyclomaticComplexity,category/java/design.xml/NcssCount -f sarif -r {out} --no-fail-on-violation" },
    { "tool": "pmd-cpd", "command": "pmd cpd --language java --minimum-tokens 100 --dir src/main/java --format xml --no-fail-on-violation > {out}" },
    { "tool": "jdeps", "command": "mvn -q -DskipTests compile; jdeps -verbose:class -dotoutput {dir} target/classes" },
    { "tool": "openapi", "command": "mvn -q verify; Copy-Item -LiteralPath target/openapi.json -Destination {out}" }
  ]
}
```

- **`measure` (v3.69.3 — [`quality-measure.md`](../../quality-measure.md)):** o PMD grava o SARIF das regras de tamanho e complexidade (conversor `sarif`: o número vem da mensagem — "has a cyclomatic complexity of 14", "has a NCSS line count of 70"; a mensagem do `ExcessiveParameterList` não traz o número, e os parâmetros ficam com o QA; só o método **acima** do limite aparece, o que basta para Q6 e a régua). O CPD traz os clones (`pmd-cpd`; sem o percentual do projeto, a Q8 fica com o QA ou com o jscpd). O jdeps traz as arestas pelas classes compiladas (`jdeps`; Gradle: `build/classes/java/main`). Sem o jdeps, o plugin varre os `import` e resolve o pacote pela pasta (`com.app.vendas.Pedido` → `src/main/java/com/app/vendas/Pedido.java`).
- **Módulos:** da seção **Módulos** do SDD técnico (`03`), um por pacote de funcionalidade (`com.app.vendas`, `com.app.estoque`) ou por módulo do Maven/Gradle.

## JV-Q3 Ficha de Vinculação pré-preenchida

| # | Vinculação | Java |
|---|---|---|
| V1–V4 | Anéis | `<app>.dominio` · `<app>.aplicacao` (portas em `aplicacao.portas`) · `<app>.adaptadores` · `<app>.api` |
| V5 | Unidades implantáveis | o artefato do serviço (jar/war); módulos de teste não são implantáveis |
| V6 | Regra de dependência | JV-Q1, linha Q1 |
| V7 · V8 | Formatter · Linter | Spotless · Checkstyle + PMD |
| V9 | Duplicação | CPD |
| V10 | Runner por nível | JUnit 5 (unidade, arquitetura) · Testcontainers (integração) · cenários `accept.ps1` |
| V11–V12 | Cobertura e gate | JaCoCo por pacote, `LINE` ≥ 0.80 |
| V13 | Métricas | PMD (`CyclomaticComplexity`, `NcssCount`, `ExcessiveParameterList`) |
| V14 | CI | compile → lint → testes com cobertura → package → cenários |
| V15 | Exclusões de cobertura | gerados (MapStruct, Lombok, OpenAPI) e a classe `main` |
| V16 | Ponto de composição | a configuração do contêiner de injeção (Spring `@Configuration` ou a `main`) |
| V17 | Pipeline transversal | filtro HTTP (autenticação, correlação, log) |
| V18–V21 | Desempenho | latência p95 da operação de V18 e memória; ambiente = o de homologação |
| V22 | Render | não aplicável (sem interface) — ou o perfil da interface |
| V23 | Borda HTTP | springdoc-openapi (`springdoc-openapi-maven-plugin`, goal `generate` na fase `integration-test`, ou `generateOpenApiDocs` no Gradle) → `target/openapi.json`; teste da linha 33: `mvn -q verify -Dit.test=*CacheControl*` |

## JV-Q4 Borda HTTP (v3.72.1)

A regra é a [`implementation-api-design.md`](../../implementation-api-design.md). Por unidade com borda HTTP:

| Regra | Java | **Ecossistema restrito** |
|---|---|---|
| V23 · Q30 · Q31 OpenAPI gerada | springdoc-openapi (Spring) ou SmallRye OpenAPI (Quarkus), em JSON 3.x, gravado na build. A entrada `openapi` do `measure` (JV-Q2) lê esse arquivo para a Q30 e a Q31 | a OpenAPI mantida à mão + teste de contrato (V23 "não aplicável" com o substituto) |
| Q32 GET só despacha consulta | ArchUnit: `methods().that().areAnnotatedWith(GetMapping.class).should().beDeclaredInClassesThat().haveSimpleNameEndingWith("QueryController")`, e essas classes não dependem do despachante de comando | o teste de imports por pacote, com as consultas num pacote só |
| Q33 `no-store` em resposta autenticada | teste de integração (`MockMvc` ou `WebTestClient`) que confere `Cache-Control: no-store`; no Spring Security, `headers().cacheControl()` já liga o `no-store` | igual |
| API-6 erro | `ProblemDetail` do Spring 6 (`@RestControllerAdvice` com `ErrorResponseException`), `spring.mvc.problemdetails.enabled=true` | — |
| appsec §8 limite geral | Bucket4j (filtro com partição por usuário, chave ou IP) | o filtro do gateway |
