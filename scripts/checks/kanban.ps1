# Kanban em Markdown do sprint e do bloco de fix (v3.51.2 — pedido do stakeholder, 22/10/2026; substitui o kanban-html.ps1).
# Sprint: regrava em sprints/<n>/kanban.md a tabela "## Kanban" (do quadro) e a seção "## Rodadas" (do usage.jsonl).
# v3.60.0: e a "## Burndown" (prazo, farol, ritmo, gráfico e tabela) e, no quadro, quanto falta de cada parte aberta e quando
# termina. A Série, o Registro de transições, a Rodada a rodada e a Espera de comando vão para o consumption.md do sprint.
# Bloco (-Block B-<nnn>): regrava fixes/B-<nnn>/kanban.md inteiro — Kanban das F-IDs com as colunas do sprint, Registro de
# transições e Rodadas, derivados do plan.md, do verdict.md e do usage.jsonl. -Init cria a pasta e o consumption.md do bloco.
# Rodadas: uma linha por rodada de subagente (quando, item, papel, modelo, tokens, tempo), a mais nova primeiro, e o total
# por papel e modelo. Custo = tokens processados e tempo; o consolidado continua no consumption.md.
# Bloco: -Fid F-n -To plan|build|qa marca a F-ID na ENTRADA da fase (antes de acionar o papel) e regrava na hora; as rodadas
# depois só confirmam o estado e somam custo.
# Chamado pelo hook G16 ao fim de cada rodada, pelo mark.ps1 e pelo close.ps1 -Apply. É script: não custa token.
# Uso: powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/kanban.ps1" [-Block B-<nnn> [-Init] [-Fid F-<n> -To plan|build|qa]] [-Root <projeto>]
# v3.57.3: -Capacity [-Add <estimativa>] não regrava nada — imprime a conta da capacidade do sprint corrente (capacidade,
# planejado na Planning, soma do quadro e, com -Add, a soma com a entrada nova), a linha que o formulário de uma entrada fora
# da Planning traz ao stakeholder (workflow-sprint.md §5e "Durante o sprint").
# Saída: uma linha. Exit 0 · 2 = erro de uso ou de leitura. Nunca falha quem o chamou.

# v3.66.0: -Sprint <n> -Init [-Opened aaaa-mm-dd] gera o kanban.md do sprint no passo 11 da Planning (antes, escrito à mão:
# no sprint 7 do projeto piloto saiu sem "## Série" e o mark.ps1 parou o executor) — com a linha 0 da Série, o Registro, o
# Controle e a subseção "Decisões do time". Com o kanban.md já lá e sem Série (nem nele nem no consumption.md), só acrescenta
# a Série e o Registro. A subseção "Decisões do time" (Controle) e a "## Decisões do time" do bloco saem do registro da trilha
# (team-decisions.jsonl, impasse.ps1).
# v3.81.3: -GapBudget <s> = quanto esta chamada pode gastar medindo as pausas das rodadas antigas (padrão 8 s, por causa do
# hook; o resto fica para a próxima). À mão, num sprint longo: -GapBudget 600.
param([string]$Block = '', [switch]$Init, [string]$Fid = '', [string]$To = '', [switch]$Capacity, [double]$Add = 0, [string]$Sprint = '', [string]$Opened = '', [double]$GapBudget = 8, [string]$Root = (Get-Location).Path)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot 'plain.ps1')
. (Join-Path $PSScriptRoot 'clock.ps1')   # v3.81.3
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pt = [System.Globalization.CultureInfo]::GetCultureInfo('pt-BR')
$short = @{ 'scrum-master' = 'sm'; 'product-owner' = 'po'; 'architect' = 'arc'; 'user-experience' = 'ux'; 'quality-assurance' = 'qa'; 'developer' = 'dev'; 'operator' = 'operator' }
$todo = [char]::ConvertFromUtf32(0x2B1C); $red = [char]::ConvertFromUtf32(0x1F534)
# v3.59.0: as colunas com o nome que quem acompanha entende (eram A fazer · Plano · Construção · Verificação · Fechada · Bloqueada).
$cols = @(@{ mk = $todo; t = 'Na fila' }, @{ mk = $E.Plan; t = 'Sendo planejadas' }, @{ mk = $E.Build; t = 'Em construção' }, @{ mk = $E.QA; t = 'Em teste' }, @{ mk = $E.Done; t = 'Prontas' }, @{ mk = $red; t = 'Paradas' })

# Modelo servido com a versão, como no consumption.ps1: "claude-haiku-4-5-20251001" → "haiku 4.5".
function Get-ShortModel([string]$Model) {
    $out = @()
    foreach ($m in ($Model -split ',')) {
        $mm = [regex]::Match($m, '(?i)(opus|sonnet|haiku|fable|mythos)-(\d+)(?:-(\d{1,2}))?(?!\d)')
        if ($mm.Success) { $out += ($mm.Groups[1].Value.ToLowerInvariant() + ' ' + $mm.Groups[2].Value + $(if ($mm.Groups[3].Success) { '.' + $mm.Groups[3].Value } else { '' })); continue }
        if ($m) { $out += $m }
    }
    if ($out.Count) { return ($out | Select-Object -Unique) -join '+' }
    return 'n/d'
}
function Format-Duration([int]$Seconds) { return ('{0:00}:{1:00}' -f [Math]::Floor($Seconds / 60), ($Seconds % 60)) }
function Format-Tokens([double]$N) { return $N.ToString('N0', $pt) }
# v3.73.3 (K1): o custo da rodada é o "usd" que a G16 grava pelo prices.json (preço de API, não a assinatura); "novos" é o que
# o modelo processou de novo (entrada + cache gravado + saída) e "cache lido" o contexto relido, ~1/20 do preço do novo.
# Rodada gravada antes dos campos (sem "usd" ou sem "input") fica fora dessas somas e é contada na nota da seção.
function Format-Usd([double]$N) { return 'US$ ' + $N.ToString('N2', $pt) }
function Get-RowNum($Row, [string]$Name) { if ($Row.PSObject.Properties[$Name] -and $null -ne $Row.$Name) { return [double]$Row.$Name }; return $null }
function Get-RowNew($Row) { $i = Get-RowNum $Row 'input'; if ($null -eq $i) { return $null }; return $i + [double](Get-RowNum $Row 'cache_write') + [double](Get-RowNum $Row 'output') }
# Soma de um campo que pode faltar: $null quando nenhuma linha o tem.
function Get-OptSum($Rs, [string]$Name) { $v = @(@($Rs) | ForEach-Object { $_.$Name } | Where-Object { $null -ne $_ }); if (-not $v.Count) { return $null }; return ($v | Measure-Object -Sum).Sum }
function Get-Role($Row) { $r = [string]$Row.role; if ($short.ContainsKey($r)) { $short[$r] } else { $r } }

# Rodadas medidas pela G16 cujo destino é o registro dado, em ordem de início.
function Get-Rounds([string]$Tp, [string]$Dest) {
    $up = Join-Path $Tp 'usage.jsonl'
    if (-not (Test-Path -LiteralPath $up)) { return @() }
    $rows = @()
    foreach ($line in [System.IO.File]::ReadAllLines($up, $utf8)) {
        if ($line.IndexOf($Dest) -lt 0) { continue }
        try { $o = $line | ConvertFrom-Json } catch { continue }
        if ([string]$o.dest -eq $Dest) { $rows += $o }
    }
    return @($rows | Sort-Object { [string]$_.start })
}

# Marcador de cada Task ao longo do tempo, pelo Registro de transições do kanban.md: Task → lista ordenada de (quando, para).
function Get-MarkHistory([string]$Text) {
    $h = @{}
    $sec = Get-Section $Text '^##\s+Registro de transi'
    if (-not $sec) { return $h }
    foreach ($t in (Get-Tables $sec)) {
        foreach ($row in $t.Rows) {
            # v3.52.2: Q-S<n> (C5) e a linha de abertura com várias Tasks fora do histórico de uma só (note.md item 12).
            $ids = @([regex]::Matches((Get-Cell $row 0), $script:TaskIdRe)); if ($ids.Count -ne 1) { continue }
            $id = $ids[0].Value
            $to = ((Get-Cell $row 1) -split '→')[-1].Trim()
            $ds = ([regex]::Match((Get-Cell $row 2), '\d{4}-\d{2}-\d{2}( \d{2}:\d{2})?')).Value
            $when = $null; try { $when = [datetime]::ParseExact($ds, [string[]]@('yyyy-MM-dd HH:mm', 'yyyy-MM-dd'), $null, 'None') } catch { }
            if (-not $when) { continue }
            if (-not $h.ContainsKey($id)) { $h[$id] = @() }
            $h[$id] += [pscustomobject]@{ At = $when; To = $to; Ix = $h[$id].Count }
        }
    }
    # v3.53.1 (plugin-report do sprint 4 do garden, item 16): o Registro tem resolução de minuto e o Sort-Object do 5.1 não é
    # estável — duas transições no mesmo minuto (🟨 → ⬜ e ⬜ → 🟨) saíam em ordem trocada e 17,1 mi de construção caíram em
    # Plano. Empate: vale a ordem do arquivo (a linha de baixo é a mais recente).
    foreach ($k in @($h.Keys)) { $h[$k] = @($h[$k] | Sort-Object At, Ix) }
    return $h
}

