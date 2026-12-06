# Conversor do formato SARIF 2.1 (v3.69.0; standards/quality-measure.md §3) — o formato comum de analisadores de várias
# linguagens (analisadores do .NET, detekt, PMD, ruff, golangci-lint e outros). Lê as funções pelos achados de complexidade, de tamanho de função
# e de parâmetros: o número vem da mensagem. Achado de outra regra não entra na medida (ele é do lint, Q7).
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$file = $null
if (Test-Path -LiteralPath $Out -PathType Leaf) { $file = $Out }
else { $c = @(Get-ChildItem -LiteralPath $Dir -Recurse -Include '*.sarif', '*.sarif.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1); if ($c.Count) { $file = $c[0].FullName } }
if (-not $file) { throw "o analisador não gravou o SARIF em {out} nem em {dir}" }
$j = [System.IO.File]::ReadAllText($file) | ConvertFrom-Json
$fns = [ordered]@{}
foreach ($run in @($j.runs)) {
    if (-not $run) { continue }
    foreach ($r in @($run.results)) {
        if (-not $r) { continue }
        $rid = [string]$r.ruleId; $txt = [string]$r.message.text
        $field = if ("$rid $txt" -match '(?i)complex') { 'complexity' } elseif ("$rid $txt" -match '(?i)long.?method|long.?function|too many lines|lines of code|ncss|method.?length|\b(function|method|func)\b.{0,40}too long') { 'loc' } elseif ("$rid $txt" -match '(?i)parameter|too many arguments') { 'params' } else { '' }
        if (-not $field) { continue }
        $num = [regex]::Match($txt, $(if ($field -eq 'complexity') { '(?i)complex\w*\D{0,30}?(\d+)' } else { '(\d+)' }))   # v3.69.3: "too complex (14 > 10)" (ruff) também
        if (-not $num.Success) { continue }
        $loc = @($r.locations)[0]; if (-not $loc -or -not $loc.physicalLocation) { continue }
        $uri = [string]$loc.physicalLocation.artifactLocation.uri; $line = [int]$loc.physicalLocation.region.startLine
        if (-not $uri) { continue }
        $k = "$uri|$line"
        if (-not $fns.Contains($k)) {
            $nm = [regex]::Match($txt, "['``""]([^'``""]+)['``""]")
            $fns[$k] = [pscustomobject]@{ path = $uri; name = $(if ($nm.Success) { $nm.Groups[1].Value } else { $rid }); line = $line; complexity = $null; loc = $null; params = $null }
        }
        $fns[$k].$field = [int]$num.Groups[1].Value
    }
}
return [pscustomobject]@{ functions = @($fns.Values); edges = $null; clones = $null; duplicationPct = $null }
