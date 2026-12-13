# Régua de qualidade no sprint 0 e o débito técnico (v3.69.2 — plano v3.69 §5.1 e §6). Dot-source depois de lib.ps1 e
# quality-lib.ps1. O diagnóstico (sprints/0/quality-diagnosis.md), os pacotes de adequação DT-<nnn> com a estimativa de partida
# (sprints/0/quality-adequacy.md e .json), o valor da unidade do projeto e as exceções da régua presas a um DT.
# Quem usa: quality.ps1 (-Diagnose, -Adequacy, -Debt), foundation.ps1 (régua QUA-*, close) e gate.ps1 (o debt do portão).

$script:QmActions = [ordered]@{
    '1' = 'Ligar gate ausente'
    '2' = 'Rede de testes'
    '3' = 'Camadas e ciclos'
    '4' = 'Tamanho e complexidade'
    '5' = 'Duplicação'
}
# A tabela de esforço de partida (decisão 6 do plano), na unidade do projeto; guards.json → quality.effort troca cada valor.
$script:QmEffortDefault = [ordered]@{
    gate = 1.0            # por gate ausente (por unidade implantável)
    coverage200 = 0.5     # por 200 linhas descobertas no módulo
    layerEdge = 0.5       # por aresta proibida entre anéis
    cycle = 1.0           # por ciclo entre módulos
    fileOver = 0.5        # arquivo acima do limite
    fileOver100 = 0.25    # mais, por 100 linhas acima
    complexityPoint = 0.1 # por ponto acima do limite de complexidade
    cloneGroup = 0.25     # por grupo de clones
    reorg = 0.5           # reorganização de pasta por módulo do Mapa provisório
    reorgFile = 0.05      # mais, por arquivo a mover
}
$script:QmGateNames = @{
    Q1 = 'teste de camadas (arestas × anéis V1–V4)'; Q6 = 'métricas de função (complexidade, linhas, parâmetros)'; Q7 = 'lint e formatter'
    Q8 = 'detector de duplicação'; Q28 = 'detector de duplicação'; Q11 = 'cobertura por unidade implantável'
    Q25 = 'contagem de linhas dos arquivos de produção'; Q26 = 'mapa de módulos e arestas de import'; Q27 = 'mapa de módulos e arestas de import'
}

function Get-QmEffort($Q) {
    $t = [ordered]@{}; foreach ($k in $script:QmEffortDefault.Keys) { $t[$k] = [double]$script:QmEffortDefault[$k] }
    $e = Get-QmProp $Q 'effort'
    if ($e) { foreach ($k in @($t.Keys)) { $v = Get-QmProp $e $k; if ($null -ne $v -and "$v" -match '^\d+([.,]\d+)?$') { $t[$k] = [double]("$v" -replace ',', '.') } } }
    return $t
}
function Format-QmUn([double]$V) { return ([Math]::Round($V, 2)).ToString('0.##', [System.Globalization.CultureInfo]::GetCultureInfo('pt-BR')) }
function ConvertFrom-QmUn([string]$S) { $m = [regex]::Match([string]$S, '\d+(?:[.,]\d+)?'); if ($m.Success) { return [double]($m.Value -replace ',', '.') }; return $null }

# A relação unidade → tempo do projeto: README §2a, linha **Valor da unidade** ("1 un = 3 h", com "medida" quando o SM a
# recalibrou pelo /team-usage). Sem ela, a estimativa sai só em unidades.
function Get-QmUnitValue([string]$Root) {
    $rd = Join-Path $Root '.team-project/README.md'
    if (-not (Test-Path -LiteralPath $rd)) { return @{ Hours = $null; Source = 'não declarada'; Line = '' } }
    $v = Get-LabelValue (Read-Text $rd) 'Valor da unidade'
    if ($null -eq $v -or (Test-Placeholder ([string]$v))) { return @{ Hours = $null; Source = 'não declarada'; Line = '' } }
    $m = [regex]::Match([string]$v, '=\s*(\d+(?:[.,]\d+)?)\s*h')
    if (-not $m.Success) { return @{ Hours = $null; Source = 'não declarada'; Line = (Clean-Cell ([string]$v)) } }
    return @{ Hours = [double]($m.Groups[1].Value -replace ',', '.'); Source = $(if ([string]$v -match '(?i)medid') { 'medida' } else { 'declarada' }); Line = (Clean-Cell ([string]$v)) }
}

# Quantas vezes cada arquivo mudou nos últimos meses (decisão 8: 6 meses de git log). Sem git: tudo zero.
function Get-QmHotspots([string]$Root, [int]$Months = 6) {
    $h = @{}
    try {
        $out = & git -C $Root log "--since=$Months months ago" --name-only '--pretty=format:' 2>$null
        if ($LASTEXITCODE -eq 0) { foreach ($l in @($out)) { $p = ([string]$l).Trim() -replace '\\', '/'; if ($p) { if ($h.ContainsKey($p)) { $h[$p]++ } else { $h[$p] = 1 } } } }
    } catch { }
    return $h
}

function Get-QmRowState($R) {
    $res = [string]$R.resultado; $line = [string]$R.linha
    if ($res -in 'ok', 'não aplicável') { return 'conforme' }
    if ($res -in 'não configurado', 'não medido' -or ($res -eq 'falhou' -and $line -match '^sem medida:')) { return 'sem medida' }
    if ($res -in 'falhou', 'aviso') { return 'em desacordo' }
    return $res
}