# v3.51.4 (garden itens 8 e 9; note.md item 13): uma parcela por Task citada na rodada (works; rateio igual do custo e do
# tempo) e a fase pelo MARCADOR da Task no início da rodada (⬜/🟦 → Plano e preparo · 🟨 → Construção · 🟪/✅ → Verificação);
# sem Registro para a Task, vale o papel (arc → Plano · dev → Construção · qa/operator → Verificação).
# v3.81.3: o tempo e a pausa saem do relógio (Measure-Clock, clock.ps1), pela linha da rodada (row) e pela parte dela (share).
# v3.67.6 (sprint 8 do garden): o item citado na rodada que não é Task do quadro, trocado pelas Tasks dele — a História
# (H-AA → as Tasks da H-AA; o plano da História inteira ia à "n/a") e a Task dividida (T-117 → T-117a e T-117b, a mesma regra
# das dependências no Get-SprintTasks; o plano gravado na T-117 ficava numa linha que não está mais no quadro). @{ ID = [IDs] }.
function Get-RoundRemap($Tasks) {
    $map = @{}
    $ids = @($Tasks | ForEach-Object { [string]$_.Id })
    foreach ($g in @($Tasks | Where-Object { $_.Story -and $_.Story -ne $script:GateStory -and -not (Test-NoStoryGroup $_.Story) } | Group-Object Story)) {
        if ($ids -notcontains $g.Name) { $map[$g.Name] = @($g.Group | ForEach-Object { [string]$_.Id }) }
    }
    foreach ($id in $ids) {
        $bm = [regex]::Match($id, '^(.+\d)[a-z]$'); if (-not $bm.Success) { continue }
        $base = $bm.Groups[1].Value
        if ($ids -contains $base -or $map.ContainsKey($base)) { continue }
        $map[$base] = @($ids | Where-Object { $_ -match ('^' + [regex]::Escape($base) + '[a-z]$') })
    }
    return $map
}

function Split-Rounds($Rows, $History, $Remap = @{}) {
    $out = @()
    $byRole = @{ arc = 'Plano'; dev = 'Construção'; qa = 'Verificação'; operator = 'Verificação' }
    foreach ($r in $Rows) {
        $ws = @(@($r.works) | Where-Object { $_ }); if (-not $ws.Count) { $ws = @([string]$r.work) }
        # v3.67.6: rodada gravada sem item (antes da v3.67.6 a História com letras não casava) e com a História na descrição.
        if ($ws.Count -eq 1 -and $ws[0] -in '', 'n/a') { $hm = [regex]::Match([string]$r.description, '(?<![\w/\\.-])H-(?:\d+|[A-Z]{1,3})(?![\w]|-[a-z]|\.\w)'); if ($hm.Success -and $Remap.ContainsKey($hm.Value)) { $ws = @($hm.Value) } }
        if ($Remap.Count) { $ws = @($ws | ForEach-Object { if ($Remap.ContainsKey([string]$_)) { $Remap[[string]$_] } else { $_ } } | Select-Object -Unique) }
        $k = [Math]::Max(1, $ws.Count)
        $start = $null; try { $start = [datetime][string]$r.start } catch { }
        $role = Get-Role $r
        foreach ($w in $ws) {
            $phase = $null
            if ($role -in 'po', 'sm', 'ux') { $phase = 'Outros' }
            elseif ($start -and $History.ContainsKey($w)) {
                $mk = $null; foreach ($ev in $History[$w]) { if ($ev.At -le $start) { $mk = $ev.To } }   # $e seria o $E dos marcadores
                if ($mk) { $phase = if ($mk.Contains($E.Build)) { 'Construção' } elseif ($mk.Contains($E.QA) -or $mk.Contains($E.Done)) { 'Verificação' } else { 'Plano' } }
            }
            if (-not $phase) { $phase = if ($byRole.ContainsKey($role)) { $byRole[$role] } else { 'Outros' } }
            $u = Get-RowNum $r 'usd'; $nw = Get-RowNew $r; $cr = if ($null -ne $nw) { Get-RowNum $r 'cache_read' } else { $null }
            $out += [pscustomobject]@{ work = $w; phase = $phase; processed = [double]$r.processed / $k; row = $r; share = 1.0 / $k
                usd = $(if ($null -ne $u) { $u / $k } else { $null }); new = $(if ($null -ne $nw) { $nw / $k } else { $null }); cache_read = $(if ($null -ne $cr) { $cr / $k } else { $null }) }
        }
    }
    return $out
}

