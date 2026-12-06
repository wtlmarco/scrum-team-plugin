# Conversor do XML de métricas do Roslyn — Microsoft.CodeAnalysis.Metrics (`dotnet build /t:Metrics` ou `Metrics.exe`)
# (v3.69.3; standards/quality-measure.md §3). Cada <Method> com File e Line vira uma função: complexidade ciclomática,
# linhas (SourceLines; na versão antiga, LinesOfCode) e parâmetros contados na assinatura do Name, fora dos genéricos.
# Método sem File (versão antiga da ferramenta) fica fora: sem o arquivo, a medida não tem onde cair.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
# Solution com vários projetos: cada um grava o seu XML; todos os da pasta {dir} (e o {out}) entram.
$xmlFiles = @(); if (Test-Path -LiteralPath $Out -PathType Leaf) { $xmlFiles += $Out }
$xmlFiles += @(Get-ChildItem -LiteralPath $Dir -Recurse -Filter '*.xml' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
if (-not $xmlFiles.Count) { throw "as métricas do Roslyn não gravaram o XML em {out} nem em {dir} (dotnet build -t:Metrics e copie os *.Metrics.xml para {dir})" }

# Os parâmetros da assinatura: as vírgulas no nível zero entre o primeiro '(' e o último ')' (List<Dictionary<string, int>> conta 1).
function Get-RmParams([string]$Sig) {
    $a = $Sig.IndexOf('('); $b = $Sig.LastIndexOf(')')
    if ($a -lt 0 -or $b -le $a) { return $null }
    $in = $Sig.Substring($a + 1, $b - $a - 1).Trim()
    if (-not $in) { return 0 }
    $depth = 0; $n = 1
    foreach ($ch in $in.ToCharArray()) {
        if ($ch -eq '<' -or $ch -eq '(' -or $ch -eq '[') { $depth++ }
        elseif ($ch -eq '>' -or $ch -eq ')' -or $ch -eq ']') { $depth-- }
        elseif ($ch -eq ',' -and $depth -eq 0) { $n++ }
    }
    return $n
}

$fns = New-Object System.Collections.ArrayList
foreach ($xf in $xmlFiles) {
    $x = New-Object System.Xml.XmlDocument
    $x.Load($xf)
    foreach ($m in @($x.SelectNodes("//*[local-name()='Method']"))) {
        $path = [string]$m.GetAttribute('File'); if (-not $path) { continue }
        $sig = [string]$m.GetAttribute('Name')
        $met = @{}
        foreach ($mt in @($m.SelectNodes("*[local-name()='Metrics']/*[local-name()='Metric']"))) { $met[[string]$mt.GetAttribute('Name')] = $mt.GetAttribute('Value') }
        $cx = if ($met.ContainsKey('CyclomaticComplexity')) { [int]$met['CyclomaticComplexity'] } else { $null }
        $loc = if ($met.ContainsKey('SourceLines')) { [int]$met['SourceLines'] } elseif ($met.ContainsKey('LinesOfCode')) { [int]$met['LinesOfCode'] } else { $null }
        $head = if ($sig.IndexOf('(') -ge 0) { $sig.Substring(0, $sig.IndexOf('(')) } else { $sig }
        $name = (($head.Trim() -split '\s+')[-1] -split '\.')[-1]
        $ln = $m.GetAttribute('Line')
        [void]$fns.Add([pscustomobject]@{ path = $path; name = $name; line = $(if ($ln) { [int]$ln } else { 0 }); complexity = $cx; loc = $loc; params = (Get-RmParams $sig) })
    }
}
return [pscustomobject]@{ functions = @($fns); edges = $null; clones = $null; duplicationPct = $null }
