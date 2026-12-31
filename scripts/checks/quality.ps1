# Métricas do portão do QA (v3.51, A4): roda as ferramentas de qualidade do projeto (guards.json → quality) e devolve UMA
# LINHA POR REGRA do nível 1 de standards/ (o Quadro de Verificação, §7: Q1, Q6, Q7, Q8, Q9, Q11, Q17), passou ou falhou,
# com o número. O QA lê o resultado e julga o que ferramenta não mede (SOLID, nomes, responsabilidade, aderência ao plano).
# Comando longo: rode por aqui (ou pelo operator), nunca dentro da instância do QA (o cache dela vence em 5 min).
# Uso (raiz do projeto): powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/quality.ps1" -Id <S1|B-003|T-041> [-Files <arquivos tocados>]
#   -Files: só esses arquivos nas buscas por padrão (Q9, Q17) — o fix usa os arquivos tocados pela Correção.
# Config (guards.json → quality), cada chave um comando (ou lista) que sai ≠ 0 quando a regra quebra:
#   "coverage" (Q11, gate de 80 % por unidade) · "coverageThreshold" (80) · "coveragePattern" (regex com o % no grupo 1;
#   toda ocorrência conta e vale a menor — um percentual por módulo) · "todoPattern" (Q9: o que conta como marcador)
#   "lint" e "format" (Q7) · "architecture" (Q1, teste da regra de dependência) · "metrics" (Q6, limites de §4.4)
#   "duplication" (Q8) · "sourceRoots" (pastas de produção para Q9 e Q17; padrão: guards.json → sourceRoots ou src/)
# Saída: tabela regra · resultado · número/linha decisiva; .team-project/quality/<sprint|B-nnn>/<Id>/result.md e .json.
# Exit 0 = todas as regras configuradas passaram · 1 = alguma falhou · 2 = erro de uso · 4 = falha de ambiente.
# v3.57.3 (plugin-report do sprint 5 do garden, §3 item 8; decisão do stakeholder de 10/11): a Q11 reaproveita a cobertura
# do último verify full verde ou não, de qualquer Task, feito sobre a MESMA árvore (verify/<seg>/<ID>/result.json, chaves
# coverage…) — uma fonte só, sem rodar a suíte outra vez. Sem ele, roda quality.coverage; saída que não mediu nada
# ("Unknown%", "( 0/0 )" — o comando apontava para outro gate) vira "não medido", com a causa, e não reprova o portão: o QA
# julga, como a regra não configurada.
# v3.65.8 (garden S6, 19:18 → 19:32): uma medição por <Id> de cada vez (quality.lock na pasta dela). A segunda chamada sai
# com exit 5 e a linha "em uso por" enquanto a primeira vive; o run.ps1 next lê a trava (Get-TaskWait) e manda esperar em
# vez de medir de novo. -Kill encerra a medição viva e a árvore dela (o POSSÍVEL TRAVAMENTO da regra 5) e apaga a trava.
# v3.69.0 (plano da régua de qualidade, decisões do stakeholder de 05/12): toda chamada também MEDE no formato comum
# (standards/quality-measure.md; quality-lib.ps1) — arquivos, linhas, módulos do SDD, anéis, guards.json → quality.measure
# (conversores em quality-formats/) ou a varredura de import — e grava measure.json e growth.md ao lado do result.md. As
# linhas Q1 (arestas × anéis), Q6 (funções), Q8 e Q25–Q29 saem da medida, comparadas com a régua; v3.73.1: Q30 e Q31 (borda
# HTTP: a OpenAPI do conversor openapi × as rotas do 05), quando o projeto tem borda
# (.team-project/quality/baseline.json). "Não configurado" das regras 1, 6, 8 e 25–28 reprova pelo calendário (projeto novo:
# sempre; existente: depois do sprint 0 e de um sprint de aviso); antes dele, a linha avisa e não reprova.
#   -Measure          só a medida e as linhas dela (sem os comandos de quality nem as buscas Q9/Q17)
#   -Baseline         mostra a régua; com -Init grava a primeira (recusa se já existe: só o portão aprovado e o fix a atualizam)
#   -EnforceFrom <n>  com -Init: o sprint a partir do qual a régua reprova (padrão: projeto novo, já; senão, o seguinte ao atual)
# v3.69.2 (sprint 0 e débito — plano v3.69 §5.1 e §6; quality-debt.ps1):
#   -Diagnose         a medição inteira (-Id S0 por padrão) e o sprints/0/quality-diagnosis.md: resumo, gates ausentes, mapa por
#                     módulo, pontos críticos (violação × mudanças nos últimos 6 meses de git log), a seção do QA e o sem medida
#   -Adequacy         sem medir de novo (lê a última medição S0): os pacotes DT-<nnn> por módulo e tipo de ação, com dependências
#                     e a estimativa de partida (guards.json → quality.effort), em sprints/0/quality-adequacy.md e .json
#   -Debt <DT-nnn> -Rule <Qnn> -Path <arquivo|módulo> [-Value <n>]   o achado tardio (§6.1, momento 4): a exceção da régua com o
#                     DT — a linha do Product Backlog é do PO. Sem -Value, a Q25 mede as linhas do arquivo agora.
#                     v3.70.4: -Path também é o ciclo da Q27 ("a ↔ b"), a aresta da Q1 ("origem → destino") ou o par da Q28
#                     ("a ⇄ b"); Q27 e Q1 sem -Value valem 1. v3.73.1: na Q30 e na Q31, a operação ("GET /v1/pedidos/{id}"),
#                     que sem -Value vale 1 (o número de divergências da operação que a exceção permite). Toda regra da régua (Q1, Q6, Q25–Q28) lê a exceção.
#   -Repeated         o achado com a mesma causa e a mesma regra em 2 sprints ou mais (validation.md dos 4 últimos): proposta de
#                     verificação automática para a retrospectiva (plano v3.69 §6.4)

