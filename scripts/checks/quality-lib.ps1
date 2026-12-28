# Medida de qualidade comum a toda stack (v3.69.0) — standards/quality-measure.md. Carregado (dot-source) pelo quality.ps1 e
# pelo gate.ps1, depois do lib.ps1 (usa Read-Text, Get-Tables, Clean-Cell, Get-LabelValue, Test-Placeholder,
# Get-ToolingPaths, Get-TreeIgnore, ConvertTo-GlobRegex, Get-CurrentSprint, Get-QualityDir, Invoke-ProjectCommand,
# Get-WorkTree e $script:TestPathRe).
#   Invoke-QmMeasure          arquivos de produção + linhas + módulo (SDD 03 §Módulos e §Mapa provisório) + anel (Ficha
#                             V1–V4) + ferramentas de guards.json → quality.measure (conversores em quality-formats/) +
#                             varredura de import → measure.json
#   Get-QmRows                Q1 (arestas × anéis), Q6 (funções), Q8 (duplicação), Q25–Q29 — com a régua e o calendário
#   New-QmBaseline            a régua (baseline.json) a partir de uma medida
#   Write-QmGrowth            o relatório de crescimento (growth.md): medida × régua, por módulo
#   Update-QmBaselineOnGate   o portão aprovado vira a nova régua
# Origem: plano v3.69 (melhorias/plano-v3.69.0-regua-de-qualidade.md), decisões do stakeholder de 05/12/2026.

$script:QmDefaults = [ordered]@{ fileLoc = 300; fanOut = 9; cloneLines = 30; cloneTokens = 100; complexity = 10; functionLoc = 50; params = 4 }
$script:QmLayerRank = @{ dominio = 0; aplicacao = 1; adaptadores = 2; borda = 3 }
$script:QmLayerOf = @{ 'V1' = 'dominio'; 'V2' = 'aplicacao'; 'V3' = 'adaptadores'; 'V4' = 'borda' }
$script:QmFormatsDir = Join-Path $PSScriptRoot 'quality-formats'
$script:QmCodeExt = '(?i)\.(kt|kts|java|scala|cs|fs|vb|ts|tsx|js|jsx|mjs|cjs|vue|svelte|py|go|rb|php|swift|dart|rs|c|cc|cpp|h|hpp)$'
$script:QmJsExt = '(?i)\.(ts|tsx|js|jsx|mjs|cjs|vue|svelte)$'
$script:QmJsResolve = @('.ts', '.tsx', '.js', '.jsx', '.mjs', '.cjs', '.vue', '.svelte')
# Varredura de import sem ferramenta: o padrão por linguagem (o grupo que casar é o nome importado). 'path' resolve pelo
# caminho (JS/TS); 'dotted' resolve o nome com ponto (pacote, namespace, módulo) pelo sufixo do caminho do arquivo ou da pasta.
$script:QmImportRe = @(
    @{ Ext = $script:QmJsExt; Kind = 'path'; Re = '(?m)(?:\bimport\s+(?:type\s+)?(?:[^''";]*?\s+from\s+)?|\bexport\s+[^''";]*?\s+from\s+|\brequire\s*\(\s*|\bimport\s*\(\s*)[''"]([^''"\r\n]+)[''"]' }
    @{ Ext = '(?i)\.(kt|kts|java|scala)$'; Kind = 'dotted'; Re = '(?m)^\s*import\s+(?:static\s+)?([\w.]+)' }
    @{ Ext = '(?i)\.cs$'; Kind = 'dotted'; Re = '(?m)^\s*(?:global\s+)?using\s+(?:static\s+)?([\w.]+)\s*;' }
    @{ Ext = '(?i)\.py$'; Kind = 'dotted'; Re = '(?m)^\s*(?:from\s+\.*([\w.]+)\s+import|import\s+([\w.]+))' }
    # v3.69.3: Go — import simples e em bloco; o caminho resolve pelo module do go.mod (o resto é a pasta do pacote).
    @{ Ext = '(?i)\.go$'; Kind = 'gomod'; Re = '(?s)\bimport\s*\((.*?)\)|\bimport\s+(?:[\w.]+\s+)?"([^"]+)"' }
)

# ---------------- utilitários ----------------

