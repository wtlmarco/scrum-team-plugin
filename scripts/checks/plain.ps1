# Linguagem de acompanhamento (v3.59.0, pedido do stakeholder em 14/11/2026: "frases simples e diretas, que alguém de
# negócio entenda sem termo técnico; o técnico, só quando pedir"). Fonte única das frases que quem acompanha o sprint lê:
# o "## Resumo" e o quadro do kanban.md (kanban.ps1), o "## Agora" (hooks/common.ps1), o /team-status (team-view.ps1) e a
# linha PARA O STAKEHOLDER: do run.ps1 next. O detalhe técnico continua onde estava (/team-status detalhe, run-log.md, o
# fim do kanban.md).
# Carregado pelo hooks/common.ps1 (as funções de nome, papel e ação não dependem do lib.ps1) e pelos scripts do quadro.
# Get-PlainSummary e Get-PlainPending usam o lib.ps1 (Get-SprintTasks, Get-Section, Get-Tables) — só quem o carregou as chama.
# v3.66.0: carrega o impasse-lib.ps1 (matriz de impasses e registro da trilha), que o Resumo usa e que os hooks, o kanban.ps1,
# o run.ps1 e o impasse.ps1 recebem por aqui.
. (Join-Path $PSScriptRoot 'impasse-lib.ps1')

$script:PlainTodo = [char]::ConvertFromUtf32(0x2B1C); $script:PlainPlan = [char]::ConvertFromUtf32(0x1F7E6)
$script:PlainBuild = [char]::ConvertFromUtf32(0x1F7E8); $script:PlainQA = [char]::ConvertFromUtf32(0x1F7EA)
$script:PlainDone = [char]::ConvertFromUtf32(0x2705); $script:PlainRed = [char]::ConvertFromUtf32(0x1F534)
$script:PlainIdRe = '(?:Q-S\d+[a-z]?|[A-Z]+-\d+[a-z]?)'

# As etapas do quadro, na ordem de leitura de quem acompanha (o que anda primeiro, o que está pronto por último).
# Plural: o título do grupo no quadro; Singular: a etapa de uma parte numa frase ("Vendas — em construção").
$script:PlainStages = @(
    @{ Mark = $script:PlainBuild; Plural = 'Em construção'; Singular = 'em construção' },
    @{ Mark = $script:PlainQA; Plural = 'Em teste'; Singular = 'em teste' },
    @{ Mark = $script:PlainRed; Plural = 'Paradas'; Singular = 'parada' },
    @{ Mark = $script:PlainPlan; Ready = $true; Plural = 'Com plano pronto'; Singular = 'com plano pronto, esperando a construção' },
    @{ Mark = $script:PlainPlan; Ready = $false; Plural = 'Sendo planejadas'; Singular = 'sendo planejada' },
    @{ Mark = $script:PlainTodo; Plural = 'Na fila'; Singular = 'na fila' },
    @{ Mark = $script:PlainDone; Plural = 'Prontas'; Singular = 'pronta' })
# v3.77.1 (garden S9, 14/12: 108 partes em "Sendo planejadas", 98 delas com o plano já escrito): o 🟦 se divide pelo arquivo do
# plano (PlanReady do Get-SprintTasks) — "Com plano pronto" espera a construção; "Sendo planejadas" ainda não tem plano. A marca
# não muda (o Registro de transições e o R24 seguem iguais); muda só o que quem acompanha lê.
function Test-PlainInStage($Stage, $Item) {
    $mk = if ($Item.Mark) { [string]$Item.Mark } else { $script:PlainTodo }
    if ($mk -ne $Stage.Mark) { return $false }
    if (-not $Stage.ContainsKey('Ready')) { return $true }
    return ([bool]($Item.PSObject.Properties['PlanReady'] -and $Item.PlanReady) -eq $Stage.Ready)
}
function Get-PlainStage([string]$Mark, [bool]$Ready = $false) {
    foreach ($s in $script:PlainStages) { if ($Mark -and $Mark.Contains($s.Mark) -and (-not $s.ContainsKey('Ready') -or $s.Ready -eq $Ready)) { return $s.Singular } }
    return 'na fila'
}

# Papel com nome de gente, sem sigla solta (v3.57.1: "Dev", "Executor da Task"; v3.59.0: o nome que alguém de negócio reconhece).
function Get-PlainRole([string]$Type) {
    $r = $Type -replace '^.*:', ''
    switch ($r) {
        'developer' { 'Desenvolvedor' } 'task-runner' { 'Coordenador da tarefa' } 'architect' { 'Arquiteto' }
        'quality-assurance' { 'Qualidade (QA)' } 'operator' { 'Operador de testes' } 'product-owner' { 'Dono do produto (PO)' }
        'scrum-master' { 'Scrum Master' } 'user-experience' { 'Designer (UX)' } 'security-engineer' { 'Segurança' }
        'watcher' { 'Vigia (só acompanha a espera)' } default { $r }
    }
}

