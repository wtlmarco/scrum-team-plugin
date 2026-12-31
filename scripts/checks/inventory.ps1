# Inventário das peças do código (v3.69.1, régua de qualidade — plano v3.69 §5.2 item 4): as classes, componentes, serviços
# e funções exportadas de cada arquivo de produção, com o módulo do SDD técnico (03 §Módulos). Gerado pelo script, nunca
# escrito à mão; o Arquiteto o lê antes de criar peça nova (§2a do plano: reuses · extends · new). O plan.ps1 faz a mesma
# leitura sozinho e reprova o new: de nome parecido com uma peça existente sem o porquê de ela não servir.
# Uso (raiz do projeto): powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/inventory.ps1" [-Root <projeto>]
#   -Name <nome>  em vez de gravar, lista as peças de nome igual ou parecido (a mesma conferência do plan.ps1)
# Saída: .team-project/architect/inventory.md · exit 0 · 2 = erro de uso.

param(
    [string]$Name = '',
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot 'quality-lib.ps1')
. (Join-Path $PSScriptRoot 'quality-phases.ps1')

try {
    if (-not (Test-Path -LiteralPath (Join-Path $Root '.team-project'))) { [Console]::Error.WriteLine('inventory: .team-project/ não existe — rode na raiz do projeto ou passe -Root.'); exit 2 }
    $ctx = Get-QmContext $Root
    $inv = @(Get-QmInventory $Root $ctx)
    if ($Name) {
        $sim = @(Find-QmSimilarPieces $Name $inv)
        if (-not $sim.Count) { [Console]::Out.WriteLine("inventory: nenhuma peça com nome igual ou parecido com '$Name' em $(@($inv | Where-Object { $_.Kind -eq 'arquivo' }).Count) arquivo(s)"); exit 0 }
        [Console]::Out.WriteLine("inventory: $($sim.Count) peça(s) com nome igual ou parecido com '$Name':")
        foreach ($s in $sim) { [Console]::Out.WriteLine("  $($s.Name) · $($s.Path)$(if ($s.Module) { " · módulo $($s.Module)" })") }
        exit 0
    }
    $files = @($inv | Where-Object { $_.Kind -eq 'arquivo' })
    $L = New-Object System.Collections.ArrayList
    [void]$L.Add('# Inventário das peças do código')
    [void]$L.Add('')
    [void]$L.Add("> Gerado por ``inventory.ps1`` em $(Get-Date -Format 'yyyy-MM-dd HH:mm') — não edite. $($files.Count) arquivo(s) de produção, $(@($inv | Where-Object { $_.Kind -eq 'peça' }).Count) peça(s) nomeada(s)$(if ($ctx.Doc) { "; módulos de $($ctx.Doc)" } else { '; sem SDD técnico com §Módulos' }). Antes de um ``new:`` na §2a do plano, procure aqui a peça que já faz o mesmo (``standards/implementation-principles.md`` §4.6).")
    [void]$L.Add('')
    foreach ($grp in @($files | Group-Object { if ($_.Module) { $_.Module } else { '(fora de módulo)' } } | Sort-Object Name)) {
        [void]$L.Add("## $($grp.Name)")
        [void]$L.Add('')
        [void]$L.Add('| Arquivo | Peças |')
        [void]$L.Add('|---|---|')
        foreach ($f in @($grp.Group | Sort-Object Path)) {
            $pieces = @($inv | Where-Object { $_.Kind -eq 'peça' -and $_.Path -eq $f.Path } | ForEach-Object { "``$($_.Name)``" })
            [void]$L.Add("| ``$($f.Path)`` | $(if ($pieces.Count) { $pieces -join ', ' } else { '—' }) |")
        }
        [void]$L.Add('')
    }
    $out = Join-Path $Root '.team-project/architect/inventory.md'
    New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
    [System.IO.File]::WriteAllText($out, ($L -join "`n"), (New-Object System.Text.UTF8Encoding($false)))
    [Console]::Out.WriteLine("inventory: $($files.Count) arquivo(s), $(@($inv | Where-Object { $_.Kind -eq 'peça' }).Count) peça(s) → .team-project/architect/inventory.md")
    exit 0
} catch {
    [Console]::Error.WriteLine("inventory: erro — $($_.Exception.Message)")
    exit 2
}
