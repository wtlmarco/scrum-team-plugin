# A régua de qualidade nas fases (v3.69.1) — plano, construção, fechamento e trilha fix. Carregado (dot-source) depois do
# lib.ps1 e do quality-lib.ps1 pelo run.ps1 (recorte da ficha), plan.ps1 (regra 38, responsabilidade, inventário, regras 8
# e 10), verify.ps1 (medida da Task no full), close.ps1 (R7-qualidade), fix.ps1 (C9 e a régua no fechamento) e
# inventory.ps1. Origem: plano v3.69 (melhorias/plano-v3.69.0-regua-de-qualidade.md §5.2–§5.5), decisões de 05/12/2026.
#   Get-QmContext            guards.json → quality, limites, mapa de módulos do 03 e a régua, sem rodar ferramenta
#   Test-QmProdCode          código de produção (sem teste, sem quality.toolingPaths, sem gerado)
#   Get-QmFileFacts          linhas, módulo, maior complexidade e o DT de um arquivo, contra o limite e a régua
#   Get-QmFichaDigest        a seção "Medidas" do recorte da ficha
#   Get-QmInventory          as peças nomeadas do código (classe, componente, serviço, função exportada)
#   Find-QmSimilarPieces     peça existente com nome parecido com o de um new:
#   Invoke-QmTaskMeasure     a medida da Task (verify full) → quality.json
#   Update-QmBaselineImproved  arquivo que ficou melhor que a régua grava o número novo (fechamento do fix)

$script:QmPhasesSince = '2026-12-06'   # sprint com o ③ aprovado antes da v3.69.1 não ganha regra nova no meio

function Get-QmContext([string]$Root) {
    Set-QmRoot $Root
    $g = $null; $gp = Join-Path $Root '.team-project/guards.json'
    if (Test-Path -LiteralPath $gp) { try { $g = Read-Text $gp | ConvertFrom-Json } catch { } }
    $q = if ($g -and $g.PSObject.Properties['quality']) { $g.quality } else { $null }
    $doc = Find-QmArchitectureDoc $Root $q
    $map = @(); if ($doc) { $map = @(Get-QmModuleMap (Read-Text (Join-Path $Root $doc))) }
    return [pscustomobject]@{ G = $g; Q = $q; Limits = (Get-QmLimits $q); Doc = $doc; Map = $map; Base = (Read-QmBaseline $Root) }
}

function ConvertTo-QmPath([string]$P) { return (([string]$P -replace '\\', '/').Trim() -replace '^\./', '') }

function Test-QmProdCode([string]$Root, [string]$Path) {
    $p = ConvertTo-QmPath $Path
    if (-not $p -or $p -notmatch $script:QmCodeExt -or $p -match '(?i)\.(min|d)\.(js|ts)$' -or $p -match $script:TestPathRe) { return $false }
    if ($p -match '(^|/)(build|bin|obj|node_modules|dist|generated|out|target|coverage)/' -or $p -match '^\.') { return $false }
    foreach ($t in @(Get-ToolingPaths $Root)) { $re = ConvertTo-GlobRegex $t; if ($re -and $p -match $re) { return $false } }
    return $true
}

# O sprint do plano (sprints/<n>/...) teve o ③ aprovado antes da data: a regra nova fica para o próximo sprint.
function Test-QmSprintBefore([string]$Root, [string]$Sprint, [string]$Since = $script:QmPhasesSince) {
    if (-not $Sprint) { return $false }
    $sbp = Join-Path $Root ".team-project/sprints/$Sprint/sprint-backlog.md"
    if (-not (Test-Path -LiteralPath $sbp)) { return $false }
    $am = [regex]::Match((Read-Text $sbp), '(?m)^\|\s*\*\*Aprovado em\*\*\s*\|\s*(\d{4}-\d{2}-\d{2})')
    return ($am.Success -and $am.Groups[1].Value -lt $Since)
}

