# v3.65.14 (J) — o git do sprint e do fix: a branch do run, e no fechamento o commit da documentação, o push e o texto do PR.
# Uso (na raiz do projeto, pela SESSÃO — nunca por subagente: o push é ação de fora):
#   powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/git-flow.ps1" begin  [-Track sprint|fix] [-Id <n|B-001>]
#   powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/git-flow.ps1" finish [-Track sprint|fix] [-Id <n|B-001>] [-Title "<objetivo>"]
# Sem -Track/-Id, lê o .team-project/.active-run (e, no sprint, o "Sprint corrente" do README).
#   begin  → cria a branch feat/sprint-<n> ou fix/<id> a partir da base (guards.json → git.base, padrão develop; sem ela, main)
#            ou volta a ela; com alteração pendente fora de .team-project/, não troca e avisa (o run segue na branch atual).
#   finish → commit "docs: …" dos caminhos de git.docsPaths que estão pendentes, git push -u origin <branch> (git.push) e o
#            título e o corpo do PR para a base, na tela e em .team-project/pr/<branch>.md, com o link de abertura (GitHub).
# v3.82.0, com guards.json → release: o begin reserva a versão (branch feat/v<versão> ou fix/v<versão>) e a escreve nos arquivos; o
#   finish só fecha com a conferência do package.ps1 check em ok (senão exit 1, nada feito) e cria a tag v<versão>.
#   -NoNotes "<motivo>" = nada muda para quem usa · -NoPackage "<motivo>" = a entrega não gera pacote. O motivo fica no releases.md.
# O commit de cada Task é do run.ps1 done (Save-TaskCommit), como antes. Exit 0 · 2 = uso.
param(
    [Parameter(Position = 0, Mandatory = $true)][ValidateSet('begin', 'finish')][string]$Action,
    [ValidateSet('', 'sprint', 'fix')][string]$Track = '',
    [string]$Id = '',
    [string]$Title = '',
    [string]$NoPackage = '',
    [string]$NoNotes = '',
    [string]$Root = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot '..\..\hooks\common.ps1')   # Test-GlobMatch (git.docsPaths)
$tp = Join-Path $Root '.team-project'
function Say([string]$T) { [Console]::Out.WriteLine($T) }

$tg = Resolve-RunTarget $Root $Track $Id; $Track = $tg.Track; $Id = $tg.Id
if (-not $Id) { [Console]::Error.WriteLine('git-flow: sem -Id e sem .active-run — diga o sprint (-Id 7) ou o fix (-Track fix -Id B-002).'); exit 2 }

if ($Action -eq 'begin') {
    # v3.67.12: no fix run, o marcador do run sai daqui, junto com a branch — antes, a sessão gravava o .active-run e depois
    # rodava o begin (dois passos de memória; no sprint run, o esquecido deixou o S8 do projeto piloto sem branch e sem guardas).
    $arP = Join-Path $tp '.active-run'
    if ($Track -eq 'fix' -and (Test-Path -LiteralPath $tp) -and -not (Test-Path -LiteralPath $arP)) {
        [System.IO.File]::WriteAllText($arP, (@{ trilha = 'fix'; id = $Id; desde = (Get-Date -Format 'yyyy-MM-dd HH:mm') } | ConvertTo-Json -Compress), (New-Object System.Text.UTF8Encoding($false)))
        Say "run: run ativo gravado (.team-project/.active-run · fix $Id) — as guardas do run valem daqui em diante; a sessão não grava nem apaga o marcador"
    }
    $r = Invoke-GitBegin $Root $Track $Id
    foreach ($l in $r.Lines) { Say $l }
    if (-not $r.Lines.Count -and $r.Branch) { Say "git: já na branch $($r.Branch)" }
    exit 0
}