function Format-Rounds($Rows, [string]$Nl, $History = @{}, [switch]$NoList, $Remap = @{}) {
    $o = @('## Rodadas', '*(Regravado pelo `kanban.ps1` ao fim de cada rodada de agente — não editar à mão. Custo = preço de API do modelo (`scripts/checks/prices.json`), não o que a assinatura cobra; **novos** = o que o modelo processou de novo (entrada + cache gravado + saída); **cache lido** = contexto relido, que custa ~1/20 do novo. O consolidado fica no `consumption.md`.)*', '')
    if (-not $Rows.Count) { return (($o + 'Nenhuma rodada medida ainda.' + '') -join $Nl) + $Nl }
    # Por tarefa e fase: Plano e preparo · Construção · Verificação · Outros (PO, SM, UX); a última linha é o consolidado.
    # Rodada que cita várias Tasks (plano por História) entra rateada em cada uma; sem Task própria, na linha do item citado.
    # v3.73.3 (K1): a célula é custo · tempo (era tokens processados, ~90 % cache lido: o Arquiteto e o dev pareciam iguais).
    $names = 'Plano', 'Construção', 'Verificação', 'Outros'
    $parts = @(Split-Rounds $Rows $History $Remap)
    $money = { param($rs) $u = Get-OptSum $rs 'usd'; if ($null -eq $u) { '—' } else { Format-Usd $u } }
    # v3.81.3 (garden S9, Q-S9: 527 min de construção e 987 de pausa em 13 h de relógio): cada instante conta uma vez por linha —
    # o executor que espera o dev não soma o tempo dele de novo, nem a pausa que o dev não teve.
    Set-RowGaps $Rows $tp $GapBudget
    $clock = { param($rs) $by = [ordered]@{}
        foreach ($p in $rs) { $h = "r$($p.row._ix)"; if (-not $by.Contains($h)) { $by[$h] = @{ R = $p.row; W = @{} } }; $by[$h].W[$p.phase] = [double]$by[$h].W[$p.phase] + $p.share }
        Measure-Clock @($by.Values) }
    $cell = { param($rs, $sec) if (-not @($rs).Count) { '—' } else { "$(& $money $rs) · $(Format-Duration ([int]$sec))" } }
    $pause = { param($sec) if ([int]$sec -gt 0) { Format-Duration ([int]$sec) } else { '—' } }
    $line = { param($rs) $ck = & $clock $rs
        @{ Cells = (($names | ForEach-Object { $n = $_; & $cell @($rs | Where-Object { $_.phase -eq $n }) $ck.Work[$n] }) -join ' | '); Total = (& $cell $rs $ck.Total); Pause = (& $pause $ck.Pause) } }
    $o += '### Por tarefa e fase *(custo · tempo em minutos:segundos, pelo relógio: agentes ao mesmo tempo contam uma vez; pausa = nenhum agente do item trabalhava, por limite de conta ou máquina parada, fora do tempo; o Consolidado conta uma vez o que correu em paralelo, por isso pode ser menor que a soma das linhas)*'; $o += ''
    $o += '| Item | ' + ($names -join ' | ') + ' | Total | Pausa |'; $o += '|---|---|---|---|---|---|---|'
    foreach ($g in @($parts | Group-Object { [string]$_.work } | Sort-Object Name)) {
        $x = & $line @($g.Group); $o += "| $($g.Name) | $($x.Cells) | $($x.Total) | $($x.Pause) |"
    }
    $x = & $line $parts; $o += "| **Consolidado** | $($x.Cells) | **$($x.Total)** | $($x.Pause) |"
    $o += ''; $o += '### Por papel e modelo *(ordenado pelo custo; tempo somado de cada agente — os que correm juntos somam, por isso passa do Consolidado)*'; $o += ''
    $o += '| Papel | Modelo | Rodadas | Custo | Novos | Cache lido | Tempo |'; $o += '|---|---|---|---|---|---|---|'
    $rowsX = @($Rows | ForEach-Object { $nw = Get-RowNew $_; [pscustomobject]@{ k = (Get-Role $_) + '|' + (Get-ShortModel ([string]$_.model)); usd = (Get-RowNum $_ 'usd'); new = $nw; cache_read = $(if ($null -ne $nw) { Get-RowNum $_ 'cache_read' } else { $null }); duration_s = [double]$_.duration_s } })
    $opt = { param($v, [switch]$Usd) if ($null -eq $v) { '—' } elseif ($Usd) { Format-Usd $v } else { Format-Tokens $v } }
    $groups = @($rowsX | Group-Object k | ForEach-Object {
        $u = Get-OptSum $_.Group 'usd'
        [pscustomobject]@{ k = $_.Name; n = $_.Count; u = $u; nw = (Get-OptSum $_.Group 'new'); cr = (Get-OptSum $_.Group 'cache_read'); s = ($_.Group | Measure-Object duration_s -Sum).Sum; ord = $(if ($null -ne $u) { [double]$u } else { -1.0 }) } } | Sort-Object ord -Descending)
    foreach ($g in $groups) { $rm = $g.k -split '\|', 2; $o += "| $($rm[0]) | $($rm[1]) | $($g.n) | $(& $opt $g.u -Usd) | $(& $opt $g.nw) | $(& $opt $g.cr) | $(Format-Duration ([int]$g.s)) |" }
    $o += "| **Total** | — | **$($Rows.Count)** | **$(& $opt (Get-OptSum $rowsX 'usd') -Usd)** | **$(& $opt (Get-OptSum $rowsX 'new'))** | **$(& $opt (Get-OptSum $rowsX 'cache_read'))** | **$(Format-Duration ([int](($Rows | Measure-Object duration_s -Sum).Sum)))** |"
    $noU = @($rowsX | Where-Object { $null -eq $_.usd }).Count; $noN = @($rowsX | Where-Object { $null -eq $_.new }).Count
    if ($noU -or $noN) { $o += ''; $o += "*($noU rodada(s) sem custo (modelo sem preço ou gravada antes da v3.52.3) e $noN sem a divisão novos × cache lido (antes da G16 gravar os tipos): ficam fora dessas somas.)*" }
    if ($NoList) { $o += ''; $o += '*(Rodada a rodada e espera de comando: no `consumption.md` do sprint.)*'; return (($o + '') -join $Nl) + $Nl }
    $o += ''; $o += '### Rodada a rodada *(a mais nova primeiro)*'; $o += ''
    $o += Format-RoundRows $Rows
    return (($o + '') -join $Nl) + $Nl
}
function Format-RoundRows($Rows) {
    $o = @('| Quando | Item | Papel | Modelo | Custo | Novos | Cache lido | Tempo |', '|---|---|---|---|---|---|---|---|')
    for ($i = $Rows.Count - 1; $i -ge 0; $i--) {
        $r = $Rows[$i]; $when = try { ([datetime]$r.start).ToString('yyyy-MM-dd HH:mm') } catch { [string]$r.start }
        $u = Get-RowNum $r 'usd'; $nw = Get-RowNew $r
        $o += "| $when | $([string]$r.work) | $(Get-Role $r) | $(Get-ShortModel ([string]$r.model)) | $(if ($null -ne $u) { Format-Usd $u } else { '—' }) | $(if ($null -ne $nw) { Format-Tokens $nw } else { '—' }) | $(if ($null -ne $nw) { Format-Tokens ([double](Get-RowNum $r 'cache_read')) } else { '—' }) | $(Format-Duration ([int]$r.duration_s)) |"
    }
    return $o
}
# v3.60.0 (pedido do stakeholder, 15/11/2026): a "Rodada a rodada" sai do kanban.md e vai ao consumption.md, numa seção própria.
function Format-RoundList($Rows, [string]$Nl) {
    $o = @('## Rodada a rodada', '*(Uma linha por rodada de agente, a mais nova primeiro. Regravada pelo `kanban.ps1` ao fim de cada rodada — não editar à mão.)*', '')
    if (-not @($Rows).Count) { $o += 'Nenhuma rodada medida ainda.' } else { $o += Format-RoundRows $Rows }
    return (($o + '') -join $Nl) + $Nl
}

