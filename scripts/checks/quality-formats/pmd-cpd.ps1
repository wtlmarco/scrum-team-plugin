# Conversor do formato XML do CPD, o detector de duplicação do PMD (v3.69.3; standards/quality-measure.md §3) — Java, Kotlin,
# C#, Go, Python e outras linguagens que o CPD lê (`pmd cpd --format xml`). Cada <duplication> vira um clone por par: com três
# ou mais ocorrências, a primeira com cada uma das outras. O CPD não dá o percentual do projeto (Q8 fica com o jscpd ou sem
# medida). A versão antiga não grava `endline`: o fim é a linha inicial + linhas − 1.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$file = $null
if (Test-Path -LiteralPath $Out -PathType Leaf) { $file = $Out }
else { $c = @(Get-ChildItem -LiteralPath $Dir -Recurse -Filter '*.xml' -File -ErrorAction SilentlyContinue | Select-Object -First 1); if ($c.Count) { $file = $c[0].FullName } }
if (-not $file) { throw "o CPD não gravou o XML em {out} nem em {dir} (use --format xml)" }
$txt = [System.IO.File]::ReadAllText($file)
$i0 = $txt.IndexOf('<'); if ($i0 -gt 0) { $txt = $txt.Substring($i0) }   # o CPD imprime aviso antes do XML quando a saída é redirecionada
$x = New-Object System.Xml.XmlDocument
$x.LoadXml($txt)
$clones = New-Object System.Collections.ArrayList
foreach ($d in @($x.SelectNodes("//*[local-name()='duplication']"))) {
    $lines = [int]$d.GetAttribute('lines'); $tokens = [int]$d.GetAttribute('tokens')
    $occ = @()
    foreach ($f in @($d.SelectNodes("*[local-name()='file']"))) {
        $st = [int]$f.GetAttribute('line'); $en = $f.GetAttribute('endline')
        $occ += [pscustomobject]@{ path = [string]$f.GetAttribute('path'); start = $st; end = $(if ($en) { [int]$en } else { $st + $lines - 1 }) }
    }
    for ($k = 1; $k -lt $occ.Count; $k++) { [void]$clones.Add([pscustomobject]@{ lines = $lines; tokens = $tokens; a = $occ[0]; b = $occ[$k] }) }
}
return [pscustomobject]@{ functions = $null; edges = $null; clones = @($clones); duplicationPct = $null }
