# v3.82.0 (pedido do stakeholder, 02/01/2027) · a versão da entrega: cada sprint e cada bloco de fix fecha com uma versão, uma branch,
# um pacote (APK, instalador) e uma tag. Biblioteca (lib.ps1 a carrega); os comandos são do package.ps1 e do git-flow.ps1.
# guards.json → release (sem ela, nada disto roda):
#   files    [{ "path", "pattern" }] — onde a versão está escrita; o 1º grupo do regex é a versão (todas as ocorrências mudam)
#   code     { "path", "pattern" }   — o número interno que só sobe (versionCode); opcional
#   notes    caminho do texto das novidades que o usuário lê; opcional (o PO escreve: a G8 libera este arquivo a ele)
#   build    comando que gera o pacote (package.ps1 build o roda) · output: onde o comando o deixa, quando o nome é outro
#   artifact o caminho do pacote com o nome da versão. Nos três: {version} (1.07.00) e {versionDash} (1-07-00)
#   tagPrefix  padrão "v"
# Registro: .team-project/releases.md, uma linha por versão (reservada → entregue | sem pacote).
# Numeração: sprint sobe a 2ª casa, fix a 3ª; a 1ª só por decisão do stakeholder (package.ps1 open -Major -Because).

function Get-ReleaseConfig([string]$Root) {
    $g = Join-Path $Root '.team-project/guards.json'
    if (-not (Test-Path -LiteralPath $g)) { return $null }
    try { $j = Read-Text $g | ConvertFrom-Json } catch { return $null }
    if (-not $j.PSObject.Properties['release'] -or $null -eq $j.release) { return $null }
    $c = $j.release
    $get = { param($n) if ($c.PSObject.Properties[$n] -and $null -ne $c.$n) { $c.$n } else { $null } }
    $files = @(@(& $get 'files') | Where-Object { $_ -and [string]$_.path -and [string]$_.pattern })
    if (-not $files.Count) { return $null }
    $code = & $get 'code'; if ($code -and -not ([string]$code.path -and [string]$code.pattern)) { $code = $null }
    $pre = & $get 'tagPrefix'; if ($null -eq $pre) { $pre = 'v' }
    return [pscustomobject]@{ Files = $files; Code = $code; Notes = [string](& $get 'notes'); Build = [string](& $get 'build'); Output = [string](& $get 'output'); Artifact = [string](& $get 'artifact'); TagPrefix = [string]$pre }
}
# Chave que ordena 1.07.00; $null quando não são três números.
function Get-VersionKey([string]$V) {
    $m = [regex]::Match(([string]$V).Trim(), '^(\d{1,5})\.(\d{1,5})\.(\d{1,5})$'); if (-not $m.Success) { return $null }
    return ([long]$m.Groups[1].Value * 10000000000L + [long]$m.Groups[2].Value * 100000L + [long]$m.Groups[3].Value)
}
# A próxima versão, com a mesma largura de cada casa (1.06.00 → 1.07.00; 1.6.0 → 1.7.0).
function Step-Version([string]$V, [string]$Part) {
    $p = $V.Trim() -split '\.'; $w = @($p | ForEach-Object { $_.Length }); $n = @($p | ForEach-Object { [int]$_ })
    switch ($Part) { 'major' { $n[0]++; $n[1] = 0; $n[2] = 0 } 'minor' { $n[1]++; $n[2] = 0 } default { $n[2]++ } }
    return ((0..2 | ForEach-Object { ([string]$n[$_]).PadLeft($w[$_], '0') }) -join '.')
}
function Read-PatternValues([string]$Root, $Spec) {
    $p = Join-Path $Root ([string]$Spec.path); if (-not (Test-Path -LiteralPath $p)) { return @() }
    return @([regex]::Matches((Read-Text $p), [string]$Spec.pattern) | ForEach-Object { $_.Groups[1].Value })
}
function Set-PatternValue([string]$Root, $Spec, [string]$Value) {
    $p = Join-Path $Root ([string]$Spec.path); $b = [System.IO.File]::ReadAllBytes($p)
    $bom = $b.Length -ge 3 -and $b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191
    $skip = if ($bom) { 3 } else { 0 }
    $t = (New-Object System.Text.UTF8Encoding($false)).GetString($b, $skip, $b.Length - $skip)
    $ms = @([regex]::Matches($t, [string]$Spec.pattern)); [array]::Reverse($ms)
    foreach ($m in $ms) { $g = $m.Groups[1]; $t = $t.Substring(0, $g.Index) + $Value + $t.Substring($g.Index + $g.Length) }
    [System.IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($bom)))
}
# A versão e o número interno escritos no projeto. Ok falso quando um arquivo falta, não casa ou diverge dos outros.
function Get-DeclaredRelease([string]$Root, $Cfg) {
    $all = @(); $bad = @()
    foreach ($f in $Cfg.Files) {
        $v = @(Read-PatternValues $Root $f)
        if (-not $v.Count) { $bad += "$($f.path) (o padrão não achou a versão)" } else { $all += @($v | ForEach-Object { [pscustomobject]@{ Path = [string]$f.path; V = $_ } }) }
    }
    $ver = if ($all.Count) { $all[0].V } else { '' }
    $bad += @($all | Where-Object { $_.V -ne $ver } | ForEach-Object { "$($_.Path) diz $($_.V)" })
    if ($ver -and $null -eq (Get-VersionKey $ver)) { $bad += "$($all[0].Path): '$ver' não tem três casas numéricas" }
    $code = $null
    if ($Cfg.Code) { $c = @(Read-PatternValues $Root $Cfg.Code); if ($c.Count -and $c[0] -match '^\d+$') { $code = [long]$c[0] } else { $bad += "$($Cfg.Code.path) (o padrão não achou o número interno)" } }
    return [pscustomobject]@{ Version = $ver; Code = $code; Ok = (-not $bad.Count); Bad = $bad }
}
function Get-MaxNumber($Values) {
    $v = @($Values | Where-Object { $null -ne $_ }); if (-not $v.Count) { return [long]0 }
    return [long]($v | Measure-Object -Maximum).Maximum
}
function Get-TopVersion($Values) { return (@($Values | Where-Object { $_ } | Sort-Object { Get-VersionKey $_ } -Descending) | Select-Object -First 1) }

