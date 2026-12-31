# v3.67.3 — a pendência do stakeholder no lugar onde a G3 a procura: dentro da §7 do .team-project/README.md (R34).
# A sessão gravava a linha à mão. No garden (S7, 29/11), o item caiu no fim do arquivo, depois de "## Regras", e a G3 recusou
# o formulário três vezes com a linha já gravada. Os itens 167 a 191, de 23/11, tinham caído no mesmo lugar.
# Uso (raiz do projeto):
#   pending.ps1 add -Where <S7|B-003|terminal…> -Point "<④ H-012|fechamento…>" -Text "<a pergunta>" -Material "<ponteiro>"
#       grava "N. [<ID> · <onde> · <ponto>] <pergunta> — material: <ponteiro> — aaaa-mm-dd hh:mm" no fim da §7, com o próximo
#       número livre, e imprime o prefixo com que a pergunta começa. A mesma pendência ainda aberta não se grava duas vezes.
#   pending.ps1 resolve -N <n> -Summary "<a decisão em frase simples>"   marca a linha N como [RESOLVIDO em aaaa-mm-dd — …]
#   pending.ps1 repair   leva para o fim da §7 as pendências que estão fora dela (número repetido ganha o próximo livre)
# O add e o resolve fazem o repair antes. Exit 0 · 2 = erro de uso ou README sem §7.
# Requisito: Windows PowerShell 5.1.

param(
    [Parameter(Position = 0, Mandatory = $true)][ValidateSet('add', 'resolve', 'repair')][string]$Action,
    [string]$Where = '',
    [string]$Point = '',
    [string]$Text = '',
    [string]$Material = '',
    [int]$N = 0,
    [string]$Summary = '',
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'impasse-lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
function Out([string]$s) { [Console]::Out.WriteLine($s) }
function Fail([string]$s, [int]$Code = 2) { [Console]::Error.WriteLine("pending $Action`: $s"); exit $Code }

$rd = Join-Path $Root '.team-project/README.md'
if (-not (Test-Path -LiteralPath $rd)) { Fail "$rd não existe — rode na raiz do projeto ou passe -Root." }
if (-not [regex]::Match((Read-ImpText $rd), '(?ms)^##\s+7\.\s.*?(?=^##\s|\z)').Success) { Fail "o README não tem a seção '## 7. Decisões pendentes do stakeholder' (modelo: roles/scrum-master/templates/project-context.md)." }

$rep = Move-StrayPending $Root
if ($rep -and $rep.Moved) {
    Out "  $($rep.Moved) pendência(s) estavam fora da §7 e foram levadas para o fim dela."
    if (@($rep.Renumbered).Count) { Out "  número repetido na §7, trocado (de → para): $(@($rep.Renumbered) -join ' · ')" }
} elseif ($Action -eq 'repair') { Out '  nenhuma pendência fora da §7.' }

switch ($Action) {
    'repair' { exit 0 }
    'add' {
        foreach ($p in @(@{ n = '-Where'; v = $Where }, @{ n = '-Point'; v = $Point }, @{ n = '-Text'; v = $Text }, @{ n = '-Material'; v = $Material })) {
            if (-not ([string]$p.v).Trim()) { Fail "falta $($p.n). O add pede -Where, -Point, -Text e -Material." }
        }
        if ($Point -match '[\[\]]' -or $Where -match '[\[\]]') { Fail '-Where e -Point vão sem colchetes: o script monta o prefixo [<ID> · <onde> · <ponto>].' }
        $t = Read-ImpText $rd
        $im = [regex]::Match($t, '(?m)^\*\*Identificador remoto:\*\*\s*([A-Z]{3,8})\b')
        if (-not $im.Success) { Out '  projeto sem Identificador remoto: a pergunta não leva prefixo e a G3 não pede a linha na §7 (R34 n-a). Nada gravado.'; exit 0 }
        $prefix = "[$($im.Groups[1].Value) · $($Where.Trim()) · $($Point.Trim())]"
        $sec = [regex]::Match($t, '(?ms)^##\s+7\.\s.*?(?=^##\s|\z)').Value
        $open = [regex]::Match($sec, '(?m)^\s*(\d+)\.\s+(?!\*{0,2}\[RESOLVID)\*{0,2}' + [regex]::Escape($prefix))
        if ($open.Success) { Out "  a pendência $($open.Groups[1].Value) da §7 já tem o prefixo $prefix e está aberta — nada gravado. A pergunta começa com $prefix."; exit 0 }
        $r = Add-ImpassePending $Root $Where.Trim() $Point.Trim() $Text '' $Material
        if (-not $r) { Fail 'não consegui gravar na §7.' }
        Out "  pendência $($r.N) gravada na §7 do README. A pergunta começa com $($r.Prefix) (a G3 confere)."
        Out "  decidida: pending.ps1 resolve -N $($r.N) -Summary ""<a decisão>"" (na mesma resposta, R34)."
        exit 0
    }
    'resolve' {
        if ($N -le 0 -or -not $Summary.Trim()) { Fail 'o resolve pede -N <número da linha na §7> e -Summary "<a decisão>".' }
        if (Set-ImpassePendingResolved $Root $N $Summary) { Out "  pendência $N da §7 marcada como resolvida."; exit 0 }
        Fail "a §7 não tem a linha $N aberta (já resolvida, ou o número é outro)."
    }
}