# O que o agente faz, traduzido do último comando (v3.57.1). Arquivo e disparo antes dos padrões de comando:
# "Edit karma.conf.js" não é "rodando os testes".
function Get-PlainAction([string]$Last) {
    $l = [string]$Last
    switch -Regex ($l) {
        '^\s*$|^disparado$'                                   { return 'começando' }
        '^(Edit|Write)\s+(.+)$'                               { return "alterando o arquivo $($Matches[2])" }
        '^Agent$'                                             { return 'chamando outro membro do time' }
        '^aguardando filho$'                                  { return 'esperando o membro do time que ele chamou terminar' }
        'verify\.ps1.*-Mode\s+full'                           { return 'conferindo tudo: compilação, testes e cobertura' }
        'verify\.ps1.*(-Mode\s+mutation|-Precheck)'           { return 'provando que os testes pegam erros' }
        'verify\.ps1'                                         { return 'rodando os testes do que mudou' }
        'accept\.ps1'                                         { return 'testando no app rodando (emulador ou navegador)' }
        'target\.ps1.*-Repair'                                { return 'religando o ambiente de teste' }
        'target\.ps1.*-Kill'                                  { return 'encerrando um processo travado do ambiente de teste' }
        'target\.ps1'                                         { return 'conferindo se o ambiente de teste está pronto' }
        'run\.ps1"?\s+wait'                                   { return 'conferindo se a espera terminou' }
        'run\.ps1'                                            { return 'passando a tarefa para a próxima etapa' }
        'close\.ps1'                                          { return 'fechando a tarefa e conferindo a entrega' }
        'plan\.ps1'                                           { return 'conferindo o plano da tarefa' }
        '(mark|kanban)\.ps1'                                  { return 'atualizando o quadro' }
        '\bgit\s+commit\b'                                    { return 'guardando o trabalho no histórico do código' }
        '\bgit\s'                                             { return 'consultando o histórico do código' }
        'alvo:apk|assemble(Debug|Release)|\bcap\s+sync\b'     { return 'gerando o aplicativo para o celular' }
        'cobertura|coverage'                                  { return 'rodando os testes com cobertura' }
        '\b(test|tests|jest|vitest|karma|pytest)\b'           { return 'rodando os testes' }
        '\bbuild\b|\btsc\b'                                   { return 'compilando o app' }
        '\blint\b'                                            { return 'conferindo o padrão do código' }
        '\badb\b'                                             { return 'operando o emulador' }
        default                                               { return 'trabalhando' }
    }
}

function Get-PlainClean([string]$Text, [int]$Max = 0) {
    $x = (([string]$Text -replace '\*\*|`|~~', '') -replace '\s+', ' ').Trim()
    if ($Max -gt 0 -and $x.Length -gt $Max) { $x = $x.Substring(0, $Max).TrimEnd(' ', ',', ';', ':', '—', '-') + '…' }
    return $x
}

# Nome de cada parte do sprint para quem acompanha: Id → nome. Ordem de preferência:
# 1. a coluna "Para o stakeholder" do quadro (v3.59.0, escrita na Planning: o que a pessoa reconhece no app);
# 2. o título da História (já em linguagem de produto) com "parte k de m" quando ela tem mais de uma Task;
# 3. a correção do portão: "ajustes pedidos na revisão final";
# 4. o título da Task (a frase em negrito, se houver; até o primeiro " (" e 60 caracteres) — v3.57.1.
function Get-PlainNames([string]$ProjectDir, [string]$Sprint) {
    $out = @{}
    try {
        $bp = Join-Path $ProjectDir ".team-project/sprints/$Sprint/sprint-backlog.md"
        if (-not (Test-Path -LiteralPath $bp)) { return $out }
        $rows = @(); $group = $null; $gkey = ''; $gtitle = ''; $header = $null
        foreach ($line in ([System.IO.File]::ReadAllText($bp, (New-Object System.Text.UTF8Encoding($false))) -split "`r?`n")) {
            if ($line -match '^##\s') {
                $header = $null; $gtitle = ''; $gkey = ''
                $hm = [regex]::Match($line, '^##\s+Hist[oó]ria\s+(H-[\w]+)\s*(?:[—–:-]+\s*(.*))?$')
                if ($hm.Success) {
                    $group = 'story'; $gkey = $hm.Groups[1].Value
                    $gtitle = Get-PlainClean (($hm.Groups[2].Value -replace '\s*\([^()]*\)\s*$', ''))
                } elseif ($line -match '^##\s+(?i)corre[çc][ãa]o do port[ãa]o') { $group = 'gate'; $gkey = 'gate' }
                else { $group = 'other' }
                continue
            }
            if (-not $line.TrimStart().StartsWith('|')) { $header = $null; continue }
            $cells = @(($line.Trim().Trim('|')) -split '\|' | ForEach-Object { $_.Trim() })
            if ((Get-PlainClean $cells[0]) -eq 'ID') { $header = @($cells | ForEach-Object { Get-PlainClean $_ }); continue }
            if (-not $header -or $line -match '^\s*\|[\s:\-|]+\|\s*$') { continue }
            $idm = [regex]::Match($cells[0], $script:PlainIdRe); if (-not $idm.Success) { continue }
            if ($cells[0] -match '~~' -or $cells[0] -match '(?i)\bretirada\b' -or $out.ContainsKey($idm.Value) -or @($rows | Where-Object { $_.Id -eq $idm.Value }).Count) { continue }
            $pi = -1; $ti = 1
            for ($k = 0; $k -lt $header.Count; $k++) { if ($header[$k] -match '(?i)^para o stakeholder') { $pi = $k }; if ($header[$k] -eq 'Task') { $ti = $k } }
            $plain = if ($pi -ge 0 -and $pi -lt $cells.Count) { Get-PlainClean $cells[$pi] } else { '' }
            if ($plain -match '^(<.*>|[—–-]+|n/?a)$') { $plain = '' }
            $title = if ($ti -lt $cells.Count) { [string]$cells[$ti] } else { '' }
            $rows += [pscustomobject]@{ Id = $idm.Value; Group = $group; Key = $gkey; GroupTitle = $gtitle; Plain = $plain; Title = $title }
        }
        foreach ($g in @($rows | Group-Object Key)) {
            $list = @($g.Group); $i = 0
            foreach ($r in $list) {
                $i++
                $part = if ($list.Count -gt 1 -and $r.Key) { " — parte $i de $($list.Count)" } else { '' }
                $name = if ($r.Plain) { $r.Plain }
                        elseif ($r.Group -eq 'story' -and $r.GroupTitle) { $r.GroupTitle + $part }
                        elseif ($r.Group -eq 'gate') { 'ajustes pedidos na revisão final' + $part }
                        else {
                            $bold = [regex]::Match($r.Title, '^\s*\*\*([^*]{3,60}?):?\*\*')
                            $x = if ($bold.Success) { $bold.Groups[1].Value.Trim() } else { Get-PlainClean $r.Title }
                            $cut = $x.IndexOf(' ('); if ($cut -gt 10) { $x = $x.Substring(0, $cut) }
                            Get-PlainClean $x 60
                        }
                if (-not $name) { $name = $r.Id }
                $out[$r.Id] = Get-PlainClean $name 80
            }
        }
    } catch { }
    return $out
}
# "<nome> (T-081)" — o código no fim, para quem quiser pedir o detalhe técnico.
function Get-PlainLabel($Names, [string]$Id) {
    if (-not $Id) { return 'tarefa sem identificação' }
    if ($Names -and $Names.ContainsKey($Id) -and $Names[$Id] -ne $Id) { return "$($Names[$Id]) ($Id)" }
    return $Id
}