$script:ReleaseCols = 'Versão', 'Código', 'Trilha', 'Branch', 'Parte de', 'Estado', 'Commit', 'Pacote', 'SHA-256', 'Data', 'Nota'
function Read-Releases([string]$Root) {
    $p = Join-Path $Root '.team-project/releases.md'; if (-not (Test-Path -LiteralPath $p)) { return @() }
    $o = @()
    foreach ($l in ((Read-Text $p) -split "`r?`n")) {
        if ($l -notmatch '^\|\s*\d+\.\d+\.\d+\s*\|') { continue }
        $c = @($l.Trim().Trim('|') -split '\|' | ForEach-Object { $x = $_.Trim(); if ($x -eq '—') { '' } else { $x } }); while ($c.Count -lt 11) { $c += '' }
        $o += [pscustomobject]@{ Version = $c[0]; Code = $(if ($c[1] -match '^\d+$') { [long]$c[1] } else { $null }); Owner = $c[2]; Branch = $c[3]; From = $c[4]; State = $c[5]; Commit = $c[6]; File = $c[7]; Hash = $c[8]; Date = $c[9]; Note = $c[10] }
    }
    return $o
}
function Write-Releases([string]$Root, $Rows) {
    $cell = { param($x) $s = (([string]$x) -replace '\|', '/' -replace '\s+', ' ').Trim(); if ($s) { $s } else { '—' } }
    $l = @('# Versões entregues', '', '> **Dono:** SM · gravado pelo `package.ps1` e pelo `git-flow.ps1` (v3.82.0), nunca à mão. Uma linha por versão, a mais nova primeiro.',
        '> Sprint sobe a 2ª casa; fix, a 3ª; a 1ª só por decisão do stakeholder. O código interno sobe a cada pacote.', '',
        ('| ' + ($script:ReleaseCols -join ' | ') + ' |'), ('|' + ('---|' * $script:ReleaseCols.Count)))
    foreach ($r in @($Rows | Sort-Object { Get-VersionKey $_.Version } -Descending)) {
        $l += '| ' + ((@($r.Version, $r.Code, $r.Owner, $r.Branch, $r.From, $r.State, $r.Commit, $r.File, $r.Hash, $r.Date, $r.Note) | ForEach-Object { & $cell $_ }) -join ' | ') + ' |'
    }
    [System.IO.File]::WriteAllText((Join-Path $Root '.team-project/releases.md'), (($l -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
}
function Get-ReleaseOwner([string]$Track, [string]$Id) { return "$(if ($Track -eq 'fix') { 'fix' } else { 'sprint' }) $(([string]$Id).Trim())" }
function Get-ReleaseRow([string]$Root, [string]$Track, [string]$Id) {
    $o = Get-ReleaseOwner $Track $Id
    return (@(Read-Releases $Root | Where-Object { $_.Owner -eq $o }) | Select-Object -First 1)
}
function Set-ReleaseRow([string]$Root, $Row) { Write-Releases $Root (@(Read-Releases $Root | Where-Object { $_.Owner -ne $Row.Owner }) + $Row) }
# A maior versão que já saiu: as linhas encerradas, a origem das reservas e a que o projeto declara, se ela não é uma reserva.
function Get-ReleaseFloor($Rows, $Decl) {
    $v = @($Rows | Where-Object { $_.State -ne 'reservada' } | ForEach-Object { $_.Version }) + @($Rows | ForEach-Object { $_.From })
    if (-not @($Rows | Where-Object { $_.Version -eq $Decl.Version }).Count) { $v += $Decl.Version }
    return (Get-TopVersion $v)
}
# Reserva a versão do sprint ou do fix (uma vez). @{ Row; New; Error }
function Invoke-ReleaseReserve([string]$Root, [string]$Track, [string]$Id, [string]$Branch = '', [string]$Major = '', [switch]$Renumber) {
    $cfg = Get-ReleaseConfig $Root; if (-not $cfg) { return @{ Row = $null; New = $false; Error = '' } }
    $rows = @(Read-Releases $Root); $own = Get-ReleaseOwner $Track $Id
    $row = @($rows | Where-Object { $_.Owner -eq $own }) | Select-Object -First 1
    if ($row -and $row.State -ne 'reservada') { return @{ Row = $row; New = $false; Error = $(if ($Major -or $Renumber) { "$($row.Version) já está $($row.State)" } else { '' }) } }
    if ($row -and -not $Major -and -not $Renumber) { return @{ Row = $row; New = $false; Error = '' } }
    $d = Get-DeclaredRelease $Root $cfg
    if (-not $d.Ok) { return @{ Row = $row; New = $false; Error = "a versão declarada no projeto não está consistente: $($d.Bad -join '; ')" } }
    $others = @($rows | Where-Object { $_.Owner -ne $own })
    $floor = Get-ReleaseFloor $rows $d
    $top = Get-TopVersion (@($others | ForEach-Object { $_.Version }) + $floor)
    $v = if ($Major) { Step-Version $top 'major' } elseif ($Track -eq 'fix') { Step-Version $floor 'patch' } else { Step-Version $top 'minor' }
    while (@($others | Where-Object { $_.Version -eq $v }).Count) { $v = Step-Version $v $(if ($Track -eq 'fix') { 'patch' } else { 'minor' }) }
    $code = $null
    if ($cfg.Code) { $code = if ($row -and $row.Code) { $row.Code } else { (Get-MaxNumber (@($others | ForEach-Object { $_.Code }) + $d.Code)) + 1 } }
    $br = if ($Branch) { $Branch } elseif ($row) { $row.Branch } else { '' }
    $note = if ($Major) { "1ª casa: $Major" } elseif ($row) { $row.Note } else { '' }
    $new = [pscustomobject]@{ Version = $v; Code = $code; Owner = $own; Branch = $br; From = $floor; State = 'reservada'; Commit = ''; File = ''; Hash = ''; Date = (Get-Date -Format 'yyyy-MM-dd'); Note = $note }
    Write-Releases $Root (@($others) + $new)
    return @{ Row = $new; New = $true; Error = '' }
}
# Escreve a versão e o código nos arquivos do projeto e faz o commit só deles. @{ Lines; Ok; Changed }
function Invoke-ReleaseBump([string]$Root, [string]$Track, [string]$Id) {
    $out = @{ Lines = @(); Ok = $true; Changed = $false }
    $cfg = Get-ReleaseConfig $Root; $row = Get-ReleaseRow $Root $Track $Id
    if (-not $cfg -or -not $row) { $out.Ok = $false; $out.Lines += "versão: sem versão reservada para $(Get-ReleaseOwner $Track $Id)"; return $out }
    if ($row.State -ne 'reservada') { $out.Lines += "versão: $($row.Version) já está $($row.State)"; return $out }
    $specs = @($cfg.Files); if ($cfg.Code) { $specs += $cfg.Code }
    $miss = @($specs | Where-Object { -not @(Read-PatternValues $Root $_).Count } | ForEach-Object { [string]$_.path })
    if ($miss.Count) { $out.Ok = $false; $out.Lines += "versão: nada escrito — o padrão de release não casa em $($miss -join ', ') (guards.json)"; return $out }
    # Outro pacote saiu no meio com código igual ou maior: o aparelho recusaria este.
    if ($cfg.Code) {
        $rows = @(Read-Releases $Root)
        $maxOut = Get-MaxNumber @($rows | Where-Object { $_.State -eq 'entregue' } | ForEach-Object { $_.Code })
        if ($null -eq $row.Code -or $row.Code -le $maxOut) { $row.Code = (Get-MaxNumber @($rows | ForEach-Object { $_.Code })) + 1; Set-ReleaseRow $Root $row }
    }
    $lab = "$($row.Version)$(if ($row.Code) { " (código $($row.Code))" })"
    $d = Get-DeclaredRelease $Root $cfg
    if ($d.Ok -and $d.Version -eq $row.Version -and (-not $cfg.Code -or $d.Code -eq $row.Code)) { $out.Lines += "versão: os arquivos já dizem $lab"; return $out }
    $paths = @($specs | ForEach-Object { [string]$_.path } | Select-Object -Unique)
    $git = Test-GitRepo $Root
    if ($git) {
        $dirty = @(Get-GitPending $Root | Where-Object { $paths -contains $_ })
        if ($dirty.Count) { $out.Ok = $false; $out.Lines += "versão: nada escrito — $($dirty -join ', ') tem alteração sem commit; faça o commit dela e rode package.ps1 bump"; return $out }
    }
    foreach ($f in $cfg.Files) { Set-PatternValue $Root $f $row.Version }
    if ($cfg.Code) { Set-PatternValue $Root $cfg.Code ([string]$row.Code) }
    $out.Changed = $true; $sha = ''
    if ($git) {
        $c = Invoke-GitCmd $Root (@('commit', '-q', '-m', "chore(versao): $lab — $($row.Owner)", '--') + @($paths | ForEach-Object { ":(literal)$_" }))
        if ($c.Code -ne 0) { $out.Ok = $false; $out.Lines += "versão: $lab escrita, mas o commit falhou — $($c.Out)"; return $out }
        $sha = " e em commit próprio ($((Invoke-GitCmd $Root @('rev-parse', '--short', 'HEAD')).Out))"
    }
    $out.Lines += "versão: $lab escrita em $($paths -join ', ')$sha"
    return $out
}
# Depois da última Task e antes da 1ª medição do portão: o pacote que o QA prova já tem a versão da entrega. Linhas a mostrar.
function Invoke-ReleaseBeforeGate([string]$Root, [string]$S, [string]$Id) {
    if (-not (Get-ReleaseConfig $Root)) { return @() }
    if ((Test-Path -LiteralPath (Join-Path $S 'gate.json')) -or (Test-Path -LiteralPath (Join-Path $S 'validation.md'))) { return @() }
    $t = @(Get-SprintTasks $S); if (-not $t.Count -or @($t | Where-Object { $_.Mark -ne $E.Done }).Count) { return @() }
    $row = Get-ReleaseRow $Root 'sprint' $Id; if (-not $row -or $row.State -ne 'reservada') { return @() }
    $b = Invoke-ReleaseBump $Root 'sprint' $Id
    if ($b.Ok -and -not $b.Changed) { return @() }
    return $b.Lines
}
# Antes do portão, com a versão já escrita: o texto das novidades. @{ Ask; Lines } — Ask = o PO ainda tem de escrever. O texto que ele
# deixou sem commit entra em commit próprio aqui.
function Get-ReleaseNotesStep([string]$Root, [string]$S, [string]$Id) {
    $r = @{ Ask = $false; Lines = @(); Row = $null; Notes = '' }
    $cfg = Get-ReleaseConfig $Root; if (-not $cfg -or -not $cfg.Notes -or -not (Test-GitRepo $Root)) { return $r }
    if ((Test-Path -LiteralPath (Join-Path $S 'gate.json')) -or (Test-Path -LiteralPath (Join-Path $S 'validation.md'))) { return $r }
    $t = @(Get-SprintTasks $S); if (-not $t.Count -or @($t | Where-Object { $_.Mark -ne $E.Done }).Count) { return $r }
    $row = Get-ReleaseRow $Root 'sprint' $Id; if (-not $row -or $row.State -ne 'reservada' -or (Get-NoNotesReason $row)) { return $r }
    $r.Row = $row; $r.Notes = $cfg.Notes
    if (@(Get-GitPending $Root) -contains $cfg.Notes) {
        $c = Invoke-GitCmd $Root @('commit', '-q', '-m', "docs(versao): novidades da $($row.Version)", '--', ":(literal)$($cfg.Notes)")
        $r.Lines += $(if ($c.Code -eq 0) { "versão: novidades da $($row.Version) em commit próprio ($((Invoke-GitCmd $Root @('rev-parse', '--short', 'HEAD')).Out))" } else { "versão: o commit das novidades falhou — $($c.Out)" })
    }
    $r.Ask = -not @(Get-ReleaseNotesAdded $Root $cfg).Count
    return $r
}
# O "sem novidade: <motivo>" que o package.ps1 open -NoNotes deixou na linha.
function Get-NoNotesReason($Row) { $m = [regex]::Match([string]$Row.Note, 'sem novidade: (.+)$'); if ($m.Success) { return $m.Groups[1].Value.Trim() } else { return '' } }
# Gera o pacote: roda release.build e, quando release.output diz onde o comando o deixa, copia para o nome da versão. @{ Lines; Ok }
function Invoke-ReleaseBuild([string]$Root, [string]$Track, [string]$Id) {
    $o = @{ Lines = @(); Ok = $false }; $cfg = Get-ReleaseConfig $Root; $row = Get-ReleaseRow $Root $Track $Id
    if (-not $row) { $o.Lines += "pacote: sem versão reservada para $(Get-ReleaseOwner $Track $Id): package.ps1 open"; return $o }
    if ($row.State -ne 'reservada') { $o.Lines += "pacote: a $($row.Version) já está $($row.State) — não gero outro com o mesmo número"; return $o }
    if (-not $cfg.Build -or -not $cfg.Artifact) { $o.Lines += 'pacote: guards.json → release sem build ou sem artifact'; return $o }
    $d = Get-DeclaredRelease $Root $cfg
    if (-not $d.Ok -or $d.Version -ne $row.Version) { $o.Lines += "pacote: não gerado — os arquivos dizem $($d.Version) e a entrega é $($row.Version): package.ps1 bump"; return $o }
    $t0 = (Get-Date).ToUniversalTime().AddSeconds(-2); $cmd = Expand-ReleaseText $cfg.Build $row.Version
    Push-Location -LiteralPath $Root
    try { $ea = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; & powershell -NoProfile -ExecutionPolicy Bypass -Command "$cmd; exit `$LASTEXITCODE" 2>&1 | ForEach-Object { [Console]::Out.WriteLine("$_") }; $x = $LASTEXITCODE } finally { $ErrorActionPreference = $ea; Pop-Location }
    if ($x -ne 0) { $o.Lines += "pacote: o comando saiu com $x — $cmd"; return $o }
    $art = Join-Path $Root (Expand-ReleaseText $cfg.Artifact $row.Version)
    $src = if ($cfg.Output) { Join-Path $Root (Expand-ReleaseText $cfg.Output $row.Version) } else { $art }
    if (-not (Test-Path -LiteralPath $src) -or (Get-Item -LiteralPath $src).LastWriteTimeUtc -lt $t0) { $o.Lines += "pacote: o comando saiu com 0, mas $src não foi gerado agora"; return $o }
    if ($src -ne $art) { New-Item -ItemType Directory -Force (Split-Path $art) | Out-Null; Copy-Item -LiteralPath $src -Destination $art -Force }
    $o.Ok = $true; $o.Lines += "pacote: $(Expand-ReleaseText $cfg.Artifact $row.Version) gerado ($($row.Version)$(if ($row.Code) { ", código $($row.Code)" }))"
    return $o
}
function Expand-ReleaseText([string]$T, [string]$V) { return $T.Replace('{versionDash}', ($V -replace '\.', '-')).Replace('{version}', $V) }

# versionName e versionCode de dentro do APK (AndroidManifest.xml binário). $null quando não é um APK legível.
function Get-ApkIdentity([string]$Path) {
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
        $z = [System.IO.Compression.ZipFile]::OpenRead($Path)
        try {
            $en = $z.GetEntry('AndroidManifest.xml'); if (-not $en) { return $null }
            $ms = New-Object System.IO.MemoryStream; $st = $en.Open(); try { $st.CopyTo($ms) } finally { $st.Dispose() }
            $b = $ms.ToArray()
        } finally { $z.Dispose() }
        $u16 = { param($o) [int][BitConverter]::ToUInt16($b, [int]$o) }; $u32 = { param($o) [long][BitConverter]::ToUInt32($b, [int]$o) }
        $data = 0; $idx = 0; $utf8 = $false; $ids = @(); $o = 8
        while ($o + 8 -le $b.Length) {
            $ty = & $u16 $o; $hs = & $u16 ($o + 2); $sz = & $u32 ($o + 4); if ($sz -lt 8) { break }
            if ($ty -eq 1) { $utf8 = ((& $u32 ($o + 16)) -band 256) -ne 0; $data = $o + (& $u32 ($o + 20)); $idx = $o + $hs }
            elseif ($ty -eq 0x180) { for ($k = $o + $hs; $k -lt $o + $sz; $k += 4) { $ids += (& $u32 $k) } }
            elseif ($ty -eq 0x102) {
                $x = $o + $hs; $a = $x + (& $u16 ($x + 8)); $as = & $u16 ($x + 10); $n = & $u16 ($x + 12); $name = ''; $code = $null
                for ($k = 0; $k -lt $n; $k++) {
                    $at = $a + $k * $as; $ni = & $u32 ($at + 4); $id = if ($ni -lt $ids.Count) { $ids[[int]$ni] } else { 0 }
                    if ($id -eq 0x0101021b) { $code = & $u32 ($at + 16) }
                    elseif ($id -eq 0x0101021c -and $b[$at + 15] -eq 3 -and $idx) {
                        $p = [int]($data + (& $u32 ($idx + 4 * (& $u32 ($at + 16)))))
                        if ($utf8) {
                            $p += $(if ($b[$p] -band 128) { 2 } else { 1 }); $len = [int]$b[$p]
                            if ($len -band 128) { $p++; $len = (($len -band 127) -shl 8) + $b[$p] }
                            $name = [Text.Encoding]::UTF8.GetString($b, $p + 1, $len)
                        } else { $name = [Text.Encoding]::Unicode.GetString($b, $p + 2, 2 * (& $u16 $p)) }
                    }
                }
                return [pscustomobject]@{ Version = $name; Code = $code }
            }
            $o += $sz
        }
    } catch { }
    return $null
}
# As linhas que a branch acrescentou ao texto das novidades, fora a linha da própria versão.
function Get-ReleaseNotesAdded([string]$Root, $Cfg) {
    $base = Get-GitBase $Root; if (-not $base) { return @() }
    $from = if (Test-GitRef $Root "origin/$base") { "origin/$base" } else { $base }
    $mb = (Invoke-GitCmd $Root @('merge-base', $from, 'HEAD')).Out; if ($mb -notmatch '^[0-9a-f]{7,}$') { return @() }
    $rx = @($Cfg.Files | ForEach-Object { [string]$_.pattern }); $o = @()
    foreach ($l in ((Invoke-GitCmd $Root @('diff', '--unified=0', $mb, '--', ":(literal)$($Cfg.Notes)")).Out -split "`r?`n")) {
        if ($l -notmatch '^\+(?!\+\+)\s*\S') { continue }
        $ln = $l.Substring(1); if (-not @($rx | Where-Object { $ln -match $_ }).Count) { $o += $ln }
    }
    return $o
}
# A conferência do fechamento. @{ Row; Items = lista @{ Ok; Item; Detail }; File; Hash }
function Test-ReleasePackage([string]$Root, [string]$Track, [string]$Id, [string]$NoNotes = '') {
    $cfg = Get-ReleaseConfig $Root; $row = Get-ReleaseRow $Root $Track $Id
    $r = @{ Row = $row; Items = @(); File = ''; Hash = '' }
    $item = { param($ok, $name, $det) [pscustomobject]@{ Ok = [bool]$ok; Item = $name; Detail = $det } }
    if (-not $row) { $r.Items += & $item $false 'reserva' "nenhuma versão reservada para $(Get-ReleaseOwner $Track $Id): package.ps1 open"; return $r }
    $out = @(Read-Releases $Root | Where-Object { $_.State -eq 'entregue' -and $_.Owner -ne $row.Owner })
    $max = Get-TopVersion @($out | ForEach-Object { $_.Version })
    $ok = -not $max -or (Get-VersionKey $row.Version) -gt (Get-VersionKey $max)
    $r.Items += & $item $ok 'número' $(if ($ok) { "$($row.Version), acima da última que saiu ($(if ($max) { $max } else { $row.From }))" } else { "$($row.Version) não passa da $max, que já saiu: package.ps1 open -Renumber e depois bump" })
    $d = Get-DeclaredRelease $Root $cfg
    $ok = $d.Ok -and $d.Version -eq $row.Version
    $r.Items += & $item $ok 'arquivos' $(if ($ok) { "todos dizem $($row.Version)" } elseif (-not $d.Ok) { $d.Bad -join '; ' } else { "dizem $($d.Version), a entrega é $($row.Version): package.ps1 bump" })
    if ($cfg.Code) {
        $mc = Get-MaxNumber @($out | ForEach-Object { $_.Code })
        $ok = $null -ne $d.Code -and $d.Code -eq $row.Code -and $d.Code -gt $mc
        $r.Items += & $item $ok 'código' $(if ($ok) { "$($d.Code)" } else { "o projeto diz $($d.Code), a entrega é $($row.Code) e o último pacote saiu com ${mc}: package.ps1 bump" })
    }
    if (-not $NoNotes) { $NoNotes = Get-NoNotesReason $row }
    $git = Test-GitRepo $Root; $docGlobs = @(Get-GitSetting $Root 'docsPaths' @('docs/**', 'README.md', 'CHANGELOG.md'))
    if ($cfg.Notes) {
        $n = @(if ($git) { Get-ReleaseNotesAdded $Root $cfg })
        $ok = $n.Count -gt 0 -or -not $git -or [bool]$NoNotes
        $r.Items += & $item $ok 'novidades' $(if ($NoNotes) { "sem novidade para quem usa: $NoNotes" } elseif ($n.Count) { "$($cfg.Notes) ganhou texto nesta branch" } elseif (-not $git) { 'projeto sem git: não conferido' } else { "$($cfg.Notes) não ganhou texto nesta branch: o PO escreve o que mudou para quem usa (ou -NoNotes `"<motivo>`")" })
    }
    if ($git) {
        $mod = @((Invoke-GitCmd $Root @('status', '--porcelain', '-uno')).Out -split "`r?`n" | Where-Object { $_.Trim() } | ForEach-Object { ($_.Trim() -replace '^\S+\s+', '').Trim('"') } | Where-Object { $_ -notmatch '^\.team-project(/|$)' -and -not (Test-GlobMatch $_ $docGlobs) })
        $r.Items += & $item (-not $mod.Count) 'commit' $(if ($mod.Count) { "alteração sem commit no que entra no pacote: $(($mod | Select-Object -First 5) -join ', ')" } else { 'nada pendente no que entra no pacote' })
    }
    if ($cfg.Artifact) {
        $rel = Expand-ReleaseText $cfg.Artifact $row.Version; $full = Join-Path $Root $rel
        $how = "o operator gera: $(if ($cfg.Build) { 'package.ps1 build' } else { '(guards.json → release.build vazio)' })"
        if (-not (Test-Path -LiteralPath $full)) { $r.Items += & $item $false 'pacote' "$rel não existe — $how" }
        else {
            $r.File = $rel; $r.Hash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.Substring(0, 12).ToLowerInvariant(); $why = ''
            $twin = @($out | Where-Object { $_.Hash -eq $r.Hash }) | Select-Object -First 1
            if ($twin) { $why = "é o mesmo arquivo da $($twin.Version)" }
            if (-not $why -and $git) {
                $ct = (Invoke-GitCmd $Root (@('log', '-1', '--format=%ct', '--', '.') + @($docGlobs | ForEach-Object { ":(exclude,glob)$_" }))).Out
                if ($ct -match '^\d+$' -and (Get-Item -LiteralPath $full).LastWriteTimeUtc -lt [DateTimeOffset]::FromUnixTimeSeconds([long]$ct).UtcDateTime) { $why = 'é anterior ao último commit do produto' }
            }
            if (-not $why -and $rel -match '(?i)\.apk$') {
                $a = Get-ApkIdentity $full
                if (-not $a) { $why = 'não é um APK de que se leia a versão' }
                elseif ($a.Version -ne $row.Version -or ($row.Code -and $a.Code -ne $row.Code)) { $why = "por dentro diz $($a.Version) (código $($a.Code))" }
            }
            $r.Items += & $item (-not $why) 'pacote' $(if ($why) { "$rel $why — $how" } else { "$rel · sha256 $($r.Hash)" })
        }
    }
    return $r
}
# Encerra a linha e cria a tag no HEAD. Linhas a mostrar.
function Close-Release([string]$Root, $Check, [string]$NoPackage = '', [string]$NoNotes = '') {
    $row = $Check.Row; $cfg = Get-ReleaseConfig $Root; $git = Test-GitRepo $Root; $o = @()
    $row.Date = Get-Date -Format 'yyyy-MM-dd'; if ($git) { $row.Commit = (Invoke-GitCmd $Root @('rev-parse', '--short', 'HEAD')).Out }
    if ($NoPackage) { $row.State = 'sem pacote'; $row.Note = $NoPackage; Set-ReleaseRow $Root $row; return @("versão: $($row.Version) encerrada sem pacote — $NoPackage") }
    $row.State = 'entregue'; $row.File = $Check.File; $row.Hash = $Check.Hash
    if ($NoNotes -and -not (Get-NoNotesReason $row)) { $row.Note = (@($row.Note, "sem novidade: $NoNotes") | Where-Object { $_ }) -join ' · ' }
    Set-ReleaseRow $Root $row; $o += "versão: $($row.Version) entregue — registrada em .team-project/releases.md"
    if (-not $git) { return $o }
    $tag = "$($cfg.TagPrefix)$($row.Version)"
    if (Test-GitRef $Root "refs/tags/$tag") { $o += "git: a tag $tag já existe — não mexi nela" }
    else { $t = Invoke-GitCmd $Root @('tag', '-a', $tag, '-m', "$tag — $($row.Owner)"); $o += $(if ($t.Code -eq 0) { "git: tag $tag criada em $($row.Commit)" } else { "git: a tag $tag falhou — $($t.Out)" }) }
    if (Test-GitRemote $Root) {
        if ([bool](Get-GitSetting $Root 'push' $true)) { $p = Invoke-GitCmd $Root @('push', 'origin', "refs/tags/$tag"); $o += $(if ($p.Code -eq 0) { "git: push da tag $tag feito" } else { "git: o push da tag falhou — o stakeholder roda: git push origin $tag" }) }
        else { $o += "git: guards.json → git.push = false — o stakeholder roda também: git push origin $tag" }
    }
    return $o
}
# Sprint fechado na retrospectiva com a versão ainda só reservada: o seguinte não abre o quadro.
function Get-PendingReleases([string]$Root, [string]$Except = '') {
    if (-not (Get-ReleaseConfig $Root)) { return @() }
    return @(Read-Releases $Root | Where-Object { $_.State -eq 'reservada' -and $_.Owner -match '^sprint (\d+)$' -and $Matches[1] -ne $Except -and (Test-Path -LiteralPath (Join-Path $Root ".team-project/sprints/$($Matches[1])/retrospective.md")) })
}
