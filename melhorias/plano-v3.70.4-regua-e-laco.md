# Plano v3.70.4: a régua aceita o débito que ela mesma gravou, e o laço enxerga a repetição

> **Versão base:** v3.70.3 do `scrum-team-plugin`
> **Versão-alvo:** v3.70.4 (`PATCH`, branch `fix/v3.70.4` a partir de `develop`)
> **Congelamento D2:** é correção de entregas existentes (v3.69 e v3.70.1), não recurso novo. Cabe agora.
> **Origem:** relato do garden, sprint 9. A T-141 parou no portão, o G14 barrou a regravação da régua à mão e o run ficou repetindo a mesma ação até a pausa manual.
> **Data:** 11/12/2026

---

## 0. Roteiro de execução

### 0.1 Antes de começar (conferir, não presumir)

- [ ] `develop` atualizada com a v3.70.3 (8e331aa ou mais nova).
- [ ] No garden, ler o `result.md` da T-141 (`.team-project/quality/.../T-141/`) e anotar:
  - qual dimensão da **Q6** reprovou: complexidade, linhas da função ou parâmetros. O plano cobre a complexidade, que é a única que o sprint 0 grava como exceção (§2.1). Se for outra, avisar antes de seguir;
  - o texto exato do ciclo da **Q27** (`a ↔ b`).
- [ ] No garden, conferir o `baseline.json`: existe exceção `Q6` para o arquivo e `Q27` para o ciclo? Se existe, a §3.A sozinha destrava a T-141. Se não existe, a T-141 precisa do `-Debt` depois da entrega.
- [ ] No garden, conferir no `.team-project/next-history.jsonl` se as linhas da T-141 têm a mesma `key` e um `state` diferente em cada uma. É a prova da §2.2.

### 0.2 Passos

1. Escrever as mudanças A, B e C (§3), com os casos da suíte (§4).
2. Documentos (§5).
3. R18: `version` em `.claude-plugin/plugin.json`, o banner do `README.md` e a entrada no topo do `CHANGELOG.md`, os três em 3.70.4. Sem entrada no `process-changelog.md` (`PATCH`).
4. Suíte: `powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach` e depois `... -Wait '<pasta>'`. Passou com `0 falharam` e `FIM exit=0`, com o C3 incluído.
5. Commit e push só a pedido. O PR vai para `develop`.

---

## 1. O problema, em palavras simples

- A T-141 reprovou por problemas **antigos** do código (Q6 e Q27), em partes que ela não mudou.
- O sprint 0 já tinha registrado esses problemas antigos como débito aceito (são as 240 exceções da régua). Só que o portão **não lê** essas exceções para a Q6 e a Q27. Por isso o débito aceito voltou a reprovar.
- O QA tentou regravar a régua à mão. O G14 barrou, e estava certo: a régua só muda pelo portão aprovado, pelo fix ou pelo `quality.ps1 -Debt`. Mas a mensagem não disse isso, só "fora da lista operacional".
- O run deveria ter subido sozinho ao Arquiteto e ao PO depois de duas repetições (regra do laço, v3.70.1). Não subiu, porque cada medição grava arquivos novos com a hora, e o laço entendeu que "algo mudou".

## 2. Causas, no código

### 2.1 A régua grava exceções que o portão não lê

- O sprint 0 grava exceção para Q25, Q26, **Q6, Q1, Q27 e Q28** (`Get-QmViolations`, [quality-debt.ps1:72-97](../scripts/checks/quality-debt.ps1); `Add-QmAdequacyExceptions`, linha 374). O débito do portão (`Add-QmGateDebts`) cobre o mesmo conjunto (Q1, Q6, Q25–Q28).
- O portão (`Get-QmRows`, [quality-lib.ps1:515](../scripts/checks/quality-lib.ps1)) monta o mapa `$exc`, mas só o consulta na **Q25** (linha 553) e na **Q26** (linha 567). Q6 (598-606), Q27 (577-578), Q28 (582-583) e Q1 (589-590) olham só a régua base.
- A norma diz o contrário: "valor acima do limite aceito pelo PO entra na régua como exceção com o DT: a exceção permite o valor gravado e nada acima dele" ([implementation-principles.md:295](../standards/implementation-principles.md)). Vale para toda regra da régua, não só para Q25 e Q26.
- Chaves gravadas pelo sprint 0 (o `path` da exceção):