# finish: o que ficou pendente e o veredito, no sprint.
$pending = @(); $verdict = ''
if ($Track -eq 'sprint') {
    $S = Join-Path $tp "sprints/$Id"
    if (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md')) {
        $pending = @(Get-SprintTasks $S | Where-Object { $_.Mark -ne $E.Done } | ForEach-Object { "$($_.Id) — $($_.Title)" })
        if (-not $Title) { $gm = [regex]::Match((Read-Text (Join-Path $S 'sprint-backlog.md')), '(?m)^\*\*(Objetivo|Meta)( do sprint)?:\*\*\s*([^\r\n]+)'); if ($gm.Success) { $Title = $gm.Groups[3].Value.Trim() } }
    }
    $vp = Join-Path $S 'validation.md'
    if (Test-Path -LiteralPath $vp) { $vm = [regex]::Match((Read-Text $vp), '(?m)^\*\*Veredito:\*\*\s*([^\r\n]+)'); if ($vm.Success) { $verdict = "veredito do portão: $($vm.Groups[1].Value.Trim())" } }
}
$rel = $null; $closeRel = $false; $NoPackage = $NoPackage.Trim(); $NoNotes = $NoNotes.Trim()
if (Get-ReleaseConfig $Root) {
    $rel = Test-ReleasePackage $Root $Track $Id $NoNotes
    if ($rel.Row -and $rel.Row.State -ne 'reservada') { Say "versão: $($rel.Row.Version) já está $($rel.Row.State)" }
    else {
        $closeRel = $true
        if ($rel.Row -and (Test-GitRepo $Root) -and [bool](Get-GitSetting $Root 'branchPerRun' $true)) {
            $want = Get-RunBranchName $Track $Id $Root; $cur = (Invoke-GitCmd $Root @('rev-parse', '--abbrev-ref', 'HEAD')).Out
            if ($cur -ne $want) { $rel.Items += [pscustomobject]@{ Ok = $false; Item = 'branch'; Detail = "o projeto está em $cur, e a entrega é da $want" } }
        }
        $bad = @($rel.Items | Where-Object { -not $_.Ok -and (-not $NoPackage -or $_.Item -in 'reserva', 'branch') })
        if ($bad.Count) {
            [Console]::Error.WriteLine('git-flow finish: a entrega não fecha — nada foi feito (sem commit, tag, push nem PR):')
            foreach ($i in $bad) { [Console]::Error.WriteLine("  falhou · $($i.Item) · $($i.Detail)") }
            exit 1
        }
    }
}
$r = Invoke-GitFinish $Root $Track $Id $Title $pending $verdict
foreach ($l in $r.Lines) { Say $l }
if ($closeRel) { foreach ($l in (Close-Release $Root $rel $NoPackage $NoNotes)) { Say $l } }
if ($rel -and $r.Title) {
    $rr = Get-ReleaseRow $Root $Track $Id; $r.Title = "v$($rr.Version) — $($r.Title)"
    $r.Body += "`n`n### Versão`n- $($rr.Version)$(if ($rr.Code) { " (código $($rr.Code))" }) · $(if ($rr.File) { "$(Split-Path $rr.File -Leaf) · sha256 $($rr.Hash)" } else { "sem pacote: $($rr.Note)" })"
}
# A última gravação do quadro: com a retrospectiva escrita, a Review sai como feita (v3.82.0).
if ($Track -eq 'sprint') { try { $null = & (Join-Path $PSScriptRoot 'kanban.ps1') -Sprint $Id -Root $Root 2>&1 } catch { } }
# v3.67.12: o fechamento do bloco encerra o fix run — o marcador sai aqui, não pela mão da sessão.
if ($Track -eq 'fix') {
    $arP = Join-Path $tp '.active-run'
    if (Test-Path -LiteralPath $arP) { try { $j = Read-Text $arP | ConvertFrom-Json; if ([string]$j.trilha -eq 'fix' -and [string]$j.id -eq $Id) { Remove-Item -LiteralPath $arP -Force; Say "run: fix $Id fechado — run ativo encerrado (.active-run apagado)" } } catch { } }
}
if ($r.Title) {
    $branch = Get-RunBranchName $Track $Id $Root
    $prDir = Join-Path $tp 'pr'; New-Item -ItemType Directory -Force $prDir | Out-Null
    $prFile = Join-Path $prDir (($branch -replace '[\\/]', '-') + '.md')
    [System.IO.File]::WriteAllText($prFile, "# $($r.Title)`n`n$($r.Body)`n", (New-Object System.Text.UTF8Encoding($false)))
    Say ''
    Say "PR para $(Get-GitBase $Root) — cole no GitHub$(if ($r.Url) { " ($($r.Url))" }) · cópia em .team-project/pr/$(Split-Path $prFile -Leaf)"
    Say '----- título -----'
    Say $r.Title
    Say '----- descrição -----'
    Say $r.Body
    Say '------------------'
}
exit 0
