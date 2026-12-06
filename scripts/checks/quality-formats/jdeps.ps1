# Conversor da saída do jdeps (JDK) — as arestas entre classes (`jdeps -verbose:class`) ou entre pacotes (padrão), em texto
# ou em DOT (`-dotoutput {dir}`) (v3.69.3; standards/quality-measure.md §3). Java e Kotlin compilados. As pontas saem com o
# nome com ponto (com.app.vendas.Pedido); o plugin as resolve para o arquivo pelo caminho, como na varredura de import (a
# classe interna Pedido$Item cai no Pedido; o pacote, num arquivo da pasta dele). Classe do JDK ou de biblioteca não resolve
# e fica fora.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$srcs = @()
if (Test-Path -LiteralPath $Out -PathType Leaf) { $srcs += $Out }
$srcs += @(Get-ChildItem -LiteralPath $Dir -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '(?i)\.(dot|txt|out)$' -and $_.Name -notmatch '(?i)^summary\.dot$' } | ForEach-Object { $_.FullName })
if (-not $srcs.Count) { throw "o jdeps não gravou a saída em {out} nem em {dir} (jdeps -verbose:class … > {out}, ou -dotoutput {dir})" }
$edges = New-Object System.Collections.ArrayList; $seen = @{}
foreach ($s in $srcs) {
    foreach ($l in [System.IO.File]::ReadAllLines($s)) {
        $m = [regex]::Match($l, '^\s*"([\w.$]+)[^"]*"\s*->\s*"([\w.$]+)')                 # DOT
        if (-not $m.Success) { $m = [regex]::Match($l, '^\s+([\w.$]+)\s+->\s+([\w.$]+)') } # texto (as linhas da dependência vêm recuadas)
        if (-not $m.Success) { continue }
        $a = ($m.Groups[1].Value -split '\$')[0]; $b = ($m.Groups[2].Value -split '\$')[0]
        if ($a -eq $b -or $b -match '^(java|javax|jdk|sun|kotlin|kotlinx)\.' -or -not $a.Contains('.')) { continue }
        if ($seen.ContainsKey("$a>$b")) { continue }
        $seen["$a>$b"] = 1; [void]$edges.Add([pscustomobject]@{ from = $a; to = $b; dotted = $true })
    }
}
return [pscustomobject]@{ functions = $null; edges = @($edges); clones = $null; duplicationPct = $null }