# As exceções da régua por "regra|caminho" → @{ Dt; Value } (o maior valor vence).
function Get-QmExceptionMap($Base) {
    $exc = @{}
    foreach ($x in (QmArr (Get-QmProp $Base 'exceptions'))) {
        $k = "$($x.rule)|$($x.path)"; $v = [double]$x.value
        if (-not $exc.ContainsKey($k) -or $v -gt $exc[$k].Value) { $exc[$k] = @{ Dt = [string]$x.dt; Value = $v } }
    }
    return $exc
}

function Get-QmFileFacts([string]$Root, $Ctx, [string]$Path) {
    $p = ConvertTo-QmPath $Path; $full = Join-Path $Root $p
    $exists = Test-Path -LiteralPath $full -PathType Leaf
    $loc = if ($exists) { Get-QmLoc $full } else { 0 }
    $me = Get-QmModuleOf $p $Ctx.Map
    $bFiles = Get-QmProp $Ctx.Base 'files'; $bMods = Get-QmProp $Ctx.Base 'modules'
    $bf = Get-QmProp $bFiles $p
    $mod = if ($me) { [string]$me.module } else { '' }
    $bm = if ($mod) { Get-QmProp $bMods $mod } else { $null }
    $exc = Get-QmExceptionMap $Ctx.Base
    $dt = ''; if ($exc.ContainsKey("Q25|$p")) { $dt = $exc["Q25|$p"].Dt } elseif ($me -and $me.dt) { $dt = [string]$me.dt }
    $lim = [double]$Ctx.Limits.fileLoc
    $cap = 0
    if ($bf -and [int]$bf.loc -gt $lim) { $cap = [int]$bf.loc }
    if ($exc.ContainsKey("Q25|$p")) { $cap = [Math]::Max($cap, [double]$exc["Q25|$p"].Value) }
    # v3.74.0 (R3, garden S9 T-124: 253 → 308 linhas, o plano só olhava arquivo já acima): perto = linhas ≥ headroomPct do
    # limite (guards.json → quality.headroomPct, padrão 80; 0 desliga) e ainda dentro dele. Folga = limite − linhas.
    $hp = 80.0; if ($Ctx.Q -and $Ctx.Q.PSObject.Properties['headroomPct'] -and $null -ne $Ctx.Q.headroomPct) { $hp = [double]$Ctx.Q.headroomPct }
    $near = $exists -and $hp -gt 0 -and $loc -le $lim -and $loc -ge [Math]::Ceiling($lim * $hp / 100)
    return [pscustomobject]@{
        Path = $p; Exists = $exists; Loc = $loc; Over = ($loc -gt $lim); Cap = $cap; Limit = $lim
        Near = $near; Headroom = [int]($lim - $loc); HeadroomPct = $hp
        MaxComplexity = $(if ($bf -and $null -ne $bf.maxComplexity) { [int]$bf.maxComplexity } else { $null })
        Module = $mod; Provisional = [bool]($me -and $me.provisional); FanOut = $(if ($bm) { [int]$bm.fanOut } else { $null }); Dt = $dt
    }
}