# Espera de comando por Task (v3.51.4, note.md item 12): o tempo que o verify.ps1 passou rodando comandos do projeto
# (build, teste, lint, mutação), somado de verify/<n>/<T-ID>/time.jsonl — quanto do relógio da Task foi espera, não raciocínio.
function Format-CommandWait([string]$Tp, [string]$N, [string]$Nl, [string]$Level = '###') {
    $vd = Join-Path $Tp "verify/$N"
    $rows = @()
    foreach ($d in @(Get-ChildItem -LiteralPath $vd -Directory -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $tf = Join-Path $d.FullName 'time.jsonl'; if (-not (Test-Path -LiteralPath $tf)) { continue }
        $by = @{}; $calls = 0
        foreach ($l in [System.IO.File]::ReadAllLines($tf, $utf8)) { try { $o = $l | ConvertFrom-Json; $by[[string]$o.mode] = [int]$by[[string]$o.mode] + [int]$o.seconds; $calls++ } catch { } }
        if (-not $calls) { continue }
        $tot = ($by.Values | Measure-Object -Sum).Sum
        $rows += "| $($d.Name) | $calls | " + ((@('focused', 'full', 'mutation') | ForEach-Object { if ($by.ContainsKey($_)) { Format-Duration $by[$_] } else { '—' } }) -join ' | ') + " | **$(Format-Duration $tot)** |"
    }
    if (-not $rows.Count) { return '' }
    $head = if ($Level -eq '##') { @('## Espera de comando', '*(verify.ps1: tempo rodando build, teste, lint e mutação, por Task — quanto do relógio foi espera, não raciocínio.)*') } else { @('### Espera de comando *(verify.ps1: tempo rodando build, teste, lint e mutação)*') }
    return ((@($head) + @('', '| Task | Chamadas | focused | full | mutation | Total |', '|---|---|---|---|---|---|') + $rows + '') -join $Nl) + $Nl
}

# v3.63.0: a revisão final do sprint (o portão do QA) no kanban.md — rodada, veredito, frentes e achados por dono, em
# palavras simples. Antes, o portão não aparecia no quadro: só a Q-S<n> quando virava Task.
function Format-GateSection([string]$S, [string]$n, [string]$Nl) {
    $g = Get-GateSummary $S $n
    if (-not $g) { return '' }
    $vt = if ($g.Verdict -eq $E.Done) { "$($E.Done) aprovada" } elseif ($g.Verdict -eq $E.Warn) { "$($E.Warn) aprovada com ressalva" } elseif ($g.Verdict -eq $E.Fail) { "$($E.Fail) reprovada" } else { 'em julgamento' }
    $o = @('## Validação do sprint', '*(A revisão final do sprint pela qualidade, antes da apresentação. Regravada a cada rodada do time — não editar à mão.)*', '',
           "- **Rodada:** $([Math]::Max(1, $g.Round)) · **Situação:** $vt$(if ($g.Judged -and $g.Round -gt $g.Judged) { " (rodada $($g.Round) em julgamento)" })")
    if ($g.EnvAttempts) { $o += "- **Aparelho de teste:** o teste parou no ambiente $($g.EnvAttempts) vez(es) seguida(s) — não é defeito do app$(if ($g.EnvAttempts -ge 2) { '; a decisão está com você' } else { '; religando e retomando de onde parou' })" }
    if ($g.Proof) { $o += "- **Prova guardada:** ``$($g.Proof)``" }
    if ($g.Fronts.Count) {
        $o += '', '| Frente | Situação |', '|---|---|'
        foreach ($k in $g.Fronts.Keys) { $st = [string]$g.Fronts[$k]; $o += "| $k | $(switch ($st) { 'pass' { "$($E.Done) aprovada" } 'fail' { "$($E.Fail) reprovada" } 'superseded' { "$($E.Done) resolvida depois (veredito da rodada $($g.Judged))" } 'stale' { 'a revisar' } default { $st } }) |" }
    }
    # v3.81.2: a contagem pelo ponto em que cada achado está; "sem tratamento" aparece sempre, as outras só quando há.
    $cntF = { param($st, $lbl) $k = @($g.Findings | Where-Object { $_.Stage -eq $st }).Count; if ($k) { " · ${lbl}: $k" } }
    if (@($g.Findings).Count) {
        $o += '', "**Achados:** $(@($g.Findings).Count)$(& $cntF 'closed' 'encerrados')$(& $cntF 'treated' 'aguardando conferência')$(& $cntF 'scenario' 'falta o teste')$(& $cntF 'fixing' 'em correção')$(& $cntF 'stopped' 'correção parada') · sem tratamento: $(@($g.Findings | Where-Object { $_.Stage -eq 'open' }).Count)", '', '| Achado | O que é | Causa | Quem resolve | Situação |', '|---|---|---|---|---|'
        foreach ($f in @($g.Findings)) { $tx = (([string]$f.Text -replace '\|', '/') -replace '\s+', ' ').Trim(); if ($tx.Length -gt 90) { $tx = $tx.Substring(0, 90) + '…' }; $o += "| $($f.Id) | $tx | $($f.Cause) | $($f.Owner) | $($f.State) |" }
    }
    return (($o + '') -join $Nl) + $Nl
}
# Troca a seção "## <título>" (até o próximo "## ") ou a insere antes da seção indicada; sem ela (ou sem $Before), no fim.
function Set-Section([string]$Text, [string]$Heading, [string]$New, [string]$Before) {
    $sec = [regex]::Match($Text, '(?ms)^##\s+' + $Heading + '\s*\r?\n.*?(?=^##\s|\z)')
    if ($sec.Success) { return $Text.Substring(0, $sec.Index) + $New + $Text.Substring($sec.Index + $sec.Length) }
    if ($Before) { $at = [regex]::Match($Text, '(?m)^##\s+' + $Before); if ($at.Success) { return $Text.Substring(0, $at.Index) + $New + $Text.Substring($at.Index) } }
    $nl = if ($Text.Contains("`r`n")) { "`r`n" } else { "`n" }
    return $Text.TrimEnd() + $nl + $nl + $New
}

# v3.60.0 (pedido do stakeholder, 15/11/2026): o Burndown visual no kanban.md — o farol do prazo, o ritmo medido, o gráfico
# (Mermaid xychart: renderiza no GitHub e nos editores com Mermaid; no terminal fica o texto) e a mesma conta em tabela, que é
# a leitura em qualquer lugar e a versão acessível. Duas linhas: o real em azul (#2a78d6, a 1ª cor da paleta validada) e o
# ideal em cinza neutro (referência, não categoria); o xychart não tem legenda — ela vai em texto acima. Sem prazo, só o real.
function Format-Burndown($Sc, [string]$Nl, [string]$S = '') {
    $o = @('## Burndown', '*(Quanto falta do trabalho estimado no fim de cada dia (hoje, agora) — cai quando uma parte fica pronta —, contra o ritmo ideal até o prazo. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*', '')
    if (-not $Sc) { return (($o + 'Sem dados ainda: a Série do sprint não tem a linha de abertura.' + '') -join $Nl) + $Nl }
    $pt = [Globalization.CultureInfo]::GetCultureInfo('pt-BR'); $inv = [Globalization.CultureInfo]::InvariantCulture
    $n = { param($x) ([double]$x).ToString('0.##', $pt) }
    $o += "- **Prazo:** $(Get-PlainDeadlineLine $Sc $(if ($S) { @(Get-SprintPhases $S) } else { $null }))"   # v3.67.2
    $one = @{ dias = 'dia estimado'; pontos = 'ponto'; unidades = 'unidade estimada' }[$Sc.Unit]
    if ($null -ne $Sc.PaceH) { $o += "- **Ritmo medido:** $(& $n $Sc.Done) $($Sc.Unit) estimados prontos em $(Format-PlainHours $Sc.ElapsedH) de relógio desde a abertura — $(Format-PlainHours $Sc.PaceH) por $one. Faltam $(& $n $Sc.Remaining) ($(Format-PlainHours ($Sc.Remaining * $Sc.PaceH)))." }
    else { $o += "- **Ritmo medido:** nenhuma parte pronta ainda — a previsão aparece quando a primeira fechar. Faltam $(& $n $Sc.Remaining) $($Sc.Unit) estimados." }
    $days = @($Sc.Days); if (-not $days.Count) { return (($o + '') -join $Nl) + $Nl }
    $hasIdeal = ($null -ne $days[0].Ideal)
    $real = @($days | Where-Object { $null -ne $_.Real })
    $max = [Math]::Max(1.0, [Math]::Ceiling([double](@(@($days | ForEach-Object { $_.Ideal }) + @($real | ForEach-Object { $_.Real }) + @($Sc.Planned) | Where-Object { $null -ne $_ } | Measure-Object -Maximum).Maximum)))
    $o += ''
    $o += $(if ($hasIdeal) { '**Legenda:** linha azul = restante real · linha cinza = ritmo ideal até o prazo.' } else { '**Legenda:** linha azul = restante real (sem prazo, sem linha ideal).' })
    $o += '', '```mermaid'
    $o += '%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "' + $(if ($hasIdeal) { '#9a9993, #2a78d6' } else { '#2a78d6' }) + '"}}}}%%'
    $o += 'xychart-beta'
    $o += "    title `"Restante do sprint ($($Sc.Unit) estimados)`""
    $o += '    x-axis [' + (($days | ForEach-Object { '"' + $_.Date.ToString('dd/MM') + '"' }) -join ', ') + ']'
    $o += "    y-axis `"Restante`" 0 --> $max"
    if ($hasIdeal) { $o += '    line [' + (($days | ForEach-Object { ([Math]::Round([double]$_.Ideal, 2)).ToString('0.##', $inv) }) -join ', ') + ']' }
    $o += '    line [' + (($real | ForEach-Object { ([Math]::Round([double]$_.Real, 2)).ToString('0.##', $inv) }) -join ', ') + ']'
    # v3.78.0 (pedido do stakeholder, 15/12/2026): sem a tabela por dia embaixo do gráfico — o gráfico e o Ritmo bastam.
    $o += '```'
    return (($o + '') -join $Nl) + $Nl
}
# O que vai ao lado de cada parte aberta no quadro: quanto falta e quando termina, na ordem da fila.
function Get-EtaText($Sc, [string]$Id, $Est) {
    if (-not $Sc -or -not $Sc.Eta.ContainsKey($Id)) { return '' }
    $e = $Sc.Eta[$Id]; $pt = [Globalization.CultureInfo]::GetCultureInfo('pt-BR')
    if ($e.Red) { return 'parada — sem previsão até destravar' + $(if ($null -ne $e.Hours) { " (depois, $(Format-PlainHours $e.Hours))" } else { '' }) }
    if ($null -eq $e.Hours) { return $(if ($null -ne $Est) { "estimada em $(([double]$Est).ToString('0.##', $pt)) $($Sc.Unit) · sem previsão de hora até a primeira parte ficar pronta" } else { '' }) }
    if ($e.Over) { return "passou do tempo previsto · deve terminar a qualquer momento ($(Format-PlainDate $e.Finish))" }
    return "falta $(Format-PlainHours $e.Hours) · termina por volta de $(Format-PlainDate $e.Finish)"
}

# v3.59.0 (pedido do stakeholder, 14/11/2026): o quadro do sprint em lista por etapa, com o nome de negócio de cada parte e o
# código no fim — a tabela de seis colunas só com códigos (T-069b, T-070a…) não dizia nada a quem é de negócio. A parada traz o
# motivo em frase simples. Etapas vazias não aparecem.
function Format-PlainBoard($Items, [string]$Nl) {
    if (-not @($Items).Count) { return 'Nenhuma parte no quadro ainda.' }
    $o = @()
    foreach ($st in $script:PlainStages) {
        $l = @($Items | Where-Object { Test-PlainInStage $st $_ }); if (-not $l.Count) { continue }   # v3.77.1: o 🟦 pelo plano
        if ($o.Count) { $o += '' }
        $o += "**$($st.Mark) $($st.Plural) ($($l.Count))**"
        foreach ($it in $l) { $o += "- $($it.Label)" + $(if ($it.Why) { " — $($it.Why)" } else { '' }) + $(if ($it.Eta -and $it.Mark -ne $script:PlainRed) { " · $($it.Eta)" } else { '' }) }
    }
    return $o -join $Nl
}

# v3.67.2 (note.md item 31 b): as etapas do sprint depois das Tasks, no quadro desde a Planning (Get-SprintPhases, lib.ps1).
function Format-PhasesSection([string]$S, [string]$Nl) {
    $mk = @{ todo = $todo; doing = $E.Build; done = $E.Done }
    $o = @('## Depois das Tasks', '*(As etapas do sprint depois que todas as partes ficam prontas: a revisão final, a atualização dos documentos e a apresentação. O sprint só está pronto com as três. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*', '')
    foreach ($p in @(Get-SprintPhases $S)) { $o += "- $($mk[$p.State]) $($p.Name)$(if ($p.Detail) { " — $($p.Detail)" })" }
    return ($o -join $Nl) + $Nl + $Nl
}

# v3.59.0: a ordem do kanban.md para quem acompanha — primeiro o que se lê (Resumo, Agora, Kanban, Controle, Fechamento),
# depois o registro técnico, sob "## Detalhe técnico" (Linha de base, Série, Registro de transições, Rodadas). Só move
# seções inteiras, sem mudar o conteúdo; seção que o script não conhece fica entre as duas partes, na ordem em que estava.
# Os scripts acham cada seção pelo título (mark.ps1, close.ps1, G16), não pela posição.
function Set-KanbanOrder([string]$Text, [string]$Nl) {
    $hs = @([regex]::Matches($Text, '(?m)^##\s+([^\r\n]*?)\s*$'))
    if (-not $hs.Count) { return $Text }
    $pre = $Text.Substring(0, $hs[0].Index)
    $secs = @()
    for ($i = 0; $i -lt $hs.Count; $i++) {
        $end = if ($i + 1 -lt $hs.Count) { $hs[$i + 1].Index } else { $Text.Length }
        $secs += [pscustomobject]@{ Name = $hs[$i].Groups[1].Value; Body = $Text.Substring($hs[$i].Index, $end - $hs[$i].Index).TrimEnd() + $Nl + $Nl }
    }
    $front = @('^Resumo$', '^Agora$', '^Kanban$', '^Depois das Tasks$', '^Burndown$', '^Valida[çc][ãa]o do sprint$', '^Controle', '^Fechamento')   # v3.60.0: Burndown · v3.63.0: Validação do sprint · v3.67.2: Depois das Tasks
    $back = @('^Detalhe t[ée]cnico', '^Linha de base', '^S[ée]rie', '^Registro de transi', '^Rodadas')
    $pick = { param($res) foreach ($re in $res) { foreach ($s in $secs) { if ($s.Name -match $re) { $s } } } }
    $f = @(& $pick $front); $b = @(& $pick $back)
    if (-not @($b | Where-Object { $_.Name -match '^Detalhe t[ée]cnico' }).Count -and $b.Count) {
        $b = @([pscustomobject]@{ Name = 'Detalhe técnico'; Body = "## Detalhe técnico$Nl*(Daqui para baixo, o registro técnico do sprint: linha de base e o custo de cada rodada do time. A Série, cada passagem de etapa, a rodada a rodada e a espera de comando ficam no ``consumption.md``. Quem acompanha não precisa ler.)*$Nl$Nl" }) + $b
    }
    $known = @($f) + @($b)
    $mid = @($secs | Where-Object { $known -notcontains $_ })
    return ($pre + ((@($f) + $mid + @($b) | ForEach-Object { $_.Body }) -join '')).TrimEnd() + $Nl
}

# v3.66.0: a Série com a linha 0 e o Registro vazio — do kanban.md novo e do reparo do kanban sem Série.
function Format-OpeningRecord($Tasks, [string]$OpenDate, [string]$Nl) {
    $marks = @($todo, $E.Plan, $E.Build, $E.QA, $E.Done, $red)
    $cnt = @($marks | ForEach-Object { $mk = $_; @($Tasks | Where-Object { $(if ($_.Mark) { $_.Mark } else { $todo }) -eq $mk }).Count })
    $open = @($Tasks | Where-Object { $_.Mark -ne $E.Done })
    $est = [double](@($open | Where-Object { $null -ne $_.Est } | ForEach-Object { $_.Est }) | Measure-Object -Sum).Sum
    $l = @('## Série', '*(Só na Planning: a linha 0. No `sprint run`, o `kanban.ps1` leva a Série e o Registro ao `consumption.md`, onde o `mark.ps1` e o `close.ps1 -Apply` gravam cada transição — v3.60.0.)*', '',
        '| Dia | Data | Evento | Est. restante | Tasks restantes | ⬜ | 🟦 | 🟨 | 🟪 | ✅ | 🔴 |', '|---|---|---|---|---|---|---|---|---|---|---|',
        "| 0 | $OpenDate | Abertura do sprint — **pacote aprovado** | $($est.ToString('0.##', $pt)) | $($open.Count) | $($cnt -join ' | ') |", '',
        '## Registro de transições (R24)', '', '| Task | De → Para | Quando | Por quem |', '|---|---|---|---|', '')
    return ($l -join $Nl)
}
function New-SprintKanbanText([string]$N, $Tasks, [string]$OpenDate, [string]$Nl) {
    $total = [double](@($Tasks | Where-Object { $null -ne $_.Est } | ForEach-Object { $_.Est }) | Measure-Object -Sum).Sum
    $l = @("# Kanban — Sprint $N", '',
        "> **DOCUMENTO VIVO durante o sprint** → **fechado** no ``/sm sprint close`` · **Dono:** SM · gerado pelo ``kanban.ps1 -Sprint $N -Init`` no passo 11 da Planning (v3.66.0). O Resumo, o Kanban, o Burndown, as Decisões pendentes e as do time e as Rodadas são regravados pelo script; no Controle, as Entradas e os Bloqueios são do SM, à mão. A Série e o Registro de transições ficam no ``consumption.md`` do sprint.", '',
        '## Kanban', '', '## Controle', '',
        '### Entradas fora da Planning', '', '> O Sprint Backlog **não cresce** durante o sprint (R4). A única exceção é o GAP que bloqueia uma História já no sprint. Toda entrada declara **o que saiu para caber** — ou a **Decisão do stakeholder** com data e onde ela está.', '',
        '| Task | História | Por que entrou fora da Planning | O que saiu para caber | Data | Decisão do stakeholder |', '|---|---|---|---|---|---|', '',
        '### Bloqueios e riscos abertos', '', '| # | Task / História | Natureza | Degrau | Quem destrava | Desde |', '|---|---|---|---|---|---|', '',
        '### Decisões pendentes do stakeholder', '', 'Nenhuma decisão esperando você.', '',
        '### Decisões do time', '', '',
        '## Fechamento *(preenchido só no `/sm sprint close`)*', '- **Estimativa restante final:** —', '- **Objetivo do sprint atingido?** — ver a Sprint Review', '',
        '## Linha de base', '', '| | |', '|---|---|', "| **Sprint** | $N |", "| **Janela** | $OpenDate → sem data fixa |", "| **Estimativa total planejada** | $($total.ToString('0.##', $pt)) — soma das $(@($Tasks).Count) Tasks na abertura |", '')
    return (($l -join $Nl) + $Nl + (Format-OpeningRecord $Tasks $OpenDate $Nl))
}

function Format-Board($Items, [string]$Nl) {
    $rows = [Math]::Max(1, (@($cols | ForEach-Object { $c = $_; @($Items | Where-Object { $_.Mark -eq $c.mk }).Count } | Measure-Object -Maximum).Maximum))
    $tbl = @(('| ' + (($cols | ForEach-Object { "$($_.mk) $($_.t)" }) -join ' | ') + ' |'), ('|' + ('---|' * $cols.Count)))
    for ($r = 0; $r -lt $rows; $r++) { $tbl += '| ' + (($cols | ForEach-Object { $c = $_; $l = @($Items | Where-Object { $_.Mark -eq $c.mk }); if ($r -lt $l.Count) { $l[$r].Label } else { '' } }) -join ' | ') + ' |' }
    return $tbl -join $Nl
}

try {
    $tp = Join-Path $Root '.team-project'
    if (-not (Test-Path -LiteralPath $tp)) { [Console]::Error.WriteLine("kanban: $tp não existe — rode na raiz do projeto ou passe -Root."); exit 2 }

    if (-not $Block) {
        # ---------- sprint ----------
        if ($Sprint) {
            if ($Sprint -notmatch '^\d+$') { [Console]::Error.WriteLine("kanban: -Sprint '$Sprint' inválido — use o número."); exit 2 }
            $n = $Sprint
        } else {
            $readme = Join-Path $tp 'README.md'
            $m = if (Test-Path -LiteralPath $readme) { [regex]::Match((Read-Text $readme), $script:SprintLineRe) } else { $null }
            if (-not $m -or -not $m.Success) { [Console]::Error.WriteLine('kanban: README §2 sem "Sprint corrente" — esperado: ' + $script:SprintLineHelp); exit 2 }
            $n = $m.Groups[1].Value
        }
        $S = Join-Path $tp "sprints/$n"
        if ($Capacity) {
            $c = Get-SprintCapacity $Root $S $Add
            if (-not $c) { [Console]::Out.WriteLine("kanban -Capacity: sprint $n sem capacidade declarada (linha **Capacidade** do sprint-backlog.md ou **Capacidade do sprint** do README) — sem conta para o formulário."); exit 0 }
            $tail = if ($c.Over) { " — ACIMA da capacidade: o formulário traz esta conta e pede o que sai para caber (o PO escolhe a Task; o stakeholder confirma) ou a confirmação do estouro" } else { ' — cabe na capacidade' }
            [Console]::Out.WriteLine("kanban -Capacity sprint ${n}: $(Format-SprintCapacity $c)$tail")
            exit 0
        }
        # v3.51.4 (garden item 1): -Init cria o consumption.md do sprint se faltar (G16 e run.ps1 next o chamam no sprint run).
        $consS = Join-Path $S 'consumption.md'
        if ($Init -and (Test-Path -LiteralPath $S) -and -not (Test-Path -LiteralPath $consS) -and -not (Test-Path -LiteralPath (Join-Path $S 'retrospective.md'))) {
            $c = "# Consumo — Sprint $n`n`n> **DOCUMENTO VIVO durante o sprint** → **fechado** no ``/sm sprint close`` · **Dono:** SM`n> Criado pelo ``kanban.ps1 -Init`` no sprint run (a Planning não o criou). Uma linha por rodada de papel, gravada pela G16 e pelo ``consumption.ps1``. Modelo: ``templates/consumption.md``.`n`n## Registro`n| Data | Papel | Modelo | Comando | Task/História | Categoria | Unidade | Tokens | Duração | Nota |`n|---|---|---|---|---|---|---|---|---|---|`n`n## Totais do sprint (derivado)`n| Papel | Modelo | Σ tokens processados | Instâncias | Rodadas | Duração total | Σ notificação |`n|---|---|---|---|---|---|---|`n"
            [System.IO.File]::WriteAllText($consS, $c, $utf8)
            [Console]::Out.WriteLine("kanban: sprints/$n/consumption.md criado")
        }
        $kb = Join-Path $S 'kanban.md'
        # v3.66.0: o kanban.md da abertura sai daqui (passo 11 da Planning), e o sem Série ganha a Série e o Registro.
        if ($Init -and $Sprint) {
            if (-not (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md'))) { [Console]::Error.WriteLine("kanban -Sprint $n -Init: sprints/$n/sprint-backlog.md não existe — o Sprint Backlog (passo 9 da Planning) vem antes do quadro."); exit 2 }
            if (Test-Path -LiteralPath (Join-Path $S 'retrospective.md')) { [Console]::Error.WriteLine("kanban -Sprint $n -Init: sprint $n fechado — o quadro não muda mais."); exit 2 }
            # v3.82.0: o sprint novo não abre com a entrega do anterior sem versão fechada.
            $pr = @(Get-PendingReleases $Root $n)
            if ($pr.Count) { [Console]::Error.WriteLine("kanban -Sprint $n -Init: a entrega do $($pr[0].Owner) ($($pr[0].Version)) não foi fechada — o SM roda git-flow.ps1 finish -Track sprint -Id $(($pr[0].Owner -split ' ')[1]) (sem pacote a entregar: -NoPackage `"<motivo>`") e depois o -Init de novo."); exit 2 }
            $od = if ($Opened) { $Opened } else { Get-Date -Format 'yyyy-MM-dd' }
            if ($od -notmatch '^\d{4}-\d{2}-\d{2}$') { [Console]::Error.WriteLine("kanban: -Opened '$Opened' — use aaaa-mm-dd (a data da aprovação do pacote)."); exit 2 }
            $initTasks = @(Get-SprintTasks $S)
            # v3.67.3 (garden S7): o congelamento de stories/ é do script, no mesmo passo 11 — a sessão do SM não escreve na pasta
            # do PO (G8). Rodar o -Init de novo completa o que faltou, sem tocar na cópia que já existe.
            $fz = Invoke-StoryFreeze $Root $S $od
            if (@($fz.Copied).Count) { [Console]::Out.WriteLine("kanban: stories/ congelado — $(@($fz.Copied) -join ', ') copiada(s) de product-owner/stories/$(if (@($fz.Kept).Count) { "; já congelada(s): $(@($fz.Kept) -join ', ')" })$(if ($fz.Label) { "; linha 'stories/ congelado em' preenchida com $od" })") }
            elseif (@($fz.Kept).Count -and $fz.Label) { [Console]::Out.WriteLine("kanban: stories/ já congelado; linha 'stories/ congelado em' preenchida com $od") }
            if (@($fz.Missing).Count) { [Console]::Error.WriteLine("kanban: $(@($fz.Missing) -join ', ') sem arquivo em .team-project/product-owner/stories/ — a cópia congelada fica faltando (R25); o PO grava a História e o -Init roda de novo.") }
            if (-not (Test-Path -LiteralPath $kb)) {
                [System.IO.File]::WriteAllText($kb, (New-SprintKanbanText $n $initTasks $od "`n"), $utf8)
                [Console]::Out.WriteLine("kanban: sprints/$n/kanban.md criado — dia 0 em $od, $($initTasks.Count) Task(s)")
            } else {
                $hasSerie = ((Read-Text $kb) -match '(?m)^##\s+S[ée]rie') -or ((Test-Path -LiteralPath $consS) -and ((Read-Text $consS) -match '(?m)^##\s+S[ée]rie'))
                if (-not $hasSerie) {
                    $kt = Read-Text $kb; $knl = if ($kt.Contains("`r`n")) { "`r`n" } else { "`n" }
                    [System.IO.File]::WriteAllText($kb, ($kt.TrimEnd() + $knl + $knl + (Format-OpeningRecord $initTasks $od $knl)), $utf8)
                    [Console]::Out.WriteLine("kanban: sprints/$n/kanban.md sem Série — acrescentei a Série (linha 0 em $od) e o Registro de transições")
                }
            }
        }
        if (-not (Test-Path -LiteralPath $kb)) { [Console]::Out.WriteLine("kanban: sprints/$n/kanban.md não existe (sprint anterior à v3.51) — nada a regravar."); exit 0 }
        # v3.82.0 (garden S7 a S9): o quadro só dá a Review como feita com a retrospectiva, e com ela o script não regravava mais —
        # todo sprint fechado ficou com "Review em andamento". Agora ele grava uma última vez e então fecha.
        $retroP = Join-Path $S 'retrospective.md'; $closing = Test-Path -LiteralPath $retroP
        if ($closing -and (Read-Text $kb) -match '(?m)^- \*\*Quadro fechado em:\*\*') { [Console]::Out.WriteLine("kanban: sprint $n fechado — o kanban.md não muda mais."); exit 0 }
        # v3.54.2 (carta do sprint 5 do garden, item 4): Task sem marcador (recém-entrada no sprint-backlog — entrada fora da
        # Planning, divisão) aparece em ⬜ A fazer, não some do quadro até a primeira transição; a 🔴 traz o motivo curto (a
        # última linha dela em Bloqueios), para quem olha o quadro saber por quê sem descer à tabela.
        # v3.59.0: cada parte com o nome de negócio (Get-PlainNames) e o código no fim; a 🔴, com o motivo em frase simples.
        $tdK = [char]::ConvertFromUtf32(0x2B1C); $rdK = [char]::ConvertFromUtf32(0x1F534)
        $blkR = Get-PlainBlockInfo $S   # v3.78.0: o motivo pela causa gravada, como no Resumo
        $pn = Get-PlainNames $Root $n
        # v3.60.0: o prazo, a previsão de cada parte e os pontos do burndown (lib.ps1, Get-SprintSchedule).
        # v3.78.0: a Série e o Registro vão ao consumption.md antes da conta do prazo — sem isso, a previsão do quadro saía da
        # Série de antes da fusão (sem a linha 0) e a do Resumo, da de depois.
        if (-not $closing -and (Test-Path -LiteralPath $consS) -and ((Read-Text $kb) -match '(?m)^##\s+(S[ée]rie|Registro de transi)')) {
            $null = Invoke-WithFileLock $kb {
                $cFs0 = Enter-FileLock $consS
                try { $mg0 = Merge-SprintRecord (Read-Text $kb) (Read-Text $consS); [System.IO.File]::WriteAllText($consS, $mg0.Cons, $utf8); [System.IO.File]::WriteAllText($kb, $mg0.Kanban, $utf8) }
                finally { Exit-FileLock $cFs0 $consS }
            }
        }
        $sc = $null; try { $sc = Get-SprintSchedule $Root $S $(if ($closing) { (Get-Item -LiteralPath $retroP).LastWriteTime } else { $null }) } catch { }
        $rawTasks = @(); if (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md')) { $rawTasks = @(Get-SprintTasks $S) }
        $remap = Get-RoundRemap $rawTasks   # v3.67.6
        $tasks = @(); if ($rawTasks.Count) { $tasks = @($rawTasks | ForEach-Object {
            $mk = if ($_.Mark) { $_.Mark } else { $tdK }
            $why = if ($mk -eq $rdK -and $blkR.ContainsKey($_.Id)) { Get-PlainBlockReason $blkR[$_.Id] } else { '' }
            [pscustomobject]@{ Mark = $mk; PlanReady = [bool]$_.PlanReady; Label = ((Get-PlainLabel $pn $_.Id) -replace '\|', '/'); Why = $why; Eta = $(if ($mk -ne $E.Done) { Get-EtaText $sc $_.Id $_.Est } else { '' }) } }) }
        $rounds = @(Get-Rounds $tp ".team-project/sprints/$n/consumption.md")
        # v3.51.4: ler, mudar e regravar sob a trava do kanban.md — a G16 e o mark.ps1 escrevem nele ao mesmo tempo (garden item 23).
        $null = Invoke-WithFileLock $kb {
            $text = Read-Text $kb; $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
            # v3.60.0 (pedido do stakeholder, 15/11/2026): a Série, o Registro de transições, a Rodada a rodada e a Espera de
            # comando moram no consumption.md do sprint — o kanban.md fica para acompanhar. A Série e o Registro vão para lá uma
            # vez (sprint aberto antes da v3.60 ou escrito na Planning), sob as duas travas: o consumption.ps1 também o regrava.
            $hasCons = Test-Path -LiteralPath $consS
            $recText = $text
            if ($hasCons) {
                $cFs = Enter-FileLock $consS
                try {
                    $ct = Read-Text $consS; $cnl = if ($ct.Contains("`r`n")) { "`r`n" } else { "`n" }
                    # v3.78.0: também quando o consumption.md já tem a seção (o modelo a traz vazia) — as linhas que faltam
                    # entram nele e a seção sai do kanban.md (Merge-SprintRecord, lib.ps1).
                    $mg = Merge-SprintRecord $text $ct; $text = $mg.Kanban; $ct = $mg.Cons
                    if ($ct -match '(?m)^##\s+Registro de transi') { $recText = $ct }
                    $ct = Set-Section $ct 'Rodada a rodada' (Format-RoundList $rounds $cnl) ''
                    $cw = Format-CommandWait $tp $n $cnl '##'
                    if ($cw) { $ct = Set-Section $ct 'Espera de comando' $cw '' }
                    if (-not $closing) { [System.IO.File]::WriteAllText($consS, $ct, $utf8) }   # o consumo do sprint fechado não muda
                } finally { Exit-FileLock $cFs $consS }
            }
            if ($text -match '(?m)^##\s+Kanban\s*$') {
                $text = Set-Section $text 'Kanban' ("## Kanban$nl*(Onde está cada parte do sprint e, nas abertas, quanto falta e quando termina, pelo ritmo medido no sprint. Regravado a cada mudança de etapa e a cada rodada do time — não editar à mão.)*$nl$nl" + (Format-PlainBoard $tasks $nl) + "$nl$nl") 'Linha de base'
                $text = Set-Section $text 'Depois das Tasks' (Format-PhasesSection $S $nl) 'Burndown'   # v3.67.2
                $text = Set-Section $text 'Burndown' (Format-Burndown $sc $nl $S) 'Controle'
                $gsec = Format-GateSection $S $n $nl; if ($gsec) { $text = Set-Section $text 'Validação do sprint' $gsec 'Controle' }   # v3.63.0
            }
            $text = Set-Section $text 'Rodadas' ((Format-Rounds $rounds $nl (Get-MarkHistory $recText) -NoList:$hasCons -Remap $remap) + $(if (-not $hasCons) { Format-CommandWait $tp $n $nl } else { '' })) 'Linha de base'
            # v3.59.0: o "## Resumo" em palavras simples, no topo, e o registro técnico no fim.
            # v3.78.0 (pedido do stakeholder, 15/12/2026): o "## Agora" entra no Resumo, como a linha "Agora", que o hook regrava a
            # cada ação do time (hooks/common.ps1, Write-NowSection); aqui ela é mantida como está. A seção "## Agora" sai.
            $nowOld = [regex]::Match($text, '(?m)^- \*\*Agora:\*\*[^\r\n]*')
            $sum = @(Get-PlainSummary $Root $n -Objective -Board | ForEach-Object { if ($_.K -eq 'Agora' -and $nowOld.Success) { $nowOld.Value } else { "- **$($_.K):** $($_.V)" } })
            $res = "## Resumo$nl$(Get-ResumoNote (Get-Date))$nl$nl" + ($sum -join $nl) + "$nl$nl"
            $text = [regex]::Replace($text, '(?ms)^##\s+Agora\s*\r?\n.*?(?=^##\s|\z)', '')
            $text = $text.Replace('O Resumo, o Kanban, o Burndown, as Decisões do time e as Rodadas são regravados pelo script; o Controle (Entradas, Bloqueios, Decisões pendentes) é do SM, à mão.', 'O Resumo, o Kanban, o Burndown, as Decisões pendentes e as do time e as Rodadas são regravados pelo script; no Controle, as Entradas e os Bloqueios são do SM, à mão. A Série e o Registro de transições ficam no `consumption.md` do sprint.')
            $text = Set-Section $text 'Resumo' $res 'Kanban'
            # v3.78.0: "Decisões pendentes do stakeholder" (Controle) sai da mesma lista do "Precisa de você" — README §7.
            $rdmK = Join-Path $tp 'README.md'
            $pendK = @(if (Test-Path -LiteralPath $rdmK) { Get-PlainPending (Read-Text $rdmK) })
            $pTab = Format-PlainPendingTable $pendK $nl
            $pSec = [regex]::Match($text, '(?ms)^###\s+Decis[õo]es pendentes do stakeholder[^\r\n]*\r?\n.*?(?=^#{2,3}\s|\z)')
            if ($pSec.Success) { $text = $text.Substring(0, $pSec.Index) + $pTab + $text.Substring($pSec.Index + $pSec.Length) }
            else { $at = [regex]::Match($text, '(?m)^###\s+Decis[õo]es do time'); if ($at.Success) { $text = $text.Substring(0, $at.Index) + $pTab + $text.Substring($at.Index) } }
            # v3.66.0 (item F): "Decisões do time" no Controle, do registro do sprint (impasse.ps1).
            $tdP = Join-Path $S 'team-decisions.jsonl'
            if ((Test-Path -LiteralPath $tdP) -or $text -match '(?m)^###\s+Decis[õo]es do time') { $text = Update-TeamDecisionsInText $text $tdP (Get-ImpasseMatrix $Root) $nl }
            $text = Set-KanbanOrder $text $nl
            if ($closing) {
                $mark = "- **Quadro fechado em:** $((Get-Item -LiteralPath $retroP).LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
                $fh = [regex]::Match($text, '(?m)^##\s+Fechamento[^\r\n]*\r?\n')
                $text = if ($fh.Success) { $text.Insert($fh.Index + $fh.Length, $mark + $nl) } else { $text.TrimEnd() + "$nl$nl## Fechamento$nl$mark$nl" }
            }
            [System.IO.File]::WriteAllText($kb, $text, $utf8)
        }
        [Console]::Out.WriteLine("kanban: sprints/$n/kanban.md · $($tasks.Count) Task(s) · $($rounds.Count) rodada(s)")
        exit 0
    }

    # ---------- bloco de fix ----------
    $B = $Block.Trim().ToUpperInvariant()
    if ($B -notmatch '^B-\d+$') { [Console]::Error.WriteLine("kanban: -Block '$Block' inválido — use B-<nnn>."); exit 2 }
    $bdir = Join-Path $tp "fixes/$B"
    if (-not (Test-Path -LiteralPath $bdir)) {
        if (-not $Init) { [Console]::Error.WriteLine("kanban: fixes/$B não existe — o fix plan cria o bloco com -Init."); exit 2 }
        New-Item -ItemType Directory -Force $bdir | Out-Null
    }
    $kb = Join-Path $bdir 'kanban.md'
    if ((Test-Path -LiteralPath $kb) -and ((Read-Text $kb) -match '(?m)^\*\*Fechado em:\*\*')) { [Console]::Out.WriteLine("kanban: bloco $B fechado — o kanban.md não muda mais."); exit 0 }
    $made = @()
    $cons = Join-Path $bdir 'consumption.md'
    if ($Init -and -not (Test-Path -LiteralPath $cons)) {
        $c = "# Consumo — Bloco $B`n`n> **DOCUMENTO VIVO até o fechamento do bloco** · **Dono:** SM`n> Uma linha por rodada de papel do bloco (``fix plan`` a partir da montagem, ``fix run`` até o fechamento), gravada pela G16 e pelo ``consumption.ps1``. Modelo: ``templates/consumption.md``, variante ""bloco"".`n`n## Registro`n| Data | Papel | Modelo | Comando | Task/História | Categoria | Unidade | Tokens | Duração | Nota |`n|---|---|---|---|---|---|---|---|---|---|`n`n## Totais do bloco (derivado)`n| Papel | Modelo | Σ tokens processados | Instâncias | Rodadas | Duração total | Σ notificação |`n|---|---|---|---|---|---|---|`n"
        [System.IO.File]::WriteAllText($cons, $c, $utf8); $made += 'consumption.md'
    }

    # F-IDs e títulos do plan.md; promoção pendente pelo "**Critério que caiu:**" na seção da F-ID.
    $fids = [ordered]@{}; $fell = @{}
    $planPath = Join-Path $bdir 'plan.md'
    if (Test-Path -LiteralPath $planPath) {
        foreach ($sec in [regex]::Matches((Read-Text $planPath), '(?ms)^##\s+(F-\d+)\b[^\r\n]*\r?\n(.*?)(?=^##\s|\z)')) {
            $id = $sec.Groups[1].Value; $fids[$id] = $todo
            if ($sec.Groups[2].Value -match '(?m)^\*\*Crit[ée]rio que caiu:\*\*\s*\S') { $fell[$id] = $true }
        }
    }
    # Estado final do ## Fechamento do verdict.md.
    $final = @{}; $closedAt = ''
    $vPath = Join-Path $bdir 'verdict.md'
    if (Test-Path -LiteralPath $vPath) {
        $fsec = Get-Section (Read-Text $vPath) '^##\s+Fechamento'
        if ($fsec) {
            $cm = [regex]::Match($fsec, '\*\*Fechado em:\*\*\s*(\d{4}-\d{2}-\d{2})'); if ($cm.Success) { $closedAt = $cm.Groups[1].Value }
            $t = (Get-Tables $fsec)[0]
            if ($t) { foreach ($row in $t.Rows) { $id = Clean-Cell (Get-Cell $row 0); $st = (Clean-Cell (Get-Cell $row 1)).ToLowerInvariant(); if ($id -match '^F-\d+$' -and $st -match '^(fechada|promovida|devolvida)') { $final[$id] = $Matches[1] } } }
        }
    }

    # Estado pelas rodadas: dev → Construção; Arquiteto numa F-ID → Plano (GAP ou revalidação); QA → Verificação
    # (QA do bloco inteiro move as F-IDs que já passaram pelo dev).
    $rounds = @(Get-Rounds $tp ".team-project/fixes/$B/consumption.md")
    $reg = @()
    # Marca na entrada da fase (-Fid F-n -To plan|build|qa): fica em fixes/B-n/.marks, "F-n|fase|aaaa-mm-ddTHH:mm:ss".
    $marksPath = Join-Path $bdir '.marks'
    $phaseTo = @{ plan = $E.Plan; build = $E.Build; qa = $E.QA }
    if ($Fid -or $To) {
        $F = $Fid.Trim().ToUpperInvariant(); $T = $To.Trim().ToLowerInvariant()
        if ($F -notmatch '^F-\d+$' -or -not $phaseTo.ContainsKey($T)) { [Console]::Error.WriteLine("kanban: use -Fid F-<n> -To plan|build|qa."); exit 2 }
        if (-not $fids.Contains($F)) { [Console]::Error.WriteLine("kanban: $F não está no plan.md de $B."); exit 2 }
        [System.IO.File]::AppendAllText($marksPath, "$F|$T|$((Get-Date).ToString('yyyy-MM-ddTHH:mm:ss'))`n", $utf8)
    }
    # Eventos em ordem de tempo: marcas (entrada da fase) e rodadas (confirmam o estado e somam custo).
    $events = @()
    foreach ($r in $rounds) { $events += [pscustomobject]@{ t = [string]$r.start; r = $r; f = $null; to = $null } }
    if (Test-Path -LiteralPath $marksPath) {
        foreach ($ml in [System.IO.File]::ReadAllLines($marksPath, $utf8)) {
            $p = $ml -split '\|'
            if ($p.Count -ge 3 -and $phaseTo.ContainsKey($p[1])) { $events += [pscustomobject]@{ t = $p[2]; r = $null; f = $p[0]; to = $phaseTo[$p[1]] } }
        }
    }
    foreach ($ev in @($events | Sort-Object t)) {
        if ($ev.r) {
            $r = $ev.r; $role = Get-Role $r; $work = [string]$r.work
            $to = switch ($role) { 'dev' { $E.Build } 'arc' { $E.Plan } 'qa' { $E.QA } default { $null } }
            if (-not $to) { continue }
            $targets = @()
            if ($fids.Contains($work)) { $targets = @($work) }
            elseif ($work -eq $B -and $role -eq 'qa') { $targets = @($fids.Keys | Where-Object { $fids[$_] -in $E.Build, $E.Plan }) }
            $by = $role
        } else { $to = $ev.to; $targets = @($ev.f | Where-Object { $fids.Contains($_) }); $by = 'marca na entrada da fase' }
        $when = try { ([datetime]$ev.t).ToString('yyyy-MM-dd HH:mm') } catch { [string]$ev.t }
        foreach ($f in $targets) { if ($fids[$f] -ne $to) { $reg += "| $f | $($fids[$f]) → $to | $when | $by |"; $fids[$f] = $to } }
    }
    $items = @()
    foreach ($f in @($fids.Keys)) {
        $mk = $fids[$f]; $label = $f
        if ($final.ContainsKey($f)) {
            $label = if ($final[$f] -eq 'fechada') { $f } else { "$f ($($final[$f]))" }
            $reg += "| $f | $mk → $($E.Done) | $(if ($closedAt) { $closedAt } else { 'fechamento' }) | sessão — $($final[$f]) |"; $mk = $E.Done
        } elseif ($fell.ContainsKey($f)) { $label = "$f (promoção)"; if ($mk -ne $red) { $reg += "| $f | $mk → $red | — | promoção: Critério que caiu no plan.md |" }; $mk = $red }
        $items += [pscustomobject]@{ Mark = $mk; Label = $label }
    }

    $nl = "`n"
    $doc = @("# Kanban — Bloco $B", '',
        "> Regravado inteiro pelo ``kanban.ps1`` na entrada de cada fase (``-Fid``/``-To``), ao fim de cada rodada de agente e no fechamento do bloco — não editar à mão. Colunas iguais às do sprint; $($E.Done) Fechada = saiu do bloco (fechada, promovida ou devolvida — o Registro diz qual).", '',
        '## Kanban', '', (Format-Board $items $nl), '',
        '## Registro de transições', '', '| F-ID | De → Para | Quando | Por quem |', '|---|---|---|---|') + $reg
    # v3.66.0 (item F): as decisões do bloco, do registro dele (impasse.ps1).
    $tdB = Join-Path $bdir 'team-decisions.jsonl'
    if (Test-Path -LiteralPath $tdB) { $doc += @('', '## Decisões do time', '', $script:TeamDecisionsIntro, '', (Format-TeamDecisionsTable @(Get-TeamDecisions $tdB) (Get-ImpasseMatrix $Root) $nl)) }
    $doc += @('', (Format-Rounds $rounds $nl).TrimEnd())
    if ($closedAt) { $doc += @('', "**Fechado em:** $closedAt") }
    [System.IO.File]::WriteAllText($kb, (($doc -join $nl) + $nl), $utf8)
    $made += 'kanban.md'
    [Console]::Out.WriteLine("kanban: fixes/$B/ · $($made -join ' e ') · $($fids.Count) F-ID(s) · $($rounds.Count) rodada(s)$(if ($closedAt) { ' · fechado' })")
    exit 0
} catch {
    [Console]::Error.WriteLine("kanban: erro — $($_.Exception.Message)")
    exit 2
}
