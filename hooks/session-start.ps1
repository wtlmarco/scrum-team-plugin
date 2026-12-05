# SessionStart — G13: autoteste de uma linha (estado do guards.json, guardas ativas e desativadas). Nunca bloqueia.
# v3.52.2 (note.md item 3): startup/resume move o .active-agents para .interrupted e avisa a RETOMADA do run.
# v3.53.1: menos o agente cujo processo hospedeiro segue vivo (outra sessão aberta no mesmo projeto) — esse fica.
# v3.53.2: põe no contexto da sessão a forma da conversa com o stakeholder (R22: toda pergunta em formulário).

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

try {
    $hookInput = Read-HookInput
    $projectDir = Get-ProjectDir $hookInput
    if (-not (Test-Path -LiteralPath (Join-Path $projectDir '.team-project'))) { exit 0 }   # projeto sem o time: silêncio
    $cfg = Get-GuardConfig $projectDir

    # v3.52.2 (note.md item 3, C2): processo novo (source startup ou resume) — todo subagente da sessão anterior morreu com o
    # processo dela. O registro do .active-agents vai a .team-project/.interrupted (lido e apagado pelo run.ps1 next) e sai do
    # .active-agents; com run ativo, a sessão recebe a RETOMADA. clear/compact: o processo é o mesmo, nada muda. Não é a G13.
    $resume = ''
    $src = if ($hookInput) { [string]$hookInput.source } else { '' }
    if ($src -in @('startup', 'resume')) {
        $all = @(Get-ActiveAgents $projectDir)
        # v3.53.1 (plugin-report do sprint 4 do garden, item 3): processo novo não quer dizer que o anterior morreu — com outra
        # sessão do Claude Code aberta no mesmo projeto (extensão do VS Code, sessão aberta para atualizar o plugin), os agentes
        # dela seguem vivos. Agente com o processo hospedeiro vivo fica no .active-agents e a sessão é avisada para não redisparar.
        $live = @($all | Where-Object { (Test-AgentHostAlive $_) -eq $true })
        $ags = @($all | Where-Object { (Test-AgentHostAlive $_) -ne $true })
        if ($live.Count) {
            foreach ($g in @($live | Group-Object { if ($_.work) { $_.work } else { $_.type } })) {
                $a = @($g.Group | Sort-Object { [string]$_.at } -Descending)[0]
                $resume += " AGENTE VIVO EM OUTRA SESSÃO: $(if ($a.work) { $a.work } else { '(sem item)' }) ($(([string]$a.type) -replace '^.*:', ''), processo $($a.host_pid), última ação $(if ($a.last) { $a.last } else { 'disparado' })) — não redispare; o run.ps1 next espera a volta dele."
            }
        }
        if ($ags.Count) {
            $ip = Join-Path $projectDir '.team-project/.interrupted'
            $prev = @()
            if (Test-Path -LiteralPath $ip) { try { $prev = @((Get-Content -LiteralPath $ip -Raw -Encoding UTF8 | ConvertFrom-Json) | ForEach-Object { $_ }) } catch { $prev = @() } }
            # v3.52.3 (note.md item 9): o transcript de cada agente vai junto — cortado pelo limite, ele nunca recebe SubagentStop,
            # e o run.ps1 next roda a G16 por ele (<pasta dos transcripts>/<sessão>/subagents/agent-<id>.jsonl).
            $tdir = if ($hookInput -and $hookInput.transcript_path) { Split-Path ([string]$hookInput.transcript_path) } else { '' }
            $recs = @($ags | ForEach-Object {
                $aid = if ($_.PSObject.Properties['agent_id']) { [string]$_.agent_id } else { '' }
                $ses = [string]$_.session
                $atr = if ($tdir -and $aid -and $ses) { Join-Path $tdir "$ses/subagents/agent-$aid.jsonl" } else { '' }
                [pscustomobject][ordered]@{ type = [string]$_.type; work = [string]$_.work; parent = [string]$_.parent; desde = [string]$_.desde; last = [string]$_.last; at = [string]$_.at; session = $ses
                    agent_id = $aid; transcript = $(if ($atr -and (Test-Path -LiteralPath $atr)) { $atr } else { '' }); session_transcript = $(if ($tdir -and $ses) { Join-Path $tdir "$ses.jsonl" } else { '' }) } })
            [System.IO.File]::WriteAllText($ip, (ConvertTo-Json -InputObject @($prev + $recs) -Depth 3 -Compress), (New-Object System.Text.UTF8Encoding($false)))
            Set-ActiveAgents $projectDir $live                    # só os vivos ficam; sem eles, apaga e regrava o "## Agora"
            $run0 = Get-Marker $projectDir '.active-run'
            if ($null -ne $run0 -and [string]$run0.trilha -in @('sprint', 'fix')) {
                $cmd0 = if ([string]$run0.trilha -eq 'sprint') { '/sm sprint run' } else { '/sm fix run' }
                # Uma frase por item: o agente com a ação mais recente dele (o que de fato trabalhava — o filho, não o executor).
                foreach ($g in @($recs | Group-Object { if ($_.work) { $_.work } else { $_.type } })) {
                    $a = @($g.Group | Sort-Object { [string]$_.at } -Descending)[0]
                    $at = [string]$(if ($a.at) { $a.at } else { $a.desde }); if ($at.Length -gt 16) { $at = $at.Substring(0, 16) }
                    $last = [string]$a.last; if (-not $last) { $last = 'disparado' }
                    $resume += " RETOMADA: a sessão anterior caiu com $(if ($a.work) { $a.work } else { '(sem item)' }) em andamento ($(([string]$a.type) -replace '^.*:', ''), última ação $last às $at)."
                }
                $resume += " Rode $cmd0 — o run.ps1 next diz de onde retomar."
            }
        }
    }
    # v3.53.2 (R22, pedido do stakeholder em 2026-11-01): a forma da conversa vai no contexto de toda sessão — a pergunta já
    # nasce como formulário, sem a volta a mais que uma guarda no Stop custaria. Não é guarda: sai mesmo com a G13 desligada.
    $talk = " Conversa com o stakeholder (R22): toda pergunta a ele — decisão, dado, confirmação ou próximo passo — sai já como formulário AskUserQuestion, na mesma resposta; nunca uma pergunta em texto para ele responder depois. Linguagem simples (termo técnico só se indispensável, e explicado), rótulos curtos, a opção recomendada primeiro e 'Pedir mais contexto' por último; para escrever a própria resposta ele usa o campo 'Outro' que o formulário já traz. Se ele pedir mais contexto: explique em texto curto e repita o formulário na mesma resposta. Decidida a pergunta, a linha dela sai da §7 do README na mesma resposta (R34) — pendência respondida que fica lá vira pergunta repetida na sessão seguinte. Durante o sprint run, formulário só quando o run.ps1 manda levar ao stakeholder (G24, R25 c); o resto se decide pelo roteiro. Fora do run (v3.66.0, R36), o impasse se declara no impasse.ps1 raise: a matriz (roles/scrum-master/process/impasse-matrix.md) diz quem resolve — técnica, desenho, regra de produto, prova, ordem do trabalho, passo do roteiro e registro ficam no time; só o tipo que sobe grava a rota do formulário, e o já decidido não se pergunta de novo."
    if (-not (Test-GuardEnabled $cfg 'G13')) { [Console]::Out.Write(($talk + $resume).Trim()); exit 0 }

    $all = 'G1', 'G2', 'G3', 'G4', 'G5', 'G6', 'G7', 'G8', 'G9', 'G11', 'G14', 'G15', 'G16', 'G17', 'G18', 'G19', 'G20', 'G21', 'G22', 'G23', 'G24', 'G25', 'G26'   # v3.65.0 (A2-11): a G25 se desliga e não aparecia na linha · v3.66.0: G26
    $on= @($all | Where-Object { Test-GuardEnabled $cfg $_ })
    $off = @($all | Where-Object { -not (Test-GuardEnabled $cfg $_) })
    # v3.66.2 (item F): a linha vai em toda sessão — as ativas viram contagem; as desativadas seguem pelo nome (são a exceção).
    $line = "Guardas do time (hooks/COVERAGE.md): $($on.Count) de $($all.Count) ativas" +
            $(if ($off.Count) { "; desativadas " + ($off -join ', ') } else { '' }) +
            "; guards.json " + $cfg.state + $(if ($cfg.probe) { '; sonda ligada' } else { '' }) + '.'
    if ($cfg.state -eq 'invalido') { $line += ' guards.json inválido: valem os padrões — corrija ou recrie a partir do modelo.' }
    # v3.47: modelo por papel (.team-project/models.json) — uma linha só quando o arquivo existe.
    $mc = Get-ModelsConfig $projectDir
    if ($mc.State -eq 'ok') {
        $line += " Modelos por papel (models.json): " + $(if ($mc.Models.Count) { (($mc.Models.Keys | Sort-Object | ForEach-Object { "$_=$($mc.Models[$_])" }) -join ', ') } else { 'nenhum configurado' }) + '.'
        if ($mc.Executor) { $line += " Perfil executor ligado: o Arquiteto implementa o plano (sprint-run.md passo 3)." }
        if ($mc.Problems.Count) { $line += ' models.json ignora: ' + ($mc.Problems -join '; ') + '.' }
    } elseif ($mc.State -eq 'invalido') { $line += ' models.json ilegível: valem os modelos dos agentes — corrija o JSON.' }
    # v3.47 (M3): modo benchmark ligado em guards.json → uma linha de aviso.
    if ($null -ne $cfg.bench) { $line += " Modo benchmark ligado (guards.json → bench): AskUserQuestion é respondido pelo dossiê. Se a ferramenta AskUserQuestion não existir nesta sessão (claude -p), NÃO pare nem trate a pergunta como premissa sua: para cada formulário ao stakeholder rode powershell -NoProfile -File `"$env:CLAUDE_PLUGIN_ROOT/scripts/checks/bench-answer.ps1`" -Question `"<pergunta>`" -Header `"<cabeçalho>`" -Options `"<rótulo 1>|<rótulo 2>|…`" e siga a resposta como decisão do stakeholder" + $(if ($cfg.bench.foreground -eq $true) { '; agentes em primeiro plano' } else { '' }) + '.' }
    # v3.51 (proposta b): run que não terminou é RETOMADO, não só avisado — a sessão que reabre segue a fila pelo marcador.
    $runPath = Join-Path $projectDir '.team-project/.active-run'
    $run = Get-Marker $projectDir '.active-run'
    if ($null -ne $run -and [string]$run.trilha -in @('sprint', 'fix')) {
        $cmd = if ([string]$run.trilha -eq 'sprint') { '/sm sprint run' } else { '/sm fix run' }
        # v3.67.12: o como retomar sai do run.ps1 next (as regras do laço, uma vez por sessão); aqui, só o fato e a regra do outro comando.
        $line += " Retomada: o $([string]$run.trilha) run $([string]$run.id) estava em andamento (desde $([string]$run.desde)). Pedido desta sessão = $cmd (ou 'continue'): retome sem esperar o stakeholder, pelo run.ps1 next$(if ([string]$run.trilha -eq 'sprint') { ' (ele imprime as regras do laço)' })." +
                 " Outro comando (/team update, /po …): faça só ele e diga em uma linha que o run segue parado e retoma com $cmd — sem formulário ('retomo?' não é decisão do stakeholder, v3.58.3). O .active-run sai só pelo run.ps1 (o next no fim da fila, o pause a pedido do stakeholder), nunca à mão."
    } elseif (Test-Path -LiteralPath $runPath) {
        $line += " Atenção: .team-project/.active-run existe mas está ilegível — se nada está em andamento, retome com o comando do run ou apague o arquivo."
    }
    # Marcador da sessão anterior: spike ou executor que não terminou deixa a G8 aberta ao Arquiteto.
    foreach ($mk in '.active-spike', '.active-executor') {
        $m = Get-Marker $projectDir $mk
        if ($null -ne $m) { $line += " Atenção: .team-project/$mk existe (desde $([string]$m.desde)) — se nada está em andamento, retome com o comando do run/spike ou apague o arquivo." }
    }
    # v3.51 (D2): perfil do Windows com caractere fora do ASCII — ferramentas com cache no perfil podem falhar sem aviso.
    $prof = [string]$env:USERPROFILE
    if ($prof -match '[^\x00-\x7F]') {
        $gh = $null
        try { $gj = Get-Content -LiteralPath (Join-Path $projectDir '.team-project/guards.json') -Raw -Encoding UTF8 | ConvertFrom-Json; if ($gj.verify -and $gj.verify.env) { $gh = $gj.verify.env.GRADLE_USER_HOME } } catch { }
        if (-not $gh -and -not $env:GRADLE_USER_HOME) {
            $line += " Ambiente: o caminho do perfil do Windows ($prof) tem acento. Medido: os testes do Gradle falham sem aviso (ClassNotFoundException do GradleWorkerMain) — se o projeto usa Gradle, crie uma junção ASCII (cmd /c mklink /J C:\gradle-home `"$prof\.gradle`") e ponha `"env`": { `"GRADLE_USER_HOME`": `"C:\\gradle-home`" } em guards.json → verify (how-to.md §Ambiente). A conferir, se aparecer erro estranho de cache: NuGet (NUGET_PACKAGES) e npm (npm_config_cache)."
        }
    }
    # v3.56.0 (C): sem guards.json → "stacks", as armadilhas da stack seguem a inferência — avisa e mostra o que inferiu.
    if (Test-Path -LiteralPath (Join-Path $projectDir '.team-project')) {
        $hasSt = $false
        try { $gjs = Get-Content -LiteralPath (Join-Path $projectDir '.team-project/guards.json') -Raw -Encoding UTF8 | ConvertFrom-Json; $hasSt = [bool]($gjs.PSObject.Properties['stacks']) } catch { }
        if (-not $hasSt) {
            $inf = @(Get-InferredStacks $projectDir)
            $line += " Stacks: guards.json sem ""stacks"" — o cartão do dev traz as armadilhas das stacks inferidas ($(if ($inf.Count) { $inf -join ', ' } else { 'nenhuma inferida' })); declare a chave (""stacks"": [""<stack>"", …]) para fixar — o /team update propõe."
        }
    }
    [Console]::Out.Write($line + $talk + $resume)
    exit 0
} catch {
    # v3.65.0 (A1-02): a falha aberta deixa rastro — o COVERAGE promete a linha `erro` no guards.log em todo despachante
    try { Write-GuardLog $projectDir 'erro' $hookInput 'session-start.ps1' $_.Exception.Message } catch { }
    exit 1
}