param(
    [string]$Id = '',
    [string[]]$Files = @(),
    [double]$TimeoutMinutes = 0,
    [switch]$Kill,
    [switch]$Measure,
    [switch]$Baseline,
    [switch]$Init,
    [int]$EnforceFrom = -1,
    [switch]$Diagnose,
    [switch]$Adequacy,
    [string]$Debt = '',
    [string]$Rule = '',
    [string]$Path = '',
    [double]$Value = -1,
    [switch]$Repeated,
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot 'quality-lib.ps1')
. (Join-Path $PSScriptRoot 'quality-debt.ps1')
$utf8 = New-Object System.Text.UTF8Encoding($false)
if ($Debt) {
    if ($Debt -notmatch '^DT-\d+$' -or $Rule -notmatch '^Q\d+$' -or -not $Path) { [Console]::Error.WriteLine('quality -Debt: use -Debt DT-<nnn> -Rule Q<nn> -Path <arquivo ou módulo> [-Value <n>].'); exit 2 }
    if (-not (Read-QmBaseline $Root)) { [Console]::Error.WriteLine('quality -Debt: sem régua (.team-project/quality/baseline.json) — não há o que excetuar; grave-a antes (quality.ps1 -Baseline -Init ou o sprint 0).'); exit 2 }
    # v3.70.4: Q27 (ciclo "a ↔ b"), Q1 (aresta "origem → destino") e Q28 (par "a ⇄ b") — o -Path é a chave, como o sprint 0
    # a grava; Q27 e Q1 valem 1 sem -Value.
    # v3.73.1: Q30 e Q31 — o -Path é a operação (`GET /v1/pedidos/{id}`), normalizada; sem -Value valem 1 (uma divergência)
    $hp = [regex]::Match($Path, '^\s*(GET|POST|PUT|PATCH|DELETE|HEAD|OPTIONS)\s+(/\S*)\s*$', 'IgnoreCase')
    if ($Rule -in 'Q30', 'Q31' -and -not $hp.Success) { [Console]::Error.WriteLine("quality -Debt: na $Rule o -Path é a operação, 'VERBO /caminho' (ex.: 'GET /v1/pedidos/{id}')."); exit 2 }
    $rel0 = if ($Rule -in 'Q30', 'Q31') { ConvertTo-HttpOpKey $hp.Groups[1].Value $hp.Groups[2].Value } elseif ($Rule -eq 'Q27') { ConvertTo-QmCycleKey $Path } elseif ($Rule -eq 'Q28') { (@(($Path -replace '\\', '/') -split '⇄' | ForEach-Object { $_.Trim() -replace '^\./', '' } | Where-Object { $_ } | Sort-Object)) -join ' ⇄ ' } elseif ($Rule -eq 'Q1') { (($Path -replace '\\', '/') -replace '(^|\s)\./', '$1').Trim() } else { ($Path -replace '\\', '/') -replace '^\./', '' }
    $val = $Value
    if ($val -lt 0) {
        $full0 = Join-Path $Root $rel0
        if ($Rule -in 'Q27', 'Q1', 'Q30', 'Q31') { $val = 1 }
        elseif ($Rule -eq 'Q25' -and (Test-Path -LiteralPath $full0 -PathType Leaf)) { $val = Get-QmLoc $full0 }
        else { [Console]::Error.WriteLine("quality -Debt: -Value é obrigatório para $Rule (a Q25 de um arquivo existente se mede sozinha; a Q27 e a Q1 valem 1)."); exit 2 }
    }
    $lims0 = Get-QmLimits $(if (Test-Path -LiteralPath (Join-Path $Root '.team-project/guards.json')) { $g0 = Read-Text (Join-Path $Root '.team-project/guards.json') | ConvertFrom-Json; Get-QmProp $g0 'quality' } else { $null })
    $limv = switch ($Rule) { 'Q25' { $lims0.fileLoc } 'Q26' { $lims0.fanOut } 'Q6' { $lims0.complexity } 'Q28' { $lims0.cloneLines } default { 0 } }
    [void](Add-QmException $Root $Debt $Rule $rel0 $val $limv "S$(Get-QmCurrentSprint $Root)")
    [Console]::Out.WriteLine("quality -Debt: exceção da régua gravada — $Debt · $Rule · $rel0 · $val × $limv (o valor não pode crescer; a linha do DT no Product Backlog, seção ## Débito técnico, é do PO)")
    exit 0
}
if ($Repeated) {
    $rp = @(Get-QmRepeatedFindings $Root)
    if (-not $rp.Count) { [Console]::Out.WriteLine('quality -Repeated: nenhum achado com a mesma causa e a mesma regra em dois sprints (validation.md dos 4 últimos)'); exit 0 }
    [Console]::Out.WriteLine("quality -Repeated: $($rp.Count) achado(s) repetido(s) — cada um vira proposta de verificação automática (regra de lint, teste de arquitetura, conversor), aplicada como Task própria:")
    foreach ($x in $rp) { [Console]::Out.WriteLine("  causa $($x.Cause) · $($x.Rule) · sprints $(@($x.Sprints | Sort-Object { [int]$_ }) -join ', ') · $((@($x.Ids) | Select-Object -First 4) -join '; ')") }
    exit 0
}if ($Adequacy) {
    $s0d = Find-QmS0Dir $Root
    if (-not $s0d -or -not (Test-Path -LiteralPath (Join-Path $s0d 'result.json'))) { [Console]::Error.WriteLine('quality -Adequacy: sem a medição do sprint 0 (quality/<…>/S0/measure.json e result.json) — rode antes quality.ps1 -Diagnose.'); exit 2 }
    $g0 = if (Test-Path -LiteralPath (Join-Path $Root '.team-project/guards.json')) { Read-Text (Join-Path $Root '.team-project/guards.json') | ConvertFrom-Json } else { $null }
    Set-QmRoot $Root
    $m0 = Read-Text (Join-Path $s0d 'measure.json') | ConvertFrom-Json
    $r0 = @((Read-Text (Join-Path $s0d 'result.json') | ConvertFrom-Json).rows)
    $pk0 = @(Get-QmDebtPackages $Root $m0 $r0 (Get-QmProp $g0 'quality') (Get-QmHotspots $Root) (Read-QmAdequacyJson $Root))
    $w0 = Write-QmAdequacy $Root $pk0 (ConvertTo-QmRel (Join-Path $s0d 'measure.json'))
    [Console]::Out.WriteLine("quality -Adequacy: $($w0.Count) pacote(s) DT, $(Format-QmUn $w0.Units) un de partida$(if ($w0.Hours) { " ($(Format-QmUn ($w0.Units * $w0.Hours)) h)" }) → .team-project/sprints/0/quality-adequacy.md — o Arquiteto revisa cada DT (Revisada e Motivo)")
    exit 0
}
if ($Diagnose -and -not $Id) { $Id = 'S0' }
if ($Baseline -and -not $Init) {
    $b0 = Read-QmBaseline $Root
    if (-not $b0) { [Console]::Out.WriteLine("quality -Baseline: sem régua em .team-project/quality/baseline.json — $((Get-QmEnforcement $Root $null).Why)"); exit 0 }
    $e0 = Get-QmEnforcement $Root $b0
    [Console]::Out.WriteLine("quality -Baseline: régua do sprint $($b0.sprint) ($($b0.at), $($b0.by)) · $(@(Get-QmNames $b0.files).Count) arquivo(s) · $(@(Get-QmNames $b0.modules).Count) módulo(s) · $(@(QmArr $b0.exceptions).Count) exceção(ões) com DT · $($e0.Mode): $($e0.Why)")
    exit 0
}
if ($Baseline -and $Init -and (Read-QmBaseline $Root)) { [Console]::Error.WriteLine('quality -Baseline -Init: a régua já existe (.team-project/quality/baseline.json) — só o portão aprovado e o fechamento do fix a atualizam (standards/implementation-principles.md §4.9).'); exit 2 }
if (-not $Id) { if ($Baseline) { $Id = 'baseline' } else { [Console]::Error.WriteLine('quality: -Id <S1|B-003|T-041> é obrigatório (ou -Baseline).'); exit 2 } }