| Regra | `path` da exceção | `value` |
|---|---|---|
| Q6 | o arquivo | a maior complexidade de função dele |
| Q27 | o ciclo, `a ↔ b` | 1 |
| Q1 | a aresta, `origem → destino` | 1 |
| Q28 | a chave do par de clones | linhas do clone |

### 2.2 O laço não vê a repetição quando a ação mede

- O laço conta a mesma ação **com o mesmo retrato** ([lib.ps1:2258-2280](../scripts/checks/lib.ps1)). O retrato é o hash dos arquivos do `.team-project`, fora os voláteis.
- A v3.70.2 fez o `quality.ps1` gravar `.team-project/runs/<data>-quality-<pid>.json` a cada rodada. A pasta `runs/` não está nos voláteis ([lib.ps1:2251-2257](../scripts/checks/lib.ps1)).
- O `result.md`, o `growth.md` e o `measure.json` da medição levam a data e a hora (por exemplo, [quality-lib.ps1:690](../scripts/checks/quality-lib.ps1)).
- Resultado: a medição que reprova de novo, igual, muda o retrato. O laço nunca chega à 3ª vez. É a lacuna que o addendum da v3.70.3 deixou anotada ("rodou e falhou de novo").

### 2.3 O G14 barra sem dizer o caminho

- As quatro tentativas caíram na mensagem genérica ([pre-tool.ps1:1040-1042](../hooks/pre-tool.ps1)), que sugere `🔺 comando` (rota de comando de build e teste, que não serve aqui).

## 3. Mudanças

### A. O portão lê toda exceção da régua (`quality-lib.ps1`, `quality.ps1`)

1. `Get-QmRows`:
   - **Q6:** no teto de complexidade do arquivo, `$capC = max($capC, $exc["Q6|<arquivo>"])`. Linhas da função e parâmetros seguem só pela régua base (o sprint 0 não as grava como exceção).
   - **Q27:** o ciclo com `$exc["Q27|<ciclo>"]` não reprova. Comparar o ciclo pelos dois módulos em ordem fixa (`a ↔ b` e `b ↔ a` são o mesmo ciclo), na gravação e na leitura.
   - **Q1:** a aresta com `$exc["Q1|<aresta>"]` não reprova.
   - **Q28:** o par com `$exc["Q28|<chave>"]` não reprova, enquanto o clone não passar do `value`.
   - A linha "ok" diz quantos passaram por exceção, como a Q25 já faz com a régua: "· N na régua por exceção (DT)".
2. `quality.ps1 -Debt`: aceitar Q27, Q1 e Q28 sem `-Value` (vale 1 para Q27 e Q1). Q6 continua exigindo `-Value`. O `-Path` dessas regras é a chave da tabela da §2.1, não um arquivo.
3. O que **não** muda: a regra de que a régua só se grava pelo portão aprovado, pelo fix e pelo `-Debt`. O `-Init` segue recusando quando a régua existe.

### B. O laço enxerga a repetição (`lib.ps1`, `Get-NextLoopState` e `Test-NextLoopVolatile`)

1. `runs/` passa a ser volátil (o registro diz quem rodou, não o que mudou).
2. No hash dos `.md` e `.json` do retrato, tirar antes os carimbos: datas, horas, PIDs e "há N min" (as mesmas expressões do `Get-NextLoopKey`).
3. Conferir se outra pasta do `.team-project` gera nome de arquivo com hora a cada rodada (`verify/`, `accept/`, `gate/`). Se gerar e não for estado de verdade, vai para os voláteis no mesmo passo.
4. Efeito esperado: a medição que reprova igual conta como a mesma ação. Na 3ª, Arquiteto; na 4ª, PO; na 5ª, a porta única. A medição que muda o resultado (outro achado, outro número) zera a contagem, como hoje.

### C. O G14 diz o caminho da régua (`hooks/pre-tool.ps1`, `Test-G14`)

