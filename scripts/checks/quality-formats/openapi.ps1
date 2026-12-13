# Conversor da OpenAPI 3.0/3.1 em JSON (v3.73.1; standards/quality-measure.md §3; implementation-api-design.md API-12) — as
# operações da borda HTTP, para a Q30 (OpenAPI × 05) e a Q31 (gramática mecânica e paginação). O comando do perfil de stack
# grava o documento em {out} (ou um .json em {dir}). O caminho de cada operação ganha o caminho do primeiro "servers" (a
# OpenAPI que declara /v1 no servidor e /pedidos nas rotas é /v1/pedidos).
# Devolve @{ functions = $null; edges = $null; clones = $null; duplicationPct = $null; http = @{ operations } }: por operação,
# method, path, os status declarados, se a resposta 2xx é lista (array solto ou objeto com "items") e os parâmetros de query.
param([string]$Out, [string]$Dir)

$ErrorActionPreference = 'Stop'
$file = $Out
if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
    $alt = @(Get-ChildItem -LiteralPath $Dir -Filter '*.json' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1)
    if (-not $alt.Count) { throw "a OpenAPI não foi gravada em $Out nem em $Dir (o comando grava o JSON em {out})" }
    $file = $alt[0].FullName
}
$raw = [System.IO.File]::ReadAllText($file)
$s = $raw.IndexOf('{'); if ($s -gt 0) { $raw = $raw.Substring($s) }   # aviso impresso antes do JSON
$j = $raw | ConvertFrom-Json
$ver = [string]$j.openapi
if ($ver -notmatch '^3\.') { throw "o documento não é OpenAPI 3.x (openapi: '$ver'; o Swagger 2.0 precisa da conversão para 3.x — API-12)" }

function Get-OaProp($O, [string]$N) { if ($null -eq $O) { return $null }; $p = $O.PSObject.Properties[$N]; if ($p) { return $p.Value }; return $null }
function Resolve-OaRef($Node) {
    $r = [string](Get-OaProp $Node '$ref')
    if (-not $r -or -not $r.StartsWith('#/')) { return $Node }
    $cur = $j; foreach ($seg in ($r.Substring(2) -split '/')) { $cur = Get-OaProp $cur (($seg -replace '~1', '/') -replace '~0', '~') }
    if ($null -eq $cur) { return $Node }
    return $cur
}

# O prefixo do servidor: o caminho da URL do primeiro "servers" (absoluta ou relativa), sem a barra final.
$base = ''
$sv = @(Get-OaProp $j 'servers')
if ($sv.Count -and $sv[0]) {
    $u = [string](Get-OaProp $sv[0] 'url')
    $m = [regex]::Match($u, '^(?:[a-z][a-z0-9+.-]*://[^/]+)?(/[^?#]*)?')
    if ($m.Success -and $m.Groups[1].Value) { $base = $m.Groups[1].Value.TrimEnd('/') }
}

$ops = New-Object System.Collections.ArrayList
$paths = Get-OaProp $j 'paths'
if ($paths) {
    foreach ($pp in $paths.PSObject.Properties) {
        $item = $pp.Value; $common = @(Get-OaProp $item 'parameters')
        foreach ($verb in 'get', 'put', 'post', 'patch', 'delete', 'head', 'options') {
            $op = Get-OaProp $item $verb; if ($null -eq $op) { continue }
            $status = @(); $list = ''
            $resp = Get-OaProp $op 'responses'
            if ($resp) {
                foreach ($rp in $resp.PSObject.Properties) {
                    $status += [string]$rp.Name
                    if ([string]$rp.Name -notmatch '^2') { continue }
                    $content = Get-OaProp (Resolve-OaRef $rp.Value) 'content'
                    if (-not $content) { continue }
                    foreach ($ct in $content.PSObject.Properties) {
                        if ($ct.Name -notmatch '(?i)json') { continue }
                        $sc = Resolve-OaRef (Get-OaProp $ct.Value 'schema'); if (-not $sc) { continue }
                        if ([string](Get-OaProp $sc 'type') -eq 'array' -or ((Get-OaProp $sc 'items') -and -not (Get-OaProp $sc 'properties'))) { $list = 'array' }
                        else { $props = Get-OaProp $sc 'properties'; if ($props -and (Get-OaProp $props 'items')) { $list = 'items' } }
                    }
                }
            }
            $q = @()
            foreach ($pr in @($common + @(Get-OaProp $op 'parameters'))) {
                $pr = Resolve-OaRef $pr; if (-not $pr) { continue }
                if ([string](Get-OaProp $pr 'in') -eq 'query') { $q += [string](Get-OaProp $pr 'name') }
            }
            [void]$ops.Add([pscustomobject]@{ method = $verb.ToUpperInvariant(); path = ($base + [string]$pp.Name); status = @($status); list = $list; query = @($q | Select-Object -Unique) })
        }
    }
}
return [pscustomobject]@{ functions = $null; edges = $null; clones = $null; duplicationPct = $null; http = [pscustomobject]@{ operations = @($ops) } }