# As violações da medida, sem escopo: arquivo, regra, tamanho da violação e o texto.
function Get-QmViolations($M, $An) {
    $lim = $M.limits; $out = New-Object System.Collections.ArrayList
    foreach ($f in (QmArr $M.files)) {
        $loc = [int]$f.loc
        if ($loc -gt [double]$lim.fileLoc) { [void]$out.Add([pscustomobject]@{ Kind = 'size'; Rule = 'Q25'; Path = [string]$f.path; Module = [string]$f.module; Size = ($loc - [double]$lim.fileLoc); Value = $loc; Limit = [double]$lim.fileLoc; Text = "$loc linhas × $($lim.fileLoc)" }) }
        foreach ($fn in (QmArr $f.functions)) {
            $cx = if ($null -ne $fn.complexity) { [int]$fn.complexity } else { 0 }
            if ($cx -gt [double]$lim.complexity) { [void]$out.Add([pscustomobject]@{ Kind = 'complexity'; Rule = 'Q6'; Path = [string]$f.path; Module = [string]$f.module; Size = ($cx - [double]$lim.complexity); Value = $cx; Limit = [double]$lim.complexity; Text = "$($fn.name) complexidade $cx × $($lim.complexity)" }) }
        }
    }
    foreach ($e in @($An.LayerEdges)) {
        $from = ($e -split ' → ')[0]; $fo = $An.FileOf[$from]
        [void]$out.Add([pscustomobject]@{ Kind = 'layer'; Rule = 'Q1'; Path = $from; Module = $(if ($fo) { [string]$fo.module } else { '' }); Size = 1; Value = 1; Limit = 0; Text = "aresta proibida $e"; Key = $e })
    }
    foreach ($c in @($An.Cycles)) {
        $mods = @($c -split ' ↔ ')
        [void]$out.Add([pscustomobject]@{ Kind = 'cycle'; Rule = 'Q27'; Path = ''; Module = [string]$mods[0]; Size = 1; Value = 1; Limit = 0; Text = "ciclo $c"; Key = $c })
    }
    foreach ($o in @($An.ClonesOver)) {
        $cl = $o.Clone; $fa = $An.FileOf[[string]$cl.a.path]
        [void]$out.Add([pscustomobject]@{ Kind = 'clone'; Rule = 'Q28'; Path = [string]$cl.a.path; Module = $(if ($fa) { [string]$fa.module } else { '' }); Size = [int]$cl.lines; Value = [int]$cl.lines; Limit = [double]$lim.cloneLines; Text = "$($cl.a.path):$($cl.a.start)-$($cl.a.end) ⇄ $($cl.b.path):$($cl.b.start)-$($cl.b.end) ($($cl.lines) linhas)"; Key = $o.Key; Other = [string]$cl.b.path })
    }
    foreach ($k in @($An.Modules.Keys)) {
        $mo = $An.Modules[$k]
        if ($mo.fanOut -gt [double]$lim.fanOut) { [void]$out.Add([pscustomobject]@{ Kind = 'fanout'; Rule = 'Q26'; Path = $k; Module = $k; Size = ($mo.fanOut - [double]$lim.fanOut); Value = $mo.fanOut; Limit = [double]$lim.fanOut; Text = "módulo $k depende de $($mo.fanOut) módulos × $($lim.fanOut)" }) }
    }
    return @($out)
}

# Pontos críticos: tamanho da violação × mudanças nos últimos 6 meses, por arquivo.
function Get-QmHotList($Viol, $Hot) {
    $byFile = @{}
    foreach ($v in @($Viol | Where-Object { $_.Path -and $_.Kind -notin 'cycle', 'fanout' })) {
        if (-not $byFile.ContainsKey($v.Path)) { $byFile[$v.Path] = [pscustomobject]@{ Path = $v.Path; Module = $v.Module; Size = 0; Texts = @(); Changes = 0 } }
        $byFile[$v.Path].Size += [double]$v.Size; $byFile[$v.Path].Texts += $v.Text
    }
    foreach ($e in $byFile.Values) { $e.Changes = $(if ($Hot.ContainsKey($e.Path)) { [int]$Hot[$e.Path] } else { 0 }) }
    $list = @($byFile.Values | Sort-Object @{ Expression = { [double]$_.Size * [int]$_.Changes }; Descending = $true }, @{ Expression = { [double]$_.Size }; Descending = $true })
    $rank = @{}; $i = 0; foreach ($e in $list) { $i++; $rank[$e.Path] = $i }
    return @{ List = $list; Rank = $rank }
}

function Get-QmCoverage($Rows) {
    foreach ($r in @($Rows | Where-Object { [string]$_.regra -eq 'Q11' })) {
        $m = [regex]::Match([string]$r.linha, '(\d+(?:[.,]\d+)?)\s*%\s*medido\s*×\s*limiar\s*(\d+(?:[.,]\d+)?)')
        if ($m.Success) { return @{ Pct = [double]($m.Groups[1].Value -replace ',', '.'); Thr = [double]($m.Groups[2].Value -replace ',', '.') } }
    }
    return $null
}

