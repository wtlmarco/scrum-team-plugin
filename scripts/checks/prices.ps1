# Preço por chamada ao modelo (v3.52.3, note.md item 9): o registro de consumo somava entrada, cache gravado, cache lido e
# saída com o mesmo peso e sem o preço do modelo — no sprint 4 do garden, em tokens brutos o plano da História parecia perto
# da espera dos devs; em dinheiro era ~5× todos os devs juntos (cache lido custa ~1/20 da entrada; Opus custa 40× o Haiku).
# v3.73.3 (plano-regua-no-plano-e-divisao.md, K3): a tabela saiu daqui para o prices.json, a ÚNICA do plugin — o
# transcript-metrics.js lê a mesma. O cache lido tinha 0,1× a entrada para todo modelo (no Opus 5.5, o dobro do preço);
# agora cada modelo tem o seu, e o cache gravado segue o TTL que a chamada registrou (usage.cache_creation).
# Modelo fora da tabela: $null ("sem preço"), nunca 0. Preço mudou: atualize o prices.json.
# Lido por dot-source (hooks/subagent-stop.ps1, kanban.ps1, consumption.ps1, team-view.ps1); não roda sozinho.

$script:PriceTable = @{}
$script:PriceDate = ''
$script:PriceWrite5m = 1.25
$script:PriceWrite1h = 2.0
try {
    $pj = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'prices.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $script:PriceDate = [string]$pj.date
    if ($null -ne $pj.cacheWrite5m) { $script:PriceWrite5m = [double]$pj.cacheWrite5m }
    if ($null -ne $pj.cacheWrite1h) { $script:PriceWrite1h = [double]$pj.cacheWrite1h }
    foreach ($pp in $pj.models.PSObject.Properties) { $script:PriceTable[$pp.Name] = $pp.Value }
} catch { }

# Chave da tabela pelo nome do modelo: família-maior[-menor], sem o sufixo de data ("claude-haiku-4-5-20251001" → haiku-4-5).
function Get-PriceKey([string]$Model) {
    $m = [regex]::Match($Model, '(?i)(opus|sonnet|haiku|fable)-(\d+)(?:-(\d{1,2})(?!\d))?')
    if (-not $m.Success) { return '' }
    $k = "{0}-{1}" -f $m.Groups[1].Value.ToLowerInvariant(), $m.Groups[2].Value
    if ($m.Groups[3].Success) { $k += '-' + $m.Groups[3].Value }
    return $k
}

function Get-CallUsd([string]$Model, $Usage) {
    $k = Get-PriceKey $Model; if (-not $k) { return $null }
    $p = $script:PriceTable[$k]; if ($null -eq $p) { return $null }
    $in = [double]$Usage.input_tokens; $cw = [double]$Usage.cache_creation_input_tokens; $cr = [double]$Usage.cache_read_input_tokens; $out = [double]$Usage.output_tokens
    $ri = [double]$p.input; $rr = [double]$p.cacheRead; $ro = [double]$p.output
    if ($null -ne $p.above -and ($in + $cw + $cr) -gt [double]$p.above) { $ri = [double]$p.aboveInput; $rr = [double]$p.aboveCacheRead; $ro = [double]$p.aboveOutput }
    # Cache gravado pelo TTL que a chamada registrou; sem o detalhe, tudo a 5 min (o padrão do harness).
    $w = $cw * $script:PriceWrite5m
    $cc = $Usage.cache_creation
    if ($null -ne $cc -and ($null -ne $cc.ephemeral_5m_input_tokens -or $null -ne $cc.ephemeral_1h_input_tokens)) {
        $w = [double]$cc.ephemeral_5m_input_tokens * $script:PriceWrite5m + [double]$cc.ephemeral_1h_input_tokens * $script:PriceWrite1h
    }
    return ($in * $ri + $w * $ri + $cr * $rr + $out * $ro) / 1e6
}
