# Conversor da saída de escape (v3.69.0; standards/quality-measure.md §3): um comando do projeto que já grava em {out} um JSON
# no formato comum — files[].functions, edges, clones e duplication.pct. Qualquer tecnologia sem conversor entra por aqui.
# Parte ausente no JSON fica ausente na medida (não vira "zero"); "edges": [] é medida, e diz que não há aresta.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Out -PathType Leaf)) { throw "o comando custom não gravou $Out no formato do standards/quality-measure.md" }
$j = [System.IO.File]::ReadAllText($Out) | ConvertFrom-Json
$fns = $null
if ($j.PSObject.Properties['files']) {
    $fns = New-Object System.Collections.ArrayList
    foreach ($f in @($j.files)) {
        if (-not $f -or -not $f.PSObject.Properties['functions']) { continue }
        foreach ($x in @($f.functions)) { if ($x) { [void]$fns.Add([pscustomobject]@{ path = [string]$f.path; name = [string]$x.name; line = [int]$x.line; complexity = $x.complexity; loc = $x.loc; params = $x.params }) } }
    }
}
# Atribuição direta: a lista vazia que passa por um "if" vira $null no PowerShell, e "edges": [] é medida.
$edges = $null; if ($j.PSObject.Properties['edges']) { $edges = @(@($j.edges) | Where-Object { $_ }) }
$clones = $null; if ($j.PSObject.Properties['clones']) { $clones = @(@($j.clones) | Where-Object { $_ }) }
$pct = $null; if ($j.PSObject.Properties['duplication'] -and $j.duplication -and $null -ne $j.duplication.pct) { $pct = [double]$j.duplication.pct }
$fl = $null; if ($null -ne $fns) { $fl = @($fns) }
return [pscustomobject]@{ functions = $fl; edges = $edges; clones = $clones; duplicationPct = $pct }