$rules = [ordered]@{
    coverage     = @{ Q = 'Q11'; Name = 'cobertura ≥ limiar em cada módulo (§5.4)' }
    lint         = @{ Q = 'Q7'; Name = 'lint sem erro (§4.3)' }
    format       = @{ Q = 'Q7'; Name = 'formatação conferida (§4.3)' }
    architecture = @{ Q = 'Q1'; Name = 'regra de dependência entre anéis (§2.2)' }
    metrics      = @{ Q = 'Q6'; Name = 'limites numéricos (§4.4)' }
    duplication  = @{ Q = 'Q8'; Name = 'duplicação abaixo do limite (§4.3)' }
}

$script:qLock = $null
# A saída solta a trava antes (o finally com exit dentro do try devolvia -1 e deixava a trava).
$script:qRun = ''   # v3.70.2 (R-C): o registro desta medição (runs/<id>.json)
function Exit-Quality([int]$Code) { if ($script:qRun) { Set-RunRecordState $Root $script:qRun 'terminou' $Code }; if ($script:qLock) { Remove-Item -LiteralPath $script:qLock -Force -ErrorAction SilentlyContinue }; exit $Code }
try {
    if ($Kill) {
        $kl = Get-QualityLock $Root $Id
        $klp = Join-Path (Get-QualityDir $Root $Id) 'quality.lock'
        if ($kl) {
            $kids = Stop-ProcessTree ([int]$kl.pid)
            Stop-Process -Id ([int]$kl.pid) -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $klp -Force -ErrorAction SilentlyContinue
            $kr = Get-LastRunRecord $Root "quality $Id"; if ($kr) { Set-RunRecordState $Root ([string]$kr.id) 'encerrada' -Detail 'quality.ps1 -Kill' }   # v3.70.2
            [Console]::Out.WriteLine("quality -Kill ${Id}: medição encerrada (pid $($kl.pid), desde $($kl.at)) com $([int]$kids) processo(s) filho(s); trava removida")
        } else {
            Remove-Item -LiteralPath $klp -Force -ErrorAction SilentlyContinue
            [Console]::Out.WriteLine("quality -Kill ${Id}: nada a encerrar (nenhuma medição viva)")
        }
        exit 0
    }
    # A trava: CreateNew é atômico; a de processo que já saiu é resto e sai.
    $qd0 = Get-QualityDir $Root $Id; New-Item -ItemType Directory -Force $qd0 | Out-Null
    $qlp = Join-Path $qd0 'quality.lock'
    for ($try = 0; $try -lt 2 -and -not $script:qLock; $try++) {
        try {
            $fs = [System.IO.File]::Open($qlp, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
            $b = $utf8.GetBytes((([ordered]@{ pid = $PID; started = (Get-Process -Id $PID).StartTime.ToString('o'); at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') }) | ConvertTo-Json -Compress))
            $fs.Write($b, 0, $b.Length); $fs.Close(); $script:qLock = $qlp
        } catch [System.IO.IOException] {
            $other = Get-QualityLock $Root $Id
            if ($other) { [Console]::Out.WriteLine("quality ${Id}: já roda — em uso por quality (pid $($other.pid), desde $($other.at)); não repita: o run.ps1 next manda esperar"); exit 5 }
            Remove-Item -LiteralPath $qlp -Force -ErrorAction SilentlyContinue
        }
    }
    if ($script:qLock) { $script:qRun = New-RunRecordId 'quality'; Save-RunRecord $Root $script:qRun 'quality' "quality $Id" $qd0 }
    $gp = Join-Path $Root '.team-project/guards.json'
    if (-not (Test-Path -LiteralPath $gp)) { [Console]::Error.WriteLine('quality: .team-project/guards.json não existe — rode na raiz do projeto ou passe -Root.'); Exit-Quality 2 }
    $g = Read-Text $gp | ConvertFrom-Json
    $q = if ($g.PSObject.Properties['quality']) { $g.quality } else { $null }
    $limitMin = if ($TimeoutMinutes -gt 0) { $TimeoutMinutes } elseif ($q -and $q.timeoutMinutes) { [double]$q.timeoutMinutes } else { 9 }
    $envExtra = if ($g.verify -and $g.verify.PSObject.Properties['env']) { $g.verify.env } else { $null }
    $dir = (Get-VerifyDir $Root $Id) -replace '[\\/]verify[\\/]', '/quality/'
    New-Item -ItemType Directory -Force $dir | Out-Null
    $rows = @(); $envFail = @()
    $treeNow = Get-WorkTree $Root
    # v3.57.3: a cobertura do verify full mais recente sobre a mesma árvore (as chaves coverage, coverage2… dele), ou nada.
    $fromVerify = @()
    if ($treeNow) {
        $best = $null
        foreach ($f in @(Get-ChildItem -LiteralPath (Join-Path $Root '.team-project/verify') -Recurse -Filter 'result.json' -File -ErrorAction SilentlyContinue)) {
            try { $j = Read-Text $f.FullName | ConvertFrom-Json } catch { continue }
            if (-not $j.full -or [string]$j.full.tree -ne $treeNow) { continue }
            # v3.64.0 (item 7 C, decisão D7): a revisão final só aceita a cobertura de uma suíte RODADA de fato nesta árvore — a
            # reaproveitada por "inputs" (verify.ps1) não vale aqui, para um inputs declarado errado não levar verde velho à Review.
            $cv = @(@($j.full.commands) | Where-Object { [string]$_.key -match '^coverage\d*$' -and $_.log -and (Test-Path -LiteralPath (Join-Path $Root ([string]$_.log))) -and -not ($_.PSObject.Properties['reusedBy'] -and [string]$_.reusedBy -eq 'inputs') })
            if (-not $cv.Count) { continue }
            if (-not $best -or [string]$j.full.at -gt [string]$best.At) { $best = [pscustomobject]@{ Task = $f.Directory.Name; At = [string]$j.full.at; Cmds = $cv } }
        }
        if ($best) { $fromVerify = @($best.Cmds | ForEach-Object { [pscustomobject]@{ key = [string]$_.key; exit = [int]$_.exit; log = [string]$_.log; environment = $_.environment; decisive = @($_.decisive); from = "reaproveitada do verify full da $($best.Task) ($($best.At), mesma árvore)" } }) }
    }

    # v3.69.0: a medida no formato comum, antes das regras (ela responde por Q1, Q6 e Q8 quando o comando próprio falta).
    $qmRes = Invoke-QmMeasure $Root $dir $g $q $limitMin $envExtra
    $envFail += @($qmRes.Env)
    $mj = Read-Text $qmRes.Path | ConvertFrom-Json
    $base = Read-QmBaseline $Root
    if ($Baseline -and $Init) {
        $kind = Get-QmProjectKind $Root
        $ef = if ($EnforceFrom -ge 0) { $EnforceFrom } elseif ($kind.Kind -eq 'novo') { 0 } else { (Get-QmCurrentSprint $Root) + 1 }
        $cur = Get-QmCurrentSprint $Root
        $nb = New-QmBaseline $mj $null ([string]$cur) $ef 'quality.ps1 -Baseline -Init'
        Save-QmBaseline $Root $nb
        $an0 = Get-QmAnalysis $mj
        Write-QmGrowth (Join-Path $dir 'growth.md') $Id $mj $null $an0
        $over = @(QmArr $mj.files | Where-Object { [int]$_.loc -gt [double]$mj.limits.fileLoc }).Count
        [Console]::Out.WriteLine("quality -Baseline -Init: régua gravada em .team-project/quality/baseline.json — $(@(QmArr $mj.files).Count) arquivo(s), $($an0.Modules.Count) módulo(s), $over acima de $($mj.limits.fileLoc) linhas (não podem crescer), $($an0.Cycles.Count) ciclo(s) · reprova a partir do sprint $ef")
        [Console]::Out.WriteLine("  medida: $((ConvertTo-QmRel $qmRes.Path)) · retrato: $((ConvertTo-QmRel (Join-Path $dir 'growth.md')))")
        Exit-Quality 0
    }
    $enf = Get-QmEnforcement $Root $base
    $have = @{}
    foreach ($k0 in 'architecture', 'metrics', 'duplication') { $have[$k0] = [bool]($q -and $q.PSObject.Properties[$k0] -and @(@($q.$k0) | Where-Object { $_ }).Count) }

    foreach ($k in $rules.Keys) {
        if ($Measure) { break }
        $cmds = if ($q -and $q.PSObject.Properties[$k] -and $q.$k) { @(@($q.$k) | Where-Object { $_ }) } else { @() }
        if ($k -eq 'coverage' -and $fromVerify.Count) { $cmds = @($fromVerify) }
        if (-not $cmds.Count -and $k -in 'architecture', 'metrics', 'duplication') { continue }   # a linha da medida responde (v3.69.0)
        if (-not $cmds.Count) { $rows += [ordered]@{ regra = $rules[$k].Q; nome = $rules[$k].Name; resultado = 'não configurado'; linha = "guards.json → quality.$k vazio: a regra fica com o julgamento do QA (Ficha de Vinculação)"; log = '' }; continue }
        $i = 0
        foreach ($c in $cmds) {
            $i++; $key = if ($i -gt 1) { "$k$i" } else { $k }
            $r = if ($c -is [string]) { Invoke-ProjectCommand $Root $key ([string]$c) (Join-Path $dir "$key.log") $limitMin $envExtra } else { $c }
            $res = if ($r.environment) { 'ambiente' } elseif ([int]$r.exit -eq 0) { 'ok' } else { 'falhou' }
            $line = "exit $($r.exit) · $(@($r.decisive) | Select-Object -Last 1)"
            if ($k -eq 'coverage') {
                $pat = if ($q.coveragePattern) { [string]$q.coveragePattern } else { '(?i)(?:total|all files|line(?:s)?\s*coverage|cobertura|coverage)[^\d%\r\n]{0,40}?(\d+(?:[.,]\d+)?)\s*%' }
                $txt = [System.IO.File]::ReadAllText((Join-Path $Root $r.log), $utf8)
                $thr = if ($q.coverageThreshold) { [double]$q.coverageThreshold } else { 80 }
                # v3.65.1 (garden S6-F12, D-20): com o coveragePattern do projeto, TODA ocorrência conta e vale a menor — o
                # gate que imprime um percentual por módulo (Q11 é "em cada módulo") reprova pelo pior, e a linha diz qual.
                # Com o padrão do plugin, só a primeira (ele casa textos soltos, como o limiar escrito no log).
                $ms = @(if ($q.coveragePattern) { [regex]::Matches($txt, $pat) } else { $m1 = [regex]::Match($txt, $pat); if ($m1.Success) { $m1 } })
                $low = $null
                foreach ($m in $ms) { $v = [double]($m.Groups[1].Value -replace ',', '.'); if ($null -eq $low -or $v -lt $low.V) { $low = [pscustomobject]@{ V = $v; T = ($m.Value.Trim() -replace '\s+', ' ') } } }
                $pct = if ($low) { $low.V } else { $null }
                # Nada medido: o resumo do Istanbul com "Unknown%" e "( 0/0 )" (a suíte não rodou ou o gate lia outro resumo).
                $empty = -not $r.environment -and ($txt -match '(?i)\bUnknown\s*%' -or $txt -match '\(\s*0\s*/\s*0\s*\)') -and ($null -eq $pct -or $pct -eq 0)
                if ($empty) { $res = 'não medido'; $line = "a cobertura não mediu nada (Unknown% / 0 de 0, exit $($r.exit)) — o comando não gerou o resumo da suíte: confira guards.json → quality.coverage (ou rode o verify full, que a Q11 reaproveita); o QA julga, não é reprovação por código" }
                elseif ($null -ne $pct) {
                    $line = "$pct % medido × limiar $thr % · exit $($r.exit)"
                    if ($ms.Count -gt 1) { $t = $low.T; if ($t.Length -gt 80) { $t = $t.Substring(0, 80) + '…' }; $line += " · o menor de $($ms.Count) ('$t')" }
                    if ($res -eq 'ok' -and $pct -lt $thr) { $res = 'falhou'; $line += ' (abaixo do limiar)' }
                } elseif ($res -eq 'ok') { $line += ' · percentual não lido da saída (ajuste quality.coveragePattern); vale o exit do gate' }
                if ($c -isnot [string]) { $line = "$($c.from) · $line" }
            }
            if ($r.environment) { $envFail += "$key`: $($r.environment)"; $line = $r.environment }
            $rows += [ordered]@{ regra = $rules[$k].Q; nome = $rules[$k].Name; resultado = $res; linha = $line; log = $r.log }
        }
    }

    # Buscas por padrão, sem ferramenta: Q9 (TODO/FIXME sem ID de Task) e Q17 (supressão sem justificativa na linha).
    $roots = if ($q -and $q.sourceRoots) { @($q.sourceRoots) } elseif ($g.sourceRoots -and @($g.sourceRoots).Count) { @($g.sourceRoots) } else { @('src') }
    $srcFiles = if ($Files.Count) { @($Files | ForEach-Object { [string]$_ -split ',' } | Where-Object { $_ } | ForEach-Object { Join-Path $Root $_.Trim() } | Where-Object { Test-Path -LiteralPath $_ }) }
                else { @($roots | ForEach-Object { $d = Join-Path $Root $_; if (Test-Path -LiteralPath $d) { Get-ChildItem -LiteralPath $d -Recurse -File -Include *.kt, *.kts, *.java, *.cs, *.ts, *.tsx, *.js, *.jsx, *.py, *.go -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/](build|bin|obj|node_modules|dist|generated)[\\/]' } | ForEach-Object { $_.FullName } } }) }
    $todoPat = if ($q -and $q.PSObject.Properties['todoPattern'] -and $q.todoPattern) { [string]$q.todoPattern } else { '(//|/\*|#|^\s*\*|<!--|(^|\s)--)\s*(TODO|FIXME)\b|\b(TODO|FIXME)\s*[:(\[]' }
    $todo = @(); $supp = @()
    if ($Measure) { $srcFiles = @() }
    foreach ($f in $srcFiles) {
        $n = 0; $rel = $f.Substring($Root.Length + 1) -replace '\\', '/'
        foreach ($ln in [System.IO.File]::ReadAllLines($f, $utf8)) {
            $n++
            # v3.57.2 (note.md item 16, ocorrência 9): só em maiúsculas — o -match ignora caixa e casava a palavra portuguesa "todo"
            # ("todo o card"): 59 achados falsos no portão do sprint 5 do garden.
            # v3.65.1 (garden S6-F11, D-19): só o MARCADOR — TODO/FIXME logo depois da abertura do comentário (//, /*, #, *, <!--,
            # --) ou seguido de ":", "(" ou "[". A palavra em caixa alta no meio da frase ("cobre TODO o app", "ANO TODO") não é
            # pendência. quality.todoPattern troca a regra (com distinção de maiúsculas).
            if ($ln -cmatch $todoPat -and $ln -notmatch '\b(TODO|FIXME)\b[^\r\n]*\b([A-Z]-\d+|[A-Z]{2,}-\d+)\b') { $todo += "${rel}:$n" }
            if ($ln -match '(@Suppress(Warnings)?\(|eslint-disable|#pragma warning disable|// ?NOSONAR|@SuppressLint\(|noqa)' -and $ln -notmatch '(--|—|:|porque|motivo|because|reason)\s*\S{3,}') { $supp += "${rel}:$n" }
        }
    }
    if (-not $Measure) {
        $rows += [ordered]@{ regra = 'Q9'; nome = 'TODO/FIXME com ID de Task (§4.3)'; resultado = $(if ($todo.Count) { 'falhou' } else { 'ok' }); linha = $(if ($todo.Count) { "$($todo.Count) sem ID: " + (($todo | Select-Object -First 5) -join ', ') } else { "$($srcFiles.Count) arquivo(s) de produção lidos" }); log = '' }
        $rows += [ordered]@{ regra = 'Q17'; nome = 'supressão com justificativa (§4.4)'; resultado = $(if ($supp.Count) { 'falhou' } else { 'ok' }); linha = $(if ($supp.Count) { "$($supp.Count) sem justificativa na linha: " + (($supp | Select-Object -First 5) -join ', ') } else { 'nenhuma supressão sem justificativa' }); log = '' }
    }

    # v3.69.0: as linhas da medida e o relatório de crescimento (medida × régua, por módulo).
    $fileList = @($Files | ForEach-Object { [string]$_ -split ',' } | Where-Object { $_ } | ForEach-Object { ($_.Trim() -replace '\\', '/') -replace '^\./', '' })
    $qmRows = Get-QmRows $mj $base $fileList $enf $have
    $rows += @($qmRows.Rows)
    Write-QmGrowth (Join-Path $dir 'growth.md') $Id $mj $base $qmRows.An
    foreach ($t in (QmArr $mj.tools)) { if ($t.error -and -not ($envFail | Where-Object { $_ -like "measure-$($t.tool):*" })) { $rows += [ordered]@{ regra = 'medida'; nome = "ferramenta $($t.tool) de quality.measure"; resultado = 'falhou'; linha = [string]$t.error; log = [string]$t.log } } }

    $md = "# Qualidade · $Id · $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n`n| Regra | O que | Resultado | Número / linha decisiva | Log |`n|---|---|---|---|---|`n"
    foreach ($r in $rows) { $md += "| $($r.regra) | $($r.nome) | $($r.resultado) | $(([string]$r.linha) -replace '\|', '/') | $($r.log) |`n" }
    $md += "`nRégua: $($enf.Mode) — $($enf.Why). Medida: measure.json · crescimento: growth.md (standards/quality-measure.md).`n"
    [System.IO.File]::WriteAllText((Join-Path $dir 'result.md'), $md, $utf8)
    [System.IO.File]::WriteAllText((Join-Path $dir 'result.json'), ([ordered]@{ id = $Id; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); tree = $treeNow; prod = (Get-ProductionTree $Root); enforcement = $enf.Mode; enforcementWhy = $enf.Why; rows = $rows } | ConvertTo-Json -Depth 5), $utf8)
    $rel = $dir.Substring($Root.Length + 1) -replace '\\', '/'
    $bad = @($rows | Where-Object { $_.resultado -eq 'falhou' })
    $unm = @($rows | Where-Object { $_.resultado -eq 'não medido' })
    $wrn = @($rows | Where-Object { $_.resultado -eq 'aviso' })
    [Console]::Out.WriteLine("quality $Id · " + $(if ($envFail.Count) { 'FALHA DE AMBIENTE' } elseif ($bad.Count) { "$($bad.Count) regra(s) falharam" } else { 'regras configuradas ok' }) + $(if ($unm.Count) { " · ATENÇÃO: $(@($unm | ForEach-Object { $_.regra }) -join ', ') não medida(s) — o QA julga" } else { '' }) + $(if ($wrn.Count) { " · AVISO: $(@($wrn | ForEach-Object { $_.regra }) -join ', ') — $($enf.Why)" } else { '' }) + " · $rel/result.md")
    foreach ($r in $rows) { [Console]::Out.WriteLine("  $($r.regra) $($r.resultado): $($r.nome) — $($r.linha)") }
    [Console]::Out.WriteLine("  régua: $($enf.Mode) — $($enf.Why) · crescimento: $rel/growth.md")
    # v3.69.2: o diagnóstico do sprint 0 — o produto é o relatório; violação não muda o exit (só ambiente e erro).
    if ($Diagnose) {
        $dg = Write-QmDiagnosis $Root $mj $rows (Get-QmHotspots $Root) $enf (ConvertTo-QmRel $qmRes.Path)
        [Console]::Out.WriteLine("  diagnóstico: .team-project/sprints/0/quality-diagnosis.md — $($dg.Missing) gate(s) ausente(s), $($dg.Hot) arquivo(s) nos pontos críticos; a seção 5 e o veredito são do QA. Depois: quality.ps1 -Adequacy")
        if ($envFail.Count) { Exit-Quality 4 }
        Exit-Quality 0
    }    if ($envFail.Count) { Exit-Quality 4 }
    if ($bad.Count) { Exit-Quality 1 }
    Exit-Quality 0
} catch {
    [Console]::Error.WriteLine("quality: erro — $($_.Exception.Message)")
    Exit-Quality 2
}