# A seção "Medidas" do recorte da ficha (B1): os arquivos de produção de **Código a ler** contra o limite e a régua, e a
# pasta de cada módulo do 03 (o arquivo novo nasce nela). '' quando não há nada a medir nem módulo declarado.
function Get-QmFichaDigest([string]$Root, $Ficha) {
    $ctx = Get-QmContext $Root
    $paths = @(QmArr $Ficha.Read | ForEach-Object { ConvertTo-QmPath $_ } | Select-Object -Unique)
    $prod = @($paths | Where-Object { (Test-QmProdCode $Root $_) -and (Test-Path -LiteralPath (Join-Path $Root $_) -PathType Leaf) })
    $defMods = @($ctx.Map | Where-Object { -not $_.provisional })
    if (-not $prod.Count -and -not $defMods.Count) { return '' }
    $lim = $ctx.Limits
    $L = New-Object System.Collections.ArrayList
    [void]$L.Add(''); [void]$L.Add('## Medidas — régua de qualidade (v3.69.1)'); [void]$L.Add('')
    [void]$L.Add("> Limites: $($lim.fileLoc) linhas por arquivo · $($lim.fanOut) módulos de dependência · complexidade $($lim.complexity) por função (``standards/implementation-principles.md`` §4.4, §4.9). " + $(if ($ctx.Base) { "Régua: sprint $($ctx.Base.sprint) ($($ctx.Base.at))." } else { 'Sem régua (.team-project/quality/baseline.json): valem os limites.' }))
    [void]$L.Add('')
    if ($prod.Count) {
        [void]$L.Add('| Arquivo | Linhas × limite | Maior complexidade (régua) | Módulo | Dependências do módulo (régua) | Débito | Folga |')
        [void]$L.Add('|---|---|---|---|---|---|---|')
        $over = @(); $nearL = @(); $hpU = 80
        foreach ($p in $prod) {
            $f = Get-QmFileFacts $Root $ctx $p; $hpU = $f.HeadroomPct
            $st = if ($f.Over) { $over += $p; "**$($f.Loc) × $($lim.fileLoc) — acima**" + $(if ($f.Cap) { " (régua $($f.Cap): não cresce)" } else { '' }) } else { "$($f.Loc) × $($lim.fileLoc)" }
            $mo = if ($f.Module) { $f.Module + $(if ($f.Provisional) { ' (mapa provisório)' } else { '' }) } elseif ($ctx.Map.Count) { '**fora de todo módulo do 03**' } else { '—' }
            $fo = if ($f.Over) { '—' } elseif ($f.Near) { $nearL += $p; "$($f.Headroom) — **perto**" } else { "$($f.Headroom)" }
            [void]$L.Add("| ``$p`` | $st | $(if ($null -ne $f.MaxComplexity) { $f.MaxComplexity } else { '—' }) | $mo | $(if ($null -ne $f.FanOut) { "$($f.FanOut) × $($lim.fanOut)" } else { '—' }) | $(if ($f.Dt) { $f.Dt } else { '—' }) | $fo |")
        }
        [void]$L.Add('')
        if ($nearL.Count) {
            $bt = [char]96
            [void]$L.Add("Perto do limite (≥ $hpU % de $($lim.fileLoc) linhas): " + (@($nearL | ForEach-Object { $bt + $_ + $bt }) -join ', ') + '. Se o plano toca o arquivo, ele traz a linha da regra 38c: "- headroom: `<arquivo>` — +<n> previstas; se passar: split: → `<novo>`" (o passo de divisão está no plano) ou "…; se passar: debt: DT-<nnn>". O dev mede depois do passo que faz o arquivo crescer e, se passou, executa a saída sem 🔺 GAP.')
            [void]$L.Add('')
        }
        if ($over.Count) {
            $bt = [char]96
            $ol = (@($over | ForEach-Object { $bt + $_ + $bt }) -join ', ')
            [void]$L.Add('Acima do limite: ' + $ol + '. Se o plano toca o arquivo, a §2a traz uma das três saídas da regra 38: "- split: `<arquivo>` → `<novo>` — <o que sai>" (passo de divisão nesta Task), "- split-by: `<arquivo>` — T-<nnn>" (Task de divisão em **Depende de:**; fora da História, pedida ao PO como DT) ou "- debt: `<arquivo>` — DT-<nnn>" (o débito que já o cobre).')
        }
        else { [void]$L.Add('Nenhum arquivo acima do limite. O plano que fará um deles passar do limite traz a saída da regra 38 do mesmo jeito.') }
    }
    if ($defMods.Count) {
        [void]$L.Add('')
        [void]$L.Add("Arquivo novo nasce na pasta do seu módulo ($($ctx.Doc) §Módulos, ``implementation-principles.md`` §2.4): " + ((@($defMods | Group-Object module | ForEach-Object { "$($_.Name) → " + ((@($_.Group | ForEach-Object { "``$($_.path)``" })) -join ', ') })) -join ' · ') + '.')
    }
    [void]$L.Add('')
    [void]$L.Add('Cada `new:` de classe, serviço ou componente na §2a traz `· responsabilidade: <o que só esta peça faz>`; o `plan.ps1` compara o nome com as peças do código (`inventory.ps1`) e pede o porquê de não servir a parecida.')
    return (($L -join "`n") + "`n")
}

# ---------------- inventário ----------------

