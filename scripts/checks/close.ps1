# C1 — conferência mecânica do /sm close <T-ID> (proposta guards, v3.39).
# Uso: powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/close.ps1" -Task T-041 [-Post] [-Root <projeto>]
#   sem -Post: antes de o SM gravar o fechamento (R24 fica n-a); com -Post: depois da linha → ✅.
# Saída: tabela regra · resultado (ok / falhou / n-a) · linha decisiva — é a evidência da conferência (R7).
# Exit 1 só se R7, R7-verify (com guards.json → verify), R7-mutação, R7-margem (v3.54), R7-aceite, R7-qualidade (v3.69.1) ou R12 falharem (o close não acontece) · exit 2 = erro de uso ou de leitura · senão 0.
# v3.51 (A3): sem evidence/<T-ID>.md do QA, a Task fecha pela evidência do DEV (delivery/<T-ID>.md + verify + mutação + accept
# dos cenários da Task no alvo, R7-aceite); o QA é o portão do sprint. Com evidence/ do QA, vale a regra de antes.

#   -Apply (v3.46, D6): sem falha bloqueante, a sessão fecha a Task sem o Agent scrum-master — marcador → ✅ no quadro,
#   linha no Registro e ponto na Série do burndown (estimativa baixada), roda o -Post e imprime a entrada de status
#   pré-preenchida para a sessão completar a frase do produto e colar no documento de status.
param(
    [Parameter(Mandatory = $true)][string]$Task,
    [switch]$Post,
    [switch]$Apply,
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot '..\..\hooks\test-files.ps1')   # v3.54.1: Test-MountingSpec (margem stub), a mesma da G9
. (Join-Path $PSScriptRoot 'quality-lib.ps1')               # v3.69.1: R7-qualidade (a régua no diff da Task)
. (Join-Path $PSScriptRoot 'quality-phases.ps1')