# Os pacotes de adequação (§5.1.3): por módulo e por tipo de ação, com as dependências e a estimativa de partida (§5.1.4).
# $Old: o quality-adequacy.json anterior (o DT de cada chave é mantido, e com ele a revisão do Arquiteto).
function Get-QmDebtPackages([string]$Root, $M, $Rows, $Q, $Hot, $Old) {
    $an = Get-QmAnalysis $M; $eff = Get-QmEffort $Q; $lim = $M.limits
    $viol = @(Get-QmViolations $M $an); $hl = Get-QmHotList $viol $Hot
    $pk = New-Object System.Collections.ArrayList
    $newPk = {
        param([int]$A, [string]$Key, [string]$Rule, [string]$Mod, [string[]]$Files, [string]$Meas, [double]$Eff, $Vs, [string]$FixedId)
        $rk = @($Files | Where-Object { $hl.Rank.ContainsKey($_) } | ForEach-Object { [int]$hl.Rank[$_] } | Sort-Object | Select-Object -First 1)
        [void]$pk.Add([pscustomobject]@{ Id = $FixedId; Key = $Key; Action = $A; Rule = $Rule; Module = $Mod; Files = @($Files | Select-Object -Unique); Measure = $Meas; Hot = $(if ($rk.Count) { $rk[0] } else { 0 }); Deps = @(); Effort = [Math]::Round($Eff, 2); Min = [Math]::Round($Eff * 0.7, 2); Max = [Math]::Round($Eff * 1.5, 2); Violations = @($Vs) })
    }
    # 1 · gate ausente — uma por gate (o projeto como uma unidade implantável; o Arquiteto separa na revisão, se houver mais)
    $seen = @{}
    foreach ($r in @($Rows)) {
        if ((Get-QmRowState $r) -ne 'sem medida' -or [string]$r.regra -eq 'Q29') { continue }   # a régua (Q29) é gravada pelo QUA-medida, não é gate
        $q = [string]$r.regra; $g = if ($script:QmGateNames.ContainsKey($q)) { $script:QmGateNames[$q] } else { "ferramenta da regra $q" }
        if ($seen.ContainsKey($g)) { if (@($seen[$g].Rule -split ', ') -notcontains $q) { $seen[$g].Rule += ", $q" }; continue }
        & $newPk 1 "1|$g" $q '' @() "$g ausente — $(([string]$r.linha -replace '\|', '/'))" $eff.gate @() ''
        $seen[$g] = $pk[$pk.Count - 1]
    }
    # 3 · camadas e ciclos, por módulo; e a reorganização do Mapa provisório (decisão 10), com o DT da linha do 03
    $byMod = @{}
    foreach ($v in @($viol | Where-Object { $_.Kind -in 'layer', 'cycle' })) { $k = if ($v.Module) { $v.Module } else { '(fora de módulo)' }; if (-not $byMod.ContainsKey($k)) { $byMod[$k] = @() }; $byMod[$k] += $v }
    foreach ($k in @($byMod.Keys | Sort-Object)) {
        $vs = @($byMod[$k]); $nl = @($vs | Where-Object { $_.Kind -eq 'layer' }).Count; $nc = @($vs | Where-Object { $_.Kind -eq 'cycle' }).Count
        $meas = @(); if ($nl) { $meas += "$nl aresta(s) proibida(s)" }; if ($nc) { $meas += "$nc ciclo(s)" }
        & $newPk 3 "3|camadas|$k" (@(@($vs | ForEach-Object { $_.Rule }) | Select-Object -Unique) -join ', ') $k @($vs | Where-Object { $_.Path } | ForEach-Object { $_.Path }) (($meas -join ' · ') + ' × 0') ($nl * $eff.layerEdge + $nc * $eff.cycle) $vs ''
    }
    $prov = @(QmArr $M.modules.map | Where-Object { $_.provisional })
    foreach ($grp in @($prov | Group-Object module | Sort-Object Name)) {
        $paths = @($grp.Group | ForEach-Object { [string]$_.path }); $dt = @($grp.Group | Where-Object { $_.dt } | ForEach-Object { [string]$_.dt } | Select-Object -First 1)
        $moved = @(QmArr $M.files | Where-Object { $p = [string]$_.path; @($paths | Where-Object { $p -ieq $_ -or $p.StartsWith(($_.TrimEnd('/') + '/'), [System.StringComparison]::OrdinalIgnoreCase) }).Count } | ForEach-Object { [string]$_.path })
        & $newPk 3 "3|reorg|$($grp.Name)" '§2.4' $grp.Name $moved "$($moved.Count) arquivo(s) fora da pasta do módulo (Mapa provisório: $($paths -join ', '))" ($eff.reorg + $moved.Count * $eff.reorgFile) @() $(if ($dt.Count) { $dt[0] } else { '' })
    }
    # 4 · tamanho e complexidade: um pacote por arquivo grande (com as funções dele); as funções dos outros, por módulo
    $big = @{}
    foreach ($v in @($viol | Where-Object { $_.Kind -eq 'size' })) { $big[$v.Path] = $v }
    foreach ($p in @($big.Keys | Sort-Object)) {
        $v = $big[$p]; $fx = @($viol | Where-Object { $_.Kind -eq 'complexity' -and $_.Path -eq $p })
        $e = $eff.fileOver + ([double]$v.Size / 100) * $eff.fileOver100 + (@($fx | ForEach-Object { [double]$_.Size }) | Measure-Object -Sum).Sum * $eff.complexityPoint
        & $newPk 4 "4|arquivo|$p" $(if ($fx.Count) { 'Q25, Q6' } else { 'Q25' }) $v.Module @($p) ($v.Text + $(if ($fx.Count) { " · $($fx.Count) função(ões) acima da complexidade" } else { '' })) $e (@($v) + $fx) ''
    }
    $cxRest = @($viol | Where-Object { $_.Kind -eq 'complexity' -and -not $big.ContainsKey($_.Path) })
    foreach ($grp in @($cxRest | Group-Object { if ($_.Module) { $_.Module } else { '(fora de módulo)' } } | Sort-Object Name)) {
        $pts = (@($grp.Group | ForEach-Object { [double]$_.Size }) | Measure-Object -Sum).Sum
        & $newPk 4 "4|complexidade|$($grp.Name)" 'Q6' $grp.Name @($grp.Group | ForEach-Object { $_.Path }) "$($grp.Count) função(ões), $pts ponto(s) acima de $($lim.complexity)" ($pts * $eff.complexityPoint) @($grp.Group) ''
    }
    foreach ($v in @($viol | Where-Object { $_.Kind -eq 'fanout' })) { & $newPk 3 "3|fanout|$($v.Module)" 'Q26' $v.Module @() $v.Text $eff.cycle @($v) '' }
    # 5 · duplicação, por grupo de clones
    foreach ($v in @($viol | Where-Object { $_.Kind -eq 'clone' })) { & $newPk 5 "5|clone|$($v.Key)" 'Q28' $v.Module @($v.Path, $v.Other) $v.Text $eff.cloneGroup @($v) '' }
    # 2 · rede de testes nos módulos que as ações 3–5 vão mexer, com a cobertura abaixo do limiar
    $cov = Get-QmCoverage $Rows
    if ($cov -and $cov.Pct -lt $cov.Thr) {
        $touched = @($pk | Where-Object { $_.Action -ge 3 -and $_.Module } | ForEach-Object { $_.Module } | Select-Object -Unique | Sort-Object)
        foreach ($mo in $touched) {
            $loc = (@(QmArr $M.files | Where-Object { [string]$_.module -eq $mo } | ForEach-Object { [int]$_.loc }) | Measure-Object -Sum).Sum
            $unc = [Math]::Ceiling($loc * ($cov.Thr - $cov.Pct) / 100)
            & $newPk 2 "2|testes|$mo" 'Q11' $mo @() "cobertura do projeto $($cov.Pct) % × $($cov.Thr) % · ~$unc linha(s) descoberta(s) no módulo" ([Math]::Ceiling($unc / 200) * $eff.coverage200) @() ''
        }
    }
    # Os IDs: o da chave anterior (a revisão fica), o do Mapa provisório, ou o próximo livre.
    $oldMap = @{}; foreach ($o in (QmArr (Get-QmProp $Old 'packages'))) { $oldMap[[string]$o.key] = [string]$o.id }
    $next = (Get-QmMaxDt $Root $Old) + 1; $used = @{}
    foreach ($p in @($pk | Where-Object { $_.Id })) { $used[$p.Id] = $true }
    foreach ($p in @($pk | Sort-Object Action, Module, Key)) {
        if ($p.Id) { continue }
        if ($oldMap.ContainsKey($p.Key) -and -not $used.ContainsKey($oldMap[$p.Key])) { $p.Id = $oldMap[$p.Key] }
        else { while ($used.ContainsKey(('DT-{0:d3}' -f $next))) { $next++ }; $p.Id = ('DT-{0:d3}' -f $next); $next++ }
        $used[$p.Id] = $true
    }
    # Dependências (ordem técnica 1–5): a 2 depende dos gates; 3–5 dependem da 2 do mesmo módulo, ou dos gates.
    $gates = @($pk | Where-Object { $_.Action -eq 1 } | ForEach-Object { $_.Id })
    foreach ($p in $pk) {
        if ($p.Action -eq 2) { $p.Deps = @($gates | Sort-Object) }
        elseif ($p.Action -ge 3) { $t2 = @($pk | Where-Object { $_.Action -eq 2 -and $_.Module -eq $p.Module } | ForEach-Object { $_.Id }); $p.Deps = $(if ($t2.Count) { @($t2 | Sort-Object) } else { @($gates | Sort-Object) }) }
    }
    return @($pk | Sort-Object Action, @{ Expression = { if ($_.Hot) { [int]$_.Hot } else { 9999 } } }, Id)
}