$script:QmDeclRe = @(
    @{ Ext = $script:QmJsExt; Re = '(?m)^\s*export\s+(?:default\s+)?(?:abstract\s+)?(?:class|function\*?|const|let|interface|type|enum)\s+([A-Za-z_$][\w$]*)' }
    @{ Ext = '(?i)\.(kt|kts|java|scala|cs|fs|vb|swift|dart|php)$'; Re = '(?m)^\s*(?:(?:public|internal|private|protected|abstract|sealed|open|data|final|static|partial|export|inline|value)\s+)*(?:class|interface|object|enum|record|struct|trait|protocol)\s+([A-Za-z_]\w*)' }
    @{ Ext = '(?i)\.py$'; Re = '(?m)^(?:class|def)\s+([A-Za-z_]\w*)' }
    @{ Ext = '(?i)\.go$'; Re = '(?m)^(?:type\s+([A-Z]\w*)|func\s+(?:\([^)]*\)\s*)?([A-Z]\w*))' }
    @{ Ext = '(?i)\.rb$'; Re = '(?m)^\s*(?:class|module)\s+([A-Z]\w*)' }
    @{ Ext = '(?i)\.rs$'; Re = '(?m)^\s*pub\s+(?:struct|enum|trait|fn)\s+([A-Za-z_]\w*)' }
)
function Get-QmInventory([string]$Root, $Ctx) {
    $out = New-Object System.Collections.ArrayList
    foreach ($f in @(Get-QmSourceFiles $Root $Ctx.G $Ctx.Q)) {
        $me = Get-QmModuleOf $f $Ctx.Map; $mod = if ($me) { [string]$me.module } else { '' }
        $base = [System.IO.Path]::GetFileName($f)
        [void]$out.Add([pscustomobject]@{ Name = $base; Kind = 'arquivo'; Path = $f; Module = $mod })
        $rules = @($script:QmDeclRe | Where-Object { $f -match $_.Ext })
        if (-not $rules.Count) { continue }
        $txt = ''; try { $txt = [System.IO.File]::ReadAllText((Join-Path $Root $f)) } catch { continue }
        $seen = @{}
        foreach ($ru in $rules) {
            foreach ($m in [regex]::Matches($txt, $ru.Re)) {
                $nm = ''; for ($gi = 1; $gi -lt $m.Groups.Count; $gi++) { if ($m.Groups[$gi].Success -and $m.Groups[$gi].Value) { $nm = $m.Groups[$gi].Value; break } }
                if (-not $nm -or $seen.ContainsKey($nm)) { continue }
                $seen[$nm] = $true; [void]$out.Add([pscustomobject]@{ Name = $nm; Kind = 'peça'; Path = $f; Module = $mod })
            }
        }
    }
    return @($out)
}
# A chave do nome: sem a extensão do arquivo (só quando ela é de código) e sem separadores, em minúsculas.
function ConvertTo-QmNameKey([string]$Name) { $n = if ($Name -match $script:QmCodeExt) { $Name -replace '\.[^./]+$', '' } else { $Name }; return ($n -replace '[^A-Za-z0-9]', '').ToLowerInvariant() }
function Get-QmDistance([string]$A, [string]$B) {
    $n = $A.Length; $m = $B.Length
    if (-not $n) { return $m }; if (-not $m) { return $n }
    $prev = New-Object 'int[]' ($m + 1); $cur = New-Object 'int[]' ($m + 1)
    for ($j = 0; $j -le $m; $j++) { $prev[$j] = $j }
    for ($i = 1; $i -le $n; $i++) {
        $cur[0] = $i
        for ($j = 1; $j -le $m; $j++) {
            $c = if ($A[$i - 1] -eq $B[$j - 1]) { 0 } else { 1 }
            $cur[$j] = [Math]::Min([Math]::Min($prev[$j] + 1, $cur[$j - 1] + 1), $prev[$j - 1] + $c)
        }
        $t = $prev; $prev = $cur; $cur = $t
    }
    return $prev[$m]
}
# Peças do inventário com nome igual ou parecido (≥ 80 % das letras em comum, nomes de 6 letras ou mais) com o arquivo novo.
function Find-QmSimilarPieces([string]$NewPath, $Inventory) {
    $p = ConvertTo-QmPath $NewPath
    $k = ConvertTo-QmNameKey ([System.IO.Path]::GetFileName($p))
    if ($k.Length -lt 6) { return @() }
    $hits = @(); $seen = @{}
    foreach ($e in @($Inventory)) {
        if ([string]$e.Path -ieq $p) { continue }
        $ek = ConvertTo-QmNameKey ([string]$e.Name)
        if ($ek.Length -lt 6 -or [Math]::Abs($ek.Length - $k.Length) -gt [Math]::Ceiling(0.2 * [Math]::Max($ek.Length, $k.Length))) { continue }
        $d = if ($ek -eq $k) { 0 } else { Get-QmDistance $k $ek }
        if ($d -le [Math]::Floor(0.2 * [Math]::Max($ek.Length, $k.Length)) -and -not $seen.ContainsKey("$($e.Name)|$($e.Path)")) { $seen["$($e.Name)|$($e.Path)"] = $true; $hits += $e }
    }
    return @($hits | Select-Object -First 5)
}

