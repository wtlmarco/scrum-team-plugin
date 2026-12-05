# Conversor do formato jscpd JSON (v3.69.0; standards/quality-measure.md §3) — os blocos duplicados e o percentual do
# projeto. O jscpd grava jscpd-report.json na pasta de --output ({dir}); {out} também vale, se o comando o usar.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$file = $null
if (Test-Path -LiteralPath $Out -PathType Leaf) { $file = $Out }
elseif (Test-Path -LiteralPath (Join-Path $Dir 'jscpd-report.json')) { $file = Join-Path $Dir 'jscpd-report.json' }
else { $c = @(Get-ChildItem -LiteralPath $Dir -Recurse -Filter '*.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1); if ($c.Count) { $file = $c[0].FullName } }
if (-not $file) { throw "o jscpd não gravou o relatório (use --reporters json --output {dir})" }
$j = [System.IO.File]::ReadAllText($file) | ConvertFrom-Json
$clones = New-Object System.Collections.ArrayList
foreach ($d in @($j.duplicates)) {
    if (-not $d -or -not $d.firstFile -or -not $d.secondFile) { continue }
    $a = $d.firstFile; $b = $d.secondFile
    $lines = if ($d.lines) { [int]$d.lines } else { [int]$a.end - [int]$a.start + 1 }
    [void]$clones.Add([pscustomobject]@{
        lines = $lines; tokens = [int]$d.tokens
        a = [pscustomobject]@{ path = [string]$a.name; start = [int]$a.start; end = [int]$a.end }
        b = [pscustomobject]@{ path = [string]$b.name; start = [int]$b.start; end = [int]$b.end }
    })
}
$pct = $null
if ($j.statistics -and $j.statistics.total -and $null -ne $j.statistics.total.percentage) { $pct = [math]::Round([double]$j.statistics.total.percentage, 2) }
return [pscustomobject]@{ functions = $null; edges = $null; clones = @($clones); duplicationPct = $pct }
