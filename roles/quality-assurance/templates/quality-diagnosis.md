# Template — Diagnóstico de qualidade (`.team-project/sprints/0/quality-diagnosis.md`)

O retrato do projeto existente diante da régua de qualidade (plano v3.69 §5.1.2), item **QUA-diagnóstico** da frente `qualidade` do sprint 0 (v3.69.2). **Quem gera:** `${CLAUDE_PLUGIN_ROOT}/scripts/checks/quality.ps1 -Diagnose`, pelo operator, a partir da medida do sprint 0 (`quality/<seg>/S0/measure.json`). **Dono das seções 1–4 e 6:** o script — rodar de novo reescreve. **Dono da seção 5 e do veredito:** o QA — ficam quando o script roda de novo.

O veredito ❌ (a medida não retrata o projeto: módulo errado, ferramenta mal configurada, pasta de terceiros medida) volta o item ao Arquiteto, que corrige `guards.json` → `quality` e mede de novo. A conferência `QUA-diagnóstico` exige as seis seções, a seção 5 preenchida e o veredito ✅ ou ⚠️.

```markdown
# Diagnóstico de qualidade — sprint 0

> Gerado por `quality.ps1 -Diagnose` em <data> (medida `<caminho>`; régua: <modo — motivo>). …

**Veredito do QA:** <✅ conforme ao que se mediu | ⚠️ com ressalva | ❌ a medida não retrata o projeto — data>

## 1. Resumo

| Regra | O que | Situação | Número / linha decisiva |
|---|---|---|---|
| Q<n> | <nome> | conforme · em desacordo · sem medida | <a linha da régua> |

## 2. Gates ausentes

- **Q<n>** · <gate> — <o que falta> (ação 1 da adequação)

## 3. Mapa por módulo

| Módulo | Arquivos | Linhas | Maior complexidade | Dependências | Ciclos | Clones acima do limite | Violações de camada | Arquivos acima do limite |
|---|---|---|---|---|---|---|---|---|

## 4. Pontos críticos

| # | Arquivo | Módulo | Violação | Tamanho | Mudanças (6 meses) | Peso |
|---|---|---|---|---|---|---|

## 5. O que ferramenta não mede (QA)

<Amostra das peças maiores e mais alteradas (seção 4): responsabilidade, regra de negócio fora do domínio, substituição e segregação de interface (standards/implementation-principles.md §4.8), nomes (§4.1). Um achado por linha, com arquivo:linha e a seção do standard.>

## 6. Sem medida

- Q<n> (<nome>): <por que não houve medida>
```

**Regras de preenchimento (QA):**

- A seção 5 é amostra, não auditoria: as peças do topo da seção 4, até o QA ter o retrato. Achado sem arquivo:linha não conta.
- O veredito julga a **medida**, não o projeto: ✅ quando os números retratam o código; ⚠️ quando retratam com ressalva escrita (ex.: um módulo pequeno sem cobertura separada); ❌ quando não retratam.
- O QA não estima nem prioriza: a estimativa é do Arquiteto (`quality-adequacy.md`) e a prioridade, do PO.
