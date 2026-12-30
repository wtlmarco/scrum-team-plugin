# Tempo e pausa das rodadas pelo relógio (v3.81.3, garden S9: a Q-S9 mostrava 527 min de construção e 987 de pausa em 13 h de
# relógio). Biblioteca: a G16 (hooks/subagent-stop.ps1), o kanban.ps1 e o team-view.ps1 a carregam. Só funções, sem saída.
#   - Get-ClockGaps: as pausas de uma rodada — a lacuna acima de 20 min entre duas chamadas ao modelo e, na lacuna menor, só o
#     trecho em que o Windows registrou a máquina parada (Get-MachineOff).
#   - Get-RowGaps: as pausas de cada linha do usage.jsonl. A linha nova traz o campo "gaps"; a antiga é medida uma vez, pela
#     transcrição do agente, e guardada em .team-project/usage-gaps.jsonl.
#   - Measure-Clock: soma um conjunto de rodadas contando cada instante UMA vez: o executor que espera o dev não soma de novo o
#     tempo do dev, e só é pausa o instante em que nenhuma rodada do conjunto trabalhava.
# Formato de "gaps": "<segundos desde o início>+<segundos parados>", separados por ";" ("412+14040;15000+900"); "" = sem pausa.

function ConvertTo-ClockEpoch([datetime]$D) { return [double]([DateTimeOffset]$D).ToUnixTimeMilliseconds() / 1000 }   # hora sem fuso = hora local
function ConvertFrom-ClockEpoch([double]$E) { return [DateTimeOffset]::FromUnixTimeMilliseconds([int64]($E * 1000)).LocalDateTime }

# Trechos em que a máquina ficou parada entre $From e $To (epoch): suspensão (42 → 107) e espera moderna com a rede desligada
# (172 com estado diferente de 0 → 172 com 0, ou 507). A espera só com a tela apagada (506 sem o 172) não conta: os agentes seguem
# trabalhando nela. Sem o log (outro sistema, log girado): lista vazia. $env:TEAM_MACHINE_OFF_FILE ("início,fim" por linha) é
# dos testes.
function Get-MachineOff([double]$From, [double]$To) {
    $out = New-Object System.Collections.ArrayList
    if ($env:TEAM_MACHINE_OFF_FILE) {
        if (Test-Path -LiteralPath $env:TEAM_MACHINE_OFF_FILE) {
            foreach ($l in [System.IO.File]::ReadAllLines($env:TEAM_MACHINE_OFF_FILE)) {
                $p = $l -split ','; if ($p.Count -ne 2) { continue }
                [void]$out.Add([double[]]@((ConvertTo-ClockEpoch ([datetime]$p[0])), (ConvertTo-ClockEpoch ([datetime]$p[1]))))
            }
        }
        return , $out
    }
    try {
        # 12 h de folga: a parada pode ter começado antes da rodada.
        $evs = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 42, 107, 172, 507; StartTime = (ConvertFrom-ClockEpoch ($From - 43200)); EndTime = (ConvertFrom-ClockEpoch ($To + 60)) } -ErrorAction Stop | Sort-Object TimeCreated, RecordId)
        $a = $null
        foreach ($e in $evs) {
            $stop = $e.Id -eq 42 -or ($e.Id -eq 172 -and [string]$e.Properties[0].Value -ne '0')
            $t = ConvertTo-ClockEpoch $e.TimeCreated
            if ($stop) { if ($null -eq $a) { $a = $t } } elseif ($null -ne $a) { [void]$out.Add([double[]]@($a, $t)); $a = $null }
        }
    } catch { }
    return , $out
}

# As pausas entre chamadas ($Times em epoch, em ordem). A chamada feita com a "máquina parada" prova que ela não estava: só o
# trecho sem chamada conta.
function Get-ClockGaps($Times, $Off) {
    $out = New-Object System.Collections.ArrayList
    for ($i = 1; $i -lt $Times.Count; $i++) {
        $a = [double]$Times[$i - 1]; $b = [double]$Times[$i]
        if ($b - $a -gt 1200) { [void]$out.Add([double[]]@($a, $b)); continue }
        if ($b - $a -lt 60) { continue }
        foreach ($o in $Off) {
            $s = [Math]::Max($a, $o[0]); $e = [Math]::Min($b, $o[1])
            if ($e - $s -ge 60) { [void]$out.Add([double[]]@($s, $e)) }
        }
    }
    return , $out
}
function Format-ClockGaps($Gaps, [double]$Start) {
    return (@($Gaps | ForEach-Object { '{0}+{1}' -f [int64][Math]::Max(0, [Math]::Floor($_[0] - $Start)), [int64][Math]::Round($_[1] - $_[0]) }) -join ';')
}

