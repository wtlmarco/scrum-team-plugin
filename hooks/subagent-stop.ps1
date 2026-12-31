# SubagentStop — G16 (v3.45): o consumo de cada rodada de subagente vira uma linha em .team-project/usage.jsonl,
# medida no transcript do próprio subagente — a sessão deixa de transcrever números da notificação à mão.
# Por quê: o número da notificação ("subagent_tokens") é o tamanho do contexto na ÚLTIMA chamada ao modelo, não a soma
# do que o subagente processou (medido em 06/10/2026: 49 004 notificados × 273 190 processados; 53 245 × 322 194).
# Uma linha por rodada: a retomada por SendMessage acrescenta chamadas ao mesmo transcript, e a linha seguinte traz só o delta.
# v3.48: rodada do operator também grava o relatório dele (a resposta em texto) na pasta do job — o harness recusa ao subagente.
# Só registra; nunca bloqueia. Qualquer exceção → exit 1 (falha aberta, D5). Cobertura e limites: hooks/COVERAGE.md.

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
. (Join-Path $PSScriptRoot '..\scripts\checks\prices.ps1')   # v3.52.3: usd da rodada pelo preço do modelo
. (Join-Path $PSScriptRoot '..\scripts\checks\clock.ps1')    # v3.81.3: onde a rodada parou

# Transcript do subagente: Get-AgentTranscript (common.ps1, v3.53.1).

# ID de trabalho no texto: Task, Correção, bloco ou História — o primeiro que aparece.
# v3.52.2 (note.md item 15): Q-S<n>[a-z]? (correção do portão) é Task.
function Get-WorkId([string]$Text) {
    # v3.63.0: o portão do sprint (S<n>) e o achado dele (S<n>-F<k>) também são trabalho — antes caíam em n/a · sprint-<n>.
    # v3.67.6: o padrão é o do common.ps1 (WorkIdRe) — História com letras, e ID dentro de caminho ou nome de arquivo não conta.
    $w = Get-TextWorkId $Text
    if ($w) { return $w }
    return $null
}

# Destino do registro (templates/consumption.md §Como gravar, regra 1): bloco fix aberto citado → fixes/B-nnn/;
# sprint aberto → sprints/<n>/; senão o registro fora de sprint. Calculado na hora — sprint ou bloco fechado nunca recebe linha.
function Get-Destination([string]$ProjectDir, [string]$WorkId, [object]$Run) {
    $tp = Join-Path $ProjectDir '.team-project'
    $block = $null
    if ($WorkId -match '^B-\d+$') { $block = $WorkId }
    elseif ($null -ne $Run -and [string]$Run.trilha -eq 'fix') { $block = [string]$Run.id }
    if ($block) {
        $bdir = Join-Path $tp "fixes/$block"
        $verdict = Join-Path $bdir 'verdict.md'
        $closed = (Test-Path -LiteralPath $verdict) -and ([System.IO.File]::ReadAllText($verdict) -match '(?m)^##\s+Fechamento')
        if ((Test-Path -LiteralPath $bdir) -and -not $closed) { return @{ dest = ".team-project/fixes/$block/consumption.md"; sprint = $null } }
    }
    $n = Get-SprintNumber $ProjectDir
    if ($n) {
        $sd = Join-Path $tp "sprints/$n"
        $open = -not (Test-Path -LiteralPath (Join-Path $sd 'retrospective.md'))
        # v3.51.4 (garden item 1): com o sprint run da trilha sprint ativo e o quadro do sprint no disco, o consumption.md do
        # sprint nasce aqui se a Planning não o criou — antes as rodadas do run caíam no registro geral e o kanban.md mostrava 0 rodada.
        if ($open -and (Test-Path -LiteralPath (Join-Path $sd 'sprint-backlog.md')) -and -not (Test-Path -LiteralPath (Join-Path $sd 'consumption.md')) -and $null -ne $Run -and [string]$Run.trilha -eq 'sprint') {
            $null = Invoke-Quiet 'kanban.ps1' @{ Root = $ProjectDir; Init = $true }
        }
        if ($open -and (Test-Path -LiteralPath (Join-Path $sd 'consumption.md'))) {
            return @{ dest = ".team-project/sprints/$n/consumption.md"; sprint = $n }
        }
        return @{ dest = '.team-project/consumption.md'; sprint = $null; note = 'entre-sprints' }
    }
    return @{ dest = '.team-project/consumption.md'; sprint = $null; note = 'pre-sprint' }
}