1. Antes da mensagem genérica: se o comando, ou o trecho recusado de um script do papel, cita `baseline.json`, `New-QmBaseline`, `Save-QmBaseline`, `Add-QmException`, `Add-QmAdequacyExceptions` ou carrega `quality-lib.ps1` / `quality-debt.ps1`, a recusa explica:
   > régua de qualidade mexida por fora. A régua só muda pelo portão aprovado, pelo fechamento do fix ou por `quality.ps1 -Debt DT-<n> -Rule Q<n> -Path <arquivo, módulo, ciclo ou aresta>`. Achado antigo, fora do diff da Task: registre como achado da régua; o PO decide o DT e o `-Debt` grava a exceção. Não regrave a régua.
2. Continua recusando (nada se libera). Só muda o texto.

## 4. Casos da suíte (`-Only 'v3\.70\.4'`)

**Conferências (`run-check-tests.ps1`):**
1. Q6 com exceção do arquivo: complexidade igual ao `value` passa; acima do `value` reprova.
2. Q27 com exceção do ciclo: passa; com o ciclo escrito na ordem inversa, passa também; ciclo novo reprova.
3. Q1 e Q28 com exceção: passam; aresta ou clone novo reprova.
4. A linha "ok" cita a contagem por exceção.
5. `-Debt -Rule Q27 -Path "a ↔ b"` sem `-Value` grava a exceção; `-Rule Q6` sem `-Value` sai com exit 2.
6. Laço: duas chamadas do `next` com a mesma ação e uma medição entre elas (registro novo em `runs/` e `result.md` só com outra hora). Na 3ª, o next manda o Arquiteto.
7. Laço: entre as chamadas o `validation.md` muda de conteúdo de verdade. A contagem zera.
8. Os casos da v3.70.1 seguem verdes.

**Guardas (`run-guard-tests.ps1`):**
9. Run ativo, QA carrega `quality-lib.ps1` e chama `New-QmBaseline` em comando direto: G14 recusa, com a mensagem da régua citando `-Debt`.
10. O mesmo de dentro de um script do papel no scratchpad: G14 recusa, com a mesma mensagem.
11. `Copy-Item` com destino `.team-project/quality/baseline.json`: recusa com a mensagem da régua.
12. `powershell -NoProfile -File "<plugin>/scripts/checks/quality.ps1" -Debt ...` segue passando.

## 5. Documentos

- `roles/scrum-master/process/impasse-matrix.md` §1d, **Laço**: o retrato tira `runs/` e os carimbos de hora; a frase "a R-B não os cobre" passa a valer só para a rodada cujo resultado muda.
- `standards/quality-measure.md` (linha 147): o `-Path` do `-Debt` aceita ciclo (Q27), aresta (Q1) e par de clones (Q28).
- `hooks/COVERAGE.md`, G14: a recusa da régua mexida por fora e o caminho que ela cita.
- `CHANGELOG.md`: entrada da 3.70.4 com as três correções e a origem (garden S9, T-141).

## 6. Fora deste plano (depois do congelamento D2)

- **Regravação autorizada da régua** (`quality.ps1 -Baseline -Refresh -Because <D-k>`), com a decisão registrada. É recurso novo.
- **Rota própria no `next`** para "o QA reprovou só por legado fora do diff": levar direto ao PO, sem esperar o laço. Com A e B, o laço já leva o caso ao PO na 4ª vez. Se o campo mostrar que é lento, vira entrega própria.

## 7. Prova de campo no garden

1. Atualizar o plugin para a 3.70.4 e tirar o run da pausa.
2. `quality.ps1 -Id T-141`:
   - com exceções Q6 e Q27 já gravadas no sprint 0: as duas linhas passam "por exceção" e a T-141 fecha;
   - sem elas: o QA registra o achado da régua, o PO decide o DT e `quality.ps1 -Debt` grava a exceção. Depois a T-141 fecha.
3. Se algo voltar a repetir, o `next-history.jsonl` mostra o mesmo `state` e o next chama o Arquiteto na 3ª vez, sem pausa manual.
4. Apagar o `regrava.ps1` do scratch da sessão. Ele não é mais necessário.