# Preenche em cada linha: _ix (posição), _s e _e (epoch; $null sem início legível) e _gaps (lista de trechos parados). $BudgetSec limita a
# medição das linhas antigas numa chamada (a G16 roda dentro do prazo do hook); o que não couber fica para a próxima.
function Set-RowGaps($Rows, [string]$Tp, [double]$BudgetSec = 8) {
    $utf = New-Object System.Text.UTF8Encoding($false)
    $cachePath = Join-Path $Tp 'usage-gaps.jsonl'; $cache = $null; $pend = @(); $ix = 0
    foreach ($r in $Rows) {
        $s = $null; try { if ($r.start) { $s = ConvertTo-ClockEpoch ([datetime][string]$r.start) } } catch { }
        $e = if ($null -ne $s) { $s + [double]$r.duration_s + [double]$r.paused_s } else { $null }
        $txt = $null
        if ($r.PSObject.Properties['gaps']) { $txt = [string]$r.gaps }
        elseif ($null -ne $s -and $r.agent_id) {
            if ($null -eq $cache) {
                $cache = @{}
                if (Test-Path -LiteralPath $cachePath) { foreach ($l in [System.IO.File]::ReadAllLines($cachePath, $utf)) { try { $o = $l | ConvertFrom-Json; $cache[[string]$o.key] = [string]$o.gaps } catch { } } }
            }
            $key = "$($r.agent_id)#$($r.round)"
            if ($cache.ContainsKey($key)) { $txt = $cache[$key] } else { $pend += [pscustomobject]@{ R = $r; Key = $key; S = $s; E = $e } }
        }
        $r | Add-Member -NotePropertyName _ix -NotePropertyValue ($ix++) -Force
        $r | Add-Member -NotePropertyName _s -NotePropertyValue $s -Force
        $r | Add-Member -NotePropertyName _e -NotePropertyValue $e -Force
        $r | Add-Member -NotePropertyName _gaps -NotePropertyValue $txt -Force
    }
    if ($pend.Count) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew(); $new = New-Object System.Collections.ArrayList; $files = $null
        $off = Get-MachineOff (($pend | Measure-Object S -Minimum).Minimum) (($pend | Measure-Object E -Maximum).Maximum)
        foreach ($p in $pend) {
            $txt = $null
            $hit = [double]$p.R.paused_s -gt 0
            if (-not $hit) { foreach ($o in $off) { if ([Math]::Min($p.E, $o[1]) - [Math]::Max($p.S, $o[0]) -ge 60) { $hit = $true; break } } }
            if (-not $hit) { $txt = '' }
            else {
                if ($sw.Elapsed.TotalSeconds -gt $BudgetSec) { continue }
                if ($null -eq $files) {
                    # As transcrições de cada agente em todas as pastas de sessão do projeto (o /clear deixa cópias).
                    $files = @{}
                    foreach ($d in @($pend | ForEach-Object { [string]$_.R.session_transcript } | Where-Object { $_ } | ForEach-Object { Split-Path $_ } | Select-Object -Unique)) {
                        foreach ($f in @(Get-ChildItem -Path (Join-Path $d '*\subagents\agent-*.jsonl') -File -ErrorAction SilentlyContinue)) { $files[$f.BaseName.Substring(6)] = @($files[$f.BaseName.Substring(6)]) + $f.FullName }
                    }
                }
                $ts = @()
                foreach ($f in @($files[[string]$p.R.agent_id] | Where-Object { $_ })) {
                    try {
                        foreach ($l in [System.IO.File]::ReadLines($f)) {
                            if ($l.IndexOf('"usage"') -lt 0 -or $l.IndexOf('"type":"assistant"') -lt 0) { continue }
                            $m = [regex]::Match($l, '"timestamp":"([^"]+)"'); if (-not $m.Success) { continue }
                            $t = ConvertTo-ClockEpoch ([datetime]$m.Groups[1].Value)
                            if ($t -ge $p.S - 1 -and $t -le $p.E + 2) { $ts += $t }
                        }
                    } catch { }
                }
                if ($ts.Count) { $txt = Format-ClockGaps (Get-ClockGaps @($ts | Sort-Object) $off) $p.S }
            }
            if ($null -ne $txt) { $p.R._gaps = $txt; [void]$new.Add((([ordered]@{ key = $p.Key; gaps = $txt }) | ConvertTo-Json -Compress)) }
        }
        if ($new.Count) { try { [System.IO.File]::AppendAllText($cachePath, (($new -join "`n") + "`n"), $utf) } catch { } }
    }
    foreach ($r in $Rows) {
        $g = New-Object System.Collections.ArrayList
        if ($null -ne $r._s) {
            if ($null -ne $r._gaps) { foreach ($m in [regex]::Matches([string]$r._gaps, '(\d+)\+(\d+)')) { $a = $r._s + [double]$m.Groups[1].Value; [void]$g.Add([double[]]@($a, [Math]::Min($r._e, $a + [double]$m.Groups[2].Value))) } }
            elseif ([double]$r.paused_s -gt 0) { [void]$g.Add([double[]]@(($r._e - [double]$r.paused_s), $r._e)) }   # sem a transcrição não se sabe onde: no fim da rodada
        }
        $r._gaps = $g
    }
}