# Motivo de parada (a natureza da linha em "Bloqueios e riscos abertos", ou o -Reason do mark.ps1) em frase simples.
function Get-PlainReason([string]$Why) {
    $w = [string]$Why
    switch -Regex ($w) {
        '(?i)prova no alvo retomada'                    { return 'voltou a ser testada no app' }
        '(?i)prova no alvo pendente'                    { return 'falta testar no app rodando: o ambiente de teste caiu' }
        '(?i)estado de partida'                         { return 'o teste no app não encontra a tela por onde começa; precisa de uma decisão' }
        '(?i)ids? n[ãa]o publicados'                    { return 'o teste no app não enxerga os elementos da tela; precisa de uma decisão' }
        # v3.68.0 (garden S8): "emulador ou Docker" para toda parada de ambiente mandava procurar o que o projeto nem usa — a
        # suíte tinha passado do tempo máximo. Cada causa na sua frase; a genérica fica por último.
        # v3.78.0 (garden S9, T-172): "teto" casava dentro de "Arquiteto" — palavra inteira.
        '(?i)\bteto\b(?! de contexto)|tempo esgotado|tempo m[áa]ximo|estour|exit 124|passou de \d+ min' { return 'os testes passaram do tempo máximo configurado no projeto' }
        '(?i)m[áa]quina ocupada|carga da m[áa]quina|m[áa]quina (est[áa] )?lenta|suspens' { return 'a máquina estava ocupada ou suspensa durante os testes' }
        '(?i)docker'                                    { return 'problema no Docker do ambiente de teste' }
        '(?i)emulador|alvo|aparelho|adb'                { return 'o emulador ou o aparelho de teste caiu' }
        '(?i)ambiente'                                  { return 'problema no ambiente de teste' }
        '(?i)\bteto de contexto|G23|grande demais|dividir' { return 'ficou grande demais para uma rodada; vai ser dividida' }
        '(?i)capacidade'                                { return 'risco de não caber no sprint' }
        '(?i)depend'                                    { return 'espera outra parte ficar pronta' }
        '(?i)lacuna funcional|produto|requisito'        { return 'dúvida sobre como o produto deve funcionar' }
        '(?i)risco t[ée]cnico|d[úu]vida t[ée]cnica|desenho'   # v3.78.0: sem 'arquitet' — "voltou ao Arquiteto" não é dúvida técnica
                { return 'dúvida técnica com o arquiteto' }
        '(?i)qualidade|vermelho|falh'                   { return 'um teste está falhando' }
        '(?i)comando'                                   { return 'precisa de autorização para um comando de compilação ou teste' }
    }
    $x = Get-PlainClean (($w -split '[;:(]')[0]) 60
    if ($x) { return $x }
    return 'parada; o motivo técnico está no fim do quadro (Bloqueios)'
}