# O maior DT-<nnn> já usado: Product Backlog, régua, 03 (Mapa provisório) e a adequação anterior.
function Get-QmMaxDt([string]$Root, $Old) {
    $max = 0; $texts = @()
    $po = Join-Path $Root '.team-project/product-owner'
    if (Test-Path -LiteralPath $po) { foreach ($f in @(Get-ChildItem -LiteralPath $po -Filter '*.md' -File -ErrorAction SilentlyContinue)) { $texts += (Read-Text $f.FullName) } }
    $bp = Join-Path $Root '.team-project/quality/baseline.json'; if (Test-Path -LiteralPath $bp) { $texts += (Read-Text $bp) }
    if ($Old) { $texts += ($Old | ConvertTo-Json -Depth 6) }
    foreach ($t in $texts) { foreach ($m in [regex]::Matches($t, 'DT-(\d+)')) { $v = [int]$m.Groups[1].Value; if ($v -gt $max) { $max = $v } } }
    return $max
}

# A medição do sprint 0 mais recente (quality/<segmento>/S0/, com measure.json): o segmento muda quando o sprint 1 abre.
function Find-QmS0Dir([string]$Root) {
    $q = Join-Path $Root '.team-project/quality'
    if (-not (Test-Path -LiteralPath $q)) { return $null }
    $m = @(Get-ChildItem -LiteralPath $q -Recurse -Filter 'measure.json' -File -ErrorAction SilentlyContinue | Where-Object { $_.Directory.Name -eq 'S0' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1)
    if ($m.Count) { return $m[0].Directory.FullName }
    return $null
}

function Read-QmAdequacyJson([string]$Root) {
    $p = Join-Path $Root '.team-project/sprints/0/quality-adequacy.json'
    if (Test-Path -LiteralPath $p) { try { return (Read-Text $p | ConvertFrom-Json) } catch { } }
    return $null
}
# A revisão do Arquiteto no .md: por DT, a estimativa revisada e o motivo.
function Read-QmAdequacyReview([string]$Root) {
    $r = @{}; $p = Join-Path $Root '.team-project/sprints/0/quality-adequacy.md'
    if (-not (Test-Path -LiteralPath $p)) { return $r }
    foreach ($t in (Get-Tables (Read-Text $p))) {
        $iD = Find-Col $t 'DT'; $iR = Find-Col $t 'Revisada'; $iM = Find-Col $t 'Motivo'; $iP = Find-Col $t 'Partida'
        if ($iD -lt 0 -or $iR -lt 0) { continue }
        foreach ($row in $t.Rows) {
            $dtId = [regex]::Match((Get-Cell $row $iD), 'DT-\d+').Value; if (-not $dtId) { continue }
            $r[$dtId] = @{ Revised = (Clean-Cell (Get-Cell $row $iR)); Motive = $(if ($iM -ge 0) { Clean-Cell (Get-Cell $row $iM) } else { '' }); Start = $(if ($iP -ge 0) { Clean-Cell (Get-Cell $row $iP) } else { '' }) }
        }
    }
    return $r
}

function Write-QmAdequacy([string]$Root, $Pkgs, [string]$MeasureRel) {
    $s0 = Join-Path $Root '.team-project/sprints/0'; New-Item -ItemType Directory -Force $s0 | Out-Null
    $rev = Read-QmAdequacyReview $Root; $u = Get-QmUnitValue $Root
    $L = New-Object System.Collections.ArrayList; $add = { param($s) [void]$L.Add([string]$s) }
    & $add '# Adequação à régua de qualidade — sprint 0'
    & $add ''
    & $add "> Gerado por ``quality.ps1 -Adequacy`` em $(Get-Date -Format 'yyyy-MM-dd HH:mm') a partir de ``$MeasureRel``. **O Arquiteto revisa** cada DT nas colunas **Revisada (un)** e **Motivo** (o resto é do script: rodar de novo mantém a revisão de cada DT). Ajuste acima de 50 % da partida exige o motivo. A ordem 1–5 é dependência técnica; a prioridade entre os DT é do PO, que não põe a ação 4 de um módulo antes da 2 do mesmo módulo (plano v3.69 §5.1.3). Modelo: ``roles/architect/templates/quality-adequacy.md``."
    & $add ''
    & $add '| DT | Ação | Regra | Módulo | Arquivos | Medida × limite | Ponto crítico | Depende de | Partida (un) | Faixa (un) | Revisada (un) | Motivo |'
    & $add '|---|---|---|---|---|---|---|---|---|---|---|---|'
    foreach ($p in @($Pkgs)) {
        $rv = if ($rev.ContainsKey($p.Id)) { $rev[$p.Id] } else { @{ Revised = ''; Motive = '' } }
        $files = @($p.Files | Select-Object -First 4 | ForEach-Object { "``$_``" }) -join ', '; if (@($p.Files).Count -gt 4) { $files += " e mais $(@($p.Files).Count - 4)" }
        & $add ("| $($p.Id) | $($p.Action) · $($script:QmActions[[string]$p.Action]) | $($p.Rule) | $(if ($p.Module) { $p.Module } else { '—' }) | $(if ($files) { $files } else { '—' }) | $(($p.Measure -replace '\|', '/')) | $(if ($p.Hot) { "#$($p.Hot)" } else { '—' }) | $(if (@($p.Deps).Count) { @($p.Deps) -join ', ' } else { '—' }) | $(Format-QmUn $p.Effort) | $(Format-QmUn $p.Min)–$(Format-QmUn $p.Max) | $(if ($rv.Revised) { $rv.Revised } else { '<un>' }) | $(if ($rv.Motive) { $rv.Motive } else { '' }) |")
    }
    & $add ''
    & $add '## Totais'
    & $add ''
    $hrs = $u.Hours
    & $add "Relação unidade → tempo: $(if ($hrs) { "1 un = $(Format-QmUn $hrs) h ($($u.Source), ``.team-project/README.md`` §2a **Valor da unidade**)" } else { 'não declarada — o README §2a não tem a linha **Valor da unidade** (1 un = <n> h); a estimativa sai só em unidades' })."
    & $add ''
    & $add '| Ação | DT | Partida (un) | Faixa (un) | Revisada (un) | Tempo (revisada, ou partida) |'
    & $add '|---|---|---|---|---|---|'
    $tot = @{ n = 0; s = 0.0; a = 0.0; b = 0.0; r = 0.0 }
    foreach ($a in $script:QmActions.Keys) {
        $ps = @($Pkgs | Where-Object { [int]$_.Action -eq [int]$a }); if (-not $ps.Count) { continue }
        $s = ($ps | Measure-Object -Property Effort -Sum).Sum; $mn = ($ps | Measure-Object -Property Min -Sum).Sum; $mx = ($ps | Measure-Object -Property Max -Sum).Sum
        $r = 0.0; foreach ($p in $ps) { $v = if ($rev.ContainsKey($p.Id)) { ConvertFrom-QmUn $rev[$p.Id].Revised } else { $null }; $r += $(if ($null -ne $v) { $v } else { [double]$p.Effort }) }
        $tot.n += $ps.Count; $tot.s += $s; $tot.a += $mn; $tot.b += $mx; $tot.r += $r
        & $add "| $a · $($script:QmActions[$a]) | $($ps.Count) | $(Format-QmUn $s) | $(Format-QmUn $mn)–$(Format-QmUn $mx) | $(Format-QmUn $r) | $(if ($hrs) { "$(Format-QmUn ($r * $hrs)) h" } else { '—' }) |"
    }
    & $add "| **Total** | **$($tot.n)** | **$(Format-QmUn $tot.s)** | **$(Format-QmUn $tot.a)–$(Format-QmUn $tot.b)** | **$(Format-QmUn $tot.r)** | **$(if ($hrs) { "$(Format-QmUn ($tot.r * $hrs)) h" } else { '—' })** |"
    & $add ''
    & $add '> A estimativa é insumo técnico: quando um DT entra num sprint, vale a do time na Planning. A capacidade é do SM; o prazo, do PO (plano de entrega). O stakeholder escolhe na review do sprint 0 como pagar: sprint de adequação antes (recomendada), reserva por sprint ou só os gates agora.'
    [System.IO.File]::WriteAllText((Join-Path $s0 'quality-adequacy.md'), ($L -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
    $js = [ordered]@{ at = (Get-QmNow); measure = $MeasureRel; packages = @($Pkgs | ForEach-Object { [ordered]@{ id = $_.Id; key = $_.Key; action = $_.Action; rule = $_.Rule; module = $_.Module; files = @($_.Files); effort = $_.Effort; violations = @($_.Violations | ForEach-Object { [ordered]@{ rule = $_.Rule; path = $(if ($_.Key) { [string]$_.Key } else { [string]$_.Path }); value = $_.Value; limit = $_.Limit } }) } }) }
    [System.IO.File]::WriteAllText((Join-Path $s0 'quality-adequacy.json'), ($js | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    return @{ Count = @($Pkgs).Count; Units = $tot.s; Revised = $tot.r; Hours = $hrs }
}

# O diagnóstico (§5.1.2): as seis seções. A 5 (o que ferramenta não mede) e o veredito são do QA e sobrevivem à regeração.
function Write-QmDiagnosis([string]$Root, $M, $Rows, $Hot, $Enf, [string]$MeasureRel) {
    $s0 = Join-Path $Root '.team-project/sprints/0'; New-Item -ItemType Directory -Force $s0 | Out-Null
    $path = Join-Path $s0 'quality-diagnosis.md'
    $keep5 = ''; $keepV = ''
    if (Test-Path -LiteralPath $path) {
        $old = Read-Text $path
        $m5 = [regex]::Match($old, '(?ms)^## 5\.[^\r\n]*\r?\n(.*?)(?=^## 6\.|\z)'); if ($m5.Success) { $keep5 = $m5.Groups[1].Value.Trim() }
        $mv = [regex]::Match($old, '(?m)^\*\*Veredito do QA:\*\*[^\r\n]*'); if ($mv.Success) { $keepV = $mv.Value }
    }
    $an = Get-QmAnalysis $M; $lim = $M.limits; $viol = @(Get-QmViolations $M $an); $hl = Get-QmHotList $viol $Hot
    $L = New-Object System.Collections.ArrayList; $add = { param($s) [void]$L.Add([string]$s) }
    & $add '# Diagnóstico de qualidade — sprint 0'
    & $add ''
    & $add "> Gerado por ``quality.ps1 -Diagnose`` em $(Get-Date -Format 'yyyy-MM-dd HH:mm') (medida ``$MeasureRel``; régua: $($Enf.Mode) — $($Enf.Why)). As seções 1–4 e 6 são do script; **a seção 5 e o veredito são do QA** e ficam quando o script roda de novo. Modelo: ``roles/quality-assurance/templates/quality-diagnosis.md``."
    & $add ''
    & $add $(if ($keepV) { $keepV } else { '**Veredito do QA:** <✅ conforme ao que se mediu | ⚠️ com ressalva | ❌ a medida não retrata o projeto — data>' })
    & $add ''
    & $add '## 1. Resumo'
    & $add ''
    & $add '| Regra | O que | Situação | Número / linha decisiva |'
    & $add '|---|---|---|---|'
    foreach ($r in @($Rows)) { & $add "| $($r.regra) | $($r.nome) | $(Get-QmRowState $r) | $(([string]$r.linha) -replace '\|', '/') |" }
    & $add ''
    & $add '## 2. Gates ausentes'
    & $add ''
    $miss = @($Rows | Where-Object { (Get-QmRowState $_) -eq 'sem medida' -and [string]$_.regra -ne 'Q29' })
    if ($miss.Count) {
        & $add 'O que a Ficha exige e o projeto não tem. É o mais importante: sem esses gates, nada do resto fica protegido (ação 1 da adequação).'
        & $add ''
        foreach ($r in $miss) { $q = [string]$r.regra; & $add "- **$q** · $(if ($script:QmGateNames.ContainsKey($q)) { $script:QmGateNames[$q] } else { $r.nome }) — $(([string]$r.linha) -replace '\|', '/')" }
    } else { & $add '- nenhum: toda regra do Quadro tem medida.' }
    & $add ''
    & $add '## 3. Mapa por módulo'
    & $add ''
    $cov = Get-QmCoverage $Rows
    & $add "Cobertura: $(if ($cov) { "$($cov.Pct) % no projeto × $($cov.Thr) % (a medida por módulo vem da ferramenta de cobertura, quando ela separa)" } else { 'sem medida' }). Célula com ⚠ passa do limite."
    & $add ''
    & $add '| Módulo | Arquivos | Linhas | Maior complexidade | Dependências | Ciclos | Clones acima do limite | Violações de camada | Arquivos acima do limite |'
    & $add '|---|---|---|---|---|---|---|---|---|'
    $groups = @{}; foreach ($f in (QmArr $M.files)) { $k = if ($f.module) { [string]$f.module } else { '(fora de módulo)' }; if (-not $groups.ContainsKey($k)) { $groups[$k] = @() }; $groups[$k] += $f }
    foreach ($k in @($groups.Keys | Sort-Object)) {
        $fs = @($groups[$k]); $loc = (@($fs | ForEach-Object { [int]$_.loc }) | Measure-Object -Sum).Sum
        $cx = 0; foreach ($f in $fs) { foreach ($fn in (QmArr $f.functions)) { if ($null -ne $fn.complexity -and [int]$fn.complexity -gt $cx) { $cx = [int]$fn.complexity } } }
        $mo = if ($an.Modules.Contains($k)) { $an.Modules[$k] } else { $null }; $fo = if ($mo) { [int]$mo.fanOut } else { 0 }
        $cy = @($an.Cycles | Where-Object { @($_ -split ' ↔ ') -contains $k }).Count
        $cl = @($viol | Where-Object { $_.Kind -eq 'clone' -and $_.Module -eq $k }).Count
        $le = @($viol | Where-Object { $_.Kind -eq 'layer' -and $_.Module -eq $k }).Count
        $ov = @($fs | Where-Object { [int]$_.loc -gt [double]$lim.fileLoc }).Count
        $w = { param($v, [bool]$bad) if ($bad) { "⚠ $v" } else { "$v" } }
        & $add "| $k | $($fs.Count) | $loc | $(if ($cx) { & $w $cx ($cx -gt [double]$lim.complexity) } else { '—' }) | $(& $w $fo ($fo -gt [double]$lim.fanOut)) | $(& $w $cy ($cy -gt 0)) | $(& $w $cl ($cl -gt 0)) | $(& $w $le ($le -gt 0)) | $(& $w $ov ($ov -gt 0)) |"
    }
    & $add ''
    & $add '## 4. Pontos críticos'
    & $add ''
    & $add 'Os arquivos em desacordo, pelo tamanho da violação × as mudanças nos últimos 6 meses (`git log`): o arquivo ruim que muda toda semana é onde a dívida cobra juros.'
    & $add ''
    if ($hl.List.Count) {
        & $add '| # | Arquivo | Módulo | Violação | Tamanho | Mudanças (6 meses) | Peso |'
        & $add '|---|---|---|---|---|---|---|'
        $i = 0
        foreach ($e in @($hl.List | Select-Object -First 20)) { $i++; & $add "| $i | ``$($e.Path)`` | $(if ($e.Module) { $e.Module } else { '—' }) | $((@($e.Texts) | Select-Object -First 2) -join ' · ') | $($e.Size) | $($e.Changes) | $([double]$e.Size * [int]$e.Changes) |" }
        if ($hl.List.Count -gt 20) { & $add ''; & $add "E mais $($hl.List.Count - 20) arquivo(s) — todos no ``quality-adequacy.md``." }
    } else { & $add '- nenhum arquivo em desacordo com a medida.' }
    & $add ''
    & $add '## 5. O que ferramenta não mede (QA)'
    & $add ''
    & $add $(if ($keep5) { $keep5 } else { '<Amostra das peças maiores e mais alteradas (seção 4): responsabilidade, regra de negócio fora do domínio, substituição e segregação de interface (standards/implementation-principles.md §4.8), nomes (§4.1). Um achado por linha, com arquivo:linha e a seção do standard.>' })
    & $add ''
    & $add '## 6. Sem medida'
    & $add ''
    if ($miss.Count) { foreach ($r in $miss) { & $add "- $($r.regra) ($($r.nome)): $(([string]$r.linha) -replace '\|', '/')" } } else { & $add '- nada: toda regra foi medida.' }
    [System.IO.File]::WriteAllText($path, ($L -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
    return @{ Path = $path; Missing = $miss.Count; Hot = $hl.List.Count }
}

# Exceção da régua presa a um DT (§6.2): só o script grava. Mesma regra e caminho: o valor fica o maior e o DT, o último.
function Add-QmException([string]$Root, [string]$Dt, [string]$Rule, [string]$Path, $Value, $Limit, [string]$Since) {
    $b = Read-QmBaseline $Root
    if (-not $b) { return $false }
    $list = New-Object System.Collections.ArrayList
    $hit = $false
    foreach ($x in (QmArr (Get-QmProp $b 'exceptions'))) {
        if ([string]$x.rule -eq $Rule -and [string]$x.path -eq $Path) { $hit = $true; [void]$list.Add([ordered]@{ dt = $Dt; rule = $Rule; path = $Path; value = [Math]::Max([double]$x.value, [double]$Value); limit = $Limit; since = [string]$x.since }) }
        else { [void]$list.Add($x) }
    }
    if (-not $hit) { [void]$list.Add([ordered]@{ dt = $Dt; rule = $Rule; path = $Path; value = $Value; limit = $Limit; since = $Since }) }
    $b | Add-Member -NotePropertyName exceptions -NotePropertyValue @($list) -Force
    Save-QmBaseline $Root $b
    return $true
}

# O close do sprint 0 (§5.1.5): uma exceção por violação de cada DT de ação 3–5, presa ao DT; gate ausente não ganha exceção.
function Add-QmAdequacyExceptions([string]$Root) {
    $j = Read-QmAdequacyJson $Root
    if (-not $j) { return @{ Count = 0; Dts = 0 } }
    $n = 0; $dts = 0
    foreach ($p in (QmArr $j.packages)) {
        if ([int]$p.action -lt 3) { continue }
        $any = $false
        foreach ($v in (QmArr $p.violations)) { if (Add-QmException $Root ([string]$p.id) ([string]$v.rule) ([string]$v.path) $v.value $v.limit 'S0') { $n++; $any = $true } }
        if ($any) { $dts++ }
    }
    return @{ Count = $n; Dts = $dts }
}

# O debt do portão (§6.1, momento 3 · C3): achado com **Resolution:** debt que cita o DT-<nnn> e uma regra da régua
# (Q1, Q6, Q25–Q28; Q30 e Q31 desde a v3.73.1, pela operação `VERBO /caminho`) ganha a exceção com o DT quando o portão passa. Caminho: a coluna Onde do achado ou o primeiro `caminho`
# da resolução. Achado de outra natureza (requisito, tela) não mexe na régua.
function Add-QmGateDebts([string]$Root, [string]$S, [string]$N) {
    $done = @(); $val = Join-Path $S 'validation.md'
    if (-not (Read-QmBaseline $Root) -or -not (Test-Path -LiteralPath (Join-Path $S 'gate'))) { return $done }
    $rows = @{}
    if (Test-Path -LiteralPath $val) {
        foreach ($tb in (Get-Tables (Read-Text $val))) {
            $ii = Find-Col $tb 'ID'; $ai = Find-Col $tb 'Achado'; $oi = Find-Col $tb 'Onde'; $si = Find-Col $tb 'State'
            if ($ii -lt 0 -or $ai -lt 0) { continue }
            foreach ($row in $tb.Rows) { $fid = Clean-Cell (Get-Cell $row $ii); if ($fid -match '^S\d+-F\d+$') { $rows[$fid] = @{ Text = (Get-Cell $row $ai); Where = $(if ($oi -ge 0) { Get-Cell $row $oi } else { '' }); State = $(if ($si -ge 0) { (Clean-Cell (Get-Cell $row $si)).ToLowerInvariant() } else { '' }); Row = (@($row) -join ' | ') } } }
        }
    }
    $mp = Join-Path (Get-QualityDir $Root "S$N") 'measure.json'
    $m = $null; if (Test-Path -LiteralPath $mp) { try { $m = Read-Text $mp | ConvertFrom-Json } catch { } }
    $an = if ($m) { Get-QmAnalysis $m } else { $null }
    $lim = if ($m) { $m.limits } else { Get-QmLimits $null }
    $have = @{}; foreach ($x in (QmArr (Get-QmProp (Read-QmBaseline $Root) 'exceptions'))) { $have["$($x.dt)|$($x.rule)|$($x.path)"] = $true }
    # Os candidatos: a resolução debt do dono (gate/<ID>.md) e o achado em State debt (o ⚠️ com a Decisão do PO).
    $poLine = if (Test-Path -LiteralPath $val) { [regex]::Match((Read-Text $val), '(?m)^\*\*Decisão do PO:\*\*[^\r\n]*').Value } else { '' }
    $poDts = @([regex]::Matches($poLine, 'DT-\d+') | ForEach-Object { $_.Value } | Select-Object -Unique)
    $cands = @(@(Get-ChildItem -LiteralPath (Join-Path $S 'gate') -Filter 'S*-F*.md' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.BaseName }) + @($rows.Keys | Where-Object { $rows[$_].State -match '^debt' }) | Select-Object -Unique)
    foreach ($fid in $cands) {
        $r = Get-FindingResolution $S $fid
        $info = if ($rows.ContainsKey($fid)) { $rows[$fid] } else { @{ Text = ''; Where = ''; State = ''; Row = '' } }
        $isDebt = ($r -and $r.value -eq 'debt') -or ($info.State -match '^debt')
        if (-not $isDebt) { continue }
        if (-not $r) { $r = @{ value = 'debt'; text = '' } }
        $dt = [regex]::Match("$($r.text) $($info.Row)", 'DT-\d+').Value
        if (-not $dt -and $poDts.Count -eq 1) { $dt = $poDts[0] }
        if (-not $dt) { continue }
        $rule = [regex]::Match("$($r.text) $($info.Text)", '\bQ(1|6|2[5-8]|3[01])\b').Value; if (-not $rule) { continue }
        $path = ''
        # v3.73.1: a Q30 e a Q31 são da operação — o `VERBO /caminho` na coluna Onde, na resolução ou no achado
        if ($rule -in 'Q30', 'Q31') { $hm = [regex]::Match("$($info.Where) $($r.text) $($info.Text)", '\b(GET|POST|PUT|PATCH|DELETE|HEAD|OPTIONS)\s+(/[^\s`|,;)]*)'); if ($hm.Success) { $path = ConvertTo-HttpOpKey $hm.Groups[1].Value $hm.Groups[2].Value }; if (-not $path) { continue } }
        if (-not $path) { $wm = [regex]::Match([string]$info.Where, '`?([\w./\\-]+\.[A-Za-z0-9]+)(:\d+)?`?'); if ($wm.Success) { $path = $wm.Groups[1].Value -replace '\\', '/' } }
        if (-not $path) { $pm = [regex]::Match([string]$r.text, '`([^`]+)`'); if ($pm.Success) { $path = ($pm.Groups[1].Value -replace ':\d+$', '') -replace '\\', '/' } }
        if (-not $path -and $rule -eq 'Q26') { $mm = [regex]::Match("$($r.text) $($info.Text)", 'm[óo]dulo\s+([\w-]+)'); if ($mm.Success) { $path = $mm.Groups[1].Value } }
        if (-not $path) { continue }
        $value = 1; $limit = 0
        switch ($rule) {
            'Q25' { $full = Join-Path $Root $path; if (Test-Path -LiteralPath $full -PathType Leaf) { $value = Get-QmLoc $full }; $limit = $lim.fileLoc }
            'Q6' { $limit = $lim.complexity; if ($m) { $fo = @(QmArr $m.files | Where-Object { [string]$_.path -eq $path }); if ($fo.Count) { $value = [int](@(QmArr $fo[0].functions | ForEach-Object { if ($null -ne $_.complexity) { [int]$_.complexity } else { 0 } }) + 0 | Measure-Object -Maximum).Maximum } } }
            'Q26' { $limit = $lim.fanOut; if ($an -and $an.Modules.Contains($path)) { $value = $an.Modules[$path].fanOut } }
            'Q28' { $limit = $lim.cloneLines }
            { $_ -in 'Q30', 'Q31' } { if ($m -and $m.http) { $hc = Get-QmHttpCodes $m.http; if ($hc.Contains($path)) { $value = [Math]::Max(1, @($hc[$path][$rule]).Count) } } }
        }
        if ($have.ContainsKey("$dt|$rule|$path")) { continue }
        if (Add-QmException $Root $dt $rule $path $value $limit "S$N") { $done += "$dt $rule $path ($value × $limit)"; $have["$dt|$rule|$path"] = $true }
    }
    return $done
}

# Achado repetido vira regra (§6.4 · C6): nos validation.md dos últimos sprints, o achado com a mesma causa e a mesma regra
# (Q<n> ou §<n.n> citado no texto) em dois sprints ou mais — proposta de verificação automática (regra de lint, teste de
# arquitetura, conversor), aplicada como Task própria. Lido na retrospectiva (/sm sprint close); o julgamento do QA encolhe.
function Get-QmRepeatedFindings([string]$Root, [int]$Last = 4) {
    $sp = Join-Path $Root '.team-project/sprints'
    if (-not (Test-Path -LiteralPath $sp)) { return @() }
    $dirs = @(Get-ChildItem -LiteralPath $sp -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d+$' -and [int]$_.Name -gt 0 -and (Test-Path -LiteralPath (Join-Path $_.FullName 'validation.md')) } | Sort-Object { [int]$_.Name } -Descending | Select-Object -First $Last)
    $by = @{}
    foreach ($d in $dirs) {
        $vf = Read-ValidationFindings (Join-Path $d.FullName 'validation.md')
        foreach ($f in $vf.Findings.Values) {
            $cause = [string]$f.cause; if (-not $cause -or $cause -in 'environment', 'requirement') { continue }
            $keys = @([regex]::Matches([string]$f.text, '\bQ\d+\b|§\d+(\.\d+)?') | ForEach-Object { $_.Value } | Select-Object -Unique)
            foreach ($k in $keys) {
                $key = "$cause|$k"
                if (-not $by.ContainsKey($key)) { $by[$key] = [pscustomobject]@{ Cause = $cause; Rule = $k; Sprints = @(); Ids = @() } }
                if ($by[$key].Sprints -notcontains $d.Name) { $by[$key].Sprints += $d.Name }
                $by[$key].Ids += "$($f.id) ($(([string]$f.text).Substring(0, [Math]::Min(60, ([string]$f.text).Length))))"
            }
        }
    }
    return @($by.Values | Where-Object { $_.Sprints.Count -ge 2 } | Sort-Object { $_.Sprints.Count } -Descending)
}
