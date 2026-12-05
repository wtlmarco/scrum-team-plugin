# Conversor do formato ESLint JSON (v3.69.0; standards/quality-measure.md §3) — as funções de cada arquivo pelas regras
# complexity, max-lines-per-function e max-params. Para medir TODA função (e não só as que passam do limite), o perfil de stack
# roda o ESLint com o limite em 0 (ex.: --rule "complexity: [warn, 0]"); a régua aplica o limite de §4.4.
# Devolve @{ functions; edges = $null; clones = $null; duplicationPct = $null }; o caminho é o que a ferramenta gravou (o
# quality-lib.ps1 o torna relativo à raiz).
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Out -PathType Leaf)) { throw "o ESLint não gravou $Out (use -f json -o {out})" }
$raw = [System.IO.File]::ReadAllText($Out)
$s = $raw.IndexOf('['); if ($s -gt 0) { $raw = $raw.Substring($s) }   # aviso impresso antes do JSON
$j = $raw | ConvertFrom-Json
$fns = [ordered]@{}
foreach ($f in @($j)) {
    if (-not $f -or -not $f.filePath) { continue }
    foreach ($m in @($f.messages)) {
        if (-not $m) { continue }
        $rid = [string]$m.ruleId; $txt = [string]$m.message
        $field = switch -Regex ($rid) { '(^|/)complexity$' { 'complexity' } '(^|/)max-lines-per-function$' { 'loc' } '(^|/)max-params$' { 'params' } default { '' } }
        if (-not $field) { continue }
        $num = [regex]::Match($txt, $(switch ($field) { 'complexity' { '(?i)complexity of (\d+)' } 'loc' { '(?i)too many lines \((\d+)\)' } default { '(?i)too many parameters \((\d+)\)' } }))
        if (-not $num.Success) { continue }
        $k = "$($f.filePath)|$($m.line)"
        if (-not $fns.Contains($k)) {
            $nm = [regex]::Match($txt, "'([^']+)'"); $desc = ($txt -split '\s+has\s+')[0]
            $fns[$k] = [pscustomobject]@{ path = [string]$f.filePath; name = $(if ($nm.Success) { $nm.Groups[1].Value } else { $desc }); line = [int]$m.line; complexity = $null; loc = $null; params = $null }
        }
        $fns[$k].$field = [int]$num.Groups[1].Value
    }
}
return [pscustomobject]@{ functions = @($fns.Values); edges = $null; clones = $null; duplicationPct = $null }