# Roda um script de conferência no mesmo processo, com a saída fora do harness; devolve o código de saída.
$checks = Join-Path $PSScriptRoot '..\scripts\checks'
function Invoke-Quiet([string]$Script, [hashtable]$ScriptArgs) {
    $prevOut = [Console]::Out; $prevErr = [Console]::Error; $rc = 0
    try {
        [Console]::SetOut([System.IO.TextWriter]::Null); [Console]::SetError([System.IO.TextWriter]::Null)
        $global:LASTEXITCODE = 0
        & (Join-Path $checks $Script) @ScriptArgs *> $null
        $rc = $LASTEXITCODE
    } catch { $rc = 2 } finally { [Console]::SetOut($prevOut); [Console]::SetError($prevErr) }
    return $rc
}

try {
    $hookInput = Read-HookInput
    if ($null -eq $hookInput) { exit 0 }
    $projectDir = Get-ProjectDir $hookInput
    $tp = Join-Path $projectDir '.team-project'
    if (-not (Test-Path -LiteralPath $tp)) { exit 0 }                       # projeto sem o time: silêncio
    $cfg = Get-GuardConfig $projectDir
    if ($cfg.probe) { Write-GuardLog $projectDir 'probe' $hookInput '' ("subagent-stop campos=" + ($hookInput.PSObject.Properties.Name -join ',')) }
    # v3.51 (G20): o agente voltou. v3.52.2 (note.md item 4): com filho vivo no registro (o executor de Task encerra o turno
    # esperando o dev), fica como 'aguardando filho' — o SubagentStop dispara de novo quando ele parar de vez.
    $null = Remove-ActiveAgent $projectDir ([string]$hookInput.agent_type) ([string]$hookInput.agent_id)
    if (-not (Test-GuardEnabled $cfg 'G16')) { exit 0 }

    $agentId = [string]$hookInput.agent_id
    $transcript = Get-AgentTranscript $hookInput
    # v3.81.5 (garden S9: 445 linhas, nenhuma com transcrição): a parada sem tipo de agente não é de papel do time — sem o que medir.
    if (-not $transcript -and -not [string]$hookInput.agent_type) { exit 0 }
    if (-not $transcript) { Write-GuardLog $projectDir 'G16' $hookInput 'consumo' "transcript do subagente não encontrado (agent_id=$agentId) — rodada sem linha em usage.jsonl"; exit 0 }
    if (-not $agentId) { $agentId = ([System.IO.Path]::GetFileNameWithoutExtension($transcript)) -replace '^agent-', '' }

    # Tipo e descrição: do evento, ou do .meta.json gravado pelo harness ao lado do transcript.
    $agentType = [string]$hookInput.agent_type
    $description = ''
    $meta = [System.IO.Path]::ChangeExtension($transcript, '.meta.json')
    if (Test-Path -LiteralPath $meta) {
        try {
            $mj = Get-Content -LiteralPath $meta -Raw -Encoding UTF8 | ConvertFrom-Json
            if (-not $agentType -and $mj.agentType) { $agentType = [string]$mj.agentType }
            if ($mj.description) { $description = [string]$mj.description }
        } catch { }
    }
    $role = if ($agentType) { ($agentType -replace '^.*:', '').ToLowerInvariant() } else { 'n/a' }

    # Rodadas anteriores deste agente: quantas chamadas ao modelo já foram contadas.
    $usagePath = Join-Path $tp 'usage.jsonl'
    $seen = 0; $round = 0
    if (Test-Path -LiteralPath $usagePath) {
        foreach ($line in [System.IO.File]::ReadLines($usagePath)) {
            if ($line.IndexOf($agentId) -lt 0) { continue }
            try { $r = $line | ConvertFrom-Json } catch { continue }
            if ([string]$r.agent_id -eq $agentId) { $seen = [int]$r.calls_total; $round = [int]$r.round }
        }
    }

    # Chamadas ao modelo, deduplicadas por message.id (uma resposta pode ocupar várias linhas do transcript).
    $calls = New-Object System.Collections.ArrayList
    $index = @{}
    $firstPrompt = $null; $roundPrompt = $null; $children = @{}; $lastText = $null; $lastSynthetic = $false
    # v3.67.6: as cópias da transcrição em outras pastas de sessão (o /clear com o agente em voo) vêm antes — o pedido e as
    # chamadas de antes do /clear estão nelas; a chamada repetida nas duas conta uma vez (o índice por message.id abaixo).
    $tLines = foreach ($tf in @(Get-AgentTranscriptChain $transcript $agentId)) { [System.IO.File]::ReadLines($tf) }
    foreach ($line in $tLines) {
        # Subagente que este disparou (o operator de um papel): o resultado do Agent cita o agentId — liga a linha dele ao chamador.
        # v3.52.2 (conferido no transcript real de 2026-10-26): o lançamento assíncrono traz "agentId: <17 hex> (internal ID …)"
        # no texto e "agentId":"<hex>" no toolUseResult — os dois casam; o executor de Task liga assim o dev e o Arquiteto dele.
        if ($line.IndexOf('"tool_result"') -ge 0 -and $line.IndexOf('agentId') -ge 0) {
            foreach ($cm in [regex]::Matches($line, 'agentId:?\\?"?:?\s*\\?"?([a-f0-9]{8,})')) { $children[$cm.Groups[1].Value] = $true }
            continue
        }
        if ($line.IndexOf('"type":"user"') -ge 0 -and $line.IndexOf('"tool_result"') -lt 0) {
            try {
                $u = $line | ConvertFrom-Json
                $c = $u.message.content
                $text = if ($c -is [string]) { $c } else { (@($c) | Where-Object { $_.type -eq 'text' } | ForEach-Object { [string]$_.text }) -join "`n" }
                # v3.52.2 (note.md item 4): o aviso de volta de um filho ("<agent-message from=""<agentId>"">" ou <task-id>) acorda
                # o executor — não é pedido novo: a rodada segue com o item do primeiro prompt.
                $nm = if ($text) { [regex]::Match($text, '(?:<agent-message from="|<task-id>)([a-f0-9]{8,})') } else { $null }
                if ($nm -and $nm.Success -and $children.ContainsKey($nm.Groups[1].Value)) { $text = '' }
                if ($text) {
                    if ($null -eq $firstPrompt) { $firstPrompt = $text }
                    if ($calls.Count -ge $seen -and $null -eq $roundPrompt) { $roundPrompt = $text }
                }
            } catch { }
            continue
        }
        if ($line.IndexOf('"usage"') -lt 0 -or $line.IndexOf('"type":"assistant"') -lt 0) { continue }
        try { $o = $line | ConvertFrom-Json } catch { continue }
        $id = [string]$o.message.id
        if (-not $id -or -not $o.message.usage) { continue }
        $rec = [pscustomobject]@{ model = [string]$o.message.model; u = $o.message.usage; ts = [string]$o.timestamp }
        if ($index.ContainsKey($id)) { $calls[$index[$id]] = $rec } else { $index[$id] = $calls.Count; [void]$calls.Add($rec) }
        # Texto da resposta desta rodada (o relatório do operator é o último texto).
        $txt = (@($o.message.content) | Where-Object { $_.type -eq 'text' } | ForEach-Object { [string]$_.text }) -join "`n"
        if ($txt.Trim() -and $index[$id] -ge $seen) { $lastText = $txt; $lastSynthetic = ([string]$o.message.model -eq '<synthetic>') }
    }
    if ($calls.Count -le $seen) { exit 0 }                                   # nenhuma chamada nova nesta parada

    # v3.51.4: a resposta sintética do harness (limite de uso, erro de API) não é chamada ao modelo — fora do modelo e da soma.
    $in = 0L; $cw = 0L; $cr = 0L; $out = 0L; $peak = 0L; $first = $null; $last = 0L; $models = @{}; $usd = 0.0; $priced = 0
    for ($i = $seen; $i -lt $calls.Count; $i++) {
        if ([string]$calls[$i].model -eq '<synthetic>') { continue }
        $u = $calls[$i].u
        $cu = Get-CallUsd ([string]$calls[$i].model) $u; if ($null -ne $cu) { $usd += $cu; $priced++ }
        $ctx = [int64]$u.input_tokens + [int64]$u.cache_creation_input_tokens + [int64]$u.cache_read_input_tokens
        if ($null -eq $first) { $first = $ctx }
        if ($ctx -gt $peak) { $peak = $ctx }
        $last = $ctx + [int64]$u.output_tokens
        $in += [int64]$u.input_tokens; $cw += [int64]$u.cache_creation_input_tokens; $cr += [int64]$u.cache_read_input_tokens; $out += [int64]$u.output_tokens
        if ($calls[$i].model) { $models[$calls[$i].model] = $true }
    }
    # v3.51.4 (note.md item 13): lacuna acima de 20 min entre duas chamadas é pausa (limite de conta, máquina parada), não
    # trabalho — sai da duração e vai a paused_s. Comando de build/teste cabe no limite de 10 min da ferramenta.
    $start = [datetime]$calls[$seen].ts; $end = [datetime]$calls[$calls.Count - 1].ts
    # v3.81.3 (garden S9): a parada da máquina menor que 20 min também sai da duração, e a linha guarda ONDE cada pausa ficou
    # (gaps) — o quadro soma as rodadas pelo relógio, sem contar a mesma pausa em cada agente aberto (clock.ps1).
    $times = @(for ($i = $seen; $i -lt $calls.Count; $i++) { try { ConvertTo-ClockEpoch ([datetime]$calls[$i].ts) } catch { } })
    $long = $false; for ($i = 1; $i -lt $times.Count; $i++) { if ($times[$i] - $times[$i - 1] -ge 60) { $long = $true; break } }
    $off = if ($long) { Get-MachineOff $times[0] $times[$times.Count - 1] } else { @() }
    $gapList = Get-ClockGaps $times $off
    $paused = 0; foreach ($g in $gapList) { $paused += [int]($g[1] - $g[0]) }
    $duration = [int]([Math]::Max(0, ($end - $start).TotalSeconds - $paused))

    # Trabalho: o ID do prompt da rodada (retomada) ou do primeiro prompt; senão o escopo ativo do dev; senão n/a.
    $work = $null
    if ($roundPrompt) { $work = Get-WorkId $roundPrompt }
    if (-not $work -and $firstPrompt) { $work = Get-WorkId $firstPrompt }
    if (-not $work) { $at = Get-Marker $projectDir '.active-task'; if ($null -ne $at -and $at.id) { $work = [string]$at.id } }
    # v3.51.4 (garden item 8): todas as Tasks citadas no prompt da rodada — o plano por História (regra 25) cobre várias, e o
    # kanban.ps1 rateia a rodada entre elas em vez de pôr tudo na primeira. v3.53: ID dentro de caminho (plan/T-048-x.md,
    # handoff/T-049-ficha.md) não é trabalho da rodada — o plano por Task cita o plano da dependência, e a rodada da T-049
    # ia meio a meio com a T-048, falseando a medida do piloto da ficha.
    $src = if ($roundPrompt) { $roundPrompt } else { [string]$firstPrompt }
    # v3.67.6 (sprint 8 do garden): sem o corte em 12 — o plano dos itens sem História citava 13 Tasks e a 13ª (T-116), que
    # teve o plano escrito na rodada, ficou sem custo nenhum. ID em nome de arquivo (T-108-texto.md) segue fora, como em caminho.
    $works = @([regex]::Matches($src, '(?<![\w/\\.-])(Q-S\d+[a-z]?|T-\d+[a-z]?)(?![\w]|-[a-z]|\.\w)') | ForEach-Object { $_.Value } | Select-Object -Unique)
    # v3.53.1 (plugin-report do sprint 4 do garden, item 17): o dev e o executor trabalham UMA Task por instância (dispatch.ps1,
    # .active-task) — outra Task citada no prompt é referência (roteiro ou script reaproveitado), não trabalho; rateada, a Task
    # citada recebia metade do custo (21,4 mi de construção da Task B na coluna Verificação da Task A).
    if ($role -in 'developer', 'task-runner' -and $work -match '^(T-\d+[a-z]?|Q-S\d+[a-z]?)$') { $works = @($work) }
    $run = Get-Marker $projectDir '.active-run'
    $dst = Get-Destination $projectDir $work $run
    # v3.51.4 (note.md itens 2 e 11, garden item 26): o subagente parou no limite de uso da conta — sinal legível para a retomada.
    $limitText = if ($lastSynthetic -and $lastText -match $script:LimitRe) { $lastText } else { Get-LimitFromTranscript $transcript }
    if ($limitText) { Set-LimitMarker $projectDir $limitText $role $(if ($work) { $work } else { '' }); Write-GuardLog $projectDir 'G16' $hookInput 'limite' "rodada do $role parou no limite de uso da conta: $(($limitText -replace '\s+', ' ').Trim())" }

    # v3.48 (R28): o harness recusa ao subagente gravar relatório ("Subagents should return findings as text"). O operator
    # devolve o relatório como texto, e este hook o grava na pasta do job citada na resposta (ou no pedido) — report.md, ou
    # report-<agent>-r<rodada>.md se já houver um. Resposta que já cita um report*.md existente: o operator gravou, nada a fazer.
    $reportRel = ''
    if ($role -eq 'operator' -and $lastText) {
        $jobRe = '\.team-project[\\/]operator[\\/](\d+|pre-sprint|B-\d+)[\\/]([\w.-]+)'
        $own = [regex]::Match($lastText, '(\.team-project[\\/]operator[\\/][^\s`''"()]+?[\\/]report[\w.-]*\.md)')
        if (-not ($own.Success -and (Test-Path -LiteralPath (Join-Path $projectDir $own.Groups[1].Value)))) {
            $jm = $null
            foreach ($src in @($lastText, $roundPrompt, $firstPrompt)) { if ($src) { $mm = [regex]::Match($src, $jobRe); if ($mm.Success) { $jm = $mm; break } } }
            # v3.51.4 (garden item 24): sem pasta citada (o dev chamou o operator para o verify full), o relatório vai a uma
            # pasta da própria Task — operator/<n>/<T-ID>-<agente>/ — e o R28 do close.ps1 o acha pela pasta da Task.
            if (-not $jm -and $work -match '^(T-\d+|Q-S\d+)' -and $dst.sprint) {
                $jm = [regex]::Match(".team-project/operator/$($dst.sprint)/$work-$($agentId.Substring(0, [Math]::Min(8, $agentId.Length)))", $jobRe)
            }
            # v3.52.1 (garden item 24): o mesmo no bloco de fix — operator/B-<nnn>/<F-ID>-<agente>/ (a pasta que o C4 e o R28 olham).
            if (-not $jm -and $work -match '^F-\d+' -and [string]$dst.dest -match 'fixes/(B-\d+)/') {
                $jm = [regex]::Match(".team-project/operator/$($Matches[1])/$work-$($agentId.Substring(0, [Math]::Min(8, $agentId.Length)))", $jobRe)
            }
            if ($jm -and $jm.Success) {
                $jobRel = ".team-project/operator/$($jm.Groups[1].Value)/$($jm.Groups[2].Value)"
                $jobDir = Join-Path $projectDir $jobRel
                New-Item -ItemType Directory -Force $jobDir | Out-Null
                $name = if (Test-Path -LiteralPath (Join-Path $jobDir 'report.md')) { "report-$($agentId.Substring(0, [Math]::Min(8, $agentId.Length)))-r$($round + 1).md" } else { 'report.md' }
                $head = "<!-- G16: resposta do operator (agent_id $agentId, rodada $($round + 1), $(Get-Date -Format 'yyyy-MM-dd HH:mm')) — gravada pelo hook; o operator devolve o relatório como texto (R28) -->"
                [System.IO.File]::WriteAllText((Join-Path $jobDir $name), $head + "`n`n" + $lastText.Trim() + "`n", (New-Object System.Text.UTF8Encoding($false)))
                $reportRel = "$jobRel/$name"
            } else {
                Write-GuardLog $projectDir 'G16' $hookInput 'report' "resposta do operator sem pasta de job citada (agent_id=$agentId) — relatório não gravado; quem chamou cola o texto em Execução delegada"
            }
        }
    }

    $row = [ordered]@{
        ts            = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss')
        agent_id      = $agentId
        role          = $role
        agent_type    = $agentType
        description   = $description
        round         = $round + 1
        work          = if ($work) { $work } else { 'n/a' }
        works         = $works
        gate_round    = $(if ($work -match '^S(\d+)(-F\d+)?$') { $gp = Join-Path $projectDir ".team-project/sprints/$($Matches[1])/gate.json"; if (Test-Path -LiteralPath $gp) { try { [int](Get-Content -LiteralPath $gp -Raw -Encoding UTF8 | ConvertFrom-Json).round } catch { 0 } } else { 0 } } else { 0 })   # v3.63.0
        model         = (@($models.Keys) -join ',')
        start         = $start.ToString('yyyy-MM-ddTHH:mm:ss')
        duration_s    = $duration
        paused_s      = $paused
        gaps          = (Format-ClockGaps $gapList ([Math]::Floor((ConvertTo-ClockEpoch $start))))   # v3.81.3
        calls         = $calls.Count - $seen
        calls_total   = $calls.Count
        input         = $in
        cache_write   = $cw
        cache_read    = $cr
        output        = $out
        processed     = $in + $cw + $cr + $out
        # v3.52.3 (note.md item 9): custo pelo preço do modelo (scripts/checks/prices.ps1); $null se nenhuma chamada tem preço.
        usd           = if ($priced) { [Math]::Round($usd, 4) } else { $null }
        first_context = $first
        peak_context  = $peak
        final_context = $last
        children      = @($children.Keys | Where-Object { $_ -ne $agentId })
        run           = if ($null -ne $run) { "$([string]$run.trilha) $([string]$run.id)" } else { '' }
        dest          = $dst.dest
        dest_note     = [string]$dst.note
        report        = $reportRel
        # v3.49: o transcript da sessão que disparou — o consumption.ps1 -Session mede a sessão principal por ele, no close.
        session_transcript = [string]$hookInput.transcript_path
        # v3.53.1 (plugin-report, item 14): a versão do plugin na rodada — a fronteira de uma atualização no meio do run.
        plugin        = Get-PluginVersion
    }
    # v3.57.3 (plugin-report do sprint 5 do garden, §4 item 15; decisão do stakeholder de 10/11): o operator sabe quem o chamou
    # pela linha "Chamador: <papel> <ID>" do pedido, que a G7 confere ao disparar — 27 % das instâncias ficavam com "?" quando o
    # pai não tinha linha medida (a sessão principal) ou o resultado do Agent não trazia o agentId.
    if ($role -eq 'operator' -and $firstPrompt) {
        $cm2 = [regex]::Match([string]$firstPrompt, '(?im)^[ \t>*_-]*Chamador:\**[ \t]*(\S+)')
        if ($cm2.Success) { $ck = Get-CallerToken $cm2.Groups[1].Value; if ($ck) { $row.caller = $ck } }
    }
    # v3.59.1: a rodada que encerrou com "ESPERANDO <comando>" (developer.md, passo 6) não terminou o trabalho — o agente volta
    # sozinho com o fim do comando. O registro de agentes (Get-LiveAgents) mantém o pai "aguardando filho" vivo nesse caso.
    if ($lastText -and $lastText -match '^\s*[*_`>]*\s*ESPERANDO\b') { $row | Add-Member -NotePropertyName waiting -NotePropertyValue $true }
    $json = $row | ConvertTo-Json -Compress
    [System.IO.File]::AppendAllText($usagePath, $json + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))

    # v3.51.4 (garden item 10): a rodada de um filho (o operator chamado por este papel) fica no registro do PAI — o filho
    # termina antes e era gravado com o destino daquele instante (o arquivo do sprint ainda não existia). Linha do filho com
    # outro destino é regravada com o destino do pai, e os dois registros se refazem.
    $kids = @($row.children)
    $redo = @()
    if ($kids.Count) {
        $lines = [System.IO.File]::ReadAllLines($usagePath, (New-Object System.Text.UTF8Encoding($false)))
        $changed = $false
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if (-not $lines[$i].Trim()) { continue }
            try { $r = $lines[$i] | ConvertFrom-Json } catch { continue }
            if ($kids -notcontains [string]$r.agent_id -or [string]$r.dest -eq $dst.dest) { continue }
            $redo += [string]$r.dest; $r.dest = $dst.dest
            if ($r.PSObject.Properties['dest_note']) { $r.dest_note = [string]$dst.note }
            $lines[$i] = $r | ConvertTo-Json -Compress; $changed = $true
        }
        if ($changed) { [System.IO.File]::WriteAllLines($usagePath, $lines, (New-Object System.Text.UTF8Encoding($false))) }
    }

    # v3.49: o registro do destino se atualiza aqui, sem depender de a sessão lembrar de rodar o consumption.ps1 (no piloto,
    # 33 chamadas da sessão a ~400 mil tokens cada). Roda no mesmo processo, com a saída fora do harness; falha vira linha G16.
    foreach ($old in @($redo | Select-Object -Unique)) { if (Test-Path -LiteralPath (Join-Path $projectDir $old)) { $null = Invoke-Quiet 'consumption.ps1' @{ Root = $projectDir; File = $old } } }
    # v3.51.2: o consumption.md do bloco de fix nasce aqui, na primeira rodada do bloco — antes dependia de a sessão lembrar.
    $blk = [regex]::Match($dst.dest, 'fixes/(B-\d+)/')
    if ($blk.Success -and -not (Test-Path -LiteralPath (Join-Path $projectDir $dst.dest))) { $null = Invoke-Quiet 'kanban.ps1' @{ Root = $projectDir; Block = $blk.Groups[1].Value; Init = $true } }

    if ((Test-Path -LiteralPath (Join-Path $checks 'consumption.ps1')) -and (Test-Path -LiteralPath (Join-Path $projectDir $dst.dest))) {
        $rc = Invoke-Quiet 'consumption.ps1' @{ Root = $projectDir; File = $dst.dest }
        if ($rc -ne 0) { Write-GuardLog $projectDir 'G16' $hookInput 'consumo' "consumption.ps1 saiu com $rc ao gravar $($dst.dest) — rode-o à mão antes do close" }
    }
    # v3.51.2: o kanban.md (sprint ou bloco) mostra a rodada na hora — papel, modelo, tokens e tempo.
    if ($blk.Success) { $kargs = @{ Root = $projectDir; Block = $blk.Groups[1].Value } } elseif ($dst.sprint) { $kargs = @{ Root = $projectDir } } else { $kargs = $null }
    if ($kargs) {
        $rc = Invoke-Quiet 'kanban.ps1' $kargs
        if ($rc -ne 0) { Write-GuardLog $projectDir 'G16' $hookInput 'kanban' "kanban.ps1 saiu com $rc — rode-o à mão: scripts/checks/kanban.ps1 $(if ($kargs.Block) { '-Block ' + $kargs.Block })" }
    }
    exit 0
} catch {
    try { Write-GuardLog $projectDir 'erro' $hookInput 'subagent-stop.ps1' $_.Exception.Message } catch { }
    exit 1
}