# ---------------- construção e fechamento ----------------

# A medida da Task no verify full (B4, decisão 4): só com código de produção na lista do plano. Grava <Dir>/quality.json.
# v3.73.0 (garden S9, T-130: a Q6 de uma função de 57 linhas que a Task nem tocou reprovou o close e o run girou até a
# pausa): as linhas da Task, pelo git blame — a régua da Task julga o que ela mudou, não o arquivo inteiro do plano. É da
# Task a linha de commit cujo assunto começa pelo id dela (o formato do run: "T-130: …" e "T-130 (checkpoint, sem fechar):
# …") e a linha ainda sem commit, salvo em arquivo alheio (pendente antes do início da Task e ainda igual, $Foreign).
# Devolve arquivo → HashSet das linhas de hoje; $null sem git ou sem id (quem chama mede o arquivo inteiro, como antes).
# v3.79.0: $Since (o primeiro start da Task, Get-TaskFirstStart) — o commit com o id dela feito ANTES de ela começar não é dela
# (no garden, a T-207 em 🟦 recebeu num "checkpoint" o código da T-142a, e a régua da T-207 julgaria a T-142a).
function ConvertTo-QmEpoch($Since) {
    if ($null -eq $Since) { return [long]0 }
    try { return ([DateTimeOffset]::new([datetime]$Since)).ToUnixTimeSeconds() - 1 } catch { return [long]0 }   # hora local do retrato; 1 s de folga (o retrato grava em segundos)
}
function Get-QmTaskLines([string]$Root, [string]$TaskId, [string[]]$Files, [string[]]$Foreign = @(), $Since = $null) {
    if (-not $TaskId -or -not @($Files).Count) { return $null }
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        $idRe = '^' + [regex]::Escape($TaskId) + '(?![\w-])'
        $alien = @{}; foreach ($x in @($Foreign)) { if ($x) { $alien[(ConvertTo-QmPath $x)] = $true } }
        $own = @{}; $sinceE = ConvertTo-QmEpoch $Since
        foreach ($f in @(@($Files) | ForEach-Object { ConvertTo-QmPath $_ } | Where-Object { $_ } | Select-Object -Unique)) {
            $set = New-Object 'System.Collections.Generic.HashSet[int]'
            $own[$f] = $set
            $full = Join-Path $Root $f
            if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
            $tracked = @(& git -C $Root ls-files -- ":(literal)$f" 2>$null | Where-Object { $_ })
            if (-not $tracked.Count) {
                # arquivo novo, fora do git: todo ele é da Task (salvo o alheio, que já estava no disco antes dela)
                if (-not $alien.ContainsKey($f)) { $n = [System.IO.File]::ReadAllLines($full).Count; for ($i = 1; $i -le $n; $i++) { [void]$set.Add($i) } }
                continue
            }
            $sha = ''; $final = 0; $subj = ''; $ct = [long]0
            foreach ($l in @(& git -C $Root -c core.quotePath=false blame --line-porcelain -- $f 2>$null)) {
                $s = [string]$l
                if ($s.StartsWith("`t")) {
                    $mine = if ($sha -match '^0+$') { -not $alien.ContainsKey($f) } else { ($subj -match $idRe) -and $ct -ge $sinceE }
                    if ($mine -and $final -gt 0) { [void]$set.Add($final) }
                    $sha = ''; $final = 0; $subj = ''; $ct = [long]0
                    continue
                }
                $hm = [regex]::Match($s, '^([0-9a-f]{40}) \d+ (\d+)')
                if ($hm.Success) { $sha = $hm.Groups[1].Value; $final = [int]$hm.Groups[2].Value; continue }
                if ($s.StartsWith('summary ')) { $subj = $s.Substring(8) }
                elseif ($s.StartsWith('committer-time ')) { $ct = [long]$s.Substring(15).Trim() }
            }
        }
        return $own
    } finally { $ErrorActionPreference = $eap }
}