# $Items: @{ R = linha com Set-RowGaps; W = @{ <fase> = <parte da rodada> } } — a parte é 1/k na rodada que cita k itens.
# Cada instante vai a UMA rodada: a de quem produz antes da de quem conduz (executor, watcher); depois a de maior parte e a que
# começou por último. Devolve @{ Work = @{ fase = segundos }; Total; Pause }.
function Measure-Clock($Items) {
    $res = @{ Work = @{}; Total = 0.0; Pause = 0.0 }
    $ev = New-Object System.Collections.ArrayList; $info = @{}; $i = 0
    foreach ($it in $Items) {
        $r = $it.R; $i++
        $sum = 0.0; foreach ($v in $it.W.Values) { $sum += [double]$v }
        if ($null -eq $r._s) {
            foreach ($k in $it.W.Keys) { $res.Work[$k] = [double]$res.Work[$k] + [double]$r.duration_s * $it.W[$k] }
            $res.Total += [double]$r.duration_s * $sum; $res.Pause += [double]$r.paused_s * $sum; continue
        }
        if ($r._e -le $r._s) { continue }   # rodada de uma chamada só: sem duração
        $lead = if ([string]$r.role -in 'task-runner', 'watcher', 'vigia') { 0 } else { 1 }
        $info[$i] = @{ W = $it.W; Sum = $sum; Lead = $lead; S = $r._s }
        [void]$ev.Add([pscustomobject]@{ T = $r._s; I = $i; O = 1; K = 'a' }); [void]$ev.Add([pscustomobject]@{ T = $r._e; I = $i; O = 0; K = '' })
        foreach ($g in $r._gaps) {
            if ($g[1] -le $g[0] -or $g[0] -ge $r._e) { continue }
            [void]$ev.Add([pscustomobject]@{ T = $g[0]; I = $i; O = 2; K = 'p' })
            if ($g[1] -lt $r._e) { [void]$ev.Add([pscustomobject]@{ T = $g[1]; I = $i; O = 1; K = 'a' }) }
        }
    }
    $state = @{}; $prev = $null
    foreach ($e in @($ev | Sort-Object T, O)) {
        if ($null -ne $prev -and $e.T -gt $prev -and $state.Count) {
            $dt = $e.T - $prev; $best = $null; $pw = 0.0
            foreach ($id in $state.Keys) {
                $x = $info[$id]
                if ($state[$id] -eq 'p') { if ($x.Sum -gt $pw) { $pw = $x.Sum }; continue }
                if ($null -eq $best -or $x.Lead -gt $best.Lead -or ($x.Lead -eq $best.Lead -and ($x.Sum -gt $best.Sum -or ($x.Sum -eq $best.Sum -and $x.S -gt $best.S)))) { $best = $x }
            }
            if ($best) { foreach ($k in $best.W.Keys) { $res.Work[$k] = [double]$res.Work[$k] + $dt * $best.W[$k] }; $res.Total += $dt * $best.Sum }
            else { $res.Pause += $dt * $pw }
        }
        if ($e.K) { $state[$e.I] = $e.K } else { $state.Remove($e.I) }
        $prev = $e.T
    }
    return $res
}