# Pendências do stakeholder no README §7 que ainda esperam por ele: numeradas, sem as resolvidas, guardadas ou em andamento
# (v3.59.0: o /team-status contava as 98 resolvidas do garden e dizia "131 decisões"). A mais recente (maior número) primeiro.
function Get-PlainPending([string]$ReadmeText) {
    $sec = Get-Section $ReadmeText '^##\s+7\.'
    if (-not $sec) { return @() }
    $items = @()
    foreach ($l in ($sec -split "`r?`n")) {
        $m = [regex]::Match($l, '^\s*(\d+)\.\s+(\S.*)$'); if (-not $m.Success) { continue }
        $t = $m.Groups[2].Value
        if ($t -match '^\**\s*nenhuma\b' -or $t -match '(?i)RESOLVID|GUARDAD|EM ANDAMENTO|^\s*~~') { continue }
        $raw = Get-PlainClean $t; $num = [int]$m.Groups[1].Value
        # a mesma pendência gravada duas vezes (mesmo texto, ou o mesmo número reescrito — no garden, dois "107.") conta uma
        if (@($items | Where-Object { $_.Raw -eq $raw -or $_.N -eq $num }).Count) { continue }
        $items += [pscustomobject]@{ N = $num; Raw = $raw; Text = (Get-PlainClean ($t -replace '^\s*\**\s*\[[^\]]*\]\s*', '')) }
    }
    return @($items | Sort-Object N -Descending)
}
# v3.78.0 (pedido do stakeholder, 15/12/2026: "Precisa de você: 15 decisões" com a tabela "Decisões pendentes do stakeholder"
# vazia): a tabela do Controle passa a sair da mesma lista do Resumo — todas as pendências abertas da §7, de qualquer sprint —
# para o número e o que está escrito baterem. Uma linha por pendência: o número na §7, a pergunta, onde nasceu e desde quando.
function Format-PlainPendingTable($Pending, [string]$Nl) {
    $o = @('### Decisões pendentes do stakeholder',
        '> Gerada pelo `kanban.ps1` a cada mudança de etapa e a cada rodada, das pendências abertas da lista do README §7 (de qualquer sprint) — não editar à mão. É a mesma conta do "Precisa de você" do Resumo. Para fechar uma, decidida ou que não vale mais: `pending.ps1 resolve -N <n> -Summary "<a decisão>"`.', '')
    if (-not @($Pending).Count) { return (($o + 'Nenhuma decisão esperando você.' + '') -join $Nl) + $Nl }
    $o += '| §7 | Decisão pendente | Onde | Desde |', '|---|---|---|---|'
    foreach ($p in @($Pending)) {
        $pm = [regex]::Match([string]$p.Raw, '\[[A-Z]{2,8} · ([^\]]+)\]')
        $where = if ($pm.Success) { ($pm.Groups[1].Value.Trim()) -replace '\|', '/' } else { '—' }
        $dm = [regex]::Matches([string]$p.Raw, '(\d{4})-(\d{2})-(\d{2})(?: (\d{2}:\d{2}))?')
        $since = if ($dm.Count) { $d = $dm[$dm.Count - 1]; "$($d.Groups[3].Value)/$($d.Groups[2].Value)/$($d.Groups[1].Value)" } else { '—' }
        $q = (([string]$p.Text -replace '\s+—\s+material:.*$', '') -replace '\s+—\s+\d{4}-\d{2}-\d{2}(?: \d{2}:\d{2})?\s*$', '') -replace '\[[A-Z]{2,8} · [^\]]+\]\s*', ''
        $o += "| $($p.N) | $((Get-PlainClean $q 160) -replace '\|', '/') | $where | $since |"
    }
    return (($o + '') -join $Nl) + $Nl
}
# v3.78.0: a última linha de "Bloqueios e riscos abertos" de cada Task, com quem destrava e desde quando — o "Parado" do Resumo
# diz o motivo, quem destrava e desde quando. @{ <ID> = @{ Why; Who; Since } }.
function Get-PlainBlockInfo([string]$SprintDir) {
    $out = @{}
    # O kanban.md vence (é onde o mark.ps1 grava desde a v3.51); o sprint-backlog.md só vale para a Task que não está nele.
    foreach ($f in @('kanban.md', 'burndown.md', 'sprint-backlog.md')) {
        $fp = Join-Path $SprintDir $f; if (-not (Test-Path -LiteralPath $fp)) { continue }
        $sec = Get-Section (Read-Text $fp) '^#{2,3}\s+Bloqueios e riscos abertos'; if (-not $sec) { continue }
        $prev = @($out.Keys)
        foreach ($t in (Get-Tables $sec)) {
            $ci = Find-Col $t 'Task'; $ni = Find-Col $t 'Natureza'; $wi = Find-Col $t 'Quem destrava'; $si = Find-Col $t 'Desde'
            foreach ($r in $t.Rows) {
                $key = if ($ci -ge 0) { Get-Cell $r $ci } else { '' }
                $who = if ($wi -ge 0) { Clean-Cell (Get-Cell $r $wi) } else { '' }
                $cut = [regex]::Match($who, '^(.*?)(?:\s+\(|\s+—|;|$)'); if ($cut.Success -and $cut.Groups[1].Value) { $who = $cut.Groups[1].Value }
                $since = if ($si -ge 0) { ConvertTo-ScheduleDate (Get-Cell $r $si) } else { $null }
                $di = Find-Col $t 'Degrau'; $cm = [regex]::Match($(if ($di -ge 0) { Get-Cell $r $di } else { '' }), '(?i)\bcausa\s+([a-z-]+)')
                foreach ($m in [regex]::Matches($key, $script:TaskIdRe)) { if ($prev -contains $m.Value) { continue }; $out[$m.Value] =[pscustomobject]@{ Why = $(if ($ni -ge 0) { Clean-Cell (Get-Cell $r $ni) } else { '' }); Who = (Get-PlainClean $who 60); Since = $since; Cause = $(if ($cm.Success) { $cm.Groups[1].Value.ToLowerInvariant() } else { '' }) } }
            }
        }
    }
    return $out
}
# O motivo da parada em frase simples: pela causa que o mark.ps1 gravou (v3.68.2, impasse-matrix.md §1c) e, sem ela, pelo texto.
$script:PlainCauseReason = @{
    'environment' = 'o ambiente de teste caiu e o reparo não o trouxe de volta'; 'ceiling' = 'os testes passaram do tempo máximo configurado no projeto'
    'executor' = 'o teste automático no app não consegue tocar ou ler a tela'; 'plugin' = 'falha numa ferramenta do próprio time (script ou permissão)'
    'design' = 'precisa de uma decisão técnica que o plano não cobre'; 'requirement' = 'precisa de uma decisão sobre como o produto deve funcionar'
    'outside' = 'depende de algo fora desta parte: outra parte, uma premissa ou uma etapa que o time não fecha sozinho'
    'repeated' = 'o mesmo bloqueio voltou depois da resposta; o time não o resolve sozinho'
    'starting-state' = 'o teste no app não encontra a tela por onde começa; precisa de uma decisão'
    'target-configuration' = 'a configuração do aparelho ou do app de teste precisa de ajuste' }
