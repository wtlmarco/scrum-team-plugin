# v3.82.0 — a versão e o pacote da entrega (sprint ou fix). Dono: SM. Roda pela SESSÃO, na raiz do projeto.
#   powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/package.ps1" open   [-Track sprint|fix] [-Id <n|B-001>] [-Major -Because "<decisão do stakeholder>"] [-Renumber] [-NoNotes "<motivo>"]
#   … package.ps1 bump   [-Track …] [-Id …]                       escreve a versão nos arquivos do projeto e faz o commit
#   … package.ps1 build  [-Track …] [-Id …]                       gera o pacote com o nome da versão (quem roda é o operator)
#   … package.ps1 check  [-Track …] [-Id …] [-NoNotes "<motivo>"] confere a entrega; o git-flow.ps1 finish roda a mesma conferência
#   … package.ps1 status                                          as versões registradas
# O next e o git-flow.ps1 begin já fazem open e bump; aqui ficam a 1ª casa, a renumeração e a conferência avulsa.
# Configuração: guards.json → release (package-lib.ps1). Sem ela, diz que está desligado e sai com 0.
# Exit 0 ok · 1 a entrega não passa · 2 uso.
param(
    [Parameter(Position = 0, Mandatory = $true)][ValidateSet('open', 'bump', 'build', 'check', 'status')][string]$Action,
    [ValidateSet('', 'sprint', 'fix')][string]$Track = '',
    [string]$Id = '',
    [switch]$Major,
    [string]$Because = '',
    [switch]$Renumber,
    [string]$NoNotes = '',
    [string]$Root = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root
. (Join-Path $PSScriptRoot '..\..\hooks\common.ps1')   # Test-GlobMatch
function Say([string]$T) { [Console]::Out.WriteLine($T) }
function Stop-Usage([string]$T) { [Console]::Error.WriteLine("package: $T"); exit 2 }

$cfg = Get-ReleaseConfig $Root
if (-not $cfg) { Say 'package: guards.json sem a chave release — versão e pacote não são conferidos neste projeto (modelo em deliverables/team-project/guards.json)'; exit 0 }
if ($Action -eq 'status') {
    $d = Get-DeclaredRelease $Root $cfg
    Say "package: o projeto declara $($d.Version)$(if ($d.Code) { " (código $($d.Code))" })$(if (-not $d.Ok) { " — INCONSISTENTE: $($d.Bad -join '; ')" })"
    foreach ($r in @(Read-Releases $Root)) { Say "  $($r.Version)$(if ($r.Code) { " ($($r.Code))" }) · $($r.Owner) · $($r.State) · $($r.Branch)$(if ($r.File) { " · $($r.File)" })" }
    exit $(if ($d.Ok) { 0 } else { 1 })
}
$tg = Resolve-RunTarget $Root $Track $Id; $Track = $tg.Track; $Id = $tg.Id
if (-not $Id) { Stop-Usage 'sem -Id e sem .active-run — diga o sprint (-Id 7) ou o fix (-Track fix -Id B-002).' }
if ($Major -and -not $Because.Trim()) { Stop-Usage '-Major pede -Because "<a decisão do stakeholder, com a data>": a 1ª casa só sobe por decisão dele.' }

if ($Action -eq 'open') {
    $old = Get-ReleaseRow $Root $Track $Id
    $br = if ($old) { '' } else { Get-LegacyRunBranch $Root $Track $Id }
    $why = if ($Major) { $Because.Trim() } else { '' }
    $r = Invoke-ReleaseReserve $Root $Track $Id $br $why -Renumber:$Renumber
    if ($r.Error) { [Console]::Error.WriteLine("package: $($r.Error)"); exit 1 }
    # A branch acompanha a renumeração só quando tem o nome da versão antiga; o trabalho feito continua nela.
    if ($r.New -and $old -and $old.Branch -and $old.Branch.EndsWith("/v$($old.Version)")) {
        $nb = $old.Branch.Substring(0, $old.Branch.Length - $old.Version.Length) + $r.Row.Version
        if ((Test-GitRepo $Root) -and (Test-GitRef $Root "refs/heads/$($old.Branch)")) {
            $m = Invoke-GitCmd $Root @('branch', '-m', $old.Branch, $nb)
            if ($m.Code -ne 0) { Set-ReleaseRow $Root $old; [Console]::Error.WriteLine("package: a branch não mudou de nome, e a versão ficou como estava — $($m.Out)"); exit 1 }
            Say "git: a branch $($old.Branch) agora é $nb"
        }
        $r.Row.Branch = $nb; Set-ReleaseRow $Root $r.Row
    }
    if ($NoNotes.Trim() -and $r.Row.State -eq 'reservada' -and -not (Get-NoNotesReason $r.Row)) { $r.Row.Note = (@($r.Row.Note, "sem novidade: $($NoNotes.Trim())") | Where-Object { $_ }) -join ' · '; Set-ReleaseRow $Root $r.Row }
    Say "versão: $($r.Row.Version)$(if ($r.Row.Code) { " (código $($r.Row.Code))" }) $(if ($r.New) { 'reservada' } else { 'já reservada' }) para $($r.Row.Owner), a partir da $($r.Row.From)"
    exit 0
}
if ($Action -eq 'build') { $b = Invoke-ReleaseBuild $Root $Track $Id; foreach ($l in $b.Lines) { Say $l }; exit $(if ($b.Ok) { 0 } else { 1 }) }
if ($Action -eq 'bump') { $b = Invoke-ReleaseBump $Root $Track $Id; foreach ($l in $b.Lines) { Say $l }; exit $(if ($b.Ok) { 0 } else { 1 }) }

$c = Test-ReleasePackage $Root $Track $Id $NoNotes.Trim()
Say "package check — $(Get-ReleaseOwner $Track $Id)$(if ($c.Row) { " · $($c.Row.Version)" })"
foreach ($i in $c.Items) { Say "  $(if ($i.Ok) { 'ok    ' } else { 'falhou' }) · $($i.Item) · $($i.Detail)" }
exit $(if (@($c.Items | Where-Object { -not $_.Ok }).Count) { 1 } else { 0 })