# v3.74.0 (R1 do plano da régua no plano): o texto de cada arquivo antes da Task, para a Q6 saber se a função já existia.
# É a versão do pai do primeiro commit da Task no arquivo (assunto começado pelo id, como no Get-QmTaskLines) ou, sem commit
# dela, a do HEAD; '' quando o arquivo não existia (fora do git e não alheio, ou ausente naquela versão). Arquivo alheio fora
# do git fica de fora (não se sabe o que era dele). $null sem git ou sem id: a Q6 julga como antes.
function Get-QmTaskPrior([string]$Root, [string]$TaskId, [string[]]$Files, [string[]]$Foreign = @(), $Since = $null) {
    if (-not $TaskId -or -not @($Files).Count) { return $null }
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        $idRe = '^' + [regex]::Escape($TaskId) + '(?![\w-])'
        $alien = @{}; foreach ($x in @($Foreign)) { if ($x) { $alien[(ConvertTo-QmPath $x)] = $true } }
        $prior = @{}; $sinceE = ConvertTo-QmEpoch $Since
        foreach ($f in @(@($Files) | ForEach-Object { ConvertTo-QmPath $_ } | Where-Object { $_ } | Select-Object -Unique)) {
            $tracked = @(& git -C $Root ls-files -- ":(literal)$f" 2>$null | Where-Object { $_ })
            if (-not $tracked.Count) { if (-not $alien.ContainsKey($f)) { $prior[$f] = '' }; continue }
            $first = ''
            foreach ($l in @(& git -C $Root -c core.quotePath=false log --format='%H%x09%ct%x09%s' -- ":(literal)$f" 2>$null)) {
                $p = ([string]$l) -split "`t", 3
                if ($p.Count -eq 3 -and $p[2] -match $idRe -and [long]$p[1] -ge $sinceE) { $first = $p[0] }   # o log vem do mais novo ao mais velho: fica o mais velho
            }
            $rev = if ($first) { "$first^" } else { 'HEAD' }
            $txt = @(& git -C $Root -c core.quotePath=false show "${rev}:$f" 2>$null)
            $prior[$f] = if ($LASTEXITCODE -eq 0) { $txt -join "`n" } else { '' }
        }
        return $prior
    } finally { $ErrorActionPreference = $eap }
}