function Get-PlainBlockReason($Info) {
    if (-not $Info) { return 'parada; o motivo técnico está em Controle › Bloqueios' }
    # A frase própria do motivo (prova no alvo pendente, estado de partida…) vence; sem ela, a da causa; sem causa, o começo do texto.
    $r = Get-PlainReason $Info.Why
    $raw = Get-PlainClean (([string]$Info.Why -split '[;:(]')[0]) 60
    if ($r -ne $raw -and $r -notlike 'parada;*') { return $r }
    if ($Info.Cause -and $script:PlainCauseReason.ContainsKey($Info.Cause)) { return $script:PlainCauseReason[$Info.Cause] }
    return $r
}

# A nota sob "## Resumo" — o kanban.ps1 a escreve e o hook troca só a hora, a cada ação.
function Get-ResumoNote($When) { return "*(Para quem acompanha, em palavras simples. Atualizado às $($When.ToString('HH:mm')): a linha Agora muda a cada ação do time; o resto, a cada mudança de etapa e a cada rodada. Não editar à mão. Detalhe técnico: ``/team-status detalhe`` e o fim deste arquivo.)*" }

# v3.78.0 (pedido do stakeholder, 15/12/2026: o Resumo e o Agora "melhor explicitados e atualizados"): o marcador de cada parte,
# lido direto do quadro — o hook não carrega o lib.ps1. @{ <ID> = marcador }.
function Get-PlainMarks([string]$ProjectDir, [string]$Sprint) {
    $out = @{}
    try {
        $bp = Join-Path $ProjectDir ".team-project/sprints/$Sprint/sprint-backlog.md"
        if (-not (Test-Path -LiteralPath $bp)) { return $out }
        $marks = @($script:PlainBuild, $script:PlainQA, $script:PlainRed, $script:PlainPlan, $script:PlainTodo, $script:PlainDone)
        foreach ($line in ([System.IO.File]::ReadAllText($bp, (New-Object System.Text.UTF8Encoding($false))) -split "`r?`n")) {
            if (-not $line.TrimStart().StartsWith('|')) { continue }
            $c0 = (($line.Trim().Trim('|')) -split '\|')[0]
            if ($c0 -match '~~') { continue }
            $idm = [regex]::Match($c0, $script:PlainIdRe); if (-not $idm.Success -or $out.ContainsKey($idm.Value)) { continue }
            foreach ($mk in $marks) { if ($c0.Contains($mk)) { $out[$idm.Value] = $mk; break } }
        }
    } catch { }
    return $out
}
# A linha "Agora" do Resumo: quem do time trabalha, em quê, fazendo o quê, desde quando — em frase. $Agents: lista de
# @{ Role; By; ByStart; Work; Doing; Since; At } (o hook a monta do .active-agents; o coordenador que só espera o filho sai,
# e o filho diz quem o chamou). Sem ninguém, diz quais partes estão em construção ou em teste à espera da próxima rodada.
function Format-PlainNowLine([string]$ProjectDir, [string]$Sprint, $Agents) {
    $names = Get-PlainNames $ProjectDir $Sprint; $marks = Get-PlainMarks $ProjectDir $Sprint
    $lab = { param($id) Get-PlainLabel $names $id }
    if (-not @($Agents).Count) {
        $moving = @($marks.Keys | Where-Object { $marks[$_] -eq $script:PlainBuild -or $marks[$_] -eq $script:PlainQA } | Sort-Object)
        $s = 'ninguém do time está trabalhando neste momento'
        if ($moving.Count) { $s += '; ' + (($moving | ForEach-Object { "$(& $lab $_) está $(Get-PlainStage $marks[$_]), à espera da próxima rodada" }) -join '; ') }
        return "$s."
    }
    $parts = @()
    foreach ($g in @(@($Agents) | Group-Object { [string]$_.Work })) {
        $who = @($g.Group | ForEach-Object {
            "o $($_.Role) está $($_.Doing) desde $($_.Since)" + $(if ($_.By) { " (chamado pelo $($_.By)$(if ($_.ByStart) { ", que começou às $($_.ByStart)" }))" } else { '' }) + "; última ação às $($_.At)"
        }) -join '; '
        $parts += $(if ($g.Name) { "$(& $lab $g.Name), $(Get-PlainStage $(if ($marks.ContainsKey($g.Name)) { $marks[$g.Name] } else { '' })): $who" } else { "fora das partes do sprint: $who" })
    }
    return ($parts -join ' · ') + '.'
}