try {
    $tp = Join-Path $Root '.team-project'
    $readmePath = Join-Path $tp 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath)) { [Console]::Error.WriteLine("C1: $readmePath não existe — rode na raiz do projeto ou passe -Root."); exit 2 }
    $readme = Read-Text $readmePath
    $m = [regex]::Match($readme, $script:SprintLineRe)
    if (-not $m.Success) { [Console]::Error.WriteLine('C1: .team-project/README.md §2 sem a linha "Sprint corrente" — esperado: ' + $script:SprintLineHelp); exit 2 }
    $n = $m.Groups[1].Value
    $S = Join-Path $tp "sprints/$n"
    $idPat = Get-IdPattern $Task
    $todoMk = [char]::ConvertFromUtf32(0x2B1C); $redMk = [char]::ConvertFromUtf32(0x1F534)

    $boardPath = Join-Path $S 'sprint-backlog.md'
    if (-not (Test-Path -LiteralPath $boardPath)) { [Console]::Error.WriteLine("C1: $boardPath não existe."); exit 2 }
    $board = Read-Text $boardPath
    $boardTables = Get-Tables $board

    # Linha da Task no quadro e a História acima dela.
    # v3.51.4 (garden item 20): título "## " que não é de História encerra a História (tabelas de rastreabilidade e de trilha
    # depois da última História não são o quadro); "## Habilitadora …" é o grupo das Tasks sem História.
    $taskRow = $null; $taskTable = $null; $story = $null; $curStory = $null
    # v3.52.2 (C5): "## Correção do portão — sprint <n>" é o grupo das Tasks Q-S<n> (Get-BoardGroup, lib.ps1).
    # v3.67.2: a outra seção ('?') só vale pela tabela no formato do quadro (Resolve-BoardGroup) — vira 'itens sem história'.
    $curSec = $null
    foreach ($line in ($board -split "`r?`n")) {
        if ($line -match '^##\s') { $curSec = Get-BoardGroup $line; $curStory = if ($curSec -eq '?') { $null } else { $curSec } }
        if ($line.TrimStart().StartsWith('|')) {
            $cells = Split-Row $line
            if ($curSec -and (Clean-Cell $cells[0]) -eq 'ID') { $curStory = Resolve-BoardGroup $curSec $cells }
            elseif ($cells.Count -gt 1 -and $cells[0] -match $idPat -and $cells[0] -notmatch '^\s*Task\s*$') {
                if ($null -eq $taskRow -and $curStory) { $taskRow = $cells; $story = $curStory }
            }
        }
    }
    foreach ($t in $boardTables) { if ((Find-Col $t 'Plano') -ge 0 -and (Find-Col $t 'Cenários') -ge 0) { $taskTable = $t; break } }

    # v3.67.0: a Task do SDD (Trilha sdd) fecha pela consolidação dos documentos vivos, não pela evidência do dev — não tem
    # código, plano nem cenário. Fecha com a consolidação "feita", as linhas que citam a Task e o commit docs(sdd) feito, sem
    # documento do Arquiteto que não mudou (o run.ps1 next só a manda fechar com os pedidos aos donos aplicados).
    $sddMode = $false
    if ($taskRow -and $taskTable) {
        $tci = Find-Col $taskTable 'Trilha'
        if ($tci -ge 0 -and ((Clean-Cell (Get-Cell $taskRow $tci)) -replace '[*`]', '').Trim().ToLowerInvariant() -eq 'sdd') { $sddMode = $true }
    }
    if ($sddMode) {
        $consP = Join-Path $S 'docs-consolidation.md'
        if (-not (Test-Path -LiteralPath $consP)) { Add-Result 'R7' 'falhou' "Task do SDD sem sprints/$n/docs-consolidation.md — a consolidação dos documentos vivos é que a executa (run.ps1 next, passo 5)" }
        else {
            $ct = Read-Text $consP
            $cp = Get-ConsolidationTaskPaths $ct $Task
            $dcj = $null; $dcp = Join-Path $S '.docs-check.json'; if (Test-Path -LiteralPath $dcp) { try { $dcj = Read-Text $dcp | ConvertFrom-Json } catch { } }
            $gapsA = if ($dcj -and $dcj.PSObject.Properties['arch_gaps']) { @($dcj.arch_gaps | ForEach-Object { [string]$_ }) } else { @() }
            $stuck = @($cp.Arch | Where-Object { $gapsA -contains $_ })
            if ($ct -notmatch '(?m)^\*\*Estado:\*\*\s*feita') { Add-Result 'R7' 'falhou' 'consolidação ainda não está **Estado:** feita' }
            elseif (-not ($cp.Arch.Count + $cp.Req.Count)) { Add-Result 'R7' 'falhou' "nenhuma linha de docs-consolidation.md cita a $Task (a coluna 'Task / decisão' ou 'Origem' cita o ID da Task do SDD)" }
            elseif (-not ($dcj -and [string]$dcj.commit)) { Add-Result 'R7' 'falhou' 'consolidação sem o commit docs(sdd) — o run.ps1 next o faz' }
            elseif ($stuck.Count) { Add-Result 'R7' 'falhou' "documento declarado pelo Arquiteto e sem mudança no sprint: $($stuck -join ', ')" }
            else { Add-Result 'R7' 'ok' ("Task do SDD aplicada na consolidação (commit $([string]$dcj.commit)): " + ((@($cp.Arch) + @($cp.Req)) -join ', ')) }
        }
        Add-Result 'R12' 'ok' 'a Task do SDD é a própria atualização dos documentos vivos (R12, A5)'
        foreach ($r in 'R7-verify', 'R7-mutação', 'R7-aceite', 'R7-qualidade', 'R30') { Add-Result $r 'n-a' 'Task do SDD (Trilha sdd): documentação, sem código nem cenário' }
    }

    if (-not $sddMode) {
    # Evidência: a rodada do QA mais recente — o primeiro bloco "## " que tem **Veredito:** (v3.48: nota ou revisão sem veredito
    # acima dela não esconde mais a rodada; antes, só o primeiro bloco contava e a revisão tinha de repetir o veredito).
    $evPath = Join-Path $S "evidence/$Task.md"
    $ev = $null; $evBlock = $null; $evSkipped = 0
    if (Test-Path -LiteralPath $evPath) {
        $ev = Read-Text $evPath
        $bms = @([regex]::Matches($ev, '(?ms)^## .*?(?=^## |\z)'))
        $evBlock = if ($bms.Count) { $bms[0].Value } else { $ev }
        foreach ($b in $bms) { if ($b.Value -match '(?m)^\*\*Veredito:\*\*') { $evBlock = $b.Value; break }; $evSkipped++ }
        if ($evSkipped -ge $bms.Count) { $evSkipped = 0 }
    }
    # v3.51 (A3): sem evidência do QA por Task, a Task fecha pela EVIDÊNCIA DO DEV — o relatório de entrega (delivery/<T-ID>.md,
    # a seção mais recente), o verify full, a mutação e os cenários da Task rodados no alvo (accept). O veredito do QA vira o
    # portão do sprint (sprint-run.md §Validação do sprint), uma passada só antes da Review.
    $devMode = $false; $dvPath = Join-Path $S "delivery/$Task.md"; $r7DevPending = $false
    if ($null -eq $ev -and (Test-Path -LiteralPath $dvPath)) {
        $devMode = $true; $ev = Read-Text $dvPath
        $bms = @([regex]::Matches($ev, '(?ms)^## .*?(?=^## |\z)'))
        $evBlock = if ($bms.Count) { $bms[$bms.Count - 1].Value } else { $ev }
    }

    # ---------- R7 · evidência com veredito ✅ e comando + saída ----------
    if ($null -eq $ev -or [string]::IsNullOrWhiteSpace($ev)) {
        Add-Result 'R7' 'falhou' "sem evidência: nem sprints/$n/delivery/$Task.md (dev, v3.51) nem sprints/$n/evidence/$Task.md (QA)"
    } elseif ($devMode) {
        # v3.51.4 (garden item 17): o comando (ou a 1ª linha da saída do verify/accept) em QUALQUER linha do bloco de código —
        # antes só a 1ª linha valia, e a saída certa colada sem o comando no topo custava uma rodada extra do dev.
        $okCmd = $false
        foreach ($cb in [regex]::Matches($evBlock, '(?ms)^```[^\n]*\n(.*?)^```')) { if ($cb.Groups[1].Value -match '(?m)^\s*(>\s*\S|(?:\S*[\\/])?(verify|accept)(\.ps1)?\s)') { $okCmd = $true; break } }
        # v3.64.0 (item 2 A): sem a saída colada, o R7 do dev se decide depois do R7-verify — a prova registrada no result.json
        # vale como a colada (no sprint 6 do piloto, 13 reprovações pediam ao dev a cópia do que o R7-verify já conferia).
        if ($okCmd) { Add-Result 'R7' 'ok' "evidência do dev (v3.51): delivery/$Task.md; o veredito do QA é o portão do sprint" } else { $r7DevPending = $true }
        # v3.81.5 (garden S9, T-143): o relatório dizia "0 de 3" passos e a Task fechou ✅ — o verify full estava verde porque a
        # árvore não tinha mudado. Verde prova que nada quebrou, não que algo foi entregue. Vale só a seção mais recente: a
        # retomada não repete a linha, e a da rodada anterior é história.
        $stm = @([regex]::Matches($evBlock, '(?m)^\*\*Passos conclu[^:\r\n]*:\*\*\s*(\d+)\s*(?:de|/)\s*(\d+)')) | Select-Object -Last 1
        if ($stm -and [int]$stm.Groups[1].Value -lt [int]$stm.Groups[2].Value) {
            Add-Result 'R7-passos' 'falhou' "o relatório do dev declara $($stm.Groups[1].Value) de $($stm.Groups[2].Value) passos concluídos (delivery/$Task.md, seção mais recente): a Task não fecha sem a entrega, mesmo com o verify verde. O dev conclui os passos que faltam e grava a seção nova com a contagem; o que impede um passo é 🔺 GAP; passo que caiu por decisão sai do plano e da contagem"
        }
        elseif ($stm) { Add-Result 'R7-passos' 'ok' "$($stm.Groups[1].Value) de $($stm.Groups[2].Value) passos" }
    } else {
        $vm = [regex]::Match($evBlock, '(?m)^\*\*Veredito:\*\*(.*)$')
        $v = if ($vm.Success) { $vm.Groups[1].Value } else { '' }
        $okV = (Get-VerdictMark $v) -eq $E.Done   # o primeiro marcador decide; o histórico depois dele não conta
        $blocks = [regex]::Matches($evBlock, '(?ms)^```[^\n]*\n(.*?)^```')
        $okCmd = $false
        foreach ($b in $blocks) {
            $bl = @($b.Groups[1].Value -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
            if ($bl.Count -ge 2 -and $bl[0].TrimStart().StartsWith('> ') -and $bl[0] -notmatch '<comando>') { $okCmd = $true; break }
        }
        if (-not $vm.Success)   { Add-Result 'R7' 'falhou' 'bloco mais recente sem linha **Veredito:** — cada rodada do QA é um bloco ## completo, com o próprio veredito' }
        elseif (-not $okV)      { Add-Result 'R7' 'falhou' ("Veredito:" + $v + " — fecha só com ✅ como primeiro marcador da linha") }
        elseif (-not $okCmd)    { Add-Result 'R7' 'falhou' 'nenhum bloco de comando (> comando + saída) no bloco mais recente' }
        else                    { Add-Result 'R7' 'ok' ("Veredito:" + $v.Trim() + "; " + $blocks.Count + " bloco(s) de comando" + $(if ($evSkipped) { "; $evSkipped bloco(s) mais novo(s) sem veredito (nota/revisão) — vale a última rodada com veredito" } else { '' })) }
    }

    # O plano da Task: a coluna Plano do quadro; sem ela, plan/<T-ID>-*.md.
    $planPath = $null
    if ($taskRow -and $taskTable) {
        $pc = Get-Cell $taskRow (Find-Col $taskTable 'Plano')
        $lm = [regex]::Match($pc, '\]\(([^)]+)\)'); if (-not $lm.Success) { $lm = [regex]::Match($pc, '`([^`]+\.md)`') }
        if ($lm.Success -and $lm.Groups[1].Value -notmatch '<') {
            $cand = Join-Path $S $lm.Groups[1].Value
            if (Test-Path -LiteralPath $cand -PathType Leaf) { $planPath = $cand }
        }
    }
    if (-not $planPath) {
        $g = @(Get-ChildItem -LiteralPath (Join-Path $S 'plan') -Filter "$Task-*.md" -ErrorAction SilentlyContinue)
        if ($g.Count -ge 1) { $planPath = $g[0].FullName }
    }
    $pver = if ($planPath) { Get-PlanVerification (Read-Text $planPath) } else { $null }

    # ---------- R7 · evidência mecânica (v3.45.1): verify full verde e da árvore que está no disco ----------
    $gj = $null; $gp = Join-Path $tp 'guards.json'
    if (Test-Path -LiteralPath $gp) { try { $gj = Read-Text $gp | ConvertFrom-Json } catch { } }
    $hasVerify = $null -ne $gj -and $null -ne $gj.verify -and @($gj.verify.PSObject.Properties | Where-Object { $_.Value }).Count -gt 0
    $vr = Join-Path (Get-VerifyDir $Root $Task) 'result.json'; $vfull = $null; $r7vOk = $false; $r7vWaived = $false
    if (-not $hasVerify) { Add-Result 'R7-verify' 'n-a' 'guards.json sem comandos em "verify" — evidência só pelo veredito e pelo operator' }
    # v3.57.3 (lições de GAP 8, 9 e 11 do sprint 5 do garden; decisão do stakeholder de 10/11): Task de laudo ou que só mexe em
    # configuração de teste declara no plano a dispensa do full — antes toda Task com verify configurado rodava a suíte inteira
    # (12 min no garden) ou abria GAP de processo. O QA revisa a dispensa no portão.
    elseif ($pver -and $pver.Mode -eq 'dispensada') { $r7vWaived = $true; Add-Result 'R7-verify' 'n-a' "o plano dispensa o verify full (**Verificação:** dispensada — $($pver.Reason)); o QA revisa a dispensa no portão" }
    else {
        if (Test-Path -LiteralPath $vr) { try { $vfull = (Read-Text $vr | ConvertFrom-Json).full } catch { } }
        $now = Get-WorkTree $Root
        $vrel = $vr.Substring($Root.Length + 1) -replace '\\', '/'
        # v3.69.4 (garden S8, T-111): a árvore e a regra antes da falha — o resultado de outra árvore ou medido com regra que já
        # não vale pede o verify de novo (o operator roda, sem dev); antes saía "verify full com falha" e a rota de ambiente
        # contava quedas e levava ao stakeholder um resultado velho, sem a suíte rodar.
        $staleV = Get-StaleVerifyFailure $vfull $gj
        if ($null -eq $vfull) { Add-Result 'R7-verify' 'falhou' "sem verify full em $vrel — o dev roda verify.ps1 -Mode full no fim da Task" }
        elseif ($now -and [string]$vfull.tree -ne $now) {
            # v3.64.0 (item 6 D): diz O QUE mudou — antes só os hashes, e a saída era rodar de novo a suíte inteira sem saber se a
            # mudança era da Task ou de uma sobra (no piloto, 5 vezes; a suíte leva 14 a 25 min).
            $chgT = Get-TreeDiff $Root ([string]$vfull.tree) $now
            $chgTxt = if ($null -eq $chgT) { '' } elseif (-not $chgT.Count) { ': nenhum arquivo listado' } else { ': ' + ((@($chgT | Select-Object -First 6)) -join ', ') + $(if ($chgT.Count -gt 6) { " e mais $($chgT.Count - 6)" } else { '' }) + " — se não é da Task: commit da dona, ou guards.json → treeIgnore" }
            Add-Result 'R7-verify' 'falhou' ("a árvore mudou depois do verify full de $($vfull.at) (" + ([string]$vfull.tree).Substring(0, 12) + " → " + $now.Substring(0, 12) + ")$chgTxt — rode -Mode full de novo e o QA confere")
        }
        elseif ($staleV) { Add-Result 'R7-verify' 'falhou' "verify full de $($vfull.at) medido com regra que já não vale ($staleV) — rode -Mode full de novo: o prazo de hoje vale para ele" }
        elseif (@($vfull.commands | Where-Object { [int]$_.exit -ne 0 }).Count) { Add-Result 'R7-verify' 'falhou' ("verify full com falha: " + ((@($vfull.commands | Where-Object { [int]$_.exit -ne 0 }) | ForEach-Object { "$($_.key) exit $($_.exit)" }) -join ', ')) }
        elseif (-not $now) { Add-Result 'R7-verify' 'n-a' 'sem git: a árvore não se compara' }
        else { $r7vOk = $true; Add-Result 'R7-verify' 'ok' ("verify full de $($vfull.at): " + (@($vfull.commands | ForEach-Object { "$($_.key) 0" }) -join ', ') + "; árvore igual (" + $now.Substring(0, 12) + ")") }
    }
    # v3.64.0 (item 2 A e item 5 B): o R7 do dev sem a saída colada. Com o verify full verde na árvore de agora (ou o plano
    # dispensando o full e o accept registrado), a prova registrada vale — o run.ps1 done a copia para o relatório. Sem ela, a
    # mensagem fala só do que o PLANO manda rodar (antes, "do verify ou do accept" mesmo com **Aceite:** não roda).
    if ($r7DevPending) {
        $pacc = if ($planPath) { Get-PlanAccept (Read-Text $planPath) } else { $null }
        $accRj = Join-Path ((Get-VerifyDir $Root $Task) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
        $accReg = Test-Path -LiteralPath $accRj
        if ($r7vOk) { Add-Result 'R7' 'ok' "pela prova registrada: verify full em $($vfull.at) (result.json) — o run.ps1 done a copia para delivery/$Task.md; o veredito do QA é o portão do sprint" }
        elseif ($r7vWaived -and $accReg) { Add-Result 'R7' 'ok' "pela prova registrada: accept (result.json) — o plano dispensa o verify full; o veredito do QA é o portão do sprint" }
        else {
            $pscR = if ($planPath) { Get-PlanScenarios (Read-Text $planPath) } else { $null }
            $noScn = [bool]($pscR -and ($pscR.None -or -not @($pscR.Target).Count))   # v3.81.5: sem cenário no alvo não há accept a pedir
            $accRuns = -not $noScn -and -not ($pacc -and $pacc.Mode -eq 'não roda') -and [bool](Get-TargetsConfig $Root)
            # v3.67.3 (garden S7, T-099): a seção lida vai na mensagem — o R7 lê só a última seção "## " (lá era "## Laudo", sem
            # bloco) —, e com verify dispensado E aceite "não roda" não há accept a pedir: vale o bloco cercado com "> comando".
            $secName = ([regex]::Match([string]$evBlock, '^##[^\r\n]*')).Value.Trim()
            $secTxt = if ($secName) { " (``$secName``)" } else { '' }
            $noAcc = $pacc -and $pacc.Mode -eq 'não roda'
            if ($r7vWaived -and ($noAcc -or $noScn)) {
                Add-Result 'R7' 'falhou' "delivery/$Task.md sem bloco cercado por `````` com o comando numa linha '> …' na seção mais recente$secTxt — o plano dispensa o verify full e $(if ($noAcc) { 'diz **Aceite:** não roda' } else { 'não tem cenário no alvo' }): vale a saída colada do comando que o plano manda rodar. O R7 lê só a última seção '## ' do relatório; laudo ou subseção vão em '###'"
            } else {
                $what = if ($r7vWaived) { 'do accept' } elseif ($accRuns) { 'do verify ou do accept' } else { 'do verify' }
                $src = if ($noAcc) { " (plano: **Aceite:** não roda)" } elseif ($r7vWaived) { " (plano: **Verificação:** dispensada)" } else { '' }
                Add-Result 'R7' 'falhou' "delivery/$Task.md sem a saída colada $what na seção mais recente$secTxt$src"
            }
        }
    }

    # ---------- R12 · documentos vivos ----------
    $r12 = if ($evBlock) { Get-Section $evBlock '^###\s+Documentos vivos \(R12\)' } else { $null }
    if ($null -eq $r12) {
        Add-Result 'R12' 'falhou' 'evidência sem "### Documentos vivos (R12)" no bloco mais recente'
    } else {
        $sm = [regex]::Match($r12, '(?m)^\*\*Estado:\*\*\s*(.+)$')
        $st = if ($sm.Success) { $sm.Groups[1].Value.Trim() } else { '' }
        if ($st -match 'atualizados' -and $st -notmatch 'pendentes') { Add-Result 'R12' 'ok' "Estado: $st" }
        # v3.64.0 (item 2 A): no modo dev, "n/a — o Arquiteto consolida…" e "nenhum" dizem o mesmo que "a consolidar" (T-091 do
        # piloto: 2 reprovações por isso).
        elseif ($devMode -and ($st -match 'a consolidar' -or $st -match '^(?i)(n/?a|nenhum)\b')) { Add-Result 'R12' 'ok' "Estado: $st (consolidação única no fim do sprint, A5)" }
        else { Add-Result 'R12' 'falhou' ("Estado: " + $(if ($st) { $st } else { '(vazio)' })) }
    }

    # ---------- R1 · uma Task em construção por dev ----------
    $limit = 1
    $cap = Get-LabelValue $readme 'Capacidade de dev'
    if ($cap) { $cm = [regex]::Match($cap, '\d+'); if ($cm.Success) { $limit = [int]$cm.Value } }
    $building = New-Object System.Collections.ArrayList
    foreach ($t in $boardTables) {
        if ((Clean-Cell $t.Header[0]) -ne 'ID') { continue }
        foreach ($row in $t.Rows) { if ($row[0].Contains($E.Build)) { [void]$building.Add((($row[0] -replace '[^\w-]', ' ').Trim())) } }
    }
    if ($building.Count -le $limit) { Add-Result 'R1' 'ok' ("$($building.Count) Task(s) em construção; limite $limit" + $(if ($building.Count) { ': ' + ($building -join ', ') } else { '' })) }
    else { Add-Result 'R1' 'falhou' ("$($building.Count) em construção (limite $limit): " + ($building -join ', ')) }

    # ---------- R4 · escopo ----------
    $r4 = @()
    $outside = Get-ControlSection $S $board '^##\s+Entradas fora da Planning'
    if ($outside) {
        foreach ($t in (Get-Tables $outside)) {
            $ci = Find-Col $t 'O que saiu para caber'
            $di = Find-Col $t 'Decisão do stakeholder'
            foreach ($row in $t.Rows) {
                if ($row[0] -match $idPat) {
                    # v3.48: o sprint pode crescer sem nada sair quando o stakeholder decide — a coluna "Decisão do stakeholder"
                    # com data destrava (antes não havia onde registrar e o R4 reprovava sempre).
                    $leftOut = Clean-Cell (Get-Cell $row $ci); $dec = Get-Cell $row $di
                    $decDate = if ($di -ge 0 -and -not (Test-Placeholder $dec)) { Get-FirstDate $dec } else { $null }
                    if ($decDate) { $r4 += ("entrada fora da Planning aceita pelo stakeholder em " + $decDate.ToString('yyyy-MM-dd')) }
                    elseif ((Test-Placeholder $leftOut) -or $leftOut -match '^(?i)(nada|nenhum[a]?|—|-)\.?$') { $r4 += 'falhou: entrada fora da Planning sem "o que saiu para caber" nem "Decisão do stakeholder" com data' }
                    else { $r4 += 'entrada fora da Planning declarada' }
                }
            }
        }
    }
    # v3.57.3 (§3 item 13 do plugin-report do sprint 5 do garden): com entrada fora da Planning, a conta da capacidade vai junto
    # — informa, não reprova (o estouro aceito pelo stakeholder vale; a conta é para a retrospectiva enxergar).
    if (@($r4 | Where-Object { $_ -match 'entrada fora da Planning (aceita|declarada)' }).Count) {
        $capR = $null; try { $capR = Get-SprintCapacity $Root $S } catch { }
        if ($capR -and $capR.Board -gt $capR.Capacity) { $r4 += "o quadro passa da capacidade: $(Format-SprintCapacity $capR)" }
    }
    $esc = if ($evBlock) { Get-Section $evBlock '^###\s+Escopo' } else { $null }
    if ($null -eq $esc -and $devMode) { $r4 += 'escopo do dev: "Não fiz (fora do plano)" no relatório; os arquivos mudados × plano na linha R4-arquivos' }
    elseif ($null -eq $esc) { $r4 += 'falhou: evidência sem "### Escopo"' }
    else {
        $fm = [regex]::Match($esc, '(?m)^\*\*Fora do plano:\*\*\s*(.+)$')
        $fv = if ($fm.Success) { $fm.Groups[1].Value.Trim() } else { '' }
        if ($fv -match '^(?i)nada\.?$') { $r4 += 'fora do plano: nada' }
        elseif ([string]::IsNullOrWhiteSpace($fv) -or $fv -match '\|') { $r4 += 'falhou: "Fora do plano" não preenchido' }
        else {
            # Desvio que alguém com autoridade aceitou: **Desvio aceito:** aaaa-mm-dd — <quem decidiu> — <onde está a decisão>.
            $am = [regex]::Match($esc, '(?m)^\*\*Desvio aceito:\*\*\s*(.+)$')
            $ad = if ($am.Success -and -not (Test-Placeholder $am.Groups[1].Value)) { Get-FirstDate $am.Groups[1].Value } else { $null }
            if ($ad) { $r4 += ("fora do plano: $fv — desvio aceito em " + $ad.ToString('yyyy-MM-dd')) }
            else { $r4 += "falhou: fora do plano: $fv (sem **Desvio aceito:** com data)" }
        }
    }
    if ($r4 | Where-Object { $_ -like 'falhou*' }) { Add-Result 'R4' 'falhou' (($r4 | ForEach-Object { $_ -replace '^falhou: ', '' }) -join '; ') }
    else { Add-Result 'R4' 'ok' (($r4 -join '; ') + ' (os arquivos mudados × plano: linha R4-arquivos; o QA confere no portão)') }

    Add-Result 'R5' 'n-a' '"Parei no passo" é texto livre do relatório; a contagem **Passos concluídos:** é conferida no R7-passos (v3.81.5)'

    # ---------- R8 · plano existe (o caminho é achado antes do R7-verify, que lê a linha **Verificação:**) ----------
    $plan = $null
    if ($planPath -and (Get-Item -LiteralPath $planPath).Length -gt 0) {
        $plan = Read-Text $planPath
        Add-Result 'R8' 'ok' ("plano: plan/" + (Split-Path $planPath -Leaf))
    } else { Add-Result 'R8' 'falhou' "nenhum plano para $Task em sprints/$n/plan/ (nem pela coluna Plano)" }

    # ---------- R7 · prova de falha (v3.46): toda mutação do plano pega pelo teste, na árvore do verify full ----------
    $planMuts = if ($plan) { @(Get-Mutations $plan | ForEach-Object { $_.Id } | Select-Object -Unique) } else { @() }   # v3.52.2: o leitor do verify (item 7)
    if (-not $hasVerify) { Add-Result 'R7-mutação' 'n-a' 'guards.json sem "verify" — a prova de falha segue no relatório do dev e no veredito' }
    elseif ($planMuts.Count -eq 0) { Add-Result 'R7-mutação' 'n-a' 'plano sem **Mutações:** (plano anterior à v3.46, ou "sem prova: <motivo>" na §6)' }
    else {
        $vm2 = $null; if (Test-Path -LiteralPath $vr) { try { $vm2 = (Read-Text $vr | ConvertFrom-Json).mutation } catch { } }
        if ($null -eq $vm2) { Add-Result 'R7-mutação' 'falhou' ("plano com " + ($planMuts -join ', ') + " e nenhuma execução de verify.ps1 -Mode mutation") }
        elseif ($vfull -and [string]$vm2.tree -ne [string]$vfull.tree) { Add-Result 'R7-mutação' 'falhou' "mutação rodada sobre outra árvore que a do verify full — rode -Mode mutation de novo" }
        else {
            $got = @{}; foreach ($it in @($vm2.items)) { $got[[string]$it.id] = [string]$it.result }
            $miss = @($planMuts | Where-Object { -not $got.ContainsKey($_) })
            $notOk = @($planMuts | Where-Object { $got.ContainsKey($_) -and -not $got[$_].StartsWith('ok') } | ForEach-Object { "$_ " + ($got[$_] -split ' — ')[0] })
            if ($miss.Count -or $notOk.Count) { Add-Result 'R7-mutação' 'falhou' ((@($(if ($miss.Count) { 'sem execução: ' + ($miss -join ', ') }), $(if ($notOk.Count) { 'não pegas: ' + ($notOk -join ', ') })) | Where-Object { $_ }) -join '; ') }
            else { Add-Result 'R7-mutação' 'ok' ("$($planMuts.Count) mutação(ões) pegas pelo teste (" + ($planMuts -join ', ') + ") em $($vm2.at)") }
        }
    }

    # ---------- R7-qualidade (v3.69.1): a régua no diff da Task ----------
    # O verify full verde grava a medida dos arquivos de produção da Task (verify/<seg>/<ID>/quality.json) contra os limites
    # e a régua (Q25–Q29). Violação nova, arquivo acima do limite que cresceu ou ciclo novo: a Task não fecha. "Sem medida"
    # (regra sem ferramenta, sem §Módulos) é do portão do sprint, não da Task; régua em aviso só avisa.
    $prodQ = if ($plan) { @(Get-PlanScope $plan | Where-Object { Test-QmProdCode $Root $_ }) } else { @() }
    if (-not $plan) { Add-Result 'R7-qualidade' 'n-a' 'sem plano (R8)' }
    elseif (Test-QmSprintBefore $Root $n) { Add-Result 'R7-qualidade' 'n-a' "sprint com o ③ aprovado antes da v3.69.1 ($script:QmPhasesSince): a régua vale no portão" }
    elseif (-not $prodQ.Count) { Add-Result 'R7-qualidade' 'n-a' 'a Task não muda código de produção (só teste, documentação ou configuração — decisão 4 do plano v3.69)' }
    elseif (-not $hasVerify) { Add-Result 'R7-qualidade' 'n-a' 'guards.json sem "verify" — a régua fica com o portão do sprint' }
    elseif ($r7vWaived) { Add-Result 'R7-qualidade' 'n-a' 'o plano dispensa o verify full — a régua fica com o portão do sprint' }
    else {
        $qjp = Join-Path (Get-VerifyDir $Root $Task) 'quality.json'; $qj = $null
        if (Test-Path -LiteralPath $qjp) { try { $qj = Read-Text $qjp | ConvertFrom-Json } catch { } }
        if ($null -eq $qj) { Add-Result 'R7-qualidade' 'falhou' "sem a medida da Task ($((Get-VerifyDir $Root $Task).Substring($Root.Length + 1) -replace '\\', '/')/quality.json) — o verify full verde a grava: rode verify.ps1 -Mode full" }
        elseif ($vfull -and [string]$qj.tree -ne [string]$vfull.tree) { Add-Result 'R7-qualidade' 'falhou' "medida de outra árvore que a do verify full ($($qj.at)) — rode verify.ps1 -Mode full de novo" }
        elseif ($qj.error -and -not @($qj.violations).Count) { Add-Result 'R7-qualidade' 'falhou' "a medida da Task não terminou: $($qj.error) — rode verify.ps1 -Mode full de novo; ferramenta de quality.measure quebrada é do Arquiteto" }
        # v3.77.2 (garden S9, T-178): a violação medida contra uma régua que mudou depois (a exceção do -Debt, a régua
        # regravada) não é do código — o verify full mede de novo pela régua de hoje; a mesma árvore não roda a suíte outra vez.
        elseif (@($qj.violations).Count -and -not ($qj.PSObject.Properties['baseStamp'] -and [string]$qj.baseStamp -eq (Get-QmBaselineStamp $Root))) { Add-Result 'R7-qualidade' 'falhou' "a régua mudou desde a medida de $($qj.at) (exceção gravada ou régua regravada) — rode verify.ps1 -Mode full de novo: a medida é refeita pela régua de hoje e a suíte da mesma árvore é reaproveitada; não apague o quality.json" }
        elseif (@($qj.violations).Count) { Add-Result 'R7-qualidade' 'falhou' ("violação da régua no diff ($($qj.enforcement)): " + ((@($qj.violations) | Select-Object -First 5) -join ' · ') + $(if (@($qj.violations).Count -gt 5) { " · e mais $(@($qj.violations).Count - 5)" } else { '' }) + " — o dev corrige dentro do plano; dividir peça que o plano não previa é 🔺 GAP ao Arquiteto; aresta ou ciclo que a Task não criou e que um DT já cobre é 🔺 GAP ao Arquiteto, que declara '- exceção:' no plano e o run.ps1 start a grava (v3.80.0); afrouxar limite, suprimir regra ou mexer na régua nunca é do dev (§4.9)") }
        else { Add-Result 'R7-qualidade' 'ok' ("medida de $($qj.at): $(@($qj.files).Count) arquivo(s) de produção, nenhuma violação" + $(if (@($qj.warnings).Count) { "; aviso ($($qj.enforcementWhy)): " + ((@($qj.warnings) | Select-Object -First 2) -join ' · ') } else { '' }) + $(if (@($qj.unmeasured).Count) { "; sem medida: $(@($qj.unmeasured) -join ', ') (portão)" } else { '' })) }
    }

    # ---------- R7 · margem do dev (v3.54): o ajuste sem 🔺 GAP só vale com as travas automáticas ----------
    # Defeito mecânico do próprio teste ou CSS cujo valor uma regra do projeto já define: o dev corrige e registra em
    # "### Ajustes na margem". Travas: ajuste de teste só em teste que tem mutação no plano, e essa mutação pega na árvore do
    # verify full (o teste ainda quebra sem a regra — não foi afrouxado); ajuste de CSS cita a regra que dá o valor. O
    # "Deve falhar se…" mora no plano, que o dev não edita (G8).
    $dvText = if (Test-Path -LiteralPath $dvPath) { Read-Text $dvPath } else { '' }
    $adj = @(Get-MarginAdjustments $dvText)
    $scopeA = if ($plan) { @(Get-PlanScope $plan) } else { @() }
    # v3.54.1: teste fora da lista que monta um arquivo do plano (a G9 deixa o dev editar, margem stub) e foi alterado sem a
    # linha na margem — sem ela, o commit o deixaria de fora e o ajuste não teria registro para o QA conferir.
    $stubUndecl = @()
    if ($scopeA.Count) {
        $eapM = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $chg = @(& git -C $Root status --porcelain -uall 2>$null | ForEach-Object { $gs = ([string]$_).Substring([Math]::Min(3, ([string]$_).Length)); if ($gs -match ' -> ') { $gs = ($gs -split ' -> ')[-1] }; $gs.Trim('"') })   # $gs, não $s: o ForEach-Object roda no escopo do script e $s é o $S do sprint
        $ErrorActionPreference = $eapM
        $declared = @($adj | Where-Object { $_.Kind -eq 'stub' } | ForEach-Object { $_.File })
        # v3.60.1 (sprint 6 do garden, T-093): o que já estava alterado quando a Task começou, e segue igual, é de outro dono.
        $foreign = @(Get-ForeignUnchanged $Root $S $Task)
        $stubUndecl = @($chg | Where-Object { $_ -and $_ -notmatch '^\.team-project/' -and $scopeA -notcontains $_ -and $declared -notcontains $_ -and $foreign -notcontains $_ -and (Test-MountingSpec $Root $_ $scopeA) })
    }
    if (-not $adj.Count -and -not $stubUndecl.Count) { Add-Result 'R7-margem' 'n-a' 'nenhum ajuste na margem no relatório do dev' }
    else {
        $iss = @(); $okA = @(); $warnA = @()
        foreach ($u in $stubUndecl) { $iss += "$u (teste fora da lista que monta $(Test-MountingSpec $Root $u $scopeA)) foi alterado sem linha '- A<k> · stub · ``$u`` · <a dependência nova>' em ### Ajustes na margem — registre ou desfaça" }
        $tm = if ($plan) { @(Get-TaskMutations $Root $planPath $plan $Task) } else { @() }
        $noProof = if ($plan) { Get-PlanNoProof $plan } else { $null }
        $vmi = @{}; if ($hasVerify -and (Test-Path -LiteralPath $vr)) { try { foreach ($it in @((Read-Text $vr | ConvertFrom-Json).mutation.items)) { $vmi[[string]$it.id] = [string]$it.result } } catch { } }
        foreach ($a in $adj) {
            if ($a.Bad) {
                # v3.64.0 (item 2 A, decisão D2): a linha que a leitura tolerante entendeu é aviso; só a ilegível reprova. As
                # travas do ajuste continuam abaixo.
                if (-not $a.Id) { $iss += "linha fora do formato '- A<k> · teste|css|stub|fixture · ``<arquivo>`` · <o que mudou>[ · regra: <onde>]': $($a.Bad)"; continue }
                $warnA += "linha $($a.Id) fora do formato (lida assim mesmo): $($a.Bad)"
            }
            # v3.54.1: stub — o teste fica fora da lista por definição; vale se ele monta um arquivo do plano. O verify full
            # verde (R7-verify) prova que ele passa; o QA confere na frente 2 que só o stub mudou.
            if ($a.Kind -eq 'stub') {
                $mt = Test-MountingSpec $Root $a.File $scopeA
                if (-not $mt) { $iss += "$($a.Id): $($a.File) não é teste existente que cita um arquivo de **Arquivos tocados:** — não é margem stub, é 🔺 GAP"; continue }
                $okA += "$($a.Id) stub ($($a.File) monta $mt)"; continue
            }
            if ($scopeA.Count -and $scopeA -notcontains $a.File) { $iss += "$($a.Id): $($a.File) fora de **Arquivos tocados:** — não é margem, é 🔺 GAP"; continue }
            if ($a.Kind -eq 'css') {
                if (-not $a.Rule) { $iss += "$($a.Id): ajuste de CSS sem 'regra: <onde a regra do projeto diz o valor>' — sem regra que dê o valor, é 🔺 GAP"; continue }
                $okA += "$($a.Id) css ($($a.Rule))"; continue
            }
            # v3.55.0 (A3): fixture — o arquivo está em **Arquivos tocados:** (conferido acima, senão é GAP); a regra é obrigatória
            # (standards/… § do padrão de ids, ou o dump real) e o dump citado (.xml) tem de existir. Vale mesmo com o plano em "sem prova".
            if ($a.Kind -eq 'fixture') {
                if (-not $a.Rule) { $iss += "$($a.Id): ajuste de fixture sem 'regra: <standards/… § do padrão de ids | dump real em .team-project/operator/…>' — sem regra nem dump que deem o valor, é 🔺 GAP"; continue }
                $dumps = @([regex]::Matches($a.Rule, '[^\s`''"()]+\.xml\b') | ForEach-Object { $_.Value })
                $gone = @($dumps | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Root $_)) })
                if ($gone.Count) { $iss += "$($a.Id): o dump citado na regra não existe: $($gone -join ', ') — a fixture copia o dump REAL (medido pelo operator), não se inventa"; continue }
                $okA += "$($a.Id) fixture ($($a.Rule))"; continue
            }
            $mine = @($tm | Where-Object { (($_.Test -replace '\\', '/') -replace '^\./', '') -eq $a.File })
            # v3.55.0 (A2): teste isento de mutação não passa pela margem. v3.67.3 (garden S7, T-101): só o arquivo que a §6
            # isenta — antes, qualquer "sem prova:" do plano (de outro arquivo, ou no texto de uma decisão) reprovava todo ajuste.
            if ($plan -and (Test-NoProofCovers $noProof $a.File)) { $iss += "$($a.Id): a §6 do plano declara '$(if ($noProof.WholeTask) { 'sem prova: …' } else { "sem prova: $($a.File)" })' — ajuste de teste isento de mutação não passa pela margem; abra 🔺 GAP com esta linha, sem nova rodada de ``done``"; continue }
            if (-not $mine.Count) { $iss += "$($a.Id): o teste $($a.File) não tem mutação no plano — sem prova de que ele ainda pega a regra, o ajuste é 🔺 GAP"; continue }
            if (-not $hasVerify) { $okA += "$($a.Id) teste (sem verify: o QA confere a mutação)"; continue }
            $bad = @($mine | Where-Object { -not $vmi.ContainsKey($_.Id) -or -not $vmi[$_.Id].StartsWith('ok') } | ForEach-Object { $_.Id })
            if ($bad.Count) { $iss += "$($a.Id): a(s) mutação(ões) $($bad -join ', ') do teste $($a.File) não foram pegas na árvore final — o ajuste pode ter afrouxado o teste" }
            else { $okA += "$($a.Id) teste ($((@($mine | ForEach-Object { $_.Id })) -join ', ') pegas)" }
        }
        $warnTxt = if ($warnA.Count) { ' · aviso: ' + ($warnA -join '; ') } else { '' }
        if ($iss.Count) { Add-Result 'R7-margem' 'falhou' (($iss -join '; ') + $warnTxt) } else { Add-Result 'R7-margem' 'ok' ("$($okA.Count) ajuste(s) na margem com as travas: " + ($okA -join '; ') + ' — o QA confere cada um na frente 2' + $warnTxt) }
    }

    # ---------- R4 · arquivos mudados × plano (v3.65.0, decisão Q1 do stakeholder em 19/11) ----------
    # A G9 nega a edição fora do escopo, mas PowerShell e Bash passam por heurística: o C1 confere o que ficou no disco. Fora
    # da conta: o escopo do plano, os arquivos da margem declarada (e o stub não declarado, que o R7-margem já reprova), o que
    # já estava alterado quando a Task começou (alheios), o treeIgnore e o desvio aceito com data. Como o R4, não bloqueia o
    # close: a linha vai à tabela e o QA decide no portão — o falso positivo (um documento vivo fora da lista) não trava a Task.
    if (-not $plan) { Add-Result 'R4-arquivos' 'n-a' 'sem plano' }
    elseif (-not $scopeA.Count) { Add-Result 'R4-arquivos' 'n-a' 'plano sem **Arquivos tocados:** legível' }
    else {
        $eapD = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null; $inGit = ($LASTEXITCODE -eq 0)
        $chgD = if ($inGit) { @(& git -C $Root status --porcelain -uall 2>$null | ForEach-Object { $gs = ([string]$_).Substring([Math]::Min(3, ([string]$_).Length)); if ($gs -match ' -> ') { $gs = ($gs -split ' -> ')[-1] }; $gs.Trim('"') }) } else { @() }
        $ErrorActionPreference = $eapD
        if (-not $inGit) { Add-Result 'R4-arquivos' 'n-a' 'projeto sem git: a conferência dos arquivos fica com o QA' }
        else {
            $marginF = @(@($adj | ForEach-Object { $_.File }) + @($stubUndecl))
            $movesA = @(Get-PlanMoves $plan)   # v3.79.0 (D2): a pasta do **Movimento:** é área da Task
            $foreignD = @(Get-ForeignUnchanged $Root $S $Task)
            $acceptedF = @()
            if ($esc) {
                $amD = [regex]::Match($esc, '(?m)^\*\*Desvio aceito:\*\*\s*(.+)$')
                $fmD = [regex]::Match($esc, '(?m)^\*\*Fora do plano:\*\*\s*(.+)$')
                if ($amD.Success -and $fmD.Success -and -not (Test-Placeholder $amD.Groups[1].Value) -and (Get-FirstDate $amD.Groups[1].Value)) { $acceptedF = @([regex]::Matches($fmD.Groups[1].Value, '`([^`]+)`') | ForEach-Object { ($_.Groups[1].Value.Trim() -replace '\\', '/') -replace '^\./', '' }) }
            }
            $outF = @($chgD | Where-Object { $_ -and $_ -notmatch '^\.team-project/' -and -not (Test-InPlanArea $_ $scopeA $movesA) -and $marginF -notcontains $_ -and $foreignD -notcontains $_ -and $acceptedF -notcontains $_ -and -not (Test-TreeIgnored $Root $_) })
            if ($outF.Count) { Add-Result 'R4-arquivos' 'falhou' ("$($outF.Count) arquivo(s) alterado(s) fora de **Arquivos tocados:**, sem margem declarada nem desvio aceito: " + ((@($outF | Select-Object -First 8) | ForEach-Object { "``$_``" }) -join ', ') + $(if ($outF.Count -gt 8) { " (+$($outF.Count - 8))" } else { '' }) + ' — desfaça, ou registre em **Fora do plano:** com **Desvio aceito:** (o QA decide no portão)') }
            else { Add-Result 'R4-arquivos' 'ok' "$(@($chgD | Where-Object { $_ -notmatch '^\.team-project/' }).Count) arquivo(s) pendente(s), todos no plano, na margem declarada, alheios à Task ou no treeIgnore" }
        }
    }

    # ---------- R16 · standards citados com seção (informativo) ----------
    if ($null -eq $plan) { Add-Result 'R16' 'n-a' 'sem plano' }
    else {
        $sc = @([regex]::Matches($plan, 'standards/[\w./-]+\.md`?\s*§\s*\d')) + @([regex]::Matches($plan, '\b(Q\d{1,2}|KA-Q?\d+|RE-Q?\d+|NG-Q?\d+|NET-D\d+|JV-Q\d+|PY-Q\d+|GO-Q\d+)\b'))   # v3.51: perfis em stacks/<tecnologia>/ e identificadores
        if ($sc.Count -ge 1) { Add-Result 'R16' 'ok' "$($sc.Count) citação(ões) de standards/ com seção" }
        else { Add-Result 'R16' 'falhou' 'nenhuma citação de standards/ com § numerado — conferir se todo passo é "Standard aplicável: n/a" com motivo' }
    }

    }   # v3.67.0: fim das regras de evidência e escopo (a Task do SDD segue em R20, R24 e R25)

    # ---------- R20 · Task com História; aprovação do pacote antes da construção ----------
    if (-not $story) { Add-Result 'R20' 'falhou' "$Task não está sob um cabeçalho '## História H-nnn' (nem '## Habilitadora') no quadro" }
    elseif ($story -eq 'habilitadora') { Add-Result 'R20' 'falhou' "$Task está sob '## Habilitadora' — Task sem História viola a R20: mova-a para baixo da primeira História que depende dela e cite-a em 'Depende de' nas outras (workflow-sprint.md §5e Planning, passo 4)" }
    elseif ($story -eq $script:GateStory) { Add-Result 'R20' 'ok' "$Task é correção do portão (## Correção do portão, C5): os achados do validation.md são a origem; o ✅ das Tasks originais fica (R25)" }
    elseif (Test-NoStoryGroup $story) {
        # v3.67.2 (note.md item 31): item sem História — a origem é a linha do Product Backlog; sem História não há cópia
        # congelada nem aceite na Review, mas a construção continua depois do pacote aprovado.
        $apCell = Get-LabelValue $board 'Aprovado em'; $approved = if ($apCell) { Get-FirstDate $apCell } else { $null }
        $firstB = $null; $trans = Get-TransitionLog $S $board
        if ($trans) { $firstB = @(foreach ($t in (Get-Tables $trans)) { foreach ($row in $t.Rows) { if ($row[0] -match $idPat -and (Get-Cell $row 1).TrimEnd().EndsWith($E.Build)) { $d = Get-FirstDate (Get-Cell $row 2); if ($d) { $d } } } }) | Sort-Object | Select-Object -First 1 }
        if ($approved -and $firstB -and $approved -gt $firstB) { Add-Result 'R20' 'falhou' ("item sem História em construção em " + $firstB.ToString('yyyy-MM-dd') + " antes do pacote (Aprovado em) " + $approved.ToString('yyyy-MM-dd')) }
        else { Add-Result 'R20' 'ok' "$Task é item sem História (## Itens sem História, R20 v3.67.2): a origem é a linha do Product Backlog; não entra no aceite por História" }
    }
    else {
        $approvedCell = Get-LabelValue $board 'Aprovado em'
        $frozenCell = Get-LabelValue $board 'stories/'
        $approved = if ($approvedCell) { Get-FirstDate $approvedCell } else { $null }
        $src = 'Aprovado em'
        if (-not $approved -and $frozenCell) { $approved = Get-FirstDate $frozenCell; $src = 'stories/ congelado em' }
        $toBuild = @()
        $trans = Get-TransitionLog $S $board
        if ($trans) {
            foreach ($t in (Get-Tables $trans)) {
                foreach ($row in $t.Rows) {
                    if ($row[0] -match $idPat -and (Get-Cell $row 1).TrimEnd().EndsWith($E.Build)) {
                        $d = Get-FirstDate (Get-Cell $row 2); if ($d) { $toBuild += $d }
                    }
                }
            }
        }
        $frozenStory = @(Get-ChildItem -LiteralPath (Join-Path $S 'stories') -Filter "$story*.md" -ErrorAction SilentlyContinue)
        if ($frozenStory.Count -eq 0) { Add-Result 'R20' 'falhou' "$story sem cópia congelada em sprints/$n/stories/" }
        elseif (-not $approved -or $toBuild.Count -eq 0) { Add-Result 'R20' 'ok' "$story; ordem pacote × construção n-a (sem data de aprovação ou sem linha → 🟨)" }
        else {
            $first = ($toBuild | Sort-Object)[0]
            if ($approved -le $first) { Add-Result 'R20' 'ok' ("$story; pacote ($src) " + $approved.ToString('yyyy-MM-dd') + " ≤ 1ª entrada em construção " + $first.ToString('yyyy-MM-dd')) }
            else { Add-Result 'R20' 'falhou' ("construção em " + $first.ToString('yyyy-MM-dd') + " antes do pacote ($src) " + $approved.ToString('yyyy-MM-dd')) }
        }
    }

    # ---------- R24 · transições e burndown (Registro e Série no burndown.md) ----------
    if (-not $Post) { Add-Result 'R24' 'n-a' 'a linha → ✅ nasce no close; rode de novo com -Post depois de gravá-la' }
    else {
        $closed = $null; $taskTrans = 0; $reached = @{}
        $trans = Get-TransitionLog $S $board
        if ($trans) {
            foreach ($t in (Get-Tables $trans)) {
                foreach ($row in $t.Rows) {
                    if ($row[0] -notmatch $idPat) { continue }
                    # v3.52.2 (note.md item 12): a linha de abertura (várias Tasks numa linha, ou sem marcador de origem: "— → ⬜")
                    # não é transição da Task — contava para a primeira citada e a Série, cuja abertura não cita Task, ficava "parada".
                    $origin = ((Get-Cell $row 1) -split '→')[0]
                    if (@([regex]::Matches($row[0], $script:TaskIdRe)).Count -gt 1 -or -not @($todoMk, $E.Plan, $E.Build, $E.QA, $E.Done, $redMk | Where-Object { $origin.Contains($_) }).Count) { continue }
                    $taskTrans++
                    $dest = ((Get-Cell $row 1) -split '→')[-1]
                    foreach ($mk in $E.Plan, $E.Build, $E.QA) { if ($dest.Contains($mk)) { $reached[$mk] = $true } }
                    if ($dest.Contains($E.Done)) { $closed = Get-FirstDate (Get-Cell $row 2) }
                }
            }
        }
        $bdIssues = @()
        # Marcador acompanhado (sprint-run.md §Marcador): a Task fechada passou por 🟦, 🟨 e 🟪 no Registro.
        # v3.67.0: a Task do SDD não passa por plano, construção nem teste — vai de ⬜ (ou 🔴) a ✅ pela consolidação.
        $skipped = if ($sddMode) { @() } else { @($E.Plan, $E.Build, $E.QA | Where-Object { -not $reached.ContainsKey($_) }) }
        if ($closed -and $skipped.Count) { $bdIssues += "Registro sem a linha → " + ($skipped -join ', → ') + " de $Task (marcador não acompanhado)" }
        $bdPath = Get-RecordPath $S   # v3.60.0: consumption.md (ou kanban.md/burndown.md antes da mudança)
        if (Test-Path -LiteralPath $bdPath) {
            $serie = Get-Section (Read-Text $bdPath) '^##\s+S[ée]rie'
            if ($serie) {
                foreach ($t in (Get-Tables $serie)) {
                    $ie = Find-Col $t 'Est. restante'; $iv = Find-Col $t 'Evento'
                    if ($ie -lt 0 -or $iv -lt 0) { continue }
                    # Cada transição da Task no Registro tem a sua linha na Série, que a cita no Evento — senão o gráfico fica parado até o close.
                    $serieRows = @($t.Rows | Where-Object { (Get-Cell $_ $iv) -match $idPat }).Count
                    if ($serieRows -lt $taskTrans) { $bdIssues += "Série com $serieRows linha(s) de $Task para $taskTrans transição(ões) no Registro (burndown parado entre as transições)" }
                    $prev = $null
                    foreach ($row in $t.Rows) {
                        $nm = [regex]::Match((Get-Cell $row $ie), '\d+([.,]\d+)?')
                        if (-not $nm.Success) { continue }
                        $val = [double]($nm.Value -replace ',', '.')
                        if ($null -ne $prev -and $val -lt $prev) {
                            $evt = Get-Cell $row $iv
                            if (-not ($evt.Contains($E.Done) -or $evt -match 'T-\d+')) { $bdIssues += "queda sem fechamento em '" + (Get-Cell $row 1) + "'" }
                        }
                        $prev = $val
                    }
                }
            }
        }
        if (-not $closed) { Add-Result 'R24' 'falhou' "Registro de transições (burndown.md) sem linha $Task → ✅ com data" }
        elseif ($bdIssues.Count) { Add-Result 'R24' 'falhou' ("burndown: " + ($bdIssues -join '; ')) }
        else { Add-Result 'R24' 'ok' ("→ ✅ em " + $closed.ToString('yyyy-MM-dd') + "; $taskTrans transição(ões), cada uma com linha na Série; burndown sem queda inexplicada") }
    }

    # ---------- R25 · pacote de abertura e planning ----------
    $r25 = @()
    $pkg = Get-Section $board '^###\s+Pacote de abertura'
    if ($null -eq $pkg) { $r25 += 'seção "Pacote de abertura" ausente' }
    else {
        $dec = Get-LabelValue $pkg 'Decisão do stakeholder'
        if (Test-Placeholder $dec) { $r25 += 'Decisão não preenchida' }
        elseif ((Clean-Cell $dec) -notmatch '(?i)^\s*aprova' -or (Clean-Cell $dec) -match '(?i)reprova') { $r25 += "Decisão: $(Clean-Cell $dec)" }
        if (Test-Placeholder (Get-LabelValue $pkg 'Aprovado por')) { $r25 += 'Aprovado por não preenchido' }
        $proto = Get-LabelValue $pkg 'Protótipo navegável'
        if ((Test-Placeholder $proto) -or ($proto -notmatch 'fluxo ponta a ponta coberto:\**\s*\S')) { $r25 += 'Protótipo sem caminho, data de navegação ou fluxo ponta a ponta' }
        if (Test-Placeholder (Get-LabelValue $pkg 'stories/')) { $r25 += 'stories/ congelado em não preenchido' }
    }
    $planningPath = Join-Path $S 'planning.md'
    if (-not (Test-Path -LiteralPath $planningPath)) { $r25 += 'planning.md ausente' }
    else {
        $notIn = Get-Section (Read-Text $planningPath) '^##\s+5\.\s+O que N[ÃA]O entrou'
        $hasData = $false
        if ($notIn) {
            if ($notIn -match '(?im)^\s*[-*]?\s*nenhum') { $hasData = $true }
            foreach ($t in (Get-Tables $notIn)) { foreach ($row in $t.Rows) { if (-not (Test-Placeholder $row[0])) { $hasData = $true } } }
        }
        if (-not $hasData) { $r25 += 'planning.md §5 "O que NÃO entrou" vazio' }
    }
    $blk = Get-ControlSection $S $board '^##\s+Bloqueios e riscos abertos'
    if ($blk) {
        foreach ($t in (Get-Tables $blk)) {
            $id = Find-Col $t 'Degrau'
            foreach ($row in $t.Rows) {
                if ((Clean-Cell $row[0]) -match '^\d+$' -and -not ($row -join '' -match '<')) {
                    if ((Get-Cell $row $id) -notmatch '(?i)par PO\s*\+\s*Arquiteto|escalado ao stakeholder|estrat[ée]gico|degrau 1') { $r25 += "bloqueio $($row[0]) sem degrau nomeado" }
                }
            }
        }
    }
    if ($r25.Count) { Add-Result 'R25' 'falhou' ($r25 -join '; ') } else { Add-Result 'R25' 'ok' 'pacote completo, aprovado; planning §5 preenchido; bloqueios com degrau' }

    if (-not $sddMode) {   # v3.67.0: R26, R28 e R30 são da Task com plano e código
    # ---------- R26 · ambiente medido no plano (informativo) ----------
    if ($null -eq $plan) { Add-Result 'R26' 'n-a' 'sem plano' }
    else {
        $s3 = Get-Section $plan '^##\s+3\.'
        $p3 = $plan.IndexOf("`n## 3."); $p4 = $plan.IndexOf("`n## 4.")
        $rowsOk = $false
        if ($s3) {
            foreach ($t in (Get-Tables $s3)) {
                $iq = Find-Col $t 'Pré-requisito'; $io = Find-Col $t 'Saída real'
                if ($iq -lt 0 -or $io -lt 0) { continue }
                foreach ($row in $t.Rows) { if (-not ($row -join '' -match '<[^>]+>') -and -not [string]::IsNullOrWhiteSpace((Get-Cell $row $io))) { $rowsOk = $true } }
            }
        }
        $s9 = Get-Section $plan '^##\s+9\.'
        $iss = @()
        if (-not $s3 -or ($p4 -ge 0 -and $p3 -gt $p4)) { $iss += 'seção 3 (ambiente medido) ausente ou depois dos passos' }
        elseif (-not $rowsOk) { $iss += 'seção 3 sem linha de pré-requisito com saída real' }
        if (-not $s9 -or $s9 -notmatch 'Pré-requisito ausente') { $iss += 'seção 9 sem "Pré-requisito ausente"' }
        if ($iss.Count) { Add-Result 'R26' 'falhou' ($iss -join '; ') } else { Add-Result 'R26' 'ok' 'ambiente medido antes dos passos; parada por pré-requisito ausente declarada' }
    }

    # ---------- R28 · report do operator e consumo — desta Task (v3.45: antes era o sprint inteiro, e uma divergência
    # reprovava todo fechamento seguinte, inclusive de Task sem operator) ----------
    $r28 = @()
    $taskReports = @{}
    # Jobs desta Task: pasta operator/<n>/<T-ID>[-…]/ (operator.md §Onde grava) e todo report citado no plano ou na evidência.
    foreach ($jd in @(Get-ChildItem -LiteralPath (Join-Path $tp "operator/$n") -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match ('^' + [regex]::Escape($Task) + '(?![\w])') })) {
        foreach ($rf in @(Get-ChildItem -LiteralPath $jd.FullName -Recurse -Filter 'report*.md' -ErrorAction SilentlyContinue)) { $taskReports[$rf.FullName.ToLowerInvariant()] = $true }
    }
    # v3.48: o report é gravado pelo hook G16 a partir da resposta do operator (report.md ou report-<agent>-r<k>.md) — o
    # nome não se prevê pelo log, então o que vale é a PASTA citada: todo report*.md dela conta.
    $citedDirs = @()
    if ($evBlock) {
        foreach ($pm in [regex]::Matches($evBlock, '(?m)^\*\*Relat[óo]rio do `operator`:\*\*(.*)$')) {
            foreach ($pp in [regex]::Matches($pm.Groups[1].Value, '`([^`]*/)report(-[^`/]*)?\.md`')) { $citedDirs += $pp.Groups[1].Value }
        }
    }
    if ($plan) {
        $s11 = Get-Section $plan '^##\s+11\.'
        if ($s11) { foreach ($pp in [regex]::Matches($s11, '`(\.team-project/operator/[^`]+?/)`')) { $citedDirs += $pp.Groups[1].Value } }
    }
    # v3.51.4 (garden item 21): job de OUTRA Task ou da História (operator/<n>/T-022-…/, operator/<n>/H-003-…/), citado porque o
    # plano por História reaproveita a medição, só precisa existir — a rodada dele é de quem o chamou, não desta Task.
    $reused = 0
    foreach ($rel in ($citedDirs | Select-Object -Unique)) {
        if ($rel -match '<') { continue }
        $dirFull = Join-Path $Root $rel
        $found = @(Get-ChildItem -LiteralPath $dirFull -Filter 'report*.md' -ErrorAction SilentlyContinue)
        if ($found.Count -eq 0) { $r28 += "report ausente em $rel (o hook G16 grava a resposta do operator na pasta do job citada na resposta ou no pedido)"; continue }
        $leaf = Split-Path ($rel.TrimEnd('/', '\')) -Leaf
        if ($leaf -match '^(Q-S\d+[a-z]?|T-\d+[a-z]?|H-[\w]+)(?![\w])' -and $Matches[1] -ne $Task) { $reused++; continue }
        foreach ($f in $found) { $taskReports[$f.FullName.ToLowerInvariant()] = $true }
    }
    foreach ($k in @($taskReports.Keys)) {
        $fi = Get-Item -LiteralPath $k
        $lc = @(Get-Content -LiteralPath $k -Encoding UTF8).Count
        $relShown = $fi.FullName.Substring($Root.Length).TrimStart('\', '/') -replace '\\', '/'
        if ($lc -gt 200 -or $fi.Length -gt 20480) { $r28 += "report acima do teto ($lc linhas, $($fi.Length) bytes): $relShown" }
    }
    $reports = $taskReports.Count
    # Segmento do sprint é o número, como em sprints/<n>/ — job gravado em outro nome some da contagem sem aviso.
    foreach ($alt in @(Get-ChildItem -LiteralPath (Join-Path $tp 'operator') -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^(?i)(sprint|s)[-_ ]?0*$n$" })) {
        $r28 += "pasta fora do padrão: operator/$($alt.Name)/ (o segmento é o número do sprint: operator/$n/)"
    }
    $opLines = 0
    $consPath = Join-Path $S 'consumption.md'
    if (Test-Path -LiteralPath $consPath) {
        $reg = Get-Section (Read-Text $consPath) '^##\s+Registro(?!\s+de\s+transi)'   # v3.60.0: o Registro de transições mora no mesmo arquivo
        if ($reg) { foreach ($t in (Get-Tables $reg)) {
            $ip = Find-Col $t 'Papel'; $it = Find-Col $t 'Task'
            foreach ($row in $t.Rows) { if ((Clean-Cell (Get-Cell $row $ip)) -eq 'operator' -and (Get-Cell $row $it) -match $idPat) { $opLines++ } }
        } }
    }
    if ($reports -ne $opLines) { $r28 += "operator de ${Task}: $reports report(s) (pasta operator/$n/$Task… e citados no plano/evidência) × $opLines linha(s) operator de $Task no consumo" }
    if ($r28.Count) { Add-Result 'R28' 'falhou' ($r28 -join '; ') }
    elseif ($reports -eq 0) { Add-Result 'R28' 'ok' ("$Task sem job do operator e sem linha operator no consumo" + $(if ($reused) { "; $reused medição(ões) de outra Task/História reaproveitada(s), report presente" } else { '' })) }
    else { Add-Result 'R28' 'ok' "$Task`: $reports report(s) = $opLines linha(s) operator; ponteiros dentro do teto" }

    # ---------- R30 · cenários mapeados e executados ----------
    if (-not ($taskRow -and $taskTable)) { Add-Result 'R30' 'falhou' "$Task não encontrada numa tabela de Tasks do quadro" }
    else {
        $cen = Clean-Cell (Get-Cell $taskRow (Find-Col $taskTable 'Cenários'))
        # v3.53.2: "SC-nnn (teste)" se prova pelos testes do plano (o verify) — sem accept no alvo.
        $allIds = @(Get-ScenarioIds $cen)
        $ids = @(Get-ScenarioIds $cen -TargetOnly)
        # v3.56.0 (H2): na entrega do dev, o plano manda nos cenários — a lista é a do **Cenários:** do plano, que o run mandou
        # rodar; o backlog só vale sem a linha legível no plano.
        $psc = if ($devMode -and $plan) { Get-PlanScenarios $plan } else { $null }
        if ($psc -and $psc.None) { $cen = "nenhum aplicável — $($psc.Reason) (plano)"; $allIds = @(); $ids = @() }
        elseif ($psc) { $allIds = @(@($psc.Target) + @($psc.Test)); $ids = @($psc.Target) }
        # v3.53.6 (sprint 5 do garden, item 9): "nenhum aplicável" porque o alvo estava fora (emulador, aparelho, ambiente) não
        # dispensa a prova — a Task fechava ✅ sem ela. Vai a 🔴 com a prova no alvo pendente, e o run.ps1 next a reabre.
        $envNa = '(?i)fora do ar|indispon[íi]vel|offline|\bcaiu\b|travad|sem (o |um )?(alvo|emulador|aparelho|dispositivo|ambiente|acesso)\b|\b(alvo|emulador|aparelho|dispositivo|ambiente|adb|device)\b[^.;]{0,30}?\b(n[ãa]o (respond|sob|sub|lig|conect|abr|est)|parad|quebrad|ausente|falh|down)'
        if ($cen -match '(?i)^nenhum aplic[áa]vel\s*[—-]\s*\S' -and $cen -match $envNa) { Add-Result 'R30' 'falhou' "nenhum aplicável por alvo indisponível ($cen): isso não dispensa a prova — bloqueie a Task: mark.ps1 -Task $Task -To blocked -Reason `"$($script:TargetPendingTag) — <motivo>`"; o run.ps1 next a reabre e roda o accept quando o alvo voltar"; Add-Result 'R7-aceite' 'falhou' "a prova no alvo não foi feita (alvo indisponível): a Task não fecha ✅ — vai a 🔴 com '$($script:TargetPendingTag)'" }
        elseif ($cen -match '(?i)^nenhum aplic[áa]vel\s*[—-]\s*\S') { Add-Result 'R30' 'ok' "nenhum aplicável: $cen" }
        elseif ($allIds.Count -eq 0) { Add-Result 'R30' 'falhou' 'coluna Cenários vazia ou sem SC-nnn nem "nenhum aplicável — motivo"' }
        elseif ($devMode -and $ids.Count -eq 0) { Add-Result 'R30' 'ok' "todos provados por teste do plano: $($allIds -join ', ')"; Add-Result 'R7-aceite' 'n-a' 'nenhum cenário de tela na Task' }
        elseif ($devMode) {
            # v3.51 (A3): os cenários da Task rodados no alvo real pelo accept.ps1, na árvore de agora, com captura de cada um.
            $targetsCfg = Get-TargetsConfig $Root
            $ar = Join-Path ((Get-VerifyDir $Root $Task) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
            $acc = $null; if (Test-Path -LiteralPath $ar) { try { $acc = Read-Text $ar | ConvertFrom-Json } catch { } }
            if (-not $targetsCfg) { Add-Result 'R30' 'n-a' 'guards.json sem "targets": a prova no alvo fica para o portão do QA'; Add-Result 'R7-aceite' 'n-a' 'sem alvo configurado' }
            elseif ($null -eq $acc) { Add-Result 'R30' 'falhou' "sem resultado do accept.ps1 para $Task"; Add-Result 'R7-aceite' 'falhou' "o dev roda accept.ps1 -Task $Task -Only $($ids -join ',') no alvo antes de fechar" }
            else {
                $res = @{}; foreach ($x in @($acc.results)) { $res[[string]$x.id] = [string]$x.status }
                $miss = @($ids | Where-Object { -not $res.ContainsKey($_) }); $bad = @($ids | Where-Object { $res.ContainsKey($_) -and $res[$_] -ne 'PASSOU' })
                $nowT = Get-WorkTree $Root
                if ($acc.PSObject.Properties['staleApp'] -and $acc.staleApp) { Add-Result 'R7-aceite' 'falhou' "o último accept recusou o app do aparelho (v3.65.10): $($acc.staleApp)" }
                elseif ($acc.environment) { Add-Result 'R7-aceite' 'falhou' "o último accept parou por falha de ambiente: $($acc.environment)" }
                elseif ($miss.Count -or $bad.Count) {
                    # v3.65.14 (D · garden S6, Q-S6e e Q-S6g): a correção do portão prova o que corrige. O cenário que falhou e
                    # não é citado em nenhum achado que ela cobre (coluna Task do quadro → validation.md) não é defeito dela: o
                    # R7-aceite segue reprovando — nada se afrouxa — e a linha diz que ele sai da **Cenários:** do plano (o
                    # Arquiteto) e fica no portão. Sem cenário citado nos achados, não há como separar: vale a linha de antes.
                    $own = @(); $alien = @()
                    if ($Task -match '^Q-S\d+[a-z]?$' -and $bad.Count) {
                        $cov = @([regex]::Matches((Clean-Cell (Get-Cell $taskRow (Find-Col $taskTable 'Task'))), 'S\d+-F\d+') | ForEach-Object { $_.Value } | Select-Object -Unique)
                        $vf = Read-ValidationFindings (Join-Path $S 'validation.md')
                        $cited = @($cov | Where-Object { $vf.Findings.Contains($_) } | ForEach-Object { [regex]::Matches([string]$vf.Findings[$_].text, 'SC-\d+') | ForEach-Object { $_.Value } } | Select-Object -Unique)
                        if ($cited.Count) { $own = @($bad | Where-Object { $_ -in $cited }); $alien = @($bad | Where-Object { $_ -notin $cited }) }
                    }
                    if ($alien.Count) {
                        $parts = New-Object System.Collections.Generic.List[string]
                        if ($miss.Count) { $parts.Add('sem execução: ' + ($miss -join ', ')) }
                        if ($own.Count) { $parts.Add('falharam: ' + ($own -join ', ')) }
                        $parts.Add("falharam fora dos achados da $Task ($($cov -join ', ')): $($alien -join ', ') — não são desta correção: o Arquiteto os tira da linha **Cenários:** do plano e eles seguem no portão")
                        Add-Result 'R7-aceite' 'falhou' ($parts -join '; ')
                    }
                    else { Add-Result 'R7-aceite' 'falhou' ((@($(if ($miss.Count) { 'sem execução: ' + ($miss -join ', ') }), $(if ($bad.Count) { 'falharam: ' + ($bad -join ', ') })) | Where-Object { $_ }) -join '; ') }
                }
                elseif ($nowT -and $acc.tree -and [string]$acc.tree -ne $nowT) { Add-Result 'R7-aceite' 'falhou' "a árvore mudou depois do accept de $($acc.at) — rode de novo" }
                else { Add-Result 'R7-aceite' 'ok' "$($ids.Count) cenário(s) passaram no alvo $($acc.target) em $($acc.at), com captura" }
                Add-Result 'R30' $(if ($miss.Count) { 'falhou' } else { 'ok' }) ("cenários da Task no accept: " + ($ids -join ', '))
            }
        }
        else {
            $done = @{}
            $sec = if ($evBlock) { Get-Section $evBlock '^###\s+Cen[áa]rios de teste' } else { $null }
            if ($sec) {
                foreach ($t in (Get-Tables $sec)) {
                    $ir = Find-Col $t 'Resultado'
                    foreach ($row in $t.Rows) {
                        $sm2 = [regex]::Match($row[0], 'SC-\d+')
                        $res = Get-Cell $row $ir
                        if ($sm2.Success -and ($res.Contains($E.Done) -or $res.Contains($E.Fail) -or $res.Contains($E.Warn))) { $done[$sm2.Value] = $true }
                    }
                }
            }
            $missing = @($allIds | Where-Object { -not $done.ContainsKey($_) })
            if ($missing.Count) { Add-Result 'R30' 'falhou' ("sem resultado na evidência: " + ($missing -join ', ')) }
            else { Add-Result 'R30' 'ok' ("resultado para " + ($allIds -join ', ')) }
        }
    }
    }   # v3.67.0: fim das regras da Task com código (a Task do SDD fechou pelas regras acima)

    foreach ($r in 'R2', 'R6', 'R9', 'R21', 'R32') { Add-Result $r 'n-a' $(if ($r -eq 'R21') { 'aceite é da Review — conferido por C2' } else { 'julgamento' }) }

    Write-Results "C1 · close $Task · sprint $n$(if ($Post) { ' · -Post' })"
    $blocking = @($script:Results | Where-Object { $_.Regra -in 'R7', 'R7-passos', 'R7-verify', 'R7-mutação', 'R7-margem', 'R7-aceite', 'R7-qualidade', 'R12' -and $_.Resultado -eq 'falhou' })
    if ($blocking.Count) { [Console]::Out.WriteLine(''); [Console]::Out.WriteLine('**Não fecha:** ' + (($blocking | ForEach-Object { $_.Regra }) -join ' e ') + ' falhou.'); exit 1 }
    if ($Apply) {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        $marks = @([char]::ConvertFromUtf32(0x2B1C), $E.Plan, $E.Build, $E.QA, [char]::ConvertFromUtf32(0x1F534))   # ⬜ 🟦 🟨 🟪 🔴
        if (-not ($taskRow -and $taskTable)) { [Console]::Error.WriteLine("C1 -Apply: $Task não está numa tabela de Tasks do quadro."); exit 2 }
        $from = $null; foreach ($mk in $marks) { if ($taskRow[0].Contains($mk)) { $from = $mk; break } }
        if ($taskRow[0].Contains($E.Done)) { [Console]::Error.WriteLine("C1 -Apply: $Task já está ✅ no quadro."); exit 2 }
        if (-not $from) { [Console]::Error.WriteLine("C1 -Apply: $Task sem marcador no quadro."); exit 2 }
        $est = 0.0; $em = [regex]::Match((Get-Cell $taskRow (Find-Col $taskTable 'Est')), '\d+([.,]\d+)?'); if ($em.Success) { $est = [double]($em.Value -replace ',', '.') }
        $now = Get-Date -Format 'yyyy-MM-dd HH:mm'

        # v3.51.4 (garden item 23): quadro e kanban.md gravados sob a trava do kanban.md (a G16 o regrava ao mesmo tempo).
        $lockPath = Get-ChartPath $S; $lockFs = Enter-FileLock $lockPath
        $board = Read-Text $boardPath
        # 1 · marcador no quadro (só a 1ª célula da linha da Task)
        $bl = $board -split "`r?`n"; $nl = if ($board.Contains("`r`n")) { "`r`n" } else { "`n" }
        for ($i = 0; $i -lt $bl.Count; $i++) {
            if (-not $bl[$i].TrimStart().StartsWith('|')) { continue }
            $c0 = (Split-Row $bl[$i])[0]
            if ($c0 -match $idPat -and $c0.Contains($from)) { $ix = $bl[$i].IndexOf($from); $bl[$i] = $bl[$i].Substring(0, $ix) + $E.Done + $bl[$i].Substring($ix + $from.Length); break }
        }
        [System.IO.File]::WriteAllText($boardPath, ($bl -join $nl), $utf8)

        # 2 · Registro e Série no burndown (R24): uma transição = uma linha em cada
        # v3.60.0: no consumption.md quando já estão lá — sob a trava dele também (o consumption.ps1 o regrava).
        $bdPath = Get-RecordPath $S
        if (-not (Test-Path -LiteralPath $bdPath)) { [Console]::Error.WriteLine("C1 -Apply: $bdPath não existe."); exit 2 }
        $recFs = if ($bdPath -ne $lockPath) { Enter-FileLock $bdPath } else { $null }
        $bdText = Read-Text $bdPath; $bnl = if ($bdText.Contains("`r`n")) { "`r`n" } else { "`n" }
        $lines = New-Object System.Collections.ArrayList; foreach ($l in ($bdText -split "`r?`n")) { [void]$lines.Add($l) }
        function Get-TableEnd($Lines, [string]$Heading) {
            $h = -1; for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -match $Heading) { $h = $i; break } }
            if ($h -lt 0) { return -1 }
            $s = -1; for ($i = $h + 1; $i -lt $Lines.Count; $i++) { if ($Lines[$i].TrimStart().StartsWith('|')) { $s = $i; break }; if ($Lines[$i] -match '^#') { break } }
            if ($s -lt 0) { return -1 }
            $e = $s; while ($e + 1 -lt $Lines.Count -and $Lines[$e + 1].TrimStart().StartsWith('|')) { $e++ }
            return $e
        }
        $se = Get-TableEnd $lines '^##\s+S[ée]rie'
        if ($se -lt 0) { [Console]::Error.WriteLine('C1 -Apply: burndown sem tabela na "## Série".'); exit 2 }
        $sTable = (Get-Tables (Get-Section $bdText '^##\s+S[ée]rie'))[0]
        $last = Split-Row $lines[$se]; $first = if ($sTable.Rows.Count) { $sTable.Rows[0] } else { $last }
        $d0 = Get-FirstDate (Get-Cell $first (Find-Col $sTable 'Data'))
        $day = if ($d0) { [int]((Get-Date).Date - $d0).TotalDays } else { Clean-Cell (Get-Cell $last 0) }
        $num = { param($v) $m = [regex]::Match([string]$v, '\d+([.,]\d+)?'); if ($m.Success) { [double]($m.Value -replace ',', '.') } else { 0 } }
        $restante = [Math]::Max(0, (& $num (Get-Cell $last (Find-Col $sTable 'Est. restante'))) - $est)
        $tasksLeft = [Math]::Max(0, (& $num (Get-Cell $last (Find-Col $sTable 'Tasks restantes'))) - 1)
        $cells = @("$day", $now, "$Task $from → $($E.Done)", ('{0:0.##}' -f $restante), "$tasksLeft")
        foreach ($mk in @($marks[0], $marks[1], $marks[2], $marks[3], $E.Done, $marks[4])) {
            $ci = Find-Col $sTable $mk
            $v = [int](& $num (Get-Cell $last $ci))
            if ($mk -eq $from) { $v = [Math]::Max(0, $v - 1) } elseif ($mk -eq $E.Done) { $v++ }
            if ($ci -ge 0) { $cells += "$v" }
        }
        $lines.Insert($se + 1, '| ' + ($cells -join ' | ') + ' |')
        $regRow = "| $Task | $from → $($E.Done) | $now | sessão (``close.ps1 -Apply``) |"
        $regNote = ''
        $re = Get-TableEnd $lines '^##\s+Registro de transi'
        if ($re -ge 0) { $lines.Insert($re + 1, $regRow) }
        else {
            # v3.48: quadro aberto antes da v3.44.1 tem o Registro no sprint-backlog.md (o -Post já o lia lá; o -Apply saía com exit 2).
            $bText = Read-Text $boardPath
            $bLines = New-Object System.Collections.ArrayList; foreach ($l in ($bText -split "`r?`n")) { [void]$bLines.Add($l) }
            $rb = Get-TableEnd $bLines '^##\s+Registro de transi'
            if ($rb -lt 0) { [Console]::Error.WriteLine('C1 -Apply: nem o burndown nem o Sprint Backlog têm tabela no "## Registro de transições".'); exit 2 }
            $bLines.Insert($rb + 1, $regRow)
            [System.IO.File]::WriteAllText($boardPath, ($bLines -join $nl), $utf8)
            $regNote = ' · Registro no sprint-backlog.md (quadro anterior à v3.44.1 — o /team update o leva ao burndown)'
        }
        [System.IO.File]::WriteAllText($bdPath, ($lines -join $bnl), $utf8)
        if ($recFs) { Exit-FileLock $recFs $bdPath }
        Exit-FileLock $lockFs $lockPath
        try { $null = & (Join-Path $PSScriptRoot 'kanban.ps1') -Root $Root 2>&1 } catch { }   # v3.51.2: o Kanban (Markdown) acompanha o fechamento
        # v3.63.0 (decisão do stakeholder de 17/11): a prova da Task fica no sprint — o resultado e as capturas do verify e do
        # accept, sem os logs brutos. Antes, a rodada seguinte da mesma Task sobrescrevia a prova que o relatório citava.
        $pvd = Get-VerifyDir $Root $Task; $pk = 0
        foreach ($pp in @(@($pvd, 'verify'), @(($pvd -replace '[\\/]verify[\\/]', '/accept/'), 'accept'))) { $pk += Copy-Proof $pp[0] (Join-Path $S "proof/$Task/$($pp[1])") }
        $proofNote = if ($pk) { " · prova em sprints/$n/proof/$Task/ ($pk arquivo(s), sem logs)" } else { '' }

        # 3 · o -Post confere o que acabou de ser gravado
        [Console]::Out.WriteLine('')
        $ErrorActionPreference = 'Continue'
        $postOut = & powershell -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath -Task $Task -Post -Root $Root 2>&1 | Out-String
        $postCode = $LASTEXITCODE
        $r24 = ([regex]::Match($postOut, '(?m)^\| R24 \|[^\n]*')).Value
        [Console]::Out.WriteLine("**-Apply:** quadro $from → $($E.Done) · Registro e Série gravados (estimativa $('{0:0.##}' -f $est) baixada; restante $('{0:0.##}' -f $restante))$regNote$proofNote · -Post: $r24")

        # 4 · entrada de status pré-preenchida (templates/status-entry.md) — a frase do produto é da sessão
        $title = Clean-Cell (Get-Cell $taskRow (Find-Col $taskTable 'Task'))
        $sib = @(); $cur = $null; $curS = $null
        foreach ($l in ((Read-Text $boardPath) -split "`r?`n")) {
            if ($l -match '^##\s') { $curS = Get-BoardGroup $l; $cur = if ($curS -eq '?') { $null } else { $curS }; continue }
            if ($curS -and $l.TrimStart().StartsWith('|')) {
                $cl = Split-Row $l; $c0 = $cl[0]
                if ((Clean-Cell $c0) -eq 'ID') { $cur = Resolve-BoardGroup $curS $cl }   # v3.67.2
                elseif ($cur -eq $story -and $c0 -match $script:TaskIdRe) { $sib += $c0 }
            }
        }
        $done = @($sib | Where-Object { $_.Contains($E.Done) }).Count
        $okN = @($script:Results | Where-Object { $_.Resultado -eq 'ok' }).Count; $naN = @($script:Results | Where-Object { $_.Resultado -eq 'n-a' }).Count
        $failR = @($script:Results | Where-Object { $_.Resultado -eq 'falhou' } | ForEach-Object { $_.Regra })
        $evid = if ($devMode) { 'ver `sprints/' + $n + '/delivery/' + $Task + '.md` (dev) — portão do QA no fim do sprint' } else { 'ver `sprints/' + $n + '/evidence/' + $Task + '.md`' }
        if ($sddMode) { $evid = 'consolidação dos documentos vivos — `sprints/' + $n + '/docs-consolidation.md` (Task do SDD)' }
        elseif ($hasVerify -and $vfull) { $evid = 'verify full ' + $vfull.at + ' — ' + ((@($vfull.commands) | ForEach-Object { "$($_.key) exit $($_.exit) (" + (@($_.decisive) | Select-Object -Last 1) + ')' }) -join '; ') }
        $nex = if ($evBlock) { $s = Get-Section $evBlock '^###\s+N[ãa]o exercitado'; if ($s) { (($s -split "`r?`n") | Where-Object { $_.Trim() } | Select-Object -First 1) } else { $null } } else { $null }
        $nfiles = if ($plan) { $pl = [regex]::Match($plan, '(?s)\*\*Arquivos tocados:\*\*(.*?)(?:\r?\n[ \t]*\r?\n|\r?\n#|\z)'); if ($pl.Success) { [regex]::Matches($pl.Groups[1].Value, '`[^`]+`').Count } else { '?' } } else { '?' }
        [Console]::Out.WriteLine('')
        [Console]::Out.WriteLine('**Entrada de status** (cole no documento de status, `.team-project/README.md` §4; troque a frase entre <> pela do produto):')
        [Console]::Out.WriteLine('```markdown')
        [Console]::Out.WriteLine("- **$((Get-Date).ToString('dd/MM/yyyy')) — $Task ($title) concluída.** <o que passou a funcionar, em uma frase, na linguagem do produto>")
        [Console]::Out.WriteLine("  - **História:** $story — $done de $($sib.Count) Tasks da História fechadas")
        [Console]::Out.WriteLine("  - **Conferência (``close.ps1 -Apply``):** $okN ok, $naN n-a" + $(if ($failR.Count) { ', falhou (não bloqueante): ' + ($failR -join ', ') } else { ', nenhuma falhou' }) + " · ``-Post`` (R24): " + $(if ($r24 -match '\| ok \|') { 'ok' } else { 'falhou' }))
        [Console]::Out.WriteLine("  - **Evidência:** $evid")
        [Console]::Out.WriteLine("  - **Arquivos:** $nfiles no plano — detalhe no inventário de código.")
        [Console]::Out.WriteLine('  - **Decisões fora da especificação:** <do veredito e das respostas de GAP — ou "nenhuma">')
        [Console]::Out.WriteLine("  - **Não exercitado:** " + $(if ($nex) { $nex.Trim() } else { '<do veredito — ou "nada">' }))
        [Console]::Out.WriteLine('```')
        if ($postCode -ne 0 -or $r24 -notmatch '\| ok \|') { exit 1 }
    }
    exit 0
} catch {
    [Console]::Error.WriteLine("C1: erro — $($_.Exception.Message)")
    exit 2
}
