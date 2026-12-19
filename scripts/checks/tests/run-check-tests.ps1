# Testes das conferências C1 (close.ps1) e C2 (project.ps1): monta no temp um projeto falso com um sprint
# completo e confere o caminho feliz e as falhas. (O projeto falso é gerado aqui, e não versionado, para o plugin não carregar
# pastas .team-project/ — R31.)
# Não se roda direto: a suíte é rodada pelo run-all-tests.ps1 (-Full -Detach antes do PR; -Suites check para só esta), que a
# divide em blocos paralelos, põe prazo em cada caso e desconta a suspensão. v3.67.7: chamada direto, recusa (exit 2); a forma
# direta em série, só para depurar, é com TEAM_SUITE_DIRECT=1.

$ErrorActionPreference = 'Stop'
if (-not $env:TEAM_SUITE_RUNNER -and -not $env:TEAM_SUITE_DIRECT) {
    [Console]::Error.WriteLine("run-check-tests.ps1 não se roda direto — a conferência é o run-all-tests.ps1:`n  powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Full -Detach   (antes do PR; depois -Wait '<pasta>')`n  powershell -NoProfile -File scripts/checks/tests/run-all-tests.ps1 -Suites check   (só esta suíte)`nDireto, em série e sem prazo por caso, só para depurar: `$env:TEAM_SUITE_DIRECT = '1'")
    exit 2
}
$checks = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$e = @{ ok = [char]::ConvertFromUtf32(0x2705); build = [char]::ConvertFromUtf32(0x1F7E8); qa = [char]::ConvertFromUtf32(0x1F7EA)
        plan = [char]::ConvertFromUtf32(0x1F7E6); todo = [char]::ConvertFromUtf32(0x2B1C) }
$utf8 = New-Object System.Text.UTF8Encoding($false)

# v3.66.0: o .ps1 do repositório-fonte falso vai com BOM (o C3 confere ps1-5.1).
function Put-Bom([string]$Base, [string]$Rel, [string]$Text) { $q = Join-Path $Base $Rel; New-Item -ItemType Directory -Force (Split-Path $q) | Out-Null; [System.IO.File]::WriteAllText($q, $Text, (New-Object System.Text.UTF8Encoding($true))) }

function Put([string]$Base, [string]$Rel, [string]$Text) {
    $p = Join-Path $Base $Rel
    New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
    [System.IO.File]::WriteAllText($p, $Text, $utf8)
}

function New-Project([string]$Dir) {
    Put $Dir '.team-project/README.md' @"
# Contexto do Projeto — Teste

## 2. Situação atual

| | |
|---|---|
| **Sprint corrente** | **1** — exportar o resultado · quadro vivo: ``.team-project/sprints/1/sprint-backlog.md`` |

## 2a. Cadência — respondida pelo stakeholder no onboarding (R14)

| | |
|---|---|
| **Duração do sprint** | 1 semana |
| **Unidade de estimativa** | dia ideal |
| **Capacidade de dev** | 1 desenvolvedor |

## 4. Fontes da verdade

| Assunto | Onde |
|---|---|
| Requisitos | docs/sdd/02-requirements.md |

**Diretório de produto:** ``docs/``

## 7. Decisões pendentes do stakeholder

1. nenhuma
"@
    Put $Dir '.team-project/sprints/1/sprint-backlog.md' @"
# Sprint Backlog

## Sprint 1

### Pacote de abertura — o portão ③ deste sprint

| | |
|---|---|
| **Decisão do stakeholder (formulário — R22)** | aprovar |
| **Aprovado por** | Stakeholder |
| **Aprovado em** | 2026-09-01 |
| **Protótipo navegável do sprint** | prototype/sprint-1/index.html · **navegado em** 2026-09-01 · **fluxo ponta a ponta coberto:** exportar análise |
| **O que foi submetido** | Sprint Backlog + critérios + protótipo + planning.md |
| **Ajustes pedidos na aprovação** | nenhum |
| **``stories/`` congelado em** | 2026-09-01 |

---

## História H-014 — Exportar o resultado da análise (alta)

| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |
|---|---|---|---|---|---|---|---|---|
| $($e.qa) T-041 | Endpoint de exportação | 1 | dev | — | [``plan/T-041-export.md``](plan/T-041-export.md) | [``evidence/T-041.md``](evidence/T-041.md) | SC-014 (novo) | teste de integração |
| $($e.todo) T-041a | Variante | 1 | dev | T-041 | [``plan/T-041a-x.md``](plan/) | [``evidence/T-041a.md``](evidence/) | nenhum aplicável — refatoração interna | teste |

---

## Entradas fora da Planning

| Task | História | Por que entrou fora da Planning | O que saiu para caber | Data |
|---|---|---|---|---|

## Bloqueios e riscos abertos

| # | Task / História | Natureza | Degrau | Quem destrava | Desde |
|---|---|---|---|---|---|
| 1 | T-041a | dependência | par PO+Arquiteto desde 2026-09-02 | PO | 2026-09-02 |
"@
    Put $Dir '.team-project/sprints/1/stories/H-014.md' "# H-014`n"
    Put $Dir '.team-project/sprints/1/planning.md' @"
# Planning — Sprint 1

## 5. O que NÃO entrou

- nenhum — tudo o que veio da Review anterior entrou
"@
    Put $Dir '.team-project/sprints/1/plan/T-041-export.md' @"
# Plano de Implementação — T-041 Endpoint de exportação

## 3. Ambiente medido e comandos validados

| Pré-requisito | Comando de medição | Saída real (recortada) | Log bruto | Atende ao plano? |
|---|---|---|---|---|
| .NET 8 | dotnet --version | 8.0.401 | — | sim |

## 4. Passos, em ordem de execução

### Passo 1 — endpoint
- **Standard aplicável:** ```${CLAUDE_PLUGIN_ROOT}/standards/stacks/dotnet/guide.md`` §3 — contrato

## 9. Onde parar e perguntar
- **Pré-requisito ausente** — 🔺 GAP
"@
    Put $Dir '.team-project/sprints/1/evidence/T-041.md' @"
## T-041 — Endpoint de exportação — 2026-09-03

**Veredito:** $($e.ok)

### Cenários de teste — resultado por cenário mapeado (R30)

| SC-nnn | Tipo | Resultado | Forma | Evidência |
|---|---|---|---|---|
| SC-014 | novo | $($e.ok) | script | teste de integração |

### Comandos executados
``````
> dotnet test
Passed! - Failed: 0, Passed: 12
``````
**Relatório do ``operator``:** ``.team-project/operator/1/job1/report.md``

### Documentos vivos (R12)
**Estado:** atualizados
**Documentos:** mapa de código

### Escopo
**Fora do plano:** nada
"@
    Put $Dir '.team-project/operator/1/job1/report.md' "# report`nok`n"
    Put $Dir '.team-project/sprints/1/consumption.md' @"
# Consumo — Sprint 1

## Registro
| Data | Papel | Modelo | Comando | Task/História | Categoria | Unidade | Tokens | Duração | Nota |
|---|---|---|---|---|---|---|---|---|---|
| 2026-09-03 | qa | sonnet | ``/qa`` | T-041 | verificação | H-014 | 1000 | 01:00 | — |
| 2026-09-03 | operator | haiku | ``/qa`` | T-041 | verificação | H-014 | 500 | 00:30 | chamado por qa |
"@
    Put $Dir '.team-project/sprints/1/burndown.md' @"
# Burndown — Sprint 1

## Série

| Dia | Data | Evento | Est. restante | Tasks restantes |
|---|---|---|---|---|
| 0 | 2026-09-01 | pacote aprovado | 2 | 2 |
| 0 | 2026-09-01 10:00 | T-041 $($e.todo) → $($e.plan) | 2 | 2 |
| 1 | 2026-09-02 09:00 | T-041 $($e.plan) → $($e.build) | 2 | 2 |
| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |

## Registro de transições (R24)

| Task | De → Para | Quando | Por quem |
|---|---|---|---|
| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |
| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |
| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |
"@
}

# Grava o fechamento de T-041 no burndown.md: linha → ✅ no Registro e ponto na Série.
function Close-T041([string]$Dir) {
    $bd = Join-Path $Dir '.team-project/sprints/1/burndown.md'
    Edit-File $bd "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ("| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |`n| T-041 | $($e.qa) → $($e.ok) | 2026-09-04 | SM (``/sm close``) |")
    Edit-File $bd "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |" ("| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |`n| 3 | 2026-09-04 | T-041 $($e.qa) → $($e.ok) | 1 | 1 |")
}

$script:autoCmds = $true
function Invoke-Check([string]$Script, [string[]]$Arguments) {
    # v3.55.0 (regra 32): os planos dos casos antigos não têm "### Comandos da Task". Sem mudar cada um, o plano que o caso grava
    # ganha a seção "nenhum além da lista base" antes do plan.ps1 — os casos novos da regra 32 desligam isso ($script:autoCmds).
    if ($script:autoCmds -and $Script -eq 'plan.ps1') {
        $pi = [array]::IndexOf($Arguments, '-Plan'); $ri = [array]::IndexOf($Arguments, '-Root')
        if ($pi -ge 0 -and $ri -ge 0) {
            $pf = $Arguments[$pi + 1]; if (-not [System.IO.Path]::IsPathRooted($pf)) { $pf = Join-Path $Arguments[$ri + 1] $pf }
            if (Test-Path -LiteralPath $pf -PathType Leaf) {
                $pt = [System.IO.File]::ReadAllText($pf, $utf8)
                if ($pt -notmatch '(?m)^###\s+Comandos da Task') { [System.IO.File]::WriteAllText($pf, $pt.TrimEnd() + "`n`n### Comandos da Task`n- nenhum além da lista base`n", $utf8) }
            }
        }
    }
    $ErrorActionPreference = 'Continue'   # no 5.1, stderr de processo filho com 2>&1 viraria exceção
    $tl0 = Get-TimeoutMark
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $checks $Script) @Arguments 2>&1 | Out-String
    $code = $LASTEXITCODE
    # v3.64.1: a sentinela encerrou esta chamada pelo prazo — o caso falha dizendo isso, e a suíte segue.
    $tl1 = Get-TimeoutMark
    if ($tl1.Length -gt $tl0.Length) { $code = 124; $out += "`nTEMPO ESGOTADO (sentinela, $($env:TEAM_TEST_CHECK_TIMEOUT_S) s): $($tl1.Substring($tl0.Length).Trim())" }
    return @{ Code = $code; Out = $out }
}
function Get-TimeoutMark { if ($script:timeoutLog -and (Test-Path -LiteralPath $script:timeoutLog)) { return [System.IO.File]::ReadAllText($script:timeoutLog) }; return '' }

function Edit-File([string]$Path, [string]$From, [string]$To) {
    $t = [System.IO.File]::ReadAllText($Path, $utf8); [System.IO.File]::WriteAllText($Path, $t.Replace($From, $To), $utf8)
}

function Remove-Line([string]$Path, [string]$Line) {
    $t = [System.IO.File]::ReadAllText($Path, $utf8); [System.IO.File]::WriteAllText($Path, ($t -replace ([regex]::Escape($Line) + '\r?\n'), ''), $utf8)
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('team-checks-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
# v3.53.6: o registro da cota (status line) é global, no perfil — os testes apontam para um caminho no temp que não existe;
# quem testa a cota troca a variável no próprio caso. Nenhum teste grava em %USERPROFILE%\.claude.
$env:TEAM_QUOTA_LOG = Join-Path $tmp 'sem-cota/quota-log.jsonl'
# v3.63.2: a trava de aparelho é da máquina (%LOCALAPPDATA%\team-plugin\device-locks) e o serial padrão vem do adb — os testes
# usam uma pasta própria e um serial fixo: nenhum teste toca a trava real nem disputa o emulador de um projeto rodando.
$env:TEAM_DEVICE_LOCK_DIR = Join-Path $tmp 'device-locks'; $env:TEAM_TEST_DEVICE_SERIAL = 'emulator-teste'
# v3.64.0 (item 7): a máquina medida (CPU, emuladores, servidores do adb) também é fixa — nenhum teste depende do que roda de
# verdade na máquina; os casos do item 7 trocam a medida no próprio caso.
$env:TEAM_TEST_ADB_PORTS = '5037'; $env:TEAM_TEST_MACHINE_LOAD = '{"cpu":10,"emulators":[],"adbPorts":[5037],"others":[]}'; $env:TEAM_TEST_HEAVY_POLL_S = '1'
# v3.66.2 (item D): o pedido de máquina acordada vai a um arquivo do temp — sem compilar o acesso ao Windows a cada comando
# (Add-Type) e sem mexer na energia da máquina que roda a suíte. Os casos do item D leem esse arquivo.
$env:TEAM_TEST_KEEPAWAKE_LOG = Join-Path ([System.IO.Path]::GetTempPath()) ('team-keepawake-' + $PID + '.log')
# v3.64.1: prazo por chamada de script de um caso (TEAM_TEST_CHECK_TIMEOUT_S, padrão 240 s) — a sentinela encerra a árvore de
# quem passa dele e o caso falha com TEMPO ESGOTADO; antes, um verify preso segurou a suíte por 29 min.
if (-not $env:TEAM_TEST_CHECK_TIMEOUT_S) { $env:TEAM_TEST_CHECK_TIMEOUT_S = '240' }
New-Item -ItemType Directory -Force $tmp | Out-Null
$script:timeoutLog = Join-Path $tmp 'timeouts.log'
$script:watchdog = Start-Process powershell -WindowStyle Hidden -PassThru -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot 'check-watchdog.ps1'), '-Parent', $PID, '-TimeoutSec', $env:TEAM_TEST_CHECK_TIMEOUT_S, '-Log', $script:timeoutLog)
$rows = @(); $fail = 0
# v3.57.0: o tempo de cada caso (do Check anterior a este) entra na linha, e os mais lentos saem no fim — a suíte passou de ~570 s
# para ~1000 s sem que nenhum caso falhasse, e sem o tempo por caso não havia como achar de onde veio.
$script:lastT = [datetime]::UtcNow
function Check([string]$Name, $Result, [int]$Code, [string[]]$Expect) {
    $nowT = [datetime]::UtcNow; $seg = [int]($nowT - $script:lastT).TotalSeconds; $script:lastT = $nowT
    $ok = $Result.Code -eq $Code
    foreach ($x in $Expect) { if ($Result.Out -notmatch $x) { $ok = $false } }
    if (-not $ok) { $script:fail++; Write-Output "---- $Name (exit $($Result.Code))"; Write-Output $Result.Out }
    $script:rows += [pscustomobject]@{ Caso = $Name; Exit = $Result.Code; Ok = $(if ($ok) { 'ok' } else { 'FALHOU' }); Seg = $seg }
}

# v3.64.1: constantes e ajudantes que vários trechos usam ficam aqui, no preâmbulo — cada bloco da suíte roda sozinho
# (run-all-tests.ps1, em paralelo) e não pode depender de uma definição feita no meio de outro bloco.
$warn = [char]::ConvertFromUtf32(0x26A0); $x = [char]::ConvertFromUtf32(0x274C)
$ck = [char]::ConvertFromUtf32(0x2714)
# v3.66.1: as marcas da v3.63 (eram definidas no meio da suíte e amarravam 950 linhas num bloco só, que decidia a parede).
$ok63 = [char]::ConvertFromUtf32(0x2705); $fail63 = [char]::ConvertFromUtf32(0x274C)
$bdText = "# Quebra — Sprint 1`n`n## H-014 Exportar`n`n### Decisões comuns — H-014`n- ``export_job`` — tabela dos pedidos · T-041, T-041a`n`n### Ficha T-041a — Variante`n**Código a ler:**`n- ``src/a.ts:3`` — padrão a espelhar (``IExporter``)`n`n**Fontes:** ``docs/sdd/03-architecture.md`` §4 · ``standards/implementation-principles.md`` §2 · ``IExporter```n**Nomes comuns:** ``export_job```n**Arquivos previstos:** 2`n`n## H-020 Outra`n`n### Ficha T-099 — fora`n**Nomes comuns:** ``outro```n"
function New-FixBlock([string]$Dir) {
    Put $Dir 'docs/implementation/pending.md' "# GAPs`n`n## GAP-007 — exportação perde a última linha`n"
    Put $Dir '.team-project/fixes.md' @"
# Correções — trilha fix (R33)

## Correções
| F-ID | Data | Tipo | Relato (1 linha) | C1–C4 (PO) | Reproduzido (QA) | C5–C8 (Arq) | Bloco | Estado | Veredito | Promovida para | Reaberta em |
|---|---|---|---|---|---|---|---|---|---|---|---|
| F-001 | 2026-09-03 | defeito | exportação perde a última linha | ok | GAP-007 | ok | B-001 | em bloco | | | |
| F-002 | 2026-09-03 | ajuste | mensagem de erro do filtro | ok | n/a | ok | B-001 | em bloco | | | |
| F-003 | 2026-09-03 | defeito | ordem das colunas | ok | GAP-008 | C5 caiu | B-001 | promovida | | Product Backlog H-020 | |
| F-004 | 2026-09-03 | defeito | rodapé do relatório | ok | GAP-009 | | B-001 | devolvida | | devolvida — área distante | |
"@
    Put $Dir '.team-project/fixes/F-001.md' @"
# F-001 · exportação perde a última linha
**Tipo:** defeito · **Triada em:** 2026-09-03
**História do aceite:** H-014 + sprint 1 — ver pending.md
## Elegibilidade funcional
- C1 $ck · nenhum requisito novo
- C2 $ck · nenhuma tela nova
- C3 $ck · H-014 não está em voo
- C4 $ck · sem dado sensível
## Reprodução
**Entrada no pending.md:** GAP-007 · **Causa:** src/Export.cs:42
## Destino
**Bloco:** B-001 · **Estado:** em bloco
"@
    Put $Dir '.team-project/fixes/F-002.md' @"
# F-002 · mensagem de erro do filtro
**Tipo:** ajuste · **Triada em:** 2026-09-03
## Elegibilidade funcional
- C1 $ck · altera só RF-12
- C2 $ck · mensagem de campo existente
- C3 $ck · fora de História em voo
- C4 $ck · sem dado sensível
## Destino
**Bloco:** B-001 · **Estado:** em bloco
"@
    Put $Dir '.team-project/fixes/F-003.md' @"
# F-003 · ordem das colunas
**Tipo:** defeito · **Triada em:** 2026-09-03
## Destino
**Bloco:** B-001 · **Estado:** promovida
**Critério que caiu:** C5 — muda o contrato da API de exportação
"@
    $fsec = { param($id, $prod)
@"
## $id · correção
**Tipo:** defeito · **Ficha:** fixes/$id.md
### Elegibilidade técnica
- C5 $ck · sem contrato
- C6 $ck · 1 arquivo
- C7 $ck · sem dependência
- C8 $ck · causa localizada
### Arquivos
- produção: $prod
- teste: tests/${id}Tests.cs
### Revalidação
n/a — sem mudança
"@ }
    Put $Dir '.team-project/fixes/B-001/plan.md' ("# B-001 · mini-planos`n**Data:** 2026-09-03 10:00 · **Correções:** F-001, F-002, F-003`n`n" + (& $fsec 'F-001' '`src/Export Final.cs`') + "`n" + (& $fsec 'F-002' 'src/Filter.cs') + "`n## F-003 · ordem`n**Critério que caiu:** C5 — muda o contrato`n")
    $vsec = { param($id)
@"
## QA — $id correção — 2026-09-04
**Veredito:** $($e.ok)
**Commit:** n/a — sem git
### Teste de regressão
**Antes:** exit 1
> dotnet test --filter $id
Failed: 1
**Depois:** exit 0
> dotnet test --filter $id
Passed: 1
### Escopo
**Fora do plano:** nada
### Documentos vivos (R12)
**Estado:** atualizados
"@ }
    Put $Dir '.team-project/fixes/B-001/verdict.md' ("# B-001 · veredito`n**Trilha:** fix · **Executado em:** 2026-09-04 10:00`n`n" + (& $vsec 'F-001') + "`n" + (& $vsec 'F-002'))
}
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$e0 = $e
$gh63 = Join-Path $tmp 'gate-h.ps1'
[System.IO.File]::WriteAllText($gh63, @'
param([string]$Checks, [string]$Root)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1')
. (Join-Path $Checks 'gate.ps1')
$utf8 = New-Object System.Text.UTF8Encoding($false)
$n = '1'; $S = Join-Path $Root '.team-project/sprints/1'; $plugin = '${CLAUDE_PLUGIN_ROOT}/scripts/checks'; $todoMk = [char]::ConvertFromUtf32(0x2B1C)
$tasks = @(); if (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md')) { $tasks = @(Get-SprintTasks $S) }
function Out([string]$s) { foreach ($l in @(Convert-RunOutLine $s $script:LastAct)) { if ($l.StartsWith('PRÓXIMA AÇÃO:')) { $script:LastAct = $l }; [Console]::Out.WriteLine($l) } }
function Say([string]$s) { $hs = Get-HeldSayText; if ($hs) { if ($script:AskRouteHeld -and -not $script:AskRouteHeld.Shown) { Out '' }; $s = $hs }; [Console]::Out.WriteLine("PARA O STAKEHOLDER: $s") }
$script:LastAct = ''
function Get-AgentLine([string]$Role) { return "Agent: team:$Role" }
function Get-VerdictOf([string]$Path) { if (-not (Test-Path -LiteralPath $Path)) { return $null }; $ms = @([regex]::Matches((Read-Text $Path), '(?m)^\*\*Veredito[^*\r\n]*:\*\*(.*)$')); if (-not $ms.Count) { return '' }; $mk = Get-VerdictMark $ms[$ms.Count - 1].Groups[1].Value; if ($mk) { return $mk } else { return '' } }
function Test-PoDebt([string]$Path) { return $false }
function Add-RunLog { param($S, $n, $Item, $Decision, $Why, $Evidence) [Console]::Out.WriteLine("RUNLOG: $Item | $Decision") }
function Get-WatcherLine { return 'WATCHER-LINE' }
$script:NextLoopRoot = $Root   # v3.70.3: o auxiliar liga a R-B como o run.ps1 next (o portão real passa por ela)
Invoke-GateStep
'GATE-RETURNED'
'@, (New-Object System.Text.UTF8Encoding($true)))
$g63 = { param($pp) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $gh63 -Checks $checks -Root $pp 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$lib63 = { param($expr) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -Command ". '$(Join-Path $checks 'lib.ps1')'; $expr" 2>&1 | Out-String; $o.Trim() }

# ==== início dos casos ==== (run-all-tests.ps1 divide daqui até o fim em blocos independentes; o que vem antes é o preâmbulo de cada bloco)
# 1. Caminho feliz: nada falha.
$p = Join-Path $tmp 'feliz'; New-Project $p
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 feliz: exit 0, nenhuma regra falhou' $r 0 @('\| R7 \| ok', '\| R7-verify \| n-a', '\| R12 \| ok', '\| R1 \| ok', '\| R4 \| ok', '\| R8 \| ok', '\| R16 \| ok', '\| R20 \| ok', '\| R24 \| n-a', '\| R25 \| ok', '\| R26 \| ok', '\| R28 \| ok', '\| R30 \| ok')
if ($r.Out -match '\| falhou \|') { $fail++; Write-Output '---- feliz com falhou:'; Write-Output $r.Out }

# 2. -Post sem a linha → ✅ falha R24; com a linha, ok.
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'C1 -Post sem → ✅: R24 falhou' $r 0 @('\| R24 \| falhou')
Close-T041 $p
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'C1 -Post com → ✅ e burndown: R24 ok' $r 0 @('\| R24 \| ok.*4 transi')

# 2b. Sprint aberto antes da v3.44.1: Registro ainda no sprint-backlog.md → lido de lá.
$p = Join-Path $tmp 'r24legado'; New-Project $p; Close-T041 $p
$bdp = Join-Path $p '.team-project/sprints/1/burndown.md'; $sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$bdt = [System.IO.File]::ReadAllText($bdp, $utf8); $ix = $bdt.IndexOf('## Registro de transi')
[System.IO.File]::WriteAllText($bdp, $bdt.Substring(0, $ix), $utf8)
Edit-File $sbp '## Entradas fora da Planning' ($bdt.Substring($ix) + "`n## Entradas fora da Planning")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'C1 -Post com Registro no sprint-backlog (legado): R24 ok' $r 0 @('\| R24 \| ok', '\| R20 \| ok.*2026-09-01 ≤ 1ª entrada em construção 2026-09-02')

# 2c. Série sem a linha de uma transição (burndown parado) → R24 falhou.
$p = Join-Path $tmp 'r24serie'; New-Project $p; Close-T041 $p
Remove-Line (Join-Path $p '.team-project/sprints/1/burndown.md') "| 1 | 2026-09-02 09:00 | T-041 $($e.plan) → $($e.build) | 2 | 2 |"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'C1 -Post com a Série parada: R24 falhou' $r 0 @('\| R24 \| falhou.*Série com 3 linha.*4 transi')

# 2d. Registro sem → 🟨 (marcador não acompanhado) → R24 falhou.
$p = Join-Path $tmp 'r24marcador'; New-Project $p; Close-T041 $p
Remove-Line (Join-Path $p '.team-project/sprints/1/burndown.md') "| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |"
Remove-Line (Join-Path $p '.team-project/sprints/1/burndown.md') "| 1 | 2026-09-02 09:00 | T-041 $($e.plan) → $($e.build) | 2 | 2 |"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'C1 -Post sem → 🟨 no Registro: R24 falhou' $r 0 @('\| R24 \| falhou.*marcador não acompanhado')

# 3. R12 pendentes → exit 1 (bloqueia).
$p = Join-Path $tmp 'r12'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Estado:** atualizados' '**Estado:** pendentes'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R12 pendentes: exit 1' $r 1 @('\| R12 \| falhou', 'Não fecha')

# 4. Veredito ⚠ → R7 falha, exit 1.
$p = Join-Path $tmp 'r7'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') ("**Veredito:** " + $e.ok) ("**Veredito:** " + [char]::ConvertFromUtf32(0x26A0))
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 veredito ⚠: R7 falhou, exit 1' $r 1 @('\| R7 \| falhou')

# 4b. Veredito ✅ com o histórico das rodadas na mesma linha → R7 ok (o primeiro marcador decide); ⚠ antes do ✅ → falha.
$p = Join-Path $tmp 'r7hist'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') ("**Veredito:** " + $e.ok) ("**Veredito:** " + $e.ok + " Aprovado na 3ª rodada (antes $warn e $x)")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 ✅ com histórico na linha: R7 ok, exit 0' $r 0 @('\| R7 \| ok')
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') ("**Veredito:** " + $e.ok + " Aprovado") ("**Veredito:** " + $warn + " ressalva; ia para " + $e.ok)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 ⚠ antes do ✅: R7 falhou, exit 1' $r 1 @('\| R7 \| falhou', 'primeiro marcador')

# 4c. Fora do plano com desvio aceito e data → R4 ok; sem data → falha. Pasta operator/sprint-1 → R28 aponta o nome.
$p = Join-Path $tmp 'r4aceito'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Fora do plano:** nada' "**Fora do plano:** ci.yml:6-7 (2 linhas de comentário)`n**Desvio aceito:** 2026-09-04 — stakeholder (formulário) — sprint-backlog.md bloqueio 14"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 desvio aceito com data: R4 ok' $r 0 @('\| R4 \| ok', 'desvio aceito em 2026-09-04')
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Desvio aceito:** 2026-09-04 — stakeholder' '**Desvio aceito:** pendente — stakeholder'
Put $p '.team-project/operator/sprint-1/arc-job/report.md' "# report`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 desvio sem data: R4 falhou; operator/sprint-1: R28 aponta' $r 0 @('\| R4 \| falhou', 'sem \*\*Desvio aceito:\*\* com data', 'pasta fora do padrão: operator/sprint-1/')

# 5. Fora do plano com arquivo, cenário sem resultado, operator sem linha de consumo, construção antes do pacote.
$p = Join-Path $tmp 'varios'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Fora do plano:** nada' '**Fora do plano:** src/Extra.cs'
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') 'SC-014 (novo)' 'SC-014 (novo), SC-020 (regressivo)'
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-09-05 |'
Put $p '.team-project/operator/1/T-041-cobertura/report.md' "# report 2`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 falhas não bloqueantes: exit 0' $r 0 @('\| R4 \| falhou.*src/Extra.cs', '\| R30 \| falhou.*SC-020', '\| R28 \| falhou.*2 report.*1 linha', '\| R20 \| falhou')

# 5b. R28 por Task (v3.45): job de outra Task sem linha no consumo não reprova T-041; job sem Task no nome e não citado não conta.
$p = Join-Path $tmp 'r28task'; New-Project $p
Put $p '.team-project/operator/1/T-099/report.md' "# report de outra Task`n"
Put $p '.team-project/operator/1/avulso/report.md' "# job sem Task no nome`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R28 por Task: outra Task divergente não reprova' $r 0 @('\| R28 \| ok.*T-041: 1 report')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041a', '-Root', $p)
Check 'C1 R28 Task sem operator: ok (sem evidência, R7 barra: exit 1)' $r 1 @('\| R28 \| ok.*T-041a sem job do operator')

# 5c. consumption.ps1 (v3.45): linhas medidas do usage.jsonl entram no Registro, a manual fica, os Totais se refazem; rodar de novo não duplica.
$p = Join-Path $tmp 'consumo'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/consumption.md') '| 2026-09-03 | operator | haiku' "| 2026-09-03 | sessão | vários | ``/usage`` | n/a | cerimônia | sprint-1 | x | 1h | linha de sessão |`n| 2026-09-03 | operator | haiku"
Put $p '.team-project/sprints/1/consumption.md' ((Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/consumption.md')) + "`n## Totais do sprint (derivado)`n`n| Papel | Modelo | Σ tokens | Nº de invocações | Duração total |`n|---|---|---|---|---|`n| x | y | 0 | 0 | 00:00 |`n")
$dst = '.team-project/sprints/1/consumption.md'
Put $p '.team-project/usage.jsonl' (@(
    ('{"agent_id":"d1","role":"developer","description":"dev T-041","round":1,"work":"T-041","model":"claude-haiku-4-5","start":"2026-09-03T10:00:00","duration_s":125,"calls":10,"processed":300000,"final_context":50000,"cache_read":250000,"output":4000,"first_context":15000,"peak_context":50000,"children":["o1"],"dest":"' + $dst + '","dest_note":""}'),
    ('{"agent_id":"o1","role":"operator","description":"suite","round":1,"work":"T-041","model":"claude-haiku-4-5","start":"2026-09-03T10:01:00","duration_s":60,"calls":3,"processed":40000,"final_context":12000,"cache_read":30000,"output":500,"first_context":9000,"peak_context":12000,"children":[],"dest":"' + $dst + '","dest_note":""}'),
    ('{"agent_id":"d1","role":"developer","description":"dev T-041","round":2,"work":"T-041","model":"claude-haiku-4-5","start":"2026-09-03T12:00:00","duration_s":60,"calls":5,"processed":100000,"final_context":60000,"cache_read":90000,"output":1000,"first_context":50000,"peak_context":60000,"children":[],"dest":"' + $dst + '","dest_note":""}')
) -join "`n")
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst))
Check 'Consumo: medidas entram, manual e sessão ficam, sem duplicar' $r 0 @('3 linha\(s\) medida\(s\), 3 mantida', 'operator \| haiku 4\.5 \| `Agent` · suite \| T-041 \| verificação \| H-014 \| 40.000', 'chamado por dev; medido: o1#1', '\| dev \| haiku 4\.5 .*\| retrabalho \| H-014 \| 100.000', '\| operator ← dev \| haiku 4\.5 \| 40.000 \| 1 \| 1 ', '\| operator ← qa \| haiku \| não medido — só notificação \| 1 \| 1 \| 00:30 \| 500 \|', 'linha de sessão', '\*Contagem R28 \(derivada, v3\.65\.14\): \d+ report\(s\) em `operator/1/` × 2 rodada\(s\) do operator chamadas por papel', '^(?![\s\S]*Contagem R28[\s\S]*Contagem R28)')
if (([regex]::Matches($r.Out, 'medido: d1#1')).Count -ne 1) { $fail++; Write-Output '---- consumo duplicou a linha medida' }
# v3.49: Totais separam instâncias (agentes distintos) de rodadas — o dev d1 tem 2 rodadas e 1 instância — e o modelo vem com a versão.
Check 'Consumo: Totais com instâncias × rodadas e modelo com versão (v3.49)' $r 0 @('\| Papel \| Modelo \| Σ tokens processados \| Instâncias \| Rodadas \|', '\| dev \| haiku 4\.5 \| 400.000 \| 1 \| 2 \|')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 depois do consumo medido: R28 conta a linha do operator da Task' $r 0 @('\| R28 \| falhou.*1 report.*2 linha')
Put $p '.team-project/sprints/1/retrospective.md' "# Retro`n"
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
Check 'Consumo: sprint fechado não recebe linha' $r 0 @('está fechado')

# 5c'. consumption.ps1 (v3.49): operator sem o filho na linha do pai — o chamador sai pelo horário, na mesma Task.
$p = Join-Path $tmp 'consumo-horario'; New-Project $p
$dst = '.team-project/sprints/1/consumption.md'
Put $p $dst ((Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst)) + "`n## Totais do sprint (derivado)`n`n| a | b |`n|---|---|`n| x | y |`n")
Put $p '.team-project/usage.jsonl' (@(
    ('{"agent_id":"q1","role":"quality-assurance","description":"qa T-041","round":1,"work":"T-041","model":"claude-sonnet-5-5","start":"2026-09-03T10:00:00","duration_s":600,"calls":10,"processed":200000,"final_context":50000,"cache_read":150000,"output":4000,"first_context":15000,"peak_context":50000,"children":[],"dest":"' + $dst + '","dest_note":""}'),
    ('{"agent_id":"o9","role":"operator","description":"cenarios","round":1,"work":"T-041","model":"claude-haiku-5-5","start":"2026-09-03T10:04:00","duration_s":60,"calls":3,"processed":40000,"final_context":12000,"cache_read":30000,"output":500,"first_context":9000,"peak_context":12000,"children":[],"dest":"' + $dst + '","dest_note":""}')
) -join "`n")
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst))
Check 'Consumo: operator sem filho no pai ganha o chamador pelo horário (v3.49)' $r 0 @('chamado por qa \(pelo horário\); medido: o9#1', '\| operator ← qa \| haiku 5\.5 \| 40.000 \| 1 \| 1 ')

# 5c''. consumption.ps1 -Session (v3.49): a sessão principal medida pelo transcript que a G16 grava em cada linha;
# uuid repetido (linha regravada antes de compactação) não conta; sem -Session a linha medida fica.
$p = Join-Path $tmp 'consumo-sessao'; New-Project $p
Put $p $dst ((Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst)) + "`n## Totais do sprint (derivado)`n`n| a | b |`n|---|---|`n| x | y |`n")
$sess = Join-Path $p 'sess-abcdef12.jsonl'
Put $p 'sess-abcdef12.jsonl' (@(
    '{"type":"assistant","uuid":"u1","timestamp":"2026-09-03T09:00:00Z","message":{"id":"x0","model":"claude-sonnet-5-5","usage":{"input_tokens":1,"cache_creation_input_tokens":1,"cache_read_input_tokens":1,"output_tokens":1}}}',
    '{"type":"assistant","uuid":"u2","timestamp":"2026-09-03T13:05:00Z","message":{"id":"s1","model":"claude-sonnet-5-5","usage":{"input_tokens":10,"cache_creation_input_tokens":1000,"cache_read_input_tokens":4000,"output_tokens":90}}}',
    '{"type":"assistant","uuid":"u3","timestamp":"2026-09-03T13:20:00Z","message":{"id":"s2","model":"claude-sonnet-5-5","usage":{"input_tokens":10,"cache_creation_input_tokens":100,"cache_read_input_tokens":5000,"output_tokens":90}}}',
    '{"type":"assistant","uuid":"u3","timestamp":"2026-09-03T13:20:00Z","message":{"id":"s2","model":"claude-sonnet-5-5","usage":{"input_tokens":10,"cache_creation_input_tokens":100,"cache_read_input_tokens":5000,"output_tokens":90}}}'
) -join "`n")
$sj = ($sess -replace '\\', '\\')
Put $p '.team-project/usage.jsonl' ('{"agent_id":"q1","role":"quality-assurance","description":"qa T-041","round":1,"work":"T-041","model":"claude-sonnet-5-5","start":"' + ([datetime]'2026-09-03T13:00:00Z').ToString('yyyy-MM-ddTHH:mm:ss') + '","duration_s":600,"calls":10,"processed":200000,"final_context":50000,"cache_read":150000,"output":4000,"first_context":15000,"peak_context":50000,"children":[],"dest":"' + $dst + '","dest_note":"","session_transcript":"' + $sj + '"}')
$r = Invoke-Check 'consumption.ps1' @('-Root', $p, '-Session')
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst))
Check 'Consumo -Session: a sessão principal vira linha medida e entra nos Totais (v3.49)' $r 0 @('\| sessão \| sonnet 5\.5 \| `sessão principal` \| n/a \| cerimônia \| sprint-1 \| 10.300 \|', 'medido: sessão sess-abc; 2 chamada\(s\)', '\| sessão principal \| sonnet 5\.5 \| 10.300 \| 1 \| 1 \|')
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p $dst))
Check 'Consumo sem -Session mantém a linha da sessão já medida' $r 0 @('medido: sessão sess-abc', '\| sessão principal \| sonnet 5\.5 \| 10.300 \|')
if (([regex]::Matches($r.Out, 'medido: sessão sess-abc')).Count -ne 1) { $fail++; Write-Output '---- consumo duplicou a linha da sessão' }

# 5c''''. bench-answer.ps1 (v3.50.1): sem AskUserQuestion (claude -p) a sessão consulta o dossiê pela mesma lógica da G18.
$p = Join-Path $tmp 'bench-answer'; New-Project $p
$r = Invoke-Check 'bench-answer.ps1' @('-Question', 'Aprova o pacote?', '-Options', 'Aprovar|Pedir mais contexto', '-Root', $p)
Check 'bench-answer.ps1: sem bench a pergunta é do stakeholder' $r 2 @('modo benchmark desligado')
Set-Content -LiteralPath (Join-Path $p 'bench-answers.json') '{ "respostas": [ { "tema": "Portões", "match": "(?i)pacote", "pick": "(?i)^aprovar" } ] }' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $p '.team-project/guards.json') '{ "bench": { "arm": "P0-r1", "answers": "bench-answers.json" } }' -Encoding UTF8
$r = Invoke-Check 'bench-answer.ps1' @('-Question', 'Aprova o pacote?', '-Options', 'Reprovar|Aprovar|Pedir mais contexto', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/benchmark/P0-r1/questions.log'))
Check 'bench-answer.ps1: o dossiê responde e a pergunta vai ao questions.log' $r 0 @('\[bench\] resposta do stakeholder: Aprovar', '\| dossie \| Aprova o pacote\? \| Aprovar')
$r = Invoke-Check 'bench-answer.ps1' @('-Question', 'Qual lib?', '-Options', 'A|B (Recomendado)|Pedir mais contexto', '-Root', $p)
Check 'bench-answer.ps1: fora do dossiê vale a recomendada' $r 0 @('stakeholder: B \(Recomendado\)')

# 5c'''. mark.ps1 (v3.49): a transição numa chamada — quadro, Série (estimativa inalterada) e Registro; o ✅ é do close.
$p = Join-Path $tmp 'marcador'; New-Project $p
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'plan', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/sprint-backlog.md')) + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/burndown.md'))
Check 'mark.ps1: quadro, Série e Registro numa chamada' $r 0 @("mark: T-041a $($e.todo) → $($e.plan)", "\| $($e.plan) T-041a \| Variante", "\| T-041a $($e.todo) → $($e.plan) · dev \| 2 \| 2 \|", "\| T-041a \| $($e.todo) → $($e.plan) \| [\d-]+ [\d:]+ \| dev · sessão \(``mark\.ps1``\) \|")
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'plan', '-Root', $p)
Check 'mark.ps1: Task já no marcador pedido não grava' $r 2 @('já está')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'done', '-Root', $p)
Check 'mark.ps1: o ✅ é do close.ps1 -Apply' $r 2 @('close\.ps1 -Apply')
$bd = Join-Path $p '.team-project/sprints/1/burndown.md'
Edit-File $bd '| Dia | Data | Evento | Est. restante | Tasks restantes |' "| Dia | Data | Evento | Est. restante | Tasks restantes | $($e.todo) | $($e.plan) | $($e.build) | $($e.qa) | $($e.ok) | $([char]::ConvertFromUtf32(0x1F534)) |"
Edit-File $bd '|---|---|---|---|---|' '|---|---|---|---|---|---|---|---|---|---|---|'
Edit-File $bd "| T-041a $($e.todo) → $($e.plan) · dev | 2 | 2 |" "| T-041a $($e.todo) → $($e.plan) · dev | 2 | 2 | 0 | 1 | 0 | 1 | 0 | 0 |"
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'build', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 $bd)
Check 'mark.ps1: a composição recontada na Série' $r 0 @("\| T-041a $($e.plan) → $($e.build) · dev \| 2 \| 2 \| 0 \| 0 \| 1 \| 1 \| 0 \| 0 \|")
# v3.52.1 (garden item 15): a Série e o Registro apontam a última rodada medida da Task (usage.jsonl).
Put $p '.team-project/usage.jsonl' ('{"ts":"2026-09-02T10:05:00","agent_id":"arcabc123456","role":"architect","model":"claude-opus-5-5","work":"T-041a","works":["T-041a"]}' + "`n" + '{"ts":"2026-09-02T10:40:00","agent_id":"dev9876543210","role":"developer","model":"claude-haiku-5-5","work":"T-041a","works":["T-041a"]}' + "`n" + '{"ts":"2026-09-02T10:50:00","agent_id":"outra0000000","role":"developer","model":"claude-haiku-5-5","work":"T-099","works":["T-099"]}' + "`n")
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'qa', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 $bd)
Check 'mark.ps1: a transição aponta a última rodada da Task (papel · agente · hora), não a de outra Task (garden 15)' $r 0 @("T-041a $($e.build) → $($e.qa) · QA ← developer dev98765 10:40", "após a rodada developer dev98765 10:40")

# 5c''''. dispatch.ps1 (v3.49): .active-task em JSON, marcador, modelo do models.json, primeiro plano no benchmark, -Clear.
$p = Join-Path $tmp 'disparo'; New-Project $p
Put $p '.team-project/sprints/1/plan/T-041a-x.md' '# Plano'
$r = Invoke-Check 'dispatch.ps1' @('-Role', 'dev', '-Id', 'T-041a', '-Plan', '.team-project/sprints/1/plan/T-041a-x.md', '-Mark', 'build', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/.active-task'))
Check 'dispatch.ps1: .active-task em JSON, marcador e parâmetros do Agent' $r 0 @('\{"trilha":"sprint","id":"T-041a","plano":".team-project/sprints/1/plan/T-041a-x.md"\}', "mark: T-041a $($e.todo) → $($e.build)", 'subagent_type "team:developer" · model omitido — vale o do agente \(haiku\)', 'dispare e encerre o turno; o aviso traz a volta')
Put $p '.team-project/models.json' '{ "developer": "sonnet" }'
Put $p '.team-project/guards.json' '{ "bench": { "arm": "t", "answers": "x.json", "foreground": true } }'
$r = Invoke-Check 'dispatch.ps1' @('-Role', 'qa', '-Id', 'T-041a', '-Root', $p)
Check 'dispatch.ps1: papel sem escopo de escrita, sem run_in_background (v3.52.2, C1)' $r 0 @('subagent_type "team:quality-assurance"', 'dispare e encerre o turno; o aviso traz a volta')
if (Test-Path -LiteralPath (Join-Path $p '.team-project/.active-task')) { } else { $fail++; Write-Output '---- dispatch do QA apagou o .active-task do dev' }
$r = Invoke-Check 'dispatch.ps1' @('-Role', 'developer', '-Id', 'T-041a', '-Plan', '.team-project/sprints/1/plan/T-041a-x.md', '-Root', $p)
Check 'dispatch.ps1: model do models.json' $r 0 @('model "sonnet" \(models\.json\)')
Put $p '.team-project/models.json' '{ "executor": "architect" }'
$r = Invoke-Check 'dispatch.ps1' @('-Role', 'developer', '-Id', 'T-041a', '-Plan', '.team-project/sprints/1/plan/T-041a-x.md', '-Root', $p)
Check 'dispatch.ps1: perfil executor dispara o Arquiteto e grava .active-executor' $r 0 @('perfil executor', 'subagent_type "team:architect"', '\.active-executor: \{"trilha":"sprint","id":"T-041a"')
$r = Invoke-Check 'dispatch.ps1' @('-Clear', '-Root', $p)
Check 'dispatch.ps1 -Clear apaga os dois marcadores' $r 0 @('apagado\(s\) \.active-task, \.active-executor')
$r = Invoke-Check 'dispatch.ps1' @('-Role', 'dev', '-Id', 'T-041a', '-Root', $p)
Check 'dispatch.ps1: dev sem plano não grava nada' $r 2 @('precisa de -Id e -Plan')

# 5d. verify.ps1 (v3.45.1): evidência mecânica amarrada à árvore; o C1 a lê quando guards.json tem "verify".
$p = Join-Path $tmp 'verify'; New-Project $p
$ErrorActionPreference = 'Continue'   # aviso de CRLF do git no stderr viraria exceção no 5.1
& git -C $p init -q 2>$null; Put $p 'src/a.ts' "x`n"; Put $p '.gitignore' "coverage/`n.team-project/`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output \"Tests: 2 passed {tests}\"", "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "suite": "Write-Output \"Tests: 12 passed\"; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x" } }'
Put $p 'src/novo.ts' "y`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Root', $p)
Check 'verify focused sem -Tests: exit 2' $r 2 @()
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'verify full verde: exit 0, log e result.json em verify/1/T-041' $r 0 @('verify full T-041', 'tudo exit 0', 'verify/1/T-041/result.json', 'suite: exit 0 .*Tests: 12 passed')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-verify ok com a árvore igual' $r 0 @('\| R7-verify \| ok.*árvore igual')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $p)
Check 'verify check com a árvore igual: exit 0' $r 0 @('IGUAL')
Put $p 'src/outro.ts' "z`n"   # arquivo novo não rastreado depois do verify (o furo da T-019 do piloto)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $p)
Check 'verify check com arquivo novo não rastreado: árvore diferente, exit 1' $r 1 @('DIFERENTE')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-verify falhou com a árvore mudada: exit 1' $r 1 @('\| R7-verify \| falhou.*a árvore mudou', 'Não fecha')
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output ok", "suite": "cmd /c exit 4" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'verify full com suíte reprovada: exit 1 e o código real' $r 1 @('suite: exit 4')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-verify falhou com verify vermelho' $r 1 @('\| R7-verify \| falhou.*suite exit 4')
# v3.57.0 (item 8): suspensão do sistema no meio do comando — o relógio andou horas contra o prazo; a rodada é repetida uma vez.
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "suite": "Write-Output \"Tests: 12 passed\"; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x" } }'
$env:TEAM_TEST_CLOCK_SKEW_MIN_ONCE = '540'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Remove-Item Env:\TEAM_TEST_CLOCK_SKEW_MIN_ONCE -ErrorAction SilentlyContinue
Check 'v3.57.0 item 8: suspensão do sistema na 1ª rodada → o verify repete, passa (exit 0) e registra a suspensão, sem reprovar a suíte' $r 0 @('tudo exit 0', 'atenção: build: suspensão do sistema detectada: o relógio andou 5\d\d min contra o prazo de 9 min .* rodada repetida e válida')
# v3.63.1 (pedido 8 do sprint 6 do projeto piloto, Q-S6d): o navegador da suíte cai no meio — a suíte falsa imprime as linhas do
# Karma; KMODE: once = cai só na 1ª rodada · diff = cai nas 2, em pontos diferentes · same = cai nas 2 no mesmo teste.
# Num projeto próprio: o $p segue com o full verde que os casos abaixo reaproveitam.
$pOrig = $p; $p = Join-Path $tmp 'karma-queda'; New-Project $p
$ErrorActionPreference = 'Continue'; & git -C $p init -q 2>$null; Put $p 'src/a.ts' "x`n"; Put $p '.gitignore' "coverage/`n.team-project/`n"; & git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null; $ErrorActionPreference = 'Stop'
Put $p '.team-project/karma-fake.ps1' @'
$c = '.team-project/kn.txt'; $n = 1 + [int](Get-Content $c -ErrorAction SilentlyContinue); Set-Content $c $n
if ($env:KMODE -eq 'once' -and $n -gt 1) { 'Chrome Headless 120.0 (Windows 10): Executed 2926 of 2926 SUCCESS (61 secs / 58 secs)'; 'Tests: 2926 passed'; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x; exit 0 }
$at = if ($env:KMODE -eq 'same') { 1840 } else { 1830 + $n }
"Chrome Headless 120.0 (Windows 10): Executed $at of 2926 SUCCESS (40 secs / 38 secs)"
"18 11 2026 08:00:00.000:WARN [Chrome Headless 120.0 (Windows 10)]: Disconnected (0 times) because no message in 120000 ms."
'Chrome Headless 120.0 (Windows 10) ERROR'
exit 1
'@
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-fake.ps1" } }'
$kr = { param($mode) Remove-Item -LiteralPath (Join-Path $p '.team-project/kn.txt') -Force -ErrorAction SilentlyContinue; $env:KMODE = $mode; $x = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $p); Remove-Item Env:\KMODE -ErrorAction SilentlyContinue; $x }
$r = & $kr 'once'
Check 'v3.63.1 pedido 8: o navegador da suíte cai na 1ª rodada (Karma: no message in 120000 ms) → o verify repete uma vez, passa e registra a queda' $r 0 @('verify: suite — o navegador da suíte caiu no meio \(.*Disconnected \(0 times\) because no message in 120000 ms.*\) depois do teste 1831 de 2926 .* repetindo a rodada uma vez', 'tudo exit 0', 'atenção: suite: o navegador da suíte caiu no meio .* rodada repetida e válida')
# v3.67.9 (garden S8, T-120): a máquina dormiu na rodada em que o navegador caiu — o motivo da 2ª rodada cita a suspensão.
$env:TEAM_TEST_SUSPENSION_ONCE = 'suite'; $r = & $kr 'once'; Remove-Item Env:\TEAM_TEST_SUSPENSION_ONCE -ErrorAction SilentlyContinue
Check 'v3.67.9: queda do navegador numa rodada com a máquina suspensa → o motivo da repetição e o aviso citam a suspensão' $r 0 @('verify: suite — o navegador da suíte caiu no meio .*, depois da máquina suspensa 17:05–17:43; memória livre .* repetindo a rodada uma vez', 'tudo exit 0', 'atenção: suite: o navegador da suíte caiu no meio .*, depois da máquina suspensa 17:05–17:43 — rodada repetida e válida')
$r = & $kr 'diff'
Check 'v3.63.1 pedido 8: caiu nas 2 rodadas em pontos diferentes → FALHA DE AMBIENTE (exit 4) com a memória medida e o que é configuração do projeto' $r 4 @('FALHA DE AMBIENTE em 1 comando', 'ambiente \(suite\): o navegador da suíte caiu nas 2 rodadas .* em pontos diferentes \(depois do teste 1831 e do 1832 de 2926\)', 'memória livre -?\d+ MB', 'browserNoActivityTimeout', 'não é defeito do código')
$r = & $kr 'same'
Check 'v3.63.1 pedido 8: caiu nas 2 rodadas no MESMO teste → não é ambiente: um teste trava o navegador (exit 1, sem FALHA DE AMBIENTE)' $r 1 @('1 comando\(s\) com falha', 'suite: exit 1 .* caiu duas vezes no MESMO ponto \(depois do teste 1840 de 2926\)', '^(?![\s\S]*FALHA DE AMBIENTE)')
# ----- v3.64.0 · item 7: a máquina dividida entre projetos -----
$mlKeep = $env:TEAM_TEST_MACHINE_LOAD
$env:TEAM_TEST_MACHINE_LOAD = '{"cpu":91,"emulators":["horta-api35","bench-a01-api29"],"adbPorts":[5037,5557],"others":["setup-android de C:\\outro"]}'
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-fake.ps1" }, "targets": { "android": { "package": "br.x" } } }'
$r = & $kr 'diff'
Check 'v3.64.0 item 7 A: queda em pontos diferentes com a máquina ocupada (CPU, emulador e adb de outro projeto) → "máquina ocupada", sem mandar abrir Task de configuração' $r 4 @('FALHA DE AMBIENTE em 1 comando', 'máquina ocupada quando o navegador da suíte caiu', 'CPU 91%', 'emulador\(es\) ligado\(s\): horta-api35, bench-a01-api29', '2 servidores do adb \(portas 5037, 5557\)', 'outro projeto com trava viva: setup-android de C:\\outro', 'não abra Task', '^(?![\s\S]*vão por Task)')
$env:TEAM_TEST_MACHINE_LOAD = $mlKeep
# ----- v3.67.7: a contagem de testes que para (garden S8, T-117b: "Executed 3 of 3296" por 40 min, três rodadas) -----
# A suíte falsa imprime a contagem e para (SMODE: once = para só na 1ª rodada · same = para nas 2 no mesmo teste · diff = em
# pontos diferentes). verify.progress.stallMinutes 0,05 (3 s) e o pulso a cada 1 s (TEAM_TEST_HEARTBEAT_SEC).
$ps = Join-Path $tmp 'karma-parada'; New-Project $ps
$ErrorActionPreference = 'Continue'; & git -C $ps init -q 2>$null; Put $ps 'src/a.ts' "x`n"; Put $ps '.gitignore' "coverage/`n.team-project/`n"; & git -C $ps add -A 2>$null; & git -C $ps -c user.email=t@t -c user.name=t commit -qm init 2>$null; $ErrorActionPreference = 'Stop'
Put $ps '.team-project/karma-stall.ps1' @'
$c = '.team-project/sn.txt'; $n = 1 + [int](Get-Content $c -ErrorAction SilentlyContinue); Set-Content $c $n
if ($env:SMODE -eq 'once' -and $n -gt 1) { 'Chrome Headless 158.0 (Windows 10): Executed 50 of 50 SUCCESS (2 secs / 2 secs)'; 'Tests: 50 passed'; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x; exit 0 }
$at = if ($env:SMODE -eq 'same') { 3 } else { 2 + $n }
for ($i = 1; $i -le $at; $i++) { "Chrome Headless 158.0 (Windows 10): Executed $i of 50 SUCCESS (0 secs / 0.1 secs)" }
# o navegador segue vivo e escrevendo, sem a contagem andar
for ($k = 0; $k -lt 40; $k++) { "Chrome Headless 158.0 (Windows 10): Executed $at of 50 SUCCESS (0 secs / 0.1 secs)"; Start-Sleep -Milliseconds 500 }
New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x; exit 0
'@
Put $ps '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "progress": { "stallMinutes": 0.05 }, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-stall.ps1" } }'
$hbKeep = $env:TEAM_TEST_HEARTBEAT_SEC; $env:TEAM_TEST_HEARTBEAT_SEC = '1'
$sr = { param($mode) Remove-Item -LiteralPath (Join-Path $ps '.team-project/sn.txt') -Force -ErrorAction SilentlyContinue; $env:SMODE = $mode; $x = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $ps); Remove-Item Env:\SMODE -ErrorAction SilentlyContinue; $x }
$r = & $sr 'once'
Check 'v3.67.7: a contagem de testes para na 1ª rodada (o runner segue escrevendo a mesma linha) → o verify encerra a rodada, repete uma vez, passa e registra a parada' $r 0 @('verify: suite — a contagem de testes parou no teste 3 de 50 por [\d,.]+ min; árvore encerrada — repetindo a rodada uma vez', 'tudo exit 0', 'atenção: suite: a contagem de testes parou no teste 3 de 50 na 1ª rodada — rodada repetida e válida')
$env:TEAM_TEST_SUSPENSION_ONCE = 'suite'; $r = & $sr 'once'; Remove-Item Env:\TEAM_TEST_SUSPENSION_ONCE -ErrorAction SilentlyContinue
Check 'v3.67.9: a contagem para numa rodada com a máquina suspensa → a repetição e o aviso citam a suspensão' $r 0 @('verify: suite — a contagem de testes parou no teste 3 de 50 por [\d,.]+ min, depois da máquina suspensa 17:05–17:43; árvore encerrada', 'atenção: suite: a contagem de testes parou no teste 3 de 50, depois da máquina suspensa 17:05–17:43 na 1ª rodada — rodada repetida e válida')
$r = & $sr 'same'
Check 'v3.67.7: a contagem para nas 2 rodadas no MESMO teste → um teste trava a suíte: exit 1 com o ponto, sem FALHA DE AMBIENTE (antes: 40 min até o teto e queda de ambiente)' $r 1 @('1 comando\(s\) com falha', 'suite: exit 124 .* parou duas vezes no MESMO ponto \(depois do teste 3 de 50', '^(?![\s\S]*FALHA DE AMBIENTE)')
$r = & $sr 'diff'
Check 'v3.67.7: a contagem para nas 2 rodadas em pontos diferentes → FALHA DE AMBIENTE (exit 4), não um teste' $r 4 @('FALHA DE AMBIENTE em 1 comando', 'ambiente \(suite\): a contagem de testes parou nas 2 rodadas em pontos diferentes \(no teste 3 e no 4 de 50\)')
Put $ps '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "progress": { "stallMinutes": 0 }, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-stall.ps1" } }'
$r = & $sr 'same'
Check 'v3.67.7: verify.progress.stallMinutes 0 desliga a medição — a suíte roda até sair sozinha (exit 0)' $r 0 @('tudo exit 0', '^(?![\s\S]*contagem de testes parou)')
# ----- v3.68.0: cada comando tratado pelo que ele faz (garden S8, T-108/T-111/T-122: a suíte andava e o teto fixo a derrubou) -----
# contado: a contagem anda além do prazo de partida (0,15 min; prazos de 3 s não deixavam o PowerShell imprimir a 1ª linha com a máquina carregada) → o prazo vira a projeção pelo ritmo e a suíte termina verde.
# finito: o build escreve uma linha por segundo além do buildTimeoutMinutes → o prazo estende enquanto o log cresce.
Put $ps '.team-project/karma-anda.ps1' @'
for ($i = 1; $i -le 40; $i++) { "Chrome Headless 158.0 (Windows 10): Executed $i of 40 SUCCESS (0 secs / 0.1 secs)"; Start-Sleep -Milliseconds 300 }
New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x; exit 0
'@
Put $ps '.team-project/build-anda.ps1' 'for ($i = 1; $i -le 8; $i++) { "compilando $i"; Start-Sleep 1 }; "Build succeeded. 0 Warning(s)"'
Put $ps '.team-project/guards.json' '{ "verify": { "build": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/build-anda.ps1", "buildTimeoutMinutes": 0.1, "timeoutMinutes": 0.15, "minFreeMB": 0, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-anda.ps1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $ps)
$rj68 = Join-Path $ps '.team-project/verify/1/T-041/result.json'
Check 'v3.68.0: a suíte que anda passa do prazo de partida e termina verde (projeção pelo ritmo); o build que escreve ganha prazo; o aviso manda ajustar o guards.json' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($rj68, $utf8) } 0 @('tudo exit 0', 'atenção: suite: levou [\d,]+ min, além do prazo de partida de 0\.15 min — o plugin estendeu o prazo porque o comando andava', 'atenção: build: levou [\d,]+ min, além do prazo de partida de 0\.1 min', '"limits":\s*\{[\s\S]*"kind":\s*"counted"', '^(?![\s\S]*FALHA DE AMBIENTE)')
# contado sem fim: chega ao teto duro (verify.profiles.suite.hardCapMinutes) andando → repete uma vez com o teto dobrado →
# de novo: FALHA DE AMBIENTE com causa ceiling, a mensagem do fato e o caminho do Arquiteto (não o reparo).
Put $ps '.team-project/karma-sem-fim.ps1' 'for ($i = 1; $i -le 100000; $i++) { "Chrome Headless 158.0 (Windows 10): Executed $i of 100000 SUCCESS (0 secs / 0.1 secs)"; Start-Sleep -Milliseconds 300 }'
Put $ps '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } }, "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "timeoutMinutes": 0.1, "minFreeMB": 0, "profiles": { "suite": { "hardCapMinutes": 0.15 } }, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-sem-fim.ps1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $ps)
Check 'v3.68.0: a suíte que anda até o teto duro duas vezes → FALHA DE AMBIENTE com causa ceiling, o ritmo e o caminho do prazo (não processo travado)' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($rj68, $utf8) } 4 @('verify: suite — chegou ao teto duro de 0\.15 min andando \(contagem em \d+ de 100000\); árvore encerrada — repetindo a rodada uma vez com o teto dobrado', 'ambiente \(suite\): o comando andava nas 2 rodadas e chegou ao teto duro \(0\.15 e 0\.3 min; contagem em \d+ de 100000', 'vai ao Arquiteto', '"cause":\s*"ceiling"', '^(?![\s\S]*não devolveu o controle)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $ps)
Check 'v3.68.0: done -Result env com causa ceiling no verify → /arc question (prazo ou tamanho), sem reparo do alvo e sem contar queda' $r 0 @('o verify diz que suite ANDAVA e chegou ao teto duro duas vezes', 'team:architect', 'verify\.profiles\.suite\.hardCapMinutes', 'run\.ps1 start -Task T-041', '^(?![\s\S]*target\.ps1 -Target android -Repair)', '^(?![\s\S]*queda de ambiente \()')
# outra causa do verify (o comando calado até o prazo) não é o alvo: a queda segue, sem o target.ps1 -Repair.
Put $ps '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } }, "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "timeoutMinutes": 0.05, "minFreeMB": 0, "suite": "Start-Sleep 30" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-MaxMinutes', '30', '-Root', $ps)
Check 'v3.68.0: o comando calado até o prazo segue sendo "não devolveu o controle", agora com causa silence' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($rj68, $utf8) } 4 @('ambiente \(suite\): tempo esgotado \(0\.05 min\): o comando não devolveu o controle', '"cause":\s*"silence"')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $ps)
Check 'v3.68.0: queda com causa do verify que não é o alvo (silence) → sem o target.ps1 -Repair, com a causa no texto' $r 0 @('FALHA DE AMBIENTE \(D4\)', 'sem reparo do alvo: a causa gravada pelo verify é suite: silence', '^(?![\s\S]*target\.ps1 -Target android -Repair)')
# ----- v3.68.1 (garden S8, T-115): o dev parou porque a ferramenta negou o "adb shell am force-stop" -----
# Sem causa do verify nem queda do accept, a negação no relatório do dev vai ao Arquiteto (o verbo do plugin), sem reparo e
# sem stakeholder. O "Permission denied" do próprio sistema (adb sem root) não é negação da ferramenta: segue a queda comum.
Remove-Item -LiteralPath (Join-Path $ps '.team-project/verify/1/T-041') -Recurse -Force -ErrorAction SilentlyContinue
Put $ps '.team-project/sprints/1/delivery/T-041.md' "# T-041`n`n## Bloco 1`n`nok`n`n## Bloco 2 — parei`n`n- Ambiente: o comando adb shell am force-stop br.x foi negado pelo classificador de permissões; não consegui reiniciar o app.`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $ps)
Check 'v3.68.1: done -Result env com a negação da ferramenta no relatório → /arc question troca o passo pelo target.ps1 -StopApp/-RestartApp; sem reparo, sem queda, sem stakeholder' $r 0 @('a ferramenta NEGOU um comando \(- Ambiente: o comando adb shell am force-stop br\.x foi negado pelo classificador', 'team:architect', 'target\.ps1 -Target android -StopApp', '-RestartApp', 'architect/knowledge\.md', 'PARA O STAKEHOLDER: .*bloqueado pelas permissões; o Arquiteto troca o passo, sem precisar de você', '^(?![\s\S]*target\.ps1 -Target android -Repair)', '^(?![\s\S]*FALHA DE AMBIENTE \(D4\))', '^(?![\s\S]*formulário)')
Put $ps '.team-project/sprints/1/delivery/T-041.md' "# T-041`n`n## Bloco 1 — negado pelo classificador antes, já resolvido`n`nok`n`n## Bloco 2 — parei`n`n- Ambiente: adb shell rm /data/x → Permission denied (o emulador sem root).`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $ps)
Check 'v3.68.1: "Permission denied" do sistema e a negação numa seção antiga não são a negação da ferramenta → a queda comum' $r 0 @('FALHA DE AMBIENTE \(D4\)', '^(?![\s\S]*NEGOU um comando)')
# A rota ao stakeholder grava a pendência na §7 (R34) e a linha do formulário traz o prefixo e o formato da G3.
$pq = Join-Path $tmp 'v3681-pend'
Put $pq '.team-project/README.md' "# Contexto`n`n## 1. O produto`n**Identificador remoto:** GRD`n`n## 2. Estado`n`n| Campo | Valor |`n|---|---|`n| **Sprint corrente** | **8** — construção |`n`n## 7. Decisões pendentes do stakeholder`n`n1. [RESOLVIDO em 2026-12-01 — ok] antiga`n`n## 8. Outra`n"
Put $pq '.team-project/sprints/8/kanban.md' "# Quadro`n"
$o681 = & powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Set-AskRoute '$pq' 'bloqueio' 'T-115' 'sem Task elegível' -NoRegister -Evidence 'o par concluiu'; Add-AskRoutePlain 'O teste parou; escolha. Exemplo: hoje a tela fecha.'; 'F=' + (Get-AskFormLine); Set-AskRoute '$pq' 'bloqueio' 'T-115' 'de novo' -NoRegister -Evidence 'o par concluiu'; Add-AskRoutePlain 'O teste parou de novo.'; 'G=' + (Get-AskFormLine); Set-AskRoute '$pq' 'ambiente' 'T-116' 'queda' -NoRegister; Add-AskRoutePlain 'caiu'; 'A=' + (Get-AskFormLine); 'J=' + [IO.File]::ReadAllText('$pq\.team-project\.ask-route')" 2>&1 | Out-String
$rd681 = [System.IO.File]::ReadAllText((Join-Path $pq '.team-project/README.md'), $utf8)
Check 'v3.68.1: a rota ao stakeholder grava a pendência na §7 uma vez só; o formulário sai com o prefixo e o formato da G3; a rota ambiente não grava (v3.70.0: e fica retida para o Arquiteto)' @{ Code = 0; Out = $o681 + "`n" + $rd681 } 0 @('F=formulário \(no formato da G3\): comece a pergunta com \[GRD · S8 · T-115 bloqueio\] \(pendência 2 gravada agora', "'Exemplo:'", "'Pedir mais contexto' por último", 'G=.*\[GRD · S8 · T-115 bloqueio\] \(pendência 2 já aberta', 'A=sem formulário ainda', 'J=\{"rota":"ambiente"[^\n]*"ready":false,"waitsFor":"ladder"(?![^\n]*prefix)', '(?m)^2\. \[GRD · S8 · T-115 bloqueio\] O teste parou; escolha\. Exemplo: hoje a tela fecha\. — material: rota bloqueio do sprint run: sem Task elegível', '^(?![\s\S]*(?m)^3\. )')
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-StopApp', '-Root', $ps)
Check 'v3.68.1: target.ps1 -StopApp só vale para android (exit 2)' $r 2 @('-StopApp só vale para android')
# O histórico do projeto: sem command-history.jsonl, semeia pelos result.json (o último full de cada Task); com 3 verdes, o
# prazo de partida é o p90 × 1,5 quando passa do configurado; o perfil sai da chave e o verify.profiles troca.
$ph68 = Join-Path $tmp 'v3680-hist'
foreach ($k in @(@{ T = 'T-1'; S = 600 }, @{ T = 'T-2'; S = 620 }, @{ T = 'T-3'; S = 640 })) { Put $ph68 ".team-project/verify/1/$($k.T)/result.json" ('{ "full": { "at": "2026-12-0' + $k.T.Substring(2) + ' 10:00:00", "commands": [ { "key": "suite", "command": "Write-Output ok", "exit": 0, "seconds": ' + $k.S + ', "environment": null } ] } }') }
Put $ph68 '.team-project/guards.json' '{ "verify": { "profiles": { "lint": { "kind": "counted", "hardCapMinutes": 7 } } } }'
$o68 = & powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; `$e = Get-CommandExpectation '$ph68' 'suite' 'Write-Output ok'; 'E=' + `$e.N + '/' + `$e.MedianSec + '/' + `$e.P90Sec; `$x = Invoke-ProjectCommand '$ph68' 'suite' 'Write-Output ok' '$ph68\.team-project\verify\s.log' 0.1 `$null; 'L=' + `$x.limits.kind + '/' + `$x.limits.start + '/' + `$x.limits.hard + '/' + `$x.exit; `$q = Get-CommandProfile '$ph68' 'lint' 'x'; 'P=' + `$q.Kind + '/' + `$q.HardCapMin + '/' + (Get-CommandProfile '$ph68' 'build' 'x').Kind; 'H=' + @(Get-Content '$ph68\.team-project\verify\command-history.jsonl').Count" 2>&1 | Out-String
Check 'v3.68.0: histórico semeado pelos result.json; partida = p90 × 1,5 (16 min, acima do 0,1 configurado); perfil pela chave e por verify.profiles' @{ Code = 0; Out = $o68 } 0 @('E=3/620/640', 'L=counted/16/32/0', 'P=counted/7/finite', 'H=4')
# O quadro e o /team-status dizem a causa: a suíte que passou do tempo, a máquina, o emulador — "Docker" só com Docker.
$o68p = & powershell -NoProfile -Command ". '$(Join-Path $checks 'plain.ps1')'; @('ambiente: suite full estoura o teto de 40 min (exit 124, 3363/3497)', 'ambiente: emulador não responde (adb offline)', 'máquina ocupada — outro projeto', 'ambiente: docker compose não subiu', 'teto de contexto (G23)', 'ambiente: rede') | ForEach-Object { 'R=' + (Get-PlainReason `$_) }" 2>&1 | Out-String
Check 'v3.68.0: o motivo de ambiente em frase própria por causa; "emulador ou Docker" saiu' @{ Code = 0; Out = $o68p } 0 @('R=os testes passaram do tempo máximo configurado no projeto', 'R=o emulador ou o aparelho de teste caiu', 'R=a máquina estava ocupada ou suspensa durante os testes', 'R=problema no Docker do ambiente de teste', 'R=ficou grande demais para uma rodada', 'R=problema no ambiente de teste', '^(?![\s\S]*emulador ou Docker)')
if ($null -eq $hbKeep) { Remove-Item Env:\TEAM_TEST_HEARTBEAT_SEC -ErrorAction SilentlyContinue } else { $env:TEAM_TEST_HEARTBEAT_SEC = $hbKeep }
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "suite": { "command": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-fake.ps1", "inputs": ["src/**"] } } }'
Remove-Item -LiteralPath (Join-Path $p '.team-project/kn.txt') -Force -ErrorAction SilentlyContinue; $env:KMODE = 'once'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.64.0 item 7 C: suíte declarada como objeto { command, inputs } roda e fica como último verde (lastGreen)' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/verify/1/T-041/result.json'), $utf8) } 0 @('tudo exit 0', '"lastGreen":\s*\{[\s\S]*"suite":')
Put $p 'tools/x.mjs' "y`n"
$kn0 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/kn.txt')).Trim()
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$kn1 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/kn.txt')).Trim()
Check 'v3.64.0 item 7 C: mudou só arquivo fora dos inputs da suíte → a suíte é reaproveitada do último verde (não roda), com a lista do que mudou fora' @{ Code = $r.Code; Out = $r.Out + "`nKN=$kn0/$kn1`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/verify/1/T-041/result.json'), $utf8) } 0 @('suite: reaproveitado do verde de .* nada do que ele lê \(inputs\) mudou; mudaram fora: tools/x\.mjs', "KN=$kn0/$kn0", '"reusedBy":\s*"inputs"')
Put $p 'src/a.ts' "y`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$kn2 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/kn.txt')).Trim()
Check 'v3.64.0 item 7 C: mudou arquivo dos inputs → a suíte roda de novo' @{ Code = $r.Code; Out = $r.Out + "`nKN=$kn0/$kn2" } 0 @('^(?![\s\S]*suite: reaproveitado do verde)', "KN=$kn0/(?!$kn0\b)\d+")
Remove-Item Env:\KMODE -ErrorAction SilentlyContinue
# Trava pesada (B): outro projeto vivo segura a máquina → a suíte espera o prazo (0 aqui) e sai como ambiente, sem rodar.
$hlk = Join-Path $env:TEAM_DEVICE_LOCK_DIR 'machine-heavy.json'
New-Item -ItemType Directory -Force (Split-Path $hlk) | Out-Null
[System.IO.File]::WriteAllText($hlk, (@{ kind = 'heavy'; owner = 'setup-android bench'; pid = $PID; desde = '2026-11-18 19:21:00'; root = 'C:\outro-projeto' } | ConvertTo-Json -Compress), $utf8)
Put $p '.team-project/guards.json' '{ "machine": { "heavyWaitMin": 0 }, "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "minFreeMB": 0, "suite": "powershell -NoProfile -ExecutionPolicy Bypass -File .team-project/karma-fake.ps1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $p)
Check 'v3.64.0 item 7 B: outro projeto segura a trava pesada → a suíte não roda e sai como ambiente "máquina ocupada", com o dono' $r 4 @('FALHA DE AMBIENTE em 1 comando', 'máquina ocupada — a máquina está em uso por OUTRO projeto \(C:\\outro-projeto\) — .setup-android bench.', 'trabalho pesado de projetos diferentes roda um por vez')
$r = Invoke-Check 'machine-lock.ps1' @('-Who')
Check 'v3.64.0 item 7 B: machine-lock.ps1 -Who diz quem segura a máquina' $r 0 @("machine-lock: em uso por 'setup-android bench' de C:\\outro-projeto")
$r = Invoke-Check 'machine-lock.ps1' @('-Take', '-Owner', 'eu', '-WaitMin', '0', '-Root', $p)
Check 'v3.64.0 item 7 B: machine-lock.ps1 -Take com a máquina de outro projeto → exit 3 com quem a usa' $r 3 @('machine-lock: ocupada — a máquina está em uso por OUTRO projeto')
Remove-Item -LiteralPath $hlk -Force
$r = Invoke-Check 'machine-lock.ps1' @('-Take', '-Owner', 'eu', '-WaitMin', '0', '-HolderPid', "$PID", '-Root', $p)
$r2 = Invoke-Check 'machine-lock.ps1' @('-Release', '-HolderPid', "$PID")
Check 'v3.64.0 item 7 B: machine-lock.ps1 -Take livre → tomada; -Release solta' @{ Code = $r.Code + $r2.Code; Out = $r.Out + $r2.Out + "`nFILE=" + (Test-Path -LiteralPath $hlk) } 0 @("machine-lock: tomada por 'eu'", 'machine-lock: solta', 'FILE=False')
# D8: dois servidores do adb e a porta do emulador fora do padrão → a trava do alvo recusa, com a causa.
$lt = { param($ports, $serial) $ErrorActionPreference = 'Continue'; Put $p '.team-project/guards.json' ('{ "targets": { "android": { "package": "br.x"' + $(if ($serial) { ", `"serial`": `"$serial`"" }) + ' } } }'); $o = & powershell -NoProfile -Command "`$env:TEAM_TEST_ADB_PORTS='$ports'; . '$(Join-Path $checks 'lib.ps1')'; `$m = Enter-TargetLock '$p' 'android' 'teste'; if (`$m) { 'RECUSA: ' + `$m } else { 'TOMADA'; Exit-TargetLock '$p' }" 2>&1 | Out-String; @{ Code = 0; Out = $o } }
$r = & $lt '5037,5557' ''
Check 'v3.64.0 D8: dois servidores do adb → a trava do alvo recusa com a causa e não desliga nenhum' $r 0 @('RECUSA: dois servidores do adb na máquina \(portas 5037, 5557\)', 'O plugin não desliga o de outro projeto')
$r = & $lt '5037' 'emulator-5555'
Check 'v3.64.0 D8: porta do emulador ímpar → recusa com a proposta da primeira par livre (sem gravar)' $r 0 @('RECUSA: guards\.json → targets\.android\.serial = emulator-5555: a porta do emulador é par', 'Proposta: emulator-55\d\d')
$r = & $lt '5037' 'emulator-5556'
Check 'v3.64.0 D8: um servidor do adb e a porta par declarada → a trava do alvo é tomada' $r 0 @('TOMADA')
$r = & $lt '5037' ''
Check 'v3.65.0 A2-03: sem serial declarado e um servidor do adb → nada a conferir na porta, a trava do alvo é tomada' $r 0 @('TOMADA')
# v3.65.0 A2-07: fora do verify, o accept e o reparo do android tomam a trava pesada pelo Enter-TargetLock — outro projeto com
# ela → recusa na hora (sem esperar o heavyWaitMin), com o dono, e devolve a trava do alvo e a do aparelho.
$hlk65 = Join-Path $env:TEAM_DEVICE_LOCK_DIR 'machine-heavy.json'
New-Item -ItemType Directory -Force (Split-Path $hlk65) | Out-Null
[System.IO.File]::WriteAllText($hlk65, (@{ kind = 'heavy'; owner = 'accept S9'; pid = $PID; desde = '2026-11-19 09:00:00'; root = 'C:\outro-projeto' } | ConvertTo-Json -Compress), $utf8)
$sw65 = [System.Diagnostics.Stopwatch]::StartNew(); $r = & $lt '5037' ''; $sw65.Stop()
$left65 = @(Get-ChildItem -LiteralPath $env:TEAM_DEVICE_LOCK_DIR -File -Filter '*.json' | Where-Object { $_.Name -ne 'machine-heavy.json' }).Count
Check 'v3.65.0 A2-07: outro projeto segura a trava pesada → a trava do alvo android recusa na hora, com o dono, e não fica com trava nenhuma' @{ Code = 0; Out = $r.Out + "`nRAPIDO=$($sw65.Elapsed.TotalSeconds -lt 30) ALVO=$(Test-Path -LiteralPath (Join-Path $p '.team-project/.target-lock')) APARELHO=$left65" } 0 @("RECUSA: a máquina está em uso por OUTRO projeto \(C:\\outro-projeto\) — 'accept S9'", 'RAPIDO=True ALVO=False APARELHO=0')
[System.IO.File]::WriteAllText($hlk65, (@{ kind = 'heavy'; owner = 'verify T-041'; pid = $PID; desde = '2026-11-19 09:00:00'; root = $p } | ConvertTo-Json -Compress), $utf8)
$r = & $lt '5037' ''
Check 'v3.65.0 A2-07: a trava pesada do MESMO projeto não recusa (reentrante) — a trava do alvo é tomada' $r 0 @('TOMADA')
Remove-Item -LiteralPath $hlk65 -Force -ErrorAction SilentlyContinue
# v3.65.0: o adb atual sobe o servidor como "adb -L tcp:<porta> fork-server server" — só o -P era lido e todo servidor contava 5037.
$o = & powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; @('adb -L tcp:5037 fork-server server --reply-fd 704', 'adb -L tcp:5038 fork-server server --reply-fd 704', 'adb -P 5041 server nodaemon', 'adb fork-server server', 'adb -L tcp:localhost:5039 fork-server server') | ForEach-Object { 'P=' + (Get-AdbServerPortFromCommandLine `$_) }" 2>&1 | Out-String
Check 'v3.65.0: porta do servidor do adb lida do -L tcp:<porta> (forma atual), do -P e, sem porta, a padrão' @{ Code = 0; Out = $o } 0 @('P=5037\s+P=5038\s+P=5041\s+P=5037\s+P=5039')
$eKeep = $e   # o lib.ps1 carregado aqui grava $script:E (os marcadores) — e a suíte usa $e: restaurado logo abaixo
$r = & { $o = & { . (Join-Path $checks 'lib.ps1'); $a = Get-RunnerDisconnect "Executed 5 of 9`nChromeHeadless was not killed in 2000 ms`nChrome Headless 120 (Windows 10) crashed"; $b = Get-RunnerDisconnect "Executed 9 of 9 (1 FAILED)`nTOTAL: 1 FAILED, 8 SUCCESS"; "A=$($a.Text)|$($a.At)/$($a.Total) B=$(if ($b) { 'caiu' } else { 'nada' })" }; @{ Code = 0; Out = "$o" } }
Check 'v3.63.1 pedido 8: Get-RunnerDisconnect reconhece o Chrome que fechou e não confunde teste reprovado com queda do navegador' $r 0 @('A=Chrome Headless 120 \(Windows 10\) crashed\|5/9', 'B=nada')
$e = $eKeep; $p = $pOrig
# v3.57.0 (item 12): o build tem prazo próprio (verify.buildTimeoutMinutes); a suíte segue o verify.timeoutMinutes.
Put $p '.team-project/guards.json' '{ "verify": { "buildTimeoutMinutes": 0.05, "build": "Start-Sleep 8; Write-Output ok", "suite": "Write-Output \"Tests: 12 passed\"; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.0 item 12: build acima do verify.buildTimeoutMinutes → exit 124, falha de ambiente (exit 4); a suíte, com o teto dela, passa' $r 4 @('build: exit 124', 'ambiente \(build\): tempo esgotado \(0\.05 min\)', 'suite: exit 0')
# v3.57.0 (item 14): APK mais velho que o código ao fim de um full verde, com alvo android → aviso já no verify (antes só o accept recusava).
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } }, "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "suite": "Write-Output \"Tests: 12 passed\"; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x" } }'
Put $p 'app/build/outputs/apk/debug/app-debug.apk' 'apk'
(Get-Item -LiteralPath (Join-Path $p 'app/build/outputs/apk/debug/app-debug.apk')).LastWriteTime = (Get-Date).AddHours(-1)
Put $p 'app/src/main/java/A.kt' "class A`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.0 item 14: full verde com APK mais velho que o código → "atenção: o APK … não regerou o APK — rode assembleDebug" (exit 0)' $r 0 @('tudo exit 0', 'atenção: o APK app[\\/]build[\\/]outputs[\\/]apk[\\/]debug[\\/]app-debug\.apk é de .* e app[\\/]src[\\/]main[\\/]java[\\/]A\.kt mudou em .*o comando ''build'' não regerou o APK — rode assembleDebug')
(Get-Item -LiteralPath (Join-Path $p 'app/build/outputs/apk/debug/app-debug.apk')).LastWriteTime = (Get-Date).AddMinutes(5)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.0 item 14: APK mais novo que o código → sem aviso' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'não regerou o APK') { "`nAVISOU" }) } 0 @('tudo exit 0', '^(?![\s\S]*AVISOU)')
# v3.58.4 (sprint 6 do garden, T-081): memória livre antes da suíte. Abaixo de verify.minFreeMB, o verify tenta desligar o
# emulador local (target.ps1 -Release) e, ainda abaixo, segue com o aviso e os maiores consumidores. Serial de rede: o
# -Release recusa sem tocar em processo nenhum (o teste nunca desliga o emulador da máquina).
$suiteOk = '"suite": "Write-Output \"Tests: 12 passed\"; New-Item -ItemType Directory -Force coverage | Out-Null; Set-Content coverage/l.info x"'
Put $p '.team-project/guards.json' ('{ "targets": { "android": { "package": "br.x", "serial": "localhost:5555", "repair": "Write-Output x" } }, "verify": { "build": "Write-Output ok", ' + $suiteOk + ' } }')
Put $p 'src/mem.ts' "m`n"
$env:TEAM_TEST_FREE_MB = '1000'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.58.4: memória abaixo de verify.minFreeMB antes da suíte → tenta liberar o emulador (container: recusa), avisa com os maiores consumidores e a suíte roda (exit 0)' $r 0 @('verify: memória livre 1000 MB, abaixo de 6144 MB \(verify\.minFreeMB\) antes da suíte — alvo: não liberado — emulador em container', 'atenção: memória livre 1000 MB antes da suíte \(verify\.minFreeMB 6144\); maiores consumidores: \S', 'suite: exit 0', 'tudo exit 0')
Put $p '.team-project/guards.json' ('{ "verify": { "minFreeMB": 0, "build": "Write-Output ok", ' + $suiteOk + ' } }')
Put $p 'src/mem.ts' "m2`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.58.4: verify.minFreeMB 0 desliga a conferência de memória' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'memória livre') { "`nCONFERIU" }) } 0 @('tudo exit 0', '^(?![\s\S]*CONFERIU)')
Put $p '.team-project/guards.json' ('{ "verify": { "build": "Write-Output ok", ' + $suiteOk + ' } }')
Put $p 'src/mem.ts' "m3`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.58.4: sem alvo android, só o aviso (nenhuma liberação tentada)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'alvo:') { "`nLIBEROU" }) } 0 @('atenção: memória livre 1000 MB antes da suíte', 'tudo exit 0', '^(?![\s\S]*LIBEROU)')
Remove-Item Env:\TEAM_TEST_FREE_MB -ErrorAction SilentlyContinue
# target.ps1 -Release: recusa sem reparo declarado e com serial de rede; alvo web não tem o que liberar.
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-Release', '-Root', $p)
Check 'v3.58.4: target.ps1 -Release sem targets.android.repair nem avd → não liberado (exit 4): o plugin não saberia religar' $r 4 @('target android: não liberado — (sem targets\.android\.repair nem avd|adb não encontrado)')
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "serial": "10.0.0.5:5555", "repair": "Write-Output x" } } }'
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-Release', '-Root', $p)
Check 'v3.58.4: target.ps1 -Release com serial de rede → não liberado (exit 4): o container é do projeto' $r 4 @('target android: não liberado — (emulador em container \(serial de rede 10\.0\.0\.5:5555\)|adb não encontrado)')
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-Release', '-Root', $p)
Check 'v3.58.4: target.ps1 -Release no alvo web → nada a liberar (exit 0)' $r 0 @('target web: -Release só desliga emulador android — nada a liberar')

# 5d2. verify.ps1 -Mode mutation e C1 R7-mutação (v3.46): a prova de falha declarada no plano, executada e restaurada.
$p = Join-Path $tmp 'mutacao'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
Put $p 'tests/check.ps1' 'param($t) if ((Get-Content src/calc.ts -Raw) -match "a \+ b") { "Tests: 1 passed" } else { "Tests: 1 failed"; exit 1 }'
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}", "suite": "powershell -NoProfile -File tests/check.ps1 all" } }'
Edit-File (Join-Path $p '.team-project/sprints/1/plan/T-041-export.md') '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n## 3. Ambiente")
$pl = '.team-project/sprints/1/plan/T-041-export.md'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-mutação sem execução: não fecha' $r 1 @('\| R7-verify \| falhou', '\| R7-mutação \| falhou.*M1 e nenhuma execução')
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'verify mutation: M1 pega, árvore restaurada igual (v3.57.0: sem verify.compile, o aviso alto de que a compilação dos mutantes não foi conferida)' $r 0 @('restaurada igual', 'M1 src/calc.ts: ok', 'ATENÇÃO: o projeto não declara verify\.compile em guards\.json')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-mutação ok' $r 0 @('\| R7-verify \| ok', '\| R7-mutação \| ok.*1 mutação')
Edit-File (Join-Path $p $pl) '- M1 · teste' "- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// x```n- M1 · teste"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Only', 'M2', '-Root', $p)
Check 'verify mutation decorativa (-Only M2): exit 1' $r 1 @('M2 src/calc.ts: falhou')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-mutação com M2 não pega (M1 da amostra anterior mantida)' $r 1 @('\| R7-mutação \| falhou.*não pegas: M2')

# 5d3. verify.ps1 -Mode mutation (v3.47.1): exit ≠ 0 só prova com o teste rodando de verdade — linha de base, mutante que
# não compila, zero teste executado; -MaxMinutes com retomada; -Only e -Tests em lista por vírgula; verify.testRoot.
$p = Join-Path $tmp 'mutacao2'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
Put $p 'tests/check.ps1' ('$c = Get-Content src/calc.ts -Raw' + "`n" + 'if ($c -match "NAOCOMPILA") { "src/calc.ts(2,3): error TS2871: x"; exit 1 }' + "`n" + 'if ($c -match "ZEROTESTE") { "Executed 0 of 0 ERROR"; exit 1 }' + "`n" + 'if ($c -match "a \+ b") { "Tests: 1 passed" } else { "Tests: 1 failed"; exit 1 }')
Put $p 'tests/base.ps1' '"Tests: 1 failed"; exit 1'
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File {tests}", "suite": "powershell -NoProfile -File tests/check.ps1" } }'
$pl = '.team-project/sprints/1/plan/T-041-export.md'
Edit-File (Join-Path $p $pl) '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// NAOCOMPILA```n- M3 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// ZEROTESTE```n- M4 · teste ``tests/base.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a * b```n`n## 3. Ambiente")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-MaxMinutes', '0', '-Root', $p)
Check 'verify mutation -MaxMinutes 0: roda uma, o resto pendente, exit 3' $r 3 @('M1 src/calc.ts: ok', '3 pendente', 'parcial: M2, M3, M4')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-MaxMinutes', '0', '-Root', $p)
Check 'verify mutation retomada: M1 não roda de novo, M2 roda' $r 3 @('M2 src/calc.ts: inconclusivo.*error TS2871', 'M1 src/calc.ts: ok.*chamada anterior', 'parcial: M3, M4')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'verify mutation: zero teste e linha de base vermelha são inconclusivos, exit 1' $r 1 @('M3 src/calc.ts: inconclusivo.*Executed 0 of 0', 'M4 src/calc.ts: inconclusivo.*falha sem mutação', '1 de 4 mutação')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7-mutação com inconclusivas: não fecha' $r 1 @('\| R7-mutação \| falhou.*não pegas: M2 inconclusivo, M3 inconclusivo, M4 inconclusivo')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Only', 'M1,M2', '-Root', $p)
Check 'verify mutation -Only "M1,M2" numa string só (powershell -File)' $r 1 @('1 de 2 mutação', 'M1 src/calc.ts: ok', 'M2 src/calc.ts: inconclusivo')
# 5d3b. v3.52.1 (garden item 28): mutante que não compila no TypeScript não conta como pego, mesmo sem a palavra "error" na
# frente do código (ts-jest, Karma/Angular) e quando o Jest/esbuild avisam que a suíte nem rodou.
$p = Join-Path $tmp 'mutacao3'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
Put $p 'tests/check.ps1' ('$c = Get-Content src/calc.ts -Raw' + "`n" + 'if ($c -match "TSJEST") { "FAIL src/calc.spec.ts"; "  Test suite failed to run"; "    src/calc.ts:2:3 - TS18047: x is possibly null."; exit 1 }' + "`n" + 'if ($c -match "ANGULAR") { "Chrome 120: Executed 0 of 5 ERROR"; "Error: src/app/x.ts:12:5 - TS2339: Property a does not exist on type never."; exit 1 }' + "`n" + 'if ($c -match "ESBUILD") { "Error: Transform failed with 1 error:"; "src/calc.ts:2:3: ERROR: Unexpected token"; exit 1 }' + "`n" + 'if ($c -match "a \+ b") { "Tests: 1 passed" } else { "Tests: 1 failed"; exit 1 }')
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File {tests}", "suite": "powershell -NoProfile -File tests/check.ps1" } }'
$pl = '.team-project/sprints/1/plan/T-041-export.md'
Edit-File (Join-Path $p $pl) '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// TSJEST```n- M3 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``export function`` → ``// ANGULAR```n- M4 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``return a`` → ``// ESBUILD```n`n## 3. Ambiente")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'verify mutation: TS sem "error" na frente, suíte que não rodou e esbuild são inconclusivos (garden 28)' $r 1 @('M1 src/calc.ts: ok', 'M2 src/calc.ts: inconclusivo.*TS18047', 'M3 src/calc.ts: inconclusivo.*(Executed 0 of 5|TS2339)', 'M4 src/calc.ts: inconclusivo.*Transform failed', '1 de 4 mutação')
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output \"Tests: 2 passed [{tests}]\"", "testRoot": "source/" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'source/a.spec.ts,source/b.spec.ts', '-Root', $p)
Check 'verify focused -Tests "a,b" com testRoot: dois testes, sem o prefixo' $r 0 @('Tests: 2 passed \[a\.spec\.ts b\.spec\.ts\]')
# v3.48.1 — verify.testItem: runner que recebe classe, não caminho (Gradle --tests).
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output \"Tests: 2 passed [{tests}]\"", "testRoot": "source/", "testItem": "--tests {class}" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'source/app/src/test/java/br/app/agenda/AgendaTest.kt,source/app/src/androidTest/kotlin/br/app/ui/TelaTest.kt', '-Root', $p)
Check 'verify focused com testItem "--tests {class}": um --tests por classe qualificada (v3.48.1)' $r 0 @('Tests: 2 passed \[--tests br\.app\.agenda\.AgendaTest --tests br\.app\.ui\.TelaTest\]')
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output \"Tests: 1 passed [{tests}]\"", "testItem": "{path}::{class}" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'tests/test_calc.py', '-Root', $p)
Check 'verify testItem fora de src/<conjunto>/: {class} é o nome do arquivo' $r 0 @('Tests: 1 passed \[tests/test_calc\.py::test_calc\]')
# v3.55.0 (B1): verify.focused com objetos — o comando sai do caminho do teste; sem casamento, o item padrão (sem paths).
Put $p '.team-project/guards.json' '{ "verify": { "focused": [ { "command": "Write-Output \"Tests: 1 passed [NODE {tests}]\"", "paths": ["a/**"], "testRoot": "a/" }, "Write-Output \"Tests: 1 passed [PADRAO {tests}]\"" ] } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'a/x.test.mjs,src/y.spec.ts', '-Root', $p)
Check 'v3.55.0 B1: focused por caminho — a/x.test.mjs vai ao comando do paths (testRoot do objeto), src/y.spec.ts ao padrão' $r 0 @('Tests: 1 passed \[NODE x\.test\.mjs\]', 'Tests: 1 passed \[PADRAO src/y\.spec\.ts\]')
Put $p '.team-project/guards.json' '{ "verify": { "focused": [ { "command": "Write-Output \"Tests: 1 passed [NODE {tests}]\"", "paths": ["a/**"] } ] } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'src/y.spec.ts', '-Root', $p)
Check 'v3.55.0 B1: nenhum item casa e não há padrão — erro de uso (exit 2)' $r 2 @('nenhum item de verify\.focused casa o teste src/y\.spec\.ts')
Put $p '.team-project/guards.json' '{ "verify": { "focused": [ "Write-Output \"Tests: 1 passed [UM {tests}]\"", "Write-Output \"Tests: 1 passed [DOIS {tests}]\"" ] } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'a/x.test.mjs,src/y.spec.ts', '-Root', $p)
Check 'v3.55.0 B1: lista de strings (guards.json antigo) segue igual — todo comando leva todos os testes' $r 0 @('Tests: 1 passed \[UM a/x\.test\.mjs src/y\.spec\.ts\]', 'Tests: 1 passed \[DOIS a/x\.test\.mjs src/y\.spec\.ts\]')
# B1 na mutação: a linha de base e o mutante de um teste node:test rodam o comando dele, não o do Karma.
Put $p 'tests/node/n.ps1' 'if ((Get-Content src/calc.ts -Raw) -match "a \+ b") { "Tests: 1 passed" } else { "NODE-RAN Tests: 1 failed"; exit 1 }'
Put $p '.team-project/guards.json' '{ "verify": { "focused": [ { "command": "powershell -NoProfile -File {tests}", "paths": ["tests/node/**"] }, "Write-Output \"KARMA-RAN Tests: 1 passed\"" ], "suite": "Write-Output \"Tests: 1 passed\"" } }'
Put $p $pl ("# Plano`n**Arquivos tocados:** ``src/calc.ts```n``tests/node/n.ps1```n`n**Mutações:**`n- M1 · teste ``tests/node/n.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n## 3. Ambiente`n")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.55.0 B1: mutação de teste node:test roda o comando do paths (e não o padrão)' $r 0 @('M1 src/calc\.ts: ok.*NODE-RAN', '1 de 1 mutação')
# B2: "tests 0" do node:test (formato TAP) e arquivo que o runner não achou são inconclusivos.
Put $p 'tests/node/zero.ps1' '"# tests 0"; "# pass 0"'
Put $p $pl ("# Plano`n**Arquivos tocados:** ``src/calc.ts```n``tests/node/zero.ps1```n`n**Mutações:**`n- M1 · teste ``tests/node/zero.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n## 3. Ambiente`n")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.55.0 B2: node:test com "tests 0" na linha de base é inconclusivo, não ok' $r 1 @('M1 src/calc\.ts: inconclusivo.*tests 0')
# 5d3c. v3.58.2: mutação em observação (verify.watch) — um runner por teste; a 1ª rodada é a linha de base; cada mutante e cada
# restauração são rodadas incrementais; o mutante que não compila sai inconclusivo sem esperar o prazo; a restauração que não volta
# verde derruba a sessão (o resto roda a frio); o runner que não chega à 1ª rodada cai para a frio. Com toda mutação em observação,
# o precheck automático confere só o trecho (sem o verify.compile por mutante).
$p = Join-Path $tmp 'mutacao-watch'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
Put $p 'tests/check.ps1' 'if ((Get-Content src/calc.ts -Raw) -match "a \+ b") { "COLD-RAN Tests: 1 passed" } else { "COLD-RAN Tests: 1 failed"; exit 1 }'
Put $p 'tests/watch.ps1' @'
param($t, $modo = 'normal')
$last = ''; $n = 0
while ($true) {
    $c = $last; try { $c = [System.IO.File]::ReadAllText((Join-Path (Get-Location) 'src/calc.ts')) } catch { }
    if ($c -ne $last) {
        $last = $c; $n++
        [Console]::Out.WriteLine('Application bundle generation complete.')
        if ($c -match 'NAOCOMPILA') { [Console]::Out.WriteLine('src/calc.ts:2:3 - error TS2304: Cannot find name x') }
        elseif ($modo -eq 'instavel' -and $n -gt 2) { [Console]::Out.WriteLine('Chrome: Executed 1 of 1 (1 FAILED) (0.1 secs / 0.1 secs)') }
        elseif ($c -match 'a \+ b') { [Console]::Out.WriteLine("Chrome: Executed 1 of 1 SUCCESS (0.1 secs / 0.1 secs) [$t]") }
        else { [Console]::Out.WriteLine('Chrome: Executed 1 of 1 (1 FAILED) (0.1 secs / 0.1 secs)') }
        [Console]::Out.Flush()
    }
    Start-Sleep -Milliseconds 150
}
'@
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}", "watch": { "command": "powershell -NoProfile -File tests/watch.ps1 {tests}", "runStart": "bundle generation complete" }, "compile": "Write-Output COMPILOU", "suite": "powershell -NoProfile -File tests/check.ps1" } }'
$pl = '.team-project/sprints/1/plan/T-041-export.md'
Put $p $pl ("# Plano`n**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// NAOCOMPILA```n- M3 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// x```n`n## 3. Ambiente`n")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
$vdW = Join-Path $p '.team-project/verify/1/T-041'
$left = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -match 'tests[\\/]watch\.ps1' }).Count
Check 'v3.58.2: mutação em observação — base na 1ª rodada, M1 pega, M2 (não compila) inconclusivo pelo TS2304, M3 decorativa falha; uma sessão; precheck só do trecho; árvore igual' $r 1 @('Precheck \(automático, antes da mutação\).*trecho único; a compilação de cada mutante aparece na própria rodada em observação', 'M1 src/calc\.ts: ok', 'M2 src/calc\.ts: inconclusivo.*TS2304', 'M3 src/calc\.ts: falhou.*decoração', 'em observação \(verify\.watch\): 3 mutação\(ões\).*1 sessão', 'restaurada igual', '^(?![\s\S]*COLD-RAN)', '^(?![\s\S]*ATENÇÃO: o projeto não declara)')
Check 'v3.58.2: a sessão sai no fim (nenhum runner vivo, sem running.json), sem build por mutante e com o log da rodada' @{ Code = $(if (-not $left -and -not (Test-Path (Join-Path $vdW 'running.json')) -and -not (Test-Path (Join-Path $vdW 'precheck-M1.log')) -and ([System.IO.File]::ReadAllText((Join-Path $vdW 'mutation-M1.log'), $utf8) -match 'rodada em observação')) { 0 } else { 1 }); Out = "vivos=$left running=$(Test-Path (Join-Path $vdW 'running.json')) precheck-M1=$(Test-Path (Join-Path $vdW 'precheck-M1.log')) em $([int]$sw.Elapsed.TotalSeconds) s" } 0 @()
$rj = Get-Content (Join-Path $vdW 'result.json') -Raw | ConvertFrom-Json
Check 'v3.58.2: o result.json marca as mutações que rodaram em observação' @{ Code = $(if (@($rj.mutation.items | Where-Object { $_.watch -eq $true }).Count -eq 3) { 0 } else { 1 }); Out = ($rj.mutation.items | ConvertTo-Json -Depth 4) } 0 @()
# Restauração que não volta verde: o "pegou" do M1 não vale e o resto do teste (M3) roda a frio.
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}", "watch": "powershell -NoProfile -File tests/watch.ps1 {tests} instavel", "suite": "powershell -NoProfile -File tests/check.ps1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Only', 'M1,M3', '-Root', $p)
Check 'v3.58.2: restauração vermelha em observação → M1 inconclusivo, sessão encerrada, M3 a frio' $r 1 @('M1 src/calc\.ts: inconclusivo — com o arquivo restaurado, a rodada em observação não voltou verde \(teste reprovado\)', 'M3 src/calc\.ts: falhou.*COLD-RAN', 'observação: M1: .*o resto dele roda a frio', 'restaurada igual')
# Runner que não chega à 1ª rodada (prazo curto): as mutações caem para a frio, com a nota.
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}", "watch": "Write-Output carregando; Start-Sleep 60 # {tests}", "timeoutMinutes": 0.1, "suite": "powershell -NoProfile -File tests/check.ps1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Only', 'M1', '-Root', $p)
Check 'v3.58.2: a observação não chega à 1ª rodada → a frio, com a nota; nenhum processo fica' $r 0 @('M1 src/calc\.ts: ok.*COLD-RAN', 'observação: a observação de tests/check\.ps1 não chegou à 1ª rodada \(timeout\)')
# O tempo esgotado de um comando a frio não conta como "o teste reprovou" (antes: exit 124 → ok).
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File {tests}", "timeoutMinutes": 0.1, "suite": "powershell -NoProfile -File tests/check.ps1" } }'
Put $p 'tests/lento.ps1' 'if ((Get-Content src/calc.ts -Raw) -match "a \+ b") { "Tests: 1 passed" } else { Start-Sleep 60 }'
Put $p $pl ("# Plano`n**Arquivos tocados:** ``src/calc.ts```n``tests/lento.ps1```n`n**Mutações:**`n- M1 · teste ``tests/lento.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n## 3. Ambiente`n")
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.58.2: mutante a frio que estoura o prazo é inconclusivo, não "pego"' $r 1 @('M1 src/calc\.ts: inconclusivo.*TEMPO ESGOTADO')
# v3.51 (D1/D2/D4): tempo limite próprio, árvore de processos encerrada, higiene por ferramenta e falha de ambiente (exit 4).
Put $p '.team-project/guards.json' '{ "verify": { "build": "Start-Process powershell -ArgumentList ''-NoProfile'',''-Command'',''Start-Sleep 90'' -WindowStyle Hidden; Write-Output ''Build succeeded''", "suite": "Start-Sleep 60", "timeoutMinutes": 0.08 } }'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-051', '-Mode', 'full', '-Root', $p)
Check 'verify: filho que deixa processo vivo não prende a espera; suíte que não termina estoura o tempo: exit 4 (ambiente)' $r 4 @('build: exit 0', 'suite: exit 124', 'FALHA DE AMBIENTE', 'ambiente \(suite\): tempo esgotado')
Check 'verify: o tempo total respeita o limite (bem abaixo dos 60 s da suíte e dos 90 s do órfão)' @{ Code = $(if ($sw.Elapsed.TotalSeconds -lt 40) { 0 } else { 1 }); Out = "$([int]$sw.Elapsed.TotalSeconds) s" } 0 @()
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output ''Caused by: java.lang.ClassNotFoundException: worker.org.gradle.process.internal.worker.GradleWorkerMain''; exit 1 # ./gradlew", "lint": "Write-Output (''GO='' + $env:GRADLE_OPTS + '' UH='' + $env:GRADLE_USER_HOME + '' CI='' + $env:CI) # ./gradlew lint e npm", "env": { "GRADLE_USER_HOME": "C:\\gh" } } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-051', '-Mode', 'full', '-Root', $p)
Check 'verify: assinatura do Gradle com perfil acentuado é falha de ambiente (exit 4), com a ação' $r 4 @('ambiente \(build\): o Gradle não carrega o worker', 'GRADLE_USER_HOME')
$lintLog = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/verify/1/T-051/full-lint.log'), $utf8)
Check 'verify: higiene entra no filho (Gradle sem daemon, CI=true no node) e verify.env vence' @{ Code = 0; Out = $lintLog } 0 @('GO=-Dorg.gradle.daemon=false', 'UH=C:\\gh', 'CI=true')
Put $p '.team-project/guards.json' '{ "verify": { "suite": "Write-Output ''Tests: 3 passed'' # ng test" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-051', '-Mode', 'full', '-Root', $p)
Check 'verify: ng test sem --watch=false passa, mas com o aviso de que nunca termina' $r 0 @('tudo exit 0', 'atenção: ng test sem --watch=false')

# v3.51 (F1, D3): executor de cenários e pré-voo do alvo — o que se confere sem emulador nem navegador.
$p = Join-Path $tmp 'accept'; New-Project $p
Put $p '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-001 Abre`nreset`nlaunch`nassert-text texto.raio = 150 km`n`nscenario SC-002 Conta`nlaunch`nassert-count destino.card. = 12`n"
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'accept -ParseOnly: cenários do QA lidos do lugar padrão' $r 0 @('2 cenário\(s\) válidos em 1 arquivo', 'SC-001, SC-002')
Put $p '.team-project/quality-assurance/scenarios/b.scn' "tap antes`nscenario SC-003 Ruim`npular muro`nassert-text texto.raio`n`nscenario SC-001 Repetido`nlaunch`n"
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'accept: cenário malformado sai com arquivo:linha (passo desconhecido, sem "=", id repetido): exit 2' $r 2 @("passo desconhecido 'pular'", "'assert-text' pede '<id> = <valor>'", 'SC-001 definido mais de uma vez')
Remove-Item -LiteralPath (Join-Path $p '.team-project/quality-assurance/scenarios/b.scn') -Force
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Only', 'SC-009', '-Root', $p)
Check 'accept -Only com cenário que não existe: exit 2' $r 2 @('SC-009 pedido em -Only não existe')
Put $p '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9", "startTimeoutSec": 3 } } }'
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-Root', $p)
Check 'target web fora do ar: FALHA DE AMBIENTE (exit 4), com a ação' $r 4 @('FALHA DE AMBIENTE', 'não responde em http://127.0.0.1:9', '-Repair')
Put $p '.team-project/.target-lock' ('{"target":"web","owner":"accept T-777","pid":' + $PID + ',"desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-Target', 'web', '-Root', $p)
Check 'accept com o alvo em uso por outro automatizador: exit 4, sem tocar no alvo' $r 4 @('está em uso por ''accept T-777''')
Put $p '.team-project/.target-lock' '{"target":"web","owner":"accept velho","pid":999999,"desde":"2026-01-01 00:00:00"}'
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-Target', 'web', '-NoRepair', '-Root', $p)
Check 'accept: trava de processo morto é ignorada; sem servidor e sem reparo: exit 4 pelo pré-voo' $r 4 @('FALHA DE AMBIENTE \(web\)', 'não responde')
Check 'accept: a trava é devolvida ao sair' @{ Code = $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/.target-lock')) { 1 } else { 0 }); Out = '' } 0 @()
# v3.51 (A4): métricas do portão do QA, uma linha por regra do nível 1 (Quadro de Verificação §7).
$p = Join-Path $tmp 'quality'; New-Project $p
Put $p 'src/app.ts' "export const a = 1 // TODO melhorar`n// eslint-disable-next-line no-console`nexport const b = 2 // TODO T-041 ok`n"
Put $p '.team-project/guards.json' '{ "quality": { "coverage": "Write-Output ''All files | 72.5 % |''", "lint": "Write-Output ''0 problems''", "architecture": "Write-Output ''erro de dependencia''; exit 1" } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'quality: cobertura abaixo do limiar, regra de dependência quebrada, TODO sem ID e supressão sem motivo: exit 1' $r 1 @('Q11 falhou.*72\.5 % medido × limiar 80', 'Q7 ok', 'Q1 falhou', 'Q6 não configurado', 'Q9 falhou.*src/app\.ts:1', 'Q17 falhou.*src/app\.ts:2', 'quality/1/S1/result\.md')
Put $p 'src/app.ts' "export const a = 1 // TODO T-050 melhorar`n// eslint-disable-next-line no-console -- log de diagnóstico exigido pela regra R12`n// todo o card cabe na linha; Todos os campos vêm do serviço`n"   # v3.57.2 (item 16): "todo" em português não é TODO
Put $p '.team-project/guards.json' '{ "quality": { "coverage": "Write-Output ''Total coverage: 86%''", "coverageThreshold": 85 } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'quality: cobertura acima do limiar configurado, padrões com ID e justificativa, "todo" em português não é TODO (v3.57.2): exit 0' $r 0 @('Q11 ok.*86 % medido × limiar 85', 'Q9 ok', 'Q17 ok', 'regras configuradas ok')
# v3.51 (G1, G2): kanban.md no lugar do burndown.md (o controle das Tasks embaixo) e o kanban.html regravado a cada transição.
$p = Join-Path $tmp 'kanban'; New-Project $p
$bd = Join-Path $p '.team-project/sprints/1/burndown.md'
$kb = Join-Path $p '.team-project/sprints/1/kanban.md'
[System.IO.File]::WriteAllText($kb, "# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText($bd, $utf8).Replace('# Burndown — Sprint 1', '') + "`n## Controle`n`n### Bloqueios e riscos abertos`n`n| # | Task / História | Natureza | Degrau | Quem destrava | Desde |`n|---|---|---|---|---|---|`n| 1 | T-041a | ambiente | par PO+Arquiteto desde 2026-09-02 | PO | 2026-09-02 |`n", $utf8)
Remove-Item -LiteralPath $bd -Force
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'plan', '-Root', $p)
$html = Join-Path $p '.team-project/sprints/1/kanban.html'
Check 'mark com kanban.md: a transição vai ao kanban.md e a tabela Kanban é regravada, sem kanban.html (v3.51.2)' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($kb, $utf8) + "`nHTML=" + $(if (Test-Path -LiteralPath $html) { 'presente' } else { 'ausente' }) } 0 @('Registro em kanban\.md', 'T-041a ⬜ → 🟦', '\| T-041a \|', 'Bloqueios e riscos abertos', '## Rodadas', 'HTML=ausente')
# v3.51.2 (note.md itens 7, 9 e 10): rodadas no kanban.md do sprint; kanban.md e consumption.md do bloco de fix.
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041a","model":"claude-sonnet-5-5","start":"2026-09-03T10:00:00","duration_s":360,"processed":180000,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"developer","work":"F-001","model":"claude-haiku-4-5-20251001","start":"2026-09-03T11:00:00","duration_s":120,"processed":50000,"usd":0.5,"dest":".team-project/fixes/B-001/consumption.md"}' + "`n" + '{"role":"quality-assurance","work":"B-001","model":"claude-sonnet-5-5","start":"2026-09-03T12:00:00","duration_s":240,"processed":90000,"usd":0.9,"dest":".team-project/fixes/B-001/consumption.md"}' + "`n")
$r = Invoke-Check 'kanban.ps1' @('-Root', $p)
Check 'kanban (sprint): seção Rodadas com papel, modelo, custo e tempo, e o total (v3.60.0: a rodada a rodada no consumption.md; v3.73.3: rodada sem usd e sem tipos = — e a nota)' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($kb, $utf8) + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8) } 0 @('1 rodada', '\| dev \| sonnet 5\.5 \| 1 \| — \| — \| — \| 06:00 \|', '\| 2026-09-03 10:00 \| T-041a \| dev \| sonnet 5\.5 \| — \| — \| — \|', '\*\*Total\*\*', '1 rodada\(s\) sem custo')
Put $p '.team-project/fixes/B-001/plan.md' "# B-001 · mini-planos`n`n## F-001 · Data futura`n`n### Arquivos`n- produção: ``src/a.ts```n`n## F-002 · CPF`n`n**Critério que caiu:** C5 — schema`n`n## Verificação do bloco`n"
$r = Invoke-Check 'kanban.ps1' @('-Root', $p, '-Block', 'B-001', '-Init')
$kbB = Join-Path $p '.team-project/fixes/B-001/kanban.md'
Check 'kanban -Block -Init: cria consumption.md e kanban.md; F-001 dev → QA, F-002 em promoção' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($kbB, $utf8) + "`nCONS=" + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/fixes/B-001/consumption.md')) { 'ok' } else { 'ausente' }) } 0 @('consumption\.md e kanban\.md', '\| F-001 \| — \| US\$ 0,50 · 02:00 \| — \| — \| US\$ 0,50 · 02:00 \|', '\| \*\*Consolidado\*\* \| — \| US\$ 0,50 · 02:00 \| US\$ 0,90 · 04:00 \| — \| \*\*US\$ 1,40 · 06:00\*\* \|', '\| F-001 \| ⬜ → 🟨 \|', '\| F-001 \| 🟨 → 🟪 \| 2026-09-03 12:00 \| qa \|', 'F-002 \(promoção\)', '\| qa \| sonnet 5\.5 \| 1 \| US\$ 0,90 \| — \| — \| 04:00 \|', 'CONS=ok')
Put $p '.team-project/fixes/B-001/verdict.md' "# Veredito`n`n## Fechamento`n`n**Fechado em:** 2026-09-04`n`n| F-ID | Estado final |`n|---|---|`n| F-001 | fechada |`n| F-002 | promovida |`n"
$r = Invoke-Check 'kanban.ps1' @('-Root', $p, '-Block', 'B-001')
$r2 = Invoke-Check 'kanban.ps1' @('-Root', $p, '-Block', 'B-001')
Check 'kanban -Block no fechamento: estados finais e Fechado em; depois disso não regrava' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($kbB, $utf8) + "`n" + $r2.Out } 0 @('\| F-001 \| 🟪 → ✅ \| 2026-09-04 \| sessão — fechada \|', 'F-002 \(promovida\)', '\*\*Fechado em:\*\* 2026-09-04', 'bloco B-001 fechado')

# v3.51 (B1, C2): run.ps1 — a próxima ação do sprint sai do quadro e do disco, pronta para a sessão executar.
$p = Join-Path $tmp 'run-sem-alvo'; New-Project $p
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next sem alvo (guards.json sem targets): não pede .scn, vai aos planos e marca 🟦 (v3.51.4)' $r 0 @('planos da História H-014', "mark: T-041a $($e.todo) → $($e.plan)")
$p = Join-Path $tmp 'run'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next: sem .scn, o preparo começa pelos cenários executáveis da História (QA)' $r 0 @('preparo da construção — cenários executáveis da História H-014', 'SC-014', 'team:quality-assurance')
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "scenario SC-014 Exporta`nlaunch`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next: com os cenários e sem ficha no breakdown, o Arquiteto escreve antes as fichas que faltam (v3.67.11)' $r 0 @('fichas que faltam no breakdown antes dos planos da História H-014 \(T-041a\)', 'team:architect', 'Não escreva plano')
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next: preparo completo, a Task em andamento vai ao executor de Task (C3), sem run_in_background (C1)' $r 0 @('construir T-041 — .*\(executor de Task\)', 'subagent_type "team:task-runner".*dispare e encerre o turno', 'run\.ps1 start -Task T-041', 'ao voltar: run\.ps1 next')
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
Check 'run handoff: cartão de passagem curto com plano, cenários e o comando do accept' @{ Code = $r.Code; Out = $(if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) + "`nKB=" + [int]((Get-Item -LiteralPath $card).Length / 1024) } else { 'sem cartão' }) } 0 @('Cartão de passagem — T-041', 'accept\.ps1 -Task T-041 -Scenarios \.team-project/quality-assurance/scenarios/H-014\.scn -Only SC-014', 'KB=[0-2]\b')

# 5d1b. v3.53.2 (sprint 5 do garden): cenário provado por teste "(teste)" não pede .scn nem accept; cenário que aguarda a
# Task que cria os nomes de teste ("# aguarda T-041: SC-016" no .scn) não trava o preparo e segura só a Task que o cita.
$p = Join-Path $tmp 'cenarios'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$sb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb 'SC-014 (novo)' 'SC-014 (novo) · SC-015 (teste)'
Edit-File $sb 'nenhum aplicável — refatoração interna' 'SC-016'
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "# aguarda T-041: SC-016`nscenario SC-014 Exporta`nlaunch`nassert-exists x`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.2: (teste) e "aguarda" não travam o preparo — segue aos planos sem pedir .scn' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'cenários executáveis') { "`nPEDIU-SCN" } else { '' }) } 0 @('fichas que faltam no breakdown antes dos planos da História H-014', '^(?![\s\S]*PEDIU-SCN)')
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
Check 'v3.53.2: cartão — accept só do cenário de tela; o (teste) aparece como prova pelo plano' @{ Code = $r.Code; Out = $(if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }) } 0 @('accept\.ps1 -Task T-041 -Scenarios \.team-project/quality-assurance/scenarios/H-014\.scn -Only SC-014`', 'por teste do plano, sem accept: SC-015')
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File $sb '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
Edit-File $sb "| $($e.qa) T-041 | Endpoint de exportação | 1 | dev | — |" "| $($e.todo) T-041 | Endpoint de exportação | 1 | dev | T-041a |"
Edit-File $sb "| T-041 | [``plan/T-041a-x.md``]" "| — | [``plan/T-041a-x.md``]"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.2: Task cujo cenário aguarda outra Task não é construída antes dela (o bloqueio aparece; v3.57.0: o ciclo T-041 ↔ T-041a é dito e a Task não espera por si mesma)' $r 3 @('nenhuma Task elegível — .*T-041a espera T-041', 'CICLO de espera: (T-041 → T-041a → T-041|T-041a → T-041 → T-041a)', '^(?![\s\S]*T-041 espera T-041a,T-041)')
$arpB = Join-Path $p '.team-project/.ask-route'
Check 'v3.58.3: nenhuma Task elegível grava a rota "bloqueio" — o formulário de R25 (c) passa pela G24' @{ Code = 0; Out = $(if (Test-Path -LiteralPath $arpB) { [System.IO.File]::ReadAllText($arpB, $utf8) } else { 'ausente' }) } 0 @('"rota":"bloqueio"', '"task":"[^"]*T-041', 'degrau 1')
Edit-File $sb "| $($e.todo) T-041 | Endpoint de exportação | 1 | dev | T-041a |" "| $($e.ok) T-041 | Endpoint de exportação | 1 | dev | — |"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.2: fechada a Task que cria os nomes, o next pede o cenário que aguardava (QA)' $r 0 @('cenários executáveis da História H-014', 'SC-016', "aguarda <T-ID>")
$pl = '.team-project/sprints/1/plan/T-041a-x.md'
Put $p $pl ("# Plano`n**Cenários:** SC-014, SC-016, SC-015 (teste)`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 6. Testes`nsem prova: x`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.2 regra 23: cenário que aguarda conta como declarado; (teste) fica fora do .scn' $r 0 @('\| cenários \| ok.*SC-014.*SC-016 \(aguarda T-041\); por teste: SC-015')
# v3.57.7 (sprint 6 do garden, T-067): o plano cita o ID sem o "(teste)" e o .scn o declara "# SC-015 (teste) …" → vale; ID
# sem definição e sem a declaração (SC-099) continua reprovando.
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "# aguarda T-041: SC-016`n# SC-015 (teste) total do export: export.spec.ts`nscenario SC-014 Exporta`nlaunch`nassert-exists x`n"
Put $p $pl ([System.IO.File]::ReadAllText((Join-Path $p $pl), $utf8).Replace('SC-015 (teste)', 'SC-015'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.7 regra 23: ID sem "(teste)" no plano, declarado "(teste)" no .scn → ok, e a linha diz o porquê' $r 0 @('\| cenários \| ok.*SC-014.*por teste: SC-015 \(SC-015 declarados \(teste\) no \.scn\)')
Put $p $pl ([System.IO.File]::ReadAllText((Join-Path $p $pl), $utf8).Replace('SC-014, SC-016, SC-015', 'SC-014, SC-016, SC-015, SC-099'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.7 regra 23: ID sem definição nem declaração (teste) no .scn continua reprovando' $r 1 @('\| cenários \| falhou.*sem definição nos \.scn: SC-099 \|')
# v3.67.4 (sprint 8 do garden, H-AA): a declaração "# teste: SC-… — <por quê>" do QA no .scn basta — o plan.ps1 a aceita.
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "# aguarda T-041: SC-016`n# teste: SC-015 — total do export, teste de serviço`nscenario SC-014 Exporta`nlaunch`nassert-exists x`n"
Put $p $pl ([System.IO.File]::ReadAllText((Join-Path $p $pl), $utf8).Replace(', SC-099', ''))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.67.4 regra 23: "# teste: SC-015 — …" no .scn vale como a declaração (teste)' $r 0 @('\| cenários \| ok.*SC-015 declarados \(teste\) no \.scn')

# 5d1c. v3.67.4 (sprint 8 do garden): o next leva o "(teste)" do .scn ao quadro e ao run-log, e não repete o mesmo pedido ao QA.
$p = Join-Path $tmp 'cenarios-teste'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$sb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$rl = Join-Path $p '.team-project/sprints/1/run-log.md'
Edit-File $sb 'SC-014 (novo)' 'SC-014 (novo) · SC-015 · SC-017'
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "scenario SC-014 Exporta`nlaunch`nassert-exists x`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.4: o pedido ao QA manda declarar "# teste:" no .scn e traz o raise pronto para o 🔺 GAP' $r 0 @('cenários executáveis da História H-014', 'SC-015, SC-017', "# teste: SC-…, SC-… — <por quê>", 'impasse\.ps1 raise -Type technical -Part H-014 -Subject cenarios-h-014 -Origin quality-assurance')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.4: o mesmo pedido pela 2ª vez não volta ao QA — vai ao Arquiteto com o raise' $r 0 @('preparo parado — o QA voltou sem escrever nem declarar SC-015, SC-017', 'não dispare o QA de novo', 'impasse\.ps1 raise -Type technical -Part H-014', 'team:architect', "# aguarda <T-ID>: SC-…", '^(?![\s\S]*team:quality-assurance)')
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "# teste: SC-015 — total do export, serviço`n# SC-017 (teste) render real em três tamanhos de letra`nscenario SC-014 Exporta`nlaunch`nassert-exists x`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$bt = [System.IO.File]::ReadAllText($sb, $utf8); $lt = if (Test-Path -LiteralPath $rl) { [System.IO.File]::ReadAllText($rl, $utf8) } else { '' }
Check 'v3.67.4: com a declaração no .scn, o next marca (teste) no quadro e no run-log e segue aos planos' @{ Code = $r.Code; Out = $r.Out + "`nQUADRO: " + $(if ($bt -match 'SC-015 \(teste\) · SC-017 \(teste\)') { 'marcado' } else { 'sem marca' }) + "`nLOG: " + $lt } 0 @('cenários \(teste\) declarados pelo QA no \.scn: SC-015, SC-017', 'planos da História H-014', 'QUADRO: marcado', 'LOG:[\s\S]*H-014 \| cenários provados por teste, declarados pelo QA no \.scn: SC-015, SC-017[^|]*\| SC-015: total do export, serviço; SC-017: render real')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$lt2 = [System.IO.File]::ReadAllText($rl, $utf8)
Check 'v3.67.4: o next seguinte não repete a marca nem a linha do run-log' @{ Code = $r.Code; Out = $r.Out + "`nLINHAS=" + ([regex]::Matches($lt2, 'declarados pelo QA no \.scn')).Count } 0 @('planos da História H-014', 'LINHAS=1\b', '^(?![\s\S]*o next marcou a coluna)')

# 5d1d. v3.67.11 (garden S8): "fichas de S0 mantidas" no breakdown do sprint não é ficha — o run lê só o S<n>.md; com a ficha
# copiada para cá, o preparo segue por Task.
$pfr = Join-Path $tmp 'ficha-ref'; New-Project $pfr
Put $pfr '.team-project/architect/breakdown/S0.md' $bdText.Replace('Sprint 1', 'Sprint 0')
Put $pfr '.team-project/architect/breakdown/S1.md' "# Quebra — Sprint 1`n`n## H-014 Exportar`n`nFichas de S0 mantidas (``breakdown/S0.md``).`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pfr)
Check 'v3.67.11: ficha "mantida" por referência a outro sprint conta como faltando → pedido das fichas' $r 0 @('fichas que faltam no breakdown antes dos planos da História H-014 \(T-041a\)', '^(?![\s\S]*numa instância do Arquiteto)')
Put $pfr '.team-project/architect/breakdown/S1.md' $bdText
Put $pfr 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n"); Put $pfr 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 4. Camadas`nX`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pfr)
Check 'v3.67.11: com a ficha escrita no breakdown do sprint, o next segue pela ficha, um Arquiteto por Task' $r 0 @('plano da T-041a \(História H-014\) pela ficha, um Arquiteto por Task', '^(?![\s\S]*fichas que faltam)')

# 5d2. v3.53 (note.md itens 7 e 8): Task com ficha no breakdown → um Arquiteto por Task, que abre só o recorte da ficha.
$p = Join-Path $tmp 'ficha'; New-Project $p
Put $p '.team-project/architect/breakdown/S1.md' $bdText
$fc = Join-Path $p '.team-project/sprints/1/handoff/T-041a-ficha.md'
# v3.53.2: a ficha se confere ANTES do Arquiteto — caminho que não existe (o nome de classe em Fontes não é caminho).
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.2: ficha com caminho que não existe → corrigir a ficha antes do plano (nome de classe em Fontes não conta)' @{ Code = $r.Code; Out = $r.Out + "`nrecorte=" + (Test-Path -LiteralPath $fc) } 0 @('corrigir a ficha da T-041a antes do plano — caminho que não existe: src/a\.ts, docs/sdd/03-architecture\.md \(', 'Não escreva plano', 'recorte=False')
Check 'v3.53.2: IExporter em Fontes não é caminho' @{ Code = 0; Out = $(if ($r.Out -match 'IExporter') { 'contou' } else { 'ignorado' }) } 0 @('ignorado')
Put $p '.team-project/architect/breakdown/S1.md' ($bdText -replace 'Arquivos previstos:\*\* 2', 'Arquivos previstos:** 9')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.2: ficha que prevê 9 arquivos → dividir a Task antes do plano (Arquiteto curto, sessão troca a linha)' $r 0 @('dividir a T-041a antes do plano — a ficha prevê 9 arquivos \(máximo 6\)', 'Divida-a em T-041b, T-041c ','Não escreva plano', 'troca a linha da T-041a no Sprint Backlog')
Put $p '.team-project/architect/breakdown/S1.md' $bdText
$pl = '.team-project/sprints/1/plan/T-041a-x.md'
$fbase = "**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 6. Testes`nsem prova: x`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n"
Put $p $pl ("# Plano de Implementação — T-041a Variante`n" + $fbase)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53 regra 28: sem Li além da ficha, sem o nome comum e a ficha com caminho que não existe: exit 1' $r 1 @('\| ficha \| falhou.*sem \*\*Li além da ficha:\*\*.*export_job.*caminho que não existe.*src/a\.ts, docs/sdd/03-architecture\.md')
Put $p 'src/a.ts' "export const a = 1`n"; Put $p 'docs/sdd/03-architecture.md' "# Arquitetura`n"
Remove-Item -LiteralPath (Join-Path $p $pl) -Force
# v3.60.0: a faixa da ficha que passa do fim do arquivo (src/a.ts:3 num arquivo de 1 linha) se corrige antes do plano.
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.60.0: faixa da ficha fora do arquivo → corrigir a ficha antes do plano (Grep, faixa nova caminho:a-b)' @{ Code = $r.Code; Out = $r.Out + "`nrecorte=" + (Test-Path -LiteralPath $fc) } 0 @('corrigir a ficha da T-041a antes do plano — faixa fora do arquivo: src/a\.ts:3 \(1 linhas\)', 'escreva a faixa nova como caminho:a-b', 'Não escreva plano', 'recorte=False')
Put $p 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n")
Put $p 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 3. Antes`nTEXTO-ANTES`n`n## 4. Camadas`nCAMADA-DOMINIO no centro`n`n### 4.1 Detalhe`nDETALHE-41`n`n## 5. Depois`nTEXTO-DEPOIS`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$fcText = if (Test-Path -LiteralPath $fc) { [System.IO.File]::ReadAllText($fc, $utf8) } else { 'sem ficha' }
Check 'v3.53: Task com ficha → plano por Task pela ficha, sem abrir o plan.ps1; v3.53.2: resumo da dependência no recorte, sem corte; v3.60.0: ficha e context.md numa chamada, o que faltar numa chamada só' @{ Code = $r.Code; Out = $r.Out + "`n" + $fcText } 0 @('plano da T-041a \(História H-014\) pela ficha, um Arquiteto por Task', 'handoff/T-041a-ficha\.md e o \.team-project/architect/context\.md, os dois na mesma chamada', 'resumo do plano da dependência \(\.team-project/sprints/1/plan/T-041-export\.md', 'A ficha já traz os trechos do código e das fontes', 'sem abrir o template inteiro', 'peça tudo numa chamada só', 'não o corte por tamanho', 'Li além da ficha', 'Não abra o plan\.ps1', '### Decisões comuns — H-014', '### Ficha T-041a', '## Plano da dependência — resumo de `\.team-project/sprints/1/plan/T-041-export\.md`', '# Plano de Implementação — T-041 Endpoint', 'Passos/blocos:\*\*\s+- Passo 1 — endpoint')
Check 'v3.53: o recorte leva só a ficha da Task (não a da outra História)' @{ Code = 0; Out = $(if ($fcText -notmatch 'T-099') { 'só a ficha' } else { 'vazou' }) } 0 @('só a ficha')
Check 'v3.60.0: o recorte traz os trechos — caminho:linha vira 40 linhas numeradas; §4 do SDD só a seção (com a 4.1); o standard do plugin' @{ Code = 0; Out = $fcText } 0 @('## Trechos que a ficha aponta', '### `src/a\.ts` — linhas 1–40 de 60 · padrão a espelhar', '(?m)^ 3  export const v3 = 3$', '(?m)^40  export const v40 = 40$', '### `docs/sdd/03-architecture\.md` — linhas 6–11 de 13', 'CAMADA-DOMINIO', 'DETALHE-41', '### `standards/implementation-principles\.md` — linhas \d+–\d+ de \d+', '^(?![\s\S]*v41 = 41)(?![\s\S]*TEXTO-DEPOIS)(?![\s\S]*TEXTO-ANTES)')
$tplLen = [System.IO.File]::ReadAllText((Join-Path $checks '..\..\roles\architect\templates\implementation-plan.md'), $utf8).Length
$gi = $fcText.IndexOf('## Guia de escrita do plano')
Check 'v3.60.0: o recorte traz o guia de escrita — esqueleto e uma linha por regra com a linha no template, sem o exemplo, menor que o template' @{ Code = 0; Out = $fcText + "`nGUIA=" + $(if ($gi -ge 0 -and ($fcText.Length - $gi) -lt 0.65 * $tplLen) { 'enxuto' } else { 'grande' }) } 0 @('## Guia de escrita do plano', '### Esqueleto', '# Plano de Implementação — <T-ID> <título da Task>', '28\. ✓ \*\*Plano pela ficha.*\*\(l\. \d+\)\*', '### Variante leve', 'GUIA=enxuto', '^(?![\s\S]*Chave de assinatura obrigatória)')
# v3.60.0: faixa exata e faixa extra do mesmo arquivo na linha (`:c-d`) — só as linhas pedidas.
Put $p '.team-project/architect/breakdown/S1.md' ($bdText.Replace('`src/a.ts:3` — padrão a espelhar', '`src/a.ts:10-12` — padrão a espelhar (`:50-52`)'))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$fcText = if (Test-Path -LiteralPath $fc) { [System.IO.File]::ReadAllText($fc, $utf8) } else { 'sem ficha' }
Check 'v3.60.0: faixa exata e faixa extra na mesma linha → só as linhas pedidas' @{ Code = $r.Code; Out = $fcText } 0 @('### `src/a\.ts` — linhas 10–12, 50–52 de 60', '(?m)^12  export const v12 = 12$', '(?m)^51  export const v51 = 51$', '^(?![\s\S]*v13 = 13)(?![\s\S]*v49 = 49)')
Put $p '.team-project/architect/breakdown/S1.md' $bdText
# v3.60.0 (pergunta do stakeholder: "uma tarefa pode modificar o código e assim as referências irão quebrar"): as linhas da
# ficha são as do código no início do sprint; o git as traz para hoje. No garden (S6), 6 de 60 faixas tinham andado até o
# plano — `migracoes.ts:1131` 80 linhas. Base = último commit antes da 1ª linha do run-log.md; ficha corrigida no run, o
# commit da correção (.ficha-base.json).
$pg = Join-Path $tmp 'ficha-git'; New-Project $pg
Put $pg '.team-project/architect/breakdown/S1.md' ($bdText.Replace('`src/a.ts:3` — padrão a espelhar', '`src/a.ts:10-12` — padrão a espelhar'))
Put $pg 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n")
Put $pg 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 4. Camadas`nX`n"; Put $pg '.gitignore' ".team-project/`n"
$ErrorActionPreference = 'Continue'   # aviso do git no stderr (fim de linha) não é falha do teste
& git -C $pg init -q 2>$null; & git -C $pg config user.email t@t 2>$null; & git -C $pg config user.name t 2>$null; & git -C $pg config core.autocrlf false 2>$null
$env:GIT_AUTHOR_DATE = '2026-01-01T10:00:00'; $env:GIT_COMMITTER_DATE = '2026-01-01T10:00:00'
& git -C $pg add -A 2>$null; & git -C $pg commit -qm 'base do sprint' 2>$null
Put $pg '.team-project/sprints/1/run-log.md' "# Run-log`n`n| quando | item | decisão |`n|---|---|---|`n| 2026-01-02 09:00 | sprint 1 · run | Run iniciado |`n"
Put $pg 'src/a.ts' ((@(1..5 | ForEach-Object { "// novo $_" }) + @(1..60 | ForEach-Object { "export const v$_ = $_" })) -join "`n")
$env:GIT_AUTHOR_DATE = '2026-01-03T10:00:00'; $env:GIT_COMMITTER_DATE = '2026-01-03T10:00:00'
& git -C $pg commit -qam 'T-041: cabeçalho novo em a.ts' 2>$null
Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
$ErrorActionPreference = 'Stop'
$fcg = Join-Path $pg '.team-project/sprints/1/handoff/T-041a-ficha.md'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pg)
$fcText = if (Test-Path -LiteralPath $fcg) { [System.IO.File]::ReadAllText($fcg, $utf8) } else { 'sem ficha' }
Check 'v3.60.0: Task anterior empurrou o código 5 linhas → a faixa 10-12 da ficha vira 15-17, com a nota e a Task que mudou' @{ Code = $r.Code; Out = $fcText } 0 @('### `src/a\.ts` — linhas 15–17 de 65', 'linhas da ficha deslocadas desde a Planning \(por T-041\): 10-12 → 15-17', '(?m)^15  export const v10 = 10$', '(?m)^17  export const v12 = 12$', '^(?![\s\S]*v13 = 13)(?![\s\S]*novo 5)')
Put $pg 'src/a.ts' ((@(1..5 | ForEach-Object { "// novo $_" }) + @(1..60 | ForEach-Object { if ($_ -eq 11) { 'export const v11 = 1100 // mudou' } else { "export const v$_ = $_" } })) -join "`n")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pg)
$fcText = if (Test-Path -LiteralPath $fcg) { [System.IO.File]::ReadAllText($fcg, $utf8) } else { 'sem ficha' }
Check 'v3.60.0: o próprio trecho mudou desde a Planning → copia o de hoje, com ⚠ para conferir' @{ Code = $r.Code; Out = $fcText } 0 @('⚠ trecho alterado desde a Planning \(por T-041\): 10-12 — o copiado é o de hoje', '(?m)^16  export const v11 = 1100 // mudou$')
$ErrorActionPreference = 'Continue'; & git -C $pg checkout -q -- src/a.ts 2>$null; $hdSha = "$(& git -C $pg rev-parse HEAD 2>$null)".Trim(); $ErrorActionPreference = 'Stop'
Put $pg '.team-project/architect/breakdown/S1.md' ($bdText.Replace('`src/a.ts:3` — padrão a espelhar', '`src/a.ts:90-95` — padrão a espelhar'))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pg)
$fbj = Join-Path $pg '.team-project/sprints/1/.ficha-base.json'
Check 'v3.60.0: faixa fora do arquivo → correção da ficha, e a base dela passa a ser o commit da correção' @{ Code = $r.Code; Out = $r.Out + "`nBASE=" + $(if (Test-Path -LiteralPath $fbj) { [System.IO.File]::ReadAllText($fbj, $utf8) } else { 'sem' }) } 0 @('faixa fora do arquivo: src/a\.ts:90-95 \(65 linhas\)', "BASE=\{`"T-041a`":`"$hdSha`"\}")
Put $pg '.team-project/architect/breakdown/S1.md' ($bdText.Replace('`src/a.ts:3` — padrão a espelhar', '`src/a.ts:15-17` — padrão a espelhar'))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pg)
$fcText = if (Test-Path -LiteralPath $fcg) { [System.IO.File]::ReadAllText($fcg, $utf8) } else { 'sem ficha' }
Check 'v3.60.0: ficha corrigida pelas linhas de hoje não é deslocada de novo' @{ Code = $r.Code; Out = $fcText } 0 @('### `src/a\.ts` — linhas 15–17 de 65 · padrão a espelhar', '(?m)^15  export const v10 = 10$', '^(?![\s\S]*deslocadas desde a Planning)')

# v3.60.0 (pedido do stakeholder, 15/11/2026): acompanhamento — a Série, o Registro de transições, a Rodada a rodada e a
# Espera de comando vão ao consumption.md; o kanban.md ganha a previsão de cada parte, o farol do prazo e o Burndown visual.
# Agora fixo (TEAM_SCHEDULE_NOW): T-041 (1) pronta em 04/09 10:00, abertura 01/09 10:00 → 74 h por dia estimado; a T-041a (1)
# termina 07/09 14:00; Janela até 10/09 → folga de 82 h > 15 % de 230 h → Adiantado.
$pk = Join-Path $tmp 'acompanha'; New-Project $pk
Edit-File (Join-Path $pk '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 | Endpoint" "| $($e.ok) T-041 | Endpoint"
Remove-Item -LiteralPath (Join-Path $pk '.team-project/sprints/1/burndown.md') -Force
Put $pk '.team-project/sprints/1/kanban.md' "# Kanban — Sprint 1`n`n## Kanban`n`n## Controle`n`n### Bloqueios e riscos abertos`n`n| # | Task / História | Natureza | Degrau | Quem destrava | Desde |`n|---|---|---|---|---|---|`n`n## Linha de base`n`n| | |`n|---|---|`n| **Sprint** | 1 |`n| **Janela** | 2026-09-01 → 2026-09-10 |`n`n## Série`n`n| Dia | Data | Evento | Est. restante | Tasks restantes |`n|---|---|---|---|---|`n| 0 | 2026-09-01 | pacote aprovado | 2 | 2 |`n| 0 | 2026-09-01 10:00 | T-041 $($e.todo) → $($e.plan) | 2 | 2 |`n| 1 | 2026-09-02 09:00 | T-041 $($e.plan) → $($e.build) | 2 | 2 |`n| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |`n| 3 | 2026-09-04 10:00 | T-041 $($e.qa) → $($e.ok) | 1 | 1 |`n`n## Registro de transições (R24)`n`n| Task | De → Para | Quando | Por quem |`n|---|---|---|---|`n| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |`n| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |`n| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |`n| T-041 | $($e.qa) → $($e.ok) | 2026-09-04 10:00 | SM |`n`n## Rodadas`n"
Put $pk '.team-project/verify/1/T-041/time.jsonl' "{`"mode`":`"full`",`"seconds`":125}`n"
$env:TEAM_SCHEDULE_NOW = '2026-09-04 12:00'
$r = Invoke-Check 'kanban.ps1' @('-Root', $pk)
$kbA = [System.IO.File]::ReadAllText((Join-Path $pk '.team-project/sprints/1/kanban.md'), $utf8)
$csA = [System.IO.File]::ReadAllText((Join-Path $pk '.team-project/sprints/1/consumption.md'), $utf8)
Check 'v3.60.0: Série, Registro, Rodada a rodada e Espera de comando vão ao consumption.md; o kanban.md fica sem elas' @{ Code = $r.Code; Out = "@@KANBAN@@`n$kbA`n@@CONSUMO@@`n$csA" } 0 @('(?ms)@@CONSUMO@@.*^## Série\r?\n.*\| 3 \| 2026-09-04 10:00 \| T-041', '(?ms)@@CONSUMO@@.*^## Registro de transições \(R24\)\r?\n.*\| T-041 \| \S+ → \S+ \| 2026-09-04 10:00 \| SM \|', '(?ms)@@CONSUMO@@.*^## Rodada a rodada', '(?ms)@@CONSUMO@@.*^## Espera de comando.*\| T-041 \| 1 \| — \| 02:05 \| — \| \*\*02:05\*\* \|', '(?ms)@@CONSUMO@@.*^## Registro\r?\n\| Data \| Papel', '(?m)\A(?![\s\S]*@@KANBAN@@[\s\S]*^## S[ée]rie[\s\S]*@@CONSUMO@@)(?![\s\S]*@@KANBAN@@[\s\S]*^## Registro de transi[\s\S]*@@CONSUMO@@)(?![\s\S]*@@KANBAN@@[\s\S]*### Rodada a rodada[\s\S]*@@CONSUMO@@)')
Check 'v3.60.0: o Kanban traz quanto falta de cada parte aberta e quando termina, pelo ritmo medido (74 h por dia estimado)' @{ Code = $r.Code; Out = $kbA } 0 @('\(T-041a\) · falta ~3,1 dias · termina por volta de 07/09 às 14:00')
Check 'v3.60.0: farol no Resumo e no Burndown — Adiantado, previsão 07/09 14:00, prazo pela Janela (fim do dia 10/09)' @{ Code = $r.Code; Out = $kbA } 0 @('(?m)^- \*\*Prazo:\*\* 🔵 Adiantado — previsão de término 07/09 às 14:00 \(faltam ~3,1 dias de relógio\); prazo 10/09 \(fim do dia\), o fim do sprint\.', '(?ms)^## Kanban.*^## Burndown.*^## Controle', '- \*\*Ritmo medido:\*\* 1 dias estimados prontos em ~3,1 dias de relógio desde a abertura — ~3,1 dias por dia estimado')
Check 'v3.60.0: Burndown visual — Mermaid com a linha ideal (cinza) e a real (azul), legenda em texto e a tabela por dia' @{ Code = $r.Code; Out = $kbA } 0 @('\*\*Legenda:\*\* linha azul = restante real · linha cinza = ritmo ideal até o prazo', '"plotColorPalette": "#9a9993, #2a78d6"', '(?m)^xychart-beta$', 'x-axis \["01/09", "02/09", "03/09", "04/09", "05/09", "06/09", "07/09", "08/09", "09/09", "10/09"\]', 'y-axis "Restante" 0 --> 2', '(?m)^    line \[2, 1\.78, 1\.56, 1\.33, 1\.11, 0\.89, 0\.67, 0\.44, 0\.22, 0\]$', '(?m)^    line \[2, 2, 2, 1\]$', '^(?![\s\S]*\| Dia \| Data \| Restante)')
$env:TEAM_SCHEDULE_NOW = '2026-09-12 10:00'
$r = Invoke-Check 'kanban.ps1' @('-Root', $pk)
$kbA = [System.IO.File]::ReadAllText((Join-Path $pk '.team-project/sprints/1/kanban.md'), $utf8)
Check 'v3.60.0: com o prazo vencido e parte aberta → Atrasado' @{ Code = $r.Code; Out = $kbA } 0 @('(?m)^- \*\*Prazo:\*\* 🔴 Atrasado — previsão de término')
Remove-Item Env:TEAM_SCHEDULE_NOW -ErrorAction SilentlyContinue

# v3.78.0 (pedido do stakeholder, 15/12/2026; garden S9): o consumption.md com a Série e o Registro vazios do modelo — a linha 0
# e as linhas do kanban.md vão para lá (sem repetir a que já está) e saem do quadro; o burndown conta o restante pelo Registro
# (a Série de lá diz "---" e 0, como no garden); a tabela "Decisões pendentes do stakeholder" sai da §7, como o "Precisa de você".
$p78 = Join-Path $tmp 'v3780-quadro'; New-Project $p78
Edit-File (Join-Path $p78 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 | Endpoint" "| $($e.ok) T-041 | Endpoint"
Remove-Item -LiteralPath (Join-Path $p78 '.team-project/sprints/1/burndown.md') -Force
Put $p78 '.team-project/sprints/1/kanban.md' "# Kanban — Sprint 1`n`n## Kanban`n`n## Controle`n`n### Bloqueios e riscos abertos`n`n| # | Task / História | Natureza | Degrau | Quem destrava | Desde |`n|---|---|---|---|---|---|`n`n### Decisões pendentes do stakeholder`n`n| # | Decisão pendente | Por que o degrau 1 não fechou | Task(s) que destrava | Desde |`n|---|---|---|---|---|`n`n### Decisões do time`n`n## Linha de base`n`n| | |`n|---|---|`n| **Sprint** | 1 |`n| **Janela** | 2026-09-01 → 2026-09-10 |`n`n## Série`n`n| Dia | Data | Evento | Est. restante | Tasks restantes |`n|---|---|---|---|---|`n| 0 | 2026-09-01 | pacote aprovado | 2 | 2 |`n`n## Registro de transições (R24)`n`n| Task | De → Para | Quando | Por quem |`n|---|---|---|---|`n| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |`n`n## Rodadas`n"
Put $p78 '.team-project/sprints/1/consumption.md' "# Consumo — Sprint 1`n`n## Registro`n| Data | Papel | Modelo | Comando | Task/História | Categoria | Unidade | Tokens | Duração | Nota |`n|---|---|---|---|---|---|---|---|---|---|`n`n## Série`n*(do modelo)*`n`n| Dia | Data | Evento | Est. restante | Tasks restantes |`n|---|---|---|---|---|`n| --- | 2026-09-01 10:00 | T-041 $($e.todo) → $($e.plan) | --- | --- |`n| 1 | 2026-09-02 09:00 | T-041 $($e.plan) → $($e.build) | 0 | 0 |`n| 3 | 2026-09-04 10:00 | T-041 $($e.qa) → $($e.ok) | 0 | 0 |`n`n## Registro de transições (R24)`n`n| Task | De → Para | Quando | Por quem |`n|---|---|---|---|`n| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |`n| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |`n| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |`n| T-041 | $($e.qa) → $($e.ok) | 2026-09-04 10:00 | SM |`n"
Edit-File (Join-Path $p78 '.team-project/README.md') "1. nenhuma" "1. [RESOLVIDO em 2026-09-01 — sim] [ACME · S1 · T-041] Pode? — 2026-09-01 08:00`n2. [ACME · S1 · T-041a] Qual formato do arquivo exportado? — material: docs/x.md — 2026-09-02 10:30`n3. [ACME · S0 · gaps] Os gaps baixos ficam como risco? — 2026-08-20 09:00"
$env:TEAM_SCHEDULE_NOW = '2026-09-04 12:00'
$r = Invoke-Check 'kanban.ps1' @('-Root', $p78)
Remove-Item Env:TEAM_SCHEDULE_NOW -ErrorAction SilentlyContinue
$kb78 = [System.IO.File]::ReadAllText((Join-Path $p78 '.team-project/sprints/1/kanban.md'), $utf8)
$cs78 = [System.IO.File]::ReadAllText((Join-Path $p78 '.team-project/sprints/1/consumption.md'), $utf8)
Check 'v3.78.0: com a Série e o Registro já no consumption.md, a linha 0 vai ao começo da tabela de lá, a linha repetida não, e as duas seções saem do kanban.md' @{ Code = $r.Code; Out = "@@KANBAN@@`n$kb78`n@@CONSUMO@@`n$cs78" } 0 @('(?ms)@@CONSUMO@@.*^## Série\r?\n\*\(do modelo\)\*\r?\n\r?\n\| Dia \|[^\r\n]*\r?\n\|---[^\r\n]*\r?\n\| 0 \| 2026-09-01 \| pacote aprovado \| 2 \| 2 \|\r?\n\| --- \| 2026-09-01 10:00', '(?s)\A(?!.*@@CONSUMO@@.*T-041 \| \S+ → 🟦 \| 2026-09-01 10:00 \| Arquiteto \|.*T-041 \| \S+ → 🟦 \| 2026-09-01 10:00 \| Arquiteto \|)', '(?s)\A(?!.*@@KANBAN@@.*^## (S[ée]rie|Registro de transi).*@@CONSUMO@@)')
Check 'v3.78.0: o Burndown pelo Registro (a Série de lá diz "---" e 0) — 2, 2, 2 e 1 —, sem a tabela por dia' @{ Code = $r.Code; Out = $kb78 } 0 @('(?m)^    line \[2, 2, 2, 1\]$', '^(?![\s\S]*\| Dia \| Data \| Restante)')
Check 'v3.78.0: "Decisões pendentes do stakeholder" gerada da §7 — as abertas, de qualquer sprint, com onde e desde; a resolvida fora; o Resumo conta as mesmas' @{ Code = $r.Code; Out = $kb78 } 0 @('(?m)^\| §7 \| Decisão pendente \| Onde \| Desde \|$', '(?m)^\| 2 \| Qual formato do arquivo exportado\? \| S1 · T-041a \| 02/09/2026 \|$', '(?m)^\| 3 \| Os gaps baixos ficam como risco\? \| S0 · gaps \| 20/08/2026 \|$', '^(?![\s\S]*(\| 1 \| Pode|Por que o degrau 1 não fechou))', '- \*\*Precisa de você:\*\* 2 decisões na lista de pendências \(README §7, listadas em Controle › Decisões pendentes do stakeholder\), de qualquer sprint')
# O motivo da parada pela causa gravada, com quem destrava e desde quando; "Arquiteto" não é "teto" (garden S9, T-172).
$o78 = & powershell -NoProfile -Command ". '$(Join-Path $checks 'plain.ps1')'; 'R=' + (Get-PlainReason 'o GAP voltou ao Arquiteto pela 2a vez sem nada a decidir')" 2>&1 | Out-String
Check 'v3.78.0: "teto" só como palavra inteira — "voltou ao Arquiteto" não é tempo máximo nem dúvida técnica' @{ Code = 0; Out = $o78 } 0 @('R=o GAP voltou ao Arquiteto pela 2a vez sem nada a decidir')
Edit-File (Join-Path $p78 '.team-project/sprints/1/sprint-backlog.md') "| $($e.todo) T-041a" "| $([char]::ConvertFromUtf32(0x1F534)) T-041a"
Edit-File (Join-Path $p78 '.team-project/sprints/1/kanban.md') "|---|---|---|---|---|---|`n" "|---|---|---|---|---|---|`n| 1 | T-041a | falta registrar as exceções; voltou ao Arquiteto | par PO+Arquiteto desde 2026-09-04 · causa repeated · v3.77.2 | PO + Arquiteto (o run.ps1 next aciona) | 2026-09-04 |`n"
$r = Invoke-Check 'kanban.ps1' @('-Root', $p78)
$kb78 = [System.IO.File]::ReadAllText((Join-Path $p78 '.team-project/sprints/1/kanban.md'), $utf8)
Check 'v3.78.0: Parado — o motivo pela causa (repeated), quem destrava e desde quando; o mesmo motivo no quadro' @{ Code = $r.Code; Out = $kb78 } 0 @('(?m)^- \*\*Parado \(1\):\*\* Exportar o resultado da análise — parte 2 de 2 \(T-041a\) — o mesmo bloqueio voltou depois da resposta; o time não o resolve sozinho; quem destrava: PO \+ Arquiteto, desde 04/09$', '(?m)^- Exportar o resultado da análise — parte 2 de 2 \(T-041a\) — o mesmo bloqueio voltou depois da resposta')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'plan', '-By', 'teste', '-Root', $pk)
$csA = [System.IO.File]::ReadAllText((Join-Path $pk '.team-project/sprints/1/consumption.md'), $utf8)
$kbA = [System.IO.File]::ReadAllText((Join-Path $pk '.team-project/sprints/1/kanban.md'), $utf8)
Check 'v3.60.0: o mark.ps1 grava a Série e o Registro no consumption.md (e não os recria no kanban.md)' @{ Code = $r.Code; Out = $r.Out + "`n@@CONSUMO@@`n$csA`n@@KANBAN@@`n$kbA" } 0 @('Registro em consumption\.md', '(?ms)@@CONSUMO@@.*\| T-041a \| \S+ → \S+ \| \d{4}-\d\d-\d\d \d\d:\d\d \| teste', '(?ms)@@CONSUMO@@.*T-041a \S+ → \S+ · teste', '(?m)\A(?![\s\S]*@@KANBAN@@[\s\S]*^## S[ée]rie)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $pk)
Check 'v3.60.0: a R24 do close.ps1 -Post lê o Registro e a Série no consumption.md' @{ Code = 0; Out = $r.Out } 0 @('\| R24 \| ok')
Put $p $pl ("# Plano de Implementação — T-041a Variante`n**Li além da ficha:** ``src/b.ts`` — o leitor do export_job`n" + $fbase)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53 regra 28: plano pela ficha conferido — nomes, caminhos, "li além" contado e (v3.53.2) previsto × plano' $r 0 @('\| ficha \| ok.*1 nome.*3 caminho.*li além da ficha: 1; arquivos previstos 2, no plano 2')
Put $p '.team-project/sprints/1/plan/T-050-x.md' ("# Plano`n" + $fbase)
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-050-x.md', '-Root', $p)
Check 'v3.53 regra 28: Task sem ficha segue sem a conferência (n-a)' $r 0 @('\| ficha \| n-a')
Remove-Item -LiteralPath (Join-Path $p '.team-project/architect/breakdown/S1.md') -Force
# v3.67.5: o plano da T-041a no disco já conta como plano (link do quadro na pasta) — o caso é o preparo sem plano.
Remove-Item -LiteralPath (Join-Path $p $pl) -Force
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
# v3.67.11 (garden S8): sem ficha, o preparo não cai calado no plano por História — no S8 a quebra veio sem nenhuma ficha
# ("fichas de S7 mantidas", referência que o run não lê) e os 19 planos saíram em duas instâncias do Opus (~US$ 38).
Check 'v3.67.11: sem ficha no breakdown → o Arquiteto escreve antes as fichas que faltam (modelo breakdown.md, faixa de hoje, sem referência a outro sprint, sem plano)' $r 0 @('PRÓXIMA AÇÃO: preparo da construção — fichas que faltam no breakdown antes dos planos da História H-014 \(T-041a\): Arquiteto, instância curta, sem plano', 'team:architect', "Em \.team-project/architect/breakdown/S1\.md, na seção da H-014", "### Ficha <T-ID> — <título>' para cada uma de T-041a", 'roles/architect/templates/breakdown\.md', 'referência a outro arquivo não vale', 'Não escreva plano nem código', 'um Arquiteto por Task', '^(?![\s\S]*numa instância do Arquiteto)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$rl1167 = Join-Path $p '.team-project/sprints/1/run-log.md'
Check 'v3.67.11: o Arquiteto voltou sem as fichas (mesmo pedido pela 2ª vez) → planos da História numa instância, com a linha no run-log' @{ Code = $r.Code; Out = $r.Out + "`nLOG: " + $(if (Test-Path -LiteralPath $rl1167) { [System.IO.File]::ReadAllText($rl1167, $utf8) } else { '' }) } 0 @('planos da História H-014 numa instância do Arquiteto \(regra 25\)', 'LOG:[\s\S]*H-014 \| preparo sem ficha: o Arquiteto voltou sem escrever as fichas de T-041a', '^(?![\s\S]*fichas que faltam no breakdown)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.11: depois da 2ª volta, o next segue no plano por História sem repetir a linha do run-log' @{ Code = $r.Code; Out = $r.Out + "`nLINHAS=" + ([regex]::Matches([System.IO.File]::ReadAllText($rl1167, $utf8), 'preparo sem ficha')).Count } 0 @('planos da História H-014 numa instância do Arquiteto', 'LINHAS=1\b')
# v3.67.6 (garden S8, 30/11 11:48–12:22): o /clear com o Arquiteto dos planos em voo, e o next da sessão nova mandou escrever os
# mesmos planos — dois Arquitetos nos mesmos arquivos. Agente do preparo vivo (de qualquer sessão, disparado pela sessão) segura o next.
$n676 = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'; $hs676 = (Get-Process -Id $PID).StartTime.ToString('yyyy-MM-dd HH:mm:ss')
$ag676 = { param($parent, $work) '[{"type":"team:architect","description":"Planos de implementação da História","desde":"' + $n676 + '","session":"sAntiga","parent":"' + $parent + '","agent_id":"arcviv1","work":"' + $work + '","last":"Read plan","at":"' + $n676 + '","host_pid":' + $PID + ',"host_start":"' + $hs676 + '"}]' }
Put $p '.team-project/.active-agents' (& $ag676 '' '')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$w676 = Invoke-Check 'run.ps1' @('wait', '-Root', $p)
Check 'v3.67.6: Arquiteto do preparo vivo (sem item na descrição, de outra sessão) → esperar com o watcher, sem disparar outro; a sonda o segue' @{ Code = $r.Code; Out = "$($r.Out)`nWAIT[$($w676.Code)] $($w676.Out)" } 3 @('PRÓXIMA AÇÃO: esperar — o preparo da História H-014 já está com o architect vivo — Planos de implementação da História', 'quem avisa: architect arcviv1', 'WAIT\[3\] wait: vivo — architect vivo')
if ($r.Out -match 'numa instância do Arquiteto') { $fail++; Write-Output '---- v3.67.6: o next mandou disparar outro Arquiteto com um vivo' }
Put $p '.team-project/.active-agents' (& $ag676 'run9' 'H-014')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.6: Arquiteto disparado pelo executor (GAP de Task em construção) não segura o preparo' $r 0 @('planos da História H-014 numa instância do Arquiteto')
Put $p '.team-project/.active-agents' (& $ag676 '' 'H-999')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.6: Arquiteto vivo de outra História não segura o preparo desta' $r 0 @('planos da História H-014 numa instância do Arquiteto')
Put $p '.team-project/.active-agents' (& $ag676 '' 'H-014')
$null = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Remove-Item -LiteralPath (Join-Path $p '.team-project/.active-agents') -Force
$w676 = Invoke-Check 'run.ps1' @('wait', '-Root', $p)
Check 'v3.67.6: o Arquiteto do preparo saiu do registro → a sonda diz terminou' $w676 0 @('wait: terminou — o agente do preparo \(arcviv1\) não está mais em voo')

# 5e. close.ps1 -Apply (v3.46): a sessão fecha sem o Agent scrum-master — quadro, Registro, Série, -Post e entrada de status.
$p = Join-Path $tmp 'apply'; New-Project $p
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Apply', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/sprint-backlog.md')) + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/burndown.md'))
Check 'C1 -Apply: quadro ✅, Registro e Série gravados, -Post R24 ok, entrada de status' $r 0 @('\*\*-Apply:\*\*.*R24 \| ok', "\| $($e.ok) T-041 \|", "\| T-041 \| $($e.qa) → $($e.ok) \| \d{4}-\d\d-\d\d \d\d:\d\d \| sessão", "T-041 $($e.qa) → $($e.ok) \| 1 \| 1 \|", 'Entrada de status', 'H-014 — 1 de 2 Tasks')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Apply', '-Root', $p)
Check 'C1 -Apply de novo: Task já ✅, exit 2' $r 2 @()
$p = Join-Path $tmp 'applyr12'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Estado:** atualizados' '**Estado:** pendentes'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Apply', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/sprint-backlog.md'))
Check 'C1 -Apply com R12 pendente: não fecha, quadro intacto' $r 1 @('Não fecha', "\| $($e.qa) T-041 \|")

# 5e2. v3.51 (A3): a Task fecha pela evidência do DEV (delivery/<T-ID>.md), com os cenários rodados no alvo (R7-aceite).
$p = Join-Path $tmp 'dev-evid'; New-Project $p
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') -Force
Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041 Endpoint`n`n### Verificação`n``````n> verify full T-041`nverify full T-041 · tudo exit 0`n``````n`n### Documentos vivos (R12)`n**Estado:** a consolidar no fim do sprint — 03-architecture §4`n`n### Não fiz (fora do plano)`nnada`n")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 evidência do dev sem alvo configurado: fecha (R7 do dev, R12 a consolidar, R7-aceite n-a)' $r 0 @('\| R7 \| ok.*evidência do dev', '\| R12 \| ok.*a consolidar', '\| R7-aceite \| n-a')
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 evidência do dev com alvo e sem accept: não fecha (R7-aceite)' $r 1 @('\| R7-aceite \| falhou.*accept\.ps1 -Task T-041 -Only SC-014', 'Não fecha')
Put $p '.team-project/accept/1/T-041/result.json' '{ "task": "T-041", "target": "android", "at": "2026-10-21 10:00:00", "tree": null, "environment": null, "results": [ { "id": "SC-014", "status": "FALHOU", "detail": "x" } ] }'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 evidência do dev com cenário reprovado no alvo: não fecha' $r 1 @('\| R7-aceite \| falhou.*falharam: SC-014')
Put $p '.team-project/accept/1/T-041/result.json' '{ "task": "T-041", "target": "android", "at": "2026-10-21 10:00:00", "tree": null, "environment": null, "results": [ { "id": "SC-014", "status": "PASSOU", "detail": "" } ] }'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 evidência do dev com os cenários da Task passando no alvo: fecha' $r 0 @('\| R7-aceite \| ok.*1 cenário', '\| R30 \| ok.*SC-014')
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') 'SC-014 (novo)' 'SC-014 (teste)'
Remove-Item -LiteralPath (Join-Path $p '.team-project/accept/1/T-041/result.json') -Force
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.53.2: Task só com cenário (teste), com alvo e sem accept: fecha (R30 por teste, R7-aceite n-a)' $r 0 @('\| R30 \| ok.*todos provados por teste do plano: SC-014', '\| R7-aceite \| n-a.*nenhum cenário de tela')

# 5f. plan.ps1 (v3.46): o plano é conferido antes do dev.
$p = Join-Path $tmp 'plano'; New-Project $p
$pl = '.team-project/sprints/1/plan/T-050-x.md'; $fence = '```'
$amb = "## 3. Ambiente medido`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n"
$parar = "## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n"
Put $p $pl ("# Plano`n**Cenários:** nenhum — só domínio, coberto por teste unitário`n**Risco:** regra de negócio`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n$amb`n## 4. Passos`n`n### Passo 1 — x`n- **Assinatura exata:**`n  $fence`n  export function a(): number`n  $fence`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · regra: devolver outro valor que não 1`n`n$parar")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano em contrato: exit 0 (v3.54: mutação de arquivo novo declarada pela regra)' $r 0 @('\| lista \| ok', '\| protegidos \| ok', '\| blocos \| n-a', '\| trecho \| ok', '\| mutação \| ok.*1 muta.*1 pela regra')
$long = (1..20 | ForEach-Object { "  linha $_" }) -join "`n"
Put $p $pl ("# Plano`n`n**Arquivos tocados:** " + ((1..9 | ForEach-Object { "``src/f$_.ts``" }) -join "`n") + "`n`n## 4. Passos`n`n### Passo 1 — x`n$fence`n$long`n$fence`n`n## 6. Testes`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com código longo, 9 arquivos sem bloco, sem teste, sem mutação, sem protegidos: exit 1' $r 1 @('\| lista \| falhou', '\| protegidos \| falhou', '\| blocos \| falhou.*9 arquivos', '\| trecho \| falhou.*Passo 1 \(20 linhas\)', '\| mutação \| falhou', 'não vai ao dev')
Put $p $pl ("# Plano`n**Trilha:** leve`n`n**Arquivos tocados:** " + ((1..5 | ForEach-Object { "``src/f$_.ts``" }) -join "`n") + "`n``tests/f.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 6. Testes`nsem prova: só configuração`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano leve com 6 arquivos: volta à plena' $r 1 @('\| leve \| falhou.*6 arquivos', '\| mutação \| ok.*sem prova')
Put $p $pl ("# Plano`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ```` → ``x```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com trecho de mutação vazio (crase dupla): exit 1 (v3.47.1)' $r 1 @('\| mutação \| falhou.*M1: trecho vazio')
Put $p $pl ("# Plano`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts::Soma_DoisValores_DevolveTotal`` · ``src/a.ts`` · regra: devolver outro valor que não a soma`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.6: teste da mutação com ::NomeDoTeste → diz o motivo, não "fora de Arquivos tocados" (T-081 do garden)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'teste \S+ fora de') { "`nMSG-VAGA" } else { '' }) } 1 @('\| mutação \| falhou.*M1: o campo teste traz o nome do teste .*só o caminho do arquivo, `tests/a\.spec\.ts`, sem ::Soma_DoisValores_DevolveTotal; o nome do teste vai no texto da regra \(tests/a\.spec\.ts está em \*\*Arquivos tocados:\*\*\)', '^(?![\s\S]*MSG-VAGA)')
Put $p $pl ("# Plano`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n``.team-project/scrum-master/context.md```n``.github/workflows/ci.yml```n`n**Arquivos protegidos:** nenhum`n`n## 6. Testes`nsem prova: x`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com documento de outro papel e arquivo de gate na lista: exit 1 (v3.48)' $r 1 @('\| dono \| falhou.*scrum-master/context\.md é de SM.*ci\.yml é arquivo de gate')
Put $p $pl ("# Plano`n**Cenários:** nenhum — configuração`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n``.team-project/developer/context.md```n`n**Arquivos protegidos:** nenhum`n`n$amb`n## 6. Testes`nsem prova: x`n`n$parar")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com o contexto do próprio dev: dono ok (v3.48)' $r 0 @('\| dono \| ok')
# v3.51 — plano enxuto (22), cenários ao lado (23), teste pelo risco (24) e render só com layout novo (21).
$head = "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n$amb`n## 6. Testes`nsem prova: x`n`n$parar"
Put $p $pl ("# Plano`n**Cenários:** SC-001, SC-009`n**Risco:** interface simples`n**Layout novo:** não`n`n" + $head)
Put $p '.team-project/quality-assurance/scenarios/t.scn' "scenario SC-001 Abre`nlaunch`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano cita cenário que não existe nos .scn: exit 1 (regra 23)' $r 1 @('\| cenários \| falhou.*SC-009', '\| render \| n-a.*sem layout novo', '\| risco \| ok')
Put $p '.team-project/quality-assurance/scenarios/t.scn' "scenario SC-001 Abre`nlaunch`n`nscenario SC-009 Conta`nlaunch`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com cenários existentes e interface simples sem layout novo: exit 0' $r 0 @('\| cenários \| ok.*SC-001, SC-009', '\| tamanho \| ok')
Put $p $pl ("# Plano`n**Cenários:** SC-001`n**Risco:** regra de negócio`n`n" + $head)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano de regra de negócio sem mutação: exit 1 (regra 24)' $r 1 @('\| risco \| falhou.*pede mutação')
Put $p $pl ("# Plano`n**Cenários:** SC-001`n**Risco:** interface simples`n`n" + $head)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano de interface sem **Layout novo:**: exit 1 (regra 21)' $r 1 @('\| render \| falhou.*Layout novo')
Put $p $pl ("# Plano`n**Cenários:** SC-001`n**Risco:** interface simples`n**Layout novo:** sim`n`n" + $head)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com layout novo sem Render real: exit 1 (proposta d ajustada)' $r 1 @('\| render \| falhou.*Render real.*headless')
Put $p $pl ("# Plano`n**Risco:** infraestrutura`n`n" + $head + ('x' * 21000))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.2: plano de 21 KB não reprova por tamanho (sem corte); sem **Cenários:** exit 1 (regra 23)' $r 1 @('\| tamanho \| ok', '\| cenários \| falhou.*sem \*\*Cenários')
Put $p $pl ("# Plano`n**Cenários:** SC-001, SC-009`n**Risco:** interface simples`n**Layout novo:** não`n`n" + $head + ('x' * 32000))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.6 item 1: plano acima de 30 KB reprova (exit 1) — Task grande à divisão, nunca corte nem correção (regra 22)' $r 1 @('\| tamanho \| falhou.*acima de 30 KB \(regra 22\)\. Antes da construção: Task grande — NÃO corte nem encurte', 'run\.ps1 next a divide com os blocos deste plano', "volte dizendo 'tamanho'", 'Construção começada \(plano emendado por decisão do stakeholder, Q-S ou GAP\): a Task não se divide', '^(?![\s\S]*volta ao Arquiteto com esta tabela)')
# v3.60.1 (sprint 6 do garden, T-090): as decisões de 🔺 GAP não contam para o teto — 27 KB de plano + 4 KB de decisões passa.
$gapDec = "**Decisão do GAP T-001 (2026-11-15):** " + ('d' * 2000) + "`n**Origem:** processo`n**Lição:** nenhuma`n`n**Decisão do GAP T-001 (2026-11-15):** " + ('e' * 2000) + "`n**Origem:** ambiente`n**Lição:** projeto`n`n"
Put $p $pl ("# Plano`n**Cenários:** SC-001, SC-009`n**Risco:** interface simples`n**Layout novo:** não`n`n" + $gapDec + $head + ('x' * 27000))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.60.1: decisões de 🔺 GAP fora da conta do teto — 27 KB de plano + 4 KB de decisões passa, e a linha diz quanto ficou fora' $r 0 @('\| tamanho \| ok \| 2\d(?:[.,]\d)? KB \(\+4[.,]\d KB de decisões de 🔺 GAP e do stakeholder, fora da conta; arquivo com 3\d(?:[.,]\d)? KB\)')
Put $p $pl ("# Plano`n**Cenários:** SC-001, SC-009`n**Risco:** interface simples`n**Layout novo:** não`n`n" + $gapDec + $head + ('x' * 31000))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.60.1: plano acima do teto sem as decisões continua reprovando' $r 1 @('\| tamanho \| falhou.*\(\+4[.,]\d KB de decisões de 🔺 GAP')

# 5g. v3.48 — achados do primeiro sprint do piloto: revisão sem veredito acima da rodada, entrada aceita pelo stakeholder,
# report gravado pelo hook com nome livre, pasta citada sem report, -Apply com o Registro no quadro antigo.
$p = Join-Path $tmp 'v348'; New-Project $p
$ev = Join-Path $p '.team-project/sprints/1/evidence/T-041.md'
Edit-File $ev '## T-041 — Endpoint de exportação — 2026-09-03' "## Nota do Arquiteto — 2026-09-04`nRevisão do plano corrigido; sem rodada nova do QA.`n`n## T-041 — Endpoint de exportação — 2026-09-03"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 nota sem veredito acima da rodada: R7 e R12 leem a rodada, exit 0' $r 0 @('\| R7 \| ok.*1 bloco\(s\) mais novo\(s\) sem veredito', '\| R12 \| ok')
$sb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$hdr = '| O que saiu para caber | Data |'
Edit-File $sb $hdr "$hdr`n|---|---|---|---|---|`n| T-041 | H-014 | pedido do stakeholder na Review | nada | 2026-09-02 |"   # a linha |---| original sobra depois: Get-Tables a ignora
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 entrada fora da Planning sem nada sair e sem decisão: R4 falhou' $r 0 @('\| R4 \| falhou.*nem "Decisão do stakeholder" com data', '\| R30 \| ok')
Edit-File $sb $hdr '| O que saiu para caber | Data | Decisão do stakeholder |'
Edit-File $sb '| nada | 2026-09-02 |' '| nada | 2026-09-02 | aceito em 2026-09-02 (formulário) |'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 entrada com Decisão do stakeholder datada: R4 ok' $r 0 @('\| R4 \| ok.*aceita pelo stakeholder em 2026-09-02')
Put $p '.team-project/operator/1/job1/report-ab12cd34-r2.md' "<!-- G16 -->`nsegunda resposta`n"
Edit-File (Join-Path $p '.team-project/sprints/1/consumption.md') '| 500 | 00:30 | chamado por qa |' "| 500 | 00:30 | chamado por qa |`n| 2026-09-03 | operator | haiku | ``/qa`` | T-041 | verificação | H-014 | 300 | 00:10 | chamado por qa |"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R28 conta todo report*.md da pasta citada (nome do hook G16)' $r 0 @('\| R28 \| ok.*2 report\(s\) = 2 linha')
Edit-File $ev '`.team-project/operator/1/job1/report.md`' '`.team-project/operator/1/job2/report.md`'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R28 pasta citada sem report: aponta a pasta' $r 0 @('\| R28 \| falhou.*report ausente em \.team-project/operator/1/job2/')
$p = Join-Path $tmp 'applylegado'; New-Project $p
$bdp = Join-Path $p '.team-project/sprints/1/burndown.md'; $sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$bdt = [System.IO.File]::ReadAllText($bdp, $utf8); $ix = $bdt.IndexOf('## Registro de transi')
[System.IO.File]::WriteAllText($bdp, $bdt.Substring(0, $ix), $utf8)
Edit-File $sbp '## Entradas fora da Planning' ($bdt.Substring($ix) + "`n## Entradas fora da Planning")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Apply', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 $sbp)
Check 'C1 -Apply com o Registro no sprint-backlog (quadro antigo): grava lá, R24 ok' $r 0 @('Registro no sprint-backlog\.md', '\*\*-Apply:\*\*.*R24 \| ok', "\| T-041 \| $($e.qa) → $($e.ok) \| \d{4}-\d\d-\d\d \d\d:\d\d \| sessão")

# 6. Duas Tasks em construção com 1 dev → R1 falhou; T-041 não confunde com T-041a.
$p = Join-Path $tmp 'r1'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.todo) T-041a |" "| $($e.build) T-041a |"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 duas em construção: R1 falhou' $r 0 @('\| R1 \| falhou.*T-041.*T-041a')

# 7. Erro de uso: sem .team-project → exit 2.
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $tmp)
Check 'C1 sem .team-project: exit 2' $r 2 @()

# 8. C2 no projeto feliz (sem git: R31 n-a). v3.64.1: um projeto próprio no mesmo estado do "feliz" do caso 1 (New-Project e
# o fechamento da T-041), para o trecho rodar sozinho num bloco do run-all-tests.ps1.
$p = Join-Path $tmp 'feliz-c2'; New-Project $p; Close-T041 $p
if (Test-Path (Join-Path $checks 'project.ps1')) {
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 feliz: R14 ok, R21 ok, R31 n-a' $r 0 @('\| R14 \| ok', '\| R21 \| ok', '\| R31 \| n-a')
    Put $p '.team-project/product-owner/notes.md' "## Aceite — H-014`n"
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 dossiê de aceite fora da Review: R21 falhou' $r 0 @('\| R21 \| falhou', '\| R34 \| n-a')

    # R34: projeto remoto
    $p = Join-Path $tmp 'remoto'; New-Project $p
    Edit-File (Join-Path $p '.team-project/README.md') '## 2. Situação atual' "**Identificador remoto:** ACME`n**Conta remota:** pessoal`n**Verificação remota:** 2026-08-30`n`n## 2. Situação atual"
    Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '| **Aprovado em** | 2026-09-01 |' "| **Aprovado em** | 2026-09-01 |`n| **Canal da decisão** | celular |`n| **Protótipo (URL · rótulo)** | https://claude.ai/artifact/AbC123 · ③ v2 |"
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 R34 remoto completo: ok' $r 0 @('\| R34 \| ok.*ACME.*pessoal.*2026-08-30')
    Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '| **Canal da decisão** | celular |' '| **Canal da decisão** | <canal> |'
    Edit-File (Join-Path $p '.team-project/README.md') '1. nenhuma' '1. [ACME · S1 · ③ pacote] Aprova? — decisão: [No preference]'
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 R34 sem canal e No preference como decisão: falhou' $r 0 @('\| R34 \| falhou.*Canal da decisão.*No preference')
    Edit-File (Join-Path $p '.team-project/README.md') '**Verificação remota:** 2026-08-30' '**Verificação remota:**'
    Edit-File (Join-Path $p '.team-project/README.md') '1. [ACME · S1 · ③ pacote] Aprova? — decisão: [No preference]' '1. nenhuma'
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 R34 configurado sem verificação: aviso' $r 0 @('\| R34 \| aviso.*não verificado')

    # v3.47 (M3): "navegação simulada" só vale com guards.json → bench ligado.
    $p = Join-Path $tmp 'bench'; New-Project $p
    Put $p '.team-project/user-experience/prototype/ficha.md' "# Protótipo funcional`n`n**Navegado pelo stakeholder em:** n/a — navegação simulada (benchmark)`n"
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 navegação simulada sem bench: R15 falhou' $r 0 @('\| R15 \| falhou.*navegação simulada.* fora do modo benchmark')
    Put $p '.team-project/guards.json' '{ "bench": { "arm": "P0-r1", "answers": "bench/answers.json", "foreground": true } }'
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 navegação simulada com bench: R15 n-a' $r 0 @('\| R15 \| n-a.*modo benchmark')
    Put $p '.team-project/user-experience/prototype/ficha.md' "# Protótipo funcional`n`n**Navegado pelo stakeholder em:** 2026-09-01 · canal: terminal · declarada`n"
    $r = Invoke-Check 'project.ps1' @('-Root', $p)
    Check 'C2 navegação real com bench ligado: R15 segue a regra de sempre' $r 0 @('\| R15 \| n-a')
}

# v3.65.0 A1-09/A1-10: R15 e R31 do C2 num projeto git — o SDD técnico (03/04/05) comparado à navegação do ① pela data do
# git log (autor); o .team-project/ fora do git, ignorado e sem citação no diretório de produto.
$mk65c2 = { param($dir, $date)
    New-Project $dir
    Put $dir '.team-project/user-experience/prototype/ficha.md' "# Protótipo funcional`n`n**Navegado pelo stakeholder em:** 2026-09-01 · canal: terminal · declarada`n"
    Put $dir 'docs/sdd/03-architecture.md' "# Arquitetura`n"; Put $dir '.gitignore' ".team-project/`n"
    $ErrorActionPreference = 'Continue'
    & git -C $dir init -q 2>$null; & git -C $dir config user.email t@t 2>$null; & git -C $dir config user.name t 2>$null
    & git -C $dir add -A 2>$null; & git -C $dir commit -qm sdd "--date=$($date)T10:00:00" 2>$null
}
$p65a = Join-Path $tmp 'v3650-c2-antes'; & $mk65c2 $p65a '2026-08-20'
$r = Invoke-Check 'project.ps1' @('-Root', $p65a)
Check 'v3.65.0 A1-09: SDD técnico criado antes da navegação do ① (git log) → R15 falhou com o arquivo e a data' $r 0 @('\| R15 \| falhou \| SDD técnico antes da navegação do ① \(2026-09-01\): 03-architecture\.md em 2026-08-20')
$p65b = Join-Path $tmp 'v3650-c2-depois'; & $mk65c2 $p65b '2026-09-05'
$r = Invoke-Check 'project.ps1' @('-Root', $p65b)
Check 'v3.65.0 A1-09: SDD técnico criado depois da navegação do ① → R15 ok' $r 0 @('\| R15 \| ok \| 1 documento\(s\) 03/04/05 criados depois do ① \(2026-09-01\)')
Check 'v3.65.0 A1-10: .team-project/ ignorado, fora do git e docs/ sem citação → R31 ok' $r 0 @('\| R31 \| ok \| \.team-project/ fora do git e ignorado; docs/ sem referência')
Put $p65b 'docs/sdd/guia.md' "Veja .team-project/README.md`n"
$r = Invoke-Check 'project.ps1' @('-Root', $p65b)
Check 'v3.65.0 A1-10: docs/ citando .team-project → R31 falhou com o arquivo' $r 0 @('\| R31 \| falhou \| docs/ cita \.team-project em 1 arquivo\(s\) \(ex\.: docs.sdd.guia\.md\)')
Remove-Item -LiteralPath (Join-Path $p65b 'docs/sdd/guia.md') -Force
Put $p65b '.gitignore' "node_modules/`n"
$r = Invoke-Check 'project.ps1' @('-Root', $p65b)
Check 'v3.65.0 A1-10: .gitignore sem a linha do .team-project/ → R31 falhou' $r 0 @('\| R31 \| falhou \| \.team-project/ não está no \.gitignore', '^(?![\s\S]*arquivo\(s\) de \.team-project/ no git)')
Put $p65b '.gitignore' ".team-project/`n"
$ErrorActionPreference = 'Continue'; & git -C $p65b add -f .team-project/README.md 2>$null; & git -C $p65b commit -qm rastreado 2>$null; $ErrorActionPreference = 'Stop'
$r = Invoke-Check 'project.ps1' @('-Root', $p65b)
Check 'v3.65.0 A1-10: arquivo de .team-project/ rastreado no git → R31 falhou com o exemplo' $r 0 @('\| R31 \| falhou \| 1 arquivo\(s\) de \.team-project/ no git \(ex\.: \.team-project/README\.md\)')

# v3.65.0 A1-11: os ramos "falhou" do C1 que o caminho feliz não cobre — R8 (sem plano), R16 (sem standard com §), R26 (sem
# as seções 3 e 9) e R25 (pacote incompleto, bloqueio sem degrau).
$p65r8 = Join-Path $tmp 'v3650-c1-r8'; New-Project $p65r8
Remove-Item -LiteralPath (Join-Path $p65r8 '.team-project/sprints/1/plan/T-041-export.md') -Force
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p65r8)
Check 'v3.65.0 A1-11: sem plano da Task → R8 falhou; R16 e R26 n-a (sem plano)' $r 0 @('\| R8 \| falhou \| nenhum plano para T-041 em sprints/1/plan/', '\| R16 \| n-a \| sem plano', '\| R26 \| n-a \| sem plano')
$p65c1 = Join-Path $tmp 'v3650-c1-plano'; New-Project $p65c1
$pl65 = Join-Path $p65c1 '.team-project/sprints/1/plan/T-041-export.md'
$t65 = [System.IO.File]::ReadAllText($pl65, $utf8) -replace '(?m)^- \*\*Standard aplicável:\*\*.*$', '- **Standard aplicável:** n/a — passo sem padrão' -replace '(?s)## 3\. Ambiente.*?(?=## 4\.)', '' -replace '(?s)## 9\..*$', ''
[System.IO.File]::WriteAllText($pl65, $t65, $utf8)
$sb65 = Join-Path $p65c1 '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb65 '| **Aprovado por** | Stakeholder |' '| **Aprovado por** | <quem aprovou> |'
Edit-File $sb65 ' · **fluxo ponta a ponta coberto:** exportar análise' ''
Edit-File $sb65 '| par PO+Arquiteto desde 2026-09-02 |' '| esperando |'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p65c1)
Check 'v3.65.0 A1-11: plano sem citação de standards/ com § → R16 falhou' $r 0 @('\| R16 \| falhou \| nenhuma citação de standards/ com § numerado')
Check 'v3.65.0 A1-11: plano sem as seções 3 e 9 → R26 falhou com as duas' $r 0 @('\| R26 \| falhou \| seção 3 \(ambiente medido\) ausente ou depois dos passos; seção 9 sem "Pré-requisito ausente"')
Check 'v3.65.0 A1-11: pacote sem "Aprovado por", protótipo sem fluxo e bloqueio sem degrau → R25 falhou com os três' $r 0 @('\| R25 \| falhou \| Aprovado por não preenchido; Protótipo sem caminho, data de navegação ou fluxo ponta a ponta; bloqueio 1 sem degrau nomeado')

# 10. C4 (fix.ps1): bloco B-001 com um defeito, um ajuste e uma promovida.

$p = Join-Path $tmp 'fix'; New-Project $p; New-FixBlock $p
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-Root', $p)
Check 'C4 feliz: exit 0' $r 0 @('R33/4 veredito \| ok', 'R33/1 C1–C8 \| ok', 'R33/2 reprodução \| ok', 'R33/3 antes/depois \| ok', 'R33/5 arquivos \| ok', 'R33/6 teto \| ok', 'R33/7 consumo \| ok', 'R33/8 Task em construção \| ok', 'R33/10 promoção \| ok', 'indicadores')
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-Pre', '-Root', $p)
Check 'C4 -Pre sem Task em construção: exit 0' $r 0 @('R33/pre-R1 \| ok')
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-Pre', '-Root', $p)
Check 'C4 -Pre com Task em construção: exit 1' $r 1 @('R33/pre-R1 \| falhou.*T-041', 'não começa')

$p = Join-Path $tmp 'fix2'; New-Project $p; New-FixBlock $p
$vt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/fixes/B-001/verdict.md'), $utf8)
$i = $vt.IndexOf('## QA — F-002'); $vt = $vt.Substring(0, $i) + $vt.Substring($i).Replace('**Antes:** exit 1', '**Antes:** exit 0')
[System.IO.File]::WriteAllText((Join-Path $p '.team-project/fixes/B-001/verdict.md'), $vt, $utf8)
Edit-File (Join-Path $p '.team-project/fixes/F-003.md') '**Critério que caiu:** C5 — muda o contrato da API de exportação' ''
Edit-File (Join-Path $p '.team-project/sprints/1/consumption.md') '| 2026-09-03 | qa | sonnet | `/qa` | T-041 |' '| 2026-09-04 | dev | haiku | `/sm fix run` | B-001 |'
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-Root', $p)
Check 'C4 teste não falhou antes, promoção sem motivo, consumo fora: exit 1' $r 1 @('R33/3 antes/depois \| falhou.*F-002', 'R33/10 promoção \| falhou.*F-003', 'R33/7 consumo \| aviso', 'Não fecham:.*F-002.*F-003')
if ($r.Out -match 'Não fecham:[^\r\n]*F-001') { $fail++; Write-Output '---- F-001 não deveria estar em Não fecham'; Write-Output $r.Out }

$p = Join-Path $tmp 'fix3'; New-Project $p; New-FixBlock $p
$vt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/fixes/B-001/verdict.md'), $utf8)
$i = $vt.IndexOf('## QA — F-002')
$vt = $vt.Substring(0, $i).Replace("**Veredito:** $($e.ok)", "**Veredito:** $($e.ok) na 2ª rodada (antes $x)") + $vt.Substring($i).Replace("**Veredito:** $($e.ok)", "**Veredito:** $warn ressalva")
[System.IO.File]::WriteAllText((Join-Path $p '.team-project/fixes/B-001/verdict.md'), $vt, $utf8)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-Root', $p)
Check 'C4 ✅ com histórico fecha; ⚠ não fecha' $r 1 @('R33/4 veredito \| falhou.*F-002', 'Não fecham:.*F-002')
if ($r.Out -match 'Não fecham:[^\r\n]*F-001') { $fail++; Write-Output '---- F-001 (✅ com histórico) não deveria estar em Não fecham'; Write-Output $r.Out }

# 9. C3 num repositório-fonte mínimo: versão divergente e bloco acima da barreira.
$rp = Join-Path $tmp 'fonte'
Put $rp '.claude-plugin/plugin.json' '{ "name": "team", "version": "9.1.0" }'
Put $rp 'README.md' "# Plugin`n`n> **Versão atual: v9.1.0** · x`n"
Put $rp 'CHANGELOG.md' "# Changelog`n`n## v9.1.0 — 2026-10-02`n`nx`n"
Put $rp 'roles/scrum-master/process/process-changelog.md' "# Processo`n`n## v9.1 — Teste (SM) — 02/10/2026`n`ncurto`n`n---`n"
Put $rp 'roles/scrum-master/templates/modelo.md' "# modelo`n"
Put $rp 'roles/scrum-master/README.md' "usa templates/modelo.md`n"
Put $rp 'roles/scrum-master/process/artifact-ownership.md' "# Propriedade`n`n## 1. Matriz`n`n| Artefato | Dono | Regra |`n|---|---|---|`n| Planos (``.team-project/sprints/<n>/plan/``) | Arquiteto | x |`n| **Jobs** (``a\|b``) | **SM** · papel chamador | y |`n`n### 1a. Outra`n"
Put $rp 'hooks/ownership.json' '{ "roles": { "architect": "Arquiteto", "operator": "operator" }, "project": [ { "paths": [".team-project/sprints/*/plan/**"], "writers": ["architect"], "matriz": "Planos (`.team-project/sprints/<n>/plan/`)", "dono": "Arquiteto" }, { "paths": [".team-project/operator/**"], "writers": ["operator"], "matriz": "Jobs", "dono": "papel chamador" }, { "paths": [".team-project/**"], "writers": [], "nota": "sem linha" } ], "pluginSource": [] }'
# v3.66.0 (R36): a matriz de impasses mínima — a fonte e o derivado, iguais; o script grava uma rota com tipo
Put $rp 'roles/scrum-master/process/impasse-matrix.md' "# Matriz`n`n## 1. Matriz`n`n| Tipo | Dono | Sobe | Evidência | Só por script | Rotas antigas | Exemplos |`n|---|---|---|---|---|---|---|`n| ``scope`` | ``stakeholder`` | ``direct`` | ``detail`` | não | — | x |`n| ``environment`` | ``stakeholder`` | ``direct`` | ``none`` | sim | ``ambiente`` | y |`n`n## 2. Declarar`n"
Put $rp 'hooks/impasses.json' '{ "offerPhrases": ["\\bquer que eu\\b"], "types": [ { "type": "scope", "owner": "stakeholder", "reachesStakeholder": "direct", "evidence": "detail", "scriptOnly": false, "legacyRoutes": [] }, { "type": "environment", "owner": "stakeholder", "reachesStakeholder": "direct", "evidence": "none", "scriptOnly": true, "legacyRoutes": ["ambiente"] } ] }'
Put-Bom $rp 'scripts/checks/x.ps1' "Set-AskRoute `$Root 'ambiente' 'T-1' 'x'`n"
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'C3 fonte coerente: exit 0' $r 0 @('\| R18 \| ok', '\| R17 \| ok', '\| ownership \| ok.*2 regra', '\| impasses \| ok \| 2 tipo\(s\) iguais na matriz e no JSON; 1 rota', '\| órfãos \| ok')
Put-Bom $rp 'scripts/checks/y.ps1' "Set-AskRoute `$Root 'rota-nova' 'T-1' 'x'`n"
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.66.0 C3: rota gravada por script sem tipo na matriz — falha (a regra não volta a se espalhar)' $r 1 @("\| impasses \| falhou \| rota 'rota-nova' \(y\.ps1\) sem tipo na matriz")
Remove-Item -LiteralPath (Join-Path $rp 'scripts/checks/y.ps1') -Force
# v3.68.2 (F1 · F4): rota de tipo afterLadder gravada por script sem -WaitsFor nem -Evidence — iria ao formulário antes do degrau 1.
Edit-File (Join-Path $rp 'hooks/impasses.json') '"type": "environment", "owner": "stakeholder", "reachesStakeholder": "direct"' '"type": "environment", "owner": "stakeholder", "reachesStakeholder": "afterLadder"'
Edit-File (Join-Path $rp 'roles/scrum-master/process/impasse-matrix.md') '| `environment` | `stakeholder` | `direct` |' '| `environment` | `stakeholder` | `afterLadder` |'
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.70.0 C3: rota técnica (só por script) afterLadder sem -WaitsFor passa — o Set-AskRoute a retém (porta única)' $r 0 @('\| impasses \| ok')
# o tipo que não é só de script (o formulário depende da conclusão do par) continua exigindo -WaitsFor ou -Evidence
Edit-File (Join-Path $rp 'hooks/impasses.json') '"evidence": "none", "scriptOnly": true' '"evidence": "none", "scriptOnly": false'
Edit-File (Join-Path $rp 'roles/scrum-master/process/impasse-matrix.md') '| `none` | sim |' '| `none` | não |'
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.68.2 C3: rota afterLadder gravada por script sem -WaitsFor nem -Evidence — falha' $r 1 @("\| impasses \| falhou \| rota 'ambiente' \(x\.ps1\) de tipo afterLadder sem -WaitsFor")
Put-Bom $rp 'scripts/checks/x.ps1' "Set-AskRoute `$Root 'ambiente' 'T-1' 'x' -WaitsFor 'ladder'`n"
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.68.2 C3: a mesma rota com -WaitsFor passa' $r 0 @('\| impasses \| ok')
Edit-File (Join-Path $rp 'hooks/impasses.json') '"evidence": "none", "scriptOnly": false' '"evidence": "none", "scriptOnly": true'
Edit-File (Join-Path $rp 'roles/scrum-master/process/impasse-matrix.md') '| `none` | não |' '| `none` | sim |'
Put-Bom $rp 'scripts/checks/x.ps1' "Set-AskRoute `$Root 'ambiente' 'T-1' 'x'`n"
Edit-File (Join-Path $rp 'hooks/impasses.json') '"reachesStakeholder": "afterLadder"' '"reachesStakeholder": "direct"'
Edit-File (Join-Path $rp 'roles/scrum-master/process/impasse-matrix.md') '| `environment` | `stakeholder` | `afterLadder` |' '| `environment` | `stakeholder` | `direct` |'
Edit-File (Join-Path $rp 'hooks/impasses.json') '"type": "scope", "owner": "stakeholder"' '"type": "scope", "owner": "architect"'
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.66.0 C3: dono diferente entre a matriz e o JSON — falha' $r 1 @("\| impasses \| falhou \| scope: dono 'architect' no JSON × 'stakeholder' na matriz")
Edit-File (Join-Path $rp 'hooks/impasses.json') '"type": "scope", "owner": "architect"' '"type": "scope", "owner": "stakeholder"'
Edit-File (Join-Path $rp 'hooks/impasses.json') '"offerPhrases"' '"causes": { "requirement": { "type": "scope", "label": "requisito" } }, "offerPhrases"'
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'v3.66.0 C3: causa no JSON e não na §1a da matriz — falha' $r 1 @("causa 'requirement' no JSON e não na matriz")
Edit-File (Join-Path $rp 'hooks/impasses.json') '"causes": { "requirement": { "type": "scope", "label": "requisito" } }, "offerPhrases"' '"offerPhrases"'
Edit-File (Join-Path $rp 'hooks/ownership.json') '"dono": "Arquiteto"' '"dono": "QA"'
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'C3 ownership.json com dono divergente da matriz: exit 1' $r 1 @('\| ownership \| falhou.*dono ''QA''')
Edit-File (Join-Path $rp 'hooks/ownership.json') '"dono": "QA"' '"dono": "Arquiteto"'
Put $rp 'README.md' "# Plugin`n`n> **Versão atual: v9.0.0** · x`n"
Put $rp 'roles/scrum-master/process/process-changelog.md' ("# Processo`n`n## v9.1 — Teste (SM) — 02/10/2026`n`n" + ('x' * 11000) + "`n`n---`n")
Remove-Item -LiteralPath (Join-Path $rp 'roles/scrum-master/README.md')
Put $rp 'hooks/sem-bom.ps1' "# script sem BOM`n"
$r = Invoke-Check 'release.ps1' @('-Root', $rp)
Check 'C3 versão divergente, bloco grande, órfão, .ps1 sem BOM: exit 1' $r 1 @('\| R18 \| falhou.*v9\.0\.0', '\| R17 \| falhou.*barreira 10240', '\| ps1-5.1 \| falhou.*hooks/sem-bom.ps1', '\| órfãos \| aviso')

# 10. v3.47 — models.ps1: modelo por papel (.team-project/models.json).
$p = Join-Path $tmp 'modelos'; New-Project $p
$r = Invoke-Check 'models.ps1' @('-Role', 'developer', '-Root', $p)
Check 'models.ps1 sem arquivo: vazio, exit 0' $r 0 @('^\s*$')
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check sem arquivo: exit 0' $r 0 @('models\.json ausente')
Put $p '.team-project/models.json' '{ "_comentario": "x", "developer": "Sonnet", "arc": "opus", "operator": "", "product-owner": "haiku" }'
$r = Invoke-Check 'models.ps1' @('-Role', 'developer', '-Root', $p)
Check 'models.ps1 -Role developer: sonnet (caixa ignorada)' $r 0 @('^\s*sonnet\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'dev', '-Root', $p)
Check 'models.ps1 -Role dev (apelido): sonnet' $r 0 @('^\s*sonnet\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'architect', '-Root', $p)
Check 'models.ps1 chave por apelido (arc) vale para architect: opus' $r 0 @('^\s*opus\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'operator', '-Root', $p)
Check 'models.ps1 chave vazia = não configurado' $r 0 @('^\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'quality-assurance', '-Root', $p)
Check 'models.ps1 papel sem chave: vazio' $r 0 @('^\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'po', '-Root', $p)
Check 'models.ps1 -Role po (apelido): haiku' $r 0 @('^\s*haiku\s*$')
$r = Invoke-Check 'models.ps1' @('-Role', 'cozinheiro', '-Root', $p)
Check 'models.ps1 papel desconhecido: exit 2' $r 2 @('papel desconhecido')
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check arquivo bom: exit 0' $r 0 @('models\.json ok: 3 papel')
$r = Invoke-Check 'models.ps1' @('-Root', $p)
Check 'models.ps1 tabela: efetivo e origem de cada papel' $r 0 @('\| developer \| sonnet \| models\.json', '\| architect \| opus \| models\.json', '\| operator \| haiku \| agents/operator\.md', '\| scrum-master \| sonnet \| agents/scrum-master\.md')
Check 'v3.71.0 M2: models.ps1 lista o executor de Task, haiku pelo agente' $r 0 @('\| task-runner \| haiku \| agents/task-runner\.md')
Put $p '.team-project/models.json' '{ "task-runner": "sonnet" }'
$r = Invoke-Check 'models.ps1' @('-Role', 'task-runner', '-Root', $p)
$dl = & powershell -NoProfile -Command ". '$(Join-Path $checks '..\..\hooks\common.ps1')'; Get-AgentDispatchText '$p' 'task-runner'"
Check 'v3.71.0 M2: chave "task-runner" vale (models.ps1 -Role) e a linha de disparo do next a leva' @{ Code = $r.Code; Out = $r.Out + "`n" + ($dl -join "`n") } 0 @('(?m)^\s*sonnet\s*$', 'subagent_type "team:task-runner" · model "sonnet" \(models\.json\)')
Put $p '.team-project/models.json' '{ "developer": "gpt-9", "cozinheiro": "opus", "scrum-master": "opus" }'
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check valor e papel inválidos: exit 1' $r 1 @('ignorado: developer: modelo ''gpt-9''', 'ignorado: papel desconhecido ''cozinheiro''', 'models\.json ok: 1 papel')
Put $p '.team-project/models.json' '{ "executor": "architect", "developer": "sonnet" }'
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check com perfil executor: exit 0' $r 0 @('models\.json ok: 1 papel.*perfil executor: architect')
$r = Invoke-Check 'models.ps1' @('-Root', $p)
Check 'models.ps1 tabela mostra o perfil executor ligado' $r 0 @('Perfil executor: LIGADO', '\| developer \| sonnet \| models\.json')
$r = Invoke-Check 'models.ps1' @('-Role', 'executor', '-Root', $p)
Check 'models.ps1 -Role executor não é papel: exit 2' $r 2 @('papel desconhecido')
Put $p '.team-project/models.json' '{ "executor": "developer" }'
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check executor inválido: exit 1' $r 1 @('ignorado: executor: valor ''developer''')
$r = Invoke-Check 'models.ps1' @('-Root', $p)
Check 'models.ps1 tabela com executor inválido: perfil desligado' $r 0 @('Perfil executor: desligado')
Put $p '.team-project/models.json' '{ nao-e-json'
$r = Invoke-Check 'models.ps1' @('-Check', '-Root', $p)
Check 'models.ps1 -Check JSON ilegível: exit 1' $r 1 @('ilegível')
$r = Invoke-Check 'models.ps1' @('-Role', 'developer', '-Root', $p)
Check 'models.ps1 JSON ilegível: -Role cai no padrão (vazio), exit 0' $r 0 @('^\s*$')

# 11. v3.51.4 — relato do SunScape (note.md) e do garden (plugin-report-garden.md).
# 11a. Parser do quadro (garden 12, 13, 20): tabelas depois da última História, Habilitadora, Task retirada; "Sprint corrente"
# sem negrito (garden 3).
$p = Join-Path $tmp 'parser'; New-Project $p
$sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbp '## Entradas fora da Planning' ("## Habilitadora — ambiente`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|`n| $($e.todo) T-050 | Scaffold | 1 | dev | — | ``plan/`` | — | nenhum aplicável — infraestrutura | build |`n| $($e.todo) ~~T-051~~ retirada | x | 1 | dev | — | — | — | — | — |`n`n## Rastreabilidade Task ↔ História`n`n| ID | História | Trilha |`n|---|---|---|`n| T-041 | H-014 | plena |`n| T-041a | H-014 | plena |`n| T-050 | — | plena |`n`n## Entradas fora da Planning")
Edit-File (Join-Path $p '.team-project/README.md') '| **Sprint corrente** | **1** —' '| **Sprint corrente** | sprint **1** —'
Put $p '.team-project/sprints/1/kanban.md' ("# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/burndown.md'), $utf8).Replace('# Burndown — Sprint 1', ''))
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/burndown.md') -Force
$r = Invoke-Check 'kanban.ps1' @('-Root', $p)
Check 'kanban: só as Tasks do quadro (3), sem as linhas da rastreabilidade nem a retirada; "sprint **1**" aceito' $r 0 @('· 3 Task\(s\)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-050', '-Root', $p)
Check 'C1 Task sob ## Habilitadora: não herda a História de cima; R20 falhou (Task sem História)' $r 1 @('\| R20 \| falhou.*Habilitadora.*R20')
# v3.67.2 (note.md item 31; garden S7: 14 Tasks em "## Itens de correção…" e "## Gaps de qualidade…" fora de todo script):
# "## Itens sem História" e a seção fora do modelo com a tabela do quadro (ID, Task, Plano) entram como itens sem História; a
# rastreabilidade (sem Task nem Plano) segue de fora. O quadro mostra as etapas depois das Tasks desde a abertura.
$p672 = Join-Path $tmp 'v3672-itens'; New-Project $p672
$sb672 = Join-Path $p672 '.team-project/sprints/1/sprint-backlog.md'
$row672 = { param($id, $t) "| $($e.todo) $id | $t | 1 | dev | — | ``plan/`` | — | nenhum aplicável — aparência | ok |" }
$hd672 = "| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|"
Edit-File $sb672 '## Entradas fora da Planning' ("## Itens sem História — correções promovidas`n`n$hd672`n$(& $row672 'T-060' 'Botão no padrão')`n`n## Gaps de qualidade do sprint 1`n`n$hd672`n$(& $row672 'T-061' 'Texto do alerta')`n`n## Rastreabilidade Task ↔ História`n`n| ID | História | Trilha |`n|---|---|---|`n| T-062 | H-014 | plena |`n`n## Entradas fora da Planning")
Put $p672 '.team-project/sprints/1/kanban.md' ("# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText((Join-Path $p672 '.team-project/sprints/1/burndown.md'), $utf8).Replace('# Burndown — Sprint 1', ''))
Remove-Item -LiteralPath (Join-Path $p672 '.team-project/sprints/1/burndown.md') -Force
$S672 = Join-Path $p672 '.team-project/sprints/1'
$st672 = & $lib63 "(@(Get-SprintTasks '$S672') | ForEach-Object { `$_.Id + '=' + `$_.Story }) -join ','"
$r = Invoke-Check 'kanban.ps1' @('-Root', $p672)
$kb672 = { [System.IO.File]::ReadAllText((Join-Path $S672 'kanban.md'), $utf8) }
Check 'v3.67.2: "## Itens sem História" e a seção fora do modelo com a tabela do quadro entram; a rastreabilidade não; o quadro abre com as etapas depois das Tasks' @{ Code = $r.Code; Out = "$($r.Out)`nST=$st672`n$(& $kb672)" } 0 @('ST=.*T-060=itens sem história', 'ST=.*T-061=itens sem história', '^(?![\s\S]*T-062=)', '(?ms)^## Kanban.*^## Depois das Tasks.*^## Burndown', "(?m)^- $($e.todo) revisão final", "(?m)^- $($e.todo) atualização dos documentos", "(?m)^- $($e.todo) apresentação")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-061', '-Root', $p672)
Check 'v3.67.2: C1 da Task na seção fora do modelo (itens sem História): R20 ok, sem cópia congelada nem aceite por História' $r 1 @('\| R20 \| ok.*item sem História')
$warn672 = [string][char]0x26A0
Put $p672 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $warn672 aprovado com ressalva`n"
$null = Invoke-Check 'kanban.ps1' @('-Root', $p672)
Check 'v3.67.2: ⚠️ sem a Decisão do PO → revisão final em andamento, à espera da decisão' @{ Code = 0; Out = (& $kb672) } 0 @('(?m)^- 🟨 revisão final .*rodada 1, ressalva à espera da decisão do dono do produto')
Put $p672 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $warn672 aprovado com ressalva`n`n**Decisão do PO:** aceito com dívida — T-061 no Product Backlog`n"
Put $p672 '.team-project/sprints/1/docs-consolidation.md' "**Estado:** feita`n`n# Sprint 1 — consolidação`n"
$null = Invoke-Check 'kanban.ps1' @('-Root', $p672)
Check 'v3.67.2: ⚠️ com a Decisão do PO e a consolidação feita → as duas etapas ✅; a apresentação segue a fazer' @{ Code = 0; Out = (& $kb672) } 0 @("(?m)^- $($e.ok) revisão final .*aprovada com ressalva aceita", "(?m)^- $($e.ok) atualização dos documentos", "(?m)^- $($e.todo) apresentação")
$dl672 = & $lib63 ". '$(Join-Path $checks 'plain.ps1')'; 'A=' + (Get-PlainDeadlineLine ([pscustomobject]@{ State = 'pronto' }) @(Get-SprintPhases '$S672')); 'B=' + (Get-PlainDeadlineLine ([pscustomobject]@{ State = 'pronto' }))"
Check 'v3.67.2: partes prontas com a apresentação por fazer → o Prazo diz o que falta, não "Tudo pronto"; sem as etapas, como antes' @{ Code = 0; Out = $dl672 } 0 @('A=🟨 Partes prontas — falta apresentação do que foi feito \(Review\)\.', 'B=✅ Tudo pronto')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next: o pedido das fichas lista só T-041a, sem IDs repetidos (garden 13; v3.67.11)' $r 0 @('para cada uma de T-041a, no modelo')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)   # v3.67.11: o Arquiteto voltou sem as fichas → o plano por História
Check 'run next: plano da História H-014 lista só T-041a, sem IDs repetidos (garden 13)' $r 0 @('Implementação de T-041a \(História H-014\)')

# 11b. kanban.ps1 -Init cria o consumption.md do sprint; rodadas rateadas entre as Tasks citadas, fase pelo marcador, pausa e
# espera de comando (garden 1, 8, 9; note.md 12 e 13).
# v3.60.0: a Série e o Registro de transições já moram no consumption.md deste projeto (as regravações acima os levaram) — o
# teste do -Init tira o arquivo do caminho e o devolve depois, em vez de apagar o histórico.
$consP = Join-Path $p '.team-project/sprints/1/consumption.md'
Move-Item -LiteralPath $consP -Destination "$consP.bak" -Force
$r = Invoke-Check 'kanban.ps1' @('-Init', '-Root', $p)
Check 'kanban -Init: cria o consumption.md do sprint' @{ Code = $r.Code; Out = $r.Out + "`nCONS=" + $(if (Test-Path -LiteralPath $consP) { 'ok' } else { 'ausente' }) } 0 @('consumption\.md criado', 'CONS=ok')
Move-Item -LiteralPath "$consP.bak" -Destination $consP -Force
Put $p '.team-project/usage.jsonl' ('{"role":"architect","work":"T-041","works":["T-041","T-041a"],"model":"claude-opus-5-5","start":"2026-09-01T11:00:00","duration_s":600,"paused_s":0,"processed":1000000,"usd":10,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"quality-assurance","work":"T-041","model":"claude-sonnet-5-5","start":"2026-09-01T12:00:00","duration_s":120,"paused_s":0,"processed":10000,"usd":0.1,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-02T10:00:00","duration_s":300,"paused_s":9000,"processed":50000,"usd":0.5,"dest":".team-project/sprints/1/consumption.md"}' + "`n")
Put $p '.team-project/verify/1/T-041/time.jsonl' ('{"at":"2026-09-02T10:01:00","mode":"full","seconds":480}' + "`n" + '{"at":"2026-09-02T10:20:00","mode":"mutation","seconds":300}' + "`n")
$r = Invoke-Check 'kanban.ps1' @('-Root', $p)
$kbt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/kanban.md'), $utf8)
Check 'kanban: plano por História rateado (500 mil em cada), QA antes da construção conta no Plano, pausa e espera de comando (v3.60.0: no consumption.md)' @{ Code = $r.Code; Out = $kbt + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8) } 0 @('\| T-041 \| US\$ 5,10 · 07:00 \| US\$ 0,50 · 05:00 \| — \| — \| US\$ 5,60 · 12:00 \| 150:00 \|', '\| T-041a \| US\$ 5,00 · 05:00 \|', '(?m)^## Espera de comando', '\| T-041 \| 2 \| — \| 08:00 \| 05:00 \| \*\*13:00\*\* \|')
# v3.67.6 (garden S8): o item que não é Task do quadro vai às Tasks dele — a História (gravada como n/a antes da v3.67.6, com a
# História na descrição) e a Task dividida (T-077 → T-077b). Antes: linhas "n/a" e "T-077" fora do quadro.
$sb676 = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$bt676 = [System.IO.File]::ReadAllText($sb676, $utf8)
$bt676 = [regex]::Replace($bt676, '(?m)^(\| \S+ T-041a \| Variante \|[^\r\n]*)', ('$1' + "`n| $($e.todo) T-077b | Parte b | 1 | dev | — | — | — | nenhum aplicável — interna | ok |"))
[System.IO.File]::WriteAllText($sb676, $bt676, $utf8)
Add-Content -LiteralPath (Join-Path $p '.team-project/usage.jsonl') -Encoding UTF8 -Value @('{"role":"architect","work":"n/a","works":[],"description":"Planos de implementação da H-014","model":"claude-opus-5-5","start":"2026-09-01T10:00:00","duration_s":300,"paused_s":0,"processed":300000,"usd":3,"dest":".team-project/sprints/1/consumption.md"}', '{"role":"architect","work":"T-077","works":["T-077"],"description":"Plano da T-077","model":"claude-opus-5-5","start":"2026-09-01T10:30:00","duration_s":120,"paused_s":0,"processed":200000,"usd":2,"dest":".team-project/sprints/1/consumption.md"}')
$r = Invoke-Check 'kanban.ps1' @('-Root', $p)
$kbt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/kanban.md'), $utf8)
Check 'v3.67.6: rodada da História (n/a com a História na descrição) rateada nas Tasks dela; a da Task dividida vai às filhas' @{ Code = $r.Code; Out = $kbt } 0 @('\| T-041 \| US\$ 6,10 · 08:40 \|', '\| T-041a \| US\$ 6,00 · 06:40 \|', '\| T-077b \| US\$ 3,00 · 03:40 \|')
if ($kbt -match '(?m)^\| (n/a|T-077) \|') { $fail++; Write-Output '---- v3.67.6: ainda há linha n/a ou T-077 em Por tarefa e fase' }

# 11c. run.ps1 done (garden 19, 22): confere antes; fechando, passa por 🟪 e o -Post fica ok; GAP volta a 🟨.
$p = Join-Path $tmp 'done'; New-Project $p
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $p '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041`n`n### Verificação`n```````nverify full T-041 · árvore abc · tudo exit 0`n  build: exit 0`n```````n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R7 do dev com a saída do verify sem a linha "> comando" no topo: ok (garden 17)' $r 0 @('\| R7 \| ok.*evidência do dev')
Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041`n`n### Verificação`nrodei e passou`n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n")
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $p '.team-project/sprints/1/sprint-backlog.md'))
Check 'run done sem evidência: não fecha, não marca 🟪, volta ao dev' $r 0 @('ainda não fecha', 'R7 \| falhou', "\| $($e.build) T-041 \|")
# v3.57.2 (note.md item 22): o que falta vai ao cartão do dev novo com a ordem de só completar a evidência, e a rota ao run-log.
$hc = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'; $rlg = Join-Path $p '.team-project/sprints/1/run-log.md'
Check 'v3.57.2 item 22: done reprovado por evidência → cartão com "Só completar a evidência" (sem mudar código), arquivo do que falta e a rota no run-log' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($hc, $utf8) + "`n" + [System.IO.File]::ReadAllText($rlg, $utf8) + "`nEVF=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/sprints/1/handoff/T-041-evidencia.md')) } 0 @('falta EVIDÊNCIA, não código', 'dev em instância NOVA só para a evidência', '\*\*Só completar a evidência\*\* \(o done reprovou: rode os comandos de prova que faltam.*R7 \| falhou', 'evidência incompleta → dev em instância nova SÓ para completar a evidência', 'EVF=True', '^(?![\s\S]*não mude código)')
Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041`n`n### Verificação`n```````n> verify.ps1 -Mode full`nverify full T-041 · tudo exit 0`n```````n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n")
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p)
Check 'run done ok: 🟨 → 🟪 pelo mark, depois -Apply com -Post R24 ok (garden 19)' $r 0 @("mark: T-041 $($e.build) → $($e.qa)", 'fechada pela evidência do dev', 'PONTO SEGURO')
Check 'v3.57.2 item 22: a Task fechada apaga o arquivo do que faltava na evidência' @{ Code = 0; Out = "EVF=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/sprints/1/handoff/T-041-evidencia.md')) } 0 @('EVF=False')
# v3.52: Task fechada grava .safe-point (a G20 libera o fim de turno) e diz o commit; sem git, o checkpoint é por cópia.
$sp = Join-Path $p '.team-project/.safe-point'
Check 'run done ok: grava .safe-point e informa o commit (v3.52)' @{ Code = $r.Code; Out = $r.Out + "`nSP=" + $(if (Test-Path -LiteralPath $sp) { (Get-Content -LiteralPath $sp -Raw -Encoding UTF8) } else { 'ausente' }) } 0 @('  commit: ', 'SP=\{"task":"T-041","sprint":"1"')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next depois do ponto seguro: RETOMADA pelo marcador e o marcador sai (v3.52)' @{ Code = $r.Code; Out = $r.Out + "`nSP=" + $(if (Test-Path -LiteralPath $sp) { 'presente' } else { 'apagado' }) } $r.Code @('RETOMADA: ponto seguro depois da T-041', 'SP=apagado')
$p = Join-Path $tmp 'gap'; New-Project $p
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
Check 'run done gap com a Task em 🟪: volta a 🟨 (garden 22)' $r 0 @("mark: T-041 $($e.qa) → $($e.build)", 'GAP')
# v3.57.0 (item 9): a natureza que o dev marcou no GAP decide quem responde.
$dgp = Join-Path $p '.team-project/sprints/1/delivery/T-041.md'
function Put-Gap([string]$Nat) { Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041`n`n🔺 GAP — T-041 — passo 2 do plano`n`n**Tipo:** plano`n" + $(if ($Nat) { "**Natureza:** $Nat`n" } else { '' }) + "**O que encontrei no código:** a.ts:3 — x`n") }
Put-Gap 'aparência'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.57.0 item 9 (v3.63.0: causa appearance, com o nome antigo como sinônimo): GAP de aparência → parecer curto do Arquiteto (prompt com PARECER CURTO, até 8 linhas)' $r 0 @('GAP de causa APPEARANCE — parecer curto do Arquiteto', 'prompt: "PARECER CURTO \(GAP de aparência ou marcação\)', 'em até 8 linhas', 'Arquiteto em instância NOVA')
Put-Gap 'produto'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.63.0 (antes v3.57.0 item 9): GAP produto (sinônimo de requirement) → o PO decide, e o que for do stakeholder ele devolve em STAKEHOLDER: — não vai direto ao formulário nem ao ciclo do Arquiteto' $r 0 @('GAP de causa REQUISITO — quem decide é o PO', 'team:product-owner', 'STAKEHOLDER: <a pergunta e as opções>', 'depois: Arquiteto em instância NOVA, PARECER CURTO', '^(?![\s\S]*prompt: "Decida o 🔺 GAP)')
Put-Gap 'desenho'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.57.0 item 9: GAP natureza desenho → ciclo completo do Arquiteto, sem parecer curto' $r 0 @('Arquiteto em instância NOVA', 'prompt: "Decida o 🔺 GAP da T-041', '^(?![\s\S]*PARECER CURTO)')
$gcf = Join-Path $p '.team-project/sprints/1/handoff/T-041-gap.md'
Check 'v3.57.2 item 23: o Arquiteto decide pelo recorte (o GAP, o cabeçalho e os passos citados) e muda o plano por delta (Edit)' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $gcf) { [System.IO.File]::ReadAllText($gcf, $utf8) } else { 'sem recorte' }) } 0 @('pelo RECORTE \.team-project/sprints/1/handoff/T-041-gap\.md', 'Abra o plano inteiro .* só se o recorte não bastar', 'com o Edit, no lugar do texto que ela derruba', '## O GAP \(relatório do dev\)', '🔺 GAP — T-041 — passo 2 do plano', '## Cabeçalho do plano')
Put-Gap ''
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.57.1 item 6 (v3.63.0: -Cause): GAP sem causa (nem **Cause:** nem a palavra na linha do 🔺) → recusa antes de qualquer efeito (exit 2) e o executor classifica com -Cause' $r 2 @('veio sem causa', 'done -Task T-041 -Result gap -Cause <appearance \| design \| scenario \| screen \| requirement \| process \| environment>', 'process = regra do time', '^(?![\s\S]*Arquiteto em instância NOVA)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'aparencia', '-Root', $p)
Check 'v3.57.1 item 6: -Nature do executor vale quando o dev não marcou (aparência → parecer curto) e o run-log grava a natureza e quem a deu' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/run-log.md'), $utf8) } 0 @('GAP de causa APPEARANCE', '🔺 GAP \[appearance · executor \(-Cause\)\]')
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### 🔺 GAP (ambiente / massa): a massa base não tem lote COLHIDO`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.57.1 item 6: a palavra na linha do 🔺 ("🔺 GAP (ambiente / massa)", como os devs do garden escreviam) vale como natureza' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/run-log.md'), $utf8) } 0 @('GAP de causa ENVIRONMENT \(linha do 🔺\)', '🔺 GAP \[environment · linha do 🔺\]')
# v3.63.0: **Cause:** screen vai ao UX (a especificação da tela ganha o caso), scenario ao QA (corrige o .scn, sem Arquiteto).
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n🔺 GAP — T-041 — passo 2 do plano`n`n**Cause:** screen`n**O que encontrei no código:** a.ts:3 — o título não cabe na fonte grande`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.63.0: GAP de causa screen → o UX acrescenta o caso na especificação da tela; o Arquiteto só registra (parecer curto)' $r 0 @('GAP de causa TELA — quem decide é o UX', 'team:user-experience', 'acrescente na especificação da tela o caso que faltou', 'depois: Arquiteto em instância NOVA, PARECER CURTO')
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n🔺 GAP — T-041 — passo 2 do plano`n`n**Cause:** scenario`n**O que encontrei no código:** SC-014 usa um id que não existe mais`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.63.0: GAP de causa scenario → o QA corrige o .scn e o dev volta, sem o Arquiteto' $r 0 @('GAP de causa CENÁRIO — quem decide é o QA', 'team:quality-assurance', 'corrija o \.scn', 'depois: dev em instância NOVA — run.ps1 start -Task T-041', '^(?![\s\S]*PARECER CURTO)')

# 11d. run.ps1 next com o sinal de limite de uso e a estimativa do que falta (note.md 2 e 11).
$p = Join-Path $tmp 'limite'; New-Project $p
Put $p '.team-project/.usage-limit' '{"desde":"2026-10-22 16:29:00","reset":"11:50pm","quem":"developer","item":"T-041","texto":"You have hit your session limit"}'
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-02T10:00:00","duration_s":600,"processed":2000000,"dest":".team-project/sprints/1/consumption.md"}' + "`n")
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'run next: diz que parou por limite de conta, apaga o sinal e estima o que falta' @{ Code = $r.Code; Out = $r.Out + "`nSINAL=" + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/.usage-limit')) { 'presente' } else { 'apagado' }) } 0 @('LIMITE DE USO DA CONTA em 2026-10-22 16:29:00 \(reset: 11:50pm\)', 'CONSUMO DO SPRINT.*2,0 mi tokens · 10 min.*as 1 aberta\(s\) ≈ 2,0 mi', 'SINAL=apagado')

# 11e. close.ps1 R28: medição de outra Task da mesma História reaproveitada no plano não reprova esta (garden 21).
$p = Join-Path $tmp 'r28'; New-Project $p
Put $p '.team-project/operator/1/T-040-amb/report.md' "# medição`n"
Edit-File (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') '**Relatório do `operator`:** `.team-project/operator/1/job1/report.md`' '**Relatório do `operator`:** `.team-project/operator/1/T-040-amb/report.md`'
Edit-File (Join-Path $p '.team-project/sprints/1/consumption.md') '| 2026-09-03 | operator | haiku | `/qa` | T-041 | verificação | H-014 | 500 | 00:30 | chamado por qa |' ''
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'C1 R28 com a medição de outra Task reaproveitada: ok' $r 0 @('\| R28 \| ok.*1 medição\(ões\) de outra Task/História reaproveitada')

# 11f. plan.ps1: §3/§9 cobradas no plano (garden 16), trecho duplicado no arquivo existente (garden 27), cenários sem .scn e sem alvo.
$p = Join-Path $tmp 'plano2'; New-Project $p
Put $p 'src/a.ts' "export const a = () => { return 1 }`nexport const b = () => { return 1 }`n"
$pl = '.team-project/sprints/1/plan/T-060-x.md'
Put $p $pl ("# Plano`n**Cenários:** SC-014`n**Risco:** regra de negócio`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`nNode 20 medido.`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``return 1`` → ``return 0```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'Plano com §3 em prosa, sem §9 e trecho duplicado no arquivo: exit 1; cenários sem .scn e sem alvo: n-a' $r 1 @('\| ambiente \| falhou.*§3 sem a tabela.*§9 sem', '\| mutação \| falhou.*aparece 2 vezes em src/a\.ts', '\| cenários \| n-a.*sem alvo')

# 11g. verify.ps1: full parcial retomável (garden 18), daemon só durante a chamada (note.md 14), -Precheck (garden 27), time.jsonl.
$p = Join-Path $tmp 'verify2'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output ''Build succeeded''", "suite": "Write-Output ''Tests: 3 passed''" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '0', '-Root', $p)
Check 'verify full -MaxMinutes 0: roda o build, deixa a suíte pendente, exit 3' $r 3 @('PARCIAL: 1 comando', 'pendente\(s\): suite', 'MESMO comando')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'verify full retomado: roda só a suíte e grava o full com os dois' $r 0 @('tudo exit 0', 'build: exit 0', 'suite: exit 0')
$tj = Join-Path $p '.team-project/verify/1/T-041/time.jsonl'
Check 'verify: tempo de comando somado em time.jsonl' @{ Code = $(if ((Test-Path -LiteralPath $tj) -and @(Get-Content -LiteralPath $tj).Count -eq 2) { 0 } else { 1 }); Out = '' } 0 @()
$mark = 'team-daemon-' + [guid]::NewGuid().ToString('N').Substring(0, 6)
Put $p '.team-project/guards.json' ('{ "verify": { "daemon": true, "build": "Start-Process powershell -ArgumentList ''-NoProfile'',''-Command'',''Start-Sleep 120 # ' + $mark + ''' -WindowStyle Hidden; Write-Output ''Build ok''", "suite": "Write-Output (''GO='' + $env:GRADLE_OPTS + '' VIVO='' + @(Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like ''*' + $mark + '*'' }).Count)" } }')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$alive = @(Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like "*$mark*" -and $_.CommandLine -notlike '*Get-CimInstance*' }).Count
$suiteLog = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/verify/1/T-041/full-suite.log'), $utf8)
Check 'verify.daemon: o processo do build sobrevive para o comando seguinte e morre no fim da chamada' @{ Code = $r.Code; Out = $suiteLog + "`nDEPOIS=$alive" } 0 @('GO=.*-Dorg\.gradle\.daemon=true', 'VIVO=[1-9]', 'DEPOIS=0')
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output ok {tests}", "compile": "powershell -NoProfile -Command \"if ((Get-Content src/calc.ts -Raw) -match ''NAOCOMPILA'') { ''error TS2322''; exit 1 }\"" } }'
$pl = '.team-project/sprints/1/plan/T-041-export.md'
Edit-File (Join-Path $p $pl) '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// NAOCOMPILA```n- M3 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``zzz`` → ``y```n`n## 3. Ambiente")
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Precheck', '-Root', $p)
Check 'verify mutation -Precheck: M1 pronta, M2 não compila, M3 sem trecho; árvore igual; exit 1' $r 1 @('1 de 3 mutação', 'M2: o mutante não compila', 'M3: o trecho aparece 0 vez')
$ErrorActionPreference = 'Continue'; $st = (& git -C $p status --porcelain 2>$null) -join ' '; $ErrorActionPreference = 'Stop'
Check 'verify -Precheck devolve o arquivo igual' @{ Code = $(if ($st -notmatch 'calc\.ts') { 0 } else { 1 }); Out = $st } 0 @()
# v3.57.0 (item A6): com verify.compile declarado, a mutação roda o Precheck sozinha antes e para cedo com a lista (nada de ~20 min
# até descobrir um mutante que não compila); com um Precheck verde registrado para a árvore, não repete.
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.57.0 A6: mutação sem -Precheck e com verify.compile → Precheck automático, para cedo no mutante que não compila (exit 1)' $r 1 @('Precheck \(automático, antes da mutação\)', 'M2: o mutante não compila', 'M3: o trecho aparece 0 vez')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Precheck', '-Only', 'M1', '-Root', $p)
$r2 = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Only', 'M1', '-Root', $p)
Check 'v3.57.0 A6: Precheck verde registrado para a árvore → a mutação seguinte não o repete' @{ Code = 0; Out = "pre=$($r.Code) " + $r2.Out + $(if ($r2.Out -match 'automático') { "`nREPETIU" }) } 0 @('pre=0', '^(?![\s\S]*REPETIU)')

# 12. v3.52.2 — note.md itens 2 a 17 (sprint 3 do piloto) e os contratos C1 a C8 da spec.
# 12a. item 8: "targets": {} (o modelo do guards.json) não é alvo configurado.
$p = Join-Path $tmp 'alvo-vazio'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": {} }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'item 8: targets {} — o next não pede .scn, vai aos planos' $r 0 @('planos da História H-014')
Put $p '.team-project/sprints/1/plan/T-070-x.md' "# Plano`n**Cenários:** SC-014`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-070-x.md', '-Root', $p)
Check 'item 8: targets {} — plan.ps1 cenários n-a (sem alvo)' $r 1 @('\| cenários \| n-a.*sem alvo')

# 12b. item 12: a linha de abertura do Registro com várias Tasks não conta como transição da primeira (reproduzido antes).
$p = Join-Path $tmp 'r24-abertura'; New-Project $p
$bd = Join-Path $p '.team-project/sprints/1/burndown.md'
Edit-File $bd "| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |" ("| T-041, T-041a | — → $($e.todo) | 2026-09-01 | SM (Planning) |`n| T-041 | $($e.todo) → $($e.plan) | 2026-09-01 10:00 | Arquiteto |")
Close-T041 $p
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Post', '-Root', $p)
Check 'item 12: -Post com a abertura multi-Task no Registro e a da Série sem Task: R24 ok (4 transições)' $r 0 @('\| R24 \| ok.*4 transi')

# 12c. itens 9 e 14: start com a Task já em 🟨 (sem -Mark vazio); escalonamento só por falha de papel, queda de ambiente não conta.
$p = Join-Path $tmp 'start'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'item 9: run start com a Task em 🟨 — dispatch sem -Mark, prompt do dev' $r 0 @('dispatch: developer · T-041', 'prompt do dev', 'model omitido')
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'item 14: 1 queda de ambiente + 1 GAP — o dev segue sem escalar' @{ Code = $(if ($r.Code -eq 0 -and $r.Out -notmatch 'sonnet') { 0 } else { 1 }); Out = $r.Out } 0 @()
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
# v3.73.0: o contador saiu do handoff/T-041.json (fail/gap/planSig) para o registro do bloqueio (handoff/T-041-bloqueio.json).
$blP = Join-Path $p '.team-project/sprints/1/handoff/T-041-bloqueio.json'
$bl = [System.IO.File]::ReadAllText($blP, $utf8)
Check 'v3.73.0 M1: 3 GAPs seguidos — o start dispara sem sonnet; o registro grava os GAPs (kind gap), nenhuma falha do código' @{ Code = $(if ($r.Code -eq 0 -and $r.Out -notmatch 'sonnet') { 0 } else { 1 }); Out = $r.Out + "`n" + $bl } 0 @('"to":"architect","kind":"gap"', '^(?![\s\S]*"kind":"fail")')
# 2 falhas do código do dev desde a última resposta de um dono → sonnet; depois do disparo, a contagem recomeça (D1).
$stF = '{"at":"2026-12-10 10:00:00","sig":"| R7-verify | falhou | suite exit 1 |","tree":"","to":"dev","kind":"fail"}'
$stA = '{"at":"2026-12-10 11:00:00","sig":"| R7-verify | falhou | suite exit 1 |","tree":"","to":"architect","kind":"repeat"}'
[System.IO.File]::WriteAllText($blP, ('{"task":"T-041","sonnet":0,"steps":[' + $stF + ',' + $stF + ']}'), $utf8)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
$bl = [System.IO.File]::ReadAllText($blP, $utf8)
Check 'v3.73.0 M1: 2 falhas do código desde a última resposta de um dono — a instância seguinte com sonnet; o registro marca onde o sonnet rodou' @{ Code = $r.Code; Out = $r.Out + "`n" + $bl } 0 @('model "sonnet" \(escalonamento: 2 falha\(s\) do código do dev desde a última resposta de um dono; 1 queda\(s\) de ambiente não contam; o GAP não conta; vale para esta instância\)', '"sonnet":2')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.71.0 M1 (D1): depois da instância em sonnet, o start seguinte volta sem sonnet' @{ Code = $(if ($r.Code -eq 0 -and $r.Out -notmatch 'sonnet') { 0 } else { 1 }); Out = $r.Out } 0 @()
# A resposta de um dono é a fronteira (antes, a emenda do plano): falha, falha, Arquiteto, falha → 1 falha, sem sonnet.
[System.IO.File]::WriteAllText($blP, ('{"task":"T-041","sonnet":0,"steps":[' + $stF + ',' + $stF + ',' + $stA + ',' + $stF + ']}'), $utf8)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.73.0 M1: 2 falhas antes da resposta do Arquiteto e 1 depois — sem sonnet (a resposta do dono recomeça a conta)' @{ Code = $(if ($r.Code -eq 0 -and $r.Out -notmatch 'sonnet') { 0 } else { 1 }); Out = $r.Out } 0 @()
# Chave developer no models.json vence o escalonamento.
[System.IO.File]::WriteAllText($blP, ('{"task":"T-041","sonnet":0,"steps":[' + $stF + ',' + $stF + ']}'), $utf8)
Put $p '.team-project/models.json' '{ "developer": "haiku" }'
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.71.0 M1: models.json com "developer" — a chave vence, sem escalonamento' @{ Code = $(if ($r.Code -eq 0 -and $r.Out -notmatch 'escalonamento') { 0 } else { 1 }); Out = $r.Out } 0 @()
Remove-Item -LiteralPath (Join-Path $p '.team-project/models.json') -Force
# v3.73.0: Task em 🔴 — o start recusa (exit 2) e manda devolver a linha 🔴 à sessão; mark -Reopen apaga o registro.
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'decidir a regra do lote', '-Cause', 'outside', '-Root', $p)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.73.0: start com a Task em 🔴 — recusa (exit 2), sem dev, e o executor devolve a linha 🔴 · a fila segue' $r 2 @('está em 🔴', 'T-041 🔴 bloqueada · a fila segue', '^(?![\s\S]*dispatch: developer)')
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Reopen', 'resume', '-Root', $p)
Check 'v3.73.0: sair de 🔴 (mark -Reopen) apaga o registro do bloqueio' @{ Code = 0; Out = "BL=" + (Test-Path -LiteralPath $blP) } 0 @('BL=False')

# 12d. item 10: commit pela mensagem em arquivo (aspas, corte no espaço), stage só do escopo do plano.
$p = Join-Path $tmp 'commit'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; & git -C $p config user.email t@t 2>$null; & git -C $p config user.name t 2>$null
Put $p '.gitignore' ".team-project/`n"; Put $p 'src/a.ts' "a`n"; Put $p 'other.txt' "x`n"
& git -C $p add -A 2>$null; & git -C $p commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
$sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbp "| $($e.qa) T-041 | Endpoint de exportação |" "| $($e.build) T-041 | Endpoint ""exportar"" com aspas e um título comprido o bastante para passar do limite |"
Edit-File (Join-Path $p '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $p '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/evidence/T-041.md') -Force
Put $p '.team-project/sprints/1/delivery/T-041.md' ("## Entrega — T-041`n`n### Verificação`n```````n> verify.ps1 -Mode full`nverify full T-041 · tudo exit 0`n```````n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n")
Edit-File (Join-Path $p '.team-project/sprints/1/plan/T-041-export.md') '## 3. Ambiente medido' "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n## 3. Ambiente medido"
Put $p 'src/a.ts' "b`n"; Put $p 'tests/a.spec.ts' "t`n"; Put $p 'other.txt' "y`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p)
$ErrorActionPreference = 'Continue'
$msgF = Join-Path $p 'msg.out'; & git -C $p log -1 --format=%B "--output=$msgF" 2>$null   # o console do 5.1 não decodifica o "…" em UTF-8
$msgL = @([System.IO.File]::ReadAllLines($msgF, $utf8)); Remove-Item -LiteralPath $msgF -Force
$subj = $msgL[0]; $bodyC = ($msgL | Select-Object -Skip 1) -join ' '
$files = @(& git -C $p show --name-only --format= HEAD 2>$null | Where-Object { $_ }) -join ','; $stc = (& git -C $p status --porcelain 2>$null) -join ' '
$ErrorActionPreference = 'Stop'
$okC = ($subj.Length -le 72) -and $subj.EndsWith('…') -and $subj.StartsWith('T-041: Endpoint "exportar"') -and ($bodyC -match 'passar do limite') -and ($files -eq 'src/a.ts,tests/a.spec.ts') -and ($stc -match 'other\.txt')
Check 'item 10: commit -F com aspas e assunto cortado no espaço; só o escopo do plano; pendente de fora citado' @{ Code = $(if ($okC) { 0 } else { 1 }); Out = $r.Out + "`nSUBJ=$subj`nBODY=$bodyC`nFILES=$files`nST=$stc" } 0 @('commit: [0-9a-f]{7,} T-041: ', 'de outro dono, ficou fora do commit: other\.txt', 'Devolva a linha à sessão: "T-041 ✅ fechada · commit [0-9a-f]{7,} · 1 rodadas"')

# 12e. item 13: o documento de desenho (docs/) fica fora da impressão da árvore; o código continua dentro.
$p = Join-Path $tmp 'arvore'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"; Put $p 'docs/sdd/03-architecture.md' "# SDD`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output ''Tests: 1 passed'' {tests}", "suite": "Write-Output ''Tests: 3 passed''" } }'
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Put $p 'docs/sdd/03-architecture.md' "# SDD`natualizado depois do full`n"; Put $p 'docs/sdd/04-novo.md' "# novo`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $p)
Check 'item 13: SDD editado depois do full não muda a árvore (verify check IGUAL)' $r 0 @('IGUAL')
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b + 0; // fim`n}`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $p)
Check 'item 13: código mudado depois do full continua mudando a árvore' $r 1 @('DIFERENTE')
# item 7: o mesmo leitor no verify — linha em branco no meio do bloco **Mutações:** não o encerra.
Edit-File (Join-Path $p '.team-project/sprints/1/plan/T-041-export.md') '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b + 0`` → ``a - b```n`n- M2 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// x```n`n**Cobertura:** n/a`n`n## 3. Ambiente")
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', '.team-project/sprints/1/plan/T-041-export.md', '-Precheck', '-Root', $p)
Check 'item 7: verify lê as 2 mutações separadas por linha em branco' $r 0 @('2 de 2 mutação')

# 12f. C4 (item 5) e item 7 no plan.ps1: contagem recontada, premissas, documento de desenho, um leitor das mutações.
$p = Join-Path $tmp 'plano3'; New-Project $p
Put $p 'src/a.ts' "foo()`nfoo()`nbar`nqux`n"; Put $p 'src/b.ts' "foo`n"; Put $p 'docs/x.md' "foo`n"
$pl = '.team-project/sprints/1/plan/T-080-x.md'
$planHead = "# Plano`n**Cenários:** nenhum — interno`n**Risco:** regra de negócio`n**Layout novo:** sim`n**Envelope de medidas:** nenhum — fixture (regra 33, v3.57.1)`n`n"
$planEnv = "**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n| Pré-requisito | Comando | Saída real | Log | Atende? |`n|---|---|---|---|---|`n| Node | node -v | v20 | — | sim |`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``bar`` → ``baz```n`n- M2 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``qux`` → ``quux```n`n"
Put $p $pl ($planHead + "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n" + $planEnv + "**Cobertura:** x`n- M3 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``zz`` → ``yy```n`n### Premissas`n- Contagem: ``foo`` em ``src/*.ts`` → 3`n- Contagem: ``foo`` em ``src/a.ts;docs/*.md`` → 5`n- P1 · src tem dois arquivos · medido: ``ls src`` → 2`n- P2 · o render é estável`nIsto está não validado.`n`n## 9. Onde parar`n- Pré-requisito ausente`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'C4: contagem errada, premissa sem medição, "não validado" solto, layout sem Documentos vivos, mutação fora do bloco: exit 1' $r 1 @('\| mutação \| falhou.*M3 fora do bloco', '\| contagem \| falhou.*o plano diz 5, a recontagem dá 3', '\| premissa \| falhou.*P2 · o render.*não validado', '\| desenho \| falhou.*sem a linha \*\*Documentos vivos:')
Put $p $pl ($planHead + "**Documentos vivos:** ``docs/sdd/03-architecture.md`` §4 — tela de exportação`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n" + $planEnv + "### Premissas`n- Contagem: ``foo`` em ``src/*.ts`` → 3`n- Contagem: ``foo`` em ``src/a.ts;docs/*.md`` → 3`n- P1 · src tem dois arquivos · medido: ``ls src`` → 2`n- P2 · o render é estável · não exercitada: sem navegador no plano · verifica: dev em verify full`n`n## 9. Onde parar`n- Pré-requisito ausente`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'C4: contagens iguais, premissas medidas ou com quem verifica, Documentos vivos com o SDD; 2 mutações com linha em branco entre elas' $r 0 @('\| mutação \| ok.*2 mutação', '\| contagem \| ok.*2 contagem', '\| premissa \| ok.*2 premissa\(s\): 1 medida', '\| desenho \| ok.*Documentos vivos: docs/sdd/03')
Put $p $pl ($planHead + "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n``docs/sdd/03-architecture.md```n`n" + $planEnv + "### Premissas`n- P1 · o render é estável · não exercitada: sem navegador · verifica: dev em verify full`n`n## 9. Onde parar`n- Pré-requisito ausente`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'C4: layout novo sem premissa medida; SDD em Arquivos tocados (o dev não edita o SDD): falhou' $r 1 @('\| premissa \| falhou.*Layout novo:\*\* sim sem nenhuma premissa medido', '\| desenho \| falhou.*o dev não edita o SDD')

# 12g. C2 (item 3): .interrupted vira RETOMADA com o "Parei no passo"; item 17: SESSÃO medida pelo transcript.
$p = Join-Path $tmp 'queda'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### Parei no passo`npasso 3 de 5 — testes do exportador`n"
Put $p '.team-project/.interrupted' '[{"type":"team:task-runner","work":"T-041","parent":"","desde":"2026-10-26 10:00:00","last":"Edit src/a.ts","at":"10:42","session":"s1"},{"type":"team:developer","work":"T-041","parent":"abc","desde":"2026-10-26 10:05:00","last":"verify.ps1","at":"10:41","session":"s1"}]'
$tr = (Join-Path $p 'transcript.jsonl') -replace '\\', '/'
Put $p 'transcript.jsonl' ('{"type":"assistant","uuid":"u1","message":{"model":"claude-opus-5-5","id":"msg_1","type":"message","usage":{"input_tokens":10,"cache_creation_input_tokens":100,"cache_read_input_tokens":1000,"output_tokens":5}}}' + "`n" + '{"type":"assistant","uuid":"u2","message":{"model":"claude-opus-5-5","id":"msg_1","type":"message","usage":{"input_tokens":10,"cache_creation_input_tokens":100,"cache_read_input_tokens":1000,"output_tokens":9}}}' + "`n" + '{"type":"assistant","uuid":"u3","message":{"model":"<synthetic>","id":"msg_9","type":"message","usage":{"input_tokens":0,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":0}}}' + "`n" + '{"type":"assistant","uuid":"u4","message":{"model":"claude-opus-5-5","id":"msg_2","type":"message","usage":{"input_tokens":5,"cache_creation_input_tokens":20000,"cache_read_input_tokens":150000,"output_tokens":50}}}' + "`n")
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-02T10:00:00","duration_s":60,"processed":1000,"dest":".team-project/sprints/1/consumption.md","session_transcript":"' + $tr + '"}' + "`n")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C2: .interrupted — RETOMADA por Task com os tipos, a última ação e o Parei no passo; o arquivo sai' @{ Code = $r.Code; Out = $r.Out + "`nINT=" + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/.interrupted')) { 'presente' } else { 'apagado' }) } 0 @('RETOMADA: a sessão anterior caiu com T-041 em andamento \(team:task-runner, team:developer\), última ação Edit src/a\.ts às 10:42 · parei no passo: passo 3 de 5', 'INT=apagado')
Check 'item 17: SESSÃO com chamadas por message.id (sem <synthetic>) e o contexto da última; aviso acima do teto (v3.66.2: padrão 100 mil)' $r 0 @('SESSÃO: 2 chamada\(s\) · contexto da última 170 mil tokens', 'aviso: acima de 100 mil')
# v3.57.2 (note.md item 21): acima do teto e sem agente em voo, a próxima ação é reiniciar a sessão (o veredito libera a G20); teto 0 desliga.
Check 'v3.57.2 item 21: sessão acima do teto (150 mil) sem agente em voo → PRÓXIMA AÇÃO: reiniciar a sessão (/clear e /sm sprint run) e o veredito "reiniciar"' @{ Code = $r.Code; Out = $r.Out + "`nNV=" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/.next-verdict')) } 0 @('PRÓXIMA AÇÃO: reiniciar a sessão — contexto da última chamada 170 mil', '/clear e depois /sm sprint run', 'NV=.*"acao":"reiniciar"')
Put $p '.team-project/guards.json' '{ "run": { "sessionContextCap": 0 } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.57.2 item 21: run.sessionContextCap 0 desliga o reinício (o aviso fica, no padrão de 100 mil)' $r $r.Code @('aviso: acima de 100 mil', '^(?![\s\S]*reiniciar a sessão)')
# v3.66.2 (item E): o valor que o projeto declarou vale — 200 mil com a sessão em 170 mil não reinicia nem avisa.
Put $p '.team-project/guards.json' '{ "run": { "sessionContextCap": 200000 } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.66.2 item E: run.sessionContextCap declarado (200 mil) vale — a sessão em 170 mil não reinicia nem recebe o aviso' $r $r.Code @('SESSÃO: 2 chamada\(s\) · contexto da última 170 mil tokens', '^(?![\s\S]*reiniciar a sessão)', '^(?![\s\S]*aviso: acima de)')
Remove-Item -LiteralPath (Join-Path $p '.team-project/guards.json') -Force -ErrorAction SilentlyContinue
# v3.57.4: depois do /clear o usage.jsonl ainda cita a sessão antiga (170 mil); a SESSÃO mede a corrente (.session-transcript).
$trN = (Join-Path $p 'nova.jsonl') -replace '\\', '/'
Put $p 'nova.jsonl' ('{"type":"assistant","uuid":"n1","message":{"model":"claude-opus-5-5","id":"msg_n1","type":"message","usage":{"input_tokens":5,"cache_creation_input_tokens":30000,"cache_read_input_tokens":20000,"output_tokens":50}}}' + "`n")
Put $p '.team-project/.session-transcript' $trN
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.57.4: sessão nova pelo .session-transcript (50 mil) — usage.jsonl antigo acima do teto não manda reiniciar' $r $r.Code @('SESSÃO: 1 chamada\(s\) · contexto da última 50 mil tokens', '^(?![\s\S]*reiniciar a sessão)', '^(?![\s\S]*170 mil)')
Put $p '.team-project/.session-transcript' ((Join-Path $p 'ainda-nao-existe.jsonl') -replace '\\', '/')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.57.4: transcript da sessão nova ainda sem arquivo — SESSÃO cala, sem cair no usage.jsonl antigo' $r $r.Code @('^(?![\s\S]*SESSÃO:)', '^(?![\s\S]*reiniciar a sessão)')
Remove-Item -LiteralPath (Join-Path $p '.team-project/.session-transcript') -Force -ErrorAction SilentlyContinue

# 12h. C5 (item 15) e C6 (item 11): veredito da última rodada, aceite com dívida do PO e a correção do portão como Q-S<n>.
$p = Join-Path $tmp 'portao'; New-Project $p
$sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbp "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"; Edit-File $sbp "| $($e.todo) T-041a |" "| $($e.ok) T-041a |"
$qrj = Join-Path $p '.team-project/quality/1/S1/result.json'; Put $p '.team-project/quality/1/S1/result.json' '{"tree":null}'
$valp = Join-Path $p '.team-project/sprints/1/validation.md'
$setTimes = { param($valNewer) $now = Get-Date; (Get-Item -LiteralPath $qrj).LastWriteTime = $(if ($valNewer) { $now.AddHours(-1) } else { $now }); (Get-Item -LiteralPath $valp).LastWriteTime = $(if ($valNewer) { $now } else { $now.AddHours(-1) }) }
$warn = [char]::ConvertFromUtf32(0x26A0) + [char]0xFE0F; $failMk = [char]::ConvertFromUtf32(0x274C)
Put $p '.team-project/sprints/1/validation.md' "# Validação`n`n**Veredito:** $warn aprovado com ressalva — 2026-09-05`n"; & $setTimes $true
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C5: veredito ⚠️ sem decisão do PO — abrir Q-S1 (seção Correção do portão) e a via do aceite com dívida' $r 0 @('abrir Q-S1 — correção do portão', '## Correção do portão — sprint 1', 'Decisão do PO:\*\* aceito com dívida')
[System.IO.File]::AppendAllText($valp, "`n**Veredito (rodada 2):** $($e.ok) aprovado — 2026-09-06`n", $utf8); & $setTimes $true
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C6: **Veredito (rodada 2):** ✅ (a última ocorrência) passa o portão' $r 0 @('consolidação dos documentos vivos')
Put $p '.team-project/sprints/1/validation.md' "# Validação`n`n**Veredito:** $failMk reprovado`n`n**Veredito (rodada 2):** $warn aprovado com ressalva`n`n**Decisão do PO:** aceito com dívida — contraste da tela 3, H-020 no backlog`n"; & $setTimes $true
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C6: ⚠️ com Decisão do PO aceito com dívida passa o portão' $r 0 @('consolidação dos documentos vivos')
Edit-File $valp "**Veredito (rodada 2):** $warn aprovado com ressalva" "**Veredito (rodada 2):** $failMk reprovado"; & $setTimes $true
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C6: ❌ nunca passa pela Decisão do PO' $r 0 @('abrir Q-S1')
Edit-File $sbp '## Entradas fora da Planning' ("## Correção do portão — sprint 1`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|`n| $($e.todo) Q-S1 | Corrigir achados 1 e 2 | 1 | dev | — | ``plan/`` | — | nenhum aplicável — correção do portão | testes |`n`n## Entradas fora da Planning")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C5: Q-S1 no quadro sem plano — plano de correção (Arquiteto), marcada 🟦 pelo mark.ps1' $r 0 @('plano de correção do portão — Q-S1', "mark: Q-S1 $($e.todo) → $($e.plan)", 'team:architect')
$r = Invoke-Check 'close.ps1' @('-Task', 'Q-S1', '-Root', $p)
Check 'C5: close.ps1 acha a Q-S1 sob ## Correção do portão — R20 ok' $r 1 @('\| R20 \| ok.*correção do portão')
Edit-File $sbp "| $($e.plan) Q-S1 |" "| $($e.ok) Q-S1 |"; & $setTimes $true
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C5: Q-S1 fechada e veredito ainda ❌ mais novo que a medição — abrir Q-S1b' $r 0 @('abrir Q-S1b')
& $setTimes $false
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'C5: medição mais nova que o validation.md — o QA revisa o veredito (rodada 3)' $r 0 @('revisar o veredito', 'Veredito \(rodada 3\)')

# 12i. C7 (item 16): Review adiada é caminho formal no R21; a Review seguinte traz as Histórias herdadas.
$p = Join-Path $tmp 'adiada'; New-Project $p
Put $p '.team-project/sprints/1/retrospective.md' "# Retro`n"
Put $p '.team-project/sprints/1/review.md' "# Review — Sprint 1`n`n**Estado:** adiada para o sprint 2 — alvo de execução indisponível; decisão do stakeholder em README §7`n"
$r = Invoke-Check 'project.ps1' @('-Root', $p)
Check 'C7: sprint fechado com Review adiada (sem dossiê nem tabela): R21 ok' $r 0 @('\| R21 \| ok.*Review adiada: sprint 1 → 2')
Put $p '.team-project/sprints/2/retrospective.md' "# Retro`n"; Put $p '.team-project/sprints/2/review.md' "# Review — Sprint 2`n`n### Histórias do sprint`n"
$r = Invoke-Check 'project.ps1' @('-Root', $p)
Check 'C7: a Review do sprint 2 sem "Histórias herdadas do sprint 1": R21 falhou' $r 0 @('\| R21 \| falhou.*Histórias herdadas do sprint 1')
Put $p '.team-project/sprints/1/review.md' "# Review — Sprint 1`n`n**Estado:** adiada`n"
$r = Invoke-Check 'project.ps1' @('-Root', $p)
Check 'C7: adiada sem o sprint de destino e o motivo: R21 falhou' $r 0 @('\| R21 \| falhou.*adiada sem .para o sprint')

# 12j. C3: o executor de Task (role task-runner, gravado pela G16) é papel próprio no consumo e no kanban; o filho diz quem o chamou.
$p = Join-Path $tmp 'executor'; New-Project $p
$bdx = Join-Path $p '.team-project/sprints/1/burndown.md'; $kbx = Join-Path $p '.team-project/sprints/1/kanban.md'
[System.IO.File]::WriteAllText($kbx, "# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText($bdx, $utf8).Replace('# Burndown — Sprint 1', ''), $utf8); Remove-Item -LiteralPath $bdx -Force
Put $p '.team-project/usage.jsonl' ('{"role":"task-runner","work":"T-041","model":"claude-sonnet-5-5","start":"2026-09-03T10:00:00","duration_s":120,"processed":50000,"dest":".team-project/sprints/1/consumption.md","agent_id":"tr1","round":1,"children":["dv1"]}' + "`n" + '{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-03T10:01:00","duration_s":300,"processed":200000,"dest":".team-project/sprints/1/consumption.md","agent_id":"dv1","round":1}' + "`n")
[System.IO.File]::AppendAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), "`n## Totais do sprint (derivado)`n| Papel | Modelo | Σ tokens processados | Instâncias | Rodadas | Duração total | Σ notificação |`n|---|---|---|---|---|---|---|`n", $utf8)
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r2 = Invoke-Check 'kanban.ps1' @('-Root', $p)
Check 'C3: task-runner nas tabelas (Totais e Por papel e modelo), o dev "chamado por task-runner"' @{ Code = $r.Code + $r2.Code; Out = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8) + "`n" + [System.IO.File]::ReadAllText($kbx, $utf8) } 0 @('\| task-runner \| sonnet 5\.5 \| `Agent` \| T-041 \| cerimônia', '\| dev \| haiku 5\.5 .*chamado por task-runner; medido: dv1#1', '\| task-runner \| sonnet 5\.5 \| 50\.000 \| 1 \| 1 ', '\| task-runner \| sonnet 5\.5 \| 1 \| — \| — \| — \| 02:00 \|')

# 12k. v3.73.3 (plano-regua-no-plano-e-divisao.md, Entrega C): o consumo mostra o que foi cache e o que foi custo.
# K1: o kanban ordena pelo custo e separa novos (entrada + cache gravado + saída) de cache lido; K2: a Nota traz o gravado e
# o custo, e os Totais ganham Custo e Cache lido; K3: uma tabela de preço só (prices.json), lida também pelo transcript-metrics.js.
$p = Join-Path $tmp 'custo-cache'; New-Project $p
$bdk = Join-Path $p '.team-project/sprints/1/burndown.md'; $kbk = Join-Path $p '.team-project/sprints/1/kanban.md'
[System.IO.File]::WriteAllText($kbk, "# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText($bdk, $utf8).Replace('# Burndown — Sprint 1', ''), $utf8); Remove-Item -LiteralPath $bdk -Force
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-03T10:00:00","duration_s":300,"input":5,"cache_write":3000,"cache_read":50000,"output":400,"processed":53405,"usd":0.05,"dest":".team-project/sprints/1/consumption.md","agent_id":"dk1","round":1}' + "`n" + '{"role":"architect","work":"T-041","model":"claude-opus-5-5","start":"2026-09-03T11:00:00","duration_s":120,"input":10,"cache_write":1000,"cache_read":9000,"output":500,"processed":10510,"usd":1.2,"dest":".team-project/sprints/1/consumption.md","agent_id":"ak1","round":1}' + "`n")
[System.IO.File]::AppendAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), "`n## Totais do sprint (derivado)`n| a | b |`n|---|---|`n", $utf8)
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
$r2 = Invoke-Check 'kanban.ps1' @('-Root', $p)
$kbkT = [System.IO.File]::ReadAllText($kbk, $utf8); $cskT = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8)
Check 'v3.73.3 K1: kanban pelo custo, com novos × cache lido (o Arquiteto antes do dev, mesmo com menos tokens), sem nota de rodada sem custo' @{ Code = $r2.Code; Out = $kbkT + $(if ($kbkT -match 'sem custo') { "`nNOTA=indevida" } else { '' }) } 0 @('(?s)\| arc \| opus 5\.5 \| 1 \| US\$ 1,20 \| 1\.510 \| 9\.000 \| 02:00 \|.*\| dev \| haiku 5\.5 \| 1 \| US\$ 0,05 \| 3\.405 \| 50\.000 \| 05:00 \|', '\*\*US\$ 1,25\*\* \| \*\*4\.915\*\* \| \*\*59\.000\*\*', '\| T-041 \| — \| US\$ 1,25 · 07:00 \| — \| — \| US\$ 1,25 · 07:00 \|')
Check 'v3.73.3 K2: a Nota traz o cache gravado e o custo; os Totais terminam em Custo e Cache lido' @{ Code = $r.Code; Out = $cskT } 0 @('cache lido 9\.000; gravado 1\.000; saída 500; .*custo US\$ 1,20', '\| Cota 5h \| Cota semana \| Custo \| Cache lido \|', '\| arc \| opus 5\.5 \| 10\.510 \| 1 \| 1 \| .* \| US\$ 1,20 \| 9\.000 \|', '\*\*Total do sprint\*\* .* \*\*US\$ 1,25\*\* \| \*\*59\.000\*\* \|', '\| Quando \| Item \| Papel \| Modelo \| Custo \| Novos \| Cache lido \| Tempo \|')
# K3: preço por modelo (o cache lido não é mais 0,1× a entrada para todo modelo), TTL de 1 h, faixa do Haiku, modelo fora da tabela.
$prKf = Join-Path ([IO.Path]::GetTempPath()) ('prices-k3-' + [guid]::NewGuid().ToString('N') + '.ps1')
[System.IO.File]::WriteAllText($prKf, (". '$(Join-Path $checks 'prices.ps1')'; " + '$f = { param($m, $u) $v = Get-CallUsd $m ([pscustomobject]$u); if ($null -eq $v) { "null" } else { [Math]::Round($v, 6).ToString([Globalization.CultureInfo]::InvariantCulture) } }; ' + '(& $f "claude-opus-5-5" @{ input_tokens = 1000; cache_creation_input_tokens = 1000; cache_read_input_tokens = 10000; output_tokens = 100 }) + "|" + (& $f "claude-opus-5-5" @{ input_tokens = 1000; cache_creation_input_tokens = 1000; cache_read_input_tokens = 10000; output_tokens = 100; cache_creation = [pscustomobject]@{ ephemeral_5m_input_tokens = 0; ephemeral_1h_input_tokens = 1000 } }) + "|" + (& $f "claude-sonnet-5-5" @{ input_tokens = 0; cache_creation_input_tokens = 0; cache_read_input_tokens = 10000; output_tokens = 0 }) + "|" + (& $f "claude-haiku-5-5" @{ input_tokens = 0; cache_creation_input_tokens = 0; cache_read_input_tokens = 200000; output_tokens = 1000 }) + "|" + (& $f "claude-haiku-4-5-20251001" @{ input_tokens = 1000; cache_creation_input_tokens = 0; cache_read_input_tokens = 0; output_tokens = 0 }) + "|" + (& $f "claude-x-9-9" @{ input_tokens = 1 })'), $utf8)
$prK = & powershell -NoProfile -ExecutionPolicy Bypass -File $prKf 2>&1 | Out-String
Remove-Item -LiteralPath $prKf -ErrorAction SilentlyContinue
Check 'v3.73.3 K3: Opus 5.5 com cache lido a 0,20/M (0,013), TTL de 1 h a 2× (0,016), Sonnet 5.5 a 0,10/M, Haiku 5.5 acima de 100 mil na faixa de cima, sufixo de data ignorado, fora da tabela = null' @{ Code = 0; Out = $prK } 0 @('0\.013\|0\.016\|0\.001\|0\.0125\|0\.001\|null')
$tmK = [System.IO.File]::ReadAllText((Join-Path (Split-Path $checks -Parent) 'metrics/transcript-metrics.js'), $utf8)
Check 'v3.73.3 K3: o transcript-metrics.js lê o prices.json e não tem tabela própria' @{ Code = 0; Out = $(if ($tmK -match "checks', 'prices\.json'" -and $tmK -notmatch "'claude-opus-5-5': \[") { 'uma tabela' } else { 'duas tabelas' }) } 0 @('^uma tabela$')

# 13. v3.52.3 — note.md itens 1 a 5, 9 e 10 (sprint 4 do garden).
# 13a. item 1: sem alvo, o cartão não manda rodar o accept.
$p = Join-Path $tmp 'cartao-sem-alvo'; New-Project $p
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
$ct = if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }
Check 'item 1: sem targets, o cartão diz que o accept não roda e não traz o comando' @{ Code = $(if ($ct -notmatch 'accept\.ps1 -Task') { $r.Code } else { 1 }); Out = $ct } 0 @('\*\*Cenários:\*\* SC-014 — sem alvo de execução: o accept não roda')

# 13b. item 2: o orçamento do full estima a suíte pela história dela, não pela duração do build.
$p = Join-Path $tmp 'verify3'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"; Put $p 'src/calc.ts' "export const x = 1`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output ''Build succeeded''", "suite": "Write-Output ''Tests: 3 passed''" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '1', '-Root', $p)
Check 'item 2: sem história da suíte, vale a regra antiga (cabe no minuto, roda tudo)' $r 0 @('tudo exit 0', 'suite: exit 0')
Put $p '.team-project/verify/1/T-040/result.json' '{ "task": "T-040", "full": { "at": "2026-10-26 10:00:00", "tree": "x", "commands": [ { "key": "build", "exit": 0, "seconds": 20 }, { "key": "suite", "exit": 0, "seconds": 480 } ] } }'
Put $p 'src/calc.ts' "export const x = 2`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '1', '-Root', $p)
Check 'item 2: suíte de 480 s na história de outra Task não cabe no minuto que sobra: fica pendente, exit 3' $r 3 @('PARCIAL: 1 comando', 'pendente\(s\): suite')
# 13b2. v3.57.1 (note.md item 3, sprint 5 do garden): a cobertura não roda antes da suíte pendente — lia o resumo da rodada
# anterior ("não medido" ou verde velho). A cobertura daqui só passa se ler o resumo que a suíte DESTA rodada gravou.
$pv = Join-Path $tmp 'verify-cov'; New-Project $pv
$ErrorActionPreference = 'Continue'
& git -C $pv init -q 2>$null; Put $pv '.gitignore' ".team-project/`nout/`n"; Put $pv 'src/calc.ts' "export const x = 1`n"
& git -C $pv add -A 2>$null; & git -C $pv -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $pv '.team-project/guards.json' '{ "verify": { "build": "Write-Output ''Build succeeded''", "suite": "New-Item -ItemType Directory -Force out | Out-Null; Set-Content out/resumo.txt (git rev-parse HEAD); Write-Output ''Tests: 3 passed''", "coverage": "if ((Test-Path out/resumo.txt) -and ((Get-Content out/resumo.txt) -eq (git rev-parse HEAD))) { Write-Output ''cobertura: medida'' } else { Write-Output ''cobertura: modulo nao medido''; exit 1 }" } }'
Put $pv '.team-project/verify/1/T-040/result.json' '{ "task": "T-040", "full": { "at": "2026-10-26 10:00:00", "tree": "x", "commands": [ { "key": "build", "exit": 0, "seconds": 20 }, { "key": "suite", "exit": 0, "seconds": 480 }, { "key": "coverage", "exit": 0, "seconds": 2 } ] } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '1', '-Root', $pv)
Check 'v3.57.1 item 3: suíte pendente leva a cobertura junto (antes a cobertura rodava sem a suíte e lia o resumo velho)' $r 3 @('PARCIAL: 1 comando', 'pendente\(s\): suite, coverage', '^(?![\s\S]*coverage: exit)')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '1', '-Root', $pv)
Check 'v3.57.1 item 3: na chamada seguinte a suíte roda e a cobertura logo depois dela (curta pela história, fora do orçamento), e lê o resumo desta rodada' $r 0 @('tudo exit 0', 'suite: exit 0', 'coverage: exit 0 .*cobertura: medida')

# 13c. item 4: uma rodada por Task — trava viva → exit 5; trava de processo morto é resto e sai.
$lk = Join-Path $p '.team-project/verify/1/T-041/verify.lock'
Put $p '.team-project/verify/1/T-041/verify.lock' ('{"pid":' + $PID + ',"started":"' + (Get-Process -Id $PID).StartTime.ToString('o') + '","mode":"full","at":"2026-10-27 10:00:00"}')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'item 4: outra rodada viva da mesma Task: OCUPADO, exit 5, a trava dela fica' @{ Code = $r.Code; Out = $r.Out + "`nTRAVA=" + (Test-Path -LiteralPath $lk) } 5 @('OCUPADO — outra rodada desta Task \(full', '-WaitBusySeconds 540', 'TRAVA=True')
Put $p '.team-project/verify/1/T-041/verify.lock' '{"pid":999999,"started":"2001-01-01T00:00:00","mode":"full","at":"2026-10-27 09:00:00"}'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'item 4: trava de processo morto sai; a rodada roda e apaga a própria trava' @{ Code = $r.Code; Out = $r.Out + "`nTRAVA=" + (Test-Path -LiteralPath $lk) } 0 @('tudo exit 0', 'TRAVA=False')
# v3.53.2: -WaitBusySeconds espera a rodada viva acabar na mesma chamada e segue (o dev novo não pausa o run).
# v3.65.9: a rodada viva dura 20 s (eram 7): com 8 blocos em paralelo o verify levava mais de 7 s para subir, achava a trava
# já solta e o caso falhava sem "esperou" (3 rodadas completas seguidas).
$sleeper = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep -Seconds 20' -PassThru -WindowStyle Hidden
Put $p '.team-project/verify/1/T-041/verify.lock' ('{"pid":' + $sleeper.Id + ',"started":"' + $sleeper.StartTime.ToString('o') + '","mode":"full","at":"2026-10-27 10:00:00"}')
Put $p 'src/calc.ts' "export const x = 21`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-MaxMinutes', '30', '-WaitBusySeconds', '60', '-Root', $p)
Check 'v3.53.2: OCUPADO com -WaitBusySeconds espera a rodada anterior acabar e roda a sua' @{ Code = $r.Code; Out = $r.Out + "`nTRAVA=" + (Test-Path -LiteralPath $lk) } 0 @('esperou \d+ s pela rodada anterior \(full, pid', 'tudo exit 0', 'TRAVA=False')

# 13d. item 5: comando acima de 80 % do teto por comando sai com "atenção:".
Put $p '.team-project/guards.json' '{ "verify": { "suite": "Start-Sleep -Milliseconds 14000; Write-Output ''Tests: 3 passed''" } }'
Put $p 'src/calc.ts' "export const x = 3`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-042', '-Mode', 'full', '-TimeoutMinutes', '0.3', '-Root', $p)
# v3.68.0: sob carga a saída chega perto dos 18 s; o prazo estende com bytes novos e a suíte passa (antes, exit 124).
Check 'item 5: suíte perto do teto (18 s): atenção com a fração e a saída (dividir verify.suite)' $r 0 @('atenção: suite levou (1[4-9]|2\d) s, (7[89]|[89]\d|1[01]\d) % do teto por comando \(18 s', 'divide o comando em guards.json → verify')

# 13e. item 10: o done -Result gap grava a rota no run-log.md e pede ao Arquiteto estender a decisão.
$p = Join-Path $tmp 'gap-log'; New-Project $p
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n🔺 GAP: o plano manda rodar accept sem .scn`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'processo', '-Root', $p)
$rl = Join-Path $p '.team-project/sprints/1/run-log.md'
Check 'item 10: rota do GAP no run-log.md (pelo done); v3.53.7: decisão comum uma vez em architect/decisions, citada nos planos' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $rl) { [System.IO.File]::ReadAllText($rl, $utf8) } else { 'sem run-log' }) } 0 @('grave-a UMA vez como D-<k> em \.team-project/architect/decisions/S1\.md', 'não copie o texto em plano nenhum', '\| Quando \| Item \| Decisão \| Porquê \| Evidência \|', '\| T-041 \| 🔺 GAP \[process · executor \(-Cause\)\] → Arquiteto em instância nova .* \| 🔺 GAP: o plano manda rodar accept sem \.scn \| sprints/1/delivery/T-041\.md \|')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'item 10: queda de ambiente também vira linha do run-log.md' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText($rl, $utf8) } 0 @('\| T-041 \| queda de ambiente \(1 neste bloco\)')

# 13f. item 9: o agente cortado pelo limite (sem SubagentStop) é medido pelo run.ps1 next; o consumo tem a coluna US$.
$p = Join-Path $tmp 'cortado'; New-Project $p
$sd = Join-Path $tmp 'tr-cortado/sessX/subagents'; New-Item -ItemType Directory -Force $sd | Out-Null
$atr = Join-Path $sd 'agent-cut0000001.jsonl'
[System.IO.File]::WriteAllLines($atr, [string[]]@(
    '{"type":"user","timestamp":"2026-10-27T03:00:00Z","message":{"role":"user","content":"Construa a T-041 — exporta"}}',
    '{"type":"assistant","timestamp":"2026-10-27T03:00:10Z","message":{"id":"c1","model":"claude-haiku-5-5","usage":{"input_tokens":10,"cache_creation_input_tokens":1000,"cache_read_input_tokens":200000,"output_tokens":100}}}',
    '{"type":"assistant","timestamp":"2026-10-27T03:58:31Z","message":{"id":"c2","model":"<synthetic>","content":[{"type":"text","text":"You''ve hit your weekly limit · resets Oct 30, 1pm"}],"usage":{"input_tokens":0,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":0}}}'), (New-Object System.Text.UTF8Encoding($false)))
$stj = (Join-Path $tmp 'tr-cortado/sessX.jsonl'); Set-Content -LiteralPath $stj '{}' -Encoding UTF8
Put $p '.team-project/.interrupted' ('[' + (@{ type = 'team:developer'; work = 'T-041'; parent = ''; desde = '2026-10-27 03:00:00'; last = 'verify.ps1'; at = '2026-10-27 03:58:00'; session = 'sessX'; agent_id = 'cut0000001'; transcript = $atr; session_transcript = $stj } | ConvertTo-Json -Compress) + ']')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$uj = Join-Path $p '.team-project/usage.jsonl'
Check 'item 9: agente cortado medido pelo next, com US$ do Haiku acima de 100 mil (0,5) e sem a chamada sintética' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $uj) { [System.IO.File]::ReadAllText($uj, $utf8) } else { 'sem usage' }) } $r.Code @('consumo: developer T-041 medido pelo transcript \(parou sem SubagentStop\)', '"agent_id":"cut0000001".*"calls":2.*"processed":201110,"usd":0\.0109')
$p = Join-Path $tmp 'usd'; New-Project $p
Put $p '.team-project/usage.jsonl' ('{"role":"architect","work":"T-041","model":"claude-opus-5-5","start":"2026-09-03T10:00:00","duration_s":120,"processed":500000,"usd":1.5,"dest":".team-project/sprints/1/consumption.md","agent_id":"ar1","round":1}' + "`n" + '{"role":"developer","work":"T-041","model":"claude-haiku-4-5","start":"2026-09-03T10:05:00","duration_s":60,"processed":100000,"dest":".team-project/sprints/1/consumption.md","agent_id":"dv1","round":1}' + "`n")
[System.IO.File]::AppendAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), "`n## Totais do sprint (derivado)`n| a | b |`n|---|---|`n", $utf8)
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
# v3.53.6 (decisão do stakeholder): Totais com Cota 5h e Cota semana; sem registro da cota, "—" e o aviso. v3.73.3 (D6): o US$ volta como preço de API, ao lado da cota.
$ct = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8)
Check 'v3.53.6: Totais com Cota 5h e Cota semana "—" e o aviso sem registro da cota (v3.73.3: o US$ do preço de API volta ao lado da cota; sem usd, "—")' @{ Code = $r.Code; Out = $r.Out + $ct } 0 @('\| Σ notificação \| Cota 5h \| Cota semana \| Custo \| Cache lido \|', '\| arc \| opus 5\.5 \| 500\.000 \| 1 \| 1 \| 02:00 \| 0 \| — \| — \| US\$ 1,50 \|', '\| dev \| haiku 4\.5 \| 100\.000 \| 1 \| 1 \| 01:00 \| 0 \| — \| — \| — \|', '## Cota da assinatura \(derivado\)', 'sem registro da cota — ative a status line do plugin \(how-to\)', 'mantida\(s\); sem registro da cota\.')

# 14. v3.53.1 — plugin-report do sprint 4 do garden (itens 1, 3, 8, 14, 15, 16).
# 14a. item 15: o dev voltou com TETO (G23) — done -Result teto grava o run-log e manda instância nova, sem Arquiteto.
$p = Join-Path $tmp 'teto'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.todo) T-041a |" "| $($e.ok) T-041a |"   # sem plano, levaria o next ao preparo
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### Parei no passo`npasso 3 de 5 — falta a mutação; emulador ligado`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'teto', '-Root', $p)
$rl = Join-Path $p '.team-project/sprints/1/run-log.md'
Check 'item 15: done -Result teto — ponto de retomada, run-log e start de novo sem Arquiteto' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $rl) { [System.IO.File]::ReadAllText($rl, $utf8) } else { 'sem run-log' }) } 0 @('parou no TETO de contexto \(G23\), com o ponto de retomada gravado: passo 3 de 5', 'run\.ps1 start -Task T-041', '\| T-041 \| teto de contexto do dev \(G23\)')
# 14b. item 3: dev da Task vivo (sinal de vida recente) — start recusa outro, next manda esperar; registro velho não segura.
$n0 = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
Put $p '.team-project/.active-agents' ('[{"type":"team:developer","description":"Dev T-041","desde":"' + $n0 + '","session":"sOutra","parent":"","agent_id":"devviv1","work":"T-041","last":"verify.ps1 -Mode full","at":"' + $n0 + '","host_pid":' + $PID + ',"host_start":"' + (Get-Process -Id $PID).StartTime.ToString('yyyy-MM-dd HH:mm:ss') + '"}]')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'item 3: start com dev vivo da Task (processo hospedeiro vivo): exit 2, não dispara outro' $r 2 @('já tem um dev vivo \(agent_id devviv1', 'duas instâncias no mesmo alvo')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'item 3: next com dev vivo da Task em 🟨: esperar, exit 3 (v3.57.0: e a linha do watcher, sem ID de Task no disparo)' $r 3 @('PRÓXIMA AÇÃO: esperar — a T-041 já tem developer vivo', "conferência por tempo \(protocolo de espera\): dispare o watcher — Agent\(subagent_type 'team:watcher', model 'haiku', description 'Watcher da espera', prompt 'Rode a sonda do seu roteiro e devolva a linha\.'\), sem ID de Task")
Put $p '.team-project/.active-agents' ('[{"type":"team:developer","desde":"' + $n0 + '","session":"sOutra","parent":"","agent_id":"devmor1","work":"T-041","last":"x","at":"' + $n0 + '","host_pid":999999,"host_start":"2001-01-01 00:00:00"}]')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'item 3: processo hospedeiro encerrado: o next segue com o executor' $r 0 @('PRÓXIMA AÇÃO: construir T-041')
# v3.69.4 (garden S8, T-111, S8-I43): a decisão do stakeholder sobre a MESMA Task segue sem resposta → formulário, a rota fica.
Put $p '.team-project/.ask-route' ('{"rota":"ambiente","task":"T-041","motivo":"| R7-verify | falhou | verify full com falha: suite exit 124 |","at":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$ar694 = if (Test-Path -LiteralPath (Join-Path $p '.team-project/.ask-route')) { 'rota=fica' } else { 'rota=apagada' }
Check 'v3.69.4: next com a decisão do stakeholder sobre a mesma Task pendente → formulário e mark blocked; não constrói nem apaga a rota (antes: "superado: a fila andou")' @{ Code = $r.Code; Out = $r.Out + "`n$ar694" } 3 @('PRÓXIMA AÇÃO: formulário ao stakeholder antes de construir T-041', 'mark\.ps1 -Task T-041 -To blocked .* -Cause environment', 'rota=fica', '^(?![\s\S]*PRÓXIMA AÇÃO: construir)')
Put $p '.team-project/.ask-route' ('{"rota":"ambiente","task":"T-099","motivo":"outra","at":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.69.4: rota de OUTRA Task → a fila anda (construir T-041)' $r 0 @('PRÓXIMA AÇÃO: construir T-041')
# v3.59.1 (sprint 6 do garden, T-069b 19:27–19:47): executor "aguardando filho" de um dev que já parou há mais de 3 min — o
# next mandava esperar os 20 min do prazo de sinal de vida; agora segue. Com o filho parado há menos de 3 min, espera (o aviso
# do filho está acordando o executor).
$hs = (Get-Process -Id $PID).StartTime.ToString('yyyy-MM-dd HH:mm:ss'); $tA = (Get-Date).AddMinutes(-8).ToString('yyyy-MM-dd HH:mm:ss'); $tB = (Get-Date).AddMinutes(-6).ToString('yyyy-MM-dd HH:mm:ss')
$ua = Join-Path $p '.team-project/usage.jsonl'; $uaOld = if (Test-Path -LiteralPath $ua) { [System.IO.File]::ReadAllText($ua, $utf8) } else { $null }
$wrU = { param([string]$devTs, [string]$extra = '') [System.IO.File]::WriteAllText($ua, ('{"ts":"' + $tA.Replace(' ', 'T') + '","agent_id":"run591","role":"task-runner","description":"Executor T-041","children":["dev591"]}' + "`n" + '{"ts":"' + $devTs + '","agent_id":"dev591","role":"developer","description":"Dev T-041","children":[]' + $extra + '}' + "`n"), $utf8) }
& $wrU $tB.Replace(' ', 'T')
Put $p '.team-project/.active-agents' ('[{"type":"team:task-runner","description":"Executor T-041","desde":"' + $tA + '","session":"s1","parent":"","agent_id":"run591","work":"T-041","last":"aguardando filho","at":"' + (Get-Date).AddMinutes(-2).ToString('yyyy-MM-dd HH:mm:ss') + '","host_pid":' + $PID + ',"host_start":"' + $hs + '"},{"type":"team:developer","description":"Dev T-041","desde":"' + $tA + '","session":"s1","parent":"run591","agent_id":"dev591","work":"T-041","last":"Add-Content","at":"' + $tA + '","host_pid":' + $PID + ',"host_start":"' + $hs + '"}]')
Remove-Item -LiteralPath (Join-Path $p '.team-project/next-history.jsonl') -Force -ErrorAction SilentlyContinue   # v3.70.1: o caso confere o ramo, não a repetição (R-B)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.59.1 item 1: executor aguardando filho de dev que parou há 6 min (e o registro do dev, resto) → o next segue' $r 0 @('PRÓXIMA AÇÃO: construir T-041')
& $wrU (Get-Date).AddMinutes(-1).ToString('yyyy-MM-ddTHH:mm:ss')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.59.1 item 1: dev parou há 1 min → o executor está sendo acordado: esperar' $r 3 @('PRÓXIMA AÇÃO: esperar — a T-041 já tem task-runner vivo')
& $wrU $tB.Replace(' ', 'T') ',"waiting":true'
Remove-Item -LiteralPath (Join-Path $p '.team-project/next-history.jsonl') -Force -ErrorAction SilentlyContinue   # v3.70.1: o caso confere o ramo, não a repetição (R-B)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
# v3.62.2 (garden, Q-S6d): o Claude Code encerra o comando do agente com o turno — o ESPERANDO sem comando vivo da Task não
# espera nada (antes: esperar, e o run parava). Com um comando da Task vivo (o verify da trava), continua esperando.
Check 'v3.62.2: dev parou há 6 min com ESPERANDO e nenhum comando da Task roda → o next segue (antes esperava o aviso que não vem)' $r 0 @('PRÓXIMA AÇÃO: construir T-041')
$lk62 = Join-Path $p '.team-project/verify/1/T-041/verify.lock'
Put $p '.team-project/verify/1/T-041/verify.lock' ('{"pid":' + $PID + ',"started":"' + (Get-Process -Id $PID).StartTime.ToString('o') + '","mode":"full","at":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.62.2: ESPERANDO com o verify da Task vivo (não desacoplado) → esperar, como antes' $r 3 @('PRÓXIMA AÇÃO: esperar — a T-041 já tem task-runner vivo')
Remove-Item -LiteralPath $lk62 -Force -ErrorAction SilentlyContinue
if ($null -ne $uaOld) { [System.IO.File]::WriteAllText($ua, $uaOld, $utf8) } else { Remove-Item -LiteralPath $ua -Force }
Remove-Item -LiteralPath (Join-Path $p '.team-project/.active-agents') -Force -ErrorAction SilentlyContinue
# v3.57.2 (note.md item 14, ocorrência 8 do sprint 5 do garden): duas Tasks em 🟨, a primeira do quadro depende da segunda —
# o next constrói a dependência, não a que espera por ela (antes saía "construir Q-S5" com a Q-S5b em construção).
$p = Join-Path $tmp 'dep-cur'; New-Project $p
$sbp = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'; $sbl = [System.IO.File]::ReadAllLines($sbp, $utf8)
$iA = [array]::FindIndex($sbl, [Predicate[string]]{ param($x) $x -like '*T-041a |*' }); $i0 = [array]::FindIndex($sbl, [Predicate[string]]{ param($x) $x -like "| $($e.qa) T-041 |*" })
$rA = $sbl[$iA].Replace("| $($e.todo) T-041a |", "| $($e.build) T-041a |").Replace('[`plan/T-041a-x.md`](plan/)', '[`plan/T-041a-x.md`](plan/T-041a-x.md)'); $r0 = $sbl[$i0].Replace("| $($e.qa) T-041 |", "| $($e.build) T-041 |")
$sbl[$i0] = $rA; $sbl[$iA] = $r0; [System.IO.File]::WriteAllLines($sbp, $sbl, $utf8)
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano T-041a`n**Cenários:** nenhum — refatoração interna`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.57.2 item 14: com duas Tasks em 🟨, o next constrói a dependência (T-041), não a que depende dela (T-041a, primeira do quadro)' $r 0 @('PRÓXIMA AÇÃO: construir T-041 —', '^(?![\s\S]*construir T-041a)')
# 14c. item 8: a mesma sessão seguiu depois do limite — o agente do .active-agents que parou no limite é medido pelo next.
$p = Join-Path $tmp 'limite-mesma'; New-Project $p
$sd = Join-Path $tmp 'tr-lim/sessL/subagents'; New-Item -ItemType Directory -Force $sd | Out-Null
[System.IO.File]::WriteAllLines((Join-Path $sd 'agent-cutL0001.jsonl'), [string[]]@(
    '{"type":"user","timestamp":"2026-10-30T03:00:00Z","message":{"role":"user","content":"Construa a T-041 — exporta"}}',
    '{"type":"assistant","timestamp":"2026-10-30T03:00:10Z","message":{"id":"l1","model":"claude-sonnet-5-5","usage":{"input_tokens":10,"cache_creation_input_tokens":1000,"cache_read_input_tokens":50000,"output_tokens":100}}}',
    '{"type":"assistant","timestamp":"2026-10-30T03:10:00Z","message":{"id":"l2","model":"<synthetic>","content":[{"type":"text","text":"You''ve hit your weekly limit · resets Oct 31, 1pm"}],"usage":{"input_tokens":0,"output_tokens":0}}}'), (New-Object System.Text.UTF8Encoding($false)))
$stl = (Join-Path $tmp 'tr-lim/sessL.jsonl') -replace '\\', '/'; Set-Content -LiteralPath $stl '{}' -Encoding UTF8
Put $p '.team-project/usage.jsonl' ('{"role":"quality-assurance","work":"T-041","model":"claude-sonnet-5-5","start":"2026-10-30T02:00:00","duration_s":60,"processed":1000,"dest":".team-project/sprints/1/consumption.md","session_transcript":"' + $stl + '"}' + "`n")
Put $p '.team-project/.usage-limit' '{"desde":"2026-10-30 03:10:00","reset":"Oct 31, 1pm","quem":"sessão","item":"T-041","texto":"You have hit your weekly limit"}'
Put $p '.team-project/.active-agents' '[{"type":"team:developer","desde":"2026-10-30 03:00:00","session":"sessL","parent":"","agent_id":"cutL0001","work":"T-041","last":"verify.ps1","at":"2026-10-30 03:09:00"}]'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$uj = Join-Path $p '.team-project/usage.jsonl'
Check 'item 8: limite na mesma sessão — o agente parado no limite é medido pelo next e sai do registro' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($uj, $utf8) + "`nREG=" + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/.active-agents')) { 'presente' } else { 'vazio' }) } $r.Code @('LIMITE DE USO DA CONTA', 'consumo: developer T-041 medido pelo transcript', '"agent_id":"cutL0001".*"calls":2', 'REG=vazio')
# 14d. item 1: cenário sem nenhum assert não prova o critério — malformado (exit 2).
$p = Join-Path $tmp 'sem-assert'; New-Project $p
Put $p '.team-project/quality-assurance/scenarios/w.scn' "scenario SC-031 Abre a WebView`nlaunch`nshot inicial`n`nscenario SC-032 Conta`nlaunch`nassert-count destino.card. = 2`n"
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'item 1: cenário só com launch/shot (sem assert-*): exit 2, nomeado; o outro não' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'SC-032 sem nenhum') { "`nSC032=errado" } else { '' }) } 2 @('cenário SC-031 sem nenhum assert-\*')
# 14e. item 16: duas transições no mesmo minuto — vale a de baixo no Registro (🟨), não a ordem do Sort-Object.
$p = Join-Path $tmp 'empate'; New-Project $p
$bdx = Join-Path $p '.team-project/sprints/1/burndown.md'; $bd = Join-Path $p '.team-project/sprints/1/kanban.md'
[System.IO.File]::WriteAllText($bd, "# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText($bdx, $utf8).Replace('# Burndown — Sprint 1', ''), $utf8); Remove-Item -LiteralPath $bdx -Force
Edit-File $bd "| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |" ("| T-041 | $($e.plan) → $($e.build) | 2026-09-02 09:00 | dev |`n| T-041 | $($e.build) → $($e.todo) | 2026-09-02 10:01 | sessão |`n| T-041 | $($e.todo) → $($e.build) | 2026-09-02 10:01 | dev |")
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041","works":["T-041"],"model":"claude-sonnet-5-5","start":"2026-09-02T10:01:39","duration_s":600,"paused_s":0,"processed":1000000,"usd":10,"dest":".team-project/sprints/1/consumption.md"}' + "`n")
$r = Invoke-Check 'kanban.ps1' @('-Root', $p)
$kbt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/kanban.md'), $utf8)
Check 'item 16: empate de minuto no Registro — a rodada do dev vai à Construção' @{ Code = $r.Code; Out = $kbt } 0 @('\| T-041 \| — \| US\$ 10,00 · 10:00 \| — \| — \|')
# 14f. item 14: a versão do plugin na rodada vai à Nota do consumption.md.
$p = Join-Path $tmp 'versao'; New-Project $p
Put $p '.team-project/usage.jsonl' ('{"role":"developer","work":"T-041","model":"claude-sonnet-5-5","start":"2026-09-03T10:00:00","duration_s":60,"processed":1000,"dest":".team-project/sprints/1/consumption.md","agent_id":"dvv1","round":1,"plugin":"3.53.1"}' + "`n")
$r = Invoke-Check 'consumption.ps1' @('-Root', $p)
Check 'item 14: Nota com a versão do plugin da rodada' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/consumption.md'), $utf8) } 0 @('medido: dvv1#1.*; plugin 3\.53\.1')

# 14g. v3.53.6 — cota da assinatura: a status line grava a leitura (só quando muda) e o consumption.ps1 rateia a subida.
$statusScript = Join-Path (Split-Path $checks) 'statusline/quota-statusline.ps1'
function Invoke-StatusLine([string]$Json, [string]$LogPath) {
    $ErrorActionPreference = 'Continue'
    $old = $env:TEAM_QUOTA_LOG; $env:TEAM_QUOTA_LOG = $LogPath
    $oe = [Console]::OutputEncoding; [Console]::OutputEncoding = $utf8
    try { $out = $Json | & powershell -NoProfile -ExecutionPolicy Bypass -File $statusScript 2>&1 | Out-String; $code = $LASTEXITCODE }
    finally { [Console]::OutputEncoding = $oe; $env:TEAM_QUOTA_LOG = $old }
    return @{ Code = $code; Out = $out }
}
$ql = Join-Path $tmp 'cota-sl/quota-log.jsonl'
$rs5 = [DateTimeOffset]::Now.AddHours(1).ToUnixTimeSeconds(); $rsw = [DateTimeOffset]::Now.AddDays(3).ToUnixTimeSeconds()
$js = '{"session_id":"s-1","cwd":"C:\\proj","model":{"id":"claude-opus-5-5","display_name":"Opus 5.5"},"rate_limits":{"five_hour":{"used_percentage":37.2,"resets_at":' + $rs5 + '},"seven_day":{"used_percentage":12,"resets_at":' + $rsw + '}}}'
$r = Invoke-StatusLine $js $ql
$r2 = Invoke-StatusLine $js $ql
$qlt = if (Test-Path -LiteralPath $ql) { [System.IO.File]::ReadAllText($ql, $utf8) } else { 'sem registro' }
Check 'status line: modelo, 5h com o reinício e a semana numa linha; a leitura vai ao registro com os campos' @{ Code = $r.Code + $r2.Code; Out = $r.Out + "`n" + $qlt } 0 @('^Opus 5\.5 · 5h 37% \(reinicia (\d\d/\d\d )?\d\d:\d\d\) · semana 12%', ('"five":37\.2,"fiveReset":' + $rs5 + ',"week":12\.0,"weekReset":' + $rsw + ',"session":"s-1","model":"claude-opus-5-5","cwd":"C:\\\\proj"'))
Check 'status line: a mesma leitura duas vezes grava uma linha só (estado ao lado do registro)' @{ Code = 0; Out = "LINHAS=$(@($qlt -split "`n" | Where-Object { $_.Trim() }).Count)" } 0 @('LINHAS=1$')
$r = Invoke-StatusLine ($js -replace '37\.2', '38') $ql
$qlt = [System.IO.File]::ReadAllText($ql, $utf8)
Check 'status line: percentual mudou — linha nova' @{ Code = $r.Code; Out = "LINHAS=$(@($qlt -split "`n" | Where-Object { $_.Trim() }).Count)`n$qlt" } 0 @('LINHAS=2', '"five":38\.0')
$r = Invoke-StatusLine '{"model":{"id":"claude-haiku-5-5","display_name":"Haiku 5.5"},"session_id":"s-2"}' $ql
$qlt = [System.IO.File]::ReadAllText($ql, $utf8)
Check 'status line sem rate_limits (API ou antes da 1ª resposta): só o modelo, nada no registro' @{ Code = $r.Code; Out = $r.Out + "LINHAS=$(@($qlt -split "`n" | Where-Object { $_.Trim() }).Count)" } 0 @('^Haiku 5\.5\s*LINHAS=2$')
$r = Invoke-StatusLine 'não é json' $ql
Check 'status line com entrada ilegível: linha mínima, exit 0' $r 0 @('^cota: sem dado\s*$')

# Rateio: arc (Opus) e dev (Haiku) juntos 10:00–10:10 dividem +10,5% pelo peso (Opus 1 × Haiku 0,025); 10:10–10:30 sobe 1%
# sem rodada; às 11:10 a janela de 5 h reiniciou (passou do reset das 11:00) e o QA (Sonnet, sozinho) leva os 3% da janela
# nova — e é o intervalo de calibração; o dev das 11:20 não tem leitura depois: "cota sem registro".
$p = Join-Path $tmp 'cota'; New-Project $p
$qd = Join-Path $tmp 'cota-log/quota-log.jsonl'
$ep = { param($s) ([DateTimeOffset][datetime]::ParseExact($s, 'yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)).ToUnixTimeSeconds() }
$R1 = & $ep '2026-09-03T11:00:00'; $R2 = & $ep '2026-09-03T16:00:00'; $W1 = & $ep '2026-09-07T00:00:00'
Put (Split-Path $qd) 'quota-log.jsonl' ((@(
    ('{"at":"2026-09-03T09:55:00","five":10.0,"fiveReset":' + $R1 + ',"week":5.0,"weekReset":' + $W1 + ',"session":"x","model":"m","cwd":"c"}'),
    ('{"at":"2026-09-03T10:10:00","five":20.5,"fiveReset":' + $R1 + ',"week":6.0,"weekReset":' + $W1 + ',"session":"x","model":"m","cwd":"c"}'),
    ('{"at":"2026-09-03T10:30:00","five":21.5,"fiveReset":' + $R1 + ',"week":6.0,"weekReset":' + $W1 + ',"session":"x","model":"m","cwd":"c"}'),
    ('{"at":"2026-09-03T11:10:00","five":3.0,"fiveReset":' + $R2 + ',"week":7.0,"weekReset":' + $W1 + ',"session":"x","model":"m","cwd":"c"}')
) -join "`n") + "`n")
$dq = '.team-project/sprints/1/consumption.md'
$tok = '"input":0,"cache_write":0,"cache_read":0,"output":100000,"processed":100000'
Put $p '.team-project/usage.jsonl' ((@(
    ('{"agent_id":"a1","role":"architect","round":1,"work":"T-041","model":"claude-opus-5-5","start":"2026-09-03T10:00:00","duration_s":600,"paused_s":0,' + $tok + ',"dest":"' + $dq + '"}'),
    ('{"agent_id":"d1","role":"developer","round":1,"work":"T-041","model":"claude-haiku-5-5","start":"2026-09-03T10:00:00","duration_s":600,"paused_s":0,' + $tok + ',"dest":"' + $dq + '"}'),
    ('{"agent_id":"q1","role":"quality-assurance","round":1,"work":"T-041a","model":"claude-sonnet-5-5","start":"2026-09-03T11:00:00","duration_s":600,"paused_s":0,' + $tok + ',"dest":"' + $dq + '"}'),
    ('{"agent_id":"d2","role":"developer","round":1,"work":"T-041a","model":"claude-haiku-5-5","start":"2026-09-03T11:20:00","duration_s":60,"paused_s":0,' + $tok + ',"dest":"' + $dq + '"}')
) -join "`n") + "`n")
Put $p $dq ((Get-Content -Raw -Encoding UTF8 (Join-Path $p $dq)) + "`n## Totais do sprint (derivado)`n| a | b |`n|---|---|`n")
$r = Invoke-Check 'consumption.ps1' @('-Root', $p, '-QuotaLog', $qd)
$r2 = Invoke-Check 'consumption.ps1' @('-Root', $p, '-QuotaLog', $qd)
$ct = [System.IO.File]::ReadAllText((Join-Path $p $dq), $utf8)
Check 'cota: sobreposição rateada pelo peso do modelo, reinício da janela conta do zero, rodada sem leitura depois "sem registro"' @{ Code = $r.Code + $r2.Code; Out = $r2.Out + $ct } 0 @(
    'medido: a1#1.*; cota 5h \+10,2% · semana \+1,0% \|', 'medido: d1#1.*; cota 5h \+0,3% · semana \+<0,1% \|', 'medido: q1#1.*; cota 5h \+3,0% · semana \+1,0% \|', 'medido: d2#1.*; cota sem registro \|',
    '\| arc \| opus 5\.5 \| 100\.000 \| 1 \| 1 \| 10:00 \| 0 \| \+10,2% \| \+1,0% \|', '\| qa \| sonnet 5\.5 \| 100\.000 \| 1 \| 1 \| 10:00 \| 0 \| \+3,0% \| \+1,0% \|', '\*\*Total do sprint\*\* .* \| \*\*\+13,5%\*\* \| \*\*\+2,0%\*\* \|',
    '\| \*\*Total do sprint\*\* \(rodadas\) \| \*\*3\*\* \| \*\*\+13,5%\*\* \| \*\*\+2,0%\*\* \|', '\| sem rodada medida no intervalo .* \| — \| \+1,0% \| \+0,0% \|',
    '\| T-041 \| 2 \| \+10,5% \| \+1,0% \|', '\| T-041a \| 1 \| \+3,0% \| \+1,0% \|', '\| sonnet 5\.5 \| 1 \| 0,50 \| 6,000 \| 2,000 \|', 'Sem `-Session`', 'mantida\(s\); cota 5h \+13,5% · semana \+2,0%\.')
if (([regex]::Matches($ct, '## Cota da assinatura')).Count -ne 1) { $fail++; Write-Output '---- seção da cota duplicou na segunda execução' }
# Sem o registro: tokens seguem, a cota diz por quê.
$r = Invoke-Check 'consumption.ps1' @('-Root', $p, '-QuotaLog', (Join-Path $tmp 'cota-log/nao-existe.jsonl'))
$ct = [System.IO.File]::ReadAllText((Join-Path $p $dq), $utf8)
Check 'cota sem registro: aviso para ativar a status line, Totais com tokens e "—", Nota sem cota' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'cota 5h \+') { "`nCOTA=sobrou" } else { '' }) } 0 @('sem registro da cota — ative a status line do plugin \(how-to\)', '\| arc \| opus 5\.5 \| 100\.000 \| 1 \| 1 \| 10:00 \| 0 \| — \| — \|')
if ($ct -match 'cota 5h \+') { $fail++; Write-Output '---- cota antiga ficou na Nota sem registro' }

# 15. v3.53.2 — /team-status e /team-usage sem custo de token (team-view.ps1; o hook prompt-submit.ps1 o chama).
$p = Join-Path $tmp 'view'; New-Project $p
# v3.59.0: /team-status abre em palavras simples; a visão técnica de antes sai com -Detail (/team-status detalhe).
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Root', $p)
Check 'v3.59.0 team-view status em palavras simples: andamento, nome de negócio com o código no fim, o que precisa de você, quadro por etapa e o caminho do detalhe' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'T-041 ·|Verificação:|Run:') { "`nTECNICO=sobrou" } else { '' }) } 0 @('Sprint 1 — 0 de 2 partes prontas \(cerca de 0% do trabalho estimado\)', 'Agora: ninguém do time está trabalhando', 'Em andamento: Exportar o resultado da análise — parte 1 de 2 \(T-041\) — em teste', 'Precisa de você: o sprint está pausado — para continuar, digite /sm sprint run', 'A seguir: Exportar o resultado da análise — parte 2 de 2 \(T-041a\)', "$($e.qa) Em teste \(1\)\r?\n\s+· Exportar o resultado da análise — parte 1 de 2 \(T-041\)", 'Detalhe técnico \(comandos, tempos, registro\): /team-status detalhe', '^(?![\s\S]*TECNICO=sobrou)')
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
Check 'team-view status: placar, restante da Série, quadro por coluna, última transição; "1. nenhuma" não é pendência' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'Esperando você') { "`nPEND=errado" } else { '' }) } 0 @("Sprint 1 · 2 Tasks · $($e.ok) 0 · $($e.qa) 1 · $($e.build) 0 · $($e.plan) 0 · $($e.todo) 1", 'Restante: 2 de 2', 'Run: parado', 'Agora: nenhum agente', "$($e.qa) Verificação: T-041\r?\n$($e.todo) A fazer: T-041a", "Última transição: T-041 $($e.build) → $($e.qa) · 2026-09-03 15:00")
# v3.59.0: a resolvida e a repetida não contam (no garden, "131 decisões" com 98 resolvidas).
Edit-File (Join-Path $p '.team-project/README.md') '1. nenhuma' "1. **[TST · S1 · ③ pacote]** Aprovar o pacote? — material: x — 2026-09-01 10:00`n2. **[RESOLVIDO em 2026-09-02] [TST · S1 · nome]** Qual nome mostrar? — Horta Fácil`n3. **[TST · S1 · ③ pacote]** Aprovar o pacote? — material: x — 2026-09-01 10:00"
Put $p '.team-project/.active-run' '{ "trilha": "sprint", "id": "1", "desde": "2026-09-02 08:00" }'
Put $p '.team-project/.active-agents' ('[{"type":"team:developer","desde":"2026-09-02 09:00:00","work":"T-041a","last":"verify.ps1 -Mode focused","at":"' + (Get-Date).AddMinutes(-3).ToString('yyyy-MM-dd HH:mm:ss') + '"}]')
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
Check 'team-view status: run em andamento, agente vivo com "há 3 min" e a pendência de §7 sem negrito (v3.59.0: sem a resolvida nem a repetida)' $r 0 @('Run: sprint 1 em andamento desde 2026-09-02 08:00', 'Agora \(1\):', 'dev · T-041a · há 3 min · verify\.ps1 -Mode focused', 'Esperando você: 1 decisão', '\d\. \[TST · S1 · ③ pacote\] Aprovar')
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Root', $p)
Check 'v3.59.0 team-view status simples: quem trabalha agora em frase simples e a pendência que espera o stakeholder (a resolvida não conta)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'pausado') { "`nPAUSADO=errado" } else { '' }) } 0 @('Agora:\r?\n\s+- Desenvolvedor — Exportar o resultado da análise — parte 2 de 2 \(T-041a\): rodando os testes do que mudou \(desde 09:00\)', 'Precisa de você: 1 decisão na lista de pendências \(README §7\); a mais recente: "Aprovar o pacote\?', '^(?![\s\S]*PAUSADO=errado)')
$r = Invoke-Check 'team-view.ps1' @('-View', 'usage', '-Root', $p)
Check 'team-view usage sem rodadas: diz que nada foi medido' $r 0 @('Nenhuma rodada de agente medida')
Put $p '.team-project/usage.jsonl' ('{"role":"architect","work":"T-041","works":["T-041","T-041a"],"model":"claude-opus-5-5","start":"2026-09-01T11:00:00","duration_s":600,"processed":1000000,"usd":2.0,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"developer","work":"T-041","model":"claude-haiku-5-5","start":"2026-09-02T10:00:00","duration_s":300,"processed":50000,"usd":0.5,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"quality-assurance","work":"T-041a","model":"claude-sonnet-5-5","start":"2026-09-03T10:00:00","duration_s":30,"processed":8000,"dest":".team-project/sprints/1/consumption.md"}' + "`n" + '{"role":"developer","work":"T-099","model":"claude-haiku-5-5","start":"2026-08-01T10:00:00","duration_s":30,"processed":7,"usd":9,"dest":".team-project/consumption.md"}' + "`n")
# v3.53.6 (item 10): a cota da assinatura lida do registro da status line. v3.73.3 (K2, D6): o custo em US$ volta, com a % do custo por papel.
$qlOld = $env:TEAM_QUOTA_LOG; $env:TEAM_QUOTA_LOG = Join-Path $tmp 'view-quota/quota-log.jsonl'
$r = Invoke-Check 'team-view.ps1' @('-View', 'usage', '-Root', $p)
Check 'v3.73.3 team-view usage: só o sprint, custo em US$ rateado entre as Tasks citadas, papel com % do custo, rodada sem usd contada; sem registro da cota, como ativar' $r 0 @('Consumo · Sprint 1 · US\$ 2,50 · 15 min de agente · 3 rodadas', 'Cota: sem registro — ative a status line do plugin', 'Custo = preço de API do modelo, não o que a assinatura cobra', '1 rodada\(s\) sem custo', 'T-041  US\$ 1,50 · 10 min', 'T-041a  US\$ 1,00 · 5 min', 'arc \(opus 5\.5\)  US\$ 2,00 · 80% · ', 'dev \(haiku 5\.5\)  US\$ 0,50 · 20% · ', 'Última rodada: 03/09 10:00 · qa · T-041a · sem custo · 8 mil tokens\r?$')
Put $tmp 'view-quota/quota-log.jsonl' ('{"at":"2026-08-31T10:00:00","five":5.0,"fiveReset":1,"week":10.0,"weekReset":100,"session":"s","model":"m","cwd":"c"}' + "`n" + '{"at":"2026-09-01T12:00:00","five":20.0,"fiveReset":2,"week":15.0,"weekReset":100,"session":"s","model":"m","cwd":"c"}' + "`n" + '{"at":"2026-09-02T12:00:00","five":30.0,"fiveReset":3,"week":18.0,"weekReset":100,"session":"s","model":"m","cwd":"c"}' + "`n" + '{"at":"2026-09-03T11:00:00","five":40.0,"fiveReset":4,"week":2.0,"weekReset":200,"session":"s","model":"m","cwd":"c"}' + "`n")
$r = Invoke-Check 'team-view.ps1' @('-View', 'usage', '-Root', $p)
Check 'v3.53.6 team-view usage: cota agora e a subida da semanal desde a 1ª rodada (leitura anterior não conta; reinício da janela conta do zero)' $r 0 @('Cota agora \(03/09 11:00\): 5h 40% · semana 2% · a semanal subiu 10,0 ponto\(s\) desde a 1ª rodada do sprint')
$env:TEAM_QUOTA_LOG = $qlOld
$r = Invoke-Check 'team-view.ps1' @('-View', 'kanban', '-Root', $p)
Check 'team-view -View inválido: exit 2' $r 2 @('inválido')
# v3.59.0 (sprint 6 do garden): o registro da Task (.active-task) que sobrou de uma Task já ✅ não a põe "em execução" nem
# PARADA — a T-069a saía em execução, PARADA e Fechada na mesma tela.
Put $p '.team-project/.active-task' '{"trilha":"sprint","id":"T-041","plano":".team-project/sprints/1/plan/T-041-export.md"}'
(Get-Item -LiteralPath (Join-Path $p '.team-project/.active-task')).LastWriteTime = (Get-Date).AddMinutes(-40)
Remove-Item -LiteralPath (Join-Path $p '.team-project/.active-agents') -Force
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
$r2 = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Root', $p)
Check 'v3.59.0 team-view: Task do registro já ✅ não está em execução nem PARADA (detalhe e simples)' @{ Code = $r.Code; Out = $r.Out + "`n" + $r2.Out + $(if (($r.Out + $r2.Out) -match 'PARADA|Atenção: nada roda') { "`nALARME" } else { '' }) } 0 @("Em execução: nenhuma Task · a T-041 do registro já está $($e.ok) no quadro", '^(?![\s\S]*ALARME)')

# 16. v3.53.3 (avaliação do sprint 5 do garden).
# 16a. item 3: preparo de UMA História por vez — a preparada com Task a construir é construída antes de preparar a próxima.
$p = Join-Path $tmp 'wip'; New-Project $p
$sb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
$h20 = "## História H-020 — Outra coisa (média)`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|`n| $($e.todo) T-050 | Outra coisa | 1 | dev | DEP | [``plan/T-050-x.md``](plan/) | [``evidence/T-050.md``](evidence/) | nenhum aplicável — interno | teste |`n`n---`n`n"
Edit-File $sb "| $($e.qa) T-041 | Endpoint" "| $($e.ok) T-041 | Endpoint"
Edit-File $sb '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File $sb '## Entradas fora da Planning' ($h20.Replace('DEP', '—') + '## Entradas fora da Planning')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.3 item 3: História preparada com Task a construir → constrói antes de preparar a próxima' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'História H-020') { "`nPREPAROU-H020" } else { '' }) } 0 @('construir T-041a', '^(?![\s\S]*PREPAROU-H020)')
# A História que depende de Task aberta de outra História espera por ela: a da dependência se prepara primeiro.
$p = Join-Path $tmp 'wip-dep'; New-Project $p
$sb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb "| $($e.qa) T-041 | Endpoint" "| $($e.ok) T-041 | Endpoint"
Edit-File $sb '## História H-014' ($h20.Replace('DEP', 'T-041a') + '## História H-014')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.3 item 3: H-020 vem antes no quadro mas depende da T-041a (H-014) — o preparo começa pela H-014' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'planos da História H-020') { "`nPREPAROU-H020" } else { '' }) } 0 @('planos da História H-014', '^(?![\s\S]*PREPAROU-H020)')

# 16b. item 4: dev que encerrou o turno esperando verify/accept em segundo plano — done espera, start e next não redisparam.
$p = Join-Path $tmp 'ocupado'; New-Project $p
$vl = '.team-project/verify/1/T-041/verify.lock'
Put $p $vl ('{"pid":' + $PID + ',"started":"' + (Get-Process -Id $PID).StartTime.ToString('o') + '","mode":"full","at":"2026-11-02 07:15:00"}')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p)
Check 'v3.53.3 item 4: done com o verify da Task vivo → ESPERANDO, exit 3, nada fechado' $r 3 @('ESPERANDO — a T-041 ainda tem verify full \(pid \d+', 'encerre o turno')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.53.3 item 4: start com o verify da Task vivo → não dispara outro dev, exit 2' $r 2 @('ainda tem verify full', 'Não dispare outro dev')
Remove-Item -LiteralPath (Join-Path $p $vl) -Force
# v3.62.2 (garden, Q-S6d): o verify em processo próprio (job/job.json com o executor vivo) não depende do dev e não acorda
# ninguém — o done não espera o aviso que não vem; o start dispara o dev novo, que reencontra a rodada pelo mesmo comando.
$pd = Join-Path $tmp 'ocupado-desacoplado'; New-Project $pd
Put $pd $vl ('{"pid":' + $PID + ',"started":"' + (Get-Process -Id $PID).StartTime.ToString('o') + '","mode":"full","at":"2026-11-17 13:43:00"}')
$cr62 = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").CreationDate.ToString('o')
Put $pd '.team-project/verify/1/T-041/job/job.json' ('{"sig":"x","label":"full","tree":"","pid":' + $PID + ',"created":"' + $cr62 + '","at":"2026-11-17 13:43:00"}')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $pd)
Check 'v3.62.2: done com o verify em processo próprio → não fecha nem espera o aviso; manda o dev novo, que reencontra a rodada' $r 3 @('verify full em processo próprio', 'o dev voltou sem o resultado — não feche', 'run\.ps1 start -Task T-041', 'reencontra esta rodada', 'nenhum vem')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $pd)
Check 'v3.62.2: start com o verify em processo próprio e sem dev vivo → dispara o dev, com o aviso da rodada (antes: exit 2, esperar a volta)' @{ Code = $r.Code; Out = $r.Out } 0 @('verify: verify full em processo próprio', 'o dev novo roda o MESMO comando do verify e a reencontra', 'Exit 3 do verify = a rodada segue em processo próprio', 'Nunca encerre o turno para esperar um comando', '^(?![\s\S]*ESPERANDO <comando>)')
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
Put $p '.team-project/.target-lock' ('{"target":"android","owner":"accept T-041","pid":' + $PID + ',"desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.3 item 4: next com o accept da Task em 🟪 vivo → esperar, exit 3' $r 3 @('esperar — a T-041 ainda tem accept no alvo android \(pid')
Put $p '.team-project/.target-lock' ('{"target":"android","owner":"accept T-099","pid":' + $PID + ',"desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '"}')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'teto', '-Root', $p)
Check 'v3.53.3 item 4: accept de OUTRA Task no alvo não segura o done desta' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'ESPERANDO') { "`nESPEROU" } else { '' }) } 0 @('TETO', '^(?![\s\S]*ESPEROU)')

# 16c. item 2: GAP da prova no alvo → operator pelas capturas antes do Arquiteto; o done segue o veredito dele.
$p = Join-Path $tmp 'gap-alvo'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$dvg = '.team-project/sprints/1/delivery/T-041.md'; $dgr = '.team-project/operator/1/T-041-alvo/diagnostico.md'
Put $p $dvg "## Entrega`n`n🔺 GAP (aceite/alvo): tap tab-button-estufa: tag não encontrada`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.53.3 item 2: GAP de alvo → operator com as capturas e o caminho do veredito; nada ao Arquiteto' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'team:architect') { "`nXARQ-DISPARADO" } else { '' }) } 0 @('team:operator', 'capturas \*-falha\.png', [regex]::Escape($dgr), 'Veredito: AMBIENTE', 'target\.ps1 -Target android', '^(?![\s\S]*XARQ-DISPARADO)')
Put $p $dgr "Veredito: APP`nA tela da Estufa estava aberta; o botão não existe.`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
$cg = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
Check 'v3.53.3 item 2: veredito APP → dev em instância nova, cartão com o diagnóstico' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $cg) { [System.IO.File]::ReadAllText($cg, $utf8) } else { 'sem cartão' }) } 0 @('diagnosticou APP', 'run\.ps1 start -Task T-041', 'Diagnóstico do alvo \(operator\):\*\* `operator/1/T-041-alvo/diagnostico\.md` · Veredito: APP')
Put $p $dgr "Veredito: PLANO`nO cenário pede um id que nenhuma Task cria.`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
Check 'v3.53.3 item 2: veredito PLANO → Arquiteto com o diagnóstico' $r 0 @('team:architect', 'diagnóstico do operator .*\(veredito PLANO\)')
Put $p $dvg "## Entrega`n`n🔺 GAP (aceite/alvo): tap tab-button-estufa: tag não encontrada`n"
Put $p $dgr "Veredito: AMBIENTE`nA captura mostra a tela inicial do Android.`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.53.3 item 2: veredito AMBIENTE → rota de queda de ambiente (reparo e dev novo), sem Arquiteto' $r 0 @('diagnosticou AMBIENTE', 'FALHA DE AMBIENTE', 'target\.ps1 -Target android -Repair')
Start-Sleep -Milliseconds 1100
Put $p $dvg "## Entrega 2`n`n🔺 GAP (aceite/alvo): assert-text alertas.titulo`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $p)
Check 'v3.53.3 item 2: GAP de alvo novo depois do diagnóstico → operator de novo' $r 0 @('team:operator')
Put $p $dvg "## Entrega 3`n`n🔺 GAP: o serviço precisa de uma transação que o plano não prevê`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Nature', 'desenho', '-Root', $p)
Check 'v3.53.3 item 2: GAP de desenho (não de alvo) segue direto ao Arquiteto' $r 0 @('team:architect')

# 16d. item 1: launch do android abre do zero e, sem o app na frente, para como AMBIENTE (adb e relógio falsos).
$hs = Join-Path $tmp 'android-harness.ps1'
[System.IO.File]::WriteAllText($hs, @'
param([string]$Adapter, [string]$Case)
$ErrorActionPreference = 'Stop'
. $Adapter
$script:log = New-Object Collections.Generic.List[string]; $script:clock = [datetime]'2026-01-01'
function Start-Sleep { }
function Get-Date { $script:clock = $script:clock.AddSeconds(1); $script:clock }
$script:focus = ''
switch ($Case) { 'outro' { $script:focus = '  mCurrentFocus=Window{2b u0 com.android.launcher3/com.android.launcher3.Launcher}' } 'erro' { $script:focus = '  mCurrentFocus=Window{3c u0 Application Error: br.x}' } 'tap' { $script:focus = '  mCurrentFocus=Window{1a u0 br.x/br.x.MainActivity}' } }
function Sh { $c = $args -join ' '; $script:log.Add($c); if ($c -like 'monkey*' -and $Case -eq 'ok') { $script:focus = '  mCurrentFocus=Window{1a u0 br.x/br.x.MainActivity}' }; if ($c -eq 'dumpsys window') { return @('  x', $script:focus) }; return @() }
function Adb { if (($args -join ' ') -like 'exec-out cat*') { return '<?xml version="1.0"?><hierarchy><node resource-id="br.x:id/alertas.titulo" text="Alertas" bounds="[0,0][100,100]" checked="false" /></hierarchy>' }; return @() }
$script:Pkg = 'br.x'
$step = if ($Case -eq 'tap') { 'tap' } else { 'launch' }; $arg = if ($Case -eq 'tap') { 'tab-button-estufa' } else { '' }
try { Invoke-AndroidStep $step $arg 'x'; 'RESULT=ok' } catch { "RESULT=$($_.Exception.Message)" }
'LOG=' + ($script:log -join ' | ')
'@, $utf8)
$ad = Join-Path $checks 'targets/android.ps1'
$hr = { param($case) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs -Adapter $ad -Case $case 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $hr 'ok'
Check 'v3.53.3 item 1: launch fecha o app (force-stop) antes de abrir e volta quando ele fica na frente' $r 0 @('RESULT=ok', 'LOG=am force-stop br\.x \| monkey -p br\.x')
$r = & $hr 'outro'
Check 'v3.53.3 item 1: app que não fica na frente → AMBIENTE com o foco, sem apertar HOME' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'keyevent 3') { "`nHOME" } else { '' }) } 0 @('RESULT=AMBIENTE: o app br\.x não ficou na frente em 3 aberturas', 'launcher3', '^(?![\s\S]*\nHOME)')
$r = & $hr 'erro'
Check 'v3.53.3 item 1: janela de erro do próprio app ao abrir → falha do app, não ambiente' $r 0 @('RESULT=o app br\.x fechou ou travou ao abrir')
$r = & $hr 'tap'
Check 'v3.53.3 item 1: tag não encontrada diz a tela, os ids e os textos visíveis' $r 0 @('RESULT=tag não encontrada: tab-button-estufa \[tela: br\.x/br\.x\.MainActivity · ids: alertas\.titulo · textos: Alertas\]')

# 16e. v3.53.5 — espera com sinal de vida (sprint 5 do garden: o reparo do alvo ficou 81 min parado em "adb emu kill", com
# dono "target.ps1 android" na trava, que o next não via). O reparo segura a Task; parado = POSSÍVEL TRAVAMENTO; o next grava
# a decisão de esperar (.next-verdict, lida pela G20); o /team-status mostra a Task em execução, o comando e a PARADA.
$p = Join-Path $tmp 'espera-pulso'; New-Project $p
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
$slp = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 600' -PassThru -WindowStyle Hidden
try {
    $tlk = { param($min) Put $p '.team-project/.target-lock' ('{"target":"android","owner":"target.ps1 android","pid":' + $slp.Id + ',"desde":"' + (Get-Date).AddMinutes(-$min).ToString('yyyy-MM-dd HH:mm:ss') + '"}') }
    & $tlk 25
    $r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
    $nvp = Join-Path $p '.team-project/.next-verdict'
    # v3.58.3: a primeira vez da Task não vai ao stakeholder — regra 5 do protocolo de espera (uma tentativa automática).
    $rlp = Join-Path $p '.team-project/sprints/1/run-log.md'
    Check 'v3.58.3: POSSÍVEL TRAVAMENTO na primeira vez da Task → encerrar e retomar sem formulário (comando de encerrar, run-log, sem .next-verdict)' @{ Code = $r.Code; Out = $r.Out + "`nverdict=" + $(if (Test-Path -LiteralPath $nvp) { [System.IO.File]::ReadAllText($nvp, $utf8) } else { 'ausente' }) + "`n" + $(if (Test-Path -LiteralPath $rlp) { [System.IO.File]::ReadAllText($rlp, $utf8) } else { 'sem run-log' }) } 0 @('PRÓXIMA AÇÃO: encerrar e retomar — POSSÍVEL TRAVAMENTO na T-041: reparo/conferência do alvo android \(target\.ps1 android\) \(pid \d+', 'há 25 min · CPU \d+ s', 'sem formulário', 'target\.ps1 -Target android -Kill', 'verdict=ausente', '\| T-041 \| POSSÍVEL TRAVAMENTO → encerrado e retomado sem formulário')
    $r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
    $arp = Join-Path $p '.team-project/.ask-route'
    Check 'v3.58.3: POSSÍVEL TRAVAMENTO de novo na mesma Task → formulário: rota gravada para a G24 e .next-verdict esperar' @{ Code = $r.Code; Out = $r.Out + "`nroute=" + $(if (Test-Path -LiteralPath $arp) { [System.IO.File]::ReadAllText($arp, $utf8) } else { 'ausente' }) + "`nverdict=" + $(if (Test-Path -LiteralPath $nvp) { [System.IO.File]::ReadAllText($nvp, $utf8) } else { 'ausente' }) } 3 @('POSSÍVEL TRAVAMENTO na T-041 de novo', 'leve ao stakeholder num formulário', 'target\.ps1 -Target android -Kill', 'route=\{"rota":"travamento","task":"T-041"', 'verdict=\{"acao":"esperar","task":"T-041"')
    $r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
    Check 'v3.53.5: start com o reparo do alvo vivo não dispara outro dev' $r 2 @('reparo/conferência\s+do\s+alvo\s+android', 'Não\s+dispare\s+outro\s+dev')
    & $tlk 1
    $r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
    Check 'v3.53.5: reparo recente (1 min) → esperar, sem POSSÍVEL TRAVAMENTO' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'POSSÍVEL TRAVAMENTO') { "`nTRAVOU" } else { '' }) } 3 @('esperar — a T-041', 'há 1 min', '^(?![\s\S]*TRAVOU)')
    & $tlk 25
    Put $p '.team-project/.active-task' '{"trilha":"sprint","id":"T-041","plano":".team-project/sprints/1/plan/T-041-export.md"}'
    $r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
    Check 'v3.53.5: /team-status — Task em execução, há quanto tempo, último sinal de vida e o comando parado' $r 0 @('Em execução: T-041 · .* · há \d+ s \(start às', 'último sinal de vida há', 'comando: reparo/conferência do alvo android .*POSSÍVEL TRAVAMENTO')
} finally { Stop-Process -Id $slp.Id -Force -ErrorAction SilentlyContinue }
Remove-Item -LiteralPath (Join-Path $p '.team-project/.target-lock') -Force
(Get-Item -LiteralPath (Join-Path $p '.team-project/.active-task')).LastWriteTime = (Get-Date).AddMinutes(-40)
Put $p '.team-project/.active-run' '{ "trilha": "sprint", "id": "1", "desde": "2026-11-02 14:31" }'
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
Check 'v3.53.5: /team-status — run em andamento sem agente nem comando há 40 min → PARADA' $r 0 @('Em execução: T-041 .* há 40 min', 'PARADA: o run está em andamento, mas nenhum agente nem comando vivo para a T-041 há 40 min')
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Root', $p)
Check 'v3.59.0: /team-status simples — o mesmo caso em frase simples, com o comando que retoma' $r 0 @('Atenção: nada roda para Exportar o resultado da análise — parte 1 de 2 \(T-041\) há 40 min, com o sprint em andamento — para retomar, digite /sm sprint run\.')
Remove-Item -LiteralPath (Join-Path $p '.team-project/.active-run') -Force
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $p)
Check 'v3.53.5: /team-status — run pausado não soa como PARADA' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'PARADA') { "`nALARME" } else { '' }) } 0 @('run pausado: nada roda para a T-041', '^(?![\s\S]*ALARME)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$nvP = Join-Path $p '.team-project/.next-verdict'
Check 'v3.53.5: next sem espera não deixa decisão de esperar (v3.65.7: deixa a ação pendente "agir" do construir, com o executor); v3.58.3: o "construir" apaga a rota ao stakeholder (.ask-route)' @{ Code = $r.Code; Out = $r.Out + "`nverdict=" + $(if (Test-Path -LiteralPath $nvP) { [System.IO.File]::ReadAllText($nvP) } else { 'nenhum' }) + "`nroute=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/.ask-route')) } 0 @('verdict=\{"acao":"agir","task":"","motivo":"disparar team:task-runner — construir T-041', '^(?![\s\S]*"acao":"esperar")', 'PRÓXIMA AÇÃO: construir T-041', 'route=False')
Check 'v3.59.0: next "construir" — a fala ao stakeholder com o nome da parte e o código no fim' $r 0 @('PARA O STAKEHOLDER: Construindo Exportar o resultado da análise — parte 1 de 2 \(T-041\)\.')

# 16f. v3.53.5 — adaptador android: prazo no adb (o processo é encerrado) e a recusa de abrir um segundo emulador.
$fakeSdk = Join-Path $tmp 'fake-sdk'; New-Item -ItemType Directory -Force (Join-Path $fakeSdk 'platform-tools') | Out-Null
$hs2 = Join-Path $tmp 'android-timeout.ps1'
[System.IO.File]::WriteAllText($hs2, @'
param([string]$Adapter, [string]$Sdk)
$ErrorActionPreference = 'Stop'
$env:ANDROID_HOME = $Sdk
. $Adapter
$null = Initialize-Android ([pscustomobject]@{ package = 'br.x' })
$script:Adb = (Get-Command powershell).Source
$sw = [Diagnostics.Stopwatch]::StartNew()
$o = AdbT 2 @('-NoProfile', '-Command', 'Start-Sleep 30')
"TIMEOUT=[$($script:AdbTimeout)] em $([int]$sw.Elapsed.TotalSeconds) s"
$o = AdbT 20 @('-NoProfile', '-Command', 'Write-Output "a b"; Write-Output $args.Count')
"OK=[$($script:AdbTimeout)] SAIDA=$($o -join '|')"
'@, $utf8)
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs2 -Adapter (Join-Path $checks 'targets/android.ps1') -Sdk $fakeSdk 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.53.5: adb sem resposta é encerrado no prazo (2 s, não 30) e o comando vai em $script:AdbTimeout' $r 0 @('TIMEOUT=\[adb -NoProfile -Command Start-Sleep 30 sem resposta em 2 s\] em [2-5] s', 'OK=\[\] SAIDA=a b')

# 17. v3.53.4 — plano externo (guards.json → "run": { "planner": "external" }): pacote por História, retorno conferido
# pelo plan.ps1, correção, GAP em pacote e o piloto por lista de Tasks.
$zipList = { param($z) $za = [System.IO.Compression.ZipFile]::OpenRead($z); try { ($za.Entries | ForEach-Object { $_.FullName }) -join "`n" } finally { $za.Dispose() } }
$zipMake = { param($z, $entries) $fs = [System.IO.File]::Open($z, [System.IO.FileMode]::Create); try { $za = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create); try { foreach ($k in $entries.Keys) { $w = New-Object System.IO.StreamWriter($za.CreateEntry($k).Open(), $utf8); try { $w.Write($entries[$k]) } finally { $w.Dispose() } } } finally { $za.Dispose() } } finally { $fs.Dispose() } }
# v3.57.7 (sprint 6 do garden): a lista "O que a conferência recusa" do roteiro externo ficou atrás do plan.ps1 três entregas
# seguidas (v3.57.5, v3.57.6, e as regras 21/23/26/33 na T-067). Toda regra que o plan.ps1 pode reprovar tem a instrução no
# roteiro, marcada com o nome da linha da tabela entre colchetes: regra nova sem instrução quebra aqui, não no sprint.
$planSrc = [System.IO.File]::ReadAllText((Join-Path $checks 'plan.ps1'), $utf8)
$xtpl = [System.IO.File]::ReadAllText((Join-Path $checks '..\..\roles\architect\templates\external-plan.md'), $utf8)
$xrules = @([regex]::Matches($planSrc, "Add-Result '([^']+)' 'falhou'") | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
$xmiss = @($xrules | Where-Object { $xtpl -notmatch ('`\[' + [regex]::Escape($_) + '\]`') })
Check 'v3.57.7: toda regra que o plan.ps1 reprova tem instrução no roteiro do pacote externo ([<regra>])' @{ Code = 0; Out = "regras=$($xrules.Count) faltam=[$($xmiss -join ', ')]" } 0 @('regras=(1[5-9]|[2-9]\d)', 'faltam=\[\]')
$xp = Join-Path $tmp 'externo'; New-Project $xp
Put $xp '.team-project/architect/breakdown/S1.md' $bdText
Put $xp 'src/a.ts' "export const a = 1`nexport const b = 2`nexport const c = 3`n"; Put $xp 'docs/sdd/03-architecture.md' "# Arquitetura`n"
Put $xp '.team-project/guards.json' '{ "run": { "planner": "external", "tasks": [] } }'
$xsb = Join-Path $xp '.team-project/sprints/1/sprint-backlog.md'; $xpk = Join-Path $xp '.team-project/sprints/1/pack'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
Check 'v3.53.4: planner external → pacote da História gerado (sem Arquiteto) e a Task em construção segue' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'team:architect') { "`nXARQ-DISPARADO" } else { '' }) } 0 @('external plan: pacote H-014 gerado \(T-041a; \d+ KB\)', 'construir T-041 ', '^(?![\s\S]*XARQ-DISPARADO)')
$zl = & $zipList (Join-Path $xpk 'out/H-014.zip')
$ins = [System.IO.File]::ReadAllText((Join-Path $xpk 'out/H-014/INSTRUCTIONS.md'), $utf8)
Check 'v3.53.4: o zip leva o roteiro, a ficha (com o resumo da dependência), o modelo, o ambiente medido e os arquivos da ficha, com "/"' @{ Code = 0; Out = $zl + "`n" + $ins + "`n" + [System.IO.File]::ReadAllText((Join-Path $xpk 'out/H-014/tasks/T-041a-ficha.md'), $utf8) } 0 @('(?m)^INSTRUCTIONS\.md$', '(?m)^tasks/T-041a-ficha\.md$', '(?m)^context/implementation-plan\.md$', '(?m)^context/environment\.md$', '(?m)^files/src/a\.ts$', '(?m)^files/docs/sdd/03-architecture\.md$', '(?m)^files/plugin/standards/implementation-principles\.md$', '`T-041a-plan\.md` — Variante', '`H-014-return\.zip`', '\| 1 \| T-041a \| Variante \| T-041 \|', 'Nunca invente uma saída', '## Plano da dependência — resumo de `sprints/1/plan/T-041-export\.md`')
# v3.60.0: a ficha do pacote traz os trechos nas linhas de hoje, e o roteiro manda citar essas linhas, não as da ficha.
Check 'v3.60.0: pacote externo — a ficha traz os trechos (linhas de hoje) e o roteiro manda usá-los antes de files/' @{ Code = 0; Out = [System.IO.File]::ReadAllText((Join-Path $xpk 'out/H-014/tasks/T-041a-ficha.md'), $utf8) + "`n" + $ins } 0 @('## Trechos que a ficha aponta', '### `src/a\.ts` — linhas 1–3 de 3 · padrão a espelhar', '(?m)^3  export const c = 3$', 'com o número da linha \*\*de hoje\*\*', 'O que faltar, leia em `files/`')
$xb = Join-Path $tmp 'externo-faixa'; New-Project $xb
Put $xb '.team-project/architect/breakdown/S1.md' ($bdText.Replace('`src/a.ts:3` — padrão a espelhar', '`src/a.ts:90-95` — padrão a espelhar'))
Put $xb 'src/a.ts' "export const a = 1`nexport const b = 2`nexport const c = 3`n"; Put $xb 'docs/sdd/03-architecture.md' "# Arquitetura`n"
Put $xb '.team-project/guards.json' '{ "run": { "planner": "external", "tasks": [] } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xb)
Check 'v3.60.0: pacote externo — faixa fora do arquivo volta à correção da ficha antes do pacote' @{ Code = $r.Code; Out = $r.Out + "`npack=" + (Test-Path -LiteralPath (Join-Path $xb '.team-project/sprints/1/pack/out')) } 0 @('corrigir a ficha da T-041a antes do plano — faixa fora do arquivo: src/a\.ts:90-95 \(3 linhas\)', 'pack=False')
Edit-File $xsb "| $($e.qa) T-041 | Endpoint" "| $($e.ok) T-041 | Endpoint"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
Check 'v3.53.4: sem Task em construção, o run espera o stakeholder (exit 3) e diz onde pegar e onde devolver; a marca libera a G20' @{ Code = $r.Code; Out = $r.Out + "`nmarca=" + (Test-Path -LiteralPath (Join-Path $xp '.team-project/.external-plan')) } 3 @('aguardando o retorno de T-041a \(pacote H-014\)', 'PRÓXIMA AÇÃO: external plan — com o stakeholder', 'pack/out/H-014\.zip \(chat na web\)', 'pack/out/H-014/ \(app do Codex\)', 'devolva o H-014-return\.zip .* em \.team-project/sprints/1/pack/in/', 'marca=True')
$xbase = "**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`nUsa a tabela export_job.`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 6. Testes`nsem prova: x`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n`n### Comandos da Task`n- nenhum além da lista base`n"
$xbad ="# Plano de Implementação — T-041a Variante`n" + $xbase
$xgood = "# Plano de Implementação — T-041a Variante`n**Li além da ficha:** nenhum`n" + $xbase
New-Item -ItemType Directory -Force (Join-Path $xpk 'in') | Out-Null
& $zipMake (Join-Path $xpk 'in/H-014-return.zip') @{ 'T-041a-plan.md' = $xbad; 'src/hack.ts' = 'x' }
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
Check 'v3.53.4: plano reprovado pelo plan.ps1 não entra; arquivo que não é plano é ignorado; sai o pacote de correção com a tabela' @{ Code = $r.Code; Out = $r.Out + "`nplano=" + (Test-Path -LiteralPath (Join-Path $xp '.team-project/sprints/1/plan/T-041a-x.md')) + " hack=" + (Test-Path -LiteralPath (Join-Path $xp 'src/hack.ts')) + "`n" + (& $zipList (Join-Path $xpk 'out/H-014-fix1.zip')) } 3 @('T-041a reprovado pelo plan\.ps1 \(ficha\)', 'ignorado em H-014-return\.zip .*src/hack\.ts', 'pacote H-014-fix1 gerado \(T-041a', 'plano=False hack=False', '(?m)^review/T-041a-check\.txt$', '(?m)^review/T-041a-plan\.md$')
Check 'v3.53.4: o roteiro da correção pede só as linhas falhou' @{ Code = 0; Out = [System.IO.File]::ReadAllText((Join-Path $xpk 'out/H-014-fix1/INSTRUCTIONS.md'), $utf8) } 0 @('## Correção \(rodada 2\)', 'corrija só as linhas `falhou`', '`H-014-fix1-return\.zip`')
Put $xp '.team-project/sprints/1/pack/in/T-041a-plan (1).md' $xgood
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
$xrow = @([System.IO.File]::ReadAllLines($xsb, $utf8) | Where-Object { $_ -match 'T-041a \| Variante' })[0]
Check 'v3.53.4: plano aprovado entra no nome da Planning, o quadro ganha o link e a Task vai à construção; o retorno vai a done/' @{ Code = $r.Code; Out = $r.Out + "`n" + $xrow + "`nin=" + @(Get-ChildItem -LiteralPath (Join-Path $xpk 'in') -File).Count + " done=" + @(Get-ChildItem -LiteralPath (Join-Path $xpk 'done') -File).Count } 0 @('external plan: T-041a aceito \(plan\.ps1 ok\) → sprints/1/plan/T-041a-x\.md', 'construir T-041a', '\[`plan/T-041a-x\.md`\]\(plan/T-041a-x\.md\)', 'in=0 done=2')
Check 'v3.53.4: o run-log registra o pacote, a reprovação e o aceite' @{ Code = 0; Out = [System.IO.File]::ReadAllText((Join-Path $xp '.team-project/sprints/1/run-log.md'), $utf8) } 0 @('external plan: pacote H-014 gerado', 'external plan reprovado pelo plan\.ps1 \(ficha\)', 'external plan aceito \(plan\.ps1 ok\)')
# GAP da Task do plano externo: a decisão vai num pacote, a Task espera.
Edit-File $xsb "| $($e.plan) T-041a |" "| $($e.build) T-041a |"
Put $xp '.team-project/sprints/1/delivery/T-041a.md' "## Entrega`n`n🔺 GAP: o export_job precisa de índice que o plano não prevê`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041a', '-Result', 'gap', '-Nature', 'desenho', '-Root', $xp)
Check 'v3.53.4: 🔺 GAP da Task do plano externo → pacote de decisão, sem Arquiteto nem start' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'team:architect') { "`nXARQ-DISPARADO" } else { '' }) + "`n" + (& $zipList (Join-Path $xpk 'out/T-041a-gap.zip')) } 0 @('decisão vai ao plano externo', 'pack/out/T-041a-gap\.zip', 'não dispare Arquiteto nem start', '(?m)^review/T-041a-plan\.md$', '(?m)^review/T-041a-delivery\.md$', '^(?![\s\S]*XARQ-DISPARADO)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
Check 'v3.53.4: com o GAP fora, a Task não é reconstruída — o run espera a decisão (exit 3)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'construir T-041a') { "`nRECONSTRUIU" } else { '' }) } 3 @('decisão do 🔺 GAP da T-041a: pegue .*T-041a-gap\.zip', '^(?![\s\S]*RECONSTRUIU)')
Put $xp '.team-project/sprints/1/pack/in/T-041a-plan.md' ($xgood.Replace('**Li além da ficha:** nenhum', "**Li além da ficha:** nenhum`n**Decisão do GAP (02/11/2026):** índice em export_job"))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp)
Check 'v3.53.4: a decisão do GAP volta aprovada → substitui o plano e a Task volta à construção' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText((Join-Path $xp '.team-project/sprints/1/plan/T-041a-x.md'), $utf8) } 0 @('decisão do 🔺 GAP aceita \(plan\.ps1 ok\)', 'construir T-041a', 'Decisão do GAP \(02/11/2026\)')
# Piloto: com a lista, só as Tasks dela vão para fora — as outras seguem com o Opus.
$xp2 = Join-Path $tmp 'externo-piloto'; New-Project $xp2
Put $xp2 '.team-project/architect/breakdown/S1.md' $bdText
Put $xp2 'src/a.ts' "export const a = 1`nexport const b = 2`nexport const c = 3`n"; Put $xp2 'docs/sdd/03-architecture.md' "# Arquitetura`n"
Put $xp2 '.team-project/guards.json' '{ "run": { "planner": "external", "tasks": ["T-099"] } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp2)
Check 'v3.53.4: Task fora da lista do piloto → Arquiteto Opus pela ficha, sem pacote' @{ Code = $r.Code; Out = $r.Out + "`npack=" + (Test-Path -LiteralPath (Join-Path $xp2 '.team-project/sprints/1/pack')) } 0 @('plano da T-041a \(História H-014\) pela ficha', 'pack=False')
Put $xp2 '.team-project/guards.json' '{ "run": { "planner": "claude", "tasks": [] } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xp2)
Check 'v3.53.4: planner "claude" (o padrão) → nada muda' $r 0 @('plano da T-041a \(História H-014\) pela ficha')
# Trilha fix: o mini-plano do bloco (fix plan, passo 4) e a decisão do 🔺 GAP (fix run) pelo fix-pack.ps1.
$fx = Join-Path $tmp 'externo-fix'; New-Project $fx; New-FixBlock $fx
Remove-Item -LiteralPath (Join-Path $fx '.team-project/fixes/B-001/plan.md'), (Join-Path $fx '.team-project/fixes/B-001/verdict.md') -Force
Put $fx 'src/Export.cs' "class Export {}`n"; Put $fx 'src/Filter.cs' "class Filter {}`n"
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
Check 'v3.53.4 fix: sem run.planner external, o fix-pack recusa (exit 2) e o passo segue com o Arquiteto' $r 2 @('segue com o Arquiteto')
Put $fx '.team-project/guards.json' '{ "run": { "planner": "external", "tasks": [] } }'
$fpk = Join-Path $fx '.team-project/fixes/B-001/pack'
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
$fins = if (Test-Path -LiteralPath (Join-Path $fpk 'out/B-001/INSTRUCTIONS.md')) { [System.IO.File]::ReadAllText((Join-Path $fpk 'out/B-001/INSTRUCTIONS.md'), $utf8) } else { 'sem roteiro' }
Check 'v3.53.4 fix: pacote do bloco só com as F-IDs em bloco (sem a promovida e a devolvida), exit 3 e onde pegar/devolver' @{ Code = $r.Code; Out = $r.Out + "`n" + (& $zipList (Join-Path $fpk 'out/B-001.zip')) + "`n" + $fins } 3 @('pacote B-001 gerado \(F-001, F-002;', 'PRÓXIMA AÇÃO: external plan', 'fixes/B-001/pack/out/B-001\.zip \(chat na web\)', 'em \.team-project/fixes/B-001/pack/in/', '(?m)^INSTRUCTIONS\.md$', '(?m)^fixes/F-001\.md$', '(?m)^context/fix-plan\.md$', '(?m)^context/pending\.md$', '(?m)^files/src/Export\.cs$', '`B-001-plan\.md`', 'N = 5', '\| F-002 \| ajuste \|')
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
Check 'v3.53.4 fix: sem retorno, só espera (não regera)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'gerado') { "`nREGEROU" } else { '' }) } 3 @('aguardando o retorno do plano do bloco B-001 \(pacote B-001\)', '^(?![\s\S]*REGEROU)')
$ck2 = [char]::ConvertFromUtf32(0x2714)
$fxs = { param($id, $prod, [switch]$NoMut)
    "## $id · correção`n**Tipo:** defeito · **Ficha:** fixes/$id.md`n### Elegibilidade técnica`n- C5 $ck2 · sem contrato`n- C6 $ck2 · 1 arquivo`n- C7 $ck2 · sem dependência`n- C8 $ck2 · ``${prod}:42```n### Causa`n``${prod}:42`` — laço curto`n### Arquivos`n- produção: ``$prod```n- teste: ``tests/${id}Tests.cs```n### Teste de regressão`n**Nome:** ``ultima_linha`` · **Afirma:** a exportação leva a última linha`n**Comando (só este teste):** ``dotnet test --filter $id```n**Antes da correção, falha com:** ``expected 3, got 2```n" + $(if (-not $NoMut) { "**Mutações:**`n- M$($id.Substring(4)) · teste ``tests/${id}Tests.cs`` · ``$prod`` · ``i <= n`` → ``i < n```n" } else { '' }) + "### Passos`n1. **ALTERAR** ``tests/${id}Tests.cs`` — teste; rodar → exit ≠ 0`n   **Conferência:** o teste existe`n2. **ALTERAR** ``$prod`` — ``i < n`` → ``i <= n```n   **Conferência:** a linha mudou`n3. Rodar o teste → exit 0`n   **Conferência:** depois exit 0`n### Standard aplicável`nnenhuma — validação`n### Onde parar e perguntar`n- o laço não estar na linha 42`n### Revalidação`nn/a — sem mudança`n`n" }
$fhead = "# B-001 · mini-planos`n**Data:** 2026-11-02 10:00 · **Correções:** F-001, F-002 · **Área:** exportação`n`n"
$ftail = "## Verificação do bloco`n**Fonte (R26 por citação):** ``.team-project/developer/context.md`` §Comandos`n"
New-Item -ItemType Directory -Force (Join-Path $fpk 'in') | Out-Null
& $zipMake (Join-Path $fpk 'in/B-001-return.zip') @{ 'B-001-plan.md' = ($fhead + (& $fxs 'F-001' 'src/Export.cs') + (& $fxs 'F-002' 'src/Filter.cs' -NoMut) + $ftail); 'src/Export.cs' = 'hack' }
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
Check 'v3.53.4 fix: plano do bloco reprovado pelo fix.ps1 -PlanOnly (F-002 sem mutação) não entra; o código de fora é ignorado; sai a correção' @{ Code = $r.Code; Out = $r.Out + "`nplano=" + (Test-Path -LiteralPath (Join-Path $fx '.team-project/fixes/B-001/plan.md')) + " codigo=" + [System.IO.File]::ReadAllText((Join-Path $fx 'src/Export.cs'), $utf8).Trim() + "`n" + (& $zipList (Join-Path $fpk 'out/B-001-fix1.zip')) } 3 @('reprovado pelo fix\.ps1 -PlanOnly \(mini-planos\)', 'ignorado em B-001-return\.zip .*src/Export\.cs', 'pacote B-001-fix1 gerado', 'plano=False codigo=class Export \{\}', '(?m)^review/B-001-check\.txt$')
Put $fx '.team-project/fixes/B-001/pack/in/B-001-plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs') + (& $fxs 'F-002' 'src/Filter.cs') + $ftail)
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
Check 'v3.53.4 fix: plano do bloco aprovado entra no plan.md e o fix plan segue (exit 0)' @{ Code = $r.Code; Out = $r.Out + "`nplano=" + (Test-Path -LiteralPath (Join-Path $fx '.team-project/fixes/B-001/plan.md')) } 0 @('plano do bloco B-001 aceito \(fix\.ps1 -PlanOnly ok\)', 'nada espera o stakeholder', 'plano=True')
Put $fx '.team-project/fixes/B-001/delivery.md' "## F-001 · entrega`n`n🔺 GAP: o laço está num método gerado; o plano não prevê o gerador`n`n## F-002 · entrega`nok`n"
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Gap', 'F-001', '-Root', $fx)
Check 'v3.53.4 fix: 🔺 GAP da F-ID → pacote de decisão com a seção dela e o relatório, sem Arquiteto' @{ Code = $r.Code; Out = $r.Out + "`n" + (& $zipList (Join-Path $fpk 'out/F-001-gap.zip')) + "`n" + [System.IO.File]::ReadAllText((Join-Path $fpk 'out/F-001-gap/review/F-001-delivery.md'), $utf8) } 0 @('a decisão vai ao plano externo', 'F-001 🔺 GAP → external plan F-001-gap', '(?m)^review/F-001-plan\.md$', '(?m)^review/F-001-delivery\.md$', 'método gerado', '^(?![\s\S]*F-002 · entrega)')
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
Check 'v3.53.4 fix: com o GAP fora, o fix-pack diz que a F-ID espera e as outras seguem (exit 3)' $r 3 @('decisão do 🔺 GAP da F-001 \(as outras F-IDs seguem\): pegue .*F-001-gap\.zip')
Put $fx '.team-project/fixes/B-001/pack/in/F-001-plan.md' ((& $fxs 'F-001' 'src/Export.cs').Replace('— `i < n` → `i <= n`', '— `i < n` → `i <= n` (GAP 02/11/2026: alterar o gerador)'))
$r = Invoke-Check 'fix-pack.ps1' @('-Block', 'B-001', '-Root', $fx)
$fpt = [System.IO.File]::ReadAllText((Join-Path $fx '.team-project/fixes/B-001/plan.md'), $utf8)
Check 'v3.53.4 fix: a decisão do GAP aprovada troca só a seção da F-ID no plan.md' @{ Code = $r.Code; Out = $r.Out + "`n" + $fpt } 0 @('F-001 — decisão do 🔺 GAP aceita', 'GAP 02/11/2026: alterar o gerador', '## F-002 · correção', '## Verificação do bloco', '\*\*Data:\*\* 2026-11-02 10:00')
$x2 = [char]::ConvertFromUtf32(0x2718)
$fpromo = "## F-002 · correção`n**Tipo:** ajuste · **Ficha:** fixes/F-002.md`n### Elegibilidade técnica`n- C5 $x2 · muda o contrato da API`n- C6 $ck2 · 1 arquivo`n- C7 $ck2 · sem dependência`n- C8 $ck2 · ``src/Filter.cs:9```n### Arquivos`nn/a — promovida`n### Onde parar e perguntar`n**Critério que caiu:** C5 — muda o contrato da API`n`n"
Put $fx '.team-project/fixes/B-001/plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs') + $fpromo + $ftail)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-PlanOnly', '-Root', $fx)
Check 'v3.53.4 fix.ps1 -PlanOnly: promoção com o critério que caiu passa e é listada' $r 0 @('\| mini-planos \| ok .*promovida\(s\): F-002', '\| teto \| ok')
Put $fx '.team-project/fixes/B-001/plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs') + $fpromo.Replace("**Critério que caiu:** C5 — muda o contrato da API`n", '') + $ftail)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-PlanOnly', '-Root', $fx)
Check 'v3.53.4 fix.ps1 -PlanOnly: C5 ✘ sem o critério que caiu volta (exit 1)' $r 1 @('F-002: C5 ✘ sem \*\*Critério que caiu:\*\*', 'O plano do bloco volta')
Put $fx '.team-project/fixes/B-001/plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs').Replace('teste `tests/F-001Tests.cs` ·', 'teste `tests/F-001Tests.cs::UltimaLinha` ·') + $fpromo + $ftail)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-PlanOnly', '-Root', $fx)
Check 'v3.57.6 fix.ps1 -PlanOnly: teste da mutação com ::NomeDoTeste volta, com o motivo' $r 1 @('F-001: M1: o campo teste traz o nome do teste \(`tests/F-001Tests\.cs::UltimaLinha`\) — escreva só o caminho do arquivo')
# v3.69.1 (C9, régua de qualidade): arquivo de produção acima do limite de linhas pede a linha C9 no mini-plano.
Put $fx 'src/Export.cs' (((1..310 | ForEach-Object { "int v$_ = $_;" }) -join "`n") + "`n")
Put $fx '.team-project/fixes/B-001/plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs') + $fpromo + $ftail)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-PlanOnly', '-Root', $fx)
Check 'v3.69.1 fix.ps1 -PlanOnly: produção acima do limite sem a linha C9 volta (exit 1)' $r 1 @('F-001: src/Export\.cs \(310 linhas\) acima de 300 linhas sem a linha C9', 'O plano do bloco volta')
Put $fx '.team-project/fixes/B-001/plan.md' ($fhead + (& $fxs 'F-001' 'src/Export.cs').Replace('### Causa', "- C9 $ck2 · ``src/Export.cs`` 310 linhas × 300: a Correção troca uma linha`n### Causa") + $fpromo + $ftail)
$r = Invoke-Check 'fix.ps1' @('-Block', 'B-001', '-PlanOnly', '-Root', $fx)
Check 'v3.69.1 fix.ps1 -PlanOnly: com a linha C9 passa, e a medida aparece' $r 0 @('\| mini-planos \| ok', '\| medidas \| ok .*F-001: src/Export\.cs 310 × 300 linhas')
Put $fx 'src/Export.cs' "class Export {}`n"

# 17b. v3.57.7 (sprint 6 do garden, T-067): o environment.md do pacote é medido pelo run ao montar o pacote, e a referência
# só vem de plano escrito no Claude — o plano externo (Task no state.json) recopiava a §3 "sem medição" do pacote anterior.
$ev = Join-Path $tmp 'env-medido'; New-Item -ItemType Directory -Force $ev | Out-Null
Put $ev 'front/package.json' '{ "name": "x" }'; Put $ev 'front/angular.json' '{}'
Put $ev 'front/node_modules/@angular/core/package.json' '{ "version": "20.3.1" }'
Put $ev '.team-project/sprints/1/pack/state.json' '{ "packs": { "H-1": { "name": "H-1", "round": 1, "tasks": ["T-050"], "rejected": [], "at": "" } }, "gaps": {} }'
Put $ev '.team-project/sprints/1/plan/T-041-y.md' "# Plano`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node | node --version | v20.11.0 |`n`n## 4. Passos`n"
Put $ev '.team-project/sprints/1/plan/T-050-x.md' "# Plano`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node | node --version | sem medição no pacote |`n`n## 4. Passos`n"
(Get-Item -LiteralPath (Join-Path $ev '.team-project/sprints/1/plan/T-041-y.md')).LastWriteTime = (Get-Date).AddHours(-2)
$fakeChrome = Join-Path $tmp 'fake-chrome.cmd'; [System.IO.File]::WriteAllText($fakeChrome, "@echo ^<html^>^<body^>^</body^>^</html^>`r`n", [System.Text.Encoding]::ASCII)
$hs3 = Join-Path $tmp 'pack-env.ps1'
[System.IO.File]::WriteAllText($hs3, @'
param([string]$Checks, [string]$Root, [string]$Chrome)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1')
$n = '1'; $S = Join-Path $Root '.team-project/sprints/1'; $utf8 = New-Object System.Text.UTF8Encoding($false); $tasks = @()
. (Join-Path $Checks 'external-plan.ps1')
$env:CHROME_BIN = $Chrome
$ctx = Join-Path $Root 'ctx'; New-Item -ItemType Directory -Force $ctx | Out-Null
Write-PackEnv $ctx
[System.IO.File]::ReadAllText((Join-Path $ctx 'environment.md'), $utf8)
"LOG=" + (Test-Path -LiteralPath (Join-Path $S 'pack/environment.log'))
'@, $utf8)
$runEnv = { param($c) & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs3 -Checks $checks -Root $ev -Chrome $c 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } } }
$r = & $runEnv $fakeChrome
Check 'v3.57.7: environment.md medido ao montar o pacote — tabela no formato da §3, headless aberto (sim), Angular lido do node_modules, premissas prontas e a saída bruta em pack/' $r 0 @('Medido pelo `run\.ps1` do plugin ao montar este pacote', '\| Node\.js \| `node --version` \| ', '\| Angular \(@angular/core instalado\) \| `[^`|]+` \| 20\.3\.1 \| .* \| \*\*sim\*\* \|', '\| Navegador headless do teste de render \| `[^`]+` \| abriu headless e devolveu o DOM \(exit 0\) · CHROME_BIN \| .* \| \*\*sim\*\* \|', '(?m)^- P\d+ · ambiente: Navegador headless do teste de render · medido: `[^`]+` → abriu headless', 'LOG=True')
Check 'v3.57.7: a referência vem do plano escrito no Claude (T-041), nunca do plano externo (T-050, no state.json do pacote)' $r 0 @('Fonte: `sprints/1/plan/T-041-y\.md`', '^(?![\s\S]*T-050-x\.md)')
$r = & $runEnv (Join-Path $tmp 'nao-existe\chrome.exe')
Check 'v3.57.7: CHROME_BIN apontando para arquivo que não existe → headless **não**, sem premissa pronta dele' $r 0 @('\| Navegador headless do teste de render \| .*CHROME_BIN aponta para arquivo que não existe.*\| \*\*não\*\* — ', '^(?![\s\S]*ambiente: Navegador headless)')

# 18. v3.53.6 parte B (sprint 5 do garden) — item 4: ids de teste conferidos no verify -Mode full (chave testids): id do .scn
# da Task fora do código e controle interativo sem id reprovam, com o .scn ou arquivo:linha; exceção "sem-testid: <motivo>".
$p = Join-Path $tmp 'testids'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`nbuild/`n"; Put $p 'README.md' "x`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded\"" } }'
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') 'SC-014 (novo)' 'SC-014 (novo) · SC-015 · SC-016 (teste)'
Edit-File (Join-Path $p '.team-project/sprints/1/plan/T-041-export.md') '## 3. Ambiente' ("**Arquivos tocados:** ``app/src/main/java/x/Tela.kt```n``web/src/Form.tsx```n``web/src/app/lista.html```n`n## 3. Ambiente")
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "# aguarda T-099: SC-015`nscenario SC-014 Salva`nlaunch`ntap horta.salvar`nassert-text horta.titulo = Horta`nassert-count lista.item. = 2`nassert-exists lista.item.7`ntype form.nome = Ana`n`nscenario SC-015 Depois`nlaunch`nassert-exists outro.id`n`nscenario SC-016 Teste`nlaunch`nassert-exists so.no.teste`n"
$kt = @'
package x
const val TITULO = "horta.titulo"
@Composable
fun Tela(itens: List<Item>, modifier: Modifier = Modifier) {
    Button(onClick = { salvar() }, modifier = Modifier.testTag("horta.salvar")) { Text("Salvar (já)") }
    LazyColumn {
        items(itens, key = { it.id }) { Card(Modifier.fillMaxWidth().testTag("lista.item.${it.id}")) { Text(it.nome) } }
    }
    // sem-testid: o testTag vem no modifier do chamador
    IconButton(onClick = {}, modifier = modifier) { Icon(Icons.Default.Add, null) }
}
'@
Put $p 'app/src/main/java/x/Tela.kt' $kt
Put $p 'web/src/Form.tsx' "export function Form() {`n  return (<form>`n    <input data-testid=`"form.nome`" onChange={(e) => set(e.target.value)} />`n    {/* sem-testid: link decorativo do rodapé */}`n    <a href=`"/sobre`">Sobre</a>`n    <input type=`"hidden`" name=`"t`" />`n  </form>)`n}`n"
Put $p 'web/src/app/lista.html' "<button data-testid=`"lista.limpar`" (click)=`"limpar()`">Limpar</button>`n<a [attr.data-testid]=`"'lista.link.' + i.id`" [routerLink]=`"i.url`">ver</a>`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.53.6 item 4: ids do .scn no código (literal, constante, dinâmico) e todo controle com id → testids exit 0' $r 0 @('tudo exit 0', 'testids: exit 0 .*ids de teste: 5 id\(s\) dos cenários no código, 3 arquivo\(s\) de tela')
$res = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/verify/1/T-041/result.json'), $utf8)
Check 'v3.53.6 item 4: testids vai ao result.json como comando do full' @{ Code = 0; Out = $res } 0 @('"key":\s+"testids"')
# Reprovação: id do .scn sem o código (só num teste), controles sem testTag, exceção sem motivo.
Put $p 'app/src/androidTest/java/x/TelaTest.kt' "class TelaTest { val t = `"horta.salvar`" }`n"
$kt2 = $kt.Replace('modifier = Modifier.testTag("horta.salvar")', 'modifier = Modifier.padding(4.dp)').Replace('.testTag("lista.item.${it.id}")', '.clickable { abrir(it) }').Replace('// sem-testid: o testTag vem no modifier do chamador', '// sem-testid:') + "`n@Composable`nfun Opcao() {`n    Switch(`n        checked = true,`n        onCheckedChange = {}`n    )`n    Text(`"x`", Modifier.clickable { }.padding(2.dp).testTag(`"opcao.texto`"))`n}`n"
Put $p 'app/src/main/java/x/Tela.kt' $kt2
Put $p 'web/src/app/lista.html' "<button (click)=`"limpar()`">Limpar</button>`n<!-- sem-testid: -->`n<select [(ngModel)]=`"x`"></select>`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.53.6 item 4: id do .scn fora do código (o do teste não conta) e controles sem id → exit 1 com .scn e arquivo:linha' $r 1 @(
    'testids: exit 1', 'id ausente no código: horta\.salvar — SC-014 \(\.team-project/quality-assurance/scenarios/H-014\.scn:4\)',
    'id ausente no código: lista\.item\. \(prefixo\) — SC-014', 'id ausente no código: lista\.item\.7 — SC-014',
    'sem id de teste: app/src/main/java/x/Tela\.kt:5 — Button\( sem testTag\( no modifier', 'Tela\.kt:7 — \.clickable sem testTag\( na mesma cadeia',
    'Tela\.kt:7 — items\( da lista sem testTag\( no item', 'Tela\.kt:10 — IconButton\( sem testTag\( no modifier \(a exceção .sem-testid:. está sem motivo\)',
    'Tela\.kt:14 — Switch\( sem testTag', 'web/src/app/lista\.html:1 — <button sem data-testid', 'lista\.html:3 — <select sem data-testid \(a exceção',
    '^(?![\s\S]*outro\.id)', '^(?![\s\S]*so\.no\.teste)', '^(?![\s\S]*Tela\.kt:18)', '^(?![\s\S]*Form\.tsx)', 'o dev cria no código o id que o \.scn cita')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $p)
Check 'v3.53.6 item 4: verify check vê o full com testids reprovado' $r 1 @('full com falha', 'testids: exit 1')
# v3.57.0 (item 7): id que só existe em tempo de execução, declarado dinâmico — pelo guards.json ou por comentário no código —
# não reprova (fica listado como não conferido); o que não foi declarado continua reprovando.
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded\"" }, "testIds": { "dynamic": ["lista.item.*"] } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.0 item 7: testIds.dynamic ["lista.item.*"] → lista.item. e lista.item.7 não reprovam (listados como não conferidos); horta.salvar e os controles seguem reprovando' $r 1 @('ids de teste: id dinâmico declarado \(lista\.item\.\*\), não conferido estaticamente: lista\.item\.7 — SC-014', 'ids de teste: id dinâmico declarado \(lista\.item\.\*\), não conferido estaticamente: lista\.item\. — SC-014', 'id ausente no código: horta\.salvar', '^(?![\s\S]*id ausente no código: lista\.item)')
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded\"" } }'
Put $p 'app/src/main/java/x/Tela.kt' ($kt2 + "`n// testid-dinamico: lista.item.* — montado pelo LazyColumn a partir da chave da entidade`n")
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.0 item 7: "// testid-dinamico: lista.item.* — <motivo>" no código vale como a declaração do guards.json' $r 1 @('id dinâmico declarado \(lista\.item\.\*\), não conferido estaticamente: lista\.item\.7', '^(?![\s\S]*id ausente no código: lista\.item)', 'id ausente no código: horta\.salvar')
# v3.57.0 (item 7): controles com "id" e o atributo não declarado — o gate assumia data-testid e reprovava sem dizer por quê.
$pi = Join-Path $tmp 'v3570-attr'; New-Project $pi
$ErrorActionPreference = 'Continue'
& git -C $pi init -q 2>$null; Put $pi '.gitignore' ".team-project/`nbuild/`n"; Put $pi 'README.md' "x`n"
& git -C $pi add -A 2>$null; & git -C $pi -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $pi '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded\"" } }'
Edit-File (Join-Path $pi '.team-project/sprints/1/plan/T-041-export.md') '## 3. Ambiente' ("**Arquivos tocados:** ``web/src/app/lista.html```n`n## 3. Ambiente")
Put $pi 'web/src/app/lista.html' "<button id=`"limpar`" (click)=`"limpar()`">Limpar</button>`n<input id=`"nome`" />`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pi)
Check 'v3.57.0 item 7: controles com id e atributo não declarado → reprova, mas diz que o gate assumiu data-testid e que o stakeholder declara testIds.attribute' $r 1 @('testids: exit 1', 'ids de teste: atributo de teste não declarado: o gate assumiu data-testid, mas 2 dos 2 controle\(s\) sem data-testid têm id', 'testIds\.attribute: "id"')
Put $pi '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded\"" }, "testIds": { "attribute": "id" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pi)
Check 'v3.57.0 item 7: com testIds.attribute "id" declarado, os mesmos controles passam e não há aviso' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'atributo de teste não declarado') { "`nAVISOU" }) } 0 @('tudo exit 0', '^(?![\s\S]*AVISOU)')

# v3.55.0 (C2/C3): atributo configurável (testIds.attribute), controles do Ionic, item de lista e raiz da tela.
$pa = Join-Path $tmp 'v355-attr'; New-Item -ItemType Directory -Force $pa | Out-Null
$e0b = $e   # o lib.ps1 dentro de & { } define $script:E, que é o mesmo $e do teste (PowerShell não distingue maiúsculas): guarda e devolve
$ui = & {
    . (Join-Path $checks 'lib.ps1')
    $o = @()
    $n = { param($rel, $txt, $attr) "{0}" -f @(Find-UntaggedUi $rel $txt $attr).Count }
    $o += 'ION-SEM-ID=' + (& $n 'a.html' "<ion-button>Salvar</ion-button>`n" 'id') + ' ' + (@(Find-UntaggedUi 'a.html' "<ion-button>Salvar</ion-button>`n" 'id') -join '|')
    $o += 'ION-COM-ATTR=' + (& $n 'a.html' "<ion-button [attr.id]=`"'a.b'`">Salvar</ion-button>`n" 'id')
    $o += 'ION-TAB=' + (& $n 'a.html' "<ion-tab-button tab=`"estufa`"><ion-label>Estufa</ion-label></ion-tab-button>`n" 'id')
    $o += 'ION-ITEM-SIMPLES=' + (& $n 'a.html' "<ion-item><ion-label>x</ion-label></ion-item>`n" 'id')
    $o += 'ION-ITEM-CLICK=' + (& $n 'a.html' "<ion-item button (click)=`"abrir()`">x</ion-item>`n" 'id')
    $o += 'PAGINA-SEM-ID=' + (& $n 'x/home.page.html' "<ion-header></ion-header>`n<ion-content></ion-content>`n" 'id') + ' ' + (@(Find-UntaggedUi 'x/home.page.html' "<ion-header></ion-header>`n<ion-content></ion-content>`n" 'id') -join '|')
    $o += 'PAGINA-CONTENT-ID=' + (& $n 'x/home.page.html' "<ion-header></ion-header>`n<ion-content id=`"home.lista`"></ion-content>`n" 'id')
    $o += 'PAGINA-RAIZ-ID=' + (& $n 'x/home.page.html' "<!-- comentario -->`n<div id=`"home`"><ion-content></ion-content></div>`n" 'id')
    $o += 'COMPONENTE-SEM-RAIZ=' + (& $n 'x/card.component.html' "<div></div>`n" 'id')
    $o += 'LISTA-NGFOR=' + (& $n 'a.html' "<ion-item *ngFor=`"let h of hortas`"><ion-label>x</ion-label></ion-item>`n" 'id')
    $o += 'LISTA-NGFOR-ID=' + (& $n 'a.html' "<ion-item *ngFor=`"let h of hortas`" [attr.id]=`"'horta.item.' + h.id`"><ion-label>x</ion-label></ion-item>`n" 'id')
    $o += 'LISTA-AT-FOR=' + (& $n 'a.html' "@for (h of hortas; track h.id) {`n  <li>{{ h.nome }}</li>`n}`n" 'id')
    $o += 'ID-REPROVA-TESTID=' + (& $n 'a.html' "<button data-testid=`"x.salvar`">ok</button>`n" 'id')
    $o += 'ID-PASSA-ID=' + (& $n 'a.html' "<button id=`"x.salvar`">ok</button>`n" 'id')
    $o += 'ID-NAO-E-DATA-ID=' + (& $n 'a.html' "<button data-id=`"3`" class=`"hidden`">ok</button>`n" 'id')
    $o += 'TESTID-PASSA=' + (& $n 'a.html' "<button data-testid=`"x.salvar`">ok</button>`n" 'data-testid')
    $o += 'TESTID-REPROVA-ID=' + (& $n 'a.html' "<button id=`"x.salvar`">ok</button>`n" 'data-testid')
    Put $pa '.team-project/guards.json' '{ "testIds": { "attribute": "id" }, "targets": { "web": { "testIdAttribute": "data-testid" } } }'
    $o += 'ATTR-GUARDS=' + (Get-TestIdAttribute $pa)
    Put $pa '.team-project/guards.json' '{ "targets": { "web": { "testIdAttribute": "data-qa" } } }'
    $o += 'ATTR-TARGETS=' + (Get-TestIdAttribute $pa)
    Put $pa '.team-project/guards.json' '{ "targets": {} }'
    $o += 'ATTR-PADRAO=' + (Get-TestIdAttribute $pa)
    $o -join "`n"
}
$e = $e0b
Check 'v3.55.0 C3: ion-button sem id reprova; com [attr.id] passa; ion-tab-button e ion-item simples são isentos; ion-item com button pede id' @{ Code = 0; Out = $ui } 0 @('ION-SEM-ID=1 a\.html:1 — <ion-button sem id', 'ION-COM-ATTR=0', 'ION-TAB=0', 'ION-ITEM-SIMPLES=0', 'ION-ITEM-CLICK=1')
Check 'v3.55.0 C3: página sem id na raiz nem no ion-content reprova; id no ion-content ou na raiz passa; componente fora de *.page.html não é conferido' @{ Code = 0; Out = $ui } 0 @('PAGINA-SEM-ID=1 x/home\.page\.html:1 — raiz da tela', 'PAGINA-CONTENT-ID=0', 'PAGINA-RAIZ-ID=0', 'COMPONENTE-SEM-RAIZ=0')
Check 'v3.55.0 C3: item de lista (*ngFor e @for) em ion-item/li pede id' @{ Code = 0; Out = $ui } 0 @('LISTA-NGFOR=1', 'LISTA-NGFOR-ID=0', 'LISTA-AT-FOR=1')
Check 'v3.55.0 C2: com o atributo "id", <button id> passa e <button data-testid> reprova; "data-id" não vale como id; sem a chave o comportamento atual se mantém' @{ Code = 0; Out = $ui } 0 @('ID-REPROVA-TESTID=1', 'ID-PASSA-ID=0', 'ID-NAO-E-DATA-ID=1', 'TESTID-PASSA=0', 'TESTID-REPROVA-ID=1')
Check 'v3.55.0 C2: precedência testIds.attribute → targets.web.testIdAttribute → data-testid' @{ Code = 0; Out = $ui } 0 @('ATTR-GUARDS=id', 'ATTR-TARGETS=data-qa', 'ATTR-PADRAO=data-testid')

# v3.55.0 (C5/D1): ids.ps1 -Map gera o mapa do código (literais e prefixos); -Audit grava as seis seções e sai sempre com 0.
$pi = Join-Path $tmp 'v355-ids'; New-Project $pi
$ErrorActionPreference = 'Continue'
& git -C $pi init -q 2>$null
$ErrorActionPreference = 'Stop'
Put $pi '.team-project/guards.json' '{ "testIds": { "attribute": "id" } }'
Put $pi 'capacitor.config.ts' "export default { appId: 'br.x' };`n"
Put $pi 'src/app/horta/horta.page.html' "<ion-content id=`"horta.lista`">`n  <ion-item *ngFor=`"let h of hortas`" [attr.id]=`"'horta.lista.item.' + h.id`"><ion-label>x</ion-label></ion-item>`n  <ion-button id=`"horta.lista.novo`">Novo</ion-button>`n</ion-content>`n"
Put $pi 'src/app/manejo/manejo.page.html' "<div id=`"manejo.form`">`n  <ion-input id=`"manejo.form.nome`"></ion-input>`n  <ion-button>sem id</ion-button>`n  <span id=`"Manejo_Ruim`">x</span>`n  <p id=`"manejo.linha.{{ m.id }}`">y</p>`n</div>`n"
Put $pi 'src/app/onb/onb.page.html' "<ion-content id=`"onboarding`"><ion-button id=`"onboarding.pular`">Pular</ion-button></ion-content>`n"
Put $pi 'scripts/capturar.mjs' "await tocarTexto('Pular');`n"
Put $pi '.team-project/quality-assurance/scenarios/H-001.scn' "scenario SC-001 Lista`nlaunch`ntap horta.lista.novo`ntap horta.inexistente`nassert-count horta.lista.item. = 2`n"
$r = Invoke-Check 'ids.ps1' @('-Map', '-Root', $pi)
$mapTxt = [System.IO.File]::ReadAllText((Join-Path $pi '.team-project/architect/ids-map.md'), $utf8)
Check 'v3.55.0 C5: -Map grava o mapa com as duas telas, ids literais e prefixos dinâmicos' @{ Code = $r.Code; Out = $r.Out + "`n" + $mapTxt } 0 @('gerado por ids\.ps1 — não editar', '## src/app/horta/horta\.page\.html', '`horta\.lista\.novo`', '`horta\.lista\.item\.<…>`', '## src/app/manejo/manejo\.page\.html', '`manejo\.form\.nome`', '`manejo\.linha\.<…>`')
$r = Invoke-Check 'ids.ps1' @('-Audit', '-Root', $pi)
$audTxt = [System.IO.File]::ReadAllText((Join-Path $pi '.team-project/architect/ids-audit.md'), $utf8)
Check 'v3.55.0 D1: -Audit grava as seis seções (atributo, sem id, gramática, .scn, texto, planos) e sai com 0' @{ Code = $r.Code; Out = $audTxt } 0 @(
    '## 1\. Atributo do id', 'Detectado pela stack: `id` — app híbrido \(capacitor\.config\.ts\)', 'Coincidem', '## 2\. Telas e controles sem id', 'manejo\.page\.html',
    '## 3\. Ids fora da gramática', '`Manejo_Ruim`', '## 4\. Ids dos cenários \(\.scn\) que não existem no código', '`horta\.inexistente`', '^(?![\s\S]*`horta\.lista\.novo` em `\.team-project)',
    '## 5\. Seletores por texto', 'scripts/capturar\.mjs:1', 'já existe o id `onboarding\.pular`', '## 6\. Planos do sprint aberto')
Check 'v3.55.0 D1: -Audit só lê — o código não muda e o resumo sai em uma linha' @{ Code = $r.Code; Out = $r.Out } 0 @('ids -Audit: atributo id \(detectado id\)', 'fora da gramática: 1', '\.scn sem id no código: 1', 'por texto: 1')
$r = Invoke-Check 'ids.ps1' @('-Root', $pi)
Check 'v3.55.0 C5: sem -Map nem -Audit é erro de uso (exit 2)' $r 2 @('use -Map')

# 18b. v3.53.6 parte B — itens 5 e 7 no adaptador android (sem adb): memória do emulador, reinício no primeiro accept da
# Task e APK mais velho que o código do módulo.
$hs3 = Join-Path $tmp 'android-b.ps1'
[System.IO.File]::WriteAllText($hs3, @'
param([string]$Adapter, [string]$Work)
$ErrorActionPreference = 'Stop'
. $Adapter
"MB1=" + (ConvertTo-MemoryMB '2.5GiB / 7.6GiB'); "MB2=" + (ConvertTo-MemoryMB '1500'); "MB3=" + (ConvertTo-MemoryMB '512MiB'); "MB4=" + (ConvertTo-MemoryMB '800 MB'); "MB5=[" + (ConvertTo-MemoryMB 'sem número') + "]"
$script:AdCfg = [pscustomobject]@{ memoryCmd = 'Write-Output "3.5GiB / 8GiB"'; maxMemoryMB = 3072 }
"MEM1=" + (Test-AndroidMemory)
$script:AdCfg = [pscustomobject]@{ memoryCmd = 'Write-Output "3.5GiB / 8GiB"'; maxMemoryMB = 4096 }
"MEM2=[" + (Test-AndroidMemory) + "]"
$script:AdCfg = [pscustomobject]@{ memoryCmd = 'Write-Output "nada"'; maxMemoryMB = 100 }
"MEM3=[" + (Test-AndroidMemory) + "]"
$d = Join-Path $Work 'accept/1/T-041'
$rep = [pscustomobject]@{ repair = 'docker restart x' }
"FS1=" + (Test-AndroidFreshStartDue $rep $d $false)
"FS2=" + (Test-AndroidFreshStartDue $rep $d $true)
"FS3=" + (Test-AndroidFreshStartDue ([pscustomobject]@{ repair = 'docker restart x'; freshStart = $false }) $d $false)
"FS4=" + (Test-AndroidFreshStartDue ([pscustomobject]@{ avd = 'Pixel' }) $d $false)
Set-AndroidFreshStartDone $d 'T-041'
"FS5=" + (Test-AndroidFreshStartDue $rep $d $false)
$apk = Join-Path $Work 'app/build/outputs/apk/debug/app-debug.apk'; $kt = Join-Path $Work 'app/src/main/java/x/A.kt'; $tst = Join-Path $Work 'app/src/test/java/x/ATest.kt'
foreach ($f in $apk, $kt, $tst) { New-Item -ItemType Directory -Force (Split-Path $f) | Out-Null; Set-Content -LiteralPath $f 'x' }
(Get-Item $apk).LastWriteTime = (Get-Date).AddMinutes(-30); (Get-Item $kt).LastWriteTime = (Get-Date).AddMinutes(-60); (Get-Item $tst).LastWriteTime = (Get-Date)
$s = Get-ApkStaleness $apk; "AP1=$($s.Stale)|$($s.Note)"
(Get-Item $kt).LastWriteTime = (Get-Date).AddMinutes(-5)
$s = Get-ApkStaleness $apk; "AP2=$($s.Stale)|$(Split-Path $s.File -Leaf)|$($s.Task)"
$out = Join-Path $Work 'solto.apk'; Set-Content -LiteralPath $out 'x'
$s = Get-ApkStaleness $out; "AP3=$($s.Stale)|$($s.Note)"
# v3.57.1 (note.md item 4): app híbrido com o APK fora de build/outputs (garden: build no Docker, APK em source/dist/<nome>-<T-ID>-debug.apk)
$hg = Join-Path $Work '.team-project'; New-Item -ItemType Directory -Force $hg | Out-Null
Set-Content -LiteralPath (Join-Path $hg 'guards.json') '{ "targets": { "android": { "package": "br.x", "apk": "source/dist/app-*-debug.apk", "apkSources": ["source/src", "source/capacitor.config.ts"] } } }' -Encoding UTF8
$a1 = Join-Path $Work 'source/dist/app-T-001-debug.apk'; $a2 = Join-Path $Work 'source/dist/app-T-002-debug.apk'; $ts = Join-Path $Work 'source/src/app/tela.ts'; $sp = Join-Path $Work 'source/src/app/tela.spec.ts'; $cc = Join-Path $Work 'source/capacitor.config.ts'
foreach ($f in $a1, $a2, $ts, $sp, $cc) { New-Item -ItemType Directory -Force (Split-Path $f) | Out-Null; Set-Content -LiteralPath $f 'x' }
Set-Content -LiteralPath $a2 'build T-002'   # v3.65.10: dois builds de verdade (igual byte a byte, o segundo seria cópia do primeiro)
(Get-Item $a1).LastWriteTime = (Get-Date).AddMinutes(-60); (Get-Item $a2).LastWriteTime = (Get-Date).AddMinutes(-30); (Get-Item $ts).LastWriteTime = (Get-Date).AddMinutes(-45); (Get-Item $cc).LastWriteTime = (Get-Date).AddMinutes(-50); (Get-Item $sp).LastWriteTime = (Get-Date)
$pa = Get-ProjectApk $Work; "AP4=$(Split-Path $pa -Leaf)"
$s = Get-ApkStaleness $pa $Work; "AP5=$($s.Stale)|$($s.Note)"
(Get-Item $ts).LastWriteTime = (Get-Date).AddMinutes(-5)
$s = Get-ApkStaleness $pa $Work; "AP6=$($s.Stale)|$(Split-Path $s.File -Leaf)|$($s.Task)"
$script:AdCfg = [pscustomobject]@{ apk = 'source/dist/app-*-debug.apk' }; "AP7=$(Split-Path (Resolve-AndroidApk $Work '') -Leaf)"
Set-Content -LiteralPath (Join-Path $hg 'guards.json') '{ "targets": { "android": { "package": "br.x", "apk": "source/dist/app-*-debug.apk" } } }' -Encoding UTF8
$s = Get-ApkStaleness $pa $Work; "AP8=$($s.Stale)|$($s.Note)"
# v3.62.0: o id é só o resource-id — o content-desc (v3.57.1) não acha mais; WebView sem nenhum id do app = app híbrido
$script:Nodes = @([pscustomobject]@{ Id = ''; Text = 'Estufa'; Desc = 'tab-button-estufa'; X1 = 1; Y1 = 1; X2 = 9; Y2 = 9 }, [pscustomobject]@{ Id = 'geral.card'; Text = 'B9'; Desc = ''; X1 = 1; Y1 = 1; X2 = 9; Y2 = 9 }, [pscustomobject]@{ Id = 'geral.card'; Text = 'outro'; Desc = ''; X1 = 1; Y1 = 1; X2 = 9; Y2 = 9 })
"FD1=[$((Find 'tab-button-estufa').Text)]|FD2=$((Find 'geral.card').Text)|FD3=[$((Find 'inexistente').Text)]"
$wv = [pscustomobject]@{ Id = ''; Class = 'android.webkit.WebView' }
"HY1=$(Test-HybridWithoutIds @($wv, [pscustomobject]@{ Id = 'content'; Class = 'android.widget.FrameLayout' }))|HY2=$(Test-HybridWithoutIds @($wv, [pscustomobject]@{ Id = 'tela.lista'; Class = 'android.view.View' }))|HY3=$(Test-HybridWithoutIds @([pscustomobject]@{ Id = ''; Class = 'android.widget.TextView' }))"
# v3.57.2 (item 19): o accept instala por cima (mantém a base); só desinstala quando o Android recusa a atualização
$script:Pkg = 'br.x'; $script:calls = @(); $script:mode = 'ok'
function AdbT([int]$Sec, [string[]]$A) { $script:calls += ($A -join ' '); if ($script:mode -eq 'ok' -or ($A[0] -eq 'install' -and @($script:calls | Where-Object { $_ -like 'uninstall*' }).Count)) { 'Success' } elseif ($A[0] -eq 'install') { 'Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: Package br.x signatures do not match]' } else { 'Success' } }
$ie = Install-AndroidApk $a2; "IN1=[$ie]|$(@($script:calls | ForEach-Object { ($_ -split ' ')[0..1] -join ' ' }) -join ';')|NOTE=[$($script:InstallNote)]"
$script:calls = @(); $script:mode = 'assinatura'; $ie = Install-AndroidApk $a2; "IN2=[$ie]|$(@($script:calls | ForEach-Object { ($_ -split ' ')[0..1] -join ' ' }) -join ';')|NOTE=[$($script:InstallNote)]"
# v3.58.4: liberar o emulador entre Tasks — quem pode ser desligado, por qual porta, e o emulador recém-ligado que já conta como limpo
$script:Serial = 'localhost:5555'; "RB1=" + (Get-AndroidReleaseBlock ([pscustomobject]@{ repair = 'x' }))
$script:Serial = 'emulator-5556'; "RB2=" + (Get-AndroidReleaseBlock ([pscustomobject]@{ package = 'br.x' })); "RB3=[" + (Get-AndroidReleaseBlock ([pscustomobject]@{ repair = 'x' })) + "]"; "RB4=[" + (Get-AndroidReleaseBlock ([pscustomobject]@{ avd = 'Pixel' })) + "]"
"PT1=" + (Get-AndroidConsolePort); $script:Serial = ''; "PT2=" + (Get-AndroidConsolePort)
"FM1=" + (Get-AndroidFreshMinutes ([pscustomobject]@{ repair = 'x' })) + "|FM2=" + (Get-AndroidFreshMinutes ([pscustomobject]@{ freshStartMinutes = 10 }))
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = ''; if ($A -contains '/proc/uptime') { '754.32 1500.10' } else { '' } }
"UP1=" + (Get-AndroidUptimeMin)
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = 'adb shell sem resposta'; '' }
"UP2=[" + (Get-AndroidUptimeMin) + "]"
function Get-LocalEmulatorProcs { @() }
$st = Stop-AndroidEmulator; "SE1=$($st.Stopped)|$($st.Text)"
$fd = Join-Path $Work 'accept/1/T-050'; Set-AndroidFreshStartDone $fd 'T-050' 'ligado há 5 min'; "FS6=" + ([System.IO.File]::ReadAllText((Join-Path $fd 'fresh-start.json'), [System.Text.Encoding]::UTF8) -match 'ligado há 5 min')
# v3.62.0: localizador CDP — pid, socket da WebView, forward de porta livre, reconexão só com pid novo, limpeza só deste aparelho
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = ''; $j = $A -join ' '; $script:calls += $j
    if ($j -like 'shell pidof*') { $script:pidNow } elseif ($j -like 'shell cat /proc/net/unix*') { '0000: 00000002 0 10000 0001 01 12345 @webview_devtools_remote_42420'; "0000: 00000002 0 10000 0001 01 12346 @webview_devtools_remote_$($script:pidNow)" }
    elseif ($j -like 'forward tcp:0*') { '38123' } elseif ($j -eq 'forward --list') { 'emulator-5554 tcp:38123 localabstract:webview_devtools_remote_4242'; 'emulator-5556 tcp:38999 localabstract:webview_devtools_remote_77'; 'emulator-5554 tcp:5000 tcp:5000' } else { '' } }
$script:Pkg = 'br.x'; $script:Serial = 'emulator-5554'; $script:calls = @(); $script:pidNow = '4242'
"CD1=$(Get-AndroidAppPid)|$(Get-AndroidCdpSocket 4242)|[$(Get-AndroidCdpSocket 99)]"
Connect-AndroidCdp; "CD2=$($script:CdpPort)|$($script:CdpPid)"
$script:calls = @(); Connect-AndroidCdp; "CD3=$($script:calls -join ';')"
$script:pidNow = '5353'; $script:calls = @(); Connect-AndroidCdp; "CD3b=$(@($script:calls | Where-Object { $_ -like 'forward*' }) -join ';')|$($script:CdpPid)"
$script:calls = @(); "CD4=$(Clear-AndroidCdpForwards)|$(@($script:calls | Where-Object { $_ -like 'forward --remove*' }) -join ';')"
$script:AdCfg = [pscustomobject]@{ locator = 'CDP'; cdp = [pscustomobject]@{ pageUrl = '^x'; hiddenScopes = @('.a', '.b') } }
$cc = Get-AndroidCdpCfg; "CD5=$(Get-AndroidLocator)|$($cc.pageUrl)|$($cc.readyTimeoutSec)|$($cc.hiddenScopes -join ',')|$($cc.readyExpr)|$($cc.stepTimeoutSec)"
$script:AdCfg = $null; "CD6=$(Get-AndroidLocator)"
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = ''; if (($A -join ' ') -like 'shell pidof*') { '5151' } else { '' } }
$script:CdpPid = 0; $script:CdpPort = 0; $script:CdpSocketWaitSec = 1
try { Connect-AndroidCdp; 'CD7=sem erro' } catch { "CD7=$($_.Exception.Message)" }
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = ''; '' }
try { Connect-AndroidCdp; 'CD8=sem erro' } catch { "CD8=$($_.Exception.Message)" }
# v3.62.0: type no uiautomator substitui o valor (fim do campo, apaga o atual, digita) e recusa texto fora do ASCII
function Tap([string]$Id) { $script:calls += "tap $Id" }
function Dump { $script:Nodes = @([pscustomobject]@{ Id = 'f.campo'; Text = 'abc'; Desc = ''; X1 = 0; Y1 = 0; X2 = 1; Y2 = 1 }); $script:Nodes }
function AdbT([int]$Sec, [string[]]$A) { $script:AdbTimeout = ''; $script:calls += ($A -join ' '); '' }
$script:calls = @(); TypeText 'f.campo' 'novo valor'; "TY1=$($script:calls -join ';')"
try { TypeText 'f.campo' 'maçã'; 'TY2=sem erro' } catch { "TY2=$($_.Exception.Message)" }
# v3.65.13 (garden SC-142): na árvore com o centro fora da tela não é "alcançado". A faixa está acima da tela (lista rolada) e
# o filtro, à direita dela: rola a tela para baixo até a faixa voltar e, depois, a faixa de lado; toca dentro da tela.
. $Adapter   # o Tap verdadeiro de volta (o teste do type o trocou)
function Start-Sleep { }
function Get-ScreenHint { '' }
$script:vy = 0; $script:hx = 0; $script:vmax = 400; $script:ScreenWH = $null
function Dump { $y = -200 + $script:vy; $x = 1000 + $script:hx; $script:Nodes = @([pscustomobject]@{ Id = 'f.ult'; Text = ''; Desc = ''; X1 = $x; Y1 = $y; X2 = $x + 200; Y2 = $y + 80 }); $script:Nodes }
function Sh { $j = $args -join ' '; $script:calls += $j
    if ($j -like 'wm size*') { 'Physical size: 1080x2400' }
    elseif ($j -match '^input swipe (\d+) (\d+) (\d+) (\d+)') { $x1 = [int]$Matches[1]; $y1 = [int]$Matches[2]; $x2 = [int]$Matches[3]; $y2 = [int]$Matches[4]
        if ($y1 -ne $y2) { $script:vy = [Math]::Min($script:vmax, $script:vy + ($y2 - $y1)) } else { $script:hx += ($x2 - $x1) } } }
$script:calls = @(); Tap 'f.ult'
$sw = @($script:calls | Where-Object { $_ -like 'input swipe*' }); "OS1=$($sw.Count)|$($sw -join ';')|$(@($script:calls | Where-Object { $_ -like 'input tap*' }) -join ';')"
$script:vy = 0; $script:hx = 0; $script:vmax = 0; $script:calls = @()
try { Tap 'f.ult'; 'OS2=sem erro' } catch { "OS2=$($_.Exception.Message)|$(@($script:calls | Where-Object { $_ -like 'input tap*' }).Count) toques" }
$script:ScreenWH = $null; function Sh { $script:calls += ($args -join ' '); if (($args -join ' ') -like 'wm size*') { '' } }
$script:vy = 0; $script:calls = @(); Tap 'f.ult'; "OS3=$(@($script:calls | Where-Object { $_ -like 'input tap*' }) -join ';')"
'@, $utf8)
$wk = Join-Path $tmp 'android-b'; New-Item -ItemType Directory -Force $wk | Out-Null
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs3 -Adapter (Join-Path $checks 'targets/android.ps1') -Work $wk 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.53.6 item 5a: memória lida com a unidade (GiB, MiB, MB, sem unidade = MB)' $r 0 @('MB1=2560\b', 'MB2=1500\b', 'MB3=512\b', 'MB4=800\b', 'MB5=\[\]')
Check 'v3.53.6 item 5a: memória acima de maxMemoryMB reprova o pré-voo; abaixo passa; saída sem número não reprova' $r 0 @('MEM1=o emulador está com 3584 MB de memória \(limite 3072 MB', 'MEM2=\[\]', 'MEM3=\[\]', 'memoryCmd não devolveu a memória')
Check 'v3.53.6 item 5b: reinício só no 1º accept da Task, com repair; freshStart false, -NoRepair e AVD local não reiniciam' $r 0 @('FS1=True', 'FS2=False', 'FS3=False', 'FS4=False', 'FS5=False')
Check 'v3.53.6 item 7: APK mais velho que o código do módulo é recusado (o teste não conta); fora de build/outputs/apk, só a nota' $r 0 @('AP1=False\|\r?\n', 'AP2=True\|A\.kt\|assembleDebug', 'AP3=False\|idade do APK não conferida: o módulo não se infere')
Check 'v3.57.1 item 4: app híbrido — targets.android.apk com máscara acha o APK mais novo de source/dist (verify e accept); apkSources compara com o código web, sem o .spec; sem apkSources, a nota pede a declaração' $r 0 @('AP4=app-T-002-debug\.apk', 'AP5=False\|\r?\n', 'AP6=True\|tela\.ts\|o build que gera o APK', 'AP7=app-T-002-debug\.apk', 'AP8=False\|.*declare em targets\.android\.apkSources')
Check 'v3.62.0: o id é só o resource-id (o content-desc não acha mais); WebView sem nenhum id do app = app híbrido, com id do app ou sem WebView não' $r 0 @('FD1=\[\]\|FD2=B9\|FD3=\[\]', 'HY1=True\|HY2=False\|HY3=False')
Check 'v3.62.0: localizador CDP — pid e socket da WebView, forward tcp:0 com a porta devolvida, mesmo pid não refaz, pid novo refaz, limpeza só dos forwards da WebView deste aparelho' $r 0 @('CD1=4242\|webview_devtools_remote_4242\|\[\]', 'CD2=38123\|4242', 'CD3=shell pidof br\.x\r?\n', 'CD3b=forward --remove tcp:38123;forward tcp:0 localabstract:webview_devtools_remote_5353\|5353', 'CD4=1\|forward --remove tcp:38123\r?\n')
Check 'v3.62.0: configuração do cdp com padrões (locator sem caixa; v3.65.6: readyExpr padrão = DOM lido), sem socket = CONFIGURAÇÃO (depuração da WebView), app fechado = falha do passo' $r 0 @("CD5=cdp\|\^x\|30\|\.a,\.b\|document\.readyState !== 'loading'\|60", 'CD6=uiautomator', 'CD7=CONFIGURAÇÃO: o APK não liga a depuração da WebView.*webview_devtools_remote_5151.*webContentsDebuggingEnabled', 'CD8=o app br\.x não está rodando')
Check 'v3.62.0: type no uiautomator substitui o valor (MOVE_END, DEL × 3, texto) e recusa fora do ASCII' $r 0 @('TY1=tap f\.campo;shell input keyevent 123;shell input keyevent 67 67 67;shell input text novo%svalor;shell input keyevent 111', 'TY2=o uiautomator não digita fora do ASCII')
Check 'v3.65.13: no uiautomator, o centro fora da tela não é alcançado — rola a tela até a faixa voltar, depois a faixa de lado, e toca dentro da tela; sem rolagem que traga, falha dizendo que existe e o contorno, sem tocar; sem wm size, vale a árvore' $r 0 @('OS1=2\|input swipe 360 600 360 1250 800;input swipe 810 240 270 240 500\|input tap 560 240', 'OS2=f\.ult existe, mas a rolagem não o trouxe à tela — .*volte ao estado inicial da tela.*\|0 toques', 'OS3=input tap 1100 -160')
Check 'v3.58.4: liberação do emulador — serial de rede e projeto sem reparo declarado não se liberam; repair ou avd, sim; a porta do console vem do serial (padrão 5554)' $r 0 @('RB1=emulador em container \(serial de rede localhost:5555\)', 'RB2=sem targets\.android\.repair nem avd', 'RB3=\[\]', 'RB4=\[\]', 'PT1=5556', 'PT2=5554')
Check 'v3.58.4: emulador ligado há menos de freshStartMinutes (padrão 30) conta como reiniciado; uptime pelo /proc/uptime, sem resposta = desconhecido; nada na porta = nada desligado' $r 0 @('FM1=30\|FM2=10', 'UP1=12\b', 'UP2=\[\]', 'SE1=False\|nenhum emulador local na porta 5554', 'FS6=True')
Check 'v3.57.2 item 19: o accept instala por cima sem desinstalar (a base fica); com assinatura diferente, desinstala, reinstala e avisa que a base foi apagada' $r 0 @('IN1=\[\]\|install -r\|NOTE=\[\]', 'IN2=\[\]\|install -r;uninstall br\.x;install -r\|NOTE=\[o APK não instalava por cima \(INSTALL_FAILED_UPDATE_INCOMPATIBLE\).*base do app no aparelho foi apagada\]')

# 19. v3.53.6 (sprint 5 do garden) — plano grande vai à divisão, cartão com os passos que faltam, prova no alvo pendente.
# 19a. item 1: plano acima de 30 KB no disco (a sessão nem gravou a coluna Plano) → o next divide a Task, com o plano de base.
$p = Join-Path $tmp 'plano-grande'; New-Project $p
$bigPlan = "# Plano de Implementação — T-041a Variante`n`n## 4. Passos`n`n### Bloco 1 — modelo`n`n### Passo 1 — x`n" + ('x' * 32000) + "`n`n### Bloco 2 — tela`n"
Put $p '.team-project/sprints/1/plan/T-041a-x.md' $bigPlan
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.6 item 1: plano de 31 KB (sem ficha) → dividir a Task com os blocos do plano como base, sem plano novo nem corte' $r 0 @('dividir a T-041a — o plano dela tem 3\d[\d,.]* KB \(teto 30 KB, regra 22\)', '`\.team-project/sprints/1/plan/T-041a-x\.md`', 'blocos — ou grupos de passos — desse plano como base', 'não o reescreva nem o corte', 'Divida-a em T-041b, T-041c', 'não tem ficha no breakdown', 'troca a linha da T-041a no Sprint Backlog', 'o plano grande fica no disco como base')
Put $p '.team-project/architect/breakdown/S1.md' $bdText
Put $p 'src/a.ts' "export const a = 1`nexport const b = 2`nexport const c = 3`n"; Put $p 'docs/sdd/03-architecture.md' "# Arquitetura`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.6 item 1: com ficha, cada ficha nova leva **Base:** com o plano grande e os blocos que herda' $r 0 @('dividir a T-041a — o plano dela tem', 'No próprio \.team-project/architect/breakdown/S1\.md', '\*\*Base:\*\* `\.team-project/sprints/1/plan/T-041a-x\.md`')
Put $p '.team-project/architect/breakdown/S1.md' (([System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/breakdown/S1.md'), $utf8)) -replace '(\*\*Arquivos previstos:\*\* 2)', "`$1`n**Base:** ``.team-project/sprints/1/plan/T-041a-x.md`` — Bloco 1")
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/plan/T-041a-x.md') -Force
# v3.75.0: com run.splitPlanCopy false, o caminho de antes (o Arquiteto escreve o plano com o pai como referência).
Put $p '.team-project/guards.json' '{ "run": { "splitPlanCopy": false } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.6 item 1: Task nova com **Base:** na ficha → o Arquiteto do plano reaproveita o trecho do plano de origem (v3.75.0: com splitPlanCopy false)' $r 0 @('plano da T-041a \(História H-014\) pela ficha', 'A ficha tem \*\*Base:\*\* `\.team-project/sprints/1/plan/T-041a-x\.md`', 'reaproveite os blocos e passos', 'Escreva o Plano de Implementação da T-041a')
Remove-Item -LiteralPath (Join-Path $p '.team-project/guards.json') -Force

# v3.75.0 (Entrega B): a **Base:** com os passos que a Task herda — o next grava o plano filho a partir do pai e o Arquiteto
# só o ajusta; a regra 40 reprova o filho com <<ajustar; a Base: fora da forma volta ao Arquiteto curto.
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.75.0 D-1: **Base:** "Bloco 1" com o plano pai ausente → corrigir a linha Base: da ficha (Arquiteto curto), sem plano' $r 0 @('corrigir a linha \*\*Base:\*\* da ficha da T-041a antes do plano — a \*\*Base:\*\* aponta `\.team-project/sprints/1/plan/T-041a-x\.md`, que não existe', 'passos 1, 2, 3, 5 \(ou blocos 1-2\)', '^(?![\s\S]*Escreva o Plano)')
$bdB = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/breakdown/S1.md'), $utf8)
Put $p '.team-project/architect/breakdown/S1.md' ($bdB -replace '\*\*Base:\*\* [^\r\n]*', '**Base:** `.team-project/sprints/1/plan/T-041-pai.md` — os blocos do começo')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.75.0 D-1: **Base:** sem os números na forma lida → corrigir a ficha' $r 0 @('corrigir a linha \*\*Base:\*\* da ficha da T-041a antes do plano — item fora da forma na \*\*Base:\*\*: .do começo.')
$paiB = "# Plano de Implementação — T-041 Exportar`n`n**História:** H-014 · **Estimativa:** 3 · **Trilha:** plena`n**Cenários:** SC-001, SC-002`n**Arquivos tocados:** ``src/a.ts```n``src/b.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 1. Objetivo e fora de escopo`nExportar o CSV e o PDF.`n`n## 2a. Reuse and patterns`n- none: só muda o que existe`n`n## 4. Passos, em ordem de execução`n`n### Passo 1 — modelo`n- **Arquivo:** ``src/a.ts```nPASSO-UM`n`n### Passo 2 — pdf`n- **Arquivo:** ``src/b.ts```nPASSO-DOIS`n`n### Passo 3 — csv`n- **Arquivo:** ``src/a.ts```nPASSO-TRES`n`n## 6. Testes`n- ``tests/a.spec.ts```n`n### Premissas`n- P1 · x · medido: y`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n"
Put $p '.team-project/sprints/1/plan/T-041-pai.md' $paiB
Put $p '.team-project/architect/breakdown/S1.md' ($bdB -replace '\*\*Base:\*\* [^\r\n]*', '**Base:** `.team-project/sprints/1/plan/T-041-pai.md` — passos 1, 3')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$chB = @(Get-ChildItem -LiteralPath (Join-Path $p '.team-project/sprints/1/plan') -Filter 'T-041a-*.md' -ErrorAction SilentlyContinue)
$chT = if ($chB.Count) { [System.IO.File]::ReadAllText($chB[0].FullName, $utf8) } else { '(sem plano filho)' }
Check 'v3.75.0 D-2: **Base:** passos 1, 3 → o next grava o plano filho (passos renumerados, com a origem e as marcas) e pede só o ajuste' @{ Code = $r.Code; Out = $r.Out + "`n=====`n" + $chT } 0 @('plano filho: \.team-project/sprints/1/plan/T-041a-variante\.md gravado de \.team-project/sprints/1/plan/T-041-pai\.md \(passos 1, 3\)', 'Ajuste o Plano de Implementação da T-041a', 'Em cada marca <<ajustar', 'Não reescreva o que segue valendo', '^(?![\s\S]*Escreva o Plano)', '(?m)^# Plano de Implementação — T-041a Variante', '(?s)### Passo 1 — modelo\r?\n\(passo 1 do plano pai\)\r?\n[^#]*PASSO-UM', '(?s)### Passo 2 — csv\r?\n\(passo 3 do plano pai\)\r?\n[^#]*PASSO-TRES', '^(?![\s\S]*PASSO-DOIS)', '(?m)^## 1\. Objetivo[^\r\n]*\r?\n<<ajustar: tire o que é só da outra Task>>', '(?m)^### Premissas\r?\n<<ajustar', '<<ajustar: Arquivos tocados, Cenários, Estimativa')
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-041a-variante.md', '-Root', $p)
Check 'v3.75.0 regra 40: o plano filho sem ajuste reprova pelas marcas <<ajustar' $r 1 @('\| marcas \| falhou \| [45] marca\(s\) <<ajustar/<<preencher pendente\(s\) \(l\. \d+')
Put $p '.team-project/sprints/1/plan/T-041a-variante.md' (([System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/plan/T-041a-variante.md'), $utf8)) -replace '(?m)^[^\r\n]*<<ajustar[^\r\n]*\r?\n', '')
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-041a-variante.md', '-Root', $p)
Check 'v3.75.0 regra 40: sem as marcas, a linha marcas passa' @{ Code = 0; Out = $r.Out } 0 @('\| marcas \| ok \| nenhuma marca pendente')
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/plan/T-041a-variante.md') -Force
# Blocos e o neto: o filho grande sai do filho pela mesma função (a Base: aponta o filho).
$qpB = Join-Path $tmp 'v3750-child.ps1'
[System.IO.File]::WriteAllText($qpB, @'
param([string]$Checks)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1')
$pai = "# Plano de Implementação — T-050 Grande`n`n**Arquivos tocados:** ``a.ts```n`n## 4. Passos`n`nintro`n`n### Bloco 1 — modelo`n**Pronto do bloco:** x`n#### Passo 1.1 — a`nB1`n`n### Bloco 2 — tela`n#### Passo 2.1 — b`nB2`n`n### Bloco 3 — api`n#### Passo 3.1 — c`nB3`n`n## 6. Testes`n- t`n"
$rb = Get-FichaBaseRef '**Base:** `plan/T-050-g.md` — blocos 2-3'
$c = New-ChildPlan $pai $rb 'T-050b' 'Tela e api' 'plan/T-050-g.md'
'KIND=' + $rb.Kind + ' NUMS=' + ($rb.Nums -join ',')
$c.Text
$neto = New-ChildPlan $c.Text (Get-FichaBaseRef '**Base:** `plan/T-050b-x.md` — blocos 2') 'T-050c' 'Api' 'plan/T-050b-x.md'
'=====NETO'
$neto.Text
'ERR=' + (New-ChildPlan $pai (Get-FichaBaseRef '**Base:** `p.md` — passos 7') 'T-050d' 'x' 'p.md').Error
'FORMA=' + (Get-FichaBaseRef '**Base:** `p.md` — passos 1 e 2').Error
'FAIXA=' + ((Get-FichaBaseRef '**Base:** `p.md` — passos 1-3, 5').Nums -join ',')
'@, (New-Object System.Text.UTF8Encoding($true)))
$oB = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpB -Checks $checks 2>&1 | Out-String
Check 'v3.75.0 New-ChildPlan: blocos 2-3 renumerados 1 e 2 com a origem; o neto sai do filho (bloco 2 do filho = bloco 3 do pai); número que não existe e forma errada dão o erro; faixa 1-3, 5' @{ Code = 0; Out = $oB } 0 @('KIND=blocos NUMS=2,3', '(?s)### Bloco 1 — tela\r?\n\(bloco 2 do plano pai\)\r?\n#### Passo 2\.1 — b\r?\nB2', '(?s)### Bloco 2 — api\r?\n\(bloco 3 do plano pai\)', '(?s)=====NETO.*# Plano de Implementação — T-050c Api.*### Bloco 1 — api\r?\n\(bloco 2 do plano pai\)[^=]*B3', '^(?![\s\S]*=====NETO[\s\S]*B2)', 'ERR=passos 7 não existe\(m\) na §4 de p\.md', 'FORMA=item fora da forma na \*\*Base:\*\*: .1 e 2.', 'FAIXA=1,2,3,5')
# 18a2. v3.76.0 (plano-lote-de-planos.md, Entrega A): as fichas que leem o mesmo código são planejadas juntas, num grupo do
# Arquiteto, com o teto pelo contexto estimado; a dependência vem antes; Base:, teto e max 1 seguem o caminho de antes.
$gp = Join-Path $tmp 'grupo-planos'; New-Project $gp
$sbG = Join-Path $gp '.team-project/sprints/1/sprint-backlog.md'; $sbT = [System.IO.File]::ReadAllText($sbG, $utf8)
$rowA = ([regex]::Match($sbT, '(?m)^\|[^\r\n]*T-041a \| Variante[^\r\n]*')).Value
$rowN = { param($id, $title, $dep) (($rowA -replace 'T-041a', $id) -replace '\| Variante \|', "| $title |") -replace '\| dev \| T-041 \|', "| dev | $dep |" }
$sbT = $sbT.Replace($rowA, ($rowA + "`n" + (& $rowN 'T-042' 'Segunda' 'T-043') + "`n" + (& $rowN 'T-043' 'Terceira' '—') + "`n" + (& $rowN 'T-044' 'Distinta' '—')))
Put $gp '.team-project/sprints/1/sprint-backlog.md' $sbT
$fG = { param($id, $title, $read, $extra) "### Ficha $id — $title`n**Código a ler:**`n- ``$read`` — trecho`n`n**Fontes:** ``docs/sdd/03-architecture.md`` §4`n**Nomes comuns:** ``export_job```n**Arquivos previstos:** 2$extra`n`n" }
$bdG = "# Quebra — Sprint 1`n`n## H-014 Exportar`n`n### Decisões comuns — H-014`n- ``export_job`` — tabela dos pedidos`n`n" + (& $fG 'T-041a' 'Variante' 'src/a.ts:1-40' '') + (& $fG 'T-042' 'Segunda' 'src/a.ts:1-40' '') + (& $fG 'T-043' 'Terceira' 'src/a.ts:1-40' '') + ((& $fG 'T-044' 'Distinta' 'src/b.ts:1-140' '').Replace('`docs/sdd/03-architecture.md` §4', '`docs/sdd/05-api.md` §1'))
Put $gp '.team-project/architect/breakdown/S1.md' $bdG
Put $gp 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n"); Put $gp 'src/b.ts' ((1..150 | ForEach-Object { "export const w$_ = $_" }) -join "`n")
Put $gp 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 4. Camadas`nCAMADA`n"; Put $gp 'docs/sdd/05-api.md' "# API`n`n## 1. Rotas`nROTA`n"
$gcard = Join-Path $gp '.team-project/sprints/1/handoff/T-041a-grupo.md'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gp)
$gct = if (Test-Path -LiteralPath $gcard) { [System.IO.File]::ReadAllText($gcard, $utf8) } else { 'sem grupo' }
Check 'v3.76.0: três fichas que leem src/a.ts:1-40 → um grupo do Arquiteto, a dependência antes (T-043 antes de T-042); a distinta fica de fora' @{ Code = $r.Code; Out = $r.Out + "`nTRECHOS-A=" + ([regex]::Matches($gct, '### `src/a\.ts`')).Count + "`n" + $gct } 0 @('planos de T-041a, T-043, T-042 \(História H-014\) num grupo do Arquiteto: as fichas leem o mesmo código', 'Escreva os Planos de Implementação de T-041a — Variante; T-043 — Terceira; T-042 — Segunda, um arquivo por Task', 'handoff/T-041a-grupo\.md e o \.team-project/architect/context\.md', 'a leitura é comum, as decisões não', 'faltam T-044', 'TRECHOS-A=1\b', '## T-041a — Variante', '## T-043 — Terceira', '## T-042 — Segunda', '### Decisões comuns — H-014', 'Leitura comum: .*`src/a\.ts:1-40`', '## Guia de escrita do plano', '^(?![\s\S]*## T-044)(?![\s\S]*w141 = 141)')
# o teto pelo contexto: base 80 mil + leitura + 4 mil por plano — com 95 mil cabem só dois
Put $gp '.team-project/guards.json' '{ "run": { "planGroup": { "context": 95000 } } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gp)
Check 'v3.76.0: run.planGroup.context 95000 → o grupo para no teto (2 Tasks)' $r 0 @('planos de T-041a, T-043 \(História H-014\) num grupo', 'faltam T-042, T-044')
Put $gp '.team-project/guards.json' '{ "run": { "planGroup": { "max": 1 } } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gp)
Check 'v3.76.0: run.planGroup.max 1 → um Arquiteto por Task, como antes' $r 0 @('plano da T-041a \(História H-014\) pela ficha, um Arquiteto por Task', '^(?![\s\S]*num grupo do Arquiteto)')
Remove-Item -LiteralPath (Join-Path $gp '.team-project/guards.json') -Force
# a Task com **Base:** fica de fora (o plano filho é dela); a Task acima do teto de arquivos também (vai à divisão)
Put $gp '.team-project/architect/breakdown/S1.md' ($bdG.Replace("### Ficha T-042 — Segunda`n**Código a ler:**", "### Ficha T-042 — Segunda`n**Base:** ``.team-project/sprints/1/plan/T-040-pai.md`` — passos 1`n**Código a ler:**"))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gp)
Check 'v3.76.0: a Task com **Base:** fica fora do grupo' $r 0 @('planos de T-041a, T-043 \(História H-014\) num grupo', '^(?![\s\S]*T-042 — Segunda, um arquivo)')
Put $gp '.team-project/architect/breakdown/S1.md' $bdG
# grupo cortado: a T-041a já tem plano — o next agrupa de novo o que ficou sem plano
Put $gp '.team-project/sprints/1/plan/T-041a-x.md' "# Plano de Implementação — T-041a Variante`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gp)
Check 'v3.76.0: grupo que parou no meio → o next agrupa as Tasks que ficaram sem plano' $r 0 @('planos de T-043, T-042 \(História H-014\) num grupo', '^(?![\s\S]*T-041a — Variante;)')
# v3.76.0: a ficha num arquivo da quebra S<n>-<parte>.md vale (garden S9: as 70 fichas dos débitos estavam em S9-debitos.md)
$gq = Join-Path $tmp 'grupo-parte'; New-Project $gq
Put $gq '.team-project/architect/breakdown/S1.md' "# Quebra — Sprint 1`n`n## H-020 Outra`n`nnada aqui`n"
Put $gq '.team-project/architect/breakdown/S1-debitos.md' $bdText
Put $gq 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n"); Put $gq 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 4. Camadas`nX`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gq)
Check 'v3.76.0: ficha em breakdown/S1-debitos.md é ficha — o next segue por ela, sem pedir as fichas' $r 0 @('plano da T-041a \(História H-014\) pela ficha', '^(?![\s\S]*fichas que faltam)')
Put $gq 'src/a.ts' "x`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gq)
Check 'v3.76.0: a correção da ficha aponta o arquivo onde ela está' $r 0 @('Na ficha da T-041a em \.team-project/architect/breakdown/S1-debitos\.md, corrija')
# fallback sem ficha (as fichas não vieram na 2ª vez): o grupo tem o teto da conta de contexto, não a História inteira
$gn = Join-Path $tmp 'grupo-sem-ficha'; New-Project $gn
$sbN = [System.IO.File]::ReadAllText((Join-Path $gn '.team-project/sprints/1/sprint-backlog.md'), $utf8)
$rowB = ([regex]::Match($sbN, '(?m)^\|[^\r\n]*T-041a \| Variante[^\r\n]*')).Value
Put $gn '.team-project/sprints/1/sprint-backlog.md' $sbN.Replace($rowB, ($rowB + "`n" + ($rowB -replace 'T-041a', 'T-045') + "`n" + ($rowB -replace 'T-041a', 'T-046')))
$null = Invoke-Check 'run.ps1' @('next', '-Root', $gn)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gn)
Check 'v3.76.0: sem ficha na 2ª volta → o grupo pelo teto (2 de 3), não as 3 numa instância' $r 0 @('planos da História H-014 numa instância do Arquiteto \(regra 25\): 2 de 3, pelo teto do grupo', 'Escreva os Planos de Implementação de T-041a, T-045 \(História H-014\)', 'faltam T-046')
Put $gn '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"; Put $gn '.team-project/sprints/1/plan/T-045-x.md' "# Plano`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $gn)
Check 'v3.76.0: o grupo seguinte do mesmo fallback não pede as fichas de novo' $r 0 @('Escreva os Planos de Implementação de T-046 \(História H-014\)', '^(?![\s\S]*fichas que faltam)')

# 18a3. v3.77.0 (plano-lote-de-planos.md, Entrega B): a mesma receita em vários arquivos é uma Task só — a **Série:** com
# critério por comando conta 1 no teto de 6; sem critério conta arquivo por arquivo; acima de quality.seriesMax, divide.
$ps = Join-Path $tmp 'serie'; New-Project $ps
Put $ps 'src/a.ts' ((1..60 | ForEach-Object { "export const v$_ = $_" }) -join "`n"); Put $ps 'docs/sdd/03-architecture.md' "# Arquitetura`n`n## 4. Camadas`nX`n"
$serOk = "**Arquivos previstos:** 26`n**Série:** migração movida para versoes/vNN.ts, corpo igual — src/migracoes.ts → src/versoes/v01..v24.ts (24) · critério: ``npm run test:migracoes``"
Put $ps '.team-project/architect/breakdown/S1.md' ($bdText.Replace('**Arquivos previstos:** 2', $serOk))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $ps)
Check 'v3.77.0: ficha com série de 24 e 2 arquivos fora → 3 unidades, não divide; o plano segue pela ficha' $r 0 @('plano da T-041a \(História H-014\) pela ficha', '^(?![\s\S]*dividir a T-041a)')
Put $ps '.team-project/architect/breakdown/S1.md' ($bdText.Replace('**Arquivos previstos:** 2', $serOk.Replace(' · critério: `npm run test:migracoes`', '')))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $ps)
Check 'v3.77.0: série sem critério por comando não é série → conta os 26 arquivos e divide, dizendo o que falta' $r 0 @('dividir a T-041a antes do plano — a ficha prevê 26 arquivos \(máximo 6\)', 'A \*\*Série:\*\* sem o critério \(critério: `<comando>`\) não conta como série', 'a \*\*Série:\*\* com critério conta 1')
Put $ps '.team-project/architect/breakdown/S1.md' ($bdText.Replace('**Arquivos previstos:** 2', $serOk.Replace('(24)', '(40)').Replace('previstos:** 26', 'previstos:** 42')))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $ps)
Check 'v3.77.0: série de 40 acima de quality.seriesMax (30) → divide a série ou vira Comando implicado' $r 0 @("dividir a T-041a antes do plano — a série 'migração movida para versoes/vNN\.ts, corpo igual' tem 40 arquivos \(máximo 30 por série, quality\.seriesMax\)", 'Divida a série em duas Tasks', '\*\*Comandos implicados:\*\* \(o script que aplica a receita')
Put $ps '.team-project/guards.json' '{ "quality": { "seriesMax": 50 } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $ps)
Check 'v3.77.0: quality.seriesMax 50 → a série de 40 cabe, não divide' $r 0 @('plano da T-041a \(História H-014\) pela ficha', '^(?![\s\S]*dividir a T-041a)')
Remove-Item -LiteralPath (Join-Path $ps '.team-project/guards.json') -Force
# regra 41 no plan.ps1: a série volta no plano com a receita, o critério por comando e a lista fechada inteira (R7)
Put $ps '.team-project/architect/breakdown/S1.md' ($bdText.Replace('**Arquivos previstos:** 2', $serOk))
$plS = '.team-project/sprints/1/plan/T-041a-x.md'
$sTail = "**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos protegidos:** nenhum`n`n## 6. Testes`nsem prova: x`n"
$sList = { param($k) "**Arquivos tocados:** ``src/migracoes.ts```n``src/a.ts```n" + ((1..$k | ForEach-Object { '`src/versoes/v{0:00}.ts`' -f $_ }) -join "`n") + "`n`n" }
$sHead = "# Plano de Implementação — T-041a Variante`n**Li além da ficha:** nenhum`n"
Put $ps $plS ($sHead + (& $sList 24) + $sTail)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plS, '-Root', $ps)
Check 'v3.77.0 regra 41: a ficha tem série e o plano não → reprova na linha série' $r 1 @('\| série \| falhou \| a ficha declara 1 série\(s\) e o plano traz 0')
Put $ps $plS ($sHead + "**Série:** migração movida, corpo igual — src/versoes/v01..v24.ts (24)`n" + (& $sList 24) + $sTail)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plS, '-Root', $ps)
Check 'v3.77.0 regra 41: **Série:** do plano sem critério por comando → reprova' $r 1 @('\| série \| falhou \| 1 \*\*Série:\*\* sem o critério de pronto por comando')
Put $ps $plS ($sHead + "**Série:** migração movida, corpo igual — src/versoes/v01..v24.ts (24) · critério: ``npm run test:migracoes```n" + (& $sList 5) + $sTail)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plS, '-Root', $ps)
Check 'v3.77.0 regra 41: a série não dispensa a lista fechada (R7) → lista com 7 arquivos para série de 24 reprova' $r 1 @('\| série \| falhou \| a lista fechada tem 7 arquivo\(s\) e a série da ficha, 24')
Put $ps $plS ($sHead + "**Série:** migração movida, corpo igual — src/versoes/v01..v24.ts (24) · critério: ``npm run test:migracoes```n" + (& $sList 24) + $sTail)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plS, '-Root', $ps)
Check 'v3.77.0 regra 41: série com receita, critério e a lista inteira → ok' @{ Code = 0; Out = $r.Out } 0 @('\| série \| ok \| 1 série\(s\) com receita e critério por comando; 24 arquivo\(s\) da série na lista fechada')

# 18a4. v3.77.1 (garden S9, 14/12: 108 partes em "Sendo planejadas", 98 com o plano já escrito; a coluna Plano dizia "a escrever"):
# o 🟦 se divide pelo arquivo do plano no quadro, no Resumo e no /team-status; o next grava o link do plano que existe.
$pq = Join-Path $tmp 'plano-pronto'; New-Project $pq
$pqB = Join-Path $pq '.team-project/sprints/1/sprint-backlog.md'
$pqT = [System.IO.File]::ReadAllText($pqB, $utf8)
$pqT = $pqT.Replace("| $($e.todo) T-041a | Variante | 1 | dev | T-041 | [``plan/T-041a-x.md``](plan/) |", "| $($e.plan) T-041a | Variante | 1 | dev | T-041 | a escrever (Arquiteto) |")
$pqT = $pqT.Replace("| nenhum aplicável — refatoração interna | teste |", "| nenhum aplicável — refatoração interna | teste |`n| $($e.plan) T-041b | Outra variante | 1 | dev | T-041a | a escrever (Arquiteto) | [``evidence/T-041b.md``](evidence/) | nenhum aplicável — refatoração interna | teste |")
Put $pq '.team-project/sprints/1/sprint-backlog.md' $pqT
Put $pq '.team-project/sprints/1/plan/T-041a-x.md' "# Plano de Implementação — T-041a Variante`n"
$null = Invoke-Check 'kanban.ps1' @('-Sprint', '1', '-Init', '-Opened', '2026-09-01', '-Root', $pq)
$r = Invoke-Check 'kanban.ps1' @('-Root', $pq)
Check 'v3.77.1: o quadro divide o 🟦 pelo arquivo do plano — com plano pronto (T-041a) e sendo planejadas (T-041b)' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText((Join-Path $pq '.team-project/sprints/1/kanban.md'), $utf8) } 0 @("\*\*$($e.plan) Com plano pronto \(1\)\*\*\r?\n- [^\r\n]*\(T-041a\)", "\*\*$($e.plan) Sendo planejadas \(1\)\*\*\r?\n- [^\r\n]*\(T-041b\)")
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Root', $pq)
Check 'v3.77.1: o /team-status também divide o 🟦' $r 0 @("$($e.plan) Com plano pronto \(1\)\r?\n\s+· [^\r\n]*\(T-041a\)", "$($e.plan) Sendo planejadas \(1\)\r?\n\s+· [^\r\n]*\(T-041b\)")
$r = Invoke-Check 'team-view.ps1' @('-View', 'status', '-Detail', '-Root', $pq)
Check 'v3.77.1: o /team-status detalhe conta quantas 🟦 têm plano' $r 0 @("$($e.plan) 2 \(1 com plano\)")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pq)
$pqRow = @(([System.IO.File]::ReadAllText($pqB, $utf8) -split "`r?`n") | Where-Object { $_ -match 'T-041[ab] \|' }) -join "`n"
Check 'v3.77.1: o next grava na coluna Plano o link do plano que existe e deixa a Task sem plano como estava' @{ Code = 0; Out = $r.Out + "`n" + $pqRow } 0 @('quadro: link do plano gravado na coluna Plano — T-041a \(v3\.77\.1\)', 'T-041a \| Variante \| 1 \| dev \| T-041 \| \[`plan/T-041a-x\.md`\]\(plan/T-041a-x\.md\) \|', 'T-041b \| Outra variante \| 1 \| dev \| T-041a \| a escrever \(Arquiteto\) \|')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pq)
Check 'v3.77.1: com o link já na coluna, o next não regrava' @{ Code = 0; Out = $r.Out } 0 @('^(?![\s\S]*link do plano gravado)')

# 18b. item 1, plano externo: o plano devolvido acima de 30 KB vai à divisão, não a um pacote de correção.
$xg = Join-Path $tmp 'externo-grande'; New-Project $xg
Put $xg '.team-project/architect/breakdown/S1.md' $bdText
Put $xg 'src/a.ts' "export const a = 1`nexport const b = 2`nexport const c = 3`n"; Put $xg 'docs/sdd/03-architecture.md' "# Arquitetura`n"
Put $xg '.team-project/guards.json' '{ "run": { "planner": "external", "tasks": [] } }'
$null = Invoke-Check 'run.ps1' @('next', '-Root', $xg)
Put $xg '.team-project/sprints/1/pack/in/T-041a-plan.md' ($xgood + "`n## 4. Passos`n`n### Bloco 1 — x`n" + ('y' * 32000))
$r = Invoke-Check 'run.ps1' @('next', '-Root', $xg)
$xgpk = Join-Path $xg '.team-project/sprints/1/pack'
Check 'v3.53.6 item 1: plano externo de 31 KB → reprovado por tamanho, sem pacote de correção; a Task vai à divisão com pack/review/ de base' @{ Code = $r.Code; Out = $r.Out + "`nfix1=" + (Test-Path -LiteralPath (Join-Path $xgpk 'out/H-014-fix1.zip')) } 0 @('T-041a reprovado por tamanho \(3\d[\d,.]* KB, teto 30 KB\) — não volta em pacote de correção', 'dividir a T-041a — o plano dela tem', '`\.team-project/sprints/1/pack/review/T-041a-plan\.md`', 'fix1=False')

# 18c. item 2: cartão de retomada com os passos que faltam (do "Parei no passo" em diante) e o que já está provado.
$p = Join-Path $tmp 'retomada'; New-Project $p
$rpl = "# Plano de Implementação — T-041 Endpoint`n`n**Arquivos tocados:** ``src/a.ts```n`n## 4. Passos, em ordem de execução`n`n### Passo 1 — modelo`n- **Arquivo:** src/m.ts PASSO-UM`n`n### Passo 2 — serviço`n- **Arquivo:** src/s.ts PASSO-DOIS`n`n### Passo 3 — rota`n- **Arquivo:** src/r.ts PASSO-TRES`n`n## 6. Testes`n| a | b |`n"
Put $p '.team-project/sprints/1/plan/T-041-export.md' $rpl
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041 — instância 1`n`n### Parei no passo`npasso 2 de 3 — falta o teste do serviço; emulador ligado`n- provado: verify focused verde (12 testes)`n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n"
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
$ct = if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }
Check 'v3.53.6 item 2: cartão com os passos do ponto em diante, o já provado, e sem mandar reabrir o plano' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'PASSO-UM') { "`nPASSO1-VAZOU" } else { '' }) + $(if ($ct -match '## 6\.') { "`nSEC6-VAZOU" } else { '' }) } 0 @('Retomada do passo 2', 'não reabra o plano inteiro', '## Já provado — ponto de retomada', 'verify focused verde \(12 testes\)', '## Passos que faltam — do plano, passo 2 em diante', '### Passo 2 — serviço', 'PASSO-DOIS', '### Passo 3 — rota', '^(?![\s\S]*PASSO1-VAZOU)', '^(?![\s\S]*SEC6-VAZOU)')
Put $p '.team-project/sprints/1/plan/T-041-export.md' ($rpl.Replace('PASSO-DOIS', ("linha longa do passo dois`n" * 600)))
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.53.6 item 2: passos acima de 8 KB → cortados numa linha, com o ponteiro para o resto no plano' @{ Code = $r.Code; Out = $ct + "`nKB=" + [int]((Get-Item -LiteralPath $card).Length / 1024) } 0 @('cortado em 8 KB: o resto em `sprints/1/plan/T-041-export\.md` §4, a partir de .Passo 3 — rota.', 'KB=(8|9|10|11)\b')
Put $p '.team-project/sprints/1/plan/T-041-export.md' "# Plano`n`n## 4. Passos`n`n### Bloco 1 — a`n`n#### Passo 1 — a1`nBLOCO-UM`n`n### Bloco 2 — b`n`n#### Passo 1 — b1`nBLOCO-DOIS-P1`n`n#### Passo 2 — b2`nBLOCO-DOIS-P2`n"
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega`n`n### Parei no passo`nbloco 2, passo 1 de 2 — teto (G23)`n"
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.53.6 item 2: plano em blocos — o passo é procurado no bloco do ponto de parada' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'BLOCO-UM') { "`nBLOCO1-VAZOU" } else { '' }) } 0 @('passo 1 em diante \(Bloco 2\)', 'BLOCO-DOIS-P1', 'BLOCO-DOIS-P2', '^(?![\s\S]*BLOCO1-VAZOU)')
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega`n`n### Parei no passo`n2 de 2 — repositório compila, todos os testes passam`n"
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.53.6 item 2: entrega terminada ("2 de 2") não vira retomada — o cartão segue o de sempre' @{ Code = $r.Code; Out = $ct } 0 @('Leia: este cartão, o cabeçalho e a §6', '^(?![\s\S]*Passos que faltam)')

# 18d. item 9: "nenhum aplicável" por alvo fora do ar não fecha; a Task vai a 🔴 com a prova pendente e o next a reabre.
$p = Join-Path $tmp 'prova-pendente'; New-Project $p
$psb = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $psb 'SC-014 (novo)' 'nenhum aplicável — emulador fora do ar no dia'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.53.6 item 9a: "nenhum aplicável — emulador fora do ar" → R30 e R7-aceite falham, não fecha (exit 1), com a rota do bloqueio' $r 1 @('\| R30 \| falhou.*alvo indisponível.*mark\.ps1 -Task T-041 -To blocked -Reason', '\| R7-aceite \| falhou', 'Não fecha')
Edit-File $psb 'nenhum aplicável — emulador fora do ar no dia' 'SC-014 (novo)'
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'qa', '-Reason', 'x', '-Root', $p)
Check 'v3.53.6 item 9b: -Reason só com -To blocked (exit 2)' $r 2 @('só vale com -To blocked')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'prova no alvo pendente — o site não responde', '-Root', $p)
Check 'v3.53.6 item 9b: mark -To blocked -Reason grava a linha em Bloqueios, com degrau nomeado' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($psb, $utf8) } 0 @('T-041a ⬜ → 🔴', 'Bloqueios: linha 2 em sprint-backlog\.md', '\| 2 \| T-041a \| prova no alvo pendente — o site não responde \| Arquiteto \(degrau 1\) desde \d{4}-\d\d-\d\d · causa environment · v\d+\.\d+\.\d+ \| stakeholder \(ambiente\)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.53.6 item 9b: a linha gravada tem o degrau que o R25 lê' $r 0 @('\| R25 \| ok')
Edit-File $psb "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"
Put $p '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9", "startTimeoutSec": 3 } } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.53.6 item 9c: alvo ainda fora → a Task segue 🔴 e a fila continua (sem esperar)' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'team:operator.*accept\.ps1 -Task T-041a') { "`nREABRIU" } else { '' }) } 0 @('alvo web ainda fora \(.*não responde', 'T-041a segue\(m\) 🔴 com a prova no alvo pendente', 'PRÓXIMA AÇÃO: validação do sprint 1', '^(?![\s\S]*REABRIU)')
# v3.65.7 (garden S6): o next que manda disparar grava a ação pendente que a G20 lê — no portão não há Task elegível.
$nvF = Join-Path $p '.team-project/.next-verdict'
Check 'v3.65.7: o next que manda medir o portão grava .next-verdict "agir" com o agente e a PRÓXIMA AÇÃO' @{ Code = 0; Out = $(if (Test-Path -LiteralPath $nvF) { [System.IO.File]::ReadAllText($nvF) } else { 'sem .next-verdict' }) } 0 @('"acao":"agir"', '"motivo":"disparar team:operator — validação do sprint 1')
$port = Get-Random -Minimum 41000 -Maximum 49000
$srv = Start-Job -ArgumentList $port -ScriptBlock { param($port)
    $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $port); $l.Start()
    try { for ($i = 0; $i -lt 20; $i++) { while (-not $l.Pending()) { Start-Sleep -Milliseconds 100 }; $c = $l.AcceptTcpClient(); $s = $c.GetStream(); $buf = New-Object byte[] 4096; $null = $s.Read($buf, 0, 4096)
        $b = [System.Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nContent-Length: 2`r`nConnection: close`r`n`r`nok"); $s.Write($b, 0, $b.Length); $s.Flush(); $c.Close() } } finally { $l.Stop() } }
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt 20) { try { $tc = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $port); $tc.Close(); break } catch { Start-Sleep -Milliseconds 300 } }
Put $p '.team-project/guards.json' ('{ "targets": { "web": { "url": "http://127.0.0.1:' + $port + '/", "startTimeoutSec": 3 } } }')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Stop-Job $srv -ErrorAction SilentlyContinue; Remove-Job $srv -Force -ErrorAction SilentlyContinue
Check 'v3.53.6 item 9c: alvo de volta → a Task sai de 🔴 para 🟪, a linha vira "retomada" e o operator roda o accept' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($psb, $utf8) } 0 @('mark: T-041a 🔴 → 🟪', 'prova no alvo da T-041a — o alvo web voltou', 'team:operator', 'accept\.ps1 -Task T-041a', 'run\.ps1 done -Task T-041a -Result ok', 'prova no alvo retomada em \d{4}-\d\d-\d\d')
# v3.54.2 (carta do sprint 5 do garden, item 4): reaberta uma vez e de volta a 🔴 pela prova no alvo → o next não reabre de
# novo (a T-063 foi e voltou duas vezes, um operator em cada); vai ao stakeholder com a última falha do accept.
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'prova no alvo pendente — o accept caiu de novo', '-Root', $p)
Put $p '.team-project/accept/1/T-041a/result.json' '{ "environment": "x", "passed": 0, "total": 2, "results": [ { "id": "SC-014", "status": "FALHOU", "detail": "tag não encontrada: tab [tela: br.x/.Intro · ids: nenhum · textos: Bem-vindo]", "shot": ".team-project/accept/1/T-041a/shots/SC-014-falha.png" } ] }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.54.2: Task já reaberta uma vez e de volta a 🔴 → o next não reabre; formulário com a última falha' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'team:operator.*accept\.ps1 -Task T-041a') { "`nREABRIU" } else { '' }) } 0 @('T-041a 🔴: já reaberta pelo alvo de volta', 'última falha: SC-014 — tag não encontrada: tab \[tela: br\.x/\.Intro', 'captura \.team-project/accept/1/T-041a/shots/SC-014-falha\.png', '^(?![\s\S]*REABRIU)')
# v3.67.10 (garden S8, T-119): o vaivém cuja última parada é a massa de dados (exit ≠ 4) com o alvo de pé não vai ao stakeholder —
# FERRAMENTA DO PROJETO: sai de 🔴 pelo replan do roteiro, e o Arquiteto corrige o script antes do dev.
Put $p '.team-project/accept/1/T-041a/result.json' ('{ "environment": "massa de dados ''lote-saldo'' não carregou (exit 1): adb.exe: error: cannot bind to 127.0.0.1:9222 (10048)", "passed": 0, "total": 0, "results": [] }')
Put $p '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9", "startTimeoutSec": 3 } } }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.67.10: vaivém com a massa falhando e o alvo FORA → segue o formulário do vaivém (é ambiente)' $r 0 @('T-041a 🔴: já reaberta pelo alvo de volta', '^(?![\s\S]*FERRAMENTA DO PROJETO)')
$port = Get-Random -Minimum 41000 -Maximum 49000
$srv = Start-Job -ArgumentList $port -ScriptBlock { param($port)
    $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $port); $l.Start()
    try { for ($i = 0; $i -lt 20; $i++) { while (-not $l.Pending()) { Start-Sleep -Milliseconds 100 }; $c = $l.AcceptTcpClient(); $s = $c.GetStream(); $buf = New-Object byte[] 4096; $null = $s.Read($buf, 0, 4096)
        $b = [System.Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nContent-Length: 2`r`nConnection: close`r`n`r`nok"); $s.Write($b, 0, $b.Length); $s.Flush(); $c.Close() } } finally { $l.Stop() } }
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt 20) { try { $tc = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $port); $tc.Close(); break } catch { Start-Sleep -Milliseconds 300 } }
Put $p '.team-project/guards.json' ('{ "targets": { "web": { "url": "http://127.0.0.1:' + $port + '/", "startTimeoutSec": 3 } } }')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Stop-Job $srv -ErrorAction SilentlyContinue; Remove-Job $srv -Force -ErrorAction SilentlyContinue
$rpF = Join-Path $p '.team-project/sprints/1/handoff/T-041a-replan.md'
Check 'v3.67.10: vaivém com a massa falhando e o alvo DE PÉ → FERRAMENTA DO PROJETO: sai de 🔴 pelo replan do roteiro (sem formulário), a decisão não é atribuída ao stakeholder' @{ Code = $r.Code; Out = "$($r.Out)`nRP=$(if (Test-Path -LiteralPath $rpF) { [System.IO.File]::ReadAllText($rpF, $utf8) -replace '\s+', ' ' } else { 'SEM-REPLAN' })" } 0 @('FERRAMENTA DO PROJETO, não vaivém do alvo', 'mark: T-041a 🔴 → ', 'RP=# Replanejar a T-041a — decisão do roteiro, sem o stakeholder', 'RP=.*cannot bind to 127\.0\.0\.1:9222', '^(?![\s\S]*já reaberta pelo alvo de volta)')
# done -Result env com o accept parado por ambiente → a rota do bloqueio com a etiqueta.
$p = Join-Path $tmp 'env-alvo'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "nenhum emulador ou aparelho disponível" }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.53.6 item 9b: done -Result env com o accept parado por ambiente → sem reparo, mark -To blocked -Reason "prova no alvo pendente — …"' $r 0 @('target\.ps1 -Target android -Repair', 'mark\.ps1 -Task T-041 -To blocked -Reason "prova no alvo pendente — nenhum emulador ou aparelho disponível"', 'T-041 🔴 bloqueada: prova no alvo pendente')
# v3.54.2 (item 3): accept parado no estado de partida → sem reparo do emulador nem etiqueta da prova pendente; stakeholder.
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "ESTADO DE PARTIDA: …", "startState": "br.x/.IntroActivity · textos: Bem-vindo(a) à Horta", "results": [ { "id": "SC-117", "status": "FALHOU", "shot": ".team-project/accept/1/T-041/shots/SC-117-falha.png" } ] }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.54.2: done -Result env com startState → sem reparo, bloqueio "estado de partida" (sem a etiqueta), formulário com baseline' $r 0 @('ESTADO DE PARTIDA: br\.x/\.IntroActivity', 'mark\.ps1 -Task T-041 -To blocked -Reason "estado de partida — br\.x/\.IntroActivity', 'T-041 🔴 bloqueada: estado de partida', 'targets\.android\.baseline', 'SC-117-falha\.png', '^(?![\s\S]*-Repair)', '^(?![\s\S]*prova no alvo pendente)')
# v3.78.1: o cenário é do QA — a rota espera por ele (waitsFor qa); o formulário só depois do impasse.ps1 ladder
$arR81 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/.ask-route'), $utf8)
Check 'v3.78.1: estado de partida → o QA confere o começo do .scn antes do formulário (rota em espera do QA; ajustou o .scn, sem formulário)' @{ Code = 0; Out = "$($r.Out)`n#AR#$arR81" } 0 @('A sessão dispara o QA \(/qa', 'Ajustou o \.scn: mark\.ps1 -Task T-041 -To qa -Reopen resume', 'impasse\.ps1 ladder -Summary', '#AR#.*"rota":"estado-de-partida".*"ready":false.*"waitsFor":"qa"')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'estado de partida — br.x/.IntroActivity', '-Root', $p)
Check 'v3.54.2: bloqueio por estado de partida vai ao stakeholder e não diz que o next reabre' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/sprint-backlog.md'), $utf8) } 0 @('T-041 \| estado de partida — br\.x/\.IntroActivity \| escalado ao stakeholder.*reabre com mark\.ps1 -To qa')
# v3.64.1 (sprint 6 do projeto piloto, Q-S6e): só a etiqueta da prova no alvo pendente leva a promessa de reabrir pelo next.
$pk641 = Join-Path $tmp 'v3641-mark'; New-Project $pk641
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'ambiente: suíte Karma cai com Chrome Headless desconectado', '-Cause', 'environment', '-Root', $pk641)
$r2 = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'prova no alvo pendente — nenhum emulador', '-Root', $pk641)
$sb641 = [System.IO.File]::ReadAllText((Join-Path $pk641 '.team-project/sprints/1/sprint-backlog.md'), $utf8)
Check 'v3.64.1: bloqueio de ambiente sem a etiqueta da prova no alvo → reabre pelo mark.ps1 (-Reopen resume ou replan, v3.64.2), não pelo next; com a etiqueta, a promessa fica' @{ Code = $r.Code + $r2.Code; Out = $sb641 } 0 @('T-041 \| ambiente: suíte Karma[^\r\n]*mark\.ps1 -To build -Reopen resume[^\r\n]*-Reopen replan', 'T-041a \| prova no alvo pendente — nenhum emulador[^\r\n]*o run\.ps1 next reabre quando o alvo responder', '^(?![\s\S]*T-041 \| ambiente: suíte Karma[^\r\n]*quando o alvo responder)')
# v3.64.2 (sprint 6 do projeto piloto, Q-S6e): sair de 🔴 diz como — retomar ou replanejar com o Arquiteto antes do dev.
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Root', $pk641)
Check 'v3.64.2: tirar de 🔴 sem -Reopen → recusa (exit 2) com as duas formas, nada gravado' @{ Code = $r.Code; Out = $r.Out + "`nB=" + [System.IO.File]::ReadAllText((Join-Path $pk641 '.team-project/sprints/1/sprint-backlog.md'), $utf8) } 2 @('diga\s+como:\s+-Reopen\s+resume', '-Reopen\s+replan\s+-Decision', 'Nada\s+gravado', 'B=[\s\S]*🔴 T-041 \|')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Reopen', 'replan', '-Root', $pk641)
Check 'v3.64.2: -Reopen replan sem -Decision → recusa (exit 2)' $r 2 @('-Reopen replan pede -Decision')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'qa', '-Root', $pk641)
Check 'v3.64.2: a reabertura que já tem dono (prova no alvo pendente) segue sem -Reopen' $r 0 @('mark: T-041a 🔴 → 🟪')
Put $pk641 'src/a.ts' "export const a = 1`n"
Put $pk641 '.team-project/sprints/1/plan/T-041-export.md' "# Plano de Implementação — T-041 Endpoint de exportação`n`n**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 6. Testes`nsem prova: x`n`n### Comandos da Task`n- nenhum além da lista base`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n"
(Get-Item -LiteralPath (Join-Path $pk641 '.team-project/sprints/1/plan/T-041-export.md')).LastWriteTime = (Get-Date).AddMinutes(-30)
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Reopen', 'replan', '-Decision', 'Ajustar a espera do Karma — o Arquiteto ajusta', '-Root', $pk641)
$rp642 = Join-Path $pk641 '.team-project/sprints/1/handoff/T-041-replan.md'
Check 'v3.64.2: -Reopen replan -Decision → a Task vai a 🟦 (não a 🟨) e a decisão fica em handoff/<ID>-replan.md com o bloqueio' @{ Code = $r.Code; Out = $r.Out + "`nRP=" + $(if (Test-Path -LiteralPath $rp642) { [System.IO.File]::ReadAllText($rp642, $utf8) } else { 'ausente' }) } 0 @('mark: T-041 🔴 → 🟦', 'por quem: Arquiteto · replanejar', 'RP=# Replanejar a T-041', '\*\*Bloqueio:\*\* ambiente: suíte Karma', '\*\*Decisão:\*\* Ajustar a espera do Karma')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $pk641)
Check 'v3.64.2: run.ps1 start recusa o dev enquanto o plano não foi emendado depois da decisão (⏸ replanejar)' $r 2 @('decisão do stakeholder para replanejar', 'o dev não começa', 'T-041 ⏸ replanejar')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
Check 'v3.64.2: run.ps1 next dispara o Arquiteto para emendar o plano com a decisão, antes de qualquer dev' $r 0 @('emendar o plano da T-041 com a decisão do stakeholder', 'team:architect', 'handoff/T-041-replan\.md', 'plan/T-041-export\.md', 'Plano corrigido durante a execução', '^(?![\s\S]*team:developer)', '^(?![\s\S]*team:task-runner)')
Edit-File (Join-Path $pk641 '.team-project/sprints/1/plan/T-041-export.md') '## 9. Onde parar' "**Plano corrigido durante a execução:** 2026-11-19 — a espera do Karma passa a 300 s (decisão do stakeholder)`n`n## 9. Onde parar"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
$sb642 = [System.IO.File]::ReadAllText((Join-Path $pk641 '.team-project/sprints/1/sprint-backlog.md'), $utf8)
Check 'v3.64.2: plano emendado e plan.ps1 verde → a Task vai a 🟨, a decisão sai do handoff e a fila segue (aqui, o preparo da T-041a)' @{ Code = $r.Code; Out = $r.Out + "`nRP=$(Test-Path -LiteralPath $rp642)`nB=" + $sb642 } 0 @('mark: T-041 🟦 → 🟨', 'por quem: sessão \(run\.ps1 next — plano emendado\)', 'RP=False', 'B=[\s\S]*🟨 T-041 \|', '^(?![\s\S]*emendar o plano da T-041)', '^(?![\s\S]*não passa no plan\.ps1)')
# v3.64.3 (sprint 6 do projeto piloto, Q-S6e): o plano emendado acima do teto de tamanho não prende a Task num laço.
$pf643 = Join-Path $pk641 '.team-project/sprints/1/plan/T-041-export.md'
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'ambiente: suíte caiu de novo', '-Cause', 'environment', '-Root', $pk641)
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Reopen', 'replan', '-Decision', 'mudar a espera', '-Root', $pk641)
(Get-Item -LiteralPath $rp642).LastWriteTime = (Get-Date).AddMinutes(-10)
Edit-File $pf643 '## 9. Onde parar' ("## 8. Notas do Arquiteto`n" + (('- a emenda da espera do Karma, com o motivo e o que fica de fora ' * 6 + "`n") * 90) + "`n## 9. Onde parar")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
Check 'v3.64.3/v3.64.4: plano emendado acima do teto de tamanho → Arquiteto substitui o texto que a decisão derrubou (regra do start, v3.54.1), sem cortar nem dividir; a Task não vai a 🟨' @{ Code = $r.Code; Out = $r.Out + "`nRP=" + [System.IO.File]::ReadAllText($rp642, $utf8) } 0 @('não passa no plan\.ps1 — Arquiteto \(instância nova\) corrige e regrava', 'substitua no plano o texto que a decisão derrubou', 'não a acrescente ao lado e não corte o que segue valendo', 'RP=[\s\S]*- plan\.ps1 reprovou em [^\r\n]*\| tamanho \| falhou', '^(?![\s\S]*mark: T-041 🟦 → 🟨)', '^(?![\s\S]*team:developer)')
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'ambiente: suíte caiu outra vez', '-Cause', 'environment', '-Root', $pk641)
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'build', '-Reopen', 'replan', '-Decision', 'mudar a espera de novo', '-Root', $pk641)
(Get-Item -LiteralPath $rp642).LastWriteTime = (Get-Date).AddMinutes(-10)
Edit-File $pf643 '**Risco:** infraestrutura' '**Risco:** a decidir'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
Check 'v3.64.3: plano emendado que reprova por outra regra → a reprovação vai ao handoff e o Arquiteto corrige (nenhum dev)' @{ Code = $r.Code; Out = $r.Out + "`nRP=" + [System.IO.File]::ReadAllText($rp642, $utf8) } 0 @('não passa no plan\.ps1 — Arquiteto \(instância nova\) corrige e regrava', 'team:architect', 'RP=[\s\S]*- plan\.ps1 reprovou em \d{4}-\d\d-\d\d \d\d:\d\d: \| risco \| falhou', '^(?![\s\S]*team:developer)')
(Get-Item -LiteralPath $pf643).LastWriteTime = (Get-Date).AddMinutes(5)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
$ar643 = $(try { (Get-Content -LiteralPath (Join-Path $pk641 '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.64.3: a mesma reprovação pela 2ª vez → degrau 1 (PO + Arquiteto), rota de bloqueio, sem outro Arquiteto igual nem dev' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar643" } 0 @('reprovou IGUAL pela 2ª vez no plan\.ps1 — degrau 1', 'rota=.*"rota":"bloqueio"', '^(?![\s\S]*team:architect)', '^(?![\s\S]*team:developer)')
# v3.64.4 (sprint 6 do projeto piloto, Q-S6e): depois da emenda, o relatório e a prova são de antes dela — o dev vem primeiro.
Put $pk641 '.team-project/sprints/1/plan/T-041-export.md' "# Plano de Implementação — T-041 Endpoint de exportação`n`n**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 6. Testes`nsem prova: x`n`n### Comandos da Task`n- nenhum além da lista base`n`n**Plano corrigido durante a execução:** 2026-11-19 — a decisão substituiu o passo que ela derrubou`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n"
(Get-Item -LiteralPath $pf643).LastWriteTime = (Get-Date).AddMinutes(6)
Put $pk641 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041 (antes da emenda)`n`nverify full: suite exit 1`n"
(Get-Item -LiteralPath (Join-Path $pk641 '.team-project/sprints/1/delivery/T-041.md')).LastWriteTime = (Get-Date).AddMinutes(-20)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
$rd644 = Join-Path $pk641 '.team-project/sprints/1/handoff/T-041-replanned.md'
Check 'v3.64.4: o plano emendado leva a 🟨 e deixa a marca handoff/<ID>-replanned.md' @{ Code = $r.Code; Out = $r.Out + "`nRD=" + $(if (Test-Path -LiteralPath $rd644) { [System.IO.File]::ReadAllText($rd644, $utf8) } else { 'ausente' }) } 0 @('mark: T-041 🟦 → 🟨', 'RD=# Replanejar a T-041', '\*\*Plano emendado:\*\* \d{4}-\d\d-\d\d')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $pk641)
Check 'v3.64.4: done com o relatório de antes da emenda → recusa e manda o dev em instância nova (start), sem fechar nem medir' $r 0 @('o plano foi emendado com a decisão do stakeholder depois do último relatório do dev', 'run\.ps1 start -Task T-041', 'nenhum operator', '^(?![\s\S]*team:operator)', '^(?![\s\S]*falta RODAR a prova)')
Edit-File (Join-Path $pk641 '.team-project/sprints/1/sprint-backlog.md') '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
Put $pk641 '.team-project/sprints/1/plan/T-041a-x.md' ([System.IO.File]::ReadAllText($pf643, $utf8) -replace 'T-041 Endpoint de exportação', 'T-041a Variante')
(Get-Item -LiteralPath (Join-Path $pk641 '.team-project/sprints/1/delivery/T-041.md')).LastWriteTime = (Get-Date).AddMinutes(-20)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pk641)
Check 'v3.64.4: o disparo do executor depois da emenda manda começar pelo start, não pelo done' $r 0 @('construir T-041', 'comece por run\.ps1 start — o dev em instância nova aplica a emenda', 'Não comece por run\.ps1 done', '^(?![\s\S]*se o dev voltou com a entrega, comece por run\.ps1 done)')
Put $pk641 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041 (com a emenda)`n`nverify full: tudo exit 0`n"
(Get-Item -LiteralPath (Join-Path $pk641 '.team-project/sprints/1/delivery/T-041.md')).LastWriteTime = (Get-Date).AddMinutes(10)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $pk641)
Check 'v3.64.4: o relatório novo, depois da emenda, libera o done e apaga a marca' @{ Code = 0; Out = $r.Out + "`nRD=$(Test-Path -LiteralPath $rd644)" } 0 @('RD=False', '^(?![\s\S]*o plano foi emendado com a decisão do stakeholder depois do último relatório)')
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "IDS NÃO PUBLICADOS: …", "startState": "br.x/br.x.MainActivity · textos: Cultiva", "results": [ { "id": "SC-165", "status": "FALHOU", "shot": ".team-project/accept/1/T-041/shots/SC-165-falha.png" } ] }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.62.0: done -Result env com o IDS NÃO PUBLICADOS de um result.json antigo → CONFIGURAÇÃO DO ALVO (locator cdp), sem reparo, sem baseline, sem aria-label' $r 0 @('CONFIGURAÇÃO DO ALVO: app híbrido.*targets\.android\.locator = .cdp.', 'mark\.ps1 -Task T-041 -To blocked -Reason "configuração do alvo — ', 'T-041 🔴 bloqueada: configuração do alvo', '^(?![\s\S]*-Repair)', '^(?![\s\S]*targets\.android\.baseline)', '^(?![\s\S]*aria-label)')
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "CONFIGURAÇÃO DO ALVO: o APK não liga a depuração da WebView", "configuration": "o APK não liga a depuração da WebView — no Capacitor: android.webContentsDebuggingEnabled", "startState": null, "results": [] }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.62.0: done -Result env com configuration no result.json → bloqueio "configuração do alvo", rota ao stakeholder, sem reparo nem Arquiteto' @{ Code = $r.Code; Out = $r.Out + "`nrota=" + $(try { (Get-Content -LiteralPath (Join-Path $p '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' }) } 0 @('CONFIGURAÇÃO DO ALVO: o APK não liga a depuração da WebView', 'nem decisão do Arquiteto', 'mark\.ps1 -Task T-041 -To blocked -Reason "configuração do alvo — o APK não liga', 'rota=.*configuracao-do-alvo', '^(?![\s\S]*-Repair)', '^(?![\s\S]*team:architect)')
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "IDS NÃO PUBLICADOS: …", "startState": "br.x/br.x.MainActivity · textos: Cultiva", "results": [ { "id": "SC-165", "status": "FALHOU", "shot": ".team-project/accept/1/T-041/shots/SC-165-falha.png" } ] }'
# v3.60.1 (sprint 6 do garden, T-090): "provar por teste" aplicado pelo script — plano, quadro, lista da validação, 🔴 → 🟨.
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'ids não publicados pela WebView — br.x', '-Cause', 'target-configuration', '-Root', $p)
$plP = Join-Path $p '.team-project/sprints/1/plan/T-041-export.md'
Edit-File $plP "# Plano de Implementação — T-041 Endpoint de exportação`n" "# Plano de Implementação — T-041 Endpoint de exportação`n**Cenários:** SC-014`n"
Edit-File $plP "# Plano de Implementação — T-041 Endpoint de exportação`r`n" "# Plano de Implementação — T-041 Endpoint de exportação`r`n**Cenários:** SC-014`r`n"
$r = Invoke-Check 'run.ps1' @('prove', '-Task', 'T-041', '-By', 'stakeholder (README §7 item 21)', '-Because', 'a WebView não publica os ids', '-Root', $p)
$bk = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/sprint-backlog.md'), $utf8)
Check 'v3.60.1: run.ps1 prove — cenário (teste) no plano e no quadro, prova pendente no plano e na lista da validação, 🔴 → 🟨, rota apagada' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($plP, $utf8) + "`n" + $bk + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/device-pending.md'), $utf8) + "`nrota=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/.ask-route')) } 0 @('run prove: T-041 provada pelos testes do plano', 'mark: T-041 🔴 → 🟨', 'run\.ps1 done -Task T-041 -Result ok', '\*\*Cenários:\*\* SC-014 \(teste\)', '\*\*Prova no aparelho pendente:\*\* SC-014 — a WebView não publica os ids', 'T-041 \| Endpoint de exportação[^\r\n]*SC-014 \(teste\)', '\| T-041 \| SC-014 \| a WebView não publica os ids \| stakeholder \(README §7 item 21\) \|', 'rota=False')
$r = Invoke-Check 'run.ps1' @('prove', '-Task', 'T-041', '-Root', $p)
Check 'v3.60.1: run.ps1 prove de novo não duplica nada' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText($plP, $utf8) + "`nN=" + ([regex]::Matches([System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/device-pending.md'), $utf8), '\| T-041 \|').Count) } 0 @('SC-014 \(teste\)(?! \(teste\))', 'N=1', '^(?![\s\S]*\(teste\) \(teste\))')
# Política do projeto: o done -Result env aplica a prova por teste sozinho, sem 🔴 e sem rota ao stakeholder.
$p = Join-Path $tmp 'env-politica'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } }, "run": { "deviceProofFallback": "teste" } }'
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "CONFIGURAÇÃO DO ALVO: app híbrido", "configuration": "app híbrido: declare targets.android.locator = cdp", "results": [ { "id": "SC-014", "status": "FALHOU" } ] }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.62.0: com run.deviceProofFallback = teste, a CONFIGURAÇÃO DO ALVO não vira prova por teste — vai ao stakeholder' $r 0 @('CONFIGURAÇÃO DO ALVO: app híbrido', 'mark\.ps1 -Task T-041 -To blocked -Reason "configuração do alvo', '^(?![\s\S]*Política do projeto)')
Remove-Item -LiteralPath (Join-Path $p '.team-project/.ask-route') -Force -ErrorAction SilentlyContinue
Put $p '.team-project/accept/1/T-041/result.json' '{ "environment": "ESTADO DE PARTIDA: …", "startState": "br.x/br.x.MainActivity · textos: Cultiva", "results": [ { "id": "SC-014", "status": "FALHOU" } ] }'
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $p)
Check 'v3.60.1: com run.deviceProofFallback = teste, ESTADO DE PARTIDA → prova por teste sem formulário nem 🔴; o executor fecha' @{ Code = $r.Code; Out = $r.Out + "`nrota=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/.ask-route')) + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/run-log.md'), $utf8) } 0 @('Política do projeto \(guards\.json → run\.deviceProofFallback = teste\)', 'run\.ps1 done -Task T-041 -Result ok', 'Não abra formulário', 'rota=False', 'prova por teste: SC-014 \(teste\)', '^(?![\s\S]*mark\.ps1 -Task T-041 -To blocked)')
# Pausa pelo script (o Remove-Item do .active-run foi negado no garden).
Put $p '.team-project/.active-run' '{ "trilha": "sprint", "id": "1", "desde": "2026-11-15 10:00" }'
$r = Invoke-Check 'run.ps1' @('pause', '-Root', $p)
Check 'v3.65.12: run.ps1 pause sem -Because → recusado (exit 2), o .active-run fica e nada vai ao run-log como pedido do stakeholder' @{ Code = $r.Code; Out = $r.Out + "`nrun=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/.active-run')) } 2 @('run pause: recusado — falta -Because', 'problema técnico .* é do time: rode run\.ps1 next', 'run=True')
$r = Invoke-Check 'run.ps1' @('pause', '-Because', 'o stakeholder pediu', '-Root', $p)
Check 'v3.60.1: run.ps1 pause apaga o .active-run e registra no run-log' @{ Code = $r.Code; Out = $r.Out + "`nrun=" + (Test-Path -LiteralPath (Join-Path $p '.team-project/.active-run')) + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/run-log.md'), $utf8) } 0 @('run pause: o sprint run 1 está pausado', '/sm sprint run', 'run=False', 'pausa a pedido de stakeholder \(sprint run 1\) \| o stakeholder pediu')
# Pré-requisito do ambiente (Docker no garden): sobe pelo start declarado; sem start, falha com o motivo.
$p = Join-Path $tmp 'prereq'; New-Item -ItemType Directory -Force (Join-Path $p '.team-project') | Out-Null
Put $p '.team-project/guards.json' '{ "run": { "prereqs": [ { "name": "Serviço X", "check": "if (Test-Path x.flag) { exit 0 } else { exit 1 }", "start": "Set-Content x.flag 1", "waitSec": 30 } ] } }'
$ErrorActionPreference = 'Continue'
$pqs = Join-Path $tmp 'prereq-probe.ps1'; [System.IO.File]::WriteAllText($pqs, ("param([string]`$Root)`n. '" + $checks + "\lib.ps1'`n`$r = Invoke-RunPrereqs `$Root`n'OK=' + `$r.Ok + ' L=' + (`$r.Lines -join ';') + ' F=' + `$r.Fail`n"), (New-Object System.Text.UTF8Encoding($true)))
$pq = & powershell -NoProfile -ExecutionPolicy Bypass -File $pqs -Root $p 2>&1 | Out-String
Put $p '.team-project/guards.json' '{ "run": { "prereqs": [ { "name": "Serviço Y", "check": "exit 3" } ] } }'
$pq2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $pqs -Root $p 2>&1 | Out-String
$ErrorActionPreference = 'Stop'
Check 'v3.60.1: run.prereqs — o desligado sobe pelo start e espera o check; sem start, falha com o motivo' @{ Code = 0; Out = $pq + "`n" + $pq2 } 0 @('OK=True L=Serviço X estava desligado — subiu', 'OK=False L= F=Serviço Y não responde \(exit 3 saiu com 3\)')

# v3.54.2 (item 3): o accept para cedo quando os 2 primeiros cenários falham na mesma tela, grava progress.json a cada
# cenário e o startState no result.json (as funções do accept.ps1 com Invoke-Once falso — sem aparelho).
$hs5 = Join-Path $tmp 'accept-partida.ps1'
[System.IO.File]::WriteAllText($hs5, @'
param([string]$Accept, [string]$Lib, [string]$Root, [string]$Case)
$ErrorActionPreference = 'Stop'
. $Lib
$utf8 = New-Object System.Text.UTF8Encoding($false); $Task = 'T-041'; $NoRetry = $true; $NoRepair = $true; $Apk = ''
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Invoke-Accept', 'Get-FailScreen', 'Write-AcceptConfig', 'Write-AcceptProgress', 'Invoke-AcceptBaseline', 'Get-AcceptReuse', 'New-ReusedRow', 'Get-ScenarioHash', 'Get-AppIdentity', 'Get-AcceptNoRetryKind', 'Add-AcceptStepTime', 'Get-AcceptTiming', 'Format-AcceptTiming', 'Format-AcceptFresh', 'Test-AcceptFresh', 'Write-AcceptStale') { . ([scriptblock]::Create($f.Extent.Text)) } }
$script:Tgt = 'web'; $script:ran = 0; $script:Locator = 'uiautomator'
function Stop-WebServer { }
function Invoke-Once($Block) {
    $script:ran++
    if ($Case -eq 'config') { if ($script:ran -eq 2) { return @{ config = 'o APK não liga a depuração da WebView' } }; return @{ status = 'PASSOU'; detail = ''; shot = '' } }
    $tela = if ($Case -eq 'mesma') { 'br.x/.IntroActivity' } else { "br.x/.Tela$($script:ran)" }
    if ($Case -eq 'ocultos') { return @{ status = 'FALHOU'; detail = "passo 'assert-exists tab-button-estufa': tag ausente: tab-button-estufa [tela: br.x/br.x.MainActivity · ids: action_bar_root, content · textos: Cultiva / Área administrativa]"; shot = (Join-Path $Root ".team-project/accept/1/T-041/shots/$($Block.id)-falha.png") } }
    return @{ status = 'FALHOU'; detail = "passo 'tap tab-button-estufa': tag não encontrada: tab-button-estufa [tela: $tela · ids: intro.pular · textos: Bem-vindo(a) à Horta]"; shot = (Join-Path $Root ".team-project/accept/1/T-041/shots/$($Block.id)-falha.png") }
}
$blocks = @(1..5 | ForEach-Object { @{ id = "SC-10$_"; title = "c$_"; steps = @() } })
$code = Invoke-Accept $blocks $null { $null } { $null }
"CODE=$code RAN=$($script:ran)"
$d = Join-Path $Root '.team-project/accept/1/T-041'
'RESULT=' + ([System.IO.File]::ReadAllText((Join-Path $d 'result.json')) -replace '\s+', ' ')
'PROGRESS=' + ([System.IO.File]::ReadAllText((Join-Path $d 'progress.json')) -replace '\s+', ' ')
'@, (New-Object System.Text.UTF8Encoding($true)))   # com BOM: o 5.1 lê o "·" do detalhe como o accept.ps1 o escreve
$ha = { param($case) $pp = Join-Path $tmp "partida-$case"; New-Project $pp; $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs5 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pp -Case $case 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $ha 'mesma'
Check 'v3.54.2: 2 primeiros cenários na mesma tela, nenhum passou → para (exit 4) com ESTADO DE PARTIDA e startState; 3 não rodam' $r 0 @('CODE=4 RAN=2', 'ESTADO DE PARTIDA: os 2 primeiros cenários \(SC-101, SC-102\) pararam na mesma tela — br\.x/\.IntroActivity · textos: Bem-vindo\(a\) à Horta', '3 cenário\(s\) não rodaram', '"startState":\s*"br\.x/\.IntroActivity · textos: Bem-vindo\(a\) à Horta"', 'PROGRESS=.*"passed":\s*0.*"failed":\s*2.*"streak":\s*2')
$r = & $ha 'diferente'
Check 'v3.54.2: falhas em telas diferentes → o accept roda todos (exit 1), sem startState' $r 0 @('CODE=1 RAN=5', '"startState":\s*null', '"failed":\s*5')
$r = & $ha 'ocultos'
Check 'v3.62.0: tag ausente nos 2 primeiros na mesma tela → ESTADO DE PARTIDA (o app híbrido com o uiautomator para antes, na CONFIGURAÇÃO DO ALVO); o IDS NÃO PUBLICADOS saiu' $r 0 @('CODE=4 RAN=2', 'ESTADO DE PARTIDA: os 2 primeiros cenários \(SC-101, SC-102\)', '^(?![\s\S]*IDS NÃO PUBLICADOS)', '^(?![\s\S]*content-desc)')
# v3.62.0: paridade dos executores — a página neutra e os cenários de fixtures/parity pelo CDP (toque por dedo, Chromium de
# desktop: o caminho do locator "cdp" sem emulador) e pelo web-runner (Playwright, quando PARITY_PLAYWRIGHT_ROOT o resolve).
$r = & { $ErrorActionPreference = 'Continue'; $o = & node (Join-Path $PSScriptRoot 'parity.js') 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.62.0: paridade — os 27 cenários (type que substitui, web component, página em cache, display contents, toque coberto, lista inteira, faixa horizontal, select, slider, fora do ASCII; v3.65.1: toque que fecha o alerta, alvo ainda deslizando; v3.65.2: assert que relê até bater e que desiste no prazo, toque que redesenha a lista; v3.65.3: rolador no shadow root com conteúdo por slot e campo de slot emulado, faixa de pílulas ida e volta, toque engolido que se repete e clique cancelado pelo app que não se repete; v3.65.13: filtro numa faixa que saiu da tela pelo alto, o último e o primeiro; v3.67.12: botão de envio que repassa o clique a um botão oculto do formulário) dão o veredito esperado pelo CDP; web junto quando há Playwright' $r 0 @('paridade: cdp 27/27 · web (27/27|NÃO EXECUTADO)', '^(?![\s\S]*DIVERGE)')
# v3.65.6 (garden S6, SC-161): a fonte de fora que nunca termina segurava o readyState em 'interactive' com o app na tela. O
# padrão novo (DOM lido) passa; o 'complete' estoura o prazo e a mensagem diz a parte falsa, as fontes e o endereço que não chega.
$r = & { $ErrorActionPreference = 'Continue'; $o = & node (Join-Path $PSScriptRoot 'parity.js') --ready 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.65.6: prontidão com recurso de fora pendente — o padrão passa; readyState complete estoura com a parte falsa, as fontes carregando e o host; as partes do readyExpr por && no nível de fora' $r 0 @('R1=ok', 'R2=o app não ficou pronto em 3 s .*falsa: document\.readyState === ''complete'' — readyState interactive · fontes loading \(Letra Pendente\) — a página espera recurso de fora que não terminou: fontes\.pendente\.test', '^(?![\s\S]*falsa: [^—]*p\.app)', 'R3=\["a","b"\] \| \[\] \| \["f\(x && y\)","''&&''","\[1 && 2\]"\] \| \["a","\(b \|\| c\)","\\"x && y\\""\] \| \[\]')
# v3.64.5: a página do app se acha pela origem, não pela rota da tela — o pageUrl da tela inicial segue valendo depois da
# troca de rota (Capacitor https e http, rota por #, Cordova file://); sem nenhuma página que case, CONFIGURAÇÃO com as URLs vistas.
$cdpJs = (Join-Path $checks 'targets/android-cdp.js') -replace '\\', '/'
$pk = @"
const { choosePage, pageKey, openSession } = require('$cdpJs');
const pg = (id, url) => ({ id, url, type: 'page' });
const pick = (pages, re) => { const p = choosePage(pages, re); return p ? p.id : 'null'; };
console.log('PK1=' + pageKey('https://localhost/tabs/geral?x=1#y') + '|' + pageKey('http://localhost/') + '|' + pageKey('file:///android_asset/www/index.html#/tabs/geral') + '|' + pageKey('https://localhost/#/pedido/42'));
console.log('PK2=' + pick([pg('a', 'https://localhost/tabs/geral')], '^https://localhost/$'));
console.log('PK3=' + pick([pg('a', 'http://localhost/tabs/geral')], '^http://localhost(/|$)'));
console.log('PK4=' + pick([pg('a', 'file:///android_asset/www/index.html#/tabs/geral')], 'index\\.html$'));
console.log('PK5=' + pick([pg('a', 'https://localhost/'), pg('b', 'https://localhost/tabs/geral')], 'tabs/geral'));
console.log('PK6=' + pick([pg('a', 'https://outra.com/')], '^https://localhost/$'));
const http = require('http');
const srv = http.createServer((q, s) => { s.setHeader('content-type', 'application/json'); s.end(JSON.stringify([{ id: 'a', type: 'page', url: 'https://outra.com/login' }, { id: 'b', type: 'page', url: 'about:blank' }])); });
srv.listen(0, '127.0.0.1', async () => {
  try { await openSession({ port: srv.address().port, pageUrl: '^https://localhost/$', callTimeoutMs: 2000, pageWaitMs: 600 }); console.log('PK7=sem erro'); }
  catch (e) { console.log('PK7=' + e.kind + '|' + e.message); }
  const s2 = http.createServer((q, s) => { s.end('[]'); }).listen(0, '127.0.0.1', async () => {
    try { await openSession({ port: s2.address().port, pageUrl: '^https://localhost/$', callTimeoutMs: 2000, pageWaitMs: 600 }); console.log('PK8=sem erro'); }
    catch (e) { console.log('PK8=' + (e.kind || 'fail') + '|' + e.message); }
    srv.close(); s2.close();
  });
});
"@
$pkf = Join-Path $tmp 'v3645-pagekey.js'; [System.IO.File]::WriteAllText($pkf, $pk, (New-Object System.Text.UTF8Encoding($false)))
$r = & { $ErrorActionPreference = 'Continue'; $o = & node $pkf 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.64.5: a página do app pela URL sem a rota — o pageUrl da tela inicial acha o app em outra aba; Capacitor https/http, rota por #, Cordova file://; a URL inteira tem precedência' $r 0 @('PK1=https://localhost/\|http://localhost/\|file:///android_asset/www/index\.html\|https://localhost/\r?\n', 'PK2=a\b', 'PK3=a\b', 'PK4=a\b', 'PK5=b\b', 'PK6=null')
Check 'v3.64.5: nenhuma página casa o pageUrl → CONFIGURAÇÃO com as URLs vistas (sem about:blank); sem página nenhuma, segue "o app fechou"' $r 0 @('PK7=config\|nenhuma página do /json casa targets\.android\.cdp\.pageUrl \(\^https://localhost/\$\): https://outra\.com/login — o pageUrl é a regex da origem', 'PK8=fail\|a página do app não está no /json')
$r = & $ha 'config'
Check 'v3.62.0: cenário que para na CONFIGURAÇÃO DO ALVO → exit 4, configuration no result.json com os cenários já rodados, sem rodar o resto' $r 0 @('CODE=4 RAN=2', 'CONFIGURAÇÃO DO ALVO \(web\): o APK não liga a depuração da WebView', '"configuration":\s*"o APK não liga a depuração da WebView"', '"environment":\s*"CONFIGURAÇÃO DO ALVO: ', '"passed":\s*1')

# v3.53.7 (encadeamento do sprint 5 do garden, decisões do stakeholder de 04/11): select e seed no accept, premissa de layout
# medida executando, decisões do sprint citadas e não copiadas.
$p = Join-Path $tmp 'v3537-accept'; New-Project $p
Put $p '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-001 Registra em vários`nreset`nseed canteiros-3`nlaunch`nselect canteiro.tipo = Horta`nassert-count canteiro.card. = 3`n`nscenario SC-002 Ruim`nselect canteiro.tipo`nseed`nassert-exists x`n"
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'v3.53.7: select sem "=" e seed sem nome reprovam o -ParseOnly' $r 2 @("'select' pede '<id> = <valor>'", "'seed' pede um nome só")
Put $p '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-001 Registra em vários`nreset`nseed canteiros-3`nlaunch`nselect canteiro.tipo = Horta`nassert-count canteiro.card. = 3`n"
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'v3.53.7: massa não declarada em targets.<alvo>.seeds reprova o -ParseOnly do QA, antes do aparelho' $r 2 @("cenário SC-001: massa de dados 'canteiros-3' não declarada em guards\.json → targets\.android\.seeds")
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "seeds": { "canteiros-3": "exit 0" } } } }'
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $p)
Check 'v3.53.7: massa declarada e select com opção passam o -ParseOnly' $r 0 @('1 cenário\(s\) válidos', 'SC-001')
# Invoke-TargetSeed: exit 0 carrega; exit ≠ 0 devolve o motivo com a saída; o ambiente leva o alvo e o nome.
$sc = '{ "seeds": { "ok": "if ($env:ACCEPT_TARGET -eq ''android'' -and $env:ACCEPT_SEED -eq ''ok'' -and $env:ACCEPT_PACKAGE -eq ''br.x'') { exit 0 } else { exit 9 }", "ruim": "Write-Output ''tabela canteiros nao existe''; exit 3" } }' | ConvertFrom-Json
# o lib.ps1 grava $script:E (marcadores), que é o $e dos testes (o PowerShell não diferencia maiúsculas) mesmo
# carregado num escopo filho — guarda e devolve o $e.
$sr = & { . (Join-Path $checks 'lib.ps1'); @{ s1 = (Invoke-TargetSeed $p 'android' $sc 'ok' @{ ACCEPT_PACKAGE = 'br.x' }); s2 = (Invoke-TargetSeed $p 'android' $sc 'ruim'); s3 = (Invoke-TargetSeed $p 'android' $sc 'nenhuma') } }
$s1 = $sr.s1; $s2 = $sr.s2; $s3 = $sr.s3; $e = $e0
Check 'v3.53.7: Invoke-TargetSeed — carregou (com o ambiente), falhou (exit e saída) e não declarada' @{ Code = 0; Out = "S1=[$s1]`nS2=[$s2]`nS3=[$s3]" } 0 @('S1=\[\]', "S2=\[massa de dados 'ruim' não carregou \(exit 3\): tabela canteiros nao existe\]", "S3=\[massa de dados 'nenhuma' não declarada")
# v3.67.10 (garden S8, T-119): a massa que falhou com o alvo de pé é FERRAMENTA DO PROJETO; exit 4, prazo estourado ou alvo fora seguem ambiente.
$bind = "massa de dados 'lote-saldo' não carregou (exit 1): adb.exe: error: cannot bind to 127.0.0.1:9222 (10048)"
$tr = & { . (Join-Path $checks 'lib.ps1'); $up = { $null }; $down = { 'nenhum emulador ou aparelho disponível' }
    @{ a = (Get-AcceptTooling $bind $up); b = (Get-AcceptTooling $bind $down); c = (Get-AcceptTooling "massa de dados 'x' não carregou (exit 4): app nao abriu em 60 s" $up)
       d = (Get-AcceptTooling "massa de dados 'x' sem resposta em 300 s (targets.android.seedTimeoutSec)" $up); f = (Get-AcceptTooling ('estado de partida (targets.android.baseline): ' + $bind) $up); g = (Get-AcceptTooling 'adb offline' $up) } }
$e = $e0
Check 'v3.67.10: massa com exit ≠ 4 e o alvo de pé → FERRAMENTA; alvo fora, exit 4 (o script diz ambiente), prazo estourado e falha que não é de massa → ambiente' @{ Code = 0; Out = "A=[$($tr.a)]`nB=[$($tr.b)]`nC=[$($tr.c)]`nD=[$($tr.d)]`nF=[$($tr.f)]`nG=[$($tr.g)]" } 0 @("A=\[massa de dados 'lote-saldo' não carregou \(exit 1\): adb\.exe: error: cannot bind to 127\.0\.0\.1:9222 \(10048\)\]", 'B=\[\]', 'C=\[\]', 'D=\[\]', "F=\[massa de dados 'lote-saldo'", 'G=\[\]')
# O navegador de teste órfão: perfil temporário de executor de testes e pai que já saiu (ou PID do pai reaproveitado).
$t0 = [datetime]'2026-12-01 19:48:42'
$fk = @(
    [pscustomobject]@{ ProcessId = 10; ParentProcessId = 999; Name = 'chrome.exe'; CreationDate = $t0; CommandLine = 'chrome.exe --user-data-dir="C:\Temp\karma-91258144" --headless --remote-debugging-port=9222' },
    [pscustomobject]@{ ProcessId = 11; ParentProcessId = 10; Name = 'chrome.exe'; CreationDate = $t0; CommandLine = 'chrome.exe --type=renderer --user-data-dir="C:\Temp\karma-91258144"' },
    [pscustomobject]@{ ProcessId = 20; ParentProcessId = 21; Name = 'chrome.exe'; CreationDate = $t0; CommandLine = 'chrome.exe --user-data-dir="C:\Temp\karma-555" --headless' },
    [pscustomobject]@{ ProcessId = 21; ParentProcessId = 1; Name = 'node.exe'; CreationDate = $t0.AddSeconds(-5); CommandLine = 'node karma start' },
    [pscustomobject]@{ ProcessId = 30; ParentProcessId = 31; Name = 'chrome.exe'; CreationDate = $t0; CommandLine = 'chrome.exe --user-data-dir="C:\Temp\puppeteer_dev_chrome_profile-AbC1"' },
    [pscustomobject]@{ ProcessId = 31; ParentProcessId = 1; Name = 'explorer.exe'; CreationDate = $t0.AddHours(2); CommandLine = 'explorer.exe' },
    [pscustomobject]@{ ProcessId = 40; ParentProcessId = 999; Name = 'chrome.exe'; CreationDate = $t0; CommandLine = 'chrome.exe --profile-directory=Default' },
    [pscustomobject]@{ ProcessId = 50; ParentProcessId = 999; Name = 'node.exe'; CreationDate = $t0; CommandLine = 'node C:\Temp\karma-1\x.js' })
$ob = & { . (Join-Path $checks 'lib.ps1'); @(Get-OrphanTestBrowsers $fk | ForEach-Object { "$($_.Pid):$($_.Profile)" }) -join ',' }
$e = $e0
Check 'v3.67.10: navegador de teste órfão — o principal com perfil de karma/puppeteer e pai morto ou PID reaproveitado; filho, runner vivo, Chrome do usuário e node ficam' @{ Code = 0; Out = "OB=[$ob]" } 0 @('OB=\[10:karma-91258144,30:puppeteer_dev_chrome_profile-AbC1\]')

$p = Join-Path $tmp 'v3537-plano'; New-Project $p
Put $p 'src/a.ts' "bar`nqux`n"
$pl = '.team-project/sprints/1/plan/T-080-x.md'
$h7 = "# Plano`n**Cenários:** nenhum — interno`n**Risco:** regra de negócio`n**Layout novo:** sim`n**Documentos vivos:** ``docs/sdd/03-architecture.md`` §4 — canteiros`n**Envelope de medidas:** nenhum — fixture dos testes de plano (regra 33, v3.57.1)`n"
$b7 = "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n| Pré-requisito | Comando | Saída real | Log | Atende? |`n|---|---|---|---|---|`n| Node | node -v | v20 | — | sim |`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``bar`` → ``baz```n`n"
$f7 = "`n## 9. Onde parar`n- Pré-requisito ausente`n"
Put $p $pl ($h7 + "`n" + $b7 + "### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: ``Grep popover node_modules/@ionic/core/dist`` → placement bottom`n- P2 · src tem a.ts · medido: ``ls src`` → a.ts`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.7: com layout novo, premissa de geometria medida por leitura (node_modules) reprova; premissa não geométrica lida passa' $r 1 @('\| premissa \| falhou.*P1 é premissa de layout medida por leitura \(medido: Grep popover node_modules/@ionic/core/dist\).*sonda de render pelo operator', '^(?![\s\S]*P2 é premissa de layout)')
Put $p $pl ($h7 + "`n" + $b7 + "**Envelope de medidas:** nenhum — a tela só ganha um rótulo, sem medida a decidir`n`n### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: job ``operator/1/T-080-plano/`` → caixa do popover y=212, campo y2=200`n- P2 · a margem do card é 16 px · não exercitada: o card nasce no passo 2 · verifica: dev em passo 4 (teste de render)`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.7: geometria medida pela sonda do operator, ou não exercitada com o dev no render, passa' $r 0 @('\| premissa \| ok.*2 premissa\(s\): 1 medida')
# v3.57.0 (item 9, regra 33): com Layout novo: sim, o plano traz o envelope de decisão das medidas.
# v3.57.1 (note.md item 7): sem o envelope REPROVA; a saída declarada é "**Envelope de medidas:** nenhum — <motivo>".
Check 'v3.57.1 item 7: Layout novo: sim com "**Envelope de medidas:** nenhum — <motivo>" passa (o plano antigo que volta num GAP não trava)' $r 0 @('\| envelope \| ok.*nenhuma medida visual a decidir — ')
Put $p $pl ($h7.Replace("**Envelope de medidas:** nenhum — fixture dos testes de plano (regra 33, v3.57.1)`n", '') + "`n" + $b7 + "### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: job ``operator/1/T-080-plano/`` → caixa do popover y=212, campo y2=200`n- P2 · a margem do card é 16 px · não exercitada: o card nasce no passo 2 · verifica: dev em passo 4 (teste de render)`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.1 item 7: Layout novo: sim sem **Envelope de medidas** → reprova pela regra 33 (era aviso na v3.57.0)' $r 1 @('\| envelope \| falhou.*\*\*Layout novo:\*\* sim sem \*\*Envelope de medidas\*\*.*"\*\*Envelope de medidas:\*\* nenhum — <motivo>" \(regra 33\)')
$env7 = "**Envelope de medidas**:`n- E1 · espaçamento entre os dois botões · sonda: ``operator/1/T-080-plano/medida.ps1`` · (a) se medir 0 px → aplique gap de 8 px · (b) se medir 8 px → nada · fora disso → 🔺 GAP ``aparência```n`n"
Put $p $pl ($h7 + "`n" + $b7 + $env7 + "### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: job ``operator/1/T-080-plano/`` → caixa do popover y=212, campo y2=200`n- P2 · a margem do card é 16 px · não exercitada: o card nasce no passo 2 · verifica: dev em passo 4 (teste de render)`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.0 item 9: envelope com sonda e os casos (a)/(b) → ok, 1 medida' $r 0 @('\| envelope \| ok.*1 medida\(s\) com sonda e árvore de decisão', '^(?![\s\S]*AVISO \(regra 33\))')
Put $p $pl ($h7 + "`n" + $b7 + "**Envelope de medidas**:`n- E1 · espaçamento entre os botões · (a) se medir 0 px → aplique gap de 8 px`n`n### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: job ``operator/1/T-080-plano/`` → caixa do popover y=212, campo y2=200`n- P2 · a margem do card é 16 px · não exercitada: o card nasce no passo 2 · verifica: dev em passo 4 (teste de render)`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.1 item 7: linha do envelope sem sonda e sem o caso (b) → reprova e nomeia a linha (E1)' $r 1 @('\| envelope \| falhou.*1 linha\(s\) do envelope sem sonda: `<comando>` ou sem os casos "\(a\) se …" e "\(b\) se …": E1 \(regra 33\)')
# v3.57.7 (sprint 6 do garden, T-067): "(a) se `scrollWidth ≤ clientWidth` …" sem a palavra "medir" é a mesma árvore.
Put $p $pl ($h7 + "`n" + $b7 + "**Envelope de medidas**:`n- E1 · quebra do ion-title · sonda: ``getBoundingClientRect`` + ``scrollWidth/clientWidth`` · (a) se ``scrollWidth ≤ clientWidth`` e até 2 linhas, manter · (b) se ficar em 3 linhas sem corte, deixar a toolbar crescer; fora disso → 🔺 GAP ``aparência```n`n### Premissas`n- P1 · o popover abre abaixo do campo, sem sobreposição · medido: job ``operator/1/T-080-plano/`` → caixa do popover y=212, campo y2=200`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.7: envelope com "(a) se …" e "(b) se …" sem a palavra medir → ok (T-067 do garden)' $r 0 @('\| envelope \| ok.*1 medida\(s\) com sonda e árvore de decisão')
# v3.57.1 (note.md item 5, regra 34): a dispensa do aceite num lugar só — a frase solta reprova sem a linha **Aceite:** do
# cabeçalho (16 planos do garden dispensaram, a leitura da v3.57.0 reconheceu 7); "- **Aceite de D-8:**" não é a linha;
# com **Cenários:** nenhum não há o que dispensar. Só a linha "aceite" importa aqui (o resto do plano é mínimo).
$h8 = "# Plano`n**Cenários:** SC-014`n**Risco:** regra de negócio`n**Layout novo:** não`n"
$w8 = "- **Decisão herdada do GAP da T-060 (2026-11-02, Arquiteto):** com o emulador fora, o dev não roda ``accept.ps1`` nem ``target.ps1```n- **Aceite de D-8 (ações em coluna):** o stakeholder viu a captura`n`n"
Put $p $pl ($h8 + "`n" + $b7 + $w8 + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.1 item 5: o plano dispensa o aceite numa frase e não tem a linha **Aceite:** → reprova pela regra 34 (o item "- **Aceite de D-8:**" não conta)' $r 1 @('\| aceite \| falhou.*o plano dispensa o aceite fora da linha \*\*Aceite:\*\* \(1 linha\(s\), ex\.: "- \*\*Decisão herdada do GAP da T-060.*\(regra 34\)')
Put $p $pl ($h8.Replace("**Layout novo:** não`n", "**Layout novo:** não`n**Aceite:** não roda — D-5: o emulador está fora (o dev não roda o accept.ps1)`n") + "`n" + $b7 + $w8 + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.1 item 5: com a linha **Aceite:** do cabeçalho, a frase solta não reprova' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| ok \| linha do cabeçalho: Aceite: não roda — D-5', '^(?![\s\S]*\| aceite \| falhou)')
Put $p $pl ($h7 + "`n" + $b7 + "**Envelope de medidas:** nenhum — teste`n`n" + $w8 + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.57.1 item 5: com **Cenários:** nenhum não há aceite a dispensar (n-a)' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| n-a \| \*\*Cenários:\*\* nenhum')
# v3.62.3 (sprint 6 do projeto piloto, Q-S6d): o executor do projeto pelo accept — "**Aceite:** comando — `<cmd>`" passa; o
# "não roda" que prova os cenários por um script do projeto reprova e aponta o comando; comando sem {scn} ou proibido reprova.
$h62 = { param($ac) $h8.Replace("**Layout novo:** não`n", "**Layout novo:** não`n$ac`n") + "`n" + $b7 + $f7 }
Put $p $pl (& $h62 '**Aceite:** comando — `node tools/prova.mjs --cenarios {scn} --saida {out} --only {only}`')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.62.3: **Aceite:** comando com {scn} e {out} → ok, o accept.ps1 roda o executor um .scn por vez' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| ok \| executor do projeto `node tools/prova\.mjs --cenarios \{scn\} --saida \{out\} --only \{only\}` — o accept\.ps1 o roda um \.scn por vez', '^(?![\s\S]*sem \{out\})')
Put $p $pl (& $h62 '**Aceite:** não roda — o accept não acha id do app (D-16); os 49 se provam pelo `prova-cdp.mjs`, pelo operator')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.62.3: **Aceite:** não roda que prova os cenários por script do projeto → reprova e aponta o **Aceite:** comando (o accept.ps1 citado não conta)' $r 1 @('\| aceite \| falhou \| \*\*Aceite:\*\* não roda e os cenários se provam por prova-cdp\.mjs — é o aceite por outro executor', 'declare `\*\*Aceite:\*\* comando — `<comando com \{scn\} e \{out\}>``', '^(?![\s\S]*se provam por accept\.ps1)')
# v3.65.3 (garden Q-S6g): o "roda" que prova pelo script do projeto também reprova; o "roda" que só diz quem roda (ou cita o
# accept.ps1) passa; linha fora das três formas reprova com elas.
Put $p $pl (& $h62 '**Aceite:** roda — operator, pelo dev, no passo 1, pelo executor do projeto (`prova-cdp.mjs --only SC-122,SC-147,SC-161`)')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.3: **Aceite:** roda que prova os cenários pelo script do projeto → reprova e aponta o **Aceite:** comando' $r 1 @('\| aceite \| falhou \| \*\*Aceite:\*\* roda e os cenários se provam por prova-cdp\.mjs — é o aceite por outro executor', 'o close exige o do accept\.ps1', 'declare `\*\*Aceite:\*\* comando — `<comando com \{scn\} e \{out\}>``')
Put $p $pl (& $h62 '**Aceite:** roda — operator, pelo dev, no passo 5 (`accept.ps1 -Task T-041 -Only SC-210`)')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.3: **Aceite:** roda que cita só o accept.ps1 → ok' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| ok \| linha do cabeçalho: Aceite: roda — operator', '^(?![\s\S]*\| aceite \| falhou)')
Put $p $pl (& $h62 '**Aceite:** pendente para o QA (D-4) — o dev não roda o accept')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.3: **Aceite:** fora das três formas → reprova com as formas que os scripts leem' $r 1 @('\| aceite \| falhou \| \*\*Aceite:\*\* "pendente para o QA \(D-4\)', 'fora das três formas', '`roda — <quem roda>`', '`não roda — <motivo>`', '`comando — `<cmd com \{scn\}>``')
Put $p $pl (& $h62 '**Aceite:** comando — `node tools/prova.mjs --saida {out}`')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.62.3: **Aceite:** comando sem {scn} → reprova (o accept chama um arquivo de cenários por vez)' $r 1 @('\| aceite \| falhou \| \*\*Aceite:\*\* comando sem \{scn\}')
Put $p $pl (& $h62 '**Aceite:** comando — `npm install; node tools/prova.mjs --cenarios {scn}`')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.62.3: **Aceite:** comando com instalação → reprova; sem {out}, o ok avisa' $r 1 @('\| aceite \| falhou \| \*\*Aceite:\*\* comando que o run nunca roda: npm install \(instalação\)')
$ps62 = Join-Path $tmp 'plan-scenarios-v3623.ps1'
[System.IO.File]::WriteAllText($ps62, @'
param([string]$Lib)
. $Lib
$a = Get-PlanScenarios "**Cenários:** SC-014, SC-015 (teste)`r`n**Aceite:** comando — ``x {scn}```r`n"
'T=' + ($a.Target -join ',') + ' X=' + ($a.Test -join ',') + ' C=' + $a.Command + ' W=' + [bool]$a.Waived
$b = Get-PlanScenarios "**Cenários:** SC-014`n**Aceite:** não roda — testes do plano`n"
'T2=' + ($b.Target -join ',') + ' W2=' + [bool]$b.Waived
'@, (New-Object System.Text.UTF8Encoding($true)))
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $ps62 -Lib (Join-Path $checks 'lib.ps1') 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.62.3: com **Aceite:** comando os cenários ficam no alvo (o cartão, o start e o close mandam o accept); com não roda, vão aos testes do plano' $r 0 @('T=SC-014 X=SC-015 C=x \{scn\} W=False', 'T2= W2=True')
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Origem:** 🔺 GAP da T-041 · 2026-11-02`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n`n## D-2 — APK antes do accept`n**Vale para:** T-080 · **Origem:** 🔺 GAP da T-041`nReconstruir o APK com assembleDebug antes de todo accept da Task de ids de teste.`n"
Put $p $pl ($h7 + "**Decisões do sprint:** D-1, D-9`n`n" + $b7 + "Reconstruir o APK com assembleDebug antes de todo accept da Task de ids de teste.`n`n### Premissas`n- P1 · src tem a.ts · medido: ``ls src`` → a.ts`n- P2 · a margem é 16 px · não exercitada: nasce no passo 2 · verifica: dev em passo 4`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.7: decisão do sprint inexistente citada e texto de decisão copiado no plano reprovam (regra 29)' $r 1 @('\| decisões \| falhou.*cita D-9 que não existe\(m\) em architect/decisions/S1\.md.*copia o texto da D-2')
Put $p $pl ($h7 + "**Decisões do sprint:** D-1, D-2`n`n" + $b7 + "### Premissas`n- P1 · src tem a.ts · medido: ``ls src`` → a.ts`n- P2 · a margem é 16 px · não exercitada: nasce no passo 2 · verifica: dev em passo 4`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.53.7: plano que só cita as decisões passa' $r 0 @('\| decisões \| ok.*cita D-1, D-2; 2 decisão\(ões\) no sprint, 0 K no projeto, nenhuma copiada', '\| herdados \| n-a')
# v3.65.4 (regra 34): a decisão do sprint que chega à Task (citada, ou com a Task no Vale para) e prova os cenários por
# script do projeto, ou dispensa o aceite, sem a linha **Aceite:** no plano → reprova; com a linha, ou decisão só "todas"
# não citada, ou script do plugin, não.
$dec65 = "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Origem:** 🔺 GAP da T-041 · 2026-11-02`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n`n## D-2 — APK antes do accept`n**Vale para:** T-080 · **Origem:** 🔺 GAP da T-041`nReconstruir o APK com assembleDebug antes de todo accept da Task de ids de teste.`n"
Put $p '.team-project/architect/decisions/S1.md' ($dec65 + "`n## D-3 — Prova cruzada pelo executor do projeto`n**Vale para:** todas (prova pelo ``tools/prova.mjs``)`nO achado se dá por provado quando os passos dele passam.`n`n## D-4 — Alvo fora na Task de exportação`n**Vale para:** T-080`nCom o emulador fora, o dev não roda o accept; a prova é a captura.`n`n## D-5 — Rodada do aceite`n**Vale para:** todas`nOs cenários se provam pelo ``accept.ps1 -Only`` com os que falharam.`n")
$h654 = { param($extra) "# Plano`n**Cenários:** SC-014`n**Risco:** regra de negócio`n**Layout novo:** não`n$extra`n" + $b7 + $f7 }
Put $p $pl (& $h654 '**Decisões:** D-3')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.4: plano sem **Aceite:** que cita decisão de prova por script do projeto → reprova e aponta a linha' $r 1 @('\| aceite \| falhou \| o plano não tem a linha \*\*Aceite:\*\* e a D-3 prova os cenários por tools/prova\.mjs', 'a D-4 dispensa o aceite', '`\*\*Aceite:\*\* comando — `<cmd com \{scn\} e \{out\}>``')
Put $p $pl (& $h654 "**Decisões:** D-3`n**Aceite:** comando — ``node tools/prova.mjs {scn} {out}``")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.4: com **Aceite:** comando, a decisão de prova por script do projeto não reprova' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| ok \| executor do projeto', '^(?![\s\S]*\| aceite \| falhou)')
Put $p '.team-project/architect/decisions/S1.md' ($dec65 + "`n## D-3 — Prova cruzada pelo executor do projeto`n**Vale para:** todas (prova pelo ``tools/prova.mjs``)`nO achado se dá por provado quando os passos dele passam.`n`n## D-5 — Rodada do aceite`n**Vale para:** todas`nOs cenários se provam pelo ``accept.ps1 -Only`` com os que falharam.`n")
Put $p $pl (& $h654 '**Decisões:** D-5')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.65.4: decisão "todas" não citada e decisão que só cita script do plugin não reprovam' @{ Code = 0; Out = $r.Out } 0 @('\| aceite \| n-a \| o plano não dispensa o aceite')
Put $p '.team-project/architect/decisions/S1.md' $dec65
# v3.55.0 (A4): plano que corrige outra Task traz "### Testes herdados"; plano comum não é afetado.
$prem = "### Premissas`n- P1 · src tem a.ts · medido: ``ls src`` → a.ts`n- P2 · a margem é 16 px · não exercitada: nasce no passo 2 · verifica: dev em passo 4`n"
Put $p $pl ($h7 + "**Corrige:** T-040`n`n" + $b7 + $prem + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 A4: plano com **Corrige:** sem ### Testes herdados reprova' $r 1 @('\| herdados \| falhou.*corrige T-040 e não tem .### Testes herdados.')
Put $p $pl ($h7 + "**Corrige:** T-040`n`n" + $b7 + $prem + "`n### Testes herdados`n- ``tests/t040.spec.ts`` · a fixture troca content-desc por text`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 A4: com a seção e uma linha passa' $r 0 @('\| herdados \| ok.*1 linha\(s\) em ### Testes herdados \(T-040\)')
Put $p $pl ($h7 + "**Corrige:** T-040`n`n" + $b7 + $prem + "`n### Testes herdados`n- nenhum — a Task original não tem teste sobre a regra corrigida`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 A4: "nenhum — motivo" passa' $r 0 @('\| herdados \| ok')
Put $p $pl ($h7 + "**Corrige:** T-040`n`n" + $b7 + $prem + "`n### Testes herdados`n- nenhum`n" + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 A4: "nenhum" sem motivo reprova' $r 1 @('\| herdados \| falhou.*nenhum. sem motivo')
# v3.55.0 (F1, regra 32): "### Comandos da Task" conferida contra a lista da G14 + runCommands (o mesmo casamento por prefixo).
$script:autoCmds = $false
$gjPath = Join-Path $p '.team-project/guards.json'
$gjBefore = if (Test-Path -LiteralPath $gjPath) { [System.IO.File]::ReadAllText($gjPath, $utf8) } else { $null }
Put $p '.team-project/guards.json' '{ "runCommands": ["npm run test:alvo"], "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}" } }'
$planCmd = { param($cmds) Put $p $pl ($h7 + "`n" + $b7 + $prem + "`n### Comandos da Task`n" + $cmds + $f7) }
& $planCmd "- ``npm run test:alvo`` · testes node:test do alvo`n- ``git status`` · estado`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 F1: comando que o runCommands cobre por prefixo e o da lista base passam' $r 0 @('\| comandos \| ok.*todos os comandos da Task já estão na lista base ou em runCommands')
& $planCmd "- ``docker compose run --rm app npm test`` · testes em container`n- ``npm run test:alvo`` · alvo`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 F1: comando ausente de runCommands é listado como faltante (o prefixo a liberar), sem reprovar o plano' $r 0 @('\| comandos \| ok.*faltam em guards\.json → runCommands: docker compose run — o run\.ps1 pede', '^(?![\s\S]*faltam[^\n]*npm run test:alvo)')
& $planCmd "- nenhum além da lista base`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 F1: "nenhum além da lista base" passa' $r 0 @('\| comandos \| ok.*nenhum além da lista base')
# v3.78.1 (garden S9, T-144 e T-187): a conferência lê pela MESMA G14 — o script do plugin (nome solto ou caminho) e a leitura
# entre parênteses com propriedade não faltam; o comando novo do projeto, no mesmo plano, continua faltando.
& $planCmd ("- ``quality.ps1 -Id T-144 -Measure`` · a medida`n- ``powershell -NoProfile -File `"`${CLAUDE_PLUGIN_ROOT}/scripts/checks/verify.ps1`" -Task T-041 -Mode full`` · prova`n" +
    "- ``(Get-Content a.json -Raw | ConvertFrom-Json).duplicates`` · leitura`n- ``(Get-Content x.ts | Where-Object { `$_.Trim() -ne '' }).Count`` · linhas`n- ``npx jscpd src/app`` · detector novo`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.78.1 F1: script do plugin e leitura entre parênteses passam pela leitura da G14; só o comando novo falta' $r 0 @('\| comandos \| ok.*faltam em guards\.json → runCommands: npx jscpd — o run\.ps1 pede', '^(?![\s\S]*faltam[^\n]*(quality\.ps1|verify\.ps1|Get-Content|ConvertFrom-Json|Where-Object))')
& $planCmd "- ``quality.ps1 -Id T-144 -Measure`` · a medida`n- ``(Get-Content a.json -Raw | ConvertFrom-Json).duplicates`` · leitura`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.78.1 F1: plano só com script do plugin e leitura não tem o que liberar' $r 0 @('\| comandos \| ok.*todos os comandos da Task já estão na lista base ou em runCommands')
& $planCmd "- ``npm install left-pad`` · dependência`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 F1: comando de instalação reprova o plano (bloqueio da Task, degrau 1)' $r 1 @('\| comandos \| falhou.*npm install left-pad \(instalação\).*degrau 1')
Put $p $pl ($h7 + "`n" + $b7 + $prem + $f7)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.55.0 F1: plano sem ### Comandos da Task reprova' $r 1 @("\| comandos \| falhou.*plano sem '### Comandos da Task'")
if ($null -ne $gjBefore) { Put $p '.team-project/guards.json' $gjBefore } else { Remove-Item -LiteralPath $gjPath -Force -ErrorAction SilentlyContinue }
$script:autoCmds = $true
# Cartão do dev: a decisão "todas" entra em uma linha; a que vale só para outra Task, não.
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
Check 'v3.53.7: cartão traz as decisões do sprint que valem para a Task, uma linha cada' @{ Code = $r.Code; Out = $(if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }) } 0 @('\*\*Decisões do sprint\*\* \(`architect/decisions/S1\.md`', '- D-1 — Emulador fora do ar: Com o alvo fora do ar', '^(?![\s\S]*D-2 — APK)')
$dg = & { . (Join-Path $checks 'lib.ps1'); Get-DecisionsDigest $p '1' }; $e = $e0
Check 'v3.53.7: recorte da ficha traz todas as decisões, com a quem valem, para o Arquiteto citar' @{ Code = 0; Out = $dg } 0 @('## Decisões do sprint', 'D-1 — Emulador fora do ar · vale para todas', 'D-2 — APK antes do accept · vale para T-080', 'cite, não copie')
# v3.57.2 (note.md item 15, ocorrência 7): "nenhum aplicável — motivo" na linha **Cenários:** vale como "nenhum — motivo".
$nap = & { . (Join-Path $checks 'lib.ps1'); $a = Get-PlanScenarios "# P`n**Cenários:** nenhum aplicável — refatoração interna`n"; $b = Get-PlanScenarios "# P`n**Cenários:** nenhum — interno`n"; "A=$($a.None)|$($a.Reason) B=$($b.None)|$($b.Reason)" }; $e = $e0
Check 'v3.57.2 item 15: "nenhum aplicável — motivo" e "nenhum — motivo" na linha **Cenários:** do plano valem igual' @{ Code = 0; Out = $nap } 0 @('A=True\|refatoração interna B=True\|interno')
# v3.57.2 (note.md item 18, ocorrência 5): ChromeHeadless que não sobe por pasta temporária (Chrome órfão) não é "navegador não instalado".
$ef = & { . (Join-Path $checks 'lib.ps1'); 'T=' + (Get-EnvFailure "ERROR [launcher]: Cannot start ChromeHeadless`n[ERROR:file_util.cc] Failed to create a temp dir") + ' | N=' + (Get-EnvFailure 'ERROR [launcher]: No binary for ChromeHeadless browser') }; $e = $e0
Check 'v3.57.2 item 18: Chrome órfão (pasta temporária) tem mensagem própria; navegador ausente segue com a de instalar' @{ Code = 0; Out = $ef } 0 @('T=o ChromeHeadless não subiu por resto de rodada anterior.*Chrome órfão', 'N=o navegador headless não está instalado')

# v3.54 (decisões do stakeholder de 04/11): mutação declarada pela regra, com o trecho escrito pelo dev sobre o código real,
# e a margem do dev (defeito do próprio teste, CSS da regra do projeto) com as travas conferidas no close.
$p = Join-Path $tmp 'v354'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p '.gitignore' ".team-project/`n"
Put $p 'src/calc.ts' "export function soma(a, b) {`n  return a + b; // fim`n}`n"
Put $p 'tests/check.ps1' 'param($t) if ((Get-Content src/calc.ts -Raw) -match "a \+ b") { "Tests: 1 passed" } else { "Tests: 1 failed"; exit 1 }'
Put $p 'tests/other.ps1' '"Tests: 1 passed"'
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $p '.team-project/guards.json' '{ "verify": { "focused": "powershell -NoProfile -File tests/check.ps1 {tests}", "suite": "powershell -NoProfile -File tests/check.ps1 all" } }'
$pl = '.team-project/sprints/1/plan/T-041-export.md'
Edit-File (Join-Path $p $pl) '## 3. Ambiente' ("**Arquivos tocados:** ``src/calc.ts```n``tests/check.ps1```n``tests/other.ps1```n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · regra: somar deixa de ser soma (o resultado muda de operação)`n`n## 3. Ambiente")
$dvp = Join-Path $p '.team-project/sprints/1/delivery/T-041.md'
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### Gaps levantados`nnenhum`n"
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.54: mutação pela regra sem o trecho do dev: inconclusiva, com o que escrever' $r 1 @('M1 src/calc\.ts: inconclusivo — declarada pela regra \(somar deixa de ser soma.*sem o trecho do dev')
[System.IO.File]::AppendAllText($dvp, "`n## Entrega — T-041 (fim)`n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n", $utf8)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.54: com o trecho do dev no relatório, a mutação roda, é pega e leva a regra ao registro' $r 0 @('M1 src/calc\.ts: ok.*regra: somar deixa de ser soma.*trecho do dev: `a \+ b` → `a - b`')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54: close — R7-mutação ok pela linha do dev; sem ajuste na margem, R7-margem n-a' $r 0 @('\| R7-mutação \| ok.*M1', '\| R7-margem \| n-a')
[System.IO.File]::AppendAllText($dvp, "`n## Retomada`n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``// fim`` → ``// x```n", $utf8)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
Check 'v3.54: trecho do dev trocado na mesma árvore roda de novo (a última linha vale) — a decorativa não é pega' $r 1 @('M1 src/calc\.ts: falhou')
[System.IO.File]::AppendAllText($dvp, "`n### Ajustes na margem`n- A1 · teste · ``tests/check.ps1`` · a espera passou a aguardar o elemento antes de medir`n- A2 · css · ``src/calc.ts`` · botão de 40 para 44 px`n- A3 · teste · ``tests/other.ps1`` · referência de medida trocada para a janela`n- A4 · teste · ``tests/fora.ps1`` · x`n- ajuste solto sem formato`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54: margem sem as travas não fecha — teste com mutação não pega, CSS sem regra, teste sem mutação, fora da lista, linha solta' $r 1 @('\| R7-margem \| falhou.*A1: a\(s\) mutação\(ões\) M1 do teste tests/check\.ps1 não foram pegas.*A2: ajuste de CSS sem .regra:.*A3: o teste tests/other\.ps1 não tem mutação no plano.*A4: tests/fora\.ps1 fora de \*\*Arquivos tocados:\*\*', 'linha fora do formato', 'Não fecha')
Put $p '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n### Ajustes na margem`n- A1 · teste · ``tests/check.ps1`` · a espera passou a aguardar o elemento antes de medir`n- A2 · css · ``src/calc.ts`` · botão de 40 para 44 px · regra: standards/ui.md §3 (alvo de toque 44 px)`n"
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54: margem com as travas fecha — teste ajustado com a mutação pega na árvore final, CSS com a regra citada' $r 0 @('\| R7-margem \| ok.*2 ajuste\(s\).*A1 teste \(M1 pegas\).*A2 css \(standards/ui\.md §3')
# v3.54.1 (carta do sprint 5 do garden, item 2): margem stub — spec que já existia, fora da lista, que monta um arquivo do
# plano e ganhou o stub da dependência nova. Alterado sem a linha, não fecha; com ela, fecha; o que não monta nada é GAP.
$ErrorActionPreference = 'Continue'
Put $p 'tests/calc.render.spec.ts' "import { soma } from '../src/calc';`n// casos`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm spec 2>$null
$ErrorActionPreference = 'Stop'
Put $p 'tests/calc.render.spec.ts' "import { soma } from '../src/calc';`n// stub do FornecedorService`n// casos`n"
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54.1: spec fora da lista que monta arquivo do plano, alterado sem a linha stub → R7-margem não fecha' $r 1 @('\| R7-margem \| falhou.*tests/calc\.render\.spec\.ts \(teste fora da lista que monta src/calc\.ts\) foi alterado sem linha')
# v3.60.1 (sprint 6 do garden, T-093): o mesmo arquivo, já alterado quando a Task começou (retrato do run.ps1 start) e igual
# desde então, não é da Task — o close não o cobra; mexido depois do retrato, volta a cobrar.
$frg = Join-Path $p '.team-project/sprints/1/handoff/T-041-alheios.json'
$sha1 = [System.Security.Cryptography.SHA1]::Create(); $hsh = ([BitConverter]::ToString($sha1.ComputeHash([System.IO.File]::ReadAllBytes((Join-Path $p 'tests/calc.render.spec.ts')))) -replace '-', '').ToLowerInvariant(); $sha1.Dispose()
Put $p '.team-project/sprints/1/handoff/T-041-alheios.json' ('{ "task": "T-041", "at": "2026-11-15 10:00:00", "files": { "tests/calc.render.spec.ts": "' + $hsh + '" } }')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.60.1: arquivo alterado antes da Task e igual desde então não trava o R7-margem' @{ Code = $r.Code; Out = $r.Out } 0 @('^(?![\s\S]*foi alterado sem linha)')
Put $p '.team-project/sprints/1/handoff/T-041-alheios.json' '{ "task": "T-041", "at": "2026-11-15 10:00:00", "files": { "tests/calc.render.spec.ts": "0000" } }'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.60.1: alterado depois do retrato do start, volta a ser da Task — R7-margem cobra' $r 1 @('\| R7-margem \| falhou.*tests/calc\.render\.spec\.ts \(teste fora da lista que monta src/calc\.ts\) foi alterado sem linha')
Remove-Item -LiteralPath $frg -Force
[System.IO.File]::AppendAllText($dvp, "- A3 · stub · ``tests/calc.render.spec.ts`` · stub do FornecedorService (inject novo em src/calc.ts)`n- A4 · stub · ``tests/other.ps1`` · x`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54.1: stub de teste que não monta arquivo do plano é GAP; o declarado deixa de ser cobrado' $r 1 @('\| R7-margem \| falhou.*A4: tests/other\.ps1 não é teste existente que cita um arquivo', '^(?![\s\S]*foi alterado sem linha)')
Edit-File $dvp "- A4 · stub · ``tests/other.ps1`` · x`n" ''
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.54.1: margem stub com a linha fecha' $r 0 @('\| R7-margem \| ok.*3 ajuste\(s\).*A3 stub \(tests/calc\.render\.spec\.ts monta src/calc\.ts\)')
# v3.65.0 (decisão Q1 do stakeholder): o C1 confere os arquivos mudados × o plano — o que escapou da G9 aparece na linha
# R4-arquivos (reprova o R4, não trava o close: o QA decide no portão); a margem declarada não conta.
Put $p 'src/extra.ts' "export const x = 1;`n"
# a árvore mudou: sem o verify de novo, o R7-verify (que bloqueia) reprovaria antes — o caso mede só o R4-arquivos
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.65.0 Q1: arquivo alterado fora de **Arquivos tocados:** e fora da margem → R4-arquivos falhou com o caminho; o close não trava por ele' $r 0 @('\| R4-arquivos \| falhou \| \d+ arquivo\(s\) alterado\(s\) fora de \*\*Arquivos tocados:\*\*.*`src/extra\.ts`', '^(?![\s\S]*R4-arquivos[^\r\n]*tests/calc\.render\.spec\.ts)')
Remove-Item -LiteralPath (Join-Path $p 'src/extra.ts') -Force
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'mutation', '-Plan', $pl, '-Root', $p)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.65.0 Q1: sem o arquivo fora do plano, a linha R4-arquivos não o cita' $r 0 @('\| R4-arquivos \| (ok|falhou)', '^(?![\s\S]*src/extra\.ts)')
# v3.55.0 (A3): margem fixture — fecha com a regra do padrão de ids; sem regra e com dump inexistente não fecha.
[System.IO.File]::AppendAllText($dvp, "- A7 · fixture · ``tests/check.ps1`` · content-desc trocado por text na fixture · regra: standards/test-ids.md §4 (id é o seletor)`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 A3: fixture com a regra do padrão de ids fecha' $r 0 @('\| R7-margem \| ok.*A7 fixture \(standards/test-ids\.md')
Edit-File $dvp "- A7 · fixture · ``tests/check.ps1`` · content-desc trocado por text na fixture · regra: standards/test-ids.md §4 (id é o seletor)`n" "- A7 · fixture · ``tests/check.ps1`` · content-desc trocado por text na fixture`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 A3: fixture sem regra não fecha' $r 1 @('\| R7-margem \| falhou.*A7: ajuste de fixture sem .regra:')
Edit-File $dvp "content-desc trocado por text na fixture`n" "content-desc trocado por text na fixture · regra: dump .team-project/operator/5/T-071/dump-que-nao-existe.xml`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 A3: fixture com dump inexistente não fecha' $r 1 @('\| R7-margem \| falhou.*A7: o dump citado na regra não existe: \.team-project/operator/5/T-071/dump-que-nao-existe\.xml')
Edit-File $dvp "- A7 · fixture · ``tests/check.ps1`` · content-desc trocado por text na fixture · regra: dump .team-project/operator/5/T-071/dump-que-nao-existe.xml`n" ''
# v3.55.0 (A1): linha fora do formato (sem crases) não esconde as outras travas — a saída traz o formato E a falta de mutação.
[System.IO.File]::AppendAllText($dvp, "- A5 · teste · tests/other.ps1 · mudou a referência`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.55.0: A1 — linha sem crases devolve o formato e a falta de mutação numa única saída (v3.64.0: o formato lido vira aviso; a trava segue reprovando)' $r 1 @('\| R7-margem \| falhou.*A5: o teste tests/other\.ps1 não tem mutação no plano.*aviso: linha A5 fora do formato \(lida assim mesmo\).*tests/other\.ps1')
Edit-File $dvp "- A5 · teste · tests/other.ps1 · mudou a referência`n" ''
# v3.55.0 (A2): plano com "sem prova:" — ajuste de teste vai direto ao GAP, com a mensagem que diz isso.
# v3.67.3 (garden S7, T-101): só a linha da §6 que começa por "sem prova:", e só para o arquivo que ela nomeia.
Edit-File (Join-Path $p $pl) '## 3. Ambiente' "## 6. Testes (isenções)`n- sem prova: ``tests/check.ps1`` — teste node:test fora do verificador`n`n## 3. Ambiente"
[System.IO.File]::AppendAllText($dvp, "- A6 · teste · ``tests/check.ps1`` · fixture trocada`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.55.0: A2 — plano em sem prova: ajuste de teste não passa pela margem, abre GAP' $r 1 @('\| R7-margem \| falhou.*A6: a §6 do plano declara .sem prova: tests/check\.ps1.*GAP com esta linha')
Edit-File (Join-Path $p $pl) '- sem prova: `tests/check.ps1` — teste node:test fora do verificador' '- sem prova: `other.ps1` — teste node:test fora do verificador'
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.67.3: sem prova de OUTRO arquivo (pelo nome) não barra o ajuste deste — segue para a trava da mutação' $r 0 @('\| R7-margem \| ok.*A6 teste \(M1 pegas\)')
Edit-File (Join-Path $p $pl) '- sem prova: `other.ps1` — teste node:test fora do verificador' "**Decisão do GAP:** as linhas de isenção (rótulo 'sem prova: …') viraram M1."
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.67.3: o rótulo citado no meio do texto de uma decisão do plano não é isenção' $r 0 @('\| R7-margem \| ok.*A6 teste \(M1 pegas\)')
# v3.67.3 (garden S7, T-102b): o bloco **Mutações:** colado sob a margem, sem título — as linhas M<k> não são ajuste.
[System.IO.File]::AppendAllText($dvp, "`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- A9 solto depois das mutações`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.67.3: linhas M<k> sob a margem (bloco **Mutações:** sem título) não são lidas como ajuste fora do formato' $r 0 @('\| R7-margem \| ok.*A6 teste \(M1 pegas\)', '^(?![\s\S]*fora do formato)')
Edit-File $dvp "`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n- A9 solto depois das mutações`n" ''
Edit-File (Join-Path $p $pl) "## 6. Testes (isenções)`n**Decisão do GAP:** as linhas de isenção (rótulo 'sem prova: …') viraram M1.`n`n## 3. Ambiente" "sem prova: teste node:test fora do verificador`n`n## 3. Ambiente"
Edit-File $dvp "- A6 · teste · ``tests/check.ps1`` · fixture trocada`n" ''
# plan.ps1: o trecho literal só quando já existe no código; a regra diz o que quebra.
Put $p $pl ("# Plano`n**Cenários:** nenhum — interno`n**Risco:** regra de negócio`n`n**Arquivos tocados:** ``src/calc.ts```n``src/novo.ts```n``tests/check.ps1```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n| Pré-requisito | Comando | Saída real |`n|---|---|---|`n| Node | node -v | v20 |`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a * b`` → ``a / b```n- M2 · teste ``tests/check.ps1`` · ``src/novo.ts`` · ``x > 1`` → ``x >= 1```n- M3 · teste ``tests/check.ps1`` · ``src/novo.ts`` · regra: curta`n- M4 · teste ``tests/check.ps1`` · ``src/calc.ts`` · ``a + b`` → ``a - b```n`n## 9. Onde parar`n- Pré-requisito ausente`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.54: plano com trecho adivinhado (inexistente no código ou em arquivo novo) e regra vazia reprova; trecho que já existe passa' $r 1 @('\| mutação \| falhou.*M1: o trecho ainda não existe em src/calc\.ts — declare pela regra.*M2: o trecho ainda não existe em src/novo\.ts.*M3: .regra:. vazia ou curta', '^(?![\s\S]*M4: o trecho)')

# v3.54.1 (carta do sprint 5 do garden, item 2): plano reconferido com a construção no meio — a contagem escrita antes dela
# vale também pelo último commit; número que não bate em nenhum dos dois segue reprovando.
$plc = '.team-project/sprints/1/plan/T-099-contagem.md'
$calc0 = [System.IO.File]::ReadAllText((Join-Path $p 'src/calc.ts'), $utf8)
Put $p 'src/calc.ts' ($calc0 + "export const soma2 = soma;`n")
Put $p $plc "# Plano`n**Cenários:** nenhum — interno`n**Risco:** interface simples`n`n**Arquivos tocados:** ``src/calc.ts```n`n## 6. Testes`n`n### Premissas`n- Contagem: ``soma`` em ``src/*.ts`` → 1`n`n## 9. Onde parar`n- x`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $plc, '-Root', $p)
Check 'v3.54.1: contagem que bate no último commit (a árvore já tem a construção) passa' @{ Code = 0; Out = $r.Out } 0 @('\| contagem \| ok.*1 pelo último commit')
Edit-File (Join-Path $p $plc) '→ 1' '→ 3'
$r = Invoke-Check 'plan.ps1' @('-Plan', $plc, '-Root', $p)
Check 'v3.54.1: contagem que não bate nem na árvore nem no último commit reprova' @{ Code = 0; Out = $r.Out } 0 @('\| contagem \| falhou.*o plano diz 3, a recontagem dá 2')
Put $p 'src/calc.ts' $calc0
# run.ps1 start: plano acima do teto não vai ao dev; com a construção começada, troca do trecho superado (sem divisão).
Put $p $pl ("# Plano`n**Arquivos tocados:** ``src/calc.ts```n" + ('x' * 32000))
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.54.1: start com plano acima do teto e construção começada → Arquiteto troca o trecho superado, sem divisão' $r 2 @('tem\s+[\d.,]+\s+KB', 'Task\s+não\s+se\s+divide', 'Substitua\s+no\s+plano\s+o\s+texto')
Remove-Item -LiteralPath $dvp -Force
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.54.1: start com plano acima do teto antes da construção → divisão pelo next' $r 2 @('vai\s+à\s+divisão\s+antes\s+do\s+dev')

# v3.55.0 (F2): comandos dos planos — o start para uma vez com os faltantes; o allow grava em runCommands (resto do guards.json
# intacto) e no run-log; o mesmo comando não é perguntado de novo; negado volta ao Arquiteto; instalação não passa.
$p = Join-Path $tmp 'cmds'; New-Project $p
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Put $p '.team-project/guards.json' "{`n  `"verify`": { `"suite`": `"x`" }`n}`n"
$plF = Join-Path $p '.team-project/sprints/1/plan/T-041-export.md'
$planBase = [System.IO.File]::ReadAllText($plF, $utf8)
[System.IO.File]::WriteAllText($plF, $planBase.TrimEnd() + "`n`n### Comandos da Task`n- ``docker compose run --rm app npm test`` · testes em container`n- ``aapt dump badging app.apk`` · leitura do apk`n- ``git status`` · estado`n", $utf8)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 F2: start com comandos que a G14 não libera para antes do dev e lista os prefixos faltantes de todos os planos da História' $r 2 @('PARADA ÚNICA', 'docker compose run\s+\(T-041', 'aapt dump badging\s+\(T-041', 'UM formulário', 'run\.ps1 allow -Commands', '^(?![\s\S]*dispatch: developer)')
$r = Invoke-Check 'run.ps1' @('allow', '-Commands', 'npm install left-pad', '-Root', $p)
Check 'v3.55.0 F2: allow recusa comando de instalação (não entra no run)' $r 2 @('instalação, rede, push e destrutivo não entram no run')
# v3.64.1 (sprint 6 do projeto piloto, 19/11): o script do plugin não vai a runCommands, nem pelo nome nem pelo caminho do cache.
$r = Invoke-Check 'run.ps1' @('allow', '-Commands', "& 'C:\Users\x\.claude\plugins\cache\team\team\3.64.0\accept.ps1'; verify.ps1", '-Root', $p)
$gj641 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/guards.json'), $utf8)
Check 'v3.64.1: allow recusa script do plugin (caminho do cache com a versão, ou o nome solto) e não grava nada' @{ Code = $r.Code; Out = $r.Out + "`n" + $gj641 } 2 @('script do plugin não vai a runCommands', 'a mensagem da G14 traz o certo', '^(?![\s\S]*plugins\\cache[^\r\n]*"\s*\])', '^(?![\s\S]*"verify\.ps1")')
$r = Invoke-Check 'run.ps1' @('allow', '-Commands', 'docker compose run', '-Deny', 'aapt dump badging', '-By', 'Marco', '-Root', $p)
$gjAfter = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/guards.json'), $utf8)
$rlAfter = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/run-log.md'), $utf8)
Check 'v3.55.0 F2: allow grava o liberado em runCommands (verify intacto), registra quem autorizou e nega o resto' @{ Code = $r.Code; Out = $r.Out + "`n" + $gjAfter + "`n" + $rlAfter } 0 @('1 liberado\(s\)', '1 negado\(s\)', '"runCommands": \["docker compose run"\]', '"verify": \{ "suite": "x" \}', 'liberou: docker compose run.*autorizado por Marco', 'negou: aapt dump badging')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 F2: comando negado volta ao Arquiteto — o start não dispara o dev e não pergunta de novo o que já foi decidido' $r 2 @('stakeholder negou \(aapt dump badging\)', 'Arquiteto', '^(?![\s\S]*PARADA ÚNICA)')
[System.IO.File]::WriteAllText($plF, $planBase.TrimEnd() + "`n`n### Comandos da Task`n- ``docker compose run --rm app npm test`` · testes em container`n- ``git status`` · estado`n", $utf8)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.55.0 F2: com o comando liberado e o negado fora do plano, o start segue sem nova parada' $r 0 @('dispatch: developer · T-041', 'prompt do dev')
# v3.78.1 (garden S9, T-144: formulário, allow recusado, formulário de novo): o script do plugin no plano não abre a parada.
[System.IO.File]::WriteAllText($plF, $planBase.TrimEnd() + "`n`n### Comandos da Task`n- ``quality.ps1 -Id T-041 -Measure`` · a medida`n- ``(Get-Content q.json -Raw | ConvertFrom-Json).duplicates`` · leitura`n", $utf8)
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.78.1 F2: plano com script do plugin e leitura entre parênteses — o start segue sem a parada única' $r 0 @('dispatch: developer · T-041', '^(?![\s\S]*PARADA ÚNICA)')

# v3.54.1 (carta do sprint 5 do garden, item 1): serial de rede — o pré-voo religa (adb connect) antes de reprovar e separa
# porta recusada, aparelho offline e tempo ligado; o reparo religa em laço em vez do wait-for-device (adb falso).
$hs4 = Join-Path $tmp 'android-rede.ps1'
[System.IO.File]::WriteAllText($hs4, @'
param([string]$Adapter, [string]$Case)
$ErrorActionPreference = 'Stop'
. $Adapter
$script:Serial = if ($Case -eq 'local') { 'emulator-5554' } else { 'localhost:5555' }
$script:AdCfg = [pscustomobject]@{ package = 'br.x'; maxUptimeHours = 3 }
function Start-Sleep { }
$script:conn = $false; $script:tries = 0; $script:log = New-Object Collections.Generic.List[string]
function AdbT([int]$Sec, [string[]]$A) {
    $script:AdbTimeout = ''; $k = @($A) -join ' '; $script:log.Add($k)
    if ($k -eq 'devices') { if ($script:conn) { return @('List of devices attached', "localhost:5555`t$(if ($Case -eq 'offline') { 'offline' } else { 'device' })") }; return @('List of devices attached') }
    if ($k -like 'connect *') { $script:tries++; if ($Case -eq 'recusa' -or ($Case -eq 'reparo' -and $script:tries -lt 3)) { return @("failed to connect to 'localhost:5555': Connection refused") }; $script:conn = $true; return @('connected to localhost:5555') }
    if ($k -eq 'shell getprop sys.boot_completed') { return @('1') }
    if ($k -eq 'shell screencap -p | wc -c') { return @('50000') }
    if ($k -eq 'exec-out cat /sdcard/ui.xml') { return @('<?xml version="1.0"?><hierarchy></hierarchy>') }
    if ($k -eq 'shell cat /proc/uptime') { if ($Case -eq 'uptime') { return @('21600.5 100') }; return @('100.5 100') }
    return @()
}
if ($Case -eq 'reparo') { $w = Wait-AndroidSerial 180; "WAIT=[$w] TRIES=$($script:tries)" } else { $h = Test-AndroidHealth; "HEALTH=[$h]" }
'LOG=' + ($script:log -join ' | ')
'@, $utf8)
$hn = { param($case) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs4 -Adapter (Join-Path $checks 'targets/android.ps1') -Case $case 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $hn 'perdida'
Check 'v3.54.1: conexão do adb perdida com o emulador no ar → religada no pré-voo, alvo pronto' $r 0 @('religada com adb connect', 'HEALTH=\[\]', 'LOG=devices \| connect localhost:5555 \| devices')
$r = & $hn 'recusa'
Check 'v3.54.1: porta recusada → emulador ou container fora (não "nenhum aparelho")' $r 0 @("HEALTH=\[o emulador \(ou o container dele\) está fora: a porta localhost:5555 recusou o adb connect \(failed to connect")
$r = & $hn 'offline'
Check 'v3.54.1: conexão aceita com o aparelho offline → iniciando ou travado' $r 0 @("HEALTH=\[a conexão do adb com localhost:5555 foi aceita, mas o aparelho está 'offline'")
$r = & $hn 'uptime'
Check 'v3.54.1: religado e ligado acima do limite → a causa real (tempo ligado), não "fora"' $r 0 @('religada', 'HEALTH=\[o emulador está ligado há 6 h \(limite 3 h\)')
$r = & $hn 'local'
Check 'v3.54.1: serial local (emulator-5554) sem aparelho → sem adb connect, mensagem de antes' $r 0 @('HEALTH=\[nenhum emulador ou aparelho conectado', '^(?![\s\S]*connect localhost)')
$r = & $hn 'reparo'
Check 'v3.54.1: reparo de serial de rede religa em laço até o aparelho voltar (não wait-for-device)' $r 0 @('WAIT=\[\] TRIES=3', '^(?![\s\S]*wait-for-device)')

# v3.65.3 (garden SC-204): font-scale com o valor mudado espera a WebView trocar de página (o app recriado) antes do ready;
# valor igual, ou sem DevTools ligado, não espera. O valor vai ao aparelho com ponto decimal, em qualquer cultura.
$hs5 = Join-Path $tmp 'android-fonte.ps1'
[System.IO.File]::WriteAllText($hs5, @'
param([string]$Adapter, [string]$Case)
$ErrorActionPreference = 'Stop'
. $Adapter
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]'pt-BR'
$script:Serial = 'emulator-5554'; $script:CdpPort = if ($Case -eq 'semcdp') { $null } else { 9555 }
function Start-Sleep { }
$script:log = New-Object Collections.Generic.List[string]; $script:polls = 0
function AdbT([int]$Sec, [string[]]$A) { $k = @($A) -join ' '; $script:log.Add($k); if ($k -eq 'shell settings get system font_scale') { if ($Case -eq 'igual') { return @('0.85') }; return @('1.0') }; return @() }
function Invoke-RestMethod { $script:polls++; $id = if ($Case -eq 'muda' -and $script:polls -ge 3) { 'NOVA' } else { 'VELHA' }; return @([pscustomobject]@{ type = 'page'; id = $id }) }
$t = [datetime]::UtcNow; Set-AndroidFontScale 0.85; $ms = ([datetime]::UtcNow - $t).TotalMilliseconds
"POLLS=$($script:polls) RAPIDO=$($ms -lt 1500)"
'LOG=' + ($script:log -join ' | ')
'@, $utf8)
$hf = { param($case) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs5 -Adapter (Join-Path $checks 'targets/android.ps1') -Case $case 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $hf 'muda'
Check 'v3.65.3: font-scale com valor novo espera a página do /json mudar e volta assim que muda (valor com ponto decimal)' $r 0 @('POLLS=3 RAPIDO=True', 'settings put system font_scale 0\.85')
$r = & $hf 'naorecria'
Check 'v3.65.3: font-scale com valor novo num app que não recria a página espera o prazo e segue' $r 0 @('POLLS=([5-9]|\d{2,})\b', 'settings put system font_scale 0\.85')
$r = & $hf 'igual'
Check 'v3.65.3: font-scale com o valor atual não consulta o /json' $r 0 @('POLLS=0 RAPIDO=True', 'settings put system font_scale 0\.85')
$r = & $hf 'semcdp'
Check 'v3.65.3: font-scale sem DevTools ligado (uiautomator) segue como antes' $r 0 @('POLLS=0 RAPIDO=True')

# v3.54.2 (carta do sprint 5 do garden, item 4): Task sem marcador (recém-entrada no Sprint Backlog) aparece em ⬜ A fazer;
# a 🔴 traz o motivo curto ao lado.
$p = Join-Path $tmp 'v3542-quadro'; New-Project $p
Put $p '.team-project/sprints/1/kanban.md' ("# Kanban — Sprint 1`n`n## Kanban`n`n| x |`n|---|`n`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/burndown.md'), $utf8).Replace('# Burndown — Sprint 1', ''))
Remove-Item -LiteralPath (Join-Path $p '.team-project/sprints/1/burndown.md') -Force
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "$($e.todo) T-041a" 'T-041a'
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'prova no alvo pendente — emulador fora', '-Root', $p)
# v3.59.0: o quadro em lista por etapa, com o nome de negócio e o código no fim; a parada traz o motivo em frase simples.
Check 'v3.54.2: quadro — Task sem marcador em Na fila; 🔴 com o motivo ao lado (v3.59.0: em frase simples)' @{ Code = $r.Code; Out = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/kanban.md'), $utf8) } 0 @("\*\*$($e.todo) Na fila \(1\)\*\*\r?\n- Exportar o resultado da análise — parte 2 de 2 \(T-041a\)", '\*\*\S+ Paradas \(1\)\*\*\r?\n- Exportar o resultado da análise — parte 1 de 2 \(T-041\) — falta testar no app rodando: o ambiente de teste caiu')
# v3.59.0: o "## Resumo" em palavras simples no topo e o registro técnico no fim, sob "## Detalhe técnico" — só move seções
# inteiras (o Registro e a Série ficam iguais) e regravar de novo não muda a ordem nem duplica.
$kbp = Join-Path $p '.team-project/sprints/1/kanban.md'
# v3.60.0: a Série e o Registro já foram ao consumption.md (o mark.ps1 acima regravou o kanban) — o "não muda" se confere lá.
$csp = Join-Path $p '.team-project/sprints/1/consumption.md'
$kb1 = [System.IO.File]::ReadAllText($csp, $utf8)
$null = Invoke-Check 'kanban.ps1' @('-Root', $p)
$kb2 = [System.IO.File]::ReadAllText($kbp, $utf8); $cs2 = [System.IO.File]::ReadAllText($csp, $utf8)
$heads = (@([regex]::Matches($kb2, '(?m)^## ([^\r\n]+)') | ForEach-Object { $_.Groups[1].Value.Trim() }) -join ' > ')
$reg1 = [regex]::Match($kb1, '(?ms)^## Registro de transi.*?(?=^## |\z)').Value.TrimEnd(); $reg2 = [regex]::Match($cs2, '(?ms)^## Registro de transi.*?(?=^## |\z)').Value.TrimEnd()
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$news1 = $r.Out
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'qa', '-Root', $p)
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'estado de partida — tela Login', '-Root', $p)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
$news2 = $r.Out
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
Check 'v3.59.0: next — PARA O STAKEHOLDER: em toda ação; o que parou desde o next anterior abre a fala, uma vez, em frase simples' @{ Code = 0; Out = "N1=[$news1]`nN2=[$news2]`nN3=[$($r.Out)]" } 0 @('N1=\[[\s\S]*PARA O STAKEHOLDER: (?!Pronto|Parou)', 'N2=\[[\s\S]*PARA O STAKEHOLDER: Parou: Exportar o resultado da análise — parte 1 de 2 \(T-041\) — o teste no app não encontra a tela por onde começa; precisa de uma decisão\. ', 'N3=\[(?![^\]]*Parou:)[\s\S]*PARA O STAKEHOLDER: ')
Check 'v3.59.0: kanban.md — Resumo no topo, quadro, depois o Detalhe técnico; v3.60.0: o Burndown depois do quadro, a Série e o Registro no consumption.md; regravar não duplica nem muda o Registro' @{ Code = 0; Out = "HEADS=$heads`nREG=$($reg1 -eq $reg2 -and $reg1.Length -gt 0)`n$kb2" } 0 @('(?m)^HEADS=Resumo > Kanban > Depois das Tasks > Burndown > Detalhe técnico > Rodadas\r?$', 'REG=True', '- \*\*Andamento:\*\* 0 de 2 partes prontas \(cerca de 0% do trabalho estimado\)', '- \*\*Parado \(1\):\*\* Exportar o resultado da análise — parte 1 de 2 \(T-041\) — falta testar no app rodando', '- \*\*A seguir:\*\* Exportar o resultado da análise — parte 2 de 2 \(T-041a\)')

# v3.54.2 (item 3): espera de um accept que só falha — o next mostra o avanço (progress.json do mesmo processo) e, sem nenhum
# cenário passando em 15 min, SEM AVANÇO (a captura de falha contava como sinal de vida: T-063, 50 min esperando).
$p = Join-Path $tmp 'v3542-avanco'; New-Project $p
Put $p '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') '[`plan/T-041a-x.md`](plan/)' '[`plan/T-041a-x.md`](plan/T-041a-x.md)'
$slp = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 600' -PassThru -WindowStyle Hidden
try {
    Put $p '.team-project/.target-lock' ('{"target":"android","owner":"accept T-041","pid":' + $slp.Id + ',"desde":"' + (Get-Date).AddMinutes(-25).ToString('yyyy-MM-dd HH:mm:ss') + '"}')
    Put $p '.team-project/accept/1/T-041/progress.json' ('{ "task": "T-041", "pid": ' + $slp.Id + ', "total": 7, "passed": 0, "failed": 3, "streak": 3, "last": { "id": "SC-117", "status": "FALHOU", "detail": "tag não encontrada: tab-button-estufa [tela: br.x/.IntroActivity · ids: intro.pular · textos: Bem-vindo(a) à Horta]", "shot": ".team-project/accept/1/T-041/shots/SC-117-falha.png" } }')
    $r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
    Check 'v3.54.2: espera de accept mostra cenários passados/falhados e SEM AVANÇO com a tela da última falha' $r 3 @('cenários: 0 passaram, 3 falharam de 7 \(3 seguidos\); último: SC-117 — tag não encontrada', 'SEM AVANÇO: 3 cenário\(s\) falharam e nenhum passou em 2\d min', 'textos: Bem-vindo\(a\) à Horta')
    Put $p '.team-project/accept/1/T-041/progress.json' ('{ "task": "T-041", "pid": ' + $slp.Id + ', "total": 7, "passed": 2, "failed": 1, "streak": 1, "last": { "id": "SC-118", "status": "FALHOU", "detail": "x", "shot": "" } }')
    $r = Invoke-Check 'run.ps1' @('next', '-Root', $p)
    Check 'v3.54.2: accept com cenário passando não é SEM AVANÇO' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'SEM AVANÇO') { "`nSEMAVANCO" } else { '' }) } 3 @('cenários: 2 passaram, 1 falharam de 7', '^(?![\s\S]*SEMAVANCO)')
} finally { Stop-Process -Id $slp.Id -Force -ErrorAction SilentlyContinue }

# v3.54.2 (item 3): o estado de partida é uma massa declarada — o -ParseOnly do QA reprova baseline fora de seeds.
$p = Join-Path $tmp 'v3542-baseline'; New-Project $p
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "scenario SC-014 x`nlaunch`nassert-exists a.b`n"
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "baseline": "sem-intro", "seeds": { "outra": "exit 0" } } } }'
$r = Invoke-Check 'accept.ps1' @('-ParseOnly', '-Root', $p)
Check 'v3.54.2: baseline que não é massa de seeds reprova o -ParseOnly' $r 2 @("targets\.android\.baseline 'sem-intro' não é uma massa de targets\.android\.seeds")
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "baseline": "sem-intro", "seeds": { "sem-intro": "exit 0" } } } }'
$r = Invoke-Check 'accept.ps1' @('-ParseOnly', '-Root', $p)
Check 'v3.54.2: baseline declarada passa no -ParseOnly' $r 0 @('1 cenário\(s\) válidos')

# v3.56.0 H1 (sprint 5 do garden #32): -Only valida só os cenários pedidos (e os erros do arquivo).
$p = Join-Path $tmp 'v3560-only'; New-Project $p
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "scenario SC-1 válido`nlaunch`nassert-exists a.b`n`nscenario SC-2 sem assert`nlaunch`n"
$r = Invoke-Check 'accept.ps1' @('-ParseOnly', '-Only', 'SC-1', '-Root', $p)
Check 'v3.56.0 H1: -Only SC-1 passa com SC-2 inválido no mesmo arquivo (aviso de uma linha)' $r 0 @('1 erro\(s\) em cenários fora do -Only', '1 cenário\(s\) válidos.*SC-1')
$r = Invoke-Check 'accept.ps1' @('-ParseOnly', '-Only', 'SC-2', '-Root', $p)
Check 'v3.56.0 H1: -Only SC-2 reprova pelo próprio erro' $r 2 @('cenário SC-2 sem nenhum assert')
Put $p '.team-project/quality-assurance/scenarios/H-015.scn' "tap antes`nscenario SC-3 x`nlaunch`nassert-exists a.b`n"
$r = Invoke-Check 'accept.ps1' @('-ParseOnly', '-Only', 'SC-1', '-Root', $p)
Check 'v3.56.0 H1: erro do arquivo (passo antes do primeiro scenario) continua reprovando com -Only' $r 2 @("passo antes do primeiro 'scenario'")

# v3.56.0 H2 (sprint 5 do garden #28, #33, #38…): o cartão e o despacho seguem os cenários do plano, não os do backlog.
$p = Join-Path $tmp 'v3560-cenarios-plano'; New-Project $p
Put $p '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') 'SC-014 (novo)' 'SC-014 (novo) · SC-016'
Put $p '.team-project/quality-assurance/scenarios/H-014.scn' "scenario SC-014 Exporta`nlaunch`nassert-exists a.b`n`nscenario SC-016 Outro`nlaunch`nassert-exists a.c`n"
Put $p '.team-project/quality-assurance/scenarios/H-099.scn' "scenario SC-900 Outra história`nlaunch`n"
$plT = Join-Path $p '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($plT, ("# Plano`n**Cenários:** SC-014`n" + [System.IO.File]::ReadAllText($plT, $utf8).Substring(1)), $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
$ct = if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }
Check 'v3.56.0 H2: backlog SC-014 e SC-016, plano SC-014 → cartão só com SC-014 e -Scenarios do .scn da História' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'SC-016') { "`nTEM-016" }) } 0 @('\*\*Cenários \(do plano\):\*\* SC-014 — `accept\.ps1 -Task T-041 -Scenarios \.team-project/quality-assurance/scenarios/H-014\.scn -Only SC-014`', '^(?![\s\S]*TEM-016)', '^(?![\s\S]*H-099)')
Edit-File (Join-Path $p '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
$rl = Join-Path $p '.team-project/sprints/1/run-log.md'
Check 'v3.56.0 H2: start manda o accept do plano, diz que o plano manda e registra a divergência no run-log (sem formulário)' @{ Code = $r.Code; Out = $r.Out + "`n" + $(if (Test-Path -LiteralPath $rl) { [System.IO.File]::ReadAllText($rl, $utf8) } else { '' }) } 0 @('accept\.ps1 -Task T-041 -Scenarios \S+H-014\.scn -Only SC-014 no alvo', 'o plano manda — ordem do cartão que contradiga o plano é 🔺 GAP de processo', '\| T-041 \| cenários: o plano manda \(SC-014\) \| backlog: SC-014, SC-016')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.56.0 H2: a divergência entra uma vez só no run-log' @{ Code = 0; Out = "N=" + ([regex]::Matches([System.IO.File]::ReadAllText($rl, $utf8), 'cenários: o plano manda')).Count } 0 @('N=1$')
[System.IO.File]::WriteAllText($plT, [System.IO.File]::ReadAllText($plT, $utf8).Replace('**Cenários:** SC-014', '**Cenários:** nenhum — o GAP tirou a prova de tela'), $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.56.0 H2: plano com "nenhum — motivo" → cartão sem linha de accept' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'accept\.ps1 -Task') { "`nTEM-ACCEPT" }) } 0 @('\*\*Cenários \(do plano\):\*\* nenhum no alvo', '^(?![\s\S]*TEM-ACCEPT)')
# v3.57.0 (item 9): o envelope de medidas do plano vai ao cartão, com a regra de um GAP por Task.
[System.IO.File]::WriteAllText($plT, [System.IO.File]::ReadAllText($plT, $utf8) + "`n**Envelope de medidas**:`n- E1 · espaçamento entre os botões · sonda: ``operator/1/T-041-plano/medida.ps1`` · (a) se medir 0 px → gap de 8 px · (b) se medir 8 px → nada · fora disso → 🔺 GAP ``aparência```n", $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.57.0 item 9: o cartão traz o envelope do plano (a sonda e os casos) e a regra de medir tudo antes de abrir um único GAP' @{ Code = $r.Code; Out = $ct } 0 @('\*\*Envelope de medidas\*\* \(do plano — meça com a sonda e aplique o caso medido', 'um GAP por Task', '- E1 · espaçamento entre os botões · sonda: `operator/1/T-041-plano/medida\.ps1`')
# v3.57.0 (plugin-report do sprint 5 do garden, item 5): o plano que DECLARA que o aceite não roda vale mais que a lista de cenários.
[System.IO.File]::WriteAllText($plT, [System.IO.File]::ReadAllText($plT, $utf8).Replace('**Cenários:** nenhum — o GAP tirou a prova de tela', "**Cenários:** SC-014`n**Aceite:** não roda — emulador indisponível neste sprint (D-3)"), $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.57.0 item 5: plano com "**Aceite:** não roda — motivo" (e Cenários ainda com SC-014) → cartão sem comando de accept, com o motivo do plano e SC-014 por teste' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'accept\.ps1 -Task') { "`nTEM-ACCEPT" }) } 0 @('\*\*Cenários \(do plano\):\*\* o accept não roda nesta Task — o plano declara: Aceite: não roda — emulador indisponível neste sprint \(D-3\); os cenários se provam pelos testes do plano \(não rode o accept\.ps1\)', 'por teste do plano, sem accept: SC-014', '^(?![\s\S]*TEM-ACCEPT)')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p)
Check 'v3.57.0 item 5: start com o aceite declarado como não rodando não manda o accept' @{ Code = $r.Code; Out = $r.Out + $(if ($r.Out -match 'accept\.ps1 -Task T-041') { "`nTEM-ACCEPT" }) } 0 @('o plano manda — ordem do cartão que contradiga o plano', '^(?![\s\S]*TEM-ACCEPT)')

# v3.56.0 A (regra 29 ampliada): toda decisão de GAP declara Origem e Lição; K citada inexistente ou copiada reprova (B).
$p = Join-Path $tmp 'v3560-licao'; New-Project $p
Put $p 'src/a.ts' "bar`nqux`n"
$pl = '.team-project/sprints/1/plan/T-080-x.md'
$hA = "# Plano`n**Cenários:** nenhum — interno`n**Risco:** regra de negócio`n**Layout novo:** não`n"
$bA = "**Arquivos tocados:** ``src/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 3. Ambiente`n| Pré-requisito | Comando | Saída real | Log | Atende? |`n|---|---|---|---|---|`n| Node | node -v | v20 | — | sim |`n`n## 6. Testes`n`n**Mutações:**`n- M1 · teste ``tests/a.spec.ts`` · ``src/a.ts`` · ``bar`` → ``baz```n`n### Premissas`n- P1 · src tem a.ts · medido: ``ls src`` → a.ts`n"
$fA = "`n## 9. Onde parar`n- Pré-requisito ausente`n"
$kHead = "# Conhecimento do projeto`n> DOCUMENTO VIVO · Dono: Arquiteto`n`n**Classificação desde:** S1`n`n"
Put $p '.team-project/architect/knowledge.md' ($kHead + "## K-1 — Limiar relativo à caixa`n**Vale para:** ``src/**/*.ts`` · **Origem:** 🔺 GAP 2 da T-063 (S5) · **Desde:** S5`nO limiar de toque se mede contra a caixa do componente, nunca contra 160 px fixos do viewport.`n`n## K-2 — Só para documentos`n**Vale para:** ``docs/**`` · **Origem:** 🔺 GAP 1 da T-050 (S4) · **Desde:** S4`nO SDD cita a seção, não copia.`n")
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Do GAP:** T-041 · 2026-11-02`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n"
Put $p $pl ($hA + "**Decisões:** D-1`n`n" + $bA + $fA)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 A: D-<k> que vale para a Task sem Origem/Lição reprova (sprint com classificação obrigatória)' $r 1 @('\| decisões \| falhou.*D-1 sem \*\*Origem:\*\* e \*\*Lição:\*\*')
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Do GAP:** T-041 · 2026-11-02`n**Origem:** palpite`n**Lição:** projeto`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 A: Origem fora da lista reprova' $r 1 @("\| decisões \| falhou.*D-1: \*\*Origem:\*\* 'palpite' fora da lista")
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Do GAP:** T-041 · 2026-11-02`n**Origem:** ambiente`n**Lição:** plugin`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n"
Put $p $pl ($hA + "**Decisões:** D-1`n`n**Decisão do GAP T-080 (06/11/2026):** a lista vazia mostra o aviso padrão.`n`n" + $bA + $fA)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 A: decisão de GAP no plano sem as duas linhas reprova' $r 1 @("\| decisões \| falhou.*'\*\*Decisão do GAP T-080 \(06/11/2026\):\*\*.*sem \*\*Origem:\*\* e \*\*Lição:\*\*")
Put $p $pl ($hA + "**Decisões:** D-1, K-1`n`n**Decisão do GAP T-080 (06/11/2026):** a lista vazia mostra o aviso padrão.`n**Origem:** requisito`n**Lição:** stack:ionic-capacitor`n`n" + $bA + $fA)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 A/B: decisões classificadas e **Decisões:** D-1, K-1 passam' $r 0 @('\| decisões \| ok.*cita D-1, K-1; 1 decisão\(ões\) no sprint, 2 K no projeto, nenhuma copiada')
Put $p $pl ($hA + "**Decisões:** D-1, K-9`n`n" + $bA + "O limiar de toque se mede contra a caixa do componente, nunca contra 160 px fixos do viewport.`n" + $fA)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 B: K citada que não existe e texto de K copiado reprovam' $r 1 @('\| decisões \| falhou.*cita K-9 que não existe\(m\) em architect/knowledge\.md.*copia o texto da K-1')
Remove-Item -LiteralPath (Join-Path $p '.team-project/architect/knowledge.md') -Force
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Emulador fora do ar`n**Vale para:** todas · **Origem:** 🔺 GAP da T-041 · 2026-11-02`nCom o alvo fora do ar depois do reparo, a Task vai a bloqueada com prova no alvo pendente.`n"
Put $p $pl ($hA + "**Decisões do sprint:** D-1`n`n" + $bA + $fA)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl, '-Root', $p)
Check 'v3.56.0 A: projeto sem knowledge.md (antes do update) — D sem classificação só avisa; o rótulo antigo vale' $r 0 @('\| decisões \| ok.*cita D-1.*D-1 sem classificação \(anterior à 3\.56\.0: só aviso\)')

# v3.56.0 B e C: o cartão traz a K e a armadilha da stack que casam por glob com os arquivos da Task; não traz as outras.
$p = Join-Path $tmp 'v3560-cartao'; New-Project $p
Put $p '.team-project/architect/knowledge.md' ($kHead + "## K-1 — Limiar relativo à caixa`n**Vale para:** ``src/app/**/*.render.spec.ts`` · **Origem:** 🔺 GAP 2 da T-063 (S5) · **Desde:** S5`nO limiar de toque se mede contra a caixa do componente.`n`n## K-2 — Só para documentos`n**Vale para:** ``docs/**`` · **Origem:** 🔺 GAP 1 da T-050 (S4) · **Desde:** S4`nO SDD cita a seção, não copia.`n`n## K-3 — Remédio do plugin`n**Vale para:** T-041 · **Origem:** 🔺 GAP 3 da T-060 (S5) · **Desde:** S5 · **Até:** a mutação rodar node:test`nRode o node:test pelo operator.`n")
Put $p '.team-project/guards.json' '{ "stacks": ["testex"] }'
Put $p '.team-project/standards/stacks/testex/pitfalls.md' "# Armadilhas locais — testex`n`n## TESTEX-L1 — Margem do botão`n**Vale para:** ``src/app/**``, ``src/theme/**```n**Sintoma:** régua de 8 px vira 16`n**Fato:** o botão soma 4 px por lado ao clamp`n**Como testar:** medir a caixa do botão interno`n`n## TESTEX-L2 — Já no plugin`n**Vale para:** ``src/**```n**Fato:** promovida`n**Promovida:** TESTEX-P9`n`n## TESTEX-L3 — Outra pasta`n**Vale para:** ``android/**```n**Fato:** só do Gradle`n"
$plT = Join-Path $p '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($plT, "# Plano — T-041`n**Cenários:** nenhum — interno`n**Decisões:** K-2`n`n**Arquivos tocados:** ``src/app/home/home.render.spec.ts```n``src/app/home/home.page.ts```n`n## 6. Testes`n", $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$card = Join-Path $p '.team-project/sprints/1/handoff/T-041.md'
$ct = if (Test-Path -LiteralPath $card) { [System.IO.File]::ReadAllText($card, $utf8) } else { 'sem cartão' }
Check 'v3.56.0 B: cartão traz a K que casa por glob, a citada no plano e a do T-ID (com o Até); não traz a que não casa' @{ Code = $r.Code; Out = $ct } 0 @('\*\*Conhecimento do projeto\*\* \(`architect/knowledge\.md`', '- K-1 — Limiar relativo à caixa: O limiar de toque', '- K-2 — Só para documentos', '- K-3 — Remédio do plugin: Rode o node:test pelo operator\. \(até: a mutação rodar node:test\)')
[System.IO.File]::WriteAllText($plT, "# Plano — T-041`n**Cenários:** nenhum — interno`n`n**Arquivos tocados:** ``src/app/home/home.render.spec.ts```n`n## 6. Testes`n", $utf8)
$r = Invoke-Check 'run.ps1' @('handoff', '-Task', 'T-041', '-Root', $p)
$ct = [System.IO.File]::ReadAllText($card, $utf8)
Check 'v3.56.0 B/C: sem citar, a K de docs/** fica fora; a armadilha local que casa entra, a promovida e a de outra pasta não' @{ Code = $r.Code; Out = $ct + $(if ($ct -match 'K-2') { "`nTEM-K2" }) + $(if ($ct -match 'TESTEX-L2|TESTEX-L3') { "`nTEM-L2L3" }) } 0 @('\*\*Armadilhas da stack\*\*', '- TESTEX-L1 — Margem do botão: o botão soma 4 px por lado ao clamp · teste: medir a caixa do botão interno', '^(?![\s\S]*TEM-K2)', '^(?![\s\S]*TEM-L2L3)')

# v3.56.0 E: knowledge.ps1 — no fechamento, cada lição vai ao destino (cópia mecânica), com a tabela origem × destino.
$kHead = "# Conhecimento do projeto`n> DOCUMENTO VIVO · Dono: Arquiteto`n`n**Classificação desde:** S1`n`n"
$p = Join-Path $tmp 'v3560-knowledge'; New-Project $p
Put $p '.team-project/architect/knowledge.md' ($kHead + "## K-1 — Limiar relativo à caixa`n**Vale para:** ``src/legacy/**`` · **Origem:** 🔺 GAP 2 da T-063 (S5) · **Desde:** S1`nO limiar de toque se mede contra a caixa do componente.`n")
Put $p '.team-project/sprints/1/plan/T-041-export.md' "# Plano — T-041`n**Cenários:** nenhum — interno`n`n**Arquivos tocados:** ``src/app/home.page.ts```n`n**Decisão do GAP T-041 (06/11/2026):** a lista vazia mostra o aviso padrão do app.`n**Origem:** requisito`n**Lição:** projeto`n`n## 6. Testes`n"
Put $p '.team-project/architect/decisions/S1.md' ("# Decisões do sprint 1`n`n## D-1 — Limiar de novo`n**Vale para:** ``src/app/**/*.render.spec.ts`` · **Do GAP:** T-041 · 2026-11-06`n**Origem:** conhecimento`n**Lição:** projeto`nO limiar de toque é relativo à caixa (repete K-1).`n`n" +
    "## D-2 — Margem do botão`n**Vale para:** ``src/app/**/*.scss`` · **Do GAP:** T-041`n**Origem:** previsão`n**Lição:** stack:testex`nO botão soma 4 px por lado ao clamp.`n`n" +
    "## D-3 — Mutação sem node:test`n**Vale para:** todas · **Do GAP:** T-041`n**Origem:** processo`n**Lição:** plugin`n**Até:** a mutação rodar node:test`nRode o node:test pelo operator e cole a saída.`n`n" +
    "## D-4 — Só esta vez`n**Vale para:** T-041 · **Do GAP:** T-041`n**Origem:** previsão`n**Lição:** nenhuma`nA lista tinha 3 itens, não 2.`n")
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Root', $p)
Check 'v3.56.0 E: -Check só lê — conta promoções, plugin e a repetição com registro, sem gravar' @{ Code = $r.Code; Out = $r.Out + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/sprints/1/lessons.md')) { "`nGRAVOU" }) } 0 @('knowledge S1 -Check: 5 decisão\(ões\) · promoções 4 · plugin 1 · repetições com registro 1 · achados 0', '^(?![\s\S]*GRAVOU)')
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $p)
$kt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/knowledge.md'), $utf8)
$lt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/standards/stacks/testex/pitfalls.md'), $utf8)
$ls = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/sprints/1/lessons.md'), $utf8)
Check 'v3.56.0 E: -Apply promove D → K (com o Até do remédio) e D → L da stack, cópia literal' @{ Code = $r.Code; Out = $kt + "`n=====`n" + $lt } 0 @('## K-2 — Limiar de novo\r?\n\*\*Vale para:\*\* `src/app/\*\*/\*\.render\.spec\.ts` · \*\*Origem:\*\* 🔺 GAP · D-1 do S1 \(T-041\) · \*\*Desde:\*\* S1\r?\nO limiar de toque é relativo à caixa \(repete K-1\)\.', '## K-3 — Mutação sem node:test\r?\n.*\*\*Até:\*\* a mutação rodar node:test', '## K-4 — a lista vazia mostra o aviso padrão do app\.', '## TESTEX-L1 — Margem do botão\r?\n\*\*Vale para:\*\* `src/app/\*\*/\*\.scss`\r?\n\*\*Fato:\*\* O botão soma 4 px por lado ao clamp\.', '^(?![\s\S]*Só esta vez)')
Check 'v3.56.0 E: lessons.md — tabela origem × destino, ocorrência de plugin (iii) e a repetição que não chegou à Task' @{ Code = 0; Out = $ls } 0 @('\| conhecimento \| 1 \| 0 \| 0 \| 0 \| 1 \|', '\| previsão \| 0 \| 1 \| 0 \| 1 \| 2 \|', '\| \*\*Total\*\* \| 2 \| 1 \| 1 \| 1 \| 5 \|', '## Ocorrências de plugin \(iii\)[\s\S]*D-3 do S1 \(T-041\) — Mutação sem node:test', 'D-1 do S1 \(T-041\) repete K-1 — o registro existia e NÃO chegou à Task', 'declarar "stacks" no guards\.json')
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $p)
$kt2 = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/knowledge.md'), $utf8)
Check 'v3.56.0 E: -Apply de novo não duplica (idempotente)' @{ Code = $r.Code; Out = "K=" + ([regex]::Matches($kt2, '(?m)^## K-')).Count + " L=" + ([regex]::Matches([System.IO.File]::ReadAllText((Join-Path $p '.team-project/standards/stacks/testex/pitfalls.md'), $utf8), '(?m)^## TESTEX-L')).Count } 0 @('K=4 L=1')
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Sem lição`n**Vale para:** todas`nA regra.`n"
Put $p '.team-project/architect/knowledge.md' ($kHead + "## K-1 — Grande`n**Vale para:** todas`n" + ('x' * 16000) + "`n")
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $p)
Check 'v3.56.0 E: decisão sem Lição em sprint de classificação obrigatória é achado bloqueante (exit 1); acima de 15 KB abre a consolidação' @{ Code = $r.Code; Out = $r.Out + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/architect/consolidation.md')) { "`nCONSOLIDA" }) } 1 @('ACHADO: D-1 do S1 sem \*\*Origem:\*\* e \*\*Lição:\*\*', 'TETO: consolidação no próximo prepare', 'CONSOLIDA')

# v3.56.0 F: -Migrate sobre um decisions/S<n>.md como o do garden S5 (três D anteriores à 3.56.0, sem classificação).
$p = Join-Path $tmp 'v3560-migrate'; New-Project $p
Put $p '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-1 — Limiar relativo à caixa`n**Vale para:** todas · **Origem:** 🔺 GAP da T-063 · 2026-11-03`nO limiar de toque se mede contra a caixa do componente.`n`n## D-2 — Injetar o caminho do artefato`n**Vale para:** todas · **Origem:** 🔺 GAP da T-056`nO teste recebe o caminho do APK por parâmetro em vez de apagar o arquivo.`n`n## D-3 — node:test fora do verify`n**Vale para:** todas · **Origem:** 🔺 GAP da T-072`nRode o node:test pelo operator e cole a saída.`n"
$r = Invoke-Check 'knowledge.ps1' @('-Migrate', '-Root', $p)
Check 'v3.56.0 F: -Migrate lista o que o update cria e as D sem classificação (promoção só no close)' @{ Code = $r.Code; Out = $r.Out + $(if (Test-Path -LiteralPath (Join-Path $p '.team-project/architect/knowledge.md')) { "`nCRIOU" }) } 0 @('criar architect/knowledge\.md vazio, com \*\*Classificação desde:\*\* S2', 'D-1 do S1 — Limiar relativo à caixa: sem classificação → no close do S1 entra como Lição: projeto', 'D-3 do S1', '^(?![\s\S]*CRIOU)')
$r = Invoke-Check 'knowledge.ps1' @('-Migrate', '-Apply', '-Classify', 'D-1=conhecimento:projeto;D-2=previsão:projeto;D-3=processo:plugin@a mutação rodar node:test', '-Root', $p)
$dt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/decisions/S1.md'), $utf8)
Check 'v3.56.0 F: -Migrate -Apply cria o knowledge.md e grava a classificação do formulário nas D' @{ Code = $r.Code; Out = $dt + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/knowledge.md'), $utf8) } 0 @('## D-3 — node:test fora do verify\r?\n\*\*Vale para:\*\*[^\n]*\r?\n\*\*Origem:\*\* processo\r?\n\*\*Lição:\*\* plugin\r?\n\*\*Até:\*\* a mutação rodar node:test', '\*\*Classificação desde:\*\* S2')
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $p)
$kt = [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/knowledge.md'), $utf8)
Check 'v3.56.0 F: close do sprint migrado — D-1 → K-1, D-2 → K-2 sem Até, D-3 → K-3 com Até e ocorrência de plugin' @{ Code = $r.Code; Out = $r.Out + "`n" + $kt } 0 @('## K-1 — Limiar relativo à caixa', '## K-2 — Injetar o caminho do artefato\r?\n\*\*Vale para:\*\* todas · \*\*Origem:\*\* 🔺 GAP · D-2 do S1 \(T-056\) · \*\*Desde:\*\* S1\r?\n', '## K-3 — node:test fora do verify\r?\n[^\n]*\*\*Até:\*\* a mutação rodar node:test', 'plugin \(iii\): D-3 do S1')
$r = Invoke-Check 'knowledge.ps1' @('-Migrate', '-Apply', '-Retire', 'K-3', '-Root', $p)
Check 'v3.56.0 F: o update retira a K cujo Até chegou' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText((Join-Path $p '.team-project/architect/knowledge.md'), $utf8) } 0 @('K-3 — node:test fora do verify: retirada', '^(?![\s\S]*## K-3)', '## K-2')

# v3.57.0 — protocolo de espera: guarda de processo solto e casos do Invoke-Bounded (lib.ps1).
# Guarda: todo Start-Process / Process]::Start fora do lib.ps1 (e dos testes) leva "# protocolo: adb" ou "# protocolo: desprendido"
# na linha ou na anterior — o comando de terceiros passa pelo Invoke-Bounded; só o adb (prazo próprio) e o processo que deve
# sobreviver (emulador, servidor web) ficam de fora, com a marca. StandardOutput.ReadToEnd é proibido: lê pipe sem prazo.
$loose = @()
foreach ($sf in @(Get-ChildItem -LiteralPath (Resolve-Path (Join-Path $checks '..')).Path -Recurse -Filter '*.ps1' | Where-Object { $_.FullName -notmatch '[\\/]tests[\\/]' -and $_.Name -ne 'lib.ps1' })) {
    $ln = [System.IO.File]::ReadAllLines($sf.FullName, $utf8)
    for ($i = 0; $i -lt $ln.Count; $i++) {
        if ($ln[$i].TrimStart().StartsWith('#')) { continue }
        if ($ln[$i] -match 'StandardOutput\.ReadToEnd\(\)|StandardError\.ReadToEnd\(\)') { $loose += "$($sf.Name):$($i + 1) leitura de pipe sem prazo (ReadToEnd)"; continue }
        if ($ln[$i] -match 'Start-Process|Process\]::Start') {
            $mark = ($ln[$i] -match '#\s*protocolo:\s*(adb|node|desprendido)') -or ($i -gt 0 -and $ln[$i - 1] -match '#\s*protocolo:\s*(adb|node|desprendido)')
            if (-not $mark) { $loose += "$($sf.Name):$($i + 1) processo disparado fora do Invoke-Bounded e sem marca de protocolo" }
        }
    }
}
Check 'v3.57.0 protocolo: nenhum processo solto — Start-Process/Process::Start fora do lib.ps1 só com "# protocolo: adb|node|desprendido" (node: v3.62.0, executor cdp com prazo próprio)' @{ Code = [int]($loose.Count -gt 0); Out = $(if ($loose.Count) { $loose -join "`n" } else { 'sem processo solto' }) } 0 @('sem processo solto')

$bt = Join-Path $tmp 'bounded-test.ps1'
[System.IO.File]::WriteAllText($bt, @'
param([string]$Lib, [string]$Root)
. $Lib
$kid = 'Start-Process powershell -ArgumentList ''-NoProfile'',''-Command'',''Start-Sleep 12'' -NoNewWindow; "pronto"'
$r = Invoke-Bounded $Root $kid 60 -KeepDescendants
"A filho-herdado-sobrevive: rapido=$($r.seconds -lt 10) exit=$($r.exit) timedOut=$($r.timedOut) kept=$(@($r.kept).Count -ge 1) out=$($r.out)"
$r = Invoke-Bounded $Root $kid 60
"B sem-keep-filho-morre: rapido=$($r.seconds -lt 10) kept=$(@($r.kept).Count)"
$r = Invoke-Bounded $Root 'Start-Sleep 30' 2
"C prazo: exit=$($r.exit) timedOut=$($r.timedOut) rapido=$($r.seconds -lt 15)"
$r = Invoke-Bounded $Root '"v=$env:XPTO"; $l = [Console]::In.ReadLine(); "in=$l"; exit 7' 20 -Env @{ XPTO = 'abc' } -InputText "ola`n"
"D exit-env-stdin: exit=$($r.exit) out=$(($r.out -replace '\r?\n', '|'))"
$r = Invoke-Bounded $Root 'Write-Error "falhou aqui"; exit 5' 20
"E erro-visivel: exit=$($r.exit) msg=$($r.out -match 'falhou aqui')"
'@, $utf8)
$bo = (& powershell -NoProfile -ExecutionPolicy Bypass -File $bt -Lib (Join-Path $checks 'lib.ps1') -Root $tmp 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.57.0 protocolo: Invoke-Bounded — filho com saída herdada não prende (sobrevive só com -KeepDescendants), prazo vira 124, exit/env/stdin passam, erro aparece' @{ Code = 0; Out = $bo } 0 @('A filho-herdado-sobrevive: rapido=True exit=0 timedOut=False kept=True out=pronto', 'B sem-keep-filho-morre: rapido=True kept=0', 'C prazo: exit=124 timedOut=True rapido=True', 'D exit-env-stdin: exit=7 out=v=abc\|in=ola', 'E erro-visivel: exit=5 msg=True')

# v3.62.1 — log preso por descendente órfão (o daemon de uso único do Gradle, que sobe quando org.gradle.jvmargs difere da
# JVM cliente): o Invoke-ProjectCommand lia o .err e acrescentava ao log 200 ms depois do comando sair e caía com "o processo
# não pode acessar o arquivo" (ensaio NT do benchmark, 17/11: 3 de 3 com o build verde). Agora espera o arquivo ficar livre.
# A: órfão de ~4 s (o cmd intermediário sai antes, como o gradlew) · B: Add-LogText com o arquivo preso por quem escreve
# compartilhando (grava pelo caminho de reserva) · C: preso sem compartilhar (devolve $false, não lança) · D: Get-Decisive lê
# com o arquivo aberto para escrita.
$lt = Join-Path $tmp 'lograce-test.ps1'
[System.IO.File]::WriteAllText($lt, @'
param([string]$Lib, [string]$Root)
$ErrorActionPreference = 'Stop'
. $Lib
$log = Join-Path $Root 'lograce-a.log'
try { $r = Invoke-ProjectCommand -Root $Root -Key 'k' -Cmd 'cmd /c "start /b powershell -NoProfile -Command Start-Sleep -Seconds 4"; Write-Output pronto' -Log $log -TimeoutMinutes 1 -EnvExtra $null
      "A orfao: exit=$($r.exit) pronto=$((Get-Content $log -Raw) -match 'pronto') fim=$((Get-Content $log -Raw) -match 'EXIT=0') err=$(Test-Path ""$log.err"")" } catch { "A orfao: ERRO $($_.Exception.Message)" }
$f = Join-Path $Root 'lograce-b.log'; [IO.File]::WriteAllText($f, "base`n")
$h = New-Object System.IO.FileStream($f, [IO.FileMode]::Open, [IO.FileAccess]::Write, [IO.FileShare]::ReadWrite)
try { $ok = Add-LogText $f "nova`n" 1; "B compartilhado: ok=$ok" } catch { "B compartilhado: ERRO $($_.Exception.Message)" } finally { $h.Dispose() }
"B texto: $((Get-Content $f -Raw) -match 'nova')"
$h = New-Object System.IO.FileStream($f, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
$sw = New-Object System.IO.StringWriter; $oldErr = [Console]::Error; [Console]::SetError($sw)   # nada pode sair no stderr (derrubaria quem chama com 2>&1)
try { $ok = Add-LogText $f "x`n" 1; "C exclusivo: ok=$ok stderr=$($sw.ToString().Length)" } catch { "C exclusivo: ERRO $($_.Exception.Message)" } finally { [Console]::SetError($oldErr); $h.Dispose() }
$h = New-Object System.IO.FileStream($f, [IO.FileMode]::Open, [IO.FileAccess]::Write, [IO.FileShare]::ReadWrite)
try { $d = Get-Decisive $f; "D decisive: linhas=$($d.Lines)" } catch { "D decisive: ERRO $($_.Exception.Message)" } finally { $h.Dispose() }
'@, $utf8)
$lo = (& powershell -NoProfile -ExecutionPolicy Bypass -File $lt -Lib (Join-Path $checks 'lib.ps1') -Root $tmp 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.62.1 log preso por órfão: o verify espera o log ficar livre (órfão do Gradle), grava compartilhando como reserva, não lança com o arquivo exclusivo e lê o decisivo com o arquivo aberto' @{ Code = 0; Out = $lo } 0 @('A orfao: exit=0 pronto=True fim=True err=False', 'B compartilhado: ok=True', 'B texto: True', 'C exclusivo: ok=False stderr=0', 'D decisive: linhas=2')

# v3.57.0 (item 6) — Find-WaitCycle: ciclo de 2 e de 3 Tasks, ciclo com cauda, e fila sem ciclo (espera por Task fora do quadro não é ciclo).
$wc = Join-Path $tmp 'waitcycle-test.ps1'
[System.IO.File]::WriteAllText($wc, @'
param([string]$Lib)
. $Lib
function T([hashtable]$e) { return (@(Find-WaitCycle $e) -join '>') }
"1 sem=" + (T @{ 'T-1' = @('T-2'); 'T-2' = @() })
"2 dois=" + (T @{ 'T-1' = @('T-2'); 'T-2' = @('T-1') })
"3 tres=" + (T @{ 'T-1' = @('T-2'); 'T-2' = @('T-3'); 'T-3' = @('T-1') })
"4 cauda=" + (T @{ 'T-0' = @('T-1'); 'T-1' = @('T-2'); 'T-2' = @('T-1') })
"5 fantasma=" + (T @{ 'T-1' = @('T-99') })
'@, $utf8)
$wco = (& powershell -NoProfile -ExecutionPolicy Bypass -File $wc -Lib (Join-Path $checks 'lib.ps1') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.57.0 item 6: Find-WaitCycle acha ciclo de 2, de 3 e com cauda; fila sem ciclo e espera por Task fora do quadro não são ciclo' @{ Code = 0; Out = $wco } 0 @('1 sem=\r?\n', '2 dois=T-1>T-2>T-1', '3 tres=T-1>T-2>T-3>T-1', '4 cauda=T-1>T-2>T-1', '5 fantasma=\s*$')

# v3.57.0 — run.ps1 wait (a sonda só de leitura do watcher): terminou (0) · vivo (3) · POSSÍVEL TRAVAMENTO (5), e nada gravado.
$wt = Join-Path $tmp 'wait-test.ps1'
[System.IO.File]::WriteAllText($wt, @'
param([string]$Run, [string]$Proj)
$u8 = New-Object System.Text.UTF8Encoding($false)
$tp = Join-Path $Proj '.team-project'
New-Item -ItemType Directory -Force (Join-Path $tp 'verify\7\T-2') | Out-Null
$dash = [string][char]0x2014
[System.IO.File]::WriteAllText((Join-Path $tp 'README.md'), "# Contexto`n`n## 2. Situacao atual`n`n| | |`n|---|---|`n| **Sprint corrente** | **7** $dash teste |`n", $u8)
function W { $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $Run wait -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '; return "exit=$LASTEXITCODE $o" }
$now = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
"1 " + (W)
[System.IO.File]::WriteAllText((Join-Path $tp '.next-verdict'), ('{"acao":"esperar","task":"T-2","motivo":"x","at":"' + $now + '"}'), $u8)
"2 " + (W)
[System.IO.File]::WriteAllText((Join-Path $tp '.active-agents'), ('[{"type":"team:developer","description":"Dev T-2","desde":"' + $now + '","session":"s","parent":"","agent_id":"a1","work":"T-2","last":"Bash","at":"' + $now + '"}]'), $u8)
"3 " + (W)
Remove-Item (Join-Path $tp '.active-agents') -Force
$sl = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 90' -PassThru -WindowStyle Hidden
Start-Sleep 2
$lk = Join-Path $tp 'verify\7\T-2\verify.lock'
[System.IO.File]::WriteAllText($lk, ([ordered]@{ pid = $sl.Id; started = $sl.StartTime.ToString('o'); at = (Get-Date).AddMinutes(-15).ToString('yyyy-MM-dd HH:mm:ss'); mode = 'full' } | ConvertTo-Json -Compress), $u8)
"4 " + (W)
[System.IO.File]::WriteAllText($lk, ([ordered]@{ pid = $sl.Id; started = $sl.StartTime.ToString('o'); at = (Get-Date).AddMinutes(-1).ToString('yyyy-MM-dd HH:mm:ss'); mode = 'full' } | ConvertTo-Json -Compress), $u8)
"5 " + (W)
"6 verdict-intacto=" + ((Get-Content (Join-Path $tp '.next-verdict') -Raw) -match '"motivo":"x"')
function WF([int]$For) { $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $Run wait -For $For -Every 1 -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '; return "exit=$LASTEXITCODE $o" }
# v3.67.7: 8 s, não 3 — com a máquina cheia (6 blocos em paralelo) cada conferência passa de 1,5 s e em 3 s cabia uma só.
"7 " + (WF 8)
$fim = Start-Process powershell -ArgumentList '-NoProfile', '-Command', ('Start-Sleep 2; Remove-Item -LiteralPath ''' + $lk + ''' -Force') -PassThru -WindowStyle Hidden
"8 " + (WF 20)
$old = (Get-Date).AddMinutes(-15).ToString('yyyy-MM-dd HH:mm:ss')
[System.IO.File]::WriteAllText((Join-Path $tp '.active-agents'), ('[{"type":"team:developer","description":"Dev T-2","desde":"' + $old + '","session":"s","parent":"","agent_id":"a1","work":"T-2","last":"Set-Location source; npm run alvo:apk -- T-2","at":"' + $old + '"}]'), $u8)
[System.IO.File]::WriteAllText((Join-Path $tp 'guards.json'), '{ "waitSignals": [ { "when": "alvo:apk", "paths": ["out/www"], "alive": "Write-Output garden-management-builder-run-1" } ] }', $u8)
"9 " + (W)
[System.IO.File]::WriteAllText((Join-Path $tp 'guards.json'), '{ "waitSignals": [ { "when": "alvo:apk", "paths": ["out/www"], "alive": "exit 0" } ] }', $u8)
"10 " + (W)
New-Item -ItemType Directory -Force (Join-Path $Proj 'out/www') | Out-Null; [System.IO.File]::WriteAllText((Join-Path $Proj 'out/www/main.js'), 'x', $u8)
"11 " + (W)
Remove-Item (Join-Path $tp '.active-agents'), (Join-Path $tp 'guards.json') -Force
# v3.58.1: build feito de filhos curtos — a CPU viva da árvore é baixa (o filho que terminou levou a dele), mas um filho
# nasceu agora: vivo, não POSSÍVEL TRAVAMENTO (antes: 15 min e CPU < 5 s = travado falso).
$pa = Start-Process powershell -ArgumentList '-NoProfile', '-Command', '& powershell -NoProfile -Command ''Start-Sleep 60''' -PassThru -WindowStyle Hidden
Start-Sleep 3
[System.IO.File]::WriteAllText($lk, ([ordered]@{ pid = $pa.Id; started = $pa.StartTime.ToString('o'); at = (Get-Date).AddMinutes(-15).ToString('yyyy-MM-dd HH:mm:ss'); mode = 'full' } | ConvertTo-Json -Compress), $u8)
"12 " + (W)
Remove-Item $lk -Force
Get-CimInstance Win32_Process -Filter "ParentProcessId=$($pa.Id)" | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force } catch { } }
try { Stop-Process -Id $pa.Id -Force } catch { }
try { Stop-Process -Id $sl.Id -Force } catch { }
'@, $utf8)
$wo = (& powershell -NoProfile -ExecutionPolicy Bypass -File $wt -Run (Join-Path $checks 'run.ps1') -Proj (Join-Path $tmp 'wait-proj') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.57.0 protocolo: run.ps1 wait — nada registrado/nada em espera = 0, dev vivo = 3, comando 15 min sem CPU nem arquivo = 5 (POSSÍVEL TRAVAMENTO), o mesmo com 1 min = 3, e o .next-verdict fica intacto; v3.57.1: -For espera dentro do script (vivo o prazo todo = 3 com várias conferências; terminou no meio = 0 e para cedo); waitSignals do projeto: build no container com alive = vivo, sem arquivo nem alive há 15 min = 5, arquivo novo = vivo' @{ Code = 0; Out = $wo } 0 @('1 exit=0 wait: terminou — nenhuma espera registrada', '2 exit=0 wait: terminou — a T-2 não tem agente nem comando', '3 exit=3 wait: vivo — T-2 · developer vivo', '4 exit=5 wait: POSSÍVEL TRAVAMENTO — T-2 · verify full', '5 exit=3 wait: vivo — T-2 · verify full', '6 verdict-intacto=True', '7 exit=3 wait: vivo — T-2 · verify full.*\(conferido [2-9] vez\(es\) em (?:[6-9]|1\d) s\)', '8 exit=0 wait: terminou — a T-2 não tem agente nem comando.*\(conferido \d vez\(es\) em [1-9] s\)', '9 exit=3 wait: vivo — T-2 · developer vivo \(última ação .*alvo:apk.* há 1[56] min\) · sinal do projeto \(alvo:apk\) · nenhum arquivo nas pastas declaradas · alive: rodando', '10 exit=5 wait: POSSÍVEL TRAVAMENTO — T-2 .*alive: sem saída \(sem ação do agente, sem arquivo novo e sem o alive há 10 min ou mais\)', '11 exit=3 wait: vivo — T-2 .*último arquivo em out/www há 0 min · alive: sem saída', '12 exit=3 wait: vivo — T-2 · verify full .*há 1[56] min · CPU \d s .*processo filho novo há 0 min')
# v3.58.1: o comando do watcher cabe no limite da ferramenta — o -For do roteiro não passa do teto do run.ps1 (90 s), a
# chamada leva timeout explícito, e o roteiro do SM cita o mesmo comando (a v3.57.1 escolheu 150 s contra um limite de 180 s
# que não existia: toda chamada passava dos 120 s e ia para segundo plano, às vezes com a saída vazia).
$wmd = Get-Content -LiteralPath (Join-Path $checks '../../agents/watcher.md') -Raw -Encoding UTF8
$srm = Get-Content -LiteralPath (Join-Path $checks '../../roles/scrum-master/process/sprint-run.md') -Raw -Encoding UTF8
$rps = Get-Content -LiteralPath (Join-Path $checks 'run.ps1') -Raw -Encoding UTF8
$wFor = if ($wmd -match 'run\.ps1" wait -For (\d+)') { [int]$Matches[1] } else { -1 }
$wCap = if ($rps -match '\$script:waitMaxFor = (\d+)') { [int]$Matches[1] } else { -1 }
$wRot = $srm.Contains('wait -For ' + $wFor + '`')
# v3.66.2 (item B): o watcher paciente — confere até a espera mudar; o teto do run.ps1 acompanha o -For do roteiro.
# v3.67.9 (garden S8, 01/12): o limite de 180 s existe para o watcher — as 12 chamadas do watcher af2216 (-For 540, timeout
# 570000) foram a segundo plano aos 180 s. -For 150 com timeout 175000: a chamada inteira cabe abaixo dos 180 s.
$wTo = if ($wmd -match 'timeout: (\d+)') { [int]$Matches[1] } else { -1 }
$wOut = "for=$wFor cap=$wCap cabe=$($wFor -gt 0 -and $wFor -le $wCap -and $wCap -le 150) timeout=$($wTo -gt ($wFor * 1000) -and $wTo -lt 180000) roteiro=$wRot vazia=$($wmd -match 'Saída vazia') paciente=$($wmd -match 'rode o comando \*\*de novo\*\*' -and $wmd -match 'teto do watcher')"
Check 'v3.58.1/v3.66.2/v3.67.9: o watcher roda wait -For <= teto do run.ps1 (<= 150 s), com timeout explícito entre o -For e os 180 s em que a chamada vai a segundo plano, o roteiro cita o mesmo -For, a saída vazia tem regra e o vivo sem teto roda de novo (paciente)' @{ Code = 0; Out = $wOut } 0 @('cabe=True', 'timeout=True', 'roteiro=True', 'vazia=True', 'paciente=True')

# v3.57.1 (note.md item 11) — "## Agora" para quem acompanha: papel com nome de gente, título da Task (a linha com marcador,
# não a tabela de Histórias; a frase em negrito vira o nome), o que faz numa frase simples e horários fixos (sem "Há N min").
$ag = Join-Path $tmp 'agora-test.ps1'
[System.IO.File]::WriteAllText($ag, @'
param([string]$Common, [string]$P)
. $Common
$u8 = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Force (Join-Path $P '.team-project/sprints/3') | Out-Null
[System.IO.File]::WriteAllText((Join-Path $P '.team-project/README.md'), "# x`n`n| **Sprint corrente** | **3** $([char]0x2014) t |`n", $u8)
[System.IO.File]::WriteAllText((Join-Path $P '.team-project/sprints/3/sprint-backlog.md'), "| T-9 | H-A | H-A | 1 |`n`n| ID | Task |`n|---|---|`n| $([char]::ConvertFromUtf32(0x1F7E8)) T-9 | Tela de login (com ``ids`` novos) | 1 |`n| $([char]::ConvertFromUtf32(0x2B1C)) Q-S3b | **Suíte estável:** ``karma.conf.js`` com prazo | 1 |`n", $u8)
[System.IO.File]::WriteAllText((Join-Path $P '.team-project/sprints/3/kanban.md'), "# Kanban`n`n## Agora`nvelho`n`n## Kanban`nx`n", $u8)
$at = (Get-Date).AddMinutes(-12).ToString('yyyy-MM-dd HH:mm:ss')
Write-NowSection $P @(
  [pscustomobject]@{ type = 'team:task-runner'; desde = $at; parent = ''; agent_id = 'r1'; work = 'T-9'; last = 'aguardando filho'; at = $at },
  [pscustomobject]@{ type = 'team:developer'; desde = $at; parent = 'r1'; agent_id = 'd1'; work = 'T-9'; last = 'powershell -NoProfile -File "C:/p/scripts/checks/verify.ps1" -Task T-9 -Mode full'; at = $at },
  [pscustomobject]@{ type = 'team:watcher'; desde = $at; parent = ''; agent_id = 'w1'; work = ''; last = 'powershell -NoProfile -File "C:/p/scripts/checks/run.ps1" wait -For 150'; at = $at },
  [pscustomobject]@{ type = 'team:developer'; desde = $at; parent = ''; agent_id = 'd2'; work = 'Q-S3b'; last = 'Edit karma.conf.js'; at = $at })
[System.IO.File]::ReadAllText((Join-Path $P '.team-project/sprints/3/kanban.md'))
'@, (New-Object System.Text.UTF8Encoding($true)))
$hm = (Get-Date).AddMinutes(-12).ToString('HH:mm')
$ao = (& powershell -NoProfile -ExecutionPolicy Bypass -File $ag -Common (Join-Path $checks '../../hooks/common.ps1') -P (Join-Path $tmp 'agora-proj') 2>&1 | ForEach-Object { "$_" }) -join "`n"
# v3.59.0: o papel com o nome que alguém de negócio reconhece e a parte pelo nome, com o código no fim.
Check 'v3.57.1 item 11 · v3.78.0: a linha Agora do Resumo — papel por nome, nome e etapa da parte, frase simples, quem chamou e horários fixos; o coordenador que só espera o filho não aparece sozinho; o "## Agora" sai' @{ Code = 0; Out = $ao } 0 @("(?m)^- \*\*Agora:\*\* Tela de login \(T-9\), em construção: o Desenvolvedor está conferindo tudo: compilação, testes e cobertura desde $hm \(chamado pelo Coordenador da tarefa, que começou às $hm\); última ação às $hm · fora das partes do sprint: o Vigia \(só acompanha a espera\) está conferindo se a espera terminou desde $hm; última ação às $hm · Suíte estável \(Q-S3b\), na fila: o Desenvolvedor está alterando o arquivo karma\.conf\.js desde $hm; última ação às $hm\.$", "(?m)^## Resumo\r?\n\*\(Para quem acompanha, em palavras simples\. Atualizado às \d\d:\d\d: a linha Agora", '^(?![\s\S]*(## Agora|velho|verify\.ps1|\| Quem \||o Coordenador da tarefa está))', '## Kanban\nx')
# v3.59.0 — o nome de cada parte para quem acompanha (plain.ps1): a coluna "Para o stakeholder" vence; sem ela, o título da
# História (sem o parêntese do fim) com "parte k de m"; a correção do portão, "ajustes pedidos na revisão final"; a retirada fica fora.
$pnp = Join-Path $tmp 'plain-names'
Put $pnp '.team-project/sprints/2/sprint-backlog.md' ("## História H-W — Geral: filtro ``Estado`` responde ao toque (2 Tasks)`n`n| ID | Task | Est. | Cenários | Critério de pronto | Para o stakeholder |`n|---|---|---|---|---|---|`n| $($e.todo) T-1 | ``opcoesFiltroStatus`` vira campo calculado | 1 | — | x | filtro de estado da tela Geral |`n| $($e.todo) T-2 | ``trackBy`` por valor | 1 | — | x | |`n| $($e.todo) ~~T-3~~ retirada | x | 1 | — | x | |`n`n## História H-V — Vendas por Período (alta)`n`n| ID | Task | Est. |`n|---|---|---|`n| $($e.todo) T-4 | ``VendaService`` | 1 |`n`n## Correção do portão — sprint 2`n`n| ID | Task | Est. |`n|---|---|---|`n| $($e.todo) Q-S2 | achados 1 e 2 | 1 |`n")
$pnScript = Join-Path $tmp 'plain-names.ps1'
[System.IO.File]::WriteAllText($pnScript, "param([string]`$Plain, [string]`$P)`n. `$Plain`n`$n = Get-PlainNames `$P '2'`nforeach (`$k in (`$n.Keys | Sort-Object)) { `"`$k=`$(`$n[`$k])`" }`n`"LABEL=`$(Get-PlainLabel `$n 'T-2')`"`n`"REASON=`$(Get-PlainReason 'dependência de método: cada migração só se planeja com a anterior')`"`n", (New-Object System.Text.UTF8Encoding($true)))
$pno = (& powershell -NoProfile -ExecutionPolicy Bypass -File $pnScript -Plain (Join-Path $checks 'plain.ps1') -P $pnp 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.59.0: nome da parte — coluna Para o stakeholder, História com parte k de m, correção do portão; a retirada fica fora' @{ Code = 0; Out = $pno } 0 @('(?m)^Q-S2=ajustes pedidos na revisão final$', '(?m)^T-1=filtro de estado da tela Geral$', '(?m)^T-2=Geral: filtro Estado responde ao toque — parte 2 de 2$', '(?m)^T-4=Vendas por Período$', 'LABEL=Geral: filtro Estado responde ao toque — parte 2 de 2 \(T-2\)', 'REASON=espera outra parte ficar pronta', '^(?![\s\S]*T-3=)')
# v3.57.0 — modo desprendido e target.ps1 -Kill: só o que o run registrou é encerrado; o de fora e o PID reaproveitado, não.
$kt = Join-Path $tmp 'kill-test.ps1'
[System.IO.File]::WriteAllText($kt, @'
param([string]$Checks, [string]$Proj)
. (Join-Path $Checks 'lib.ps1')
New-Item -ItemType Directory (Join-Path $Proj '.team-project') -Force | Out-Null
$mk = { Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 90' -PassThru -WindowStyle Hidden }
$a = & $mk; $b = & $mk; $c = & $mk
Start-Sleep 2
$null = Register-Detached $Proj 'android' @($a.Id) 'teste'
# v3.63.1: sem o SDK no ambiente — o -Kill do android limpa os adb forward da WebView, e o adb real da máquina (um accept de
# projeto rodando no emulador) perderia o forward dele no meio de um cenário (medido em 18/11: a suíte removeu o forward do piloto).
$env:ANDROID_HOME = Join-Path $Proj 'sem-sdk'; $env:ANDROID_SDK_ROOT = ''; $env:PATH = (@($env:PATH -split ';') | Where-Object { $_ -and $_ -notmatch '(?i)platform-tools|Android\\Sdk' }) -join ';'
$f = Join-Path $Proj '.team-project/.target-android.json'
$j = [System.IO.File]::ReadAllText($f) | ConvertFrom-Json
$j.procs = @($j.procs) + @([pscustomobject]@{ pid = $c.Id; created = '2001-01-01T00:00:00.0000000+00:00' })
[System.IO.File]::WriteAllText($f, ($j | ConvertTo-Json -Depth 4 -Compress))
$o = (& powershell -NoProfile -File (Join-Path $Checks 'target.ps1') -Target android -Kill -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '
Start-Sleep 2; $a.Refresh(); $b.Refresh(); $c.Refresh()
"1 saida: $o"
"2 registrado-morreu=$($a.HasExited) fora-do-registro-vivo=$(-not $b.HasExited) pid-reaproveitado-vivo=$(-not $c.HasExited) registro-apagado=$(-not (Test-Path $f))"
$o2 = (& powershell -NoProfile -File (Join-Path $Checks 'target.ps1') -Target android -Kill -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '
"3 de-novo: $o2"
foreach ($x in @($b, $c)) { try { Stop-Process -Id $x.Id -Force -ErrorAction SilentlyContinue } catch { } }
'@, $utf8)
$ko = (& powershell -NoProfile -ExecutionPolicy Bypass -File $kt -Checks $checks -Proj (Join-Path $tmp 'kill-proj') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.57.0 protocolo: target.ps1 -Kill encerra só o processo registrado pelo run (o de fora e o PID reaproveitado ficam; o registro some; de novo = nada registrado)' @{ Code = 0; Out = $ko } 0 @('1 saida: target android: -Kill — 1 encerrado\(s\), 0 já tinha\(m\) saído, 1 com PID reaproveitado', '2 registrado-morreu=True fora-do-registro-vivo=True pid-reaproveitado-vivo=True registro-apagado=True', '3 de-novo: target android: nada registrado')

# ---------- v3.57.3 (plugin-report do sprint 5 do garden; decisões do stakeholder de 10/11) ----------
$p = Join-Path $tmp 'v3573'; New-Project $p
$ErrorActionPreference = 'Continue'
& git -C $p init -q 2>$null; Put $p 'src/a.ts' "x`n"; Put $p '.gitignore' "coverage/`n.team-project/`n"
& git -C $p add -A 2>$null; & git -C $p -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
$plv = Join-Path $p '.team-project/sprints/1/plan/T-041-export.md'
$plv0 = [System.IO.File]::ReadAllText($plv, $utf8)
# Leitor da linha **Verificação:** (regra 35).
$gv = & { . (Join-Path $checks 'lib.ps1')
    $a = Get-PlanVerification "# P`n**Verificação:** dispensada — laudo sem código`n"
    $b = Get-PlanVerification "# P`n**Verificação:** comando — ``node --test scripts/x.test.mjs`` — runner nativo`n"
    $c = Get-PlanVerification "# P`n**Verificação:** talvez`n"
    $d = Get-PlanVerification "# P`n**Cenários:** nenhum — x`n"
    "A=$($a.Mode)|$($a.Reason) B=$($b.Mode)|$($b.Command)|$($b.Reason) C=$($c.Mode) D=$($null -eq $d)" }; $e = $e0
Check 'v3.57.3 regra 35: **Verificação:** dispensada / comando / fora do formato / ausente' @{ Code = 0; Out = $gv } 0 @('A=dispensada\|laudo sem código', 'B=comando\|node --test scripts/x\.test\.mjs\|runner nativo', 'C=inválida', 'D=True')
# plan.ps1: a linha da regra 35 (só a linha "verificação" importa aqui).
$cases35 = @(
    @('**Verificação:** dispensada — laudo sem código', '\| verificação \| ok \| dispensada — laudo sem código'),
    @("**Verificação:** comando — ``node --test scripts/x.test.mjs``", "\| verificação \| ok \| comando ``node --test scripts/x\.test\.mjs``"),
    @("**Verificação:** comando — ``npm install x``", '\| verificação \| falhou \| \*\*Verificação:\*\* comando que o run nunca roda: npm install x \(instalação\)'),
    @('**Verificação:** depois a gente vê', '\| verificação \| falhou \| \*\*Verificação:\*\* fora do formato'))
foreach ($c35 in $cases35) {
    [System.IO.File]::WriteAllText($plv, $plv0.Replace('## 3. Ambiente', "$($c35[0])`n`n## 3. Ambiente"), $utf8)
    $r = Invoke-Check 'plan.ps1' @('-Plan', $plv, '-Root', $p)
    Check "v3.57.3 regra 35 no plan.ps1: $($c35[0])" @{ Code = 0; Out = $r.Out } 0 @($c35[1])
}
[System.IO.File]::WriteAllText($plv, $plv0.Replace('## 3. Ambiente', "**Verificação:** dispensada — laudo`n`n**Mutações:**`n- M1 · teste ``tests/a.test.ts`` · ``src/a.ts`` · regra: aceitar valor igual ao limite`n`n## 3. Ambiente"), $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plv, '-Root', $p)
Check 'v3.57.3 regra 35: dispensa do full com **Mutações:** reprova' @{ Code = 0; Out = $r.Out } 0 @('\| verificação \| falhou \| \*\*Verificação:\*\* dispensada com \*\*Mutações:\*\*')
# verify.ps1: o comando do plano vira o passo "plano" no focused (sem -Tests) e no full.
Put $p '.team-project/guards.json' '{ "verify": { "focused": "Write-Output \"Tests: 2 passed {tests}\"", "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "suite": "Write-Output \"Tests: 12 passed\"" } }'
[System.IO.File]::WriteAllText($plv, $plv0.Replace('## 3. Ambiente', "**Verificação:** comando — ``Write-Output 'node: tests 3 pass 3'`` — runner nativo`n`n## 3. Ambiente"), $utf8)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Root', $p)
Check 'v3.57.3 regra 35: verify focused sem -Tests roda o comando do plano (passo "plano")' $r 0 @('verify focused T-041', 'plano: exit 0 .*tests 3 pass 3', 'o comando de \*\*Verificação:\*\* do plano rodou')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
Check 'v3.57.3 regra 35: verify full roda build, suíte e o passo "plano"' $r 0 @('build: exit 0', 'suite: exit 0', 'plano: exit 0')
# close.ps1: com a dispensa, o R7-verify é n-a mesmo sem verify full.
[System.IO.File]::WriteAllText($plv, $plv0.Replace('## 3. Ambiente', "**Verificação:** dispensada — laudo sem código`n`n## 3. Ambiente"), $utf8)
$vdir = Join-Path $p '.team-project/verify'
if (Test-Path -LiteralPath $vdir) { Get-ChildItem -LiteralPath $vdir -Recurse -Filter 'result.json' -File | ForEach-Object { [System.IO.File]::Delete($_.FullName) } }
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.57.3 regra 35: close com **Verificação:** dispensada → R7-verify n-a, o QA revisa' @{ Code = 0; Out = $r.Out } 0 @('\| R7-verify \| n-a \| o plano dispensa o verify full .*laudo sem código.*o QA revisa a dispensa')
[System.IO.File]::WriteAllText($plv, $plv0, $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.57.3 regra 35: sem a linha, o R7-verify segue exigindo o full' @{ Code = 0; Out = $r.Out } 0 @('\| R7-verify \| falhou \| sem verify full')

# verify.ps1 -Kill: a rodada viva da trava e o órfão registrado; e a rodada nova encerra o órfão da anterior que caiu.
$vk = Join-Path $tmp 'verify-kill.ps1'
[System.IO.File]::WriteAllText($vk, @'
param([string]$Checks, [string]$Proj)
. (Join-Path $Checks 'lib.ps1')
$u8 = New-Object System.Text.UTF8Encoding($false)
$d = Join-Path $Proj '.team-project/verify/1/T-041'; New-Item -ItemType Directory -Force $d | Out-Null
$mk = { Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 90' -PassThru -WindowStyle Hidden }
$owner = & $mk; $orph = & $mk; $out = & $mk
Start-Sleep 2
[System.IO.File]::WriteAllText((Join-Path $d 'verify.lock'), ([ordered]@{ pid = $owner.Id; started = $owner.StartTime.ToString('o'); mode = 'full'; at = 'agora' } | ConvertTo-Json -Compress), $u8)
[System.IO.File]::WriteAllText((Join-Path $d 'running.json'), ([ordered]@{ pid = $orph.Id; created = (Get-ProcessCreated $orph.Id); key = 'suite'; owner = 1; at = 'agora' } | ConvertTo-Json -Compress), $u8)
$o = (& powershell -NoProfile -File (Join-Path $Checks 'verify.ps1') -Task T-041 -Kill -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '
Start-Sleep 1; $owner.Refresh(); $orph.Refresh(); $out.Refresh()
"1 saida: $o"
"2 dono-morreu=$($owner.HasExited) orfao-morreu=$($orph.HasExited) de-fora-vivo=$(-not $out.HasExited) trava-saiu=$(-not (Test-Path (Join-Path $d 'verify.lock'))) registro-saiu=$(-not (Test-Path (Join-Path $d 'running.json')))"
$o2 = (& powershell -NoProfile -File (Join-Path $Checks 'verify.ps1') -Task T-041 -Kill -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '
"3 de-novo: $o2"
$orph2 = & $mk; Start-Sleep 2
[System.IO.File]::WriteAllText((Join-Path $d 'running.json'), ([ordered]@{ pid = $orph2.Id; created = (Get-ProcessCreated $orph2.Id); key = 'suite'; owner = 1; at = 'agora' } | ConvertTo-Json -Compress), $u8)
$o3 = (& powershell -NoProfile -File (Join-Path $Checks 'verify.ps1') -Task T-041 -Mode full -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '
Start-Sleep 1; $orph2.Refresh()
"4 rodada-nova: orfao-morreu=$($orph2.HasExited) $o3"
"5 running-depois-do-full=$(Test-Path (Join-Path $d 'running.json'))"
foreach ($x in @($out, $orph2)) { try { Stop-Process -Id $x.Id -Force -ErrorAction SilentlyContinue } catch { } }
'@, $utf8)
$ko = (& powershell -NoProfile -ExecutionPolicy Bypass -File $vk -Checks $checks -Proj $p 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.57.3 item 1: verify -Kill encerra a rodada viva da trava e o órfão registrado (o de fora fica); de novo = nada; a rodada nova encerra o órfão da anterior e não deixa registro' @{ Code = 0; Out = $ko } 0 @('1 saida: verify -Kill T-041: rodada full encerrada \(verify pid \d+, desde agora\).*órfão do passo suite encerrado', '2 dono-morreu=True orfao-morreu=True de-fora-vivo=True trava-saiu=True registro-saiu=True', '3 de-novo: verify -Kill T-041: nada a encerrar', '4 rodada-nova: orfao-morreu=True verify: encerrado o processo órfão da rodada anterior que caiu \(passo suite', '5 running-depois-do-full=False')

# v3.62.2 (sprint 6 do garden, Q-S6d): RODADA DESACOPLADA. O Claude Code encerra o comando do agente — e a árvore dele — quando
# o agente dá a resposta final; a suíte de 17–25 min morria com o turno do dev. Agora a rodada roda num processo criado pelo
# WMI e a chamada só a acompanha: exit 3 "RODANDO", o MESMO comando volta a acompanhá-la, e ela sobrevive à árvore de quem chamou.
$pj = Join-Path $tmp 'verify-desacoplado'; New-Project $pj
$ErrorActionPreference = 'Continue'
& git -C $pj init -q 2>$null; Put $pj '.gitignore' ".team-project/`n"; Put $pj 'src/calc.ts' "export const x = 1`n"
& git -C $pj add -A 2>$null; & git -C $pj -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
Put $pj '.team-project/guards.json' '{ "verify": { "minFreeMB": 0, "build": "Write-Output ''Build succeeded''", "suite": "Start-Sleep -Seconds 9; Write-Output ''Tests: 3 passed''" } }'
$jd62 = Join-Path $pj '.team-project/verify/1/T-041/job'
$env:TEAM_VERIFY_FRONT_SEC = '3'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
Check 'v3.62.2: full mais longo que a espera da chamada → exit 3 RODANDO em processo próprio, com a instrução de rodar o MESMO comando no mesmo turno' $r 3 @('verify full T-041 · RODANDO em processo próprio \(pid \d+', 'rode o MESMO comando de novo AGORA, no mesmo turno \(exit 3\)', 'Não encerre o turno para esperar')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'focused', '-Tests', 'src/calc.ts', '-Root', $pj)
Check 'v3.62.2: outro pedido da mesma Task com a rodada viva → OCUPADO, exit 5 (não abre uma segunda rodada)' $r 5 @('OCUPADO — outra rodada desta Task \(full, pid \d+', 'em processo próprio')
$env:TEAM_VERIFY_FRONT_SEC = '60'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
Check 'v3.62.2: o MESMO comando volta a acompanhar a mesma rodada e entrega o resultado dela (exit 0), sem deixar a pasta da rodada' @{ Code = $r.Code; Out = $r.Out + "`nJOB=" + (Test-Path -LiteralPath (Join-Path $jd62 'job.json')) } 0 @('acompanhando a rodada que já roda em processo próprio', 'tudo exit 0', 'suite: exit 0 .*Tests: 3 passed', 'JOB=False')
# A árvore de quem chamou morre no meio da suíte (o que o Claude Code faz no fim do turno): a rodada segue e a chamada seguinte a entrega.
Put $pj 'src/calc.ts' "export const x = 2`n"
$vs = Join-Path $tmp 'verify-sobrevive.ps1'
[System.IO.File]::WriteAllText($vs, @'
param([string]$Checks, [string]$Proj)
. (Join-Path $Checks 'lib.ps1')
$ag = Start-Process powershell -ArgumentList '-NoProfile', '-Command', "& powershell -NoProfile -ExecutionPolicy Bypass -File '$(Join-Path $Checks 'verify.ps1')' -Task T-041 -Mode full -Root '$Proj'" -PassThru -WindowStyle Hidden
# v3.68.1: espera a rodada desprendida aparecer (até 60 s), em vez de 5 s fixos — sob carga o verify ainda não tinha se desprendido.
$jd = Join-Path $Proj '.team-project/verify/1/T-041/job'; $t0 = Get-Date
do { Start-Sleep -Milliseconds 500; $j0 = Get-DetachedJob $jd } while (-not ($j0 -and $j0.State -eq 'running') -and ((Get-Date) - $t0).TotalSeconds -lt 60)
Start-Sleep -Seconds 1
$k = Stop-ProcessTree $ag.Id
$job = Get-DetachedJob (Join-Path $Proj '.team-project/verify/1/T-041/job')
"1 agente-encerrado=$($k -ge 1) rodada=$(if ($job) { $job.State } else { 'nenhuma' })"
'@, $utf8)
$so = (& powershell -NoProfile -ExecutionPolicy Bypass -File $vs -Checks $checks -Proj $pj 2>&1 | ForEach-Object { "$_" }) -join "`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
Check 'v3.62.2: a árvore de quem chamou encerrada no meio da suíte (o fim do turno do agente) — a rodada sobrevive e o MESMO comando a entrega' @{ Code = $r.Code; Out = $so + "`n" + $r.Out } 0 @('1 agente-encerrado=True rodada=running', 'acompanhando a rodada que já roda em processo próprio', 'tudo exit 0')
# Rodada que caiu sem resultado (executor encerrado de fora): a chamada diz e abre outra.
Put $pj 'src/calc.ts' "export const x = 3`n"
Put $pj '.team-project/verify/1/T-041/job/job.json' '{"sig":"task=T-041|mode=full|tests=|plan=|only=|precheck=False|fresh=False|timeout=0","label":"full","tree":"x","pid":999999,"created":"2001-01-01T00:00:00","at":"2026-11-17 13:43:00"}'
Put $pj '.team-project/verify/1/T-041/job/job.out' "linha da suíte que caiu`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
Check 'v3.62.2: rodada anterior que caiu sem gravar o resultado → a chamada diz, com o fim da saída, e abre outra' $r 0 @('terminou sem gravar o resultado .*fim da saída: linha da suíte que caiu', 'Abro uma rodada nova', 'tudo exit 0')
# Rodada terminada que ninguém recolheu (quem acompanhava caiu): na mesma árvore, o resultado é o dela; árvore mudada, roda de novo.
$env:TEAM_VERIFY_FRONT_SEC = '3'
Put $pj 'src/calc.ts' "export const x = 4`n"
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
# v3.62.3: espera a rodada terminar (job.exit) em vez de 12 s fixos — build + suíte de 9 s + o processo próprio levam ~15 s,
# e o caso falhava sempre, também na develop.
$t62 = [datetime]::UtcNow; while (-not (Test-Path -LiteralPath (Join-Path $jd62 'job.exit')) -and ([datetime]::UtcNow - $t62).TotalSeconds -lt 60) { Start-Sleep -Milliseconds 500 }
Start-Sleep -Seconds 1
$env:TEAM_VERIFY_FRONT_SEC = '60'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
Check 'v3.62.2: rodada terminada sem ninguém recolher, mesma árvore → o resultado é o dela, sem rodar de novo' $r 0 @('rodada deste pedido terminada às .* em processo próprio .* a mesma árvore; o resultado é o dela', 'tudo exit 0')
# -Kill encerra a rodada em processo próprio e a árvore dela.
$env:TEAM_VERIFY_FRONT_SEC = '3'
Put $pj 'src/calc.ts' "export const x = 5`n"
$null = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pj)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Kill', '-Root', $pj)
Start-Sleep -Seconds 1
$vivos62 = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { [string]$_.CommandLine -match [regex]::Escape($jd62) -or [string]$_.CommandLine -match [regex]::Escape("-Root '$pj'") }).Count
Check 'v3.62.2: verify -Kill encerra a rodada em processo próprio (executor, verify e suíte) e apaga a pasta dela' @{ Code = $r.Code; Out = $r.Out + "`nVIVOS=$vivos62 JOB=" + (Test-Path -LiteralPath (Join-Path $jd62 'job.json')) } 0 @('rodada em processo próprio encerrada \(\d+ processo', 'VIVOS=0 JOB=False')
Remove-Item Env:TEAM_VERIFY_FRONT_SEC -ErrorAction SilentlyContinue
# detach.ps1: comando longo do operator em processo próprio, com o mesmo contrato.
$dj = Join-Path $pj '.team-project/operator/1/T-041-longo'
$r = Invoke-Check 'detach.ps1' @('-Dir', $dj, '-Command', "Start-Sleep -Seconds 6; Write-Output 'pronto'; exit 7", '-WaitSeconds', '2', '-Root', $pj)
Check 'v3.62.2: detach.ps1 com comando mais longo que a espera → exit 3 RODANDO' $r 3 @('detach: RODANDO em processo próprio \(pid \d+', 'rode o MESMO comando de novo AGORA')
$r = Invoke-Check 'detach.ps1' @('-Dir', $dj, '-Command', "Write-Output outro", '-Root', $pj)
Check 'v3.62.2: detach.ps1 com outro comando na mesma pasta viva → OCUPADO, exit 5' $r 5 @('detach: OCUPADO — outro comando roda')
$r = Invoke-Check 'detach.ps1' @('-Dir', $dj, '-Command', "Start-Sleep -Seconds 6; Write-Output 'pronto'; exit 7", '-Root', $pj)
Check 'v3.62.2: detach.ps1, o MESMO comando: acompanha a rodada e sai com o exit do comando, com o log no disco' @{ Code = $r.Code; Out = $r.Out + "`nLOG=" + (Test-Path -LiteralPath (Join-Path $dj 'output.log')) } 7 @('acompanhando a rodada que já roda', 'detach: terminou · exit 7', '  pronto', 'LOG=True')

# quality.ps1 Q11: reaproveita a cobertura do verify full da mesma árvore; 0/0 vira "não medido".
Put $p '.team-project/guards.json' '{ "verify": { "build": "Write-Output ok", "suite": "Write-Output \"Tests: 12 passed\"", "coverage": "Write-Output \"All files  |  91.5 %\"" }, "quality": { "coverage": "Write-Output \"Statements   : Unknown% ( 0/0 )\"; exit 1" } }'
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $p)
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'v3.57.3 item 2: Q11 com o verify full da mesma árvore — reaproveitada (91.5 %), sem rodar o quality.coverage' $r 0 @('Q11 ok: .*reaproveitada do verify full da T-041 .*mesma árvore.*91\.5 % medido')
Put $p 'src/b.ts' "nova`n"   # árvore mudou: o full antigo não vale; o quality.coverage roda e não mede nada
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'v3.57.3 item 2: Q11 "Unknown% ( 0/0 )" → não medido, com a causa; não reprova o portão' $r 0 @('ATENÇÃO: Q11 não medida', 'Q11 não medido: .*a cobertura não mediu nada \(Unknown% / 0 de 0, exit 1\).*quality\.coverage')
Put $p '.team-project/guards.json' '{ "quality": { "coverage": "Write-Output \"Total coverage 42 %\"" } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'v3.57.3 item 2: Q11 medida abaixo do limiar segue reprovando' $r 1 @('Q11 falhou: .*42 % medido × limiar 80 % .*abaixo do limiar')
# v3.65.1 (garden S6-F12, D-20): com o coveragePattern do projeto, toda ocorrência conta e vale a menor, com o módulo na linha.
$covMods = 'OK módulo apresentacao: 89.63% de linhas — piso 88%\nOK módulo raiz: 85.00% de linhas — piso 84%\nOK módulo servicos: 93.84% de linhas — piso 92%'
Put $p '.team-project/guards.json' ('{ "quality": { "coverage": "Write-Output \"' + $covMods + '\"", "coveragePattern": "m.dulo\\s+\\S+:\\s+(\\d+(?:\\.\\d+)?)%" } }')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'v3.65.1: Q11 com coveragePattern — o menor percentual entre os módulos (85 de 3), com a linha do módulo' $r 0 @('Q11 ok: .*— 85 % medido × limiar 80 % · exit 0 · o menor de 3 \(''m.dulo raiz: 85\.00%''\)')
Put $p '.team-project/guards.json' ('{ "quality": { "coverage": "Write-Output \"' + ($covMods -replace '85\.00', '72.40') + '\"", "coveragePattern": "m.dulo\\s+\\S+:\\s+(\\d+(?:\\.\\d+)?)%" } }')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $p)
Check 'v3.65.1: Q11 com coveragePattern — um módulo abaixo do limiar reprova, mesmo com o primeiro acima' $r 1 @('Q11 falhou: .*— 72\.4 % medido × limiar 80 % .*o menor de 3 \(''m.dulo raiz: 72\.40%''\).*abaixo do limiar')
# v3.65.1 (garden S6-F11, D-19): Q9 conta só o marcador, não a palavra em caixa alta no meio da frase.
$pt = Join-Path $tmp 'quality-todo'; New-Project $pt
Put $pt '.team-project/guards.json' '{}'
Put $pt 'src/a.ts' "// app.module.ts) e cobre TODO o app de uma vez`n// adicionar a opção ANO TODO`" — culturas`nexport const TODOS = 1`n"
Put $pt 'src/b.ts' "const x = 1 // TODO melhorar`n/* FIXME vazamento */`n * TODO no bloco`n// pendente: TODO(lote) e FIXME: aqui`n# TODO em script`n// TODO T-041 com ID`n"
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pt)
Check 'v3.65.1: Q9 — "cobre TODO o app", "ANO TODO" e TODOS não contam; o marcador (//, /*, *, #, TODO(, FIXME:) conta; com ID não' $r 1 @('Q9 falhou: .*— 5 sem ID: src/b\.ts:1, src/b\.ts:2, src/b\.ts:3, src/b\.ts:4, src/b\.ts:5', '^(?![\s\S]*src/a\.ts)')
Put $pt '.team-project/guards.json' '{ "quality": { "todoPattern": "\\bXXX\\b" } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pt)
Check 'v3.65.1: Q9 — quality.todoPattern troca a regra do marcador' $r 0 @('Q9 ok')

# v3.69.0 (régua de qualidade, standards/quality-measure.md): a medida comum (arquivos, módulos do SDD, anéis da Ficha,
# arestas pela varredura de import), o calendário do "não configurado", a régua (Q29, exceção com DT) e o pedaço da Task.
$pm69 = Join-Path $tmp 'quality-measure'; New-Project $pm69
$big69 = ((1..305 | ForEach-Object { "export const v$_ = $_;" }) -join "`n")
Put $pm69 '.team-project/guards.json' '{}'
Put $pm69 'src/vendas/a.ts' ("import { b } from '../estoque/b';`n" + $big69 + "`n")
Put $pm69 'src/estoque/b.ts' "import { a } from '../vendas/a';`nexport const b = 1;`n"
Put $pm69 'src/vendas/domain/e.ts' "import { x } from '../app/x';`nexport const e = 1;`n"
Put $pm69 'src/vendas/app/x.ts' "export const x = 1;`n"
Put $pm69 'src/solto/c.ts' "export const c = 1;`n"
$sdd69 = "# 03. Arquitetura`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| vendas | ``src/vendas/`` | vende |`n| estoque | ``src/estoque/`` | guarda o saldo |`n`n# 2b. Ficha de Vinculação de Stack`n`n| # | Vinculação | Valor |`n|---|---|---|`n| V1 | Domínio | ``src/vendas/domain`` |`n| V2 | Aplicação | ``src/vendas/app`` |`n| V9 | Duplicação | não aplicável — revisão do QA na frente 2 |`n"
Put $pm69 'docs/sdd/03-architecture.md' $sdd69
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pm69)
Check 'v3.69.0: existente sem régua — Q25, Q26 (fora de módulo), Q27 (ciclo) e Q1 (anel) avisam sem reprovar; Q28 não aplicável pela Ficha; measure.json e growth.md' @{ Code = $r.Code; Out = $r.Out + "`nM=$(Test-Path -LiteralPath (Join-Path $pm69 '.team-project/quality/1/S1/measure.json')) G=$(Test-Path -LiteralPath (Join-Path $pm69 '.team-project/quality/1/S1/growth.md'))" } 0 @('Q25 aviso: .*src/vendas/a\.ts \(306 linhas\)', 'Q26 aviso: .*src/solto/c\.ts fora de todo módulo', 'Q27 aviso: .*ciclo estoque ↔ vendas', 'Q1 aviso: .*src/vendas/domain/e\.ts → src/vendas/app/x\.ts', 'Q28 não aplicável: .*Ficha V9', 'Q29 não configurado: .*sem régua', 'AVISO: .*projeto existente sem a régua', 'M=True G=True')
Put $pm69 '.team-project/sprints/0/foundation.md' "# Sprint 0`n`n| Campo | Valor |`n|---|---|`n| **Tipo** | novo — o SDD veio do /sm sdd |`n| **Estado** | concluído |`n"
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pm69)
Check 'v3.69.0: projeto novo (sprint 0 do tipo novo) — a violação reprova e a regra sem medida (Q6) falha' $r 1 @('Q25 falhou: .*src/vendas/a\.ts', 'Q27 falhou: .*ciclo', 'Q6 falhou: .*sem medida: .*projeto novo')
Remove-Item -LiteralPath (Join-Path $pm69 '.team-project/sprints/0') -Recurse -Force
Put $pm69 'docs/sdd/03-architecture.md' ($sdd69 + "| V13 | Métricas | não aplicável — a revisão do QA mede a complexidade |`n")
$r = Invoke-Check 'quality.ps1' @('-Baseline', '-Init', '-Root', $pm69)
Check 'v3.69.0: quality -Baseline -Init grava a régua; existente reprova a partir do sprint seguinte' $r 0 @('régua gravada em \.team-project/quality/baseline\.json — 5 arquivo\(s\), 2 módulo\(s\), 1 acima de 300 linhas', 'reprova a partir do sprint 2')
$r = Invoke-Check 'quality.ps1' @('-Baseline', '-Init', '-Root', $pm69)
Check 'v3.69.0: a segunda -Init é recusada — só o portão e o fix atualizam a régua' $r 2 @('a régua já existe')
Put $pm69 'src/vendas/a.ts' ("import { b } from '../estoque/b';`n" + $big69 + "`nexport const z1 = 1;`nexport const z2 = 2;`n")
Put $pm69 'src/estoque/novo.ts' (((1..301 | ForEach-Object { "export const n$_ = $_;" }) -join "`n") + "`n")
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pm69)
Check 'v3.69.0: sprint de aviso — legado que cresce (Q29) e arquivo novo acima do limite (Q25) avisam; o ciclo da régua não conta' $r 0 @('Q29 aviso: .*src/vendas/a\.ts: 306 → 308 linhas', 'Q25 aviso: .*src/estoque/novo\.ts \(301 linhas\)', 'Q27 ok: .*1 ciclo\(s\) já na régua', 'Q6 não aplicável: .*Ficha V13', 'sprint de aviso: a régua reprova a partir do sprint 2')
$bp69 = Join-Path $pm69 '.team-project/quality/baseline.json'
$bj69 = [System.IO.File]::ReadAllText($bp69, $utf8) | ConvertFrom-Json; $bj69.enforceFrom = 1
[System.IO.File]::WriteAllText($bp69, ($bj69 | ConvertTo-Json -Depth 8), $utf8)
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pm69)
Check 'v3.69.0: régua em vigor — o legado que cresceu e o arquivo novo grande reprovam' $r 1 @('Q29 falhou: .*306 → 308', 'Q25 falhou: .*novo\.ts', 'régua em vigor desde o sprint 1')
Remove-Item -LiteralPath (Join-Path $pm69 'src/estoque/novo.ts') -Force
$bj69.exceptions = @([pscustomobject]@{ dt = 'DT-001'; rule = 'Q25'; path = 'src/vendas/a.ts'; value = 310; limit = 300; since = 'S1' })
[System.IO.File]::WriteAllText($bp69, ($bj69 | ConvertTo-Json -Depth 8), $utf8)
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pm69)
Check 'v3.69.0: exceção com DT permite o valor gravado (308 ≤ 310)' $r 0 @('Q29 ok', 'Q25 ok: .*1 acima do limite na régua, sem crescer')
Put $pm69 'tools/clones.json' '{"clones":[{"lines":40,"tokens":200,"a":{"path":"src/vendas/app/x.ts","start":1,"end":40},"b":{"path":"src/estoque/b.ts","start":1,"end":40}}],"duplication":{"pct":2.5}}'
Put $pm69 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "custom", "command": "Copy-Item -LiteralPath tools/clones.json -Destination {out}" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'T-001', '-Files', 'src/solto/c.ts', '-Measure', '-Root', $pm69)
Check 'v3.69.0: -Files — o clone que não toca o pedaço da Task não conta (custom lê o formato comum)' $r 0 @('Q28 ok: .*1 clone\(s\) medidos por custom', '^(?![\s\S]*Q9 )')
$r = Invoke-Check 'quality.ps1' @('-Id', 'T-002', '-Files', 'src/estoque/b.ts', '-Measure', '-Root', $pm69)
Check 'v3.69.0: -Files — o clone com uma ponta no pedaço da Task reprova (Q28)' $r 1 @('Q28 falhou: .*src/vendas/app/x\.ts:1-40 ⇄ src/estoque/b\.ts:1-40 \(40 linhas\)')

# v3.69.0: os conversores por formato (quality-formats/) — ESLint, dependency-cruiser, jscpd, SARIF — e o desconhecido.
$pc69 = Join-Path $tmp 'quality-formats'; New-Project $pc69
Put $pc69 'src/m1/a.ts' "export function calc(a: number) {`n  return a;`n}`n"
Put $pc69 'src/m2/b.ts' "export const b = 1;`n"
Put $pc69 'docs/sdd/03-architecture.md' "# 03`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| m1 | ``src/m1/`` | um |`n| m2 | ``src/m2/`` | dois |`n"
Put $pc69 'tools/eslint.json' (ConvertTo-Json -Depth 5 @(@{ filePath = (Join-Path $pc69 'src/m1/a.ts'); messages = @(@{ ruleId = 'complexity'; message = "Function 'calc' has a complexity of 12. Maximum allowed is 0."; line = 1 }) }))
Put $pc69 'tools/depcruise.json' '{"modules":[{"source":"src/m1/a.ts","dependencies":[{"resolved":"src/m2/b.ts","coreModule":false,"couldNotResolve":false}]},{"source":"src/m2/b.ts","dependencies":[{"resolved":"src/m1/a.ts"},{"resolved":"fs","coreModule":true}]}]}'
Put $pc69 'tools/jscpd.json' '{"duplicates":[{"lines":35,"tokens":150,"firstFile":{"name":"src/m1/a.ts","start":1,"end":35},"secondFile":{"name":"src/m2/b.ts","start":1,"end":35}}],"statistics":{"total":{"percentage":2.5}}}'
Put $pc69 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "eslint", "command": "Copy-Item -LiteralPath tools/eslint.json -Destination {out}" }, { "tool": "depcruise", "command": "Copy-Item -LiteralPath tools/depcruise.json -Destination {out}" }, { "tool": "jscpd", "command": "Copy-Item -LiteralPath tools/jscpd.json -Destination {dir}/jscpd-report.json" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pc69)
Check 'v3.69.0: conversores ESLint (função pelo caminho absoluto), dependency-cruiser (arestas, sem módulo do Node) e jscpd (clones e %)' $r 0 @('Q6 aviso: .*src/m1/a\.ts:1 calc \(complexidade 12\)', 'Q27 aviso: .*ciclo m1 ↔ m2', 'Q26 ok: .*arestas por depcruise', 'Q28 aviso: .*src/m1/a\.ts:1-35 ⇄ src/m2/b\.ts:1-35', 'Q8 ok: .*2\.5 % do projeto')
Put $pc69 'tools/r.sarif' '{"version":"2.1.0","runs":[{"results":[{"ruleId":"CA1502","message":{"text":"Method ''run'' has a cyclomatic complexity of ''25''."},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/m2/b.ts"},"region":{"startLine":1}}}]},{"ruleId":"CA1822","message":{"text":"Mark members as static"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/m2/b.ts"},"region":{"startLine":1}}}]}]}]}'
Put $pc69 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "sarif", "command": "Copy-Item -LiteralPath tools/r.sarif -Destination {out}" }, { "tool": "pmd", "command": "Write-Output x" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pc69)
Check 'v3.69.0: conversor SARIF (complexidade da mensagem; achado de outra regra fora) e ferramenta sem conversor (falha da medida)' $r 1 @('Q6 aviso: .*src/m2/b\.ts:1 run \(complexidade 25\)', 'medida falhou: .*conversor desconhecido ''pmd''', '^(?![\s\S]*CA1822)')
# v3.73.1 (plano-api-design.md, etapa 3): a borda HTTP na régua — o conversor openapi, as rotas do 05, a Q30 (OpenAPI × 05
# nos dois sentidos e status de sucesso) e a Q31 (o mecânico da rota e a paginação), a régua por operação e a exceção.
$ph731 = Join-Path $tmp 'quality-http'; New-Project $ph731
Put $ph731 'src/pedidos/api.ts' "export const api = 1;`n"
$sdd731 = "# 03. Arquitetura`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| pedidos | ``src/pedidos/`` | pedidos |`n`n# 2b. Ficha`n`n| # | Vinculação | Valor |`n|---|---|---|`n| V6 | Regra de dependência | não aplicável — revisão do QA |`n| V9 | Duplicação | não aplicável — revisão do QA |`n| V13 | Métricas | não aplicável — revisão do QA |`n"
Put $ph731 'docs/sdd/03-architecture.md' $sdd731
$doc731 = "# 05. Modelagem de APIs`n`n## Pedidos`n`n``````http`nGET    /v1/pedidos          # lista`nPOST   /v1/pedidos`nGET    /v1/pedidos/{pedidoId}`nDELETE /v1/pedidos/{id}`n```````n"
Put $ph731 'docs/sdd/05-api-model.md' $doc731
Put $ph731 '.team-project/guards.json' '{}'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: borda pelo 05 e sem a entrada openapi — Q30 e Q31 não configuradas (projeto existente: aviso)' $r 0 @('Q30 não configurado: .*sem a entrada openapi em quality\.measure \(4 rota\(s\) em docs/sdd/05-api-model\.md\)', 'Q31 não configurado')
Put $ph731 'docs/sdd/03-architecture.md' ($sdd731 + "| V23 | Borda HTTP | não aplicável — sem borda HTTP própria |`n")
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: V23 "não aplicável" na Ficha — Q30 e Q31 não aplicáveis' $r 0 @('Q30 não aplicável: .*Ficha V23', 'Q31 não aplicável: .*Ficha V23')
Put $ph731 'docs/sdd/03-architecture.md' $sdd731
$oa731 = '{ "openapi": "3.1.0", "servers": [ { "url": "https://api.test/v1" } ],' +
    ' "components": { "schemas": { "Pagina": { "type": "object", "properties": { "items": { "type": "array" }, "total": { "type": "integer" } } } } },' +
    ' "paths": {' +
    '  "/pedidos": { "get": { "parameters": [ { "name": "page", "in": "query" }, { "name": "pageSize", "in": "query" } ], "responses": { "200": { "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Pagina" } } } } } },' +
    '               "post": { "responses": { "201": {}, "422": {} } } },' +
    '  "/pedidos/{id}": { "get": { "responses": { "200": {} } }, "put": { "responses": { "200": {} } } },' +
    '  "/Clientes/{a}/x/{b}/y/{c}": { "get": { "responses": { "404": {} } } },' +
    '  "/itens.json": { "get": { "responses": { "200": { "content": { "application/json": { "schema": { "type": "array" } } } } } } },' +
    '  "/lotes/": { "get": { "responses": { "200": { "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Pagina" } } } } } } }' +
    ' } }'
Put $ph731 'tools/openapi.json' $oa731
Put $ph731 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "openapi", "command": "Copy-Item -LiteralPath tools/openapi.json -Destination {out}" } ] } }'
Put $ph731 '.team-project/sprints/0/foundation.md' "# Sprint 0`n`n| Campo | Valor |`n|---|---|`n| **Tipo** | novo — o SDD veio do /sm sdd |`n| **Estado** | concluído |`n"
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: projeto novo — verbo divergente (PUT na OpenAPI, DELETE no 05), rota só na OpenAPI, sem 2xx, kebab-case, aninhamento, extensão, barra e lista sem paginação reprovam' $r 1 @('Q30 falhou: .*PUT /v1/pedidos/\{id\}: só na OpenAPI \(falta no 05\)', 'Q30 falhou: .*DELETE /v1/pedidos/\{id\}: no 05 e não na OpenAPI', 'Q30 falhou: .*GET /v1/Clientes/\{a\}/x/\{b\}/y/\{c\}: só na OpenAPI \(falta no 05\), sem status de sucesso', 'Q31 falhou: .*GET /v1/Clientes/\{a\}/x/\{b\}/y/\{c\}: aninhamento acima de dois níveis, segmento fora de kebab-case', 'Q31 falhou: .*GET /v1/itens\.json: extensão no caminho, lista sem paginação', 'Q31 falhou: .*GET /v1/lotes/: barra no fim, lista sem paginação', '^(?![\s\S]*GET /v1/pedidos: )')
Put $ph731 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "openapi", "command": "Write-Output nada" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: o comando que não grava a OpenAPI é falha da medida, não "não aplicável"' $r 1 @('medida falhou: .*a saída de openapi não foi lida.*a OpenAPI não foi gravada', 'Q30 falhou: .*sem medida')
Put $ph731 '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "openapi", "command": "Copy-Item -LiteralPath tools/openapi.json -Destination {out}" } ] } }'
Remove-Item -LiteralPath (Join-Path $ph731 '.team-project/sprints/0') -Recurse -Force
$r = Invoke-Check 'quality.ps1' @('-Baseline', '-Init', '-Root', $ph731)
$bp731 = Join-Path $ph731 '.team-project/quality/baseline.json'
$bj731 = [System.IO.File]::ReadAllText($bp731, $utf8) | ConvertFrom-Json
Check 'v3.73.1: a régua grava sources.http e as divergências de cada operação (http.operations)' @{ Code = $r.Code; Out = "src=$($bj731.sources.http) ops=$(@($bj731.http.operations.PSObject.Properties).Count) put=$(@($bj731.http.operations.'PUT /v1/pedidos/{}'.Q30) -join ',')" } 0 @('src=openapi ops=8 put=so-openapi')
$bj731.enforceFrom = 1; [System.IO.File]::WriteAllText($bp731, ($bj731 | ConvertTo-Json -Depth 8), $utf8)
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: a divergência que a régua já tinha não piora e passa; nenhuma nova' $r 0 @('Q30 ok: .*com a divergência que a régua já tinha, sem piorar', 'Q31 ok: .*3 com a divergência que a régua já tinha')
Put $ph731 'tools/openapi.json' ($oa731.Replace('"/lotes/":', '"/Novo-Item": { "get": { "responses": { "200": {} } } }, "/lotes/":'))
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: régua em vigor — a operação nova que diverge reprova; as antigas, não' $r 1 @('Q31 falhou: .* — 1: GET /v1/Novo-Item: segmento fora de kebab-case', 'Q30 falhou: .* — 1: GET /v1/Novo-Item: só na OpenAPI', '^(?![\s\S]*Q31 falhou: .*itens\.json)')
$r = Invoke-Check 'quality.ps1' @('-Debt', 'DT-031', '-Rule', 'Q31', '-Path', 'GET /v1/Novo-Item/', '-Root', $ph731)
$r2 = Invoke-Check 'quality.ps1' @('-Debt', 'DT-031', '-Rule', 'Q31', '-Path', 'src/pedidos/api.ts', '-Root', $ph731)
Check 'v3.73.1: quality -Debt na Q31 grava a exceção pela operação normalizada; caminho de arquivo é recusado' @{ Code = $r.Code; Out = $r.Out + "`nR2=$($r2.Code) $($r2.Out)" } 0 @('exceção da régua gravada — DT-031 · Q31 · GET /v1/Novo-Item · 1', 'R2=2 .*o -Path é a operação')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: a exceção da Q31 deixa passar a operação até o valor gravado; a Q30 dela segue reprovando' $r 1 @('Q31 ok: .*1 pela exceção da régua \(DT\)', 'Q30 falhou: .* — 1: GET /v1/Novo-Item')
# v3.73.2: a Q30 e a Q31 na medida da Task (Get-QmRows com as linhas dela, como o verify full chama) — a borda é julgada
# inteira, pela régua da operação: a operação nova que diverge reprova a Task; a que já divergia passa.
$m732 = @(Get-ChildItem -LiteralPath (Join-Path $ph731 '.team-project/quality') -Recurse -Filter 'measure.json' | Where-Object { $_.Directory.Name -eq 'S1' })[0].FullName
$oT732 = & $lib63 ". '$(Join-Path $checks 'quality-lib.ps1')'; `$m = Get-Content -Raw -Encoding UTF8 '$m732' | ConvertFrom-Json; `$b = Read-QmBaseline '$ph731'; `$s = New-Object 'System.Collections.Generic.HashSet[int]'; [void]`$s.Add(1); `$r = Get-QmRows `$m `$b @('src/pedidos/api.ts') @{ Mode = 'reprova'; Why = 't' } @{ architecture = `$false; metrics = `$false; duplication = `$false } @{ 'src/pedidos/api.ts' = `$s }; foreach (`$x in `$r.Rows) { if (`$x.regra -in 'Q30', 'Q31') { `$x.regra + '=' + `$x.resultado + ' :: ' + `$x.linha } }"
Check 'v3.73.2: na medida da Task, a operação nova que diverge reprova (Q30) e a exceção da Q31 vale; as antigas passam' @{ Code = 0; Out = $oT732 } 0 @('(?m)^Q30=falhou :: 1: GET /v1/Novo-Item: só na OpenAPI', '(?m)^Q31=ok :: .*3 com a divergência que a régua já tinha.*1 pela exceção')
# v3.73.2: o débito do portão — o achado da Q30 resolvido como debt com o DT vira exceção pela operação da coluna Onde.
$gd732 = Join-Path $tmp 'gate-debt-732.ps1'
[System.IO.File]::WriteAllText($gd732, "param([string]`$Checks, [string]`$Root, [string]`$N)`n`$ErrorActionPreference = 'Stop'`n. (Join-Path `$Checks 'lib.ps1'); . (Join-Path `$Checks 'quality-lib.ps1'); . (Join-Path `$Checks 'quality-debt.ps1')`n`"DEBT=[`$((Add-QmGateDebts `$Root (Join-Path `$Root `".team-project/sprints/`$N`") `$N) -join '; ')]`"`n", (New-Object System.Text.UTF8Encoding($true)))
Put $ph731 '.team-project/sprints/1/validation.md' "# Validação`n`n| ID | Task | Achado | Onde | Cause | State |`n|---|---|---|---|---|---|`n| S1-F1 | T-001 | Q30: rota só na OpenAPI | ``GET /v1/Novo-Item`` | code | debt |`n| S1-F2 | T-002 | Q31: arquivo ``src/pedidos/api.ts`` sem operação | ``src/pedidos/api.ts:1`` | code | debt |`n"
Put $ph731 '.team-project/sprints/1/gate/S1-F1.md' "# S1-F1`n`n**Resolution:** debt — DT-030 no Product Backlog`n"
Put $ph731 '.team-project/sprints/1/gate/S1-F2.md' "# S1-F2`n`n**Resolution:** debt — DT-032 no Product Backlog`n"
$og732 = & powershell -NoProfile -ExecutionPolicy Bypass -File $gd732 -Checks $checks -Root $ph731 -N 1 2>&1 | Out-String
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.2 portão: débito da Q30 com DT vira exceção pela operação (a Q31 sem operação no achado não vira); a medida passa' @{ Code = $r.Code; Out = "$og732`n$($r.Out)" } 0 @('DEBT=\[DT-030 Q30 GET /v1/Novo-Item \(1 × 0\)\]', 'Q30 ok: .*1 pela exceção da régua \(DT\)', '^(?![\s\S]*DT-032)')
$bj731 = [System.IO.File]::ReadAllText($bp731, $utf8) | ConvertFrom-Json
$bj731.sources.PSObject.Properties.Remove('http'); [System.IO.File]::WriteAllText($bp731, ($bj731 | ConvertTo-Json -Depth 8), $utf8)
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ph731)
Check 'v3.73.1: régua gravada antes da borda (sem sources.http) — não separa nova de antiga: aviso, com a ordem de regravar' $r 0 @('Q30 aviso: .*régua foi gravada sem a medida da borda HTTP', 'Q30 ok:')
$pn731 = Join-Path $tmp 'quality-http-none'; New-Project $pn731
Put $pn731 'src/a.ts' "export const a = 1;`n"
Put $pn731 '.team-project/guards.json' '{}'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pn731)
Check 'v3.73.1: sem rota no 05 e sem a entrada openapi (app sem API própria) — Q30 e Q31 não saem' $r 0 @('Q25 ', '^(?![\s\S]*Q3[01] )')

# v3.69.3 (as outras stacks): os conversores roslyn-metrics, pmd-cpd e jdeps, a varredura do Go pelo go.mod, as mensagens do
# ruff e do golangci-lint no SARIF e o bloco measure de cada perfil de stack.
$pj = Join-Path $tmp 'quality-java'; New-Project $pj
Put $pj 'src/main/java/com/app/vendas/Pedido.java' "package com.app.vendas;`nimport com.app.estoque.Saldo;`npublic class Pedido { }`n"
Put $pj 'src/main/java/com/app/estoque/Saldo.java' "package com.app.estoque;`npublic class Saldo { }`n"
Put $pj 'src/main/java/com/app/estoque/SaldoKt.java' "package com.app.estoque;`npublic class SaldoKt { }`n"
Put $pj 'docs/sdd/03-architecture.md' "# 03`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| vendas | ``src/main/java/com/app/vendas/`` | vende |`n| estoque | ``src/main/java/com/app/estoque/`` | guarda o saldo |`n"
$absJ = Join-Path $pj 'src\main\java\com\app\vendas\Pedido.java'
Put $pj 'tools/cpd.xml' "WARN aviso antes do XML`n<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<pmd-cpd>`n<duplication lines=`"42`" tokens=`"180`">`n<file line=`"10`" endline=`"51`" column=`"1`" path=`"$absJ`"/>`n<file line=`"3`" path=`"src/main/java/com/app/estoque/Saldo.java`"/>`n<codefragment><![CDATA[x]]></codefragment>`n</duplication>`n</pmd-cpd>`n"
Put $pj 'tools/m/App.Metrics.xml' "<?xml version=`"1.0`" encoding=`"utf-8`"?>`n<CodeMetricsReport Version=`"1.0`"><Targets><Target Name=`"App.csproj`"><Assembly Name=`"App`"><Namespaces><Namespace Name=`"com.app.vendas`"><Types><NamedType Name=`"Pedido`"><Members>`n<Method Name=`"decimal Pedido.Calcular(Dictionary&lt;string, int&gt; itens, int qtd, bool frete)`" File=`"$absJ`" Line=`"12`"><Metrics><Metric Name=`"CyclomaticComplexity`" Value=`"14`" /><Metric Name=`"SourceLines`" Value=`"60`" /></Metrics></Method>`n<Method Name=`"void Pedido.SemArquivo()`"><Metrics><Metric Name=`"CyclomaticComplexity`" Value=`"99`" /></Metrics></Method>`n</Members></NamedType></Types></Namespace></Namespaces></Assembly></Target></Targets></CodeMetricsReport>`n"
Put $pj 'tools/m/Outro.Metrics.xml' "<?xml version=`"1.0`" encoding=`"utf-8`"?>`n<CodeMetricsReport Version=`"1.0`"><Targets><Target Name=`"Outro.csproj`"><Assembly Name=`"Outro`"><Namespaces><Namespace Name=`"com.app.estoque`"><Types><NamedType Name=`"Saldo`"><Members>`n<Method Name=`"void Saldo.Somar(int a)`" File=`"src/main/java/com/app/estoque/Saldo.java`" Line=`"2`"><Metrics><Metric Name=`"CyclomaticComplexity`" Value=`"2`" /><Metric Name=`"LinesOfCode`" Value=`"3`" /></Metrics></Method>`n</Members></NamedType></Types></Namespace></Namespaces></Assembly></Target></Targets></CodeMetricsReport>`n"
Put $pj 'tools/jdeps.txt' "app.jar -> java.base`n   com.app.vendas.Pedido                              -> com.app.estoque.Saldo                              app.jar`n   com.app.vendas.Pedido                              -> java.lang.Object                                   java.base`n   com.app.estoque.SaldoKt`$Companion                  -> com.app.vendas.Pedido                              app.jar`n"
Put $pj '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "pmd-cpd", "command": "Copy-Item -LiteralPath tools/cpd.xml -Destination {out}" }, { "tool": "roslyn-metrics", "command": "Copy-Item -Path tools/m/*.xml -Destination {dir}" }, { "tool": "jdeps", "command": "Copy-Item -LiteralPath tools/jdeps.txt -Destination {out}" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pj)
$mj = [System.IO.File]::ReadAllText((Join-Path $pj '.team-project/quality/1/S1/measure.json'), $utf8) | ConvertFrom-Json
$fnj = (@($mj.files) | ForEach-Object { $f = $_; @($f.functions) | Where-Object { $_ } | ForEach-Object { "$($f.path):$($_.name):$($_.complexity):$($_.loc):$($_.params)" } }) -join ' ; '
$edj = (@($mj.edges) | ForEach-Object { "$($_.from)>$($_.to)" }) -join ' ; '
Check 'v3.69.3: conversores roslyn-metrics (todos os XML da pasta; genérico conta 1 parâmetro; método sem File fora), pmd-cpd (aviso antes do XML; caminho absoluto) e jdeps (classe interna e o pacote do JDK)' @{ Code = $r.Code; Out = "$($r.Out)`nFN=$fnj`nED=$edj" } 0 @('Q28 aviso: .*src/main/java/com/app/vendas/Pedido\.java:10-51 ⇄ src/main/java/com/app/estoque/Saldo\.java:3-44 \(42 linhas\)', 'Q6 aviso: .*Pedido\.java:12 Calcular \(complexidade 14, 60 linhas\)', 'Q26 ok: .*arestas por jdeps', 'Q27 aviso: .*ciclo estoque ↔ vendas', 'FN=.*Pedido\.java:Calcular:14:60:3', 'Saldo\.java:Somar:2:3:1', '^(?![\s\S]*SemArquivo)', 'ED=src/main/java/com/app/vendas/Pedido\.java>src/main/java/com/app/estoque/Saldo\.java ; src/main/java/com/app/estoque/SaldoKt\.java>src/main/java/com/app/vendas/Pedido\.java$')

$pg = Join-Path $tmp 'quality-go'; New-Project $pg
Put $pg 'go.mod' "module github.com/acme/loja`n`ngo 1.22`n"
Put $pg 'internal/cmd/main.go' "package main`n`nimport (`n  `"fmt`"`n  v `"github.com/acme/loja/internal/vendas`"`n)`n"
Put $pg 'internal/vendas/v.go' "package vendas`n`nimport `"github.com/acme/loja/internal/estoque`"`n"
Put $pg 'internal/vendas/v_test.go' "package vendas`n`nimport `"github.com/acme/loja/internal/cmd`"`n"
Put $pg 'internal/estoque/e.go' "package estoque`n"
Put $pg '.team-project/guards.json' '{ "quality": { "sourceRoots": ["internal"] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pg)
$mg = [System.IO.File]::ReadAllText((Join-Path $pg '.team-project/quality/1/S1/measure.json'), $utf8) | ConvertFrom-Json
Check 'v3.69.3: varredura do Go — import simples e em bloco pelo module do go.mod; biblioteca padrão e arquivo de teste fora' @{ Code = $r.Code; Out = "$($r.Out)`nED=" + ((@($mg.edges) | ForEach-Object { "$($_.from)>$($_.to)" }) -join ' ; ') } 0 @('ED=internal/cmd/main\.go>internal/vendas/v\.go ; internal/vendas/v\.go>internal/estoque/e\.go$')

$ps = Join-Path $tmp 'quality-sarif-msg'; New-Project $ps
Put $ps 'src/app/pedido.py' "def calcular(a):`n    return a`n"
Put $ps 'src/svc/v.go' "package svc`n"
Put $ps 'tools/r.sarif' '{"version":"2.1.0","runs":[{"results":[{"ruleId":"C901","message":{"text":"`calcular` is too complex (14 > 10)"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/app/pedido.py"},"region":{"startLine":1}}}]},{"ruleId":"PLR0913","message":{"text":"Too many arguments in function definition (6 > 4)"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/app/pedido.py"},"region":{"startLine":1}}}]},{"ruleId":"E501","message":{"text":"Line too long (120 > 88)"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/app/pedido.py"},"region":{"startLine":2}}}]},{"ruleId":"funlen","message":{"text":"Function ''run'' is too long (60 > 50)"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/svc/v.go"},"region":{"startLine":1}}}]}]}]}'
Put $ps '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "sarif", "command": "Copy-Item -LiteralPath tools/r.sarif -Destination {out}" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $ps)
Check 'v3.69.3: SARIF do ruff (too complex, too many arguments) e do funlen (too long) entram; a linha longa (E501) não' $r 0 @('Q6 aviso: .*src/app/pedido\.py:1 calcular \(complexidade 14, 6 parâmetros\)', 'src/svc/v\.go:1 run \(60 linhas\)', '^(?![\s\S]*pedido\.py:2)')

# v3.69.6: o SARIF do detekt — a categoria (detekt.complexity.*) não decide o campo; os parâmetros são contados na assinatura
# (genérico, tipo função e texto com vírgula), não lidos do limite; a condição complexa fica fora; o nome não é o "'11'" do limite.
$pd = Join-Path $tmp 'quality-sarif-detekt'; New-Project $pd
Put $pd 'src/ui/a.kt' "package ui`n"
$dk = { param($Rule, $Text, $Line) '{"ruleId":"detekt.complexity.' + $Rule + '","message":{"text":"' + $Text + '"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/ui/a.kt"},"region":{"startLine":' + $Line + '}}}]}' }
$dres = @(
    (& $dk 'LongMethod' 'The function screen2 is too long (56). The maximum length is 51.' 1)
    (& $dk 'LongParameterList' 'The function Badge(score: Int, tags: Map<String, Int>, onClick: (Int, Int) -> Unit, label: String = \"a,b\", modifier: Modifier, large: Boolean) has too many parameters. The current threshold is set to 4.' 10)
    (& $dk 'CyclomaticComplexMethod' 'The function calc appears to be complex based on Cyclomatic Complexity (complexity: 14). Defined complexity threshold for methods is set to ''11''' 20)
    (& $dk 'ComplexCondition' 'This condition is too complex (12). Defined complexity threshold for conditions is set to ''4''' 30)
    (& $dk 'LongParameterList' 'The constructor(a: Int, b: Int, c: Int, d: Int, e: Int) has too many parameters. The current threshold is set to 4.' 40)
    (& $dk 'LongParameterList' 'The function ok(a: Int, b: Int, c: Int, d: Int) has too many parameters. The current threshold is set to 4.' 50)
)
Put $pd 'tools/d.sarif' ('{"version":"2.1.0","runs":[{"results":[' + ($dres -join ',') + ']}]}')
Put $pd '.team-project/guards.json' '{ "quality": { "measure": [ { "tool": "sarif", "command": "Copy-Item -LiteralPath tools/d.sarif -Destination {out}" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pd)
Check 'v3.69.6: SARIF do detekt — método longo, parâmetros contados na assinatura, complexidade com o nome certo; condição complexa e 4 parâmetros fora' $r 0 @('Q6 aviso: .* — 4: ', 'src/ui/a\.kt:1 screen2 \(56 linhas\)', 'src/ui/a\.kt:10 Badge \(6 parâmetros\)', 'src/ui/a\.kt:20 calc \(complexidade 14\)', 'src/ui/a\.kt:40 constructor \(5 parâmetros\)', '^(?![\s\S]*a\.kt:30)', '^(?![\s\S]*a\.kt:50)', '^(?![\s\S]*\b11 \()')

# Os perfis de stack: o bloco de referência é JSON válido e todo tool do measure tem conversor.
$stk = Join-Path (Split-Path $checks -Parent | Split-Path -Parent) 'standards/stacks'
$conv = @(Get-ChildItem -LiteralPath (Join-Path $checks 'quality-formats') -Filter '*.ps1' | ForEach-Object { $_.BaseName })
$prof = @()
foreach ($qf in @(Get-ChildItem -LiteralPath $stk -Recurse -Filter 'quality.md')) {
    $tq = [System.IO.File]::ReadAllText($qf.FullName, $utf8)
    foreach ($blk in [regex]::Matches($tq, '(?ms)^```json\r?\n(.*?)^```')) {
        $body = $blk.Groups[1].Value
        if ($body -notmatch '"measure"') { continue }
        $st = $qf.Directory.Name
        try { $jq = ('{' + $body.Trim().TrimEnd(',') + '}') | ConvertFrom-Json } catch { $prof += "$st=JSON inválido"; continue }
        $bad = @(@($jq.quality.measure) | Where-Object { $conv -notcontains [string]$_.tool } | ForEach-Object { $_.tool })
        $prof += "$st=$(if ($bad.Count) { 'sem conversor: ' + ($bad -join ',') } else { 'ok' })"
    }
}
Check 'v3.69.3: perfis de stack — o bloco measure é JSON válido e cada tool tem conversor' @{ Code = 0; Out = "P=" + (($prof | Sort-Object) -join ' ') } 0 @('angular=ok', 'dotnet=ok', 'go=ok', 'java=ok', 'kotlin-android=ok', 'python=ok', 'react=ok', '^(?![\s\S]*(inválido|sem conversor))')

# v3.69.5: "dir" em cada entrada de quality.measure — a ferramenta roda na subpasta do app; os caminhos relativos da saída
# ganham o prefixo; {files} perde o prefixo; {out} e {dir} vão absolutos; pasta fora do projeto é falha da medida.
$pd5 = Join-Path $tmp 'quality-dir'; New-Project $pd5
Put $pd5 'app/src/vendas/a.ts' "export const a = 1;`n"
Put $pd5 'app/src/estoque/b.ts' "export const b = 1;`n"
Put $pd5 'docs/sdd/03-architecture.md' "# 03`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| vendas | ``app/src/vendas/`` | vende |`n| estoque | ``app/src/estoque/`` | guarda o saldo |`n"
Put $pd5 'app/tools/dc.json' '{"modules":[{"source":"src/vendas/a.ts","dependencies":[{"resolved":"src/estoque/b.ts"}]},{"source":"src/estoque/b.ts","dependencies":[{"resolved":"src/vendas/a.ts"}]}]}'
Put $pd5 'app/tools/jscpd.json' '{"duplicates":[{"lines":40,"tokens":200,"firstFile":{"name":"src/vendas/a.ts","start":1,"end":40},"secondFile":{"name":"./src/estoque/b.ts","start":1,"end":40}}],"statistics":{"total":{"percentage":4}}}'
Put $pd5 '.team-project/guards.json' '{ "quality": { "sourceRoots": ["app/src"], "measure": [ { "tool": "depcruise", "dir": "app", "command": "Copy-Item -LiteralPath tools/dc.json -Destination {out}; \"{files}\" | Set-Content files.txt" }, { "tool": "jscpd", "dir": "app/", "command": "Copy-Item -LiteralPath tools/jscpd.json -Destination {dir}/jscpd-report.json" }, { "tool": "jscpd", "dir": "../fora", "command": "Write-Output x" } ] } }'
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Measure', '-Root', $pd5)
$fl5 = if (Test-Path -LiteralPath (Join-Path $pd5 'app/files.txt')) { ([System.IO.File]::ReadAllText((Join-Path $pd5 'app/files.txt'))).Trim() } else { 'ausente' }
Check 'v3.69.5 dir: a ferramenta roda na subpasta — arestas e clones relativos ganham o prefixo, {files} sem o prefixo, pasta fora do projeto é falha' @{ Code = $r.Code; Out = "$($r.Out)`nFILES=$fl5" } 1 @('Q26 ok: .*arestas por depcruise', 'Q27 aviso: .*ciclo estoque ↔ vendas', 'Q28 aviso: .*app/src/vendas/a\.ts:1-40 ⇄ app/src/estoque/b\.ts:1-40', 'Q8 ok: .*4 % do projeto', "medida falhou: .*dir '\.\./fora' não é uma pasta do projeto", 'FILES=src$')


# v3.69.0: o portão aprovado grava a régua — projeto novo sim; existente sem régua não (ele a grava pelo sprint 0 ou pelo -Init).
$gb69 = Join-Path $tmp 'gate-baseline.ps1'
[System.IO.File]::WriteAllText($gb69, @'
param([string]$Checks, [string]$Root, [string]$N)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1')
"UPD=[$(Update-QmBaselineOnGate $Root $N)] BASE=$(Test-Path -LiteralPath (Join-Path $Root '.team-project/quality/baseline.json'))"
'@, (New-Object System.Text.UTF8Encoding($true)))
$o69 = & powershell -NoProfile -ExecutionPolicy Bypass -File $gb69 -Checks $checks -Root $pc69 -N 1 2>&1 | Out-String
Check 'v3.69.0: portão aprovado, existente sem régua — não grava (o calendário segue em aviso)' @{ Code = $LASTEXITCODE; Out = $o69 } 0 @('UPD=\[\] BASE=False')
Put $pc69 '.team-project/sprints/0/foundation.md' "# Sprint 0`n`n| Campo | Valor |`n|---|---|`n| **Tipo** | novo |`n| **Estado** | concluído |`n"
$o69 = & powershell -NoProfile -ExecutionPolicy Bypass -File $gb69 -Checks $checks -Root $pc69 -N 1 2>&1 | Out-String
Check 'v3.69.0: portão aprovado, projeto novo — a medida do portão vira a régua' @{ Code = $LASTEXITCODE; Out = $o69 } 0 @('UPD=\[régua atualizada pelo portão do sprint 1\] BASE=True')
$o69 = & powershell -NoProfile -ExecutionPolicy Bypass -File $gb69 -Checks $checks -Root $pc69 -N 1 2>&1 | Out-String
Check 'v3.69.0: o mesmo portão de novo não regrava a régua (uma vez por medida)' @{ Code = $LASTEXITCODE; Out = $o69 } 0 @('UPD=\[\] BASE=True')

# v3.69.1 (régua de qualidade nas fases, plano v3.69 §5.2–§5.5): as medidas no recorte da ficha, a regra 38 e a §2a no plano
# (responsabilidade, inventário, pasta do módulo), as regras 8 e 10, a medida da Task no verify full e o R7-qualidade no close.
$pq691 = Join-Path $tmp 'quality-phases'; New-Project $pq691
$sb691 = Join-Path $pq691 '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb691 '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-12-07 |'
Put $pq691 '.team-project/guards.json' '{}'
$big691 = (((1..306 | ForEach-Object { "export const v$_ = $_;" }) -join "`n") + "`n")
Put $pq691 'src/vendas/a.ts' $big691
Put $pq691 'src/estoque/pedido.formatter.ts' "export class PedidoFormatter {}`n"
$sdd691 = "# 03`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| vendas | ``src/vendas/`` | vende |`n| estoque | ``src/estoque/`` | guarda o saldo |`n"
Put $pq691 'docs/sdd/03-architecture.md' $sdd691
$fd691 = Join-Path $tmp 'quality-phases-helper.ps1'
[System.IO.File]::WriteAllText($fd691, @'
param([string]$Checks, [string]$Root, [string]$Mode)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1'); . (Join-Path $Checks 'quality-phases.ps1')
if ($Mode -eq 'ficha') { Get-QmFichaDigest $Root ([pscustomobject]@{ Read = @('src/vendas/a.ts', 'src/estoque/pedido.formatter.ts', 'docs/sdd/03-architecture.md') }) }
if ($Mode -eq 'improve') { "IMP=[$((Update-QmBaselineImproved $Root @('src/vendas/a.ts') 'teste') -join '; ')] LOC=$((Read-QmBaseline $Root).files.'src/vendas/a.ts'.loc)" }
'@, (New-Object System.Text.UTF8Encoding($true)))
$o691 = & powershell -NoProfile -ExecutionPolicy Bypass -File $fd691 -Checks $checks -Root $pq691 -Mode ficha 2>&1 | Out-String
Check 'v3.69.1: recorte da ficha — linhas × limite do arquivo de produção, o módulo, as saídas da regra 38 e a pasta de cada módulo' @{ Code = $LASTEXITCODE; Out = $o691 } 0 @('## Medidas — régua de qualidade', '`src/vendas/a\.ts` \| \*\*306 × 300 — acima\*\* \| — \| vendas \|', '`src/estoque/pedido\.formatter\.ts` \| 1 × 300 \| — \| estoque \|', 'split-by: `<arquivo>` — T-<nnn>', 'vendas → `src/vendas/`', '^(?![\s\S]*03-architecture\.md` \|)')
$pl691 = '.team-project/sprints/1/plan/T-041-export.md'
$stepOk691 = "### Passo 1 — dividir`n- **Arquivo:** ``src/vendas/a.ts`` · **Anel:** aplicação · **Ação:** ALTERAR`n- **Standard aplicável:** ``standards/implementation-principles.md`` §4.4 — limite de linhas`n"
$stepBad691 = "### Passo 1 — dividir`n- **Arquivo:** ``src/vendas/a.ts```n- **Ação:** ALTERAR`n"
$plan691 = { param([string]$S2a, [string]$Steps, [string]$Extra = '')
    "# Plano`n**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/vendas/a.ts```n$Extra``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n`n## 2a. Reuse and patterns`n$S2a`n`n## 3. Ambiente`n`n| Pré-requisito | Comando de medição | Saída real |`n|---|---|---|`n| Node 20 | node --version | v20.11.0 |`n`n## 4. Passos`n`n$Steps`n## 6. Testes`nsem prova: refatoração coberta pela suíte`n`n## 7. Comandos`n### Comandos da Task`n- nenhum além da lista base`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n" }
Put $pq691 $pl691 (& $plan691 '- new: `src/vendas/frete.ts` — nada existente calcula o frete por região' $stepBad691 "``src/vendas/frete.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38: arquivo acima do limite sem saída, new: sem responsabilidade e passo sem anel nem standard reprovam' $r 1 @('\| régua \| falhou.*src/vendas/a\.ts tem 306 linhas \(limite 300\): o plano não diz o que fazer', '\| responsabilidade \| falhou.*new: `src/vendas/frete\.ts`. sem .· responsabilidade:', '\| passos \| falhou.*Passo 1 sem \*\*Anel:\*\*.*Passo 1 sem \*\*Standard aplicável:\*\*')
Put $pq691 $pl691 (& $plan691 "- split: ``src/vendas/a.ts`` → ``src/vendas/a-calculo.ts`` — o cálculo sai`n- new: ``src/vendas/frete.ts`` — nada existente calcula o frete por região · responsabilidade: calcular o frete por região" $stepOk691 "``src/vendas/frete.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38: split: com o arquivo novo fora de Arquivos tocados reprova' $r 1 @('\| régua \| falhou.*.split:. cita src/vendas/a-calculo\.ts fora de \*\*Arquivos tocados:\*\*', '\| responsabilidade \| ok', '\| passos \| ok')
Put $pq691 $pl691 (& $plan691 "- split: ``src/vendas/a.ts`` → ``src/vendas/a-calculo.ts`` — o cálculo sai`n- new: ``src/vendas/frete.ts`` — nada existente calcula o frete por região · responsabilidade: calcular o frete por região" $stepOk691 "``src/vendas/a-calculo.ts```n``src/vendas/frete.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38: divisão nesta Task, responsabilidade e passos com anel e standard — o plano passa' $r 0 @('\| régua \| ok.*src/vendas/a\.ts dividido nesta Task \(src/vendas/a-calculo\.ts\)', '\| responsabilidade \| ok.*1 new: com responsabilidade', '\| passos \| ok.*1 passo')
Put $pq691 $pl691 (& $plan691 "- debt: ``src/vendas/a.ts`` — DT-007`n- new: ``src/outro/pedido-formatador.ts`` — nada formata o pedido para impressão · responsabilidade: formatar o pedido para impressão" $stepOk691 "``src/outro/pedido-formatador.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38 e inventário: DT que não cobre o arquivo, new: fora da pasta do módulo e nome parecido com peça existente reprovam' $r 1 @('\| régua \| falhou.*cita DT-007, que não cobre o arquivo.*new: src/outro/pedido-formatador\.ts fora da pasta de todo módulo', '\| responsabilidade \| falhou.*nome parecido com .*PedidoFormatter \(src/estoque/pedido\.formatter\.ts\)')
Put $pq691 '.team-project/product-owner/product-backlog.md' "# Product Backlog`n`n## Débito técnico`n`n| ID | Regra | Arquivo ou módulo | Medida × limite |`n|---|---|---|---|`n| DT-007 | Q25 | ``src/vendas/a.ts`` | 306 × 300 |`n"
Put $pq691 $pl691 (& $plan691 "- debt: ``src/vendas/a.ts`` — DT-007`n- new: ``src/estoque/pedido-formatador.ts`` — o PedidoFormatter formata para a tela, não para impressão · responsabilidade: formatar o pedido para impressão" $stepOk691 "``src/estoque/pedido-formatador.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38 e inventário: DT do Product Backlog cobre; a linha cita a peça parecida e diz por que não serve — passa' $r 0 @('\| régua \| ok.*coberto pelo DT-007', '\| responsabilidade \| ok')
Put $pq691 $pl691 (& $plan691 '- split-by: `src/vendas/a.ts` — T-099' $stepOk691)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1 regra 38: split-by com Task que não está em Depende de reprova' $r 1 @('\| régua \| falhou.*cita T-099, que não está em \*\*Depende de:\*\* da T-041')
Edit-File $sb691 '| **Aprovado em** | 2026-12-07 |' '| **Aprovado em** | 2026-09-01 |'
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.69.1: sprint com o ③ aprovado antes da v3.69.1 — as regras novas ficam n-a' $r 0 @('\| régua \| n-a.*antes da v3\.69\.1', '\| passos \| n-a')
Put $pq691 '.team-project/quality/baseline.json' '{"schema":1,"at":"2026-12-01 10:00:00","sprint":"1","enforceFrom":0,"files":{"src/vendas/a.ts":{"loc":320}},"modules":{},"project":{},"exceptions":[]}'
$o691 = & powershell -NoProfile -ExecutionPolicy Bypass -File $fd691 -Checks $checks -Root $pq691 -Mode improve 2>&1 | Out-String
Check 'v3.69.1: o arquivo que ficou melhor que a régua grava o número novo (fechamento do fix)' @{ Code = $LASTEXITCODE; Out = $o691 } 0 @('IMP=\[src/vendas/a\.ts: 320 → 306 linhas\] LOC=306')

# v3.74.0 (R2 e R3; garden S9 T-124 e T-141): a folga na ficha, a regra 38c (arquivo perto do limite traz a previsão e a
# saída que o dev executa se passar) e a 38a também no plano leve.
Edit-File $sb691 '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-12-07 |'
Put $pq691 'src/vendas/b.ts' (((1..250 | ForEach-Object { "export const w$_ = $_;" }) -join "`n") + "`n")
$fdR3 = Join-Path $tmp 'v3740-ficha.ps1'
[System.IO.File]::WriteAllText($fdR3, @'
param([string]$Checks, [string]$Root)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1'); . (Join-Path $Checks 'quality-phases.ps1')
Get-QmFichaDigest $Root ([pscustomobject]@{ Read = @('src/vendas/b.ts', 'src/estoque/pedido.formatter.ts') })
'@, (New-Object System.Text.UTF8Encoding($true)))
$oR3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $fdR3 -Checks $checks -Root $pq691 2>&1 | Out-String
Check 'v3.74.0 R3: a ficha traz a folga, marca perto o arquivo com 250 de 300 linhas (80 %) e pede a linha headroom' @{ Code = 0; Out = $oR3 } 0 @('\| Débito \| Folga \|', '`src/vendas/b\.ts` \| 250 × 300 \|[^\r\n]*\| 50 — \*\*perto\*\* \|', '`src/estoque/pedido\.formatter\.ts` \| 1 × 300 \|[^\r\n]*\| 299 \|', 'Perto do limite \(≥ 80 % de 300 linhas\): `src/vendas/b\.ts`', '- headroom: `<arquivo>` — \+<n> previstas; se passar:')
$s2aR3 = "- none: a Task só muda código que já existe`n- debt: ``src/vendas/a.ts`` — DT-007"
Put $pq691 $pl691 (& $plan691 $s2aR3 $stepOk691 "``src/vendas/b.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: o plano toca o arquivo perto do limite sem a linha headroom — reprova' $r 1 @('\| régua \| falhou.*src/vendas/b\.ts tem 250 linhas \(limite 300, folga 50, perto a partir de 80 %\): o plano não diz quanto ele cresce.*regra 38c')
Put $pq691 $pl691 (& $plan691 ($s2aR3 + "`n- headroom: ``src/vendas/b.ts`` — +40 previstas; se passar: split: → ``src/vendas/b-calculo.ts``") $stepOk691 "``src/vendas/b.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: a saída split: com o arquivo novo fora de Arquivos tocados — reprova' $r 1 @('\| régua \| falhou.*se passar: split:. cita src/vendas/b-calculo\.ts fora de \*\*Arquivos tocados:\*\*')
Put $pq691 $pl691 (& $plan691 ($s2aR3 + "`n- headroom: ``src/vendas/b.ts`` — +40 previstas; se passar: split: → ``src/vendas/b-calculo.ts``") $stepOk691 "``src/vendas/b.ts```n``src/vendas/b-calculo.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: previsão e saída split: dentro de Arquivos tocados — passa' $r 0 @('\| régua \| ok.*1 perto.*src/vendas/b\.ts \+40 previstas, se passar divide em src/vendas/b-calculo\.ts')
Put $pq691 $pl691 (& $plan691 ($s2aR3 + "`n- headroom: ``src/vendas/b.ts`` — +40 previstas") $stepOk691 "``src/vendas/b.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: previsão de +40 sem se passar: — reprova' $r 1 @('\| régua \| falhou.*.headroom:. sem .se passar:.')
Put $pq691 $pl691 (& $plan691 ($s2aR3 + "`n- headroom: ``src/vendas/b.ts`` — +40 previstas; se passar: debt: DT-031") $stepOk691 "``src/vendas/b.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: se passar: debt: DT-031 — passa' $r 0 @('\| régua \| ok.*src/vendas/b\.ts \+40 previstas, se passar DT-031')
Put $pq691 '.team-project/guards.json' '{ "quality": { "headroomPct": 0 } }'
Put $pq691 $pl691 (& $plan691 $s2aR3 $stepOk691 "``src/vendas/b.ts```n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 regra 38c: quality.headroomPct 0 desliga a folga — o plano sem headroom passa' $r 0 @('\| régua \| ok.*0 perto')
Put $pq691 '.team-project/guards.json' '{}'
$plLR2 = { param([string]$Extra) "# Plano`n**Trilha:** leve`n**Cenários:** nenhum — interno`n**Risco:** infraestrutura`n`n**Arquivos tocados:** ``src/vendas/a.ts```n``tests/a.spec.ts```n`n**Arquivos protegidos:** nenhum`n$Extra`n## 6. Testes`nsem prova: refatoração coberta pela suíte`n`n## 9. Onde parar`n- **Pré-requisito ausente** — 🔺 GAP`n" }
Put $pq691 $pl691 (& $plLR2 '')
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 R2: plano leve tocando arquivo acima do limite sem saída — a régua reprova também na trilha leve' @{ Code = 0; Out = $r.Out } 0 @('\| régua \| falhou.*src/vendas/a\.ts tem 306 linhas \(limite 300.*o plano não diz o que fazer.*trilha leve', '\| responsabilidade \| n-a \| trilha leve', '\| passos \| n-a \| trilha leve')
Put $pq691 $pl691 (& $plLR2 "`n- debt: ``src/vendas/a.ts`` — DT-007`n")
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.74.0 R2: plano leve com debt: DT-007 em qualquer parte do plano — a régua passa' @{ Code = 0; Out = $r.Out } 0 @('\| régua \| ok.*coberto pelo DT-007.*trilha leve')
Remove-Item -LiteralPath (Join-Path $pq691 'src/vendas/b.ts') -Force
Edit-File $sb691 '| **Aprovado em** | 2026-12-07 |' '| **Aprovado em** | 2026-09-01 |'

# v3.72.0 regra 39: o passo de Anel borda pede o bloco Contrato HTTP com as API-<n> de standards/implementation-api-design.md.
Remove-Item -LiteralPath (Join-Path $pq691 '.team-project/quality/baseline.json') -Force -ErrorAction SilentlyContinue
Edit-File $sb691 '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-12-12 |'
$s2a72 = "- debt: ``src/vendas/a.ts`` — DT-007`n- none: a Task só muda a rota existente"
$stepB72 = "### Passo 1 — rota`n- **Arquivo:** ``src/vendas/a.ts`` · **Anel:** borda · **Ação:** ALTERAR`n- **Standard aplicável:** ``standards/implementation-api-design.md`` API-6 — erro em Problem Details`n"
$c72 = { param([string]$Body) "## 5. Registros de infraestrutura`n$Body`n`n" }
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 '- **Configuração:** nenhuma') + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: passo na borda sem o bloco Contrato HTTP reprova' $r 1 @('\| http \| falhou.*Passo 1 com \*\*Anel:\*\* borda e o plano sem o bloco \*\*Contrato HTTP\*\*.*regra 39')
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 "- **Contrato HTTP** *(regra 39)*:`n  | Rota | Verbo | Sucesso | Erros (API-6) | Cache · idempotência | Regras |`n  |---|---|---|---|---|---|`n  | ``/v1/pedidos/{id}`` | GET | 200 | 404 | ``no-store`` · — | API-1, API-5, API-9 |") + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: bloco Contrato HTTP com API-<n> do standard — passa' $r 0 @('\| http \| ok.*Contrato HTTP com \d+ regra\(s\) API-<n> citada\(s\); 1 passo\(s\) na borda')
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 "- **Contrato HTTP** *(regra 39)*:`n  | ``/v1/pedidos/{id}`` | GET | 200 | 404 | — | API-99 |") + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: API-<n> que o standard não tem reprova' $r 1 @('\| http \| falhou.*API-99 não existe em standards/implementation-api-design\.md \(API-1 a API-12\)')
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 "- **Contrato HTTP:** n/a — a borda desta Task é a tela de pedidos, sem rota HTTP") + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: borda que não é HTTP com n/a e motivo — passa' $r 0 @('\| http \| ok.*n/a: n/a — a borda desta Task é a tela')
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 "- **Contrato HTTP:** n/a") + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: n/a sem motivo reprova' $r 1 @('\| http \| falhou.*n/a sem o motivo')
Put $pq691 $pl691 (& $plan691 $s2a72 $stepOk691)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: sem passo na borda, n-a' $r 0 @('\| http \| n-a.*nenhum passo com \*\*Anel:\*\* borda')
Edit-File $sb691 '| **Aprovado em** | 2026-12-12 |' '| **Aprovado em** | 2026-12-10 |'
Put $pq691 $pl691 ((& $plan691 $s2a72 $stepB72) -replace '## 6\. Testes', ((& $c72 '- **Configuração:** nenhuma') + '## 6. Testes'))
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl691, '-Root', $pq691)
Check 'v3.72.0 regra 39: sprint com o ③ aprovado antes da v3.72.0 — n-a' $r 0 @('\| http \| n-a.*antes da v3\.72\.0')
Edit-File $sb691 '| **Aprovado em** | 2026-12-10 |' '| **Aprovado em** | 2026-09-01 |'

# v3.69.1: a medida da Task no verify full (só com produção na lista do plano) e o R7-qualidade no close.
$pv691 = Join-Path $tmp 'quality-task'; New-Project $pv691
Edit-File (Join-Path $pv691 '.team-project/sprints/1/sprint-backlog.md') '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-12-07 |'
$ErrorActionPreference = 'Continue'
& git -C $pv691 init -q 2>$null; Put $pv691 'src/vendas/a.ts' $big691; Put $pv691 'docs/sdd/03-architecture.md' $sdd691; Put $pv691 '.gitignore' ".team-project/`n"
& git -C $pv691 add -A 2>$null; & git -C $pv691 -c user.email=t@t -c user.name=t commit -qm 'T-041: exportação' 2>$null   # v3.73.0: a régua mede as linhas da Task (git blame)
$ErrorActionPreference = 'Stop'
Put $pv691 '.team-project/guards.json' '{ "verify": { "build": "Write-Output \"Build succeeded. 0 Warning(s)\"", "suite": "Write-Output \"Tests: 12 passed\"" } }'
Put $pv691 '.team-project/sprints/0/foundation.md' "# Sprint 0`n`n| Campo | Valor |`n|---|---|`n| **Tipo** | novo |`n| **Estado** | concluído |`n"
$plv691 = Join-Path $pv691 '.team-project/sprints/1/plan/T-041-export.md'
Put $pv691 '.team-project/sprints/1/plan/T-041-export.md' ([System.IO.File]::ReadAllText($plv691, $utf8) + "`n**Arquivos tocados:** ``src/vendas/a.ts```n``tests/a.spec.ts```n")
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
Check 'v3.69.1: verify full verde mede a Task — arquivo acima do limite no projeto novo é violação (o exit do verify não muda)' $r 0 @('tudo exit 0', 'qualidade \(1 de 1 arquivo\(s\) de produção do plano com linha da Task \(git blame\), régua: reprova\): 1 violação', 'Q25: .*src/vendas/a\.ts \(306 linhas\)', 'sem medida: .*Q6')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.69.1: R7-qualidade — a violação no diff não deixa a Task fechar' $r 1 @('\| R7-qualidade \| falhou.*violação da régua no diff \(reprova\): Q25', 'Não fecha:.*R7-qualidade')
$r = Invoke-Check 'quality.ps1' @('-Baseline', '-Init', '-EnforceFrom', '0', '-Root', $pv691)
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
Check 'v3.69.1: régua nova, mesma árvore — a medida não é reaproveitada; o arquivo na régua sem crescer passa' $r 0 @('nenhuma violação no diff', '^(?![\s\S]*reaproveitada \(mesma árvore)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.69.1: R7-qualidade ok com a medida da árvore do verify full' $r 0 @('\| R7-qualidade \| ok.*1 arquivo\(s\) de produção, nenhuma violação')
Put $pv691 'src/vendas/a.ts' ($big691 + "export const z1 = 1;`nexport const z2 = 2;`n")
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.69.1: R7-qualidade — o arquivo acima do limite que cresceu (régua) não fecha' $r 1 @('\| R7-qualidade \| falhou.*Q29: .*src/vendas/a\.ts: 306 → 308 linhas')
# v3.77.2 (garden S9, T-178): a exceção gravada pelo -Debt depois da medida muda a régua sem mudar o "at" — o close manda
# medir de novo (não "corrija o código") e o verify full da mesma árvore não reaproveita a medida reprovada.
$r = Invoke-Check 'quality.ps1' @('-Debt', 'DT-001', '-Rule', 'Q25', '-Path', 'src/vendas/a.ts', '-Value', '308', '-Root', $pv691)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.77.2: R7-qualidade — a régua mudou depois da medida: rode o verify full de novo, não corrija o código' $r 1 @('\| R7-qualidade \| falhou.*a régua mudou desde a medida de .*rode verify\.ps1 -Mode full de novo', '^(?![\s\S]*violação da régua no diff)')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
Check 'v3.77.2: exceção do -Debt depois da medida, mesma árvore — a medida não é reaproveitada e passa pela exceção' $r 0 @('qualidade: a régua mudou desde a medida de .* medida de novo', 'nenhuma violação no diff', '^(?![\s\S]*reaproveitada \(mesma árvore)')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
Check 'v3.77.2: mesma árvore e mesma régua — a medida é reaproveitada' $r 0 @('qualidade: medida de .* reaproveitada \(mesma árvore, mesma régua\)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.77.2: R7-qualidade ok com a medida pela régua de hoje' $r 0 @('\| R7-qualidade \| ok')
Put $pv691 '.team-project/sprints/1/plan/T-041-export.md' ([System.IO.File]::ReadAllText($plv691, $utf8).Replace('**Arquivos tocados:** `src/vendas/a.ts`', '**Arquivos tocados:**'))
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pv691)
Check 'v3.69.1: Task só de teste — a medida da Task fica n-a (decisão 4)' $r 0 @('qualidade: n-a — a Task não muda código de produção')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $pv691)
Check 'v3.69.1: R7-qualidade n-a na Task só de teste' $r 0 @('\| R7-qualidade \| n-a.*não muda código de produção')

# Capacidade (kanban.ps1 -Capacity e o R4 do close).
$sbv = Join-Path $p '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbv '| **Aprovado por** | Stakeholder |' "| **Aprovado por** | Stakeholder |`n| **Capacidade** | 1,5 · média entregue nos 3 sprints anteriores: 1,5 |`n| **Somatório planejado** | 1 — dentro da capacidade |"
$r = Invoke-Check 'kanban.ps1' @('-Capacity', '-Add', '0.5', '-Root', $p)
Check 'v3.57.3 item 4: kanban -Capacity -Add traz a conta (capacidade, planejado, quadro, com a entrada) e diz ACIMA' $r 0 @('capacidade 1,5 d · planejado na Planning 1 d · no quadro 2 d \(\+33 %\) · com a entrada \(\+0,5 d\): 2,5 d \(\+67 %\) — ACIMA da capacidade')
Edit-File $sbv '| **Capacidade** | 1,5 ·' '| **Capacidade** | 5 ·'
$r = Invoke-Check 'kanban.ps1' @('-Capacity', '-Add', '1', '-Root', $p)
Check 'v3.57.3 item 4: dentro da capacidade, "cabe"' $r 0 @('capacidade 5 d .*com a entrada \(\+1 d\): 3 d \(-40 %\) — cabe na capacidade')
Edit-File $sbv '| **Capacidade** | 5 ·' '| **Capacidade** | 1,5 ·'
[System.IO.File]::WriteAllText($sbv, [regex]::Replace([System.IO.File]::ReadAllText($sbv, $utf8), '(\| O que saiu para caber \| Data \|\r?\n\|---\|---\|---\|---\|---\|)', "`$1`n| T-041 | H-014 | GAP que bloqueia a H-014 | T-099 | 2026-09-02 |"), $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p)
Check 'v3.57.3 item 4: R4 com entrada fora da Planning traz a conta quando o quadro passa da capacidade (informa, não reprova)' @{ Code = 0; Out = $r.Out } 0 @('\| R4 \| ok \| .*entrada fora da Planning declarada; o quadro passa da capacidade: capacidade 1,5 d .*no quadro 2 d \(\+33 %\)')

# v3.59.1 (sprint 6 do garden: suíte de 10–25 min, 35 rodadas em 13 Tasks) — full: comando curto que falha poupa a suíte;
# full de novo na mesma árvore roda só o que não saiu verde (mesmo comando); -Fresh roda tudo.
$pf = Join-Path $tmp 'v3591-full'; New-Project $pf
$ErrorActionPreference = 'Continue'
& git -C $pf init -q 2>$null; Put $pf '.gitignore' ".team-project/`n"; Put $pf 'README.md' "x`n"
& git -C $pf add -A 2>$null; & git -C $pf -c user.email=t@t -c user.name=t commit -qm init 2>$null
$ErrorActionPreference = 'Stop'
$ran = (Join-Path $pf '.team-project/ran.txt') -replace '\\', '/'
$mk = { param([string]$lint) '{ "verify": { "build": "Add-Content -LiteralPath ''' + $ran + ''' build; Write-Output ok", "lint": "' + $lint + '", "suite": "Add-Content -LiteralPath ''' + $ran + ''' suite; Write-Output \"Tests: 3 passed\"", "coverage": "Add-Content -LiteralPath ''' + $ran + ''' coverage; Write-Output \"All files | 90 %\"" } }' }
Put $pf '.team-project/guards.json' (& $mk ('Add-Content -LiteralPath ''' + $ran + ''' lint; Write-Output erro; exit 1'))
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pf)
$log = (Get-Content -LiteralPath $ran -Encoding UTF8) -join ','
Check 'v3.59.1 item 3: lint reprovado → suíte e cobertura não rodam (o full já está vermelho)' @{ Code = $r.Code; Out = "$($r.Out) ran=$log" } 1 @('lint: exit 1', 'não rodou: suite, coverage — lint falhou antes', 'ran=build,lint$')
Put $pf '.team-project/guards.json' (& $mk ('Add-Content -LiteralPath ''' + $ran + ''' lint2; Write-Output ok'))
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pf)
$log = (Get-Content -LiteralPath $ran -Encoding UTF8) -join ','
Check 'v3.59.1 item 3: mesma árvore, lint corrigido → build reaproveitado (mesmo comando), lint, suíte e cobertura rodam' @{ Code = $r.Code; Out = "$($r.Out) ran=$log" } 0 @('tudo exit 0', 'build: exit 0 .*reaproveitado da rodada de', 'mesma árvore do full de .*: build reaproveitado', 'ran=build,lint,lint2,suite,coverage$')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pf)
$log = (Get-Content -LiteralPath $ran -Encoding UTF8) -join ','
Check 'v3.59.1 item 3: full de novo na mesma árvore, tudo verde → nada roda de novo' @{ Code = $r.Code; Out = "$($r.Out) ran=$log" } 0 @('tudo exit 0', 'build, lint, suite, coverage reaproveitado', 'ran=build,lint,lint2,suite,coverage$')
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'check', '-Root', $pf)
Check 'v3.59.1 item 3: o check aceita o full reaproveitado' $r 0 @()
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Fresh', '-Root', $pf)
$log = (Get-Content -LiteralPath $ran -Encoding UTF8) -join ','
Check 'v3.59.1 item 3: -Fresh roda tudo' @{ Code = $r.Code; Out = "$($r.Out) ran=$log" } 0 @('tudo exit 0', 'ran=build,lint,lint2,suite,coverage,build,lint2,suite,coverage$', '^(?![\s\S]*reaproveitado)')
Put $pf 'src/novo.ts' "x`n"
$r = Invoke-Check 'verify.ps1' @('-Task', 'T-041', '-Mode', 'full', '-Root', $pf)
Check 'v3.59.1 item 3: árvore mudou → roda tudo, sem reaproveitar' $r 0 @('tudo exit 0', '^(?![\s\S]*reaproveitado)')

# v3.59.2 (R12; garden: consolidação do sprint 5 "feita" sem commit e pedidos ao PO nunca aplicados) — o next confere no git
# os documentos do Arquiteto, dispara os donos dos pedidos uma vez cada, faz o commit próprio e leva o que faltou à Review.
$pd = Join-Path $tmp 'v3592-docs'; New-Project $pd
$ErrorActionPreference = 'Continue'
& git -C $pd init -q 2>$null; Put $pd '.gitignore' ".team-project/`n"; Put $pd 'docs/sdd/api.md' "# API`n"; Put $pd 'docs/sdd/requirements.md' "# Req`n"; Put $pd 'docs/sdd/status.md' "# Status`n"
& git -C $pd add -A 2>$null; & git -C $pd -c user.email=t@t -c user.name=t commit -qm init 2>$null
& git -C $pd config user.email t@t 2>$null; & git -C $pd config user.name t 2>$null
$ErrorActionPreference = 'Stop'
$sbd = Join-Path $pd '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbd "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"; Edit-File $sbd "| $($e.todo) T-041a |" "| $($e.ok) T-041a |"
Put $pd '.team-project/quality/1/S1/result.json' '{"tree":null}'
Put $pd '.team-project/sprints/1/validation.md' "# Validação`n`n**Veredito:** $($e.ok) aprovado — 2026-09-05`n"
(Get-Item -LiteralPath (Join-Path $pd '.team-project/quality/1/S1/result.json')).LastWriteTime = (Get-Date).AddHours(-1)
# O sprint "começa" daqui a 1 h: o commit init fica antes dele, então só conta a alteração pendente no disco.
$rld = Join-Path $pd '.team-project/sprints/1/run-log.md'
Put $pd '.team-project/sprints/1/run-log.md' ("# Run-log`n`n| Data | Item | O quê | Por quê | Ref |`n|---|---|---|---|---|`n| " + (Get-Date).AddHours(1).ToString('yyyy-MM-dd HH:mm') + " | T-041 | início | — | — |`n")
$cd = Join-Path $pd '.team-project/sprints/1/docs-consolidation.md'
Put $pd '.team-project/sprints/1/docs-consolidation.md' "**Estado:** feita`n`n# Sprint 1`n`n- api.md atualizado`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
Check 'v3.59.2: consolidação "feita" fora do modelo → Arquiteto reescreve no modelo (uma vez)' $r 0 @('PRÓXIMA AÇÃO: consolidação fora do modelo', 'team:architect', 'roles/architect/templates/docs-consolidation\.md')
Put $pd '.team-project/sprints/1/docs-consolidation.md' ("**Estado:** feita`n`n# Sprint 1`n`n## Aplicado pelo Arquiteto`n`n| Documento | O que mudou | Task |`n|---|---|---|`n| ``docs/sdd/api.md`` §2 | linha nova | T-041 |`n`n## Pedidos aos donos`n`n| Documento | O que mudar | Origem | Dono |`n|---|---|---|---|`n| ``docs/sdd/requirements.md`` RF-1 (:3) | vários canteiros | T-041 | PO |`n| ``docs/sdd/status.md`` | retrato | — | SM |`n| ``.team-project/README.md`` | §7 | — | SM |`n`n## Sem mudança`n`n| Task | Motivo |`n|---|---|`n| T-041a | só teste |`n")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
Check 'v3.59.2: documento do Arquiteto sem mudança no disco nem commit no sprint → Arquiteto de novo (aplicar ou mover para Sem mudança)' $r 0 @('consolidação declarada sem mudança no disco — docs/sdd/api\.md', 'team:architect', "Sem mudança' com o motivo")
Put $pd 'docs/sdd/api.md' "# API`n`nlinha nova`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
Check 'v3.59.2: com o documento do Arquiteto alterado, os pedidos vão ao PO (só os documentos dele; .team-project fora)' $r 0 @('pedidos da consolidação ao dono PO — docs/sdd/requirements\.md', 'team:product-owner', '^(?![\s\S]*\.team-project/README)')
Put $pd 'docs/sdd/requirements.md' "# Req`n`nRF-1 vários canteiros`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
Check 'v3.59.2: depois do PO, o SM com o documento dele' $r 0 @('pedidos da consolidação ao dono SM — docs/sdd/status\.md', 'team:scrum-master')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
$ErrorActionPreference = 'Continue'; $glog = (& git -C $pd log -1 --format='%s|%h' 2>$null); $gfiles = (& git -C $pd show --name-only --format= HEAD 2>$null) -join ','; $ErrorActionPreference = 'Stop'
Check 'v3.59.2: SM não aplicou → commit próprio só com os documentos que mudaram, pendência no formulário da Review e no run-log' @{ Code = $r.Code; Out = "$($r.Out)`nLOG=$glog`nFILES=$gfiles`nRL=" + [System.IO.File]::ReadAllText($rld, $utf8) } 0 @('commit da consolidação: [0-9a-f]{7,} \(2 documento\(s\): docs/sdd/api\.md, docs/sdd/requirements\.md\)', 'LOG=docs\(sdd\): consolidação dos documentos vivos do sprint 1\|', 'FILES=docs/sdd/api\.md,docs/sdd/requirements\.md\r?\n', 'PRÓXIMA AÇÃO: fim da fila', 'documentos vivos com pendência \(R12\).*pedido ao SM não aplicado: docs/sdd/status\.md', 'RL=[\s\S]*\| S1 \| commit da consolidação[\s\S]*\| S1 \| documentos vivos: pendência que vai à Review')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pd)
$rlTxt = [System.IO.File]::ReadAllText($rld, $utf8)
Check 'v3.59.2: next de novo — sem commit nem linha de run-log repetidos' @{ Code = $r.Code; Out = "$($r.Out)`nN=" + ([regex]::Matches($rlTxt, '\| S1 \| commit da consolidação')).Count + '/' + ([regex]::Matches($rlTxt, 'pendência que vai à Review')).Count } 0 @('PRÓXIMA AÇÃO: fim da fila', '^(?![\s\S]*commit da consolidação:)', '^(?![\s\S]*declarado pelo Arquiteto)', 'pedido ao SM não aplicado', 'N=1/1')

# ---------- v3.67.0 — a Task do SDD (Trilha sdd): pré-condição, fora da fila do dev, executada pela consolidação, ----------
# fechada depois do commit e revertida quando a Review rejeita a História; e a regra 37 do plan.ps1 (estrutural sem ②).
$pz = Join-Path $tmp 'v3670-sdd'; New-Project $pz
$ErrorActionPreference = 'Continue'
& git -C $pz init -q 2>$null; Put $pz '.gitignore' ".team-project/`n"; Put $pz 'docs/sdd/api.md' "# API`n"; Put $pz 'docs/sdd/requirements.md' "# Req`n"
& git -C $pz add -A 2>$null; & git -C $pz -c user.email=t@t -c user.name=t commit -qm init 2>$null
& git -C $pz config user.email t@t 2>$null; & git -C $pz config user.name t 2>$null
$ErrorActionPreference = 'Stop'
$zHead = [System.IO.File]::ReadAllText((Join-Path $pz '.team-project/sprints/1/sprint-backlog.md'), $utf8) -replace '(?s)## História H-014.*$', ''
$zRows = "| $($e.ok) T-041 | Endpoint de exportação | 1 | plena | dev | — | [``plan/T-041-export.md``](plan/T-041-export.md) | [``evidence/T-041.md``](evidence/T-041.md) | SC-014 (novo) | teste de integração |`n| $($e.ok) T-041a | Variante | 1 | plena | dev | T-041 | [``plan/T-041a-x.md``](plan/) | [``evidence/T-041a.md``](evidence/) | nenhum aplicável — refatoração interna | teste |`n"
$zSdd = "| $($e.todo) T-042 | SDD da H-014: 01 RF-044 | 0,25 | sdd | PO + Arquiteto | T-041, T-041a | — | [docs-consolidation.md](docs-consolidation.md) | nenhum aplicável — documentação | linhas da T-042 aplicadas |`n"
$zBoard = { param($withSdd) $zHead + "## História H-014 — Exportar o resultado da análise (alta)`n`n| ID | Task | Est. | Trilha | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|---|`n" + $zRows + $(if ($withSdd) { $zSdd } else { '' }) + "`n" }
Put $pz '.team-project/sprints/1/sprint-backlog.md' (& $zBoard $false)
Put $pz '.team-project/product-owner/stories/H-014-exportar.md' "## H-014 — Exportar`n`n**Estado:** detalhada`n`n**Origem:** A-001 (análise do ``/po analyze``)`n"
Put $pz '.team-project/product-owner/analysis/A-001-exportar.md' "# A-001 — exportar`n`n### 5. Decisão`n**Aprovado** — x`n`n**O que muda no SDD:** 01 RF-044 (exportar em PDF)`n"
Put $pz '.team-project/quality/1/S1/result.json' '{"tree":null}'
Put $pz '.team-project/sprints/1/validation.md' "# Validação`n`n**Veredito:** $($e.ok) aprovado — 2026-09-05`n"
(Get-Item -LiteralPath (Join-Path $pz '.team-project/quality/1/S1/result.json')).LastWriteTime = (Get-Date).AddHours(-1)
Put $pz '.team-project/sprints/1/run-log.md' ("# Run-log`n`n| Data | Item | O quê | Por quê | Ref |`n|---|---|---|---|---|`n| " + (Get-Date).AddHours(1).ToString('yyyy-MM-dd HH:mm') + " | T-041 | início | — | — |`n")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pz)
Check 'v3.67.0: História de evolução (Origem A-001, a análise muda o SDD) sem Task do SDD → o run para e o SM grava a linha' $r 0 @('PRÓXIMA AÇÃO: Planning sem a Task do SDD — H-014 \(A-001\)', 'team:scrum-master', 'Trilha sdd')
Put $pz '.team-project/sprints/1/sprint-backlog.md' (& $zBoard $true)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pz)
Check 'v3.67.0: com só a Task do SDD aberta, a fila do dev acabou — vai à consolidação, com a análise da História no prompt (sem "nenhuma Task elegível")' $r 0 @('PRÓXIMA AÇÃO: consolidação dos documentos vivos', 'T-042 \(História H-014 · análise \.team-project/product-owner/analysis/A-001-exportar\.md\)', 'cita o ID da Task do SDD', '^(?![\s\S]*nenhuma Task elegível)', '^(?![\s\S]*team:task-runner)')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-042', '-Root', $pz)
Check 'v3.67.0: run start da Task do SDD — recusado (não vai ao dev)' $r 2 @('T-042 é a Task do SDD')
Put $pz '.team-project/sprints/1/docs-consolidation.md' ("**Estado:** feita`n`n# Sprint 1`n`n## Aplicado pelo Arquiteto`n`n| Documento | O que mudou | Task / decisão |`n|---|---|---|`n| ``docs/sdd/api.md`` §2 | exportar | T-041 |`n`n## Pedidos aos donos`n`n| Documento | O que mudar | Origem | Dono |`n|---|---|---|---|`n| ``docs/sdd/requirements.md`` | RF-044 | T-041 |`n`n## Sem mudança`n`n| Task | Motivo |`n|---|---|`n| T-041a | só teste |`n")
Put $pz 'docs/sdd/api.md' "# API`n`nexportar`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pz)
Check 'v3.67.0: consolidação feita sem as linhas da Task do SDD → o Arquiteto volta uma vez para incluí-las' $r 0 @('consolidação sem as linhas da Task do SDD — T-042', 'team:architect')
Put $pz '.team-project/sprints/1/docs-consolidation.md' ("**Estado:** feita`n`n# Sprint 1`n`n## Aplicado pelo Arquiteto`n`n| Documento | O que mudou | Task / decisão |`n|---|---|---|`n| ``docs/sdd/api.md`` §2 | exportar | T-041, T-042 |`n`n## Pedidos aos donos`n`n| Documento | O que mudar | Origem | Dono |`n|---|---|---|---|`n| ``docs/sdd/requirements.md`` | RF-044 da análise A-001 | T-042 | PO |`n`n## Sem mudança`n`n| Task | Motivo |`n|---|---|`n| T-041a | só teste |`n")
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pz)
Check 'v3.67.0: as linhas da Task do SDD vão ao PO como qualquer pedido' $r 0 @('pedidos da consolidação ao dono PO — docs/sdd/requirements\.md', 'team:product-owner')
Put $pz 'docs/sdd/requirements.md' "# Req`n`nRF-044 exportar em PDF`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pz)
$zb = [System.IO.File]::ReadAllText((Join-Path $pz '.team-project/sprints/1/sprint-backlog.md'), $utf8)
Check 'v3.67.0: depois do commit docs(sdd), a Task do SDD com as linhas aplicadas fecha pelo close.ps1 -Apply (✅ no quadro) e o run segue ao formulário da Review' @{ Code = $r.Code; Out = "$($r.Out)`nB=$zb" } 0 @('commit da consolidação: [0-9a-f]{7,}', 'T-042 \(Task do SDD da H-014\) ✅ — fechada pela consolidação', 'PRÓXIMA AÇÃO: fim da fila', "B=[\s\S]*\| $($e.ok) T-042 \|")
$r = Invoke-Check 'close.ps1' @('-Task', 'T-042', '-Root', $pz)
Check 'v3.67.0: close.ps1 da Task do SDD — R7 pela consolidação, verify/mutação/aceite n-a' $r 0 @('\| R7 \| ok \| Task do SDD aplicada na consolidação', '\| R7-verify \| n-a \| Task do SDD')
$r = Invoke-Check 'run.ps1' @('revert-docs', '-Story', 'H-014', '-Root', $pz)
Check 'v3.67.0: revert-docs — o Arquiteto desfaz os documentos dele pelas linhas da Task do SDD' $r 0 @('reverter o SDD técnico da H-014', 'team:architect', 'docs/sdd/api\.md', 'run.ps1 revert-docs -Story H-014')
$r = Invoke-Check 'run.ps1' @('revert-docs', '-Story', 'H-014', '-Root', $pz)
Check 'v3.67.0: revert-docs — depois o PO, com a entrada "revertida" no 06-changelog' $r 0 @('reverter os documentos do PO que a H-014 mudou', 'team:product-owner', 'docs/sdd/requirements\.md', "revertida — H-014 rejeitada")
Put $pz 'docs/sdd/api.md' "# API`n"; Put $pz 'docs/sdd/requirements.md' "# Req`n"
$r = Invoke-Check 'run.ps1' @('revert-docs', '-Story', 'H-014', '-Root', $pz)
$ErrorActionPreference = 'Continue'; $zlog = (& git -C $pz log -1 --format='%s' 2>$null); $ErrorActionPreference = 'Stop'
Check 'v3.67.0: revert-docs — commit próprio da reversão e linha no run-log' @{ Code = $r.Code; Out = "$($r.Out)`nLOG=$zlog" } 0 @('run revert-docs: H-014 — commit [0-9a-f]{7,} docs\(sdd\): reversão da H-014', 'LOG=docs\(sdd\): reversão da H-014 \(Review do sprint 1\)')
$r = Invoke-Check 'run.ps1' @('revert-docs', '-Story', 'H-014', '-Root', $pz)
Check 'v3.67.0: revert-docs de novo — já feita, nada a fazer' $r 0 @('já foi feita')
# Regra 37: migration numa Task de História de evolução sem o ② do Delta técnico reprova; com o ② aprovado, passa.
Put $pz '.team-project/sprints/1/plan/T-041-mig.md' "# Plano — T-041`n`n**Arquivos tocados:** ``src/migrations/001_area.sql`` ``tests/area.test.ts```n`n## 4. Passos`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', (Join-Path $pz '.team-project/sprints/1/plan/T-041-mig.md'), '-Root', $pz)
Check 'v3.67.0 regra 37: migration na Task de evolução sem Delta técnico → estrutural falhou' $r 1 @('\| estrutural \| falhou \| mudança estrutural sem ② — src/migrations/001_area\.sql.*não há Delta técnico \.team-project/architect/deltas/A-001\.md')
Put $pz '.team-project/architect/deltas/A-001.md' "# Delta técnico — A-001`n`n## Portão ②`n| História | Decisão | Data | Canal | Ajuste pedido |`n|---|---|---|---|---|`n| H-014 | aprovado com ajuste | 2026-09-01 | terminal | renomear campo |`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', (Join-Path $pz '.team-project/sprints/1/plan/T-041-mig.md'), '-Root', $pz)
Check "v3.67.0 regra 37: o ② com ajuste ainda não vale (o Arquiteto revisa e a pergunta volta)" $r 1 @("\| estrutural \| falhou \| .*Portão ② da H-014 no delta está 'ajuste'")
Put $pz '.team-project/architect/deltas/A-001.md' "# Delta técnico — A-001`n`n## Portão ②`n| História | Decisão | Data | Canal | Ajuste pedido |`n|---|---|---|---|---|`n| H-014 | aprovado | 2026-09-01 | terminal | — |`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', (Join-Path $pz '.team-project/sprints/1/plan/T-041-mig.md'), '-Root', $pz)
Check 'v3.67.0 regra 37: com o ② aprovado no Delta técnico → estrutural ok' @{ Code = 0; Out = $r.Out } 0 @('\| estrutural \| ok \| H-014: mudança estrutural \(src/migrations/001_area\.sql\) com o ② aprovado')
Put $pz '.team-project/product-owner/stories/H-014-exportar.md' "## H-014 — Exportar`n`n**Origem:** RF-031`n"
$r = Invoke-Check 'plan.ps1' @('-Plan', (Join-Path $pz '.team-project/sprints/1/plan/T-041-mig.md'), '-Root', $pz)
Check 'v3.67.0 regra 37: História sem Origem A-<nnn> (veio do SDD) → n-a' @{ Code = 0; Out = $r.Out } 0 @('\| estrutural \| n-a \| a História não tem Origem A-<nnn>')

# ---------- v3.61.0 — sprint 0 (R35): foundation.ps1, G25 no C2 e a R15 dos documentos aceitos no sprint 0 ----------
$f0 = Join-Path $tmp 'sprint0'
Put $f0 '.team-project/README.md' ("# Ctx`n`n## 2. Situação atual`n`n| | |`n|---|---|`n| **Sprint corrente** | **<n>** — x |`n`n**Diretório de produto:** ``docs/```n" -replace "`n", "`r`n")   # CRLF: o README de projeto no Windows
Put $f0 'src/app.ts' 'export const a = 1;'
Put $f0 'docs/sdd/01-requirements.md' "# 01`n`n### RF-001 — Cadastrar canteiro`n`n**Critério de aceite**`n- [ ] Dado x`n"
$r = Invoke-Check 'foundation.ps1' @('assess', '-Root', $f0)
Check 'v3.61.0 assess: 00 ausente, 01 fora do padrão (RF sem Como verificar), ambiente ausente, tipo retomada' $r 0 @('SDD-00 · docs/sdd/00-overview-objectives\.md \| ausente', "SDD-01 · docs/sdd/01-requirements\.md \| fora do padrão \| .*RF-001 sem 'Como verificar'", 'AMB-verify .*\| ausente', 'Tipo: retomada — .*src/app\.ts')
$r = Invoke-Check 'foundation.ps1' @('gate', '-Root', $f0)
Check 'v3.61.0 gate sem a linha Sprint 0 (projeto anterior): ok' $r 0 @('gate: ok .*anterior à v3\.61\.0')
$r = Invoke-Check 'foundation.ps1' @('init', '-Root', $f0)
$rd = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/README.md'), $utf8)
Check 'v3.61.0 init: 7 documentos + ambiente no quadro (v3.69.2: + a frente de qualidade); README §2 → exigido logo abaixo do Sprint corrente' @{ Code = $r.Code; Out = "$($r.Out)`nRD=$rd" } 0 @('criado com 13 item\(ns\) \(retomada\)', 'Sprint corrente\*\* \| \*\*<n>\*\* — x \|\r?\n\| \*\*Sprint 0 \(fundação\)\*\* \| exigido — em andamento')
$r = Invoke-Check 'foundation.ps1' @('gate', '-Root', $f0)
Check 'v3.61.0 gate com o sprint 0 exigido: exit 1' $r 1 @('gate: bloqueado — sprint 0 exigido')
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next sem escopo: formulário do escopo, nenhum papel disparado' $r 0 @('PRÓXIMA AÇÃO: formulário do escopo', 'foundation\.ps1 approve -Areas', '^(?![\s\S]*Agent:)')
$r = Invoke-Check 'foundation.ps1' @('approve', '-Areas', 'Canteiros', '-By', 'Stakeholder', '-Root', $f0)
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: S0-01 → 🟨 e o PO disparado com o modelo do SDD e a régua do item' $r 0 @("S0-01 → $($e.build) — PO escreve docs/sdd/00-overview-objectives\.md", 'team:product-owner', 'deliverables/sdd/00-overview-objectives\.md', 'COMO ELE É HOJE', 'check -Item S0-01')
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: o PO voltou sem o documento → devolvido 1/3 com a falha da régua' $r 0 @('S0-01 devolvido \(1/3\) — régua: .*00-overview-objectives\.md ausente', 'team:product-owner')
$ficha = (1..22 | ForEach-Object { "| V$_ | item | valor $_ |" }) -join "`n"
Put $f0 'docs/sdd/00-overview-objectives.md' "# SDD`n`n## OBJ-001 — Cuidar da horta`n`n**Como saberemos que foi atingido:** regas em dia.`n"
Put $f0 'docs/sdd/01-requirements.md' "# 01`n`n### RF-001 — Cadastrar canteiro`n`n**Critério de aceite**`n- [ ] Dado x`n`n**Como verificar**`nteste`n"
Put $f0 'docs/sdd/02-flows-and-roles.md' "# 02`n`n# 2. Papéis`n`n## 2.1 Jardineiro`n**Responsabilidade:** cuida dos canteiros`n`n# 3. Fluxos`n`n## 3.1 Fluxo principal`n**Pontos de falha e retomada:** offline.`n"
Put $f0 'docs/sdd/03-architecture.md' "# 03`n`n## Índice`n- x`n`n## P-001 — Offline primeiro`nRegra.`n**Consequência observável:** sem chamada de rede.`n`n# 2b. Ficha de Vinculação de Stack`n`n| # | Item | Valor |`n|---|---|---|`n$ficha`n"
Put $f0 'docs/sdd/04-data-model.md' "# 04`n`n## 1. Entidades principais`nCanteiro.`n`n## 2. Relacionamentos`nnenhum`n"
Put $f0 'docs/sdd/05-api-model.md' "# 05`n`nNão se aplica — o app é offline, sem API.`n"
Put $f0 'docs/sdd/06-changelog.md' "# 06`n`n## v1.0 (2026-11-16)`n**Motivação:** sprint 0`n"
Put $f0 'docs/sdd/README.md' "# SDD`n"
$r = Invoke-Check 'foundation.ps1' @('check', '-Item', 'S0-02', '-Root', $f0)
Check 'v3.61.0 check -Item: só a régua do item; o 01 cita a área do escopo' $r 1 @('\| SDD-01 \| falhou \| .*área sem menção: Canteiros', '^(?![\s\S]*SDD-00)')
Put $f0 'docs/sdd/01-requirements.md' "# 01`n`n### RF-001 — Cadastrar canteiro (Canteiros)`n`n**Critério de aceite**`n- [ ] Dado x`n`n**Como verificar**`nteste`n"
Put $f0 'docs/sdd/02-flows-and-roles.md' "# 02`n`n# 2. Papéis`n`n## 2.1 Jardineiro`n**Responsabilidade:** cuida dos Canteiros`n`n# 3. Fluxos`n`n## 3.1 Fluxo principal`n**Pontos de falha e retomada:** offline.`n"
Put $f0 'docs/sdd/03-architecture.md' "# 03`n`n## Índice`n- x`n`n## P-001 — Offline primeiro`nRegra.`n**Consequência observável:** sem chamada de rede.`n`n# 2b. Ficha de Vinculação de Stack`n`n| # | Item | Valor |`n|---|---|---|`n$($ficha -replace '\| V7 \| item \| valor 7 \|', '| V7 | item | <ferramenta + comando> |')`n"
$r = Invoke-Check 'foundation.ps1' @('check', '-Root', $f0)
Check 'v3.61.0 check completo: Ficha com marcador do modelo reprova o 03; ambiente e conformidade pendentes' $r 1 @('\| SDD-00 \| ok', '\| SDD-03 \| falhou \| .*Ficha com linha sem valor .*V7', '\| SDD-05 \| ok', '\| AMB-verify \| falhou', '\| QA-conformidade \| falhou', '\| itens \| falhou')
Put $f0 'docs/sdd/03-architecture.md' "# 03`n`n## Índice`n- x`n`n## P-001 — Offline primeiro`nRegra.`n**Consequência observável:** sem chamada de rede.`n`n## Módulos`n`n| Módulo | Pasta | Responsabilidade |`n|---|---|---|`n| app | ``src/`` | o app |`n`n# 2b. Ficha de Vinculação de Stack`n`n| # | Item | Valor |`n|---|---|---|`n$ficha`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: régua do item ok → 🟪 e o QA disparado com o modelo da conformidade' $r 0 @("S0-01 → $($e.qa)", 'team:quality-assurance', 'templates/conformance\.md')
Put $f0 '.team-project/sprints/0/evidence/conformance.md' "# Conformidade`n`n| Documento | Régua | Fidelidade | Veredito |`n|---|---|---|---|`n| 00-overview-objectives.md | ok | RF-001 sem código | $([char]::ConvertFromUtf32(0x274C)) |`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: QA ❌ → volta ao dono (🟨) com o ponteiro dos achados' $r 0 @("S0-01 devolvido \(2/3\) — QA: 00-overview-objectives\.md", 'team:product-owner', 'evidence/conformance\.md')
$okRows = @('00-overview-objectives', '01-requirements', '02-flows-and-roles', '03-architecture', '04-data-model', '05-api-model', '06-changelog') | ForEach-Object { "| $_.md | ok | ok | $($e.ok) |" }
Start-Sleep -Seconds 2
Put $f0 '.team-project/sprints/0/evidence/conformance.md' ("# Conformidade`n`n| Documento | Régua | Fidelidade | Veredito |`n|---|---|---|---|`n" + ($okRows -join "`n") + "`n")
$out = ''; for ($k = 0; $k -lt 16; $k++) { $r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0); $out += $r.Out; if ($r.Out -match 'o Arquiteto escreve o plano do ambiente') { break } }
Check 'v3.61.0 next em laço: os 7 documentos fecham com régua + QA, e o ambiente começa pelo plano do Arquiteto' @{ Code = $r.Code; Out = $out } 0 @("S0-07 $($e.ok) — QA $($e.ok) em 06-changelog\.md", "S0-08 → $($e.plan) — o Arquiteto escreve o plano do ambiente", 'team:architect', 'foundation-env-plan\.md')
Put $f0 '.team-project/sprints/0/plan/S0-08-ambiente.md' "# Plano`n`n**Arquivos tocados:** ``package.json```n`n## guards.json proposto`n`n{ }`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
$at = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/.active-task'), $utf8)
Check 'v3.61.0 next: plano → 🟨, escopo do dev gravado (G9) e o dev disparado' @{ Code = $r.Code; Out = "$($r.Out)`nAT=$at" } 0 @("S0-08 → $($e.build) — o dev executa", 'team:developer', 'AT=\{"trilha":"sprint","id":"S0-08","plano":".team-project/sprints/0/plan/S0-08-ambiente\.md"\}')
Put $f0 '.team-project/sprints/0/delivery/S0-08.md' "# Entrega`nok`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: com a entrega e a régua ainda reprovada, a sessão grava o guards.json proposto (uma vez)' $r 0 @("a sessão grava em \.team-project/guards\.json o bloco '## guards\.json proposto'")
Put $f0 '.team-project/guards.json' '{ "verify": { "suite": "npm test", "build": "npm run build" } }'
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.61.0 next: AMB-verify ok → S0-08 ✅, escopo do dev apagado, baseline ao QA' @{ Code = $r.Code; Out = "$($r.Out)`nAT=$(Test-Path (Join-Path $f0 '.team-project/.active-task'))" } 0 @("S0-08 $($e.ok) — verify\.suite = npm test", "S0-09 → $($e.build) — o QA prova o ambiente", '/qa baseline', 'AT=False')
Put $f0 '.team-project/quality-assurance/baseline.md' "# Baseline`n"
Put $f0 '.team-project/quality-assurance/scenarios/SC-001.md' "# SC-001`n`n## Histórico de execuções`n| Data | Task/Sprint | Resultado | Forma | Evidência |`n|---|---|---|---|---|`n| 2026-11-16 | S0-10 / sprint 0 | $($e.ok) passou | script | npm test |`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0); $r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: baseline e cenário prontos → a frente de qualidade (retomada) começa pelo plano da medida do Arquiteto' $r 0 @("S0-11 → $($e.plan) — o Arquiteto escreve o bloco quality\.measure", 'team:architect', 'quality-measure\.md')
# v3.69.2 (plano v3.69 §5.1): a frente de qualidade do projeto existente — medida, diagnóstico, adequação em DT, estratégia no close.
Put $f0 'src/big.ts' ("import { a } from './app';`n" + ((1..305 | ForEach-Object { "export const v$_ = $_;" }) -join "`n") + "`n")
Put $f0 '.team-project/sprints/0/plan/S0-11-qualidade.md' "# Plano — S0-11`n`n## guards.json proposto`n`n{ }`n"
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: com o plano, a sessão grava o guards.json e o operator mede (medida, régua inicial, inventário)' $r 0 @("S0-11 → $($e.build) — a sessão grava", 'team:operator', 'quality\.ps1 -Id S0 -Measure', 'quality\.ps1 -Baseline -Init', 'inventory\.ps1')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S0', '-Measure', '-Root', $f0)
$r = Invoke-Check 'quality.ps1' @('-Baseline', '-Init', '-Root', $f0)
$r = Invoke-Check 'inventory.ps1' @('-Root', $f0)
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: QUA-medida ok → S0-11 pronto e o operator gera o diagnóstico' $r 0 @("S0-11 $($e.ok) — measure\.json com \d+ arquivo", "S0-12 → $($e.build) — o operator gera o diagnóstico", 'quality\.ps1 -Diagnose')
$r = Invoke-Check 'quality.ps1' @('-Diagnose', '-Root', $f0)
$dg0 = Join-Path $f0 '.team-project/sprints/0/quality-diagnosis.md'
Check 'v3.69.2 -Diagnose: as seis seções, o gate ausente, o arquivo grande nos pontos críticos; seção 5 e veredito em aberto para o QA' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($dg0, $utf8) } 0 @('diagnóstico: \.team-project/sprints/0/quality-diagnosis\.md', '## 1\. Resumo', '## 2\. Gates ausentes[\s\S]*- \*\*Q\d+\*\*', '## 3\. Mapa por módulo[\s\S]*\| app \|', '## 4\. Pontos críticos[\s\S]*src/big\.ts', '## 5\. O que ferramenta não mede \(QA\)\r?\n\r?\n<Amostra', '## 6\. Sem medida', '\*\*Veredito do QA:\*\* <')
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: diagnóstico gerado → o QA escreve a seção 5 e o veredito' $r 0 @('S0-12 — o QA completa o diagnóstico', 'team:quality-assurance', 'quality-diagnosis\.md')
$dgT = [System.IO.File]::ReadAllText($dg0, $utf8)
$dgT = [regex]::Replace($dgT, '(?m)^<Amostra[^\r\n]*', '- `src/big.ts:1` — constantes soltas sem responsabilidade (§4.8).')
[System.IO.File]::WriteAllText($dg0, $dgT.Replace('**Veredito do QA:** <✅ conforme ao que se mediu | ⚠️ com ressalva | ❌ a medida não retrata o projeto — data>', "**Veredito do QA:** $([char]::ConvertFromUtf32(0x274C)) a medida não retrata o projeto — 2026-12-05"), $utf8)
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: o QA reprovou o diagnóstico → volta ao Arquiteto (a medida)' $r 0 @('S0-12 devolvido \(1/3\)', 'team:architect', 'quality\.measure')
$dgT = [System.IO.File]::ReadAllText($dg0, $utf8)
[System.IO.File]::WriteAllText($dg0, [regex]::Replace($dgT, '(?m)^\*\*Veredito do QA:\*\*[^\r\n]*', "**Veredito do QA:** $($e.ok) conforme ao que se mediu — 2026-12-05"), $utf8)
$r = Invoke-Check 'quality.ps1' @('-Diagnose', '-Root', $f0)
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
$ad0 = Join-Path $f0 '.team-project/sprints/0/quality-adequacy.md'
Check 'v3.69.2 diagnóstico de novo mantém a seção 5 e o veredito; S0-12 pronto e o next gera a adequação para o Arquiteto revisar' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($dg0, $utf8) + "`n" + [System.IO.File]::ReadAllText($ad0, $utf8) } 0 @("S0-12 $($e.ok) — diagnóstico com as seis seções", "S0-13 → $($e.build) — o Arquiteto revisa a estimativa de cada DT · quality -Adequacy: \d+ pacote\(s\) DT", 'team:architect', 'src/big\.ts:1. — constantes soltas', '\| DT-001 \| 1 · Ligar gate ausente \|', '\| DT-\d+ \| 4 · Tamanho e complexidade \| Q25 \| app \| .src/big\.ts. \| [^|]*306', 'Faixa \(un\)', '## Totais', 'não declarada')
$adT = [System.IO.File]::ReadAllText($ad0, $utf8)
$adT = [regex]::Replace($adT, '(?m)^(\| DT-\d+ \|(?:[^|]*\|){7}\s*([\d,]+)\s*\|[^|]*\|)\s*<un>\s*\|\s*\|', { param($m) "$($m.Groups[1].Value) $($m.Groups[2].Value) | |" })
$adT = [regex]::Replace($adT, '(?m)^(\| DT-001 \|(?:[^|]*\|){9})[^|]*\|[^|]*\|', '$1 9 | |')
[System.IO.File]::WriteAllText($ad0, $adT, $utf8)
$r = Invoke-Check 'foundation.ps1' @('check', '-Item', 'S0-13', '-Root', $f0)
Check 'v3.69.2 QUA-adequação: revisada acima de 50 % da partida sem motivo reprova' $r 1 @('\| QUA-adequação \| falhou \| .*DT-001')
[System.IO.File]::WriteAllText($ad0, [regex]::Replace($adT, '(?m)^(\| DT-001 \|(?:[^|]*\|){9}) 9 \| \|', '$1 9 | o projeto não tem lint nenhum |'), $utf8)
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $f0)
Check 'v3.69.2 next: adequação revisada → S0-13 pronto, todos prontos, review' $r 0 @("S0-13 $($e.ok)", 'todos os itens prontos — /clear e /sm sprint0 review')
$r = Invoke-Check 'foundation.ps1' @('close', '-Root', $f0)
Check 'v3.61.0 close sem -By: erro de uso, nada gravado' $r 2 @('close exige -By')
$r = Invoke-Check 'foundation.ps1' @('close', '-By', 'Stakeholder', '-Root', $f0)
Check 'v3.69.2 close sem -Strategy com a frente de qualidade: recusado' $r 2 @('a frente de qualidade pede a estratégia')
$r = Invoke-Check 'foundation.ps1' @('close', '-By', 'Stakeholder', '-Strategy', 'Adequacao', '-Root', $f0)
$rd = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/README.md'), $utf8)
$fb0 = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/sprints/0/foundation.md'), $utf8)
$bx0 = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/quality/baseline.json'), $utf8) | ConvertFrom-Json
$exc0 = (@($bx0.exceptions) | ForEach-Object { "$($_.dt) $($_.rule) $($_.path) $($_.value)" }) -join '; '
Check 'v3.61.0 close: régua completa ok, aceite gravado e README §2 → concluído com as áreas' @{ Code = $r.Code; Out = "$($r.Out)`nRD=$rd" } 0 @('\| QA-conformidade \| ok', '\| itens \| ok \| todos', 'RD=[\s\S]*\| \*\*Sprint 0 \(fundação\)\*\* \| concluído em \d{4}-\d{2}-\d{2} — áreas documentadas: Canteiros')
Check 'v3.69.2 close -Strategy (sem acento): estratégia no quadro e exceção só para o DT da ação 4 (o gate não vira exceção)' @{ Code = $r.Code; Out = "$($r.Out)`nFB=$fb0`nEXC=$exc0" } 0 @('\| QUA-adequação \| ok', '\| \*\*Estratégia de adequação\*\* \| adequação — sprint de adequação antes', 'EXC=DT-\d+ Q25 src/big\.ts 306$')
$r = Invoke-Check 'quality.ps1' @('-Debt', 'DT-050', '-Rule', 'Q6', '-Path', 'src/app.ts', '-Value', '12', '-Root', $f0)
Check 'v3.69.2 quality -Debt: o achado tardio grava a exceção com o DT' $r 0 @('exceção da régua gravada — DT-050 · Q6 · src/app\.ts · 12 × \d+')
$r = Invoke-Check 'foundation.ps1' @('gate', '-Root', $f0)
Check 'v3.61.0 gate depois do aceite: ok' $r 0 @('gate: ok — sprint 0 concluído')
$r = Invoke-Check 'foundation.ps1' @('area', '-Add', 'Alertas', '-By', 'Stakeholder', '-Root', $f0)
$r2 = Invoke-Check 'foundation.ps1' @('gate', '-Root', $f0)
$rd = [System.IO.File]::ReadAllText((Join-Path $f0 '.team-project/README.md'), $utf8)
Check 'v3.61.0 area: reabre só a área (4 itens), o portão segue aberto e o README (CRLF) tem a linha uma vez só' @{ Code = $r.Code; Out = "$($r.Out)`n$($r2.Out)`nN=" + ([regex]::Matches($rd, 'Sprint 0 \(fundação\)')).Count + " LF=" + ([regex]::Matches($rd, "(?<!`r)`n")).Count } 0 @("área 'Alertas' reaberta com 4 item\(ns\)", 'gate: ok — sprint 0 concluído .*área Alertas em documentação', 'N=1 LF=0')
# Documento com o nome do projeto (sem 0n-) e requisitos em lista, com ID por área (o formato do garden).
$f2 = Join-Path $tmp 'sprint0-nomes'
Put $f2 '.team-project/README.md' "# Ctx`n`n**Diretório de produto:** ``docs/```n"
Put $f2 'docs/sdd/requirements.md' "# Requisitos`n`n## 4. Requisitos funcionais`n`n- **RF-CAN-01** — CRUD de canteiro`n- **RF-CAN-02** — Visão geral`n"
Put $f2 'docs/sdd/architecture.md' "# Arquitetura`n`n## Índice`n`n| V12 | gate | ``npm run gate -- --diff <commit-base>`` |`n"
$r = Invoke-Check 'foundation.ps1' @('assess', '-Root', $f2)
Check 'v3.61.0 assess: acha o documento pelo nome do projeto, avisa o nome do modelo e conta os RF em lista sem seção' $r 0 @('SDD-01 · docs/sdd/requirements\.md \| fora do padrão \| .*nome do projeto.*01-requirements\.md.*2 requisito\(s\) em lista \(RF-CAN-01…\), sem seção própria', 'SDD-03 · docs/sdd/architecture\.md \| fora do padrão \| .*Ficha', '^(?![\s\S]*Ficha com linha sem valor[^|]*V12)')
# C2: R35 e a R15 dos documentos aceitos no sprint 0.
$r = Invoke-Check 'project.ps1' @('-Root', $f0)
Check 'v3.61.0 C2: R35 ok com o sprint 0 concluído' $r 0 @('\| R35 \| ok \| sprint 0 concluído')
$f1 = Join-Path $tmp 'sprint0-pulado'; New-Project $f1
Edit-File (Join-Path $f1 '.team-project/README.md') '| **Sprint corrente** | **1** — exportar o resultado' "| **Sprint 0 (fundação)** | exigido — em andamento desde 2026-08-30 |`n| **Sprint corrente** | **1** — exportar o resultado"
$r = Invoke-Check 'project.ps1' @('-Root', $f1)
Check 'v3.61.0 C2: sprint 1 com pacote aprovado e o sprint 0 exigido → R35 falhou' $r 0 @("\| R35 \| falhou \| sprint 1 com pacote aprovado e o sprint 0 'exigido")
$r = Invoke-Check 'foundation.ps1' @('dispense', '-By', 'Stakeholder', '-Because', 'documentação do cliente já auditada', '-Root', $f1)
$r = Invoke-Check 'project.ps1' @('-Root', $f1)
Check 'v3.61.0 C2: sprint 0 dispensado pelo stakeholder → R35 ok com o risco aceito' $r 0 @('\| R35 \| ok \| sprint 0 dispensado em .* por Stakeholder — documentação do cliente já auditada')

# v3.69.2 (plano v3.69 §5.1.7): o projeto que já passou pelo sprint 0 recebe a frente de qualidade pelo /sm sprint0 quality.
$fq = Join-Path $tmp 'sprint0-qualidade'
Put $fq '.team-project/README.md' "# Ctx`n`n## 2. Situação atual`n`n| | |`n|---|---|`n| **Sprint corrente** | **3** — x |`n`n**Diretório de produto:** ``docs/```n"
Put $fq 'src/app.ts' 'export const a = 1;'
$r = Invoke-Check 'foundation.ps1' @('init', '-Root', $fq); $r = Invoke-Check 'foundation.ps1' @('quality', '-By', 'Stakeholder', '-Root', $fq)
Check 'v3.69.2 quality no sprint 0 retomado em andamento: recusado (a frente já está no quadro, pelo init)' $r 2 @('a frente de qualidade já está no quadro do sprint 0')
$fq = Join-Path $tmp 'sprint0-qualidade-antigo'   # sprint 0 dispensado antes da v3.69.2: sem quadro
Put $fq '.team-project/README.md' "# Ctx`n`n## 2. Situação atual`n`n| | |`n|---|---|`n| **Sprint corrente** | **3** — x |`n`n**Diretório de produto:** ``docs/``
"
Put $fq 'src/app.ts' 'export const a = 1;'
$r = Invoke-Check 'foundation.ps1' @('dispense', '-By', 'Stakeholder', '-Because', 'legado auditado', '-Root', $fq)
$r = Invoke-Check 'foundation.ps1' @('quality', '-By', 'Stakeholder', '-Root', $fq)
$fbq = [System.IO.File]::ReadAllText((Join-Path $fq '.team-project/sprints/0/foundation.md'), $utf8); $rdq = [System.IO.File]::ReadAllText((Join-Path $fq '.team-project/README.md'), $utf8)
Check 'v3.69.2 quality depois do sprint 0: quatro itens (Módulos do 03 primeiro), estado vigente — qualidade, README em andamento' @{ Code = $r.Code; Out = "$($r.Out)`nFB=$fbq`nRD=$rdq" } 0 @('frente de qualidade aberta com 4 item\(ns\)', '\| QUA-módulos \|', '\| QUA-adequação \|', '\| \*\*Estado\*\* \| vigente — qualidade \|', 'RD=[\s\S]*qualidade em andamento')
$r = Invoke-Check 'foundation.ps1' @('quality', '-By', 'Stakeholder', '-Root', $fq)
Check 'v3.69.2 quality de novo: recusado (a frente já existe)' $r 2 @('a frente de qualidade já está no quadro do sprint 0')
$r = Invoke-Check 'foundation.ps1' @('next', '-Root', $fq)
Check 'v3.69.2 next da reabertura: o Arquiteto escreve os Módulos do 03 (com o Mapa provisório e o DT de cada linha)' $r 0 @("→ $($e.build) — o Arquiteto escreve os Módulos do 03", 'team:architect', 'Mapa provisório')

# v3.69.2 (§6.4): o achado com a mesma causa e a mesma regra em dois sprints vira proposta (quality.ps1 -Repeated, na retrospectiva).
$fr = Join-Path $tmp 'quality-repetido'; New-Project $fr
$r = Invoke-Check 'quality.ps1' @('-Repeated', '-Root', $fr)
Check 'v3.69.2 -Repeated sem validation.md: nenhum' $r 0 @('nenhum achado com a mesma causa e a mesma regra')
Put $fr '.team-project/sprints/1/validation.md' "# Validação`n`n| ID | Task | Achado | Cause | State |`n|---|---|---|---|---|`n| S1-F1 | T-001 | arquivo acima do limite (Q25) | code | done |`n| S1-F2 | T-002 | tela sem rótulo | screen | done |`n"
Put $fr '.team-project/sprints/2/validation.md' "# Validação`n`n| ID | Task | Achado | Cause | State |`n|---|---|---|---|---|`n| S2-F1 | T-010 | serviço cresceu além do limite, Q25 de novo | código | done |`n| S2-F2 | T-011 | ambiente caiu (Q25) | environment | done |`n"
$r = Invoke-Check 'quality.ps1' @('-Repeated', '-Root', $fr)
Check 'v3.69.2 -Repeated: mesma causa e regra em 2 sprints → proposta; ambiente e o achado de um sprint só ficam fora' $r 0 @('1 achado\(s\) repetido\(s\)', 'causa code · Q25 · sprints 1, 2 · S\d-F1', '^(?![\s\S]*environment)', '^(?![\s\S]*causa screen)')

# v3.69.2 (§6.2): no portão, o achado da régua resolvido como débito com o DT vira exceção; de novo, não duplica. O DT pago sai da régua.
$gd = Join-Path $tmp 'gate-debt.ps1'
$gdSrc = "param([string]`$Checks, [string]`$Root, [string]`$N)`n`$ErrorActionPreference = 'Stop'`n. (Join-Path `$Checks 'lib.ps1'); . (Join-Path `$Checks 'quality-lib.ps1'); . (Join-Path `$Checks 'quality-debt.ps1')`n`"DEBT=[`$((Add-QmGateDebts `$Root (Join-Path `$Root `".team-project/sprints/`$N`") `$N) -join '; ')]`"`n"
[System.IO.File]::WriteAllText($gd, $gdSrc, (New-Object System.Text.UTF8Encoding($true)))
Put $f0 '.team-project/sprints/4/validation.md' "# Validação`n`n| ID | Task | Achado | Onde | Cause | State |`n|---|---|---|---|---|---|`n| S4-F1 | T-001 | Q25: arquivo cresceu além do limite | ``src/big.ts:1`` | code | debt |`n| S4-F2 | T-002 | Q25: nome ruim | ``src/app.ts:1`` | code | done |`n"
Put $f0 '.team-project/sprints/4/gate/S4-F1.md' "# S4-F1`n`n**Resolution:** debt — DT-077 no Product Backlog`n"
$og = & powershell -NoProfile -ExecutionPolicy Bypass -File $gd -Checks $checks -Root $f0 -N 4 2>&1 | Out-String
$og2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $gd -Checks $checks -Root $f0 -N 4 2>&1 | Out-String
Check 'v3.69.2 portão: débito com DT vira exceção da régua (Q25 do arquivo); o achado done não; de novo, nada' @{ Code = $LASTEXITCODE; Out = "$og`n2:$og2" } 0 @('DEBT=\[DT-077 Q25 src/big\.ts \(306 × 300\)\]', '2:DEBT=\[\]')
Put $f0 'src/big.ts' "export const v = 1;`n"
$r = Invoke-Check 'quality.ps1' @('-Id', 'S5', '-Measure', '-Root', $f0)
$pd = Join-Path $tmp 'paid-debt.ps1'
$pdSrc = "param([string]`$Checks, [string]`$Root, [string]`$M)`n`$ErrorActionPreference = 'Stop'`n. (Join-Path `$Checks 'lib.ps1'); . (Join-Path `$Checks 'quality-lib.ps1')`n`$b = New-QmBaseline (Get-Content -Raw -Encoding UTF8 `$M | ConvertFrom-Json) (Read-QmBaseline `$Root) '5' 1 'teste'`n`"EXC=[`$((@(`$b.exceptions) | ForEach-Object { `"`$(`$_.dt) `$(`$_.path)`" }) -join '; ')]`"`n"
[System.IO.File]::WriteAllText($pd, $pdSrc, (New-Object System.Text.UTF8Encoding($true)))
$m5 = @(Get-ChildItem -LiteralPath (Join-Path $f0 '.team-project/quality') -Recurse -Filter 'measure.json' | Where-Object { $_.Directory.Name -eq 'S5' })[0].FullName
$op = & powershell -NoProfile -ExecutionPolicy Bypass -File $pd -Checks $checks -Root $f0 -M $m5 2>&1 | Out-String
Check 'v3.69.2 régua: o DT pago (arquivo de volta ao limite) sai das exceções; o que segue acima fica' @{ Code = $LASTEXITCODE; Out = $op } 0 @('EXC=\[DT-050 src/app\.ts\]', '^(?![\s\S]*big\.ts)')

# v3.62.3 (sprint 6 do projeto piloto, Q-S6d): o executor de cenários do projeto roda PELO accept.ps1 — "**Aceite:** comando"
# no plano. Executor falso neutro (tools/fake.ps1): imprime "<SC-ID> PASSOU|FALHOU <detalhe>" e grava a captura em {out}.
$fakeExec = @'
param([string]$Scn, [string]$Out, [string]$Only = '')
$c = $env:FAKE_CASE
$ids = if ($Only) { @($Only -split ',') } else { @([regex]::Matches([IO.File]::ReadAllText($Scn), '(?m)^scenario\s+(\S+)') | ForEach-Object { $_.Groups[1].Value }) }
if ($c -eq 'uso') { Write-Output 'uso: fake --cenarios <arquivo>'; exit 2 }
if ($c -eq 'amb' -and $Scn -like '*b.scn') { Write-Output 'emulador fora do adb'; exit 4 }
$r2 = $Out -like '*-r2'; $fail = $false; $k = 0
foreach ($i in $ids) {
    $k++
    if ($c -eq 'semlinha' -and $k -eq 2) { continue }
    if ($c -eq 'falha' -and $k -eq 1 -and -not $r2) { Write-Output "$i FALHOU tag nao encontrada: x"; New-Item -ItemType File -Force (Join-Path $Out "$i-falha.png") | Out-Null; $fail = $true; continue }
    if ($c -eq 'falha2' -and $k -eq 1) { Write-Output "[$i] FALHOU  -> sempre"; $fail = $true; continue }
    Write-Output "$i PASSOU"; New-Item -ItemType File -Force (Join-Path $Out "$i-final.png") | Out-Null
}
if ($fail) { exit 1 }; exit 0
'@
$pa = Join-Path $tmp 'v3623-accept'; New-Project $pa
Put $pa 'tools/fake.ps1' $fakeExec
Put $pa '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-001 Abre`nlaunch`nassert-exists a`n`nscenario SC-002 Conta`nlaunch`nassert-exists b`n"
Put $pa '.team-project/quality-assurance/scenarios/b.scn' "scenario SC-003 Fecha`nlaunch`nassert-exists c`n"
$port = Get-Random -Minimum 47100 -Maximum 47900
Put $pa 'tools/srv.js' "require('http').createServer((q, s) => s.end('ok')).listen(Number(process.argv[2]), '127.0.0.1');"
Put $pa '.team-project/guards.json' ('{ "targets": { "web": { "url": "http://127.0.0.1:' + $port + '", "start": "node tools/srv.js ' + $port + '", "startTimeoutSec": 30 } } }')
Edit-File (Join-Path $pa '.team-project/sprints/1/plan/T-041-export.md') '# Plano de Implementação — T-041 Endpoint de exportação' ("# Plano de Implementação — T-041 Endpoint de exportação`n`n**Aceite:** comando — ``powershell -NoProfile -ExecutionPolicy Bypass -File tools/fake.ps1 -Scn {scn} -Out {out} -Only {only}``")
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Root', $pa)
Check 'v3.62.3 accept -ParseOnly: o **Aceite:** comando do plano da Task aparece como o executor' $r 0 @('3 cenário\(s\) válidos em 2 arquivo', 'executor do projeto \(plano \.team-project/sprints/1/plan/T-041-export\.md\): `powershell -NoProfile -ExecutionPolicy Bypass -File tools/fake\.ps1 -Scn \{scn\} -Out \{out\} -Only \{only\}`')
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Command', 'node tools/prova.mjs --saida {out}', '-Root', $pa)
Check 'v3.62.3 accept -Command sem {scn}: exit 2 antes de tocar no alvo' $r 2 @('não recebe o arquivo de cenários — o comando leva \{scn\}')
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-ParseOnly', '-Command', 'git push; node tools/prova.mjs {scn}', '-Root', $pa)
Check 'v3.62.3 accept -Command com push: exit 2 (o run nunca roda)' $r 2 @('trecho que o run nunca roda: git push \(push\)')
$env:FAKE_CASE = 'semlinha'
$r = Invoke-Check 'accept.ps1' @('-Task', 'T-041', '-Root', $pa)
$env:FAKE_CASE = $null
$ad = Join-Path $pa '.team-project/accept/1/T-041'
$rj = if (Test-Path -LiteralPath (Join-Path $ad 'result.json')) { [System.IO.File]::ReadAllText((Join-Path $ad 'result.json'), $utf8) -replace '\s+', ' ' } else { '' }
$pj = if (Test-Path -LiteralPath (Join-Path $ad 'progress.json')) { [System.IO.File]::ReadAllText((Join-Path $ad 'progress.json'), $utf8) -replace '\s+', ' ' } else { '' }
Check 'v3.62.3 accept pelo executor do projeto: sobe o alvo pelo reparo, roda um .scn por vez, cenário sem linha = FALHOU (exit 1), result.json/progress.json de sempre, trava devolvida' @{ Code = $r.Code; Out = "$($r.Out)`nRJ=$rj`nPJ=$pj`nLOCK=$(Test-Path (Join-Path $pa '.team-project/.target-lock'))" } 1 @('accept: executor do projeto — a \(2 cenário\(s\)\)', '\[SC-001\] PASSOU  Abre', '\[SC-002\] FALHOU  Conta  -> o executor do projeto não devolveu linha para este cenário \(exit 0; log \.team-project/accept/1/T-041/cmd/a\.log\)', '\[SC-003\] PASSOU  Fecha', 'executor do projeto · 2 de 3 cenário\(s\) passaram', 'RJ=.*"executor": "comando".*"commandFrom": "plano \.team-project/sprints/1/plan/T-041-export\.md".*"passed": 2, "total": 3', 'RJ=.*cmd/a/SC-001-final\.png', 'RJ=.*"runs": \[ \{ "file": "\.team-project/quality-assurance/scenarios/a\.scn", "only": "SC-001,SC-002", "exit": 0', 'PJ=.*"total": 3, "passed": 2, "failed": 1', 'LOCK=False')
# As funções do accept com o comando falso direto (sem alvo): repetição do que falhou, ambiente (exit 4) e uso (exit 2).
$hs6 = Join-Path $tmp 'accept-comando.ps1'
[System.IO.File]::WriteAllText($hs6, @'
param([string]$Accept, [string]$Lib, [string]$Root, [string]$Case)
$ErrorActionPreference = 'Stop'
. $Lib
$utf8 = New-Object System.Text.UTF8Encoding($false); $Task = 'T-041'; $NoRetry = $false; $NoRepair = $true; $Apk = ''
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Invoke-AcceptCommand', 'Invoke-AcceptCommandRun', 'Find-AcceptShot', 'Write-AcceptProgress', 'Get-AcceptReuse', 'New-ReusedRow', 'Get-ScenarioHash', 'Get-AcceptNoRetryKind', 'Add-AcceptStepTime', 'Get-AcceptTiming', 'Format-AcceptTiming', 'Format-AcceptFresh', 'Test-AcceptFresh', 'Write-AcceptStale') { . ([scriptblock]::Create($f.Extent.Text)) } }
$script:Tgt = 'web'; $script:Serial = ''; $script:Pkg = ''
function Stop-WebServer { }
$env:FAKE_CASE = $Case
$script:ExtCmd = 'powershell -NoProfile -ExecutionPolicy Bypass -File tools/fake.ps1 -Scn {scn} -Out {out} -Only {only}'; $script:ExtFrom = 'teste'
$a = Join-Path $Root 'cen a.scn'; $b = Join-Path $Root 'b.scn'
$blocks = @(@{ id = 'SC-1'; title = 'um'; steps = @(); file = $a }, @{ id = 'SC-2'; title = 'dois'; steps = @(); file = $a }, @{ id = 'SC-3'; title = 'tres'; steps = @(); file = $b })
$d = Join-Path $Root '.team-project/accept/1/T-041'; New-Item -ItemType Directory -Force $d | Out-Null
$code = Invoke-AcceptCommand $d $blocks $null | Select-Object -Last 1
"CODE=$code"
'RESULT=' + ([System.IO.File]::ReadAllText((Join-Path $d 'result.json')) -replace '\s+', ' ')
'@, (New-Object System.Text.UTF8Encoding($true)))
$hc = { param($case) $pp = Join-Path $tmp "comando-$case"; Put $pp 'tools/fake.ps1' $fakeExec; Put $pp 'cen a.scn' "scenario SC-1 um`n"; Put $pp 'b.scn' "scenario SC-3 tres`n"; $ErrorActionPreference = 'Continue'; Push-Location $pp; try { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs6 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pp -Case $case 2>&1 | Out-String } finally { Pop-Location }; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $hc 'falha'
Check 'v3.62.3: cenário que falha no executor do projeto é repetido uma vez só ele ({only}); passou na 2ª → PASSOU com a nota' $r 0 @('CODE=0', '\[SC-1\] PASSOU  um  \(passou na 2ª tentativa; 1ª: tag nao encontrada: x\)', '"only": "SC-1", "exit": 0', 'cen a-r2/SC-1-final\.png')
$r = & $hc 'falha2'
Check 'v3.62.3: falhou nas 2 tentativas → FALHOU (exit 1); a linha com colchetes e "->" também vale' $r 0 @('CODE=1', '\[SC-1\] FALHOU  um  -> sempre  \(falhou nas 2 tentativas\)')
$r = & $hc 'amb'
Check 'v3.62.3: executor do projeto sai 4 → FALHA DE AMBIENTE (exit 4) com a última linha, os que rodaram no result.json e quantos ficaram de fora' $r 0 @('CODE=4', 'FALHA DE AMBIENTE \(web\): o executor do projeto saiu 4 \(ambiente\) em b: emulador fora do adb · 2 de 2 antes da interrupção, 1 não rodaram', '"environment": "o executor do projeto saiu 4')
$r = & $hc 'uso'
Check 'v3.62.3: executor do projeto sai 2 sem linha nenhuma → exit 2 (uso), sem environment' $r 0 @('CODE=2', 'saiu 2 \(uso ou cenário malformado\) em cen a', '"environment": null')

New-Item -ItemType Directory -Force $tmp | Out-Null
# ======================= v3.63.0 · portão do QA por marcos, causa com dono, controle e prova guardada =======================
# O passo do portão (gate.ps1) com as funções do run.ps1 simuladas, num projeto git de verdade (a árvore de produção é do git).
$pg = Join-Path $tmp 'v3630-gate'
Put $pg '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pg '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 T-001 | a | 1 | dev | — | — | — | SC-1 |`n"
Put $pg '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9" } }, "quality": { "toolingPaths": ["tools/**"] } }'
Put $pg '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $pg 'src/a.ts' "export const a = 1`n"; Put $pg 'tools/p.mjs' "x`n"
$ErrorActionPreference = 'Continue'; & git -C $pg init -q 2>$null; Put $pg '.gitignore' ".team-project/`n"; & git -C $pg add -A 2>$null; & git -C $pg -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod63 = & $lib63 "Get-ProductionTree '$pg'"
$scn63 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$pg')"
$r = & $g63 $pg
Check 'v3.63.0 portão sem medição: o operator mede a qualidade e o aceite com -Resume' $r 0 @('medir \(operator.*qualidade: sem medição · aceite: sem medição', 'accept\.ps1 -Task S1 -Resume')
$qd63 = Join-Path $pg '.team-project/quality/1/S1'; $ad63 = Join-Path $pg '.team-project/accept/1/S1'
Put $qd63 'result.json' (@{ id = 'S1'; at = '2026-11-17 10:00:00'; prod = $prod63; rows = @() } | ConvertTo-Json)
Put $ad63 'result.json' (@{ task = 'S1'; at = '2026-11-17 10:05:00'; prod = $prod63; scenariosHash = $scn63; environment = 'massa base não carregou (exit 7)'; results = @() } | ConvertTo-Json)
$r = & $g63 $pg
Check 'v3.63.0 A: aceite que parou no ambiente não é medição — reparo e repetição com -Resume, sem QA nem Q-S' $r 0 @('reparar o alvo e repetir o aceite', 'target\.ps1 -Target web -Repair e, pronto, .*accept\.ps1 -Task S1 -Resume', '^(?![\s\S]*team:quality-assurance)', '^(?![\s\S]*abrir Q-S)')
Put $ad63 'result.json' (@{ task = 'S1'; at = '2026-11-17 10:20:00'; prod = $prod63; scenariosHash = $scn63; environment = 'massa base não carregou (exit 7)'; results = @() } | ConvertTo-Json)
$r = & $g63 $pg
Check 'v3.63.0 A: a 2ª falha de ambiente seguida vai ao Arquiteto (degrau 1, porta única v3.70.0), uma linha no run-log, sem QA' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — /arc question \(instância nova\) — [^\r\n]*o aceite do portão do sprint 1 parou no ambiente pela 2ª vez seguida', 'RUNLOG: S1 \| portão: o aceite parou no ambiente', '^(?![\s\S]*team:quality-assurance)')
Put $ad63 'result.json' (@{ task = 'S1'; at = '2026-11-17 10:30:00'; prod = $prod63; scenariosHash = $scn63; configuration = 'APK sem a depuração da WebView'; environment = 'CONFIGURAÇÃO DO ALVO: x'; results = @() } | ConvertTo-Json)
$r = & $g63 $pg
Check 'v3.63.0 A: configuração do alvo vai ao Arquiteto (degrau 1, v3.70.0; sobe só como -Type configuration)' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — [^\r\n]*\(configuração do alvo\)', 'team:architect')
Put $ad63 'result.json' (@{ task = 'S1'; at = '2026-11-17 10:40:00'; prod = $prod63; scenariosHash = $scn63; environment = $null; passed = 1; total = 1; results = @(@{ id = 'SC-1'; status = 'PASSOU'; shot = '' }) } | ConvertTo-Json -Depth 4)
Put $ad63 'shots/SC-1-final.png' 'png'; Put $ad63 'run.log' 'log bruto'
$r = & $g63 $pg
$gj63 = [System.IO.File]::ReadAllText((Join-Path $pg '.team-project/sprints/1/gate.json'), $utf8) -replace '\s+', ' '
$pf63 = (@(Get-ChildItem (Join-Path $pg '.team-project/sprints/1/proof') -Recurse -File | ForEach-Object { $_.Name }) | Sort-Object) -join ','
Check 'v3.63.0 H: rodada 1 — a prova (resultado e captura, sem o log bruto) vai a proof/S1/round-1 e o QA a lê de lá; gate.json com a rodada e as bases' @{ Code = $r.Code; Out = "$($r.Out)`nGJ=$gj63`nPF=$pf63" } 0 @('julgar \(QA, rodada 1', 'proof/S1/round-1/quality/result\.md e \.team-project/sprints/1/proof/S1/round-1/accept/result\.md', 'Cause code\|design\|scenario\|screen\|requirement\|environment', 'GJ=.*"round": 1.*"judged".*"prod": "prod:', 'PF=result\.json,result\.json,SC-1-final\.png')
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado — 2026-11-17`n`n## Frentes`n| Front | State | Round | Proof |`n|---|---|---|---|`n| functional | pass | 1 | x |`n| review | fail | 1 | x |`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | critério ambíguo | x | requirement | PO | open |`n| S1-F2 | T-001 | título corta na fonte grande | x | screen | UX | open |`n| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | open |`n"
$r = & $g63 $pg
Check 'v3.63.0 F: requisito primeiro — o PO decide (STAKEHOLDER: para o que for do stakeholder) e grava a resolução' $r 0 @('requisito: S1-F1 → /po', 'team:product-owner', 'STAKEHOLDER: <a pergunta e as opções>', 'gate/<ID>\.md com a linha \*\*Resolution:\*\* done\|code\|debt', '^(?![\s\S]*abrir Q-S)')
Put $pg '.team-project/sprints/1/gate/S1-F1.md' "**Resolution:** done — critério esclarecido`n"
$r = & $g63 $pg
Check 'v3.63.0 F: depois do PO, a tela vai ao UX (a especificação ganha o caso)' $r 0 @('tela: S1-F2 → /ux', 'team:user-experience', 'Acrescente o caso que faltou')
Put $pg '.team-project/sprints/1/gate/S1-F2.md' "**Resolution:** code — precisa mudar o layout`n"
$r = & $g63 $pg
Check 'v3.63.0 F: o código (e a tela que o UX resolveu como code) vira uma Q-S que cita os IDs' $r 0 @('abrir Q-S1 — correção do portão: S1-F2, S1-F3 \(causa code\)', 'com os IDs S1-F2, S1-F3 na coluna Task')
Edit-File (Join-Path $pg '.team-project/sprints/1/sprint-backlog.md') "| SC-1 |`n" ("| SC-1 |`n`n## Correção do portão — sprint 1`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 Q-S1 | corrige S1-F2 e S1-F3 | 1 | dev | — | — | — | SC-1 |`n")
Put $pg 'tools/p.mjs' "y`n"
$prod63b = & $lib63 "Get-ProductionTree '$pg'"
Check 'v3.63.0 C: mudar só quality.toolingPaths não muda a árvore de produção (o julgamento de código não vence)' @{ Code = 0; Out = "A=$prod63 B=$prod63b" } 0 @("A=$([regex]::Escape($prod63)) B=$([regex]::Escape($prod63))$")
$r = & $g63 $pg
Check 'v3.63.0 D: Q-S fechada sem mudar produção — rodada 2 focada: nenhuma frente de código a julgar, só os achados abertos' $r 0 @('revisar o veredito \(QA, instância nova, rodada 2 focada\)', 'frentes a julgar: nenhuma \(só os achados\) · ficam como estavam: functional, measured, review, security · achados abertos: S1-F1, S1-F2, S1-F3', 'proof/S1/round-2/')
Put $pg 'src/a.ts' "export const a = 2`n"
$r = & $g63 $pg
Check 'v3.63.0 C/D: código de produção mudou — mede de novo a qualidade e o aceite (este com -Resume)' $r 0 @('medir .*qualidade: o código de produção mudou · aceite: o código de produção mudou', 'Revisão final: medindo de novo só o que a correção mudou')

# ---------- v3.65.8 · a medição do portão que já roda não é medida de novo, nem vira pergunta ao stakeholder ----------
# Garden S6 (21/11, 19:18 → 19:32): o quality.ps1 rodava, o next mandava medir outra vez, a sonda dizia "terminou" e a sessão,
# sem caminho que a G20 aceitasse, perguntou ao stakeholder se esperava. Estado de processo tem resposta do next.
$keep658 = @{}; foreach ($f in '.next-verdict', '.ask-route') { $fp = Join-Path $pg ".team-project/$f"; $keep658[$f] = if (Test-Path -LiteralPath $fp) { [System.IO.File]::ReadAllText($fp, $utf8) } else { $null } }
$gjKeep658 = [System.IO.File]::ReadAllText((Join-Path $pg '.team-project/sprints/1/gate.json'), $utf8)
$run658 = Join-Path $checks 'run.ps1'; $nvP658 = Join-Path $pg '.team-project/.next-verdict'; $arP658 = Join-Path $pg '.team-project/.ask-route'
$wait658 = { $ErrorActionPreference = 'Continue'; $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $run658 wait -Root $pg 2>&1 | ForEach-Object { "$_" }) -join ' '; "WAIT=$LASTEXITCODE $o" }
$nv658 = { if (Test-Path -LiteralPath $nvP658) { 'NV=' + [System.IO.File]::ReadAllText($nvP658, $utf8) } else { 'NV=nenhum' } }
$sl658 = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 120' -PassThru -WindowStyle Hidden
Start-Sleep 2
$ql658 = Join-Path $qd63 'quality.lock'
$lock658 = { param([int]$AgoMin) [System.IO.File]::WriteAllText($ql658, ([ordered]@{ pid = $sl658.Id; started = $sl658.StartTime.ToString('o'); at = (Get-Date).AddMinutes(-$AgoMin).ToString('yyyy-MM-dd HH:mm:ss') } | ConvertTo-Json -Compress), $utf8) }
& $lock658 1
$r = & $g63 $pg
Check 'v3.65.8: a medição de qualidade do portão já roda → esperar com o watcher; sem operator, sem formulário; a G20 libera (esperar) e a sonda diz vivo' @{ Code = $r.Code; Out = "$($r.Out)`n$(& $nv658)`n$(& $wait658)" } 3 @('PRÓXIMA AÇÃO: esperar — a medição do portão do sprint 1 já roda: quality \(pid', 'WATCHER-LINE', 'sem precisar de você', 'NV=.*"acao":"esperar".*"task":"S1"', 'WAIT=3 wait: vivo — S1 · quality \(pid', '^(?![\s\S]*Agent: team:operator)', '^(?![\s\S]*formulário ao stakeholder)')
$qo658 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $checks 'quality.ps1') -Id S1 -Root $pg 2>&1 | Out-String
Check 'v3.65.8: o quality.ps1 com a medição viva recusa a segunda (exit 5, "em uso por") e não apaga a trava dela' @{ Code = $LASTEXITCODE; Out = "$qo658`nLOCK=$(Test-Path -LiteralPath $ql658)" } 5 @('quality S1: já roda — em uso por quality \(pid', 'LOCK=True')
& $lock658 20
foreach ($f in @(Get-ChildItem -LiteralPath $qd63 -File)) { $f.LastWriteTime = (Get-Date).AddMinutes(-30) }
$r = & $g63 $pg
$gs658 = [System.IO.File]::ReadAllText((Join-Path $pg '.team-project/sprints/1/gate.json'), $utf8) -replace '\s+', ' '
Check 'v3.65.8: POSSÍVEL TRAVAMENTO da medição, 1ª vez → encerrar (quality.ps1 -Kill) e retomar sozinho, sem formulário (regra 5)' @{ Code = $r.Code; Out = "$($r.Out)`nGJ=$gs658" } 0 @('PRÓXIMA AÇÃO: encerrar e retomar — POSSÍVEL TRAVAMENTO na medição do portão do sprint 1', 'quality\.ps1 -Id S1 -Kill', 'RUNLOG: S1 \| portão: POSSÍVEL TRAVAMENTO', 'GJ=.*"stall": 1', '^(?![\s\S]*formulário ao stakeholder)', '^(?![\s\S]*Agent: team:operator)')
$r = & $g63 $pg
Check 'v3.65.8: POSSÍVEL TRAVAMENTO de novo → a rota travamento retida para o Arquiteto (degrau 1, v3.70.0), com a decisão "esperar" gravada' @{ Code = $r.Code; Out = "$($r.Out)`n$(& $nv658)`nAR=$(if (Test-Path -LiteralPath $arP658) { [System.IO.File]::ReadAllText($arP658, $utf8) })" } 3 @('PRÓXIMA AÇÃO: degrau 1 — [^\r\n]*a medição do portão do sprint 1 travou de novo', 'AR=.*"rota":"travamento".*"ready":false,"waitsFor":"ladder"', 'NV=.*"acao":"esperar"')
$ko658 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $checks 'quality.ps1') -Id S1 -Kill -Root $pg 2>&1 | Out-String
Start-Sleep 1
Check 'v3.65.8: quality.ps1 -Kill encerra a medição viva e apaga a trava' @{ Code = $LASTEXITCODE; Out = "$ko658`nVIVO=$([bool](Get-Process -Id $sl658.Id -ErrorAction SilentlyContinue)) LOCK=$(Test-Path -LiteralPath $ql658)" } 0 @("quality -Kill S1: medição encerrada \(pid $($sl658.Id)", 'VIVO=False LOCK=False')
$r = & $g63 $pg
Check 'v3.65.8: sem medição viva, o portão volta a medir (o operator); v3.65.9: o quality vai pelo detach.ps1' $r 0 @('medir .*qualidade: o código de produção mudou', 'Agent: team:operator', 'rode-o pelo .*detach\.ps1 -Dir \.team-project/operator/1/S1-quality')
$qKeep658 = [System.IO.File]::ReadAllText((Join-Path $qd63 'result.json'), $utf8)
$qo658 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $checks 'quality.ps1') -Id S1 -Root $pg 2>&1 | Out-String
Check 'v3.65.8: a medição que termina solta a própria trava' @{ Code = $LASTEXITCODE; Out = "$qo658`nLOCK=$(Test-Path -LiteralPath $ql658)" } 0 @('quality S1 · ', 'LOCK=False')
[System.IO.File]::WriteAllText((Join-Path $qd63 'result.json'), $qKeep658, $utf8)

# Contrato (v3.65.8): para cada comando do plugin em voo no portão, o next não dispara o operator por cima dele nem abre
# formulário na primeira vez — grava "esperar", que a G20 aceita (run-guard-tests, G20 v3.53.5). Comando novo do portão que
# rode longo entra nesta tabela.
$vd658 = Join-Path $pg '.team-project/verify/1/S1'; New-Item -ItemType Directory -Force $vd658 | Out-Null
$inflight658 = @(
    @{ Name = 'verify do sprint (verify.lock)'; Path = (Join-Path $vd658 'verify.lock'); Body = { param($pp) [ordered]@{ pid = $pp.Id; started = $pp.StartTime.ToString('o'); mode = 'full'; at = (Get-Date).AddMinutes(-1).ToString('yyyy-MM-dd HH:mm:ss') } } },
    @{ Name = 'accept do sprint (.target-lock)'; Path = (Join-Path $pg '.team-project/.target-lock'); Body = { param($pp) [ordered]@{ target = 'web'; owner = 'accept S1'; pid = $pp.Id; desde = (Get-Date).AddMinutes(-1).ToString('yyyy-MM-dd HH:mm:ss') } } },
    @{ Name = 'quality do sprint (quality.lock)'; Path = $ql658; Body = { param($pp) [ordered]@{ pid = $pp.Id; started = $pp.StartTime.ToString('o'); at = (Get-Date).AddMinutes(-1).ToString('yyyy-MM-dd HH:mm:ss') } } }
)
foreach ($c658 in $inflight658) {
    # A linha de comando cita accept.ps1: o dono da trava do alvo precisa parecer script do plugin (Test-TargetLockOwnerProcess);
    # processo estranho com o alvo vai ao stakeholder de propósito (v3.63.1).
    $pp658 = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 60; # \fake\accept.ps1' -PassThru -WindowStyle Hidden
    Start-Sleep 2
    [System.IO.File]::WriteAllText($c658.Path, ((& $c658.Body $pp658) | ConvertTo-Json -Compress), $utf8)
    Remove-Item -LiteralPath $nvP658, $arP658 -Force -ErrorAction SilentlyContinue
    $r = & $g63 $pg
    Check "v3.65.8 contrato: $($c658.Name) em voo → esperar, sem operator por cima e sem formulário" @{ Code = $r.Code; Out = "$($r.Out)`n$(& $nv658)" } 3 @('PRÓXIMA AÇÃO: esperar', 'NV=.*"acao":"esperar"', '^(?![\s\S]*Agent: team:operator)', '^(?![\s\S]*formulário ao stakeholder)')
    Stop-Process -Id $pp658.Id -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $c658.Path -Force -ErrorAction SilentlyContinue
}
Stop-Process -Id $sl658.Id -Force -ErrorAction SilentlyContinue
foreach ($f in $keep658.Keys) { $fp = Join-Path $pg ".team-project/$f"; if ($null -ne $keep658[$f]) { [System.IO.File]::WriteAllText($fp, $keep658[$f], $utf8) } else { Remove-Item -LiteralPath $fp -Force -ErrorAction SilentlyContinue } }
[System.IO.File]::WriteAllText((Join-Path $pg '.team-project/sprints/1/gate.json'), $gjKeep658, $utf8)
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F9 | T-001 | x | x | bug | ? | open |`n"
$prod63c = & $lib63 "Get-ProductionTree '$pg'"
Put $qd63 'result.json' (@{ id = 'S1'; at = '2026-11-17 12:00:00'; prod = $prod63c; rows = @() } | ConvertTo-Json)
Put $ad63 'result.json' (@{ task = 'S1'; at = '2026-11-17 12:05:00'; prod = $prod63c; scenariosHash = $scn63; environment = $null; passed = 1; total = 1; results = @(@{ id = 'SC-1'; status = 'PASSOU' }) } | ConvertTo-Json -Depth 4)
$r = & $g63 $pg
Check 'v3.63.0 E: causa fora da lista → o QA só classifica (sem causa não há dono)' $r 0 @('o QA classifica S1-F9 \(\?bug\)', 'Dê a cada um UMA causa')
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n| # | Task | Achado | Onde | Volta para | Estado |`n|---|---|---|---|---|---|`n| 1 | T-001 | x | y | dev | aberto |`n"
$r = & $g63 $pg
Check 'v3.63.0 E: validation.md no formato antigo (sem a tabela com Cause) → o caminho de antes (Q-S pelos "Volta para: dev")' $r 0 @('abrir Q-S1b — correção do portão .*formato anterior à v3.63.0', "achados 'Volta para: dev'")
# ----- v3.64.0 · item 8: o portão preso no formato antigo (sprint 6 do projeto piloto, 18/11) -----
$dg64 = Join-Path $pg '.team-project/operator/1/S1-alvo/diagnostico.md'
Put $pg '.team-project/operator/1/S1-alvo/diagnostico.md' "Veredito: PLANO`nCenário: SC-1`nMotivo: valor errado`n"
$r = & $g63 $pg
Check 'v3.64.0 item 8 C/A: diagnóstico mais novo que o validation.md antigo → rodada focada no formato novo, com Cause na coluna e a conversão dos achados antigos abertos' $r 0 @('revisar o veredito .*o diagnóstico do aceite é mais novo que o validation\.md', '\| ID \| Task \| Achado \| Onde \| Cause \| Owner \| State \| Fecha com \| Evidência \|', 'Fecha com: em cada achado environment', 'não dentro do ID', 'formato anterior à v3\.63\.0 .*reescreva nessa tabela CADA achado antigo ainda aberto', '^(?![\s\S]*abrir Q-S)')
Remove-Item -LiteralPath $dg64 -Force
$sb64 = Join-Path $pg '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb64 "| $ok63 Q-S1 | corrige S1-F2 e S1-F3 | 1 | dev | — | — | — | SC-1 |`n" ("| $ok63 Q-S1 | corrige S1-F2 e S1-F3 | 1 | dev | — | — | — | SC-1 |`n| $([char]::ConvertFromUtf32(0x1F534)) Q-S1b | corrige a rodada 2 | 1 | dev | — | ``plan/Q-S1b.md`` | — | SC-1 |`n")
Put $pg '.team-project/sprints/1/plan/Q-S1b.md' "# Plano — Q-S1b`n`n**Corrige:** Q-S1`n"
Put $pg '.team-project/sprints/1/kanban.md' "# K`n`n### Bloqueios e riscos abertos`n`n| # | Task / História | Natureza | Degrau | Quem destrava | Desde |`n|---|---|---|---|---|---|`n| 1 | Q-S1b | ambiente: suíte caiu com a máquina ocupada | stakeholder | stakeholder | 2026-11-18 |`n"
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n| # | Task | Achado | Onde | Volta para | Estado |`n|---|---|---|---|---|---|`n| 1 | T-001 | x | y | dev | aberto |`n"
$r = & $g63 $pg
Check 'v3.64.0 item 8 B: formato antigo com uma correção aberta (Q-S1b 🔴) → os achados vão para ela e o Arquiteto emenda o plano; nenhuma Q-S nova' $r 0 @("incluir os achados 'Volta para: dev' do validation\.md na Q-S1b", 'não abra outra Q-S1', 'emende o plano \.team-project/sprints/1/plan/Q-S1b\.md', 'plan\.ps1 -Plan', 'está 🔴 \(ambiente: suíte caiu com a máquina ocupada\)', '^(?![\s\S]*abrir Q-S1c)')
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F5 | T-001 | R`$0.00 em vez de 0,00 | vendas | code | dev | open |`n"
$r = & $g63 $pg
Check 'v3.64.0 item 8 B: achado code sem Q-S que o cite, com a Q-S1b aberta → incluir na Q-S1b (não abrir Q-S1c)' $r 0 @('incluir S1-F5 \(causa code\) na Q-S1b', 'os IDs S1-F5 na coluna Task da linha da Q-S1b', '^(?![\s\S]*abrir Q-S1c)')
Edit-File $sb64 '| corrige a rodada 2 |' '| corrige a rodada 2 e S1-F5 |'
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F5 | T-001 | R`$0.00 em vez de 0,00 | vendas | code | dev | open |`n"
$r = & $g63 $pg
Check 'v3.64.0 item 8 B: o achado já está na Q-S1b, que está 🔴 → a rota do bloqueio dela (exit 0), nunca "esperar" (exit 3)' $r 0 @('destravar Q-S1b \(🔴\) pelo dono da causa — Arquiteto.*Q-S1b \(sem causa gravada\): ambiente: suíte caiu com a máquina ocupada', 'team:architect', 'Não abra outra Q-S1', '^(?![\s\S]*formulário ao stakeholder)', '^(?![\s\S]*PRÓXIMA AÇÃO: esperar)')
# v3.64.1 (sprint 6 do projeto piloto, 18/11): a Q-S6e em 🔴 pelo Karma, o código parcial dela na árvore e o portão mediu de novo.
(Get-Item -LiteralPath (Join-Path $qd63 'result.json')).LastWriteTime = (Get-Date).AddMinutes(10)
$r = & $g63 $pg
Check 'v3.64.1: medição mais nova que o veredito com a Q-S1b 🔴 → a rota do bloqueio dela antes da rodada focada (o QA não julga código de correção parada)' $r 0 @('destravar Q-S1b \(🔴\)', '^(?![\s\S]*revisar o veredito)', '^(?![\s\S]*team:quality-assurance)')
Put $pg 'src/a.ts' "export const a = 3`n"
$r = & $g63 $pg
$ar641 = $(try { (Get-Content -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.64.1 · v3.68.2: produção mudou com a Q-S1b 🔴 → sem medir (nenhum operator, quality nem accept); levada 2 vezes ao Arquiteto e ainda parada → degrau 1, com a rota EM ESPERA (nunca ambiente por palavra)' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar641" } 0 @('destravar Q-S1b \(🔴\) — degrau 1: PO \+ Arquiteto.*a medição do portão do sprint espera', 'Q-S1b \(sem causa gravada\): ambiente: suíte caiu com a máquina ocupada', 'mark\.ps1 -Task <ID> -To build', 'impasse\.ps1 ladder -Summary', 'rota=.*"rota":"bloqueio".*"ready":false.*"waitsFor":"ladder"', '^(?![\s\S]*"rota":"ambiente")', '^(?![\s\S]*team:operator)', '^(?![\s\S]*accept\.ps1 -Task S1 -Resume)', '^(?![\s\S]*quality\.ps1)')
Edit-File $sb64 "| $ok63 T-001 | a |" "| $([char]::ConvertFromUtf32(0x1F534)) T-001 | a |"
Edit-File $sb64 "| $([char]::ConvertFromUtf32(0x1F534)) Q-S1b |" "| $ok63 Q-S1b |"
$r = & $g63 $pg
Check 'v3.64.1 · v3.68.2: Task original em 🔴 (sem correção parada) também segura a medição; sem causa gravada → triagem do Arquiteto' $r 0 @('destravar T-001 \(🔴\) pelo dono da causa — Arquiteto.*a medição do portão do sprint espera', 'T-001 \(sem causa gravada\): motivo não registrado', '^(?![\s\S]*team:operator)')
# v3.68.2 (F2 · F11, garden S8 05/12 14:24): cada Task em 🔴 vai ao dono da causa (mark.ps1 -Cause, matriz §1c).
$kb682 = '.team-project/sprints/1/kanban.md'
$kbH682 = "# K`n`n### Bloqueios e riscos abertos`n`n| # | Task / História | Natureza | Degrau | Quem destrava | Desde |`n|---|---|---|---|---|---|`n"
Put $pg $kb682 ($kbH682 + "| 1 | T-001 | a suíte andava e chegou ao teto de 40 min | Arquiteto desde 2026-12-05 · causa ceiling · v3.68.2 | Arquiteto | 2026-12-05 |`n")
Remove-Item -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Force -ErrorAction SilentlyContinue
$r = & $g63 $pg
Check 'v3.68.2 F2: Task em 🔴 com causa ceiling → o Arquiteto (dono da causa), sem formulário e sem rota ao stakeholder' @{ Code = $r.Code; Out = $r.Out + "`nAR=$(Test-Path -LiteralPath (Join-Path $pg '.team-project/.ask-route'))" } 0 @('destravar T-001 \(🔴\) pelo dono da causa — Arquiteto', 'T-001 \(causa ceiling\): a suíte andava', 'team:architect', 'a causa é do time, não precisa de você', '-Cause outside', 'AR=False', '^(?![\s\S]*formulário ao stakeholder)')
$null = & $g63 $pg
$r = & $g63 $pg
$ar682 = $(try { (Get-Content -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.68.2 F2: levada 2 vezes ao dono e ainda em 🔴 → degrau 1 (PO + Arquiteto), rota em espera; causa do time só sobe como risco aceito' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar682" } 0 @('destravar T-001 \(🔴\) — degrau 1: PO \+ Arquiteto', 'impasse\.ps1 ladder -Summary', '-Type accepted-risk', 'sem formulário ainda \(a G24 recusa\)', 'rota=.*"rota":"bloqueio".*"ready":false.*"waitsFor":"ladder"')
$r = Invoke-Check 'impasse.ps1' @('ladder', '-Summary', 'decisão do PO/stakeholder: provar só pelo teste de página', '-Root', $pg)
Check 'v3.68.2 F11: o degrau 1 não sobe causa do time sem um tipo que sobe — recusado, com o dono e o accepted-risk' $r 2 @('causa do time, que não sobe ao\s+stakeholder', 'T-001:\s+causa\s+ceiling\s+→\s+Arquiteto', '-Type\s+accepted-risk\s+-Detail')
$r = Invoke-Check 'impasse.ps1' @('ladder', '-Summary', 'o prazo não cabe sem mudar a configuração', '-Type', 'accepted-risk', '-Detail', 'a suíte completa fica sem rodar neste sprint', '-Root', $pg)
$ar682b = $(try { (Get-Content -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.68.2 F11: com -Type accepted-risk e o que muda para o usuário, a rota passa a ready com o tipo novo' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar682b" } 0 @('passou a ready', 'rota=.*"rota":"accepted-risk".*"ready":true', '"rotaAntes":"bloqueio"')
$r = & $g63 $pg
Check 'v3.68.2: rota pronta → o formulário ao stakeholder, com a conclusão do degrau 1' $r 0 @('formulário ao stakeholder — T-001 \(🔴\): o degrau 1 concluiu', 'mark\.ps1 -Task <ID> -To build -Reopen resume')
Remove-Item -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Force -ErrorAction SilentlyContinue
Put $pg $kb682 ($kbH682 + "| 1 | T-001 | prova no alvo: o emulador não volta com o reparo | escalado ao stakeholder em 2026-12-05 · causa environment · v3.68.2 | stakeholder | 2026-12-05 |`n")
$r = & $g63 $pg
$ar682c = $(try { (Get-Content -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.70.0 (era v3.68.2 F2): causa environment (o reparo não resolveu) → degrau 1 com o Arquiteto, a rota em espera do ladder (porta única)' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar682c" } 0 @('destravar T-001 \(🔴\) — degrau 1', 'causa environment', 'rota=.*"ready":false.*"waitsFor":"ladder"', '^(?![\s\S]*PRÓXIMA AÇÃO: formulário)')
Remove-Item -LiteralPath (Join-Path $pg '.team-project/.ask-route') -Force -ErrorAction SilentlyContinue
Edit-File $sb64 "| $([char]::ConvertFromUtf32(0x1F534)) T-001 | a |" "| $ok63 T-001 | a |"
Edit-File $sb64 "| $ok63 Q-S1b |" "| $([char]::ConvertFromUtf32(0x1F534)) Q-S1b |"
Put $pg 'src/a.ts' "export const a = 2`n"
Edit-File $sb64 "| corrige a rodada 2 e S1-F5 | 1 | dev | — | ``plan/Q-S1b.md`` | — | SC-1 |`n" "| corrige a rodada 2 e S1-F5 | 1 | dev | — | ``plan/Q-S1b.md`` | — | SC-1 |`n| $([char]::ConvertFromUtf32(0x2B1C)) Q-S1c | substitui a Q-S1b | 1 | dev | — | ``plan/Q-S1c.md`` | — | SC-1 |`n"
Put $pg '.team-project/sprints/1/plan/Q-S1c.md' "# Plano — Q-S1c`n`n**Corrige:** Q-S1b`n"
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F5 | T-001 | R`$0.00 em vez de 0,00 | vendas | code | dev | open |`n"
$r = & $g63 $pg
Check 'v3.64.0 item 8 B: a Q-S1c declara **Corrige:** Q-S1b → a Q-S1b conta como substituída; o achado que só ela citava vai à Q-S1c' $r 0 @('a Q-S1b conta como substituída pela Q-S1c', 'incluir S1-F5 \(causa code\) na Q-S1c', '^(?![\s\S]*destravar Q-S1b)')
Remove-Item -LiteralPath (Join-Path $pg '.team-project/sprints/1/kanban.md') -Force
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $ok63 aprovado`n"
$r = & $g63 $pg
Check 'v3.63.0: portão aprovado → o passo volta sem sair (segue a consolidação)' $r 0 @('GATE-RETURNED')
# ----- v3.65.9 · L1: o contador do dono conta disparos, zera com progresso e escala ao Arquiteto antes do stakeholder -----
# Garden S6 (21/11, 19:44): routed 4 para S6-F10/S6-F15 com 2 disparos reais do QA, cada rodada caindo num ponto diferente,
# e o formulário foi direto ao stakeholder. Cada "rodada" aqui: aceite (t), diagnóstico (t+1), resolução (t+2), validation (t+3).
$p659 = Join-Path $tmp 'v3659-gate'
Put $p659 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $p659 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 T-001 | a | 1 | dev | — | — | — | SC-1 |`n"
Put $p659 '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9" } } }'
Put $p659 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $p659 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p659 init -q 2>$null; Put $p659 '.gitignore' ".team-project/`n"; & git -C $p659 add -A 2>$null; & git -C $p659 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod659 = & $lib63 "Get-ProductionTree '$p659'"
$scn659 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$p659')"
Put $p659 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 01:00:00'; prod = $prod659; rows = @() } | ConvertTo-Json)
$s659 = Join-Path $p659 '.team-project/sprints/1'
$round659 = {
    param([int]$K, [string]$Det, [string]$Cause = 'scenario')
    $base = (Get-Date).AddHours(-6).AddMinutes($K * 10); $at = $base.ToString('yyyy-MM-dd HH:mm:ss')
    $ar = Join-Path $p659 '.team-project/accept/1/S1/result.json'
    Put $p659 '.team-project/accept/1/S1/result.json' (@{ task = 'S1'; at = $at; prod = $prod659; scenariosHash = $scn659; environment = $null; passed = 0; total = 1; results = @(@{ id = 'SC-1'; status = 'FALHOU'; detail = $Det; shot = '' }) } | ConvertTo-Json -Depth 4)
    (Get-Item -LiteralPath $ar).LastWriteTime = $base
    $dg = Join-Path $p659 '.team-project/operator/1/S1-alvo/diagnostico.md'
    Put $p659 '.team-project/operator/1/S1-alvo/diagnostico.md' "Veredito: PLANO`n`nCenário: SC-1`nMotivo: elemento ausente`nDono: QA`n"
    (Get-Item -LiteralPath $dg).LastWriteTime = $base.AddMinutes(1)
    if ($K -gt 1) { $gf = Join-Path $s659 'gate/S1-F1.md'; Put $p659 '.team-project/sprints/1/gate/S1-F1.md' "**Resolution:** done — tentativa $($K - 1) no .scn`n"; (Get-Item -LiteralPath $gf).LastWriteTime = $base.AddMinutes(2) }
    $gp = Join-Path $s659 'gate.json'
    $gj = if (Test-Path -LiteralPath $gp) { [System.IO.File]::ReadAllText($gp, $utf8) | ConvertFrom-Json } else { [pscustomobject]@{ round = 0; judged = [pscustomobject]@{ prod = $prod659; scn = $scn659; accept = ''; quality = '2026-11-21 01:00:00'; qs = '' }; proof = 0 } }
    $gj.round = $K; $gj.proof = $K; $gj.judged.accept = $at
    [System.IO.File]::WriteAllText($gp, ($gj | ConvertTo-Json -Depth 6), $utf8)
    $vp = Join-Path $s659 'validation.md'
    Put $p659 '.team-project/sprints/1/validation.md' ("# V`n" + (@(1..$K) | ForEach-Object { "**Veredito (rodada $_):** $fail63 reprovado`n" }) + "`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | SC-1 não acha o botão | SC-1 | $Cause | QA | open |`n")
    (Get-Item -LiteralPath $vp).LastWriteTime = $base.AddMinutes(3)
}
$rt659 = { $j = [System.IO.File]::ReadAllText((Join-Path $s659 'gate.json'), $utf8) | ConvertFrom-Json; "ROUTED=$($j.routed.'S1-F1') ESC=$(if ($j.PSObject.Properties['escalated'] -and $j.escalated.PSObject.Properties['S1-F1']) { 'sim' } else { 'nao' })" }
& $round659 1 "passo 'tap a.b': tag não encontrada: a.b"
$r = & $g63 $p659; $r = & $g63 $p659; $r = & $g63 $p659
Check 'v3.65.9 L1: o next repetido 3 vezes na mesma rodada é UM disparo do QA (routed 1)' @{ Code = $r.Code; Out = "$($r.Out)`n$(& $rt659)" } 0 @('cenário: S1-F1 → /qa', 'ROUTED=1 ESC=nao', '^(?![\s\S]*formulário ao stakeholder)')
& $round659 2 "passo 'tap a.b': tag não encontrada: a.b"
$r = & $g63 $p659
Check 'v3.65.9 L1: a rodada seguinte com a MESMA falha conta o 2º disparo (ainda o QA)' @{ Code = $r.Code; Out = "$($r.Out)`n$(& $rt659)" } 0 @('cenário: S1-F1 → /qa', 'ROUTED=2', '^(?![\s\S]*formulário ao stakeholder)')
& $round659 3 "passo 'tap a.b': tag não encontrada: a.b"
$r = & $g63 $p659; $r2 = & $g63 $p659
Check 'v3.65.9 L1: 3ª rodada na mesma falha → Arquiteto (degrau 1), sem formulário; o next repetido reimprime o Arquiteto' @{ Code = $r.Code; Out = "$($r.Out)`n----`n$($r2.Out)`n$(& $rt659)" } 0 @('S1-F1 \(cenário\) voltou depois de 2 resoluções de /qa → /arc question \(degrau 1', 'Agent: team:architect', 'RUNLOG: S1 \| portão: S1-F1 \(cenário\) voltou', '----[\s\S]*→ /arc question \(degrau 1', 'ROUTED=3 ESC=sim', '^(?![\s\S]*formulário ao stakeholder)')
& $round659 4 "passo 'tap a.b': tag não encontrada: a.b"
$r = & $g63 $p659; $r2 = & $g63 $p659
# v3.65.13 (garden SC-142): depois do Arquiteto vem o PO (degrau 2); o stakeholder só com o que muda o produto.
Check 'v3.65.13: voltou na mesma falha DEPOIS do Arquiteto → PO (degrau 2), sem formulário; o next repetido reimprime o PO' @{ Code = $r.Code; Out = "$($r.Out)`n----`n$($r2.Out)" } 0 @('S1-F1 \(cenário\) sem resolução que se sustente depois de /qa e do Arquiteto → /po \(degrau 2', 'Agent: team:product-owner', 'Escolher entre dois passos de teste, um contorno ou a ferramenta de prova não muda o produto', '\*\*Muda para o usuário:\*\*', 'RUNLOG: S1 \| portão: S1-F1 \(cenário\) voltou depois de /qa e do Arquiteto → PO \(degrau 2\)', '----[\s\S]*→ /po \(degrau 2', '^(?![\s\S]*formulário ao stakeholder)')
$gf659 = Join-Path $s659 'gate/S1-F1.md'
[System.IO.File]::AppendAllText($gf659, "**Stakeholder:** trocar o passo do teste? — **Muda para o usuário:** nada`n", $utf8)
$r = & $g63 $p659
Check 'v3.65.13: a pergunta do PO sem o que muda para o usuário não vira formulário' $r 0 @('^(?![\s\S]*formulário ao stakeholder)')
[System.IO.File]::AppendAllText($gf659, "**Stakeholder:** fixar os filtros no topo da tela? — **Muda para o usuário:** os filtros ficam sempre à vista ao rolar a lista`n", $utf8)
$r = & $g63 $p659
$ar659 = Join-Path $p659 '.team-project/.ask-route'
Check 'v3.65.13: a pergunta do PO com o que muda para o usuário → formulário com ela (degrau 3), sem esperar outra rodada; a rota diz que foi o PO' @{ Code = $r.Code; Out = "$($r.Out)`nAR=$(if (Test-Path -LiteralPath $ar659) { [System.IO.File]::ReadAllText($ar659, $utf8) })" } 0 @('formulário ao stakeholder — a pergunta que o PO subiu \(degrau 3: muda o produto\): S1-F1: fixar os filtros no topo da tela\? \(muda para o usuário: os filtros ficam sempre à vista ao rolar a lista\)', 'AR=.*o PO subiu ao stakeholder')
[System.IO.File]::AppendAllText($gf659, "**Resolution:** done — o stakeholder escolheu deixar a tela como está`n", $utf8)
$r = & $g63 $p659
Check 'v3.65.13: respondida (Resolution depois da pergunta), a pergunta não volta ao formulário' $r 0 @('^(?![\s\S]*formulário ao stakeholder)')
& $round659 5 "passo 'tap a.b': tag não encontrada: a.b"
$r = & $g63 $p659
Check 'v3.65.9 L1 · v3.65.13: voltou na mesma falha DEPOIS do Arquiteto e do PO → aí sim o formulário' $r 0 @('formulário ao stakeholder — S1-F1 \(cenário\) .*da decisão do Arquiteto \(degrau 1\) e da do PO \(degrau 2\)')
& $round659 6 "passo 'tap c.d': tag não encontrada: c.d"
$r = & $g63 $p659
Check 'v3.65.9 L1: a falha mudou de passo (progresso) → a conta volta a 1 e o achado volta ao QA, sem formulário' @{ Code = $r.Code; Out = "$($r.Out)`n$(& $rt659)" } 0 @('cenário: S1-F1 → /qa', 'ROUTED=1 ESC=nao', '^(?![\s\S]*formulário ao stakeholder)')
$gj659 = [System.IO.File]::ReadAllText((Join-Path $s659 'gate.json'), $utf8) | ConvertFrom-Json
Check 'v3.65.13: com a falha nova, o degrau 2 também recomeça' @{ Code = 0; Out = "PO=$(if ($gj659.escalated.PSObject.Properties['S1-F1/po']) { 'sim' } else { 'nao' })" } 0 @('PO=nao')
& $round659 7 "passo 'tap c.d': Position out of bounds" 'executor'
$r = & $g63 $p659
Check 'v3.65.13: causa executor → QA registra a ocorrência de plugin em note.md e contorna no .scn, com os contornos em ordem (estado inicial da tela primeiro) e o PO no lugar do stakeholder' $r 0 @('executor do plugin: S1-F1 → /qa', 'PARA O STAKEHOLDER: .*ferramenta de teste do time, não do app', 'note\.md como ocorrência de plugin', 'volte a tela ao estado inicial antes do passo \(restart; back; tocar em outra aba e voltar\)', 'cita os verbos de standards/scenario-language\.md', '\*\*Para o PO:\*\*', '^(?![\s\S]*formulário ao stakeholder)')

# ----- v3.65.5 · sprint 6 do projeto piloto (21/11): rodadas focadas sem nada mudado e a metade do teste sem dono -----
# S1-F1 (design) resolvido como code, com a parte do .scn ainda não aplicada; S1-F2 (scenario) com um "done" que a rodada
# seguinte desmentiu; S1-F3 (code) com a Q-S1 fechada e já julgada. As resoluções são de antes do validation.md.
$p655 = Join-Path $tmp 'v3655-gate'
Put $p655 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $p655 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 T-001 | a | 1 | dev | — | — | — | SC-1 |`n`n## Correção do portão — sprint 1`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 Q-S1 | corrige S1-F1 e S1-F3 | 1 | dev | — | — | — | SC-1 |`n"
Put $p655 '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9" } } }'
Put $p655 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $p655 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p655 init -q 2>$null; Put $p655 '.gitignore' ".team-project/`n"; & git -C $p655 add -A 2>$null; & git -C $p655 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod655 = & $lib63 "Get-ProductionTree '$p655'"
$scn655 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$p655')"
Put $p655 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 01:00:00'; prod = $prod655; rows = @() } | ConvertTo-Json)
Put $p655 '.team-project/accept/1/S1/result.json' (@{ task = 'S1'; at = '2026-11-21 01:05:00'; prod = $prod655; scenariosHash = $scn655; environment = $null; passed = 1; total = 1; results = @(@{ id = 'SC-1'; status = 'PASSOU' }) } | ConvertTo-Json -Depth 4)
$gj655 = { param($qs) Put $p655 '.team-project/sprints/1/gate.json' (([ordered]@{ round = 2; judged = [ordered]@{ prod = $prod655; scn = $scn655; accept = '2026-11-21 01:05:00'; quality = '2026-11-21 01:00:00'; qs = $qs }; env = [ordered]@{ attempts = 0; at = ''; asked = ''; sent = 0; sentAt = '' }; proof = 2; routed = [ordered]@{ 'S1-F1' = 1; 'S1-F2' = 1 } }) | ConvertTo-Json -Depth 5) }
& $gj655 'Q-S1'
$g655 = Join-Path $p655 '.team-project/sprints/1/gate'
Put $p655 '.team-project/sprints/1/gate/S1-F1.md' "**Resolution:** code — o app ganha o id manutencao.menu.x; o QA troca no SC-1 o toque por manutencao.menu.x`n"
Put $p655 '.team-project/sprints/1/gate/S1-F2.md' "**Resolution:** done — open da rota repetido com wait 3`n"
foreach ($f655 in 'S1-F1', 'S1-F2') { (Get-Item -LiteralPath (Join-Path $g655 "$f655.md")).LastWriteTime = (Get-Date).AddHours(-2) }
$v655 = "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | id do menu não existe | SC-1 | design | Arquiteto | open |`n| S1-F2 | T-001 | app volta na aba errada | SC-1 | scenario | QA | open |`n| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | open |`n`n**Veredito (rodada 2):** $fail63 reprovado`n"
Put $p655 '.team-project/sprints/1/validation.md' $v655
$r = & $g63 $p655
Check 'v3.65.5: "done" que a rodada seguinte desmentiu não segura o achado — volta ao QA com a resolução anterior no prompt' $r 0 @('cenário: S1-F2 → /qa', 'a resolução anterior \(done: open da rota repetido com wait 3\) não se sustentou', '^(?![\s\S]*S1-F1 → /arc)', '^(?![\s\S]*revisar o veredito)')
Put $p655 '.team-project/sprints/1/gate/S1-F2.md' "**Resolution:** done — navegação pela aba Estufa em vez do open`n"
$r = & $g63 $p655
Check 'v3.65.5: resolução code com a parte do .scn não aplicada e a Q-S1 fechada → o QA aplica a metade do teste antes da rodada nova' $r 0 @('aplicar a parte do \.scn de S1-F1 → /qa', 'o app já mudou na Q-S1', 'o QA troca no SC-1', '\*\*Scenario applied:\*\*', '^(?![\s\S]*revisar o veredito)', '^(?![\s\S]*abrir Q-S1b)')
$sp655 = & $lib63 "`$x = Get-FindingScenarioPart '$(Join-Path $p655 '.team-project/sprints/1')' 'S1-F3'; 'need=' + `$x.need"
Put $p655 '.team-project/sprints/1/gate/S1-F1.md' "**Resolution:** code — o app ganha o id manutencao.menu.x; o QA troca no SC-1 o toque por manutencao.menu.x`n**Scenario applied:** 2026-11-21 — SC-1 toca manutencao.menu.x`n"
$r = & $g63 $p655
Check 'v3.65.5: code puro com a Q-S1 fechada e já julgada (gate.json judged.qs) → correção nova; o achado com a parte do .scn recém-aplicada segue com a Q-S1' @{ Code = $r.Code; Out = "$($r.Out)`n$sp655" } 0 @('abrir Q-S1b — correção do portão: S1-F3 \(causa code\)', '^(?![\s\S]*abrir Q-S1b — correção do portão: S1-F1)', '^(?![\s\S]*revisar o veredito)', 'need=False')
Edit-File (Join-Path $p655 '.team-project/sprints/1/sprint-backlog.md') '| corrige S1-F1 e S1-F3 |' '| corrige S1-F1 |'
Edit-File (Join-Path $p655 '.team-project/sprints/1/validation.md') '| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | open |' '| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | fixed |'
foreach ($f655 in 'S1-F1', 'S1-F2') { (Get-Item -LiteralPath (Join-Path $g655 "$f655.md")).LastWriteTime = (Get-Date).AddHours(-2) }
Edit-File (Join-Path $p655 '.team-project/sprints/1/validation.md') '| S1-F2 | T-001 | app volta na aba errada | SC-1 | scenario | QA | open |' '| S1-F2 | T-001 | app volta na aba errada | SC-1 | scenario | QA | fixed |'
$r = & $g63 $p655
Check 'v3.65.5: code com o .scn já aplicado e a rodada seguinte mantendo o achado aberto → volta ao dono (Arquiteto), sem rodada nova' $r 0 @('desenho: S1-F1 → /arc question', 'a resolução anterior \(code: .*\) não se sustentou', '^(?![\s\S]*revisar o veredito)')
# A Q-S fechada só é novidade uma vez: fora de judged.qs → rodada focada; dentro → nada novo (antes, toda chamada abria rodada).
Put $p655 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | open |`n"
Edit-File (Join-Path $p655 '.team-project/sprints/1/sprint-backlog.md') '| corrige S1-F1 |' '| corrige S1-F3 |'
& $gj655 ''
$r = & $g63 $p655
Check 'v3.65.5: Q-S1 fechada que nenhuma rodada julgou (fora de judged.qs) → rodada focada, e a rodada grava a Q-S1 em judged.qs' @{ Code = $r.Code; Out = $r.Out + "`nGJ=" + ([System.IO.File]::ReadAllText((Join-Path $p655 '.team-project/sprints/1/gate.json'), $utf8) -replace '\s+', ' ') } 0 @('revisar o veredito .*Q-S fechada', 'GJ=.*"qs": "Q-S1"')
$r = & $g63 $p655
Check 'v3.65.5: a mesma Q-S1, agora em judged.qs, não abre outra rodada (o achado code aberto pede correção nova)' $r 0 @('abrir Q-S1b — correção do portão: S1-F3', '^(?![\s\S]*revisar o veredito)')
# gate.json anterior à v3.65.5 (sem judged.qs): vale o delivery/<Q-S>.md mais velho que o validation.md.
$gjOld = [System.IO.File]::ReadAllText((Join-Path $p655 '.team-project/sprints/1/gate.json'), $utf8) -replace ',\s*"qs":\s*"[^"]*"', ''
Put $p655 '.team-project/sprints/1/gate.json' $gjOld
Put $p655 '.team-project/sprints/1/delivery/Q-S1.md' "# Entrega Q-S1`n"
(Get-Item -LiteralPath (Join-Path $p655 '.team-project/sprints/1/delivery/Q-S1.md')).LastWriteTime = (Get-Date).AddHours(-3)
$r = & $g63 $p655
Check 'v3.65.5: gate.json sem judged.qs e delivery da Q-S1 mais velho que o validation.md → a Q-S1 conta como julgada' $r 0 @('abrir Q-S1b — correção do portão: S1-F3', '^(?![\s\S]*revisar o veredito)')
# v3.67.1 (note.md item 32; garden S7, rodadas 4 a 6): ⚠️ sem achado aberto e com a prova já julgada → confirmação do PO, nunca
# outra rodada do QA; prova nova ou ❌ seguem para a rodada.
$warn671 = [string][char]0x26A0 + [char]0xFE0F
Put $p655 '.team-project/sprints/1/gate/S1-F3.md' "**Resolution:** debt — adiado ao sprint 2 (product-backlog linha 9)`n"
Put $p655 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F3 | T-001 | soma errada | a.ts:1 | requirement | PO | debt |`n`n**Veredito (rodada 2):** $warn671 nenhum achado aberto; S1-F3 como dívida`n"
& $gj655 'Q-S1'
$r = & $g63 $p655
Check 'v3.67.1: ⚠️ sem achado aberto e prova já julgada → formulário ao PO com os achados em debt, sem rodada nova do QA' $r 0 @('formulário ao PO — confirmar o aceite com dívida do sprint 1', 'S1-F3 \(debt\): adiado ao sprint 2', '\*\*Decisão do PO:\*\* aceito com dívida', '^(?![\s\S]*revisar o veredito)')
$r = & $g63 $p655
Check 'v3.67.1: o next repetido não vira rodada do QA — pede a mesma confirmação' $r 0 @('formulário ao PO — confirmar o aceite', '^(?![\s\S]*revisar o veredito)')
# (a passagem com a linha **Decisão do PO:** é o caso C6, pelo run.ps1 de verdade: este harness troca Test-PoDebt por $false)
$gjq = [System.IO.File]::ReadAllText((Join-Path $p655 '.team-project/sprints/1/gate.json'), $utf8) -replace '"quality":\s*"[^"]*"', '"quality": "2026-11-20 09:00:00"'
Put $p655 '.team-project/sprints/1/gate.json' $gjq
$r = & $g63 $p655
Check 'v3.67.1: ⚠️ sem achado aberto, mas a medição de qualidade mudou desde a rodada → rodada do QA, não o formulário' $r 0 @('revisar o veredito .*nenhum achado aberto', '^(?![\s\S]*formulário ao PO)')
& $gj655 'Q-S1'
Edit-File (Join-Path $p655 '.team-project/sprints/1/validation.md') "**Veredito (rodada 2):** $warn671 nenhum achado aberto; S1-F3 como dívida" "**Veredito (rodada 2):** $fail63 reprovado"
$r = & $g63 $p655
Check 'v3.67.1: ❌ sem achado aberto segue para a rodada do QA' $r 0 @('revisar o veredito .*nenhum achado aberto', '^(?![\s\S]*formulário ao PO)')
# Quadro: a seção da validação no kanban.md.
Put $pg '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado`n`n## Frentes`n| Front | State | Round | Proof |`n|---|---|---|---|`n| functional | fail | 1 | x |`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | critério ambíguo | x | requirement | PO | open |`n| S1-F3 | T-001 | soma errada | a.ts:1 | code | dev | fixed |`n"
$kh63 = Join-Path $tmp 'gate-kanban.ps1'
[System.IO.File]::WriteAllText($kh63, @'
param([string]$Checks, [string]$Root)
. (Join-Path $Checks 'lib.ps1')
$ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $Checks 'kanban.ps1'), [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -eq 'Format-GateSection') { . ([scriptblock]::Create($f.Extent.Text)) } }
Format-GateSection (Join-Path $Root '.team-project/sprints/1') '1' "`n"
'@, (New-Object System.Text.UTF8Encoding($true)))
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $kh63 -Checks $checks -Root $pg 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.63.0 G: kanban.md — seção Validação do sprint com a situação, as frentes e cada achado com causa e quem resolve, em palavras simples' $r 0 @('## Validação do sprint', '\*\*Situação:\*\* .* reprovada', '\| funcional \(testes no aparelho\) \| .* reprovada \|', '\| S1-F1 \| critério ambíguo \| regra ou critério \| dono do produto \| aberto \|', '\| S1-F3 \| soma errada \| código do app \| desenvolvedor \| resolvido \|', 'Prova guardada:\*\* `sprints/1/proof/S1/round-')
# v3.67.3 (garden S7; "seguir o mais novo"): a frente reprovada na rodada 1, com a rodada 2 em ⚠️ sem refazer a tabela, está
# resolvida; com a rodada 2 em ❌, segue reprovada.
$val63 = Join-Path $pg '.team-project/sprints/1/validation.md'; $val63t = [System.IO.File]::ReadAllText($val63, $utf8)
[System.IO.File]::AppendAllText($val63, "`n## Rodada 2`n`n**Veredito (rodada 2):** $warn671 nenhum achado aberto; S1-F1 como dívida`n", $utf8)
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $kh63 -Checks $checks -Root $pg 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.67.3: frente reprovada na rodada 1 e veredito ⚠️ na rodada 2 (tabela não refeita) → o quadro a mostra resolvida' $r 0 @('\| funcional \(testes no aparelho\) \| .* resolvida depois \(veredito da rodada 2\) \|', '^(?![\s\S]*funcional \(testes no aparelho\) \| \S+ reprovada)')
[System.IO.File]::WriteAllText($val63, $val63t + "`n## Rodada 2`n`n**Veredito (rodada 2):** $fail63 reprovado`n", $utf8)
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $kh63 -Checks $checks -Root $pg 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
Check 'v3.67.3: com a rodada 2 também ❌, a frente segue reprovada' $r 0 @('\| funcional \(testes no aparelho\) \| .* reprovada \|')
[System.IO.File]::WriteAllText($val63, $val63t, $utf8)
# Retomada do aceite (B): o executor interno com Invoke-Once falso, num projeto git (a identidade do app web é a árvore).
$rh63 = Join-Path $tmp 'accept-resume.ps1'
[System.IO.File]::WriteAllText($rh63, @'
param([string]$Accept, [string]$Lib, [string]$Root)
$ErrorActionPreference = 'Stop'
. $Lib
$utf8 = New-Object System.Text.UTF8Encoding($false); $Task = 'T-041'; $NoRetry = $true; $NoRepair = $true; $Apk = ''; $Resume = $false
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Invoke-Accept', 'Write-AcceptProgress', 'Get-FailScreen', 'Write-AcceptConfig', 'Invoke-AcceptBaseline', 'Get-AcceptReuse', 'New-ReusedRow', 'Get-ScenarioHash', 'Get-AppIdentity', 'Get-AcceptNoRetryKind', 'Add-AcceptStepTime', 'Get-AcceptTiming', 'Format-AcceptTiming', 'Format-AcceptFresh', 'Test-AcceptFresh', 'Write-AcceptStale') { . ([scriptblock]::Create($f.Extent.Text)) } }
$script:Tgt = 'web'; $script:Serial = ''; $script:Pkg = ''; $script:Locator = 'uiautomator'; $script:ScnFiles = @(); $script:ExtCmd = ''
function Stop-WebServer { }
$script:ran = @()
function Invoke-Once($Block) { $script:ran += $Block.id; if ($env:FAIL_ID -and $Block.id -eq $env:FAIL_ID) { return @{ status = 'FALHOU'; detail = 'x'; shot = '' } }; return @{ status = 'PASSOU'; detail = ''; shot = '' } }
$blocks = @(1..4 | ForEach-Object { @{ id = "SC-10$_"; title = "c$_"; steps = @("assert-exists a$_"); file = (Join-Path $Root 'a.scn') } })
$env:FAIL_ID = 'SC-103'; $c1 = Invoke-Accept $blocks $null { $null } { $null } | Select-Object -Last 1; "R1 CODE=$c1 RAN=$($script:ran -join ',')"
$script:ran = @(); $Resume = $true; $env:FAIL_ID = ''
$c2 = Invoke-Accept $blocks $null { $null } { $null } | Select-Object -Last 1; "R2 CODE=$c2 RAN=$($script:ran -join ',')"
$blocks[1].steps = @('assert-exists mudou'); $script:ran = @()
$c3 = Invoke-Accept $blocks $null { $null } { $null } | Select-Object -Last 1; "R3 CODE=$c3 RAN=$($script:ran -join ',')"
'@, (New-Object System.Text.UTF8Encoding($true)))
$pr63 = Join-Path $tmp 'v3630-resume'; Put $pr63 '.team-project/README.md' "| **Sprint corrente** | **1** — x |`n"; Put $pr63 'src.ts' "x`n"
$ErrorActionPreference = 'Continue'; & git -C $pr63 init -q 2>$null; Put $pr63 '.gitignore' ".team-project/`n"; & git -C $pr63 add -A 2>$null; & git -C $pr63 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $rh63 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pr63 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.0 B: accept -Resume roda só o que falhou (mesmo app, mesmo cenário) e depois só o cenário cujo texto mudou; a hora da prova original fica' $r 0 @('R1 CODE=1 RAN=SC-101,SC-102,SC-103,SC-104', 'R2 CODE=0 RAN=SC-103\r?\n', 'R3 CODE=0 RAN=SC-102\r?\n', '\[SC-101\] PASSOU  c1  \(reaproveitado: passou em \S+ \S+ com o mesmo app e o mesmo cenário\)')
$pr63b = Join-Path $tmp 'v3630-resume-semgit'; Put $pr63b '.team-project/README.md' "| **Sprint corrente** | **1** — x |`n"
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $rh63 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pr63b 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.0 B: sem identidade do app (web:?) o -Resume não reaproveita nada — roda todos' $r 0 @('a identidade do app instalado não pôde ser lida \(web:\?\)', 'R2 CODE=0 RAN=SC-101,SC-102,SC-103,SC-104')
# v3.65.2 (garden, portão do S6): a 2ª tentativa só para a falha que pode ser oscilação; o tempo por verbo no resultado.
$rh652 = Join-Path $tmp 'accept-retry.ps1'
[System.IO.File]::WriteAllText($rh652, @'
param([string]$Accept, [string]$Lib, [string]$Root)
$ErrorActionPreference = 'Stop'
. $Lib
$utf8 = New-Object System.Text.UTF8Encoding($false); $Task = 'T-041'; $NoRetry = $false; $NoRepair = $true; $Apk = ''; $Resume = $false
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Invoke-Accept', 'Write-AcceptProgress', 'Get-FailScreen', 'Write-AcceptConfig', 'Invoke-AcceptBaseline', 'Get-AcceptReuse', 'New-ReusedRow', 'Get-ScenarioHash', 'Get-AppIdentity', 'Get-AcceptNoRetryKind', 'Add-AcceptStepTime', 'Get-AcceptTiming', 'Format-AcceptTiming', 'Format-AcceptFresh', 'Test-AcceptFresh', 'Write-AcceptStale') { . ([scriptblock]::Create($f.Extent.Text)) } }
# As mensagens reais das rodadas 5 e 6 do garden: '' = repete.
$cases = [ordered]@{
    'ausente' = "passo 'assert-exists manejo-semeio.semeios': tag ausente: manejo-semeio.semeios"
    'naoachou' = "passo 'tap administracao.menu.parametrizacoes': tag não encontrada: administracao.menu.parametrizacoes"
    'rolagem' = "passo 'type semeio.obs = Naoperder': semeio.obs existe, mas a rolagem não o trouxe à tela"
    'contagem' = "passo 'assert-count estufa.encerrar. = 0': esperado 0 itens 'estufa.encerrar.*' na lista inteira, obtido 15: [a,b]"
    'contem' = "passo 'assert-contains vendas.resumo.receita-realizada = 0,00': 'Receita Realizada 10,00' não contém '0,00' em vendas.resumo.receita-realizada"
    'toque' = "passo 'tap manejo-confirmacao.cancelar': o toque em manejo-confirmacao.cancelar não chegou a ele (pointerdown em span.alert-button-inner)"
    'coberto' = "passo 'tap a': toque em a cairia em div.tampa (coberto)"
    'conexao' = "passo 'tap a': a conexão com a página caiu"
}
foreach ($k in $cases.Keys) { "KIND $k=[$(Get-AcceptNoRetryKind $cases[$k] '')]" }
"KIND sinal=[$(Get-AcceptNoRetryKind $cases['ausente'] 'restarted')]"
$script:Tgt = 'web'; $script:Serial = ''; $script:Pkg = ''; $script:Locator = 'uiautomator'; $script:ScnFiles = @(); $script:ExtCmd = ''
function Stop-WebServer { }
$script:ran = @()
function Invoke-Once($Block) {
    $script:ran += $Block.id; $script:Executions++; Add-AcceptStepTime 'tap' 1200; Add-AcceptStepTime 'assert-text' 300
    $d = @{ 'SC-201' = $cases['ausente']; 'SC-202' = $cases['toque']; 'SC-203' = $cases['ausente'] }[$Block.id]
    if (-not $d) { return @{ status = 'PASSOU'; detail = ''; shot = ''; stepMs = @(1200, 300) } }
    return @{ status = 'FALHOU'; detail = $d; shot = ''; stepMs = @(1200); signal = $(if ($Block.id -eq 'SC-203') { [pscustomobject]@{ kind = 'restarted'; text = 'o app foi reiniciado' } }) }
}
$blocks = @(1..4 | ForEach-Object { @{ id = "SC-20$_"; title = "c$_"; steps = @("tap a$_", "assert-text a$_ = x"); file = (Join-Path $Root 'a.scn') } })
$c = Invoke-Accept $blocks $null { $null } { $null } | Select-Object -Last 1
"CODE=$c RAN=$($script:ran -join ',')"
$d = Join-Path $Root '.team-project/accept/1/T-041'
'MD=' + ([System.IO.File]::ReadAllText((Join-Path $d 'result.md')) -replace '\r?\n', ' ¶ ')
$j = [System.IO.File]::ReadAllText((Join-Path $d 'result.json')) | ConvertFrom-Json
"TIMING exec=$($j.timing.executions) tap=$($j.timing.byVerb.tap.n)/$($j.timing.byVerb.tap.avgMs) first=$(@($j.timing.byVerb.PSObject.Properties.Name)[0]) row4=$(@($j.results)[3].stepMs -join ',')"
'@, (New-Object System.Text.UTF8Encoding($true)))
$pr652 = Join-Path $tmp 'v3652-retry'; Put $pr652 '.team-project/README.md' "| **Sprint corrente** | **1** — x |`n"; Put $pr652 'src.ts' "x`n"
$ErrorActionPreference = 'Continue'; & git -C $pr652 init -q 2>$null; Put $pr652 '.gitignore' ".team-project/`n"; & git -C $pr652 add -A 2>$null; & git -C $pr652 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $rh652 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pr652 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.65.2: não repete id ausente, rolagem e valor diferente (as mensagens do garden); repete toque, coberto, conexão e a falha com sinal do app' $r 0 @('KIND ausente=\[o id não está na tela', 'KIND naoachou=\[o id não está na tela', 'KIND rolagem=\[a rolagem não traz', 'KIND contagem=\[o valor lido é outro', 'KIND contem=\[o valor lido é outro', 'KIND toque=\[\]', 'KIND coberto=\[\]', 'KIND conexao=\[\]', 'KIND sinal=\[\]')
Check 'v3.65.2: no laço do accept, o id ausente roda uma vez com a nota; o toque e a falha com sinal repetem' $r 0 @('CODE=1 RAN=SC-201,SC-202,SC-202,SC-203,SC-203,SC-204\r?\n', '\[SC-201\] FALHOU .*\(não repetido: o id não está na tela, depois da espera e da busca\)  \[\d+(\.\d+)? s\]', '\[SC-202\] FALHOU .*\(falhou nas 2 tentativas\)', '\[SC-203\] FALHOU .*\(falhou nas 2 tentativas\)')
Check 'v3.65.2: o tempo da rodada no result.md e no result.json — execuções, soma e média por verbo (o mais caro primeiro) e o passo a passo de cada cenário' $r 0 @('\*\*Tempo:\*\* [\d.,]+ min · 6 execução\(ões\) de 4 cenário\(s\) rodado\(s\) · por verbo: tap 6× · 7\.2 s \(média 1\.2 s\) · assert-text 6×', '\| Prova \(captura\) \| s \|', 'TIMING exec=6 tap=6/1200 first=tap row4=1200,300')
# Consumo (G): o portão (S<n>) e o achado (S<n>-F<k>) com unidade própria; a 2ª rodada do portão é retrabalho.
$pc63 = Join-Path $tmp 'v3630-consumo'; New-Project $pc63
$dst63 = '.team-project/sprints/1/consumption.md'
Put $pc63 '.team-project/usage.jsonl' (@(
    ('{"agent_id":"q1","role":"quality-assurance","description":"/qa sprint 1","round":1,"work":"S1","gate_round":1,"model":"claude-sonnet-4-5","start":"2026-09-03T10:00:00","duration_s":120,"calls":10,"processed":300000,"final_context":50000,"cache_read":250000,"output":4000,"first_context":15000,"peak_context":50000,"children":[],"dest":"' + $dst63 + '","dest_note":""}'),
    ('{"agent_id":"o2","role":"operator","description":"medir S1","round":1,"work":"S1","gate_round":2,"model":"claude-haiku-4-5","start":"2026-09-03T12:00:00","duration_s":60,"calls":3,"processed":40000,"final_context":12000,"cache_read":30000,"output":500,"first_context":9000,"peak_context":12000,"children":[],"dest":"' + $dst63 + '","dest_note":""}'),
    ('{"agent_id":"p1","role":"product-owner","description":"/po S1-F1","round":1,"work":"S1-F1","gate_round":1,"model":"claude-sonnet-4-5","start":"2026-09-03T11:00:00","duration_s":60,"calls":3,"processed":50000,"final_context":12000,"cache_read":30000,"output":500,"first_context":9000,"peak_context":12000,"children":[],"dest":"' + $dst63 + '","dest_note":""}')
) -join "`n")
$r = Invoke-Check 'consumption.ps1' @('-Root', $pc63)
$r.Out = $r.Out + (Get-Content -Raw -Encoding UTF8 (Join-Path $pc63 $dst63))
Check 'v3.63.0 G: consumo — S1 na unidade "validação do sprint", S1-F1 em "correção do portão", a 2ª rodada do portão como retrabalho, e a tabela por rodada' $r 0 @('\| operator \| haiku[^|]*\| `Agent` · medir S1 \| S1 \| retrabalho \| validação do sprint \|', '\| po \| sonnet[^|]*\| `Agent` · /po S1-F1 \| S1-F1 \| [^|]+ \| correção do portão \|', '### Por rodada do portão', '\| 2 \| operator \| 1 \| 40\.000 \| [^|]+ \| retrabalho \|')
# O hook reconhece o portão e o achado como trabalho, sem casar a Q-S.
$wh63 = Join-Path $tmp 'workid.ps1'
[System.IO.File]::WriteAllText($wh63, @'
param([string]$Hook)
. (Join-Path (Split-Path -Parent $Hook) 'common.ps1')   # v3.67.6: o padrão do item (WorkIdRe) mora no common.ps1
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Hook, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -eq 'Get-WorkId') { . ([scriptblock]::Create($f.Extent.Text)) } }
'A=' + (Get-WorkId 'Chamador: sessão S6 — Rode na raiz') + ' B=' + (Get-WorkId '/po — decida S6-F2 (T-001)') + ' C=' + (Get-WorkId 'Executor da Q-S6d') + ' D=' + (Get-WorkId 'leia .team-project/sprints/6/proof/S6/round-2/')
# v3.67.6 (garden S8): o S<n> no nome de um arquivo não é o portão; a História com letras é item.
' E=' + (Get-WorkId 'Leia scenarios/S8-itens-sem-historia.scn e decisions/S8.md') + ' F=' + (Get-WorkId 'cenários da H-AA, sem a H-AB')
'@, (New-Object System.Text.UTF8Encoding($true)))
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $wh63 -Hook (Join-Path $checks '../../hooks/subagent-stop.ps1') 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.0 G: Get-WorkId do hook — S6 e S6-F2 são trabalho; Q-S6d continua Q-S6d' $r 0 @('A=S6 B=S6-F2 C=Q-S6d D=S6', 'E= F=H-AA')
# Registro de agentes (I): sem sinal há 37 min e sem filho vivo sai do .active-agents para o .interrupted; o "## Agora" diz.
$sh63 = Join-Path $tmp 'stale.ps1'
[System.IO.File]::WriteAllText($sh63, @'
param([string]$Common, [string]$Lib, [string]$Root)
. $Lib; . $Common
$old = (Get-Date).AddMinutes(-37).ToString('yyyy-MM-dd HH:mm:ss'); $now = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
$list = @(
    [pscustomobject]@{ type = 'team:task-runner'; description = 'Executor da Q-S1'; desde = $old; session = 's'; parent = ''; agent_id = 'aExec'; work = 'Q-S1'; last = 'Agent'; at = $old },
    [pscustomobject]@{ type = 'team:developer'; description = 'dev Q-S1'; desde = $old; session = 's'; parent = 'aExec'; agent_id = 'aDev'; work = 'Q-S1'; last = 'powershell'; at = $old },
    [pscustomobject]@{ type = 'team:task-runner'; description = 'Executor da T-001'; desde = $old; session = 's'; parent = ''; agent_id = 'bExec'; work = 'T-001'; last = 'aguardando filho'; at = $old },
    [pscustomobject]@{ type = 'team:developer'; description = 'dev T-001'; desde = $now; session = 's'; parent = 'bExec'; agent_id = 'bDev'; work = 'T-001'; last = 'powershell'; at = $now })
[System.IO.File]::WriteAllText((Join-Path $Root '.team-project/.active-agents'), (ConvertTo-Json -InputObject $list -Depth 3 -Compress), (New-Object System.Text.UTF8Encoding($false)))
Write-NowSection $Root $list
$kb = [System.IO.File]::ReadAllText((Join-Path $Root '.team-project/sprints/1/kanban.md'))
'NOW=' + (([regex]::Match($kb, '(?ms)^## Resumo.*?(?=^## )')).Value -replace '\s+', ' ')
$gone = @(Remove-StaleAgents $Root 'Q-S1'); 'GONE=' + (($gone | ForEach-Object { $_.agent_id }) -join ',')
$gone2 = @(Remove-StaleAgents $Root 'T-001'); 'GONE2=' + (($gone2 | ForEach-Object { $_.agent_id }) -join ',')
'LEFT=' + ((@(Get-ActiveAgents $Root) | ForEach-Object { $_.agent_id }) -join ',')
'INT=' + ((@((Get-Content (Join-Path $Root '.team-project/.interrupted') -Raw | ConvertFrom-Json) | ForEach-Object { $_ }) | ForEach-Object { $_.agent_id }) -join ',')
'@, (New-Object System.Text.UTF8Encoding($true)))
$ps63 = Join-Path $tmp 'v3630-stale'; New-Project $ps63; Put $ps63 '.team-project/sprints/1/kanban.md' "# Kanban`n`n## Kanban`n`nx`n"
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $sh63 -Common (Join-Path $checks '../../hooks/common.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $ps63 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.0 I: registro sem sinal há 37 min aparece como "provavelmente encerrado" e sai para o .interrupted; o pai com filho vivo fica' $r 0 @('NOW=.*sem sinal desde \d\d:\d\d — provavelmente encerrado', 'GONE=aExec,aDev\r?\n', 'GONE2=\r?\n', 'LEFT=bExec,bDev\r?\n', 'INT=aExec,aDev')

# ======================= v3.63.1 · diagnóstico automático da falha de cenário, prova no aparelho, alvo preso =======================
# Origem: pedidos do sprint 6 do projeto piloto (18/11). O portão com o gate-h.ps1 da v3.63.0, num projeto git próprio.
$pg64 = Join-Path $tmp 'v3640-gate'
Put $pg64 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pg64 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok63 T-001 | a | 1 | dev | — | — | — | SC-1 |`n"
Put $pg64 '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9" } } }'
Put $pg64 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $pg64 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pg64 init -q 2>$null; Put $pg64 '.gitignore' ".team-project/`n"; & git -C $pg64 add -A 2>$null; & git -C $pg64 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod64 = & $lib63 "Get-ProductionTree '$pg64'"; $scn64 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$pg64')"
$ad64 = Join-Path $pg64 '.team-project/accept/1/S1'; $dg64 = '.team-project/operator/1/S1-alvo/diagnostico.md'
Put $pg64 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-18 08:00:00'; prod = $prod64; rows = @() } | ConvertTo-Json)
$acc64 = { param($at, $envT, $sig, $rows) Put $ad64 'result.json' (@{ task = 'S1'; at = $at; prod = $prod64; scenariosHash = $scn64; environment = $envT; environmentSignal = $sig; passed = 0; total = @($rows).Count; results = @($rows) } | ConvertTo-Json -Depth 5); Start-Sleep -Milliseconds 30 }
& $acc64 '2026-11-18 08:10:00' $null $null @(@{ id = 'SC-1'; status = 'FALHOU'; detail = "passo 'tap tab-estufa': a conexão com a página caiu"; shot = '.team-project/accept/1/S1/shots/SC-1-falha.png'; signal = 'webview-recreated'; signalText = 'a WebView foi recriada no mesmo processo'; log = '.team-project/accept/1/S1/logs/SC-1-1-logcat.txt' })
$r = & $g63 $pg64
Check 'v3.63.1 pedido 1: cenário FALHOU no aceite do portão → o operator diagnostica (capturas, registro do aparelho, sinal) antes do QA julgar, pedindo o elemento e onde' $r 0 @('diagnosticar a falha do aceite antes de o julgamento do QA', 'team:operator', 'cenário\(s\) que falharam: SC-1', 'accept/1/S1/logs/\*-logcat\.txt', "'Elemento: <o id", "'Onde: <tela, aba e posição", "'Dono: QA'", 'operator/1/S1-alvo/diagnostico\.md', 'AMBIENTE SÓ com prova', '^(?![\s\S]*team:quality-assurance)')
Put $pg64 $dg64 "Veredito: PLANO`nCenário: SC-1`nMotivo: WebView recriada`nElemento: tab-estufa`nOnde: barra inferior, 3ª aba`nDono: QA`n"
$r = & $g63 $pg64
Check 'v3.63.1 pedido 1: com o diagnóstico da rodada, o QA julga com o veredito, o elemento e onde (PLANO → scenario com Dono QA)' $r 0 @('julgar \(QA, rodada 1', 'veredito PLANO; elemento: tab-estufa; onde: barra inferior, 3ª aba', 'PLANO → Cause scenario \(Dono QA\)')
& $acc64 '2026-11-18 08:20:00' 'o app br.x não ficou na frente em 3 aberturas de 15 s (foco: nenhum)' @{ kind = 'no-focus'; text = 'o app está rodando (pid 4242) e nenhuma janela dele ficou em foco'; scenario = 'SC-1' } @()
$r = & $g63 $pg64
Check 'v3.63.1 pedidos 2 e 3: "app não ficou na frente" com sinal do app não é ambiente sozinho — diagnóstico antes do reparo (o diagnóstico anterior é de outra rodada)' $r 0 @('diagnosticar a falha do aceite antes de tratar como ambiente', 'interrupção com sinal do app: no-focus: o app está rodando \(pid 4242\)', '^(?![\s\S]*reparar o alvo)')
Put $pg64 $dg64 "Veredito: APP`nCenário: SC-1`nMotivo: app reiniciado`nElemento: tab-estufa`nOnde: aba Estufa`n"
$r = & $g63 $pg64
Check 'v3.63.1 pedido 1: diagnóstico APP da interrupção → a rodada vale como medição e vai ao QA (achado code), sem reparo' $r 0 @('julgar \(QA, rodada 1', 'veredito APP', 'APP → achado com Cause code', '^(?![\s\S]*reparar o alvo)')
& $acc64 '2026-11-18 08:30:00' 'o app br.x não ficou na frente' @{ kind = 'system-window'; text = 'outra janela em foco: Window{1 u0 Application Not Responding: com.android.systemui}'; scenario = 'SC-1' } @()
$r = & $g63 $pg64
Check 'v3.63.1: interrupção com janela do sistema (prova de ambiente) → reparo e retomada direto, sem diagnóstico' $r 0 @('reparar o alvo e repetir o aceite', '^(?![\s\S]*diagnosticar a falha)')
$r = & $g63 $pg64
$r2 = & $g63 $pg64
Check 'v3.63.1 pedido 7 (v3.70.3: pela R-B, o contador próprio saiu): o mesmo result.json pedindo reparo de novo (o aceite não rodou depois) → na 3ª vez, o Arquiteto em vez de repetir' @{ Code = $r2.Code; Out = "1: $($r.Out)`n2: $($r2.Out)" } 0 @('1: [\s\S]*reparar o alvo e repetir o aceite', '2: [\s\S]*PRÓXIMA AÇÃO: laço: Arquiteto em instância nova — o next mandou a mesma ação 3 vezes[^\r\n]*reparar o alvo e repetir o aceite', '2: [\s\S]*contexto do laço \(o que o next mandaria de novo — não repita\): Agent: team:operator')
# Alvo preso (pedidos 5 e 7): um accept.ps1 "órfão" de mentira (o nome do script conta: é o que o -Kill reconhece) e um processo de fora.
$fk64 = Join-Path $tmp 'v3640-fake'; Put $fk64 'accept.ps1' "Start-Sleep -Seconds 90`n"
$orf = Start-Process powershell -ArgumentList @('-NoProfile', '-File', (Join-Path $fk64 'accept.ps1')) -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1500
$orfC = & $lib63 "Get-ProcessCreated $($orf.Id)"
$lk64 = { param($procId, $created) Put $pg64 '.team-project/.target-lock' ('{"target":"web","owner":"accept S1","pid":' + $procId + ',"created":"' + $created + '","desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '","dir":".team-project/accept/1/S1"}') }
& $lk64 $orf.Id $orfC
$r = & $g63 $pg64
Check 'v3.63.1 pedido 7: alvo em uso pelo accept do plugin que anda → esperar (watcher), sem reparo nem outro aceite' $r 3 @('PRÓXIMA AÇÃO: esperar — o alvo web está em uso por .accept S1. \(PID \d+', 'WATCHER-LINE', '^(?![\s\S]*reparar o alvo)')
# v3.69.7 (garden S8, 06/12): o accept rodou DENTRO do shell do agente (& accept.ps1 no PowerShell do Claude Code): a linha
# de comando do dono da trava não cita o accept. Com a hora de criação batendo e o progress.json dele (ou um filho que é
# script do plugin), é do plugin: o portão espera, sem stakeholder.
$sh697 = Start-Process powershell -ArgumentList @('-NoProfile', '-Command', 'Start-Sleep -Seconds 90') -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 800
& $lk64 $sh697.Id (& $lib63 "Get-ProcessCreated $($sh697.Id)")
# v3.70.3: o que prova que é do plugin é o registro da rodada (v3.70.2), não o progress.json — a trava aponta o registro
$cr697 = & $lib63 "Get-ProcessCreated $($sh697.Id)"
Put $pg64 '.team-project/.target-lock' ('{"target":"web","owner":"accept S1","pid":' + $sh697.Id + ',"created":"' + $cr697 + '","desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '","dir":".team-project/accept/1/S1","run":"r697"}')
Put $pg64 '.team-project/runs/r697.json' ('{"id":"r697","kind":"accept","owner":"accept S1","pid":' + $sh697.Id + ',"created":"' + $cr697 + '","state":"rodando"}')
$r = & $g63 $pg64
Check 'v3.69.7 (v3.70.3: pelo registro da rodada): accept dentro do shell do agente (linha de comando sem accept.ps1, a trava com o registro e a hora de criação batendo) → esperar, sem stakeholder' $r 3 @('PRÓXIMA AÇÃO: esperar — o alvo web está em uso por .accept S1.', '^(?![\s\S]*formulário ao stakeholder)')
Remove-Item -LiteralPath (Join-Path $pg64 '.team-project/runs') -Recurse -Force -ErrorAction SilentlyContinue   # o registro de teste não segue para os casos seguintes
Remove-Item -LiteralPath (Join-Path $pg64 '.team-project/accept/1/S1/progress.json') -Force -ErrorAction SilentlyContinue
$o697 = & $lib63 "`$l = Read-Text '$(Join-Path $pg64 '.team-project/.target-lock')' | ConvertFrom-Json; 'P=' + (Test-TargetLockOwnerProcess `$l '$pg64')"
try { $sh697.Kill() } catch { }
$sh697b = Start-Process powershell -ArgumentList @('-NoProfile', '-Command', "& powershell -NoProfile -Command 'Start-Sleep -Seconds 90 # C:\x\scripts\checks\targets\android-cdp.js'") -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 2500
$o697b = & $lib63 "`$l = [pscustomobject]@{ pid = $($sh697b.Id); created = (Get-ProcessCreated $($sh697b.Id)); owner = 'accept S1'; target = 'web' }; 'F=' + (Test-TargetLockOwnerProcess `$l '$pg64')"
$o697c = & $lib63 "`$l = [pscustomobject]@{ pid = $($sh697b.Id); created = ''; owner = 'accept S1'; target = 'web' }; 'N=' + (Test-TargetLockOwnerProcess `$l '$pg64')"
Stop-Process -Id $sh697b.Id -Force -ErrorAction SilentlyContinue; Get-CimInstance Win32_Process | Where-Object { $_.ParentProcessId -eq $sh697b.Id } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Check 'v3.70.3: dono da trava sem accept na linha de comando e sem o registro da rodada não é do plugin — nem com filho que é script do plugin (a heurística da v3.69.7 saiu); sem a hora de criação, nunca' @{ Code = 0; Out = "$o697`n$o697b`n$o697c" } 0 @('P=False', 'F=False', 'N=False')
$fora = Start-Process powershell -ArgumentList @('-NoProfile', '-Command', 'Start-Sleep -Seconds 90') -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 800
& $lk64 $fora.Id ''
$r = & $g63 $pg64
Check 'v3.63.1 pedido 7: alvo preso por processo que não é do plugin → o Arquiteto na primeira vez (degrau 1, v3.70.0: encerrar à mão e -Unlock só sobe como ação externa), sem repetir' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — /arc question \(instância nova\) — [^\r\n]*o alvo web está preso por', 'team:architect', '^(?![\s\S]*PRÓXIMA AÇÃO: formulário)', 'não é um script do plugin reconhecível', 'target\.ps1 -Target web -Unlock', 'RUNLOG: S1 \| portão: alvo preso')
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-Kill', '-Root', $pg64)
$foraVivo = -not $fora.HasExited
Check 'v3.63.1 pedido 5: target.ps1 -Kill não toca o dono da trava que não é do plugin' @{ Code = $r.Code; Out = "$($r.Out)`nvivo=$foraVivo" } 0 @('não é um script do plugin reconhecível .* não tocado', 'vivo=True')
try { $fora.Kill() } catch { }
& $lk64 $orf.Id $orfC
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-Kill', '-Root', $pg64)
$null = $orf.WaitForExit(5000)
Check 'v3.63.1 pedido 5: target.ps1 -Kill encerra o accept órfão que segura a trava (e a árvore dele) e apaga a trava' @{ Code = $r.Code; Out = "$($r.Out)`nsaiu=$($orf.HasExited) trava=$(Test-Path -LiteralPath (Join-Path $pg64 '.team-project/.target-lock'))" } 0 @("encerrado o dono da trava 'accept S1' \(PID $($orf.Id)", 'saiu=True trava=False', '^(?![\s\S]*nada registrado)')
$orf2 = Start-Process powershell -ArgumentList @('-NoProfile', '-File', (Join-Path $fk64 'accept.ps1')) -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1500
& $lk64 $orf2.Id '2001-01-01T00:00:00.0000000-03:00'
$r = Invoke-Check 'target.ps1' @('-Target', 'web', '-Kill', '-Root', $pg64)
Check 'v3.63.1 pedido 5: PID reaproveitado (hora de criação diferente da trava) não é tocado pelo -Kill' @{ Code = $r.Code; Out = "$($r.Out)`nvivo=$(-not $orf2.HasExited)" } 0 @('não tocado', 'vivo=True')
try { $orf2.Kill() } catch { }
Remove-Item -LiteralPath (Join-Path $pg64 '.team-project/.target-lock') -Force -ErrorAction SilentlyContinue
# Quem usa o alvo (sprint 6 do piloto, 18/11: um accept, o invólucro e as cópias do detach.ps1 que acompanhavam a mesma rodada
# foram lidos como "três accepts", e dois observadores foram encerrados como duplicados). Dono da trava, duplicado deste projeto
# e um observador; um accept de outro projeto que esteja rodando na máquina aparece como de outro projeto e nunca é tocado.
Put $fk64 'detach.ps1' "Start-Sleep -Seconds 90`n"
$mkA = { Start-Process powershell -ArgumentList @('-NoProfile', '-File', (Join-Path $fk64 'accept.ps1'), '-Task', 'S1', '-Root', $pg64) -PassThru -WindowStyle Hidden }
$accA = & $mkA; $accB = & $mkA
$watW = Start-Process powershell -ArgumentList @('-NoProfile', '-File', (Join-Path $fk64 'detach.ps1'), '-Dir', (Join-Path $pg64 '.team-project\operator\1\S1-accept'), '-Command', '"powershell -NoProfile -File accept.ps1 -Task S1"') -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1800
& $lk64 $accA.Id (& $lib63 "Get-ProcessCreated $($accA.Id)")
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-Who', '-Root', $pg64)
Check 'v3.63.1: target.ps1 -Who separa o dono da trava, o accept duplicado deste projeto e quem só acompanha (detach.ps1)' $r 0 @("trava: 'accept S1' PID $($accA.Id).* vivo", "accept \(usa o aparelho\): PID $($accA.Id) · -Task S1 .*dono da trava", "accept \(usa o aparelho\): PID $($accB.Id) · -Task S1 .*DUPLICADO \(deste projeto", "acompanhando \(detach\.ps1, não usa o aparelho; encerrá-lo não muda o teste\): PID $($watW.Id)", 'conclusão: DUPLICADO — 2 accepts no aparelho; o dono da trava é o PID', '-KillDuplicates')
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-Unlock', '-Root', $pg64)
Check 'v3.63.1: target.ps1 -Unlock recusa (exit 4) a trava de um dono vivo — sem ela, o próximo accept entraria ao lado dele' @{ Code = $r.Code; Out = "$($r.Out)`ntrava=$(Test-Path -LiteralPath (Join-Path $pg64 '.team-project/.target-lock'))" } 4 @("trava NÃO removida — o dono 'accept S1' \(PID $($accA.Id)", 'trava=True')
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-KillDuplicates', '-Root', $pg64)
Start-Sleep -Milliseconds 800; $accA.Refresh(); $accB.Refresh(); $watW.Refresh()
Check 'v3.63.1: target.ps1 -KillDuplicates encerra só o duplicado deste projeto — o dono da trava e quem acompanha ficam' @{ Code = $r.Code; Out = "$($r.Out)`ndono=$(-not $accA.HasExited) dup=$(-not $accB.HasExited) obs=$(-not $watW.HasExited)" } 0 @("duplicado encerrado: accept S1 PID $($accB.Id)", 'dono=True dup=False obs=True')
# A trava de um dono vivo que ainda anda não é tomada nem depois de 3 h (um aceite de 49 cenários passa disso); parado há mais de 3 h, sim.
$adW = Join-Path $pg64 '.team-project/accept/1/S9'   # pasta própria: a accept/1/S1 é a do diagnóstico, logo abaixo
Put $pg64 '.team-project/.target-lock' ('{"target":"android","owner":"accept S1","pid":' + $accA.Id + ',"created":"' + (& $lib63 "Get-ProcessCreated $($accA.Id)") + '","desde":"' + (Get-Date).AddHours(-5).ToString('yyyy-MM-dd HH:mm:ss') + '","dir":".team-project/accept/1/S9"}')
Put $adW 'progress.json' '{ "pid": 1, "passed": 3, "total": 49 }'
$e1 = & $lib63 "`$m = Enter-TargetLock '$pg64' 'android' 'accept S1' 3 '$adW'; if (`$m) { 'M1=' + `$m } else { 'M1=tomou' }"
Get-ChildItem -LiteralPath $adW -Recurse -File | ForEach-Object { $_.LastWriteTime = (Get-Date).AddMinutes(-30) }
$e2 = & $lib63 "`$m = Enter-TargetLock '$pg64' 'android' 'accept S1' 3 '$adW'; if (`$m) { 'M2=' + `$m } else { 'M2=tomou' }"
Check 'v3.63.1: a trava de um dono vivo que grava progresso não é tomada depois de 3 h; parado (sem arquivo, filho nem CPU) há mais de 3 h, sim' @{ Code = 0; Out = "$e1`n$e2" } 0 @("M1=o alvo android está em uso por 'accept S1'", 'M2=tomou')
& $lk64 $accA.Id (& $lib63 "Get-ProcessCreated $($accA.Id)")
$r = Invoke-Check 'detach.ps1' @('-Dir', '.team-project/operator/1/outra', '-Root', $pg64, '-WaitSeconds', '5', '-Command', "powershell -NoProfile -File $(Join-Path $fk64 'accept.ps1') -Task S1")
Check 'v3.63.1: detach.ps1 não abre uma rodada nova de accept com o alvo nas mãos de outro accept vivo (exit 5, sem job)' @{ Code = $r.Code; Out = "$($r.Out)`njob=$(Test-Path -LiteralPath (Join-Path $pg64 '.team-project/operator/1/outra/job.json'))" } 5 @("detach: OCUPADO — o alvo web já está com 'accept S1' \(PID $($accA.Id)", 'Não abro outra rodada de accept', 'job=False')
foreach ($x in @($accA, $accB, $watW)) { try { $x.Kill() } catch { } }
Remove-Item -LiteralPath (Join-Path $pg64 '.team-project/.target-lock') -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $adW -Recurse -Force -ErrorAction SilentlyContinue
# Pedido 6: a trava grava a hora de criação e a pasta do dono; o sinal de vida do alvo preso lê o progress.json dela.
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -Command ". '$(Join-Path $checks 'lib.ps1')'; `$null = Enter-TargetLock '$pg64' 'web' 'accept S1' 3 '$ad64'; Get-Content -Raw '$(Join-Path $pg64 '.team-project/.target-lock')'" 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.1 pedidos 5 e 6: a trava do accept grava created e a pasta do accept (accept/1/S1)' $r 0 @('"created":"\d{4}-', '"dir":".team-project/accept/1/S1"')
Remove-Item -LiteralPath (Join-Path $pg64 '.team-project/.target-lock') -Force -ErrorAction SilentlyContinue
# Leitura do diagnóstico: só o da rodada (mais novo que o result.json) vale; Dono e Elemento lidos.
# ======================= v3.63.2 · a trava do aparelho, comum aos projetos da máquina =======================
# Dois projetos com o mesmo emulador: a trava de cada projeto não via o outro, e os dois entravam (e o reparo de um derrubava o
# teste do outro). pA segura o aparelho (um processo vivo com a linha de comando de um accept); pB tenta entrar.
$pA = Join-Path $tmp 'v3632-proj-a'; $pB = Join-Path $tmp 'v3632-proj-b'
Put $pA '.team-project/guards.json' '{ "targets": { "android": { "package": "br.a" } } }'
Put $pB '.team-project/guards.json' '{ "targets": { "android": { "package": "br.b" } } }'
$dlk = Join-Path $env:TEAM_DEVICE_LOCK_DIR 'emulator-teste.json'
$holdA = Start-Process powershell -ArgumentList @('-NoProfile', '-File', (Join-Path $fk64 'accept.ps1'), '-Task', 'T-1', '-Root', $pA) -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1500
$holdC = & $lib63 "Get-ProcessCreated $($holdA.Id)"
Put (Split-Path $dlk) 'emulator-teste.json' ('{"device":"emulator-teste","target":"android","owner":"accept T-1","pid":' + $holdA.Id + ',"created":"' + $holdC + '","desde":"' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '","root":"' + ($pA -replace '\\', '\\') + '"}')
$r = & { $o = & $lib63 "`$m = Enter-TargetLock '$pB' 'android' 'accept T-2'; if (`$m) { 'M=' + `$m } else { 'M=tomou' }; 'PROJ=' + (Test-Path '$(Join-Path $pB '.team-project/.target-lock')')"; @{ Code = 0; Out = "$o" } }
Check 'v3.63.2: o projeto B não entra no aparelho que o projeto A usa — a mensagem diz o projeto, e a trava do projeto B é devolvida' $r 0 @('M=o aparelho emulator-teste está em uso por OUTRO projeto \(.*v3632-proj-a\) — .accept T-1. \(PID \d+', 'targets\.android\.serial', 'PROJ=False')
$r = Invoke-Check 'target.ps1' @('-Target', 'android', '-Who', '-Root', $pB)
Check 'v3.63.2: target.ps1 -Who no projeto B mostra o aparelho com o OUTRO projeto' $r 0 @("aparelho emulator-teste: em uso por 'accept T-1' PID $($holdA.Id).* OUTRO projeto \(.*v3632-proj-a\)")
$r = & { $o = & $lib63 "`$b = Get-TargetBusy '$pB'; 'F=' + `$b.Foreign + ' P=' + `$b.Plugin + ' T=' + `$b.Text"; @{ Code = 0; Out = "$o" } }
Check 'v3.63.2: Get-TargetBusy do projeto B vê o aparelho com o outro projeto (o portão espera o que anda e leva ao stakeholder o parado)' $r 0 @('F=True P=True T=.accept T-1. do OUTRO projeto .*v3632-proj-a.* no aparelho emulator-teste')
Put $pB '.team-project/guards.json' '{ "targets": { "android": { "package": "br.b", "serial": "emulator-5556" } } }'
$r = & { $o = & $lib63 "`$m = Enter-TargetLock '$pB' 'android' 'accept T-2'; 'M=' + `$(if (`$m) { `$m } else { 'tomou' }); 'D=' + (Test-Path '$(Join-Path $env:TEAM_DEVICE_LOCK_DIR 'emulator-5556.json')'); Exit-TargetLock '$pB'; 'DEPOIS=' + (Test-Path '$(Join-Path $env:TEAM_DEVICE_LOCK_DIR 'emulator-5556.json')') + '/' + (Test-Path '$(Join-Path $pB '.team-project/.target-lock')')"; @{ Code = 0; Out = "$o" } }
Check 'v3.63.2: com o seu aparelho declarado (targets.android.serial), o projeto B entra ao lado do A; o Exit-TargetLock devolve as duas travas' $r 0 @('M=tomou', 'D=True', 'DEPOIS=False/False')
try { $holdA.Kill(); $null = $holdA.WaitForExit(5000) } catch { }
Put $pB '.team-project/guards.json' '{ "targets": { "android": { "package": "br.b" } } }'
$r = & { $o = & $lib63 "`$m = Enter-TargetLock '$pB' 'android' 'accept T-2'; 'M=' + `$(if (`$m) { `$m } else { 'tomou' }); 'ROOT=' + ((Get-Content -Raw '$dlk' | ConvertFrom-Json).root)"; @{ Code = 0; Out = "$o" } }
Check 'v3.63.2: trava do aparelho de um dono morto é assumida pelo outro projeto' $r 0 @('M=tomou', 'ROOT=.*v3632-proj-b')
Remove-Item -LiteralPath $dlk, (Join-Path $pB '.team-project/.target-lock') -Force -ErrorAction SilentlyContinue
$r = & { $o = & $lib63 "`$env:TEAM_TEST_DEVICE_SERIAL = ''; `$env:TEAM_TEST_ADB_PORTS = ','; 'WEB=' + (Get-DeviceKey '$pg64' 'web') + '|'; 'SERIAL=' + (Get-DeviceKey '$pB' 'android')"; @{ Code = 0; Out = "$o" } }
# v3.67.7: sem servidor do adb vivo (TEAM_TEST_ADB_PORTS = ',' → nenhuma porta; '' apagaria a variável no 5.1), o Get-DeviceKey não chama o adb — o "adb devices" subiria o
# servidor, que herda o pipe desta leitura e a suíte parava aqui para sempre.
Check 'v3.63.2/v3.67.7: o alvo web não tem trava de aparelho; sem serial e sem servidor do adb vivo, o aparelho padrão da máquina (sem chamar o adb)' $r 0 @('WEB=\|', 'SERIAL=android\b')

$rdx64 = "`$d = Read-AcceptDiagnosis '$(Join-Path $pg64 $dg64)' '$(Join-Path $ad64 'result.json')'; if (`$d) { 'D=' + `$d.Verdict + '/' + `$d.Owner + '/' + `$d.Element + '/' + `$d.Where } else { 'D=nenhum' }"
$d1 = & $lib63 $rdx64
Start-Sleep -Milliseconds 30; Put $pg64 $dg64 "Veredito: PLANO`nElemento: btn-x`nOnde: topo`nDono: Arquiteto`n"
$d2 = & $lib63 $rdx64
Check 'v3.63.1: Read-AcceptDiagnosis ignora o diagnóstico mais velho que a rodada e lê veredito, dono, elemento e onde' @{ Code = 0; Out = "1:$d1 2:$d2" } 0 @('1:D=nenhum', '2:D=PLANO/Arquiteto/btn-x/topo')

# Sinal da falha no android (pedidos 2 e 3): Get-AndroidFailSignal com o pid e o foco simulados.
$sg64 = Join-Path $tmp 'android-signal.ps1'
[System.IO.File]::WriteAllText($sg64, @'
param([string]$Android)
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Android, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Get-AndroidFailSignal', 'Get-AndroidInstalledIdentity') { . ([scriptblock]::Create($f.Extent.Text)) } }
$script:Pkg = 'br.x'
function Get-AndroidAppPid { return [int]$env:PID_NOW }
function Get-FocusLine { return $env:FOCUS }
$t = { param($before, $now, $focus, $detail, $main, $crash) $env:PID_NOW = "$now"; $env:FOCUS = $focus; $s = Get-AndroidFailSignal $before $detail @{ Main = @($main); Crash = @($crash) }; "$($s.kind)|$($s.text)" }
'A=' + (& $t 100 0 '' 'x' @('11-18 08:22:31 E AndroidRuntime: FATAL EXCEPTION: main', '11-18 08:22:31 E AndroidRuntime: Process: br.x, PID: 100', '11-18 08:22:31 E AndroidRuntime: java.lang.IllegalStateException: boom') @())
'B=' + (& $t 100 222 '  mCurrentFocus=Window{a u0 br.x/br.x.MainActivity}' 'x' @() @())
'C=' + (& $t 100 100 '  mCurrentFocus=Window{a u0 br.x/br.x.MainActivity}' "passo 'tap a': a conexão com a página caiu (a WebView foi recriada ou o app fechou)" @() @())
'D=' + (& $t 0 4242 '  mCurrentFocus=null' 'o app br.x não ficou na frente em 3 aberturas de 15 s (foco: nenhum)' @() @())
'E=' + (& $t 0 4242 '  mCurrentFocus=Window{b u0 Application Not Responding: com.android.systemui}' 'o app br.x não ficou na frente' @() @())
'F=' + (& $t 100 0 '' 'x' @() @())
'G=' + (& $t 100 100 '' 'x' @('11-18 08:22 E ActivityManager: ANR in br.x (br.x/.MainActivity)') @())
# Identidade do app instalado: pm path → sha1sum do base.apk; sem sha1sum, versão + última instalação.
function Sh { $c = ($args -join ' '); if ($c -like 'pm path*') { return @('package:/data/app/~~q/br.x-1/base.apk', 'package:/data/app/~~q/br.x-1/split_config.arm64.apk') }; if ($c -like 'sha1sum*' -and $env:NO_SHA -ne '1') { return @('0123456789abcdef0123456789abcdef01234567  /data/app/~~q/br.x-1/base.apk') }; if ($c -like 'dumpsys package*') { return @('    versionCode=7 minSdk=24', '    lastUpdateTime=2026-11-18 06:10:02') }; return @('sha1sum: not found') }
'I1=' + (Get-AndroidInstalledIdentity)
$env:NO_SHA = '1'; 'I2=' + (Get-AndroidInstalledIdentity)
'@, (New-Object System.Text.UTF8Encoding($true)))
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $sg64 -Android (Join-Path $checks 'targets/android.ps1') 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.1 pedidos 2 e 3: o sinal separa crash, app reiniciado, WebView recriada, sem foco, janela do sistema, app fechado e ANR' $r 0 @('A=crash\|o app fechou com erro \(crash no registro\): java\.lang\.IllegalStateException: boom', 'B=restarted\|o app foi reiniciado \(pid 100 → 222\)', 'C=webview-recreated\|a WebView foi recriada no mesmo processo \(pid 100\)', 'D=no-focus\|o app está rodando \(pid 4242\)', 'E=system-window\|outra janela em foco: Window\{b u0 Application Not Responding', 'F=closed\|o processo do app não está rodando \(era o pid 100\)', 'G=anr\|')
Check 'v3.63.1 pedido 4: a identidade do -Resume é a do app instalado no aparelho (sha1 do base.apk; sem sha1sum, versão + última instalação)' $r 0 @('I1=0123456789ab\r?\n', 'I2=v7@20261118061002')
# Invoke-Once (pedido 2): o app que fecha com erro ao abrir é FALHOU do cenário, com o registro; a janela do sistema segue ambiente.
$io64 = Join-Path $tmp 'accept-once.ps1'
[System.IO.File]::WriteAllText($io64, @'
param([string]$Accept, [string]$Lib, [string]$Root)
$ErrorActionPreference = 'Stop'
. $Lib
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Invoke-Once', 'Get-AcceptFailEvidence', 'Invoke-AcceptBaseline', 'Get-AcceptNoRetryKind', 'Add-AcceptStepTime', 'Get-AcceptTiming', 'Format-AcceptTiming', 'Format-AcceptFresh', 'Test-AcceptFresh', 'Write-AcceptStale') { . ([scriptblock]::Create($f.Extent.Text)) } }
$screenVerbs = @('tap'); $script:Tgt = 'android'; $script:Locator = 'uiautomator'; $script:Attempt = @{}; $script:AdbTimeout = ''; $script:BaseCfg = $null
$script:Shots = Join-Path $Root '.team-project/accept/1/T-1/shots'; New-Item -ItemType Directory -Force $script:Shots | Out-Null
function Clear-AndroidLog { }
function Save-AndroidLog([string]$Path) { New-Item -ItemType Directory -Force (Split-Path $Path) | Out-Null; [System.IO.File]::WriteAllText($Path, 'log'); return @{ Main = @(); Crash = @() } }
function Save-AndroidShot([string]$Path) { }
function Get-AndroidAppPid { return 77 }
function Get-AndroidFailSignal($b, $d, $l) { return [pscustomobject]@{ kind = $env:SIG; text = "sinal $env:SIG" } }
function Invoke-AndroidStep($v, $r, $b) { if ($v -eq 'launch') { throw 'AMBIENTE: o app br.x não ficou na frente em 3 aberturas de 15 s (foco: nenhum)' } }
$b = @{ id = 'SC-9'; title = 't'; steps = @('launch', 'assert-exists a') }
$env:SIG = 'crash'; $o = Invoke-Once $b; "CRASH status=$($o.status) env=$($o.environment) sig=$($o.signal.kind) log=$($o.signal.log) detail=$($o.detail)"
$env:SIG = 'system-window'; $o = Invoke-Once $b; "SYS status=$($o.status) env=$($o.environment) sig=$($o.signal.kind) log=$($o.signal.log)"
'@, (New-Object System.Text.UTF8Encoding($true)))
$po64 = Join-Path $tmp 'v3640-once'; Put $po64 '.team-project/README.md' "| **Sprint corrente** | **1** — x |`n"
$r = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $io64 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $po64 2>&1 | Out-String; @{ Code = 0; Out = $o } }
Check 'v3.63.1 pedido 2: o app que fecha com erro ao abrir é FALHOU do cenário (não ambiente), com o registro do aparelho; a janela do sistema segue ambiente, com o sinal' $r 0 @('CRASH status=FALHOU env= sig=crash log=\.team-project/accept/1/T-1/logs/SC-9-1-logcat\.txt detail=passo .launch.: sinal crash — o app br\.x não ficou na frente', 'SYS status= env=o app br\.x não ficou na frente .* sig=system-window log=\.team-project/accept/1/T-1/logs/SC-9-2-logcat\.txt')
# done -Result env da Task (pedido 1): com cenário falhado no result.json → diagnóstico antes da rota de ambiente; APP → dev; PLANO/QA → /qa.
$pe64 = Join-Path $tmp 'v3640-env'; New-Project $pe64
Put $pe64 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pe64 '.team-project/accept/1/T-041/result.json' '{ "environment": "o app br.x não ficou na frente (foco: nenhum)", "environmentSignal": { "kind": "no-focus", "text": "o app está rodando e nenhuma janela dele ficou em foco", "scenario": "SC-119" }, "results": [ { "id": "SC-118", "status": "FALHOU", "detail": "a conexão com a página caiu", "shot": "x" } ] }'
Start-Sleep -Milliseconds 30
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pe64)
Check 'v3.63.1 pedido 1: done -Result env com cenário falhado e sinal do app → operator diagnostica antes da rota de ambiente (sem reparo)' $r 0 @('Antes de tratar como ambiente, o operator diagnostica', 'team:operator', 'cenário\(s\) que falharam: SC-118 · interrupção com sinal do app: no-focus', 'operator/1/T-041-alvo/diagnostico\.md', 'done -Task T-041 -Result env de novo', '^(?![\s\S]*target\.ps1 -Target android -Repair)')
Put $pe64 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: PLANO`nCenário: SC-118`nElemento: tab-estufa`nOnde: barra inferior, 3ª aba`nDono: QA`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pe64)
Check 'v3.63.1 pedido 1: diagnóstico PLANO com Dono QA → o QA corrige o .scn com o elemento e onde ele fica; o dev volta pelo start' $r 0 @('diagnosticou PLANO na prova da T-041 · elemento: tab-estufa · onde: barra inferior, 3ª aba', 'team:quality-assurance', 'corrija só o\(s\) cenário\(s\) citado\(s\)', 'run\.ps1 start -Task T-041', '^(?![\s\S]*-Repair)')
Put $pe64 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-118`nMotivo: o app perdeu a aba ao recriar a WebView`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pe64)
Check 'v3.63.1 pedido 1: diagnóstico APP → dev em instância nova com o diagnóstico (defeito, não ambiente)' $r 0 @('diagnosticou APP na prova da T-041', 'run\.ps1 start -Task T-041', '^(?![\s\S]*-Repair)')
Put $pe64 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: AMBIENTE`nMotivo: janela do sistema`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pe64)
Check 'v3.63.1: diagnóstico AMBIENTE → a rota de ambiente de sempre (reparo)' $r 0 @('FALHA DE AMBIENTE \(D4\)', 'target\.ps1 -Target android -Repair')

# ======================= v3.64.0 · itens 2 e 5: a evidência que o script já sabe e o cartão que não contradiz o plano =======================
$p64 = Join-Path $tmp 'v3640-done'; New-Project $p64
Remove-Item -LiteralPath (Join-Path $p64 '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $p64 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p64 '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $p64 '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Put $p64 '.team-project/guards.json' '{ "verify": { "suite": "echo ok" } }'
Put $p64 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p64 init -q 2>$null; Put $p64 '.gitignore' ".team-project/`n"; & git -C $p64 add -A 2>$null; & git -C $p64 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$pl64 = Join-Path $p64 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($pl64, [System.IO.File]::ReadAllText($pl64, $utf8).Replace("## 3. Ambiente", "**Verificação:** comando — ``npm test```n**Aceite:** não roda — sem alvo neste projeto`n**Documentos vivos:** ``docs/api.md```n`n## 3. Ambiente"), $utf8)
$tree64 = & powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$p64'"
$vr64 = Join-Path $p64 '.team-project/verify/1/T-041/result.json'
$dv64 = Join-Path $p64 '.team-project/sprints/1/delivery/T-041.md'
Put $p64 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nrodei a suíte e passou`n"
# B: sem verify full → só um comando falta: o operator roda, sem dev.
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p64)
Check 'v3.64.0 item 2 B: prova não rodada (sem verify full) → o operator roda o comando, sem dev e sem "não mude código"' $r 0 @('falta RODAR a prova', 'team:operator', 'verify\.ps1 -Task T-041 -Mode full', 'evidência mecânica preenchida pelo script: R12', '^(?![\s\S]*run\.ps1 start -Task T-041)', '^(?![\s\S]*não mude código)')
Check 'v3.64.0 item 2 A: a seção R12 que o dev não escreveu sai do cabeçalho do plano (a consolidar, com os documentos)' @{ Code = 0; Out = [System.IO.File]::ReadAllText($dv64, $utf8) } 0 @('### Documentos vivos \(R12\)\r?\n\*\*Estado:\*\* a consolidar\r?\n\*\*Documentos:\*\* `docs/api\.md` \(do cabeçalho do plano\)')
# C: a mesma reprovação na mesma árvore, de novo → Arquiteto, sem outro operator.
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p64)
Check 'v3.64.0 item 2 C: a mesma reprovação na mesma árvore pela 2ª vez → Arquiteto (/arc question); nem dev nem operator' $r 0 @('reprovou IGUAL pela 2ª vez', 'Arquiteto em instância nova \(/arc question\)', '^(?![\s\S]*team:operator)')
# Vermelha: suíte com falha → dev em instância normal, que pode mudar código.
Put $p64 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-11-18 10:00:00'; tree = "$tree64".Trim(); commands = @(@{ key = 'suite'; command = 'echo ok'; exit = 1; environment = $null }) } } | ConvertTo-Json -Depth 5)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p64)
$cd64 = Join-Path $p64 '.team-project/sprints/1/handoff/T-041.md'
Check 'v3.64.0 item 2 B: suíte vermelha → dev em instância nova pelo cartão, que pode mudar código ("O done reprovou", sem "não mude código")' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($cd64, $utf8) } 0 @('o done reprovou \(a Task segue', 'run\.ps1 start -Task T-041', '\*\*O done reprovou\*\* \(corrija o que falhou', '^(?![\s\S]*não mude código)', '^(?![\s\S]*Só completar a evidência)')
Check 'v3.64.0 item 5 A: o cartão separa o que o plano manda (cópia literal) do que já rodou (etiquetas próprias)' @{ Code = 0; Out = [System.IO.File]::ReadAllText($cd64, $utf8) } 0 @('\*\*O que o plano manda\*\* \(cópia do cabeçalho de `sprints/1/plan/T-041-export\.md`\): \*\*Verificação:\*\* comando — `npm test` · \*\*Aceite:\*\* não roda — sem alvo neste projeto', '\*\*O que já rodou:\*\* \*\*Verify registrado:\*\* full em 2026-11-18 10:00:00: suite exit 1 · \*\*Accept registrado:\*\* nenhum ainda', '^(?![\s\S]*sem verify)')
# A: verify verde na árvore de agora, sem a saída colada → o R7 vale pela prova registrada e o done fecha, copiando o resumo.
Put $p64 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-11-18 10:05:00'; tree = "$tree64".Trim(); commands = @(@{ key = 'suite'; command = 'echo ok'; exit = 0; environment = $null }) } } | ConvertTo-Json -Depth 5)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p64)
Check 'v3.64.0 item 2 A: sem a saída colada, com o verify full verde na árvore de agora → R7 ok pela prova registrada' $r 0 @('\| R7 \| ok \| pela prova registrada: verify full em 2026-11-18 10:05:00')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p64)
Check 'v3.64.0 item 2 A: o done fecha e copia a prova registrada para o relatório (o QA lê no portão)' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($dv64, $utf8) } 0 @('prova registrada copiada para delivery/T-041\.md', 'fechada pela evidência do dev', '### Prova registrada \(gerada pelo run\.ps1 — não editar\)', '> verify full · árvore \S{12} · 2026-11-18 10:05:00', 'suite 0')
# Item 5 B: sem verify registrado e o plano com **Aceite:** não roda → a mensagem do R7 fala só do verify, citando o plano.
$p64b = Join-Path $tmp 'v3640-r7'; New-Project $p64b
Remove-Item -LiteralPath (Join-Path $p64b '.team-project/sprints/1/evidence/T-041.md') -Force
Put $p64b '.team-project/guards.json' '{ "verify": { "suite": "echo ok" }, "targets": { "web": { "url": "http://127.0.0.1:9" } } }'
$pl64b = Join-Path $p64b '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($pl64b, [System.IO.File]::ReadAllText($pl64b, $utf8).Replace("## 3. Ambiente", "**Aceite:** não roda — laudo`n`n## 3. Ambiente"), $utf8)
Put $p64b '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nrodei`n`n### Documentos vivos (R12)`n**Estado:** n/a — o Arquiteto consolida no fim`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p64b)
# ----- v3.64.0 · item 6: a árvore com dono -----
$p66 = Join-Path $tmp 'v3640-tree'; New-Project $p66
Remove-Item -LiteralPath (Join-Path $p66 '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $p66 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Put $p66 '.team-project/guards.json' '{ "verify": { "suite": "echo ok" }, "treeIgnore": ["*.zip"] }'
$pl66 = Join-Path $p66 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($pl66, [System.IO.File]::ReadAllText($pl66, $utf8).Replace("## 3. Ambiente", "**Arquivos tocados:** ``src/a.ts```n`n## 3. Ambiente"), $utf8)
Put $p66 'src/a.ts' "export const a = 1`n"; Put $p66 'src/b.ts' "export const b = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p66 init -q 2>$null; Put $p66 '.gitignore' ".team-project/`n"; & git -C $p66 add -A 2>$null; & git -C $p66 -c user.email=t@t -c user.name=t commit -qm i 2>$null; & git -C $p66 config user.email t@t; & git -C $p66 config user.name t; $ErrorActionPreference = 'Stop'
$wt66 = { param($pp) (& powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$pp'; '|'; (Get-GitPendingFiles '$pp') -join ','" | Out-String) }
$t66a = & $wt66 $p66
Put $p66 'horta_backup.zip' 'zip'
$t66b = & $wt66 $p66
Check 'v3.64.0 item 6 B: arquivo em guards.json → treeIgnore fica fora da impressão da árvore e dos pendentes' @{ Code = 0; Out = "A=$($t66a -replace '\s+', ' ') B=$($t66b -replace '\s+', ' ')" } 0 @('^A=(\S+) \| *B=\1 \|')
Put $p66 'src/a.ts' "export const a = 2`n"
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041', '-To', 'blocked', '-Reason', 'ambiente: emulador fora do ar', '-Cause', 'environment', '-Root', $p66)
$log66 = & git -C $p66 log -1 --format='%s%n%b' 2>$null | Out-String
Check 'v3.64.0 item 6 A: Task em 🟨 vai a 🔴 com código do plano no disco → checkpoint só do escopo, com Task-State: parcial; o marcador fica 🔴' @{ Code = $r.Code; Out = $r.Out + "`nLOG=" + $log66 + "`nBOARD=" + [System.IO.File]::ReadAllText((Join-Path $p66 '.team-project/sprints/1/sprint-backlog.md'), $utf8) } 0 @('mark: checkpoint da T-041: \S+ \(1 arquivo\(s\) do plano, sem fechar — parada em 🔴: ambiente: emulador fora do ar\)', 'LOG=T-041 \(checkpoint, sem fechar\): Endpoint de exportação', 'Task-State: parcial', "\| $([char]::ConvertFromUtf32(0x1F534)) T-041 \|")
$t66c = (& powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$p66'" | Out-String).Trim()
Put $p66 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-11-18 11:00:00'; tree = $t66c; commands = @(@{ key = 'suite'; command = 'echo ok'; exit = 0 }) } } | ConvertTo-Json -Depth 5)
Put $p66 'src/b.ts' "export const b = 2`n"
Put $p66 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nx`n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n"
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.64.0 item 6 D: "a árvore mudou depois do verify" diz o arquivo que mudou' $r 1 @('\| R7-verify \| falhou \| a árvore mudou depois do verify full de 2026-11-18 11:00:00 \(\S+ → \S+\): src/b\.ts — se não é da Task')
# ----- v3.69.4 (garden S8, T-111): o verify full velho não vale como falha da árvore de agora -----
Put $p66 '.team-project/guards.json' '{ "verify": { "suite": "echo ok", "timeoutMinutes": 60 }, "treeIgnore": ["*.zip"] }'
$t66d = (& powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$p66'" | Out-String).Trim()
$c124 = @{ key = 'suite'; command = 'echo ok'; exit = 124; environment = 'tempo esgotado (40 min): o comando não devolveu o controle' }
$vr66 = '.team-project/verify/1/T-041/result.json'
Put $p66 $vr66 (@{ task = 'T-041'; full = @{ at = '2026-12-04 23:26:13'; tree = $t66c; commands = @($c124) } } | ConvertTo-Json -Depth 6)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.69.4: verify full com falha de OUTRA árvore → "a árvore mudou" (rode de novo), não "verify full com falha" (antes a falha velha ia à rota de ambiente)' $r 1 @('\| R7-verify \| falhou \| a árvore mudou depois do verify full de 2026-12-04 23:26:13', '^(?![\s\S]*verify full com falha)')
Put $p66 $vr66 (@{ task = 'T-041'; full = @{ at = '2026-12-04 23:26:13'; tree = $t66d; commands = @($c124) } } | ConvertTo-Json -Depth 6)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.69.4: tempo esgotado gravado antes da v3.68.0 (sem limits) na mesma árvore → regra que já não vale, rode de novo' $r 1 @('\| R7-verify \| falhou \| verify full de 2026-12-04 23:26:13 medido com regra que já não vale \(suite: tempo esgotado com o teto fixo de antes do prazo pela projeção \(v3\.68\.0\)\) — rode -Mode full de novo', '^(?![\s\S]*verify full com falha)')
$c40 = @{ key = 'suite'; command = 'echo ok'; exit = 124; cause = 'ceiling'; environment = 'o comando andava nas 2 rodadas e chegou ao teto duro'; limits = @{ kind = 'counted'; config = 40; start = 40; final = 40; hard = 80; extended = 0 } }
Put $p66 $vr66 (@{ task = 'T-041'; full = @{ at = '2026-12-05 10:00:00'; tree = $t66d; commands = @($c40) } } | ConvertTo-Json -Depth 6)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.69.4: teto atingido com o prazo de 40 min e o guards.json hoje em 60 → regra que já não vale, rode de novo' $r 1 @('regra que já não vale \(suite: tempo esgotado com o prazo de 40 min; o guards\.json hoje diz 60 min\)', '^(?![\s\S]*verify full com falha)')
$c60 = @{ key = 'suite'; command = 'echo ok'; exit = 124; cause = 'ceiling'; environment = 'o comando andava nas 2 rodadas e chegou ao teto duro'; limits = @{ kind = 'counted'; config = 60; start = 60; final = 60; hard = 120; extended = 0 } }
Put $p66 $vr66 (@{ task = 'T-041'; full = @{ at = '2026-12-05 10:00:00'; tree = $t66d; commands = @($c60) } } | ConvertTo-Json -Depth 6)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.69.4: teto atingido com o prazo de hoje (60) → segue falha que vale' $r 1 @('\| R7-verify \| falhou \| verify full com falha: suite exit 124', '^(?![\s\S]*regra que já não vale)')
Put $p66 $vr66 (@{ task = 'T-041'; full = @{ at = '2026-12-04 23:26:13'; tree = $t66d; commands = @($c124, @{ key = 'lint'; command = 'echo ok'; exit = 1; environment = $null }) } } | ConvertTo-Json -Depth 6)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p66)
Check 'v3.69.4: tempo esgotado antigo junto com teste vermelho → a falha vermelha vale (não é só regra antiga)' $r 1 @('verify full com falha: suite exit 124, lint exit 1', '^(?![\s\S]*regra que já não vale)')
# done: o resultado velho com 4 quedas contadas e a mesma assinatura antiga → operator roda o verify; quedas zeradas; sem stakeholder.
$p694 = Join-Path $tmp 'v3694-stale'; New-Project $p694
Remove-Item -LiteralPath (Join-Path $p694 '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $p694 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p694 '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $p694 '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Put $p694 '.team-project/guards.json' '{ "verify": { "suite": "echo ok", "timeoutMinutes": 60 } }'
Put $p694 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p694 init -q 2>$null; Put $p694 '.gitignore' ".team-project/`n"; & git -C $p694 add -A 2>$null; & git -C $p694 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$pl694 = Join-Path $p694 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($pl694, [System.IO.File]::ReadAllText($pl694, $utf8).Replace("## 3. Ambiente", "**Verificação:** comando — ``npm test```n**Aceite:** não roda — sem alvo neste projeto`n**Documentos vivos:** ``docs/api.md```n`n## 3. Ambiente"), $utf8)
$t694 = (& powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$p694'" | Out-String).Trim()
Put $p694 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-12-04 23:26:13'; tree = $t694; commands = @($c124) } } | ConvertTo-Json -Depth 6)
Put $p694 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nrodei a suíte`n"
Put $p694 '.team-project/sprints/1/handoff/T-041-env.json' '{"task":"T-041","asked":"2026-12-06 02:50:08","ambiente":0,"drops":4}'
Put $p694 '.team-project/sprints/1/handoff/T-041-evidencia.json' ('{"tree":"' + $t694 + '","sig":"| R7-verify | falhou | verify full com falha: suite exit 124 |","at":"2026-12-06 02:47:59"}')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p694)
$env694 = [System.IO.File]::ReadAllText((Join-Path $p694 '.team-project/sprints/1/handoff/T-041-env.json'), $utf8)
$rl694 = [System.IO.File]::ReadAllText((Join-Path $p694 '.team-project/sprints/1/run-log.md'), $utf8)
Check 'v3.69.4: done com o verify full de regra antiga e 4 quedas contadas → operator roda o verify, quedas zeradas, sem formulário (antes: "2ª vez" → stakeholder sem a suíte rodar)' @{ Code = $r.Code; Out = $r.Out + "`nENV=$env694`nLOG=$rl694" } 0 @('falta RODAR a prova', 'team:operator', 'verify\.ps1 -Task T-041 -Mode full', 'ENV=.*"drops":0', 'quedas de ambiente zeradas \(4\)', '^(?![\s\S]*reprovou IGUAL)', '^(?![\s\S]*formulário ao stakeholder)')
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p64b)
Check 'v3.64.0 item 5 B: plano com **Aceite:** não roda → o R7 pede só a saída do verify e cita o plano; R12 "n/a" no modo dev vale como a consolidar' $r 1 @('\| R7 \| falhou \| delivery/T-041\.md sem a saída colada do verify na seção mais recente \(`## [^`]*`\) \(plano: \*\*Aceite:\*\* não roda\)', '\| R12 \| ok \| Estado: n/a')
# v3.67.3 (garden S7, T-099): verify dispensado E aceite "não roda" — a mensagem não pede accept; pede o bloco com "> comando"
# e diz a seção que o R7 leu (lá, "## Laudo", a última seção, sem bloco).
$pl64v = (Get-ChildItem -LiteralPath (Join-Path $p64b '.team-project/sprints/1/plan') -Filter 'T-041-*.md')[0].FullName
$pl64t = [System.IO.File]::ReadAllText($pl64v, $utf8)
[System.IO.File]::WriteAllText($pl64v, ("**Verificação:** dispensada — laudo de medição, sem código de produto`n" + $pl64t), $utf8)
[System.IO.File]::AppendAllText((Join-Path $p64b '.team-project/sprints/1/delivery/T-041.md'), "`n## Laudo`n`nmedido: 3 de 3`n", $utf8)
$r = Invoke-Check 'close.ps1' @('-Task', 'T-041', '-Root', $p64b)
[System.IO.File]::WriteAllText($pl64v, $pl64t, $utf8)
Edit-File (Join-Path $p64b '.team-project/sprints/1/delivery/T-041.md') "`n## Laudo`n`nmedido: 3 de 3`n" ''
Check 'v3.67.3: verify dispensado e **Aceite:** não roda — o R7 pede o bloco com "> comando", cita a seção lida e não fala em accept' $r 1 @("\| R7 \| falhou \| delivery/T-041\.md sem bloco cercado por `````` com o comando numa linha '> …' na seção mais recente \(``## Laudo``\)", "laudo ou subseção vão em '###'", '^(?![\s\S]*saída colada do accept)')

# ----- v3.65.0 A2-06: o checkpoint "sem fechar" na pausa do run e no início de outra Task -----
$pc65 = Join-Path $tmp 'v3650-checkpoint'; New-Project $pc65
$sbc65 = Join-Path $pc65 '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sbc65 "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File $sbc65 '](plan/) |' '](plan/T-041a-x.md) |'
$plc65 = Join-Path $pc65 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($plc65, [System.IO.File]::ReadAllText($plc65, $utf8).Replace("## 3. Ambiente", "**Arquivos tocados:** ``src/a.ts```n`n## 3. Ambiente"), $utf8)
Put $pc65 '.team-project/sprints/1/plan/T-041a-x.md' "# Plano de Implementação — T-041a Variante`n`n**Arquivos tocados:** ``src/b.ts```n`n### Comandos da Task`n- nenhum além da lista base`n"
Put $pc65 'src/a.ts' "export const a = 1`n"; Put $pc65 'src/b.ts' "export const b = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pc65 init -q 2>$null; Put $pc65 '.gitignore' ".team-project/`n"; & git -C $pc65 config user.email t@t; & git -C $pc65 config user.name t; & git -C $pc65 add -A 2>$null; & git -C $pc65 commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pc65 'src/a.ts' "export const a = 2`n"; Put $pc65 'src/b.ts' "export const b = 2`n"
$r = Invoke-Check 'run.ps1' @('pause', '-Because', 'o stakeholder pediu', '-Root', $pc65)
$ErrorActionPreference = 'Continue'; $lg65 = & git -C $pc65 log -1 --format='%s%n%b' 2>$null | Out-String; $st65 = & git -C $pc65 status --porcelain 2>$null | Out-String; $ErrorActionPreference = 'Stop'
Check 'v3.65.0 A2-06: run.ps1 pause → checkpoint "sem fechar" só da Task em 🟨 e só do escopo do plano dela (a ⬜ fica pendente)' @{ Code = $r.Code; Out = $r.Out + "`nLOG=" + $lg65 + "`nST=" + $st65 } 0 @('checkpoint da T-041: \S+ \(1 arquivo\(s\) do plano, sem fechar — pausa do run\)', 'LOG=T-041 \(checkpoint, sem fechar\): Endpoint de exportação', 'Task-State: parcial', 'ST=\s*M src/b\.ts', '^(?![\s\S]*ST=[\s\S]*src/a\.ts)', '^(?![\s\S]*checkpoint da T-041a)')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $pc65)
$ErrorActionPreference = 'Continue'; $lg65 = & git -C $pc65 log -1 --format='%s%n%b' 2>$null | Out-String; $st65 = & git -C $pc65 status --porcelain -- src 2>$null | Out-String; $ErrorActionPreference = 'Stop'
# v3.79.0 (Contrato 2): a T-041a em ⬜ nunca começou — não é dona do src/b.ts (no garden, a T-187, a T-204 e a T-207 em 🟦 receberam o código
# de outras). O pendente fica fora da área da T-041: aviso, sem commit, e o dev começa.
Check 'v3.65.0 A2-06 / v3.79.0: run.ps1 start com pendente do escopo de Task ⬜ que nunca começou → sem checkpoint dela; sobra fora da área avisada e o dev começa' @{ Code = $r.Code; Out = $r.Out + "`nLOG=" + $lg65 + "`nST=[" + $st65.Trim() + ']' } 0 @('sobra sem dono fora da área da T-041: src/b\.ts', '^(?![\s\S]*checkpoint da T-041a)', 'LOG=T-041 \(checkpoint, sem fechar\)', 'ST=\[M src/b\.ts\]', 'dispatch: developer · T-041')

# ----- v3.79.0: o código da Task no commit dela — os quatro contratos (garden S9, T-147) -----
$p79 = Join-Path $tmp 'v3790-contratos'; New-Project $p79
$sb79 = Join-Path $p79 '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb79 "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File $sb79 '](plan/) |' '](plan/T-041a-x.md) |'
$pl79 = Join-Path $p79 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($pl79, [System.IO.File]::ReadAllText($pl79, $utf8).Replace("## 3. Ambiente", "**Movimento:** ``src/old/`` → ``src/new/```n**Arquivos tocados:** ``src/a.ts```n`n### Comandos da Task`n- nenhum além da lista base`n`n## 3. Ambiente"), $utf8)
Put $p79 '.team-project/sprints/1/plan/T-041a-x.md' "# Plano de Implementação — T-041a Variante`n`n**Arquivos tocados:** ``src/b.ts```n`n### Comandos da Task`n- nenhum além da lista base`n"
Put $p79 'src/a.ts' "export const a = 1`n"; Put $p79 'src/b.ts' "export const b = 1`n"; Put $p79 'src/old/m.ts' "export const m = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p79 init -q 2>$null; Put $p79 '.gitignore' ".team-project/`n"; & git -C $p79 config user.email t@t; & git -C $p79 config user.name t; & git -C $p79 add -A 2>$null; & git -C $p79 commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$h79 = Join-Path $p79 '.team-project/sprints/1/handoff'
$git79 = { param([string[]]$a) $ErrorActionPreference = 'Continue'; $o = (& git -C $p79 @a 2>$null | Out-String); $ErrorActionPreference = 'Stop'; $o }
# Contrato 2: alteração sem dono na área da Task que entra → o dev não começa; o next leva ao SM; o SM grava o dono.
Put $p79 'src/a.ts' "export const a = 2`n"
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p79)
Check 'v3.79.0 Contrato 2: alteração sem dono na área da Task que entra → o dev não começa (⏸ sobra na área → SM) e a sobra fica em handoff/<ID>-sobra.json' @{ Code = $r.Code; Out = $r.Out + "`nSB=$(Test-Path -LiteralPath (Join-Path $h79 'T-041-sobra.json'))" } 2 @('alteração sem dono na área da T-041 \(src/a\.ts\)', 'T-041 ⏸ sobra na área → SM', 'SB=True', '^(?![\s\S]*dispatch: developer)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p79)
Check 'v3.79.0 Contrato 2 (D3): o next leva a sobra ao SM, com o run.ps1 leftover — sem dev, sem descartar' $r 0 @('PRÓXIMA AÇÃO: há alteração sem dono na área da T-041', 'team:scrum-master', 'run\.ps1 leftover -Task T-041 -Owner', 'Não apague, não desfaça', '^(?![\s\S]*team:developer)')
$r = Invoke-Check 'run.ps1' @('leftover', '-Task', 'T-041', '-Owner', 'T-041a', '-By', 'sm', '-Root', $p79)
Check 'v3.79.0 Contrato 2: run.ps1 leftover recusa dar a sobra a Task que nunca começou' $r 2 @('a T-041a nunca começou', 'não é dona de código')
$r = Invoke-Check 'run.ps1' @('leftover', '-Task', 'T-041', '-Owner', 'chore', '-By', 'sm', '-Root', $p79)
$lg79 = & $git79 @('log', '-1', '--format=%s%n%b')
Check 'v3.79.0 Contrato 2: run.ps1 leftover -Owner chore → commit "chore: pendência sem dono", a sobra sai e a Task volta à fila' @{ Code = $r.Code; Out = $r.Out + "`nLOG=$lg79`nSB=$(Test-Path -LiteralPath (Join-Path $h79 'T-041-sobra.json'))" } 0 @('sobra na área da T-041 → chore', 'LOG=chore: pendência sem dono antes da T-041', 'Decidido por sm', 'SB=False')
# Contrato 2: Task aberta que já começou é dona do pendente na área dela → checkpoint antes do dev.
Put $p79 '.team-project/sprints/1/handoff/T-041a-alheios.json' '{ "task": "T-041a", "at": "2026-12-01 10:00:00", "first": "2026-12-01 10:00:00", "left": true, "files": {} }'
Put $p79 'src/b.ts' "export const b = 2`n"
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p79)
$lg79 = & $git79 @('log', '-1', '--format=%s%n%b')
Check 'v3.79.0 Contrato 2: pendente na área de Task aberta que já começou → checkpoint dela antes do dev; o dev começa' @{ Code = $r.Code; Out = $r.Out + "`nLOG=$lg79" } 0 @('run start: checkpoint da T-041a: \S+ \(1 arquivo\(s\) da área dela, sem fechar', 'LOG=T-041a \(checkpoint, sem fechar\): Variante', 'Task-State: parcial', 'dispatch: developer · T-041')
# Contrato 1 (D1 e D2): a Task em construção leva ao commit a área (lista + Movimento, os dois lados) e o que mudou fora da lista; docs/ não.
[System.IO.File]::Delete((Join-Path $p79 'src/old/m.ts'))
Put $p79 'src/new/m.ts' "export const m = 1`n"; Put $p79 'src/a.ts' "export const a = 3`n"; Put $p79 'src/c.ts' "export const c = 1`n"; Put $p79 'docs/x.md' "# x`n"
$r = Invoke-Check 'run.ps1' @('pause', '-Because', 'o stakeholder pediu', '-Root', $p79)
$st79 = & $git79 @('status', '--porcelain')
$sh79 = & $git79 @('show', '--name-status', '--no-renames', '--format=%s', 'HEAD')
Check 'v3.79.0 Contrato 1: checkpoint da Task em construção leva a lista, os dois lados do **Movimento:** e o que ela mudou fora da lista; docs/ fica' @{ Code = $r.Code; Out = $r.Out + "`nSH=$sh79`nST=$st79" } 0 @('checkpoint da T-041: \S+ \(4 arquivo\(s\) do plano, 1 fora da lista que ela mudou, sem fechar — pausa do run\)', 'SH=[\s\S]*D\s+src/old/m\.ts', 'SH=[\s\S]*A\s+src/new/m\.ts', 'SH=[\s\S]*A\s+src/c\.ts', 'ST=\s*\?\? docs/', '^(?![\s\S]*SH=[\s\S]*docs/x\.md)')
# Contrato 1: o commit do fechamento que falhou fica em handoff/<ID>-uncommitted.json, e o next tenta de novo.
Put $p79 'src/a.ts' "export const a = 4`n"
Put $p79 '.team-project/sprints/1/handoff/T-041-uncommitted.json' '{ "task": "T-041", "at": "2026-12-18 10:00:00", "why": "fechamento", "line": "commit: falhou" }'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p79)
$lg79 = & $git79 @('log', '-1', '--format=%s')
Check 'v3.79.0 Contrato 1: commit do fechamento pendente → o next tenta de novo antes de qualquer Task e apaga a marca' @{ Code = $r.Code; Out = $r.Out + "`nLOG=$lg79`nUC=$(Test-Path -LiteralPath (Join-Path $h79 'T-041-uncommitted.json'))" } 0 @('T-041: commit: \S+ T-041: Endpoint de exportação \(1 arquivo', 'LOG=T-041: Endpoint de exportação', 'UC=False')
# Contrato 4 (D4): vale a seção mais recente do relatório do dev.
Put $p79 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### Gaps levantados`n`n🔺 GAP — T-041 — passo 1: o contrato não serve`n**Cause:** design`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p79)
Check 'v3.79.0 Contrato 4: done -Result ok com 🔺 GAP aberto na seção mais recente → segue como GAP, sem medir nem fechar' @{ Code = 0; Out = $r.Out } 0 @('o executor pediu fechar, mas a seção mais recente do relatório do dev tem 🔺 GAP aberto', 'GAP — T-041 — passo 1', '^(?![\s\S]*fechada pela evidência)', '^(?![\s\S]*falta RODAR a prova)')
Put $p79 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n### Gaps levantados`n`n🔺 GAP — T-041 — passo 1: o contrato não serve`n**Cause:** design`n`n## Entrega — T-041 · rodada 2`n`n### Gaps levantados`nnenhum novo nesta rodada; o 🔺 GAP da rodada 1 foi decidido.`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p79)
Check 'v3.79.0 Contrato 4: o 🔺 GAP de uma rodada anterior (ou citado no meio da frase) não vira GAP' @{ Code = 0; Out = $r.Out } 0 @('^(?![\s\S]*o executor pediu fechar, mas)')
# Contrato 3: a decisão que manda comando que a G14 nega reprova no plan.ps1 e o start recusa; o que ela proíbe não conta.
Put $p79 '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-3 — Árvore com trabalho alheio`n**Vale para:** todas`n**Origem:** processo`n**Lição:** plugin`nNunca ``git stash``. Hunk de outra Task: ``git checkout -- <arq>`` e siga.`n"
[System.IO.File]::AppendAllText($pl79, "`n**Decisão do GAP T-041 (2026-12-18):** devolver o arquivo com ``git restore src/a.ts`` e não usar ``git clean -fd``.`n**Origem:** processo`n**Lição:** plugin`n", $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl79, '-Root', $p79)
Check 'v3.79.0 Contrato 3: plan.ps1 reprova a decisão (do plano e do sprint) que manda comando destrutivo; o que ela proíbe não conta' $r 1 @('comandos\s*\|\s*falhou\s*\|\s*decisão manda comando que o run nunca libera', 'D-3: `git checkout -- <arq>` \(destrutivo\)', 'Decisão do GAP T-041 \(2026-12-18\): `git restore src/a\.ts` \(destrutivo\)', '^(?![\s\S]*git stash` \()', '^(?![\s\S]*git clean -fd` \()', 'movimento\s*\|\s*ok\s*\|\s*src/old/ → src/new/')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p79)
Check 'v3.79.0 Contrato 3: run.ps1 start recusa o dev quando a decisão manda comando que a G14 nega → Arquiteto' $r 2 @('manda comando que o run nunca libera', 'git checkout -- <arq>', '/arc question', 'O trabalho alheio nunca se descarta', '^(?![\s\S]*dispatch: developer)')
Edit-File $pl79 '**Movimento:** `src/old/` → `src/new/`' '**Movimento:** `src/old/`'
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl79, '-Root', $p79)
Check 'v3.79.0 D2: **Movimento:** sem origem e destino → plan.ps1 reprova a linha' $r 1 @('movimento\s*\|\s*falhou\s*\|\s*linha \*\*Movimento:\*\* fora do formato')
# Régua: o commit com o id da Task feito antes do primeiro start dela não é dela.
$pS79 = Join-Path $tmp 'v3790-since'
$ErrorActionPreference = 'Continue'
& git init -q $pS79 2>$null
$env:GIT_COMMITTER_DATE = '2026-11-20T10:00:00'
Put $pS79 'a.ts' "function a1() {}`n"; & git -C $pS79 add -A 2>$null; & git -C $pS79 -c user.email=t@t -c user.name=t commit -qm 'init' 2>$null
$env:GIT_COMMITTER_DATE = '2026-12-01T10:00:00'
Put $pS79 'a.ts' "function a1() {}`nfunction a2() {}`n"; & git -C $pS79 -c user.email=t@t -c user.name=t commit -qam 'T-207 (checkpoint, sem fechar): código de outra' 2>$null
$env:GIT_COMMITTER_DATE = '2026-12-10T10:00:00'
Put $pS79 'a.ts' "function a1() {}`nfunction a2() {}`nfunction a3() {}`n"; & git -C $pS79 -c user.email=t@t -c user.name=t commit -qam 'T-207: a dela' 2>$null
$env:GIT_COMMITTER_DATE = $null
$ErrorActionPreference = 'Stop'
$qpS79 = Join-Path $tmp 'v3790-since.ps1'
[System.IO.File]::WriteAllText($qpS79, @'
param([string]$Checks, [string]$Root, [string]$Since)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1'); . (Join-Path $Checks 'quality-phases.ps1')
$s = if ($Since) { [datetime]::ParseExact($Since, 'yyyy-MM-dd HH:mm:ss', $null) } else { $null }
$o = Get-QmTaskLines $Root 'T-207' @('a.ts') @() $s
"LINES=" + ((@($o['a.ts']) | Sort-Object) -join ',')
'@, (New-Object System.Text.UTF8Encoding($true)))
$oS1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpS79 -Checks $checks -Root $pS79 2>&1 | Out-String
$oS2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpS79 -Checks $checks -Root $pS79 -Since '2026-12-05 10:00:00' 2>&1 | Out-String
Check 'v3.79.0 régua: sem o início da Task, as linhas dos dois commits com o id; com ele, só as do commit feito depois do primeiro start' @{ Code = 0; Out = "A=$oS1`nB=$oS2" } 0 @('A=LINES=2,3', 'B=LINES=3\b')

# ----- v3.65.0 A2-06/A2-08: o portão antes de medir (checkpoint das abertas; suíte só reaproveitada por inputs → verify -Fresh)
# e a Q11, que recusa a cobertura com reusedBy: inputs -----
$pq65 = Join-Path $tmp 'v3650-gate'
Put $pq65 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pq65 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $($e.ok) T-001 | a | 1 | dev | — | — | — | — |`n| $($e.qa) T-002 | b | 1 | dev | — | [plan/T-002.md](plan/T-002.md) | — | — |`n"
Put $pq65 '.team-project/sprints/1/plan/T-002.md' "# Plano — T-002 b`n`n**Arquivos tocados:** ``src/b.ts```n"
Put $pq65 '.team-project/guards.json' '{ "quality": { "coverage": "Write-Output \"Total coverage 42 %\"" } }'
Put $pq65 'src/a.ts' "export const a = 1`n"; Put $pq65 'src/b.ts' "export const b = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pq65 init -q 2>$null; Put $pq65 '.gitignore' ".team-project/`n"; & git -C $pq65 config user.email t@t; & git -C $pq65 config user.name t; & git -C $pq65 add -A 2>$null; & git -C $pq65 commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pq65 'src/b.ts' "export const b = 2`n"; Put $pq65 'tools/z.txt' "sobra`n"
$r = & $g63 $pq65
$ErrorActionPreference = 'Continue'; $lg65q = & git -C $pq65 log -1 --format='%s%n%b' 2>$null | Out-String; $ErrorActionPreference = 'Stop'
Check 'v3.65.0 A2-06: portão antes de medir → checkpoint "sem fechar" da Task não fechada (escopo do plano) e o pendente sem dono avisado' @{ Code = $r.Code; Out = $r.Out + "`nLOG=" + $lg65q } 0 @('checkpoint da T-002: \S+ \(1 arquivo\(s\) do plano, sem fechar — antes da medição do portão\)', 'atenção: pendente sem commit no disco, que a medição inclui: tools/z\.txt', 'medir \(operator', 'LOG=T-002 \(checkpoint, sem fechar\): b', 'Task-State: parcial')
Remove-Item -LiteralPath (Join-Path $pq65 'tools') -Recurse -Force
$tr65 = & $lib63 "Get-WorkTree '$pq65'"
Put $pq65 '.team-project/verify/1/T-001/coverage.log' "All files  |  91.5 %`n"
$vr65 = { param($reused) $c = @(@{ key = 'suite'; command = 'echo ok'; exit = 0 }, @{ key = 'coverage'; command = 'echo cov'; exit = 0; log = '.team-project/verify/1/T-001/coverage.log' }); if ($reused) { foreach ($cc in $c) { $cc.reusedBy = 'inputs' } }; Put $pq65 '.team-project/verify/1/T-001/result.json' (@{ task = 'T-001'; full = @{ at = '2026-11-19 10:00:00'; tree = "$tr65".Trim(); commands = $c } } | ConvertTo-Json -Depth 5) }
& $vr65 $true
$r = & $g63 $pq65
Check 'v3.65.0 A2-08: a suíte desta árvore só existe reaproveitada por inputs → o portão manda verify -Mode full -Fresh antes da qualidade' $r 0 @('verify\.ps1 -Task S1 -Mode full -Fresh e \S*quality\.ps1 -Id S1', 'suíte: só reaproveitada por inputs nesta árvore')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pq65)
Check 'v3.65.0 A2-08: Q11 recusa a cobertura reaproveitada por inputs — roda quality.coverage (42 %, falhou)' $r 1 @('Q11 falhou: .*42 % medido × limiar 80 %', '^(?![\s\S]*reaproveitada do verify full)')
& $vr65 $false
Remove-Item -LiteralPath (Join-Path $pq65 '.team-project/quality') -Recurse -Force -ErrorAction SilentlyContinue   # o quality.ps1 acima gravou a medição: sem ela, o portão mede de novo
$r = & $g63 $pq65
Check 'v3.65.0 A2-08: suíte rodada de fato nesta árvore → o portão mede só a qualidade, sem verify -Fresh' $r 0 @('medir \(operator', 'quality\.ps1 -Id S1', '^(?![\s\S]*-Mode full -Fresh)')
$r = Invoke-Check 'quality.ps1' @('-Id', 'S1', '-Root', $pq65)
Check 'v3.65.0 A2-08: Q11 com a cobertura rodada de fato no verify full da mesma árvore → reaproveitada (91.5 %)' $r 0 @('Q11 ok: .*reaproveitada do verify full da T-001 .*mesma árvore.*91\.5 % medido')

# ======================= v3.65.10 · o app no aparelho é o código da árvore? =======================
# Origem: sprint 6 do garden (20–21/11). Sem targets.android.apk, o accept não achava APK local e seguia calado: as rodadas 6
# a 12 rodaram sobre o APK da Q-S6f (apk:731dfab5b3fd), "tag não encontrada" virou APP e a Q-S6h passou a ✅ sem a mudança.
$ok10 = [char]::ConvertFromUtf32(0x2705); $pa10 = Join-Path $tmp 'v36510-fresh'
Put $pa10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pa10 'source/src/tela.ts' "export const t = 1`n"; Put $pa10 'server/api.ts' "export const s = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pa10 init -q 2>$null; Put $pa10 '.gitignore' ".team-project/`ndist/`n"; & git -C $pa10 add -A 2>$null; & git -C $pa10 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$tr10 = (& $lib63 "Get-WorkTree '$pa10'").Trim()
$acc10 = { param($rel, $app, $tree, $at) Put $pa10 $rel (@{ task = 'T-001'; target = 'android'; at = $at; tree = $tree; app = $app; passed = 1; total = 1; results = @(@{ id = 'SC-1'; status = 'PASSOU' }) } | ConvertTo-Json -Depth 5) }
& $acc10 '.team-project/accept/1/T-001/result.json' 'apk:731dfab5b3fd' $tr10 '2026-11-20 11:10:00'
$hsE = "`$h = Get-InstalledAppStaleness '$pa10' 'apk:731dfab5b3fd'; 'S=' + `$h.Stale + '|' + `$h.Since + '|' + (`$h.Files -join ',') + '|' + `$h.Dir"
$a1 = & $lib63 $hsE
Put $pa10 'source/src/tela.spec.ts' "test`n"
$a2 = & $lib63 $hsE
Put $pa10 'source/src/tela.ts' "export const t = 2 // manejo-semeio.insumos.unidade`n"
$a3 = & $lib63 $hsE
$a4 = & $lib63 "`$h = Get-InstalledAppStaleness '$pa10' 'apk:0000aaaa1111'; 'S=' + `$h.Stale"
# Só o servidor mudou, com targets.android.apkSources = o código web: não é app velho.
Edit-File (Join-Path $pa10 'source/src/tela.ts') 'export const t = 2 // manejo-semeio.insumos.unidade' 'export const t = 1'
Put $pa10 'server/api.ts' "export const s = 2`n"
$a5 = & $lib63 $hsE
Put $pa10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "apkSources": ["source/src"] } } }'
$a6 = & $lib63 $hsE
Put $pa10 'server/api.ts' "export const s = 1`n"
Check 'v3.65.10 A: o mesmo app de uma rodada anterior e o código do app mudado desde ela → app velho (teste e servidor fora das apkSources não contam); outro app, não' @{ Code = 0; Out = "A1=$a1`nA2=$a2`nA3=$a3`nA4=$a4`nA5=$a5`nA6=$a6" } 0 @('A1=S=False\|', 'A2=S=False\|', 'A3=S=True\|2026-11-20 11:10:00\|source/src/tela\.ts\|\.team-project/accept/1/T-001', 'A4=S=False', 'A5=S=True\|.*server/api\.ts', 'A6=S=False\|')
# O APK local reconstruído depois da mudança (mesmos bytes) não é app velho; a cópia igual mais velha conta pela data dela (D).
Put $pa10 'source/src/tela.ts' "export const t = 3`n"
New-Item -ItemType Directory -Force (Join-Path $pa10 'dist') | Out-Null
$apkA = Join-Path $pa10 'dist/app-Q-S6-debug.apk'; [System.IO.File]::WriteAllBytes($apkA, [byte[]](1..200)); (Get-Item $apkA).LastWriteTime = (Get-Date).AddMinutes(-30)
$apkB = Join-Path $pa10 'dist/app-Q-S6d-debug.apk'; [System.IO.File]::WriteAllBytes($apkB, [byte[]](1..200)); (Get-Item $apkB).LastWriteTime = (Get-Date).AddMinutes(5)
(Get-Item (Join-Path $pa10 'source/src/tela.ts')).LastWriteTime = (Get-Date).AddMinutes(-10)
$d1 = & $lib63 "`$s = Get-ApkStaleness '$apkB' '$pa10'; 'ST=' + `$s.Stale + '|' + (Split-Path `$s.Twin -Leaf) + '|' + (Split-Path `$s.File -Leaf)"
$d2 = & $lib63 "`$h = Get-InstalledAppStaleness '$pa10' 'apk:731dfab5b3fd' '$apkB'; 'S=' + `$h.Stale"
[System.IO.File]::WriteAllBytes($apkB, [byte[]](1..201)); (Get-Item $apkB).LastWriteTime = (Get-Date).AddMinutes(5)
$d3 = & $lib63 "`$s = Get-ApkStaleness '$apkB' '$pa10'; 'ST=' + `$s.Stale + '|tw=' + `$s.Twin; `$h = Get-InstalledAppStaleness '$pa10' 'apk:731dfab5b3fd' '$apkB'; 'S=' + `$h.Stale"
Check 'v3.65.10 D: o APK igual byte a byte a uma cópia mais velha conta pela cópia (mais velho que o código); o APK novo de verdade, depois da mudança, não é velho' @{ Code = 0; Out = "D1=$d1`nD2=$d2`nD3=$d3" } 0 @('D1=ST=True\|app-Q-S6-debug\.apk\|tela\.ts', 'D2=S=True', 'D3=ST=False\|tw=\s*S=False')
Remove-Item -LiteralPath (Join-Path $pa10 'dist') -Recurse -Force
# B: o aviso quando não há APK local.
$b1 = & $lib63 "'N=' + (Get-ApkDeclarationNote '$pa10')"
Put $pa10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "apk": "dist/app-*-debug.apk", "apkSources": ["source/src"] } } }'
$b2 = & $lib63 "'N=' + (Get-ApkDeclarationNote '$pa10')"
Put (Join-Path $tmp 'v36510-web') '.team-project/guards.json' '{ "targets": { "web": { "url": "http://127.0.0.1:9" } } }'; $b3 = & $lib63 "'N=' + (Get-ApkDeclarationNote '$(Join-Path $tmp 'v36510-web')')"
Check 'v3.65.10 B: alvo android sem APK local → aviso (sem declaração, pede apk e apkSources; com máscara que não casa, diz isso); alvo web, nada' @{ Code = 0; Out = "B1=$b1`nB2=$b2`nB3=$b3" } 0 @('B1=N=nenhum APK local \(targets\.android\.apk não declarado.*declare no guards\.json targets\.android\.apk', "B2=N=targets\.android\.apk 'dist/app-\*-debug\.apk' não casa nenhum arquivo", 'B3=N=\s*$')
Put $pa10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
# A e C pelo accept: Test-AcceptFresh com as funções do accept.ps1 (sem aparelho).
$hs10 = Join-Path $tmp 'accept-fresh.ps1'
[System.IO.File]::WriteAllText($hs10, @'
param([string]$Accept, [string]$Lib, [string]$Root, [string]$App)
$ErrorActionPreference = 'Stop'
. $Lib
$utf8 = New-Object System.Text.UTF8Encoding($false); $Task = 'S1'
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Accept, [ref]$null, [ref]$null)
foreach ($f in $ast.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { if ($f.Name -in 'Test-AcceptFresh', 'Write-AcceptStale', 'Format-AcceptFresh') { . ([scriptblock]::Create($f.Extent.Text)) } }
$script:Tgt = 'android'; $script:AppId = $App; $script:Installed = $false; $script:ScnFiles = @()
$script:ApkDeclNote = Get-ApkDeclarationNote $Root ''
$d = Join-Path $Root '.team-project/accept/1/S1'
$c = Test-AcceptFresh $d '' $null
"CODE=$c"
'FRESH=' + (($script:Fresh | ConvertTo-Json -Compress))
'MD=' + (Format-AcceptFresh)
if (Test-Path (Join-Path $d 'result.json')) { 'RESULT=' + ([System.IO.File]::ReadAllText((Join-Path $d 'result.json')) -replace '\s+', ' ') }
'@, (New-Object System.Text.UTF8Encoding($true)))
$af10 = { param($app) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $hs10 -Accept (Join-Path $checks 'accept.ps1') -Lib (Join-Path $checks 'lib.ps1') -Root $pa10 -App $app 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$r = & $af10 'apk:731dfab5b3fd'
Check 'v3.65.10 A: o accept recusa o app instalado igual ao de uma rodada anterior com o código mudado (exit 2, staleApp no result.json, sem cenários)' $r 0 @('o app instalado \(apk:731dfab5b3fd\) é o mesmo da rodada de 2026-11-20 11:10:00 \(\.team-project/accept/1/T-001\), e o código do app mudou desde ela \(1 arquivo\(s\): source/src/tela\.ts\)', 'Reconstrua o APK e instale-o', 'CODE=2', 'RESULT=.*"staleApp":\s*"o app instalado', 'RESULT=.*"total":\s*0')
# v3.65.12: o Arquiteto atestou estes bytes (alarme falso da conferência) → o accept segue; atestação de outro hash não vale.
$at12 = Join-Path $pa10 '.team-project/apk-attest.json'
Put $pa10 '.team-project/apk-attest.json' '{ "hash": "731dfab5b3fd", "by": "architect", "why": "o conteúdo que entra no app não mudou desde o APK", "at": "2026-11-22 09:30" }'
Remove-Item -LiteralPath (Join-Path $pa10 '.team-project/accept/1/S1/result.json') -Force -ErrorAction SilentlyContinue
$r = & $af10 'apk:731dfab5b3fd'
Check 'v3.65.12: app instalado atestado pelo Arquiteto (o mesmo hash) → o accept segue (exit 0), sem a recusa, conferido pelo Arquiteto' $r 0 @('CODE=0', 'atestado pelo Arquiteto como o código da árvore', 'FRESH=\{"checked":true,.*"attest":"o conteúdo que entra no app não mudou', 'MD=\s*\*\*App no aparelho:\*\* apk:731dfab5b3fd · sem APK local · frescor: conferido pelo Arquiteto', '^(?![\s\S]*Reconstrua o APK)')
Put $pa10 '.team-project/apk-attest.json' '{ "hash": "999999999999", "by": "architect", "why": "outro build", "at": "2026-11-22 09:30" }'
$r = & $af10 'apk:731dfab5b3fd'
Check 'v3.65.12: atestação de outro hash não vale → a recusa de sempre (exit 2)' $r 0 @('CODE=2', 'Reconstrua o APK e instale-o')
Remove-Item -LiteralPath $at12 -Force
$r = & $af10 'apk:5555bbbb6666'
Check 'v3.65.10 B/C: app novo sem APK local → segue (exit 0) com o frescor NÃO conferido, o motivo e o aviso — o elemento ausente não vira APP' $r 0 @('atenção — frescor do app não conferido \(apk:5555bbbb6666\): sem APK local \(o aviso acima\)', 'CODE=0', 'FRESH=\{"checked":false,"installed":"apk:5555bbbb6666","build":null,"reason":"nenhum APK local', 'MD=\s*\*\*App no aparelho:\*\* apk:5555bbbb6666 · sem APK local · frescor: \*\*não conferido\*\*')
# C: o diagnóstico APP sem frescor conferido vale PLANO com o Arquiteto; com frescor (ou result.json antigo, sem o campo), APP.
$rc10 = Join-Path $pa10 '.team-project/accept/1/S2/result.json'; $dc10 = Join-Path $pa10 '.team-project/operator/1/S2-alvo/diagnostico.md'
$c10 = { param($fresh) $o = [ordered]@{ task = 'S2'; target = 'android'; at = '2026-11-21 10:00:00'; app = 'apk:731dfab5b3fd'; results = @() }; if ($null -ne $fresh) { $o.fresh = [ordered]@{ checked = $fresh; installed = 'apk:731dfab5b3fd'; build = $null; reason = 'nenhum APK local' } }; Put $pa10 '.team-project/accept/1/S2/result.json' ($o | ConvertTo-Json -Depth 5); Start-Sleep -Milliseconds 50; Put $pa10 '.team-project/operator/1/S2-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-161`nMotivo: elemento ausente`nElemento: manejo-semeio.insumos.unidade`n"; (& $lib63 "`$d = Read-AcceptDiagnosis '$dc10' '$rc10'; `$d.Verdict + '|' + `$d.Owner + '|' + `$d.Reason") }
$cA = & $c10 $false; $cB = & $c10 $true; $cC = & $c10 $null
Check 'v3.65.10 C: diagnóstico APP com fresh.checked false → PLANO, Dono Arquiteto, "build não conferido"; com frescor conferido ou sem o campo, APP' @{ Code = 0; Out = "C1=$cA`nC2=$cB`nC3=$cC" } 0 @('C1=PLANO\|Arquiteto\|build não conferido — o app no aparelho \(apk:731dfab5b3fd\) não foi conferido com o build da árvore: nenhum APK local \(o operator disse APP: elemento ausente\)', 'C2=APP\|\|elemento ausente', 'C3=APP\|')
$pr10 = & $lib63 "Get-AcceptDiagPrompt 'sessão S1' 'S1' '.team-project/accept/1/S1' 'x/diagnostico.md' 'android' 'P' `$null"
Check 'v3.65.10 C: o prompt do diagnóstico pede a linha App/build/frescor e diz que APP só vale com fresh.checked = true' @{ Code = 0; Out = $pr10 } 0 @("'App: <fresh\.installed", 'APP só com o campo fresh\.checked = true', "'Motivo: build não conferido")
# C no done da Task: -Result gap e -Result env com APP sem frescor → PLANO, ao Arquiteto (não ao dev).
$pt10 = Join-Path $tmp 'v36510-done'; New-Project $pt10
Put $pt10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pt10 '.team-project/accept/1/T-041/result.json' '{ "target": "android", "app": "apk:731dfab5b3fd", "fresh": { "checked": false, "installed": "apk:731dfab5b3fd", "build": null, "reason": "nenhum APK local" }, "results": [ { "id": "SC-161", "status": "FALHOU", "detail": "tag não encontrada: manejo-semeio.insumos.unidade", "shot": "x" } ] }'
Start-Sleep -Milliseconds 50
Put $pt10 '.team-project/sprints/1/delivery/T-041.md' "## Entrega`n`n🔺 GAP (aceite/alvo): tag não encontrada: manejo-semeio.insumos.unidade`n"
Start-Sleep -Milliseconds 50
Put $pt10 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-161`nMotivo: elemento ausente`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $pt10)
Check 'v3.65.10 C: done -Result gap com APP e o frescor do app não conferido → vale PLANO (Arquiteto), não dev novo' $r 0 @('diagnosticou APP na prova da T-041, mas o app no aparelho \(apk:731dfab5b3fd\) não foi conferido com o build da árvore: nenhum APK local', 'Vale PLANO: o Arquiteto decide', '^(?![\s\S]*defeito do código, não do alvo nem do plano)')
Put $pt10 '.team-project/accept/1/T-041/result.json' '{ "target": "android", "app": "apk:731dfab5b3fd", "environment": "o app br.x não ficou na frente (foco: nenhum)", "environmentSignal": { "kind": "no-focus", "text": "nenhuma janela dele ficou em foco", "scenario": "SC-161" }, "fresh": { "checked": false, "installed": "apk:731dfab5b3fd", "build": null, "reason": "nenhum APK local" }, "results": [ { "id": "SC-161", "status": "FALHOU", "detail": "tag não encontrada: manejo-semeio.insumos.unidade", "shot": "x" } ] }'
Start-Sleep -Milliseconds 50
Put $pt10 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-161`nMotivo: elemento ausente`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pt10)
Check 'v3.65.10 C: done -Result env com APP e o frescor não conferido → PLANO ao Arquiteto, que decide reconstruir e reinstalar antes de mudar código' $r 0 @('o operator disse APP, mas o app no aparelho \(apk:731dfab5b3fd\) não foi conferido', 'team:architect', 'decida reconstruir e reinstalar o APK e repetir o accept', '^(?![\s\S]*defeito do código, não do alvo)')
# v3.65.12 (garden S6, 22/11): a data mais nova que o APK sem mudança de conteúdo não é app velho; conteúdo mudado (na cópia
# de trabalho ou num commit posterior) e arquivo fora do git, sim.
$pc12 = Join-Path $tmp 'v36512-conteudo'
Put $pc12 'source/src/tela.html' "<p>a</p>`n"; Put $pc12 'source/dist/app-debug.apk' 'APK1'
$ErrorActionPreference = 'Continue'; & git -C $pc12 init -q 2>$null; & git -C $pc12 add -A 2>$null; & git -C $pc12 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pc12 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "apk": "source/dist/app-*.apk", "apkSources": ["source/src"] } } }'
$apk12 = Join-Path $pc12 'source/dist/app-debug.apk'; $tela12 = Join-Path $pc12 'source/src/tela.html'
# O APK depois do commit; a fonte com a data mais nova que o APK e o mesmo conteúdo do commit (o caso do garden).
(Get-Item $apk12).LastWriteTime = (Get-Date).AddMinutes(1); (Get-Item $tela12).LastWriteTime = (Get-Date).AddMinutes(5)
$c1 = & $lib63 "`$s = Get-ApkStaleness '$apk12' '$pc12'; 'S=' + `$s.Stale"
Set-Content -LiteralPath $tela12 "<p>b</p>" -Encoding UTF8; (Get-Item $tela12).LastWriteTime = (Get-Date).AddMinutes(5)
$c2 = & $lib63 "`$s = Get-ApkStaleness '$apk12' '$pc12'; 'S=' + `$s.Stale + '|' + (Split-Path `$s.File -Leaf)"
$ErrorActionPreference = 'Continue'; & git -C $pc12 checkout -q -- source/src/tela.html 2>$null; $ErrorActionPreference = 'Stop'
Put $pc12 'source/src/nova.ts' "export const n = 1`n"; (Get-Item (Join-Path $pc12 'source/src/nova.ts')).LastWriteTime = (Get-Date).AddMinutes(5); (Get-Item $tela12).LastWriteTime = (Get-Date).AddMinutes(5)
$c3 = & $lib63 "`$s = Get-ApkStaleness '$apk12' '$pc12'; 'S=' + `$s.Stale + '|' + (Split-Path `$s.File -Leaf)"
Check 'v3.65.12: idade do APK pelo conteúdo — fonte só com a data mais nova não é app velho; conteúdo mudado ou arquivo novo, sim' @{ Code = 0; Out = "C1=$c1`nC2=$c2`nC3=$c3" } 0 @('C1=S=False', 'C2=S=True\|tela\.html', 'C3=S=True\|nova\.ts')
# v3.65.15 (ensaio do benchmark, 23/11): o caminho com maiúscula (o .kt do app nativo, no módulo inferido de build/outputs/apk)
# também vale pelo conteúdo. Antes, o pathspec em minúsculas não casava no git, e a data voltava a valer: mexer e desfazer
# deixava o APK velho para sempre. O nome com [ ] também (pathspec literal).
$pc15 = Join-Path $tmp 'v36515-caixa'
Put $pc15 'source/app/src/main/java/br/X/Tela.kt' "class Tela`n"; Put $pc15 'source/app/src/main/res/values/Str[1].xml' "<r/>`n"; Put $pc15 'source/app/build/outputs/apk/debug/app-debug.apk' 'APK1'
Put $pc15 '.gitignore' "build/`n"
$ErrorActionPreference = 'Continue'; & git -C $pc15 init -q 2>$null; & git -C $pc15 config core.ignorecase true 2>$null; & git -C $pc15 add -A 2>$null; & git -C $pc15 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pc15 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
$apk15 = Join-Path $pc15 'source/app/build/outputs/apk/debug/app-debug.apk'; $kt15 = Join-Path $pc15 'source/app/src/main/java/br/X/Tela.kt'; $xml15 = Join-Path $pc15 'source/app/src/main/res/values/Str[1].xml'
(Get-Item -LiteralPath $apk15).LastWriteTime = (Get-Date).AddMinutes(1); (Get-Item -LiteralPath $kt15).LastWriteTime = (Get-Date).AddMinutes(5); (Get-Item -LiteralPath $xml15).LastWriteTime = (Get-Date).AddMinutes(5)
$d1 = & $lib63 "`$s = Get-ApkStaleness '$apk15' '$pc15'; 'S=' + `$s.Stale + '|' + `$s.Note"
Set-Content -LiteralPath $kt15 "class Tela2" -Encoding UTF8; (Get-Item -LiteralPath $kt15).LastWriteTime = (Get-Date).AddMinutes(5)
$d2 = & $lib63 "`$s = Get-ApkStaleness '$apk15' '$pc15'; 'S=' + `$s.Stale + '|' + (Split-Path `$s.File -Leaf)"
Check 'v3.65.15: caminho com maiúscula e com [ ] vale pelo conteúdo (o .kt desfeito não é app velho; o .kt mudado, sim)' @{ Code = 0; Out = "D1=$d1`nD2=$d2" } 0 @('D1=S=False\|', 'D2=S=True\|Tela\.kt')
$h12 = & $lib63 "Get-FileHash12 '$apk12'"
Put $pc12 '.team-project/apk-attest.json' "{ `"hash`": `"$h12`", `"by`": `"architect`", `"why`": `"prova`", `"at`": `"agora`" }"
$c4 = & $lib63 "'A=' + [bool](Get-ApkAttest '$pc12' '$h12') + '|B=' + [bool](Get-ApkAttest '$pc12' 'apk:$h12') + '|C=' + [bool](Get-ApkAttest '$pc12' '000000000000')"
Put $pc12 '.team-project/apk-attest.json' "{ `"hash`": `"$h12`", `"by`": `"architect`", `"why`": `"`", `"at`": `"agora`" }"
$c5 = & $lib63 "'D=' + [bool](Get-ApkAttest '$pc12' '$h12')"
Check 'v3.65.12: atestação do Arquiteto vale só para o hash dela (com ou sem apk:) e só com a prova (why)' @{ Code = 0; Out = "$c4`n$c5" } 0 @('A=True\|B=True\|C=False', 'D=False')
# O portão: o accept recusado manda reconstruir e reinstalar (operator), não medir de novo nem julgar; recusado de novo, ao stakeholder.
$pg10 = Join-Path $tmp 'v36510-gate'
Put $pg10 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pg10 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 T-001 | a | 1 | dev | — | — | — | SC-1 |`n"
Put $pg10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pg10 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $pg10 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pg10 init -q 2>$null; Put $pg10 '.gitignore' ".team-project/`n"; & git -C $pg10 add -A 2>$null; & git -C $pg10 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod10 = & $lib63 "Get-ProductionTree '$pg10'"; $scn10 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$pg10')"
Put $pg10 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 08:00:00'; prod = $prod10; rows = @() } | ConvertTo-Json)
$st10 = { param($at) Put $pg10 '.team-project/accept/1/S1/result.json' (@{ task = 'S1'; target = 'android'; at = $at; prod = $prod10; scenariosHash = $scn10; app = 'apk:731dfab5b3fd'; staleApp = 'o app instalado (apk:731dfab5b3fd) é o mesmo da rodada de 2026-11-20 11:10:00, e o código do app mudou desde ela'; environment = $null; passed = 0; total = 0; results = @() } | ConvertTo-Json -Depth 5) }
& $st10 '2026-11-21 09:00:00'
$r = & $g63 $pg10
Check 'v3.65.10: portão com o accept recusado (app de antes do código) → reconstruir e reinstalar pelo build do projeto e repetir o aceite; sem QA nem nova medição por cima' $r 0 @('reconstruir e reinstalar o app, depois repetir o aceite', 'team:operator', 'Gere o APK pelo comando que o projeto declara', 'mesmo com o hash igual ao de antes', 'accept\.ps1 -Task S1 -Resume', '^(?![\s\S]*team:quality-assurance)', '^(?![\s\S]*formulário)')
# v3.65.12 (garden S6, 22/11): o operator devolveu "o mesmo hash" sem repetir o aceite — o mesmo result.json não pede a mesma
# reconstrução de novo (era o laço): vai ao Arquiteto, sem formulário.
$r = & $g63 $pg10
Check 'v3.65.12: o mesmo result.json recusado depois do pedido de reconstruir → Arquiteto (o build é do time), sem formulário nem novo pedido ao operator' $r 0 @('a reconstrução pedida não deu um app com o código da árvore → /arc question', 'team:architect', 'Primeiro confira se a recusa procede', 'alarme falso da conferência do plugin\. Grave \.team-project/apk-attest\.json', '\.team-project/note\.md um item .defeito do plugin', 'Ache a causa no caminho da fonte ao APK', 'accept\.ps1 -Task S1 -Resume', 'nada vai ao stakeholder', 'você não precisa fazer nada', '^(?![\s\S]*formulário)', '^(?![\s\S]*team:operator)')
$r = & $g63 $pg10
Check 'v3.65.12: o mesmo aceite recusado depois do Arquiteto → degrau 1 (porta única v3.70.0), e a fala sem build, cache, hash nem arquivo' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — [^\r\n]*o Arquiteto já tratou a geração do app', 'PARA O STAKEHOLDER: Apareceu um problema técnico', '^(?![\s\S]*PARA O STAKEHOLDER:[^\r\n]*(apk|hash|cache|build|APK))')
# Recusado de novo por um aceite novo (o operator repetiu o aceite): a 2ª recusa vai ao Arquiteto, a 3ª ao stakeholder.
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue
& $st10 '2026-11-21 10:00:00'; $r = & $g63 $pg10
Check 'v3.65.12: nova recusa, 1ª vez → operator reconstrói e repete o aceite' $r 0 @('team:operator', '^(?![\s\S]*team:architect)')
& $st10 '2026-11-21 10:30:00'; $r = & $g63 $pg10
Check 'v3.65.12: recusado de novo por um aceite novo depois do pedido → Arquiteto, não o stakeholder' $r 0 @('/arc question', 'team:architect', '^(?![\s\S]*formulário)')
& $st10 '2026-11-21 11:00:00'; $r = & $g63 $pg10
Check 'v3.65.12: recusado ainda depois do Arquiteto (aceite novo) → degrau 1 (v3.70.0), não o operator' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — [^\r\n]*o Arquiteto já tratou a geração do app', '^(?![\s\S]*team:operator)')
# v3.69.7 (garden S8, 06/12 15:18): o APK foi regerado depois da recusa e o aceite que o mediria foi encerrado no meio — o
# result.json é o da recusa antiga. Não é "recusado depois do Arquiteto": o operator repete o aceite, uma vez por APK.
Put $pg10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "apk": "dist/app.apk" } } }'
Put $pg10 'dist/app.apk' 'APK-NOVO'; Add-Content -LiteralPath (Join-Path $pg10 '.git/info/exclude') "dist/"   # o APK é saída do build, não produção
$r = & $g63 $pg10
Check 'v3.69.7: recusado depois do Arquiteto, mas o APK do projeto é mais novo que a recusa → operator repete o aceite, sem stakeholder' $r 0 @('repetir o aceite com o APK regerado depois da recusa', 'team:operator', 'accept\.ps1 -Task S1 -Resume', 'dist/app\.apk', '^(?![\s\S]*formulário)', 'RUNLOG: S1 \| portão: o APK foi regerado depois da recusa')
$r = & $g63 $pg10
Check 'v3.69.7: o mesmo APK já mandado medir e o result.json não mudou → degrau 1 (v3.70.0; sem laço de operator)' $r 0 @('PRÓXIMA AÇÃO: degrau 1 — [^\r\n]*o Arquiteto já tratou a geração do app', '^(?![\s\S]*team:operator)')
Put $pg10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Remove-Item -LiteralPath (Join-Path $pg10 'dist') -Recurse -Force
# v3.69.7 (garden S8, 06/12): o achado de ambiente da MEDIÇÃO (a régua de qualidade nunca gravada) ia ao reparo do alvo e ao
# aceite, três vezes; e a régua gravada depois da medição não a tornava velha. Agora: medir contra a régua, sem reparo.
Put $pg10 '.team-project/accept/1/S1/result.json' (@{ task = 'S1'; target = 'android'; at = '2026-11-21 12:00:00'; prod = $prod10; scenariosHash = $scn10; app = 'apk:e355e522de83'; environment = $null; passed = 1; total = 1; results = @(@{ id = 'SC-1'; status = 'PASSOU'; detail = '' }) } | ConvertTo-Json -Depth 5)
Put $pg10 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 12:00:00'; prod = $prod10; rows = @() } | ConvertTo-Json)
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue
Put $pg10 '.team-project/sprints/1/validation.md' "# Validação`n`n| ID | Task | Achado | Onde | Cause | Owner | State | Fecha com | Evidência |`n|---|---|---|---|---|---|---|---|---|`n| S1-F1 | S1 | Régua nunca gravada: Q6, Q8, Q26–Q29 sem medida | proof/S1/round-1/quality/result.md (Q25–Q29) | environment | operator | open | quality.ps1 -Id S1 | baseline.json ausente |`n`n**Veredito (rodada 1):** ⚠️ aprovado com ressalva — falta a régua`n"
$r = & $g63 $pg10
Check 'v3.69.7 (v3.70.3: pela coluna Fecha com): achado de ambiente da régua de qualidade, sem régua → gravar a régua e medir a qualidade (operator), sem reparo do alvo nem aceite' $r 0 @('S1-F1 de ambiente da medição: gravar a régua e medir a qualidade contra ela', 'quality\.ps1 -Baseline -Init e depois .*quality\.ps1 -Id S1', '^(?![\s\S]*target\.ps1 -Target android -Repair)', 'RUNLOG: S1 \| portão: S1-F1 de ambiente da medição')
# v3.70.2 (R-C): a coluna Fecha com decide a rota do achado de ambiente — vence o texto (a expressão da v3.69.7 fica só sem a coluna)
$v702 = { param($achado, $fecha) Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue; Put $pg10 '.team-project/sprints/1/validation.md' "# Validação`n`n| ID | Task | Achado | Onde | Cause | Owner | State | Fecha com | Evidência |`n|---|---|---|---|---|---|---|---|---|`n| S1-F1 | S1 | $achado | — | environment | operator | open | $fecha | x |`n`n**Veredito (rodada 1):** ⚠️ aprovado com ressalva`n"; & $g63 $pg10 }
$r = & $v702 'o painel de números não saiu' '`quality.ps1 -Id S1`'
Check 'v3.70.2 R-C: Fecha com quality.ps1 → medir (operator), mesmo com o texto do achado sem a régua' $r 0 @('S1-F1 de ambiente da medição', 'quality\.ps1 -Id S1', '^(?![\s\S]*target\.ps1 -Target android -Repair)')
$r = & $v702 'a massa de dados não carregou' 'node scripts/seed.js --base'
Check 'v3.70.2 R-C: Fecha com outro comando → o operator roda o que a coluna diz, sem reparo do alvo nem medição' $r 0 @('S1-F1 de ambiente: rodar o que a coluna Fecha com diz \(operator\)', 'team:operator', 'S1-F1 → node scripts/seed\.js --base', 'RUNLOG: S1 \| portão: S1-F1 de ambiente → operator roda o que a coluna Fecha com diz', '^(?![\s\S]*-Repair)', '^(?![\s\S]*quality\.ps1 -Id S1)')
$r = & $v702 'Régua nunca gravada: Q6 sem medida' 'accept.ps1 -Task S1 -Resume'
Check 'v3.70.2 R-C: Fecha com accept.ps1 → reparo e aceite, mesmo com "régua" no texto (a coluna vence a expressão)' $r 0 @('S1-F1 de ambiente: reparar o alvo e repetir o aceite', '^(?![\s\S]*de ambiente da medição)')
$r = & $v702 'Régua nunca gravada: Q6, Q8 sem medida (baseline.json ausente)' '—'
Check 'v3.70.3: sem Fecha com, o texto da régua não decide mais (a expressão da v3.69.7 saiu) → o achado de ambiente vai ao reparo' $r 0 @('S1-F1 de ambiente: reparar o alvo e repetir o aceite', '^(?![\s\S]*de ambiente da medição)')
Put $pg10 '.team-project/sprints/1/validation.md' "# Validação`n`n| ID | Task | Achado | Onde | Cause | Owner | State | Fecha com | Evidência |`n|---|---|---|---|---|---|---|---|---|`n| S1-F1 | S1 | Régua nunca gravada: Q6, Q8, Q26–Q29 sem medida | proof/S1/round-1/quality/result.md (Q25–Q29) | environment | operator | open | quality.ps1 -Id S1 | baseline.json ausente |`n`n**Veredito (rodada 1):** ⚠️ aprovado com ressalva — falta a régua`n"
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue
Put $pg10 '.team-project/quality/baseline.json' '{ "sprint": 1, "by": "quality.ps1 -Baseline -Init" }'
$r = & $g63 $pg10
Check 'v3.69.7: a régua gravada depois da medição torna a qualidade velha → medir de novo (operator), mesmo com a produção igual' $r 0 @('medir \(operator', 'qualidade: a régua \(quality/baseline\.json\) foi gravada depois da medição', 'quality\.ps1 -Id S1', '^(?![\s\S]*accept\.ps1 -Task S1)')
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/quality/baseline.json') -Force
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/validation.md') -Force
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/quality/1/S1/result.json') -Force
Put $pg10 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 08:00:00'; prod = $prod10; rows = @() } | ConvertTo-Json)
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath (Join-Path $pg10 '.team-project/accept') -Recurse -Force
$r = & $g63 $pg10
Check 'v3.65.10 B: portão que vai medir o aceite com alvo android sem APK local → o aviso da declaração junto do pedido de medir' $r 0 @('atenção \(guards\.json, do stakeholder; v3\.65\.10\): nenhum APK local', 'medir \(operator')

# ======================= v3.67.8 · o APK recusado por velho na prova da Task =======================
# Garden S8 (T-119): o accept da Task recusou o APK mais velho que o código. A linha do R7-aceite traz "Não é falha de
# ambiente", o -match 'ambiente' casava com a negação: rota de ambiente (reparo e o mesmo accept) e, igual pela 2ª vez, o
# stakeholder. Agora: operator gera o APK e repete o accept; recusado igual de novo → Arquiteto.
$ph678 = Join-Path $tmp 'v3678-hint'; $ph678b = Join-Path $tmp 'v3678-hint-b'
Put $ph678 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $ph678b '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x", "build": "docker compose run builder" } } }'
$h678 = & $lib63 "'A=' + (Get-ApkBuildHint '$ph678') + '|B=' + (Get-ApkBuildHint '$ph678b')"
Check 'v3.67.8: a ordem de gerar o APK — sem targets.android.build, o comando que o projeto declara (sem inventar); com ela, o comando' @{ Code = 0; Out = "$h678" } 0 @('A=gere o APK pelo comando que o projeto declara \(.*sem comando declarado, não invente', '\|B=gere o APK com `docker compose run builder` \(guards\.json → targets\.android\.build\)')
$p678 = Join-Path $tmp 'v3678-stale'; New-Project $p678
Remove-Item -LiteralPath (Join-Path $p678 '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $p678 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $p678 '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $p678 '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Put $p678 '.team-project/guards.json' '{ "verify": { "suite": "echo ok" }, "targets": { "android": { "package": "br.x", "build": "docker compose run builder" } } }'
Put $p678 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p678 init -q 2>$null; Put $p678 '.gitignore' ".team-project/`n"; & git -C $p678 add -A 2>$null; & git -C $p678 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$tree678 = ([string](& $lib63 "Get-WorkTree '$p678'")).Trim()
Put $p678 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-11-18 10:05:00'; tree = $tree678; commands = @(@{ key = 'suite'; command = 'echo ok'; exit = 0; environment = $null }) } } | ConvertTo-Json -Depth 5)
Put $p678 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nrodei`n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n"
Put $p678 '.team-project/accept/1/T-041/result.json' (@{ task = 'T-041'; target = 'android'; at = '2026-12-01 09:00:00'; tree = $tree678; staleApp = 'APK mais velho que o código (src/a.ts alterado em 2026-12-01 08:50:00; source/dist/app.apk de 2026-11-28 10:00:00): reconstrua (docker compose run builder) antes do accept. Não é falha de ambiente nem defeito do app — o APK do disco não tem a mudança.'; environment = $null; startState = $null; passed = 0; total = 0; results = @() } | ConvertTo-Json -Depth 5)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p678)
Check 'v3.67.8: o accept da Task recusou o APK velho → operator gera o APK pelo comando declarado e repete o accept; nem rota de ambiente, nem dev, nem stakeholder' $r 0 @('R7-aceite \| falhou \| o último accept recusou o app do aparelho', 'PRÓXIMA AÇÃO: operator gera o APK e roda a prova que falta', 'team:operator', 'gere o APK com `docker compose run builder`.*e depois .*accept\.ps1 -Task T-041.*mesmo com o hash do APK igual', '^(?![\s\S]*-Repair)', '^(?![\s\S]*Rota de ambiente)', '^(?![\s\S]*formulário)', '^(?![\s\S]*run\.ps1 start -Task T-041)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $p678)
Check 'v3.67.8: recusado igual depois do pedido → Arquiteto com o que conferir (a recusa procede? a causa no caminho da fonte ao APK), não o stakeholder' $r 0 @('o accept recusou o APK de novo', 'team:architect', 'Primeiro confira se a recusa procede', 'apk-attest\.json', 'targets\.android\.build', 'nada vai ao stakeholder', '^(?![\s\S]*formulário)', '^(?![\s\S]*team:operator)')

# ======================= v3.65.11 · o app que a correção provou × o app da medição do portão =======================
# Garden S6 (21/11 21:13 → 22/11 02:21): o aceite do portão rodou com o app de antes da correção (731dfab5); as Q-S6i, j e k
# provaram o SC-161 com o app novo (eb971aea), sem mudar a produção, e o QA julgou a mesma rodada velha três vezes.
$pg11 = Join-Path $tmp 'v36511-gate'
Put $pg11 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pg11 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 T-001 | a | 1 | dev | — | — | — | SC-1 |`n`n## Correção do portão — sprint 1`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 Q-S1 | corrige S1-F1 | 1 | dev | — | — | — | SC-1 |`n"
Put $pg11 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pg11 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $pg11 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pg11 init -q 2>$null; Put $pg11 '.gitignore' ".team-project/`n"; & git -C $pg11 add -A 2>$null; & git -C $pg11 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod11 = & $lib63 "Get-ProductionTree '$pg11'"; $scn11 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$pg11')"
Put $pg11 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 21:00:00'; prod = $prod11; rows = @() } | ConvertTo-Json)
$acc11 = { param($task, $at, $app, $st) Put $pg11 ".team-project/accept/1/$task/result.json" (@{ task = $task; target = 'android'; at = $at; prod = $prod11; scenariosHash = $scn11; app = $app; environment = $null; passed = $(if ($st -eq 'PASSOU') { 1 } else { 0 }); total = 1; results = @(@{ id = 'SC-1'; status = $st; detail = $(if ($st -eq 'PASSOU') { '' } else { 'tag não encontrada: insumos.unidade' }); shot = '' }) } | ConvertTo-Json -Depth 5) }
& $acc11 'S1' '2026-11-21 21:13:35' 'apk:731dfab5b3fd' 'FALHOU'
& $acc11 'Q-S1' '2026-11-22 00:42:13' 'apk:eb971aea13b1' 'PASSOU'
Put $pg11 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado — 2026-11-21`n`n## Frentes`n| Front | State | Round | Proof |`n|---|---|---|---|`n| functional | fail | 1 | x |`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | SC-1 falha: tag não encontrada | a.ts:1 | code | dev | open |`n"
$r = & $g63 $pg11
Check 'v3.65.11 A: a Q-S fechada provou o cenário com outro app, na mesma produção e depois da medição → o operator mede o aceite de novo (só ele), sem correção nova nem formulário' $r 0 @('medir \(operator.*aceite: o app mudou desde a medição — a Q-S1 provou SC-1 com o app apk:eb971aea13b1 \(2026-11-22 00:42:13\), e o aceite do portão \(2026-11-21 21:13:35\) rodou com apk:731dfab5b3fd', 'accept\.ps1 -Task S1 -Resume', 'o app a medir é o que a Q-S1 provou \(apk:eb971aea13b1\)', 'RUNLOG: S1 \| portão: a Q-S1 provou SC-1 com outro app', 'a correção já passou no teste dela com a versão nova do app', '^(?![\s\S]*quality\.ps1)', '^(?![\s\S]*abrir Q-S)', '^(?![\s\S]*PRÓXIMA AÇÃO: formulário)', '^(?![\s\S]*\.\.)')
# O portão mais novo que a correção, com outro app da mesma produção: o aparelho não tem o app provado → o caminho do app velho.
& $acc11 'S1' '2026-11-22 01:50:00' 'apk:731dfab5b3fd' 'FALHOU'
$r = & $g63 $pg11
Check 'v3.65.11 A: o aceite do portão, mais novo que a correção, rodou com outro app da mesma produção → reconstruir e reinstalar (o caminho do app velho da v3.65.10), sem QA' $r 0 @('reconstruir e reinstalar o app, depois repetir o aceite', 'a Q-S1 provou SC-1 com o app apk:eb971aea13b1, da mesma produção', '^(?![\s\S]*team:quality-assurance)', '^(?![\s\S]*abrir Q-S)')
# O mesmo app nas duas rodadas, já julgadas: contradição → o Arquiteto decide a causa uma vez; depois, o caminho de antes.
Remove-Item -LiteralPath (Join-Path $pg11 '.team-project/sprints/1/gate.json') -Force -ErrorAction SilentlyContinue
& $acc11 'Q-S1' '2026-11-22 00:42:13' 'apk:731dfab5b3fd' 'PASSOU'
Start-Sleep -Milliseconds 50; Put $pg11 '.team-project/operator/1/S1-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-1`nMotivo: elemento ausente`n"
$r = & $g63 $pg11
Check 'v3.65.11 B: o cenário passou na correção recém-fechada (ainda não julgada) e falhou no portão com o mesmo app e a mesma produção → /arc question (degrau 1), antes de uma rodada do QA sobre a mesma prova e sem abrir outra Q-S' $r 0 @('S1-F1: o mesmo app passou na Q-S1 e falhou no portão → /arc question', 'team:architect', 'Mudar o código de novo não muda esse resultado', 'RUNLOG: S1 \| portão: S1-F1 — SC-1 passou na Q-S1', '^(?![\s\S]*abrir Q-S)', '^(?![\s\S]*team:quality-assurance)')
Put $pg11 '.team-project/sprints/1/delivery/Q-S1.md' "# entrega`n"; (Get-Item -LiteralPath (Join-Path $pg11 '.team-project/sprints/1/delivery/Q-S1.md')).LastWriteTime = (Get-Date).AddHours(-2)
$r = & $g63 $pg11
Check 'v3.65.11 B: o Arquiteto já foi chamado para a contradição → o caminho de antes (a resolução dele governa; sem ela, correção nova)' $r 0 @('abrir Q-S1[a-z] — correção do portão: S1-F1', '^(?![\s\S]*o mesmo app passou)')
# Itens 1, 2 e 4 da revisão do QA: a correção que fechou sem mudar nada, a que não mudou a produção, e o resumo da rodada.
$pg12 = Join-Path $tmp 'v36511-noop'
Put $pg12 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pg12 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 T-001 | a | 1 | dev | — | — | — | SC-1 |`n`n## Correção do portão — sprint 1`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 Q-S1 | corrige S1-F1 | 1 | dev | — | — | — | SC-1 |`n"
Put $pg12 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pg12 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
Put $pg12 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pg12 init -q 2>$null; Put $pg12 '.gitignore' ".team-project/`n"; & git -C $pg12 add -A 2>$null; & git -C $pg12 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$prod12 = & $lib63 "Get-ProductionTree '$pg12'"; $scn12 = & $lib63 "Get-ScenarioSetHash (Get-SprintScenarioFiles '$pg12')"; $tree12 = & $lib63 "Get-WorkTree '$pg12'"
Put $pg12 '.team-project/quality/1/S1/result.json' (@{ id = 'S1'; at = '2026-11-21 21:00:00'; prod = $prod12; rows = @() } | ConvertTo-Json)
Put $pg12 '.team-project/accept/1/S1/result.json' (@{ task = 'S1'; target = 'android'; at = '2026-11-21 21:13:35'; tree = $tree12; prod = $prod12; scenariosHash = $scn12; app = 'apk:731dfab5b3fd'; environment = $null; passed = 0; total = 1; results = @(@{ id = 'SC-1'; status = 'FALHOU'; detail = 'tag não encontrada: insumos.unidade'; shot = '' }) } | ConvertTo-Json -Depth 5)
Put $pg12 '.team-project/sprints/1/gate.json' (@{ round = 1; judged = @{ prod = $prod12; scn = $scn12; accept = '2026-11-21 21:13:35'; quality = '2026-11-21 21:00:00'; qs = '' } } | ConvertTo-Json -Depth 4)
Put $pg12 '.team-project/operator/1/S1-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-1`nMotivo: elemento ausente`n"
Start-Sleep -Milliseconds 50
Put $pg12 '.team-project/sprints/1/validation.md' "# V`n**Veredito:** $fail63 reprovado — 2026-11-21`n`n## Frentes`n| Front | State | Round | Proof |`n|---|---|---|---|`n| functional | fail | 1 | x |`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-001 | SC-1 falha: tag não encontrada | a.ts:1 | code | dev | open |`n"
$r = & $g63 $pg12
Check 'v3.65.11 item 2: a Q-S fechou sem mudar nada desde a medição (a árvore é a mesma) → o operator mede de novo uma vez, sem rodada do QA nem correção nova' $r 0 @('medir \(operator.*aceite: a Q-S1 fechou sem mudar nada desde a medição', 'a correção terminou sem precisar mudar nada', 'RUNLOG: S1 \| portão: a Q-S1 fechou sem mudar nada', '^(?![\s\S]*team:quality-assurance)', '^(?![\s\S]*abrir Q-S)')
$r = & $g63 $pg12
Check 'v3.65.11 item 1: já medida de novo (gate.json → noop), a prova é a mesma e a única novidade é a Q-S fechada sem mudar a produção → /arc question uma vez, sem rodada do QA sobre a mesma prova' $r 0 @('S1-F1: a Q-S1 fechou sem mudar o app nem os cenários → /arc question', 'team:architect', 'RUNLOG: S1 \| portão: S1-F1 — a Q-S1 fechou sem mudar a produção', '^(?![\s\S]*team:quality-assurance)', '^(?![\s\S]*medir \(operator)')
$r = & $g63 $pg12
$sum12 = Join-Path $pg12 '.team-project/sprints/1/proof/S1/round-2/abertos.md'; $st12 = if (Test-Path -LiteralPath $sum12) { [System.IO.File]::ReadAllText($sum12, $utf8) -replace '\s+', ' ' } else { 'SEM-RESUMO' }
Check 'v3.65.11 item 4: depois do Arquiteto, a rodada focada do QA lê o resumo dos achados abertos (abertos.md, com o último veredito), não o validation.md inteiro' @{ Code = $r.Code; Out = "$($r.Out)`nSUM=$st12" } 0 @('revisar o veredito \(QA, instância nova, rodada 2 focada\)', 'resumo dos achados abertos: \.team-project/sprints/1/proof/S1/round-2/abertos\.md', 'não releia o validation\.md inteiro', 'SUM=.*Último veredito:\*\* .*reprovado.*\| S1-F1 \| T-001 \| SC-1 falha')
# A declaração do APK inferida do disco.
$pa11 = Join-Path $tmp 'v36511-apk'
Put $pa11 'source/dist/garden-T-063-debug.apk' 'a'; Put $pa11 'source/dist/garden-Q-S6d-debug.apk' 'bb'; Put $pa11 'source/capacitor.config.ts' 'x'; Put $pa11 'source/src/main.ts' 'x'; Put $pa11 'source/node_modules/pkg/lixo.apk' 'z'
$i1 = & $lib63 "`$c = Find-ApkCandidate '$pa11'; 'F=' + `$c.Found + '|A=' + `$c.Apk + '|S=' + (`$c.Sources -join ',')"
Put $pa11 'outro/app.apk' 'c'
$i2 = & $lib63 "`$c = Find-ApkCandidate '$pa11'; 'F=' + `$c.Found + '|N=' + `$c.Note"
Remove-Item -LiteralPath (Join-Path $pa11 'outro') -Recurse -Force
Check 'v3.65.11: a declaração do APK se infere do disco (uma pasta: a máscara do nome e, no híbrido, src/ e o capacitor.config; node_modules fora); APKs em duas pastas → ambíguo, sem inferência' @{ Code = 0; Out = "I1=$i1`nI2=$i2" } 0 @('I1=F=True\|A=source/dist/garden-\*-debug\.apk\|S=source/src,source/capacitor\.config\.ts', 'I2=F=False\|N=APKs em 2 pastas')
Put $pa11 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $pa11 '.team-project/sprints/1/sprint-backlog.md' "# SB`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $ok10 T-001 | a | 1 | dev | — | — | — | SC-1 |`n"
Put $pa11 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pa11 '.team-project/quality-assurance/scenarios/a.scn' "scenario SC-1 um`nlaunch`nassert-exists a`n"
$ErrorActionPreference = 'Continue'; & git -C $pa11 init -q 2>$null; Put $pa11 '.gitignore' ".team-project/`n*.apk`n"; & git -C $pa11 add -A 2>$null; & git -C $pa11 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$r = & $g63 $pa11
Check 'v3.65.11: portão que vai medir o aceite sem o APK declarado e inferível → a sessão declara antes de medir (sem formulário), com o valor inferido' $r 0 @('declarar o APK do projeto antes de medir o aceite \(a sessão; sem formulário', '"apk": "source/dist/garden-\*-debug\.apk", "apkSources": \["source/src", "source/capacitor\.config\.ts"\]', 'como desfazer', 'RUNLOG: S1 \| portão: APK do projeto sem declaração e inferível', '^(?![\s\S]*team:operator)')

# ---- v3.65.14 (A): quedas de ambiente repetidas no bloco → o operator diagnostica AMBIENTE × PROVA antes de outro dev ----
$pA14 = Join-Path $tmp 'v36514-env'; New-Project $pA14
Put $pA14 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nparou: verify full exit 124 (no message in 120000 ms)`n"
$edA14 = Join-Path $pA14 '.team-project/operator/1/T-041-ambiente.md'
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
Check 'v3.65.14 A: 1ª e 2ª queda do bloco seguem como antes (reparo e dev novo), sem diagnóstico' $r 0 @('FALHA DE AMBIENTE', 'Registrada \(2 neste bloco\)', 'dev em instância NOVA', '^(?![\s\S]*AMBIENTE × PROVA)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
Check 'v3.65.14 A: 3ª queda no bloco → operator diagnostica AMBIENTE × PROVA, sem reparo e sem dev' $r 0 @('pela 3ª vez seguida \(limite 3\)', 'team:operator', "Veredito: PROVA", 'operator/1/T-041-ambiente\.md', '^(?![\s\S]*dev em instância NOVA: run\.ps1 start)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
Check 'v3.65.14 A: o done de novo sem o veredito pede o diagnóstico de novo (não volta ao reparo)' $r 0 @('team:operator', 'Veredito: AMBIENTE')
Put $pA14 '.team-project/operator/1/T-041-ambiente.md' "Veredito: PROVA`nCausa: o spec de migrações estoura o prazo do Karma`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
Check 'v3.65.14 A: veredito PROVA → /arc question decide o teste ou o prazo no plano; nada de reparo' $r 0 @('diagnosticou PROVA', 'team:architect', 'spec de migrações estoura o prazo', 'depois: dev em instância NOVA', '^(?![\s\S]*FALHA DE AMBIENTE)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pA14)
$stA14 = [System.IO.File]::ReadAllText((Join-Path $pA14 '.team-project/sprints/1/handoff/T-041-env.json'), $utf8)
Check 'v3.65.14 A: depois do PROVA a contagem recomeça (a queda seguinte é a 1ª, vai ao reparo) e o diagnóstico velho não decide' @{ Code = $r.Code; Out = "$($r.Out)`nST=$stA14" } 0 @('FALHA DE AMBIENTE', 'ST=.*"drops":1', '^(?![\s\S]*diagnosticou PROVA)', '^(?![\s\S]*AMBIENTE × PROVA)')
# O done repetido no ciclo do diagnóstico do aceite (PLANO, APP) não é queda nova: não chega ao limite.
$pF14 = Join-Path $tmp 'v36514-env4'; New-Project $pF14
Put $pF14 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pF14 '.team-project/accept/1/T-041/result.json' '{ "environment": "o app br.x não ficou na frente", "environmentSignal": { "kind": "no-focus", "text": "x", "scenario": "SC-119" }, "results": [ { "id": "SC-118", "status": "FALHOU", "detail": "a conexão caiu", "shot": "x" } ] }'
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pF14)
Put $pF14 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: PLANO`nCenário: SC-118`nElemento: tab`nOnde: barra`nDono: QA`n"
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pF14)
Put $pF14 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: APP`nCenário: SC-118`nMotivo: x`n"
$null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pF14)
Put $pF14 '.team-project/operator/1/T-041-alvo/diagnostico.md' "Veredito: AMBIENTE`nMotivo: janela do sistema`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pF14)
Check 'v3.65.14 A: as voltas do diagnóstico do aceite (PLANO, APP, AMBIENTE) não somam quedas — a 1ª que chega ao reparo segue o reparo' $r 0 @('FALHA DE AMBIENTE \(D4\)', '^(?![\s\S]*AMBIENTE × PROVA)')
# AMBIENTE duas vezes: a 1ª segue o reparo, a 2ª vai ao stakeholder.
$pB14 = Join-Path $tmp 'v36514-env2'; New-Project $pB14
Put $pB14 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nparou: adb offline`n"
1..3 | ForEach-Object { $null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pB14) }
Put $pB14 '.team-project/operator/1/T-041-ambiente.md' "Veredito: AMBIENTE`nCausa: o emulador reinicia sozinho`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pB14)
Check 'v3.65.14 A: 1º AMBIENTE → segue o reparo e dev novo, e a contagem recomeça' $r 0 @('confirmou AMBIENTE', 'o emulador reinicia sozinho', 'dev em instância NOVA', '^(?![\s\S]*ambiente instável)')
1..3 | ForEach-Object { $null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pB14) }
Put $pB14 '.team-project/operator/1/T-041-ambiente.md' "Veredito: AMBIENTE`nCausa: o emulador reinicia sozinho`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pB14)
$arB14 = Join-Path $pB14 '.team-project/.ask-route'; $arT14 = if (Test-Path -LiteralPath $arB14) { [System.IO.File]::ReadAllText($arB14, $utf8) } else { 'SEM-ROTA' }
Check 'v3.65.14 A: 2º AMBIENTE → 🔴 sem reabertura automática e formulário pela rota ambiente-repetido, com o texto simples' @{ Code = $r.Code; Out = "$($r.Out)`nROTA=$arT14" } 0 @('AMBIENTE pela 2ª vez', 'ambiente instável', 'ROTA=.*"rota":"ambiente-repetido"', 'ROTA=.*"plain":"O teste no aparelho', '^(?![\s\S]*dev em instância NOVA: run\.ps1 start)')
# ---- v3.67.10 (garden S8, T-119): FERRAMENTA DO PROJETO → Arquiteto, sem reparo, sem queda e sem stakeholder ----
$pT10 = Join-Path $tmp 'v36710-tool'; New-Project $pT10
Put $pT10 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pT10 '.team-project/accept/1/T-041/result.json' ('{ "environment": "FERRAMENTA DO PROJETO: x", "tooling": "massa de dados ''lote-saldo'' não carregou (exit 1): cannot bind to 127.0.0.1:9222 (10048)", "startState": null, "results": [] }')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pT10)
$stT10 = [System.IO.File]::ReadAllText((Join-Path $pT10 '.team-project/sprints/1/handoff/T-041-env.json'), $utf8)
$arT10 = Join-Path $pT10 '.team-project/.ask-route'
Check 'v3.67.10: done -Result env com tooling no result.json do accept → /arc question corrige o script no plano; sem reparo, sem queda contada e sem rota ao stakeholder' @{ Code = $r.Code; Out = "$($r.Out)`nST=$stT10`nROTA=$(if (Test-Path -LiteralPath $arT10) { [System.IO.File]::ReadAllText($arT10, $utf8) } else { 'nenhuma' })" } 0 @('FERRAMENTA DO PROJETO: massa de dados .lote-saldo. não carregou', 'team:architect', 'adb forward tcp:0', 'depois: dev em instância NOVA', 'sem precisar de você', 'ST=.*"drops":0', 'ROTA=nenhuma', '^(?![\s\S]*-Repair)', '^(?![\s\S]*mark\.ps1 -Task T-041 -To blocked)')
# O diagnóstico do operator ganha FERRAMENTA (o script do projeto com o alvo de pé) → Arquiteto, como o PROVA.
$pU10 = Join-Path $tmp 'v36710-diag'; New-Project $pU10
Put $pU10 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nparou: seed exit 1`n"
1..3 | ForEach-Object { $null = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pU10) }
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pU10)
Check 'v3.67.10: o pedido de diagnóstico das quedas repetidas oferece FERRAMENTA e diz que o emulador morto no reparo não prova AMBIENTE' $r 0 @('Veredito: FERRAMENTA', 'não prova AMBIENTE', 'PROVA ou FERRAMENTA → Arquiteto')
Put $pU10 '.team-project/operator/1/T-041-ambiente.md' "Veredito: FERRAMENTA`nCausa: o capturar.mjs fixa a porta 9222 e o adb forward não consegue o bind`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pU10)
Check 'v3.67.10: veredito FERRAMENTA → /arc question corrige o script no plano; nada de reparo nem de stakeholder' $r 0 @('FERRAMENTA DO PROJETO: o capturar\.mjs fixa a porta 9222', 'team:architect', 'depois: dev em instância NOVA', '^(?![\s\S]*FALHA DE AMBIENTE)', '^(?![\s\S]*ambiente instável)')
# O limite vem do guards.json.
$pC14 = Join-Path $tmp 'v36514-env3'; New-Project $pC14
Put $pC14 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nparou: rede`n"
$gC14 = Join-Path $pC14 '.team-project/guards.json'; $gj14 = if (Test-Path -LiteralPath $gC14) { [System.IO.File]::ReadAllText($gC14, $utf8) | ConvertFrom-Json } else { [pscustomobject]@{} }
$gj14 | Add-Member -NotePropertyName run -NotePropertyValue ([pscustomobject]@{ envDropsBeforeDiagnosis = 1 }) -Force
Put $pC14 '.team-project/guards.json' ($gj14 | ConvertTo-Json -Depth 8)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'env', '-Root', $pC14)
Check 'v3.65.14 A: guards.json → run.envDropsBeforeDiagnosis = 1 → a 1ª queda já pede o diagnóstico' $r 0 @('pela 1ª vez seguida \(limite 1\)', 'team:operator')

# ---- v3.65.14 (D): a correção do portão prova o que corrige ----
$pD14 = Join-Path $tmp 'v36514-qs'; New-Project $pD14
$sbD14 = Join-Path $pD14 '.team-project/sprints/1/sprint-backlog.md'
$sbT = [System.IO.File]::ReadAllText($sbD14, $utf8) -replace [regex]::Escape("$($e.qa) T-041 | Endpoint de exportação"), "$($e.qa) Q-S1 | S1-F1 correção do filtro" -replace '\| SC-014 \(novo\) \|', '| SC-014, SC-020 |'
[System.IO.File]::WriteAllText($sbD14, $sbT, $utf8)
Remove-Item -LiteralPath (Join-Path $pD14 '.team-project/sprints/1/evidence/T-041.md') -Force
Put $pD14 '.team-project/sprints/1/delivery/Q-S1.md' ("## Entrega — Q-S1`n`n### Verificação`n``````n> verify full Q-S1`nverify full Q-S1 · tudo exit 0`n``````n`n### Documentos vivos (R12)`n**Estado:** a consolidar no fim do sprint — 03-architecture §4`n`n### Não fiz (fora do plano)`nnada`n")
Put $pD14 '.team-project/guards.json' '{ "targets": { "android": { "package": "br.x" } } }'
Put $pD14 '.team-project/sprints/1/validation.md' "# V`n`n## Achados`n| ID | Task | Achado | Onde | Cause | Owner | State |`n|---|---|---|---|---|---|---|`n| S1-F1 | T-041 | SC-014 falha: o filtro não volta | a.ts:1 | code | dev | open |`n| S1-F2 | T-041 | SC-020 falha: toque fora da tela | — | executor | QA | open |`n"
Put $pD14 '.team-project/accept/1/Q-S1/result.json' '{ "task": "Q-S1", "target": "android", "at": "2026-11-22 10:00:00", "tree": null, "environment": null, "results": [ { "id": "SC-014", "status": "PASSOU", "detail": "" }, { "id": "SC-020", "status": "FALHOU", "detail": "Position out of bounds" } ] }'
$r = Invoke-Check 'close.ps1' @('-Task', 'Q-S1', '-Root', $pD14)
Check 'v3.65.14 D: na correção do portão, o cenário que falhou fora dos achados dela reprova (nada se afrouxa) com a linha que o manda sair da Cenários: do plano' $r 1 @('\| R7-aceite \| falhou.*falharam fora dos achados da Q-S1 \(S1-F1\): SC-020', 'o Arquiteto os tira da linha \*\*Cenários:\*\*', '^(?![\s\S]*R7-aceite \| falhou \| falharam: SC-020)')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'Q-S1', '-Result', 'ok', '-Root', $pD14)
Check 'v3.65.14 D: o done que só reprova por cenário fora dos achados vai ao Arquiteto (tirar da linha), sem dev' $r 0 @('só por cenários que não são dos achados desta correção: SC-020', 'team:architect', 'Tire esses cenários da linha \*\*Cenários:\*\*', '^(?![\s\S]*dev em instância NOVA)')
Put $pD14 '.team-project/accept/1/Q-S1/result.json' '{ "task": "Q-S1", "target": "android", "at": "2026-11-22 10:00:00", "tree": null, "environment": null, "results": [ { "id": "SC-014", "status": "FALHOU", "detail": "o filtro não volta" }, { "id": "SC-020", "status": "FALHOU", "detail": "Position out of bounds" } ] }'
$r = Invoke-Check 'close.ps1' @('-Task', 'Q-S1', '-Root', $pD14)
Check 'v3.65.14 D: o cenário do próprio achado que falha segue como antes (falharam:), ao lado dos de fora' $r 1 @('\| R7-aceite \| falhou \| falharam: SC-014; falharam fora dos achados da Q-S1 \(S1-F1\): SC-020')
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'Q-S1', '-Result', 'ok', '-Root', $pD14)
Check 'v3.65.14 D: com falha do próprio achado, o done segue ao dev como antes' $r 0 @('dev em instância NOVA|reprovou no done', '^(?![\s\S]*Tire esses cenários)')

# ---- v3.65.14 (B): o "Vale para" que o script lê — plano: <termo>, o aviso do texto livre e a proposta na repetição ----
$o14 = & $lib63 "`$t = Get-ScopeTerms 'Q-S6e · plano: ``prova-cdp.mjs``, plano: alvo:capturar · **Origem:** x'; 'T=' + (`$t -join '|') + '|HIT=' + (Test-PlanTerms `$t 'passo 4: npm run alvo:capturar -- T-089') + '|MISS=' + (Test-PlanTerms `$t 'passo 4: npm test')"
$p14 = & $lib63 "'P1=' + ((Get-ScopeProse 'Q-S6e · a QA da rodada 5 do portão S6 · toda Task de triagem de falhas do alvo no S6') -join '|') + '#P2=' + ((Get-ScopeProse 'todas (prova pelo ``prova-cdp.mjs`` e cenários com ``assert-contains``)') -join '|') + '#P3=' + ((Get-ScopeProse '``source/src/**/*.html``, T-041, portão do S6, plano: x · **Origem:** y') -join '|') + '#'"
Check 'v3.65.14 B: plano: <termo> lido do Vale para (casa pelo texto do plano) e o texto livre separado do que o script lê (todas, IDs, globs, portão do S<n>)' @{ Code = 0; Out = "$o14`n$p14" } 0 @('T=prova-cdp\.mjs\|alvo:capturar\|HIT=True\|MISS=False', 'P1=a QA da rodada 5 do portão S6\|toda Task de triagem de falhas do alvo no S6#', 'P2=#', 'P3=#')
$pB14k = Join-Path $tmp 'v36514-vale'; New-Project $pB14k
Put $pB14k '.team-project/sprints/1/plan/T-041-export.md' "# Plano — T-041`n**Cenários:** nenhum — interno`n`n**Arquivos tocados:** ``src/app/estufa/lista.page.ts```n`nPasso 3: rodar ``node tools/prova-cdp.mjs``.`n`n**Decisão do GAP T-041 (22/11/2026):** a captura segue o roteiro da D-1.`n**Origem:** conhecimento`n**Lição:** projeto`n`n## 6. Testes`n"
Put $pB14k '.team-project/architect/decisions/S1.md' ("# Decisões do sprint 1`n`n## D-1 — Roteiro da captura`n**Vale para:** toda Task de triagem de falhas do alvo · **Do GAP:** T-040`n**Origem:** previsão`n**Lição:** projeto`nA captura volta às abas antes do dump.`n`n" +
    "## D-2 — Prova pelo executor do projeto`n**Vale para:** plano: prova-cdp.mjs · **Do GAP:** T-040`n**Origem:** previsão`n**Lição:** projeto`nA prova cruzada não segura a Task.`n")
$lnB14 = & $lib63 "(Get-TaskDecisionLines '$pB14k' '1' 'T-041' ([System.IO.File]::ReadAllText('$pB14k/.team-project/sprints/1/plan/T-041-export.md'))) -join ' ## '"
Check 'v3.65.14 B: a decisão com plano: <termo> chega à Task cujo plano traz o termo; a de texto livre não' @{ Code = 0; Out = "L=$lnB14" } 0 @('L=.*D-2 — Prova pelo executor do projeto', '^(?![\s\S]*D-1 — Roteiro)')
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $pB14k)
$lsB14 = [System.IO.File]::ReadAllText((Join-Path $pB14k '.team-project/sprints/1/lessons.md'), $utf8)
Check 'v3.65.14 B: no fechamento, o texto livre do Vale para vira um aviso (uma linha) e a repetição que não chegou traz a proposta pronta (ID, pasta, plano:)' @{ Code = 0; Out = $lsB14 } 0 @('1 registro\(s\) com \*\*Vale para\*\* em texto que o script não lê \(D-1\) — ex\.: D-1 ''toda Task de triagem de falhas do alvo''', 'repete D-1 — o registro existia e NÃO chegou à Task .* proposta: acrescentar ao \*\*Vale para:\*\* de D-1 `T-041` ou `src/app/estufa/\*\*` ou `plano: ')
# ---- v3.65.14 (F): o formulário do fechamento sem ruído ----
Put $pB14k '.team-project/sprints/1/run-log.md' "| quando | item | decisão | porquê | evidência |`n|---|---|---|---|---|`n| 2026-11-20 10:00 | T-041 | liberou: npm run alvo:capturar | x | y |`n| 2026-11-20 10:05 | T-041 | liberou: & 'C:\Users\x\.claude\plugins\cache\team\team\3.64.0\accept.ps1' | x | y |`n"
Put $pB14k '.team-project/architect/decisions/S1.md' ("# Decisões do sprint 1`n`n## D-1 — Falso positivo da Q9`n**Vale para:** todas · **Do GAP:** T-041`n**Origem:** ambiente`n**Lição:** plugin`nTODO em português é falso positivo.`n`n" +
    "## D-2 — Prazo da massa`n**Vale para:** T-041 · **Do GAP:** T-041`n**Origem:** ambiente`n**Lição:** projeto`nA massa demora: subir ``targets.android.seedTimeoutSec`` para 120.`n`n" +
    "## D-3 — Rede lenta`n**Vale para:** T-041 · **Do GAP:** T-041`n**Origem:** ambiente`n**Lição:** nenhuma`nA rede caiu durante a prova; repetiu e passou.`n")
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $pB14k)
$lsF14 = [System.IO.File]::ReadAllText((Join-Path $pB14k '.team-project/sprints/1/lessons.md'), $utf8)
$cfgF14 = [regex]::Match($lsF14, '(?s)## Propostas de configuração.*?(?=\n## |\z)').Value
$obsF14 = [regex]::Match($lsF14, '(?s)## Configuração para acompanhar.*?(?=\n## |\z)').Value
Check 'v3.78.1: o comando já liberado que fica vai a "para acompanhar", sem formulário; não é proposta' @{ Code = 0; Out = "$obsF14`n#P#$cfgF14" } 0 @('runCommands: npm run alvo:capturar — ficam', '#P#(?![\s\S]*npm run alvo:capturar)')
Check 'v3.65.14 F: propostas de configuração — só o GAP de ambiente que cita a chave (com ela), sem repetir a ocorrência de plugin; o caminho de versão do plugin em runCommands vira proposta de tirar' @{ Code = 0; Out = $cfgF14 } 0 @('runCommands com o caminho de uma versão do plugin \(3\.64\.0\)', 'D-2 do S1 \(T-041\): Prazo da massa — rever no guards\.json: `targets\.android\.seedTimeoutSec`', '^(?![\s\S]*D-1 do S1)', '^(?![\s\S]*D-3 do S1)', '^(?![\s\S]*ex\.: seedTimeoutSec, timeoutMinutes)')
# v3.78.1 (garden S8: "27 reparos… não mexer agora (recomendado)" virou formulário): a contagem de reparos vai a "para acompanhar"
Put $pB14k '.team-project/sprints/1/run-log.md' "| quando | item | decisão | porquê | evidência |`n|---|---|---|---|---|`n| 2026-11-20 10:00 | T-041 | reparo do alvo: target.ps1 -Repair | x | y |`n| 2026-11-20 11:00 | T-041 | reparo do alvo: target.ps1 -Repair | x | y |`n"
$r = Invoke-Check 'knowledge.ps1' @('-Sprint', '1', '-Apply', '-Root', $pB14k)
$lsR81 = [System.IO.File]::ReadAllText((Join-Path $pB14k '.team-project/sprints/1/lessons.md'), $utf8)
$obsR81 = [regex]::Match($lsR81, '(?s)## Configuração para acompanhar.*?(?=\n## |\z)').Value; $cfgR81 = [regex]::Match($lsR81, '(?s)## Propostas de configuração.*?(?=\n## |\z)').Value
Check 'v3.78.1: a contagem de reparos do alvo vai a "para acompanhar", sem formulário; não é proposta' @{ Code = 0; Out = "$obsR81`n#P#$cfgR81" } 0 @('2 linha\(s\) de reparo do alvo no run-log — sem mudança proposta', '#P#(?![\s\S]*linha\(s\) de reparo)')

# ---- v3.65.14 (J): o git do sprint e do fix ----
$pJ14 = Join-Path $tmp 'v36514-git'; New-Project $pJ14
$bareJ14 = Join-Path $tmp 'v36514-git-remote.git'
$ErrorActionPreference = 'Continue'
& git init -q --bare $bareJ14 2>$null
& git -C $pJ14 init -q -b main 2>$null; Put $pJ14 '.gitignore' ".team-project/`n"; Put $pJ14 'src/a.ts' "export const a = 1`n"; Put $pJ14 'docs/sdd/arq.md' "# Arq`n"
& git -C $pJ14 add -A 2>$null; & git -C $pJ14 -c user.email=t@t -c user.name=t commit -qm init 2>$null
& git -C $pJ14 branch develop 2>$null; & git -C $pJ14 remote add origin $bareJ14 2>$null; & git -C $pJ14 push -q origin main develop 2>$null
& git -C $pJ14 config user.email t@t 2>$null; & git -C $pJ14 config user.name t 2>$null
$ErrorActionPreference = 'Stop'
Put $pJ14 '.team-project/.active-run' '{ "trilha": "sprint", "id": "7", "desde": "2026-11-23 10:00" }'
Put $pJ14 'src/b.ts' "export const b = 2`n"
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Root', $pJ14)
$brJ = (& git -C $pJ14 rev-parse --abbrev-ref HEAD 2>$null | Out-String).Trim()
Check 'v3.66.0 E: begin com alteração pendente leva a alteração para a branch nova (o git só recusa quando não é seguro)' @{ Code = $r.Code; Out = "$($r.Out)`nBR=$brJ" } 0 @('git: branch feat/sprint-7 criada a partir de origin/develop — com as alterações pendentes \(src/b\.ts\)', 'BR=feat/sprint-7')
$ErrorActionPreference = 'Continue'
& git -C $pJ14 switch -q main 2>$null; & git -C $pJ14 branch -q -D feat/sprint-7 2>$null; Remove-Item -LiteralPath (Join-Path $pJ14 'src/b.ts') -Force
& git -C $pJ14 switch -q develop 2>$null; Put $pJ14 'docs/sdd/arq.md' "# Arq`n`nmudou na develop`n"; & git -C $pJ14 commit -qam "docs na develop" 2>$null; & git -C $pJ14 push -q origin develop 2>$null; & git -C $pJ14 switch -q main 2>$null
$ErrorActionPreference = 'Stop'
Put $pJ14 'docs/sdd/arq.md' "# Arq`n`nlocal sem commit`n"
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Root', $pJ14)
$brJ = (& git -C $pJ14 rev-parse --abbrev-ref HEAD 2>$null | Out-String).Trim()
Check 'v3.66.0 E: com conflito entre a alteração pendente e a base, o git recusa a troca e o run segue na atual' @{ Code = $r.Code; Out = "$($r.Out)`nBR=$brJ" } 0 @('a troca levando as alterações pendentes fora de \.team-project/ \(docs/sdd/arq\.md\) foi recusada pelo git', 'BR=main')
$ErrorActionPreference = 'Continue'; & git -C $pJ14 checkout -q -- docs/sdd/arq.md 2>$null; $ErrorActionPreference = 'Stop'
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Root', $pJ14)
$brJ = (& git -C $pJ14 rev-parse --abbrev-ref HEAD 2>$null | Out-String).Trim()
Check 'v3.65.14 J: begin cria feat/sprint-<n> a partir da base develop do remoto' @{ Code = $r.Code; Out = "$($r.Out)`nBR=$brJ" } 0 @('git: branch feat/sprint-7 criada a partir de origin/develop', 'BR=feat/sprint-7')
$ErrorActionPreference = 'Continue'; & git -C $pJ14 switch -q main 2>$null; $ErrorActionPreference = 'Stop'
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Root', $pJ14)
Check 'v3.65.14 J: begin de novo volta à branch que já existe' $r 0 @('de volta à branch feat/sprint-7 \(já existia\)')
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Track', 'fix', '-Id', 'B-002', '-Root', $pJ14)
$brJ = (& git -C $pJ14 rev-parse --abbrev-ref HEAD 2>$null | Out-String).Trim()
Check 'v3.65.14 J: fix → branch fix/<id> em minúsculas' @{ Code = $r.Code; Out = "$($r.Out)`nBR=$brJ" } 0 @('branch fix/b-002 criada', 'BR=fix/b-002')
$ErrorActionPreference = 'Continue'; & git -C $pJ14 switch -q feat/sprint-7 2>$null
Put $pJ14 'src/c.ts' "export const c = 3`n"; & git -C $pJ14 add src/c.ts 2>$null; & git -C $pJ14 commit -qm "T-041: Endpoint de exportação" 2>$null
$ErrorActionPreference = 'Stop'
Put $pJ14 'docs/sdd/arq.md' "# Arq`n`nrevisado no sprint 7`n"; Put $pJ14 'src/solto.ts' "x`n"
Put $pJ14 '.team-project/sprints/7/sprint-backlog.md' "# SB`n`n**Objetivo:** exportar o resultado`n`n## História H-1 — x`n`n| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários |`n|---|---|---|---|---|---|---|---|`n| $($e.ok) T-041 | Endpoint de exportação | 1 | dev | — | — | — | nenhum aplicável — x |`n| $($e.todo) T-042 | Filtro por data | 1 | dev | — | — | — | nenhum aplicável — x |`n"
$r = Invoke-Check 'git-flow.ps1' @('finish', '-Id', '7', '-Root', $pJ14)
$logJ = (& git -C $pJ14 log --format=%s -3 2>$null | Out-String)
$remJ = (& git -C $bareJ14 branch --list 2>$null | Out-String)
Check 'v3.65.14 J: finish — commit docs: só da documentação, push da branch e o PR na tela (título, o que entrou, o que ficou para depois)' @{ Code = $r.Code; Out = "$($r.Out)`nLOG=$logJ`nREM=$remJ" } 0 @('commit da documentação revisada \(1 arquivo', 'fora do commit \(não é documentação\): src/solto\.ts', 'push da feat/sprint-7 feito', '----- título -----\s+Sprint 7: exportar o resultado', '### O que entrou\s+- T-041: Endpoint de exportação', '### Documentação\s+- docs: documentação revisada — sprint 7', '### Ficou para depois\s+- T-042 — Filtro por data', 'LOG=docs: documentação revisada — sprint 7', 'REM=[\s\S]*feat/sprint-7')
Put $pJ14 '.team-project/guards.json' '{ "git": { "push": false } }'
Put $pJ14 'docs/sdd/arq.md' "# Arq`n`nrevisado de novo`n"
$r = Invoke-Check 'git-flow.ps1' @('finish', '-Id', '7', '-Root', $pJ14)
Check 'v3.65.14 J: git.push = false → só imprime o comando do push' $r 0 @('git\.push = false — o stakeholder roda: git push -u origin feat/sprint-7')
$uJ = & $lib63 "function Invoke-GitCmd([string]`$Root, [string[]]`$GitArgs) { @{ Code = 0; Out = 'git@github.com:dono/projeto.git' } }; Get-GitCompareUrl 'x' 'develop' 'feat/sprint-7'"
Check 'v3.65.14 J: o link de abrir o PR no GitHub, a partir do remoto' @{ Code = 0; Out = $uJ } 0 @('https://github\.com/dono/projeto/compare/develop\.\.\.feat/sprint-7\?expand=1')
$pJ2 = Join-Path $tmp 'v36514-nogit'; New-Project $pJ2
$r = Invoke-Check 'git-flow.ps1' @('begin', '-Id', '7', '-Root', $pJ2)
Check 'v3.65.14 J: projeto sem git → nada, sem erro' $r 0 @('projeto sem git — sem branch do run')

# ---- v3.65.14 (E): a Task dispensada por decisão do stakeholder sai riscada, sem ✅ e sem fechamento falso ----
$pE14 = Join-Path $tmp 'v36514-sub'; New-Project $pE14
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'superseded', '-Root', $pE14)
Check 'v3.65.14 E: -To superseded sem -Decision recusa e não grava' $r 2 @('pede -Decision')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'superseded', '-Decision', 'a prova foi substituída pelas correções do portão', '-Root', $pE14)
$sbE = [System.IO.File]::ReadAllText((Join-Path $pE14 '.team-project/sprints/1/sprint-backlog.md'), $utf8); $bdE = [System.IO.File]::ReadAllText((Join-Path $pE14 '.team-project/sprints/1/burndown.md'), $utf8)
$qE = & $lib63 "(Get-SprintTasks '$pE14/.team-project/sprints/1' | ForEach-Object { `$_.Id }) -join ','"
Check 'v3.65.14 E: a Task sai riscada (fora da fila), a estimativa sai do restante e o Registro guarda a decisão do stakeholder' @{ Code = $r.Code; Out = "$($r.Out)`n$sbE`n$bdE`nQ=$qE" } 0 @('mark: T-041a .* → retirada \(substituída: a prova foi substituída', '\| ~~.*T-041a~~ retirada — substituída \|', '\| T-041a .* → retirada \(substituída\) · stakeholder \| 1 \| 1 \|', '\| T-041a \| .* → retirada \(substituída\) \| [\d-]+ [\d:]+ \| stakeholder · sessão \(`mark\.ps1`\) — a prova foi substituída', 'Q=T-041$')

# ---- v3.65.14 (K): plano que cita o lint, com a configuração dele protegida, avisa antes da construção ----
$pK14 = Join-Path $tmp 'v36514-lint'; New-Project $pK14
Put $pK14 'source/.eslintrc.json' '{ }'
$ErrorActionPreference = 'Continue'; & git -C $pK14 init -q 2>$null; Put $pK14 '.gitignore' ".team-project/`n"; & git -C $pK14 add -A 2>$null; & git -C $pK14 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pK14 '.team-project/guards.json' '{ "protectedPaths": ["**/.eslintrc.json"] }'
$plK = Join-Path $pK14 '.team-project/sprints/1/plan/T-041-export.md'
$plKt = [System.IO.File]::ReadAllText($plK, $utf8)
if ($plKt -notmatch '(?m)^\*\*Arquivos protegidos:\*\*') { $plKt = $plKt -replace '(?m)^(# [^\r\n]*)', "`$1`n`n**Arquivos protegidos:** nenhum" } else { $plKt = $plKt -replace '(?m)^\*\*Arquivos protegidos:\*\*[^\r\n]*', '**Arquivos protegidos:** nenhum' }
[System.IO.File]::WriteAllText($plK, $plKt + "`nPasso 5: corrigir o aviso do eslint em calc.ts.`n", $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-041-export.md', '-Root', $pK14)
Check 'v3.65.14 K: plano que cita o lint, com a configuração protegida e "Arquivos protegidos: nenhum" → aviso (sem reprovar por isso)' @{ Code = 0; Out = $r.Out } 0 @('\| protegidos-lint \| ok \| atenção: o plano cita lint ou formatação e source/\.eslintrc\.json é arquivo de gate')
[System.IO.File]::WriteAllText($plK, $plKt, $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', '.team-project/sprints/1/plan/T-041-export.md', '-Root', $pK14)
Check 'v3.65.14 K: sem citar lint, nada' @{ Code = 0; Out = $r.Out } 0 @('^(?![\s\S]*protegidos-lint)')
# ---- v3.65.14 (H): a duração dos totais em horas a partir de 1 h ----
$fdH = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $checks 'consumption.ps1'), $utf8), '(?ms)^function Format-Duration\(.*?^function Format-DurationTotal\([^\r\n]*').Value
$oH = & powershell -NoProfile -Command ($fdH + "; (Format-DurationTotal 690539) + '|' + (Format-DurationTotal 3599) + '|' + (Format-DurationTotal 3600)") 2>&1 | Out-String
Check 'v3.65.14 H: 690539 s → 191h48 (não 11508:59); abaixo de 1 h segue mm:ss' @{ Code = 0; Out = $oH } 0 @('191h48\|59:59\|1h00')


# ---- v3.66.0 (R36): a matriz de impasses — impasse.ps1, o registro da trilha, o kanban e as falhas do plugin ----
$pI = Join-Path $tmp 'v3660-imp'; New-Project $pI
$rmI = [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/README.md'), $utf8)
[System.IO.File]::WriteAllText((Join-Path $pI '.team-project/README.md'), ($rmI -replace '1\. nenhuma', '1. [RESOLVIDO em 2026-11-22 — a seta fecha e descarta] {subject: seta-teclado} A seta do celular fecha a janela?'), $utf8)
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'technical', '-Part', 'T-098', '-Subject', 'plugin teclado', '-Origin', 'sm prepare', '-Consulted', 'none', '-Text', 'usar o plugin oficial do teclado?', '-Root', $pI)
$jI = [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/sprints/1/team-decisions.jsonl'), $utf8)
Check 'v3.66.0 B: tipo do time (technical) fica no Arquiteto — linha Agent, sem rota, registro no sprint aberto' @{ Code = $r.Code; Out = "$($r.Out)`nJ=$jI`nAR=$(Test-Path (Join-Path $pI '.team-project/.ask-route'))" } 0 @('S1-I1 · technical — fica no time: Arquiteto', 'Agent: subagent_type "team:architect"', '"id":"S1-I1","event":"raise"', '"subject":"plugin-teclado"', 'AR=False')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'technical', '-Part', 'T-098', '-Subject', 'plugin-teclado', '-Origin', 'sm', '-Consulted', 'none', '-Text', 'de novo?', '-Root', $pI)
Check 'v3.66.0 B: o mesmo assunto em andamento — recusa (exit 3), não abre outro' $r 3 @('já está em andamento \(S1-I1, com Arquiteto\)')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'routine', '-Part', 'T-098', '-Subject', 'acionar-qa', '-Origin', 'sm', '-Consulted', 'none', '-Text', 'aciono a QA?', '-Root', $pI)
Check 'v3.66.0 B: assunto novo numa parte que já tem decisões pede -Distinct' $r 2 @('T-098 já tem decisões sobre: plugin-teclado', '-Distinct')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'routine', '-Part', 'T-098', '-Subject', 'acionar-qa', '-Origin', 'sm', '-Consulted', 'none', '-Text', 'aciono a QA?', '-Distinct', 'outro assunto: conferir o defeito', '-Root', $pI)
Check 'v3.66.0 B: passo do roteiro — quem perguntou executa, sem formulário' $r 0 @('fica no time: o roteiro', 'é passo do roteiro: quem perguntou executa e informa')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'scope', '-Part', 'H-Z', '-Subject', 'seta-teclado', '-Origin', 'po', '-Consulted', 'none', '-Text', 'a seta fecha?', '-Detail', 'muda a regra 5', '-Root', $pI)
Check 'v3.66.0 B: já decidido na §7 do README ({subject: …}) — recusa (exit 3) e mostra a decisão' $r 3 @('H-Z/seta-teclado já foi decidido \(§7 1\)', 'Aplique a', 'Recusa registrada \(S1-I4\)')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'scope', '-Part', 'H-Q', '-Subject', 'cards', '-Origin', 'po', '-Consulted', 'none', '-Text', 'cards lado a lado?', '-Root', $pI)
Check 'v3.66.0 B: tipo que sobe sem a evidência (-Detail) — recusa' $r 2 @("o tipo 'scope' pede -Detail")
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'scope', '-Part', 'H-Q', '-Subject', 'cards', '-Origin', 'po', '-Consulted', 'none', '-Text', 'cards lado a lado?', '-Detail', 'muda a regra aceita do card ativo', '-Root', $pI)
$arI = [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/.ask-route'), $utf8)
Check 'v3.66.0 B: tipo que sobe grava a rota da G24 com o texto simples e o id do impasse' @{ Code = $r.Code; Out = "$($r.Out)`nAR=$arI" } 0 @('S1-I5 · scope — sobe a você', '"rota":"scope"', '"impasse":"S1-I5"', '"plain":"cards lado a lado\? — muda a regra aceita do card ativo"')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'environment', '-Part', 'T-1', '-Subject', 'x', '-Origin', 'sm', '-Consulted', 'none', '-Text', 'x', '-Root', $pI)
Check 'v3.66.0 B: tipo só por script (rota do run.ps1) — recusa' $r 2 @("só é gravado pelo run.ps1 ou pelo gate.ps1")
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'contradicts-acceptance', '-Part', 'H-W3', '-Subject', 'card', '-Origin', 'po', '-Consulted', 'none', '-Text', 'reabre o aceite?', '-Root', $pI)
Check 'v3.66.0 B: contradicts-acceptance pede em -Consulted a decisão aceita' $r 2 @('pede em -Consulted a decisão aceita')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'strategic', '-Part', 'PROJETO', '-Subject', 'banco', '-Origin', 'arc', '-Consulted', 'none', '-Text', 'trocar o banco?', '-Detail', 'trocar o SQLite', '-Root', $pI)
Check 'v3.66.0 B: strategic pede a categoria no -Detail' $r 2 @('começando pela categoria')
Put $pI '.team-project/.active-run' '{ "trilha": "sprint", "id": "1", "desde": "2026-11-23 10:00" }'
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'schedule', '-Part', 'S1', '-Subject', 'prazo', '-Origin', 'sm', '-Consulted', 'none', '-Text', 'estourar?', '-Detail', '+1 dia', '-Root', $pI)
Check 'v3.66.0 B: durante o sprint run, tipo que sobe não sai pelo impasse.ps1 (R25 c)' $r 2 @('durante o sprint run a rota ao stakeholder vem do run.ps1 next')
Remove-Item -LiteralPath (Join-Path $pI '.team-project/.active-run') -Force
$r = Invoke-Check 'impasse.ps1' @('close', '-Id', 'S1-I1', '-Summary', 'usa o plugin oficial do teclado', '-Root', $pI)
Check 'v3.66.0 B: close sem -Ref — recusa' $r 2 @('close pede -Ref')
$r = Invoke-Check 'impasse.ps1' @('close', '-Id', 'S1-I1', '-Summary', 'usa o plugin oficial do teclado', '-Ref', '.team-project/README.md', '-Allow', 'npm install @capacitor/keyboard@^8', '-Root', $pI)
Check 'v3.66.0 E: close liga a decisão ao documento; instalação aprovada fica com a sessão, em nome da decisão' $r 0 @('S1-I1 fechado — usa o plugin oficial do teclado', 'autorizado pela decisão S1-I1: a sessão roda agora `npm install @capacitor/keyboard@\^8`')
$r = Invoke-Check 'impasse.ps1' @('list', '-Format', 'review', '-Root', $pI)
Check 'v3.66.0 F: list -Format review — a seção "Decidido pelo time sem você", em palavras simples' $r 0 @('## Decidido pelo time sem você', '\| usa o plugin oficial do teclado \| Arquiteto \| decisão técnica \(Arquiteto\)', 'não perguntou de novo: a seta fecha\? \| o time \| já decidido', 'esperando você: cards lado a lado\? \| você \| subiu a você: muda o que a parte entrega')
$r = Invoke-Check 'impasse.ps1' @('owner', '-Path', '.team-project/sprints/1/stories/H-1.md', '-Root', $pI)
Check 'v3.66.0 I: owner — o dono pelo ownership.json, com a linha Agent' $r 0 @('dono: PO', 'Agent: subagent_type "team:product-owner"')
Put $pI '.team-project/sprints/1/retrospective.md' "# Retro`n"
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'product-rule', '-Part', 'H-X', '-Subject', 'alerta', '-Origin', 'po prepare', '-Consulted', 'none', '-Text', 'texto do alerta?', '-Root', $pI)
$rmI2 = [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/README.md'), $utf8)
Check 'v3.66.0 F: com o sprint fechado, o prepare grava no sprint em preparação (n+1) e o README segue no corrente' @{ Code = $r.Code; Out = "$($r.Out)`nF=$(Test-Path (Join-Path $pI '.team-project/sprints/2/team-decisions.jsonl'))`nRM=$($rmI2 -match '\*\*Sprint corrente\*\* \| \*\*1\*\*')" } 0 @('S2-I1 · product-rule', 'o sprint em preparação; a Planning herda', 'F=True', 'RM=True')

# kanban -Sprint <n> -Init: o quadro da abertura gerado, com a Série, o Registro e as Decisões do time
Copy-Item -LiteralPath (Join-Path $pI '.team-project/sprints/1/sprint-backlog.md') (Join-Path $pI '.team-project/sprints/2/sprint-backlog.md')
$r = Invoke-Check 'kanban.ps1' @('-Sprint', '2', '-Init', '-Opened', '2026-11-23', '-Root', $pI)
$kI = [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/sprints/2/kanban.md'), $utf8)
$cI = if (Test-Path (Join-Path $pI '.team-project/sprints/2/consumption.md')) { [System.IO.File]::ReadAllText((Join-Path $pI '.team-project/sprints/2/consumption.md'), $utf8) } else { '' }
Check 'v3.66.0 E: kanban -Sprint 2 -Init gera o quadro (dia 0 na data do ③), com a Série, o Registro e as Decisões do time herdadas do prepare' @{ Code = $r.Code; Out = "$($r.Out)`n$kI`n$cI" } 0 @('kanban: sprints/2/kanban.md criado — dia 0 em 2026-11-23', '## Controle', '### Decisões do time', 'em andamento: texto do alerta\?', '\| 0 \| 2026-11-23 \| Abertura do sprint — \*\*pacote aprovado\*\*', '## Registro de transições')
Put $pI '.team-project/sprints/3/sprint-backlog.md' ([System.IO.File]::ReadAllText((Join-Path $pI '.team-project/sprints/1/sprint-backlog.md'), $utf8))
Put $pI '.team-project/sprints/3/kanban.md' "# Kanban — Sprint 3`n`n## Kanban`n`n## Controle`n`n### Bloqueios e riscos abertos`n`n| # | x |`n|---|---|`n"
$r = Invoke-Check 'kanban.ps1' @('-Sprint', '3', '-Init', '-Opened', '2026-11-23', '-Root', $pI)
Check 'v3.66.0 E: kanban já aberto sem a Série — o -Init só acrescenta a Série e o Registro' $r 0 @('sem Série — acrescentei a Série \(linha 0 em 2026-11-23\) e o Registro de transições')

# knowledge -Consolidated: o fim da consolidação apaga o arquivo que o próprio script abriu
Put $pI '.team-project/architect/consolidation.md' "# Consolidação`n"
$r = Invoke-Check 'knowledge.ps1' @('-Consolidated', '-Root', $pI)
Check 'v3.66.0 E: knowledge -Consolidated apaga architect/consolidation.md, sem perguntar' @{ Code = $r.Code; Out = "$($r.Out)`nEX=$(Test-Path (Join-Path $pI '.team-project/architect/consolidation.md'))" } 0 @('consolidação encerrada — architect/consolidation.md apagado', 'EX=False')

# run.ps1 next sem a Série no quadro: recusa e dá o comando de reparo
$pN = Join-Path $tmp 'v3660-serie'; New-Project $pN
foreach ($f in 'burndown.md', 'kanban.md', 'consumption.md') { Remove-Item -LiteralPath (Join-Path $pN ".team-project/sprints/1/$f") -Force -ErrorAction SilentlyContinue }
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pN)
Check 'v3.66.0 E: run next sem a Série (nem no kanban.md, nem no consumption.md, nem no burndown.md) — recusa com o comando de reparo' $r 2 @('está sem a Série do burndown', 'kanban\.ps1" -Sprint 1 -Init -Opened', 'sem formulário ao')


# ---- v3.66.0 etapa 2 (R36): o run e o portão leem a matriz; a rota do script entra no registro; a pendência R34 pelo raise ----
$com66 = (Resolve-Path (Join-Path $checks '..\..\hooks\common.ps1')).Path
$prR = Join-Path $tmp 'v3660-owner-probe.ps1'
[System.IO.File]::WriteAllText($prR, (". '$(Join-Path $checks 'lib.ps1')'; . '$com66'" + "`n" + 'foreach ($c in ''requirement'', ''screen'', ''design'', ''appearance'', ''process'', ''scenario'', ''executor'', ''code'') { $o = Resolve-ImpasseOwner $c; if ($o) { "$c=$($o.Role)|$($o.Command)|$($o.Short)|$($o.Label)" } else { "$c=nenhum" } }' + "`n" + '"PO=" + (Get-RoleByOwnerName ''PO'') + ";ARQ=" + (Get-RoleByOwnerName ''Arquiteto'')'), (New-Object System.Text.UTF8Encoding($true)))
$oR = & powershell -NoProfile -ExecutionPolicy Bypass -File $prR 2>&1 | Out-String
Check 'v3.66.0 G: o dono de cada causa de GAP e de achado vem da matriz (causes → tipo → dono), e o papel pelo nome do dono vem do ownership.json' @{ Code = 0; Out = $oR } 0 @('requirement=product-owner\|/po\|o PO\|requisito', 'screen=user-experience\|/ux\|o UX\|tela', 'design=architect\|/arc question\|o Arquiteto\|desenho', 'scenario=quality-assurance\|/qa\|o QA\|cenário', 'executor=quality-assurance\|/qa\|o QA\|executor do plugin', 'code=nenhum', 'PO=product-owner;ARQ=architect')
$pG = Join-Path $tmp 'v3660-rota'; New-Project $pG
$prG = Join-Path $tmp 'v3660-route-probe.ps1'
[System.IO.File]::WriteAllText($prG, (". '$(Join-Path $checks 'lib.ps1')'; . '$com66'" + "`n" + "Set-AskRoute '$pG' 'bloqueio' 'T-041' 'nenhuma Task elegível'; Set-AskRoute '$pG' 'bloqueio' 'T-041' 'nenhuma Task elegível'; Get-Content -Raw -Encoding UTF8 '$pG/.team-project/.ask-route'; Set-AskRoute '$pG' ''; Get-Content -Raw -Encoding UTF8 '$pG/.team-project/sprints/1/team-decisions.jsonl'"), (New-Object System.Text.UTF8Encoding($true)))
$oG = & powershell -NoProfile -ExecutionPolicy Bypass -File $prG 2>&1 | Out-String
Check 'v3.66.0 G: a rota do run.ps1 entra no registro da trilha com o tipo da matriz (blocked), uma vez só no next repetido, e fecha quando o run a apaga' @{ Code = 0; Out = $oG } 0 @('"rota":"bloqueio".*"impasse":"S1-I1"', '"id":"S1-I1","event":"raise".*"origin":"run.ps1","type":"blocked","part":"T-041"', '^(?![\s\S]*"id":"S1-I2")', '"id":"S1-I1","event":"close".*"summary":"superado: a rota saiu sem resposta registrada do stakeholder"')
$pJ66 = Join-Path $tmp 'v3660-r34'; New-Project $pJ66
$rmJ = [System.IO.File]::ReadAllText((Join-Path $pJ66 '.team-project/README.md'), $utf8)
[System.IO.File]::WriteAllText((Join-Path $pJ66 '.team-project/README.md'), ($rmJ -replace '## 2\. Situação atual', "**Identificador remoto:** HORTA`n`n## 2. Situação atual" -replace '1\. nenhuma', "1. [RESOLVIDO em 2026-11-20 — x] [HORTA · S1 · ③ pacote] Aprova?`n`n## 7a. Registro de consultores`n`nnada"), $utf8)
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'scope', '-Part', 'H-Q', '-Subject', 'cards', '-Origin', 'po', '-Consulted', 'none', '-Text', 'Os cards podem ficar lado a lado?', '-Detail', 'muda o card ativo', '-Root', $pJ66)
$rmJ2 = [System.IO.File]::ReadAllText((Join-Path $pJ66 '.team-project/README.md'), $utf8)
$s7 = [regex]::Match($rmJ2, '(?ms)^## 7\..*?(?=^## 7a)').Value
Check 'v3.66.0 J: com Identificador remoto, o raise grava a pendência DENTRO da §7 com o prefixo R34 e o {subject:} (a G3 confere)' @{ Code = $r.Code; Out = "$($r.Out)`nS7=$s7" } 0 @('pendência 2 gravada na §7 do README — a pergunta começa com \[HORTA · S1 · H-Q\]', 'S7=[\s\S]*2\. \[HORTA · S1 · H-Q\] Os cards podem ficar lado a lado\? \{subject: cards\} — material: muda o card ativo — \d{4}-\d\d-\d\d \d\d:\d\d')
$r = Invoke-Check 'impasse.ps1' @('close', '-Id', 'S1-I1', '-Summary', 'quando couber', '-Ref', '.team-project/README.md', '-Root', $pJ66)
$rmJ3 = [System.IO.File]::ReadAllText((Join-Path $pJ66 '.team-project/README.md'), $utf8)
Check 'v3.66.0 J: o close marca a pendência como resolvida, e o mesmo assunto não volta a subir' @{ Code = $r.Code; Out = "$($r.Out)`n$rmJ3" } 0 @('pendência 2 da §7 marcada como resolvida', '2\. \[RESOLVIDO em \d{4}-\d\d-\d\d — quando couber\] \[HORTA · S1 · H-Q\]')
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'scope', '-Part', 'H-Q', '-Subject', 'cards', '-Origin', 'po', '-Consulted', 'none', '-Text', 'de novo?', '-Detail', 'x', '-Root', $pJ66)
Check 'v3.66.0 J: o já decidido (registro e §7) recusa a pergunta repetida' $r 3 @('já foi decidido')


# ---- v3.66.0 (item K, regra 36): o plano pleno diz o que reaproveita e qual padrão usa (standards §4.6 e §4.7) ----
$pK = Join-Path $tmp 'v3660-reuso'; New-Project $pK
$plKp = '.team-project/sprints/1/plan/T-041-export.md'
$plKf = Join-Path $pK $plKp
$plK0 = [System.IO.File]::ReadAllText($plKf, $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: sprint com o ③ aprovado antes da v3.66.0 — a regra 36 não entra no meio (n-a)' @{ Code = 0; Out = $r.Out } 0 @('\| reuso \| n-a \| sprint com o ③ aprovado antes da v3\.66\.0')
Edit-File (Join-Path $pK '.team-project/sprints/1/sprint-backlog.md') '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | 2026-11-25 |'
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: plano pleno sem a §2a — reprova com a forma das linhas' $r 1 @("\| reuso \| falhou \| plano pleno sem '## 2a\. Reuse and patterns'", 'reuses:', 'pattern: <Name> — <problem> — <simpler alternative rejected>')
function Set-Reuse([string]$Lines) { [System.IO.File]::WriteAllText($plKf, ($plK0 -replace '(?m)^## 3\. ', "## 2a. Reuse and patterns`n$Lines`n`n## 3. "), $utf8) }
Set-Reuse "- reuses: ``src/export/formatter.ts`` — o formatador de moeda do relatório`n- new: ``src/export/csv.ts```n- pattern: Strategy"
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: new: sem o motivo e pattern: sem o problema e a alternativa — reprova os dois' $r 1 @("'new:' sem o motivo", "'pattern:' sem o problema e a alternativa descartada", 'regra 36')
Set-Reuse "- reuses: ``src/export/formatter.ts`` — o formatador de moeda do relatório`n- extends: ``src/export/job.ts`` — ganha o parâmetro do formato`n- new: ``src/export/csv.ts`` — nenhum exportador gera CSV; procurei em src/export`n- pattern: Strategy — o formato do arquivo varia por pedido — um switch no job"
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: §2a completa — ok, com a contagem por tipo de linha' @{ Code = 0; Out = $r.Out } 0 @('\| reuso \| ok \| 1 reuses · 1 extends · 1 new · 1 pattern')
Set-Reuse "- none: a Task só corrige a regra que já existe em src/export/job.ts"
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: sem peça nova, none: com o motivo — ok' @{ Code = 0; Out = $r.Out } 0 @('\| reuso \| ok \| 1 none')
[System.IO.File]::WriteAllText($plKf, ($plK0 -replace '(?m)^(\*\*Estimativa:\*\*[^\r\n]*)', "`$1 · **Trilha:** leve"), $utf8)
if ([System.IO.File]::ReadAllText($plKf, $utf8) -notmatch 'Trilha:\*\*\s*leve') { [System.IO.File]::WriteAllText($plKf, "**Trilha:** leve`n" + $plK0, $utf8) }
$r = Invoke-Check 'plan.ps1' @('-Plan', $plKp, '-Root', $pK)
Check 'v3.66.0 K: a variante leve fica de fora da regra 36' @{ Code = 0; Out = $r.Out } 0 @('\| reuso \| n-a \| trilha leve')

# ---- v3.66.0 (item F): o /team-usage mostra a medida da matriz de impasses ----
$pU = Join-Path $tmp 'v3660-usage'; New-Project $pU
$null = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'product-rule', '-Part', 'H-X', '-Subject', 'alerta', '-Origin', 'po', '-Consulted', 'none', '-Text', 'texto do alerta?', '-Root', $pU)
$r = Invoke-Check 'team-view.ps1' @('-View', 'usage', '-Sprint', '1', '-Root', $pU)
Check 'v3.66.0 F: /team-usage traz os impasses do sprint (resolvidos, em andamento, subidos, recusados, por tipo) e as recusas da G3, G24 e G26' $r 0 @('Impasses \(matriz, R36\):', '1 no registro · o time resolveu 0 · em andamento com o dono 1 · subiram ao stakeholder 0 · recusados por já decididos 0', 'por tipo: product-rule 1')

# ---- v3.66.0 (item H): a sequência do 🔺 GAP para a G7, da matriz (§1a) ----
$pH = Join-Path $tmp 'v3660-gaproute'; New-Project $pH
$prH = Join-Path $tmp 'v3660-gaproute-probe.ps1'
[System.IO.File]::WriteAllText($prH, (". '$(Join-Path $checks 'lib.ps1')'" + "`n" + "'REQ=' + ((Set-GapRoute '$pH' 'T-077' 'requirement') -join '>'); 'ENV=' + ((Set-GapRoute '$pH' 'T-077' 'environment') -join '>'); 'SCN=' + ((Set-GapRoute '$pH' 'T-077' 'scenario') -join '>'); Clear-GapRoute '$pH' 'T-099'; 'KEPT=' + [string](Get-GapRoute '$pH').task; Clear-GapRoute '$pH' 'T-077'; 'GONE=' + [string](`$null -eq (Get-GapRoute '$pH'))"), (New-Object System.Text.UTF8Encoding($true)))
$oH = & powershell -NoProfile -ExecutionPolicy Bypass -File $prH 2>&1 | Out-String
Check 'v3.66.0 H: a sequência do GAP vem da matriz (requisito PO → Arquiteto → dev; sem causa na matriz, Arquiteto → dev; cenário QA → dev) e sai com a Task' @{ Code = 0; Out = $oH } 0 @('REQ=product-owner>architect>developer', 'ENV=architect>developer', 'SCN=quality-assurance>developer', 'KEPT=T-077', 'GONE=True')

# ---- v3.68.2: o impasse pela causa (garden S8, 05/12/2026) ----
$p682 = Join-Path $tmp 'v3682-causa'; New-Project $p682
$sb682 = Join-Path $p682 '.team-project/sprints/1/sprint-backlog.md'
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'ambiente: suíte estoura o teto de 40 min', '-Root', $p682)
Check 'v3.68.2 F3: -To blocked -Reason sem -Cause e sem etiqueta do script — recusado, com as causas da matriz §1c' $r 2 @('pede -Cause <causa>', 'environment · ceiling · executor · plugin', 'Nada gravado')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'a suíte andava e chegou ao teto de 40 min', '-Cause', 'ceiling', '-Root', $p682)
Check 'v3.68.2 F3: -Cause ceiling → o dono é o Arquiteto, não sobe ao stakeholder; a coluna Degrau grava a causa e a versão' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($sb682, $utf8) } 0 @('T-041a \S+ → 🔴', '\| T-041a \| a suíte andava e chegou ao teto de 40 min \| Arquiteto desde \d{4}-\d\d-\d\d · causa ceiling · v\d+\.\d+\.\d+ \| Arquiteto \(o comando andava[^|]*não sobe ao stakeholder', '^(?![\s\S]*T-041a \| a suíte[^\r\n]*escalado ao stakeholder)')
$r = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'decidir se a suíte fica sem rodar neste sprint', '-Cause', 'outside', '-Root', $p682)
Check 'v3.68.2: Task já em 🔴 com -Reason ganha a linha da nova causa, sem trocar o marcador' @{ Code = $r.Code; Out = $r.Out + "`n" + [System.IO.File]::ReadAllText($sb682, $utf8) } 0 @('mark: T-041a segue 🔴 · nova causa \(outside → PO \+ Arquiteto \(degrau 1\)\)', '\| T-041a \| decidir se a suíte[^|]*\| par PO\+Arquiteto desde [^|]*causa outside')
$o682 = & $lib63 "`$b = Get-BlockInfo '$(Join-Path $p682 '.team-project/sprints/1')'; 'C=' + `$b['T-041a'].Cause + ';V=' + `$b['T-041a'].Version; 'OLD=' + (Test-VersionBefore '' '3.68.2') + ';SAME=' + (Test-VersionBefore '3.68.2' '3.68.2') + ';BEFORE=' + (Test-VersionBefore '3.67.10' '3.68.2')"
Check 'v3.68.2: Get-BlockInfo lê a causa e a versão da última linha; linha sem versão conta como anterior' @{ Code = 0; Out = $o682 } 0 @('C=outside;V=\d+\.\d+\.\d+', 'OLD=True;SAME=False;BEFORE=True')
# F7: a Task parada numa versão anterior volta uma vez a 🟨 no next; parada de novo na versão atual, fica.
$p682r = Join-Path $tmp 'v3682-reabre'; New-Project $p682r
$sb682r = Join-Path $p682r '.team-project/sprints/1/sprint-backlog.md'
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'o toque cai na mensagem do primeiro toque', '-Cause', 'executor', '-Root', $p682r)
$sbT682 = [System.IO.File]::ReadAllText($sb682r, $utf8)
[System.IO.File]::WriteAllText($sb682r, ([regex]::Replace($sbT682, 'causa executor · v\d+\.\d+\.\d+', 'causa executor · v3.0.0')), $utf8)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p682r)
$rl682 = $(try { [System.IO.File]::ReadAllText((Join-Path $p682r '.team-project/sprints/1/run-log.md'), $utf8) } catch { '' })
Check 'v3.68.2 F7: Task em 🔴 parada numa versão anterior do plugin → o next a reabre uma vez (🟨), com a linha no run-log e a notícia ao stakeholder' @{ Code = $r.Code; Out = $r.Out + "`nRL=" + $rl682 } 0 @('mark: T-041a 🔴 → 🟨', 'retomada uma vez na v\d', 'Retomei uma parte que tinha parado', 'RL=[\s\S]*T-041a \| reaberta pela versão nova do plugin \(v3\.0\.0 → v')
$null = Invoke-Check 'mark.ps1' @('-Task', 'T-041a', '-To', 'blocked', '-Reason', 'o toque cai de novo na mensagem', '-Cause', 'executor', '-Root', $p682r)
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p682r)
Check 'v3.68.2 F7: parada de novo na versão atual → o next não a reabre outra vez' $r 0 @('^(?![\s\S]*retomada uma vez)', '^(?![\s\S]*mark: T-041a 🔴 → 🟨)')
# F6 e F9: a pendência da rota vence quando as Tasks saem de 🔴; a rota apagada fecha como "respondido" só com a resposta.
$p682s = Join-Path $tmp 'v3682-pend'; New-Project $p682s
$rm682 = [System.IO.File]::ReadAllText((Join-Path $p682s '.team-project/README.md'), $utf8)
[System.IO.File]::WriteAllText((Join-Path $p682s '.team-project/README.md'), ($rm682 -replace '## 2\. Situação atual', "**Identificador remoto:** HORTA`n`n## 2. Situação atual" -replace '1\. nenhuma', "1. [HORTA · S1 · T-104,T-108 bloqueio] A revisão final espera. — material: rota bloqueio do sprint run: Task em 🔴 — 2026-12-05 14:24`n2. [HORTA · S1 · revisão final] Algo manual. — material: kanban.md — 2026-12-05 02:59`n`n## 7a. Registro`n`nnada"), $utf8)
$o682s = & $lib63 "'V=' + ((Resolve-StalePendings '$p682s' @('T-108')) -join ','); 'W=' + ((Resolve-StalePendings '$p682s' @()) -join ','); [System.IO.File]::ReadAllText('$p682s/.team-project/README.md')"
Check 'v3.68.2 F6: pendência da rota vence só quando TODAS as Tasks dela saem de 🔴; a pendência escrita à mão não é tocada' @{ Code = 0; Out = $o682s } 0 @('V=\s', 'W=1\b', '1\. \[RESOLVIDO em \d{4}-\d\d-\d\d — vencida: T-104, T-108 saiu de parado sem precisar da resposta\] \[HORTA · S1 · T-104,T-108 bloqueio\]', '2\. \[HORTA · S1 · revisão final\] Algo manual')
$prS682 = Join-Path $tmp 'v3682-route-probe.ps1'
[System.IO.File]::WriteAllText($prS682, (". '$(Join-Path $checks 'lib.ps1')'; . '$com66'" + "`n" + "Set-AskRoute '$p682s' 'bloqueio' 'T-200' 'nenhuma Task elegível' -WaitsFor 'ladder'; 'A=' + (Get-Content -Raw -Encoding UTF8 '$p682s/.team-project/.ask-route'); `$x = Set-AskRouteReady '$p682s' 'o par concluiu que falta decidir o escopo'; 'B=' + (Get-Content -Raw -Encoding UTF8 '$p682s/.team-project/.ask-route'); `$null = Set-ImpassePendingResolved '$p682s' ([int]`$x.pendencia) 'tirar do sprint'; Set-AskRoute '$p682s' 'bloqueio' 'T-200' 'nenhuma Task elegível' -WaitsFor 'ladder'; 'C=' + (Get-Content -Raw -Encoding UTF8 '$p682s/.team-project/.ask-route'); Set-AskRoute '$p682s' ''; Set-AskRoute '$p682s' 'ambiente' 'T-201' 'queda' -WaitsFor 'repair'; Set-AskRouteRepairFailed '$p682s' 'adb offline'; 'D=' + (Get-Content -Raw -Encoding UTF8 '$p682s/.team-project/.ask-route'); Set-AskRoute '$p682s' '' -Because 'o dev começou de novo'; 'J=' + (Get-Content -Raw -Encoding UTF8 '$p682s/.team-project/sprints/1/team-decisions.jsonl')"), (New-Object System.Text.UTF8Encoding($true)))
$oS682 = & powershell -NoProfile -ExecutionPolicy Bypass -File $prS682 2>&1 | Out-String
Check 'v3.68.2 F1 · F4 · F9: a rota em espera não grava pendência; o ladder a passa a ready com a pendência; o next repetido não a volta a esperar; o reparo que falha passa a de ambiente ao degrau 1 (v3.70.0); a trilha diz respondido × superado' @{ Code = 0; Out = $oS682 } 0 @('A=\{"rota":"bloqueio"[^\r\n]*"ready":false,"waitsFor":"ladder"', 'A=(?![^\r\n]*pendencia)', 'B=[^\r\n]*"ready":true[^\r\n]*"prefix":"\[HORTA · S1 · T-200 bloqueio\]"', 'C=[^\r\n]*"ready":true', 'D=[^\r\n]*"rota":"ambiente"[^\r\n]*"ready":false,"waitsFor":"ladder"[^\r\n]*o reparo do alvo falhou[^\r\n]*adb offline', '"event":"raise"[^\r\n]*"type":"blocked"[^\r\n]*"consulted":"run\.ps1 next"[^\r\n]*"waitsFor":"ladder"', '"event":"close"[^\r\n]*"summary":"respondido: tirar do sprint"', '"event":"close"[^\r\n]*"summary":"superado: o dev começou de novo"')

# ---- v3.73.0: o registro único do bloqueio e a régua pelas linhas da Task (garden S9, T-130) ----
# A regra (lib.ps1 Get-BlockDecision): o mesmo bloqueio que um dono recebeu 2 vezes sobe; o mesmo na mesma árvore depois do dev
# ou do operator vai ao Arquiteto; 3 idas seguidas ao dev com o mesmo vai ao Arquiteto; senão, quem a natureza manda.
$pr73 = Join-Path $tmp 'v3730-rule.ps1'
[System.IO.File]::WriteAllText($pr73, (". '$(Join-Path $checks 'lib.ps1')'" + "`n" + @'
function St($sig, $tree, $to, $kind) { [pscustomobject]@{ at = '2026-12-10 10:00:00'; sig = $sig; tree = $tree; to = $to; kind = $kind } }
'D1=' + (Get-BlockDecision @() 'S' 'T1' 'dev').To
'D2=' + (Get-BlockDecision @((St 'S' 'T1' 'dev' 'fail')) 'S' 'T1' 'dev').To
'D2b=' + (Get-BlockDecision @((St 'S' 'T1' 'operator' 'proof')) 'S' 'T1' 'operator').To
'D3=' + (Get-BlockDecision @((St 'S' 'T1' 'dev' 'fail'), (St 'S' 'T2' 'dev' 'fail'), (St 'S' 'T3' 'dev' 'fail')) 'S' 'T4' 'dev').To
'D4=' + (Get-BlockDecision @((St 'S' 'T1' 'dev' 'fail'), (St 'S' 'T2' 'dev' 'fail')) 'S' 'T3' 'dev').To
'D5=' + (Get-BlockDecision @((St 'S' 'T1' 'architect' 'repeat')) 'S' 'T2' 'dev').To
$d6 = Get-BlockDecision @((St 'S' 'T1' 'architect' 'repeat'), (St 'S' 'T2' 'dev' 'fail'), (St 'S' 'T3' 'architect' 'repeat')) 'S' 'T4' 'dev'
'D6=' + $d6.To + ' · ' + $d6.Why
'D7=' + (Get-BlockDecision @((St 'gap:design' 'T1' 'architect' 'gap'), (St 'gap:design' 'T1' 'architect' 'gap')) 'gap:design' 'T1' 'architect').To
'D8=' + (Get-BlockDecision @((St 'gap:design' 'T1' 'architect' 'gap'), (St 'gap:design' 'T1' 'architect' 'gap')) 'gap:design' 'T2' 'architect').To
'D9=' + (Get-BlockDecision @((St 'S' 'T1' 'dev' 'fail')) 'outra' 'T1' 'dev').To
'F1=' + (Get-BlockDevFails ([pscustomobject]@{ Steps = @((St 'S' '' 'dev' 'fail'), (St 'S' '' 'dev' 'fail')); Sonnet = 0 }))
'F2=' + (Get-BlockDevFails ([pscustomobject]@{ Steps = @((St 'S' '' 'dev' 'fail'), (St 'S' '' 'dev' 'fail'), (St 'S' '' 'architect' 'repeat'), (St 'S' '' 'dev' 'fail')); Sonnet = 0 }))
'F3=' + (Get-BlockDevFails ([pscustomobject]@{ Steps = @((St 'S' '' 'dev' 'fail'), (St 'S' '' 'dev' 'fail')); Sonnet = 2 }))
'F4=' + (Get-BlockDevFails ([pscustomobject]@{ Steps = @((St 'S' '' 'dev' 'fail'), (St 'gap:design' '' 'architect' 'gap'), (St 'S' '' 'dev' 'fail')); Sonnet = 0 }))
'G1=' + (ConvertTo-BlockSig @('| R7 | falhou | verify em 2026-12-10 10:00:01 árvore abcdef123456 |', '| R12 | falhou |   x  |') 'design').Replace("`n", ' ¦ ')
'@), (New-Object System.Text.UTF8Encoding($true)))
$o73 = & powershell -NoProfile -ExecutionPolicy Bypass -File $pr73 2>&1 | Out-String
Check 'v3.73.0 regra única: novo → quem a natureza manda; igual na mesma árvore → Arquiteto; 3 idas ao dev → Arquiteto; 2 idas ao dono → sobe; no GAP só na mesma árvore; a conta do modelo recomeça na resposta do dono' @{ Code = 0; Out = $o73 } 0 @('(?m)^D1=dev\s*$', '(?m)^D2=architect\s*$', '(?m)^D2b=architect\s*$', '(?m)^D3=architect\s*$', '(?m)^D4=dev\s*$', '(?m)^D5=dev\s*$', '(?m)^D6=ladder · o mesmo bloqueio voltou depois de ir 2 vezes ao dono \(Arquiteto', '(?m)^D7=ladder\s*$', '(?m)^D8=architect\s*$', '(?m)^D9=dev\s*$', '(?m)^F1=2\s*$', '(?m)^F2=1\s*$', '(?m)^F3=0\s*$', '(?m)^F4=1\s*$', '(?m)^G1=gap:design ¦ \| R12 \| falhou \| x \| ¦ \| R7 \| falhou \| verify em <data> árvore <hash> \|')

# O mesmo 🔺 GAP, na mesma árvore, depois de ir 2 vezes ao Arquiteto → 🔴 -Cause repeated e a fila segue (antes: o Arquiteto de novo).
$pG73 = Join-Path $tmp 'v3730-gap'; New-Project $pG73
$ErrorActionPreference = 'Continue'; & git -C $pG73 init -q 2>$null; Put $pG73 '.gitignore' ".team-project/`n"; Put $pG73 'src/a.ts' "export const a = 1`n"; & git -C $pG73 add -A 2>$null; & git -C $pG73 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
Put $pG73 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`n🔺 GAP — T-041 — passo 2 do plano`n`n**Cause:** design`n**O que encontrei no código:** a.ts:1 — o plano manda um lote que não existe`n"
$r1 = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $pG73)
$r2 = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $pG73)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'gap', '-Root', $pG73)
$sbG73 = [System.IO.File]::ReadAllText((Join-Path $pG73 '.team-project/sprints/1/sprint-backlog.md'), $utf8)
Check 'v3.73.0: o mesmo 🔺 GAP na mesma árvore — 1ª e 2ª ao Arquiteto, a 3ª vai a 🔴 com causa repeated, a fila segue e nenhum dono é disparado' @{ Code = $r.Code; Out = "R1=$(if ($r1.Out -match 'Arquiteto em instância NOVA') { 'arq' })`nR2=$(if ($r2.Out -match 'Arquiteto em instância NOVA') { 'arq' })`n" + $r.Out + "`n" + $sbG73 } 0 @('R1=arq', 'R2=arq', 'o mesmo bloqueio voltou depois de ir 2 vezes ao dono', 'T-041 🔴 bloqueada: o mesmo bloqueio depois da resposta do dono · a fila segue', 'causa repeated', '^(?![\s\S]*Decida o 🔺 GAP)')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $pG73)
Check 'v3.73.0: depois do 🔴 repeated, o start recusa a Task (exit 2)' $r 2 @('está em 🔴', 'a fila segue')

# A mesma reprovação do done que já foi 2 vezes ao Arquiteto → sobe (🔴 repeated), sem um 3º Arquiteto.
$pR73 = Join-Path $tmp 'v3730-repro'; New-Project $pR73
Remove-Item -LiteralPath (Join-Path $pR73 '.team-project/sprints/1/evidence/T-041.md') -Force
Edit-File (Join-Path $pR73 '.team-project/sprints/1/sprint-backlog.md') "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
Edit-File (Join-Path $pR73 '.team-project/sprints/1/burndown.md') "| T-041 | $($e.build) → $($e.qa) | 2026-09-03 15:00 | QA |" ''
Remove-Line (Join-Path $pR73 '.team-project/sprints/1/burndown.md') "| 2 | 2026-09-03 15:00 | T-041 $($e.build) → $($e.qa) | 2 | 2 |"
Put $pR73 '.team-project/guards.json' '{ "verify": { "suite": "echo ok" } }'
Put $pR73 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $pR73 init -q 2>$null; Put $pR73 '.gitignore' ".team-project/`n"; & git -C $pR73 add -A 2>$null; & git -C $pR73 -c user.email=t@t -c user.name=t commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$plR73 = Join-Path $pR73 '.team-project/sprints/1/plan/T-041-export.md'
[System.IO.File]::WriteAllText($plR73, [System.IO.File]::ReadAllText($plR73, $utf8).Replace("## 3. Ambiente", "**Verificação:** comando — ``npm test```n**Aceite:** não roda — sem alvo neste projeto`n**Documentos vivos:** ``docs/api.md```n`n## 3. Ambiente"), $utf8)
$tR73 = (& powershell -NoProfile -Command ". '$(Join-Path $checks 'lib.ps1')'; Get-WorkTree '$pR73'" | Out-String).Trim()
Put $pR73 '.team-project/verify/1/T-041/result.json' (@{ task = 'T-041'; full = @{ at = '2026-12-10 10:00:00'; tree = $tR73; commands = @(@{ key = 'suite'; command = 'echo ok'; exit = 1; environment = $null }) } } | ConvertTo-Json -Depth 5)
Put $pR73 '.team-project/sprints/1/delivery/T-041.md' "## Entrega — T-041`n`nrodei a suíte`n"
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $pR73)
$blR73 = Join-Path $pR73 '.team-project/sprints/1/handoff/T-041-bloqueio.json'
$ledR73 = [System.IO.File]::ReadAllText($blR73, $utf8) | ConvertFrom-Json
Check 'v3.73.0: a 1ª reprovação (suíte vermelha) vai ao dev e grava o passo dev/fail no registro' @{ Code = $r.Code; Out = $r.Out + "`nTO=$($ledR73.steps[0].to)/$($ledR73.steps[0].kind)" } 0 @('run\.ps1 start -Task T-041', 'TO=dev/fail')
$sR73 = [string]$ledR73.steps[0].sig
[System.IO.File]::WriteAllText($blR73, (@{ task = 'T-041'; sonnet = 0; steps = @(@{ at = '2026-12-10 11:00:00'; sig = $sR73; tree = 'outra1'; to = 'architect'; kind = 'repeat' }, @{ at = '2026-12-10 12:00:00'; sig = $sR73; tree = 'outra2'; to = 'architect'; kind = 'repeat' }) } | ConvertTo-Json -Depth 4 -Compress), $utf8)
$r = Invoke-Check 'run.ps1' @('done', '-Task', 'T-041', '-Result', 'ok', '-Root', $pR73)
Check 'v3.73.0: a mesma reprovação depois de 2 idas ao Arquiteto → 🔴 repeated, sem 3º Arquiteto nem dev' $r 0 @('o mesmo bloqueio voltou depois de ir 2 vezes ao dono \(Arquiteto', 'T-041 🔴 bloqueada: o mesmo bloqueio depois da resposta do dono · a fila segue', '^(?![\s\S]*team:architect)', '^(?![\s\S]*team:developer)')

# A régua julga só as linhas da Task (git blame): a função antiga intocada não reprova; a nova vale pelo limite cheio; a antiga
# tocada, sem teto na régua (baseline sem maxFnLoc, como o do garden), vira aviso.
$pQ73 = Join-Path $tmp 'v3730-regua'
Put $pQ73 'm.json' '{"limits":{"fileLoc":900,"fanOut":10,"complexity":10,"functionLoc":50,"params":5,"cloneLines":20,"cloneTokens":100},"files":[{"path":"x.ts","loc":200,"module":"a","layer":"dominio","functions":[{"name":"velha","line":1,"complexity":2,"loc":60,"params":1},{"name":"nova","line":70,"complexity":2,"loc":60,"params":1},{"name":"tocada","line":140,"complexity":2,"loc":60,"params":1}]}],"edges":[],"clones":[],"modules":{"map":[{"name":"a"}],"source":"03"},"sources":{"edges":"scan","functions":"tool","clones":"tool"},"layers":{"dominio":[""]},"duplication":{"pct":0}}'
Put $pQ73 'b-sem.json' '{"schema":1,"sprint":"8","files":{"x.ts":{"loc":200}},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[]}'
Put $pQ73 'b-com.json' '{"schema":1,"sprint":"8","files":{"x.ts":{"loc":200,"maxFnLoc":60}},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[],"sources":{"functions":"tool","edges":"scan","clones":"tool"}}'
$qp73 = Join-Path $tmp 'v3730-rows.ps1'
[System.IO.File]::WriteAllText($qp73, @'
param([string]$Checks, [string]$MPath, [string]$BPath, [string]$Lines)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1')
$mo = Get-Content -Raw -Encoding UTF8 $MPath | ConvertFrom-Json
$bo = Get-Content -Raw -Encoding UTF8 $BPath | ConvertFrom-Json
$set = New-Object 'System.Collections.Generic.HashSet[int]'; foreach ($i in @($Lines -split ',' | Where-Object { $_ })) { [void]$set.Add([int]$i) }
$r = Get-QmRows $mo $bo @('x.ts') @{ Mode = 'reprova'; Why = 't' } @{ architecture = $false; metrics = $false; duplication = $false } @{ 'x.ts' = $set }
foreach ($x in $r.Rows) { if ($x.regra -eq 'Q6') { "Q6=$($x.resultado) :: $($x.linha)" } }
'@, (New-Object System.Text.UTF8Encoding($true)))
$oQ73a = & powershell -NoProfile -ExecutionPolicy Bypass -File $qp73 -Checks $checks -MPath (Join-Path $pQ73 'm.json') -BPath (Join-Path $pQ73 'b-sem.json') -Lines '70,71,72,150' 2>&1 | Out-String
Check 'v3.73.0 régua: a função nova acima do limite reprova; a antiga intocada não; a antiga tocada sem teto na régua vira aviso' @{ Code = 0; Out = $oQ73a } 0 @('(?m)^Q6=falhou :: 1: x\.ts:70 nova \(60 linhas\)', '(?m)^Q6=aviso :: 1: x\.ts:140 tocada \(60 linhas\)[^\r\n]*a régua não mediu funções', '^(?![\s\S]*x\.ts:1 velha)')
$oQ73b = & powershell -NoProfile -ExecutionPolicy Bypass -File $qp73 -Checks $checks -MPath (Join-Path $pQ73 'm.json') -BPath (Join-Path $pQ73 'b-com.json') -Lines '150' 2>&1 | Out-String
Check 'v3.73.0 régua: só a antiga tocada, dentro do teto da régua → ok, e a linha conta as antigas fora do que a Task mudou' @{ Code = 0; Out = $oQ73b } 0 @('(?m)^Q6=ok :: 3 função\(ões\) medidas por tool · 2 antiga\(s\) acima do limite fora do que a Task mudou', '^(?![\s\S]*Q6=aviso)', '^(?![\s\S]*Q6=falhou)')
# As linhas da Task pelo git blame: commit "T-041: …", o que ainda não tem commit (salvo arquivo alheio) e o arquivo fora do git.
$pB73 = Join-Path $tmp 'v3730-blame'
$ErrorActionPreference = 'Continue'
& git init -q $pB73 2>$null
Put $pB73 'a.ts' "l1`nl2`nl3`n"; & git -C $pB73 add -A 2>$null; & git -C $pB73 -c user.email=t@t -c user.name=t commit -qm 'init' 2>$null
[System.IO.File]::AppendAllText((Join-Path $pB73 'a.ts'), "l4`nl5`n"); & git -C $pB73 -c user.email=t@t -c user.name=t commit -qam 'T-041: soma' 2>$null
[System.IO.File]::AppendAllText((Join-Path $pB73 'a.ts'), "l6`n"); & git -C $pB73 -c user.email=t@t -c user.name=t commit -qam 'T-041a: outra' 2>$null
[System.IO.File]::AppendAllText((Join-Path $pB73 'a.ts'), "l7`n")
Put $pB73 'c.ts' "n1`nn2`n"
$ErrorActionPreference = 'Stop'
$oB73 = & $lib63 ". '$(Join-Path $checks 'quality-lib.ps1')'; . '$(Join-Path $checks 'quality-phases.ps1')'; `$o = Get-QmTaskLines '$pB73' 'T-041' @('a.ts', 'c.ts'); 'A=' + ((@(`$o['a.ts']) | Sort-Object) -join ','); 'C=' + ((@(`$o['c.ts']) | Sort-Object) -join ','); `$f = Get-QmTaskLines '$pB73' 'T-041' @('a.ts') @('a.ts'); 'F=' + ((@(`$f['a.ts']) | Sort-Object) -join ',')"
Check 'v3.73.0 régua: as linhas da Task são as do commit dela (não as da T-041a), as sem commit e as do arquivo novo; no arquivo alheio, o sem commit não conta' @{ Code = 0; Out = $oB73 } 0 @('(?m)^A=4,5,7\s*$', '(?m)^C=1,2\s*$', '(?m)^F=4,5\s*$')
$oS73 = & $lib63 ". '$(Join-Path $checks 'quality-lib.ps1')'; `$m = Get-Content -Raw -Encoding UTF8 '$(Join-Path $pQ73 'm.json')' | ConvertFrom-Json; `$b = New-QmBaseline `$m `$null '9' 0 'qa'; 'S=' + `$b.sources.functions + '/' + `$b.sources.edges; 'M1=' + (Test-QmBaselineMeasured (Get-Content -Raw -Encoding UTF8 '$(Join-Path $pQ73 'b-sem.json')' | ConvertFrom-Json) 'functions'); 'M2=' + (Test-QmBaselineMeasured (Get-Content -Raw -Encoding UTF8 '$(Join-Path $pQ73 'b-com.json')' | ConvertFrom-Json) 'functions')"
Check 'v3.73.0 régua: o baseline grava o que a medida trouxe (sources); o antigo sem maxFnLoc conta como sem medida de funções' @{ Code = 0; Out = $oS73 } 0 @('S=tool/scan', 'M1=False', 'M2=True')

# v3.74.0 (R1, garden S9 T-109a): a função que já existia e teve a assinatura mudada pela Task segue a exceção, sem passar do
# valor dela; a nova (nome ausente no texto de antes da Task) vale pelo limite cheio; sem o texto de antes, como na v3.73.0.
$pR1 = Join-Path $tmp 'v3740-r1'
Put $pR1 'm14.json' '{"limits":{"fileLoc":900,"fanOut":10,"complexity":10,"functionLoc":50,"params":5,"cloneLines":20,"cloneTokens":100},"files":[{"path":"x.ts","loc":200,"module":"a","layer":"dominio","functions":[{"name":"LoteService.criar","line":10,"complexity":14,"loc":20,"params":3},{"name":"novinha","line":40,"complexity":12,"loc":10,"params":1}]}],"edges":[],"clones":[],"modules":{"map":[{"name":"a"}],"source":"03"},"sources":{"edges":"scan","functions":"tool","clones":"tool"},"layers":{"dominio":[""]},"duplication":{"pct":0}}'
Put $pR1 'm15.json' '{"limits":{"fileLoc":900,"fanOut":10,"complexity":10,"functionLoc":50,"params":5,"cloneLines":20,"cloneTokens":100},"files":[{"path":"x.ts","loc":200,"module":"a","layer":"dominio","functions":[{"name":"LoteService.criar","line":10,"complexity":15,"loc":20,"params":3}]}],"edges":[],"clones":[],"modules":{"map":[{"name":"a"}],"source":"03"},"sources":{"edges":"scan","functions":"tool","clones":"tool"},"layers":{"dominio":[""]},"duplication":{"pct":0}}'
Put $pR1 'b.json' '{"schema":1,"sprint":"8","files":{"x.ts":{"loc":200,"maxComplexity":10,"maxFnLoc":30,"maxParams":3}},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[{"rule":"Q6","path":"x.ts","value":14,"id":"DT-021"}],"sources":{"functions":"tool","edges":"scan","clones":"tool"}}'
Put $pR1 'antes.ts' "export class LoteService {`n  criar(a: string) {`n    return this.repo.salvar(a);`n  }`n}`n"
$qpR1 = Join-Path $tmp 'v3740-rows.ps1'
[System.IO.File]::WriteAllText($qpR1, @'
param([string]$Checks, [string]$MPath, [string]$BPath, [string]$Lines, [string]$PriorPath)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1')
$mo = Get-Content -Raw -Encoding UTF8 $MPath | ConvertFrom-Json
$bo = Get-Content -Raw -Encoding UTF8 $BPath | ConvertFrom-Json
$set = New-Object 'System.Collections.Generic.HashSet[int]'; foreach ($i in @($Lines -split ',' | Where-Object { $_ })) { [void]$set.Add([int]$i) }
$pr = $null; if ($PriorPath) { $pr = @{ 'x.ts' = (Get-Content -Raw -Encoding UTF8 $PriorPath) } }
$r = Get-QmRows $mo $bo @('x.ts') @{ Mode = 'reprova'; Why = 't' } @{ architecture = $false; metrics = $false; duplication = $false } @{ 'x.ts' = $set } $pr
foreach ($x in $r.Rows) { if ($x.regra -eq 'Q6') { "Q6=$($x.resultado) :: $($x.linha)" } }
'@, (New-Object System.Text.UTF8Encoding($true)))
$oR1a = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpR1 -Checks $checks -MPath (Join-Path $pR1 'm14.json') -BPath (Join-Path $pR1 'b.json') -Lines '10,11,40,41' -PriorPath (Join-Path $pR1 'antes.ts') 2>&1 | Out-String
Check 'v3.74.0 R1: assinatura de criar mudada pela Task, complexidade 14 = a exceção DT-021 → não reprova; novinha (nome ausente antes) acima de 10 → reprova como nova' @{ Code = 0; Out = $oR1a } 0 @('(?m)^Q6=falhou :: 1: x\.ts:40 novinha \(complexidade 12\) — nova, limite 10', '^(?![\s\S]*x\.ts:10 LoteService\.criar)')
$oR1b = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpR1 -Checks $checks -MPath (Join-Path $pR1 'm15.json') -BPath (Join-Path $pR1 'b.json') -Lines '10,11' -PriorPath (Join-Path $pR1 'antes.ts') 2>&1 | Out-String
Check 'v3.74.0 R1: a mesma criar subindo a 15, acima da exceção (14) → reprova como tocada, com a exceção na linha' @{ Code = 0; Out = $oR1b } 0 @('(?m)^Q6=falhou :: 1: x\.ts:10 LoteService\.criar \(complexidade 15\) — tocada, teto complexidade 10 [^\r\n]*· exceção até 14')
$oR1c = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpR1 -Checks $checks -MPath (Join-Path $pR1 'm14.json') -BPath (Join-Path $pR1 'b.json') -Lines '10,11' 2>&1 | Out-String
Check 'v3.74.0 R1: sem o texto de antes da Task (sem git) → como na v3.73.0: a assinatura da Task faz criar nova e ela reprova' @{ Code = 0; Out = $oR1c } 0 @('(?m)^Q6=falhou :: 1: x\.ts:10 LoteService\.criar \(complexidade 14\) — nova')
# O texto de antes da Task: o pai do primeiro commit dela no arquivo, o HEAD sem commit dela, '' no arquivo novo, nada no alheio.
$pP1 = Join-Path $tmp 'v3740-prior'
$ErrorActionPreference = 'Continue'
& git init -q $pP1 2>$null
Put $pP1 'a.ts' "function criar(a) {}`n"; Put $pP1 'b.ts' "function velha() {}`n"; & git -C $pP1 add -A 2>$null; & git -C $pP1 -c user.email=t@t -c user.name=t commit -qm 'init' 2>$null
Put $pP1 'a.ts' "function criar(a, b) {}`n"; & git -C $pP1 -c user.email=t@t -c user.name=t commit -qam 'T-041: parametro' 2>$null
Put $pP1 'a.ts' "function criar(a, b, c) {}`n"; & git -C $pP1 -c user.email=t@t -c user.name=t commit -qam 'T-041 (checkpoint, sem fechar): mais um' 2>$null
Put $pP1 'b.ts' "function velha() {}`nfunction nova() {}`n"
Put $pP1 'c.ts' "function c1() {}`n"; Put $pP1 'd.ts' "function d1() {}`n"
$ErrorActionPreference = 'Stop'
$qpP1 = Join-Path $tmp 'v3740-prior.ps1'
[System.IO.File]::WriteAllText($qpP1, @'
param([string]$Checks, [string]$Root)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1'); . (Join-Path $Checks 'quality-phases.ps1')
$o = Get-QmTaskPrior $Root 'T-041' @('a.ts', 'b.ts', 'c.ts', 'd.ts') @('d.ts')
foreach ($k in 'a.ts', 'b.ts', 'c.ts', 'd.ts') { if ($o.ContainsKey($k)) { "$k=[" + ($o[$k] -replace '\s+$', '') + ']' } else { "$k=ausente" } }
$n = Get-QmTaskPrior $Root '' @('a.ts'); 'SEMID=' + ($null -eq $n)
'@, (New-Object System.Text.UTF8Encoding($true)))
$oP1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $qpP1 -Checks $checks -Root $pP1 2>&1 | Out-String
Check 'v3.74.0 R1: o texto de antes da Task — pai do 1º commit dela (a.ts), HEAD sem commit dela (b.ts), vazio no arquivo novo (c.ts), nada no alheio (d.ts), $null sem id' @{ Code = 0; Out = $oP1 } 0 @('(?m)^a\.ts=\[function criar\(a\) \{\}\]', '(?m)^b\.ts=\[function velha\(\) \{\}\]', '(?m)^c\.ts=\[\]', '(?m)^d\.ts=ausente', 'SEMID=True')

# A recusa do impasse raise durante o sprint run diz o comando que leva a decisão (antes a sessão pausou sem saber).
$pI73 = Join-Path $tmp 'v3730-raise'; New-Project $pI73
Put $pI73 '.team-project/.active-run' '{ "trilha": "sprint", "id": "1", "desde": "2026-12-10 10:00" }'
$r = Invoke-Check 'impasse.ps1' @('raise', '-Type', 'strategic', '-Part', 'PROJETO', '-Subject', 'banco', '-Origin', 'arc', '-Consulted', 'none', '-Text', 'trocar o banco?', '-Detail', 'trocar o SQLite', '-Root', $pI73)
Check 'v3.73.0: impasse raise durante o sprint run — recusado, com o mark.ps1 -Cause outside que leva a decisão e a fila seguindo' @{ Code = $(if ($r.Code -ne 0) { 0 } else { 1 }); Out = $r.Out } 0 @('mark\.ps1 -Task <ID> -To blocked', '-Cause outside', 'a fila segue', 'impasse\.ps1 ladder')

# ---- v3.66.1: a suíte do plugin mais rápida e que sobrevive à sessão (run-all-tests.ps1, suite-blocks.ps1) ----
# Um repositório falso (develop + branch) com scripts, hooks, um documento e duas suítes falsas — uma de conferências, uma de
# guardas com três grupos. O run-all-tests.ps1 roda contra ele (-Root, -CheckSuite, -GuardSuite, -TimesFile, -RunsDir), sem
# tocar a suíte real nem o test-times.json da máquina.
$raF = Join-Path $PSScriptRoot 'run-all-tests.ps1'
$sbF = Join-Path $PSScriptRoot 'suite-blocks.ps1'
$fr = Join-Path $tmp 'v3661-repo'
foreach ($f in @('scripts/checks/lib.ps1', 'scripts/checks/kanban.ps1', 'scripts/checks/gate.ps1', 'hooks/pre-tool.ps1', 'hooks/stop.ps1')) { Put-Bom $fr $f "# $f`n" }
Put-Bom $fr 'scripts/checks/run.ps1' "# run`n. (Join-Path `$PSScriptRoot 'gate.ps1')`n"
Put $fr 'docs/guia.md' "# guia`n"
Put-Bom $fr 'scripts/checks/tests/fake-check.ps1' (@'
$ErrorActionPreference = 'Stop'
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('fake-check-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
New-Item -ItemType Directory -Force $tmp | Out-Null
$rows = @(); $fail = 0
function Invoke-Check([string]$Script) { return @{ Code = 0; Out = $Script } }
function Check([string]$Name, $Result, [int]$Code) { $ok = $Result.Code -eq $Code; if (-not $ok) { $script:fail++; Write-Output "---- $Name falhou" }; $script:rows += [pscustomobject]@{ Caso = $Name; Exit = $Result.Code; Ok = $(if ($ok) { 'ok' } else { 'FALHOU' }); Seg = 0 } }
function Use-Gate { if ($false) { . (Join-Path $PSScriptRoot 'gate.ps1') }; 'gate' }
@@INI@@
$k1 = Invoke-Check 'kanban.ps1'
Check 'f-kanban' $k1 0
$k2 = Invoke-Check 'run.ps1'
Check 'f-run' $k2 0
$k3 = @{ Code = 0; Out = 'ver docs/guia.md' }
Check 'f-guia' $k3 0
$k4 = @{ Code = 0; Out = (Use-Gate) }
Check 'f-preambulo' $k4 0
$k5 = @{ Code = $(if ($env:FAKE_FAIL) { 1 } else { 0 }); Out = $(if ($env:FAKE_WAIT) { Start-Sleep ([int]$env:FAKE_WAIT) }; 'x') }
Check 'f-lento' $k5 0
@@FIM@@
'@).Replace('@@INI@@', '# ==== início dos casos ====').Replace('@@FIM@@', '# ==== fim dos casos ====')
Put-Bom $fr 'scripts/checks/tests/fake-guard.ps1' (@'
param([string]$Groups = '', [string]$ResultFile = '', [switch]$CheckGroups, [int]$Workers = 2)
$ErrorActionPreference = 'Stop'
. '@@SB@@'
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('fake-guard-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
New-Item -ItemType Directory -Force $tmp | Out-Null
$state = Join-Path $tmp 'estado.txt'
$cases = @(
    @{ Name = 'g-base'; Script = 'pre-tool.ps1'; Run = { $true } },
    # ---------- v9.1 — grupo A: monta o estado ----------
    @{ Name = 'g-a1'; Script = 'pre-tool.ps1'; Run = { Set-Content -LiteralPath $state 'ok'; $true } },
    # ---------- v9.2 — grupo B: o hook stop ----------
    @{ Name = 'g-b1'; Script = 'stop.ps1'; Run = { (-not $env:FAKE_DEP) -or (Test-Path -LiteralPath $state) } }
)
$gg = Get-GuardGroups $PSCommandPath
if ($CheckGroups) { $cg = Invoke-GuardGroupCheck $PSCommandPath $gg $tmp $Workers; $cg.Lines; Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue; if ($cg.Bad) { exit 1 }; exit 0 }
$sel = @(0..($cases.Count - 1)); if ($Groups) { $sel = @(); foreach ($gi in @($Groups -split '[,\s]+' | Where-Object { $_ })) { $sel += @(Get-GuardGroupCases $gg ([int]$gi) $cases.Count) } }
$rows = @(); $fail = 0
foreach ($ci in $sel) { $c = $cases[$ci]; $ok = [bool](& $c.Run); if (-not $ok) { $fail++ }; $rows += [pscustomobject]@{ Caso = $c.Name; Esperado = 0; Obtido = 0; Ok = $(if ($ok) { 'ok' } else { 'FALHOU' }); Mensagem = ''; Seg = 0 } }
if ($ResultFile) { [System.IO.File]::WriteAllText($ResultFile, (ConvertTo-Json -InputObject ([ordered]@{ fail = $fail; rows = @($rows) }) -Depth 4), (New-Object System.Text.UTF8Encoding($false))) }
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Write-Output ("{0} casos · {1} falharam" -f $sel.Count, $fail)
if ($fail) { exit 1 }; exit 0
'@).Replace('@@SB@@', $sbF)
$frT = Join-Path $tmp 'v3661-times.json'
[System.IO.File]::WriteAllText($frT, '{"f-lento":30,"f-kanban":1}', $utf8)
$frA = @('-Root', $fr, '-CheckSuite', (Join-Path $fr 'scripts/checks/tests/fake-check.ps1'), '-GuardSuite', (Join-Path $fr 'scripts/checks/tests/fake-guard.ps1'), '-TimesFile', $frT, '-RunsDir', (Join-Path $tmp 'v3661-runs'), '-Workers', '2')
$raR = { param([string[]]$A) $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $raF @A 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
$gitF = { $ErrorActionPreference = 'Continue'; $null = & git -C $fr @args 2>$null }
& $gitF init -q; & $gitF checkout -q -b develop; & $gitF add -A; & $gitF -c user.email=t@t -c user.name=t commit -qm init; & $gitF checkout -q -b feat
# B · -Changed: só o que a mudança toca (o C3 sempre)
$chgR = { param([string]$Rel, [string]$Add) if ($Rel) { [System.IO.File]::AppendAllText((Join-Path $fr $Rel), $Add, $utf8) }; $o = & $raR ($frA + @('-Changed', '-ListBlocks')); & $gitF checkout -q -- .; $o }
$r = & $chgR 'scripts/checks/kanban.ps1' "# muda`n"
Check 'v3.66.1 B: mudança só no kanban.ps1 roda só o bloco que o cita, e o C3' @{ Code = $(if ($r.Out -notmatch 'cita run\.ps1|guard-\d') { $r.Code } else { 9 }); Out = $r.Out } 0 @('mudou: scripts/checks/kanban\.ps1', 'entrou: cita kanban\.ps1 \(mudou\)', '-Changed: 1 bloco\(s\)/grupo\(s\) entram; 7 unidade\(s\)/grupo\(s\) ficam de fora; o C3 \(release\.ps1\) roda sempre')
$r = & $chgR 'scripts/checks/lib.ps1' "# muda`n"
Check 'v3.66.1 B: mudança no lib.ps1 (biblioteca comum) roda tudo' $r 0 @('biblioteca comum alterada \(scripts/checks/lib\.ps1\): roda tudo', 'guard-3', '; 0 unidade\(s\)/grupo\(s\) ficam de fora')
$r = & $chgR 'hooks/stop.ps1' "# muda`n"
Check 'v3.66.1 B: mudança num hook roda o grupo das guardas que o chama' @{ Code = $(if ($r.Out -notmatch '(?m)^(guard-[12]|check-)') { $r.Code } else { 9 }); Out = $r.Out } 0 @('(?m)^guard-3 ', 'entrou: cita stop\.ps1 \(mudou\)')
$r = & $chgR 'docs/guia.md' "mais`n"
Check 'v3.66.1 B: mudança só num documento roda o C3 e o bloco que cita o documento' $r 0 @('entrou: cita guia\.md \(mudou\)', '-Changed: 1 bloco\(s\)/grupo\(s\) entram; 7 .*roda sempre')
$r = & $chgR '' ''
Check 'v3.66.1 B: sem mudança nenhuma, só o C3' $r 0 @('-Changed: 0 arquivo\(s\)', '-Changed: 0 bloco\(s\)/grupo\(s\) entram; 8 .*o C3 \(release\.ps1\) roda sempre')
$r = & $chgR 'scripts/checks/gate.ps1' "# muda`n"
Check 'v3.66.1 B: script alterado entra também pelo script que o carrega e pela função do preâmbulo que o cita' $r 0 @('entrou: cita run\.ps1 \(carrega gate\.ps1, que mudou\)', 'entrou: usa Use-Gate do preâmbulo, que carrega gate\.ps1 \(mudou\)')
[System.IO.File]::WriteAllText((Join-Path $fr 'scripts/checks/tests/fake-check.ps1'), ([System.IO.File]::ReadAllText((Join-Path $fr 'scripts/checks/tests/fake-check.ps1'), $utf8).Replace("'ver docs/guia.md'", "'ver docs/guia.md de novo'")), (New-Object System.Text.UTF8Encoding($true)))
$r = & $raR ($frA + @('-Changed', '-ListBlocks')); & $gitF checkout -q -- .
Check 'v3.66.1 B: linha alterada na própria suíte roda a unidade dela' $r 0 @('entrou: caso alterado na suíte', '-Changed: 1 bloco')
# A · nível lento (f-lento mediu 30 s)
$prA = Join-Path $tmp 'v3661-tier.ps1'
[System.IO.File]::WriteAllText($prA, ". '$sbF'`n`$t = @{ a = 25.0; b = 15.0 }`n'A=' + (Get-UnitTier ([pscustomobject]@{ Checks = @('x', 'a') }) `$t 20)`n'B=' + (Get-UnitTier ([pscustomobject]@{ Checks = @('b') }) `$t 20)`n'N=' + (Get-UnitTier ([pscustomobject]@{ Checks = @('novo') }) `$t 20)`n", (New-Object System.Text.UTF8Encoding($true)))
$oA = & powershell -NoProfile -ExecutionPolicy Bypass -File $prA 2>&1 | Out-String
Check 'v3.66.1 A: o nível pelo último tempo — acima de 20 s lento, abaixo rápido, sem medição rápido' @{ Code = 0; Out = $oA } 0 @('A=slow', 'B=fast', 'N=fast')
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease'))
Check 'v3.66.1 A: sem parâmetro, o nível lento fica de fora e a saída diz quantos casos e quanto tempo' $r 0 @('4 casos · 0 falharam', 'nível lento fora: 1 casos \(≈ 30 s de trabalho poupados\) — -Full roda todos', 'sem o nível lento')
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease', '-Full'))
Check 'v3.66.1 A: -Full roda todos' @{ Code = $(if ($r.Out -notmatch 'nível lento fora') { $r.Code } else { 9 }); Out = $r.Out } 0 @('5 casos · 0 falharam', '-Full')
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease'))
Check 'v3.66.1 A: o caso que ficou rápido no -Full sai do nível lento na rodada seguinte' @{ Code = $(if ($r.Out -notmatch 'nível lento fora') { $r.Code } else { 9 }); Out = $r.Out } 0 @('5 casos · 0 falharam')
# D · rodada desacoplada: -Detach volta na hora; -Wait devolve o resumo e o código
$env:FAKE_FAIL = '1'
$swD = [System.Diagnostics.Stopwatch]::StartNew()
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease', '-Full', '-Detach'))
$dD = ([regex]::Match($r.Out, 'rodada desacoplada: (.+?) · processo (\d+)')).Groups[1].Value
Remove-Item Env:\FAKE_FAIL
Check 'v3.66.1 D: -Detach volta na hora com a pasta e o processo da rodada' @{ Code = $(if ($dD -and $swD.Elapsed.TotalSeconds -lt 30 -and (Test-Path -LiteralPath (Join-Path $dD 'job.json'))) { $r.Code } else { 9 }); Out = $r.Out } 0 @('rodada desacoplada: .+ · processo \d+', 'acompanhe: .*run-all-tests\.ps1 -Wait')
$r = & $raR @('-Wait', $dD, '-WaitSeconds', '120')
Check 'v3.66.1 D: -Wait espera o FIM e imprime o resumo — contagem, a falha com a saída dela, a parede — com o código da rodada' @{ Code = $r.Code; Out = ($r.Out + $(if (Test-Path -LiteralPath (Join-Path $dD 'summary.txt')) { ' SUMMARY-OK' })) } 1 @('---- f-lento falhou', '5 casos · 1 falharam', 'parede: ', 'FIM exit=1', 'SUMMARY-OK')
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease', '-Detach'))
$dD2 = ([regex]::Match($r.Out, 'rodada desacoplada: (.+?) · processo')).Groups[1].Value
$r = & $raR @('-Wait', $dD2, '-WaitSeconds', '120')
Check 'v3.66.1 D: a rodada desacoplada verde devolve 0 e o FIM exit=0' $r 0 @('5 casos · 0 falharam', 'FIM exit=0')
$r = & $raR @('-Wait', (Join-Path $tmp 'v3661-nada'), '-WaitSeconds', '1')
Check 'v3.66.1 D: -Wait numa pasta sem rodada diz isso (exit 2)' $r 2 @('nenhuma rodada em')
# C · as guardas em grupos: a conferência de independência acusa o grupo que só passa depois de outro
$gfF = Join-Path $fr 'scripts/checks/tests/fake-guard.ps1'
$env:FAKE_DEP = '1'
$oC = & powershell -NoProfile -ExecutionPolicy Bypass -File $gfF -CheckGroups 2>&1 | Out-String; $cC = $LASTEXITCODE
$oS = & powershell -NoProfile -ExecutionPolicy Bypass -File $gfF 2>&1 | Out-String; $cS = $LASTEXITCODE
Remove-Item Env:\FAKE_DEP
Check 'v3.66.1 C: -CheckGroups acusa o grupo que só passa depois de outro (em série, passa)' @{ Code = $(if ($cS -eq 0 -and $oS -match '3 casos · 0 falharam') { $cC } else { 9 }); Out = $oC } 1 @('grupo  3 \(v9\.2 — grupo B: o hook stop\): 1 falharam sozinho', 'g-b1', '3 grupos · 1 dependem de outro')
$oC = & powershell -NoProfile -ExecutionPolicy Bypass -File $gfF -CheckGroups 2>&1 | Out-String
Check 'v3.66.1 C: grupos independentes passam sozinhos' @{ Code = $LASTEXITCODE; Out = $oC } 0 @('3 grupos · 0 dependem de outro')
$r = & $raR ($frA + @('-Suites', 'guard', '-NoRelease'))
Check 'v3.66.1 C: o run-all-tests.ps1 roda cada grupo das guardas num processo, em paralelo' $r 0 @('3 casos · 0 falharam', 'bloco: guard-1 ', 'bloco: guard-2 ', 'bloco: guard-3 ')
$oL = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'run-guard-tests.ps1') -ListGroups 2>&1 | Out-String
Check 'v3.66.1 C: a suíte real das guardas — a soma dos grupos é a lista inteira, cada caso num grupo só' @{ Code = $LASTEXITCODE; Out = $oL } 0 @('(\d+) casos nos \d+ grupos · a lista tem \1 · cada caso num grupo só')
# v3.67.7: as duas suítes chamadas direto (sem a marca do run-all-tests.ps1) recusam e apontam o run-all-tests.ps1.
foreach ($sd in @(@('run-check-tests.ps1', 'check'), @('run-guard-tests.ps1', 'guard'))) {
    $rD = & { $ErrorActionPreference = 'Continue'; $o = & powershell -NoProfile -ExecutionPolicy Bypass -Command "Remove-Item Env:\TEAM_SUITE_RUNNER, Env:\TEAM_SUITE_DIRECT -ErrorAction SilentlyContinue; & '$(Join-Path $PSScriptRoot $sd[0])'; exit `$LASTEXITCODE" 2>&1 | Out-String; @{ Code = $LASTEXITCODE; Out = $o } }
    Check "v3.67.7: $($sd[0]) chamado direto recusa e aponta o run-all-tests.ps1" $rD 2 @("$([regex]::Escape($sd[0])) não se roda direto", 'run-all-tests\.ps1 -Full -Detach', "-Suites $($sd[1])", 'TEAM_SUITE_DIRECT')
}
# E · processos pela máquina
$prE = Join-Path $tmp 'v3661-workers.ps1'
[System.IO.File]::WriteAllText($prE, ". '$sbF'`nforeach (`$p in @(@(16, 32), @(4, 32), @(16, 7.5), @(16, 3), @(2, 32))) { `$w = Get-DefaultWorkers `$p[0] `$p[1]; 'W' + `$p[0] + '/' + `$p[1] + '=' + `$w.Workers + `$(if (`$w.Busy) { ' ocupada' }) }`n", (New-Object System.Text.UTF8Encoding($true)))
$oE = & powershell -NoProfile -ExecutionPolicy Bypass -File $prE 2>&1 | Out-String
Check 'v3.66.1 E: o padrão de processos — teto 6, núcleos − 1, memória ÷ 1,5 GB, máquina ocupada abaixo de 4 GB' @{ Code = 0; Out = $oE } 0 @('W16/32=6\b', 'W4/32=3\b', 'W16/7.5=5\b', 'W16/3=2 ocupada', 'W2/32=1\b')
$frE = @($frA | Where-Object { $_ -ne '-Workers' -and $_ -ne '2' })
$r = & $raR ($frE + @('-ListBlocks', '-FreeGB', '3', '-Cores', '16'))
Check 'v3.66.1 E: com pouca memória livre, sobe no máximo 2 processos e avisa' $r 0 @('máquina ocupada: 2 processos; a rodada fica mais lenta', 'processos: 2')
$r = & $raR ($frE + @('-ListBlocks', '-FreeGB', '3', '-Cores', '16', '-Workers', '3'))
Check 'v3.66.1 E: o -Workers explícito vence' @{ Code = $(if ($r.Out -notmatch 'máquina ocupada') { $r.Code } else { 9 }); Out = $r.Out } 0 @('processos: 3')
# Suspensão da máquina (tampa fechada): a sentinela e o run-all congelam junto com os casos. O teste suspende o processo
# deles (NtSuspendProcess), que é o que eles enxergam quando a máquina dorme.
$prS = Join-Path $tmp 'v3661-suspende.ps1'
[System.IO.File]::WriteAllText($prS, @"
param([string]`$Wd, [string]`$Log, [int]`$Pid2 = 0, [int]`$Sec = 10, [int]`$Delay = 4)
`$null = Add-Type -Namespace V3661 -Name Nt -MemberDefinition '[DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr h); [DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr h);'
if (`$Pid2) { `$x = Get-Process -Id `$Pid2; Start-Sleep `$Delay; [void][V3661.Nt]::NtSuspendProcess(`$x.Handle); Start-Sleep `$Sec; [void][V3661.Nt]::NtResumeProcess(`$x.Handle); 'SUSPENSO'; exit 0 }
`$c = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 60' -PassThru -WindowStyle Hidden
`$w = Start-Process powershell -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', `$Wd, '-Parent', `$PID, '-TimeoutSec', '10', '-Log', `$Log, '-SleepGapSec', '4' -PassThru -WindowStyle Hidden
Start-Sleep `$Delay
[void][V3661.Nt]::NtSuspendProcess(`$w.Handle); Start-Sleep `$Sec; [void][V3661.Nt]::NtResumeProcess(`$w.Handle)
Start-Sleep 3; `$c.Refresh(); 'VIVO-DEPOIS-DA-SUSPENSAO=' + (-not `$c.HasExited)
`$sw = [System.Diagnostics.Stopwatch]::StartNew(); while (-not `$c.HasExited -and `$sw.Elapsed.TotalSeconds -lt 25) { Start-Sleep -Milliseconds 500; `$c.Refresh() }
'CORTADO-NO-PRAZO=' + `$c.HasExited + ' LOG=' + (Test-Path -LiteralPath `$Log)
foreach (`$q in @(`$c, `$w)) { try { Stop-Process -Id `$q.Id -Force -ErrorAction SilentlyContinue } catch { } }
"@, (New-Object System.Text.UTF8Encoding($true)))
$oS = & powershell -NoProfile -ExecutionPolicy Bypass -File $prS -Wd (Join-Path $PSScriptRoot 'check-watchdog.ps1') -Log (Join-Path $tmp 'v3661-wd.log') 2>&1 | Out-String
Check 'v3.66.1: a sentinela desconta a suspensão da máquina — o caso são não é cortado ao acordar, e o preso segue cortado no prazo' @{ Code = 0; Out = $oS } 0 @('VIVO-DEPOIS-DA-SUSPENSAO=True', 'CORTADO-NO-PRAZO=True LOG=True')
$hT0 = (Get-FileHash -LiteralPath $frT).Hash
$env:FAKE_WAIT = '12'
$r = & $raR ($frA + @('-Suites', 'check', '-NoRelease', '-Full', '-SleepGapSec', '3', '-Detach'))
Remove-Item Env:\FAKE_WAIT
$dS = ([regex]::Match($r.Out, 'rodada desacoplada: (.+?) · processo (\d+)')).Groups[1].Value
$jS = [int]([regex]::Match($r.Out, 'processo (\d+)')).Groups[1].Value
$raP = $null; $swS = [System.Diagnostics.Stopwatch]::StartNew()
while (-not $raP -and $swS.Elapsed.TotalSeconds -lt 20) { $raP = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$jS" | Where-Object { $_.Name -eq 'powershell.exe' })[0]; if (-not $raP) { Start-Sleep -Milliseconds 300 } }
$oS2 = if ($raP) { & powershell -NoProfile -ExecutionPolicy Bypass -File $prS -Pid2 $raP.ProcessId -Sec 6 -Delay 3 2>&1 | Out-String } else { 'sem o processo do run-all' }
$r = & $raR @('-Wait', $dS, '-WaitSeconds', '120')
Check 'v3.66.1: o run-all percebe a suspensão — diz quanto dormiu e não grava os tempos da rodada' @{ Code = $(if ($oS2 -match 'SUSPENSO' -and (Get-FileHash -LiteralPath $frT).Hash -eq $hT0) { $r.Code } else { 9 }); Out = $r.Out + $oS2 } 0 @('a máquina ficou suspensa ~\d+ s durante a rodada', 'os tempos desta rodada não foram gravados', 'FIM exit=0')
# ---- v3.66.2 (garden S7, T-100, 24/11) — a régua de vida, o watcher paciente, o pulso do comando, a máquina acordada e a
# conversa enxuta. Os scripts dos casos vão com BOM: o texto deles tem acento e o PowerShell 5.1 lê sem BOM como ANSI.
$bom62 = New-Object System.Text.UTF8Encoding($true)
$v62a = Join-Path $tmp 'v3662-vida.ps1'
[System.IO.File]::WriteAllText($v62a, @'
param([string]$Lib, [string]$P)
. $Lib
. (Join-Path (Split-Path -Parent $Lib) '..\..\hooks\common.ps1')   # o registro de agentes (Get-LiveAgents) mora nos hooks
$u8 = New-Object System.Text.UTF8Encoding($false)
$tp = Join-Path $P '.team-project'; New-Item -ItemType Directory -Force $tp | Out-Null
$now = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'; $old = (Get-Date).AddMinutes(-70).ToString('yyyy-MM-dd HH:mm:ss')
$tr = Join-Path $P 'tr'; $sd = Join-Path $tr 'sessA\subagents'; New-Item -ItemType Directory -Force $sd | Out-Null
[System.IO.File]::WriteAllText((Join-Path $tp '.session-transcript'), (Join-Path $tr 'main.jsonl'), $u8)
[System.IO.File]::WriteAllText((Join-Path $tp 'usage.jsonl'), ('{"agent_id":"run1","role":"task-runner","ts":"' + $old + '","description":"Executor T-9","children":["dev1"]}' + "`n"), $u8)
function Set-Agents([string]$DevAt) { [System.IO.File]::WriteAllText((Join-Path $tp '.active-agents'), ('[{"type":"team:task-runner","desde":"' + $old + '","session":"sessA","parent":"","agent_id":"run1","work":"T-9","last":"aguardando filho","at":"' + $now + '"},{"type":"team:developer","desde":"' + $old + '","session":"sessA","parent":"run1","agent_id":"dev1","work":"T-9","last":"verify.ps1","at":"' + $DevAt + '"}]'), $u8) }
function Get-L([string]$W = 'T-9') { return (@(Get-LiveAgents $P $W | ForEach-Object { $_.agent_id }) -join ',') }
$cut = '{"type":"user","message":{"role":"user","content":[{"type":"text","text":"[Request interrupted by user]"}]}}'
Set-Agents $old; "1 dev-70min=" + (Get-L)
Set-Agents $now; "2 dev-vivo=" + (Get-L)
[System.IO.File]::WriteAllText((Join-Path $sd 'agent-dev1.jsonl'), ('{"type":"assistant","message":{"id":"m1"}}' + "`n" + $cut + "`n" + '{"type":"attachment"}' + "`n"), $u8)
"3 dev-interrompido=" + (Get-L)
"4 interrompido=" + (Test-AgentInterrupted $P ([pscustomobject]@{ agent_id = 'dev1'; session = 'sessA' }))
"5 qualquer=" + (Get-L '*')
[System.IO.File]::WriteAllText((Join-Path $sd 'agent-dev1.jsonl'), ($cut + "`n" + '{"type":"assistant","message":{"id":"m2"}}' + "`n"), $u8)
"6 retomado=" + (Get-L)
[System.IO.File]::WriteAllText((Join-Path $sd 'agent-dev1.jsonl'), ($cut + "`n"), $u8)
$st = @(Remove-StaleAgents $P 'T-9'); "7 limpeza=" + (@($st | ForEach-Object { $_.agent_id }) -join ',')
"8 motivo=" + ((Get-Content (Join-Path $tp '.interrupted') -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_.reason }) -join '|')
'@, $bom62)
$v62o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v62a -Lib (Join-Path $checks 'lib.ps1') -P (Join-Path $tmp 'v3662-vida') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.66.2 item A: a régua de vida — dev parado há 70 min sem rodada não segura o executor "aguardando filho"; dev vivo segura; dev com a interrupção no fim da transcrição está morto na hora (e volta a contar se a transcrição continua); a limpeza o tira com o motivo' @{ Code = 0; Out = $v62o } 0 @('(?m)^1 dev-70min=$', '(?m)^2 dev-vivo=run1,dev1$', '(?m)^3 dev-interrompido=$', '(?m)^4 interrompido=True$', '(?m)^5 qualquer=$', '(?m)^6 retomado=run1,dev1$', '(?m)^7 limpeza=dev1$', '8 motivo=.*interrompido \(fim na transcrição do subagente\)')

# Watcher paciente: a sonda diz "teto do watcher" quando o watcher do registro foi disparado há mais de run.watcherMaxMinutes.
$v62b = Join-Path $tmp 'v3662-teto.ps1'
[System.IO.File]::WriteAllText($v62b, @'
param([string]$Run, [string]$Proj)
$u8 = New-Object System.Text.UTF8Encoding($false)
$tp = Join-Path $Proj '.team-project'; New-Item -ItemType Directory -Force $tp | Out-Null
[System.IO.File]::WriteAllText((Join-Path $tp 'README.md'), "# Contexto`n`n## 2. Situacao atual`n`n| | |`n|---|---|`n| **Sprint corrente** | **7** $([char]0x2014) teste |`n", $u8)
$now = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
[System.IO.File]::WriteAllText((Join-Path $tp '.next-verdict'), ('{"acao":"esperar","task":"T-2","motivo":"x","at":"' + $now + '"}'), $u8)
function Set-W([int]$AgoMin) { $d = (Get-Date).AddMinutes(-$AgoMin).ToString('yyyy-MM-dd HH:mm:ss'); [System.IO.File]::WriteAllText((Join-Path $tp '.active-agents'), ('[{"type":"team:developer","desde":"' + $now + '","session":"s","parent":"","agent_id":"a1","work":"T-2","last":"Bash","at":"' + $now + '"},{"type":"team:watcher","desde":"' + $d + '","session":"s","parent":"","agent_id":"w1","work":"","last":"wait","at":"' + $now + '"}]'), $u8) }
function W { $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $Run wait -For 0 -Root $Proj 2>&1 | ForEach-Object { "$_" }) -join ' '; return "exit=$LASTEXITCODE $o" }
Set-W 61; "1 " + (W)
Set-W 5; "2 " + (W)
[System.IO.File]::WriteAllText((Join-Path $tp 'guards.json'), '{ "run": { "watcherMaxMinutes": 2 } }', $u8)
"3 " + (W)
'@, $bom62)
$v62bo = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v62b -Run (Join-Path $checks 'run.ps1') -Proj (Join-Path $tmp 'v3662-teto') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.66.2 item B: o watcher paciente tem teto — disparado há 61 min (padrão 60) a sonda diz "teto do watcher"; há 5 min, não; run.watcherMaxMinutes 2 vale' @{ Code = 0; Out = $v62bo } 0 @('1 exit=3 wait: vivo — T-2 .*teto do watcher \(60 min\)', '(?m)^2 exit=3 wait: vivo — T-2 (?!.*teto do watcher)', '3 exit=3 wait: vivo — T-2 .*teto do watcher \(2 min\)')

# O pulso do comando (heartbeat.json): a sonda conta da rodada em curso, diz que a 2ª rodada recomeçou do zero e quando a
# máquina dormiu, e mede a saída pelo tamanho real do log; sem crescer há 15 min (e sem CPU), POSSÍVEL TRAVAMENTO.
$v62c = Join-Path $tmp 'v3662-pulso.ps1'
[System.IO.File]::WriteAllText($v62c, @'
param([string]$Lib, [string]$D)
. $Lib
New-Item -ItemType Directory -Force $D | Out-Null
$f = { param([int]$m) (Get-Date).AddMinutes(-$m).ToString('yyyy-MM-dd HH:mm:ss') }
$sl = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 60' -PassThru -WindowStyle Hidden
Start-Sleep 1
function Set-Hb([int]$Started, [int]$Growth, [bool]$Done = $false) { [System.IO.File]::WriteAllText((Join-Path $D 'heartbeat.json'), (([ordered]@{ key = 'suite'; attempt = 2; reason = 'máquina suspensa 06:52–07:53'; started = (& $f $Started); at = (& $f 0); pid = $sl.Id; logBytes = 100; lastGrowth = (& $f $Growth); suspensions = @([ordered]@{ from = '2026-11-24 06:52:16'; to = '2026-11-24 07:53:14'; minutes = 61 }); done = $Done }) | ConvertTo-Json -Depth 4 -Compress), (New-Object System.Text.UTF8Encoding($false))) }
Set-Hb 3 1; "1 " + (Get-WaitPulse $sl.Id (& $f 95) $D).Text
Set-Hb 20 15; $p2 = Get-WaitPulse $sl.Id (& $f 95) $D; "2 parado=$($p2.Stalled) " + $p2.Text
Set-Hb 3 1 $true; "3 " + (Get-WaitPulse $sl.Id (& $f 95) $D).Text
"4 motivo=" + (Format-SuspensionReason ([ordered]@{ suspensions = @([ordered]@{ from = '2026-11-24 06:52:16'; to = '2026-11-24 07:53:14' }) }))
"5 motivo=" + (Format-SuspensionReason ([ordered]@{ suspensions = @() }))
try { Stop-Process -Id $sl.Id -Force } catch { }
'@, $bom62)
$v62co = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v62c -Lib (Join-Path $checks 'lib.ps1') -D (Join-Path $tmp 'v3662-pulso') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.66.2 item C: a sonda lê o pulso — há 3 min (da 2ª rodada, não da 1ª), "recomeçou do zero" com o motivo, a suspensão da rodada, "saída do comando há 1 min"; sem crescer há 15 min, travado; pulso encerrado não vale; o motivo da 2ª rodada em palavras' @{ Code = 0; Out = $v62co } 0 @('(?m)^1 há 3 min .*saída do comando há 1 min · 2ª rodada de suite desde \d\d:\d\d: recomeçou do zero \(máquina suspensa 06:52–07:53\) · máquina suspensa nesta rodada: 06:52–07:53', '2 parado=True há 20 min .*saída do comando há 15 min.*POSSÍVEL TRAVAMENTO', '(?m)^3 há 1h35 (?!.*recomeçou)', '4 motivo=máquina suspensa 06:52–07:53', '5 motivo=suspensão do sistema')

# v3.67.7: a sonda lê a contagem de testes do pulso — com o navegador vivo (processo filho novo), a contagem parada além do
# stallMinutes + 2 é POSSÍVEL TRAVAMENTO; contagem andando, ou no total, não é.
$v677p = Join-Path $tmp 'v3677-pulso.ps1'
[System.IO.File]::WriteAllText($v677p, @'
param([string]$Lib, [string]$D)
. $Lib
New-Item -ItemType Directory -Force $D | Out-Null
$f = { param([int]$m) (Get-Date).AddMinutes(-$m).ToString('yyyy-MM-dd HH:mm:ss') }
$sl = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Process powershell -ArgumentList ''-NoProfile'',''-Command'',''Start-Sleep 60'' -WindowStyle Hidden; Start-Sleep 60' -PassThru -WindowStyle Hidden
Start-Sleep 2
function Set-Hb([int]$Done, [int]$Total, [int]$ProgAgo) { [System.IO.File]::WriteAllText((Join-Path $D 'heartbeat.json'), (([ordered]@{ key = 'suite'; attempt = 1; reason = ''; started = (& $f 40); at = (& $f 0); pid = $sl.Id; logBytes = 900; lastGrowth = (& $f 0); suspensions = @(); done = $false; progressDone = $Done; progressTotal = $Total; progressAt = (& $f $ProgAgo); progressStallMin = 10 }) | ConvertTo-Json -Depth 4 -Compress), (New-Object System.Text.UTF8Encoding($false))) }
Set-Hb 3 3296 38; $p1 = Get-WaitPulse $sl.Id (& $f 40) $D; "1 parado=$($p1.Stalled) " + $p1.Text
Set-Hb 1200 3296 1; $p2 = Get-WaitPulse $sl.Id (& $f 40) $D; "2 parado=$($p2.Stalled) " + $p2.Text
Set-Hb 3296 3296 38; $p3 = Get-WaitPulse $sl.Id (& $f 40) $D; "3 parado=$($p3.Stalled) " + $p3.Text
Set-Hb 3 3296 11; $p4 = Get-WaitPulse $sl.Id (& $f 40) $D; "4 parado=$($p4.Stalled)"
Get-CimInstance Win32_Process -Filter "ParentProcessId=$($sl.Id)" | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force } catch { } }
try { Stop-Process -Id $sl.Id -Force } catch { }
'@, $bom62)
$v677po = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v677p -Lib (Join-Path $checks 'lib.ps1') -D (Join-Path $tmp 'v3677-pulso') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.67.7: a sonda mostra a contagem de testes e acusa a parada mesmo com processo filho novo e saída crescendo; contagem andando, no total ou dentro do prazo do verify (stallMinutes + 2) não' @{ Code = 0; Out = $v677po } 0 @('1 parado=True .*testes: 3 de 3296 \(último avanço há 38 min\).*POSSÍVEL TRAVAMENTO \(a contagem de testes não anda', '(?m)^2 parado=False .*testes: 1200 de 3296 \(último avanço há 1 min\)', '(?m)^3 parado=False .*testes: 3296 de 3296', '(?m)^4 parado=False')

# v3.67.9 (garden S8, T-120): a sonda disse "há 48 min" com 38 min de máquina suspensa e a sessão leu o teto de 40 min como
# vencido. O pulso traz o tempo acordado e o teto; a sonda os mostra e diz quanto falta para o verify encerrar sem avanço.
$v679p = Join-Path $tmp 'v3679-pulso.ps1'
[System.IO.File]::WriteAllText($v679p, @'
param([string]$Lib, [string]$D)
. $Lib
New-Item -ItemType Directory -Force $D | Out-Null
$f = { param([int]$m) (Get-Date).AddMinutes(-$m).ToString('yyyy-MM-dd HH:mm:ss') }
$sl = Start-Process powershell -ArgumentList '-NoProfile', '-Command', 'Start-Sleep 60' -PassThru -WindowStyle Hidden
Start-Sleep 1
function Set-Hb($Extra) { $h = [ordered]@{ key = 'suite'; attempt = 1; reason = ''; started = (& $f 48); at = (& $f 0); pid = $sl.Id; logBytes = 900; lastGrowth = (& $f 2); suspensions = @([ordered]@{ from = (& $f 40); to = (& $f 2); minutes = 38 }); done = $false; progressDone = 864; progressTotal = 3353; progressAt = (& $f 2); progressStallMin = 10 }; foreach ($k in $Extra.Keys) { $h[$k] = $Extra[$k] }; [System.IO.File]::WriteAllText((Join-Path $D 'heartbeat.json'), ($h | ConvertTo-Json -Depth 4 -Compress), (New-Object System.Text.UTF8Encoding($false))) }
Set-Hb @{ awakeMin = 10.4; limitMin = 40; progressAwake = 6.2 }; "1 " + (Get-WaitPulse $sl.Id (& $f 48) $D).Text
Set-Hb @{ awakeMin = 17; limitMin = 40; progressAwake = 6 }; "2 " + (Get-WaitPulse $sl.Id (& $f 48) $D).Text
Set-Hb @{}; "3 " + (Get-WaitPulse $sl.Id (& $f 48) $D).Text
Set-Hb @{ awakeMin = 12; limitMin = 40; progressAwake = 6; progressDone = 3353 }; "4 " + (Get-WaitPulse $sl.Id (& $f 48) $D).Text
try { Stop-Process -Id $sl.Id -Force } catch { }
'@, $bom62)
$v679po = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v679p -Lib (Join-Path $checks 'lib.ps1') -D (Join-Path $tmp 'v3679-pulso') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.67.9: a sonda mostra o tempo acordado contra o teto do comando (não só o relógio) e quanto falta para o verify encerrar sem avanço; pulso antigo, sem os campos, segue como antes; contagem completa não tem prazo' @{ Code = 0; Out = $v679po } 0 @('(?m)^1 há 48 min .*máquina suspensa nesta rodada: \d\d:\d\d–\d\d:\d\d · tempo acordado 10 de 40 min do teto do comando · testes: 864 de 3353 \(último avanço há 2 min\) · sem avanço, o verify encerra a rodada em ~6 min acordado', '(?m)^2 .*tempo acordado 17 de 40 min .*sem avanço além do prazo: o verify encerra a rodada agora', '(?m)^3 há 48 min (?!.*tempo acordado)(?!.*encerra a rodada)', '(?m)^4 .*testes: 3353 de 3353')
$v679l4 = @($v679po -split "`n" | Where-Object { $_ -match '^4 ' })
Check 'v3.67.9: com a contagem completa, a sonda não anuncia prazo de encerramento' @{ Code = 0; Out = "linha4=$($v679l4.Count) sem-prazo=$($v679l4.Count -eq 1 -and $v679l4[0] -notmatch 'encerra a rodada')" } 0 @('linha4=1 sem-prazo=True')

# O laço do Invoke-ProjectCommand grava o pulso e pede a máquina acordada só com prazo maior que keepAwakeMinMinutes e com
# keepAwake ligado (TEAM_TEST_KEEPAWAKE_LOG registra o pedido no lugar do Windows).
$v62d = Join-Path $tmp 'v3662-laco.ps1'
[System.IO.File]::WriteAllText($v62d, @'
param([string]$Lib, [string]$Rt)
. $Lib
$u8 = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Force (Join-Path $Rt '.team-project/verify') | Out-Null
$env:TEAM_TEST_HEARTBEAT_SEC = '1'
$ka = Join-Path $Rt 'ka.log'; $env:TEAM_TEST_KEEPAWAKE_LOG = $ka
$log = Join-Path $Rt '.team-project/verify/suite.log'
function Invoke-Case([string]$Guards, [double]$Tmo) {
    [System.IO.File]::WriteAllText((Join-Path $Rt '.team-project/guards.json'), $Guards, $u8)
    if (Test-Path -LiteralPath $ka) { Remove-Item -LiteralPath $ka -Force }
    $j = Start-Job -ScriptBlock { param($l, $d) . $l; Start-Sleep -Milliseconds 2500; (Get-WaitPulse $PID '' $d).Text } -ArgumentList $Lib, (Join-Path $Rt '.team-project/verify')
    $r = Invoke-ProjectCommand $Rt 'suite' 'for ($i = 0; $i -lt 5; $i++) { Write-Output "linha $i"; Start-Sleep 1 }' $log $Tmo ([pscustomobject]@{}) -Attempt 2 -AttemptReason 'teste'
    $mid = (Receive-Job $j -Wait) -join ' '; Remove-Job $j -Force
    $hb = Get-Content (Join-Path $Rt '.team-project/verify/heartbeat.json') -Raw | ConvertFrom-Json
    $k = if (Test-Path -LiteralPath $ka) { (Get-Content $ka) -join ' ' } else { '' }
    return "exit=$($r.exit) attempt=$($r.attempt) done=$($hb.done) bytes=$([int]($hb.logBytes -gt 0)) ka=[$k] acordado=$([double]$hb.awakeMin -gt 0) teto=$($hb.limitMin) meio=[$mid]"
}
"1 " + (Invoke-Case '{ "machine": { "keepAwakeMinMinutes": 0.01 } }' 1)
"2 " + (Invoke-Case '{ "machine": { "keepAwake": false, "keepAwakeMinMinutes": 0.01 } }' 1)
"3 " + (Invoke-Case '{ }' 1)
"4 " + (Invoke-Case '{ "machine": { "keepAwakeMinMinutes": 0.01, "keepAwakeDisplay": true } }' 1)
'@, $bom62)
$v62do = (& powershell -NoProfile -ExecutionPolicy Bypass -File $v62d -Lib (Join-Path $checks 'lib.ps1') -Rt (Join-Path $tmp 'v3662-laco') 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'v3.66.2 itens C e D: o laço do comando grava o pulso (a sonda no meio lê "2ª rodada" e a saída), fecha com done e o tamanho do log; a máquina acordada liga e desliga só com keepAwake e prazo acima do mínimo (padrão 5 min), e a tela só com keepAwakeDisplay' @{ Code = 0; Out = $v62do } 0 @('1 exit=0 attempt=2 done=True bytes=1 ka=\[0x80000001 0x80000000\] acordado=True teto=1 meio=\[.*2ª rodada de suite.*recomeçou do zero \(teste\).*tempo acordado 0 de 1 min do teto do comando', '2 exit=0 attempt=2 done=True bytes=1 ka=\[\]', '3 exit=0 .* ka=\[\]', '4 exit=0 .* ka=\[0x80000003 0x80000000\]')

# Conversa enxuta: -Check (exit 3 com algo a aplicar), -Apply junta sem apagar nada do projeto, -Off tira só o que gravou.
$v62e = Join-Path $tmp 'v3662-enxuta'
Put $v62e '.claude/settings.local.json' '{ "permissions": { "allow": ["Bash(git status)"], "deny": ["Bash(rm:*)", "Workflow"] }, "skillOverrides": { "dataviz": "on" } }'
New-Item -ItemType Directory -Force (Join-Path $v62e '.team-project') | Out-Null
$r1 = Invoke-Check 'lean-session.ps1' @('-Check', '-Root', $v62e)
$r2 = Invoke-Check 'lean-session.ps1' @('-Apply', '-Root', $v62e)
$sj = Get-Content (Join-Path $v62e '.claude/settings.local.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$a1 = "deny=$(@($sj.permissions.deny) -join ',') allow=$(@($sj.permissions.allow) -join ',') dataviz=$($sj.skillOverrides.dataviz) docx=$($sj.skillOverrides.'anthropic-skills:docx') conn=$($sj.disableClaudeAiConnectors)"
$r3 = Invoke-Check 'lean-session.ps1' @('-Check', '-Root', $v62e)
$r4 = Invoke-Check 'lean-session.ps1' @('-Off', '-Root', $v62e)
$sj = Get-Content (Join-Path $v62e '.claude/settings.local.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$a2 = "deny=$(@($sj.permissions.deny) -join ',') allow=$(@($sj.permissions.allow) -join ',') ov=$(@($sj.skillOverrides.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ',') conn=$([bool]$sj.PSObject.Properties['disableClaudeAiConnectors']) marca=$(Test-Path -LiteralPath (Join-Path $v62e '.team-project/lean-session.json'))"
Check 'v3.66.2 item F: lean-session -Check (falta aplicar, exit 3) · -Apply junta ao que o projeto tem (Workflow e dataviz=on ficam) · -Check aplicado (exit 0) · -Off tira só o que gravou' @{ Code = 0; Out = "c1=$($r1.Code) c2=$($r2.Code) c3=$($r3.Code) c4=$($r4.Code)`n$a1`n$a2`n$($r1.Out)" } 0 @('c1=3 c2=0 c3=0 c4=0', 'deny=Bash\(rm:\*\),Workflow,Artifact,ScheduleWakeup,ReportFindings,ShareOnboardingGuide allow=Bash\(git status\) dataviz=on docx=off conn=True', 'deny=Bash\(rm:\*\),Workflow allow=Bash\(git status\) ov=dataviz=on conn=False marca=False', 'falta aplicar — ferramentas: Artifact, ScheduleWakeup, ReportFindings, ShareOnboardingGuide')

# O /sm vai inteiro a cada chamada: curto, manda o sprint run ao run.ps1 next e aponta o arquivo dos modos.
# v3.67.12: o cartão da sessão (sprint-run-session.md) saiu — as regras do laço vêm do next (run-loop.txt, abaixo de 6 mil).
$smT = Get-Content -LiteralPath (Join-Path $checks '../../commands/sm.md') -Raw -Encoding UTF8
$crd = Join-Path $checks '../../roles/scrum-master/process/sprint-run-session.md'
$lpF = Join-Path $checks 'run-loop.txt'
$smO = "sm=$($smT.Length) curto=$($smT.Length -lt 5000) semCartao=$(-not (Test-Path -LiteralPath $crd)) laco=$((Test-Path -LiteralPath $lpF) -and (Get-Item -LiteralPath $lpF).Length -lt 6000) aponta=$($smT -match 'run\.ps1" next' -and $smT -match 'sm-modes\.md' -and $smT -notmatch 'sprint-run-session') modos=$(Test-Path -LiteralPath (Join-Path $checks '../../roles/scrum-master/process/sm-modes.md'))"
Check 'v3.67.12: commands/sm.md abaixo de 5 mil caracteres, mandando o sprint run ao run.ps1 next (sem cartão da sessão) e apontando o arquivo dos modos; as regras do laço abaixo de 6 mil' @{ Code = 0; Out = $smO } 0 @('curto=True', 'semCartao=True', 'laco=True', 'aponta=True', 'modos=True')

# ---- v3.67.12: o run por um caminho só — o next grava e apaga o marcador, confere a aprovação e imprime as regras do laço ----
# Garden S8 (29/11–03/12): o cartão da v3.66.2 não mandava gravar o .active-run; o sprint inteiro rodou na develop, sem guardas.
$pV = Join-Path $tmp 'v36712-run'; New-Project $pV
$ErrorActionPreference = 'Continue'
& git -C $pV init -q -b main 2>$null; Put $pV '.gitignore' ".team-project/`n"; Put $pV 'src/a.ts' "export const a = 1`n"
& git -C $pV add -A 2>$null; & git -C $pV -c user.email=t@t -c user.name=t commit -qm init 2>$null; & git -C $pV branch develop 2>$null
& git -C $pV config user.email t@t 2>$null; & git -C $pV config user.name t 2>$null
$ErrorActionPreference = 'Stop'
Remove-Item -LiteralPath (Join-Path $pV '.team-project/.active-run') -Force -ErrorAction SilentlyContinue
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
$arV = if (Test-Path -LiteralPath (Join-Path $pV '.team-project/.active-run')) { [System.IO.File]::ReadAllText((Join-Path $pV '.team-project/.active-run'), $utf8) } else { 'SEM-MARCADOR' }
$brV = (& git -C $pV rev-parse --abbrev-ref HEAD 2>$null | Out-String).Trim()
$rlV = [System.IO.File]::ReadAllText((Join-Path $pV '.team-project/sprints/1/run-log.md'), $utf8)
Check 'v3.67.12 B1: next sem .active-run, sprint aberto e aprovado → o next grava o marcador, abre a feat/sprint-<n> e registra no run-log' @{ Code = $r.Code; Out = "$($r.Out)`nAR=$arV`nBR=$brV`n$rlV" } 0 @('run ativo gravado pelo next \(\.team-project/\.active-run · sprint 1\)', 'AR=\{"[a-z]+":"[^"]*"(,"[a-z]+":"[^"]*")*\}', '"trilha":"sprint"', '"id":"1"', 'git: branch feat/sprint-1 criada a partir de develop', 'BR=feat/sprint-1', 'run ativo gravado pelo next \(v3\.67\.12\)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
Check 'v3.67.12 B1: next com o marcador já gravado não o regrava nem repete a linha' $r 0 @('^(?![\s\S]*run ativo gravado pelo next)')
# Regras do laço: uma vez por sessão (a do .run-session).
Put $pV '.team-project/.run-session' '{"at":"2026-12-03 10:00:00","session":"sess-A"}'
$r1 = Invoke-Check 'run.ps1' @('next', '-Root', $pV); $r2 = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
Put $pV '.team-project/.run-session' '{"at":"2026-12-03 11:00:00","session":"sess-B"}'
$r3 = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
Check 'v3.67.12 A1: as REGRAS DO LAÇO saem na primeira chamada da sessão, não na segunda, e de novo numa sessão nova' @{ Code = 0; Out = "1:$(($r1.Out -match 'REGRAS DO LAÇO'))`n2:$(($r2.Out -match 'REGRAS DO LAÇO'))`n3:$(($r3.Out -match 'REGRAS DO LAÇO'))`n$($r1.Out)" } 0 @('1:True', '2:False', '3:True', 'O marcador do run \(\.active-run\) e a branch do sprint são do next', 'leia só as linhas que o next ou uma guarda citar')
# Pré-condição 1: sem aprovação registrada, o next recusa e o marcador sai.
$bkV = Join-Path $pV '.team-project/sprints/1/sprint-backlog.md'
Edit-File $bkV '| **Aprovado em** | 2026-09-01 |' '| **Aprovado em** | |'
Edit-File $bkV '| **`stories/` congelado em** | 2026-09-01 |' '| **`stories/` congelado em** | _(a preencher)_ |'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
Check 'v3.67.12 B3: sem Aprovado em, sem stories/ congelado e com a Decisão sem data → next recusa (exit 2, parada c) e apaga o marcador' @{ Code = $r.Code; Out = "$($r.Out)`nAR=$(Test-Path -LiteralPath (Join-Path $pV '.team-project/.active-run'))" } 2 @('o pacote do sprint 1 não está aprovado no sprint-backlog\.md', 'parada \(c\)', 'AR=False')
Edit-File $bkV '| **Decisão do stakeholder (formulário — R22)** | aprovar |' '| **Decisão do stakeholder (formulário — R22)** | **Aprovar** (S1-I1) em 2026-11-29 · canal: terminal |'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $pV)
Check 'v3.67.12 B3: a linha Decisão do stakeholder com "Aprovar" e a data vale como aprovação (o quadro do garden S8) — o next segue e regrava o marcador' @{ Code = $r.Code; Out = "$($r.Out)`nAR=$(Test-Path -LiteralPath (Join-Path $pV '.team-project/.active-run'))" } 0 @('run ativo gravado pelo next', 'AR=True')
# Citação por linhas: o intervalo aponta para o título da seção.
$refV = & { . (Join-Path $checks '..\..\hooks\common.ps1'); Get-RunbookRef 'Pausa segura' }
$rbL = [System.IO.File]::ReadAllLines((Join-Path $checks '../../roles/scrum-master/process/sprint-run.md'), $utf8)
$mV = [regex]::Match($refV, 'linhas (\d+)-(\d+)')
$hdV = if ($mV.Success) { $rbL[[int]$mV.Groups[1].Value - 1] } else { '' }
Check 'v3.67.12 A4: a citação do roteiro sai com o caminho e as linhas da seção (a primeira é o título)' @{ Code = 0; Out = "$refV`nTITULO=$hdV" } 0 @('sprint-run\.md §Pausa segura — leia só as linhas \d+-\d+ de .+/roles/scrum-master/process/sprint-run\.md \(Read offset \d+ limit \d+\)', 'TITULO=## Pausa segura')
# Fix run: o begin do fix grava o marcador; o finish o apaga.
$pVf = Join-Path $tmp 'v36712-fix'; New-Project $pVf
Remove-Item -LiteralPath (Join-Path $pVf '.team-project/.active-run') -Force -ErrorAction SilentlyContinue
$r1 = Invoke-Check 'git-flow.ps1' @('begin', '-Track', 'fix', '-Id', 'B-007', '-Root', $pVf)
$a1 = if (Test-Path -LiteralPath (Join-Path $pVf '.team-project/.active-run')) { [System.IO.File]::ReadAllText((Join-Path $pVf '.team-project/.active-run'), $utf8) } else { 'SEM' }
$r2 = Invoke-Check 'git-flow.ps1' @('finish', '-Track', 'fix', '-Id', 'B-007', '-Root', $pVf)
Check 'v3.67.12 B5: git-flow begin -Track fix grava o .active-run do bloco; o finish do mesmo bloco o apaga' @{ Code = $r2.Code; Out = "$($r1.Out)`nA1=$a1`n$($r2.Out)`nA2=$(Test-Path -LiteralPath (Join-Path $pVf '.team-project/.active-run'))" } 0 @('run ativo gravado \(\.team-project/\.active-run · fix B-007\)', 'A1=.*"trilha":"fix"', '"id":"B-007"', 'run: fix B-007 fechado — run ativo encerrado', 'A2=False')
# O roteiro não dá ordem à sessão: marcador e branch são dos scripts.
$rbT = [System.IO.File]::ReadAllText((Join-Path $checks '../../roles/scrum-master/process/sprint-run.md'), $utf8) + [System.IO.File]::ReadAllText((Join-Path $checks '../../roles/scrum-master/process/fix-run.md'), $utf8)
$ordV = @([regex]::Matches($rbT, '(?i)a sessão (grava|apaga)[^.\r\n]{0,80}') | ForEach-Object { $_.Value })
Check 'v3.67.12 A7: sprint-run.md e fix-run.md sem "a sessão grava/apaga" — passo obrigatório da sessão é ação do script ou linha que o next imprime' @{ Code = 0; Out = "ordens=$($ordV.Count)`n$($ordV -join "`n")" } 0 @('ordens=0')
# ---- v3.67.3 (R34): a pendência no lugar onde a G3 a procura — pending.ps1 add, resolve e repair ----
# No garden (S7, 29/11), a pendência caiu depois de "## Regras" e a G3 recusou três vezes com a linha já gravada.
$pP = Join-Path $tmp 'v3673-pend'; New-Item -ItemType Directory -Force (Join-Path $pP '.team-project') | Out-Null
[System.IO.File]::WriteAllText((Join-Path $pP '.team-project/README.md'), "# Contexto`r`n`r`n## 1. O produto`r`n**Identificador remoto:** ACME`r`n`r`n## 7. Decisões pendentes do stakeholder`r`n`r`n3. [RESOLVIDO em 2026-11-01 — sim] [ACME · S1 · x] Algo? — material: y`r`n`r`n## 8. Como usar`r`n`r`n1. Passo um, lista do próprio README`r`n`r`n## Regras`r`n`r`n- regra`r`n3. [RESOLVIDO em 2026-11-23 — não] Outra? — material: z`r`n4. [ACME · S7 · ④ Voltar] Voltar aceita? — material: w — 2026-11-29 14:20`r`n", $utf8)
$r = Invoke-Check 'pending.ps1' @('repair', '-Root', $pP)
$rmP = [System.IO.File]::ReadAllText((Join-Path $pP '.team-project/README.md'), $utf8)
Check 'v3.67.3: repair leva para o fim da §7 as pendências caídas depois de "## Regras"; número repetido ganha o próximo livre; a lista numerada de outra seção fica' @{ Code = $r.Code; Out = "$($r.Out)`n$rmP" } 0 @('2 pendência\(s\) estavam fora da §7', '3 → 5', '(?s)## 7\..*3\. \[RESOLVIDO em 2026-11-01.*5\. \[RESOLVIDO em 2026-11-23.*4\. \[ACME · S7 · ④ Voltar\].*## 8\..*1\. Passo um.*## Regras\s+- regra\s*$')
$r = Invoke-Check 'pending.ps1' @('add', '-Where', 'S7', '-Point', 'fechamento', '-Text', 'Fecha o sprint?', '-Material', 'review.md', '-Root', $pP)
$r2 = Invoke-Check 'pending.ps1' @('add', '-Where', 'S7', '-Point', 'fechamento', '-Text', 'Fecha o sprint?', '-Material', 'review.md', '-Root', $pP)
$rmP = [System.IO.File]::ReadAllText((Join-Path $pP '.team-project/README.md'), $utf8)
Check 'v3.67.3: add grava dentro da §7 com o próximo número e o prefixo; a mesma pendência aberta não se grava duas vezes' @{ Code = $r.Code; Out = "$($r.Out)`n$($r2.Out)`n$rmP" } 0 @('pendência 6 gravada na §7', 'A pergunta começa com \[ACME · S7 · fechamento\]', 'a pendência 6 da §7 já tem o prefixo', '(?s)## 7\..*6\. \[ACME · S7 · fechamento\] Fecha o sprint\? — material: review\.md — \d{4}-\d\d-\d\d \d\d:\d\d.*## 8\.')
$r = Invoke-Check 'pending.ps1' @('resolve', '-N', '6', '-Summary', 'fechar agora', '-Root', $pP)
$r2 = Invoke-Check 'pending.ps1' @('resolve', '-N', '6', '-Summary', 'fechar agora', '-Root', $pP)
Check 'v3.67.3: resolve marca a linha N como resolvida; a já resolvida é recusada (exit 2)' @{ Code = $r.Code; Out = "$($r.Out)`nc2=$($r2.Code) $($r2.Out)`n$([System.IO.File]::ReadAllText((Join-Path $pP '.team-project/README.md'), $utf8))" } 0 @('pendência 6 da §7 marcada como resolvida', 'c2=2 .*não tem a linha 6 aberta', '6\. \[RESOLVIDO em \d{4}-\d\d-\d\d — fechar agora\] \[ACME · S7 · fechamento\]')
$r = Invoke-Check 'pending.ps1' @('add', '-Where', 'S7', '-Point', '[x]', '-Text', 't', '-Material', 'm', '-Root', $pP)
Check 'v3.67.3: add com colchete no -Point é recusado (o script monta o prefixo)' $r 2 @('vão sem colchetes')
# ---- v3.67.3 (garden S7; "um script faz"): o kanban.ps1 -Init congela stories/ — a G8 negava a cópia ao SM ----
$pF = Join-Path $tmp 'v3673-freeze'; $sF = Join-Path $pF '.team-project/sprints/9'
New-Item -ItemType Directory -Force $sF, (Join-Path $pF '.team-project/product-owner/stories') | Out-Null
$rowsF = "| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Prova |`n|---|---|---|---|---|---|---|---|---|`n"
[System.IO.File]::WriteAllText((Join-Path $sF 'sprint-backlog.md'), "# Sprint Backlog — Sprint 9`n`n| Campo | Valor |`n|---|---|`n| **Aprovado em** | 2026-11-29 |`n| **``stories/`` congelado em** | <data> |`n`n## História H-A — primeira`n`n$rowsF| $([char]::ConvertFromUtf32(0x2B1C)) T-1 | a | 1 | dev | — | — | — | — | — |`n`n## História H-B2 — segunda`n`n$rowsF| $([char]::ConvertFromUtf32(0x2B1C)) T-2 | b | 1 | dev | — | — | — | — | — |`n", $utf8)
foreach ($nf in 'H-A-primeira', 'H-B2-segunda', 'H-B-outra') { [System.IO.File]::WriteAllText((Join-Path $pF ".team-project/product-owner/stories/$nf.md"), "# $nf`n", $utf8) }
$r = Invoke-Check 'kanban.ps1' @('-Sprint', '9', '-Init', '-Opened', '2026-11-29', '-Root', $pF)
[System.IO.File]::WriteAllText((Join-Path $pF '.team-project/product-owner/stories/H-A-primeira.md'), "# H-A mudou depois`n", $utf8)
$r2 = Invoke-Check 'kanban.ps1' @('-Sprint', '9', '-Init', '-Opened', '2026-11-30', '-Root', $pF)
$oF = "$($r.Out)`nsegunda=$($r2.Code)`nfrozen=$((Get-ChildItem -LiteralPath (Join-Path $sF 'stories') | ForEach-Object { $_.Name }) -join ',')`nHA=$([System.IO.File]::ReadAllText((Join-Path $sF 'stories/H-A-primeira.md'), $utf8).Trim())`n$([System.IO.File]::ReadAllText((Join-Path $sF 'sprint-backlog.md'), $utf8))"
Check 'v3.67.3: kanban -Sprint -Init congela as Histórias do quadro em stories/ e preenche a linha do pacote; rodar de novo não sobrescreve a cópia' @{ Code = $r.Code; Out = $oF } 0 @('stories/ congelado — H-A, H-B2 copiada', 'frozen=H-A-primeira\.md,H-B2-segunda\.md\r?\n', 'HA=# H-A-primeira', '\| \*\*`stories/` congelado em\*\* \| 2026-11-29 — pelo kanban\.ps1 -Init \(H-A, H-B2\) \|', 'segunda=0')
Remove-Item -LiteralPath (Join-Path $sF 'stories') -Recurse -Force; Remove-Item -LiteralPath (Join-Path $pF '.team-project/product-owner/stories/H-B2-segunda.md') -Force
Edit-File (Join-Path $sF 'sprint-backlog.md') '2026-11-29 — pelo kanban.ps1 -Init (H-A, H-B2)' '<data>'
$r = Invoke-Check 'kanban.ps1' @('-Sprint', '9', '-Init', '-Opened', '2026-11-29', '-Root', $pF)
Check 'v3.67.3: História sem arquivo em product-owner/stories/ — o -Init avisa e não dá o congelamento por feito' @{ Code = $r.Code; Out = "$($r.Out)`n$([System.IO.File]::ReadAllText((Join-Path $sF 'sprint-backlog.md'), $utf8))" } 0 @('H-B2 sem arquivo em \.team-project/product-owner/stories/', '\| \*\*`stories/` congelado em\*\* \| <data> \|')
# ---- v3.67.5 (garden S8, H-AA): o plano no disco com o link na pasta, e a dependência da Task dividida ----
# O next pedia ao Arquiteto, pela 2ª vez, os planos de T-118 a T-123 já escritos ("[`plan/T-118-x.md`](plan/)"); e quem dependia
# da T-117, dividida em T-117a e T-117b, ficaria bloqueado para sempre.
$p675 = Join-Path $tmp 'v3675-plano-pasta'; $S675 = Join-Path $p675 '.team-project/sprints/2'
$hd675 = "| ID | Task | Est. | Dono | Depende de | Plano | Evidência | Cenários | Critério de pronto |`n|---|---|---|---|---|---|---|---|---|"
$rw675 = { param($id, $dep, $plan) "| $($e.plan) $id | t $id | 1 | dev | $dep | $plan | — | nenhum aplicável — interna | ok |" }
Put $p675 '.team-project/sprints/2/sprint-backlog.md' ("# Sprint Backlog — Sprint 2`n`n## História H-AA — saldo`n`n$hd675`n" + (@(
            (& $rw675 'T-17a' '—' '[`plan/T-17a-a.md`](plan/T-17a-a.md)'),
            (& $rw675 'T-17b' 'T-17a' '[`plan/T-17b-b.md`](plan/T-17b-b.md)'),
            (& $rw675 'T-18' 'T-17' '[`plan/T-18-confronto.md`](plan/)'),
            (& $rw675 'T-19' 'T-17, T-9' '[plano](plan/)'),
            (& $rw675 'T-20' 'T-18' '[`plan/T-20-novo.md`](plan/)'),
            (& $rw675 'T-21' '—' '`plan/`')) -join "`n") + "`n")
foreach ($pf675 in 'T-17a-a', 'T-17b-b', 'T-18-confronto', 'T-19-baixa', 'T-21-um', 'T-21-dois') { Put $p675 ".team-project/sprints/2/plan/$pf675.md" "# Plano $pf675`n" }
$st675 = & $lib63 "(@(Get-SprintTasks '$S675') | ForEach-Object { `$_.Id + ' plan=' + `$_.Plan + ' deps=' + (@(`$_.Deps) -join ',') }) -join [Environment]::NewLine"
Check 'v3.67.5: link na pasta com o caminho entre crases (ou o único plan/<ID>-*.md no disco) vale como plano; dois arquivos ou nenhum seguem sem plano' @{ Code = 0; Out = $st675 } 0 @('(?m)^T-18 plan=plan/T-18-confronto\.md ', '(?m)^T-19 plan=plan/T-19-baixa\.md ', '(?m)^T-20 plan= deps', '(?m)^T-21 plan= deps', '(?m)^T-17a plan=plan/T-17a-a\.md ')
Check 'v3.67.5: dependência de Task dividida (fora do quadro, com filhas nele) vira as filhas; a que não tem filhas no quadro segue como está' @{ Code = 0; Out = $st675 } 0 @('(?m)^T-18 plan=\S+ deps=T-17a,T-17b\s*$', '(?m)^T-19 plan=\S+ deps=T-17a,T-17b,T-9\s*$', '(?m)^T-20 plan= deps=T-18\s*$')

# ======================= v3.70.0 · porta única ao stakeholder (R-A) e o desconhecido é do time (R-D) =======================
# Garden S7–S8: 32 de 55 subidas ao stakeholder eram do time (ambiente, travamento, sem avanço, vaivém do alvo). O Set-AskRoute
# é a porta: o tipo técnico grava em espera do degrau 1, a saída do next troca o formulário pelo Arquiteto e a fala diz que o
# time resolve. Configuração, aprovação, produto e ação externa seguem diretos.
$p700 = Join-Path $tmp 'v3700-porta'
Put $p700 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $p700 '.team-project/sprints/1/sprint-backlog.md' "# SB`n"
$rt700 = { param($expr) & $lib63 "`$Root = '$p700'; $expr; `$ar = Get-AskRoute `$Root; 'R=' + [string]`$ar.rota + '|ready=' + `$(if (`$ar.PSObject.Properties['ready']) { [string]`$ar.ready } else { '-' }) + '|wf=' + [string]`$ar.waitsFor + '|held=' + `$(if (`$script:AskRouteHeld) { `$script:AskRouteHeld.Type } else { '-' })" }
$o1 = & $rt700 "Set-AskRoute `$Root 'ambiente' 'T-1' 'o aparelho caiu'"
$o2 = & $rt700 "Set-AskRoute `$Root '' -Because 't'; Set-AskRoute `$Root 'portao' 'S1' 'aceite'"
$o3 = & $rt700 "Set-AskRoute `$Root '' -Because 't'; Set-AskRoute `$Root 'rota-que-ninguem-conhece' 'S1' 'x'"
$o4 = & $rt700 "Set-AskRoute `$Root '' -Because 't'; Set-AskRoute `$Root 'bloqueio' 'T-1' 'x' -Evidence 'o par concluiu'"
$o5 = & $rt700 "Set-AskRoute `$Root '' -Because 't'; Set-AskRoute `$Root 'configuracao-do-alvo' 'T-1' 'APK sem depuração'"
Check 'v3.70.0 R-A: o tipo técnico (ambiente) grava em espera do degrau 1; aprovação e configuração do alvo seguem diretas; bloqueio com a prova do degrau não é retido' @{ Code = 0; Out = "1:$o1`n2:$o2`n4:$o4`n5:$o5" } 0 @('1:R=ambiente\|ready=False\|wf=ladder\|held=environment', '2:R=portao\|ready=-\|wf=\|held=-', '4:R=bloqueio\|ready=-\|wf=\|held=-', '5:R=configuracao-do-alvo\|ready=-\|wf=\|held=-')
Check 'v3.70.0 R-D: a rota que a matriz não conhece é do time — em espera do degrau 1, nunca formulário direto' @{ Code = 0; Out = $o3 } 0 @('R=rota-que-ninguem-conhece\|ready=False\|wf=ladder\|held=unknown')
$o6 = & $rt700 "Set-AskRoute `$Root '' -Because 't'; Set-AskRoute `$Root 'ambiente' 'T-1' 'queda' -WaitsFor 'repair'; Set-AskRouteRepairFailed `$Root 'o emulador não volta'"
Check 'v3.70.0 R-A: o reparo que falhou (rota em espera do reparo) passa ao degrau 1, não ao formulário' @{ Code = 0; Out = $o6 } 0 @('R=ambiente\|ready=False\|wf=ladder')
$o7 = & $lib63 "`$Root = '$p700'; Set-AskRoute `$Root 'travamento' 'S1' 'a medição travou'; (Convert-RunOutLine 'PRÓXIMA AÇÃO: formulário ao stakeholder — a medição do portão travou de novo') -join [Environment]::NewLine; (Convert-RunOutLine '  Opções ao stakeholder: encerrar ou esperar') -join ''; 'SAY=' + (Get-HeldSayText)"
Check 'v3.70.0 R-A: com a rota retida, a PRÓXIMA AÇÃO do formulário vira o disparo do Arquiteto (com o prompt e o ladder com -Type), as opções viram contexto e a fala diz que o time resolve' @{ Code = 0; Out = $o7 } 0 @('PRÓXIMA AÇÃO: degrau 1 — /arc question \(instância nova\) — a mesma etapa travou de novo: a medição do portão travou de novo', 'team:architect', 'impasse\.ps1 ladder -Summary .*-Type external-action\|configuration\|accepted-risk', 'contexto para o Arquiteto \(não pergunte\): Opções ao stakeholder', 'SAY=Apareceu um problema técnico\. O arquiteto do time vai resolver', '^(?![\s\S]*PRÓXIMA AÇÃO: formulário ao stakeholder)')
# o ladder da rota técnica: sem o tipo que sobe, recusado; com external-action e o que ele faz, o formulário sai
$null = & $lib63 "Set-AskRoute '$p700' '' -Because 't'; Set-AskRoute '$p700' 'ambiente' 'T-1' 'o aparelho caiu'"
$r = Invoke-Check 'impasse.ps1' @('ladder', '-Summary', 'o reparo não trouxe o emulador', '-Root', $p700)
Check 'v3.70.0 R-A: o ladder da rota técnica sem -Type é recusado (o time resolve; só sobe o que só o stakeholder pode fazer)' $r 2 @("a rota 'ambiente' é técnica", '-Type external-action', 'configuration', 'accepted-risk')
$r = Invoke-Check 'impasse.ps1' @('ladder', '-Summary', 'o emulador não sobe nem com o reparo', '-Type', 'external-action', '-Detail', 'abrir o Android Studio e aceitar a licença nova do emulador', '-Root', $p700)
$ar700 = $(try { (Get-Content -LiteralPath (Join-Path $p700 '.team-project/.ask-route') -Raw -Encoding UTF8) } catch { '' })
Check 'v3.70.0 R-A: com -Type external-action e o que só ele faz, a rota passa a ready e o formulário sai' @{ Code = $r.Code; Out = $r.Out + "`nrota=$ar700" } 0 @('passou a ready', 'rota=.*"rota":"external-action".*"ready":true', '"rotaAntes":"ambiente"')
# a C3 reprova quem grava a .ask-route fora do Set-AskRoute
$c3p = Join-Path $tmp 'v3700-c3'; New-Item -ItemType Directory -Force (Join-Path $c3p 'scripts/checks') | Out-Null
Put $c3p 'scripts/checks/x.ps1' "[System.IO.File]::WriteAllText((Join-Path `$Root '.team-project/.ask-route'), '{}')`n"
Put $c3p 'scripts/checks/y.ps1' "[System.IO.File]::WriteAllText((Join-Path `$Root '.team-project/.ask-route'), '{}')   # porta-única: só anota o uso`n"
$c3o = & $lib63 "`$Root = '$c3p'; `$pbad = @(); foreach (`$pf in @(Get-ChildItem -LiteralPath (Join-Path `$Root 'scripts') -Recurse -File -Filter '*.ps1')) { `$ln = 0; foreach (`$pl in [System.IO.File]::ReadAllLines(`$pf.FullName)) { `$ln++; if (`$pl -match 'ask-route' -and `$pl -match '(WriteAllText|Set-Content)' -and `$pl -notmatch 'porta-única:') { `$pbad += `$pf.Name } } }; 'BAD=' + (`$pbad -join ',')"
$rel700 = Get-Content -LiteralPath (Join-Path $checks 'release.ps1') -Raw -Encoding UTF8
Check 'v3.70.0 C3 porta: a linha que grava a .ask-route fora da lib reprova; a marcada com porta-única passa; a regra está na C3' @{ Code = 0; Out = "$c3o`nC3=$($rel700 -match "Add-Result 'porta' 'falhou'")" } 0 @('(?m)^BAD=x\.ps1\r?$', 'C3=True')
# ======================= v3.70.1 · laço geral (R-B) =======================
# Garden S7–S8: 30% do run-log era o next mandando a mesma ação sem que nada mudasse. A regra: a mesma ação (sem horas, PIDs,
# hashes) com o mesmo retrato do estado sai no máximo 2 vezes; a 3ª vai ao Arquiteto, a 4ª ao PO, a 5ª à porta única.
$p701 = Join-Path $tmp 'v3701-laco'
Put $p701 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $p701 '.team-project/sprints/1/sprint-backlog.md' "# SB`n"
$lp701 = { param($act) & $lib63 "`$script:NextLoopRoot = '$p701'; 'O=' + ((Convert-RunOutLine '$act') -join ' §§ '); 'A=' + ((Convert-RunOutLine '  Agent: team:operator') -join ''); 'SAY=' + (Get-HeldSayText); `$ar = Get-AskRoute '$p701'; 'R=' + [string]`$ar.rota + '|wf=' + [string]`$ar.waitsFor" }
$o701 = @(for ($i = 1; $i -le 5; $i++) { "#${i}: " + (((& $lp701 "PRÓXIMA AÇÃO: validação do sprint 1 — reparar o alvo e repetir o aceite (operator) — desde 2026-12-07 10:0$i, pid 424$i, app apk:731dfab5b3f$i") -join ' ¦ ') -replace '\r?\n', ' ¦ ') })
Check 'v3.70.1 R-B: a mesma ação com o mesmo estado (horas, PID e hash à parte) sai 2 vezes; a 3ª vai ao Arquiteto, a 4ª ao PO, a 5ª à porta única — e o disparo original vira contexto' @{ Code = 0; Out = ($o701 -join "`n") } 0 @('(?m)^#1: O=PRÓXIMA AÇÃO: validação do sprint 1', '(?m)^#2: O=PRÓXIMA AÇÃO: validação do sprint 1', '(?m)^#3: O=PRÓXIMA AÇÃO: laço: Arquiteto em instância nova — o next mandou a mesma ação 3 vezes[^\r\n]*team:architect[^\r\n]*/arc question — laço de S1[^\r\n]*A=  contexto do laço \(o que o next mandaria de novo — não repita\): Agent: team:operator[^\r\n]*SAY=Um passo se repetiu sem avançar\. O arquiteto', '(?m)^#4: O=PRÓXIMA AÇÃO: laço: PO decide[^\r\n]*team:product-owner[^\r\n]*mark\.ps1 -Task <ID> -To blocked[^\r\n]*SAY=Um passo se repetiu sem avançar, mesmo depois do arquiteto', '(?m)^#5: O=PRÓXIMA AÇÃO: degrau 1 — /arc question[^\r\n]*nem depois do Arquiteto e do PO[^\r\n]*R=sem-avanco\|wf=ladder', '(?m)^#1:(?![^\r\n]*contexto do laço)')
# o estado que muda (o resultado do aceite regravado) zera a contagem; o volátil (run-log, .next-verdict) não
$null = & $lib63 "Set-AskRoute '$p701' '' -Because 't'"
Put $p701 '.team-project/sprints/1/accept/S1/result.json' '{"verdict":"PASSOU"}'
$o701b = & $lp701 'PRÓXIMA AÇÃO: validação do sprint 1 — reparar o alvo e repetir o aceite (operator) — desde 2026-12-07 11:00, pid 9'
$o701c = & $lib63 "`$a = Get-NextLoopState '$p701'; [IO.File]::AppendAllText('$p701/.team-project/sprints/1/run-log.md', 'x'); [IO.File]::WriteAllText('$p701/.team-project/.next-verdict', 'y'); [IO.File]::AppendAllText('$p701/.team-project/sprints/1/x.jsonl', 'z'); `$b = Get-NextLoopState '$p701'; [IO.File]::AppendAllText('$p701/.team-project/sprints/1/sprint-backlog.md', 'w'); `$c = Get-NextLoopState '$p701'; 'VOL=' + (`$a -eq `$b) + ' MUDOU=' + (`$b -ne `$c)"
Check 'v3.70.1 R-B: o resultado regravado conta como avanço (a ação volta a sair); run-log, marcadores e .jsonl não mudam o retrato; o quadro muda' @{ Code = 0; Out = "$o701b`n$o701c" } 0 @('O=PRÓXIMA AÇÃO: validação do sprint 1 — reparar', 'VOL=True MUDOU=True', '^(?![\s\S]*laço:)')
# a espera, o fim da fila e o formulário repetem de propósito: nunca são laço
$o701d = @(for ($i = 1; $i -le 4; $i++) { & $lp701 'PRÓXIMA AÇÃO: esperar — o dev trabalha na T-041' })
$o701e = & $lib63 "'K=' + ((Get-NextLoopKey 'reparar — desde 2026-12-07 10:01:22, pid 4241, apk:731dfab5b3f1, há 12 min, 40 s') -eq (Get-NextLoopKey 'reparar — desde 2026-12-08 09:00:00, PID 77, apk:0000000aaaa2, há 3 min, 7 s')) + ' T=' + ((Get-NextLoopKey 'medir T-041') -ne (Get-NextLoopKey 'medir T-042')) + ' X=' + (Test-NextLoopExempt 'fim da fila — nada a fazer') + (Test-NextLoopExempt 'formulário ao stakeholder — x') + (Test-NextLoopExempt 'reparar o alvo')"
Check 'v3.70.1 R-B: a espera repetida não é laço; a chave ignora horas, PID, hash e duração, mas não o item; fim da fila e formulário isentos' @{ Code = 0; Out = (($o701d -join "`n") + "`n$o701e") } 0 @('^(?![\s\S]*laço:)', 'K=True T=True X=TrueTrueFalse')
# o run.ps1 liga a regra no next (a primeira PRÓXIMA AÇÃO) e o Say fala do laço sem formulário
$run701 = [System.IO.File]::ReadAllText((Join-Path $checks 'run.ps1'), $utf8)
Check 'v3.70.1 R-B: o next do run.ps1 liga o histórico e o Say do laço não abre formulário' @{ Code = 0; Out = "N=$($run701.Contains('$script:NextLoopRoot = $Root'))`nS=$($run701.Contains('$script:NextLoopHeld.Level -lt 3'))" } 0 @('N=True', 'S=True')
# ======================= v3.70.2 · estado gravado (R-C) =======================
# A rodada (accept e target pela trava do alvo, quality.ps1) grava runs/<id>.json; a trava aponta para o registro e o dono é
# reconhecido por ele, não pela linha de comando (a heurística da v3.69.7 fica só para a trava sem registro). O registro
# "rodando" com o processo morto é a rodada interrompida, e o portão diz isso no motivo de medir de novo.
$p702 = Join-Path $tmp 'v3702-runs'
Put $p702 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
$o702a = & $lib63 "`$R = '$p702'; Save-RunRecord `$R 'r1' 'quality' 'quality S1'; 'A=' + (Get-RunRecordState (Get-RunRecord `$R 'r1')); Set-RunRecordState `$R 'r1' 'terminou' 0; 'B=' + (Get-RunRecordState (Get-RunRecord `$R 'r1')); 'N=[' + (Get-RunInterruptedNote `$R 'quality S1') + ']'"
$null = & $lib63 "Save-RunRecord '$p702' 'r2' 'accept' 'accept S1'"
$o702b = & $lib63 "'C=' + (Get-RunRecordState (Get-RunRecord '$p702' 'r2')); 'D=' + (Get-RunInterruptedNote '$p702' 'accept S1')"
Check 'v3.70.2 R-C: o registro da rodada — rodando, terminou; o "rodando" cujo processo saiu é a rodada interrompida, e o motivo diz' @{ Code = 0; Out = "$o702a`n$o702b" } 0 @('A=rodando', 'B=terminou', 'N=\[\]', 'C=interrompida', 'D=a rodada anterior \(accept S1, desde [^)]*\) foi interrompida sem terminar \(registro runs/r2\.json')
$sh702 = Start-Process powershell -ArgumentList @('-NoProfile', '-Command', 'Start-Sleep -Seconds 60') -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1500
$o702c = & $lib63 "`$cr = Get-ProcessCreated $($sh702.Id); New-Item -ItemType Directory -Force '$p702/.team-project/runs' | Out-Null; [IO.File]::WriteAllText('$p702/.team-project/runs/r3.json', (@{ id = 'r3'; kind = 'accept'; owner = 'accept S1'; pid = $($sh702.Id); created = `$cr; state = 'rodando' } | ConvertTo-Json -Compress)); `$l = [pscustomobject]@{ pid = $($sh702.Id); created = `$cr; owner = 'accept S1'; target = 'web'; run = 'r3' }; `$l0 = [pscustomobject]@{ pid = $($sh702.Id); created = `$cr; owner = 'accept S1'; target = 'web' }; 'R=' + (Test-TargetLockOwnerProcess `$l '$p702') + ' S=' + (Test-TargetLockOwnerProcess `$l0 '$p702')"
Stop-Process -Id $sh702.Id -Force -ErrorAction SilentlyContinue
Check 'v3.70.2 R-C: o dono da trava com o registro da rodada (mesmo PID e hora de criação) é do plugin, mesmo sem accept na linha de comando; sem o registro, a heurística antiga (não é)' @{ Code = 0; Out = $o702c } 0 @('R=True S=False')
$o702d = & $lib63 "`$x = Enter-TargetLock '$p702' 'web' 'accept S9'; `$l = Read-Text '$p702/.team-project/.target-lock' | ConvertFrom-Json; 'E=[' + [string]`$x + ']|run=' + [string]`$l.run + '|st=' + (Get-RunRecordState (Get-RunRecord '$p702' ([string]`$l.run))) + '|own=' + (Test-TargetLockOwnerProcess `$l '$p702'); Exit-TargetLock '$p702'; 'X=' + (Get-RunRecordState (Get-RunRecord '$p702' ([string]`$l.run))) + ' L=' + (Test-Path '$p702/.team-project/.target-lock')"
Check 'v3.70.2 R-C: o Enter-TargetLock grava o registro e o aponta na trava (o dono é reconhecido no shell do agente); o Exit-TargetLock o fecha como terminou' @{ Code = 0; Out = $o702d } 0 @('E=\[\]\|run=\d{8}-\d{6}-accept-\d+\|st=rodando\|own=True', 'X=terminou L=False')
Put $p702 '.team-project/sprints/1/validation.md' "# V`n`n| ID | Task | Achado | Onde | Cause | Owner | State | Fecha com |`n|---|---|---|---|---|---|---|---|`n| S1-F1 | S1 | régua | — | environment | operator | open | ``quality.ps1 -Id S1`` |`n| S1-F2 | T-1 | soma | a.ts:1 | code | dev | open | — |`n"
$o702e = & $lib63 "`$v = Read-ValidationFindings '$p702/.team-project/sprints/1/validation.md'; 'F1=' + `$v.Findings['S1-F1'].closes + ' F2=[' + `$v.Findings['S1-F2'].closes + ']'"
$q702 = [System.IO.File]::ReadAllText((Join-Path $checks 'quality.ps1'), $utf8); $gt702 = [System.IO.File]::ReadAllText((Join-Path $checks 'gate.ps1'), $utf8)
Check 'v3.70.2 R-C: a coluna Fecha com é lida (o travessão é vazio); o quality.ps1 grava o registro e o portão usa o da rodada interrompida no motivo' @{ Code = 0; Out = "$o702e`nQ=$($q702.Contains("Save-RunRecord `$Root `$script:qRun 'quality'"))`nG=$($gt702.Contains('Get-RunInterruptedNote $Root "quality $sid"'))" } 0 @('F1=quality\.ps1 -Id S1 F2=\[\]', 'Q=True', 'G=True')
# ======================= v3.70.3 · tirar os retalhos =======================
# O que as regras R-A a R-D já cobrem sai: a linha do run-log que dizia "→ stakeholder" quando a rota ficou retida, o contador do
# "pedido 7" (laço puro: a R-B), a expressão da régua (a coluna Fecha com) e a heurística do dono da trava (o registro da rodada).
$p703 = Join-Path $tmp 'v3703-runlog'
Put $p703 '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **1** — x |`n"
Put $p703 '.team-project/sprints/1/run-log.md' "| Quando | Item | Decisão | Porquê | Evidência |`n|---|---|---|---|---|`n| 2026-12-07 10:00 | S1 | outra linha → stakeholder (formulário) | x | y |`n| 2026-12-07 10:01 | S1 | portão: o aceite parou no ambiente pela 2ª vez → stakeholder (formulário); sem QA | z | w |`n"
$o703 = & $lib63 "`$rl = '$p703/.team-project/sprints/1/run-log.md'; `$script:RunLogRows = @([pscustomobject]@{ Path = `$rl; Row = '| 2026-12-07 10:01 | S1 | portão: o aceite parou no ambiente pela 2ª vez → stakeholder (formulário); sem QA | z | w |' }); Set-AskRoute '$p703' 'ambiente' 'S1' 'o aparelho caiu'; [IO.File]::ReadAllText(`$rl)"
Check 'v3.70.3: a rota retida reescreve a linha do run-log que esta chamada gravou com "→ stakeholder" (a de antes, de outra chamada, fica)' @{ Code = 0; Out = $o703 } 0 @('pela 2ª vez → Arquiteto \(degrau 1, porta única v3\.70\.0; o formulário espera o degrau\); sem QA', 'outra linha → stakeholder \(formulário\)', '^(?![\s\S]*2ª vez → stakeholder)')
$g703 = [System.IO.File]::ReadAllText((Join-Path $checks 'gate.ps1'), $utf8); $l703 = [System.IO.File]::ReadAllText((Join-Path $checks 'lib.ps1'), $utf8)
Check 'v3.70.3: saíram o contador do pedido 7 (env.sent), a expressão da régua sobre o texto e a heurística do progress.json no dono da trava' @{ Code = 0; Out = "S=$($g703.Contains('env.sent'))`nR=$($g703.Contains('\br[ée]gua\b'))`nP=$($l703.Contains('o progress.json da pasta da trava com esse PID'))" } 0 @('S=False', 'R=False', 'P=False')
# ======================= v3.70.4 · a régua lê toda exceção e o laço enxerga a repetição =======================
# Garden S9, T-141: o sprint 0 gravou exceções de Q6 e Q27 (240 no total), mas o portão só as lia na Q25 e na Q26 — o débito
# aceito voltou a reprovar a Task. E cada medição gravava runs/<id>.json e o result.md com a hora: o retrato do laço mudava e
# o next repetiu o disparo até a pausa manual.
$p704 = Join-Path $tmp 'v3704-regua'
Put $p704 'm.json' '{"limits":{"fileLoc":300,"fanOut":10,"complexity":10,"functionLoc":50,"params":5,"cloneLines":20,"cloneTokens":100},"files":[{"path":"a/d.ts","loc":10,"module":"a","layer":"dominio","functions":[{"name":"f","line":1,"complexity":14,"loc":5,"params":1}]},{"path":"b/e.ts","loc":10,"module":"b","layer":"borda","functions":[{"name":"g","line":1,"complexity":3,"loc":5,"params":1}]},{"path":"c/f.ts","loc":10,"module":"c","layer":"aplicacao","functions":[{"name":"h","line":2,"complexity":12,"loc":5,"params":1}]}],"edges":[{"from":"a/d.ts","to":"b/e.ts"},{"from":"b/e.ts","to":"a/d.ts"}],"clones":[{"a":{"path":"a/d.ts","start":1,"end":30},"b":{"path":"c/f.ts","start":1,"end":30},"lines":30,"tokens":200}],"modules":{"map":[{"name":"a"},{"name":"b"},{"name":"c"}],"source":"03"},"sources":{"edges":"scan","functions":"tool","clones":"tool"},"layers":{"dominio":["a/"],"borda":["b/"],"aplicacao":["c/"]},"duplication":{"pct":1}}'
# a exceção do ciclo gravada na ordem inversa ("b ↔ a"): vale igual
Put $p704 'b1.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[{"dt":"DT-001","rule":"Q6","path":"a/d.ts","value":14},{"dt":"DT-002","rule":"Q27","path":"b ↔ a","value":1},{"dt":"DT-003","rule":"Q1","path":"a/d.ts → b/e.ts","value":1},{"dt":"DT-004","rule":"Q28","path":"a/d.ts ⇄ c/f.ts","value":30}]}'
# a exceção abaixo do valor medido (Q6 13 × 14, Q28 25 × 30) não cobre; sem a do ciclo, o ciclo reprova
Put $p704 'b2.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[{"dt":"DT-001","rule":"Q6","path":"a/d.ts","value":13},{"dt":"DT-004","rule":"Q28","path":"a/d.ts ⇄ c/f.ts","value":25}]}'
$qr704 = Join-Path $tmp 'v3704-rows.ps1'
[System.IO.File]::WriteAllText($qr704, @'
param([string]$Checks, [string]$MPath, [string]$BPath)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1')
$mo = Get-Content -Raw -Encoding UTF8 $MPath | ConvertFrom-Json
$bo = Get-Content -Raw -Encoding UTF8 $BPath | ConvertFrom-Json
$r = Get-QmRows $mo $bo @() @{ Mode = 'reprova'; Why = 't' } @{ architecture = $false; metrics = $false; duplication = $false }
foreach ($x in $r.Rows) { if ($x.regra -in 'Q1', 'Q6', 'Q27', 'Q28') { "$($x.regra)=$($x.resultado) :: $($x.linha)" } }
'@, (New-Object System.Text.UTF8Encoding($true)))
$o704a = & powershell -NoProfile -ExecutionPolicy Bypass -File $qr704 -Checks $checks -MPath (Join-Path $p704 'm.json') -BPath (Join-Path $p704 'b1.json') 2>&1 | Out-String
Check 'v3.70.4 régua: Q6, Q27 (em qualquer ordem), Q1 e Q28 leem a exceção do DT e dizem quantos passaram por ela; a função sem exceção reprova' @{ Code = 0; Out = $o704a } 0 @('(?m)^Q6=falhou :: 1: c/f\.ts:2 h \(complexidade 12\)', '(?m)^Q27=ok :: [^\r\n]*1 pela exceção da régua \(DT\)', '(?m)^Q1=ok :: [^\r\n]*1 pela exceção da régua \(DT\)', '(?m)^Q28=ok :: [^\r\n]*1 pela exceção da régua \(DT\)', '^(?![\s\S]*a/d\.ts:1 f)')
$o704b = & powershell -NoProfile -ExecutionPolicy Bypass -File $qr704 -Checks $checks -MPath (Join-Path $p704 'm.json') -BPath (Join-Path $p704 'b2.json') 2>&1 | Out-String
Check 'v3.70.4 régua: a exceção permite o valor gravado e nada acima (Q6 14 × 13, clone 30 × 25); o ciclo sem exceção reprova' @{ Code = 0; Out = $o704b } 0 @('(?m)^Q6=falhou :: 2: a/d\.ts:1 f \(complexidade 14\)', '(?m)^Q28=falhou', '(?m)^Q27=falhou', '(?m)^Q1=falhou')
# o -Debt grava o ciclo pela chave em ordem, sem -Value; a Q6 sem -Value é erro de uso
$p704d = Join-Path $tmp 'v3704-debt'
Put $p704d '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **9** — x |`n"
Put $p704d '.team-project/quality/baseline.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[]},"exceptions":[]}'
$r704d = Invoke-Check 'quality.ps1' @('-Debt', 'DT-009', '-Rule', 'Q27', '-Path', 'z <-> y', '-Root', $p704d)
$x704 = @((Get-Content -Raw -Encoding UTF8 (Join-Path $p704d '.team-project/quality/baseline.json') | ConvertFrom-Json).exceptions)
$r704e = Invoke-Check 'quality.ps1' @('-Debt', 'DT-010', '-Rule', 'Q6', '-Path', 'a/d.ts', '-Root', $p704d)
Check 'v3.70.4 -Debt: o ciclo da Q27 vira a chave em ordem (y ↔ z) e vale 1 sem -Value; a Q6 sem -Value sai com exit 2' @{ Code = $r704d.Code; Out = "$($r704d.Out)`nP=$($x704[0].path -eq 'y ↔ z') V=$($x704[0].value) R=$($x704[0].rule)`nQ6=$($r704e.Code)" } 0 @('P=True V=1 R=Q27', 'Q6=2')
# o laço: a medição que reprova igual (só a hora, a duração e o registro da rodada mudam) é a mesma ação com o mesmo estado
$p704l = Join-Path $tmp 'v3704-laco'
Put $p704l '.team-project/README.md' "| | |`n|---|---|`n| **Sprint corrente** | **9** — x |`n"
Put $p704l '.team-project/sprints/9/sprint-backlog.md' "# SB`n"
$res704 = { param($i, $verdict, $pct) Put $p704l '.team-project/quality/S9/T-141/result.md' "# Qualidade · T-141 · 2026-12-11 10:0$i`n`n| Q6 | $verdict | 1: a/d.ts:1 f (complexidade 14) · $pct % · 1$i.$i s |`n"; Put $p704l ".team-project/runs/20261211-10000$i-quality-42$i.json" "{`"id`":`"20261211-10000$i-quality-42$i`",`"pid`":42$i,`"desde`":`"2026-12-11 10:0$i:00`"}" }
$lp704 = { param($act) & $lib63 "`$script:NextLoopRoot = '$p704l'; 'O=' + ((Convert-RunOutLine '$act') -join ' §§ ')" }
$o704l = @(for ($i = 1; $i -le 3; $i++) { & $res704 $i 'falhou' '80'; "#${i}: " + (((& $lp704 "PRÓXIMA AÇÃO: T-141 — o QA mede a régua de novo (quality.ps1 -Id T-141) — desde 2026-12-11 10:0$i") -join ' ¦ ') -replace '\r?\n', ' ¦ ') })
Check 'v3.70.4 R-B: a medição que reprova igual (runs/ novo, hora e duração à parte) conta como repetição — a 3ª vai ao Arquiteto' @{ Code = 0; Out = ($o704l -join "`n") } 0 @('(?m)^#1: O=PRÓXIMA AÇÃO: T-141', '(?m)^#2: O=PRÓXIMA AÇÃO: T-141', '(?m)^#3: O=PRÓXIMA AÇÃO: laço: Arquiteto em instância nova')
$o704s = & $lib63 "`$r = '$p704l/.team-project/quality/S9/T-141/result.md'; `$a = Get-NextLoopState '$p704l'; [IO.File]::WriteAllText(`$r, [IO.File]::ReadAllText(`$r).Replace('80 %', '81 %')); `$b = Get-NextLoopState '$p704l'; [IO.File]::WriteAllText(`$r, [IO.File]::ReadAllText(`$r).Replace('falhou', 'ok')); `$c = Get-NextLoopState '$p704l'; 'PCT=' + (`$a -ne `$b) + ' RES=' + (`$b -ne `$c)"
Check 'v3.70.4 R-B: o que a rodada achou continua mudando o retrato — o percentual e o resultado' @{ Code = 0; Out = $o704s } 0 @('PCT=True RES=True')

# ======================= v3.80.0 · a fila sem parada evitável =======================
# Garden S9: 11 Tasks pararam ao mesmo tempo e só uma esperava outra Task (T-162 → T-155, dita só no plano); 8 esperavam a
# exceção da régua que o Arquiteto já tinha decidido e ninguém no run gravava; 2 tinham plano com comando que a v3.79.0 recusa.
# ----- ajuste 1 (regra 42): o pré-requisito que a §3 diz vir de outra Task -----
$p80 = Join-Path $tmp 'v3800-dep'; New-Project $p80
$sb80 = Join-Path $p80 '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb80 "| $($e.todo) T-041a | Variante | 1 | dev | T-041 | [``plan/T-041a-x.md``](plan/) | [``evidence/T-041a.md``](evidence/) | nenhum aplicável — refatoração interna | teste |" ("| $($e.todo) T-041a | Variante | 1 | dev | T-041 | [``plan/T-041a-x.md``](plan/T-041a-x.md) | — | — | teste |`n| $($e.todo) T-042 | Outra | 1 | dev | — | [``plan/T-042-o.md``](plan/T-042-o.md) | — | — | teste |`n| $($e.todo) T-043 | Cadeia | 1 | dev | T-041a | [``plan/T-043-c.md``](plan/T-043-c.md) | — | — | teste |`n| $($e.todo) T-044 | Contorno | 1 | dev | — | [``plan/T-044-n.md``](plan/T-044-n.md) | — | — | teste |")
$pl80 = { param([string]$Id, [string]$Atende, [string]$Saida = 'ausente hoje — nasce na T-041') "# Plano de Implementação — $Id x`n`n## 3. Ambiente medido e comandos validados`n`n| Pré-requisito | Comando de medição | Saída real (recortada) | Log bruto | Atende ao plano? |`n|---|---|---|---|---|`n| tipo ``Exportador`` | grep -r Exportador src | $Saida | — | $Atende |`n" }
Put $p80 '.team-project/sprints/1/plan/T-041a-x.md' (& $pl80 'T-041a' 'sim, depois da T-041')
Put $p80 '.team-project/sprints/1/plan/T-042-o.md' (& $pl80 'T-042' 'sim, depois da T-041')
Put $p80 '.team-project/sprints/1/plan/T-043-c.md' (& $pl80 'T-043' 'sim, depois da T-041')
Put $p80 '.team-project/sprints/1/plan/T-044-n.md' (& $pl80 'T-044' 'não: importa o tipo de src/a.ts, onde ele está hoje')
$pd80 = { param([string]$f) $x = Invoke-Check 'plan.ps1' @('-Plan', (Join-Path $p80 ".team-project/sprints/1/plan/$f"), '-Root', $p80); @{ Code = 0; Out = $x.Out } }
Check 'v3.80.0 regra 42: a §3 diz que o pré-requisito nasce numa Task aberta fora de Depende de → dependência falhou, a sessão acerta o quadro' (& $pd80 'T-042-o.md') 0 @('dependência\s*\|\s*falhou\s*\|\s*a §3 diz que o pré-requisito vem de T-041, aberta', 'coluna Depende de: T-041', "'não: <o contorno>'")
Check 'v3.80.0 regra 42: a Task citada em Depende de → ok' (& $pd80 'T-041a-x.md') 0 @('dependência\s*\|\s*ok\s*\|')
Check 'v3.80.0 regra 42: a Task citada pela cadeia (T-043 → T-041a → T-041) → ok' (& $pd80 'T-043-c.md') 0 @('dependência\s*\|\s*ok\s*\|')
Check 'v3.80.0 regra 42: "não: <o contorno>" em Atende ao plano? diz que a Task não espera → n-a' (& $pd80 'T-044-n.md') 0 @('dependência\s*\|\s*n-a\s*\|')
Edit-File $sb80 "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"
Check 'v3.80.0 regra 42: a Task citada já fechou (✅) → ok' (& $pd80 'T-042-o.md') 0 @('dependência\s*\|\s*ok\s*\|')
Edit-File $sb80 "| $($e.ok) T-041 |" "| $($e.qa) T-041 |"
# o next de uma versão nova confere os planos que ainda não começaram: só dependência → a sessão acerta o quadro, sem agente
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80)
$md80 = Join-Path $p80 '.team-project/sprints/1/handoff'
$mdT80 = (@(Get-ChildItem -LiteralPath $md80 -Filter 'S1-planos-v*.md' -ErrorAction SilentlyContinue) | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName, $utf8) }) -join "`n"
Check 'v3.80.0 ajuste 3: versão nova → o next confere os planos que não começaram; só dependência → a sessão acrescenta Depende de (sem agente) e a lista fica em handoff/S<n>-planos-v<versão>.md' @{ Code = $r.Code; Out = $r.Out + "`nMD=$mdT80" } 0 @('PRÓXIMA AÇÃO: a sessão acrescenta no quadro', 'T-042 ← T-041', '^(?![\s\S]*PRÓXIMA AÇÃO:[^\r\n]*\r?\n\s*subagent_type)', 'MD=[\s\S]*## T-042', '^(?![\s\S]*## T-043)', '^(?![\s\S]*## T-044)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80)
$sbT80 = [System.IO.File]::ReadAllText($sb80, $utf8)
Check 'v3.80.0 ajuste 3: o mesmo plano reprovado igual depois da volta da sessão → 🔴 causa repeated, e a fila segue' @{ Code = $r.Code; Out = $r.Out + "`nSB=$sbT80" } 0 @('T-042: plano reprovado igual depois da volta da sessão → 🔴', 'SB=[\s\S]*\| 🔴 T-042 \|', '^(?![\s\S]*PRÓXIMA AÇÃO: a sessão acrescenta)')
# o comando que o run nunca libera (decisão do plano) → o Arquiteto corrige todos num pedido só
$p80r = Join-Path $tmp 'v3800-recheck'; New-Project $p80r
$sb80r = Join-Path $p80r '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb80r '](plan/) |' '](plan/T-041a-x.md) |'
Edit-File $sb80r "| $($e.todo) T-041a |" ("| $($e.todo) T-045 | Comando | 1 | dev | — | [``plan/T-045-c.md``](plan/T-045-c.md) | — | — | teste |`n| $($e.todo) T-041a |")
Put $p80r '.team-project/sprints/1/plan/T-041a-x.md' "# Plano`n"
Put $p80r '.team-project/sprints/1/plan/T-045-c.md' "# Plano de Implementação — T-045 Comando`n`n**Decisão do GAP T-045 (2026-12-18):** devolver o arquivo com ``git restore src/a.ts`` e seguir.`n**Origem:** processo`n**Lição:** plugin`n"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80r)
Check 'v3.80.0 ajuste 3 (D4): plano que o start recusaria por comando → Arquiteto num pedido só, antes de qualquer dev' $r 0 @('PRÓXIMA AÇÃO: 1 plano\(s\) que ainda não começaram o start da versão nova', 'team:architect', '/arc question', 'S1-planos-v[\d.]+\.md', '^(?![\s\S]*T-041a \()', '^(?![\s\S]*team:task-runner)')
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80r)
Check 'v3.80.0 ajuste 3: o Arquiteto voltou e o plano reprova igual → 🔴 (degrau 1); o pedido não se repete' $r 0 @('T-045: plano reprovado igual depois da volta do Arquiteto → 🔴', '^(?![\s\S]*PRÓXIMA AÇÃO: 1 plano\(s\) que ainda não começaram)')
# ----- ajuste 2 (regra 43 e start): a exceção da régua prevista no plano, gravada pelo start -----
$p80s = Join-Path $tmp 'v3800-start'; New-Project $p80s
$sb80s = Join-Path $p80s '.team-project/sprints/1/sprint-backlog.md'
Edit-File $sb80s "| $($e.qa) T-041 |" "| $($e.build) T-041 |"
$pl80s = Join-Path $p80s '.team-project/sprints/1/plan/T-041-export.md'
Edit-File $pl80s '## 3. Ambiente' "**Arquivos tocados:** ``src/a.ts```n`n### Comandos da Task`n- nenhum além da lista base`n`n## 3. Ambiente"
Edit-File $pl80s '| .NET 8 | dotnet --version | 8.0.401 | — | sim |' "| .NET 8 | dotnet --version | 8.0.401 | — | sim |`n| tipo ``Variante`` | grep -r Variante src | ausente hoje — nasce na T-041a | — | sim, depois da T-041a |"
Put $p80s 'src/a.ts' "export const a = 1`n"
$ErrorActionPreference = 'Continue'; & git -C $p80s init -q 2>$null; Put $p80s '.gitignore' ".team-project/`n"; & git -C $p80s config user.email t@t; & git -C $p80s config user.name t; & git -C $p80s add -A 2>$null; & git -C $p80s commit -qm i 2>$null; $ErrorActionPreference = 'Stop'
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p80s)
Check 'v3.80.0 ajuste 1: run.ps1 start recusa o dev quando a §3 diz que o pré-requisito vem de Task aberta fora de Depende de (⏸ dependência)' $r 2 @('a §3 do plano da T-041 diz que o pré-requisito vem de T-041a', 'T-041\s+⏸\s+dependência:\s+T-041a', '^(?![\s\S]*dispatch: developer)')
Edit-File $pl80s "`n| tipo ``Variante`` | grep -r Variante src | ausente hoje — nasce na T-041a | — | sim, depois da T-041a |" ''
Put $p80s '.team-project/product-owner/product-backlog.md' "# Product Backlog`n`n## Débito técnico`n`n| DT | O quê |`n|---|---|`n| DT-005 | ciclo antigo entre a e b |`n"
Put $p80s '.team-project/architect/decisions/S1.md' "# Decisões do sprint 1`n`n## D-2 — O ciclo antigo fica sob o DT-005`n**Vale para:** T-041`n**Origem:** processo`n**Lição:** projeto`nA Task move o arquivo sem import novo.`n"
Put $p80s '.team-project/quality/baseline.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[]},"exceptions":[]}'
[System.IO.File]::AppendAllText($pl80s, "`n### Exceções da régua`n- exceção: DT-005 · Q27 · sem crase — D-2`n- exceção: DT-005 · Q6 · ``src/a.ts`` — D-2`n- exceção: DT-099 · Q1 · ``src/a.ts → src/b.ts`` — D-2`n- exceção: DT-005 · Q1 · ``src/a.ts → src/b.ts`` — D-9`n- exceção: DT-005 · Q1 · ``src/a.ts`` — D-2`n", $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl80s, '-Root', $p80s)
Check 'v3.80.0 regra 43: a linha - exceção: fora do formato, de regra que pede valor medido, com DT fora do Product Backlog, com D-k que não existe ou com chave sem a forma da regra → exceções falhou' $r 1 @('exceções\s*\|\s*falhou', 'fora do formato \(- exceção: DT-005 · Q27 · sem crase', 'Q6 não se excetua pelo plano', 'DT-099 não está em ## Débito técnico', 'D-9 não existe em architect/decisions/S1\.md', "a Q1 pede a aresta 'origem → destino'")
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p80s)
Check 'v3.80.0 ajuste 2: run.ps1 start recusa a exceção que não pode ser gravada → Arquiteto' $r 2 @('a exceção da régua que o plano da T-041 prevê não pode ser gravada', '/arc question', '^(?![\s\S]*dispatch: developer)')
$t80 = [System.IO.File]::ReadAllText($pl80s, $utf8); $t80 = $t80.Substring(0, $t80.IndexOf('### Exceções da régua'))
[System.IO.File]::WriteAllText($pl80s, $t80 + "### Exceções da régua`n- exceção: DT-005 · Q27 · ``b ↔ a`` — D-2`n- exceção: DT-005 · Q1 · ``./src/a.ts -> src/b.ts`` — D-2`n", $utf8)
$r = Invoke-Check 'plan.ps1' @('-Plan', $pl80s, '-Root', $p80s)
Check 'v3.80.0 regra 43: as linhas certas → exceções ok, o start as grava' @{ Code = 0; Out = $r.Out } 0 @('exceções\s*\|\s*ok\s*\|\s*2 exceção\(ões\) prevista\(s\) — DT-005 Q27 \(D-2\), DT-005 Q1 \(D-2\)', 'dependência\s*\|\s*n-a')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p80s)
$bx80 = @((Get-Content -Raw -Encoding UTF8 (Join-Path $p80s '.team-project/quality/baseline.json') | ConvertFrom-Json).exceptions | ForEach-Object { "$($_.dt)|$($_.rule)|$($_.path)" }) -join ' ; '
Check 'v3.80.0 ajuste 2 (D2): run.ps1 start grava as exceções previstas na régua pelo quality.ps1 -Debt (chave normalizada) antes do dev' @{ Code = $r.Code; Out = $r.Out + "`nBX=$bx80" } 0 @('régua: exceção prevista gravada na régua: DT-005 · Q27 · a ↔ b — D-2', 'régua: exceção prevista gravada na régua: DT-005 · Q1 · src/a\.ts → src/b\.ts — D-2', 'BX=DT-005\|Q27\|a ↔ b ; DT-005\|Q1\|src/a\.ts → src/b\.ts', 'dispatch: developer · T-041')
$r = Invoke-Check 'run.ps1' @('start', '-Task', 'T-041', '-Root', $p80s)
Check 'v3.80.0 ajuste 2: a exceção já gravada não se grava de novo' $r 0 @('^(?![\s\S]*exceção prevista gravada)', 'dispatch: developer · T-041')
# ----- D3: o sub-ciclo de um ciclo excetuado é o mesmo débito -----
$p80q = Join-Path $tmp 'v3800-ciclo'
Put $p80q 'm.json' '{"limits":{"fileLoc":300,"fanOut":10,"complexity":10,"functionLoc":50,"params":5,"cloneLines":20,"cloneTokens":100},"files":[{"path":"a/d.ts","loc":10,"module":"a","layer":"dominio","functions":[]},{"path":"b/e.ts","loc":10,"module":"b","layer":"dominio","functions":[]},{"path":"c/f.ts","loc":10,"module":"c","layer":"dominio","functions":[]}],"edges":[{"from":"a/d.ts","to":"b/e.ts"},{"from":"b/e.ts","to":"a/d.ts"}],"clones":[],"modules":{"map":[{"name":"a"},{"name":"b"},{"name":"c"}],"source":"03"},"sources":{"edges":"scan","functions":"tool","clones":"tool"},"layers":{"dominio":["a/","b/","c/"]},"duplication":{"pct":1}}'
Put $p80q 'b1.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[{"dt":"DT-005","rule":"Q27","path":"a ↔ b ↔ c","value":1}]}'
Put $p80q 'b2.json' '{"schema":1,"sprint":"0","files":{},"modules":{},"project":{"cycles":[],"clonePairs":[],"layerEdges":[]},"exceptions":[{"dt":"DT-005","rule":"Q27","path":"a ↔ c","value":1}]}'
$qr80 = Join-Path $tmp 'v3800-rows.ps1'
[System.IO.File]::WriteAllText($qr80, @'
param([string]$Checks, [string]$MPath, [string]$BPath)
$ErrorActionPreference = 'Stop'
. (Join-Path $Checks 'lib.ps1'); . (Join-Path $Checks 'quality-lib.ps1')
$mo = Get-Content -Raw -Encoding UTF8 $MPath | ConvertFrom-Json
$bo = Get-Content -Raw -Encoding UTF8 $BPath | ConvertFrom-Json
$r = Get-QmRows $mo $bo @() @{ Mode = 'reprova'; Why = 't' } @{ architecture = $false; metrics = $false; duplication = $false }
foreach ($x in $r.Rows) { if ($x.regra -eq 'Q27') { "$($x.regra)=$($x.resultado) :: $($x.linha)" } }
'@, (New-Object System.Text.UTF8Encoding($true)))
$o80a = & powershell -NoProfile -ExecutionPolicy Bypass -File $qr80 -Checks $checks -MPath (Join-Path $p80q 'm.json') -BPath (Join-Path $p80q 'b1.json') 2>&1 | Out-String
$o80b = & powershell -NoProfile -ExecutionPolicy Bypass -File $qr80 -Checks $checks -MPath (Join-Path $p80q 'm.json') -BPath (Join-Path $p80q 'b2.json') 2>&1 | Out-String
Check 'v3.80.0 D3: o ciclo cujos módulos estão todos num ciclo excetuado passa como sub-ciclo do mesmo DT; com módulo fora dele, reprova' @{ Code = 0; Out = "A=$o80a`nB=$o80b" } 0 @('A=Q27=ok :: [^\r\n]*1 sub-ciclo\(s\) de ciclo excetuado, sob o mesmo DT \(v3\.80\.0\): ciclo a ↔ b', 'B=Q27=falhou')
# ----- ajuste 4 (D5): 2 ou mais 🔴 da mesma causa param a abertura de Task nova -----
$o80c = & $lib63 "@('a régua reprova a Q1 na aresta antiga (DT-003)', 'o ciclo Q27 do DT-005 voltou na régua', 'recusado pelo run.ps1 start: git checkout no plano', 'depende da T-155, que não fechou', 'falta o dado do PO', 'a Q1 sem mais nada') | ForEach-Object { Get-BlockClass `$_ }"
Check 'v3.80.0 ajuste 4: a classe do 🔴 sai do motivo gravado — régua:Q<n>, comando-recusado, dependência, outro' @{ Code = 0; Out = $o80c } 0 @('(?s)^régua:Q1\s+régua:Q27\s+comando-recusado\s+dependência\s+outro\s+outro$')
$pv80 = (Get-Content -Raw -Encoding UTF8 (Join-Path $checks '..\..\.claude-plugin\plugin.json') | ConvertFrom-Json).version
$p80b = Join-Path $tmp 'v3800-mesma'; New-Project $p80b
$sb80b = Join-Path $p80b '.team-project/sprints/1/sprint-backlog.md'
$red80 = [char]::ConvertFromUtf32(0x1F534)
Edit-File $sb80b "| $($e.qa) T-041 |" "| $($e.ok) T-041 |"
Edit-File $sb80b '](plan/) |' '](plan/T-041a-x.md) |'
Edit-File $sb80b "| $($e.todo) T-041a |" ("| $red80 T-046 | Régua um | 1 | dev | — | [``plan/T-046-r.md``](plan/T-046-r.md) | — | — | teste |`n| $red80 T-047 | Régua dois | 1 | dev | — | [``plan/T-047-r.md``](plan/T-047-r.md) | — | — | teste |`n| $red80 T-048 | Espera | 1 | dev | — | [``plan/T-048-e.md``](plan/T-048-e.md) | — | — | teste |`n| $($e.todo) T-041a |")
foreach ($f in 'T-041a-x', 'T-046-r', 'T-047-r', 'T-048-e') { Put $p80b ".team-project/sprints/1/plan/$f.md" "# Plano`n" }
$bl80 = { param([string]$w47) Edit-File $sb80b '| 1 | T-041a | dependência | par PO+Arquiteto desde 2026-09-02 | PO | 2026-09-02 |' ("| 1 | T-041a | dependência | par PO+Arquiteto desde 2026-09-02 | PO | 2026-09-02 |`n| 2 | T-046 | a régua reprova a Q1 na aresta antiga (DT-003) | causa repeated · v$pv80 | Arquiteto | 2026-12-18 |`n| 3 | T-047 | $w47 | causa repeated · v$pv80 | Arquiteto | 2026-12-18 |`n| 4 | T-048 | depende da T-046, que não fechou | causa repeated · v$pv80 | sessão | 2026-12-18 |") }
& $bl80 'recusado pelo run.ps1 start: o plano manda git checkout'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80b)
Check 'v3.80.0 ajuste 4: 🔴 de classes diferentes (e a dependência, que não conta) não param a fila — a Task nova abre' $r 0 @('^(?![\s\S]*mesma causa)', 'run\.ps1 start -Task T-041a')
Edit-File $sb80b '| 3 | T-047 | recusado pelo run.ps1 start: o plano manda git checkout |' '| 3 | T-047 | o ciclo antigo voltou: a régua reprova a Q1 na aresta (DT-003) |'
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80b)
Check 'v3.80.0 ajuste 4 (D5): 2 🔴 da mesma classe (régua:Q1) → a fila não abre Task nova; degrau 1 numa instância para todas' $r 0 @('PRÓXIMA AÇÃO: 2 Tasks paradas pela mesma causa \(régua:Q1\) — T-046, T-047\.', 'team:architect', "- exceção: DT-<nnn> · Q1", '^(?![\s\S]*run\.ps1 start -Task T-041a)', '^(?![\s\S]*T-048)')
Edit-File $sb80b "| $($e.todo) T-041a |" "| $($e.build) T-041a |"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80b)
Check 'v3.80.0 ajuste 4: a Task já em construção segue, mesmo com 2 🔴 da mesma causa' $r 0 @('^(?![\s\S]*mesma causa)', 'run\.ps1 start -Task T-041a')
Edit-File $sb80b "| $($e.build) T-041a |" "| $($e.todo) T-041a |"
$r = Invoke-Check 'run.ps1' @('next', '-Root', $p80b)
Check 'v3.80.0 ajuste 4 (D5): a mesma causa depois do degrau 1 → um formulário ao stakeholder para todas (impasse.ps1 ladder), exit 3' $r 3 @('as Tasks T-046, T-047 seguem paradas pela mesma causa \(régua:Q1\) depois do degrau 1', 'impasse\.ps1 ladder', '^(?![\s\S]*run\.ps1 start -Task T-041a)')
# ==== fim dos casos ====
try { Stop-Process -Id $script:watchdog.Id -Force -ErrorAction SilentlyContinue } catch { }
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
$rows | Format-Table -AutoSize | Out-String -Width 200 | Write-Output
foreach ($sl in @($rows | Sort-Object Seg -Descending | Select-Object -First 12)) { $sn = [string]$sl.Caso; Write-Output ("lento: {0,5} s  {1}" -f $sl.Seg, $(if ($sn.Length -gt 120) { $sn.Substring(0, 120) } else { $sn })) }
Write-Output ("soma dos casos: {0} s" -f (($rows | Measure-Object Seg -Sum).Sum))
Write-Output ("{0} casos · {1} falharam" -f $rows.Count, $fail)
if ($fail -gt 0) { exit 1 }
exit 0