function QmArr($X) { return @(@($X) | Where-Object { $null -ne $_ }) }
# A lista volta inteira (a vazia também): "edges": [] é medida, $null é ausência.
function Get-QmProp($O, [string]$Name) {
    if ($null -eq $O) { return $null }
    $v = $null
    if ($O -is [System.Collections.IDictionary]) { if ($O.Contains($Name)) { $v = $O[$Name] } }
    else { $p = $O.PSObject.Properties[$Name]; if ($p) { $v = $p.Value } }
    if ($v -is [array]) { return , $v }
    return $v
}
function Get-QmNames($O) {
    if ($null -eq $O) { return @() }
    if ($O -is [System.Collections.IDictionary]) { return @($O.Keys) }
    return @($O.PSObject.Properties | ForEach-Object { $_.Name })
}
function Get-QmNow { return (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') }

# As formas da raiz (o nome curto do Windows, o longo, o caminho absoluto) — a ferramenta grava qualquer uma delas.
function Set-QmRoot([string]$Root) {
    $f = @(($Root -replace '\\', '/').TrimEnd('/'))
    try { $f += ((Get-Item -LiteralPath $Root).FullName -replace '\\', '/').TrimEnd('/') } catch { }
    try { $f += ([System.IO.Path]::GetFullPath($Root) -replace '\\', '/').TrimEnd('/') } catch { }
    $script:QmRootForms = @($f | Where-Object { $_ } | Select-Object -Unique)
}
function ConvertTo-QmRel([string]$P) {
    if (-not $P) { return '' }
    $s = [string]$P
    if ($s -match '^file:') { try { $s = ([uri]$s).LocalPath } catch { $s = $s -replace '^file:/+', '' } }
    $s = $s -replace '\\', '/'
    foreach ($r in @($script:QmRootForms)) { if ($r -and $s.StartsWith($r + '/', [System.StringComparison]::OrdinalIgnoreCase)) { return $s.Substring($r.Length + 1) } }
    return ($s -replace '^\./', '')
}

function Get-QmLimits($Q) {
    $l = [ordered]@{}; foreach ($k in $script:QmDefaults.Keys) { $l[$k] = $script:QmDefaults[$k] }
    $ql = Get-QmProp $Q 'limits'
    foreach ($k in (Get-QmNames $ql)) {
        if (-not $l.Contains($k)) { continue }
        try { $v = [double](Get-QmProp $ql $k); if ($v -gt 0 -and $v -lt $l[$k]) { $l[$k] = $v } } catch { }   # só aperta (§4.4)
    }
    return $l
}

# ---------------- SDD técnico: módulos e anéis ----------------

function Find-QmArchitectureDoc([string]$Root, $Q) {
    $own = [string](Get-QmProp $Q 'architectureDoc')
    if ($own -and (Test-Path -LiteralPath (Join-Path $Root $own))) { return ($own -replace '\\', '/') }
    $dirs = @()
    $board = Join-Path $Root '.team-project/sprints/0/foundation.md'
    if (Test-Path -LiteralPath $board) { $v = Clean-Cell ([string](Get-LabelValue (Read-Text $board) 'Diretório do SDD')); if ($v -and -not (Test-Placeholder $v)) { $dirs += $v } }
    $readme = Join-Path $Root '.team-project/README.md'
    if (Test-Path -LiteralPath $readme) { $m = [regex]::Match((Read-Text $readme), '\*\*Diretório de produto:\*\*\s*`?([^`\s]+)`?'); if ($m.Success -and $m.Groups[1].Value -notmatch '<') { $dirs += $m.Groups[1].Value } }
    $dirs += 'docs'
    foreach ($d in $dirs) {
        $full = Join-Path $Root (([string]$d).TrimEnd('/', '\'))
        if (-not (Test-Path -LiteralPath $full -PathType Container)) { continue }
        $md = @(Get-ChildItem -LiteralPath $full -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue)
        $hit = @($md | Where-Object { $_.Name -match '^03-' } | Sort-Object { $_.FullName.Length } | Select-Object -First 1)
        if (-not $hit.Count) { $hit = @($md | Where-Object { $_.BaseName -match '(?i)architect|arquitet' } | Sort-Object { $_.FullName.Length } | Select-Object -First 1) }
        if ($hit.Count) { return (ConvertTo-QmRel $hit[0].FullName) }
    }
    return ''
}

# v3.73.1: o 05 (modelo de API), para a Q30. guards.json → quality.apiDoc vence; senão, o 05-*.md da pasta do 03 (ou de
# docs/), ou o .md de nome api/contrato. Sem ele, a Q30 compara a OpenAPI com nada (toda rota "só na OpenAPI").
function Find-QmApiDoc([string]$Root, $Q, [string]$ArchDoc) {
    $own = [string](Get-QmProp $Q 'apiDoc')
    if ($own -and (Test-Path -LiteralPath (Join-Path $Root $own))) { return ($own -replace '\\', '/') }
    $dirs = @(); if ($ArchDoc) { $dirs += (Split-Path (Join-Path $Root $ArchDoc) -Parent) }
    $dirs += (Join-Path $Root 'docs')
    foreach ($d in $dirs) {
        if (-not (Test-Path -LiteralPath $d -PathType Container)) { continue }
        $md = @(Get-ChildItem -LiteralPath $d -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue)
        $hit = @($md | Where-Object { $_.Name -match '^05-' } | Sort-Object { $_.FullName.Length } | Select-Object -First 1)
        if (-not $hit.Count) { $hit = @($md | Where-Object { $_.BaseName -match '(?i)(^|-)api(-|$)|contrat' } | Sort-Object { $_.FullName.Length } | Select-Object -First 1) }
        if ($hit.Count) { return (ConvertTo-QmRel $hit[0].FullName) }
    }
    return ''
}

# O texto de uma seção (do título até o próximo título do mesmo nível ou acima), sem contar títulos dentro de bloco de código.
function Get-QmSection([string]$Text, [string]$TitleRe) {
    $out = New-Object System.Collections.ArrayList; $lvl = 0; $fence = $false
    foreach ($ln in ($Text -split "`r?`n")) {
        if ($ln -match '^\s*```') { $fence = -not $fence }
        $h = if (-not $fence) { [regex]::Match($ln, '^(#{1,6})\s+(.+?)\s*#*\s*$') } else { $null }
        if ($lvl) {
            if ($h -and $h.Success -and $h.Groups[1].Value.Length -le $lvl) { break }
            [void]$out.Add($ln); continue
        }
        if ($h -and $h.Success -and ($h.Groups[2].Value -creplace '^\d+[a-z]?(\.\d+)*\.?\s+', '') -match $TitleRe) { $lvl = $h.Groups[1].Value.Length }
    }
    return ($out -join "`n")
}
function Get-QmCol($Header, [string]$Re) { $h = @($Header); for ($i = 0; $i -lt $h.Count; $i++) { if ([string]$h[$i] -match $Re) { return $i } }; return -1 }

# O mapa de módulos do 03: §Módulos (definitivo) e §Mapa provisório (com o DT). O prefixo mais longo vence.
function Get-QmModuleMap([string]$DocText) {
    $map = New-Object System.Collections.ArrayList
    $specs = @(
        @{ Re = '(?i)^m[óo]dulos\b'; Prov = $false; Path = '(?i)pasta|caminho|path|diret'; Mod = '(?i)m[óo]dulo' }
        @{ Re = '(?i)^mapa\s+provis'; Prov = $true; Path = '(?i)caminho|pasta|arquivo|path'; Mod = '(?i)m[óo]dulo' }
    )
    foreach ($sp in $specs) {
        foreach ($t in (Get-Tables (Get-QmSection $DocText $sp.Re))) {
            $iP = Get-QmCol $t.Header $sp.Path; $iM = Get-QmCol $t.Header $sp.Mod; $iD = Get-QmCol $t.Header '(?i)d[ée]bito|^dt\b'
            if ($iP -lt 0 -or $iM -lt 0 -or $iP -eq $iM) { continue }
            foreach ($r in $t.Rows) {
                $cells = @($r); if ($cells.Count -le [Math]::Max($iP, $iM)) { continue }
                $mod = Clean-Cell ([string]$cells[$iM]); if (-not $mod -or (Test-Placeholder $mod)) { continue }
                $dt = ''; if ($sp.Prov -and $iD -ge 0 -and $cells.Count -gt $iD) { $dm = [regex]::Match([string]$cells[$iD], 'DT-\d+'); if ($dm.Success) { $dt = $dm.Value } }
                foreach ($p0 in ([string]$cells[$iP] -split '[,;·]')) {
                    $p = ((Clean-Cell $p0) -replace '\\', '/' -replace '^\./', '').Trim()
                    if (-not $p -or (Test-Placeholder $p) -or $p -match '(?i)^n[ãa]o se aplica') { continue }
                    [void]$map.Add([pscustomobject]@{ path = $p; module = $mod; provisional = $sp.Prov; dt = $dt })
                }
            }
        }
    }
    return @($map | Sort-Object { $_.path.Length } -Descending)
}
function Get-QmModuleOf([string]$Path, $Map) {
    foreach ($e in @($Map)) {
        $p = [string]$e.path
        if ($p.EndsWith('/')) { if ($Path.StartsWith($p, [System.StringComparison]::OrdinalIgnoreCase)) { return $e } }
        elseif ($Path -ieq $p -or $Path.StartsWith($p + '/', [System.StringComparison]::OrdinalIgnoreCase)) { return $e }
    }
    return $null
}

# Os anéis pelos nomes reais da Ficha (V1–V4) e o "não aplicável" de V6, V9 e V13 (o substituto escrito).
function Get-QmFicha([string]$DocText) {
    $L = [ordered]@{ dominio = @(); aplicacao = @(); adaptadores = @(); borda = @() }; $na = [ordered]@{}
    foreach ($t in (Get-Tables $DocText)) {
        foreach ($r in $t.Rows) {
            $cells = @($r); if ($cells.Count -lt 2) { continue }
            $id = Clean-Cell ([string]$cells[0])
            $val = [string]$cells[$cells.Count - 1]
            # A linha única "V1–V4" dos perfis de stack: os quatro anéis na ordem, separados por "·".
            if ($id -match '^V1\s*[–-]\s*V4$') {
                $parts = @($val -split '·'); $ks = @('dominio', 'aplicacao', 'adaptadores', 'borda')
                for ($pi = 0; $pi -lt [Math]::Min(4, $parts.Count); $pi++) { $tm = [regex]::Match($parts[$pi], '`([^`]+)`'); if ($tm.Success) { $x = (($tm.Groups[1].Value -replace '\\', '/').Trim()).Trim('/'); if ($x -and -not (Test-Placeholder $x)) { $L[$ks[$pi]] += $x } } }
                continue
            }
            if ($id -notmatch '^V\d{1,2}$') { continue }
            if ($id -in 'V6', 'V9', 'V13', 'V23' -and (Clean-Cell $val) -match '(?i)n[ãa]o\s+(se\s+)?aplic') { $na[$id] = (Clean-Cell $val) }
            if (-not $script:QmLayerOf.ContainsKey($id)) { continue }
            $toks = @([regex]::Matches($val, '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value })
            if (-not $toks.Count) { $toks = @([regex]::Matches((Clean-Cell $val), '[\w.@-]+(?:/[\w.@-]+)+/?|[\w-]+(?:\.[\w-]+)+') | ForEach-Object { $_.Value }) }
            $k = $script:QmLayerOf[$id]
            foreach ($tk in $toks) {
                $x = (([string]$tk -replace '\\', '/').Trim()).Trim('/')
                if (-not $x -or (Test-Placeholder $x)) { continue }
                $L[$k] += $x; if ($x -notmatch '/' -and $x -match '\.') { $L[$k] += ($x -replace '\.', '/') }
            }
        }
    }
    return @{ Layers = $L; NA = $na }
}
function Get-QmLayerOf([string]$Path, $Layers) {
    $best = ''; $bestLen = 0
    foreach ($k in (Get-QmNames $Layers)) {
        foreach ($tk in (QmArr (Get-QmProp $Layers $k))) {
            $t = [string]$tk
            $hit = $Path.StartsWith($t + '/', [System.StringComparison]::OrdinalIgnoreCase) -or $Path.IndexOf('/' + $t + '/', [System.StringComparison]::OrdinalIgnoreCase) -ge 0
            if ($hit -and $t.Length -gt $bestLen) { $best = $k; $bestLen = $t.Length }
        }
    }
    return $best
}

# ---------------- arquivos, linhas e arestas ----------------

function Get-QmSourceFiles([string]$Root, $G, $Q) {
    $qr = QmArr (Get-QmProp $Q 'sourceRoots'); $gr = QmArr (Get-QmProp $G 'sourceRoots')
    $roots = if ($qr.Count) { $qr } elseif ($gr.Count) { $gr } else { @('src') }
    $tool = @(Get-ToolingPaths $Root | ForEach-Object { ConvertTo-GlobRegex $_ } | Where-Object { $_ })
    $ign = @(Get-TreeIgnore $Root | ForEach-Object { ConvertTo-GlobRegex $_ } | Where-Object { $_ })
    $seen = @{}; $out = New-Object System.Collections.ArrayList
    foreach ($r in $roots) {
        $rr = (([string]$r -replace '\\', '/').Trim()).TrimEnd('/')
        if ($rr -match '[*?]') { $rr = ($rr -split '/[^/]*[*?]')[0] }
        $d = Join-Path $Root $rr
        if (-not $rr -or -not (Test-Path -LiteralPath $d -PathType Container)) { continue }
        foreach ($f in @(Get-ChildItem -LiteralPath $d -Recurse -File -ErrorAction SilentlyContinue)) {
            if ($f.Name -notmatch $script:QmCodeExt -or $f.Name -match '(?i)\.(min|d)\.(js|ts)$') { continue }
            $rel = ConvertTo-QmRel $f.FullName
            if ($seen.ContainsKey($rel) -or $rel -match '(^|/)(build|bin|obj|node_modules|dist|generated|out|target|coverage|\.[^/]+)/' -or $rel -match $script:TestPathRe) { continue }
            if (@($tool | Where-Object { $rel -match $_ }).Count -or @($ign | Where-Object { $rel -match $_ }).Count) { continue }
            $seen[$rel] = $true; [void]$out.Add($rel)
        }
    }
    return @($out | Sort-Object)
}
function Get-QmLoc([string]$Full) { $n = 0; foreach ($l in [System.IO.File]::ReadAllLines($Full)) { if ($l.Trim().Length) { $n++ } }; return $n }

function Resolve-QmImport([string]$Spec, [string]$Dir, [string]$Kind, $Set, $Suf, $Aliases) {
    $s = $Spec.Trim()
    $isPath = $Kind -eq 'path' -or ($Kind -eq 'auto' -and ($s -match '/' -or $s -match '^\.{1,2}/'))
    if ($isPath) {
        foreach ($a in @($Aliases)) { if ($s.StartsWith($a[0])) { $s = $a[1].TrimEnd('/') + '/' + $s.Substring($a[0].Length).TrimStart('/'); break } }
        $base = if ($s -match '^\.{1,2}(/|$)') { if ($Dir) { "$Dir/$s" } else { $s } } else { $s }
        $parts = New-Object System.Collections.ArrayList
        foreach ($p in ($base -split '/')) {
            if ($p -eq '' -or $p -eq '.') { continue }
            if ($p -eq '..') { if ($parts.Count) { $parts.RemoveAt($parts.Count - 1) }; continue }
            [void]$parts.Add($p)
        }
        $n = (($parts -join '/')).ToLowerInvariant()
        if (-not $n) { return '' }
        $cands = @($n) + @($script:QmJsResolve | ForEach-Object { $n + $_ }) + @($script:QmJsResolve | ForEach-Object { "$n/index$_" })
        foreach ($c in $cands) { if ($Set.ContainsKey($c)) { return $Set[$c] } }
        return ''
    }
    $d = ((($s.Trim('.') -replace '\.\*$', '').ToLowerInvariant()) -replace '\.', '/').Trim('/')
    if (-not $d) { return '' }
    # Do nome mais longo ao mais curto (com.app.domain.Order → com/app/domain/order, depois o pacote), nunca um segmento só.
    $segs = @($d -split '/')
    for ($i = $segs.Count; $i -ge 2; $i--) { $k = ($segs[0..($i - 1)] -join '/'); if ($Suf.ContainsKey($k)) { return $Suf[$k] } }
    return ''
}
# As arestas pela varredura dos imports: @{ Edges; Scanned (arquivos que alguma regra cobriu) }.
# v3.69.3: o import do Go — com o module do go.mod, o resto do caminho é a pasta do pacote (um arquivo dela); sem go.mod, o
# sufixo de pasta mais longo, com dois segmentos ou mais. A biblioteca padrão e a de fora não resolvem.
function Resolve-QmGoImport([string]$Spec, $Go, $Dirs, $Suf) {
    $s = $Spec.Trim().ToLowerInvariant()
    if ($Go -and $Go.Module) {
        $mod = ([string]$Go.Module).ToLowerInvariant()
        if ($s -eq $mod) { $k = $Go.Prefix.TrimEnd('/').ToLowerInvariant(); if ($Dirs.ContainsKey($k)) { return $Dirs[$k] }; return '' }
        if ($s.StartsWith($mod + '/')) { $k = ($Go.Prefix + $s.Substring($mod.Length + 1)).ToLowerInvariant(); if ($Dirs.ContainsKey($k)) { return $Dirs[$k] }; return '' }
        return ''
    }
    $segs = @($s -split '/')
    for ($i = 0; $i -le $segs.Count - 2; $i++) { $k = ($segs[$i..($segs.Count - 1)] -join '/'); if ($Suf.ContainsKey($k)) { return $Suf[$k] } }
    return ''
}
# v3.69.3: o índice dos caminhos — Set (caminho exato), Suf (sufixo do caminho e das pastas, para o nome com ponto) e Dirs
# (a pasta → um arquivo dela, para o pacote do Go). Serve à varredura e às arestas com nome com ponto de um conversor (jdeps).
function Get-QmPathIndex([string[]]$Files) {
    $set = @{}; $suf = @{}; $dirs = @{}
    foreach ($f in $Files) {
        $set[$f.ToLowerInvariant()] = $f
        $segs = @((($f -replace '\.[^./]+$', '').ToLowerInvariant()) -split '/')
        for ($i = $segs.Count - 1; $i -ge 0; $i--) {
            $k = ($segs[$i..($segs.Count - 1)] -join '/')
            foreach ($kk in @($k, ($k -replace '\.', '/'))) { if (-not $suf.ContainsKey($kk)) { $suf[$kk] = $f } }
        }
        if ($segs.Count -ge 2) {
            $ds = @($segs[0..($segs.Count - 2)])
            for ($i = $ds.Count - 1; $i -ge 0; $i--) {
                $k = ($ds[$i..($ds.Count - 1)] -join '/')
                foreach ($kk in @($k, ($k -replace '\.', '/'))) { if (-not $suf.ContainsKey($kk)) { $suf[$kk] = $f } }
            }
            $dk = ($ds -join '/'); if (-not $dirs.ContainsKey($dk)) { $dirs[$dk] = $f }
        }
    }
    return @{ Set = $set; Suf = $suf; Dirs = $dirs }
}
# v3.69.3: o module do go.mod (na raiz ou numa pasta do primeiro nível): @{ Module; Prefix (a pasta do go.mod, com '/') }.
function Get-QmGoModule([string]$Root) {
    $cands = @(Join-Path $Root 'go.mod') + @(Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'go.mod' })
    foreach ($c in $cands) {
        if (-not (Test-Path -LiteralPath $c -PathType Leaf)) { continue }
        $m = [regex]::Match([System.IO.File]::ReadAllText($c), '(?m)^\s*module\s+(\S+)')
        if ($m.Success) { $pre = ConvertTo-QmRel (Split-Path $c -Parent); if ($pre -eq (ConvertTo-QmRel $Root) -or ($pre -replace '\\', '/') -match '^[A-Za-z]:/') { $pre = '' }; return @{ Module = $m.Groups[1].Value.Trim('"'); Prefix = $(if ($pre) { $pre.TrimEnd('/') + '/' } else { '' }) } }
    }
    return $null
}
# v3.81.1: o R, o BuildConfig e o Manifest que o build do Android gera (com.app.R, com.app.R.string, com.app.R.*,
# com.app.BuildConfig) não são arquivo do projeto. Pela regra geral, o nome caía para o pacote (com/app) e virava uma aresta
# falsa para um arquivo qualquer dele, o que dava ciclo falso na Q27 e violação falsa de anel na Q1 (achado da preparação do
# benchmark, 08/12). Devolve $null quando o import não é desses; senão a chave do nome até o gerado (com/app/r), que só vale
# se um arquivo com esse nome existir de verdade, sem cair para o pacote.
function Get-QmAndroidGenerated([string]$Spec) {
    $segs = @($Spec.Trim().Trim('.') -split '\.' | Where-Object { $_ })
    for ($i = 1; $i -lt $segs.Count; $i++) {
        if ($segs[$i] -ceq 'R' -or (($i -eq $segs.Count - 1) -and ($segs[$i] -ceq 'BuildConfig' -or $segs[$i] -ceq 'Manifest'))) {
            return (($segs[0..$i] -join '/').ToLowerInvariant())
        }
    }
    return $null
}
function Get-QmScanEdges([string]$Root, [string[]]$Files, $Q) {
    $ix = Get-QmPathIndex $Files; $set = $ix.Set; $suf = $ix.Suf; $dirs = $ix.Dirs
    $go = $null; if (@($Files | Where-Object { $_ -match '(?i)\.go$' }).Count) { $go = Get-QmGoModule $Root }
    $imp = Get-QmProp $Q 'imports'
    $aliases = @(); $al = Get-QmProp $imp 'aliases'
    foreach ($k in (Get-QmNames $al)) { $aliases += , @([string]$k, ([string](Get-QmProp $al $k) -replace '\\', '/')) }
    $userRe = [string](Get-QmProp $imp 'pattern')
    $edges = New-Object System.Collections.ArrayList; $seenE = @{}; $scanned = 0
    foreach ($f in $Files) {
        $rules = @($script:QmImportRe | Where-Object { $f -match $_.Ext })
        if ($userRe -and $f -notmatch $script:QmJsExt) { $rules = @(@{ Re = $userRe; Kind = 'auto' }) }
        if (-not $rules.Count) { continue }
        $scanned++
        $txt = [System.IO.File]::ReadAllText((Join-Path $Root $f))
        $dir = if ($f.Contains('/')) { $f.Substring(0, $f.LastIndexOf('/')) } else { '' }
        $jvm = $f -match '(?i)\.(kt|kts|java)$'
        foreach ($ru in $rules) {
            foreach ($m in [regex]::Matches($txt, $ru.Re)) {
                $spec = ''; for ($gi = 1; $gi -lt $m.Groups.Count; $gi++) { if ($m.Groups[$gi].Success -and $m.Groups[$gi].Value) { $spec = $m.Groups[$gi].Value; break } }
                if (-not $spec) { continue }
                $specs = if ($ru.Kind -eq 'gomod') { @([regex]::Matches($spec, '"([^"]+)"') | ForEach-Object { $_.Groups[1].Value }) + @(if ($spec -notmatch '"') { $spec }) } else { @($spec) }
                foreach ($sp in $specs) {
                    if ($jvm) { $gen = Get-QmAndroidGenerated $sp; if ($null -ne $gen) { $to = $(if ($gen -and $suf.ContainsKey($gen)) { $suf[$gen] } else { '' }); if ($to -and $to -ne $f -and -not $seenE.ContainsKey("$f>$to")) { $seenE["$f>$to"] = 1; [void]$edges.Add([pscustomobject]@{ from = $f; to = $to }) }; continue } }
                    $to = if ($ru.Kind -eq 'gomod') { Resolve-QmGoImport $sp $go $dirs $suf } else { Resolve-QmImport $sp $dir $ru.Kind $set $suf $aliases }
                    if ($to -and $to -ne $f -and -not $seenE.ContainsKey("$f>$to")) { $seenE["$f>$to"] = 1; [void]$edges.Add([pscustomobject]@{ from = $f; to = $to }) }
                }
            }
        }
    }
    return @{ Edges = @($edges); Scanned = $scanned }
}

# ---------------- ferramentas da stack ----------------

# Roda UMA entrada de quality.measure e lê a saída pelo conversor do formato: @{ Rec; Part; Env }.
function Invoke-QmTool([string]$Root, [string]$Dir, $Entry, [int]$Idx, [double]$LimitMin, $EnvExtra, [string]$FilesArg = '') {
    $tool = ([string](Get-QmProp $Entry 'tool')).Trim().ToLowerInvariant(); $cmd = [string](Get-QmProp $Entry 'command')
    $name = if ($Idx -gt 1) { "$tool$Idx" } else { $tool }
    $rec = [ordered]@{ tool = $tool; exit = $null; log = ''; out = ''; read = $false; error = ''; dir = '' }
    # v3.69.5: "dir" — a pasta do projeto onde a ferramenta roda (o app em source/, num monorepo). O comando roda lá dentro,
    # {out} e {dir} vão absolutos, {files} sem o prefixo da pasta, e o caminho relativo que a ferramenta grava ganha o prefixo.
    $wd = (([string](Get-QmProp $Entry 'dir')) -replace '\\', '/').Trim().Trim('/')
    if ($wd) {
        if ($wd -match '(^|/)\.\.(/|$)' -or $wd -match '^[A-Za-z]:' -or -not (Test-Path -LiteralPath (Join-Path $Root $wd) -PathType Container)) { $rec.error = "quality.measure '$tool': dir '$wd' não é uma pasta do projeto"; return @{ Rec = $rec; Part = $null; Env = '' } }
        $rec.dir = $wd
    }
    $conv = Join-Path $script:QmFormatsDir "$tool.ps1"
    $known = (@(Get-ChildItem -LiteralPath $script:QmFormatsDir -Filter '*.ps1' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.BaseName }) -join ', ')
    if (-not $tool -or -not (Test-Path -LiteralPath $conv)) { $rec.error = "conversor desconhecido '$tool' (o plugin lê: $known)"; return @{ Rec = $rec; Part = $null; Env = '' } }
    if (-not $cmd) { $rec.error = "quality.measure '$tool' sem command"; return @{ Rec = $rec; Part = $null; Env = '' } }
    $relDir = ConvertTo-QmRel $Dir
    $outRel = "$relDir/measure/$name.out"; $dirRel = "$relDir/measure/$name"
    $dirFull = Join-Path $Root $dirRel
    if (Test-Path -LiteralPath $dirFull) { Remove-Item -LiteralPath $dirFull -Recurse -Force -ErrorAction SilentlyContinue }
    New-Item -ItemType Directory -Force $dirFull | Out-Null
    Remove-Item -LiteralPath (Join-Path $Root $outRel) -Force -ErrorAction SilentlyContinue
    # v3.69.1: {files} — a lista da Task (verify full) ou as sourceRoots (portão), para a ferramenta que aceita arquivos.
    $cmdX = $cmd.Replace('{out}', $outRel).Replace('{dir}', $dirRel).Replace('{files}', $FilesArg)
    if ($wd) {
        $wdFull = (Join-Path $Root $wd)
        $filesWd = (@($FilesArg -split ' ' | Where-Object { $_ } | ForEach-Object { $s = $_.Trim('"'); if ($s -eq $wd) { '.' } elseif ($s.StartsWith("$wd/")) { $s.Substring($wd.Length + 1) } else { $s } }) -join ' ')
        $cmdX = "Set-Location -LiteralPath '$($wdFull -replace "'", "''")'; " + $cmd.Replace('{out}', (Join-Path $Root $outRel)).Replace('{dir}', $dirFull).Replace('{files}', $filesWd)
    }
    $r = Invoke-ProjectCommand $Root "measure-$name" $cmdX (Join-Path $Root "$relDir/measure/$name.log") $LimitMin $EnvExtra
    $rec.exit = [int]$r.exit; $rec.log = [string]$r.log; $rec.out = $outRel
    if ($r.environment) { $rec.error = [string]$r.environment; return @{ Rec = $rec; Part = $null; Env = [string]$r.environment } }
    $part = $null
    try { $part = & $conv -Out (Join-Path $Root $outRel) -Dir $dirFull; $rec.read = $true }
    catch { $rec.error = "a saída de $tool não foi lida (exit $($r.exit); log $($r.log)): $($_.Exception.Message)" }
    return @{ Rec = $rec; Part = $part; Env = '' }
}

function ConvertTo-QmLoc($L, [string]$Wd = '', $Known = $null) { return [pscustomobject]@{ path = (ConvertTo-QmToolPath ([string](Get-QmProp $L 'path')) $Wd $Known); start = [int](Get-QmProp $L 'start'); end = [int](Get-QmProp $L 'end') } }
# v3.69.5: o caminho que a ferramenta gravou, relativo à raiz do projeto — o absoluto perde a raiz; o relativo de uma ferramenta
# com "dir" ganha o prefixo da pasta (só quando o arquivo existe na medida, para não estragar o que já vinha da raiz).
function ConvertTo-QmToolPath([string]$P, [string]$Wd, $Known) {
    $rel = ConvertTo-QmRel $P
    if (-not $Wd -or -not $rel -or $rel -match '^[A-Za-z]:/' -or $rel.StartsWith('/')) { return $rel }
    if ($Known -and $Known.Contains($rel)) { return $rel }
    $c = "$Wd/" + ($rel -replace '^\./', '')
    if (-not $Known -or $Known.Contains($c)) { return $c }
    return $rel
}

# A medida inteira, gravada em <Dir>/measure.json: @{ Path; Env (falhas de ambiente das ferramentas) }.
function Invoke-QmMeasure([string]$Root, [string]$Dir, $G, $Q, [double]$LimitMin, $EnvExtra, [string[]]$Files = @()) {
    Set-QmRoot $Root
    $qr0 = QmArr (Get-QmProp $Q 'sourceRoots'); $gr0 = QmArr (Get-QmProp $G 'sourceRoots')
    $filesArg = ((@(if ($Files.Count) { $Files } elseif ($qr0.Count) { $qr0 } elseif ($gr0.Count) { $gr0 } else { 'src' }) | ForEach-Object { $s = ([string]$_ -replace '\\', '/'); if ($s -match '\s') { "`"$s`"" } else { $s } }) -join ' ')
    $lim = Get-QmLimits $Q
    $doc = Find-QmArchitectureDoc $Root $Q
    $docText = if ($doc) { Read-Text (Join-Path $Root $doc) } else { '' }
    $map = @(); if ($docText) { $map = @(Get-QmModuleMap $docText) }
    $fi = if ($docText) { Get-QmFicha $docText } else { @{ Layers = [ordered]@{ dominio = @(); aplicacao = @(); adaptadores = @(); borda = @() }; NA = [ordered]@{} } }
    $files = @(Get-QmSourceFiles $Root $G $Q)
    $fobj = [ordered]@{}
    foreach ($f in $files) {
        $me = Get-QmModuleOf $f $map
        $fobj[$f] = [ordered]@{ path = $f; module = $(if ($me) { [string]$me.module } else { $null }); layer = (Get-QmLayerOf $f $fi.Layers); loc = (Get-QmLoc (Join-Path $Root $f)); functions = @() }
    }
    $tools = @(); $envF = @(); $edges = $null; $clones = $null; $pct = $null; $pix = $null; $seenEd = @{}
    $src = [ordered]@{ functions = ''; edges = ''; clones = ''; http = '' }; $httpOps = $null
    $i = 0
    foreach ($e in (QmArr (Get-QmProp $Q 'measure'))) {
        $i++
        $res = Invoke-QmTool $Root $Dir $e $i $LimitMin $EnvExtra $filesArg
        $tools += $res.Rec; if ($res.Env) { $envF += "measure-$($res.Rec.tool): $($res.Env)" }
        $p = $res.Part; if (-not $p) { continue }
        $t = $res.Rec.tool; $wdT = [string]$res.Rec.dir
        $pf = Get-QmProp $p 'functions'
        if ($null -ne $pf) {
            foreach ($x in (QmArr $pf)) { $rp = ConvertTo-QmToolPath ([string](Get-QmProp $x 'path')) $wdT $fobj; if ($fobj.Contains($rp)) { $fobj[$rp].functions += [pscustomobject]@{ name = [string](Get-QmProp $x 'name'); line = [int](Get-QmProp $x 'line'); complexity = (Get-QmProp $x 'complexity'); loc = (Get-QmProp $x 'loc'); params = (Get-QmProp $x 'params') } } }
            $src.functions = (@($src.functions, $t) | Where-Object { $_ }) -join '+'
        }
        $pe = Get-QmProp $p 'edges'
        if ($null -ne $pe) {
            if ($null -eq $edges) { $edges = New-Object System.Collections.ArrayList }
            foreach ($x in (QmArr $pe)) {
                $a = ConvertTo-QmToolPath ([string](Get-QmProp $x 'from')) $wdT $fobj; $b = ConvertTo-QmToolPath ([string](Get-QmProp $x 'to')) $wdT $fobj
                # v3.69.3: a ponta com nome com ponto (jdeps: com.app.vendas.Pedido) resolve para o arquivo pelo caminho.
                if (Get-QmProp $x 'dotted') {
                    if ($null -eq $pix) { $pix = Get-QmPathIndex $files }
                    $a = Resolve-QmImport $a '' 'dotted' $pix.Set $pix.Suf @(); $b = Resolve-QmImport $b '' 'dotted' $pix.Set $pix.Suf @()
                }
                if ($a -and $b -and $a -ne $b -and $fobj.Contains($a) -and $fobj.Contains($b) -and -not $seenEd.ContainsKey("$a>$b")) { $seenEd["$a>$b"] = 1; [void]$edges.Add([pscustomobject]@{ from = $a; to = $b }) }
            }
            $src.edges = (@($src.edges, $t) | Where-Object { $_ }) -join '+'
        }
        $pc = Get-QmProp $p 'clones'
        if ($null -ne $pc) {
            if ($null -eq $clones) { $clones = New-Object System.Collections.ArrayList }
            foreach ($x in (QmArr $pc)) {
                $ca = ConvertTo-QmLoc (Get-QmProp $x 'a') $wdT $fobj; $cb = ConvertTo-QmLoc (Get-QmProp $x 'b') $wdT $fobj
                if ($fobj.Contains($ca.path) -and $fobj.Contains($cb.path)) { [void]$clones.Add([pscustomobject]@{ lines = [int](Get-QmProp $x 'lines'); tokens = [int](Get-QmProp $x 'tokens'); a = $ca; b = $cb }) }
            }
            $src.clones = (@($src.clones, $t) | Where-Object { $_ }) -join '+'
        }
        $pp = Get-QmProp $p 'duplicationPct'; if ($null -ne $pp -and "$pp" -ne '') { $pct = [double]$pp }
        # v3.73.1: as operações da borda HTTP (conversor openapi); várias unidades somam
        $ph = Get-QmProp $p 'http'
        if ($null -ne $ph) {
            if ($null -eq $httpOps) { $httpOps = New-Object System.Collections.ArrayList }
            foreach ($x in (QmArr (Get-QmProp $ph 'operations'))) { [void]$httpOps.Add([pscustomobject]@{ method = [string]$x.method; path = [string]$x.path; key = (ConvertTo-HttpOpKey ([string]$x.method) ([string]$x.path)); status = @(QmArr $x.status); list = [string]$x.list; query = @(QmArr $x.query); unit = $wdT }) }
            $src.http = (@($src.http, $t) | Where-Object { $_ }) -join '+'
        }
    }
    # v3.73.1: as rotas do 05 entram na medida, para a Q30 comparar nos dois sentidos sem reler o documento
    # (sem rota no 05 e sem a entrada openapi, o projeto não tem borda HTTP: a Q30 e a Q31 não saem — o app sem API própria)
    $http = $null
    $api = Find-QmApiDoc $Root $Q $doc
    $routes = if ($api) { @(Get-ApiDocRoutes (Read-Text (Join-Path $Root $api))) } else { @() }
    if ($null -ne $httpOps -or $routes.Count) { $http = [ordered]@{ doc = $api; operations = @(QmArr $httpOps); docRoutes = @($routes) } }
    if ($null -eq $edges) {
        $sc = Get-QmScanEdges $Root $files $Q
        $edges = @($sc.Edges); if ($sc.Scanned) { $src.edges = 'varredura de import' }
    }
    $m = [ordered]@{
        schema = 1; at = (Get-QmNow); tree = (Get-WorkTree $Root); limits = $lim
        modules = [ordered]@{ source = $doc; provisional = @($map | Where-Object { $_.provisional }).Count; map = @($map) }
        layers = $fi.Layers; na = $fi.NA; sources = $src
        files = @($fobj.Values); edges = @($edges); clones = @(QmArr $clones); duplication = [ordered]@{ pct = $pct }; http = $http; tools = @($tools)
    }
    $mp = Join-Path $Dir 'measure.json'
    [System.IO.File]::WriteAllText($mp, ($m | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
    return @{ Path = $mp; Env = $envF }
}

# ---------------- análise ----------------

function Step-QmTarjan([string]$V, $Gr, $St) {
    $St.idx[$V] = $St.i; $St.low[$V] = $St.i; $St.i = $St.i + 1; [void]$St.stack.Add($V); $St.on[$V] = $true
    if ($Gr.ContainsKey($V)) {
        foreach ($w in @($Gr[$V].Keys)) {
            if (-not $St.idx.ContainsKey($w)) { Step-QmTarjan $w $Gr $St; $St.low[$V] = [Math]::Min([int]$St.low[$V], [int]$St.low[$w]) }
            elseif ($St.on[$w]) { $St.low[$V] = [Math]::Min([int]$St.low[$V], [int]$St.idx[$w]) }
        }
    }
    if ($St.low[$V] -eq $St.idx[$V]) {
        $comp = @()
        do { $w = $St.stack[$St.stack.Count - 1]; $St.stack.RemoveAt($St.stack.Count - 1); $St.on[$w] = $false; $comp += $w } while ($w -ne $V)
        if ($comp.Count -gt 1) { [void]$St.out.Add(((@($comp | Sort-Object)) -join ' ↔ ')) }
    }
}
# v3.70.4: a chave do ciclo como a medida a escreve — os módulos em ordem, com ' ↔ ' — para o -Debt digitado em outra ordem.
function ConvertTo-QmCycleKey([string]$C) { return ((@(($C -split '↔|<->') | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Sort-Object)) -join ' ↔ ') }
# O que a medida diz, sem escopo nem régua: módulos, dependências, ciclos, arestas de anel e clones acima do limite.
function Get-QmAnalysis($M) {
    $lim = $M.limits
    $fileOf = @{}; foreach ($f in (QmArr $M.files)) { $fileOf[[string]$f.path] = $f }
    $modEdges = @{}; $layerEdges = New-Object System.Collections.ArrayList
    foreach ($e in (QmArr $M.edges)) {
        $a = $fileOf[[string]$e.from]; $b = $fileOf[[string]$e.to]; if (-not $a -or -not $b) { continue }
        if ($a.module -and $b.module -and [string]$a.module -ne [string]$b.module) { if (-not $modEdges.ContainsKey([string]$a.module)) { $modEdges[[string]$a.module] = @{} }; $modEdges[[string]$a.module][[string]$b.module] = $true }
        if ($a.layer -and $b.layer -and $script:QmLayerRank[[string]$b.layer] -gt $script:QmLayerRank[[string]$a.layer]) { [void]$layerEdges.Add("$($a.path) → $($b.path)") }
    }
    $mods = [ordered]@{}
    foreach ($f in (QmArr $M.files)) {
        if (-not $f.module) { continue }
        $k = [string]$f.module
        if (-not $mods.Contains($k)) { $mods[$k] = [pscustomobject]@{ files = 0; loc = 0; fanOut = 0; targets = @() } }
        $mods[$k].files++; $mods[$k].loc += [int]$f.loc
    }
    foreach ($k in @($mods.Keys)) { if ($modEdges.ContainsKey($k)) { $mods[$k].targets = @($modEdges[$k].Keys | Sort-Object); $mods[$k].fanOut = $mods[$k].targets.Count } }
    $st = @{ i = 0; idx = @{}; low = @{}; on = @{}; stack = (New-Object System.Collections.ArrayList); out = (New-Object System.Collections.ArrayList) }
    $nodes = @(@($modEdges.Keys) + @(foreach ($v in $modEdges.Values) { $v.Keys }) | Select-Object -Unique)
    foreach ($v in $nodes) { if (-not $st.idx.ContainsKey($v)) { Step-QmTarjan $v $modEdges $st } }
    $over = New-Object System.Collections.ArrayList
    foreach ($c in (QmArr $M.clones)) {
        if ([int]$c.lines -le [double]$lim.cloneLines -and [int]$c.tokens -le [double]$lim.cloneTokens) { continue }
        [void]$over.Add([pscustomobject]@{ Key = ((@([string]$c.a.path, [string]$c.b.path) | Sort-Object) -join ' ⇄ '); Clone = $c })
    }
    return [pscustomobject]@{ FileOf = $fileOf; Modules = $mods; Cycles = @($st.out); LayerEdges = @($layerEdges); ClonesOver = @($over) }
}

# Calendário da decisão 2: 'reprova' ou 'aviso', com o porquê.
function Get-QmProjectKind([string]$Root) {
    $b = Join-Path $Root '.team-project/sprints/0/foundation.md'
    if (-not (Test-Path -LiteralPath $b)) { return @{ Kind = ''; Closed = $false } }
    $t = Read-Text $b
    $k = Clean-Cell ([string](Get-LabelValue $t 'Tipo')); $e = Clean-Cell ([string](Get-LabelValue $t 'Estado'))
    return @{ Kind = $(if ($k -match '(?i)^novo') { 'novo' } elseif ($k -match '(?i)^retomada') { 'retomada' } else { '' }); Closed = ($e -match '(?i)^conclu') }
}
function Get-QmCurrentSprint([string]$Root) {
    $rd = Join-Path $Root '.team-project/README.md'
    if (Test-Path -LiteralPath $rd) { $c = Get-CurrentSprint (Read-Text $rd); if ("$c" -match '^\d+$') { return [int]$c } }
    return 0
}
function Get-QmEnforcement([string]$Root, $Base) {
    $cur = Get-QmCurrentSprint $Root
    $ef = Get-QmProp $Base 'enforceFrom'
    if ($Base -and "$ef" -match '^\d+$') {
        if ($cur -ge [int]$ef) { return @{ Mode = 'reprova'; Why = "régua em vigor desde o sprint $ef" } }
        return @{ Mode = 'aviso'; Why = "sprint de aviso: a régua reprova a partir do sprint $ef" }
    }
    $k = Get-QmProjectKind $Root
    if ($k.Kind -eq 'novo') { return @{ Mode = 'reprova'; Why = 'projeto novo (sprint 0 do tipo novo): a regra vale desde o início' } }
    if ($k.Kind -eq 'retomada' -and -not $k.Closed) { return @{ Mode = 'aviso'; Why = 'projeto existente antes do fechamento do sprint 0 — o sprint 0 configura as ferramentas e grava a régua' } }
    return @{ Mode = 'aviso'; Why = 'projeto existente sem a régua — grave-a com quality.ps1 -Baseline -Init; depois de um sprint de aviso, reprova' }
}

# v3.73.1: as divergências da borda HTTP, por operação ("VERBO /caminho" normalizado): Q30 (OpenAPI × 05 nos dois sentidos,
# status de sucesso declarado — API-5, API-6, API-12) e Q31 (o mecânico da rota e a paginação — API-1, API-7). Plural e
# "sem verbo na URL" são da frente 2 do QA (dependem da língua). Devolve chave → @{ Label; Q30 = @(códigos); Q31 = @(códigos) }.
$script:QmHttpMsg = [ordered]@{
    'so-openapi' = 'só na OpenAPI (falta no 05)'; 'so-05' = 'no 05 e não na OpenAPI'; 'sem-sucesso' = 'sem status de sucesso (2xx) declarado'
    'versao' = 'sem o segmento /v<n>/'; 'kebab' = 'segmento fora de kebab-case'; 'aninhamento' = 'aninhamento acima de dois níveis'
    'extensao' = 'extensão no caminho'; 'barra' = 'barra no fim'; 'paginacao' = 'lista sem paginação (items com page/pageSize ou cursor/limit)'
}
function Get-QmHttpCodes($Http) {
    $out = [ordered]@{}
    if (-not $Http) { return $out }
    $doc = @{}; foreach ($r in (QmArr $Http.docRoutes)) { $doc[[string]$r.key] = $r }
    $oas = @{}
    $add = { param($K, $L, $Q, $C) if (-not $out.Contains($K)) { $out[$K] = @{ Label = $L; Q30 = @(); Q31 = @() } }; if ($out[$K][$Q] -notcontains $C) { $out[$K][$Q] += $C } }
    foreach ($o in (QmArr $Http.operations)) {
        $k = [string]$o.key; $lab = "$($o.method) $($o.path)"; $oas[$k] = $true
        if (-not $out.Contains($k)) { $out[$k] = @{ Label = $lab; Q30 = @(); Q31 = @() } }
        if ($doc.Count -eq 0 -or -not $doc.ContainsKey($k)) { & $add $k $lab 'Q30' 'so-openapi' }
        if (-not @(QmArr $o.status | Where-Object { [string]$_ -match '^2' }).Count) { & $add $k $lab 'Q30' 'sem-sucesso' }
        $p = ([string]$o.path) -replace '[?#].*$', ''
        if ($p.Length -gt 1 -and $p.EndsWith('/')) { & $add $k $lab 'Q31' 'barra' }
        $segs = @($p.Trim('/') -split '/' | Where-Object { $_ })
        if (-not @($segs | Where-Object { $_ -cmatch '^v\d+$' }).Count) { & $add $k $lab 'Q31' 'versao' }
        if (@($segs | Where-Object { $_ -match '^\{[^}]*\}$' }).Count -gt 2) { & $add $k $lab 'Q31' 'aninhamento' }
        foreach ($sg in @($segs | Where-Object { $_ -notmatch '^\{[^}]*\}$' })) {
            if ($sg -match '\.[A-Za-z0-9]+$') { & $add $k $lab 'Q31' 'extensao' }
            elseif ($sg -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { & $add $k $lab 'Q31' 'kebab' }
        }
        if ([string]$o.method -eq 'GET') {
            $qs = @(QmArr $o.query | ForEach-Object { ([string]$_).ToLowerInvariant() })
            $paged = (($qs -contains 'page') -and ($qs -contains 'pagesize')) -or (($qs -contains 'cursor') -and ($qs -contains 'limit'))
            if ([string]$o.list -eq 'array' -or ([string]$o.list -eq 'items' -and -not $paged)) { & $add $k $lab 'Q31' 'paginacao' }
        }
    }
    foreach ($k in @($doc.Keys)) { if (-not $oas.ContainsKey($k)) { & $add $k "$($doc[$k].method) $($doc[$k].path)" 'Q30' 'so-05' } }
    return $out
}

function New-QmRow([string]$Q, [string]$Name, [string]$Res, [string]$Line) { return [ordered]@{ regra = $Q; nome = $Name; resultado = $Res; linha = $Line; log = '' } }
function Get-QmList($Items, [int]$Max = 5) { $a = @($Items); $s = (@($a | Select-Object -First $Max) -join ' · '); if ($a.Count -gt $Max) { $s += " · e mais $($a.Count - $Max)" }; return $s }

# As linhas Q1, Q6, Q8 e Q25–Q29 a partir da medida. $Files limita ao pedaço (Task, correção); $Have diz quais regras já têm
# comando próprio em guards.json → quality (architecture, metrics, duplication) — a linha da medida só soma a elas.
# v3.73.0: a régua mediu esta dimensão? O baseline novo grava "sources" (o que a medida trouxe); no antigo, sem o campo,
# "mediu funções" é algum arquivo com maxFnLoc — a régua do garden (S8) tem 176 arquivos e nenhum, e reprovava toda função
# antiga acima do limite como se fosse nova.
function Test-QmBaselineMeasured($Base, [string]$Kind) {
    if (-not $Base) { return $false }
    $src = Get-QmProp $Base 'sources'
    if ($src) { return [bool](Get-QmProp $src $Kind) }
    if ($Kind -eq 'functions') { foreach ($k in (Get-QmNames (Get-QmProp $Base 'files'))) { $bf = Get-QmProp (Get-QmProp $Base 'files') $k; if ($bf -and $bf.PSObject.Properties['maxFnLoc']) { return $true } } }
    return $false
}

# $Own (v3.73.0, Get-QmTaskLines): arquivo → as linhas da Task. Com ele, a Q6 julga função por função: sem linha da Task,
# antiga e fora do que ela mudou (não reprova); com a primeira linha da Task, nova (limite cheio); antiga que ela tocou, o
# teto da régua — e, se a régua não mediu funções, aviso com a ordem de regravá-la. $Files já vem só com os arquivos em
# que a Task tem linha (Q25 e as regras por módulo).
# $Prior (v3.74.0, R1 do plano da régua no plano; garden S9, T-109a: a Task acrescentou um parâmetro a `criar`, a linha da
# assinatura passou a ser dela e a exceção DT-021 deixou de valer): arquivo → o texto dele antes da Task (Get-QmTaskPrior;
# '' quando não existia). Com ele, é nova só a função cujo nome não aparece no texto de antes; a que já existia e foi tocada,
# assinatura incluída, segue o teto da régua e a exceção (sem passar do valor dela). Sem o arquivo em $Prior: como antes.
function Test-QmNameIn([string]$Text, [string]$Name) {
    $n = (([string]$Name) -split '[.:#]+' | Where-Object { $_ } | Select-Object -Last 1)
    if (-not $n -or $n -notmatch '^[A-Za-z_$][\w$]*$') { return $null }   # nome que a ferramenta não deu (anônima): não se sabe
    return [regex]::IsMatch([string]$Text, '(?<![\w$])' + [regex]::Escape($n) + '(?![\w$])')
}
function Get-QmRows($M, $Base, [string[]]$Files, $Enf, $Have, $Own = $null, $Prior = $null) {
    $lim = $M.limits; $an = Get-QmAnalysis $M
    $sel = @{}; foreach ($f in @($Files | Where-Object { $_ })) { $sel[((([string]$f) -replace '\\', '/').Trim() -replace '^\./', '')] = $true }
    $scoped = $sel.Count -gt 0
    $selMods = @{}; foreach ($p in @($sel.Keys)) { $f = $an.FileOf[$p]; if ($f -and $f.module) { $selMods[[string]$f.module] = $true } }
    $inF = { param($p) (-not $scoped) -or $sel.ContainsKey([string]$p) }
    $inM = { param($m) (-not $scoped) -or $selMods.ContainsKey([string]$m) }
    $bFiles = Get-QmProp $Base 'files'; $bMods = Get-QmProp $Base 'modules'; $bProj = Get-QmProp $Base 'project'
    # v3.70.4 (garden S9, T-141): toda regra da régua lê a exceção — o sprint 0 e o portão gravam Q1, Q6 e Q25–Q28, e só a
    # Q25 e a Q26 a liam; o débito aceito voltava a reprovar a Task que só passava pelo módulo. Q27 pela chave do ciclo em ordem.
    $exc = @{}; foreach ($x in (QmArr (Get-QmProp $Base 'exceptions'))) { $pk = if ([string]$x.rule -eq 'Q27') { ConvertTo-QmCycleKey ([string]$x.path) } else { [string]$x.path }; $k = "$($x.rule)|$pk"; $v = [double]$x.value; if (-not $exc.ContainsKey($k) -or $v -gt $exc[$k]) { $exc[$k] = $v } }
    $byExc = { param([int]$N) if ($N) { " · $N pela exceção da régua (DT)" } else { '' } }
    $warn = $Enf.Mode -ne 'reprova'
    $na = $M.na; $src = $M.sources
    $rows = New-Object System.Collections.ArrayList; $grew = New-Object System.Collections.ArrayList
    $mf = @(QmArr $M.files | Where-Object { & $inF $_.path })
    $hasMap = @(QmArr $M.modules.map).Count -gt 0; $hasEdges = [bool]$src.edges
    $layerToks = 0; foreach ($k in (Get-QmNames $M.layers)) { $layerToks += @(QmArr (Get-QmProp $M.layers $k)).Count }
    $sddWhy = if (-not $M.modules.source) { 'o SDD técnico (03) não foi encontrado (guards.json → quality.architectureDoc)' } else { "o $($M.modules.source) não declara a seção Módulos (pasta de cada módulo)" }
    $edgeWhy = 'sem arestas de import: nenhuma ferramenta de quality.measure as traz e a varredura não cobre a linguagem (quality.imports.pattern)'
    # Linha medida, ou "não aplicável" pela Ficha, ou sem medida (falha ou aviso pelo calendário).
    $emit = {
        param([string]$Q, [string]$Name, [bool]$Measured, [string]$Why, [string]$NaKey, $Bad, [string]$OkLine)
        if (-not $Measured) {
            $nav = if ($NaKey) { Get-QmProp $na $NaKey } else { $null }
            if ($nav) { [void]$rows.Add((New-QmRow $Q $Name 'não aplicável' "Ficha ${NaKey}: $nav")); return }
            if ($warn) { [void]$rows.Add((New-QmRow $Q $Name 'não configurado' "$Why — $($Enf.Why)")) }
            else { [void]$rows.Add((New-QmRow $Q $Name 'falhou' "sem medida: $Why — $($Enf.Why) (standards/quality-measure.md §5)")) }
            return
        }
        $b = @($Bad)
        if ($b.Count) { [void]$rows.Add((New-QmRow $Q $Name $(if ($warn) { 'aviso' } else { 'falhou' }) ("$($b.Count): " + (Get-QmList $b) + $(if ($warn) { " — $($Enf.Why)" } else { '' })))) }
        else { [void]$rows.Add((New-QmRow $Q $Name 'ok' $OkLine)) }
    }

    # Q25 — linhas por arquivo
    $bad = @(); $legacy = 0
    foreach ($f in $mf) {
        $loc = [int]$f.loc; if ($loc -le [double]$lim.fileLoc) { continue }
        $bf = Get-QmProp $bFiles ([string]$f.path); $cap = 0
        if ($bf -and [int]$bf.loc -gt [double]$lim.fileLoc) { $cap = [int]$bf.loc }
        if ($exc.ContainsKey("Q25|$($f.path)")) { $cap = [Math]::Max($cap, [double]$exc["Q25|$($f.path)"]) }
        if ($cap) { if ($loc -gt $cap) { [void]$grew.Add("$($f.path): $cap → $loc linhas (acima de $($lim.fileLoc), não cresce)") } else { $legacy++ } }
        else { $bad += "$($f.path) ($loc linhas)" }
    }
    $big = @($mf | Sort-Object { [int]$_.loc } -Descending | Select-Object -First 1)
    & $emit 'Q25' "linhas por arquivo ≤ $($lim.fileLoc) (§4.4)" ($mf.Count -gt 0) 'nenhum arquivo de produção nas sourceRoots' 'V13' $bad ("$($mf.Count) arquivo(s) medidos" + $(if ($big.Count) { "; maior: $($big[0].path) ($($big[0].loc) linhas)" } else { '' }) + $(if ($legacy) { " · $legacy acima do limite na régua, sem crescer" } else { '' }))

    # Q26 — dependências por módulo, e arquivo fora de todo módulo (§2.4)
    $bad = @(); $legacy = 0
    foreach ($k in @($an.Modules.Keys)) {
        if (-not (& $inM $k)) { continue }
        $mo = $an.Modules[$k]; if ($mo.fanOut -le [double]$lim.fanOut) { continue }
        $bm = Get-QmProp $bMods $k; $cap = 0
        if ($bm -and [int]$bm.fanOut -gt [double]$lim.fanOut) { $cap = [int]$bm.fanOut }
        if ($exc.ContainsKey("Q26|$k")) { $cap = [Math]::Max($cap, [double]$exc["Q26|$k"]) }
        if ($cap) { if ($mo.fanOut -gt $cap) { [void]$grew.Add("módulo ${k}: $cap → $($mo.fanOut) dependências (acima de $($lim.fanOut), não cresce)") } else { $legacy++ } }
        else { $bad += "módulo $k depende de $($mo.fanOut) módulos ($((@($mo.targets) | Select-Object -First 4) -join ', ')…)" }
    }
    $outside = @($mf | Where-Object { -not $_.module })
    foreach ($f in $outside) { if (-not (Get-QmProp $bFiles ([string]$f.path))) { $bad += "$($f.path) fora de todo módulo do SDD (§2.4)" } }
    $oldOut = @($outside | Where-Object { Get-QmProp $bFiles ([string]$_.path) }).Count
    & $emit 'Q26' "dependências por módulo ≤ $($lim.fanOut) (§4.4, §2.4)" ($hasMap -and $hasEdges) $(if (-not $hasMap) { $sddWhy } else { $edgeWhy }) 'V6' $bad ("$($an.Modules.Count) módulo(s), arestas por $($src.edges)" + $(if ($legacy) { " · $legacy acima do limite na régua, sem crescer" } else { '' }) + $(if ($oldOut) { " · $oldOut arquivo(s) antigos fora de módulo (Mapa provisório)" } else { '' }))

    # Q27 — ciclos entre módulos
    $bc = @(QmArr (Get-QmProp $bProj 'cycles'))
    $bad = @($an.Cycles | Where-Object { $bc -notcontains $_ } | Where-Object { $c = $_; (-not $scoped) -or @(($c -split ' ↔ ') | Where-Object { $selMods.ContainsKey($_) }).Count })
    $nx = @($bad | Where-Object { $exc.ContainsKey("Q27|$(ConvertTo-QmCycleKey $_)") }).Count
    $bad = @($bad | Where-Object { -not $exc.ContainsKey("Q27|$(ConvertTo-QmCycleKey $_)") })
    # v3.80.0 (D3; garden S9, D-24): o ciclo cujos módulos estão todos num ciclo já excetuado é o mesmo débito, encolhido — a
    # T-150 tirou a Composição do ciclo do DT-005 e o que sobrou reprovou como novo a T-183, a T-199 e a T-202. Passa e é dito.
    $excCyc = @($exc.Keys | Where-Object { $_ -like 'Q27|*' } | ForEach-Object { , @(($_.Substring(4)) -split ' ↔ ' | ForEach-Object { $_.Trim() }) })
    $isSub = { param($c) $nodes = @(($c -split ' ↔ ') | ForEach-Object { $_.Trim() }); @($excCyc | Where-Object { $sup = $_; -not @($nodes | Where-Object { $sup -notcontains $_ }).Count }).Count -gt 0 }
    $sub = @($bad | Where-Object { & $isSub $_ })
    $bad = @($bad | Where-Object { -not (& $isSub $_) })
    $subTxt = if ($sub.Count) { " · $($sub.Count) sub-ciclo(s) de ciclo excetuado, sob o mesmo DT (v3.80.0): $(($sub | ForEach-Object { "ciclo $_" }) -join '; ')" } else { '' }
    & $emit 'Q27' 'ciclos entre módulos = 0 (§4.4)' ($hasMap -and $hasEdges) $(if (-not $hasMap) { $sddWhy } else { $edgeWhy }) 'V6' @($bad | ForEach-Object { "ciclo $_" }) ($(if ($an.Cycles.Count) { "$($an.Cycles.Count) ciclo(s) já na régua, nenhum novo" } else { 'nenhum ciclo' }) + (& $byExc $nx) + $subTxt)

    # Q28 — bloco duplicado no diff (sem -Files: o que não está na régua)
    $bp = @(QmArr (Get-QmProp $bProj 'clonePairs'))
    $cand = @($an.ClonesOver | Where-Object { $bp -notcontains $_.Key -and ((-not $scoped) -or $sel.ContainsKey([string]$_.Clone.a.path) -or $sel.ContainsKey([string]$_.Clone.b.path)) })
    $isExc = { param($o) $ek = "Q28|$($o.Key)"; $exc.ContainsKey($ek) -and [int]$o.Clone.lines -le $exc[$ek] }   # o clone não cresce além do valor
    $nx = @($cand | Where-Object { & $isExc $_ }).Count
    $bad = @($cand | Where-Object { -not (& $isExc $_) } | ForEach-Object { $c = $_.Clone; "$($c.a.path):$($c.a.start)-$($c.a.end) ⇄ $($c.b.path):$($c.b.start)-$($c.b.end) ($($c.lines) linhas)" })
    & $emit 'Q28' "bloco duplicado até $($lim.cloneLines) linhas ou $($lim.cloneTokens) tokens (§4.3)" ([bool]$src.clones) 'sem detector de duplicação em quality.measure (V9)' 'V9' $bad ("$(@(QmArr $M.clones).Count) clone(s) medidos por $($src.clones), nenhum novo acima do limite" + (& $byExc $nx))

    # Q1 — arestas × anéis (soma ao teste de arquitetura, quando ele existe)
    $q1m = $hasEdges -and $layerToks -gt 0
    if ($q1m -or -not $Have.architecture) {
        $bl = @(QmArr (Get-QmProp $bProj 'layerEdges'))
        $bad = @($an.LayerEdges | Where-Object { $bl -notcontains $_ -and ((-not $scoped) -or $sel.ContainsKey(($_ -split ' → ')[0])) })
        $nx = @($bad | Where-Object { $exc.ContainsKey("Q1|$_") }).Count
        $bad = @($bad | Where-Object { -not $exc.ContainsKey("Q1|$_") })
        & $emit 'Q1' 'regra de dependência pelas arestas e anéis V1–V4 (§2.3)' $q1m $(if (-not $layerToks) { 'a Ficha (V1–V4) não traz a pasta de cada anel' } else { $edgeWhy }) 'V6' $bad ("$(@(QmArr $M.edges).Count) aresta(s), nenhuma aponta para fora" + (& $byExc $nx))
    }

    # Q6 — funções (soma à ferramenta de métricas, quando ela existe)
    $q6m = [bool]$src.functions
    if ($q6m -or -not $Have.metrics) {
        $bad = @(); $nf = 0; $nx = 0; $untouched = 0; $noRuler = @()
        $fnRuler = Test-QmBaselineMeasured $Base 'functions'
        foreach ($f in $mf) {
            $bf = Get-QmProp $bFiles ([string]$f.path)
            $ek = "Q6|$($f.path)"   # v3.70.4: a exceção do arquivo (o sprint 0 grava a maior complexidade dele)
            # atribuição direta: o "if" como expressão desembrulharia o HashSet (com uma linha só, viraria um número)
            $ol = $null; if ($Own -and $Own.ContainsKey([string]$f.path)) { $ol = $Own[[string]$f.path] }
            foreach ($fn in (QmArr $f.functions)) {
                $nf++
                $cx = if ($null -ne $fn.complexity) { [int]$fn.complexity } else { 0 }; $fl = if ($null -ne $fn.loc) { [int]$fn.loc } else { 0 }; $pa = if ($null -ne $fn.params) { [int]$fn.params } else { 0 }
                $capC = [double]$lim.complexity; $capL = [double]$lim.functionLoc; $capP = [double]$lim.params
                $over = ($cx -gt $capC) -or ($fl -gt $capL) -or ($pa -gt $capP)
                $isNew = $false
                if ($Own) {
                    # A faixa da função: da linha dela até linha + linhas − 1 (sem a contagem, só a linha da assinatura).
                    $a = [int]$fn.line; $z = if ($fl -gt 0) { $a + $fl - 1 } else { $a }
                    $hit = $false; if ($ol) { for ($i = $a; $i -le $z; $i++) { if ($ol.Contains($i)) { $hit = $true; break } } }
                    if (-not $hit) { if ($over) { $untouched++ }; continue }
                    $isNew = $ol.Contains($a)
                    # v3.74.0 (R1): a assinatura é da Task, mas o nome já estava no arquivo antes dela → função tocada.
                    if ($isNew -and $Prior -and $Prior.ContainsKey([string]$f.path)) { $was = Test-QmNameIn $Prior[[string]$f.path] ([string]$fn.name); if ($was) { $isNew = $false } }
                }
                $exUsed = ''
                if (-not $isNew) {
                    if ($bf) { if ($null -ne $bf.maxComplexity) { $capC = [Math]::Max($capC, [double]$bf.maxComplexity) }; if ($null -ne $bf.maxFnLoc) { $capL = [Math]::Max($capL, [double]$bf.maxFnLoc) }; if ($null -ne $bf.maxParams) { $capP = [Math]::Max($capP, [double]$bf.maxParams) } }
                    if ($cx -gt $capC -and $exc.ContainsKey($ek) -and $cx -le $exc[$ek]) { $nx++; $capC = $exc[$ek] }
                    if ($exc.ContainsKey($ek)) { $exUsed = " · exceção até $($exc[$ek])" }
                }
                $why = @(); if ($cx -gt $capC) { $why += "complexidade $cx" }; if ($fl -gt $capL) { $why += "$fl linhas" }; if ($pa -gt $capP) { $why += "$pa parâmetros" }
                if (-not $why.Count) { continue }
                $item = "$($f.path):$($fn.line) $($fn.name) ($($why -join ', '))"
                # A regra que valeu (v3.74.0): nova pelo limite cheio, ou tocada pelo teto da régua e da exceção.
                if ($Own) { $item += $(if ($isNew) { " — nova, limite $($lim.complexity) / $($lim.functionLoc) linhas / $($lim.params) parâmetros" } else { " — tocada, teto complexidade $capC / $capL linhas / $capP parâmetros$exUsed" }) }
                # Antiga que a Task tocou, sem teto porque a régua não mediu funções: não se sabe se ela cresceu — aviso.
                if ($Own -and -not $isNew -and $Base -and -not $fnRuler) { $noRuler += $item; continue }
                $bad += $item
            }
        }
        $q6ok = "$nf função(ões) medidas por $($src.functions)" + (& $byExc $nx) + $(if ($untouched) { " · $untouched antiga(s) acima do limite fora do que a Task mudou (o portão do sprint as mede)" } else { '' })
        & $emit 'Q6' "funções: complexidade ≤ $($lim.complexity), ≤ $($lim.functionLoc) linhas, ≤ $($lim.params) parâmetros (§4.4)" $q6m 'sem ferramenta de métricas (quality.metrics) nem funções em quality.measure (V13)' 'V13' $bad $q6ok
        if ($noRuler.Count) { [void]$rows.Add((New-QmRow 'Q6' 'funções antigas tocadas, sem teto na régua' 'aviso' ("$($noRuler.Count): " + (Get-QmList $noRuler) + ' — a régua não mediu funções (baseline.json sem a medida delas): não se sabe se cresceram. Regrave a régua com a medida de hoje (quality.ps1 -Baseline, no portão)'))) }
    }

    # Q8 — duplicação do projeto (soma ao detector, quando ele existe)
    $pct = $M.duplication.pct
    $q8m = ($null -ne $pct) -or [bool]$src.clones
    if ($q8m -or -not $Have.duplication) { & $emit 'Q8' 'duplicação do projeto (§4.3)' $q8m 'sem detector de duplicação (quality.duplication) nem clones em quality.measure (V9)' 'V9' @() $(if ($null -ne $pct) { "$pct % do projeto (a subida conta na Q29)" } else { "$(@(QmArr $M.clones).Count) clone(s) medidos" }) }

    # Q30 · Q31 — a borda HTTP (v3.73.1). Só com borda (rota no 05 ou a entrada openapi). A divergência que a régua já tinha
    # para a operação não piora e passa (contada na linha ok); a nova reprova, como a função nova da Q6; régua gravada sem a
    # medida da borda (sources.http) não separa nova de antiga — aviso, com a ordem de regravá-la (P5: avisa o existente).
    if ($M.http) {
        $hc = Get-QmHttpCodes $M.http
        $hm = [bool]$src.http
        $httpRuler = [bool](Get-QmProp (Get-QmProp $Base 'sources') 'http')
        $bOps = Get-QmProp (Get-QmProp $Base 'http') 'operations'
        $nOps = @(QmArr $M.http.operations).Count; $nDoc = @(QmArr $M.http.docRoutes).Count
        $docName = if ($M.http.doc) { [string]$M.http.doc } else { 'o 05 (não encontrado: guards.json → quality.apiDoc)' }
        foreach ($rq in @(@{ Q = 'Q30'; Name = 'rota da OpenAPI × rota do 05, nos dois sentidos, e status (API-5, API-6, API-12)' }, @{ Q = 'Q31'; Name = 'gramática mecânica da rota e paginação de toda lista (API-1, API-7)' })) {
            $bad = @(); $legacy = 0; $nx = 0; $noR = @()
            foreach ($k in @($hc.Keys)) {
                $c = @($hc[$k][$rq.Q]); if (-not $c.Count) { continue }
                $prev = @(); if ($httpRuler -and $bOps) { $bo = Get-QmProp $bOps $k; if ($bo) { $prev = @(QmArr (Get-QmProp $bo $rq.Q)) } }
                $newc = @($c | Where-Object { $prev -notcontains $_ })
                if (-not $newc.Count) { $legacy++; continue }
                $ek = "$($rq.Q)|$k"; if ($exc.ContainsKey($ek) -and $newc.Count -le $exc[$ek]) { $nx++; continue }
                $item = "$($hc[$k].Label): " + (@($newc | ForEach-Object { $script:QmHttpMsg[$_] }) -join ', ')
                if ($Base -and -not $httpRuler) { $noR += $item; continue }
                $bad += $item
            }
            $okL = $(if ($rq.Q -eq 'Q30') { "$nOps operação(ões) da OpenAPI ($($src.http)) × $nDoc rota(s) de $docName" } else { "$nOps operação(ões) da OpenAPI ($($src.http))" }) + $(if ($legacy) { " · $legacy com a divergência que a régua já tinha, sem piorar" } else { '' }) + (& $byExc $nx)
            & $emit $rq.Q $rq.Name $hm "a borda HTTP sem a entrada openapi em quality.measure ($nDoc rota(s) em $docName)" 'V23' $bad $okL
            if ($hm -and $noR.Count) { [void]$rows.Add((New-QmRow $rq.Q "$($rq.Name) — régua sem a borda" 'aviso' ("$($noR.Count): " + (Get-QmList $noR) + ' — a régua foi gravada sem a medida da borda HTTP (baseline.json sem sources.http): não se separa a divergência nova da antiga. Regrave a régua com a medida de hoje (quality.ps1 -Baseline, no portão)'))) }
        }
    }

    # Q29 — a régua: o que estava acima do limite não cresce; a duplicação não sobe
    $bpct = Get-QmProp $bProj 'duplicationPct'
    if ($Base -and $null -ne $pct -and $null -ne $bpct -and -not $scoped -and [double]$pct -gt ([double]$bpct + 0.05)) { [void]$grew.Add("duplicação do projeto: $bpct % → $pct %") }
    if (-not $Base) {
        if ($warn) { [void]$rows.Add((New-QmRow 'Q29' 'régua: acima do limite não cresce (§4.9)' 'não configurado' "sem régua (.team-project/quality/baseline.json) — $($Enf.Why)")) }
        else { [void]$rows.Add((New-QmRow 'Q29' 'régua: acima do limite não cresce (§4.9)' 'ok' 'sem régua ainda: projeto novo, os limites valem direto (Q25–Q28); o portão aprovado grava a régua')) }
    } else { & $emit 'Q29' 'régua: acima do limite não cresce (§4.9)' $true '' '' @($grew) "régua do sprint $($Base.sprint) ($($Base.at)): nada acima do limite cresceu" }
    return @{ Rows = @($rows); An = $an }
}

# ---------------- régua e relatório ----------------

function Get-QmBaselinePath([string]$Root) { return (Join-Path $Root '.team-project/quality/baseline.json') }
function Read-QmBaseline([string]$Root) {
    $p = Get-QmBaselinePath $Root
    if (Test-Path -LiteralPath $p) { try { return (Read-Text $p | ConvertFrom-Json) } catch { } }
    return $null
}
# v3.77.2 (garden S9, T-178: as exceções da DT-009 para regras-colheita.ts foram gravadas pelo -Debt depois da medida, o
# "at" da régua não mudou e o verify seguinte reaproveitou a medida reprovada): a impressão digital da régua inteira —
# SHA-256 do baseline.json, '' sem ele. Exceção nova, régua regravada ou calendário mudado: outra impressão, medida nova.
function Get-QmBaselineStamp([string]$Root) {
    $p = Get-QmBaselinePath $Root
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return '' }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return (($sha.ComputeHash([System.IO.File]::ReadAllBytes($p)) | ForEach-Object { $_.ToString('x2') }) -join '') } finally { $sha.Dispose() }
}
function New-QmBaseline($M, $Old, [string]$Sprint, $EnforceFrom, [string]$By) {
    $an = Get-QmAnalysis $M
    $files = [ordered]@{}
    foreach ($f in (QmArr $M.files)) {
        $e = [ordered]@{ loc = [int]$f.loc }
        $fx = @(QmArr $f.functions)
        if ($fx.Count) {
            $e.maxComplexity = [int](@($fx | ForEach-Object { if ($null -ne $_.complexity) { [int]$_.complexity } else { 0 } }) | Measure-Object -Maximum).Maximum
            $e.maxFnLoc = [int](@($fx | ForEach-Object { if ($null -ne $_.loc) { [int]$_.loc } else { 0 } }) | Measure-Object -Maximum).Maximum
            $e.maxParams = [int](@($fx | ForEach-Object { if ($null -ne $_.params) { [int]$_.params } else { 0 } }) | Measure-Object -Maximum).Maximum
        }
        $files[[string]$f.path] = $e
    }
    $mods = [ordered]@{}; foreach ($k in @($an.Modules.Keys | Sort-Object)) { $mo = $an.Modules[$k]; $mods[$k] = [ordered]@{ fanOut = $mo.fanOut; files = $mo.files; loc = $mo.loc } }
    $httpOps = [ordered]@{}
    if ($M.http -and [string](Get-QmProp $M.sources 'http')) { $hc = Get-QmHttpCodes $M.http; foreach ($k in @($hc.Keys)) { $httpOps[$k] = [ordered]@{ Q30 = @($hc[$k].Q30); Q31 = @($hc[$k].Q31) } } }
    $exc = @(QmArr (Get-QmProp $Old 'exceptions') | Where-Object { $files.Contains([string]$_.path) -or $mods.Contains([string]$_.path) -or ([string]$_.rule -in 'Q30', 'Q31' -and $httpOps.Contains([string]$_.path)) })
    # v3.69.2: o DT pago sai da régua — o arquivo (Q25) ou o módulo (Q26) voltou para dentro do limite; a exceção não serve mais.
    $lim = $M.limits
    $exc = @($exc | Where-Object {
            $x = $_; $pth = [string]$x.path
            if ([string]$x.rule -eq 'Q25' -and $files.Contains($pth) -and $lim -and $null -ne $lim.fileLoc) { return ([int]$files[$pth].loc -gt [double]$lim.fileLoc) }
            if ([string]$x.rule -eq 'Q26' -and $mods.Contains($pth) -and $lim -and $null -ne $lim.fanOut) { return ([int]$mods[$pth].fanOut -gt [double]$lim.fanOut) }
            return $true
        })
    return [ordered]@{
        schema = 1; at = (Get-QmNow); tree = [string]$M.tree; sprint = $Sprint; enforceFrom = $EnforceFrom; by = $By
        # v3.73.0: o que a medida trouxe — a régua que não mediu uma dimensão não a julga (Test-QmBaselineMeasured)
        sources = [ordered]@{ functions = [string](Get-QmProp $M.sources 'functions'); edges = [string](Get-QmProp $M.sources 'edges'); clones = [string](Get-QmProp $M.sources 'clones'); http = [string](Get-QmProp $M.sources 'http') }
        files = $files; modules = $mods
        # v3.73.1: a borda HTTP aceita — por operação, as divergências da Q30 e da Q31 de hoje (a que já havia não piora)
        http = [ordered]@{ operations = $httpOps }
        project = [ordered]@{ duplicationPct = $M.duplication.pct; cycles = @($an.Cycles); clonePairs = @($an.ClonesOver | ForEach-Object { $_.Key }); layerEdges = @($an.LayerEdges) }
        exceptions = $exc
    }
}
function Save-QmBaseline([string]$Root, $B) {
    $p = Get-QmBaselinePath $Root
    New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
    [System.IO.File]::WriteAllText($p, ($B | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
}

# O portão aprovado (✅, ou ⚠️ com a decisão do PO) vira a nova régua — uma vez por medida. Sem régua, só o projeto novo
# (calendário em 'reprova') a ganha aqui; o existente a grava pelo sprint 0 ou pelo quality.ps1 -Baseline -Init.
function Update-QmBaselineOnGate([string]$Root, [string]$N) {
    $mp = Join-Path (Get-QualityDir $Root "S$N") 'measure.json'
    if (-not (Test-Path -LiteralPath $mp)) { return '' }
    $m = Read-Text $mp | ConvertFrom-Json
    $old = Read-QmBaseline $Root
    if ($old -and [string]$old.sprint -eq [string]$N -and [string]$old.tree -eq [string]$m.tree) { return '' }
    if ($old) { $ef = $old.enforceFrom }
    else { if ((Get-QmEnforcement $Root $null).Mode -ne 'reprova') { return '' }; $ef = 0 }
    Save-QmBaseline $Root (New-QmBaseline $m $old $N $ef "portão do sprint $N aprovado")
    return "régua atualizada pelo portão do sprint $N"
}

function Write-QmGrowth([string]$Path, [string]$Id, $M, $Base, $An) {
    $lim = $M.limits
    $bFiles = Get-QmProp $Base 'files'; $bMods = Get-QmProp $Base 'modules'; $bProj = Get-QmProp $Base 'project'
    $L = New-Object System.Collections.ArrayList
    $add = { param($s) [void]$L.Add([string]$s) }
    & $add "# Crescimento · $Id · $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    & $add ''
    & $add $(if ($Base) { "Régua: sprint $($Base.sprint) ($($Base.at)) · medida: $($M.at). Limites: $($lim.fileLoc) linhas por arquivo · $($lim.fanOut) módulos de dependência · ciclos 0 · clone até $($lim.cloneLines) linhas (standards/implementation-principles.md §4.4, §4.9)." } else { "Sem régua (.team-project/quality/baseline.json): o retrato de agora, sem comparação. Limites: $($lim.fileLoc) linhas por arquivo · $($lim.fanOut) módulos de dependência · ciclos 0." })
    & $add ''
    & $add '## Por módulo'
    & $add ''
    & $add "| Módulo | Arquivos | Linhas | Δ linhas | Dependências | Δ | Arquivos acima de $($lim.fileLoc) linhas |"
    & $add '|---|---|---|---|---|---|---|'
    $groups = @{}
    foreach ($f in (QmArr $M.files)) { $k = if ($f.module) { [string]$f.module } else { '(fora de módulo)' }; if (-not $groups.ContainsKey($k)) { $groups[$k] = @() }; $groups[$k] += $f }
    foreach ($k in @($groups.Keys | Sort-Object)) {
        $fs = @($groups[$k]); $loc = [int](($fs | Measure-Object -Property loc -Sum).Sum)
        $mo = if ($An.Modules.Contains($k)) { $An.Modules[$k] } else { $null }
        $bm = Get-QmProp $bMods $k
        $dl = if ($bm) { $loc - [int]$bm.loc } else { $null }; $fo = if ($mo) { $mo.fanOut } else { '—' }
        $dfo = if ($bm -and $mo) { $mo.fanOut - [int]$bm.fanOut } else { $null }
        $sig = { param($v) if ($null -eq $v) { '—' } elseif ($v -gt 0) { "+$v" } else { "$v" } }
        & $add "| $k | $($fs.Count) | $loc | $(& $sig $dl) | $fo | $(& $sig $dfo) | $(@($fs | Where-Object { [int]$_.loc -gt [double]$lim.fileLoc }).Count) |"
    }
    $worse = @(); $better = @(); $newBig = @()
    foreach ($f in (QmArr $M.files)) {
        $bf = Get-QmProp $bFiles ([string]$f.path); $loc = [int]$f.loc
        if (-not $bf) { if ($Base -and $loc -gt [double]$lim.fileLoc) { $newBig += "$($f.path) — $loc linhas (arquivo novo)" }; continue }
        $b = [int]$bf.loc
        if ($loc -gt $b -and $loc -gt [double]$lim.fileLoc) { $worse += "$($f.path) — $b → $loc linhas" }
        elseif ($loc -lt $b -and $b -gt [double]$lim.fileLoc) { $better += "$($f.path) — $b → $loc linhas" }
    }
    foreach ($sec in @(@('## Pioraram (acima do limite e cresceram)', $worse), @('## Novos acima do limite', $newBig), @('## Melhoraram (estavam acima do limite e diminuíram)', $better))) {
        if (-not $Base) { break }
        & $add ''; & $add $sec[0]; & $add ''
        if (@($sec[1]).Count) { foreach ($x in @($sec[1] | Select-Object -First 30)) { & $add "- $x" } } else { & $add '- nenhum' }
    }
    & $add ''; & $add '## Projeto'; & $add ''
    $bpct = Get-QmProp $bProj 'duplicationPct'; $pct = $M.duplication.pct
    & $add $("- Duplicação: " + $(if ($null -ne $pct) { "$pct %" } else { 'não medida' }) + $(if ($null -ne $bpct) { " (régua: $bpct %)" } else { '' }))
    $bc = @(QmArr (Get-QmProp $bProj 'cycles'))
    & $add $("- Ciclos entre módulos: " + $(if ($An.Cycles.Count) { (@($An.Cycles | ForEach-Object { if ($Base -and $bc -notcontains $_) { "$_ (novo)" } else { $_ } }) -join ' · ') } else { 'nenhum' }))
    $bl = @(QmArr (Get-QmProp $bProj 'layerEdges'))
    & $add "- Arestas que apontam para fora nos anéis: $($An.LayerEdges.Count)$(if ($Base) { " ($(@($An.LayerEdges | Where-Object { $bl -notcontains $_ }).Count) novas)" })"
    & $add "- Medido por: arestas $(if ($M.sources.edges) { $M.sources.edges } else { '—' }) · funções $(if ($M.sources.functions) { $M.sources.functions } else { '—' }) · clones $(if ($M.sources.clones) { $M.sources.clones } else { '—' })"
    $out = @(QmArr $M.files | Where-Object { -not $_.module })
    if ($out.Count -and @(QmArr $M.modules.map).Count) {
        & $add ''; & $add "## Fora de qualquer módulo do SDD ($($out.Count))"; & $add ''
        foreach ($f in @($out | Select-Object -First 20)) { & $add "- $($f.path)" }
        if ($out.Count -gt 20) { & $add "- e mais $($out.Count - 20)" }
    }
    [System.IO.File]::WriteAllText($Path, (($L -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
}