# $TaskId e $Foreign (v3.73.0): com eles, a régua julga só as linhas da Task (Get-QmTaskLines); sem eles, o arquivo inteiro.
function Invoke-QmTaskMeasure([string]$Root, [string]$Dir, [string[]]$Scope, [string]$Tree, [double]$LimitMin, $EnvExtra, [string]$TaskId = '', [string[]]$Foreign = @(), $Since = $null) {
    $ctx = Get-QmContext $Root
    $prod = @(@($Scope) | ForEach-Object { ConvertTo-QmPath $_ } | Where-Object { $_ -and (Test-QmProdCode $Root $_) } | Select-Object -Unique)
    $res = [ordered]@{ at = (Get-QmNow); tree = $Tree; base = [string](Get-QmProp $ctx.Base 'at'); baseStamp = (Get-QmBaselineStamp $Root); applies = $false; why = ''; files = @($prod); owned = $null; enforcement = ''; enforcementWhy = ''; rows = @(); violations = @(); unmeasured = @(); warnings = @(); measure = ''; error = '' }
    $own = if ($prod.Count) { Get-QmTaskLines $Root $TaskId $prod $Foreign $Since } else { $null }
    $judge = @($prod)
    if ($own) {
        $res.owned = [ordered]@{}; foreach ($f in $prod) { $res.owned[$f] = $(if ($own.ContainsKey($f)) { $own[$f].Count } else { 0 }) }
        $judge = @($prod | Where-Object { $own.ContainsKey($_) -and $own[$_].Count })
    }
    if (-not $prod.Count) { $res.why = 'a Task não muda código de produção (só teste, documentação ou configuração — decisão 4 do plano v3.69)' }
    elseif (-not $judge.Count) { $res.why = "a Task não tem linha nos arquivos de produção do plano (git blame: nenhum commit $TaskId nem alteração sem commit) — o que já estava neles é do portão do sprint" }
    else {
        $res.applies = $true
        $qdir = Join-Path $Dir 'quality'; New-Item -ItemType Directory -Force $qdir | Out-Null
        $mr = Invoke-QmMeasure $Root $qdir $ctx.G $ctx.Q $LimitMin $EnvExtra $prod
        $m = Read-Text $mr.Path | ConvertFrom-Json
        $res.measure = (ConvertTo-QmRel $mr.Path)
        $enf = Get-QmEnforcement $Root $ctx.Base
        $have = @{}
        foreach ($k0 in 'architecture', 'metrics', 'duplication') { $have[$k0] = [bool]($ctx.Q -and $ctx.Q.PSObject.Properties[$k0] -and @(@($ctx.Q.$k0) | Where-Object { $_ }).Count) }
        $prior = if ($own) { Get-QmTaskPrior $Root $TaskId $judge $Foreign $Since } else { $null }   # v3.74.0 (R1)
        $rows = @((Get-QmRows $m $ctx.Base $judge $enf $have $own $prior).Rows)
        $res.enforcement = $enf.Mode; $res.enforcementWhy = $enf.Why; $res.rows = $rows
        $res.violations = @($rows | Where-Object { $_.resultado -eq 'falhou' -and [string]$_.linha -notmatch '^sem medida:' } | ForEach-Object { "$($_.regra): $($_.linha)" })
        $res.unmeasured = @($rows | Where-Object { $_.resultado -eq 'não configurado' -or ($_.resultado -eq 'falhou' -and [string]$_.linha -match '^sem medida:') } | ForEach-Object { [string]$_.regra })
        $res.warnings = @($rows | Where-Object { $_.resultado -eq 'aviso' } | ForEach-Object { "$($_.regra): $($_.linha)" })
        $errs = @(@($mr.Env) + @(QmArr $m.tools | Where-Object { $_.error } | ForEach-Object { "$($_.tool): $($_.error)" }))
        if ($errs.Count) { $res.error = ($errs -join '; ') }
    }
    [System.IO.File]::WriteAllText((Join-Path $Dir 'quality.json'), ($res | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    return $res
}

# O fechamento do fix (B6): arquivo da régua acima do limite que diminuiu grava o número novo — a régua só desce aqui.
function Update-QmBaselineImproved([string]$Root, [string[]]$Files, [string]$Why) {
    $b = Read-QmBaseline $Root
    if (-not $b) { return @() }
    $ctx = Get-QmContext $Root
    $lim = [double]$ctx.Limits.fileLoc; $done = @()
    foreach ($f in @($Files | ForEach-Object { ConvertTo-QmPath $_ } | Select-Object -Unique)) {
        $bf = Get-QmProp $b.files $f; $full = Join-Path $Root $f
        if (-not $bf -or [int]$bf.loc -le $lim -or -not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
        $now = Get-QmLoc $full
        if ($now -lt [int]$bf.loc) { $done += "${f}: $($bf.loc) → $now linhas"; $bf.loc = $now }
    }
    if ($done.Count) {
        $b | Add-Member -NotePropertyName at -NotePropertyValue (Get-QmNow) -Force
        $b | Add-Member -NotePropertyName by -NotePropertyValue $Why -Force
        Save-QmBaseline $Root $b
    }
    return $done
}