# As passagens a ✅ no Registro de transições, na ordem do arquivo (para "a última pronta foi …" e "as mais recentes").
function Get-PlainDoneLog([string]$SprintDir) {
    $chart = Get-RecordPath $SprintDir; if (-not (Test-Path -LiteralPath $chart)) { return @() }   # v3.60.0: consumption.md ou kanban.md
    $reg = Get-Section (Read-Text $chart) '^##\s+Registro de transi'; if (-not $reg) { return @() }
    $t = @(Get-Tables $reg)[0]; if (-not $t) { return @() }
    $out = @()
    foreach ($r in $t.Rows) {
        if ((Get-Cell $r 1) -notmatch [regex]::Escape($script:PlainDone) + '\s*$') { continue }
        $id = ([regex]::Match((Get-Cell $r 0), $script:PlainIdRe)).Value; if (-not $id) { continue }
        $ds = ([regex]::Match((Get-Cell $r 2), '\d{4}-\d{2}-\d{2}( \d{2}:\d{2})?')).Value
        $out += [pscustomobject]@{ Id = $id; When = $ds }
    }
    return $out
}
function Get-PlainLastDone([string]$SprintDir) { $l = @(Get-PlainDoneLog $SprintDir); if ($l.Count) { return $l[-1] }; return $null }
function Format-PlainWhen([string]$When) {
    try { $d = [datetime]::ParseExact($When, [string[]]@('yyyy-MM-dd HH:mm', 'yyyy-MM-dd'), $null, 'None') } catch { return $When }
    if ($When.Length -le 10) { return "em $($d.ToString('dd/MM'))" }
    if ($d.Date -eq (Get-Date).Date) { return "às $($d.ToString('HH:mm'))" }
    return "em $($d.ToString('dd/MM')) às $($d.ToString('HH:mm'))"
}

# v3.60.0: prazo em palavras simples. Tempo de relógio: minutos, horas ou dias; data como "18/11 às 14:00".
$script:PlainFarol = @{ 'no prazo' = '🟢 No prazo'; 'atrasado' = '🔴 Atrasado'; 'adiantado' = '🔵 Adiantado'; 'sem ritmo' = '⚪ Ainda sem ritmo medido'; 'sem prazo' = '⚪ Sem prazo definido'; 'pronto' = '✅ Tudo pronto' }
function Format-PlainHours($H) {
    if ($null -eq $H) { return '' }
    $pt = [Globalization.CultureInfo]::GetCultureInfo('pt-BR')
    if ($H -lt 1) { return "~$([Math]::Max(1, [int][Math]::Round($H * 60))) min" }
    if ($H -lt 10) { return "~$(([Math]::Round($H, 1)).ToString('0.#', $pt)) h" }
    if ($H -lt 48) { return "~$([int][Math]::Round($H)) h" }
    return "~$(([Math]::Round($H / 24, 1)).ToString('0.#', $pt)) dias"
}
function Format-PlainDate($D) { if ($null -eq $D) { return '' }; return "$($D.ToString('dd/MM')) às $($D.ToString('HH:mm'))" }
# De onde veio o prazo, para quem lê saber se é data combinada ou conta da estimativa.
function Format-PlainDeadline($Sc) {
    if (-not $Sc.End) { return '' }
    $pt = [Globalization.CultureInfo]::GetCultureInfo('pt-BR')
    # Prazo à meia-noite = o fim do dia anterior ("10/09 (fim do dia)", não "11/09 às 00:00").
    $when = if ($Sc.End.TimeOfDay.TotalMinutes -eq 0) { "$($Sc.End.AddDays(-1).ToString('dd/MM')) (fim do dia)" } else { Format-PlainDate $Sc.End }
    switch ($Sc.EndSource) {
        'janela' { return "prazo $when, o fim do sprint" }
        'duração' { return "prazo $when, pela duração do sprint" }
        default { return "prazo $when, pela estimativa ($($Sc.Planned.ToString('0.##', $pt)) $($Sc.Unit) desde a abertura em $($Sc.Start.ToString('dd/MM')))" }
    }
}
# A linha "Prazo" do Resumo e do /team-status: o farol, a previsão de término e de onde vem o prazo.
# v3.67.2 (note.md item 31 b): $Phases (Get-SprintPhases) — com as partes prontas, "Tudo pronto" só com a revisão final, a
# atualização dos documentos e a apresentação feitas; antes, diz o que falta (no garden S7, "Tudo pronto" antes de 6 rodadas).
function Get-PlainDeadlineLine($Sc, $Phases = $null) {
    if (-not $Sc) { return $null }
    $f = $script:PlainFarol[$Sc.State]
    $phOpen = @($Phases | Where-Object { $_ -and $_.State -ne 'done' })
    switch ($Sc.State) {
        'pronto' { if ($phOpen.Count) { return "$([char]::ConvertFromUtf32(0x1F7E8)) Partes prontas — falta $(($phOpen | ForEach-Object { $_.Name }) -join '; ')." }; return $f }
        'sem ritmo' { return "$f — nenhuma parte pronta ainda para medir o ritmo; $(Format-PlainDeadline $Sc)." }
        'sem prazo' { return "$f — $(if ($Sc.Projected) { "previsão de término $(Format-PlainDate $Sc.Projected)" } else { 'sem ritmo medido ainda' }). Para ter o farol, ponha a data de fim na Janela (Linha de base) ou a duração do sprint no README." }
        default {
            $p = if ($Sc.Projected) { "previsão de término $(Format-PlainDate $Sc.Projected) (faltam $(Format-PlainHours (($Sc.Projected - $Sc.Now).TotalHours)) de relógio)" } else { 'nenhuma parte pronta ainda' }
            return "$f — $p; $(Format-PlainDeadline $Sc)."
        }
    }
}

