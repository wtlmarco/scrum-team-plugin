# Conversor do formato SARIF 2.1 (v3.69.0; standards/quality-measure.md §3) — o formato comum de analisadores de várias
# linguagens (analisadores do .NET, detekt, PMD, ruff, golangci-lint e outros). Lê as funções pelos achados de complexidade, de tamanho de função
# e de parâmetros: o número vem da mensagem. Achado de outra regra não entra na medida (ele é do lint, Q7).
# v3.69.6 (ensaio da medida sobre o SunScape, 06/12): vale só o nome da regra, sem a categoria — o detekt grava
# detekt.complexity.LongMethod e detekt.complexity.LongParameterList, e a categoria "complexity" mandava os dois para a
# complexidade, onde a mensagem não tem número: método longo e lista longa de parâmetros sumiam da medida. A condição complexa
# (ComplexCondition) não é complexidade de função e fica fora. O número é o medido, não o limite: a lista de parâmetros da
# assinatura que o detekt escreve na mensagem é contada; o "(60 > 50)" vale o primeiro número.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$file = $null
if (Test-Path -LiteralPath $Out -PathType Leaf) { $file = $Out }
else { $c = @(Get-ChildItem -LiteralPath $Dir -Recurse -Include '*.sarif', '*.sarif.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1); if ($c.Count) { $file = $c[0].FullName } }
if (-not $file) { throw "o analisador não gravou o SARIF em {out} nem em {dir}" }

# Parâmetros de uma assinatura: vírgulas fora de (), [], <>, {} e de texto entre aspas; a seta de tipo função (->) não fecha <.
function Get-SarifParamCount([string]$Sig) {
    if (-not $Sig.Trim()) { return 0 }
    $depth = 0; $n = 1; $quote = $false; $prev = ''
    foreach ($ch in $Sig.ToCharArray()) {
        $c = [string]$ch
        if ($c -eq '"') { $quote = -not $quote }
        elseif (-not $quote) {
            if ('([<{'.Contains($c)) { $depth++ }
            elseif (')]}'.Contains($c) -or ($c -eq '>' -and $prev -ne '-')) { $depth-- }
            elseif ($c -eq ',' -and $depth -eq 0) { $n++ }
        }
        $prev = $c
    }
    return $n
}
function Get-SarifFirst([string]$Text, [string[]]$Patterns) {
    foreach ($p in $Patterns) { $m = [regex]::Match($Text, $p); if ($m.Success) { return [int]$m.Groups[1].Value } }
    return $null
}

$j = [System.IO.File]::ReadAllText($file) | ConvertFrom-Json
$fns = [ordered]@{}
foreach ($run in @($j.runs)) {
    if (-not $run) { continue }
    foreach ($r in @($run.results)) {
        if (-not $r) { continue }
        $rid = [string]$r.ruleId; $txt = [string]$r.message.text
        $rname = @($rid -split '[./:]')[-1]
        $key = "$rname $txt"
        if ($key -match '(?i)complexcondition|\bcondition\b') { continue }
        $field = if ($key -match '(?i)complex') { 'complexity' } elseif ($key -match '(?i)long.?method|long.?function|too many lines|lines of code|ncss|method.?length|\b(function|method|func)\b.{0,40}too long') { 'loc' } elseif ($key -match '(?i)parameter|too many arguments') { 'params' } else { '' }
        if (-not $field) { continue }
        $sig = $null
        if ($field -eq 'params') { $sig = [regex]::Match($txt, '(?i)\b(?:function|constructor)\s*([\w$]*)\s*\((.*)\)\s+has too many parameters') }
        $num = switch ($field) {
            'complexity' { Get-SarifFirst $txt @('(?i)complex\w*\D{0,30}?(\d+)') }   # v3.69.3: "too complex (14 > 10)" (ruff) também
            'loc' { Get-SarifFirst $txt @('(?i)too long\s*\((\d+)', '\((\d+)\s*>\s*\d+\)', '(?i)(?:lines?|length)\D{0,12}(\d+)', '(\d+)') }
            'params' { if ($sig -and $sig.Success) { Get-SarifParamCount $sig.Groups[2].Value } else { Get-SarifFirst $txt @('\((\d+)\s*>\s*\d+\)', '(\d+)') } }
        }
        if ($null -eq $num) { continue }
        $loc = @($r.locations)[0]; if (-not $loc -or -not $loc.physicalLocation) { continue }
        $uri = [string]$loc.physicalLocation.artifactLocation.uri; $line = [int]$loc.physicalLocation.region.startLine
        if (-not $uri) { continue }
        $k = "$uri|$line"
        if (-not $fns.Contains($k)) {
            $nm = [regex]::Match($txt, "['``""]([^'``""]*[A-Za-z_][^'``""]*)['``""]")   # o nome tem letra: o "set to '11'" do detekt não é nome
            $name = if ($sig -and $sig.Success) { $(if ($sig.Groups[1].Value) { $sig.Groups[1].Value } else { 'constructor' }) }
                    elseif ($nm.Success) { $nm.Groups[1].Value }
                    else { $dm = [regex]::Match($txt, '(?i)\bthe (?:function|method)\s+([A-Za-z_][\w$]*)'); if ($dm.Success) { $dm.Groups[1].Value } else { $rid } }
            $fns[$k] = [pscustomobject]@{ path = $uri; name = $name; line = $line; complexity = $null; loc = $null; params = $null }
        }
        $fns[$k].$field = [int]$num
    }
}
return [pscustomobject]@{ functions = @($fns.Values); edges = $null; clones = $null; duplicationPct = $null }
