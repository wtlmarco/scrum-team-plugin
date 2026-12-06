# Template — Adequação à régua (`.team-project/sprints/0/quality-adequacy.md`)

Os pacotes de trabalho que trazem o projeto existente para dentro da régua de qualidade (plano v3.69 §5.1.3), item **QUA-adequação** da frente `qualidade` do sprint 0 (v3.69.2). **Quem gera:** `${CLAUDE_PLUGIN_ROOT}/scripts/checks/quality.ps1 -Adequacy` — o `next` roda sozinho a partir da medida e do diagnóstico, e roda de novo quando a medida é mais nova. **Dono das colunas Revisada (un) e Motivo:** o Arquiteto — rodar de novo mantém a revisão de cada DT. O resto é do script. Ao lado fica o `quality-adequacy.json` (pacotes e violações), que o `close` lê para gravar as exceções da régua.

**As cinco ações, em ordem de dependência técnica:** 1 gate ausente · 2 rede de testes · 3 camadas e ciclos · 4 tamanho e complexidade · 5 duplicação. As ações 3–5 de um módulo dependem da 2 do mesmo módulo (sem ela, dos gates). A prioridade entre os DT é do PO, que não põe a ação 4 de um módulo antes da 2 do mesmo módulo.

**A estimativa:** a partida sai da tabela de esforço (`guards.json` → `quality.effort` sobrepõe a do plugin), com faixa de −30 % a +50 %. A conversão em tempo usa a linha **Valor da unidade** do `.team-project/README.md` §2a (`1 un = <n> h`). Sem a linha, a estimativa sai só em unidades.

```markdown
# Adequação à régua de qualidade — sprint 0

> Gerado por `quality.ps1 -Adequacy` em <data> a partir de `<medida>`. …

| DT | Ação | Regra | Módulo | Arquivos | Medida × limite | Ponto crítico | Depende de | Partida (un) | Faixa (un) | Revisada (un) | Motivo |
|---|---|---|---|---|---|---|---|---|---|---|---|
| DT-<n> | <1–5 · nome> | Q<n> | <módulo> | `<arquivo>` | <valor × limite> | #<posição> | DT-<n> | <un> | <min>–<max> | <un> | <motivo, obrigatório acima de 50 %> |

## Totais

Relação unidade → tempo: 1 un = <n> h (<fonte>, `.team-project/README.md` §2a **Valor da unidade**).

| Ação | DT | Partida (un) | Faixa (un) | Revisada (un) | Tempo (revisada, ou partida) |
|---|---|---|---|---|---|
| **Total** | **<n>** | **<un>** | **<min>–<max>** | **<un>** | **<h>** |
```

**Regras da revisão (Arquiteto):**

- Toda linha tem **Revisada (un)** preenchida — igual à partida quando concorda. A conferência `QUA-adequação` recusa linha com `<un>`.
- Revisada que se afasta mais de 50 % da partida, para cima ou para baixo, exige o **Motivo** (ex.: "módulo sem teste nenhum; a rede custa o dobro"). Sem motivo, a conferência recusa.
- O Arquiteto não reordena as ações nem junta DT de módulos diferentes; mudar o agrupamento é mudar a medida (`guards.json` → `quality`) e rodar de novo.
- Na review do sprint 0 o stakeholder escolhe a **estratégia**: `adequação` (sprint de adequação antes — recomendada), `reserva` (fatia de cada sprint, `quality.debtReserve`) ou `gates` (só a ação 1 agora). O `close -Strategy` grava a escolha e, para as ações 3–5, a exceção de cada DT no `baseline.json`; os DT entram no `## Débito técnico` do Product Backlog pelo PO.
