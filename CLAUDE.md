# Repositório-fonte do plugin team

Este arquivo vale para quem trabalha **neste clone** do plugin. Os projetos que instalam o plugin não o leem.

## Testes

- A conferência é sempre o `run-all-tests.ps1`, que roda as duas suítes (conferências e guardas) em blocos paralelos, com prazo por caso, e desconta a suspensão da máquina:
  - **antes do commit e do PR:** `powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach` e depois `... -Wait '<pasta>'`. Passou quando o resumo mostra `0 falharam` e `FIM exit=0`;
  - **no dia a dia:** sem parâmetro (pula o nível lento), `-Changed` (só o que a mudança toca) ou `-Only '<regex>'`;
  - **só uma suíte:** `-Suites check` ou `-Suites guard`.
- Não rode `run-check-tests.ps1` nem `run-guard-tests.ps1` direto: eles recusam com exit 2. A forma direta, em série e sem prazo por caso, é só para depurar, com `$env:TEAM_SUITE_DIRECT = '1'`.
- O `-Full` também roda o C3 (`scripts/checks/release.ps1`), a conferência das regras do repositório (R17, R18, ps1-5.1 e ownership). Detalhes em [rituals/review-contract.md](rituals/review-contract.md).
