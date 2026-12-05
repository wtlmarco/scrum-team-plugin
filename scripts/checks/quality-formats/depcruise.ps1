# Conversor do formato dependency-cruiser JSON (v3.69.0; standards/quality-measure.md §3) — as arestas de import entre
# arquivos do projeto (sem módulo do Node, sem pacote de node_modules, sem o que não resolveu). As dependências por módulo,
# os ciclos e os anéis o quality-lib.ps1 calcula a partir delas.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Out -PathType Leaf)) { throw "o dependency-cruiser não gravou $Out (use -T json > {out})" }
$raw = [System.IO.File]::ReadAllText($Out)
$s = $raw.IndexOf('{'); if ($s -gt 0) { $raw = $raw.Substring($s) }
$j = $raw | ConvertFrom-Json
$edges = New-Object System.Collections.ArrayList
foreach ($m in @($j.modules)) {
    if (-not $m -or -not $m.source -or [string]$m.source -match '(^|/)node_modules/') { continue }
    foreach ($d in @($m.dependencies)) {
        if (-not $d -or -not $d.resolved) { continue }
        if ($d.coreModule -or $d.couldNotResolve -or [string]$d.resolved -match '(^|/)node_modules/') { continue }
        [void]$edges.Add([pscustomobject]@{ from = [string]$m.source; to = [string]$d.resolved })
    }
}
return [pscustomobject]@{ functions = $null; edges = @($edges); clones = $null; duplicationPct = $null }