# O resumo do sprint para quem acompanha (v3.59.0): uma lista de @{ K = rótulo; V = frase }, na ordem de leitura.
# -Live: estado de agora (run pausado, limite de conta, pergunta aberta) — o /team-status calcula na leitura; o kanban.md
# é gravado a cada transição e rodada, e o "agora mesmo" fica com o "## Agora" e o /team-status.
# v3.78.0 -Board: o Resumo do kanban.md — a última pronta vai no Andamento, sem "Em andamento" (quem trabalha e em quê é a linha
# "Agora", que o hook grava a cada ação; o kanban.ps1 a mantém), e o Parado diz quem destrava e desde quando.
function Get-PlainSummary([string]$Root, [string]$Sprint, [switch]$Live, [switch]$Objective, [switch]$Board) {
    $tp = Join-Path $Root '.team-project'; $S = Join-Path $tp "sprints/$Sprint"
    $tasks = @(); if (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md')) { $tasks = @(Get-SprintTasks $S) }
    $names = Get-PlainNames $Root $Sprint
    $lab = { param($id) Get-PlainLabel $names $id }
    $closed = Test-Path -LiteralPath (Join-Path $S 'retrospective.md')
    $o = @()
    if ($Objective -and $tasks.Count) {
        $bt = Read-Text (Join-Path $S 'sprint-backlog.md')
        $om = [regex]::Match($bt, '(?m)^\|\s*\*\*Objetivo do sprint\*\*\s*\|\s*([^|\r\n]+)\|')
        if ($om.Success) { $o += @{ K = 'Objetivo'; V = (Get-PlainClean $om.Groups[1].Value 200) } }
    }
    $done = @($tasks | Where-Object { $_.Mark -eq $script:PlainDone })
    $estT = [double](@($tasks | Where-Object { $null -ne $_.Est } | ForEach-Object { $_.Est }) | Measure-Object -Sum).Sum
    $estD = [double](@($done | Where-Object { $null -ne $_.Est } | ForEach-Object { $_.Est }) | Measure-Object -Sum).Sum
    $pct = if ($estT -gt 0) { " (cerca de $([int][Math]::Round(100 * $estD / $estT))% do trabalho estimado)" } else { '' }
    $ldB = if ($Board -and $done.Count) { Get-PlainLastDone $S } else { $null }
    $o += @{ K = 'Andamento'; V = "$($done.Count) de $($tasks.Count) partes prontas$pct$(if ($closed) { ' — sprint encerrado' })$(if ($ldB) { "; a última pronta foi $(& $lab $ldB.Id) $(Format-PlainWhen $ldB.When)" })" }
    # v3.60.0: o farol do prazo, logo depois do andamento.
    # v3.67.2: as etapas depois das Tasks (revisão final, documentos, apresentação) contam no Prazo, no Em andamento e no A seguir.
    $phases = @(Get-SprintPhases $S); $phOpen = @($phases | Where-Object { $_.State -ne 'done' })
    if (-not $closed -and $tasks.Count) { $dl = Get-PlainDeadlineLine (Get-SprintSchedule $Root $S) $phases; if ($dl) { $o += @{ K = 'Prazo'; V = $dl } } }
    $moving = @($tasks | Where-Object { $_.Mark -eq $script:PlainBuild -or $_.Mark -eq $script:PlainQA })
    $open = @($tasks | Where-Object { $_.Mark -ne $script:PlainDone })
    if ($Board -and $open.Count) { $o += @{ K = 'Agora'; V = 'ninguém do time está trabalhando neste momento.' } }   # o kanban.ps1 mantém a linha do hook
    elseif ($moving.Count) { $o += @{ K = 'Em andamento'; V = (($moving | ForEach-Object { "$(& $lab $_.Id) — $(Get-PlainStage $_.Mark)" }) -join '; ') } }
    elseif ($tasks.Count -and -not $open.Count) {
        $phNow = @($phOpen | Where-Object { $_.State -eq 'doing' }) + @($phOpen) | Select-Object -First 1
        $o += @{ K = 'Em andamento'; V = $(if ($closed -or -not $phNow) { 'todas as partes estão prontas.' } else { "todas as partes estão prontas; agora, $($phNow.Name)$(if ($phNow.Detail) { " — $($phNow.Detail)" })." }) }
    }
    else {
        $ld = Get-PlainLastDone $S
        $o += @{ K = 'Em andamento'; V = 'nenhuma parte em construção neste momento' + $(if ($ld) { "; a última pronta foi $(& $lab $ld.Id) $(Format-PlainWhen $ld.When)." } else { '.' }) }
    }
    $red = @($tasks | Where-Object { $_.Mark -eq $script:PlainRed })
    if ($red.Count -and $Board) {
        $bi = Get-PlainBlockInfo $S
        $txt = @($red | Select-Object -First 3 | ForEach-Object {
            $b = if ($bi.ContainsKey($_.Id)) { $bi[$_.Id] } else { $null }
            "$(& $lab $_.Id) — $(Get-PlainBlockReason $b)" + $(if ($b -and $b.Who) { "; quem destrava: $($b.Who)" } else { '' }) + $(if ($b -and $b.Since) { ", desde $($b.Since.ToString('dd/MM'))" } else { '' }) })
        $o += @{ K = "Parado ($($red.Count))"; V = ($txt -join ' · ') + $(if ($red.Count -gt 3) { " · e mais $($red.Count - 3) no quadro" } else { '' }) }
    }
    elseif ($red.Count) {
        $bl = Get-BlockLines $S
        $txt = @($red | Select-Object -First 3 | ForEach-Object { $why = if ($bl.ContainsKey($_.Id)) { Get-PlainReason ([string]@($bl[$_.Id])[-1]) } else { 'parada; o motivo técnico está no fim do quadro (Bloqueios)' }; "$(& $lab $_.Id) — $why" })
        $o += @{ K = 'Parado'; V = ($txt -join '; ') + $(if ($red.Count -gt 3) { "; e mais $($red.Count - 3)" } else { '' }) }
    }
    $need = @()
    if ($Live -and -not $closed) {
        $lim = Join-Path $tp '.usage-limit'
        if (Test-Path -LiteralPath $lim) { $lj = $null; try { $lj = Read-Text $lim | ConvertFrom-Json } catch { }; $need += "nada por enquanto: o limite de uso da conta foi atingido$(if ($lj -and $lj.reset) { " e volta $([string]$lj.reset)" }); depois, digite /sm sprint run" }
        elseif ($open.Count -and -not (Test-Path -LiteralPath (Join-Path $tp '.active-run'))) { $need += 'o sprint está pausado — para continuar, digite /sm sprint run' }
    }
    if (-not $closed -and (Test-Path -LiteralPath (Join-Path $tp '.ask-route'))) { $need += 'responder a pergunta aberta na conversa do sprint' }
    $rdm = Join-Path $tp 'README.md'
    $pend = @(if (Test-Path -LiteralPath $rdm) { Get-PlainPending (Read-Text $rdm) })   # @() fora: uma pendência só não tem .Count no 5.1
    if ($pend.Count) { $need += "$($pend.Count) $(if ($pend.Count -eq 1) { 'decisão' } else { 'decisões' }) na lista de pendências (README §7$(if ($Board) { ', listadas em Controle › Decisões pendentes do stakeholder' }))$(if ($Board) { ', de qualquer sprint' }); a mais recente: `"$(Get-PlainClean $pend[0].Text 90)`"" }
    $o += @{ K = 'Precisa de você'; V = $(if ($need.Count) { $need -join '; ' } else { 'nada agora.' }) }
    # v3.66.0 (item F): o que o time decidiu sozinho e o que subiu, pelo registro do sprint (team-decisions.jsonl).
    $tdl = Get-TeamDecisionsLine (Join-Path $S 'team-decisions.jsonl')
    if ($tdl) { $o += @{ K = 'Decisões do time'; V = $tdl } }
    if (-not $closed) {
        $nextT = @($open | Where-Object { $_.Mark -eq $script:PlainPlan -or $_.Mark -eq $script:PlainTodo -or -not $_.Mark } | Select-Object -First 2)
        if ($nextT.Count) { $o += @{ K = 'A seguir'; V = (($nextT | ForEach-Object { & $lab $_.Id }) -join '; depois, ') } }
        elseif ($tasks.Count -and -not $open.Count -and $phOpen.Count) { $o += @{ K = 'A seguir'; V = (($phOpen | ForEach-Object { $_.Name }) -join '; depois, ') + '.' } }
    }
    return $o
}
