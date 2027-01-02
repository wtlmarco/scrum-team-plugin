# Orquestração do sprint run guiada por script (v3.51, B1 · B2 · C2). A sessão principal não decide o próximo passo
# relendo o roteiro: pergunta a este script, que lê o quadro e o disco e devolve a PRÓXIMA AÇÃO pronta — o papel, o modelo,
# o prompt curto com os caminhos e o comando de volta. No piloto, a sessão principal foi 35 % do custo, a 274 mil tokens
# de contexto por chamada; no protótipo do benchmark com a orquestração em script, o coordenador custou 6 %.
# Uso (raiz do projeto): powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/run.ps1" <next|start|done|handoff|allow> [-Task T-041] [-Result ok|gap|env|teto] [-Block k] [-Commands "a;b"] [-Deny "c"] [-By quem]
#   wait      (v3.57.0) sonda SÓ DE LEITURA da espera registrada pelo next: terminou (0) · vivo (3) · POSSÍVEL TRAVAMENTO (5) — é o que o watcher roda
#             v3.57.1: -For <s> confere a cada -Every <s> (padrão 30) até terminar, travar ou passar de -For; a espera fica DENTRO
#             do script (o laço com Start-Sleep no comando do agente era negado pela G14 — 5 de 5 disparos no sprint 5 do garden)
#   next      a próxima ação do sprint corrente (preparo → construção → validação → consolidação → Review)
#   start     dispara a construção da Task: escopo e marcador (dispatch.ps1), cartão de passagem e o prompt do dev
#   done      o dev voltou: ok → close.ps1 -Apply (fecha pela evidência do dev) · gap → rota ao Arquiteto · env → reparo
#             · teto → a G23 parou o dev no teto de contexto: instância nova pelo ponto de retomada (v3.53.1)
#   handoff   (re)gera o cartão de passagem da Task: sprints/<n>/handoff/<T-ID>.md, até ~2 KB (C2)
#   prove     (v3.60.1) aplica "provar por teste" na Task (-Task, -Because, -By): cenários de tela → (teste) no plano e no quadro,
#             **Prova no aparelho pendente:** no plano, a Task na lista da validação (sprints/<n>/device-pending.md), 🔴 → 🟨.
#             Roda sozinho com guards.json → run.deviceProofFallback "teste" (política); sem ela, depois da decisão do stakeholder.
#   pause     (v3.60.1) pausa o run a pedido do stakeholder (-Because): apaga .active-run e .ask-route e registra no run-log; o
#             mesmo /sm sprint run retoma. Antes era apagar o .active-run à mão (negado pelo classificador no garden, 15/11).
#   revert-docs (v3.67.0) -Story H-<nnn>: a História rejeitada na Review desfaz o SDD que a Task do SDD (Trilha sdd) aplicou
#             na consolidação — despacha o Arquiteto e o PO pelas linhas da Task e versiona a reversão (uma ação por chamada).
#   allow     (v3.55.0, F2) grava a decisão do formulário único dos comandos dos planos: -Commands = prefixos liberados (vão para guards.json →
#             runCommands, resto do arquivo intacto), -Deny = negados (a Task volta ao Arquiteto), -By = quem autorizou (run-log.md). O next/start
#             param uma vez com os comandos de '### Comandos da Task' que a G14 ainda não libera, de todos os planos da História.
# Ordem do sprint (sprint-run.md): 1 preparo da construção por História (QA escreve os .scn; o Arquiteto planeja as Tasks
# da História numa instância; v3.53.3: uma História por vez, a próxima a construir) · 2 construção, Task a Task (o dev constrói, verifica, roda os cenários e corrige; o close
# fecha pela evidência) · 3 validação do sprint (o operator mede: quality + todos os cenários; o QA julga e escreve
# validation.md) · 4 achados voltam ao dev (dúvida → Arquiteto) · 5 consolidação dos documentos vivos (Arquiteto, uma vez)
# · 6 formulário de autorização da Review. Exit 0 · 2 = erro de uso · 3 = nada a fazer (fila vazia ou bloqueada).
# v3.52.2: a construção de cada Task é do executor de Task (team:task-runner) — o next o dispara; start e done são dele.
# O next também lê .interrupted (retomada após queda), mede a sessão (SESSÃO:) e abre a correção do portão como Q-S<n>.
# v3.53: Task com ficha no architect/breakdown/S<n>.md é planejada por um Arquiteto só dela, a partir do recorte da ficha
# (sprints/<n>/handoff/<T-ID>-ficha.md); sem ficha, o Arquiteto escreve as fichas antes (v3.67.11) e, só se voltar sem
# elas, a História segue numa instância. v3.60.0: o recorte traz os trechos que
# a ficha aponta (faixas de linhas e seções, com o número da linha) e o guia de escrita gerado do template — o Arquiteto lê
# um arquivo e escreve, em vez de explorar; faixa fora do arquivo se corrige antes, como o caminho que não existe.
# v3.53.4: com guards.json → "run": { "planner": "external", "tasks": [] }, o plano da Task com ficha sai do Claude — o
# next monta o pacote da História em sprints/<n>/pack/out/, o stakeholder o leva a um assistente de fora e devolve os
# planos em pack/in/; o next seguinte confere cada um (plan.ps1) antes de aceitar. O 🔺 GAP de plano dela também vai
# num pacote (done -Result gap). Funções em external-plan.ps1.
# v3.58.3: toda saída que manda levar a decisão ao stakeholder grava .team-project/.ask-route (Set-AskRoute, lib.ps1) — a G24
# só deixa a sessão do run abrir formulário com ela; o start e o "construir" do next a apagam. POSSÍVEL TRAVAMENTO: a primeira
# vez da Task é encerrada e retomada sem formulário (Write-StallAction).

param(
    [Parameter(Position = 0, Mandatory = $true)][ValidateSet('next', 'start', 'done', 'handoff', 'allow', 'wait', 'prove', 'pause', 'revert-docs', 'leftover')][string]$Action,
    [string]$Task = '',
    [string]$Story = '',      # v3.67.0 · revert-docs: a História rejeitada na Review cujo SDD (Task do SDD) é desfeito
    [ValidateSet('', 'ok', 'gap', 'env', 'teto')][string]$Result = '',
    [string]$Block = '',
    [string]$Commands = '',   # v3.55.0 (F2) · allow: prefixos liberados, separados por ;
    [string]$Deny = '',       # v3.55.0 (F2) · allow: prefixos negados (a Task volta ao Arquiteto)
    [string]$Ran = '',        # v3.81.5 · allow: a instalação aprovada no ③ que a sessão já rodou (só registra)
    [string]$By = 'stakeholder',
    [int]$For = 0,            # v3.57.1 · wait: segundos de espera com conferência dentro do script (0 = uma conferência só)
    [int]$Every = 30,         # v3.57.1 · wait: intervalo entre as conferências
    [ValidateSet('', 'aparência', 'aparencia', 'desenho', 'produto', 'processo', 'ambiente')][string]$Nature = '',   # v3.57.1 · done -Result gap: a natureza que o executor lê no GAP sem **Natureza:**
    [ValidateSet('', 'appearance', 'design', 'scenario', 'screen', 'requirement', 'process', 'environment')][string]$Cause = '',   # v3.63.0 · done -Result gap: a causa (o -Nature segue aceito com os nomes antigos)
    [string]$Because = '',        # v3.60.1 · prove: o motivo (vai ao plano, ao device-pending.md e ao run-log) · pause: o motivo da pausa
    [string]$Owner = '',          # v3.79.0 · leftover: o dono da sobra na área da Task (T-ID ou chore)
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot '..\..\hooks\common.ps1')
$script:PreToolAsLibrary = $true; . (Join-Path $PSScriptRoot '..\..\hooks\pre-tool.ps1')   # v3.78.1: a leitura da G14 para os comandos do plano
. (Join-Path $PSScriptRoot 'external-plan.ps1')
. (Join-Path $PSScriptRoot 'gate.ps1')   # v3.63.0: o passo do portão do QA
. (Join-Path $PSScriptRoot 'quality-phases.ps1')   # v3.69.1: as medidas no recorte da ficha (o gate.ps1 já carrega o quality-lib.ps1)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$utf8 = New-Object System.Text.UTF8Encoding($false)
$todoMk = [char]::ConvertFromUtf32(0x2B1C); $redMk = [char]::ConvertFromUtf32(0x1F534)
$plugin = '${CLAUDE_PLUGIN_ROOT}/scripts/checks'

function Out([string]$s) {
    # v3.70.0 (porta única, R-A): com a rota retida no degrau 1 (Set-AskRoute), a linha passa pelo Convert-RunOutLine (lib.ps1),
    # que troca o formulário pelo disparo do Arquiteto e põe o resto como contexto para ele.
    foreach ($l in @(Convert-RunOutLine $s $script:LastAction)) {
        if ($l.StartsWith('PRÓXIMA AÇÃO:')) { $script:LastAction = $l.Substring(13).Trim() }; [Console]::Out.WriteLine($l)
    }
}
$script:InNext = $false; $script:LastAction = ''; $script:RunLogRows = @()

# v3.59.0 (pedido do stakeholder, 14/11/2026: frases simples e diretas, sem termo técnico): cada PRÓXIMA AÇÃO do next vem
# com a linha PARA O STAKEHOLDER: — o que está acontecendo, em palavras de negócio, com o nome da parte (plain.ps1) e o
# código no fim. É ela, copiada, a fala da sessão ao stakeholder no fim do turno (sprint-run.md §Fala ao stakeholder); o
# resto do que o next imprime é instrução para a sessão. A primeira linha do next traz também o que ficou pronto ou parou
# desde o next anterior (Get-RunNews), uma vez cada.
$script:RunNames = $null; $script:RunNews = ''
function Get-RunLabel([string]$Id) { if ($null -eq $script:RunNames) { $script:RunNames = Get-PlainNames $Root $n }; return (Get-PlainLabel $script:RunNames $Id) }
function Get-RunStory([string]$Story) {
    if ($Story -eq $script:GateStory) { return 'os ajustes pedidos na revisão final' }
    if (Test-NoStoryGroup $Story) { return 'os itens sem História do sprint' }   # v3.67.2
    $t0 = @($tasks | Where-Object { $_.Story -eq $Story }) | Select-Object -First 1
    if (-not $t0) { return $Story }
    if ($null -eq $script:RunNames) { $script:RunNames = Get-PlainNames $Root $n }
    $nm = if ($script:RunNames.ContainsKey($t0.Id)) { $script:RunNames[$t0.Id] -replace ' — parte \d+ de \d+$', '' } else { '' }
    if ($nm -and $nm -ne $t0.Id) { return "$nm ($Story)" }
    return $Story
}
function Write-ReviewUnderway($Rv, $Sprint) {
    $ocU = Get-PluginOccurrenceNote $Root $S $Sprint; if ($ocU) { Out "  ocorrência de plugin (na Review, junto das decisões por História; adiada, no close): $ocU" }   # v3.81.5
    # v3.81.4: a rota da autorização já respondida sai (o quadro dizia "responder a pergunta aberta"); a de um aceite, não.
    $arV = Get-Marker $Root '.ask-route'
    if ($null -ne $arV -and [string]$arV.rota -eq 'review') { Set-AskRoute $Root '' -Because 'a Review já foi autorizada' }
    $arF = Get-Marker $Root '.active-run'
    if ($null -ne $arF -and [string]$arF.trilha -eq 'sprint') { Remove-Item -LiteralPath (Join-Path $Root '.team-project/.active-run') -Force -ErrorAction SilentlyContinue; Out 'run: fim da fila — run ativo encerrado pelo next (.active-run apagado)' }
    $noAsk = 'Não peça a autorização de novo e não abra formulário nesta sessão.'
    switch ($Rv.State) {
        'authorized' {
            Out "PRÓXIMA AÇÃO: fim da fila — a Review do sprint $Sprint já está autorizada (pendência $($Rv.Pending) da §7). $noAsk Siga com /clear e /sm sprint review."
            Say 'Você já autorizou a apresentação do que foi feito (Review). Para começar: digite /clear e depois /sm sprint review.'
        }
        { $_ -in 'postponed', 'decided' } {
            $what = if ($_ -eq 'postponed') { 'foi adiada para o sprint seguinte' } else { 'já tem a decisão de todas as Histórias' }
            Out "PRÓXIMA AÇÃO: fim da fila — a Review do sprint $Sprint $what. $noAsk Siga com /clear e /sm sprint close."
            Say "A apresentação do que foi feito (Review) $(if ($_ -eq 'postponed') { 'foi adiada para o próximo sprint' } else { 'terminou, com todas as suas decisões' }). Para fechar o sprint: digite /clear e depois /sm sprint close."
        }
        default {
            $und = @($Rv.Undecided)
            Out "PRÓXIMA AÇÃO: fim da fila — a Review do sprint $Sprint já começou (sprints/$Sprint/review.md). $noAsk Siga com /clear e /sm sprint review."
            if ($und.Count) { Out "  falta a decisão do stakeholder: $(($und | ForEach-Object { $_.Id }) -join ', ') — uma História por vez: impasse.ps1 raise, formulário, impasse.ps1 close, e só então a próxima (o raise de um aceite já aberto regrava a rota dele)" }
            if (@($Rv.Unwritten).Count) { Out "  decidida e ainda sem a decisão no review.md: $(@($Rv.Unwritten) -join ', ') — o SM grava a coluna Decisão pelo registro (team-decisions.jsonl), sem perguntar" }
            $names = ($und | ForEach-Object { if ($_.Title) { "$($_.Title) ($($_.Id))" } else { $_.Id } }) -join '; '
            Say "A apresentação do que foi feito (Review) já começou.$(if ($und.Count) { " Falta a sua decisão sobre: $names." }) Para continuar: digite /clear e depois /sm sprint review."
        }
    }
}
function Say([string]$Text) {
    # v3.70.0 (porta única): a rota retida no degrau 1 não pede nada ao stakeholder — a fala diz que o time está resolvendo; o
    # texto original fica na .ask-route (plain) para o formulário, se o degrau 1 concluir que só ele pode fazer o que resta.
    $heldSay = Get-HeldSayText
    if ($heldSay -and $script:NextLoopHeld -and $script:NextLoopHeld.Level -lt 3) {
        Out "PARA O STAKEHOLDER: $($script:RunNews)$heldSay"; $script:RunNews = ''   # v3.70.1 (R-B): o laço fica no time, sem formulário
        return
    }
    if ($heldSay) {
        if (-not $script:AskRouteHeld.Shown) { Out '' }   # a rota retida sem linha antes: o disparo do Arquiteto sai aqui
        if ($script:AskRouteNew) { Add-AskRoutePlain $Text }
        Out "PARA O STAKEHOLDER: $($script:RunNews)$heldSay"; $script:RunNews = ''
        Out "  $(Get-AskFormLine)"
        return
    }
    Out "PARA O STAKEHOLDER: $($script:RunNews)$Text"; $script:RunNews = ''
    # v3.65.11: a rota ao stakeholder desta chamada leva este texto — o formulário parte dele (stakeholder-question.md).
    # v3.68.1: e grava a pendência na §7 (R34) — a linha do formulário já traz o prefixo e o formato que a G3 confere.
    if ($script:AskRouteNew) { Add-AskRoutePlain $Text; Out "  $(Get-AskFormLine)" }
}
# O que passou a ✅ ou a 🔴 no Registro de transições desde o next anterior (.team-project/.stakeholder-seen guarda quantas
# linhas já foram ditas). Na primeira vez, só marca — não despeja o sprint inteiro.
function Get-RunNews {
    $seenF = Join-Path $tp '.stakeholder-seen'
    $chart = Get-RecordPath $S; if (-not (Test-Path -LiteralPath $chart)) { return '' }   # v3.60.0: consumption.md ou kanban.md
    $reg = Get-Section (Read-Text $chart) '^##\s+Registro de transi'; if (-not $reg) { return '' }
    $t = @(Get-Tables $reg)[0]; if (-not $t) { return '' }
    $rows = @($t.Rows); $seen = -1
    if (Test-Path -LiteralPath $seenF) { try { $seen = [int]([System.IO.File]::ReadAllText($seenF, $utf8).Trim()) } catch { $seen = -1 } }
    try { [System.IO.File]::WriteAllText($seenF, "$($rows.Count)", $utf8) } catch { }
    if ($seen -lt 0 -or $seen -ge $rows.Count) { return '' }
    $ok = @(); $stop = @(); $blk = $null
    foreach ($r in $rows[$seen..($rows.Count - 1)]) {
        $id = ([regex]::Match((Get-Cell $r 0), $script:TaskIdRe)).Value; if (-not $id) { continue }
        $to = ((Get-Cell $r 1) -split '→')[-1].Trim()
        if ($to.Contains($E.Done)) { $ok += (Get-RunLabel $id) }
        elseif ($to.Contains($redMk)) { if ($null -eq $blk) { $blk = Get-BlockLines $S }; $stop += "$(Get-RunLabel $id) — $(if ($blk.ContainsKey($id)) { Get-PlainReason ([string]@($blk[$id])[-1]) } else { 'parada' })" }
    }
    $txt = ''
    if ($ok.Count) { $txt += "Pronto: $(@($ok | Select-Object -Unique) -join '; '). " }
    if ($stop.Count) { $txt += "Parou: $(@($stop | Select-Object -Unique) -join '; '). " }
    return $txt
}

# A linha que o next imprime quando manda esperar (protocolo de espera, regra 6): a conferência por tempo é do watcher.
# O disparo NÃO cita ID de Task (o registro de agentes lê ID na descrição e no prompt e trataria o watcher como agente da Task).
# v3.57.1: o papel se chamava "vigia" (team:vigia); renomeado para o padrão em inglês dos outros agentes.
# v3.66.2 (garden S7, T-100, 24/11 08:01): o watcher voltava "vivo" a cada 10 min, e cada volta acordava a sessão, que relê o
# contexto inteiro (no sprint 6, ~US$ 3,60 de sessão contra US$ 0,24 do watcher). Numa dessas voltas a sessão encerrou o turno
# sem redisparar ninguém e o sprint parou. Agora o watcher é PACIENTE: confere até a espera mudar (terminou ou travado), com
# teto de run.watcherMaxMinutes (guards.json, padrão 60); a linha diz quem avisa, e a G20 barra o fim de turno sem agente
# desta sessão em voo. $Who: o agente cujo fim também reabre a sessão ('' = só o watcher).
function Get-WatcherLine([string]$Who = '') {
    $q = if ($Who) { "  quem avisa: $Who — e o watcher, que confere o comando que ele espera" } else { '  quem avisa: o watcher — nenhum agente acompanha esta espera; sem o watcher em voo, a G20 barra o fim do turno' }
    return "$q`n  conferência por tempo (protocolo de espera): dispare o watcher — Agent(subagent_type 'team:watcher', model 'haiku', description 'Watcher da espera', prompt 'Rode a sonda do seu roteiro e devolva a linha.'), sem ID de Task — e encerre o turno. Ele confere até a espera mudar (terminou ou travado), por até $(Get-WatcherMaxMinutes) min, e o aviso dele reabre a sessão: 'terminou', 'travado' ou 'teto do watcher' = run.ps1 next. Se o agente acima voltar antes, encerre o watcher (TaskStop) e rode run.ps1 next."
}
function Get-WatcherMaxMinutes {
    $m = 60
    $gj = Join-Path $Root '.team-project/guards.json'
    if (Test-Path -LiteralPath $gj) { try { $g = Read-Text $gj | ConvertFrom-Json; if ($g.PSObject.Properties['run'] -and $g.run -and $g.run.PSObject.Properties['watcherMaxMinutes'] -and [int]$g.run.watcherMaxMinutes -gt 0) { $m = [int]$g.run.watcherMaxMinutes } } catch { } }
    return $m
}
# v3.66.2: há quanto tempo o watcher mais recente da sessão foi disparado (minutos; -1 sem watcher no registro). É o que a
# sonda usa para o teto — ela segue só de leitura: o 'desde' é o do disparo, gravado pela PreToolUse.
function Get-WatcherAgeMinutes {
    $w = @(Get-ActiveAgents $Root | Where-Object { ([string]$_.type -replace '^.*:', '') -eq 'watcher' } | Sort-Object { [string]$_.desde } -Descending) | Select-Object -First 1
    if (-not $w) { return -1 }
    try { return ((Get-Date) - [datetime]::ParseExact([string]$w.desde, 'yyyy-MM-dd HH:mm:ss', $null)).TotalMinutes } catch { return -1 }
}
# v3.66.2: a limpeza do registro de agentes sem sinal (v3.63.0) roda sem comando da Task vivo — e também com o verify em
# processo próprio, que não depende de agente nenhum (v3.62.2). Na T-100 do garden (24/11), o verify desacoplado vivo
# impedia a limpeza, e o dev interrompido às 07:53 ficou no registro.
function Test-StaleSweep([string]$Id) {
    $w = Get-TaskWait $Root $Id
    return [bool](-not $w -or ($w.PSObject.Properties['Detached'] -and $w.Detached))
}

# wait (v3.57.0, protocolo de espera regras 1 e 6): a sonda do WATCHER (agents/watcher.md), SÓ DE LEITURA — não grava o
# .next-verdict, não dispara nada, não decide. Usa a espera que o último next registrou (.next-verdict) e as mesmas funções
# dele (Get-LiveAgents, Get-TaskWait). Exit 0 = terminou (nada em espera; a sessão roda o next) · 3 = vivo · 5 = POSSÍVEL
# TRAVAMENTO (10 min ou mais sem CPU, processo filho nem arquivo novo; quem decide é o next — v3.58.3: na primeira vez da
# Task, encerrar e retomar sem formulário; na segunda, o formulário ao stakeholder).
# v3.57.1: com -For, a espera é DESTE script (Start-Sleep aqui dentro não passa pela G14, que lê o texto do comando): confere,
# dorme -Every, confere de novo, e para no primeiro "terminou" ou "travado" ou quando a próxima espera passaria de -For.
# v3.62.2 (garden, Q-S6d): agente vivo SÓ por ter encerrado o turno com "ESPERANDO <comando>" não espera nada quando nenhum
# comando da Task roda — ou quando o que roda é o verify em processo próprio, que não o acorda: o Claude Code encerrou o
# comando dele com o turno e o aviso não vem. Esse agente sai da lista; o resto do registro fica como está.
function Select-LiveAgents($Agents, [string]$Id) {
    $list = @($Agents)
    if (-not $list.Count) { return @() }
    $w = Get-TaskWait $Root $Id
    if ($w -and -not ($w.PSObject.Properties['Detached'] -and $w.Detached)) { return $list }
    return @($list | Where-Object { -not (Test-AgentOnlyWaiting $Root $_) })
}
# v3.67.6 (sprint 8 do garden, 30/11 11:48–12:22): o /clear com o Arquiteto dos planos da H-AA em voo, e o next da sessão nova
# mandou escrever os mesmos planos — dois Arquitetos nos mesmos arquivos por 30 min (21,5 mi + 32,4 mi). O next só olhava
# executor e dev vivos da Task; o preparo (cenários do QA, planos e divisão do Arquiteto) não olhava ninguém. Agente do
# preparo = QA ou Arquiteto disparado pela sessão (sem pai: o do executor é GAP de Task em construção), de qualquer sessão,
# com o item do grupo (a História, uma Task dela, o portão S<n>) ou sem item legível na descrição.
function Get-AgentKey($A) { if ([string]$A.agent_id) { return [string]$A.agent_id }; return "$(([string]$A.type) -replace '^.*:', '')@$([string]$A.desde)" }
function Get-PrepLiveAgent([string[]]$Ids) {
    $live = @(Get-LiveAgents $Root '*' | Where-Object {
            (([string]$_.type -replace '^.*:', '') -in 'architect', 'quality-assurance') -and
            -not ($_.PSObject.Properties['parent'] -and [string]$_.parent) -and
            (-not [string]$_.work -or $Ids -contains [string]$_.work) })
    if (-not $live.Count) { return $null }
    return @($live | Sort-Object { [string]$_.at } -Descending)[0]
}
function Get-AgentWaitText($A) {
    return "$(([string]$A.type) -replace '^.*:', '') vivo — $([string]$A.description) (última ação $(if ($A.last) { $A.last } else { 'disparado' }) há $([int]((Get-AgentIdleHours $A) * 60)) min$(if ($A.host_pid) { ", processo $($A.host_pid)" }))"
}
# Com agente do preparo vivo: a PRÓXIMA AÇÃO é esperar (exit 3), com o watcher; a sonda (wait) segue o agente pela chave.
function Assert-NoPrepAgent([string[]]$Ids, [string]$What, [string]$Story) {
    $a = Get-PrepLiveAgent $Ids
    if (-not $a) { return }
    $agTxt = Get-AgentWaitText $a
    Out "PRÓXIMA AÇÃO: esperar — $What já está com o $agTxt. Não dispare outro QA nem Arquiteto: seriam duas instâncias escrevendo os mesmos arquivos. Dispare o watcher (abaixo) e encerre o turno; a volta do agente (se é desta sessão) ou o aviso do watcher reabre a sessão. Se a sessão dele foi fechada, o registro deixa de valer depois de 20 min sem sinal de vida e o next segue."
    Say "Preparando $(Get-RunStory $Story): o time já está trabalhando nisso; esperando terminar."
    Out (Get-WatcherLine "$(([string]$a.type) -replace '^.*:', '') $(Get-AgentKey $a)")
    Set-NextVerdict $Root 'esperar' "agente:$(Get-AgentKey $a)" "agente do preparo: $agTxt"
    exit 3
}
function Get-WaitState {
    $nv = Get-Marker $Root '.next-verdict'
    $tk = if ($nv) { [string]$nv.task } else { '' }
    # v3.67.6: a espera do preparo segue um agente (QA ou Arquiteto), não uma Task.
    if ($tk -like 'agente:*') {
        $key = $tk.Substring(7)
        $a = @(Get-LiveAgents $Root '*' | Where-Object { (Get-AgentKey $_) -eq $key }) | Select-Object -First 1
        if ($a) { return @{ Code = 3; Text = "wait: vivo — $(Get-AgentWaitText $a)" } }
        return @{ Code = 0; Text = "wait: terminou — o agente do preparo ($key) não está mais em voo; a sessão roda run.ps1 next" }
    }
    # v3.65.8: sem Task, o next não registrou espera — se registrou uma AÇÃO ("agir"), a linha diz isso; "terminou" sozinho
    # parecia dizer que a medição acabou (garden S6, 19:30).
    if (-not $tk) {
        if ($nv -and [string]$nv.acao -eq 'agir') { return @{ Code = 0; Text = "wait: terminou — nada em espera: o último next mandou agir ($([string]$nv.motivo)), não esperar; a sessão roda run.ps1 next" } }
        return @{ Code = 0; Text = 'wait: terminou — nenhuma espera registrada pelo next (.next-verdict); a sessão roda run.ps1 next' }
    }
    $liveW0 = @(Get-LiveAgents $Root $tk | Where-Object { ([string]$_.type -replace '^.*:', '') -in 'task-runner', 'developer' })
    $liveW = @(Select-LiveAgents $liveW0 $tk)
    $cmdW = Get-TaskWait $Root $tk
    if (-not $liveW.Count -and -not $cmdW) {
        if ($liveW0.Count) { return @{ Code = 0; Text = "wait: terminou — o agente da $tk encerrou o turno esperando um comando que não roda mais (o Claude Code encerra o comando do agente com o turno; o aviso não vem); a sessão roda run.ps1 next" } }
        return @{ Code = 0; Text = "wait: terminou — a $tk não tem agente nem comando em espera; a sessão roda run.ps1 next" }
    }
    $partes = @(); $sig = $null
    if ($liveW.Count) {
        $a = @($liveW | Sort-Object { [string]$_.at } -Descending)[0]; $idle = (Get-AgentIdleHours $a) * 60
        $partes += "$(([string]$a.type) -replace '^.*:', '') vivo (última ação $(if ($a.last) { $a.last } else { 'disparado' }) há $([int]$idle) min)"
        # v3.57.1 (note.md item 1): o comando do agente que o plugin não mede (build do APK no container) — o sinal que o projeto declarou.
        $sig = Get-ProjectWaitSignal $Root ([string]$a.last) $idle
        if ($sig) { $partes += [string]$sig.Text }
    }
    if ($cmdW) { $partes += [string]$cmdW.Text }
    if ($cmdW -and $cmdW.Pulse.Stalled) { return @{ Code = 5; Text = "wait: POSSÍVEL TRAVAMENTO — $tk · $($partes -join ' · ')" } }
    if (-not $cmdW -and $sig -and $sig.Stalled) { return @{ Code = 5; Text = "wait: POSSÍVEL TRAVAMENTO — $tk · $($partes -join ' · ') (sem ação do agente, sem arquivo novo e sem o alive há 10 min ou mais)" } }
    return @{ Code = 3; Text = "wait: vivo — $tk · $($partes -join ' · ')" }
}
# v3.58.1: a chamada inteira tem de caber no limite da ferramenta de comando (120 s sem `timeout` explícito; passou disso,
# o ambiente a move para segundo plano e a saída pode voltar vazia). -For acima de 90 é cortado para 90: com conferências
# de ~0,5–1 s (Get-CimInstance) e a partida do powershell, a chamada fica abaixo de ~100 s. Exit code É o veredito
# (0 · 3 · 5); a linha é o detalhe — o watcher lê o código quando a saída vem vazia.
# v3.66.2: o watcher paciente chama com -For 540 e o prazo da ferramenta declarado (timeout 570000), abaixo dos 600 s em que o
# Claude Code move a chamada para segundo plano; o teto passou de 90 para 540. Vivo com o watcher disparado há mais de
# run.watcherMaxMinutes: a linha traz "teto do watcher" e a chamada sai (exit 3) — o watcher devolve e o next o redispara.
# v3.67.9 (garden S8, T-120, 01/12): a chamada do watcher, com timeout 570000, foi a segundo plano aos 180 s — as 12 do watcher
# af2216 e as de outros watchers, executores e operators desde 28/11. Cada ida encerrava o turno dele, a SubagentStop o tirava do
# registro e a volta o retomava. O teto passou de 540 para 150 s, com timeout 175000 no roteiro: a chamada termina antes dos 180 s.
$script:waitMaxFor = 150
if ($Action -eq 'wait') {
    if ($For -gt $script:waitMaxFor) { $For = $script:waitMaxFor }
    $every = [Math]::Max(1, $Every)
    $wMax = Get-WatcherMaxMinutes
    $sw = [System.Diagnostics.Stopwatch]::StartNew(); $checks = 0; $teto = $false
    while ($true) {
        $st = Get-WaitState; $checks++
        if ($st.Code -eq 3) { $age = Get-WatcherAgeMinutes; if ($age -ge $wMax) { $teto = $true; break } }
        if ($st.Code -ne 3 -or ($sw.Elapsed.TotalSeconds + $every) -gt $For) { break }
        Start-Sleep -Seconds $every
    }
    $tail = if ($For -gt 0) { " (conferido $checks vez(es) em $([int]$sw.Elapsed.TotalSeconds) s)" } else { '' }
    if ($teto) { $tail += " · teto do watcher ($wMax min): devolva a linha; o next o redispara" }
    Out "$($st.Text)$tail"; [Console]::Out.Flush(); exit $st.Code
}

function Get-Defined([string]$Root) {
    $d = Join-Path $Root '.team-project/quality-assurance/scenarios'
    return @(Get-ChildItem -Path $d -Filter '*.scn' -File -ErrorAction SilentlyContinue | ForEach-Object { [regex]::Matches((Read-Text $_.FullName), '(?m)^\s*scenario\s+(\S+)') } | ForEach-Object { $_.Groups[1].Value })
}
function Get-PlanFull($T, [string]$S) {
    if (-not $T.Plan -or $T.Plan -match '^plan/?$') { return $null }
    $f = Join-Path $S $T.Plan; if ((Test-Path -LiteralPath $f -PathType Leaf)) { return $f }; return $null
}
# v3.56.0 (H2): os argumentos do accept da Task — os .scn que definem os cenários dela (-Scenarios) e a lista (-Only), que é a
# do plano quando ele existe (Get-SprintTasks). Antes ia a máscara de todos os .scn: um cenário inválido de outra História
# reprovava a Task.
function Get-AcceptArgs($T) {
    $fs = @(Get-ScenarioFiles $Root @($T.Scenarios))
    return "$(if ($fs.Count) { " -Scenarios $($fs -join ',')" }) -Only $(@($T.Scenarios) -join ',')"
}
# v3.56.0 (H2): divergência entre a coluna Cenários do backlog e a linha **Cenários:** do plano — uma linha no run-log.md, uma
# vez por Task e por lista, sem formulário. O plano manda.
function Write-ScenarioDivergence($T, [string]$S, [string]$n) {
    if (-not $T.ScenariosDiverge) { return }
    $now = @(@($T.Scenarios) + @($T.TestScenarios | ForEach-Object { "$_ (teste)" }))
    $nowTxt = if ($now.Count) { $now -join ', ' } else { 'nenhum' }
    $rl = Join-Path $S 'run-log.md'
    $mark = "cenários: o plano manda ($nowTxt)"
    if ((Test-Path -LiteralPath $rl) -and (Read-Text $rl).Contains("| $($T.Id) | $mark")) { return }
    Add-RunLog $S $n $T.Id $mark "backlog: $(if (@($T.BacklogScenarios).Count) { @($T.BacklogScenarios) -join ', ' } else { 'nenhum' }) · o cartão, o start e o accept seguem a linha **Cenários:** do plano" "sprints/$n/$($T.Plan)"
}
function Get-AgentLine([string]$Role) {
    # v3.52.2 (note.md item 2, C1): o Agent não tem mais run_in_background — toda chamada volta "lançado" e o resultado
    # chega por aviso. Quem dispara encerra o turno e é acordado pelo aviso; ninguém espera com Start-Sleep nem sonda o disco.
    # v3.65.7 (garden S6, 7:56 → 8:34): o next que manda disparar grava a ação pendente (.next-verdict "agir"). A G20 barra o
    # fim de turno com ela e sem agente desta sessão em voo — no portão não há Task elegível, e a sessão que só escreveu o aviso
    # parava sem ninguém ver. Uma decisão "esperar" ou "reiniciar" gravada depois, no mesmo next, a substitui.
    if ($script:InNext) { Set-NextVerdict $Root 'agir' '' ("disparar team:$Role" + $(if ($script:LastAction) { " — $($script:LastAction)" } else { '' })) }
    return (Get-AgentDispatchText $Root $Role)   # v3.66.0: fonte única em hooks/common.ps1 (também a do impasse.ps1)
}
# Contador de instâncias do dev por Task e bloco (v3.52.2, note.md item 14): sprints/<n>/handoff/<ID>.json. "env" (done
# -Result env) é queda de ambiente e NÃO conta para o escalonamento — 2 quedas de rede subiam o dev para sonnet no piloto.
# v3.71.0 (M1): o GAP não sobe o modelo do dev, só a falha do código dele — regra mantida no registro do bloqueio.
# v3.73.0: a falha do código do dev, o GAP e a emenda do plano saíram daqui para o registro do bloqueio
# (handoff/<ID>-bloqueio.json, lib.ps1 Get-BlockDecision): o modelo e a subida saem de uma regra só. Ficam as rodadas
# (starts), as quedas de ambiente (env) e o travamento (stall), que não decidem subida. Arquivo antigo com "fail", "gap" ou
# "planSig" é lido sem eles.
function Get-DevCounter($T, [string]$S) {
    $p = Join-Path $S "handoff/$($T.Id).json"; $all = @{}
    if (Test-Path -LiteralPath $p) { try { $j = Read-Text $p | ConvertFrom-Json; foreach ($b in $j.blocks.PSObject.Properties) { $all[$b.Name] = @{ starts = [int]$b.Value.starts; env = [int]$b.Value.env; stall = [int]$b.Value.stall } } } catch { } }
    return $all
}
function Save-DevCounter($T, [string]$S, $All) {
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    $o = [ordered]@{ task = $T.Id; blocks = [ordered]@{} }; foreach ($b in ($All.Keys | Sort-Object)) { $o.blocks[$b] = [ordered]@{ starts = $All[$b].starts; env = $All[$b].env; stall = $All[$b].stall } }
    [System.IO.File]::WriteAllText((Join-Path $dir "$($T.Id).json"), ($o | ConvertTo-Json -Depth 4 -Compress), $utf8)
}
# v3.58.3: "stall" conta o POSSÍVEL TRAVAMENTO que o next mandou encerrar e retomar sem formulário (regra 5 do protocolo de
# espera: uma tentativa automática por causa); não conta para o escalonamento do dev.
function Update-DevCounter($T, [string]$S, [string]$Field) {
    $all = Get-DevCounter $T $S; $k = if ($Block) { $Block } else { '-' }
    if (-not $all.ContainsKey($k)) { $all[$k] = @{ starts = 0; env = 0; stall = 0 } }
    $all[$k][$Field]++
    Save-DevCounter $T $S $all
    return $all[$k]
}
# v3.73.0: a regra subiu (Get-BlockDecision → ladder) — o mesmo bloqueio voltou depois de ir a um dono. Sem outro dev nem
# outro dono igual: a Task vai a 🔴 com a causa repeated (matriz §1c, tipo blocked) e a fila segue; o portão a leva ao degrau
# 1 (PO + Arquiteto) e, sem solução, impasse.ps1 ladder → formulário. É o caminho central da Task parada — o run não pausa.
function Write-BlockLadder($T, [string]$S, [string]$n, [string]$Sig, [string]$Tree, $Dec, [string[]]$What) {
    $w = (@($What | Where-Object { $_ }) | Select-Object -First 2) -join ' · '
    $w = (($w -replace '\|', '/') -replace '\s+', ' ').Trim(); if ($w.Length -gt 220) { $w = $w.Substring(0, 220) + '…' }
    if (-not $w) { $w = 'o mesmo bloqueio do close' }
    $null = Add-BlockStep $S $T.Id $Sig $Tree 'ladder' 'ladder'
    Clear-GapRoute $Root $T.Id   # a sequência do GAP (G7) não vale mais: ninguém do time é disparado para ele agora
    $mr = Invoke-Child 'mark.ps1' @('-Task', $T.Id, '-To', 'blocked', '-Reason', "$($Dec.Why): $w", '-Cause', 'repeated', '-By', 'run.ps1 done', '-Root', $Root)
    $mLine = (($mr.Out -split "`r?`n") | Where-Object { $_ -match '^mark:' }) -join ' · '
    Add-RunLog $S $n $T.Id "$($Dec.Why) → 🔴 causa repeated, sem outro dev nem outro dono igual; a fila segue e o portão leva ao degrau 1 (v3.73.0)" $w "sprints/$n/handoff/$($T.Id)-bloqueio.json"
    Out "run: $($T.Id) — $($Dec.Why): $w"
    Out "  outro dev ou outro $(if ($Dec.Owner) { Get-ImpasseOwnerName $Dec.Owner } else { 'dono' }) igual pararia no mesmo ponto (v3.73.0, registro do bloqueio): a Task vai a 🔴 com a causa repeated e a fila segue."
    if ($mr.Code -ne 0) { Out "  o mark.ps1 recusou ($(($mr.Out -replace '\s+', ' ').Trim())): rode $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"$($Dec.Why): $w`" -Cause repeated" }
    elseif ($mLine) { Out "  $mLine" }
    Out "  o portão do sprint leva a $($T.Id) ao degrau 1 (PO + Arquiteto); sem solução no time, $plugin/impasse.ps1 ladder e só então o formulário ao stakeholder."
    Out "  executor: não dispare dev nem outro dono. Devolva à sessão a linha `"$($T.Id) 🔴 bloqueada: o mesmo bloqueio depois da resposta do dono · a fila segue`"."
    Say "$(Get-RunLabel $T.Id) parou no mesmo ponto depois de o time já ter tentado resolver; ela fica de lado e o resto segue. Se o arquiteto e o dono do produto não destravarem, trago a decisão para você."
}
# v3.81.0 (I1, E1): a conferência única de "pode construir" — o run.ps1 start, o next antes de disparar o executor e a passagem
# da versão nova chamam esta mesma função. No garden (S9, T-132b) o start recusava pela regra 42 e o next, que conferia outra
# lista, mandava construir a mesma Task de novo (4 vezes, até a pausa). Antes desta versão ela já existia com o nome, mas só a
# passagem da versão nova a usava; o start repetia cada conferência por conta própria.
# Cada recusa: @{ Rule; Owner; Text; Data }, na ordem em que o start as diz:
#   bloqueada (🔴 · esperar) · replan (Arquiteto emenda) · sobra (SM) · comandos (Arquiteto) · negado (Arquiteto, pelo formulário
#   de comandos) · dependência (o script grava no quadro) · exceções (Arquiteto) · tamanho (Arquiteto, ou a divisão antes do dev).
# $null quando a Task não tem plano. Fails/Rules: as linhas de plano (comandos, negado, dependência, exceções), como na v3.80.0.
function Get-StartRefusals($T) {
    $items = New-Object System.Collections.ArrayList
    $add = { param($r, $o, $t, $d = $null) [void]$items.Add([pscustomobject]@{ Rule = $r; Owner = $o; Text = $t; Data = $d }) }
    $pf = Get-PlanFull $T $S
    if (-not $pf) { return $null }
    if ($T.Mark -eq $redMk) {
        $bkS = Get-BlockLines $S
        & $add 'bloqueada' 'esperar' $(if ($bkS.ContainsKey($T.Id)) { Get-PlainReason ([string]@($bkS[$T.Id])[-1]) } else { 'sem linha em Bloqueios' })
    }
    $rpS = Get-ReplanState $T $S
    if ($rpS -and -not $rpS.Amended) { & $add 'replan' 'architect' "decisão para replanejar em .team-project/sprints/$n/handoff/$($T.Id)-replan.md, plano ainda não emendado" $rpS }
    $loS = Get-LeftoverState $S $T.Id
    if ($loS) { & $add 'sobra' 'scrum-master' "sobra sem dono na área ($((@($loS.Files) | Select-Object -First 3) -join ', ')$(if (@($loS.Files).Count -gt 3) { '…' }))" $loS }
    # v3.81.5: a instalação aprovada no ③ para a Task ainda não foi feita — a sessão a roda (a G14 a nega ao dev)
    $ins = @(Get-ApprovedInstallGaps $Root $S $n $T.Id @((Get-AskedCommands $S).ran))
    if ($ins.Count) { & $add 'aprovados' 'session' ($ins -join '; ') $ins }
    $txt = Read-Text $pf
    $cg = Get-PlanCommandGaps $Root $txt
    $cmd = @(@(Get-DecisionCommandGaps $Root $pf $txt) + @($cg.Forbidden))
    if ($cmd.Count) { & $add 'comandos' 'architect' ($cmd -join '; ') }
    $dn = @($cg.Missing | Where-Object { @((Get-AskedCommands $S).denied) -contains $_ })
    if ($dn.Count) { & $add 'negado' 'architect' ($dn -join '; ') }
    $pq = @(Get-PlanPrereqGaps $Root $pf $txt $script:tasks)
    if ($pq.Count) { $miss = @(@($pq | ForEach-Object { $_.Missing }) | Select-Object -Unique); & $add 'dependência' 'script' ($miss -join ', ') $miss }
    $rx = Get-PlanRulerExceptions $Root $pf $txt
    if (@($rx.Issues).Count) { & $add 'exceções' 'architect' (@($rx.Issues) -join '; ') }
    $big = Get-OversizedPlan $T
    if ($big) { & $add 'tamanho' $(if (Test-Path -LiteralPath (Join-Path $S "delivery/$($T.Id).md")) { 'architect' } else { 'split' }) "o plano tem $($big.Kb) KB (teto $($script:PlanMaxKb) KB, regra 22)" $big }
    $label = @{ 'comandos' = 'comandos: comando que o run nunca libera'; 'negado' = 'comandos: comando negado pelo stakeholder'; 'dependência' = 'dependência: a §3 diz que o pré-requisito vem de'; 'exceções' = 'exceções:' }
    $planRules = @($items | Where-Object { $label.ContainsKey($_.Rule) })
    $fails = @($planRules | ForEach-Object { if ($_.Rule -eq 'dependência') { "$($label[$_.Rule]) $($_.Text), fora de Depende de (regra 42)" } elseif ($_.Rule -eq 'exceções') { "exceções: $($_.Text) (regra 43)" } else { "$($label[$_.Rule]) — $($_.Text)" } })
    $rules = @($planRules | ForEach-Object { if ($_.Rule -eq 'negado') { 'comandos' } else { $_.Rule } } | Select-Object -Unique)
    return [pscustomobject]@{ Id = $T.Id; Plan = $pf; Items = @($items); Fails = $fails; Rules = $rules; Rx = $rx }
}
# v3.81.0 (I4): a mesma recusa, o mesmo teto — a repetição da Task por tipo, com a assinatura do resultado. Devolve quantas vezes
# seguidas a mesma assinatura veio (1 = primeira). Estado em handoff/<ID>-repeticoes.json.
function Register-Repeat([string]$Id, [string]$Kind, [string]$Sig) {
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    $p = Join-Path $dir "$Id-repeticoes.json"
    $st = [ordered]@{}
    if (Test-Path -LiteralPath $p) { try { $j = Read-Text $p | ConvertFrom-Json; foreach ($pp in $j.PSObject.Properties) { $st[$pp.Name] = $pp.Value } } catch { } }
    $h = Get-TextHash ([string]$Sig)
    $c = if ($st.Contains($Kind) -and [string]$st[$Kind].sig -eq $h) { [int]$st[$Kind].count + 1 } else { 1 }
    $st[$Kind] = [ordered]@{ sig = $h; count = $c; at = (Get-Date -Format 'yyyy-MM-dd HH:mm'); what = $(if ($Sig.Length -gt 200) { $Sig.Substring(0, 200) + '…' } else { $Sig }) }
    [System.IO.File]::WriteAllText($p, ($st | ConvertTo-Json -Depth 4), $utf8)
    return $c
}
function Clear-Repeat([string]$Id, [string]$Kind) {
    $p = Join-Path $S "handoff/$Id-repeticoes.json"
    if (-not (Test-Path -LiteralPath $p)) { return }
    $st = [ordered]@{}; try { $j = Read-Text $p | ConvertFrom-Json; foreach ($pp in $j.PSObject.Properties) { if ($pp.Name -ne $Kind) { $st[$pp.Name] = $pp.Value } } } catch { }
    [System.IO.File]::WriteAllText($p, ($st | ConvertTo-Json -Depth 4), $utf8)
}
# A saída de um next filho (a fila recalculada depois de o script acertar o quadro) vai direto ao console: pelo Out ela passaria
# de novo pelo laço (R-B) e a mesma PRÓXIMA AÇÃO contaria duas vezes.
function Invoke-NextAgain {
    $rr = Invoke-Child 'run.ps1' @('next', '-Root', $Root)
    [Console]::Out.Write($rr.Out)
    return $rr.Code
}
# v3.81.0 (I1, I2, I4): antes de disparar o executor, a mesma conferência do start. A dependência que o plano diz o script grava
# no quadro e a fila é recalculada; o que pede o Arquiteto vai a ele em vez do executor; a mesma recusa depois da volta dele →
# 🔴 causa repeated, e quem ela segura leva ao degrau 1 (I5). Devolve o exit do next quando age, $null para disparar.
function Invoke-StartGate($T) {
    $sr = Get-StartRefusals $T
    if (-not $sr) { return $null }
    # o 🔴 não chega aqui (a fila não o escolhe) e o comando negado é da parada de comandos, logo depois desta conferência
    $its = @($sr.Items | Where-Object { $_.Rule -notin 'bloqueada', 'negado' })
    if (-not $its.Count) { Clear-Repeat $T.Id 'start'; return $null }
    $dep = @($its | Where-Object { $_.Rule -eq 'dependência' }) | Select-Object -First 1
    if ($dep) {
        $ad = @(Add-BoardDeps $S $T.Id @($dep.Data))
        if ($ad.Count) {
            Add-RunLog $S $n $T.Id "a §3 do plano diz que a Task espera $($ad -join ', ') → Depende de gravado pelo script; o executor não é disparado (v3.81.0, I1/I2)" 'plan.ps1 regra 42' "sprints/$n/$($T.Plan)"
            Out "  quadro: a $($T.Id) espera $($ad -join ', ') (o plano diz) — Depende de gravado pelo script (v3.81.0); a fila segue sem ela"
            return (Invoke-NextAgain)
        }
    }
    $it = @($its | Where-Object { $_.Rule -ne 'dependência' }) | Select-Object -First 1
    if (-not $it) { $it = $dep }
    if ($it.Rule -eq 'tamanho' -and $it.Owner -eq 'split') { Write-SplitAction $T $T.Story (Get-Ficha $Root $n $T.Id) $it.Data; return 0 }
    if ($it.Rule -eq 'aprovados') {
        Add-RunLog $S $n $T.Id 'a instalação aprovada no ③ para a Task ainda não foi feita → a sessão a roda antes do executor (v3.81.5)' $it.Text 'sprint-backlog.md (comandos do ③) · ficha **Comandos implicados:**'
        Out "PRÓXIMA AÇÃO: a $($T.Id) não começa — falta rodar o que o stakeholder já aprovou no ③: $($it.Text). A sessão roda agora, sem formulário novo (v3.81.5)"
        foreach ($c in @($it.Data)) { Out "  rode: $c" }
        Out "  depois: $plugin/run.ps1 allow -Ran `"$(@($it.Data) -join ';')`" (registra a execução) e run.ps1 next"
        Say "Antes de começar $(Get-RunLabel $T.Id), vou instalar o que você já aprovou no início do sprint."
        return 0
    }
    $sig = "$($it.Rule): $($it.Text)"
    $short = (($it.Text -replace '\|', '/') -replace '\s+', ' ').Trim(); if ($short.Length -gt 220) { $short = $short.Substring(0, 220) + '…' }
    if ((Register-Repeat $T.Id 'start' $sig) -ge 2) {
        $mk = Invoke-Child 'mark.ps1' @('-Task', $T.Id, '-To', 'blocked', '-Reason', "o start recusaria de novo, igual, depois da volta do dono ($($it.Rule)): $short", '-Cause', 'repeated', '-By', 'run.ps1 next (v3.81.0, I4)', '-Root', $Root)
        Add-RunLog $S $n $T.Id "a mesma recusa do start depois da volta do dono ($($it.Rule)) → 🔴 causa repeated; a fila segue e, se ela segura outra Task, o degrau 1 vem já (v3.81.0, I4/I5)" $short "sprints/$n/$($T.Plan)"
        Out "  $($T.Id): a mesma recusa depois da volta do dono → 🔴 causa repeated (v3.81.0, I4)$(if ($mk.Code -ne 0) { " — o mark.ps1 recusou: $(($mk.Out -replace '\s+', ' ').Trim())" })"
        if ($mk.Code -ne 0) { return 3 }
        return (Invoke-NextAgain)
    }
    $planRel = ".team-project/sprints/$n/$($T.Plan)"
    $ask = switch ($it.Rule) {
        'comandos' { "o plano $planRel (ou uma decisão que vale para ele) manda comando que o run nunca libera: $short. Reescreva sem o comando. O trabalho alheio nunca se descarta — o commit da Task leva só a área dela (run.ps1) e a sobra vai ao SM. Rode $plugin/plan.ps1 -Plan $planRel até comandos ok." }
        'exceções' { "a exceção da régua que o plano $planRel prevê não pode ser gravada: $short. Corrija as linhas '- exceção:'. Rode $plugin/plan.ps1 -Plan $planRel até exceções ok." }
        'tamanho' { "o plano $planRel passou do teto ($short) com a construção começada: a Task não se divide. Substitua no plano o texto que a decisão do 🔺 GAP derrubou (passo, premissa, teste ou arquivo superado) pela decisão — não a acrescente ao lado e não corte o que segue valendo. Rode $plugin/plan.ps1 -Plan $planRel até tamanho ok." }
        'replan' { "a $($T.Id) tem decisão para replanejar (.team-project/sprints/$n/handoff/$($T.Id)-replan.md) e o plano $planRel ainda não foi emendado. Emende o plano pela decisão (Edit, delta) e rode $plugin/plan.ps1 -Plan $planRel." }
        default { "a $($T.Id) não começa: $short. Resolva o que impede e diga na volta o que fez." }
    }
    if ($it.Rule -eq 'sobra') {
        Out "PRÓXIMA AÇÃO: a $($T.Id) não começa — $short; o SM decide o dono (v3.79.0) antes do executor (v3.81.0)"
        Out "  $(Get-AgentLine 'scrum-master')"
        Out "  prompt: `"/sm — alteração sem dono na área da $($T.Id) (.team-project/sprints/$n/handoff/$($T.Id)-sobra.json). Descubra de quem é pelo git log e pelo run-log e grave com $plugin/run.ps1 leftover -Task $($T.Id) -Owner <T-ID da dona | chore> -By SM. Volte em até 5 linhas.`""
        Out '  depois: run.ps1 next'
        return 0
    }
    Add-RunLog $S $n $T.Id "o start recusaria ($($it.Rule)) → Arquiteto antes do executor (v3.81.0, I1)" $short "sprints/$n/$($T.Plan)"
    Out "PRÓXIMA AÇÃO: a $($T.Id) não começa — o run.ps1 start a recusaria ($($it.Rule)): $short. Arquiteto em instância curta antes do executor (v3.81.0)"
    Out "  $(Get-AgentLine 'architect')"
    Out "  prompt: `"/arc question — $ask Volte em até 5 linhas.`""
    Out '  depois: run.ps1 next (a mesma recusa depois da sua volta vai a 🔴 e ao degrau 1)'
    Say "$(Get-RunLabel $T.Id) precisa de um ajuste no plano antes de começar; o arquiteto faz agora."
    return 0
}
# v3.81.0 (§5 do plano, D-1/D-5; era o Invoke-PlanRecheck da v3.80.0): a versão nova põe as Tasks abertas no modelo dela. Na
# primeira chamada numa versão nova, toda Task aberta com plano (⬜, 🟦 e — novo — 🟨, a que já está em construção) passa pela
# mesma Get-StartRefusals do start; depois, só as recusadas. A dependência o script grava no quadro (I2: antes a sessão
# acertava); o que pede decisão (comando, exceção) vai ao Arquiteto num pedido só, antes de qualquer dev; a mesma recusa depois
# da volta dele → 🔴 causa repeated. Estado em handoff/S<n>-planos-v<versão>.json; a lista, em .md ao lado. Devolve o exit do
# next quando há ação, $null para seguir.
function Invoke-VersionPass([string]$Ver) {
    if (-not $Ver) { return $null }
    $sf = Join-Path $S "handoff/S$n-planos-v$Ver.json"; $mf = Join-Path $S "handoff/S$n-planos-v$Ver.md"
    New-Item -ItemType Directory -Force (Join-Path $S 'handoff') | Out-Null
    $st = $null; if (Test-Path -LiteralPath $sf) { try { $st = Read-Text $sf | ConvertFrom-Json } catch { $st = $null } }
    if ($st -and -not @($st.failed).Count) { return $null }
    $live = { param($t) $t.PlanReady -and ($t.Mark -eq $todoMk -or $t.Mark -eq $E.Plan -or $t.Mark -eq $E.Build) -and -not (Test-SddTask $t) }
    $ids = if ($st) { @($st.failed | ForEach-Object { [string]$_.id }) } else { @($script:tasks | ForEach-Object { $_.Id }) }
    $cand = @($script:tasks | Where-Object { $ids -contains $_.Id -and (& $live $_) })
    $res = @($cand | ForEach-Object { Get-StartRefusals $_ } | Where-Object { $_ })
    # 1 · a dependência que o plano diz: o script grava (I2)
    $depFixed = @()
    foreach ($r in $res) {
        foreach ($it in @($r.Items | Where-Object { $_.Rule -eq 'dependência' })) { $ad = @(Add-BoardDeps $S $r.Id @($it.Data)); if ($ad.Count) { $depFixed += "$($r.Id) ← $($ad -join ', ')" } }
    }
    if ($depFixed.Count) {
        Add-RunLog $S $n "S$n" "versão nova (v$Ver): $($depFixed.Count) Task(s) com a dependência que o plano diz fora do quadro → Depende de gravado pelo script (v3.81.0, I2)" ($depFixed -join '; ') "sprints/$n/sprint-backlog.md"
        Out "  quadro: Depende de gravado pelo script (versão nova v$Ver) — $(@($depFixed | Select-Object -First 8) -join '; ')$(if ($depFixed.Count -gt 8) { " e mais $($depFixed.Count - 8)" })"
        $script:tasks = @(Get-SprintTasks $S)
    }
    # 2 · o que pede decisão: o Arquiteto, num pedido só
    $arcRules = @('comandos', 'negado', 'exceções')
    $bad = @($res | ForEach-Object { $r = $_; $f = @($r.Items | Where-Object { $arcRules -contains $_.Rule }); if ($f.Count) { [pscustomobject]@{ Id = $r.Id; Fails = @($f | ForEach-Object { "$($_.Rule): $($_.Text)" }); Rules = @($f | ForEach-Object { $_.Rule } | Select-Object -Unique) } } })
    $sig = { param($set) (@($set | ForEach-Object { "$($_.Id): $((@($_.Fails) | Sort-Object) -join ' · ')" }) -join ' || ') }
    $sigArc = & $sig $bad
    $prevArc = if ($st -and $st.PSObject.Properties['sentArc']) { [string]$st.sentArc } else { '' }
    if (-not $st) { Add-RunLog $S $n "S$n" "versão nova do plugin (v$Ver): $($res.Count) Task(s) abertas conferidas pelo que o start recusa — $($bad.Count) ao Arquiteto, $($depFixed.Count) dependência(s) gravada(s) (v3.81.0)" $(if ($bad.Count) { (@($bad | ForEach-Object { "$($_.Id) ($($_.Rules -join ', '))" }) | Select-Object -First 12) -join '; ' } else { 'nenhuma recusa que peça decisão' }) "sprints/$n/handoff/S$n-planos-v$Ver.json" }
    # A mesma reprovação depois da volta do Arquiteto: a Task vai a 🔴 (degrau 1) e a fila segue sem ela.
    $held = @()
    if ($bad.Count -and $sigArc -eq $prevArc) {
        foreach ($b in $bad) {
            $w = (((@($b.Fails) | Select-Object -First 2) -join ' · ') -replace '\|', '/' -replace '\s+', ' ').Trim(); if ($w.Length -gt 200) { $w = $w.Substring(0, 200) + '…' }
            $mk = Invoke-Child 'mark.ps1' @('-Task', $b.Id, '-To', 'blocked', '-Reason', "plano reprovado na versão nova do plugin (v$Ver) depois da volta do Arquiteto: $w", '-Cause', 'repeated', '-By', 'run.ps1 next (v3.80.0)', '-Root', $Root)
            Add-RunLog $S $n $b.Id "plano reprovado igual depois da volta do Arquiteto (versão nova v$Ver) → 🔴 causa repeated; a fila segue e o degrau 1 vem pelo que ela segura (I5) ou pelo portão" $w "sprints/$n/handoff/S$n-planos-v$Ver.md"
            Out "  $($b.Id): plano reprovado igual depois da volta do Arquiteto → 🔴 (degrau 1)$(if ($mk.Code -ne 0) { " — o mark.ps1 recusou: $(($mk.Out -replace '\s+', ' ').Trim())" })"
            $held += $b.Id
        }
        $script:tasks = @(Get-SprintTasks $S)
    }
    $left = @($bad | Where-Object { $held -notcontains $_.Id })
    $state = [ordered]@{ version = $Ver; at = (Get-Date -Format 'yyyy-MM-dd HH:mm'); checked = $(if ($st) { [int]$st.checked } else { $res.Count }); failed = @($left | ForEach-Object { [ordered]@{ id = $_.Id; rules = @($_.Rules) } }); sentArc = $prevArc }
    if (-not $left.Count) { [System.IO.File]::WriteAllText($sf, ($state | ConvertTo-Json -Depth 5), $utf8); return $null }
    $md = @("# Planos que a versão nova do plugin (v$Ver) recusaria — sprint $n", '', "> Gerado pelo run.ps1 next em $($state.at) (v3.81.0). As Tasks abaixo estão abertas e o run.ps1 start desta versão as recusaria (o dev não começa). A dependência que o plano diz o script já gravou no quadro.", '')
    foreach ($b in $left) { $md += "## $($b.Id) — ``.team-project/sprints/$n/$((@($script:tasks | Where-Object { $_.Id -eq $b.Id }) | Select-Object -First 1).Plan)``"; $md += ''; foreach ($f in @($b.Fails)) { $md += "- $f" }; $md += '' }
    [System.IO.File]::WriteAllText($mf, (($md -join "`n") + "`n"), $utf8)
    $mRel = ".team-project/sprints/$n/handoff/S$n-planos-v$Ver.md"
    $state.sentArc = $sigArc; [System.IO.File]::WriteAllText($sf, ($state | ConvertTo-Json -Depth 5), $utf8)
    Add-RunLog $S $n "S$n" "versão nova (v$Ver): $($left.Count) plano(s) que o start recusaria → Arquiteto corrige todos num pedido só (D4)" ((@($left | ForEach-Object { "$($_.Id) ($($_.Rules -join ', '))" }) | Select-Object -First 12) -join '; ') $mRel
    Out "PRÓXIMA AÇÃO: $($left.Count) plano(s) de Tasks abertas que o start da versão nova (v$Ver) recusaria — Arquiteto (instância nova) corrige todos num pedido só, antes de qualquer dev (v3.81.0)"
    Out "  $(Get-AgentLine 'architect')"
    Out "  prompt: `"/arc question — o run.ps1 start da versão nova do plugin (v$Ver) recusaria os planos listados em $mRel (o motivo de cada um está lá). Corrija cada plano só no que recusa, com o Edit (delta, sem desfazer decisão nem reescrever o plano; Task em construção segue pelo cartão), e rode $plugin/plan.ps1 -Plan <plano> em cada um até as linhas da lista (comandos, exceções) saírem ok — o que mais o plan.ps1 apontar não é deste pedido. Volte em até 15 linhas, uma por plano.`""
    Out '  depois: run.ps1 next (ele confere de novo só esses planos)'
    Say "A versão nova do time mudou regras de planejamento; o arquiteto vai ajustar de uma vez $(if ($left.Count -eq 1) { 'o plano que ela recusaria' } else { "os $($left.Count) planos que ela recusaria" })."
    return 0
}
# v3.80.0 (ajuste 4, D5): 2 ou mais 🔴 abertos da mesma classe (Get-BlockClass) param a abertura de Task nova — no S9 do
# garden, a régua parou 5 Tasks pela Q1 antes de alguém perguntar, e cada Task aberta pela metade deixou um commit de
# checkpoint que travou outra. A 1ª vez da mesma classe e das mesmas Tasks vai ao degrau 1 (PO + Arquiteto, uma instância
# para todas); a 2ª, à porta única (impasse.ps1 ladder → um formulário). A Task já em construção segue. Devolve o exit do next
# quando para, $null para seguir.
function Invoke-SameCauseStop {
    $sc = @(Get-SameCauseBlocks $script:tasks $S)
    if (-not $sc.Count) { return $null }
    $g = $sc[0]
    $sf = Join-Path $S "handoff/S$n-mesma-causa.json"
    New-Item -ItemType Directory -Force (Join-Path $S 'handoff') | Out-Null
    $st = @{}; if (Test-Path -LiteralPath $sf) { try { $j = Read-Text $sf | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $st[$p.Name] = [int]$p.Value } } catch { } }
    $key = "$($g.Class) · $((@($g.Ids) | Sort-Object) -join ',')"
    $sent = if ($st.ContainsKey($key)) { $st[$key] } else { 0 }
    $ids = @($g.Ids) -join ', '
    $howTo = switch -Wildcard ($g.Class) {
        'régua:*' { "aresta ou ciclo que as Tasks não criaram e que um DT do Product Backlog cobre: '- exceção: DT-<nnn> · $(($g.Class -split ':')[1]) · ``<chave>`` — D-<k>' no plano de cada uma (o run.ps1 start grava); depois $plugin/mark.ps1 -Task <ID> -To build -Reopen resume em cada uma" }
        'comando-recusado' { "plano sem o comando que o run nunca libera (o trabalho alheio nunca se descarta); plan.ps1 em cada um; depois $plugin/mark.ps1 -Task <ID> -To build -Reopen resume em cada uma" }
        default { "a decisão que destrava as Tasks; depois $plugin/mark.ps1 -Task <ID> -To build -Reopen resume em cada uma" }
    }
    $bi = Get-BlockInfo $S
    $whys = @($g.Ids | ForEach-Object { $w = if ($bi.ContainsKey($_)) { ($bi[$_].Why -replace '\s+', ' ').Trim() } else { '' }; if ($w.Length -gt 140) { $w = $w.Substring(0, 140) + '…' }; "$_ — $w" })
    $st[$key] = $sent + 1
    [System.IO.File]::WriteAllText($sf, ($st | ConvertTo-Json -Depth 3), $utf8)
    if ($sent -lt 1) {
        Add-RunLog $S $n "S$n" "$(@($g.Ids).Count) Tasks paradas pela mesma causa ($($g.Class)): $ids → a fila não abre Task nova; degrau 1 (PO + Arquiteto) numa instância para todas (v3.80.0, D5)" (($whys | Select-Object -First 3) -join ' · ') "sprints/$n/kanban.md (Bloqueios)"
        Out "PRÓXIMA AÇÃO: $(@($g.Ids).Count) Tasks paradas pela mesma causa ($($g.Class)) — $ids. A fila não abre Task nova: cada uma pararia igual e deixaria código pela metade. Degrau 1 (PO + Arquiteto) numa instância só, uma decisão para todas (v3.80.0)."
        Out "  $(Get-AgentLine 'architect')"
        Out "  prompt: `"/arc question — as Tasks $ids estão em 🔴 pela mesma causa ($($g.Class)); os motivos estão em .team-project/sprints/$n/kanban.md, Bloqueios. Decida uma vez para todas (o que for de produto é do PO: diga 'PO: <a pergunta>' e pare): $howTo. Se o que resta não é do time, não emende plano: diga 'stakeholder: <a pergunta em linguagem simples>' na primeira linha. Volte em até 10 linhas.`""
        Out "  depois: run.ps1 next (as Tasks reabertas voltam à fila; se a volta começa por stakeholder:, o next seguinte leva à porta única)"
        Say "Várias partes pararam pelo mesmo motivo; antes de abrir outras, o arquiteto e o dono do produto resolvem de uma vez."
        return 0
    }
    Set-AskRoute $Root 'bloqueio' @($g.Ids)[0] "$(@($g.Ids).Count) Tasks paradas pela mesma causa ($($g.Class)) depois do degrau 1: $ids" -WaitsFor 'ladder'
    Add-RunLog $S $n "S$n" "a mesma causa ($($g.Class)) seguiu depois do degrau 1 → porta única ao stakeholder, um formulário para $ids (v3.80.0, D5)" (($whys | Select-Object -First 3) -join ' · ') "sprints/$n/kanban.md (Bloqueios)"
    Out "PRÓXIMA AÇÃO: as Tasks $ids seguem paradas pela mesma causa ($($g.Class)) depois do degrau 1 — UM formulário ao stakeholder para todas (R22). A fila não abre Task nova até a resposta."
    Out "  1. $plugin/impasse.ps1 ladder -Summary `"<o que PO e Arquiteto concluíram>`" -Text `"<a pergunta em linguagem simples, com um exemplo do produto>`" (a G24 recusa o formulário antes)"
    Out "  2. respondido: aplique a decisão em cada Task ($howTo) e run.ps1 next"
    Say "Várias partes seguem paradas pelo mesmo motivo; vou te fazer uma pergunta só, que destrava todas."
    return 3
}
# v3.81.0 (I5, D-4): o 🔴 que segura outra Task vai ao degrau 1 (PO + Arquiteto) no mesmo next, sem esperar o portão nem um
# segundo 🔴 da mesma classe. No garden (S9) a T-159 ficou 🔴 desde a manhã segurando 9 Tasks, com um motivo falso ("o parser
# não reconhece…"), e ninguém do time foi chamado. A 1ª vez do mesmo 🔴 com o mesmo motivo vai ao degrau 1; a 2ª, à porta única
# (impasse.ps1 ladder → um formulário); depois a rota espera o stakeholder e a fila segue com o que puder. Estado em
# handoff/S<n>-segura.json. Devolve o exit do next quando para, $null para seguir.
function Invoke-HoldingBlockStop {
    $hb = @(Get-HoldingBlocks $script:tasks $S)
    if (-not $hb.Count) { return $null }
    $sf = Join-Path $S "handoff/S$n-segura.json"
    New-Item -ItemType Directory -Force (Join-Path $S 'handoff') | Out-Null
    $st = @{}; if (Test-Path -LiteralPath $sf) { try { $j = Read-Text $sf | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $st[$p.Name] = [int]$p.Value } } catch { } }
    foreach ($h in $hb) {
        $key = "$($h.Id) · $(Get-TextHash $h.Why)"
        $sent = if ($st.ContainsKey($key)) { $st[$key] } else { 0 }
        if ($sent -ge 2) { continue }
        $st[$key] = $sent + 1
        [System.IO.File]::WriteAllText($sf, ($st | ConvertTo-Json -Depth 3), $utf8)
        $held = @($h.Held) -join ', '
        $why = (($h.Why -replace '\s+', ' ').Trim()); if ($why.Length -gt 220) { $why = $why.Substring(0, 220) + '…' }
        if (-not $why) { $why = 'sem linha em Bloqueios' }
        if ($sent -lt 1) {
            Add-RunLog $S $n $h.Id "🔴 segurando $(@($h.Held).Count) Task(s) ($held) → degrau 1 (PO + Arquiteto) agora, não no portão (v3.81.0, I5)" $why "sprints/$n/kanban.md (Bloqueios)"
            Out "PRÓXIMA AÇÃO: a $($h.Id) está em 🔴 e segura $(@($h.Held).Count) Task(s) — $held. Degrau 1 (PO + Arquiteto) agora, numa instância (v3.81.0, I5)."
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"/arc question — a $($h.Id) está em 🔴 ($why$(if ($h.Cause) { "; causa $($h.Cause)" })) e segura $held. Antes de decidir, confira o motivo no disco: .team-project/sprints/$n/kanban.md (Bloqueios), sprints/$n/delivery/$($h.Id).md (seção mais recente), o plano e o run-log — o motivo gravado pode estar errado. Decida uma vez: (a) o time destrava — diga o que muda (plano: Edit, delta, e plan.ps1; comando que a G14 recusou: declare-o em ### Comandos da Task; passo grande demais: divida-o) e rode $plugin/mark.ps1 -Task $($h.Id) -To build -Reopen resume (ou -Reopen replan -Decision `"<a decisão>`"); (b) o que for de produto é do PO: diga 'PO: <a pergunta>' e pare; (c) se não é do time, não emende plano: diga 'stakeholder: <a pergunta em linguagem simples>' na primeira linha. Volte em até 10 linhas.`""
            Out '  depois: run.ps1 next (a volta que começa por stakeholder: leva à porta única no next seguinte)'
            Say "$(Get-RunLabel $h.Id) está parada e segura outras partes; o arquiteto e o dono do produto vão resolver agora."
            return 0
        }
        Set-AskRoute $Root 'bloqueio' $h.Id "a $($h.Id) segue em 🔴 segurando $held depois do degrau 1: $why" -WaitsFor 'ladder'
        Add-RunLog $S $n $h.Id "o mesmo 🔴 seguiu depois do degrau 1, segurando $held → porta única ao stakeholder (v3.81.0, I5)" $why "sprints/$n/kanban.md (Bloqueios)"
        Out "PRÓXIMA AÇÃO: a $($h.Id) segue em 🔴 depois do degrau 1 e segura $held — UM formulário ao stakeholder (R22). Ele decide o que o time não pôde."
        Out "  1. $plugin/impasse.ps1 ladder -Summary `"<o que PO e Arquiteto concluíram>`" -Text `"<a pergunta em linguagem simples, com um exemplo do produto>`" (a G24 recusa o formulário antes)"
        Out "  2. respondido: aplique a decisão ($plugin/mark.ps1 -Task $($h.Id) -To build -Reopen resume | replan -Decision `"…`") e run.ps1 next"
        Say "$(Get-RunLabel $h.Id) segue parada e segura outras partes; vou te fazer uma pergunta só para destravar."
        return 3
    }
    return $null
}
# v3.73.0 (parte C do plano): a saída do dono que conclui que a decisão não é do time — a mesma que o portão oferece.
function Get-NotTeamExit([string]$Id) { return "A régua que reprova uma aresta ou um ciclo que a Task não criou (D-1: sem import novo) e que um DT do Product Backlog já cobre não é decisão de fora: escreva no plano '- exceção: DT-<nnn> · Q<nn> · ``<aresta a → b | ciclo a ↔ b>`` — D-<k>' (§2a, ### Exceções da régua) — o run.ps1 start a grava antes do dev; nunca mande a sessão ou o SM rodar o quality.ps1 -Debt (v3.80.0). Se o que resta não é decisão do time (régua do projeto sem DT, risco a aceitar, escopo, configuração do stakeholder), não emende o plano: rode $plugin/mark.ps1 -Task $Id -To blocked -Reason `"<o que precisa ser decidido, em linguagem simples>`" -Cause outside -Decision `"<D-k ou o que você concluiu e por quê>`" (vai ao degrau 1 e, sem solução, ao stakeholder) e diga isso na primeira linha da volta." }
# v3.65.14 (A · garden S6, Q-S6e: 6 quedas de ambiente seguidas, cada uma com reparo e dev novo — parte era o verify full
# que estourava o prazo do Karma, defeito da prova e não do alvo). A queda não conta para o escalonamento (R27), mas a partir
# de guards.json → run.envDropsBeforeDiagnosis (padrão 3) no bloco o operator diagnostica AMBIENTE × PROVA antes de outro dev.
# Estado em handoff/<ID>-env.json: drops (quedas seguidas que chegaram à rota de reparo — o done repetido no ciclo do diagnóstico
# do aceite não conta), asked (quando o diagnóstico foi pedido) e ambiente (vereditos AMBIENTE já consumidos).
function Get-EnvDropLimit([string]$Root) {
    $v = Get-RunSetting $Root 'envDropsBeforeDiagnosis'
    $i = 0; if ($null -ne $v -and [int]::TryParse([string]$v, [ref]$i) -and $i -ge 1) { return $i }
    return 3
}
function Get-EnvDiagState($T, [string]$S) {
    $p = Join-Path $S "handoff/$($T.Id)-env.json"
    $st = @{ asked = ''; ambiente = 0; drops = 0 }
    if (Test-Path -LiteralPath $p) { try { $j = Read-Text $p | ConvertFrom-Json; $st.asked = [string]$j.asked; $st.ambiente = [int]$j.ambiente; $st.drops = [int]$j.drops } catch { } }
    return $st
}
function Save-EnvDiagState($T, [string]$S, $St) {
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $dir "$($T.Id)-env.json"), ([ordered]@{ task = $T.Id; asked = [string]$St.asked; ambiente = [int]$St.ambiente; drops = [int]$St.drops } | ConvertTo-Json -Compress), $utf8)
}
# v3.67.10 (garden S8, T-119): FERRAMENTA DO PROJETO — o script do projeto (massa de dados, captura) falhou com o alvo de pé.
# Vai ao Arquiteto (/arc question, a correção no plano) e depois ao dev novo; sem reparo do alvo, sem queda, sem stakeholder.
# No garden, o capturar.mjs com a porta 9222 fixa foi lido como ambiente: reparo de um emulador sadio, três quedas, o
# diagnóstico só com AMBIENTE × PROVA e o vaivém direto ao stakeholder.
function Write-ToolingRoute($T, [string]$S, [string]$n, [string]$What, [string]$Ref, [string]$Src) {
    $w = (($What -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($w.Length -gt 240) { $w = $w.Substring(0, 240) + '…' }
    Set-AskRoute $Root '' -Because 'ferramenta do projeto: o Arquiteto corrige no plano'
    Add-RunLog $S $n $T.Id "ferramenta do projeto ($w) → /arc question corrige no plano; sem reparo do alvo e sem queda; depois dev novo" $Src $Ref
    Out "run: $($T.Id) — FERRAMENTA DO PROJETO: $w. O alvo está de pé: não é ambiente (o reparo não resolve) nem defeito do app; é o script do projeto. Sem reparo e sem formulário (v3.67.10):"
    Out "  $(Get-AgentLine 'architect')"
    Out "  prompt: `"/arc question — a prova no alvo da $($T.Id) parou num script do projeto, com o alvo de pé: $w (detalhe em .team-project/$Ref). Decida no plano .team-project/sprints/$n/$($T.Plan) a correção do script (o arquivo, o que muda e o teste dele): porta de depuração livre (adb forward tcp:0, a porta que o adb devolve), nunca a padrão de uma ferramenta (9222 é a do Chrome do Karma); arquivo que falta; erro do próprio script. Delta, com **Origem:** e **Lição:** (R9); rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 15 linhas.`""
    Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo"
    Say "$(Get-RunLabel $T.Id): o teste no celular parou num script de teste do próprio projeto, não no celular; o arquiteto decide a correção, sem precisar de você."
}
# O veredito do operator gravado DEPOIS do pedido: @{ Verdict = AMBIENTE|PROVA|FERRAMENTA|''; Cause } ou $null (sem pedido,
# sem arquivo ou arquivo de antes do pedido — um diagnóstico velho não decide a queda de agora).
function Read-EnvDiag([string]$Path, [string]$Asked) {
    if (-not $Asked -or -not (Test-Path -LiteralPath $Path)) { return $null }
    $at = [datetime]::MinValue; try { $at = [datetime]::ParseExact($Asked, 'yyyy-MM-dd HH:mm:ss', $null) } catch { return $null }
    if ((Get-Item -LiteralPath $Path).LastWriteTime -lt $at) { return $null }
    $tx = Read-Text $Path
    $vm = [regex]::Match($tx, '(?mi)^\W*Veredito\W*\s*(AMBIENTE|PROVA|FERRAMENTA)\b')
    $cm = [regex]::Match($tx, '(?mi)^\W*Causa\W*\s*(.+)$')
    return @{ Verdict = $(if ($vm.Success) { $vm.Groups[1].Value.ToUpperInvariant() } else { '' }); Cause = $(if ($cm.Success) { (($cm.Groups[1].Value -replace '["|]', "'") -replace '\s+', ' ').Trim() } else { '' }) }
}
# v3.58.3 (sprint 6 do garden: a T-067 levou 3 formulários em 15 min e ficou 2 h parada à espera da resposta, por uma suíte
# com o navegador de teste preso): POSSÍVEL TRAVAMENTO segue a regra 5 do protocolo de espera — UMA tentativa automática por
# causa. Na primeira vez da Task, a sessão encerra só o que o run iniciou (verify.ps1 -Kill / target.ps1 -Kill) e retoma, sem
# formulário; na segunda, o formulário, com a rota gravada para a G24. Devolve o exit code do next.
function Write-StallAction($T, [string]$S, [string]$n, $W) {
    $k = 0; foreach ($v in (Get-DevCounter $T $S).Values) { $k += [int]$v.stall }
    if ($k -lt 1) {
        $null = Update-DevCounter $T $S 'stall'
        Set-NextVerdict $Root ''
        Add-RunLog $S $n $T.Id 'POSSÍVEL TRAVAMENTO → encerrado e retomado sem formulário (protocolo de espera, regra 5: 1ª vez na Task)' $W.Text "sprints/$n/handoff/$($T.Id).json"
        Out "PRÓXIMA AÇÃO: encerrar e retomar — POSSÍVEL TRAVAMENTO na $($T.Id): $($W.Text)"
        Say "Um teste de $(Get-RunLabel $T.Id) travou; o time vai encerrá-lo e recomeçar sozinho, sem precisar de você."
        Out "  primeira vez nesta Task: sem formulário (protocolo de espera, regra 5 — uma tentativa automática por causa; a segunda vai ao stakeholder)."
        Out "  1. encerre só o que o run iniciou: $plugin/$($W.Kill)"
        Out "  2. encerre o turno: o dev que esperava esse comando recebe o aviso do fim dele e refaz a rodada; sem agente da Task no registro, rode run.ps1 next (ele manda construir a $($T.Id) de novo, dev novo pelo cartão)."
        return 0
    }
    Set-AskRoute $Root 'travamento' $T.Id $W.Text
    Out "PRÓXIMA AÇÃO: esperar — POSSÍVEL TRAVAMENTO na $($T.Id) de novo: $($W.Text)"
    Say "Um teste de $(Get-RunLabel $T.Id) travou pela segunda vez. Preciso de uma decisão sua: encerrar e recomeçar essa parte, ou esperar mais."
    Out "  já houve um encerramento automático nesta Task (regra 5): leve ao stakeholder num formulário (R22) — encerrar o processo ($plugin/$($W.Kill)) e retomar a $($T.Id) por dev novo com o cartão (run.ps1 start), ou seguir esperando."
    Set-NextVerdict $Root 'esperar' $T.Id "comando: $($W.Text)"
    return 3
}
# "Parei no passo" da seção mais recente do delivery/<T-ID>.md; '' se não houver.
function Get-StopStep([string]$S, [string]$Id) {
    $dv = Join-Path $S "delivery/$Id.md"; if (-not (Test-Path -LiteralPath $dv)) { return '' }
    $secs = @([regex]::Matches((Read-Text $dv), '(?ms)^## .*?(?=^## |\z)')); if (-not $secs.Count) { return '' }
    $sm = [regex]::Match($secs[$secs.Count - 1].Value, '(?ms)^###\s+Parei no passo\s*\r?\n(.+?)(\r?\n\r?\n|\z)')
    if ($sm.Success) { return (($sm.Groups[1].Value.Trim() -split "`r?`n")[0]).Trim() } else { return '' }
}
# Outro script de conferência num processo filho (v3.51.4): os scripts escrevem com [Console]::Out, que no mesmo processo
# passa por fora do pipeline — o "| Out-String" voltava vazio e a saída do close/dispatch saía solta, sem ser lida.
function Invoke-Child([string]$Script, [string[]]$ArgList) {
    $ErrorActionPreference = 'Continue'
    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $Script) @ArgList 2>&1 | Out-String
    return @{ Code = $LASTEXITCODE; Out = $o }
}
# v3.52 (note.md item 9): o código da Task fechada vai a um commit próprio (`T-<nnn>: <título>`), sem .team-project/ (R31);
# projeto sem git: o checkpoint é por cópia (sprint-run.md, fechamento da Task). Devolve a linha para a saída.
# v3.52.2 (note.md item 10): a mensagem vai num arquivo (git commit -F) — aspas no título quebravam o -m no 5.1 — e o
# assunto longo é cortado no espaço, com o título inteiro no corpo; o stage é só o escopo do plano (Arquivos tocados e os
# testes das mutações): alteração pendente de outro dono fica fora do commit e é citada na saída. Nunca .team-project/.
# Devolve @{ Line; Sha }.
function Save-TaskCommit($T, [string]$S) {
    $ErrorActionPreference = 'Continue'
    $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
    if ($LASTEXITCODE -ne 0) { return @{ Line = "  commit: projeto sem git — checkpoint por cópia dos arquivos da $($T.Id) (sprint-run.md, fechamento da Task)"; Sha = ''; Failed = $false } }
    # v3.79.0 (Contrato 1): a mesma regra do checkpoint (Get-TaskCommitFiles, lib.ps1) — a área do plano (lista, testes das
    # mutações, stubs da margem, **Movimento:**) e, na Task em construção agora, tudo o que ela mudou fora da lista (D1). O
    # pendente que estava no retrato do início com o mesmo conteúdo não é dela e fica fora.
    $cf = Get-TaskCommitFiles $Root $S $T -Own:(Test-TaskBuildingNow $Root $S $T.Id)
    if (-not $cf.Area.HasPlan) { return @{ Line = "  commit: o plano da $($T.Id) sem **Arquivos tocados:** — nada versionado; o código segue no disco (commit à mão, só os arquivos da Task)"; Sha = ''; Failed = $false } }
    $pending = @(Get-GitPendingFiles $Root | Where-Object { $cf.Files -notcontains $_ })
    $outTxt = if ($pending.Count) { " · de outro dono, ficou fora do commit: $(($pending | Select-Object -First 5) -join ', ')$(if ($pending.Count -gt 5) { " e mais $($pending.Count - 5)" })" } else { '' }
    $subj = Get-TaskCommitSubject $T.Id $T.Title ''
    $full = "$($T.Id): $($T.Title)"; $body = if ($full -ne $subj) { $full } else { '' }
    # v3.65.14 (J): o que entrou — os itens do "### Feito" mais recente do relatório do dev, no corpo (até 8 linhas).
    $dvp = Join-Path $S "delivery/$($T.Id).md"
    if (Test-Path -LiteralPath $dvp) {
        $fm = @([regex]::Matches((Read-Text $dvp), '(?ms)^###\s+Feito[^\r\n]*\r?\n(.*?)(?=^#{2,3}\s|\z)'))
        if ($fm.Count) {
            $fl = @($fm[$fm.Count - 1].Groups[1].Value -split "`r?`n" | Where-Object { $_ -match '^\s*([-*]|\d+\.)\s+\S' } | ForEach-Object { '- ' + (($_ -replace '^\s*([-*]|\d+\.)\s+', '').Trim()) } | Select-Object -First 8)
            if ($fl.Count) { $body = ($(if ($body) { "$body`n`n" } else { '' })) + "Entrou:`n" + ($fl -join "`n") }
        }
    }
    $r = Invoke-ScopedCommit $Root $cf.Files ($subj + $(if ($body) { "`n`n$body" } else { '' }))
    if (-not $r.Staged.Count) { return @{ Line = "  commit: nada a versionar para a $($T.Id) na área do plano$outTxt"; Sha = ''; Failed = $false } }
    if ($r.Code -ne 0) { return @{ Line = "  commit: falhou ($(($r.Out -replace '\s+', ' ').Trim())) — o código da $($T.Id) segue no disco; o next tenta de novo$outTxt"; Sha = ''; Failed = $true; Files = $r.Staged } }
    $ex = @($cf.Extra | Where-Object { $r.Staged -contains $_ }).Count
    return @{ Line = "  commit: $($r.Sha) $subj ($($r.Staged.Count) arquivo(s)$(if ($ex) { ", $ex fora da lista que a Task mudou" }))$outTxt"; Sha = $r.Sha; Failed = $false }
}
# v3.79.0 (Contrato 1): o commit do fechamento que falhou fica em handoff/<ID>-uncommitted.json, e o next tenta de novo antes
# de qualquer outra Task — o código de uma Task ✅ nunca fica só no disco (no garden, a T-142a e a T-142b fecharam sem commit e o
# código delas acabou no checkpoint de Tasks que nem tinham começado).
function Get-UncommittedPath([string]$S, [string]$Id) { return (Join-Path $S "handoff/$Id-uncommitted.json") }
function Save-CloseCommit($T, [string]$S, [string]$Why) {
    $c = Save-TaskCommit $T $S
    $up = Get-UncommittedPath $S $T.Id
    if ($c.Failed) {
        New-Item -ItemType Directory -Force (Split-Path $up) | Out-Null
        [System.IO.File]::WriteAllText($up, ([ordered]@{ task = $T.Id; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); why = $Why; line = $c.Line.Trim() } | ConvertTo-Json -Compress), $utf8)
    } elseif (Test-Path -LiteralPath $up) { Remove-Item -LiteralPath $up -Force -ErrorAction SilentlyContinue }
    Add-RunLog $S $n $T.Id $(if ($c.Failed) { 'commit do fechamento falhou → o next tenta de novo' } else { 'commit do fechamento' }) ($c.Line.Trim() -replace '^commit:\s*', '') $(if ($c.Sha) { $c.Sha } else { "sprints/$n/handoff/$($T.Id)-uncommitted.json" })
    return $c
}
# v3.59.2 (R12; no garden, a consolidação do sprint 5 ficou "feita" com o SDD do Arquiteto sem commit há 5 dias, parte dele
# dentro do commit da T-079, e os 4 pedidos ao PO nunca aplicados — o RF-MAN-02 segue dizendo "um canteiro por vez" com o
# manejo em vários canteiros construído): o docs-consolidation.md é lido em duas tabelas — "## Aplicado pelo Arquiteto" e
# "## Pedidos aos donos" (roles/architect/templates/docs-consolidation.md) — e o next confere no git, aciona os donos e
# versiona. O estado mecânico fica em sprints/<n>/.docs-check.json (do script; ninguém edita).
function Get-ConsolidationRows([string]$Text) {
    $sec = ''; $hasArch = $false; $arch = @(); $req = @()
    foreach ($line in ($Text -split "`r?`n")) {
        if ($line -match '^##\s+(.+?)\s*$') {
            $h = $Matches[1]
            $sec = if ($h -match '(?i)^Aplicado pelo Arquiteto') { 'arch' } elseif ($h -match '(?i)^Pedidos aos donos') { 'req' } else { '' }
            if ($sec -eq 'arch') { $hasArch = $true }
            continue
        }
        if (-not $sec -or $line -notmatch '^\s*\|') { continue }
        $cells = @($line.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
        if (-not $cells.Count -or $cells[0] -match '^:?-{2,}' -or $cells[0] -match '(?i)^documento$') { continue }
        # Todo caminho entre crases da 1ª célula; nome solto ("`changelog.md`") herda a pasta do primeiro.
        $paths = @(); $dir = ''
        foreach ($m in [regex]::Matches($cells[0], '`([^`]+)`')) {
            $p = ($m.Groups[1].Value -replace '\\', '/').Trim()
            $p = ($p -replace '\s+§.*$', '' -replace '\s*\(.*$', '' -replace ':\d+.*$', '' -replace '#.*$', '').Trim()
            if ($p -notmatch '\.\w{1,6}$') { continue }
            if ($p -notmatch '/') { if ($dir) { $p = "$dir/$p" } else { continue } } elseif (-not $dir) { $dir = ($p -replace '/[^/]+$', '') }
            if ($p -match '^\.team-project/') { continue }   # o registro do time não é documento do produto
            $paths += $p
        }
        foreach ($p in $paths) {
            if ($sec -eq 'arch') { $arch += $p }
            else { $req += [pscustomobject]@{ Path = $p; Owner = ([string]$cells[-1] -replace '[*_`]', '').Trim() } }
        }
    }
    return @{ HasArch = $hasArch; Arch = @($arch | Select-Object -Unique); Req = @($req) }
}
function Get-DocsCheck([string]$S) {
    $p = Join-Path $S '.docs-check.json'
    # v3.67.0: sdd_redo (o Arquiteto chamado uma vez para pôr na consolidação as linhas da Task do SDD) e revert (a reversão
    # da História rejeitada na Review: História → etapa feita, 'arch' · 'po' · 'commit').
    $o = @{ arch_redo = ''; format_redo = ''; base = @{}; dispatched = @{}; gaps_logged = ''; commit = ''; arch_gaps = @(); sdd_redo = ''; revert = @{} }
    if (Test-Path -LiteralPath $p) {
        try {
            $j = Read-Text $p | ConvertFrom-Json
            foreach ($k in 'arch_redo', 'format_redo', 'gaps_logged', 'commit', 'sdd_redo') { if ($j.PSObject.Properties[$k]) { $o[$k] = [string]$j.$k } }
            if ($j.PSObject.Properties['arch_gaps']) { $o.arch_gaps = @($j.arch_gaps | ForEach-Object { [string]$_ }) }
            if ($j.base) { foreach ($b in $j.base.PSObject.Properties) { $o.base[$b.Name] = [string]$b.Value } }
            if ($j.dispatched) { foreach ($b in $j.dispatched.PSObject.Properties) { $o.dispatched[$b.Name] = [string]$b.Value } }
            if ($j.PSObject.Properties['revert'] -and $j.revert) { foreach ($b in $j.revert.PSObject.Properties) { $o.revert[$b.Name] = [string]$b.Value } }
        } catch { }
    }
    return $o
}
function Set-DocsCheck([string]$S, $State) { [System.IO.File]::WriteAllText((Join-Path $S '.docs-check.json'), ($State | ConvertTo-Json -Depth 4 -Compress), $utf8) }
function Get-DocHash([string]$Path) {
    $full = Join-Path $Root $Path
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { return '' }
    $ErrorActionPreference = 'Continue'
    return ([string](& git -C $Root hash-object -- $full 2>$null)).Trim()
}
# O documento mudou no sprint: alteração pendente no disco ou commit desde o início do sprint (1ª linha do run-log.md).
function Test-DocChangedInSprint([string]$Path, [string]$Since) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $Path) -PathType Leaf)) { return $false }
    $ErrorActionPreference = 'Continue'
    if (@(& git -C $Root status --porcelain -- ":(literal)$Path" 2>$null | Where-Object { $_ }).Count) { return $true }
    if (-not $Since) { return $false }
    return [bool]@(& git -C $Root log "--since=$Since" --format=%h -- ":(literal)$Path" 2>$null | Where-Object { $_ }).Count
}
function Get-SprintStart([string]$S) {
    $rl = Join-Path $S 'run-log.md'
    if (Test-Path -LiteralPath $rl) { $m = [regex]::Match((Read-Text $rl), '(?m)^\|\s*(\d{4}-\d{2}-\d{2} \d{2}:\d{2})\s*\|'); if ($m.Success) { return $m.Groups[1].Value } }
    try { return (Get-Item -LiteralPath $S).CreationTime.ToString('yyyy-MM-dd HH:mm') } catch { return '' }
}
# v3.60.0: base das linhas da ficha — o código a que elas se referem. A da Planning é o último commit antes do início do
# sprint; a ficha corrigida no run (caminho ou faixa) passa a valer pelo commit do momento da correção, gravado em
# sprints/<n>/.ficha-base.json. '' sem git: as linhas valem como estão.
function Get-FichaBase([string]$S, [string]$Id) {
    $ErrorActionPreference = 'Continue'
    $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    $sf = Join-Path $S '.ficha-base.json'
    if (Test-Path -LiteralPath $sf) { try { $o = Read-Text $sf | ConvertFrom-Json; if ($o.$Id) { return [string]$o.$Id } } catch { } }
    $st = Get-SprintStart $S
    if (-not $st) { return '' }
    $b = "$(& git -C $Root rev-list -1 "--before=$st" HEAD 2>$null)"
    if ($LASTEXITCODE -ne 0) { return '' }
    return $b.Trim()
}
function Set-FichaBase([string]$S, [string]$Id) {
    $ErrorActionPreference = 'Continue'
    $h = "$(& git -C $Root rev-parse HEAD 2>$null)".Trim()   # "$(…)": sem saída do git, texto vazio (o [string] dava $null no 5.1)
    if ($LASTEXITCODE -ne 0 -or -not $h) { return }
    $sf = Join-Path $S '.ficha-base.json'; $o = [ordered]@{}
    if (Test-Path -LiteralPath $sf) { try { (Read-Text $sf | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $o[$_.Name] = $_.Value } } catch { } }
    $o[$Id] = $h
    [System.IO.File]::WriteAllText($sf, ($o | ConvertTo-Json -Compress), $utf8)
}
# Commit próprio da consolidação: só os documentos citados nas duas tabelas, nunca .team-project/. @{ Line; Sha }.
function Save-DocsCommit([string[]]$Paths, [string]$n) {
    $ErrorActionPreference = 'Continue'
    $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
    if ($LASTEXITCODE -ne 0) { return @{ Line = '  commit da consolidação: projeto sem git — os documentos ficam no disco'; Sha = '' } }
    $ps = @($Paths | Where-Object { $_ -and $_ -notmatch '^\.team-project(/|$)' } | Select-Object -Unique)
    foreach ($f in $ps) { $null = & git -C $Root add -A -- ":(literal)$f" 2>$null }
    $staged = @(& git -C $Root diff --cached --name-only -- @($ps | ForEach-Object { ":(literal)$_" }) 2>$null | Where-Object { $_ })
    if (-not $staged.Count) { return @{ Line = "  commit da consolidação: nada pendente — os documentos do sprint $n já estão versionados"; Sha = '-' } }
    $mf = [System.IO.Path]::GetTempFileName()
    try {
        [System.IO.File]::WriteAllText($mf, "docs(sdd): consolidação dos documentos vivos do sprint $n`n`nArquiteto e donos (R12, .team-project/sprints/$n/docs-consolidation.md): $($staged -join ', ')`n", $utf8)
        $o = & git -C $Root commit -q -F $mf -- @($staged | ForEach-Object { ":(literal)$_" }) 2>&1 | Out-String
        $code = $LASTEXITCODE
    } finally { Remove-Item -LiteralPath $mf -Force -ErrorAction SilentlyContinue }
    if ($code -ne 0) { return @{ Line = "  commit da consolidação: falhou ($(($o -replace '\s+', ' ').Trim())) — os documentos seguem no disco; reporte na Review"; Sha = '' } }
    $sha = ([string](& git -C $Root rev-parse --short HEAD 2>$null)).Trim()
    return @{ Line = "  commit da consolidação: $sha ($($staged.Count) documento(s): $(($staged | Select-Object -First 6) -join ', ')$(if ($staged.Count -gt 6) { ' …' }))"; Sha = $sha }
}
# v3.52 (R29, parada (f)): Task fechada = ponto seguro. O marcador libera o fim de turno na G20; o próximo start o apaga.
function Set-SafePoint($T, [string]$n) {
    $o = [ordered]@{ task = $T.Id; sprint = $n; desde = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') }
    [System.IO.File]::WriteAllText((Join-Path $tp '.safe-point'), ($o | ConvertTo-Json -Compress), $utf8)
}

# Marcador pelo mark.ps1 (v3.51.4): devolve a linha do mark, ou $null se ele recusou (a Task já estava lá).
function Set-Mark([string]$Id, [string]$To, [string]$By, [string]$Reopen = '') {
    $a = @('-Task', $Id, '-To', $To, '-By', $By, '-Root', $Root); if ($Reopen) { $a += @('-Reopen', $Reopen) }
    $r = Invoke-Child 'mark.ps1' $a
    if ($r.Code -eq 0) { return (($r.Out -split "`r?`n") | Where-Object { $_ -match '^mark:' } | Select-Object -First 1) }
    return $null
}
# v3.64.2 (sprint 6 do projeto piloto, Q-S6e): a Task que saiu de 🔴 por uma decisão do stakeholder que muda o plano
# (mark.ps1 -Reopen replan) deixa handoff/<ID>-replan.md. Enquanto o plano não é regravado depois dele, ela não constrói: o
# Arquiteto emenda primeiro. No piloto, "Ajustar a espera — o Arquiteto ajusta" foi direto ao dev, que repetiu o verify que já
# tinha caído três vezes, com o plano ainda proibindo mexer no karma.conf.js.
function Get-ReplanState($T, [string]$S) {
    $mf = Join-Path $S "handoff/$($T.Id)-replan.md"
    if (-not (Test-Path -LiteralPath $mf)) { return $null }
    $pf = Get-PlanFull $T $S
    $amended = [bool]($pf -and (Get-Item -LiteralPath $pf).LastWriteTime -gt (Get-Item -LiteralPath $mf).LastWriteTime)
    return [pscustomobject]@{ Marker = $mf; Plan = $pf; Amended = $amended }
}
# v3.60.1 (sprint 6 do garden, T-090): a decisão "provar por teste" é aplicada pelo script, inteira, numa chamada. No garden a
# sessão gravou a decisão no quadro e no README, mas o plano (que manda nos cenários desde a v3.56.0) seguiu com SC-264/265
# no aparelho: o accept rodou de novo, parou de novo e a decisão foi pedida ao stakeholder outra vez; depois a sessão não
# sabia se podia tirar a Task de 🔴. Aqui: os cenários de tela da Task viram "(teste)" no **Cenários:** do plano e na coluna
# do quadro, a linha **Prova no aparelho pendente:** fica no plano, a Task entra na lista da validação do sprint
# (sprints/<n>/device-pending.md — o QA confere no aparelho ou registra a dívida), 🔴 volta a 🟨 e a rota ao stakeholder sai.
function Invoke-ProveByTest($T, [string]$Because, [string]$By) {
    $lines = @(); $ids = @($T.Scenarios)
    $pf = Get-PlanFull $T $S
    if ($pf) {
        $pt = Read-Text $pf
        $cm = [regex]::Match($pt, '(?m)^\*\*Cen[áa]rios:\*\*[^\r\n]*')
        if ($cm.Success) {
            $ids = @(Get-ScenarioIds $cm.Value -TargetOnly)
            $nl = $cm.Value; foreach ($id in $ids) { $nl = [regex]::Replace($nl, "\b$([regex]::Escape($id))\b(?!\s*\((?i:teste)\))", "$id (teste)") }
            $pend = "**Prova no aparelho pendente:** $(if ($ids.Count) { $ids -join ', ' } else { '—' }) — $Because ($(Get-Date -Format 'yyyy-MM-dd') · $By); provados pelos testes do plano, a conferência no aparelho é da validação do sprint (sprints/$n/device-pending.md)"
            $pt2 = $pt.Substring(0, $cm.Index) + $nl + $pt.Substring($cm.Index + $cm.Length)
            $pm = [regex]::Match($pt2, '(?m)^\*\*Prova no aparelho pendente:\*\*[^\r\n]*')
            if ($pm.Success) { $pt2 = $pt2.Substring(0, $pm.Index) + $pend + $pt2.Substring($pm.Index + $pm.Length) }
            else { $at = $cm.Index + $nl.Length; $pt2 = $pt2.Substring(0, $at) + "`n" + $pend + $pt2.Substring($at) }
            if ($pt2 -ne $pt) { [System.IO.File]::WriteAllText($pf, $pt2, $utf8); $lines += "plano: $(if ($ids.Count) { ($ids -join ', ') + ' → (teste)' } else { 'sem cenário de tela' }) e a linha **Prova no aparelho pendente:**" }
        }
    }
    # A coluna Cenários do quadro, só na linha da Task.
    $bIds = @(@($ids) + @($T.BacklogScenarios | ForEach-Object { ([string]$_ -split '\s')[0] } | Where-Object { $_ -match '^SC-' }) | Select-Object -Unique)
    if (Set-BoardTestScenarios $T.Id $bIds) { $lines += "quadro: coluna Cenários da $($T.Id) com (teste)" }
    # A lista da validação do sprint.
    $dp = Join-Path $S 'device-pending.md'
    if (-not (Test-Path -LiteralPath $dp)) { [System.IO.File]::WriteAllText($dp, "# Prova no aparelho pendente — S$n`n> Gravado pelo run.ps1 prove. A Task fechou provada pelos testes do plano; o QA confere cada linha no aparelho na validação do sprint (ou registra a dívida no validation.md).`n`n| Task | Cenários | Motivo | Decidido por | Quando |`n|---|---|---|---|---|`n", $utf8) }
    $cellF = { param($x) (([string]$x -replace '\|', '/') -replace '\s+', ' ').Trim() }
    if (-not ((Read-Text $dp) -match "(?m)^\|\s*$([regex]::Escape($T.Id))\s*\|")) {
        [System.IO.File]::AppendAllText($dp, "| $($T.Id) | $(if ($ids.Count) { $ids -join ', ' } else { '—' }) | $(& $cellF $Because) | $(& $cellF $By) | $(Get-Date -Format 'yyyy-MM-dd HH:mm') |`n", $utf8)
        $lines += "validação: $($T.Id) em sprints/$n/device-pending.md"
    }
    if ($T.Mark -eq $redMk) { $mo = Set-Mark $T.Id 'build' 'SM (prova por teste)' 'resume'; if ($mo) { $lines += $mo } }   # o script já aplicou a decisão no plano
    Add-RunLog $S $n $T.Id "prova por teste: $(if ($ids.Count) { ($ids -join ', ') + ' (teste)' } else { 'nenhum cenário de tela' }); a conferência no aparelho vai à validação do sprint" "$Because — decidido por $By" "sprints/$n/device-pending.md"
    Set-AskRoute $Root '' -Because 'decidido: a Task se prova por teste (run.ps1 prove)'
    return $lines
}
# Coluna Cenários do quadro, só na linha da Task: cada id de $Ids sem "(teste)" ganha o sufixo. $true se mudou o arquivo.
# (Era o miolo do Invoke-ProveByTest; v3.67.4: o next também o usa para a declaração "(teste)" do QA no .scn.)
function Set-BoardTestScenarios([string]$TaskId, [string[]]$Ids) {
    if (-not @($Ids).Count) { return $false }
    $bp = Join-Path $S 'sprint-backlog.md'
    $lk = Enter-FileLock $bp
    try {
        $bl = @((Read-Text $bp) -split "`r?`n"); $col = -1; $chg = $false
        for ($i = 0; $i -lt $bl.Count; $i++) {
            $ln = [string]$bl[$i]
            if (-not $ln.TrimStart().StartsWith('|')) { $col = -1; continue }
            $parts = $ln -split '(?<!\\)\|'
            if ((Clean-Cell $parts[1]) -eq 'ID') { $col = -1; for ($k = 1; $k -lt $parts.Count; $k++) { if ((Clean-Cell $parts[$k]) -match '^Cen[áa]rios') { $col = $k; break } }; continue }
            if ($col -lt 0 -or $col -ge $parts.Count -or $parts[1] -match '~~' -or $parts[1] -notmatch "(?<![\w-])$([regex]::Escape($TaskId))(?![\w-])") { continue }
            $c0 = $parts[$col]; $c1 = $c0
            foreach ($id in $Ids) { $c1 = [regex]::Replace($c1, "\b$([regex]::Escape($id))\b(?!\s*\((?i:teste)\))", "$id (teste)") }
            if ($c1 -ne $c0) { $parts[$col] = $c1; $bl[$i] = $parts -join '|'; $chg = $true }
        }
        if ($chg) { [System.IO.File]::WriteAllText($bp, ($bl -join "`n"), $utf8) }
        return $chg
    } finally { Exit-FileLock $lk $bp }
}
# Estimativa do que falta (v3.51.4, note.md item 11): o consumo medido do sprint (G16) por Task fechada × as Tasks abertas.
# Piso: não inclui a sessão principal. Sem Task fechada, só o gasto até aqui.
function Get-RunEstimate {
    $up = Join-Path $tp 'usage.jsonl'; if (-not (Test-Path -LiteralPath $up)) { return $null }
    $dest = ".team-project/sprints/$n/consumption.md"
    $rows = @(foreach ($l in [System.IO.File]::ReadAllLines($up, $utf8)) { if ($l.IndexOf($dest) -lt 0) { continue }; try { $o = $l | ConvertFrom-Json; if ([string]$o.dest -eq $dest) { $o } } catch { } })
    if (-not $rows.Count) { return $null }
    $tok = ($rows | Measure-Object processed -Sum).Sum; $sec = ($rows | Measure-Object duration_s -Sum).Sum
    $doneIds = @($tasks | Where-Object { $_.Mark -eq $E.Done } | ForEach-Object { $_.Id })
    $openN = @($tasks | Where-Object { $_.Mark -ne $E.Done -and $_.Mark -ne $redMk }).Count
    $fmt = { param($t) '{0:N1} mi' -f ($t / 1e6) }
    $s = "CONSUMO DO SPRINT (medido, sem a sessão): $(& $fmt $tok) tokens · $([int]($sec / 60)) min em $($rows.Count) rodada(s)"
    if ($doneIds.Count -and $openN) {
        $per = $tok / $doneIds.Count; $perS = $sec / $doneIds.Count
        $s += " · por Task fechada ≈ $(& $fmt $per) · $([int]($perS / 60)) min → as $openN aberta(s) ≈ $(& $fmt ($per * $openN)) · $([int]($perS * $openN / 60)) min. Pausa segura: entre Tasks ($(Get-RunbookRef 'Pausa segura'))"
    }
    return $s
}
# v3.52.2 (note.md item 11, C6): "**Veredito (rodada 2):**" também vale, e vale a ÚLTIMA ocorrência do arquivo — o next
# só lia "**Veredito:**" exato e voltava a pedir "julgar (QA)" em laço.
function Get-VerdictOf([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $ms = @([regex]::Matches((Read-Text $Path), '(?m)^\*\*Veredito[^*\r\n]*:\*\*(.*)$')); if (-not $ms.Count) { return '' }
    $mk = Get-VerdictMark $ms[$ms.Count - 1].Groups[1].Value; if ($mk) { return $mk } else { return '' }
}
# Aceite com dívida (C6): "**Decisão do PO:** aceito com dívida — <motivo e onde a dívida está>", escrita pela sessão.
function Test-PoDebt([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    return ((Read-Text $Path) -match '(?m)^\*\*Decis[ãa]o do PO:\*\*\s*aceit[oa] com d[íi]vida\s*[—–-]\s*\S')
}

# v3.52.3 (note.md item 10): a rota do 🔺 GAP e a queda de ambiente vão ao run-log.md pelo próprio done — no sprint 4 do
# garden o executor não escreveu nenhuma, e o registro do sprint ficou com uma linha só. Modelo: templates/run-log.md.
function Add-RunLog([string]$S, [string]$n, [string]$Item, [string]$Decision, [string]$Why, [string]$Evidence) {
    $p = Join-Path $S 'run-log.md'
    if (-not (Test-Path -LiteralPath $p)) {
        [System.IO.File]::WriteAllText($p, "# Registro de decisões do run — S$n`n> DOCUMENTO VIVO até o fechamento do sprint/bloco · Dono: SM · Escritores: a sessão que orquestra e o executor de Task (só as linhas da Task dele)`n`n| Quando | Item | Decisão | Porquê | Evidência |`n|---|---|---|---|---|`n", $utf8)
    }
    $cell = { param($x) $t = (([string]$x -replace '\|', '/') -replace '\s+', ' ').Trim(); if ($t.Length -gt 160) { $t.Substring(0, 160) + '…' } else { $t } }
    $row = "| $(Get-Date -Format 'yyyy-MM-dd HH:mm') | $Item | $(& $cell $Decision) | $(& $cell $Why) | $(& $cell $Evidence) |"
    [System.IO.File]::AppendAllText($p, "$row`n", $utf8)
    $script:RunLogRows += [pscustomobject]@{ Path = $p; Row = $row }   # v3.70.3: a porta única corrige a linha se reter a rota (Update-HeldRunLog)
}

# Agente que parou sem SubagentStop (v3.52.3, note.md item 9): a G16 roda por ele, a partir do transcript. stdin em UTF-8 (o
# pipe do 5.1 manda ASCII e o acento do caminho do perfil virava "?"). A G16 grava só o que ainda não mediu (calls_total).
function Measure-CutAgent($Rc) {
    $hook = Join-Path $PSScriptRoot '..\..\hooks\subagent-stop.ps1'
    $hin = [ordered]@{ hook_event_name = 'SubagentStop'; agent_id = [string]$Rc.agent_id; agent_type = [string]$Rc.type; agent_transcript_path = [string]$Rc.transcript; transcript_path = [string]$Rc.session_transcript; cwd = $Root } | ConvertTo-Json -Compress
    # Protocolo de espera (v3.57.0): Invoke-Bounded (lib.ps1). Antes, o ReadToEnd() vinha antes do WaitForExit(60000) e o prazo
    # nunca valia: hook travado prendia o run.ps1 para sempre.
    try { $null = Invoke-Bounded $Root "& '$($hook -replace "'", "''")'" 60 -Env @{ CLAUDE_PROJECT_DIR = $Root } -InputText $hin } catch { }
    Out "  consumo: $(([string]$Rc.type) -replace '^.*:', '') $(if ($Rc.work) { [string]$Rc.work }) medido pelo transcript (parou sem SubagentStop)"
}

# v3.53.6 (sprint 5 do garden, item 1): plano da Task acima do teto (plan.ps1 regra 22 reprova) — o do quadro, o que o
# Arquiteto deixou em plan/<ID>-*.md sem a sessão gravar a coluna Plano, ou o do plano externo devolvido (pack/review/). O
# tamanho é o estado: sem marcador novo. @{ Path; Rel; Kb } ou $null.
function Get-OversizedPlan($T) {
    $c = @(); $pf = Get-PlanFull $T $S; if ($pf) { $c += $pf }
    $c += @(Get-ChildItem -LiteralPath (Join-Path $S 'plan') -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match ('^' + [regex]::Escape($T.Id) + '-.*\.md$') } | ForEach-Object { $_.FullName })
    $c += (Join-Path $S "pack/review/$($T.Id)-plan.md")
    foreach ($f in @($c | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { continue }
        $kb = (Get-PlanCoreKb (Read-Text $f)).Kb   # v3.60.1: as decisões de 🔺 GAP não contam para o teto
        if ($kb -gt $script:PlanMaxKb) { $fn = $f -replace '\\', '/'; $ix = $fn.LastIndexOf('/.team-project/'); return @{ Path = $f; Rel = $(if ($ix -ge 0) { $fn.Substring($ix + 1) } else { $fn }); Kb = $kb } }
    }
    return $null
}
# Divisão da Task por uma instância curta do Arquiteto (v3.53.2: ficha com Arquivos previstos acima do teto; v3.53.6, item 1:
# plano acima de 30 KB — os blocos do plano grande são a base da divisão, para o trabalho não se perder). $F = ficha ou $null.
# v3.76.0: o arquivo da quebra onde a ficha está (S<n>.md ou S<n>-<parte>.md, Get-BreakdownFiles); sem ficha, o S<n>.md.
function Get-FichaRel($F) { if ($F -and $F.Path) { return ".team-project/architect/breakdown/$(Split-Path ([string]$F.Path) -Leaf)" }; return ".team-project/architect/breakdown/S$n.md" }
function Write-SplitAction($t, [string]$Story, $F, $Big) {
    $bdRel = Get-FichaRel $F
    # IDs novos: sufixo de uma letra (TaskIdRe), livres no quadro; a Task dividida não empresta o seu.
    $base = $t.Id -replace '[a-z]$', ''; $taken = @($tasks | ForEach-Object { $_.Id }) + $t.Id
    $newIds = @([char[]]'abcdefghijklmnopqrstuvwxyz' | ForEach-Object { "$base$_" } | Where-Object { $taken -notcontains $_ } | Select-Object -First 2)
    $mx = $script:FichaMaxFiles
    if (-not $Big) {
        # v3.77.0: o teto conta receitas — a série válida conta 1; a série acima de quality.seriesMax também divide.
        $units = Get-FichaUnits $F; $vs = @(Get-FichaValidSeries $F); $sx = Get-SeriesMax $Root
        $bigS = @($vs | Where-Object { $_.N -gt $sx }); $noCrit = @(@($F.Series) | Where-Object { $_ -and -not $_.Criterion })
        $why = if ($bigS.Count) { "a série '$($bigS[0].Recipe)' tem $($bigS[0].N) arquivos (máximo $sx por série, quality.seriesMax)" }
               elseif ($vs.Count) { "a ficha prevê $($F.Planned) arquivos, $units contando cada série como 1 (máximo $mx)" }
               else { "a ficha prevê $($F.Planned) arquivos (máximo $mx)" }
        $how = if ($bigS.Count) { "Divida a série em duas Tasks, cada uma com a sua **Série:** até $sx arquivos, ou faça dela um **Comandos implicados:** (o script que aplica a receita, rodado uma vez) e deixe na Task a conferência. " } else { '' }
        $nc = if ($noCrit.Count) { ' A **Série:** sem o critério (critério: `<comando>`) não conta como série (conta arquivo por arquivo): se a mudança é a mesma receita em todos, acrescente o critério que um comando confere, em vez de dividir.' } else { '' }
        Out "PRÓXIMA AÇÃO: dividir a $($t.Id) antes do plano — $why (Arquiteto, instância curta)"
        Say "$(Get-RunLabel $t.Id) é grande demais para uma entrega só; o arquiteto vai dividi-la em partes menores, sem mudar o que foi combinado."
        Out "  $(Get-AgentLine 'architect')"
        Out ("  prompt: `"A ficha da $($t.Id) em ${bdRel}: ${why}.$nc $how" + "Divida-a em $($newIds -join ', ') (e a letra seguinte, se precisar de mais) no próprio $bdRel, dentro da História ${Story}: uma linha da tabela e uma ficha por Task nova, cada ficha com **Arquivos previstos:** até $mx (a **Série:** com critério conta 1), a dependência entre elas na coluna Depende de, e retire a ficha da $($t.Id). O escopo da História não muda (R2). Não escreva plano. Volte em até 8 linhas: as Tasks novas, o título, a estimativa de cada uma (somando a da $($t.Id)) e a dependência.`"")
        Out "  depois: a sessão troca a linha da $($t.Id) no Sprint Backlog pelas Tasks novas, transcritas do breakdown (mesma História), e roda run.ps1 next"
        return
    }
    $where = if ($F) { "No próprio ${bdRel}, dentro da História ${Story}: uma linha da tabela e uma ficha por Task nova, cada ficha com **Arquivos previstos:** até $mx e a linha **Base:** ``$($Big.Rel)`` — passos 1, 2, 3, 5 (ou blocos 1-2): os números da §4 que ela herda, nessa forma, que o run.ps1 next lê para gravar o plano dela a partir deste (v3.75.0); a dependência entre elas na coluna Depende de; retire a ficha da $($t.Id)." } else { "A $($t.Id) não tem ficha no breakdown: volte com, por Task nova, o título, a estimativa (somando a da $($t.Id)), a dependência e os blocos ou passos do plano que ela herda." }
    $plx = Get-RunPlanner $Root
    Out "PRÓXIMA AÇÃO: dividir a $($t.Id) — o plano dela tem $($Big.Kb) KB (teto $($script:PlanMaxKb) KB, regra 22): Task grande; os blocos do plano são a base da divisão (Arquiteto, instância curta)"
    Say "$(Get-RunLabel $t.Id) é grande demais para uma entrega só; o arquiteto vai dividi-la em partes menores, sem mudar o que foi combinado."
    Out "  $(Get-AgentLine 'architect')"
    Out "  prompt: `"O plano da $($t.Id) (``$($Big.Rel)``, $($Big.Kb) KB) passou do teto de $($script:PlanMaxKb) KB e reprovou no plan.ps1 (regra 22): a Task é grande demais para uma construção. Divida-a em $($newIds -join ', ') (e a letra seguinte, se precisar de mais) usando os blocos — ou grupos de passos — desse plano como base: cada Task nova herda blocos inteiros, com os arquivos e os testes deles, e o que já está decidido no plano não se decide de novo. Do plano, leia o cabeçalho e os títulos dos blocos e passos (Grep '^#{2,4} '); não o reescreva nem o corte. $where O escopo da História não muda (R2). Não escreva plano: $(if ($F -and (Get-RunSetting $Root 'splitPlanCopy') -ne $false) { 'o run.ps1 next grava o plano de cada Task nova a partir deste, pelos passos da **Base:**, e outro Arquiteto só o ajusta' } else { 'cada Task nova ganha o seu no run.ps1 next' }). Volte em até 8 linhas: as Tasks novas, o título, a estimativa de cada uma e a dependência.`""
    Out "  depois: a sessão troca a linha da $($t.Id) no Sprint Backlog pelas Tasks novas$(if ($F) { ', transcritas do breakdown' }) (mesma História, coluna Plano sem link; quem dependia da $($t.Id) passa a depender da última Task nova — o next já lê a $($t.Id) ausente como todas as Tasks novas) e roda run.ps1 next; o plano grande fica no disco como base (não o apague)$(if ($plx -and @($plx.Tasks).Count -and (Test-ExternalTask $plx $t.Id)) { " · plano externo com a lista do piloto: as Tasks novas entram em guards.json → run.tasks (stakeholder)" })"
}

# v3.76.0 (melhorias/plano-lote-de-planos.md, Entrega A): os planos de um grupo de Tasks cujas fichas leem o mesmo código,
# numa instância do Arquiteto (regra 25). O recorte do grupo traz a ficha de cada Task (o contrato do plano dela), os trechos
# que as fichas apontam — copiados uma vez para todas —, os digests e o guia uma vez. $Members: @{ T; F } na ordem de escrita.
function Write-PlanGroupAction($Members, $Grp, [string]$Story, $Limits, [string[]]$Rest) {
    $Members = @($Members); $seed = $Members[0]
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    $ids = @($Members | ForEach-Object { $_.T.Id })
    $files = @($Members | ForEach-Object { Get-FichaRel $_.F } | Select-Object -Unique); $fl = @($files | ForEach-Object { '`' + $_ + '`' }) -join ', '
    $card = "# Grupo de planos — $($ids -join ', ') (v3.76.0)`n`n> Gerado pelo ``run.ps1 next`` para o Arquiteto do grupo, a partir de $fl. A fonte é o breakdown: não edite aqui.`n> As fichas abaixo leem o mesmo código; os trechos vêm uma vez, no fim. Contexto estimado do grupo: ~$([Math]::Round($Grp.Tokens / 1000)) mil tokens (teto $([Math]::Round($Limits.Context / 1000)) mil).`n"
    if (@($Grp.Common).Count) { $card += "> Leitura comum: " + (@($Grp.Common | ForEach-Object { '`' + $_ + '`' }) -join ' · ') + "`n" }
    $commons = @($Members | ForEach-Object { [string]$_.F.Common } | Where-Object { $_ } | Select-Object -Unique)
    if ($commons.Count) { $card += "`n" + ($commons -join "`n`n") + "`n" }
    $pit = @()
    foreach ($m in $Members) {
        $deps = @($m.T.Deps | ForEach-Object { $d = $_; $dt = @($tasks | Where-Object { $_.Id -eq $d }) | Select-Object -First 1; if ($dt -and (Get-PlanFull $dt $S)) { ".team-project/sprints/$n/$($dt.Plan)" } })
        $card += "`n---`n`n## $($m.T.Id) — $($m.T.Title)`n`n" + ([string]$m.F.Body -replace '(?m)^###\s+Ficha', '### Ficha') + "`n"
        foreach ($dp in $deps) { $card += "`n### Plano da dependência — resumo de ``$dp```n`n" + (Get-PlanSummary (Join-Path $Root $dp)) + "`n" }
        $qm = ''; try { $qm = Get-QmFichaDigest $Root $m.F } catch { $qm = "`n## Medidas — régua de qualidade (v3.69.1)`n`n(não medidas: $($_.Exception.Message))`n" }
        $card += ($qm -replace '(?m)^## ', '### ')
        $pd = Get-StackPitfallDigest $Root $n $m.T.Id; if ($pd -and $pit -notcontains $pd) { $pit += $pd }
    }
    # os trechos de todas as fichas, cada faixa uma vez (Get-FichaExcerpts junta as sobrepostas), com teto proporcional
    $all = [pscustomobject]@{ CodeRefs = @($Members | ForEach-Object { @($_.F.CodeRefs) }); SourceRefs = @($Members | ForEach-Object { @($_.F.SourceRefs) }) }
    $capWas = $script:FichaExcerptMaxKb; $script:FichaExcerptMaxKb = $capWas * [Math]::Min(3, $Members.Count)
    try { $exc = Get-FichaExcerpts $Root $all (Get-FichaBase $S $seed.T.Id) } finally { $script:FichaExcerptMaxKb = $capWas }
    $guide = Get-PlanGuide
    $card += "`n---`n" + (Get-DecisionsDigest $Root $n) + (Get-KnowledgeDigest $Root) + ($pit -join '') + $exc + $guide
    $cardRel = ".team-project/sprints/$n/handoff/$($seed.T.Id)-grupo.md"
    [System.IO.File]::WriteAllText((Join-Path $Root $cardRel), $card, $utf8)
    $lab = if (Test-NoStoryGroup $Story) { 'itens sem História' } else { "História $Story" }
    Out "PRÓXIMA AÇÃO: preparo da construção — planos de $($ids -join ', ') ($lab) num grupo do Arquiteto: as fichas leem o mesmo código (regra 25; contexto estimado ~$([Math]::Round($Grp.Tokens / 1000)) mil de $([Math]::Round($Limits.Context / 1000)) mil)"
    Say "Planejando $($ids.Count) tarefas parecidas de uma vez: o arquiteto está escrevendo o passo a passo da construção de cada uma."
    Out "  $(Get-AgentLine 'architect')"
    $list = @($Members | ForEach-Object { "$($_.T.Id) — $($_.T.Title)" }) -join '; '
    $open = if ($guide) { "Abra o grupo $cardRel e o .team-project/architect/context.md, os dois na mesma chamada: o grupo traz a ficha de cada Task (o contrato do plano dela), os trechos do código e das fontes que as fichas apontam, copiados uma vez para todas, com o número das linhas, e o guia de escrita do plano. Escreva a partir dele, sem abrir o template inteiro nem reler os arquivos copiados" } else { "Abra o grupo $cardRel, o template `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/implementation-plan.md e o .team-project/architect/context.md: o grupo traz a ficha de cada Task e os trechos que elas apontam" }
    Out "  prompt: `"Escreva os Planos de Implementação de $list, um arquivo por Task em .team-project/sprints/$n/plan/<T-ID>-<slug>.md, no template enxuto, nesta ordem (a dependência vem antes). $open. O que é só de uma Task, abra quando chegar nela, numa chamada só, e registre na linha **Li além da ficha:** do plano dela. Cada plano segue a sua ficha: a leitura é comum, as decisões não — não copie passo de um plano para outro sem que a ficha peça, e use os nomes comuns de cada ficha literalmente. O plano fica como sair: não o corte por tamanho (regra 22) — acima de $($script:PlanMaxKb) KB o plan.ps1 reprova e a Task se divide; volte dizendo 'tamanho' para ela, sem corrigir. Não abra o plan.ps1 nem plano de outro sprint: rode plan.ps1 em cada plano e corrija pelo que ele imprime. A sessão atualiza a coluna Plano do quadro. Volte em até 15 linhas, uma por Task.`""
    Out "  depois: plan.ps1 -Plan <caminho> de cada plano (exit 1 volta à mesma instância se ela respondeu há menos de 5 min; senão instância nova) e run.ps1 next — se o grupo parar no meio (cota, erro), o next agrupa de novo as Tasks que ficaram sem plano$(if (@($Rest).Count) { "; faltam $(@($Rest) -join ', ')" })"
}

# v3.53.6 (sprint 5 do garden, item 2): os passos do plano que faltam, do ponto de retomada ("Parei no passo <n>") em diante —
# até o fim do bloco do passo (o bloco seguinte é de outra instância) ou da §4. Com -Block (ou "bloco <k>" no ponto), procura
# o passo dentro do bloco. Até $MaxBytes; acima, corta numa linha e aponta o resto no plano. @{ Num; Text; Cut } ou $null.
function Get-RemainingSteps([string]$PlanText, [string]$Stop, [string]$Blk, [int]$MaxBytes = 8192) {
    $sm = [regex]::Match($Stop, '(?i)\bpasso\s+(\d+(?:\.\d+)*)'); if (-not $sm.Success) { $sm = [regex]::Match($Stop, '^\s*(\d+(?:\.\d+)*)\b') }
    if (-not $sm.Success) { return $null }
    $num = $sm.Groups[1].Value
    # "4 de 4 — repositório compila, todos os testes passam": entrega terminada, nada a retomar.
    $dm = [regex]::Match($Stop, '(?i)\b(\d+)\s+de\s+(\d+)\b')
    if ($dm.Success -and $dm.Groups[1].Value -eq $dm.Groups[2].Value -and $Stop -notmatch '(?i)\bfalt|pendente|n[ãa]o (rodou|passou|terminei)') { return $null }
    $s4 = [regex]::Match($PlanText, '(?ms)^##\s+4\b[^\r\n]*\r?\n(.*?)(?=^##\s|\z)')
    $scope = if ($s4.Success) { $s4.Groups[1].Value } else { $PlanText }
    $bm = [regex]::Match($Stop, '(?i)\bbloco\s+(\d+)'); $bk = if ($Blk) { $Blk } elseif ($bm.Success) { $bm.Groups[1].Value } else { '' }
    if ($bk) { $b = [regex]::Match($scope, '(?ms)^###\s+Bloco\s+' + [regex]::Escape($bk) + '\b.*?(?=^###\s+Bloco\s|\z)'); if ($b.Success) { $scope = $b.Value } }
    $h = [regex]::Match($scope, '(?m)^#{3,4}\s+Passo\s+' + [regex]::Escape($num) + '(?![\w.])[^\r\n]*')
    if (-not $h.Success) { return $null }
    $rest = $scope.Substring($h.Index)
    $nb = [regex]::Match($rest, '(?m)^###\s+Bloco\s'); if ($nb.Success -and $nb.Index -gt 0) { $rest = $rest.Substring(0, $nb.Index) }
    $rest = $rest.TrimEnd(); $cut = ''
    if ($utf8.GetByteCount($rest) -gt $MaxBytes) {
        $keep = New-Object System.Collections.ArrayList; $size = 0; $lines = @($rest -split "`r?`n"); $i = 0
        for (; $i -lt $lines.Count; $i++) { $sz = $utf8.GetByteCount($lines[$i]) + 1; if ($size + $sz -gt $MaxBytes) { break }; [void]$keep.Add($lines[$i]); $size += $sz }
        $nx = @($lines | Select-Object -Skip $i | Where-Object { $_ -match '^#{3,4}\s+Passo\s' } | Select-Object -First 1)
        $cut = if ($nx.Count) { "a partir de '$($nx[0].Trim('#', ' '))'" } else { 'do meio do último passo citado' }
        $rest = ($keep -join "`n").TrimEnd()
    }
    return @{ Num = $num; Text = $rest; Cut = $cut; Block = $bk }
}

# Cartão de passagem (C2): o estado da Task em ~2 KB, para a instância nova não reler o plano inteiro nem o histórico.
# v3.53.6 (item 2): com ponto de retomada, o cartão leva os passos que faltam e o que já está provado (até ~10 KB).
# v3.57.2 (note.md item 23): recorte do 🔺 GAP para o Arquiteto — o último bloco de GAP do relatório do dev, o cabeçalho do
# plano (até o primeiro "## ") e cada "Passo N" que o GAP cita (#### Passo N … até o próximo título). Grava
# sprints/<n>/handoff/<ID>-gap.md e devolve o caminho relativo a .team-project/.
function Write-GapCut($T, [string]$S, [string]$n) {
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    $dv = Join-Path $S "delivery/$($T.Id).md"; $gap = '(o relatório do dev não tem bloco de 🔺 GAP)'
    if (Test-Path -LiteralPath $dv) {
        $dl = @([System.IO.File]::ReadAllLines($dv))
        $gi = -1; for ($i = $dl.Count - 1; $i -ge 0; $i--) { if ($dl[$i] -match '🔺') { $gi = $i; break } }
        if ($gi -ge 0) {
            # sobe até o título do bloco (o 🔺 pode estar numa linha de corpo) e desce até o próximo título do mesmo nível ou acima
            $hi = $gi; while ($hi -gt 0 -and $dl[$hi] -notmatch '^#{2,4}\s') { $hi--; if ($gi - $hi -gt 40) { $hi = $gi; break } }
            $lvl = if ($dl[$hi] -match '^(#{2,4})\s') { $Matches[1].Length } else { 3 }
            $end = $dl.Count - 1; for ($i = $hi + 1; $i -lt $dl.Count; $i++) { if ($dl[$i] -match '^(#{1,4})\s' -and $Matches[1].Length -le $lvl) { $end = $i - 1; break } }
            $gap = ($dl[$hi..$end] -join "`n").Trim(); if ($gap.Length -gt 6000) { $gap = $gap.Substring(0, 6000) + "`n… (cortado em 6 KB)" }
        }
    }
    $pf = Get-PlanFull $T $S; $head = '(sem plano)'; $steps = @()
    if ($pf) {
        $pt = Read-Text $pf
        $fh = [regex]::Match($pt, '(?m)^##\s'); $head = if ($fh.Success) { $pt.Substring(0, $fh.Index).Trim() } else { $pt.Substring(0, [Math]::Min(3000, $pt.Length)).Trim() }
        if ($head.Length -gt 4000) { $head = $head.Substring(0, 4000) + "`n… (cortado)" }
        $nums = @([regex]::Matches($gap, '(?i)\bpasso\s+(\d+)') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
        foreach ($k in $nums) {
            $sm = [regex]::Match($pt, "(?ms)^(#{2,5})\s+Passo\s+$k\b.*?(?=^#{2,5}\s|\z)")
            if ($sm.Success) { $sv = $sm.Value.Trim(); if ($sv.Length -gt 4000) { $sv = $sv.Substring(0, 4000) + "`n… (cortado)" }; $steps += $sv }
        }
    }
    $md = @("# Recorte do 🔺 GAP — $($T.Id) (para o Arquiteto; v3.57.2)", '', '> O GAP, o cabeçalho do plano e os passos que ele cita. O plano inteiro só se isto não bastar — e diga no retorno o que faltou.', '',
            '## O GAP (relatório do dev)', '', $gap, '', '## Cabeçalho do plano', '', $head, '')
    if ($steps.Count) { $md += @('## Passos citados no GAP', '') + @($steps | ForEach-Object { $_; '' }) }
    else { $md += @('## Passos citados no GAP', '', '(o GAP não cita "passo N" que exista no plano — abra só a seção que ele descreve)', '') }
    $p = Join-Path $dir "$($T.Id)-gap.md"
    [System.IO.File]::WriteAllText($p, ($md -join "`n") + "`n", $utf8)
    return "sprints/$n/handoff/$($T.Id)-gap.md"
}

# v3.64.0 (item 2 B): a natureza de uma linha "| R7… | falhou |" do close — quem resolve. vermelha (a prova roda e reprova:
# código ou teste) · escopo (arquivo fora do plano, ajuste sem trava) · dev (relatório ausente, R12 com documento pendente) ·
# faltando (a prova não rodou, ou rodou sobre outra árvore: um comando resolve) · colar (sem verify configurado, a saída que só
# o dev tem) · ambiente (o verify ou o accept pararam no ambiente) · reconstruir (v3.67.8: o accept recusou o APK mais
# velho que o código; um APK novo e o mesmo accept resolvem).
function Get-EvidenceNature([string]$Line, [string]$TaskId) {
    if ($Line -match '\|\s*R7-verify\s*\|') {
        if ($Line -match 'com falha') {
            $vrN = Join-Path (Get-VerifyDir $Root $TaskId) 'result.json'
            try { $fN = (Read-Text $vrN | ConvertFrom-Json).full; $badN = @($fN.commands | Where-Object { [int]$_.exit -ne 0 }); if ($badN.Count -and -not @($badN | Where-Object { -not $_.environment -and [string]$_.key -notmatch '^coverage\d*$' }).Count) { return 'ambiente' } } catch { }
            return 'vermelha'
        }
        return 'faltando'
    }
    if ($Line -match '\|\s*R7-mutação\s*\|') { if ($Line -match 'não pegas') { return 'vermelha' }; return 'faltando' }
    if ($Line -match '\|\s*R7-margem\s*\|') { return 'escopo' }
    # v3.69.1: a régua no diff da Task — violação medida é do dev (dentro do plano; mudança de desenho é 🔺 GAP); medida que
    # falta, de outra árvore ou com a ferramenta caída se resolve com o verify full.
    if ($Line -match '\|\s*R7-qualidade\s*\|') { if ($Line -match 'violação da régua') { return 'vermelha' }; return 'faltando' }
    # v3.67.8 (garden S8, T-119): o accept que recusou o APK mais velho que o código diz "Não é falha de ambiente", e o
    # -match 'ambiente' casava com a negação: a recusa ia à rota de ambiente (reparo e o mesmo accept) e, igual pela 2ª vez,
    # ao stakeholder. Ela pede um APK novo: reconstruir vem antes de ambiente.
    if ($Line -match '\|\s*R7-aceite\s*\|' -and $Line -match 'recusou o app do aparelho') { return 'reconstruir' }
    if ($Line -match '\|\s*R7-aceite\s*\|') { if ($Line -match 'ambiente') { return 'ambiente' }; if ($Line -match 'falharam') { return 'vermelha' }; return 'faltando' }
    if ($Line -match '\|\s*R7\s*\|' -and $Line -match 'sem a saída colada') { return 'colar' }
    return 'dev'
}
# v3.64.0 (item 2 A): o que o script já sabe vai ao relatório do dev — hoje, a seção "### Documentos vivos (R12)" que faltou,
# com a lista do **Documentos vivos:** do plano e o estado "a consolidar" (no modo dev, a consolidação é uma só no fim do
# sprint, A5). Só no modo dev (sem evidence/ do QA). Devolve o que escreveu.
function Add-MechanicalEvidence($T, [string]$S, [string]$CloseOut) {
    $done = @()
    $dvp = Join-Path $S "delivery/$($T.Id).md"
    if (-not (Test-Path -LiteralPath $dvp) -or (Test-Path -LiteralPath (Join-Path $S "evidence/$($T.Id).md"))) { return $done }
    if ($CloseOut -match '\|\s*R12\s*\|\s*falhou\s*\|\s*evidência sem "### Documentos vivos \(R12\)"') {
        $pf = Get-PlanFull $T $S; $docs = ''
        if ($pf) { $dm = [regex]::Match((Read-Text $pf), '(?m)^\*\*Documentos vivos:\*\*[ \t]*([^\r\n]*)'); if ($dm.Success) { $docs = $dm.Groups[1].Value.Trim() } }
        $add = "`n`n### Documentos vivos (R12)`n**Estado:** a consolidar`n**Documentos:** $(if ($docs) { "$docs (do cabeçalho do plano)" } else { 'nenhum declarado no plano' })`n_(seção escrita pelo run.ps1 done, v3.64.0 — o dev não a escreveu; a consolidação é a do fim do sprint, A5)_`n"
        $lk = Enter-FileLock $dvp
        try { [System.IO.File]::WriteAllText($dvp, (Read-Text $dvp).TrimEnd() + $add, $utf8) } finally { Exit-FileLock $lk $dvp }
        $done += 'R12 (Documentos vivos: a consolidar)'
    }
    return $done
}
# v3.64.0 (item 2 A): o R7 do dev valeu pela prova registrada — o resumo do result.json vai ao fim do relatório, para o QA ler
# no portão sem abrir o JSON. Uma vez por árvore.
function Add-ProofBlock($T, [string]$S) {
    $dvp = Join-Path $S "delivery/$($T.Id).md"
    $vrP = Join-Path (Get-VerifyDir $Root $T.Id) 'result.json'
    if (-not (Test-Path -LiteralPath $dvp) -or -not (Test-Path -LiteralPath $vrP)) { return $null }
    try { $vj = Read-Text $vrP | ConvertFrom-Json } catch { return $null }
    $lines = @('### Prova registrada (gerada pelo run.ps1 — não editar)', '```')
    if ($vj.full) { $tr = [string]$vj.full.tree; $lines += "> verify full · árvore $(if ($tr.Length -ge 12) { $tr.Substring(0, 12) } else { $tr }) · $($vj.full.at)"; $lines += ((@($vj.full.commands | ForEach-Object { "$($_.key) $($_.exit)$(if ($_.reused) { ' (reaproveitado)' })" })) -join ' · ') }
    $arP = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
    if (Test-Path -LiteralPath $arP) { try { $aj = Read-Text $arP | ConvertFrom-Json; $lines += "> accept · $($aj.passed) de $($aj.total) · $($aj.at)" } catch { } }
    $lines += '```'
    $txt = Read-Text $dvp
    if ($vj.full -and $txt.Contains("árvore $(([string]$vj.full.tree).Substring(0, [Math]::Min(12, ([string]$vj.full.tree).Length)))") -and $txt.Contains('### Prova registrada')) { return $null }
    $lk = Enter-FileLock $dvp
    try { [System.IO.File]::WriteAllText($dvp, $txt.TrimEnd() + "`n`n" + ($lines -join "`n") + "`n", $utf8) } finally { Exit-FileLock $lk $dvp }
    return "prova registrada copiada para delivery/$($T.Id).md (R7 pelo result.json)"
}
function Write-Handoff($T, [string]$S, [string]$n) {
    $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
    $pf = Get-PlanFull $T $S; $planRel = if ($pf) { "sprints/$n/$($T.Plan)" } else { '(sem plano)' }
    $blocks = @(); $files = 0
    if ($pf) { $pt = Read-Text $pf; $blocks = @([regex]::Matches($pt, '(?m)^###\s+(Bloco\s+\d+.*)$') | ForEach-Object { $_.Groups[1].Value.Trim() }); $fm = [regex]::Match($pt, '(?s)\*\*Arquivos tocados:\*\*(.*?)(?:\r?\n[ \t]*\r?\n|\z)'); if ($fm.Success) { $files = @([regex]::Matches($fm.Groups[1].Value, '`[^`]+`')).Count } }
    $dv = Join-Path $S "delivery/$($T.Id).md"; $last = '(nenhuma entrega ainda)'; $stop = ''; $stopSec = ''; $gaps = @()
    if (Test-Path -LiteralPath $dv) {
        $dt = Read-Text $dv; $secs = @([regex]::Matches($dt, '(?ms)^## .*?(?=^## |\z)'))
        if ($secs.Count) {
            $ls = $secs[$secs.Count - 1].Value; $last = ($ls -split "`r?`n")[0].Trim(); $sm = [regex]::Match($ls, '(?ms)^###\s+Parei no passo\s*\r?\n(.+?)(\r?\n\r?\n|\z)'); if ($sm.Success) { $stop = $sm.Groups[1].Value.Trim() }
            # v3.53.6 (item 2): a subseção inteira — o que já está provado, com a saída, o que falta, os comandos e o alvo (G23).
            $ss = [regex]::Match($ls, '(?ms)^###\s+Parei no passo\s*\r?\n(.*?)(?=^#{2,3}\s|\z)'); if ($ss.Success) { $stopSec = $ss.Groups[1].Value.Trim() }
        }
        $gaps = @([regex]::Matches($dt, '(?m)^.*🔺.*$') | ForEach-Object { $_.Value.Trim() } | Select-Object -Last 3)
    }
    # v3.64.0 (item 5 A): "o que já rodou" tem etiqueta própria — antes a linha **Verificação:** do cartão dizia o ESTADO
    # ("sem verify" = ainda não rodou) com a mesma etiqueta da ORDEM no plano, e o dev leu "não rode" (T-083, T-093 do piloto).
    $vr = Join-Path (Get-VerifyDir $Root $T.Id) 'result.json'; $vtxt = 'nenhum ainda'
    if (Test-Path -LiteralPath $vr) { try { $v = (Read-Text $vr | ConvertFrom-Json).full; if ($v) { $bad = @($v.commands | Where-Object { [int]$_.exit -ne 0 }); $vtxt = "full em $($v.at): " + $(if ($bad.Count) { ($bad | ForEach-Object { "$($_.key) exit $($_.exit)" }) -join ', ' } else { 'verde' }) } } catch { } }
    # O que o plano manda: as linhas do cabeçalho, copiadas, sem frase do run.
    $planOrders = @()
    if ($pf) { foreach ($lab in 'Verifica[çc][ãa]o', 'Aceite', 'Cen[áa]rios') { $om = [regex]::Match($pt, "(?m)^\*\*$($lab):\*\*[^\r\n]*"); if ($om.Success) { $planOrders += $om.Value.TrimEnd() } } }
    $dgRel = "operator/$n/$($T.Id)-alvo/diagnostico.md"; $dg = Join-Path $Root ".team-project/$dgRel"
    $ar = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'; $atxt = 'nenhum ainda'
    if (Test-Path -LiteralPath $ar) { try { $a = Read-Text $ar | ConvertFrom-Json; $atxt = if ($a.PSObject.Properties['staleApp'] -and $a.staleApp) { "recusado — o app do aparelho não é o código da árvore: $($a.staleApp)" } elseif ($a.environment) { "falha de ambiente: $($a.environment)" } else { "$($a.passed) de $($a.total) em $($a.at)" } } catch { } }
    $rem = if ($pf -and $stop) { Get-RemainingSteps $pt $stop $Block } else { $null }
    # v3.53.7: as decisões do sprint que valem para a Task (todas, as que a citam e as que o plano cita), uma linha cada.
    $dl = @(Get-TaskDecisionLines $Root $n $T.Id $(if ($pf) { $pt } else { '' }))
    # v3.56.0 (B, C): o conhecimento do projeto e as armadilhas da stack que casam com os arquivos da Task (glob), o T-ID ou o
    # plano — uma linha cada; ninguém abre o knowledge.md nem o pitfalls.md inteiros.
    $kl = @(Get-TaskKnowledgeLines $Root $n $T.Id $(if ($pf) { $pt } else { '' }))
    $sl = @(Get-StackPitfallLines $Root $n $T.Id $(if ($pf) { $pt } else { '' }))
    # v3.57.0 (plugin-report do sprint 5 do garden, item 9): o envelope de decisão das medidas visuais do plano vai ao cartão — o dev
    # mede com a sonda, aplica o caso medido e só abre GAP fora do envelope (um GAP por Task, com todas as medidas fora dele).
    $envT = ''
    if ($pf) {
        $em = [regex]::Match($pt, '(?ms)^\*\*Envelope de medidas\*\*.*?(?=^\*\*[A-Z]|^##\s|\z)')
        if ($em.Success) { $el = @([regex]::Matches($em.Value, '(?m)^\s*-\s*E\d+\s*·.*$') | ForEach-Object { $_.Value.Trim() }); if ($el.Count) { $envT = ($el -join "`n"); if ($envT.Length -gt 2000) { $envT = $envT.Substring(0, 2000).TrimEnd() + "`n… (o resto no plano, §6)" } } }
    }
    $md = @("# Cartão de passagem — $($T.Id) $($T.Title)", '', "**História:** $($T.Story) · **Marcador:** $($T.Mark) · **Depende de:** $(if ($T.Deps.Count) { $T.Deps -join ', ' } else { '—' })",
            ("**Plano:** ``$planRel`` · $files arquivo(s)" + $(if ($blocks.Count) { " · " + ($blocks -join ' · ') } else { '' })),
            # v3.52.3 (note.md item 1): o aceite só com alvo — sem guards.json → targets, o cartão mandava rodar o accept.ps1 e
            # 4 de 5 Tasks do sprint 4 do garden pararam no mesmo 🔺 GAP "accept sem .scn".
            # v3.56.0 (H2): a lista é a do plano quando ele existe (o backlog só antes dele) e o -Scenarios aponta o .scn da História.
            ("**Cenários$(if ($T.ScenariosFrom -eq 'plano') { ' (do plano)' }):** " + $(if (-not $T.Scenarios.Count) { if ($T.AcceptWaiver) { "o accept não roda nesta Task — o plano declara: $($T.AcceptWaiver); os cenários se provam pelos testes do plano (não rode o accept.ps1)" } else { 'nenhum no alvo' } } elseif (Get-TargetsConfig $Root) { "$($T.Scenarios -join ', ') — ``accept.ps1 -Task $($T.Id)$(Get-AcceptArgs $T)``" + $(if ($bhC = Get-ApkBuildHint $Root) { " (antes dele, $bhC — o accept recusa o APK mais velho que o código, v3.67.8)" } else { '' }) + $(if ($T.AcceptCommand) { " (v3.62.3: o accept roda o executor do projeto que o plano declara, ``$($T.AcceptCommand)`` — não rode o executor direto: fora do accept a prova não vale)" } else { '' }) } else { "$($T.Scenarios -join ', ') — sem alvo de execução: o accept não roda; os cenários se provam pelos testes do plano" }) + $(if ($T.TestScenarios.Count) { " · por teste do plano, sem accept: $($T.TestScenarios -join ', ')" } else { '' })),
            ("**Última entrega:** $last" + $(if ($stop) { " · parou: $((($stop -split "`r?`n")[0]).Trim())" } else { '' })),
            # v3.57.2 (note.md item 22): o done reprovou — o que reprovou vai ao cartão. v3.64.0 (item 2 B, item 5 C): "não mude
            # código" saiu; com a prova vermelha o dev corrige (modo: dev), e "só a evidência" fica para a saída que só ele tem.
            $(if (Test-Path -LiteralPath (Join-Path $dir "$($T.Id)-evidencia.md")) {
                $evl = @([System.IO.File]::ReadAllLines((Join-Path $dir "$($T.Id)-evidencia.md")))
                $evItems = ((@($evl | Where-Object { $_ -match '^- ' }) | ForEach-Object { $_.Substring(2) }) -join ' · ')
                if ($evl.Count -and $evl[0] -match 'modo: dev') { "**O done reprovou** (corrija o que falhou — código, teste ou relatório, dentro do plano — e rode a prova de novo): $evItems" }
                else { "**Só completar a evidência** (o done reprovou: rode os comandos de prova que faltam e cole a saída no relatório): $evItems" }
            } else { $null }),
            ("**O que o plano manda** (cópia do cabeçalho de ``$planRel``): " + $(if ($planOrders.Count) { $planOrders -join ' · ' } else { 'o plano não tem as linhas **Verificação:**, **Aceite:** nem **Cenários:**' }) + ' — em conflito com este cartão ou com o texto padrão do seu papel, **vale o plano**; não abra 🔺 GAP só por isso (v3.65.14)'),
            "**O que já rodou:** **Verify registrado:** $vtxt · **Accept registrado:** $atxt",
            "**GAPs:** $(if ($gaps.Count) { $gaps -join ' · ' } else { 'nenhum' })",
            $(if ($dl.Count) { "**Decisões do sprint** (``architect/decisions/S$n.md`` — valem como o plano; não abra o arquivo):`n" + ($dl -join "`n") } else { $null }),
            $(if ($kl.Count) { "**Conhecimento do projeto** (``architect/knowledge.md`` — o que sprints anteriores ensinaram sobre os arquivos desta Task; vale como o plano; não abra o arquivo):`n" + ($kl -join "`n") } else { $null }),
            $(if ($sl.Count) { "**Armadilhas da stack** (``standards/stacks/<stack>/pitfalls.md`` do plugin e do projeto — comportamento do framework que pega quem não sabe; não abra o arquivo):`n" + ($sl -join "`n") } else { $null }),
            $(if ($envT) { "**Envelope de medidas** (do plano — meça com a sonda e aplique o caso medido; registre a medida e a escolha no relatório, R9; 🔺 GAP ``aparência`` só quando a medida cai FORA dele, e **um GAP por Task** com todas as medidas fora do envelope, uma linha cada — ``roles/developer/templates/gap.md``):`n$envT" } else { $null }),
            # v3.53.3: o diagnóstico do operator sobre a falha da prova no alvo (run.ps1 done -Result gap).
            $(if (Test-Path -LiteralPath $dg) { "**Diagnóstico do alvo (operator):** ``$dgRel`` · $((@((Read-Text $dg) -split "`r?`n" | Where-Object { $_.Trim() }) | Select-Object -First 1))" } else { $null }), '',
            $(if ($rem) { "Retomada do passo $($rem.Num): os passos que faltam estão abaixo, copiados do plano, e o que já está provado também. Siga por este cartão — não reabra o plano inteiro; abra só o trecho de que um passo precise e que não esteja aqui (Read com offset e limit; a §6 com os testes e as **Mutações:**, se o passo as pedir)." } else { 'Leia: este cartão, o cabeçalho e a §6 do plano e o seu bloco. O resto só se o passo pedir.' }))
    # v3.53.6 (sprint 5 do garden, item 2): a instância nova da G23 relia o cabeçalho, a §6 e o bloco inteiro para achar o
    # ponto. Com "Parei no passo", o cartão traz o que já está provado (a subseção do delivery, até ~2 KB) e os passos do
    # ponto em diante (até 8 KB; acima, o ponteiro para o resto no plano).
    if ($rem) {
        $proved = if ($stopSec.Length -gt 2000) { $stopSec.Substring(0, 2000).TrimEnd() + "`n… (o resto em sprints/$n/delivery/$($T.Id).md, ### Parei no passo)" } else { $stopSec }
        $md += @('', '## Já provado — ponto de retomada (delivery)', '', $proved, '', "## Passos que faltam — do plano, passo $($rem.Num) em diante$(if ($rem.Block) { " (Bloco $($rem.Block))" })", '', $rem.Text)
        if ($rem.Cut) { $md += @('', "… (cortado em 8 KB: o resto em ``$planRel`` §4$(if ($rem.Block) { ", Bloco $($rem.Block)" }), $($rem.Cut))") }
    }
    $script:CardResume = if ($rem) { $rem.Num } else { '' }
    $path = Join-Path $dir "$($T.Id).md"; [System.IO.File]::WriteAllText($path, (@($md | Where-Object { $null -ne $_ }) -join "`n") + "`n", $utf8)
    return "sprints/$n/handoff/$($T.Id).md"
}

# ---------- v3.55.0 (F2) · os comandos da Task, uma parada antes da construção ----------
# O plano declara os comandos ("### Comandos da Task", regra 32). O que a G14 ainda não libera (lista base + runCommands + reparo)
# o run.ps1 junta de TODOS os planos da História, e a sessão pergunta UMA vez ao stakeholder (AskUserQuestion, R22). O liberado
# é gravado em guards.json → runCommands por este script (run.ps1 allow), nunca à mão, com quem autorizou e quando no run-log.md.
# O que já foi perguntado fica em sprints/<n>/commands-asked.json: não pergunta de novo para o mesmo comando em Task seguinte.
function Get-AskedCommands([string]$S) {
    $r = @{ allowed = @(); denied = @(); ran = @() }   # ran (v3.81.5): a instalação aprovada no ③ que a sessão já rodou
    $p = Join-Path $S 'commands-asked.json'
    if (Test-Path -LiteralPath $p) { try { $j = Read-Text $p | ConvertFrom-Json; $r.allowed = @($j.allowed | Where-Object { $_ }); $r.denied = @($j.denied | Where-Object { $_ }); if ($j.PSObject.Properties['ran']) { $r.ran = @($j.ran | Where-Object { $_ }) } } catch { } }
    return $r
}
# @{ Pending = prefixo → [Task-IDs] ainda não perguntados (planos da História da Task); DeniedForT = negados que a Task usa }
function Get-CommandStop($T, $Tasks, [string]$S) {
    $asked = Get-AskedCommands $S
    $pending = [ordered]@{}; $denied = @()
    $batch = @($Tasks | Where-Object { $_.Story -eq $T.Story -and $_.Mark -ne $E.Done -and (Get-PlanFull $_ $S) })
    foreach ($t in $batch) {
        $g = Get-PlanCommandGaps $Root (Read-Text (Get-PlanFull $t $S))
        foreach ($m in @($g.Missing)) {
            if (@($asked.denied) -contains $m) { if ($t.Id -eq $T.Id -and $denied -notcontains $m) { $denied += $m }; continue }
            if (@($asked.allowed) -contains $m) { continue }
            if (-not $pending.Contains($m)) { $pending[$m] = @() }
            $pending[$m] += $t.Id
        }
    }
    return [pscustomobject]@{ Pending = $pending; DeniedForT = $denied }
}
function Format-CommandStop($Cs, $T) {
    $l = @("PARADA ÚNICA — comandos que os planos de $($T.Story) declaram e a G14 ainda não libera (guards.json → runCommands):")
    foreach ($k in $Cs.Pending.Keys) { $l += "  - $k   ($((@($Cs.Pending[$k]) | Select-Object -Unique) -join ', '))" }
    $all = ($Cs.Pending.Keys -join ';')
    $l += "  A sessão abre UM formulário (AskUserQuestion, R22, `"pedir mais contexto`" por último): liberar todos · liberar alguns · negar e voltar ao Arquiteto · pedir mais contexto."
    $l += "  liberar todos:   run.ps1 allow -Commands `"$all`" -By <quem autorizou>"
    $l += "  liberar alguns:  run.ps1 allow -Commands `"<os liberados>`" -Deny `"<os negados>`" -By <quem autorizou>"
    $l += "  negar:           run.ps1 allow -Deny `"$all`" — o Arquiteto troca o comando no plano de cada Task citada (/arc question) e o plan.ps1 reconfere"
    $l += "  O script grava em runCommands (nunca à mão) e registra no run-log.md quem autorizou e quando; o mesmo comando não é perguntado de novo. Instalação, rede, push e destrutivo não passam por aqui."
    return ($l -join "`n")
}
# Acrescenta prefixos a guards.json → runCommands editando só o trecho da lista (o resto do arquivo fica byte a byte). Devolve os
# que entraram (os já cobertos por uma entrada existente ficam de fora).
function Add-RunCommands([string]$Root, [string[]]$Cmds) {
    $gp = Join-Path $Root '.team-project/guards.json'
    if (-not (Test-Path -LiteralPath $gp)) { throw 'sem .team-project/guards.json' }
    $bom = [System.IO.File]::ReadAllBytes($gp)[0] -eq 0xEF
    $t = Read-Text $gp; $j = $t | ConvertFrom-Json
    $have = @(); if ($j.PSObject.Properties['runCommands'] -and $j.runCommands) { $have = @($j.runCommands | ForEach-Object { [string]$_ }) }
    $new = @($Cmds | Where-Object { $c = $_.ToLowerInvariant(); -not @($have | Where-Object { Test-CommandPrefix $c $c $_ }).Count } | Select-Object -Unique)
    if (-not $new.Count) { return @() }
    $items = @($have + $new | ForEach-Object { '"' + (($_ -replace '\\', '\\') -replace '"', '\"') + '"' })
    $arr = '[' + ($items -join ', ') + ']'
    $rx = [regex]'"runCommands"\s*:\s*\[[^\]]*\]'
    $t2 = if ($rx.IsMatch($t)) { $rx.Replace($t, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) '"runCommands": ' + $arr }, 1) }
          else { ([regex]'^\s*\{').Replace($t, "{`n  `"runCommands`": $arr,", 1) }
    $chk = $t2 | ConvertFrom-Json   # o JSON tem de continuar válido e com exatamente a lista esperada
    if ((@($chk.runCommands | ForEach-Object { [string]$_ }) -join "`n") -ne (@($have + $new) -join "`n")) { throw 'guards.json: a lista runCommands não ficou como esperado — nada foi gravado' }
    [System.IO.File]::WriteAllText($gp, $t2, (New-Object System.Text.UTF8Encoding($bom)))
    return $new
}

try {
    $tp = Join-Path $Root '.team-project'
    $readmePath = Join-Path $tp 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath)) { [Console]::Error.WriteLine('run: .team-project/README.md não existe — rode na raiz do projeto ou passe -Root.'); exit 2 }
    $m = [regex]::Match((Read-Text $readmePath), $script:SprintLineRe)
    if (-not $m.Success) { [Console]::Error.WriteLine('run: .team-project/README.md §2 sem a linha "Sprint corrente" — esperado: ' + $script:SprintLineHelp); exit 2 }
    $n = $m.Groups[1].Value; $S = Join-Path $tp "sprints/$n"
    if (-not (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md'))) { [Console]::Error.WriteLine("run: sprints/$n/sprint-backlog.md não existe."); exit 2 }
    $tasks = @(Get-SprintTasks $S)
    $T = if ($Task) { $tasks | Where-Object { $_.Id -eq $Task } | Select-Object -First 1 } else { $null }
    if ($Task -and -not $T) { [Console]::Error.WriteLine("run: $Task não está no quadro do sprint $n."); exit 2 }

    if ($Action -eq 'handoff') { if (-not $T) { [Console]::Error.WriteLine('run handoff pede -Task.'); exit 2 }; Out "run: cartão $(Write-Handoff $T $S $n)"; exit 0 }

    # v3.67.0: a História rejeitada na Review desfaz o SDD que a Task do SDD dela aplicou na consolidação — pelas linhas da
    # consolidação que citam a Task: o Arquiteto (03/04/05), cada dono dos pedidos (PO: 00/01/02/06) e o commit, um por chamada.
    if ($Action -eq 'revert-docs') {
        if (-not $Story) { [Console]::Error.WriteLine('run revert-docs pede -Story H-<nnn> (a História rejeitada na Review).'); exit 2 }
        $sddT = @($tasks | Where-Object { $_.Story -eq $Story -and (Test-SddTask $_) })
        if (-not $sddT.Count) { Out "run revert-docs: a $Story não tem Task do SDD (Trilha sdd) no quadro do sprint $n — nada a desfazer."; exit 0 }
        $consP = Join-Path $S 'docs-consolidation.md'
        if (-not (Test-Path -LiteralPath $consP)) { Out "run revert-docs: sprint $n sem docs-consolidation.md — o SDD da $Story não chegou a mudar; nada a desfazer."; exit 0 }
        $ct = Read-Text $consP; $rArch = @(); $rReq = @(); $rOwn = @{}
        foreach ($st in $sddT) { $cp = Get-ConsolidationTaskPaths $ct $st.Id; $rArch += $cp.Arch; $rReq += $cp.Req; foreach ($k in $cp.Owners.Keys) { $rOwn[$k] = $cp.Owners[$k] } }
        $rArch = @($rArch | Select-Object -Unique); $rReq = @($rReq | Select-Object -Unique)
        $rIds = ($sddT | ForEach-Object { $_.Id }) -join ', '
        if (-not $rArch.Count -and -not $rReq.Count) { Out "run revert-docs: a consolidação do sprint $n não tem linha da $rIds — o SDD da $Story não mudou; nada a desfazer."; exit 0 }
        $dc = Get-DocsCheck $S
        if ([string]$dc.revert[$Story] -eq 'feita') { Out "run revert-docs: a reversão da $Story já foi feita e versionada — nada a fazer."; exit 0 }
        $why = "a $Story foi rejeitada na Review do sprint $n (R21)"
        if ($rArch.Count -and -not $dc.revert.ContainsKey("$Story|arch")) {
            $dc.revert["$Story|arch"] = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: reverter o SDD técnico da $Story — $why; Arquiteto, instância nova"
            Say "$(Get-RunStory $Story) foi rejeitada: o arquiteto está desfazendo a atualização da documentação técnica que ela trouxe."
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"$why. Desfaça em $($rArch -join ', ') o que as linhas da $rIds de .team-project/sprints/$n/docs-consolidation.md aplicaram (o Delta técnico da História), deixando o documento como antes dela; o que outras Histórias do sprint mudaram fica. Não faça commit. Volte em até 5 linhas.`""
            Out "  depois: run.ps1 revert-docs -Story $Story"
            exit 0
        }
        foreach ($grp in @($rReq | Group-Object { if ($rOwn.ContainsKey($_)) { $rOwn[$_] } else { 'PO' } })) {
            $own = [string]$grp.Name
            if ($dc.revert.ContainsKey("$Story|$own")) { continue }
            $role = Get-RoleByOwnerName $own
            if (-not $role) { continue }
            $dc.revert["$Story|$own"] = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: reverter os documentos do $own que a $Story mudou — $why"
            Say "$(Get-RunStory $Story) foi rejeitada: a documentação de responsabilidade do $own volta a ser a de antes dela."
            Out "  $(Get-AgentLine $role)"
            Out "  prompt: `"$why. Desfaça em $(@($grp.Group) -join ', ') o que as linhas da $rIds de .team-project/sprints/$n/docs-consolidation.md pediram; no 06-changelog, acrescente a entrada 'revertida — $Story rejeitada na Review do sprint $n' (não apague a anterior). O que outras Histórias mudaram fica. Não faça commit. Volte em até 5 linhas.`""
            Out "  depois: run.ps1 revert-docs -Story $Story"
            exit 0
        }
        $ErrorActionPreference = 'Continue'
        $rPaths = @(@($rArch) + @($rReq) | Select-Object -Unique)
        $null = & git -C $Root rev-parse --is-inside-work-tree 2>$null
        $rLine = ''
        if ($LASTEXITCODE -ne 0) { $rLine = 'projeto sem git — os documentos revertidos ficam no disco' }
        else {
            foreach ($f in $rPaths) { $null = & git -C $Root add -A -- ":(literal)$f" 2>$null }
            $rSt = @(& git -C $Root diff --cached --name-only -- @($rPaths | ForEach-Object { ":(literal)$_" }) 2>$null | Where-Object { $_ })
            if (-not $rSt.Count) { $rLine = 'nada pendente no git — os documentos não mudaram com a reversão (confira se os donos aplicaram)' }
            else {
                $mf = [System.IO.Path]::GetTempFileName()
                try {
                    [System.IO.File]::WriteAllText($mf, "docs(sdd): reversão da $Story (Review do sprint $n)`n`n$why; linhas da $rIds em .team-project/sprints/$n/docs-consolidation.md: $($rSt -join ', ')`n", $utf8)
                    $null = & git -C $Root commit -q -F $mf -- @($rSt | ForEach-Object { ":(literal)$_" }) 2>&1
                    $rLine = if ($LASTEXITCODE -eq 0) { "commit $(([string](& git -C $Root rev-parse --short HEAD 2>$null)).Trim()) docs(sdd): reversão da $Story ($($rSt.Count) arquivo(s))" } else { 'o commit da reversão falhou — os documentos revertidos seguem no disco; reporte na retrospectiva' }
                } finally { Remove-Item -LiteralPath $mf -Force -ErrorAction SilentlyContinue }
            }
        }
        $ErrorActionPreference = 'Stop'
        $dc.revert[$Story] = 'feita'; Set-DocsCheck $S $dc
        Add-RunLog $S $n $Story 'SDD da História rejeitada revertido (R21 · R12)' $rLine "sprints/$n/docs-consolidation.md ($rIds)"
        Out "run revert-docs: $Story — $rLine. A $rIds volta ao Product Backlog com a História, como as outras Tasks dela (R21)."
        exit 0
    }

    # v3.79.0 (Contrato 2, D3): a decisão do SM (ou de quem a escada levar) sobre a sobra na área da Task — grava o commit do dono
    # e libera a Task. Dono = Task fechada → complemento; Task aberta que já começou → checkpoint; chore → commit de pendência sem
    # dono. Nada se apaga nem se desfaz: o trabalho de outro vai para o histórico, com o nome de quem decidiu.
    if ($Action -eq 'leftover') {
        if (-not $T -or -not $Owner) { [Console]::Error.WriteLine('run leftover pede -Task <a Task parada pela sobra> e -Owner <T-ID da dona | chore> (e -By quem decidiu).'); exit 2 }
        $lo = Get-LeftoverState $S $T.Id
        if (-not $lo) { Out "run leftover: a $($T.Id) não tem sobra esperando decisão (handoff/$($T.Id)-sobra.json ausente) — nada a gravar."; exit 0 }
        $fl = @(Get-GitPendingFiles $Root -BothSides | Where-Object { @($lo.Files) -contains $_ })
        if (-not $fl.Count) { Remove-Item -LiteralPath $lo.Path -Force -ErrorAction SilentlyContinue; Out "run leftover: nenhum arquivo da sobra segue pendente — a $($T.Id) volta à fila."; exit 0 }
        $line = ''
        if ($Owner -match '^(?i)chore$') {
            $r = Invoke-ScopedCommit $Root $fl "chore: pendência sem dono antes da $($T.Id)`n`nDecidido por $By (run.ps1 leftover): nenhuma Task do sprint é dona destas alterações."
            if ($r.Code -ne 0) { [Console]::Error.WriteLine("run leftover: o commit falhou ($(($r.Out -replace '\s+', ' ').Trim())) — a sobra segue esperando."); exit 2 }
            $line = "chore $(if ($r.Sha) { $r.Sha } else { '—' }) ($($r.Staged.Count) arquivo(s))"
        } else {
            $ot = @($tasks | Where-Object { $_.Id -eq $Owner }) | Select-Object -First 1
            if (-not $ot) { [Console]::Error.WriteLine("run leftover: '$Owner' não é Task do sprint $n — use o T-ID da dona ou chore."); exit 2 }
            if ($ot.Mark -eq $E.Done) { $line = Save-TaskComplement $Root $S $ot $fl "sobra na área da $($T.Id), dono decidido por $By" }
            elseif (Test-TaskStarted $S $ot) { $line = Save-OwnerCheckpoint $Root $ot $fl "sobra na área da $($T.Id), dono decidido por $By" }
            else { [Console]::Error.WriteLine("run leftover: a $($ot.Id) nunca começou ($($ot.Mark)) — Task que não começou não é dona de código (v3.79.0). Dono é uma Task fechada, uma aberta que já começou, ou chore."); exit 2 }
            if ($line -match 'falhou') { [Console]::Error.WriteLine("run leftover: $line — a sobra segue esperando."); exit 2 }
        }
        Remove-Item -LiteralPath $lo.Path -Force -ErrorAction SilentlyContinue
        Add-RunLog $S $n $T.Id "sobra na área → dono $Owner (decidido por $By); a Task volta à fila" $(if ($line) { $line } else { 'nada a gravar' }) 'run.ps1 leftover'
        Out "run leftover: sobra na área da $($T.Id) → $Owner — $(if ($line) { $line } else { 'nada a gravar' })."
        if ($T.Mark -eq $redMk) { Out "  a $($T.Id) segue em 🔴: quem a pôs lá a tira com mark.ps1 -Task $($T.Id) -To build -Reopen resume" }
        Out '  próximo: run.ps1 next'
        exit 0
    }

    # v3.60.1: a decisão "provar por teste" aplicada inteira pelo script (Invoke-ProveByTest).
    if ($Action -eq 'prove') {
        if (-not $T) { [Console]::Error.WriteLine('run prove pede -Task.'); exit 2 }
        if ($T.Mark -eq $E.Done) { [Console]::Error.WriteLine("run prove: a $($T.Id) já está ✅."); exit 2 }
        $wy = if ($Because) { $Because } else { 'a prova no aparelho não roda neste alvo' }
        $pl = @(Invoke-ProveByTest $T $wy $By)
        Out "run prove: $($T.Id) provada pelos testes do plano — $wy (decidido por $By)."
        foreach ($x in $pl) { Out "  $x" }
        Say "$(Get-RunLabel $T.Id) será comprovada pelos testes automáticos; a conferência no celular fica para a revisão final do sprint."
        Out "  próximo: run.ps1 done -Task $($T.Id) -Result ok (fecha pela evidência: verify full e mutação; o accept não é mais pedido) — se o dev ainda não terminou o código, run.ps1 start -Task $($T.Id)"
        exit 0
    }

    # v3.60.1: pausa a pedido do stakeholder — o .active-run sai pelo script (sprint-run.md §Paradas legítimas, parada d).
    if ($Action -eq 'pause') {
        # v3.65.12 (garden S6, 22/11 08:35): a sessão pausou o run por conta própria, depois de duas reconstruções iguais, e o
        # run-log registrou "pedido do stakeholder (parada d)" — o motivo padrão. A pausa é só do stakeholder: sem -Because com o
        # pedido dele, recusa e manda ao next, que dá o dono do problema.
        if (-not $Because.Trim()) {
            Out "run pause: recusado — falta -Because `"<o pedido do stakeholder, nas palavras dele>`". A pausa é só a pedido do stakeholder ($(Get-RunbookRef 'Ordem da fila'), paradas d/e); a sessão não pausa por iniciativa própria."
            Out "  problema técnico (build, app, aparelho, teste repetido) é do time: rode run.ps1 next, que diz a quem ele vai. Só o que o next manda levar ao stakeholder vira pergunta."
            exit 2
        }
        $ar0 = Get-Marker $Root '.active-run'
        foreach ($f in '.active-run', '.ask-route', '.safe-point') { Remove-Item -LiteralPath (Join-Path $tp $f) -Force -ErrorAction SilentlyContinue }
        $live = @(Get-ActiveAgents $Root | Where-Object { (Get-AgentIdleHours $_) * 60 -lt 30 })
        Add-RunLog $S $n 'run' "pausa a pedido de $By$(if ($ar0) { " ($([string]$ar0.trilha) run $([string]$ar0.id))" })" $Because '.active-run apagado pelo run.ps1 pause'
        Out "run pause: $(if ($ar0) { "o $([string]$ar0.trilha) run $([string]$ar0.id) está pausado" } else { 'não havia run ativo (.active-run ausente)' }) — .active-run e .ask-route apagados; registrado no run-log.md."
        # v3.64.0 (item 6 A): o que está em construção ganha checkpoint (só o escopo do plano) — a pausa não deixa código solto.
        foreach ($bt in @($tasks | Where-Object { $_.Mark -eq $E.Build })) { $ck = Save-TaskCheckpoint $Root $S $bt 'pausa do run'; if ($ck) { Out "  $ck"; Add-RunLog $S $n $bt.Id $ck 'pausa do run (v3.64.0)' 'git' } }
        if ($live.Count) { Out "  ainda em voo: $(($live | ForEach-Object { "$([string]$_.type -replace '^.*:', '') ($([string]$_.work))" }) -join ', ') — ele termina o que está fazendo; a retomada lê o que ele gravou." }
        Say 'O sprint está pausado. Para continuar, é só digitar /sm sprint run — ele retoma de onde parou.'
        exit 0
    }

    # v3.55.0 (F2): grava a decisão do formulário único — liberados em guards.json → runCommands, negados no registro.
    if ($Action -eq 'allow') {
        $al = @($Commands -split ';' | ForEach-Object { ($_.Trim() -replace '\s+', ' ') } | Where-Object { $_ })
        $dn = @($Deny -split ';' | ForEach-Object { ($_.Trim() -replace '\s+', ' ') } | Where-Object { $_ })
        # v3.81.5: -Ran registra a instalação aprovada no ③ que a sessão rodou — não libera nada.
        $rn = @($Ran -split ';' | ForEach-Object { ($_.Trim() -replace '\s+', ' ') } | Where-Object { $_ })
        if ($rn.Count) {
            $asked = Get-AskedCommands $S
            $doc = [ordered]@{ allowed = @($asked.allowed); denied = @($asked.denied); ran = @(@($asked.ran) + $rn | Select-Object -Unique) }
            [System.IO.File]::WriteAllText((Join-Path $S 'commands-asked.json'), ($doc | ConvertTo-Json -Compress), $utf8)
            Add-RunLog $S $n 'comandos do run' "rodou: $($rn -join '; ')" 'instalação aprovada no ③, rodada pela sessão (v3.81.5)' 'commands-asked.json'
            Out "run allow: registrado como executado — $($rn -join '; ')."
            if (-not $al.Count -and -not $dn.Count) { exit 0 }
        }
        if (-not $al.Count -and -not $dn.Count) { [Console]::Error.WriteLine('run allow pede -Commands "<prefixo>;<prefixo>" (liberar) e/ou -Deny "<prefixo>" (negar) — a decisão do formulário único.'); exit 2 }
        $bad = @($al | Where-Object { Get-ForbiddenCommandReason $_ })
        if ($bad.Count) { [Console]::Error.WriteLine("run allow: instalação, rede, push e destrutivo não entram no run (G14) — $($bad -join '; ') não vai a runCommands; a Task vai a bloqueio (degrau 1)."); exit 2 }
        # v3.64.1 (sprint 6 do projeto piloto, 19/11): script do plugin não vai a runCommands — a G14 libera os de
        # ${CLAUDE_PLUGIN_ROOT}/scripts/checks/ pelo caminho, e a entrada ("accept.ps1", ou o caminho do cache com a versão) não
        # destrava nada: a recusa era o caminho errado, e o caminho com a versão quebra no próximo update.
        $plug = @($al | Where-Object { Test-PluginScriptText $_ })   # v3.78.1: a mesma leitura da conferência do plano (lib.ps1)
        if ($plug.Count) { [Console]::Error.WriteLine("run allow: script do plugin não vai a runCommands — $($plug -join '; '). A G14 já libera `${CLAUDE_PLUGIN_ROOT}/scripts/checks/<script>.ps1 pelo caminho; a recusa era o caminho (sem scripts/checks/, ou fora da pasta do plugin) — a mensagem da G14 traz o certo. Nada gravado."); exit 2 }
        $added = @(Add-RunCommands $Root $al)
        $asked = Get-AskedCommands $S
        $ap = Join-Path $S 'commands-asked.json'
        $doc = [ordered]@{ allowed = @(@($asked.allowed) + $al | Select-Object -Unique); denied = @(@($asked.denied) + $dn | Select-Object -Unique) }
        if (@($asked.ran).Count) { $doc['ran'] = @($asked.ran) }
        [System.IO.File]::WriteAllText($ap, ($doc | ConvertTo-Json -Compress), $utf8)
        if ($al.Count) { Add-RunLog $S $n 'comandos do run' "liberou: $($al -join '; ')" "autorizado por $By no formulário único antes da construção (F2); gravado pelo run.ps1 allow em runCommands — o script grava em nome da autorização do stakeholder, dono do guards.json" "guards.json → runCommands$(if ($added.Count) { ' (+' + $added.Count + ')' })" }
        if ($dn.Count) { Add-RunLog $S $n 'comandos do run' "negou: $($dn -join '; ')" "decisão de $By no formulário único (F2); a Task volta ao Arquiteto para trocar o comando no plano" 'commands-asked.json' }
        Out "run allow: $($al.Count) liberado(s)$(if ($al.Count) { ' (' + ($al -join '; ') + ')' }) → guards.json runCommands$(if ($added.Count -ne $al.Count) { " (já cobertos: $($al.Count - $added.Count))" }); $($dn.Count) negado(s)$(if ($dn.Count) { ' (' + ($dn -join '; ') + ') — Arquiteto troca o comando no plano de cada Task que o cita (/arc question) e plan.ps1 reconfere' }). Registrado em sprints/$n/run-log.md."
        exit 0
    }

    if ($Action -eq 'start') {
        if (-not $T) { [Console]::Error.WriteLine('run start pede -Task.'); exit 2 }
        if (Test-SddTask $T) { [Console]::Error.WriteLine("run: $($T.Id) é a Task do SDD (Trilha sdd) — não vai ao dev; a consolidação dos documentos vivos a executa depois do portão do QA (run.ps1 next)."); exit 2 }
        $pf = Get-PlanFull $T $S; if (-not $pf) { [Console]::Error.WriteLine("run: $($T.Id) sem plano — o preparo da construção vem antes (run.ps1 next)."); exit 2 }
        # v3.81.0 (I1): as recusas de plano e de estado vêm da Get-StartRefusals — a mesma que o next roda antes de disparar o
        # executor e a passagem da versão nova. Aqui só se diz cada uma (as mensagens das versões que as criaram).
        $srS = Get-StartRefusals $T
        foreach ($it in @($srS.Items)) {
            switch ($it.Rule) {
                # v3.73.0 (garden S9, T-130): a Task em 🔴 espera o dono da causa (o portão, o degrau 1) — o dev não começa sobre ela.
                'bloqueada' { [Console]::Error.WriteLine("run start: $($T.Id) está em 🔴 ($($it.Text)) — o dev não começa. Executor: devolva à sessão `"$($T.Id) 🔴 bloqueada · a fila segue`"; ela sai de 🔴 pelo dono da causa (o portão a leva a ele) com mark.ps1 -Reopen resume | replan."); exit 2 }
                # v3.64.2: a decisão do stakeholder que muda o plano espera o Arquiteto — o dev não começa sobre o plano de antes.
                'replan' { [Console]::Error.WriteLine("run start: $($T.Id) tem decisão do stakeholder para replanejar (.team-project/sprints/$n/handoff/$($T.Id)-replan.md) e o plano ainda não foi emendado depois dela — o dev não começa. Executor: devolva à sessão `"$($T.Id) ⏸ replanejar`"; o run.ps1 next dispara o Arquiteto."); exit 2 }
                # v3.79.0 (Contrato 2, D3): sobra sem dono na área da Task espera a decisão — o dev não começa sobre código de outro.
                'sobra' { $loS = $it.Data; [Console]::Error.WriteLine("run start: $($T.Id) tem sobra sem dono na área dela ($((@($loS.Files) | Select-Object -First 3) -join ', ')$(if (@($loS.Files).Count -gt 3) { '…' })) esperando decisão (.team-project/sprints/$n/handoff/$($T.Id)-sobra.json) — o dev não começa. Executor: devolva à sessão `"$($T.Id) ⏸ sobra na área → SM`"; o run.ps1 next a leva ao SM."); exit 2 }
                # v3.81.5 (garden S9, T-143): sem a instalação aprovada no ③, o dev voltaria com 0 passos — a G14 a nega a ele.
                'aprovados' {
                    Add-RunLog $S $n $T.Id 'start recusado: a instalação aprovada no ③ ainda não foi feita → sessão (v3.81.5)' $it.Text 'sprint-backlog.md (comandos do ③) · ficha **Comandos implicados:**'
                    [Console]::Error.WriteLine("run start: a $($T.Id) depende de instalação aprovada no ③ que ainda não foi feita — $($it.Text). O dev não começa: a G14 a nega a ele. Executor: devolva à sessão `"$($T.Id) ⏸ falta instalar: $($it.Text)`"; a sessão a roda, registra com run.ps1 allow -Ran `"$(@($it.Data) -join ';')`" e chama o run.ps1 next.")
                    exit 2
                }
                # v3.79.0 (Contrato 3): a decisão que o dev segue não manda comando que a G14 nega (garden S9: "git checkout --" na D-18).
                'comandos' {
                    $fbTxt = $it.Text
                    Add-RunLog $S $n $T.Id 'start recusado: o plano ou a decisão manda comando que o run nunca libera → Arquiteto' $fbTxt "sprints/$n/$($T.Plan)"
                    [Console]::Error.WriteLine("run start: o plano da $($T.Id) (ou uma decisão que vale para ela) manda comando que o run nunca libera — $fbTxt. O dev não começa: a G14 o negaria no meio da construção. Arquiteto em instância curta (/arc question) com o prompt `"Reescreva sem o comando: $fbTxt. O trabalho alheio nunca se descarta — o commit da Task leva só a área dela (run.ps1) e a sobra vai ao SM. Rode plan.ps1 -Plan <plano> até comandos ok. Volte em até 5 linhas.`"; depois run.ps1 start -Task $($T.Id) de novo.")
                    exit 2
                }
                # v3.80.0 (ajuste 1; garden S9, T-162): o pré-requisito que o plano diz vir de outra Task ainda aberta, fora da
                # cadeia de "Depende de" — o dev pararia no passo 0. v3.81.0 (I2): o script grava no quadro (antes a sessão
                # acrescentava, e quando não acrescentava o next repetia o disparo).
                'dependência' {
                    $pqTxt = $it.Text
                    $ad = @(Add-BoardDeps $S $T.Id @($it.Data))
                    Add-RunLog $S $n $T.Id "start recusado: o plano diz que a Task espera $pqTxt, aberta(s) → Depende de $(if ($ad.Count) { 'gravado pelo script' } else { 'já no quadro' }) (v3.81.0)" 'plan.ps1 regra 42' "sprints/$n/$($T.Plan)"
                    [Console]::Error.WriteLine("run start: o plano da $($T.Id) diz que o pré-requisito vem de $pqTxt, que ainda não fechou(aram) — o dev não começa: pararia no primeiro passo. $(if ($ad.Count) { "O script acrescentou $($ad -join ', ') na coluna Depende de do quadro." }) Executor: devolva à sessão `"$($T.Id) ⏸ dependência: $pqTxt`"; a sessão roda run.ps1 next (a fila segue pela ordem certa).")
                    exit 2
                }
                # v3.80.0 (ajuste 2): a exceção da régua que o plano prevê precisa estar certa antes do dev — gravá-la é o último
                # passo do start, depois de toda recusa (abaixo).
                'exceções' {
                    $rxTxt = $it.Text
                    Add-RunLog $S $n $T.Id 'start recusado: exceção da régua fora do formato → Arquiteto (v3.80.0)' $rxTxt "sprints/$n/$($T.Plan)"
                    [Console]::Error.WriteLine("run start: a exceção da régua que o plano da $($T.Id) prevê não pode ser gravada — $rxTxt. O dev não começa: a régua reprovaria no verify full. Arquiteto em instância curta (/arc question) com o prompt `"Corrija as linhas '- exceção:' do plano: $rxTxt. Rode plan.ps1 -Plan <plano> até exceções ok. Volte em até 5 linhas.`"; depois run.ps1 start -Task $($T.Id) de novo.")
                    exit 2
                }
                # v3.54.1 (carta do sprint 5 do garden, item 2): plano acima do teto não vai ao dev. Com construção começada
                # (relatório em delivery/), a Task não se divide: o Arquiteto troca o trecho que a decisão derrubou. Antes da
                # construção, a divisão do run.ps1 next.
                'tamanho' {
                    $bigS = $it.Data
                    if ($it.Owner -eq 'architect') {
                        [Console]::Error.WriteLine("run start: o plano da $($T.Id) tem $($bigS.Kb) KB (teto $($script:PlanMaxKb) KB, regra 22) — o dev não começa com o plano reprovado. A construção já começou, então a Task não se divide: Arquiteto em instância curta (/arc question) com o prompt `"O plano $($bigS.Rel) passou do teto com a decisão do 🔺 GAP. Substitua no plano o texto que a decisão derrubou (passo, premissa, teste ou arquivo superado) pela decisão — não a acrescente ao lado e não corte o que segue valendo. Rode plan.ps1 -Plan <plano> até tamanho ok. Volte em até 5 linhas.`"; depois run.ps1 start -Task $($T.Id) de novo.")
                    } else {
                        [Console]::Error.WriteLine("run start: o plano da $($T.Id) tem $($bigS.Kb) KB (teto $($script:PlanMaxKb) KB, regra 22): Task grande — vai à divisão antes do dev. Rode run.ps1 next (ele dá o prompt do Arquiteto).")
                    }
                    exit 2
                }
            }
        }
        $rxS = $srS.Rx
        # v3.53.1 (plugin-report do sprint 4 do garden, item 3): dev desta Task ainda vivo (processo hospedeiro vivo e sinal de
        # vida há menos de 20 min) — outra instância poria dois devs no mesmo alvo físico.
        # v3.55.0 (F2): comando do plano que a G14 não libera → a parada única (formulário) vem antes do primeiro dev; negado
        # volta ao Arquiteto. O executor de Task não abre formulário: devolve a linha à sessão.
        if (-not $Block) {
            $csS = Get-CommandStop $T $tasks $S
            if ($csS.DeniedForT.Count) {
                [Console]::Error.WriteLine("run start: o plano da $($T.Id) declara comando que o stakeholder negou ($($csS.DeniedForT -join '; ')) — o dev não começa com ele. Arquiteto em instância curta (/arc question): trocar o comando no plano (### Comandos da Task) e rodar plan.ps1; depois run.ps1 start de novo.")
                exit 2
            }
            if ($csS.Pending.Count) {
                Set-AskRoute $Root 'comandos' $T.Id "comandos dos planos de $($T.Story) que a G14 não libera"
                [Console]::Error.WriteLine("run start: comandos dos planos de $($T.Story) que a G14 ainda não libera — nenhum dev começa antes da decisão do stakeholder. Executor: não dispare o dev; devolva à sessão a linha `"$($T.Id) 🔺 comandos → formulário`".`n" + (Format-CommandStop $csS $T))
                exit 2
            }
        }
        # v3.60.1 (sprint 6 do garden: Docker Desktop desligado na hora do APK, 4 formulários): os pré-requisitos declarados em
        # guards.json → run.prereqs sobem sozinhos antes do dev; só o que não sobe vai ao stakeholder (rota de ambiente).
        $preq = Invoke-RunPrereqs $Root
        if (-not $preq.Ok) {
            Set-AskRoute $Root 'ambiente' $T.Id $preq.Fail
            Add-RunLog $S $n $T.Id "pré-requisito fora do ar → Arquiteto (degrau 1; o start declarado não resolveu — v3.70.0)" $preq.Fail 'guards.json → run.prereqs'
            [Console]::Error.WriteLine("run start: FALHA DE AMBIENTE — $($preq.Fail). O dev não começa. Executor: devolva à sessão `"$($T.Id) 🔴 ambiente: $($preq.Fail)`"; a sessão leva ao Arquiteto (degrau 1, v3.70.0: o ambiente é do time; o stakeholder só se sobrar ação que só ele faz; a rota está gravada em espera) e, resolvido, run.ps1 start de novo.")
            exit 2
        }
        $preqNote = $preq.Lines
        if (Test-StaleSweep $T.Id) { foreach ($sa in @(Remove-StaleAgents $Root $T.Id)) { $sm0 = "registro ignorado: $(([string]$sa.type) -replace '^.*:', '') $([string]$sa.agent_id) sem ação há $([int]((Get-AgentIdleHours $sa) * 60)) min — saiu do .active-agents (foi para o .interrupted)"; Out "run start: $sm0"; Add-RunLog $S $n $T.Id $sm0 'sem sinal de vida há 20 min ou mais e sem comando da Task vivo' '.team-project/.interrupted' } }   # v3.63.0
        $liveDev = @(Select-LiveAgents @(Get-LiveAgents $Root $T.Id | Where-Object { ([string]$_.type -replace '^.*:', '') -eq 'developer' }) $T.Id)
        if ($liveDev.Count) {
            $a = $liveDev[0]; $idle = [int]((Get-AgentIdleHours $a) * 60)
            [Console]::Error.WriteLine("run start: a $($T.Id) já tem um dev vivo ($(if ($a.agent_id) { "agent_id $($a.agent_id), " })última ação $(if ($a.last) { $a.last } else { 'disparado' }) há $idle min$(if ($a.host_pid) { ", processo $($a.host_pid)" })) — não dispare outro: seriam duas instâncias no mesmo alvo. Encerre o turno e espere a volta dele; se a sessão dele foi fechada, o registro deixa de valer depois de 20 min sem sinal de vida.")
            exit 2
        }
        # v3.53.3: o dev encerrou o turno esperando um comando em segundo plano — ele volta sozinho; outro seria o segundo.
        $busyW = Get-TaskWait $Root $T.Id
        # v3.62.2: o verify em processo próprio não depende do dev que o rodou — sem dev vivo (acima), ninguém o acompanha; o dev
        # novo roda o MESMO verify e o reencontra (não abre outro). Os outros comandos vivos (accept, reparo do alvo) seguram o start.
        $script:detachedNote = ''
        if ($busyW -and $busyW.PSObject.Properties['Detached'] -and $busyW.Detached) { $script:detachedNote = $busyW.Text; $busyW = $null }
        if ($busyW) {
            [Console]::Error.WriteLine("run start: a $($T.Id) ainda tem $($busyW.Text) rodando — quem o rodou ainda não o recolheu. Não dispare outro dev (seriam dois na mesma Task e no mesmo alvo): encerre o turno; rode run.ps1 next quando ele terminar.")
            exit 2
        }
        # v3.79.0 (Contrato 2): a Task entra na construção (primeiro start, ou a volta depois de sair pelo checkpoint) — o código
        # dela já está em commit, e o que estiver pendente é de outro dono. Quem começou e o tem na área → checkpoint dela; Task
        # fechada que o tem na área → complemento dela; nenhum dono ou dois → sobra: fora da área, aviso; na área, a Task espera
        # a decisão (SM, depois degrau 1 e stakeholder — o next a leva). Só Task que já começou é dona (no garden a T-187, a
        # T-204 e a T-207 em 🟦 receberam o código de outras). Volta sem sair (evidência, ESPERANDO): o pendente é dela.
        if (Test-TaskEntering $S $T.Id) {
            $own = Resolve-PendingOwners $Root $S $T $tasks $E.Done
            foreach ($k in @($own.Open.Keys)) {
                $ow = $own.Open[$k]
                $ck = Save-OwnerCheckpoint $Root $ow.Task $ow.Files "arquivos pendentes dela no início da $($T.Id)"
                if ($ck) { Out "run start: $ck"; Add-RunLog $S $n $k $ck "início da $($T.Id) (v3.79.0: só Task que já começou é dona)" 'git' }
                Set-ForeignLeft $S $k
            }
            foreach ($k in @($own.Closed.Keys)) {
                $ow = $own.Closed[$k]
                $cpl = Save-TaskComplement $Root $S $ow.Task $ow.Files "pendente dela no início da $($T.Id) (a Task já fechou)"
                if ($cpl) { Out "run start: $cpl"; Add-RunLog $S $n $k $cpl "início da $($T.Id) (v3.79.0)" 'git' }
            }
            $outA = @(@($own.Orphans) + @($own.Ambiguous.Keys) | Where-Object { $own.InArea -notcontains $_ })
            if ($outA.Count) {
                $orTxt = "$(($outA | Select-Object -First 5) -join ', ')$(if ($outA.Count -gt 5) { " e mais $($outA.Count - 5)" })"
                Out "run start: sobra sem dono fora da área da $($T.Id): $orTxt — o dev não a toca e ela fica fora do commit da Task. Quem decide (SM): run.ps1 leftover -Owner chore, ou guards.json → treeIgnore"
                Add-RunLog $S $n $T.Id "sobra sem dono fora da área no início da Task: $orTxt" 'aviso ao SM (v3.79.0): run.ps1 leftover -Owner chore ou treeIgnore' 'git status'
            }
            if (@($own.InArea).Count) {
                $amb = [ordered]@{}; foreach ($f in @($own.InArea)) { if ($own.Ambiguous.Contains($f)) { $amb[$f] = @($own.Ambiguous[$f]) } }
                Save-LeftoverState $S $T.Id @($own.InArea) $amb 0
                $liTxt = "$((@($own.InArea) | Select-Object -First 5) -join ', ')$(if (@($own.InArea).Count -gt 5) { " e mais $(@($own.InArea).Count - 5)" })"
                Add-RunLog $S $n $T.Id "sobra sem dono NA ÁREA da Task → o dev não começa; o next leva ao SM (v3.79.0, D3)" $liTxt "sprints/$n/handoff/$($T.Id)-sobra.json"
                [Console]::Error.WriteLine("run start: há alteração sem dono na área da $($T.Id) ($liTxt)$(if ($amb.Count) { " — com mais de um dono possível: $((@($amb.Keys) | ForEach-Object { "$_ → $(@($amb[$_]) -join '/')" }) -join '; ')" }). O dev não começa: o commit dela levaria o trabalho de outro, e descartá-lo apagaria trabalho. Executor: devolva à sessão `"$($T.Id) ⏸ sobra na área → SM`"; o run.ps1 next a leva ao SM.")
                exit 2
            }
        }
        # v3.80.0 (ajuste 2, D2): as exceções previstas vão à régua pelo script, antes do dev — não há o que decidir: o DT é do PO
        # (Product Backlog) e a aceitação, da D-<k> citada. A já gravada fica como está. Sem régua no projeto, não há o que excetuar.
        $rxNote = @()
        if (@($rxS.Items).Count -and (Test-Path -LiteralPath (Join-Path $Root '.team-project/quality/baseline.json'))) {
            foreach ($rxi in @($rxS.Items)) {
                if (Test-RulerExcRecorded $Root $rxi) { continue }
                $rxr = Invoke-Child 'quality.ps1' @('-Debt', $rxi.Dt, '-Rule', $rxi.Rule, '-Path', $rxi.Key, '-Root', $Root)
                if ($rxr.Code -ne 0) {
                    $rxw = (($rxr.Out -replace '\s+', ' ').Trim())
                    Add-RunLog $S $n $T.Id "start recusado: a exceção prevista não gravou → Arquiteto (v3.80.0)" "$($rxi.Dt) · $($rxi.Rule) · $($rxi.Key): $rxw" '.team-project/quality/baseline.json'
                    [Console]::Error.WriteLine("run start: a exceção prevista $($rxi.Dt) · $($rxi.Rule) · $($rxi.Key) ($($rxi.Decision)) não gravou na régua — $rxw. O dev não começa. Arquiteto em instância curta (/arc question): corrigir a linha '- exceção:' do plano e rodar plan.ps1; depois run.ps1 start -Task $($T.Id) de novo.")
                    exit 2
                }
                $rxLine = "exceção prevista gravada na régua: $($rxi.Dt) · $($rxi.Rule) · $($rxi.Key) — $($rxi.Decision)"
                Add-RunLog $S $n $T.Id $rxLine 'plano: linha - exceção: (v3.80.0, D2); a revisão de qualidade vê a exceção no run-log e na régua' '.team-project/quality/baseline.json'
                $rxNote += $rxLine
            }
        }
        $planRel = ".team-project/sprints/$n/$($T.Plan)"
        # v3.52.2 (note.md item 9): sem "-Mark ''" — o 5.1 descarta argumento vazio em -File e o dispatch.ps1 caía com a Task
        # já em 🟨 (retomada depois de GAP).
        $dargs = @('-Role', 'developer', '-Id', $T.Id, '-Plan', $planRel, '-Root', $Root)
        if ($T.Mark -ne $E.Build) { $dargs += @('-Mark', 'build') }
        # v3.52.2 (note.md item 14): o start decide o modelo da linha — duas instâncias encerradas por falha de papel neste
        # bloco → a terceira com sonnet; quedas de ambiente (done -Result env) não contam. Chave do models.json vence.
        # v3.71.0 (M1): falha de papel é só a do código do dev (o GAP não conta), e o sonnet vale para UMA instância (D1).
        # v3.73.0: a conta sai do registro do bloqueio — as falhas desde a última ida a um dono (a resposta dele é a fronteira
        # que a emenda do plano fazia) e desde o último sonnet.
        $cnt = Update-DevCounter $T $S 'starts'
        $ledS = Get-BlockLedger $S $T.Id; $failS = Get-BlockDevFails $ledS
        $mcs = Get-ModelsConfig $Root
        if ($failS -ge 2 -and -not ($mcs.State -eq 'ok' -and ($mcs.Models.ContainsKey('developer') -or $mcs.Executor))) {
            $dargs += @('-Model', 'sonnet', '-ModelWhy', "escalonamento: $failS falha(s) do código do dev desde a última resposta de um dono$(if ($cnt.env) { "; $($cnt.env) queda(s) de ambiente não contam" }); o GAP não conta; vale para esta instância")
        }
        $dr = Invoke-Child 'dispatch.ps1' $dargs; $d = $dr.Out
        if ($dr.Code -ne 0) { [Console]::Error.WriteLine("run start: dispatch falhou — $($d.Trim())"); exit 2 }
        if ($dargs -contains 'sonnet') { $ledS.Sonnet = @($ledS.Steps).Count; Save-BlockLedger $ledS $T.Id }   # v3.71.0 (D1): só depois do disparo gravado
        Remove-Item -LiteralPath (Join-Path $tp '.safe-point') -Force -ErrorAction SilentlyContinue   # v3.52: Task em voo não é ponto seguro
        # v3.58.4 (sprint 6 do garden, T-081): o emulador que sobrou da Task anterior sai antes da construção. O primeiro accept
        # da Task o reinicia de qualquer jeito (freshStart) — ligado até lá, ele só ocupa memória ao lado do focused, do full
        # e da mutação (no garden, 4,1 GB das 11:55 às 14:01, quando o Claude Code encerrou o full por memória baixa). Não
        # libera quando a Task já fez o primeiro accept (retomada depois de GAP: o emulador é dela) nem com
        # targets.android.releaseBetweenTasks: false. A ida e a volta: target.ps1 -Release · -Repair (ou o próprio accept).
        $relNote = ''
        $tgA = Get-TargetsConfig $Root
        $anA = if ($tgA -and $tgA.PSObject.Properties['android']) { $tgA.android } else { $null }
        $relOn = [bool]($anA -and -not ($anA.PSObject.Properties['releaseBetweenTasks'] -and $anA.releaseBetweenTasks -eq $false))
        if ($relOn) {
            $accD = (Get-VerifyDir $Root $T.Id) -replace '([\\/]\.team-project[\\/])verify([\\/])', '$1accept$2'
            $fsOn = ($anA.PSObject.Properties['repair'] -and $anA.repair) -and -not ($anA.PSObject.Properties['freshStart'] -and $anA.freshStart -eq $false)
            $fsPending = $fsOn -and -not (Test-Path -LiteralPath (Join-Path $accD 'fresh-start.json'))
            if ($fsPending -or -not $T.Scenarios.Count) {
                $rl = Invoke-TargetRelease $Root
                if ($rl.Freed) { $relNote = $rl.Text } elseif ($rl.Text -match 'em uso') { $relNote = "emulador mantido — $($rl.Text)" }
            }
        }
        Set-AskRoute $Root '' -Because 'o dev começou de novo (run.ps1 start)'   # v3.58.3 (G24): dev em voo — a rota ao stakeholder que havia já foi decidida ou superada
        $foreignNow = Save-ForeignSnapshot $Root $S $T.Id   # v3.60.1: o que já estava alterado antes da Task não é dela (close R7-margem)
        $card = Write-Handoff $T $S $n
        Write-ScenarioDivergence $T $S $n
        # v3.67.8 (garden S8, T-119): com alvo android, o APK novo vem antes do accept — o dev rodava o accept sobre o APK de
        # antes da mudança, o accept recusava (exit 2) e ninguém tinha a ordem de gerar o APK.
        $bhS = Get-ApkBuildHint $Root
        $acc = if ($T.Scenarios.Count -and (Get-TargetsConfig $Root)) { $(if ($bhS) { ", depois $bhS (o accept recusa o APK mais velho que o código, exit 2)," } else { '' }) + " e accept.ps1 -Task $($T.Id)$(Get-AcceptArgs $T) no alvo" + $(if ($T.AcceptCommand) { ' (ele roda o executor do projeto do **Aceite:** do plano; não rode o executor direto)' } else { '' }) } else { '' }
        if (-not $T.Scenarios.Count -and (Get-TargetsConfig $Root)) { $acc = '. O accept não roda nesta Task (sem cenário no alvo): não o rode, e a falta dele não é 🔺 GAP' }   # v3.81.5
        # v3.56.0 (H2): o plano manda nos cenários; a ordem do cartão que o contradiga é GAP de processo, não do plano.
        $acc += ". Cenários: o plano manda — ordem do cartão que contradiga o plano é 🔺 GAP de processo (diga 'processo' no GAP), não do plano"
        $blk = if ($Block) { " Bloco $Block." } else { '' }
        # v3.57.3 (regra 35): a linha **Verificação:** do plano muda o que o dev roda no fim.
        $vrfTxt = switch ([string]$(if ($T.Verification) { $T.Verification.Mode })) {
            'dispensada' { "O plano dispensa o verify full (**Verificação:** dispensada — $($T.Verification.Reason)): cole no relatório a saída do comando que prova a Task; o QA revisa a dispensa no portão" }
            'comando' { "Rode verify.ps1 -Mode focused durante (sem -Tests ele roda só o comando do plano, ``$($T.Verification.Command)``), -Mode full no fim (o comando do plano entra como o passo 'plano'), -Mode mutation se o plano tem **Mutações:**" }
            default { 'Rode verify.ps1 -Mode focused durante, -Mode full no fim, -Mode mutation se o plano tem **Mutações:**' }
        }
        Out ($d.Trim())
        Out "  cartão: $card"
        if ($script:detachedNote) { Out "  verify: $($script:detachedNote) — segue em processo próprio, sem dev acompanhando; o dev novo roda o MESMO comando do verify e a reencontra (não abre outra rodada)" }
        if ($relNote) { Out "  alvo: $relNote" }
        foreach ($pn in @($preqNote)) { if ($pn) { Out "  pré-requisito: $pn" } }
        foreach ($rn in @($rxNote)) { if ($rn) { Out "  régua: $rn" } }
        if ($foreignNow -and @($foreignNow).Count) { Out "  alheios: $(@($foreignNow).Count) arquivo(s) já alterado(s) antes da $($T.Id) ($((@($foreignNow) | Select-Object -First 3) -join ', ')$(if (@($foreignNow).Count -gt 3) { '…' })) — não são da Task: ficam fora do commit dela e o close não os cobra; o dev não os toca" }
        # v3.51.4: o formato que o close.ps1 lê (garden item 17), a retomada do verify parcial (exit 3, garden item 18) e o
        # alvo pelo target.ps1, sem adb nem espera à mão (note.md item 4).
        $tgt = if (Get-TargetsConfig $Root) { " Alvo: confira com target.ps1 -Target <alvo> (com -Repair ele reinicia e espera); não use adb nem Start-Sleep." } else { '' }
        # v3.58.4: o emulador fica fora durante a construção; o dev o sobe só para o comando do projeto que precisa do aparelho.
        if ($relOn) { $tgt += " O emulador fica desligado durante a construção (memória): suba-o com target.ps1 -Target android -Repair só quando um comando do projeto precisar do aparelho (instalar o APK) — o accept o religa sozinho." }
        # v3.53.6 (item 2): com ponto de retomada, o cartão traz os passos que faltam — o plano não se reabre.
        $readTxt = if ($script:CardResume) { "Retome do passo $($script:CardResume): o cartão .team-project/$card traz os passos que faltam e o que já está provado — siga por ele e não reabra o plano $planRel, salvo o trecho de que um passo precise e que o cartão não traga (offset e limit)." } else { "Leia o cartão .team-project/$card, o cabeçalho e a §6 do plano $planRel e o seu bloco — não o plano inteiro." }
        Out "  prompt do dev: `"Construa a $($T.Id) — $($T.Title).$blk $readTxt $vrfTxt$acc. Exit 3 do verify = a rodada segue em processo próprio (ou parou no -MaxMinutes): rode o MESMO comando de novo, NO MESMO TURNO, até sair 0, 1 ou 4 — ele volta a acompanhar a mesma rodada, não abre outra. Nunca encerre o turno para esperar um comando: o Claude Code encerra o comando do agente quando ele dá a resposta final, e nenhum aviso vem (v3.62.2); não sonde o log nem dispare outro verify (exit 5 = outra rodada ainda roda). Falhou, corrija você mesmo; exit 4 é ambiente: pare e diga.$tgt Dúvida de desenho: 🔺 GAP no relatório e pare. Grave a seção nova no fim de .team-project/sprints/$n/delivery/$($T.Id).md com a saída colada do verify e do accept — cada bloco de código começa com a linha do comando ('> verify.ps1 -Mode full …') e traz a saída embaixo — e ### Documentos vivos (R12) **Estado:** a consolidar. Volte em até 15 linhas (R28).`""
        Out "  ao voltar: run.ps1 done -Task $($T.Id) -Result ok|gap|env|teto (teto = o dev voltou com TETO: a G23 o parou no teto de contexto)"
        exit 0
    }

    if ($Action -eq 'done') {
        if (-not $T -or -not $Result) { [Console]::Error.WriteLine('run done pede -Task e -Result ok|gap|env|teto.'); exit 2 }
        # v3.53.3 (sprint 5 do garden): o dev "voltou" só porque encerrou o turno esperando um comando em segundo plano — a
        # entrega ainda não está no relatório. Fechar, reparar ou redisparar aqui punha um segundo dev ao lado do primeiro.
        $busyW = Get-TaskWait $Root $T.Id
        # v3.62.2: o verify em processo próprio sobrevive ao dev que voltou — mas ninguém mais o acompanha e o aviso não vem.
        # Não fecha nem espera: uma instância nova do dev roda o MESMO verify, que reencontra a rodada e entrega o resultado.
        if ($busyW -and $busyW.PSObject.Properties['Detached'] -and $busyW.Detached) {
            Out "run: a $($T.Id) tem $($busyW.Text) rodando, e o dev voltou sem o resultado — não feche. O verify segue em processo próprio (não depende do dev); rode run.ps1 start -Task $($T.Id) e dispare o dev novo: o MESMO comando do verify reencontra esta rodada, sem abrir outra, e entrega o resultado. Não espere o aviso: nenhum vem."
            exit 3
        }
        $busy = if ($busyW) { $busyW.Text } else { $null }
        if ($busy) {
            Set-NextVerdict $Root 'esperar' $T.Id "comando: $busy"
            # v3.65.0 (A3-09): "o aviso da volta dele te acorda" era a regra da v3.53.3, revogada na v3.62.2 — o Claude Code encerra
            # o comando do agente com o turno e nenhum aviso vem. Quem espera é a SESSÃO, pelo protocolo de espera (veredito acima).
            Out "run: ESPERANDO — a $($T.Id) ainda tem $busy rodando. Não rode start, reparo nem Arquiteto e não espere aviso: nenhum vem (v3.62.2). Encerre o turno devolvendo esta linha à sessão — o run.ps1 next dela segue o protocolo de espera (watcher) e redispara o executor quando o comando terminar."
            exit 3
        }
        # v3.64.4 (sprint 6 do projeto piloto, Q-S6e): o plano foi emendado com a decisão do stakeholder e o dev ainda não
        # entregou depois disso. No piloto, o executor começou pelo done com o relatório de antes da emenda, o done leu a prova
        # antiga como "não rodada" e o operator mediu de novo o código que a emenda mandava mudar (o render spec e o
        # karma.conf.js intactos). O relatório mais novo que a emenda libera o done e apaga a marca.
        $rdM = Join-Path $S "handoff/$($T.Id)-replanned.md"
        if (Test-Path -LiteralPath $rdM) {
            $dvR = Join-Path $S "delivery/$($T.Id).md"
            if (-not (Test-Path -LiteralPath $dvR) -or (Get-Item -LiteralPath $dvR).LastWriteTime -le (Get-Item -LiteralPath $rdM).LastWriteTime) {
                Add-RunLog $S $n $T.Id 'done recusado: o plano foi emendado depois do último relatório do dev → dev em instância nova pelo cartão (sem fechar nem medir)' 'handoff/<ID>-replanned.md mais novo que delivery/<ID>.md (v3.64.4)' "sprints/$n/handoff/$($T.Id)-replanned.md"
                Out "run: $($T.Id) — o plano foi emendado com a decisão do stakeholder depois do último relatório do dev (.team-project/sprints/$n/handoff/$($T.Id)-replanned.md): a evidência que existe é de antes da emenda. Não feche nem meça (nenhum operator)."
                Out "  dev em instância NOVA: run.ps1 start -Task $($T.Id) — o cartão traz o plano emendado; o dev aplica a emenda e roda a prova. Depois, run.ps1 done."
                exit 0
            }
            Remove-Item -LiteralPath $rdM -Force -ErrorAction SilentlyContinue
        }
        # v3.79.0 (Contrato 4, D4): o relatório do dev decide. "-Result ok" com 🔺 GAP aberto na seção mais recente do relatório
        # vale gap — no garden (S9, T-147) o executor rodou "done -Result ok" sem ler o retorno do dev e o operator mediu 32 min
        # de suíte numa árvore que o dev nem tocou.
        $dvText = ''; $dvSec = Get-LatestDeliverySection $S $T.Id
        if ($Result -eq 'ok') {
            $og = Get-OpenGap $S $T.Id
            if ($og) {
                $Result = 'gap'
                Add-RunLog $S $n $T.Id 'done -Result ok com 🔺 GAP aberto no relatório do dev → vale gap (o relatório decide)' ($og.Line -replace '^[#>*\-\s]+', '') "sprints/$n/delivery/$($T.Id).md"
                Out "run: $($T.Id) — o executor pediu fechar, mas a seção mais recente do relatório do dev tem 🔺 GAP aberto: vale o relatório (v3.79.0) — segue como GAP, sem medir nem fechar."
                Out "  $($og.Line)"
            }
        }
        # v3.53.3 (sprint 5 do garden): GAP da prova no alvo vai primeiro ao operator (haiku), que olha as capturas da falha.
        # Os 3 GAPs de alvo da T-041 foram ao Arquiteto (Opus, US$ 2,26) e o diagnóstico saiu errado ("APK sem os ids"): a
        # captura mostrava a tela inicial do Android. O done lê o veredito do operator: AMBIENTE → reparo · APP → dev · PLANO → Arquiteto.
        $diagRel = ".team-project/operator/$n/$($T.Id)-alvo/diagnostico.md"; $diagP = Join-Path $Root $diagRel; $diagV = ''
        if ($Result -eq 'gap') {
            $tgc = Get-TargetsConfig $Root; $dv0 = Join-Path $S "delivery/$($T.Id).md"
            $g0 = @(if ($dvSec) { [regex]::Matches($dvSec, '(?m)^.*🔺.*$') | ForEach-Object { $_.Value.Trim() } | Select-Object -Last 1 } elseif (Test-Path -LiteralPath $dv0) { [regex]::Matches((Read-Text $dv0), '(?m)^.*🔺.*$') | ForEach-Object { $_.Value.Trim() } | Select-Object -Last 1 })   # v3.79.0: a seção mais recente
            # v3.81.5 (garden S9, T-170 e T-246): a Task sem cenário no alvo não rodou accept — o GAP que cita "alvo" ou "aceite"
            # não tem captura para o operator olhar, e o diagnóstico saía de pasta vazia. Vai pela causa.
            $isTgt = [bool]($tgc -and $T.Scenarios.Count -and $g0.Count -and $g0[0] -match '(?i)alvo|aceite|accept|emulador|tag n[ãa]o encontrada|tag ausente')
            if ($isTgt) {
                $fresh = (Test-Path -LiteralPath $diagP) -and (Test-Path -LiteralPath $dv0) -and (Get-Item -LiteralPath $diagP).LastWriteTime -ge (Get-Item -LiteralPath $dv0).LastWriteTime
                if ($fresh) { $vm = [regex]::Match((Read-Text $diagP), '(?im)^\W*Veredito\W*\s*(AMBIENTE|APP|PLANO)'); if ($vm.Success) { $diagV = $vm.Groups[1].Value.ToUpperInvariant() } }
                if (-not $fresh) {
                    $tn = @($tgc.PSObject.Properties | ForEach-Object { $_.Name })[0]
                    $accRel = (((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/').Substring($Root.Length + 1) -replace '\\', '/')
                    Add-RunLog $S $n $T.Id '🔺 GAP da prova no alvo → operator diagnostica pelas capturas antes do Arquiteto' ($g0[0] -replace '^[#>*\-\s]+', '') $diagRel
                    Out "run: $($T.Id) com 🔺 GAP na prova no alvo — antes do Arquiteto, o operator olha as capturas da falha (centavos; o Opus só entra se for plano):"
                    Out "  $(Get-AgentLine 'operator')"
                    # v3.63.1: o mesmo roteiro do diagnóstico do portão — as capturas, o registro do aparelho e o sinal do app; com
                    # APP ou PLANO, o elemento a tocar e onde ele fica na tela.
                    $ajG = $null; $arG = Join-Path $Root "$accRel/result.json"; if (Test-Path -LiteralPath $arG) { try { $ajG = Read-Text $arG | ConvertFrom-Json } catch { } }
                    Out "  prompt: `"$(Get-AcceptDiagPrompt "executor $($T.Id)" $T.Id $accRel $diagRel $tn $plugin (Get-AcceptDiagnosisNeed $ajG))`""
                    Out "  depois: run.ps1 done -Task $($T.Id) -Result gap de novo — o done lê o veredito: AMBIENTE → reparo e dev novo · APP → dev novo com o diagnóstico · PLANO → Arquiteto"
                    exit 0
                }
                # v3.65.10 (item C): APP só com o app do aparelho conferido com o build da árvore (result.json → fresh); sem isso
                # o elemento ausente pode ser o app de antes da mudança — vale PLANO, e o Arquiteto decide (reconstruir e reinstalar).
                if ($diagV -eq 'APP') {
                    $arF = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'; $fgap = ''
                    if (Test-Path -LiteralPath $arF) { try { $fgap = Get-AcceptFreshGap (Read-Text $arF | ConvertFrom-Json) } catch { } }
                    if ($fgap) {
                        $diagV = 'PLANO'; if (-not $Cause -and -not $Nature) { $Cause = 'design' }   # a causa é conhecida: o Arquiteto decide o build
                        Add-RunLog $S $n $T.Id 'operator: APP sem o frescor do app conferido → vale PLANO (Arquiteto): build não conferido' $fgap $diagRel
                        Out "run: o operator diagnosticou APP na prova da $($T.Id), mas $fgap — sem essa conferência o elemento ausente pode ser o app de antes da mudança (v3.65.10). Vale PLANO: o Arquiteto decide (reconstruir e reinstalar o APK; declarar targets.android.apk/apkSources)."
                    }
                }
                if ($diagV -eq 'AMBIENTE') { $Result = 'env'; Out "run: o operator diagnosticou AMBIENTE na prova da $($T.Id) ($diagRel) — rota de queda de ambiente:" }
                elseif ($diagV -eq 'APP') {
                    $null = Add-BlockStep $S $T.Id (ConvertTo-BlockSig @("APP na prova no alvo: $diagRel")) ([string](Get-WorkTree $Root)) 'dev' 'fail'   # v3.73.0: falha do código do dev
                    $card = Write-Handoff $T $S $n
                    Add-RunLog $S $n $T.Id 'operator: APP (a tela certa estava aberta e o elemento faltou) → dev em instância nova com o diagnóstico' 'veredito do operator pelas capturas da falha' $diagRel
                    Out "run: o operator diagnosticou APP na prova da $($T.Id) — defeito do código, não do alvo nem do plano. Dev em instância NOVA: run.ps1 start -Task $($T.Id) (o cartão .team-project/$card aponta o diagnóstico $diagRel) e rode run.ps1 done de novo"
                    exit 0
                }
            }
        }
        if ($Result -eq 'gap') {
            $dvp = Join-Path $S "delivery/$($T.Id).md"
            # v3.79.0 (Contrato 4): o GAP e a causa se leem na seção mais recente do relatório — a de uma rodada antiga não decide.
            $dvText = if ($dvSec) { $dvSec } elseif (Test-Path -LiteralPath $dvp) { Read-Text $dvp } else { '' }
            $og2 = Get-OpenGap $S $T.Id
            $gl = @(if ($og2) { $og2.Line } elseif ($dvText) { [regex]::Matches($dvText, '(?m)^.*🔺.*$') | ForEach-Object { $_.Value.Trim() } | Select-Object -Last 1 })
            # v3.57.0 (plugin-report do sprint 5 do garden, item 9): a natureza que o dev marcou no GAP (**Natureza:** — gap.md)
            # decide quem responde. produto = decisão do stakeholder (o ciclo do Arquiteto não a resolve: A3 do garden);
            # aparência = parecer curto do Arquiteto; desenho = ciclo completo.
            # v3.57.1 (note.md item 6): no sprint 5 do garden a linha veio em 2 de 22 GAPs — a lista não tinha o que os GAPs eram
            # (processo: cartão × plano, ordem do verify; ambiente: alvo, prazo, ferramenta, massa) e o dev escrevia a classe
            # na linha do 🔺 ("🔺 GAP (ambiente / massa)"). Sem o dado, não se decide se o GAP de aparência pode ir a um modelo
            # mais barato. Agora: processo e ambiente entram (ciclo completo, como antes); vale a linha **Natureza:**, senão a
            # palavra na linha do 🔺; sem nenhuma, o done RECUSA (exit 2) antes de qualquer efeito e o executor classifica pelo
            # texto do GAP com -Nature — sem dev novo só por uma linha. O run-log grava "🔺 GAP [<natureza>]" para a contagem.
            # v3.63.0: a linha é **Cause:** (code · design · scenario · screen · requirement · environment · appearance · process); **Natureza:** e os nomes antigos seguem aceitos (sinônimos).
            $natRe = '(code|design|scenario|screen|requirement|environment|appearance|process|apar[êe]ncia|desenho|produto|processo|ambiente)'
            $natM = $null; if ($dvText) { $natM = @([regex]::Matches($dvText, "(?im)^\*\*(?:Cause|Natureza):\*\*\s*$natRe\b") | Select-Object -Last 1) | Select-Object -First 1 }
            $natRaw = if ($natM) { $natM.Groups[1].Value } elseif ($gl.Count -and $gl[0] -match "(?i)\b$natRe\b") { $Matches[1] } elseif ($Cause) { $Cause } elseif ($Nature) { $Nature } else { '' }
            $natSrc = if ($natM) { 'dev' } elseif ($natRaw -and -not $Nature -and -not $Cause) { 'linha do 🔺' } elseif ($natRaw) { 'executor (-Cause)' } else { '' }
            $nat = ConvertTo-Cause $natRaw; if ($nat -eq 'code') { $nat = 'design' }   # o GAP do dev nunca é 'code' (o código é dele): vale como desenho
            if (-not $nat) {
                $gline0 = if ($gl.Count) { ($gl[0] -replace '^[#>*\-\s]+', '') } else { '(nenhuma linha com 🔺 no relatório)' }
                Out "run: o 🔺 GAP da $($T.Id) veio sem causa (nem **Cause:** no relatório, nem a palavra na linha do 🔺): $gline0"
                Out "  executor: leia o GAP em .team-project/sprints/$n/delivery/$($T.Id).md e rode de novo: run.ps1 done -Task $($T.Id) -Result gap -Cause <appearance | design | scenario | screen | requirement | process | environment>"
                Out "  appearance = medida ou marcação (espaço, alinhamento, quebra, tamanho, rótulo) · design = o plano não serve (estrutura, contrato, fluxo) · scenario = o .scn está errado ou desatualizado · screen = a tela não previa o caso (estado, layout, fluxo) · requirement = regra ou critério confuso, mudança de escopo · process = regra do time ou do plugin em conflito (cartão × plano, comando negado, ordem do verify) · environment = alvo, emulador, prazo de comando, ferramenta ou massa de dados"
                exit 2
            }
            # v3.51.4 (garden item 22): Task que a sessão já marcou 🟪 volta a 🟨 — ela segue na construção até o GAP se resolver.
            if ($T.Mark -eq $E.QA) { $mo = Set-Mark $T.Id 'build' 'sessão (run.ps1 done -Result gap)'; if ($mo) { Out "  $mo" } }
            # v3.73.0 (garden S9, T-130): a assinatura do bloqueio no GAP — as linhas do close que reprovam (sem -Apply) e a causa.
            # O mesmo GAP, na mesma árvore, depois de um dono o receber, não vai a ele de novo: sobe (Write-BlockLadder).
            $gOwn = Resolve-ImpasseOwner $nat
            $gWant = if ($gOwn -and $gOwn.Role) { [string]$gOwn.Role } else { 'architect' }
            $prG = Invoke-Child 'close.ps1' @('-Task', $T.Id, '-Root', $Root)
            $badG = @(if ($prG.Code -ne 0) { $prG.Out -split "`r?`n" | Where-Object { $_ -match '\|\s*(R7[\w-]*|R12)\s*\|\s*falhou' } | ForEach-Object { ($_ -replace '\s+', ' ').Trim() } })
            $sigG = ConvertTo-BlockSig $badG $nat; $treeG = [string](Get-WorkTree $Root)
            $decG = Get-BlockDecision (Get-BlockLedger $S $T.Id).Steps $sigG $treeG $gWant
            if ($decG.To -eq 'ladder') { Write-BlockLadder $T $S $n $sigG $treeG $decG (@($gl | ForEach-Object { $_ -replace '^[#>*\-\s]+', '' }) + $badG); exit 0 }
            $null = Add-BlockStep $S $T.Id $sigG $treeG $gWant 'gap'   # v3.71.0 (M1): o GAP não sobe o modelo do dev
            # v3.64.0 (item 6 A): a Task espera a decisão do GAP — o código dela vai num checkpoint (só o escopo do plano).
            $ckG = Save-TaskCheckpoint $Root $S $T 'espera a decisão do 🔺 GAP'; if ($ckG) { Out "  $ckG" }
            $card = Write-Handoff $T $S $n
            # v3.53.4: Task do plano externo — a decisão do GAP vai num pacote, não ao Arquiteto Opus; a Task espera o retorno.
            $plx = Get-RunPlanner $Root
            if ($plx -and (Test-ExternalTask $plx $T.Id) -and (Get-Ficha $Root $n $T.Id)) {
                $gline = if ($gl.Count) { $gl[0] -replace '^[#>*\-\s]+', '' } else { '' }
                $gp = Start-GapPack $T $gline
                Add-RunLog $S $n $T.Id "🔺 GAP [$nat · $natSrc] → external plan: pacote $($gp.Name) com o stakeholder; a Task espera a decisão" $(if ($gline) { $gline } else { 'GAP no relatório do dev' }) "sprints/$n/pack/out/$($gp.Name).zip"
                Out "run: $($T.Id) com 🔺 GAP — a decisão vai ao plano externo (guards.json → run.planner external), não ao Arquiteto Opus: pacote .team-project/sprints/$n/pack/out/$($gp.Name).zip (a pasta ao lado, para o app do Codex)$(if ($diagV) { " com o diagnóstico do operator (veredito $diagV)" })."
                Out "  executor: não dispare Arquiteto nem start. Devolva à sessão a linha `"$($T.Id) 🔺 GAP → external plan $($gp.Name)`" — o run.ps1 next mostra o pacote ao stakeholder e só reconstrói a Task quando a decisão voltar (plan.ps1 ok)."
                exit 0
            }
            # v3.63.0: requisito vai ao PO (o canal do stakeholder: o que for dele, ele devolve em STAKEHOLDER:), tela ao UX e
            # cenário ao QA — antes, 'produto' ia direto ao formulário do stakeholder e a especificação da tela ficava sem o caso.
            # v3.66.0 (R36, item G): o dono da causa vem da matriz de impasses (hooks/impasses.json → causes e roles), não de um
            # mapa daqui; a causa cujo dono é o Arquiteto segue o ciclo do Arquiteto, abaixo. ($gOwn: acima, v3.73.0)
            # v3.66.0 (item H): a sequência que a G7 deixa o executor disparar para este GAP (dono → … → dev), da matriz.
            $gSeq = Set-GapRoute $Root $T.Id $nat
            Out "  sequência deste 🔺 GAP (matriz de impasses, §1a; a G7 a confere): $(@($gSeq | ForEach-Object { $_ }) -join ' → ') (e o operator, que mede)"
            if ($gOwn -and $gOwn.Role -ne 'architect') {
                $o = @($gOwn.Role, $gOwn.Command, $gOwn.Label.ToUpperInvariant(), $gOwn.Short); $gline = if ($gl.Count) { $gl[0] -replace '^[#>*\-\s]+', '' } else { 'GAP no relatório do dev' }
                # v3.68.2 (F4): a rota espera o PO — o que ele subir em STAKEHOLDER: passa a ready pelo impasse.ps1 ladder.
                if ($nat -eq 'requirement') { Set-AskRoute $Root 'gap-produto' $T.Id $gline -WaitsFor 'po'; Out "  o PO devolveu STAKEHOLDER: <pergunta> → $plugin/impasse.ps1 ladder -Summary `"<o que o PO subiu>`" -Text `"<a pergunta em linguagem simples>`" e só então o formulário (a G24 recusa antes)" }
                Add-RunLog $S $n $T.Id "🔺 GAP [$nat · $natSrc] → $($o[1]) em instância nova$(if ($nat -ne 'scenario') { '; o Arquiteto registra a decisão no plano (parecer curto)' }); o dev volta pelo start" $gline "sprints/$n/delivery/$($T.Id).md"
                Out "run: $($T.Id) com 🔺 GAP de causa $($o[2]) — quem decide é $($o[3]), não o Arquiteto (v3.63.0):"
                Out "  $(Get-AgentLine $o[0])"
                $taskG = switch ($nat) {
                    'requirement' { "decida o 🔺 GAP de requisito da $($T.Id) (regra, critério ou escopo). O que é decisão do stakeholder (muda o que o usuário vê ou faz, ou o escopo), devolva na primeira linha STAKEHOLDER: <a pergunta e as opções> — a sessão leva em formulário" }
                    'screen' { "decida o 🔺 GAP de tela da $($T.Id): acrescente na especificação da tela o caso que faltou (estado, layout, fluxo) e diga em 3 linhas o que o dev deve fazer" }
                    default { "o dev da $($T.Id) achou o cenário errado ou desatualizado: corrija o .scn (só o cenário citado) e rode $plugin/accept.ps1 -ParseOnly" }
                }
                Out "  prompt: `"$($o[1]) — $taskG. O GAP está em .team-project/sprints/$n/delivery/$($T.Id).md (a seção mais recente) e o plano em .team-project/sprints/$n/$($T.Plan). Volte em até 15 linhas.`""
                Out $(if ($nat -eq 'scenario') { "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo" } else { "  depois: Arquiteto em instância NOVA, PARECER CURTO, registra a decisão no plano (/arc question); dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo" })
                Out "  executor: se a volta começa por STAKEHOLDER:, devolva à sessão a linha `"$($T.Id) 🔺 GAP $nat → stakeholder`" (ela leva em formulário); senão, siga o depois"
                exit 0
            }
            $gapPre = if ($nat -eq 'appearance') { 'PARECER CURTO (GAP de aparência ou marcação): responda só a medida ou a marcação, aplicando o envelope do plano quando houver, em até 8 linhas, e registre no plano apenas o trecho que a decisão muda; se ao ler for decisão de produto, diga "produto" e pare. ' } else { '' }
            if ($nat -eq 'appearance') { Out "run: GAP de causa APPEARANCE — parecer curto do Arquiteto (até 8 linhas), não o ciclo completo." }
            else { Out "run: GAP de causa $($nat.ToUpperInvariant()) ($natSrc) — ciclo completo do Arquiteto." }
            Add-RunLog $S $n $T.Id "🔺 GAP [$nat · $natSrc] → Arquiteto em instância nova (/arc question); a decisão fica no plano (R9)" $(if ($gl.Count) { $gl[0] -replace '^[#>*\-\s]+', '' } else { 'GAP no relatório do dev' }) "sprints/$n/delivery/$($T.Id).md"
            Out "run: $($T.Id) com 🔺 GAP — Arquiteto em instância NOVA (o cache de 5 min do anterior já venceu; C1), modo /arc question (rota gravada no run-log.md):"
            Out "  $(Get-AgentLine 'architect')"
            # v3.57.2 (note.md item 23, decisão do stakeholder de 09/11: contexto enxuto): o Arquiteto decide pelo recorte — o GAP,
            # o cabeçalho do plano e os passos que o GAP cita —, não pelo plano inteiro (30 KB na T-042; 43 decisões de GAP no
            # sprint 5, 69 % do custo dos subagentes no Arquiteto em Opus). O plano inteiro só se o recorte não bastar.
            $cut = Write-GapCut $T $S $n
            Out "  prompt: `"$($gapPre)Decida o 🔺 GAP da $($T.Id) pelo RECORTE .team-project/$cut (o GAP, o cabeçalho do plano e os passos que ele cita) e o cartão .team-project/$card$(if ($diagV) { ", diagnóstico do operator $diagRel (veredito $diagV)" }). Abra o plano inteiro (.team-project/sprints/$n/$($T.Plan)) ou o relatório (.team-project/sprints/$n/delivery/$($T.Id).md) só se o recorte não bastar, e diga no retorno o que faltou nele. Registre a decisão no plano (R9) com o Edit, no lugar do texto que ela derruba (passo, premissa, teste ou arquivo superado) — delta, não o plano reescrito (o Write de plano existente é negado no run) e não ao lado: o plano tem teto de $($script:PlanMaxKb) KB e o run.ps1 start recusa o plano acima dele. Toda decisão declara duas linhas (v3.56.0, regra 29): **Origem:** previsão | conhecimento | requisito | ambiente | processo (confirme a sugestão do dev) e **Lição:** projeto (fato deste sistema que vai se repetir → K no knowledge.md no fechamento) | stack:<nome> (comportamento do framework, vale para qualquer projeto com a mesma stack → armadilha da camada local) | plugin (defeito ou regra do plugin → ocorrência de plugin, sem contexto do projeto) | nenhuma (previsão única). No plano: **Decisão do GAP $($T.Id) (<data>):** <a decisão>, com as duas linhas embaixo. Grave-a UMA vez como D-<k> em .team-project/architect/decisions/S$n.md (## D-<k> — <título>, **Vale para:** todas | T-… | <glob> | plano: <termo que o plano traz> — só essas formas, texto livre reprova; comentário entre parênteses —, as duas linhas, a regra em até 5 linhas) quando ela vale para mais de uma Task do sprint (alvo, APK, teste instável, regra de processo) OU a Lição é projeto ou stack — e no plano só a referência em **Decisões:** D-<k> — não copie o texto em plano nenhum: o cartão de cada Task a traz. Decisão ou K que já está lá: só a referência. Rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan) antes de voltar. $(Get-NotTeamExit $T.Id) Não escreva código nem rode build. Volte em até 15 linhas.`""
            Out "  depois: dev em instância NOVA com a decisão — run.ps1 start -Task $($T.Id) (o cartão regerado aponta o plano com a decisão) e rode run.ps1 done de novo; se o Arquiteto pôs a Task em 🔴, o start recusa — devolva a linha 🔴 à sessão"
            exit 0
        }
        if ($Result -eq 'env') {
            $tg = Get-TargetsConfig $Root; $names = @(if ($tg) { $tg.PSObject.Properties | ForEach-Object { $_.Name } })
            $ec = Update-DevCounter $T $S 'env'   # v3.52.2 (item 14): queda de ambiente não conta para o escalonamento do dev
            # v3.65.14 (A): o estado do diagnóstico AMBIENTE × PROVA (lido aqui; decidido só na rota de reparo, abaixo).
            $edRel = "operator/$n/$($T.Id)-ambiente.md"; $edP = Join-Path $Root ".team-project/$edRel"
            $envSt = Get-EnvDiagState $T $S
            $envDg = Read-EnvDiag $edP $envSt.asked
            # v3.54.2 (carta do sprint 5 do garden, item 3): o accept parou no ESTADO DE PARTIDA (os 2 primeiros cenários na
            # mesma tela, nenhum passou — startState no result.json). O reparo do emulador não muda a tela de partida e a
            # reabertura automática repetiria o accept que não passa (T-063: 🔴 → 🟪 → 🔴 → 🟪 → 🔴, um operator em cada).
            # Bloqueio sem a etiqueta da prova pendente; a decisão é do stakeholder.
            $arjS = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
            $ass = $null; if (Test-Path -LiteralPath $arjS) { try { $ass = Read-Text $arjS | ConvertFrom-Json } catch { } }
            # v3.62.0: CONFIGURAÇÃO DO ALVO (campo configuration do result.json) — o alvo, como está declarado, não prova nada:
            # APK sem a depuração da WebView, Node antigo, app híbrido com o uiautomator. Nem o app, nem queda, nem decisão do
            # Arquiteto: sem reparo, sem dev, sem reabertura automática; o guards.json e o build são do stakeholder. O
            # "IDS NÃO PUBLICADOS" de um result.json antigo (v3.57.1) é lido como esta configuração.
            $cfgA = if ($ass -and $ass.PSObject.Properties['configuration'] -and $ass.configuration) { [string]$ass.configuration }
                    elseif ($ass -and [string]$ass.environment -match '^IDS NÃO PUBLICADOS') { 'app híbrido: a WebView não publica o id HTML no uiautomator — declare guards.json → targets.android.locator = "cdp" (standards/test-ids.md §6)' }
                    else { '' }
            if ($cfgA) {
                $cS = (($cfgA -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($cS.Length -gt 160) { $cS = $cS.Substring(0, 160) + '…' }
                Set-AskRoute $Root 'configuracao-do-alvo' $T.Id $cS
                Add-RunLog $S $n $T.Id "accept: configuração do alvo ($cS) → 🔴 sem reparo nem reabertura automática; decisão do stakeholder" 'configuration no result.json do accept' "accept/$n/$($T.Id)/result.md"
                Out "run: $($T.Id) — o accept parou na CONFIGURAÇÃO DO ALVO: $cS. Não é defeito do código, nem queda do alvo, nem decisão do Arquiteto: o reparo não resolve e o dev não depura."
                Out "  1. $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"configuração do alvo — $cS`" -Cause target-configuration"
                Out "  2. devolva `"$($T.Id) 🔴 bloqueada: configuração do alvo · a fila segue`". A sessão leva ao stakeholder num formulário (R22) a correção que a mensagem aponta (guards.json → targets.android, ou o build de debug do app — são dele); corrigido, mark.ps1 -Task $($T.Id) -To qa -Reopen resume e o accept pelo operator."
                exit 0
            }
            # v3.67.10 (garden S8, T-119): FERRAMENTA DO PROJETO (campo tooling do result.json) — a massa de dados falhou com o
            # alvo respondendo. Nem queda (não soma, sem reparo: no garden o reparo reiniciou um emulador sadio) nem stakeholder:
            # o script é código do projeto, e quem decide a correção é o Arquiteto, no plano; depois, dev novo.
            $tlA = if ($ass -and $ass.PSObject.Properties['tooling'] -and $ass.tooling -and (-not $ass.tree -or [string]$ass.tree -eq [string](Get-WorkTree $Root))) { [string]$ass.tooling } else { '' }
            if ($tlA) {
                $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                Write-ToolingRoute $T $S $n $tlA "accept/$n/$($T.Id)/result.md" 'campo tooling no result.json do accept (o alvo respondeu ao pré-voo)'
                exit 0
            }
            if ($ass -and $ass.PSObject.Properties['startState'] -and $ass.startState) {
                $stS = (([string]$ass.startState -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($stS.Length -gt 90) { $stS = $stS.Substring(0, 90) + '…' }
                $shS = @($ass.results | Where-Object { $_.shot } | ForEach-Object { [string]$_.shot }) | Select-Object -Last 1
                # v3.60.1: com a política do projeto (guards.json → run.deviceProofFallback "teste"), a decisão já está tomada —
                # a prova por teste é aplicada aqui e a Task segue ao fechamento, sem formulário e sem 🔴.
                if (Test-DeviceProofPolicy $Root) {
                    $kind = 'estado de partida'
                    $pl = @(Invoke-ProveByTest $T "$kind — $stS" 'política do projeto (guards.json → run.deviceProofFallback)')
                    Out "run: $($T.Id) — o accept parou (${kind}: $stS). Política do projeto (guards.json → run.deviceProofFallback = teste): provada pelos testes do plano, sem formulário; a conferência no aparelho vai à validação do sprint."
                    foreach ($x in $pl) { Out "  $x" }
                    Say "$(Get-RunLabel $T.Id) não pôde ser conferida no celular; pela regra que você deixou, ela segue comprovada pelos testes automáticos e o celular fica para a revisão final."
                    Out "  executor: rode run.ps1 done -Task $($T.Id) -Result ok (fecha pela evidência; o accept não é mais pedido). Não abra formulário."
                    exit 0
                }
                # v3.78.1: o cenário é do QA (matriz §1, proof) — ele confere o começo do .scn ANTES do formulário; a rota espera por
                # ele (waitsFor qa) e o formulário só leva o que é do stakeholder: o estado de partida (baseline) ou a prova por teste.
                Set-AskRoute $Root 'estado-de-partida' $T.Id $stS -WaitsFor 'qa'
                Add-RunLog $S $n $T.Id "accept parado no estado de partida ($stS) → 🔴 sem reabertura automática; o QA confere o começo do cenário antes do stakeholder" 'startState no result.json do accept (2 primeiros cenários na mesma tela, nenhum passou)' "accept/$n/$($T.Id)/result.md"
                $shTxt = if ($shS) { $shS } else { "accept/$n/$($T.Id)/shots/" }
                Out "run: $($T.Id) — o accept parou no ESTADO DE PARTIDA: $stS. Não é defeito do código nem queda do alvo: o reparo do emulador não muda a tela de partida e o dev não depura."
                Out "  1. $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"estado de partida — $stS`" -Cause starting-state (sem a etiqueta da prova pendente: o run.ps1 next não a reabre sozinho)"
                Out "  2. devolva `"$($T.Id) 🔴 bloqueada: estado de partida · a fila segue`". A sessão dispara o QA (/qa, instância curta) com a captura $shTxt e o .scn da História: o cenário supõe uma tela de partida que o app não mostra? Ajustou o .scn: mark.ps1 -Task $($T.Id) -To qa -Reopen resume e o accept pelo operator — sem formulário. O cenário está certo e falta o app começar naquele estado: $plugin/impasse.ps1 ladder -Summary `"<o que o QA conferiu>`" e só então o formulário (R22): declarar o estado de partida (guards.json → targets.android.baseline = o nome de uma massa de targets.android.seeds) ou provar por teste (run.ps1 prove -Task $($T.Id) -By stakeholder -Because `"<motivo>`", e ofereça gravar a política em guards.json → run.deviceProofFallback = `"teste`")."
                exit 0
            }
            # v3.63.1 (sprint 6 do projeto piloto, pedido 1): o accept que parou por ambiente com sinal do app (reiniciado, WebView
            # recriada, sem foco, fechado) ou com cenário que falhou antes da interrupção passa pelo diagnóstico ANTES da rota de
            # ambiente — "app não ficou na frente" sozinho não é prova de ambiente. AMBIENTE → segue abaixo; APP → dev com o
            # diagnóstico; PLANO → o QA (o .scn) ou o Arquiteto (contrato de ids, plano), com o elemento e onde ele fica.
            $needE = Get-AcceptDiagnosisNeed $ass
            $sameE = $ass -and (-not $ass.tree -or [string]$ass.tree -eq [string](Get-WorkTree $Root))
            if ($needE.Need -and $sameE) {
                $dE = Read-AcceptDiagnosis $diagP $arjS
                $accRelE = (((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/').Substring($Root.Length + 1) -replace '\\', '/')
                if (-not $dE) {
                    $tnE = @($names | Where-Object { $_ -in 'android', 'web' })[0]
                    Add-RunLog $S $n $T.Id 'accept parou com sinal do app ou cenário falhado → operator diagnostica antes da rota de ambiente' $(if ($needE.Signal) { $needE.Signal } else { "falharam: $(@($needE.Failed) -join ', ')" }) $diagRel
                    Out "run: $($T.Id) — o accept parou$(if ($needE.Signal) { " com sinal do app ($($needE.Signal))" })$(if (@($needE.Failed).Count) { " e $(@($needE.Failed) -join ', ') falhou(aram)" }). Antes de tratar como ambiente, o operator diagnostica pelas capturas e pelo registro do aparelho (v3.63.1):"
                    Out "  $(Get-AgentLine 'operator')"
                    Out "  prompt: `"$(Get-AcceptDiagPrompt "executor $($T.Id)" $T.Id ".team-project/$($accRelE -replace '^\.team-project/', '')" $diagRel $tnE $plugin $needE)`""
                    Out "  depois: run.ps1 done -Task $($T.Id) -Result env de novo — o done lê o veredito: AMBIENTE → reparo e dev novo · APP → dev novo com o diagnóstico · PLANO → o QA (o .scn) ou o Arquiteto, com o elemento e onde ele fica"
                    exit 0
                }
                $elw = "$(if ($dE.Element) { " · elemento: $($dE.Element)" })$(if ($dE.Where) { " · onde: $($dE.Where)" })"
                if ($dE.Verdict -eq 'APP') {
                    $null = Add-BlockStep $S $T.Id (ConvertTo-BlockSig @("APP na prova no alvo$elw")) ([string](Get-WorkTree $Root)) 'dev' 'fail'   # v3.73.0: falha do código do dev
                    $card = Write-Handoff $T $S $n
                    Add-RunLog $S $n $T.Id "operator: APP na prova no alvo$elw → dev em instância nova com o diagnóstico (não é ambiente)" 'veredito do operator pelas capturas e pelo registro do aparelho' $diagRel
                    Out "run: o operator diagnosticou APP na prova da $($T.Id)$elw — defeito do código, não do alvo. Dev em instância NOVA: run.ps1 start -Task $($T.Id) (o cartão .team-project/$card aponta o diagnóstico $diagRel) e rode run.ps1 done de novo"
                    exit 0
                }
                if ($dE.Verdict -eq 'PLANO') {
                    $toQa = $dE.Owner -eq 'QA'
                    Add-RunLog $S $n $T.Id "operator: PLANO na prova no alvo$elw → $(if ($toQa) { '/qa corrige o .scn' } else { '/arc question' }) em instância nova; o dev volta pelo start" 'veredito do operator pelas capturas e pelo registro do aparelho' $diagRel
                    if ($dE.FreshGap) { Out "run: o operator disse APP, mas $($dE.FreshGap) — sem essa conferência o elemento ausente pode ser o app de antes da mudança; vale PLANO com o Arquiteto (v3.65.10)" }
                    Out "run: o operator diagnosticou PLANO na prova da $($T.Id)$elw — nem o código nem o alvo: $(if ($toQa) { 'o cenário' } elseif ($dE.FreshGap) { 'o build no aparelho não foi conferido' } else { 'o contrato de ids ou o plano' }) (v3.63.1):"
                    Out "  $(Get-AgentLine $(if ($toQa) { 'quality-assurance' } else { 'architect' }))"
                    if ($toQa) { Out "  prompt: `"/qa — o cenário da $($T.Id) não prova o critério como está: leia o diagnóstico $diagRel (veredito PLANO$elw) e corrija só o(s) cenário(s) citado(s) no .scn — o passo que toca o elemento certo, na tela e na posição que o diagnóstico diz (e a volta à tela depois de recriar a WebView ou reabrir o app, se for o caso); rode $plugin/accept.ps1 -ParseOnly. Volte em até 10 linhas.`"" }
                    else { Out "  prompt: `"/arc question — decida a falha da prova no alvo da $($T.Id) pelo diagnóstico $diagRel (veredito PLANO$elw) e o plano .team-project/sprints/$n/$($T.Plan): o elemento que o cenário pede e onde ele fica na tela.$(if ($dE.FreshGap) { " O app do aparelho não foi conferido com o build da árvore ($($dE.FreshGap)): antes de mudar código, decida reconstruir e reinstalar o APK e repetir o accept." }) Registre a decisão no plano (R9) com o Edit, delta, com **Origem:** e **Lição:**; rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 15 linhas.`"" }
                    Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo"
                    exit 0
                }
            }
            # v3.68.0 (garden S8, T-108/T-111/T-122): a causa que o verify gravou por comando. Sem queda do accept nesta árvore, a
            # causa decide: "ceiling" (o comando andava e chegou ao teto duro duas vezes) vai direto ao Arquiteto — prazo do
            # projeto ou tamanho da suíte —, sem reparo do alvo, sem dev novo e sem contar queda. As outras causas do verify não
            # são o alvo: a queda segue, mas sem o target.ps1 -Repair (no garden ele reiniciava um emulador que a Task nem usava).
            $accEnvNow = $ass -and [string]$ass.environment -and $sameE
            $vCauses = @(); if (-not $accEnvNow) { $vCauses = @(Get-VerifyEnvCauses $Root $T.Id) }   # 5.1: um pscustomobject solto não tem .Count
            $vdRelC = ((Get-VerifyDir $Root $T.Id).Substring($Root.Length + 1) -replace '\\', '/')
            $ceil = @($vCauses | Where-Object { $_.Cause -eq 'ceiling' })
            if ($ceil.Count) {
                $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                $czC = (($ceil[0].Text -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($czC.Length -gt 220) { $czC = $czC.Substring(0, 220) + '…' }
                Add-RunLog $S $n $T.Id "verify: $($ceil[0].Key) andava e chegou ao teto duro nas 2 rodadas → /arc question decide o prazo ou o tamanho; sem reparo do alvo e sem dev agora" 'cause ceiling no result.json do verify (v3.68.0); não conta como queda de ambiente' "$vdRelC/result.json"
                Out "run: $($T.Id) — o verify diz que $($ceil[0].Key) ANDAVA e chegou ao teto duro duas vezes: $czC. Não é o alvo nem defeito do código: o reparo não resolve e outro dev rodaria o mesmo comando até o mesmo teto."
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"/arc question — na $($T.Id), o comando '$($ceil[0].Key)' do verify andava e chegou ao teto duro nas 2 rodadas ($vdRelC/result.json, campos limits e environment; histórico em .team-project/verify/command-history.jsonl). Decida: o prazo do projeto (guards.json → verify.timeoutMinutes ou verify.profiles.$($ceil[0].Key).hardCapMinutes — a sessão pede ao stakeholder, a configuração é dele) ou o tamanho do comando (fatiar a suíte, tirar do full o que não é desta Task). Registre a decisão no plano .team-project/sprints/$n/$($T.Plan) (R9), delta, com **Origem:** e **Lição:**; rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 15 linhas.`""
                Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo"
                Say "$(Get-RunLabel $T.Id): os testes estão levando mais que o tempo máximo configurado no projeto; o Arquiteto decide o ajuste, sem precisar de você agora."
                exit 0
            }
            # v3.68.1 (garden S8, T-115): o dev parou porque a ferramenta NEGOU um comando (o "adb shell am force-stop" que a
            # nota do Arquiteto mandava rodar, recusado pelo classificador de permissões). Não é o alvo nem a máquina: o reparo
            # não muda a permissão, outro dev tentaria o mesmo comando e o stakeholder não tem o que decidir. Vai ao Arquiteto,
            # que troca o passo pelo verbo do plugin (target.ps1 -StopApp/-RestartApp, accept.ps1, verify.ps1) — sem contar queda.
            if (-not $accEnvNow -and -not $vCauses.Count) {
                $dvT = Get-DeliveryText $Root ".team-project/sprints/$n/$($T.Plan)" $T.Id
                $dvL = if ($dvT) { @([regex]::Split($dvT, '(?m)^(?=##\s)'))[-1] } else { '' }
                $pdM = [regex]::Match($dvL, (Get-PermissionDeniedPattern))
                if ($pdM.Success) {
                    $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                    $pdLine = (@($dvL -split "`r?`n" | Where-Object { $_ -match (Get-PermissionDeniedPattern) }) | Select-Object -First 1)
                    $pdLine = (([string]$pdLine -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($pdLine.Length -gt 200) { $pdLine = $pdLine.Substring(0, 200) + '…' }
                    Add-RunLog $S $n $T.Id "o dev parou por comando negado pela ferramenta ('$($pdM.Value)') → /arc question troca o passo pelo verbo do plugin; sem reparo, sem dev agora e sem stakeholder" 'permissão negada não é queda de ambiente (v3.68.1); não conta para o escalonamento' "sprints/$n/delivery/$($T.Id).md"
                    Out "run: $($T.Id) — o dev parou porque a ferramenta NEGOU um comando ($pdLine). Não é o alvo nem a máquina: o reparo não muda a permissão e outro dev tentaria o mesmo comando. O Arquiteto troca o passo (v3.68.1):"
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  prompt: `"/arc question — na $($T.Id), o dev parou porque um comando foi negado pela ferramenta: $pdLine (relatório .team-project/sprints/$n/delivery/$($T.Id).md, seção mais recente). Troque no plano .team-project/sprints/$n/$($T.Plan) o passo pelo verbo do plugin — app no emulador: $plugin/target.ps1 -Target android -StopApp (fecha) ou -RestartApp (fecha e abre do zero); alvo: target.ps1 -Repair; cenários: accept.ps1; suíte: verify.ps1 — e corrija a nota de conhecimento que mandava o comando direto (.team-project/architect/knowledge.md). Comando do projeto que nenhum verbo cobre: decida-o e registre (run.ps1 allow é da sessão). Registre no plano (R9) com o Edit, delta, com **Origem:** e **Lição:**; rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 15 linhas.`""
                    Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo"
                    Say "$(Get-RunLabel $T.Id): um comando do teste foi bloqueado pelas permissões; o Arquiteto troca o passo, sem precisar de você."
                    exit 0
                }
            }
            $noRepair = $vCauses.Count -gt 0
            # v3.65.14 (A): quedas repetidas no bloco — o operator diz se é o alvo ou a prova antes de outro reparo e outro dev.
            $envLim = Get-EnvDropLimit $Root
            if ($envDg) {
                # v3.67.10: FERRAMENTA — o script do projeto (massa de dados, captura, ponte de depuração) falha com o alvo de pé.
                if ($envDg.Verdict -eq 'FERRAMENTA') {
                    $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                    Write-ToolingRoute $T $S $n $(if ($envDg.Cause) { $envDg.Cause } else { 'o diagnóstico não diz a causa' }) $edRel 'diagnóstico AMBIENTE × PROVA × FERRAMENTA (v3.67.10)'
                    exit 0
                }
                if ($envDg.Verdict -eq 'PROVA') {
                    $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                    Add-RunLog $S $n $T.Id "quedas repetidas: operator diz PROVA ($($envDg.Cause)) → /arc question decide o teste ou o prazo no plano; depois dev novo" 'diagnóstico AMBIENTE × PROVA (v3.65.14)' $edRel
                    Out "run: $($T.Id) — o operator diagnosticou PROVA nas quedas repetidas: $($envDg.Cause). Não é o alvo: o comando da prova não termina ou estoura o prazo. Sem reparo e sem dev agora:"
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  prompt: `"/arc question — a $($T.Id) parou por 'ambiente' várias vezes seguidas e o diagnóstico $edRel diz que é a prova, não o alvo: $($envDg.Cause). Decida no plano .team-project/sprints/$n/$($T.Plan) o que muda no teste ou no prazo do comando (fatiar o spec, prazo do runner, o passo que trava), delta, com **Origem:** e **Lição:** (R9); rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 15 linhas.`""
                    Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) e rode run.ps1 done de novo"
                    Say "$(Get-RunLabel $T.Id): o teste vinha parando por algo que parecia o ambiente, mas é o próprio teste; o Arquiteto decide o ajuste, sem precisar de você."
                    exit 0
                }
                if ($envDg.Verdict -eq 'AMBIENTE') {
                    $envSt.ambiente++; $envSt.drops = 0; $envSt.asked = ''; Save-EnvDiagState $T $S $envSt
                    if ($envSt.ambiente -ge 2) {
                        $cz = if ($envDg.Cause) { $envDg.Cause } else { 'o diagnóstico não diz a causa' }; if ($cz.Length -gt 160) { $cz = $cz.Substring(0, 160) + '…' }
                        Set-AskRoute $Root 'ambiente-repetido' $T.Id "quedas repetidas, diagnosticadas como ambiente pela 2ª vez: $cz"
                        Add-AskRoutePlain "O teste no aparelho de $(Get-RunLabel $T.Id) parou várias vezes, e duas conferências dizem que a causa é o ambiente da máquina ($cz), não o app. Escolha: eu ajeito a máquina e o time retoma; ou a tarefa segue provada pelos testes automáticos e o aparelho fica para a revisão final."
                        Add-RunLog $S $n $T.Id "quedas repetidas, AMBIENTE pela 2ª vez ($cz) → 🔴 sem reabertura automática; decisão do stakeholder" 'diagnóstico AMBIENTE × PROVA (v3.65.14)' $edRel
                        Out "run: $($T.Id) — AMBIENTE pela 2ª vez nas quedas repetidas: $cz. Reparo e dev novo não resolveram; nenhum papel caro é chamado."
                        Out "  1. $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"ambiente instável — $cz`" -Cause environment (sem a etiqueta da prova pendente: o next não a reabre sozinho)"
                        Out "  $(Get-AskFormLine)"
                        Out "  2. devolva `"$($T.Id) 🔴 bloqueada: ambiente instável · a fila segue`". A sessão leva ao stakeholder num formulário (R22) a escolha gravada em .ask-route → plain; ajeitado, mark.ps1 -Task $($T.Id) -To qa -Reopen resume; 'provar por teste': run.ps1 prove -Task $($T.Id) -By stakeholder -Because `"<motivo>`"."
                        exit 0
                    }
                    Add-RunLog $S $n $T.Id "quedas repetidas: operator diz AMBIENTE ($($envDg.Cause)) → reparo e dev novo; a próxima série vai ao stakeholder" 'diagnóstico AMBIENTE × PROVA (v3.65.14)' $edRel
                    Out "run: $($T.Id) — o operator confirmou AMBIENTE nas quedas repetidas ($($envDg.Cause)): segue o reparo. A contagem recomeça; outra série com o mesmo veredito vai ao stakeholder."
                }
                else { $envDg = $null; $envSt.asked = '' }   # arquivo sem a linha Veredito: pede de novo abaixo
            }
            # Conta só a queda que chega à rota de reparo — o done repetido no ciclo do diagnóstico do aceite (PLANO, APP) não é queda.
            if (-not $envDg) { $envSt.drops++; Save-EnvDiagState $T $S $envSt }
            if (-not $envDg -and $envSt.drops -ge $envLim) {
                $envSt.asked = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Save-EnvDiagState $T $S $envSt
                $vdRel = ((Get-VerifyDir $Root $T.Id).Substring($Root.Length + 1) -replace '\\', '/')
                Add-RunLog $S $n $T.Id "queda de ambiente ($($envSt.drops) seguidas, limite $envLim) → operator diagnostica AMBIENTE × PROVA antes de outro dev" 'quedas repetidas no mesmo bloco (v3.65.14); não conta para o escalonamento (R27)' $edRel
                Out "run: $($T.Id) parou por ambiente pela $($envSt.drops)ª vez seguida (limite $envLim). Antes de outro reparo e outro dev, o operator diz se é o alvo ou a prova:"
                Out "  $(Get-AgentLine 'operator')"
                Out "  prompt: `"Diagnóstico de quedas repetidas da $($T.Id): ela parou por 'ambiente' $($envSt.drops) vezes seguidas. Leia o relatório sprints/$n/delivery/$($T.Id).md (seção mais recente), $vdRel/ (result.json e os logs dos comandos) e, se houver, o result.md do accept da Task. Decida: AMBIENTE — o alvo, o serviço, a rede ou a máquina caiu (cite o sinal: adb offline, emulador que não responde ao target.ps1, conexão recusada, memória) —, PROVA — o próprio comando da prova não termina ou estoura o prazo (spec lento, prazo do runner, suíte presa num teste; cite o comando e a linha do log) — ou FERRAMENTA — um script do projeto (massa de dados, captura, ponte de depuração) falha com o alvo de pé: porta presa ou fixa, arquivo que falta, erro do próprio script (cite o arquivo e a linha do log). O emulador que morreu durante o reparo não prova AMBIENTE: o reparo pode ter sido disparado por uma falha que não era do alvo — confira se o alvo estava de pé ANTES do reparo. Grave .team-project/$edRel com as linhas 'Veredito: AMBIENTE', 'Veredito: PROVA' ou 'Veredito: FERRAMENTA' e 'Causa: <uma frase>'. Não mude código, teste nem configuração. Volte em até 5 linhas.`""
                Out "  depois: run.ps1 done -Task $($T.Id) -Result env de novo — o done lê o veredito: PROVA ou FERRAMENTA → Arquiteto · AMBIENTE → reparo e dev novo (na 2ª série, o stakeholder)"
                Say "$(Get-RunLabel $T.Id) parou várias vezes por algo que parece o ambiente; o time confere a causa antes de tentar de novo, sem precisar de você."
                exit 0
            }
            $czN = if ($noRepair) { (@($vCauses | ForEach-Object { "$($_.Key): $(if ($_.Cause) { $_.Cause } else { 'sem causa' })" }) -join ', ') } else { '' }
            Add-RunLog $S $n $T.Id "queda de ambiente ($($ec.env) neste bloco) → $(if ($noRepair) { "sem reparo do alvo (causa do verify: $czN)" } else { 'reparo do alvo' }) e dev em instância nova" 'o dev parou por ambiente (exit 4 do verify/accept, rede, energia); não conta para o escalonamento (R27)' "sprints/$n/delivery/$($T.Id).md"
            Out "run: $($T.Id) parou por FALHA DE AMBIENTE (D4) — não é defeito do código; nenhum papel caro é chamado. Registrada ($($ec.env) neste bloco); não conta para o escalonamento do dev (R27)."
            if ($noRepair) { Out "  1. sem reparo do alvo: a causa gravada pelo verify é $czN — não é o emulador nem o aparelho ($vdRelC/result.json)" }
            else { foreach ($nm in $names) { Out "  1. $plugin/target.ps1 -Target $nm -Repair" } }
            Out "  2. pronto → dev em instância NOVA: run.ps1 start -Task $($T.Id) (o relatório em delivery/ diz o que já foi feito; rode de novo o que falhou)"
            # v3.58.3 (G24): sem reparo, o bloqueio de ambiente vai ao stakeholder; com o reparo, o start apaga a rota.
            Set-AskRoute $Root 'ambiente' $T.Id 'queda de ambiente; o formulário só se o reparo não resolver' -WaitsFor 'repair'   # v3.68.2 (F4): a rota espera o reparo falhar (target.ps1 -Repair a libera)
            # v3.53.6 (sprint 5 do garden, item 9): o accept da Task parou por ambiente e o reparo falhou → 🔴 com "prova no alvo
            # pendente" em Bloqueios (mark.ps1 -Reason), nunca ✅ com "nenhum aplicável — emulador fora do ar". O next reabre.
            $aenv = ''; $arj = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
            if (Test-Path -LiteralPath $arj) { try { $aenv = [string](Read-Text $arj | ConvertFrom-Json).environment } catch { } }
            if ($aenv -and $names.Count) {
                $aenv = (($aenv -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($aenv.Length -gt 100) { $aenv = $aenv.Substring(0, 100) + '…' }
                Out "  3. sem reparo → $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"$($script:TargetPendingTag) — $aenv`" -Cause environment (grava a linha em Bloqueios; o run.ps1 next reabre a Task em 🟪 e manda rodar o accept quando o alvo voltar). Não feche a Task sem a prova. Devolva `"$($T.Id) 🔴 bloqueada: $($script:TargetPendingTag) · a fila segue`""
            } else {
                Out "  3. sem reparo → $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"ambiente: <motivo>`" -Cause environment (grava a linha em Bloqueios, com a ação para o stakeholder); a fila segue"
            }
            exit 0
        }
        # v3.53.1 (plugin-report do sprint 4 do garden, item 15): a G23 parou o dev no teto de contexto e ele gravou o ponto de
        # retomada. Não é falha de papel nem de ambiente — não conta para o escalonamento; a instância nova segue pelo cartão.
        if ($Result -eq 'teto') {
            $stop = Get-StopStep $S $T.Id
            # v3.81.0 (I4, D-3; garden S9, T-159: 6 tetos, 4 em 9 min, 2 de 5 blocos movidos): o teto não sobe o modelo do dev
            # (R27), mas conta para a repetição — o mesmo ponto de retomada pela 2ª vez vai ao Arquiteto mudar o caminho (outra
            # instância pararia igual); pela 3ª, 🔴 causa repeated, e o degrau 1 vem pelo que ela segura (I5) ou pelo portão.
            $stopK = if ($stop) { $stop } else { '(sem ### Parei no passo)' }
            $tc = Register-Repeat $T.Id 'teto' $stopK
            $stopTxt = (($stopK -replace '\|', '/') -replace '\s+', ' ').Trim(); if ($stopTxt.Length -gt 200) { $stopTxt = $stopTxt.Substring(0, 200) + '…' }
            if ($tc -ge 3) {
                $mk = Invoke-Child 'mark.ps1' @('-Task', $T.Id, '-To', 'blocked', '-Reason', "teto de contexto do dev $tc vezes no mesmo ponto, mesmo depois do Arquiteto: $stopTxt", '-Cause', 'repeated', '-By', 'run.ps1 done (v3.81.0, I4)', '-Root', $Root)
                Add-RunLog $S $n $T.Id "teto de contexto pela ${tc}ª vez no mesmo ponto → 🔴 causa repeated (v3.81.0, I4)" $stopTxt "sprints/$n/delivery/$($T.Id).md"
                Out "run: $($T.Id) parou no TETO de contexto pela ${tc}ª vez no mesmo ponto ($stopTxt), mesmo depois do Arquiteto — outra instância pararia igual: 🔴 causa repeated (v3.81.0)$(if ($mk.Code -ne 0) { " — o mark.ps1 recusou: $(($mk.Out -replace '\s+', ' ').Trim())" })."
                Out "  executor: não dispare dev. Devolva à sessão a linha `"$($T.Id) 🔴 bloqueada: teto no mesmo ponto · a fila segue`"."
                exit 0
            }
            if ($tc -eq 2) {
                Add-RunLog $S $n $T.Id 'teto de contexto de novo no mesmo ponto → Arquiteto muda o caminho antes do dev novo (v3.81.0, I4)' $stopTxt "sprints/$n/delivery/$($T.Id).md"
                Out "run: $($T.Id) parou no TETO de contexto de novo no mesmo ponto ($stopTxt) — outra instância pararia igual. Arquiteto em instância curta antes do dev (v3.81.0):"
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"/arc question — a $($T.Id) parou duas vezes no teto de contexto do dev no mesmo ponto: $stopTxt (.team-project/sprints/$n/delivery/$($T.Id).md, seção mais recente: ### Parei no passo e o que a instância diz que foi recusado). Mude o caminho, não repita: divida o passo em passos menores no plano (Edit, delta), ou troque o jeito de fazer por um comando que faça a mudança mecânica de uma vez (declare-o em ### Comandos da Task, para a G14 liberar). Rode $plugin/plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Volte em até 5 linhas.`""
                Out "  depois: run.ps1 start -Task $($T.Id) (o dev novo segue o plano emendado pelo cartão) e run.ps1 done de novo"
                Say "$(Get-RunLabel $T.Id) é grande demais para o desenvolvedor fazer de uma vez naquele ponto; o arquiteto vai quebrar o passo antes de seguir."
                exit 0
            }
            Add-RunLog $S $n $T.Id 'teto de contexto do dev (G23) → dev em instância nova pelo cartão' 'a instância passou de guards.json → devContextCap; não conta para o escalonamento' "sprints/$n/delivery/$($T.Id).md"
            if (-not $stop) { Out "run: $($T.Id) — o dev voltou por TETO mas o delivery/$($T.Id).md não tem ### Parei no passo na seção mais recente: a instância nova recomeça do último verify. Siga:" }
            else { Out "run: $($T.Id) parou no TETO de contexto (G23), com o ponto de retomada gravado: $stop" }
            Out "  dev em instância NOVA: run.ps1 start -Task $($T.Id) (o cartão regerado traz o ponto; nada é refeito) e rode run.ps1 done de novo"
            exit 0
        }
        # v3.51.4 (garden item 19): confere ANTES (close.ps1 sem -Apply); fechando, a Task passa por 🟪 (verificação) e só então
        # o -Apply grava o ✅ — antes o -Post reprovava o R24 ("Registro sem a linha → 🟪") com a Task já ✅ e a estimativa baixada.
        $pr = Invoke-Child 'close.ps1' @('-Task', $T.Id, '-Root', $Root); $pre = $pr.Out
        # v3.64.0 (item 2 A): a parte mecânica da evidência o script escreve — a seção dos documentos vivos que o dev não
        # escreveu sai do cabeçalho do plano, e o close confere de novo no mesmo processo, sem agente.
        if ($pr.Code -ne 0) {
            $filled = @(Add-MechanicalEvidence $T $S $pre)
            if ($filled.Count) {
                foreach ($f in $filled) { Out "  evidência mecânica preenchida pelo script: $f" }
                Add-RunLog $S $n $T.Id "evidência mecânica preenchida pelo script: $($filled -join ', ')" 'sem agente (v3.64.0)' "sprints/$n/delivery/$($T.Id).md"
                $pr = Invoke-Child 'close.ps1' @('-Task', $T.Id, '-Root', $Root); $pre = $pr.Out
            }
        }
        if ($pr.Code -ne 0) {
            $bad = @($pre -split "`r?`n" | Where-Object { $_ -match '\|\s*(R7[\w-]*|R12)\s*\|\s*falhou' } | ForEach-Object { ($_ -replace '\s+', ' ').Trim() })
            if (-not $bad.Count) { $bad = @(($pre -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -Last 2) -join ' ') }
            # v3.69.4 (garden S8, T-111): o verify full reprovado só por regra que já não vale (Get-StaleVerifyFailure) — as quedas
            # contadas com ele não são deste bloco: a contagem recomeça, e o operator roda o verify com o prazo de hoje (sem dev).
            if (@($bad | Where-Object { $_ -match '\|\s*R7-verify\s*\|' -and $_ -match 'regra que já não vale' }).Count) {
                $esV = Get-EnvDiagState $T $S
                if ([int]$esV.drops -gt 0 -or [string]$esV.asked) {
                    $dropsV = [int]$esV.drops; $esV.drops = 0; $esV.asked = ''; Save-EnvDiagState $T $S $esV
                    Add-RunLog $S $n $T.Id "quedas de ambiente zeradas ($dropsV) → o verify full era de regra que já não vale; o operator roda de novo" 'resultado medido antes do prazo de hoje (v3.69.4); as quedas contadas com ele não valem' (((Get-VerifyDir $Root $T.Id).Substring($Root.Length + 1) -replace '\\', '/') + '/')
                }
            }
            # v3.60.1 (sprint 6 do garden, T-090: 4 "evidência incompleta" seguidas pelo mesmo R7-aceite): o único reprovado é o
            # accept parado no estado de partida (ou ids não publicados) na árvore de agora — outro dev só rodaria o mesmo accept
            # e pararia igual. Vai à rota de ambiente do done (política do projeto ou decisão do stakeholder).
            $arjO = Join-Path ((Get-VerifyDir $Root $T.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
            $accO = $null; if (Test-Path -LiteralPath $arjO) { try { $accO = Read-Text $arjO | ConvertFrom-Json } catch { } }
            $onlyAcc = $bad.Count -and -not @($bad | Where-Object { $_ -notmatch '\|\s*R7-aceite\s*\|' }).Count
            $sameTree = $accO -and (-not $accO.tree -or [string]$accO.tree -eq [string](Get-WorkTree $Root))
            if ($onlyAcc -and $sameTree -and $accO.PSObject.Properties['startState'] -and $accO.startState) {
                $rr = Invoke-Child 'run.ps1' @('done', '-Task', $T.Id, '-Result', 'env', '-By', $By, '-Root', $Root)
                Out "run: $($T.Id) — só o R7-aceite reprovou, pelo accept parado no estado de partida na árvore de agora: outro dev rodaria o mesmo accept. Rota de ambiente:"
                Out ($rr.Out.TrimEnd())
                exit $rr.Code
            }
            # v3.65.14 (D): só o R7-aceite reprovou, e só por cenários fora dos achados que a correção do portão cobre — outro dev
            # rodaria o mesmo accept e pararia igual. O Arquiteto tira esses cenários da **Cenários:** do plano; eles seguem no portão.
            $accLine = @($bad | Where-Object { $_ -match '\|\s*R7-aceite\s*\|' }) -join ' '
            if ($onlyAcc -and $sameTree -and $accLine -match 'falharam fora dos achados' -and $accLine -notmatch '(^|[|;]\s*)(falharam|sem execução): ') {
                $am = [regex]::Match($accLine, 'falharam fora dos achados da \S+ \(([^)]*)\): ([^—]+)')
                $alienT = if ($am.Success) { $am.Groups[2].Value.Trim() } else { 'os cenários da linha' }
                Add-RunLog $S $n $T.Id "R7-aceite só por cenários fora dos achados desta correção ($alienT) → /arc question tira da linha Cenários: do plano; sem dev" 'a correção do portão prova o que corrige (v3.65.14)' "sprints/$n/$($T.Plan)"
                Out "run: $($T.Id) — o done reprovou só no R7-aceite, e só por cenários que não são dos achados desta correção: $alienT. Não é defeito dela; outro dev pararia no mesmo ponto."
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"/arc question — a correção $($T.Id) reprovou no R7-aceite só por $alienT, que nenhum achado dela cita ($(if ($am.Success) { $am.Groups[1].Value } else { 'coluna Task do quadro' })). Tire esses cenários da linha **Cenários:** do plano .team-project/sprints/$n/$($T.Plan) (ou passe a '(teste)' o que um teste do plano prova), delta, com **Origem:** e **Lição:** (R9): eles seguem no portão, que os mede de novo. Rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan). Não escreva código. Volte em até 10 linhas.`""
                Out "  depois: run.ps1 done -Task $($T.Id) de novo (o close confere com a linha nova; sem dev)"
                exit 0
            }
            # v3.64.0 (item 2 B e C): a reprovação vai a quem resolve, pela natureza de cada linha — antes toda reprovação virava
            # "dev novo, só a evidência, não mude código" (58 vezes no sprint 6 do piloto, 17 repetindo a anterior igual, e com a
            # suíte vermelha o dev não podia mudar código). Natureza: vermelha/escopo/dev → dev normal · faltando → operator
            # roda o comando, sem dev · colar (sem verify configurado) → dev só para a evidência · ambiente → rota de ambiente.
            $nat = @($bad | ForEach-Object { Get-EvidenceNature $_ $T.Id })
            $evf = Join-Path $S "handoff/$($T.Id)-evidencia.md"
            New-Item -ItemType Directory -Force (Split-Path $evf) | Out-Null
            # v3.73.0 (registro do bloqueio, lib.ps1 Get-BlockDecision): a repetição sai de uma regra só. A mesma reprovação na
            # mesma árvore pela 2ª vez (a D4 da v3.64.0) ou em três idas seguidas ao dev vai ao Arquiteto; a mesma que um dono
            # já recebeu sobe (🔴 -Cause repeated, a fila segue, o portão leva ao degrau 1). O handoff/<ID>-evidencia.json saiu.
            $sig = ConvertTo-BlockSig $bad
            $treeNow = [string](Get-WorkTree $Root)
            $allEnv = -not @($nat | Where-Object { $_ -ne 'ambiente' }).Count
            $devNat = @($nat | Where-Object { $_ -in 'vermelha', 'escopo', 'dev' }).Count -gt 0
            $needOp = @($nat | Where-Object { $_ -in 'faltando', 'reconstruir' }).Count -gt 0
            $wantR = if ($allEnv -or (-not $devNat -and $needOp)) { 'operator' } else { 'dev' }
            $ledR = Get-BlockLedger $S $T.Id
            $decR = Get-BlockDecision $ledR.Steps $sig $treeNow $wantR
            if ($decR.To -eq 'ladder' -and -not $allEnv) { Write-BlockLadder $T $S $n $sig $treeNow $decR $bad; exit 0 }
            $lastR = @($ledR.Steps) | Select-Object -Last 1
            $sameTreeR = $lastR -and [string]$lastR.sig -eq $sig -and $treeNow -and [string]$lastR.tree -eq $treeNow
            if ($decR.To -eq 'architect' -or ($decR.To -eq 'ladder' -and $allEnv)) {
                # v3.67.8: o APK recusado de novo depois do pedido de reconstrução → Arquiteto (o build é do time, não do
                # stakeholder — a régua do portão, v3.65.12), com o que conferir: se a recusa procede e, se procede, a causa.
                if (-not @($nat | Where-Object { $_ -ne 'reconstruir' }).Count) {
                    $null = Add-BlockStep $S $T.Id $sig $treeNow 'architect' 'repeat'
                    $accTxt = (($bad | Select-Object -First 1) -replace '^\|\s*R7-aceite\s*\|\s*falhou\s*\|\s*', '' -replace '\s*\|\s*$', '')
                    $lApk = Get-ProjectApk $Root
                    $lTxt = if ($lApk) { "o APK local é $(([string]$lApk).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/') (hash $(Get-FileHash12 $lApk))" } else { 'não há APK local' }
                    $accRel = ".team-project/accept/$n/$($T.Id)/result.md"
                    Add-RunLog $S $n $T.Id 'o accept recusou o APK de novo depois do pedido de reconstrução → Arquiteto (o build é do time, não do stakeholder — v3.67.8)' $accTxt $accRel
                    Out "run: $($T.Id) — o accept recusou o APK de novo, depois do pedido de gerar um novo (v3.67.8): a geração do APK não está levando o código da árvore."
                    Out "  recusado: $accTxt"
                    Out "PRÓXIMA AÇÃO: Arquiteto em instância nova (/arc question) — a causa no caminho da fonte ao APK. Não leve ao stakeholder; não dispare dev."
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  prompt: `"/arc question — o accept da $($T.Id) recusou o APK duas vezes ($accTxt; $accRel), e o pedido de gerar um APK novo não resolveu; $lTxt. Primeiro confira se a recusa procede: o conteúdo do arquivo citado, e de tudo o que entra no app, mudou depois do APK? (git: a cópia de trabalho contra o último commit, e os commits posteriores ao APK; arquivo de teste não entra no app.) (1) NÃO mudou: a recusa é alarme falso da conferência do plugin. Grave .team-project/apk-attest.json, um objeto JSON com os campos hash (o hash acima), by (architect), why (a prova em uma frase) e at (agora) — vale só para esses bytes — e rode (ele registra sozinho a ocorrência de plugin) $plugin/accept.ps1 -Task $($T.Id)$(Get-AcceptArgs $T). (2) MUDOU: ache a causa no caminho da fonte ao APK — o comando de build não rodou ou não grava onde o accept lê (guards.json → targets.android.apk e targets.android.build), a fonte que o build lê não é a da árvore (container, pasta montada, cópia), saída ou cache reaproveitados, APK copiado de outro. Conserte o que for do ambiente do build (com o operator para os comandos longos) e declare em targets.android.build o comando que gera o APK, se faltar; mudança de código do projeto vira Plano, não conserto. Depois gere o APK e rode $plugin/accept.ps1 -Task $($T.Id)$(Get-AcceptArgs $T). Nos dois casos, nada vai ao stakeholder. Volte em até 10 linhas: qual dos dois, a prova, o que mudou, o hash do APK e a linha de resumo do accept.`""
                    Out "  depois: run.ps1 done -Task $($T.Id) -Result ok"
                    exit 0
                }
                if ($sameTreeR) {
                    Add-RunLog $S $n $T.Id "a mesma reprovação do done pela 2ª vez na mesma árvore → $(if ($allEnv) { 'stakeholder (formulário)' } else { 'Arquiteto (/arc question)' }); sem outro dev nem operator" (($bad | Select-Object -First 2) -join ' · ') "sprints/$n/handoff/$($T.Id)-evidencia.md"
                    Out "run: $($T.Id) — o done reprovou IGUAL pela 2ª vez, na mesma árvore (v3.64.0, decisão D4): outro dev ou outra rodada pararia no mesmo ponto."
                } else {
                    Add-RunLog $S $n $T.Id "$($decR.Why) → Arquiteto (/arc question); sem outro dev (v3.73.0)" (($bad | Select-Object -First 2) -join ' · ') "sprints/$n/handoff/$($T.Id)-evidencia.md"
                    Out "run: $($T.Id) — o done reprovou igual: $($decR.Why) (v3.73.0). Outro dev pararia no mesmo ponto."
                }
                foreach ($b in $bad) { Out "  $b" }
                if ($allEnv) {
                    Set-AskRoute $Root 'ambiente' $T.Id (($bad | Select-Object -First 1) -replace '\s+', ' ')
                    Out "PRÓXIMA AÇÃO: formulário ao stakeholder — a prova da $($T.Id) parou no ambiente duas vezes iguais; ele repara o ambiente ou decide. Não dispare dev nem operator."
                    # v3.69.4 (garden S8, T-111): a Task seguia em construção e o next seguinte a mandava construir de novo, apagando
                    # a rota ("superado: a fila andou") antes do formulário. Agora ela sai da fila até a resposta.
                    Out "  1. $plugin/mark.ps1 -Task $($T.Id) -To blocked -Reason `"ambiente: a prova parou igual duas vezes — decisão do stakeholder`" -Cause environment (a fila segue sem ela)"
                    Out "  2. $(Get-AskFormLine $Root)"
                    Out "  3. respondido: reparado → mark.ps1 -Task $($T.Id) -To build -Reopen resume; muda o plano → -Reopen replan -Decision `"<a decisão>`""
                } else {
                    # O Arquiteto recebe a reprovação: se ela voltar igual depois dele, a regra sobe (o passo fica no registro).
                    $null = Add-BlockStep $S $T.Id $sig $treeNow 'architect' 'repeat'
                    Out "PRÓXIMA AÇÃO: Arquiteto em instância nova (/arc question) com as reprovações iguais (.team-project/sprints/$n/handoff/$($T.Id)-evidencia.md): decidir o que muda — o plano, a prova ou a Task. Não dispare outro dev nem operator; depois, run.ps1 start -Task $($T.Id)."
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  prompt: `"/arc question — o done da $($T.Id) reprovou igual ($($decR.Why)): $((@($bad) | Select-Object -First 3) -join ' · '). Leia .team-project/sprints/$n/handoff/$($T.Id)-evidencia.md, a seção mais recente de .team-project/sprints/$n/delivery/$($T.Id).md e o plano .team-project/sprints/$n/$($T.Plan). Decida o que muda: o plano (delta no lugar do texto que a decisão derruba, com **Origem:** e **Lição:**, R9; rode plan.ps1 -Plan .team-project/sprints/$n/$($T.Plan)) ou a prova. $(Get-NotTeamExit $T.Id) Não escreva código. Volte em até 10 linhas.`""
                    Out "  depois: dev em instância NOVA — run.ps1 start -Task $($T.Id) (se o Arquiteto pôs a Task em 🔴, o start recusa: devolva a linha 🔴 à sessão)"
                }
                exit 0
            }
            $allEnvNow = $allEnv
            if ($allEnvNow) {
                $null = Add-BlockStep $S $T.Id $sig $treeNow 'operator' 'env'   # v3.73.0: a rota de ambiente; igual na mesma árvore → o formulário acima
                $rr = Invoke-Child 'run.ps1' @('done', '-Task', $T.Id, '-Result', 'env', '-By', $By, '-Root', $Root)
                Out "run: $($T.Id) — só falha de ambiente na prova (o accept parou no ambiente). Rota de ambiente:"
                Out ($rr.Out.TrimEnd())
                exit $rr.Code
            }
            if (-not $devNat -and $needOp) {
                # Prova não rodada (decisão D3): um comando, sem dev — não conta como falha de papel.
                $null = Add-BlockStep $S $T.Id $sig $treeNow 'operator' 'proof'   # v3.73.0
                # v3.67.8: o APK recusado por velho é o mesmo caso — gerar o APK e repetir o accept, sem dev e sem stakeholder.
                $rebuild = @($nat | Where-Object { $_ -eq 'reconstruir' }).Count -gt 0
                $cmds = @()
                if (@($bad | Where-Object { $_ -match '\|\s*R7-(verify|qualidade)\s*\|' }).Count) { $cmds += "$plugin/verify.ps1 -Task $($T.Id) -Mode full" }   # v3.69.1: a medida da Task sai do full
                if (@($bad | Where-Object { $_ -match '\|\s*R7-mutação\s*\|' }).Count) { $cmds += "$plugin/verify.ps1 -Task $($T.Id) -Mode mutation" }
                if ($rebuild) { $bh = Get-ApkBuildHint $Root; $cmds += $(if ($bh) { $bh } else { 'gere o APK pelo comando que o projeto declara' }) + ' (o accept recusou o APK mais velho que o código)' }
                if (@($bad | Where-Object { $_ -match '\|\s*R7-aceite\s*\|' }).Count) { $cmds += "$plugin/accept.ps1 -Task $($T.Id)$(Get-AcceptArgs $T)$(if ($rebuild) { ', mesmo com o hash do APK igual ao de antes (o accept confere o APK pelo conteúdo das fontes e recusa sozinho o velho; não decida por ele)' })" }
                Remove-Item -LiteralPath $evf -Force -ErrorAction SilentlyContinue
                Add-RunLog $S $n $T.Id $(if ($rebuild) { 'o accept recusou o APK mais velho que o código → operator gera o APK e repete o accept (sem dev nem stakeholder — v3.67.8)' } else { 'prova não rodada → operator roda o comando (sem dev; não conta como falha de papel)' }) (($bad | Select-Object -First 2) -join ' · ') "verify/$n/$($T.Id)/"
                Out "run: $($T.Id) ainda não fecha — falta RODAR a prova, não escrever nem corrigir (a Task segue em 🟨):"
                foreach ($b in $bad) { Out "  $b" }
                Out "PRÓXIMA AÇÃO: operator $(if ($rebuild) { 'gera o APK e ' })roda a prova que falta (v3.64.0, decisão D3$(if ($rebuild) { '; v3.67.8: APK velho não é ambiente nem vai ao stakeholder' })) — não dispare dev."
                Out "  $(Get-AgentLine 'operator')"
                Out "  prompt: `"Chamador: executor da $($T.Id) — Rode na raiz, nesta ordem: $($cmds -join ' e depois ') (o verify longo segue em processo próprio, v3.62.2). Devolva as linhas de resumo de cada um.`""
                Out "  depois: run.ps1 done -Task $($T.Id) -Result ok"
                exit 0
            }
            $null = Add-BlockStep $S $T.Id $sig $treeNow 'dev' 'fail'   # v3.52.2 (item 14): evidência reprovada é falha de papel — v3.73.0: no registro do bloqueio
            if ($devNat) {
                [System.IO.File]::WriteAllText($evf, (@("# O done da $($T.Id) reprovou em $(Get-Date -Format 'yyyy-MM-dd HH:mm') — modo: dev", '') + @($bad | ForEach-Object { "- $_" })) -join "`n", $utf8)
                Add-RunLog $S $n $T.Id 'reprovou no done → dev em instância nova pelo cartão (pode mudar código e teste dentro do plano)' (($bad | Select-Object -First 2) -join ' · ') "sprints/$n/handoff/$($T.Id)-evidencia.md"
                $card = Write-Handoff $T $S $n
                Out "run: $($T.Id) ainda não fecha — o done reprovou (a Task segue em 🟨):"
                foreach ($b in $bad) { Out "  $b" }
                Out "  dev em instância NOVA: run.ps1 start -Task $($T.Id) — o cartão .team-project/$card traz o que reprovou; o dev corrige (código, teste ou relatório, dentro do plano) e roda a prova de novo. Depois, run.ps1 done de novo."
                exit 0
            }
            # Sem verify configurado e sem a saída colada: só o dev tem a prova — dev novo só para a evidência.
            [System.IO.File]::WriteAllText($evf, (@("# O que falta na evidência da $($T.Id) — o done reprovou em $(Get-Date -Format 'yyyy-MM-dd HH:mm')", '') + @($bad | ForEach-Object { "- $_" })) -join "`n", $utf8)
            Add-RunLog $S $n $T.Id 'evidência incompleta → dev em instância nova SÓ para completar a evidência' (($bad | Select-Object -First 2) -join ' · ') "sprints/$n/handoff/$($T.Id)-evidencia.md"
            $card = Write-Handoff $T $S $n
            Out "run: $($T.Id) ainda não fecha — falta EVIDÊNCIA, não código (a Task segue em 🟨):"
            foreach ($b in $bad) { Out "  $b" }
            Out "  dev em instância NOVA só para a evidência: run.ps1 start -Task $($T.Id) — o cartão .team-project/$card traz o que falta: rodar os comandos de prova que faltam e colar a saída no relatório. Depois, run.ps1 done de novo."
            exit 0
        }
        # v3.64.0 (item 2 A): a prova registrada que valeu pelo R7 vai ao relatório, para quem lê (o QA no portão).
        if ($pre -match '\|\s*R7\s*\|\s*ok\s*\|\s*pela prova registrada') { $pb = Add-ProofBlock $T $S; if ($pb) { Out "  $pb" } }
        if ($T.Mark -ne $E.QA) { $mo = Set-Mark $T.Id 'qa' 'sessão (run.ps1 done)' $(if ($T.Mark -eq $redMk) { 'resume' } else { '' }); if ($mo) { Out "  $mo" } }   # a evidência passou: fecha
        $cr = Invoke-Child 'close.ps1' @('-Task', $T.Id, '-Apply', '-Root', $Root); $c = $cr.Out
        $code = $cr.Code
        # v3.79.0 (Contrato 1): o ✅ gravado pelo -Apply leva o commit logo em seguida, antes de olhar o -Post — no garden a T-142a
        # e a T-142b fecharam pelo ramo do R24 sem commit, e o código delas foi parar no checkpoint de Tasks que nem tinham começado.
        $cm = if ($c -match '(?m)^\*\*-Apply:\*\*') { Save-CloseCommit $T $S 'fechamento' } else { $null }
        if ($code -eq 0) {
            Remove-Item -LiteralPath (Join-Path $S "handoff/$($T.Id)-evidencia.md"), (Join-Path $S "handoff/$($T.Id)-evidencia.json") -Force -ErrorAction SilentlyContinue   # v3.57.2 (item 22); v3.64.0: e a assinatura da repetição (o .json é de antes da v3.73.0)
            Clear-BlockLedger $S $T.Id   # v3.73.0: a Task fechou — o registro do bloqueio não vale mais
            # v3.57.2 (note.md item 21): a sessão principal entra no consumo a cada Task fechada, não só no close do sprint — o
            # consumption.ps1 -Session existia, mas nenhum script o chamava, e o sprint 5 do garden ficou com ≈ 1/3 do custo fora
            # da conta. Script, sem token; falha não impede o fechamento.
            $sesR = Invoke-Child 'consumption.ps1' @('-Root', $Root, '-File', ".team-project/sprints/$n/consumption.md", '-Session')
            if ($sesR.Code -ne 0) { Out "  aviso: a medida da sessão principal não gravou (consumption.ps1 -Session saiu com $($sesR.Code)); rode-o no close" }
            Out "run: $($T.Id) fechada pela evidência do dev (close.ps1 -Apply)."; Out (($c -split "`r?`n" | Where-Object { $_ -match '^\s*-\s|\*\*|Status' } | Select-Object -Last 6) -join "`n")
            if ($cm) { Out $cm.Line }
            Clear-GapRoute $Root $T.Id   # v3.66.0: a Task fechou — a sequência do GAP dela não vale mais (G7)
            Set-SafePoint $T $n
            # v3.59.0: o próprio done apaga o .active-task e o .active-executor (passo 8 do roteiro) — dependia do executor rodar o
            # dispatch -Clear, e no sprint 6 do garden o registro da T-069a sobrou: o /team-status a mostrava "em execução",
            # PARADA e "Fechada" na mesma tela.
            $null = Invoke-Child 'dispatch.ps1' @('-Clear', '-Root', $Root)
            # v3.52.2 (C3): quem lê isto é o executor de Task — ele devolve UMA linha à sessão, que segue com run.ps1 next.
            $k = 0; foreach ($v in (Get-DevCounter $T $S).Values) { $k += $v.starts }
            Out "  escopo da Task apagado (dispatch.ps1 -Clear); PONTO SEGURO gravado (.team-project/.safe-point). Devolva a linha à sessão: `"$($T.Id) ✅ fechada · commit $(if ($cm.Sha) { $cm.Sha } else { '—' }) · $([Math]::Max(1, $k)) rodadas`" — a sessão segue com run.ps1 next."
            exit 0
        }
        Out "run: $($T.Id) — o -Apply gravou o fechamento, mas o -Post não confirmou (R24); não feche de novo (baixaria a estimativa duas vezes):"
        Out "  $((($c -split "`r?`n") | Where-Object { $_ -match '\*\*-Apply:\*\*' } | Select-Object -First 1))"
        if ($cm) { Out $cm.Line }
        Out "  corrija o Registro/Série do kanban.md à mão ($(Get-RunbookRef 'Marcador')) e confira com close.ps1 -Task $($T.Id) -Post"
        exit 0
    }

    # ---------- next ----------
    # v3.53.5: a decisão de esperar vale só até o next seguinte — ele a regrava se a espera continua (G20 lê .next-verdict).
    Set-NextVerdict $Root ''
    $script:InNext = $true   # v3.65.7: daqui em diante, toda linha de disparo grava a ação pendente (Get-AgentLine)
    $script:NextLoopRoot = $Root   # v3.70.1 (R-B): a primeira PRÓXIMA AÇÃO deste next passa pelo histórico (Convert-RunOutLine)
    $script:RunNews = Get-RunNews   # v3.59.0: o que ficou pronto ou parou desde o next anterior abre a fala ao stakeholder
    # v3.66.0 (projeto piloto, sprint 7: o kanban.md escrito à mão na Planning saiu sem "## Série", o mark.ps1 parou o executor
    # e a sessão estourou o contexto): sem Série no kanban.md nem no consumption.md, o run não parte — o próprio script repara.
    if (-not $Block -and (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md'))) {
        $kbN = Join-Path $S 'kanban.md'; $csN = Join-Path $S 'consumption.md'
        $hasSerieN = @($kbN, $csN, (Join-Path $S 'burndown.md') | Where-Object { (Test-Path -LiteralPath $_) -and ((Read-Text $_) -match '(?m)^##\s+S[ée]rie') }).Count -gt 0
        if (-not $hasSerieN -and -not (Test-Path -LiteralPath (Join-Path $S 'retrospective.md'))) {
            [Console]::Error.WriteLine("run next: o quadro do sprint $n está sem a Série do burndown (nem no kanban.md nem no consumption.md) — o mark.ps1 pararia a primeira Task. Rode: powershell -NoProfile -File `"$plugin/kanban.ps1`" -Sprint $n -Init -Opened <data da aprovação do pacote, aaaa-mm-dd> (cria o kanban.md, ou só acrescenta a Série e o Registro) e o next de novo. É passo do roteiro: sem formulário ao stakeholder.")
            exit 2
        }
    }
    # v3.81.4 (garden S9, 30 e 31/12): a fila acabou e a Review já foi autorizada, começou ou foi adiada — o next pedia a mesma
    # autorização a cada passada (quatro vezes no S9). Sai aqui, antes de gravar o run ativo: com ele, o impasse.ps1 raise
    # recusaria o aceite das Histórias. Trabalho novo no quadro (Task fora de ✅ e de 🔴) ou portão por fazer seguem o caminho de sempre.
    if (-not $Block -and -not (Test-Path -LiteralPath (Join-Path $S 'retrospective.md'))) {
        $rvS = Get-ReviewState $Root $S $n
        if ($rvS.State -ne 'none' -and -not @(Get-SprintPhases $S | Where-Object { $_.Key -ne 'review' -and $_.State -ne 'done' }).Count -and (Get-DocsCheck $S).commit) {
            if (-not @(Get-SprintTasks $S | Where-Object { $_.Mark -ne $E.Done -and $_.Mark -ne $redMk }).Count) { Write-ReviewUnderway $rvS $n; exit 0 }
        }
    }
    # v3.67.12 (garden S8): o run ativo é do next, não da memória da sessão. A v3.66.2 abriu o run pelo cartão da sessão, que
    # não dizia para gravar o .active-run — o fim do S7 e o S8 inteiro rodaram sem ele: sem a branch feat/sprint-8 (25 commits
    # na develop), sem G14, G19, G20 e G22. Sprint aberto (sem retrospective.md): a aprovação do pacote é conferida aqui
    # (pré-condição 1; antes, só o close.ps1 a via, com a Task já construída) e o marcador é gravado se falta.
    if (-not $Block -and -not (Test-Path -LiteralPath (Join-Path $S 'retrospective.md'))) {
        $arW = Get-Marker $Root '.active-run'
        if (-not (Get-PackageApproval (Join-Path $S 'sprint-backlog.md'))) {
            if ($null -ne $arW -and [string]$arW.trilha -eq 'sprint') { Remove-Item -LiteralPath (Join-Path $tp '.active-run') -Force -ErrorAction SilentlyContinue }
            [Console]::Error.WriteLine("run next: o pacote do sprint $n não está aprovado no sprint-backlog.md — falta a data em 'Aprovado em' (ou 'stories/ congelado em', ou a linha 'Decisão do stakeholder' com 'Aprovar' e a data). Sem ela, nenhuma Task entra em construção (R20 · R25): é a parada (c), pré-condição falha. Se o stakeholder já aprovou, o SM grava a data em 'Aprovado em' (é a decisão registrada, sem formulário) e o next de novo; se não aprovou, o caminho é a Planning (/sm sprint plan).")
            exit 2
        }
        # A fila já terminou (a rota da Review do sprint está dada): o marcador não volta — o fim da fila o apagou.
        $arR = Get-Marker $Root '.ask-route'
        $ended = $null -ne $arR -and [string]$arR.rota -eq 'review' -and [string]$arR.task -eq "S$n"
        if ($null -eq $arW -and -not $ended) {
            [System.IO.File]::WriteAllText((Join-Path $tp '.active-run'), (@{ trilha = 'sprint'; id = [string]$n; desde = (Get-Date -Format 'yyyy-MM-dd HH:mm') } | ConvertTo-Json -Compress), $utf8)
            Out "run: run ativo gravado pelo next (.team-project/.active-run · sprint $n) — as guardas do run valem daqui em diante; a sessão não grava nem apaga o marcador"
            Add-RunLog $S $n "sprint $n · run" 'run ativo gravado pelo next (v3.67.12)' 'o .active-run faltava com o sprint aberto (início ou retomada depois de pausa)' '.team-project/.active-run'
        }
    }
    # v3.67.12: as regras do laço saem daqui, uma vez por sessão (a sessão do run é a do .run-session, gravado pela G24 antes
    # deste comando) — no lugar do cartão sprint-run-session.md, que repetia o roteiro e desatualizou.
    $rsL = Get-Marker $Root '.run-session'
    if ($null -ne $rsL -and [string]$rsL.session) {
        $lsP = Join-Path $tp '.loop-shown'
        $lsSeen = if (Test-Path -LiteralPath $lsP) { (Read-Text $lsP).Trim() } else { '' }
        $loopF = Join-Path $PSScriptRoot 'run-loop.txt'
        if ($lsSeen -ne [string]$rsL.session -and (Test-Path -LiteralPath $loopF)) {
            foreach ($ll in ([System.IO.File]::ReadAllLines($loopF, $utf8))) { if ($ll.Trim() -and -not $ll.StartsWith('#')) { Out $ll } }
            [System.IO.File]::WriteAllText($lsP, [string]$rsL.session, $utf8)
        }
    }
    # v3.65.14 (J): com o run ativo, o trabalho vai na branch dele (feat/sprint-<n>, fix/<id>), criada da base no primeiro next.
    $arG = Get-Marker $Root '.active-run'
    if ($arG -and $arG.trilha -and $arG.id) {
        $gb = Invoke-GitBegin $Root ([string]$arG.trilha) ([string]$arG.id)
        # v3.66.0: a troca recusada pelo git é aviso ao SM, uma vez por run — não pergunta ao stakeholder (no piloto, 3 vezes).
        $gwP = Join-Path $Root '.team-project/.git-warned'; $gwKey = "$([string]$arG.trilha) $([string]$arG.id)"
        $gwSeen = (Test-Path -LiteralPath $gwP) -and ((Read-Text $gwP).Trim() -eq $gwKey)
        if (-not $gb.Ok -and $gwSeen) { Out "git: o run segue na branch atual (aviso já dado neste run — run-log.md); siga, sem perguntar ao stakeholder" }
        else {
            foreach ($gl in $gb.Lines) { Out $gl }
            if (-not $gb.Ok) { [System.IO.File]::WriteAllText($gwP, $gwKey, $utf8); Out "  (aviso ao SM, registrado no run-log; não é pergunta ao stakeholder — o run segue)" }
            # v3.82.0: todas as Tasks prontas e o portão por medir — a versão entra nos arquivos antes do pacote que o QA prova.
            if ([string]$arG.trilha -eq 'sprint') { foreach ($vl in @(Invoke-ReleaseBeforeGate $Root $S ([string]$arG.id))) { Out $vl; $gb.Lines += $vl } }
            if ($gb.Lines.Count -and $gb.Branch -and [string]$arG.trilha -eq 'sprint') { Add-RunLog $S $n "$([string]$arG.trilha) $([string]$arG.id) · git" (($gb.Lines -join ' · ') -replace '\|', '/') 'a branch do run (v3.65.14)' 'git' }
        }
    }
    # v3.51.4: o run parou por limite de uso da conta (.usage-limit, gravado pela G16 ou pelo Stop) — diz o motivo e segue.
    $lim = Join-Path $tp '.usage-limit'
    if (Test-Path -LiteralPath $lim) {
        try { $l = Read-Text $lim | ConvertFrom-Json; Out "RETOMADA: o run parou por LIMITE DE USO DA CONTA em $($l.desde)$(if ($l.reset) { " (reset: $($l.reset))" }) — $($l.quem)$(if ($l.item) { " em $($l.item)" }). Não é falha de processo: o que estava em voo se retoma por instância nova com o cartão (run.ps1 start) e pelo result.json do verify ($(Get-RunbookRef 'Retomada após queda'))." } catch { }
        # v3.53.1 (plugin-report do sprint 4 do garden, item 8): a mesma sessão seguiu depois do reset — sem SessionStart, nada
        # ia ao .interrupted e o agente cortado ficava fora do registro (≈ 13,9 mi). O que está no .active-agents com o
        # transcript terminado no limite é medido aqui e sai do registro.
        $up0 = Join-Path $tp 'usage.jsonl'; $tdir = ''
        if (Test-Path -LiteralPath $up0) { $lu = @([System.IO.File]::ReadAllLines($up0, $utf8) | Where-Object { $_.Trim() } | Select-Object -Last 1); if ($lu.Count) { try { $st = [string]($lu[0] | ConvertFrom-Json).session_transcript; if ($st) { $tdir = Split-Path $st } } catch { } } }
        foreach ($a in @(Get-ActiveAgents $Root | Where-Object { $_.agent_id -and $_.session })) {
            $atr = if ($tdir) { Join-Path $tdir "$([string]$a.session)/subagents/agent-$([string]$a.agent_id).jsonl" } else { '' }
            if (-not $atr -or -not (Get-LimitFromTranscript $atr)) { continue }
            Measure-CutAgent ([pscustomobject]@{ agent_id = [string]$a.agent_id; type = [string]$a.type; work = [string]$a.work; transcript = $atr; session_transcript = (Join-Path $tdir "$([string]$a.session).jsonl") })
            $null = Remove-ActiveAgent $Root ([string]$a.type) ([string]$a.agent_id)
        }
        Remove-Item -LiteralPath $lim -Force -ErrorAction SilentlyContinue
    }
    # v3.52: a sessão anterior parou no ponto seguro (Task fechada) — esta continua a fila; o marcador sai no próximo start.
    $sp = Get-Marker $Root '.safe-point'
    if ($null -ne $sp) {
        Out "RETOMADA: ponto seguro depois da $([string]$sp.task) (fechada em $([string]$sp.desde)). Esta sessão segue a fila pelo quadro; leia o run-log.md do sprint só se houver bloqueio ou retomada pendente."
        Remove-Item -LiteralPath (Join-Path $tp '.safe-point') -Force -ErrorAction SilentlyContinue   # vale só entre o done e o next
    }
    # v3.52.2 (note.md item 3, C2): a sessão anterior caiu (processo novo: o SessionStart moveu o .active-agents para o
    # .interrupted). Uma linha RETOMADA por item citado, com o "Parei no passo" do delivery; a fila segue normal — a Task em
    # 🟨 é a primeira. O mesmo comando inicia e retoma (/sm sprint run).
    $intP = Join-Path $tp '.interrupted'
    if (Test-Path -LiteralPath $intP) {
        $recs = @(); try { $recs = @((Read-Text $intP | ConvertFrom-Json) | ForEach-Object { $_ }) } catch { }   # no 5.1 a lista JSON chega como um objeto só
        foreach ($g in @($recs | Where-Object { $_ } | Group-Object { [string]$_.work })) {
            $r0 = @($g.Group | Sort-Object { [string]$_.at } -Descending)[0]
            $w = if ($g.Name) { $g.Name } else { '(sem item)' }
            $stop = if ($g.Name) { Get-StopStep $S $g.Name } else { '' }
            Out "RETOMADA: a sessão anterior caiu com $w em andamento ($((@($g.Group | ForEach-Object { [string]$_.type } | Where-Object { $_ } | Select-Object -Unique)) -join ', ')), última ação $(if ($r0.last) { [string]$r0.last } else { '—' }) às $(if ($r0.at) { [string]$r0.at } else { [string]$r0.desde })$(if ($stop) { " · parei no passo: $stop" })"
        }
        # v3.52.3 (note.md item 9): agente cortado pelo limite de uso nunca recebe SubagentStop — a G16 não o media (13,8 mi
        # do sprint 4 do garden fora do usage.jsonl). O SessionStart guardou o transcript dele; a G16 roda aqui por ele.
        foreach ($rc in @($recs | Where-Object { $_ -and $_.PSObject.Properties['transcript'] -and $_.transcript -and $_.agent_id -and (Test-Path -LiteralPath ([string]$_.transcript)) })) {
            Measure-CutAgent $rc
        }
        Remove-Item -LiteralPath $intP -Force -ErrorAction SilentlyContinue
    }
    $null = Invoke-Child 'kanban.ps1' @('-Init', '-Root', $Root)   # consumption.md do sprint, se a Planning não o criou (garden item 1)
    $est = Get-RunEstimate
    if ($est) { Out $est }
    # v3.52.2 (note.md item 17): o consumo da sessão principal — a estimativa acima é "sem a sessão". Sem transcript, cala.
    # v3.57.4: o transcript é o da sessão em curso (.session-transcript, gravado pelo UserPromptSubmit a cada prompt). A
    # última linha do usage.jsonl é a sessão do último agente terminado: depois do /clear ela ainda é a antiga, e o teto
    # mandava reiniciar de novo sem fim. Ela só vale sem o marcador (hook antigo, run fora do Claude Code).
    $up = Join-Path $tp 'usage.jsonl'; $cur = Join-Path $tp '.session-transcript'
    $stp = $null
    if (Test-Path -LiteralPath $cur) { try { $stp = ([System.IO.File]::ReadAllText($cur, $utf8)).Trim() } catch { $stp = '' } }
    elseif (Test-Path -LiteralPath $up) {
        $lastU = @([System.IO.File]::ReadAllLines($up, $utf8) | Where-Object { $_.Trim() } | Select-Object -Last 1)
        $stp = ''; if ($lastU.Count) { try { $stp = [string]($lastU[0] | ConvertFrom-Json).session_transcript } catch { } }
    }
    if ($null -ne $stp) {
        $sg = Get-SessionGauge $stp
        if ($sg) {
            $kk = [int][Math]::Round($sg.LastContext / 1000)
            Out "SESSÃO: $($sg.Calls) chamada(s) · contexto da última $kk mil tokens"
            # v3.57.2 (note.md item 21, ocorrência 13 do sprint 5 do garden): a sessão que orquestra nunca reiniciava — a maior do
            # sprint foi de 56 mil a 409 mil de contexto em 238 chamadas, e 56,1 M dos 57,3 M processados foram releitura do
            # mesmo histórico (≈ 1/3 do custo do sprint, fora da conta). Acima do teto (guards.json → run.sessionContextCap,
            # 0 desliga) e sem agente em voo, a próxima ação é reiniciar: o run retoma do quadro e do .active-run.
            # v3.66.2 (item E): padrão de 150 para 100 mil. O Haiku 5.5 cobra 5× acima de 100 mil de contexto; nas sessões do
            # garden desde 11/11, 72% das chamadas do coordenador estavam acima disso, com ~93% do custo da sessão.
            $capS = 100000
            $gjS = Join-Path $tp 'guards.json'
            if (Test-Path -LiteralPath $gjS) { try { $gS = Read-Text $gjS | ConvertFrom-Json; if ($gS.PSObject.Properties['run'] -and $gS.run -and $gS.run.PSObject.Properties['sessionContextCap']) { $capS = [int]$gS.run.sessionContextCap } } catch { } }
            $warnS = if ($capS -gt 0) { $capS } else { 100000 }
            if ($sg.LastContext -gt $warnS) { Out "  aviso: acima de $([int]($warnS / 1000)) mil — a sessão está conduzindo trabalho que é do executor? (o executor de Task conduz start, dev e done; a sessão dispara e lê a linha de volta)" }
            $flying = @(Get-ActiveAgents $Root | Where-Object { (Get-AgentIdleHours $_) * 60 -lt 30 -and (Test-AgentHostAlive $_) -ne $false })
            if ($capS -gt 0 -and $sg.LastContext -gt $capS -and -not $flying.Count) {
                Set-NextVerdict $Root 'reiniciar' '' "sessão com $kk mil de contexto (teto $([int]($capS / 1000)) mil)"
                Out "PRÓXIMA AÇÃO: reiniciar a sessão — contexto da última chamada $kk mil, acima do teto de $([int]($capS / 1000)) mil (guards.json → run.sessionContextCap), e nenhum agente em voo."
                # v3.60.1 (sprint 6 do garden: "quando posso atualizar?" perguntado 5 vezes): o reinício é ponto seguro — diz sempre.
                Say 'Para economizar, preciso que você reinicie a conversa do sprint: digite /clear e depois /sm sprint run. Nada se perde — o trabalho continua de onde está. Este também é um bom momento para atualizar o plugin, se houver versão nova: /team update antes do /clear.'
                Out "  cada chamada desta sessão relê o histórico inteiro; reiniciada, ela parte de ~56 mil. Nada se perde: o quadro, o run-log, os cartões e o .active-run estão no disco."
                Out "  sessão: diga ao stakeholder, em uma linha, para digitar /clear e depois /sm sprint run (o run retoma de onde está) — e encerre o turno (a G20 libera)."
                exit 0
            }
        }
    }
    # v3.53.4: plano externo — o retorno em pack/in/ se lê antes de decidir a próxima ação; cada plano passa pelo plan.ps1.
    Remove-Item -LiteralPath (Join-Path $tp '.external-plan') -Force -ErrorAction SilentlyContinue
    $planner = Get-RunPlanner $Root
    $imp = @(Import-PlanReturns $planner)
    if ($imp.Count) { foreach ($l in $imp) { Out $l }; $tasks = @(Get-SprintTasks $S) }
    # v3.77.1 (garden S9, 14/12): a coluna Plano dizia "a escrever" com o plano gravado (T-179 e mais 97) — o link era a sessão
    # que punha à mão, e nos planos em grupo ela não punha. O plano que existe em plan/ e não tem link ganha o link aqui, como o
    # plano externo (Set-BoardPlan). O quadro já achava o plano pelo nome; muda o que se lê na coluna.
    $unl = @($tasks | Where-Object { $_.PlanReady -and -not $_.PlanLinked })
    if ($unl.Count) {
        $lk = @($unl | Where-Object { Set-BoardPlan $_.Id $_.Plan } | ForEach-Object { $_.Id })
        if ($lk.Count) {
            Out "  quadro: link do plano gravado na coluna Plano — $(@($lk | Select-Object -First 8) -join ', ')$(if ($lk.Count -gt 8) { " e mais $($lk.Count - 8)" }) (v3.77.1)"
            $tasks = @(Get-SprintTasks $S)
        }
    }
    $xst = Get-PackState
    foreach ($gid in @($xst.gaps.Keys | Where-Object { $xst.gaps[$_].fix })) {
        $gt = @($tasks | Where-Object { $_.Id -eq $gid }) | Select-Object -First 1
        if ($gt) { $gp = Start-GapPack $gt ''; Out "  external plan: a decisão do 🔺 GAP da $gid voltou reprovada — pacote de correção .team-project/sprints/$n/pack/out/$($gp.Name).zip" }
    }
    # Task com 🔺 GAP no plano externo espera a decisão: não se constrói nem se retoma até ela voltar aprovada.
    $gapWait = @((Get-PackState).gaps.Keys)
    $defined = Get-Defined $Root
    $hasTargets = [bool](Get-TargetsConfig $Root)
    # v3.68.2 (F7; garden S8, 05/12: seis Tasks paradas por causas que a v3.67.12 e a v3.68.0 já corrigiam continuaram em 🔴
    # depois do /team update e subiram ao stakeholder): a Task que parou numa versão anterior do plugin (a coluna Degrau grava
    # "causa … · v<versão>"; linha sem versão é anterior à v3.68.2) volta uma vez a 🟨, pelo cartão. Parada de novo, a linha nova
    # leva a versão atual e ela não volta outra vez. A "prova no alvo pendente" tem a reabertura dela (o alvo de volta).
    # v3.81.0 (I3, migração; garden S9): o 🔴 que só esperava outra Task ("dependência: T-159 ainda parada") vai ao Depende de do
    # quadro e volta à fila — a espera não é bloqueio, e a fila já a respeita. Antes ficava em 🔴, fora da fila e da parada por
    # mesma causa, até o portão do fim do sprint.
    $biD = Get-BlockInfo $S; $depRe = @()
    foreach ($rd in @($tasks | Where-Object { $_.Mark -eq $redMk })) {
        if (-not $biD.ContainsKey($rd.Id)) { continue }
        $wi = @(Get-BlockWaitIds $biD[$rd.Id].Why $rd.Id | Where-Object { $w0 = $_; @($tasks | Where-Object { $_.Id -eq $w0 -and $_.Mark -ne $E.Done }).Count })
        if (-not $wi.Count) { continue }
        $mr = Invoke-Child 'mark.ps1' @('-Task', $rd.Id, '-To', 'blocked', '-Reason', "espera $($wi -join ', ')", '-Cause', 'dependency', '-WaitsFor', ($wi -join ','), '-By', 'run.ps1 next (v3.81.0)', '-Root', $Root)
        if ($mr.Code -ne 0) { continue }
        $depRe += $rd.Id
        Out "  $((($mr.Out -split "`r?`n") | Where-Object { $_ -match '^mark:' } | Select-Object -First 1))"
        Add-RunLog $S $n $rd.Id "🔴 que só esperava $($wi -join ', ') → Depende de no quadro e de volta à fila (v3.81.0, I3)" (($biD[$rd.Id].Why -replace '\s+', ' ').Trim()) "sprints/$n/sprint-backlog.md"
    }
    if ($depRe.Count) { $tasks = @(Get-SprintTasks $S) }
    $curV = Get-PluginVersion
    if ($curV) {
        $biU = Get-BlockInfo $S
        $reop = @()
        foreach ($rt0 in @($tasks | Where-Object { $_.Mark -eq $redMk })) {
            if (-not $biU.ContainsKey($rt0.Id)) { continue }
            $bi0 = $biU[$rt0.Id]
            if ($bi0.Why.IndexOf($script:TargetPendingTag, [StringComparison]::OrdinalIgnoreCase) -ge 0) { continue }
            if (-not (Test-VersionBefore $bi0.Version $curV)) { continue }
            $mo0 = Set-Mark $rt0.Id 'build' "run.ps1 next — versão nova do plugin (v$curV)" 'resume'
            if ($mo0) {
                $reop += $rt0.Id
                Add-RunLog $S $n $rt0.Id "reaberta pela versão nova do plugin ($(if ($bi0.Version) { "v$($bi0.Version)" } else { 'antes da v3.68.2' }) → v$curV), uma vez; o executor retoma pelo cartão" (& { $x = ($bi0.Why -replace '\s+', ' ').Trim(); if ($x.Length -gt 200) { $x.Substring(0, 200) + '…' } else { $x } }) "sprints/$n/kanban.md"
                Out "  $mo0 (parada numa versão anterior do plugin: retomada uma vez na v$curV)"
            }
        }
        if ($reop.Count) {
            $tasks = @(Get-SprintTasks $S)
            $script:RunNews += "Retomei $(if ($reop.Count -eq 1) { 'uma parte que tinha parado' } else { "$($reop.Count) partes que tinham parado" }) antes da versão nova do time — a versão nova pode já resolver o que as parou; se pararem de novo, sigo pelo dono da causa. "
        }
        # v3.80.0 (ajuste 3, D4; garden S9, T-147 e T-150): na primeira chamada numa versão nova, todo plano aberto passa pelo
        # que o start desta versão recusa. v3.81.0 (D-1): inclui a Task em construção, e a dependência o script grava.
        $pcx = Invoke-VersionPass $curV
        if ($null -ne $pcx) { exit $pcx }
    }
    # v3.68.2 (F6; garden S8, pendência 234): a pendência que uma rota do run gravou na §7 vence quando as Tasks dela saem de 🔴.
    $stale = @(Resolve-StalePendings $Root @($tasks | Where-Object { $_.Mark -eq $redMk } | ForEach-Object { [string]$_.Id }))
    if ($stale.Count) { Out "  §7: pendência(s) $($stale -join ', ') vencida(s) — as Tasks delas saíram de 🔴 (v3.68.2)" }
    # v3.79.0 (Contrato 1): o commit do fechamento que falhou tenta de novo antes de qualquer outra Task — o código de uma Task ✅
    # não fica só no disco. Falhou de novo: o git está com problema que não é de Task nenhuma (índice travado, gancho) → SM.
    foreach ($ut in @($tasks | Where-Object { Test-Path -LiteralPath (Get-UncommittedPath $S $_.Id) })) {
        $cu = Save-CloseCommit $ut $S 'nova tentativa (run.ps1 next)'
        Out "  $($ut.Id): $($cu.Line.Trim())"
        if ($cu.Failed) {
            Out "PRÓXIMA AÇÃO: o commit da $($ut.Id), já ✅, falhou de novo — Scrum Master (instância nova) vê o que impede o git de gravar; nenhuma Task antes (o código dela está só no disco)"
            Out "  $(Get-AgentLine 'scrum-master')"
            Out "  prompt: `"/sm — o commit do fechamento da $($ut.Id) falhou duas vezes: $(($cu.Line.Trim() -replace '"', "'"))). Descubra o que impede o git (índice travado, gancho que recusa, conflito) e resolva sem descartar nada e sem git add de tudo — o run.ps1 next refaz o commit só com a área da Task. Fora do seu alcance (permissão, decisão do stakeholder): diga o que falta e a quem, em até 5 linhas.`""
            Out '  depois: run.ps1 next'
            exit 0
        }
    }
    # v3.79.0 (Contrato 2, D3): a sobra sem dono na área de uma Task (handoff/<ID>-sobra.json, gravado pelo start) sobe a escada:
    # 1º o SM (decide o dono — Task fechada, Task aberta que já começou, ou chore — e grava pelo run.ps1 leftover); se o SM já a
    # recebeu e ela segue, 🔴 com causa outside (degrau 1: PO + Arquiteto; sem solução, o stakeholder pela escada de sempre).
    # Nunca se descarta trabalho: o SM não apaga nem desfaz o que é de outro.
    foreach ($lt in @($tasks | Where-Object { $_.Mark -ne $E.Done })) {
        $lo = Get-LeftoverState $S $lt.Id
        if (-not $lo) { continue }
        $still = @(Get-GitPendingFiles $Root -BothSides | Where-Object { @($lo.Files) -contains $_ })
        if (-not $still.Count) {
            Remove-Item -LiteralPath $lo.Path -Force -ErrorAction SilentlyContinue
            Add-RunLog $S $n $lt.Id 'sobra na área resolvida → a Task volta à fila' "nenhum dos $(@($lo.Files).Count) arquivo(s) segue pendente" 'git status'
            continue
        }
        if ($lt.Mark -eq $redMk) { continue }   # já no degrau 1: o portão a leva ao dono
        $liTxt = "$(($still | Select-Object -First 5) -join ', ')$(if ($still.Count -gt 5) { " e mais $($still.Count - 5)" })"
        if ($lo.Sent -lt 1) {
            Save-LeftoverState $S $lt.Id $lo.Files $lo.Ambiguous ($lo.Sent + 1) $lo.At
            $ambTxt = ''; if ($lo.Ambiguous) { $ambTxt = @($lo.Ambiguous.PSObject.Properties | ForEach-Object { "$($_.Name) → $(@($_.Value) -join '/')" }) -join '; ' }
            Add-RunLog $S $n $lt.Id 'sobra sem dono na área → SM decide o dono (degrau 0 da escada, v3.79.0)' $liTxt "sprints/$n/handoff/$($lt.Id)-sobra.json"
            Out "PRÓXIMA AÇÃO: há alteração sem dono na área da $($lt.Id) — Scrum Master (instância nova) decide de quem é; a $($lt.Id) não constrói antes (o commit dela levaria o trabalho de outro)"
            Say "$(Get-RunLabel $lt.Id): achei alterações no código que não são desta parte; o time vê de quem são antes de seguir."
            Out "  $(Get-AgentLine 'scrum-master')"
            Out "  prompt: `"/sm — alteração sem dono na área da $($lt.Id): $liTxt$(if ($ambTxt) { " (mais de um dono possível: $ambTxt)" }). Descubra de quem é pelo git log, pelo run-log.md e pelos relatórios em delivery/, e grave UMA decisão: $plugin/run.ps1 leftover -Task $($lt.Id) -Owner <T-ID da Task dona | chore> -By sm — Task fechada recebe um complemento, aberta um checkpoint, chore um commit de pendência sem dono. É saída de ferramenta que não se versiona: declare em guards.json → treeIgnore. Não apague, não desfaça e não edite o código. Sem dono claro: $plugin/mark.ps1 -Task $($lt.Id) -To blocked -Reason '<o que falta decidir, em linguagem simples>' -Cause outside. Volte em até 5 linhas.`""
            Out '  depois: run.ps1 next'
            exit 0
        }
        $mk = Invoke-Child 'mark.ps1' @('-Task', $lt.Id, '-To', 'blocked', '-Reason', "alteração sem dono na área da Task ($liTxt): o SM não achou o dono", '-Cause', 'outside', '-Decision', 'o SM voltou sem dono para a sobra (run.ps1 next, v3.79.0 D3)', '-By', 'sessão (run.ps1 next — sobra na área)', '-Root', $Root)
        Add-RunLog $S $n $lt.Id 'sobra na área seguiu depois do SM → 🔴 causa outside (degrau 1; sem solução, o stakeholder)' $liTxt "sprints/$n/handoff/$($lt.Id)-sobra.json"
        Out "  $($lt.Id): a sobra na área seguiu depois do SM → 🔴 (degrau 1: PO + Arquiteto; o portão a leva a eles)$(if ($mk.Code -ne 0) { " — o mark.ps1 recusou: $(($mk.Out -replace '\s+', ' ').Trim())" })"
        $tasks = @(Get-SprintTasks $S)
    }
    # v3.64.2: a decisão do stakeholder que muda o plano (mark.ps1 -Reopen replan) — o Arquiteto emenda antes de qualquer dev;
    # emendado e com o plan.ps1 verde, a Task vai a 🟨 e a fila segue (o executor retoma pelo cartão).
    foreach ($rt in @($tasks | Where-Object { $_.Mark -ne $E.Done -and $_.Mark -ne $redMk })) {
        $rs = Get-ReplanState $rt $S
        if (-not $rs) { continue }
        $mRel = ".team-project/sprints/$n/handoff/$($rt.Id)-replan.md"
        $pRel = if ($rs.Plan) { ".team-project/sprints/$n/$($rt.Plan)" } else { '' }
        if ($rs.Amended) {
            $pc = Invoke-Child 'plan.ps1' @('-Plan', $rs.Plan, '-Root', $Root)
            if ($pc.Code -ne 0) {
                # v3.64.3 (sprint 6 do projeto piloto, Q-S6e): o plano emendado reprovava só pelo tamanho (31,8 KB contra 30) e o
                # next repetia "Arquiteto corrige até passar" — o Arquiteto lia "cortar" e recusava (o plan.ps1 diz para não
                # encurtar). A reprovação fica no handoff e o Arquiteto regrava; a mesma pela 2ª vez sai do laço.
                # v3.64.4: o tamanho não "segue" — o run.ps1 start recusa plano acima do teto com construção começada (v3.54.1) e
                # a regra dele é a que vale: o Arquiteto SUBSTITUI o texto que a decisão derrubou (no piloto, 31,8 → 30,2 KB, ok).
                $failRows = @(($pc.Out -split "`r?`n") | Where-Object { $_ -match '^\s*\|\s*[^|]+?\s*\|\s*falhou\s*\|' } | ForEach-Object { ($_ -replace '\s+', ' ').Trim() })
                $failNames = @($failRows | ForEach-Object { if ($_ -match '^\|\s*([^|]+?)\s*\|') { $Matches[1] } })
                $sizeFail = $failNames -contains 'tamanho'
                    $sig = (@($failRows | ForEach-Object { $_ -replace '\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?', '<data>' }) | Sort-Object) -join ' · '
                    $mt = Read-Text $rs.Marker
                    $seen = @([regex]::Matches($mt, '(?m)^- plan\.ps1 reprovou em \d{4}-\d{2}-\d{2} \d{2}:\d{2}: (.*)$') | Where-Object { $_.Groups[1].Value.Trim() -eq $sig }).Count
                    if ($seen) {
                        Set-AskRoute $Root 'bloqueio' $rt.Id "plano emendado da $($rt.Id) reprova igual pela 2ª vez no plan.ps1" -WaitsFor 'ladder'   # v3.68.2 (F4): o degrau 1 antes
                        Add-RunLog $S $n $rt.Id 'plano emendado reprovou igual pela 2ª vez no plan.ps1 → degrau 1 (PO + Arquiteto); sem outro Arquiteto igual' $sig "sprints/$n/handoff/$($rt.Id)-replan.md"
                        Out "PRÓXIMA AÇÃO: o plano emendado da $($rt.Id) reprovou IGUAL pela 2ª vez no plan.ps1 — degrau 1 (PO + Arquiteto decidem o que muda: o plano, a regra ou a Task); sem solução, formulário ao stakeholder (R22). Não dispare outro Arquiteto igual nem dev (v3.64.3)."
                        Out "  plan.ps1: $sig"
                        Out "  sem solução no degrau 1: $plugin/impasse.ps1 ladder -Summary `"<o que o par concluiu>`" — só então o formulário (a G24 recusa antes, v3.68.2)"
                        Say "$(Get-RunLabel $rt.Id): o plano ajustado ainda não passa na conferência. O dono do produto e o arquiteto vão decidir; se não resolverem, trago a decisão para você."
                        exit 0
                    }
                    [System.IO.File]::AppendAllText($rs.Marker, "- plan.ps1 reprovou em $(Get-Date -Format 'yyyy-MM-dd HH:mm'): $sig`n", (New-Object System.Text.UTF8Encoding($false)))
                    Out "PRÓXIMA AÇÃO: o plano emendado da $($rt.Id) não passa no plan.ps1 — Arquiteto (instância nova) corrige e regrava; a reprovação ficou em $mRel; nenhum dev antes"
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  plan.ps1: $sig"
                    $sizeTxt = if ($sizeFail) { " O tamanho passou do teto com a emenda: substitua no plano o texto que a decisão derrubou (passo, premissa, teste, NÃO fazer ou arquivo superado) pela decisão — não a acrescente ao lado e não corte o que segue valendo; a construção já começou, a Task não se divide (v3.54.1)." } else { '' }
                    Out "  prompt: `"/arc question — o plano $pRel da $($rt.Id), emendado com a decisão de $mRel, reprova no plan.ps1 (as linhas estão no fim do mesmo arquivo). Corrija só o que reprova, sem desfazer a decisão.$sizeTxt Rode $plugin/plan.ps1 -Plan $pRel até passar e volte em até 10 linhas.`""
                    Out "  depois: run.ps1 next"
                    exit 0
            }
            if ($rt.Mark -ne $E.Build) { $mo = Set-Mark $rt.Id 'build' 'sessão (run.ps1 next — plano emendado)'; if ($mo) { Out "  $mo" } }
            # v3.64.4 (sprint 6 do projeto piloto, Q-S6e): a evidência e o relatório que existem são de antes da emenda — a
            # marca handoff/<ID>-replanned.md faz o disparo começar pelo start e o done recusar até o dev entregar de novo.
            $rdText = (Read-Text $rs.Marker).TrimEnd() + "`n`n**Plano emendado:** $(Get-Date -Format 'yyyy-MM-dd HH:mm') — o próximo relatório do dev, depois desta linha, aplica a emenda; até ele, o run.ps1 done recusa.`n"
            [System.IO.File]::WriteAllText((Join-Path $S "handoff/$($rt.Id)-replanned.md"), $rdText, (New-Object System.Text.UTF8Encoding($false)))
            Remove-Item -LiteralPath $rs.Marker -Force -ErrorAction SilentlyContinue
            Add-RunLog $S $n $rt.Id "plano emendado pelo Arquiteto com a decisão $(if ($rdText -match '(?m)^\*\*Por quem:\*\* run\.ps1') { 'do roteiro' } else { 'do stakeholder' }) → 🟨; o executor retoma pelo cartão" 'plan.ps1 verde depois do handoff/<ID>-replan.md (v3.64.2)' "sprints/$n/$($rt.Plan)"
            $tasks = @(Get-SprintTasks $S)
            continue
        }
        if (-not $rs.Plan) { Out "  $($rt.Id): decisão para replanejar em $mRel, mas a Task não tem plano — o preparo da construção escreve o plano (o Arquiteto lê a decisão)"; continue }
        Set-AskRoute $Root '' -Because 'o Arquiteto emenda o plano com a decisão'
        # v3.65.0 (A3-05): a 1ª reprovação do plano emendado fica no fim do marcador e o torna mais novo que o plano — o next
        # seguinte cai aqui. A reprovação (e a regra do tamanho com a construção começada) não pode sumir do prompt.
        $rej = @([regex]::Matches((Read-Text $rs.Marker), '(?m)^- plan\.ps1 reprovou em [^:]+:\d{2}: (.*)$') | ForEach-Object { $_.Groups[1].Value.Trim() }) | Select-Object -Last 1
        $rejTxt = ''
        if ($rej) {
            $rejTxt = " O plano já emendado reprovou no plan.ps1 (a última reprovação está no fim de $mRel): corrija só o que reprova, sem desfazer a decisão."
            if ($rej -match '\|\s*tamanho\s*\|') { $rejTxt += ' O tamanho passou do teto com a emenda: substitua no plano o texto que a decisão derrubou (passo, premissa, teste, NÃO fazer ou arquivo superado) pela decisão — não a acrescente ao lado e não corte o que segue valendo; a construção já começou, a Task não se divide.' }
        }
        # v3.67.10: o replan aberto pelo próprio roteiro (a ferramenta do projeto, no vaivém) não é decisão do stakeholder.
        $byRot = (Read-Text $rs.Marker) -match '(?m)^\*\*Por quem:\*\* run\.ps1'
        $whoD = if ($byRot) { 'do roteiro' } else { 'do stakeholder' }
        Out "PRÓXIMA AÇÃO: emendar o plano da $($rt.Id) com a decisão $whoD (Arquiteto, instância nova) — a decisão muda o que o plano manda; nenhum dev antes (v3.64.2)"
        Say $(if ($byRot) { "$(Get-RunLabel $rt.Id): o teste no celular parou num script de teste do próprio projeto; o arquiteto ajusta o plano antes de o time voltar a construir, sem precisar de você." } else { "$(Get-RunLabel $rt.Id): o arquiteto está ajustando o plano com a sua decisão antes de o time voltar a construir." })
        Out "  $(Get-AgentLine 'architect')"
        if ($rej) { Out "  plan.ps1: $rej" }
        # v3.65.0 (A2-01): a decisão do stakeholder vai no bloco próprio do plano (fora do teto, como a decisão de GAP) — nunca em
        # "Plano corrigido durante a execução", que é só erro do próprio plano (perfil executor) e é a métrica de precisão do plano.
        $blkD = if ($byRot) { "**Decisão do GAP $($rt.Id) (<data> · replan):**" } else { '**Decisão do stakeholder (<data> · replan):**' }
        Out "  prompt: `"/arc question — leia $mRel (o bloqueio e a decisão $whoD) e emende o plano $pRel da $($rt.Id) para aplicá-la: passos, **Arquivos tocados:**, o que o plano proibia e agora permite (NÃO fazer, Onde parar e perguntar) e **Cenários:** se mudam; registre a decisão no bloco $blkD, com **Origem:** e **Lição:** como na decisão de GAP — não em **Plano corrigido durante a execução:**, que é só erro do próprio plano.$rejTxt Não escreva código. Rode $plugin/plan.ps1 -Plan $pRel até passar e volte em até 10 linhas.`""
        Out "  depois: run.ps1 next — com o plano regravado e o plan.ps1 verde, a $($rt.Id) vai a 🟨 e o executor retoma pelo cartão"
        exit 0
    }
    # v3.67.0: a Task do SDD (Trilha sdd) não entra na fila do dev, não conta como elegível nem como bloqueio e não passa pelo
    # portão do QA — a consolidação dos documentos vivos (passo 5, abaixo) a executa. Pré-condição: a História de evolução
    # (Origem A-<nnn>) cuja análise muda o SDD, ou que tem Delta técnico, tem a sua Task do SDD (Planning, passo 4).
    $sddTasks = @($tasks | Where-Object { Test-SddTask $_ })
    $tasks = @($tasks | Where-Object { -not (Test-SddTask $_) })
    $sddMiss = @()
    foreach ($sg in @(@($tasks) + @($sddTasks) | Group-Object Story)) {
        if (-not $sg.Name -or $sg.Name -notmatch '^H-') { continue }
        if (@($sddTasks | Where-Object { $_.Story -eq $sg.Name }).Count) { continue }
        $an = Get-StoryAnalysis $Root $S $sg.Name
        if ($an -and ($an.Changes -or $an.Delta)) { $sddMiss += "$($sg.Name) ($($an.Id)$(if ($an.Delta) { ', Delta técnico' }))" }
    }
    if ($sddMiss.Count) {
        Out "PRÓXIMA AÇÃO: Planning sem a Task do SDD — $($sddMiss -join '; '): a análise muda o SDD e a História não tem Task de Trilha sdd no quadro (workflow-sprint.md §5e Planning, passo 4)"
        Say 'Antes de começar, falta no quadro a tarefa de atualizar a documentação de uma parte do sprint. O time vai acrescentá-la e seguir.'
        Out "  $(Get-AgentLine 'scrum-master')"
        Out "  prompt: `"No quadro .team-project/sprints/$n/sprint-backlog.md, acrescente a Task do SDD de $(($sddMiss | ForEach-Object { ($_ -split ' ')[0] }) -join ', ') no modelo roles/scrum-master/templates/sprint-backlog.md (Trilha sdd): ID na sequência, 'SDD da H-<nnn>: <seções que a análise muda>', Est. 0,25 (ajuste se o delta é grande), Trilha sdd, Dono PO + Arquiteto, Depende de todas as outras Tasks da História, Plano —, Evidência docs-consolidation.md, Cenários 'nenhum aplicável — documentação'. A linha entra no Registro como entrada fora da Planning (kanban.ps1). Volte em até 5 linhas.`""
        Out '  depois: run.ps1 next'
        exit 0
    }
    $open = @($tasks | Where-Object { $_.Mark -ne $E.Done -and $_.Mark -ne $redMk })
    $doneIds = @($tasks | Where-Object { $_.Mark -eq $E.Done } | ForEach-Object { $_.Id })
    $deferred = Get-DeferredScenarios $Root
    $scnTestMap = Get-ScnTestScenarios (Join-Path $Root '.team-project/quality-assurance/scenarios')   # v3.67.4
    $waiting = { param($sc) $deferred.ContainsKey($sc) -and $doneIds -notcontains $deferred[$sc] }
    $done = $doneIds
    # v3.57.2 (note.md item 14, ocorrência 8 do sprint 5 do garden): a Task em curso respeita o "Depende de" — a Q-S5 (primeira
    # do quadro em 🟨) saía em quatro next seguidos enquanto a Q-S5b, de que ela depende, estava em construção. Em curso com
    # dependência aberta espera; a dependência em 🟨/🟪 é a Task em curso.
    $cur = @($open | Where-Object { ($_.Mark -eq $E.Build -or $_.Mark -eq $E.QA) -and $gapWait -notcontains $_.Id -and -not @($_.Deps | Where-Object { $done -notcontains $_ }).Count }) | Select-Object -First 1
    # v3.53.6 (sprint 5 do garden, item 9): Task 🔴 com "prova no alvo pendente" em Bloqueios (o accept parou por ambiente e o
    # reparo falhou). A cada next, sem Task em construção, confere o alvo (target.ps1 sem -Repair, só quando há uma assim): de
    # volta → a Task sai de 🔴 para 🟪 e o operator roda o accept dela; ainda fora → a fila segue, sem esperar.
    if (-not $cur -and $hasTargets) {
        $tpIds = @(Get-TargetPendingIds $S)
        $tpT = @($tasks | Where-Object { $_.Mark -eq $redMk -and $tpIds -contains $_.Id })
        # v3.54.2 (carta do sprint 5 do garden, item 4): reabertura automática UMA vez por Task. A T-063 foi e voltou de 🔴 duas
        # vezes, um operator por volta, com um accept que não tinha como passar; o alvo responder (target.ps1 ok) não prova que
        # o cenário roda. Já reaberta (linha "prova no alvo retomada" em Bloqueios) e de volta a 🔴: fica, e vai ao stakeholder.
        $blkL = Get-BlockLines $S
        $heldT = @($tpT | Where-Object { (Get-TargetRetakeCount $blkL $_.Id) -ge 1 })
        $tpT = @($tpT | Where-Object { (Get-TargetRetakeCount $blkL $_.Id) -lt 1 })
        foreach ($ht in $heldT) {
            # v3.67.10 (garden S8, T-119): antes do vaivém ao stakeholder, a última parada do accept. Massa de dados que falhou
            # (campo tooling, ou o texto "massa de dados … não carregou (exit ≠ 4)" de um result.json anterior) com o alvo de pé
            # agora → FERRAMENTA: sai de 🔴 pelo replan e o Arquiteto corrige o script no plano antes de qualquer dev.
            $hr = Join-Path ((Get-VerifyDir $Root $ht.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json'
            $hj = $null; if (Test-Path -LiteralPath $hr) { try { $hj = Read-Text $hr | ConvertFrom-Json } catch { } }
            $htl = if ($hj -and $hj.PSObject.Properties['tooling'] -and $hj.tooling) { [string]$hj.tooling } elseif ($hj) { Get-SeedToolingFailure ([string]$hj.environment) } else { '' }
            if ($htl) {
                $htn = @((Get-TargetsConfig $Root).PSObject.Properties | ForEach-Object { $_.Name })[0]
                $hck = Invoke-Child 'target.ps1' @('-Target', $htn, '-Root', $Root)
                if ($hck.Code -eq 0) {
                    $hw = (($htl -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($hw.Length -gt 200) { $hw = $hw.Substring(0, 200) + '…' }
                    $rp = Invoke-Child 'mark.ps1' @('-Task', $ht.Id, '-To', 'build', '-Reopen', 'replan', '-Decision', "não é ambiente: a massa de dados falhou com o alvo $htn de pé — $hw. Corrigir o script do projeto (porta de depuração livre, arquivo que falta, erro do script) antes de provar de novo no alvo.", '-By', 'run.ps1 next — ferramenta do projeto (sem o stakeholder)', '-Root', $Root)
                    if ($rp.Code -eq 0) {
                        Add-RunLog $S $n $ht.Id "vaivém do alvo com a massa de dados falhando e o alvo $htn de pé → FERRAMENTA DO PROJETO: sai de 🔴 pelo replan, o Arquiteto corrige o script no plano; sem formulário" $hw "accept/$n/$($ht.Id)/result.md"
                        Out "  $($ht.Id) 🔴: a última parada foi a massa de dados com o alvo $htn de pé ($hw) — FERRAMENTA DO PROJETO, não vaivém do alvo (v3.67.10): $((($rp.Out -split "`r?`n") | Where-Object { $_ -match '^mark:' } | Select-Object -First 1))"
                        $rr = Invoke-Child 'run.ps1' @('next', '-Root', $Root)
                        Out ($rr.Out.TrimEnd()); exit $rr.Code
                    }
                }
            }
            $lf = Get-AcceptLastFailure $Root $ht.Id
            Set-AskRoute $Root 'vaivem-alvo' $ht.Id $(if ($lf) { $lf } else { 'caiu de novo na prova no alvo' })
            Out "  $($ht.Id) 🔴: já reaberta pelo alvo de volta e caiu de novo na prova no alvo — o next não a reabre outra vez (vaivém). Leve ao stakeholder num formulário (R22)$(if ($lf) { " com a última falha: $lf" }): reabrir (mark.ps1 -Task $($ht.Id) -To qa -Reopen resume e o accept pelo operator) depois de preparar o estado de partida ou o alvo, ou seguir bloqueada. A fila continua."
        }
        if ($tpT.Count) {
            $tn = @((Get-TargetsConfig $Root).PSObject.Properties | ForEach-Object { $_.Name })[0]
            $hc = Invoke-Child 'target.ps1' @('-Target', $tn, '-Root', $Root)
            if ($hc.Code -eq 0) {
                $rt = $tpT[0]
                $mo = Set-Mark $rt.Id 'qa' 'sessão (run.ps1 next — alvo de volta)'; if ($mo) { Out "  $mo" }
                Add-RunLog $S $n $rt.Id "alvo $tn de volta → sai de 🔴 ($($script:TargetPendingTag)) para 🟪; operator roda o accept" 'target.ps1 ok no run.ps1 next' "sprints/$n/kanban.md (Bloqueios)"
                Write-ScenarioDivergence $rt $S $n
                $only = if ($rt.Scenarios.Count) { Get-AcceptArgs $rt } else { '' }   # v3.56.0 (H2): os do plano, com o .scn da História
                Out "PRÓXIMA AÇÃO: prova no alvo da $($rt.Id) — o alvo $tn voltou (target.ps1 ok): a Task sai de 🔴 para 🟪 e o operator roda o accept que ficou pendente"
                Say "O ambiente de teste voltou; testando $(Get-RunLabel $rt.Id) no app rodando."
                Out "  $(Get-AgentLine 'operator')"
                Out "  prompt: `"Chamador: sessão $($rt.Id) — Rode na raiz: $plugin/accept.ps1 -Task $($rt.Id)$only (a prova no alvo que ficou pendente quando o alvo caiu). Exit 4 = ambiente: rode $plugin/target.ps1 -Target $tn -Repair uma vez e repita. Não altere código, cenário nem plano. Devolva o caminho do result.md e a linha de resumo.`""
                Out "  depois: run.ps1 done -Task $($rt.Id) -Result ok (fecha pela evidência: o verify do dev e este accept) · accept com exit 4 de novo → run.ps1 done -Task $($rt.Id) -Result env (volta a 🔴 pela prova pendente) · cenário que falhou: o done ok manda dev em instância nova"
                exit 0
            }
            $why = @(($hc.Out -split "`r?`n") | Where-Object { $_ -match 'FALHA DE AMBIENTE|erro' } | Select-Object -First 1)
            Out "  alvo $tn ainda fora$(if ($why.Count) { " ($((($why[0] -replace '^\s*target[^:]*:\s*', '') -replace '\s+', ' ').Trim()))" }): $(($tpT | ForEach-Object { $_.Id }) -join ', ') segue(m) 🔴 com a $($script:TargetPendingTag) — a fila continua; o next confere o alvo de novo na próxima chamada"
        }
    }
    # v3.53.2: cenário que aguarda outra Task (# aguarda <T-ID> no .scn) segura a Task que o cita como uma dependência.
    # v3.57.0 (item 6): a Task que CRIA os nomes de teste do próprio cenário não espera por si mesma (a Task cria e prova os ids).
    $blockers = { param($t) @(@($t.Deps | Where-Object { $done -notcontains $_ }) + @($t.Scenarios | Where-Object { & $waiting $_ } | ForEach-Object { $deferred[$_] } | Where-Object { $_ -ne $t.Id }) | Select-Object -Unique) }
    # 1 · preparo da construção: por História, cenários executáveis (QA) e depois os planos (Arquiteto), antes de qualquer dev.
    # v3.51.4: sem alvo de execução (guards.json sem "targets") não há .scn a escrever — o accept não roda e os cenários
    # ficam rastreados nos planos e provados por teste (garden item 4). As Tasks da História entram em 🟦 no preparo (item 2).
    # v3.53.3 (sprint 5 do garden): UMA História por vez — a próxima a construir. O next só construía depois do preparo de
    # TODAS (15 Tasks em 🟦 antes da primeira construção): a QA escreveu os .scn de quatro Histórias antes de existir a Task
    # que cria os nomes de teste, o contrato dela cresceu três vezes (~US$ 19 de Opus) e os planos já escritos ficaram velhos
    # (3 GAPs na T-041). A História seguinte só se prepara quando a atual não tem Task a construir.
    # Ordem: a do quadro, mas a História com Task que depende de Task aberta de OUTRA História vem depois dela — a ficha segue
    # dando a sequência, e o plano de quem depende lê o resumo do plano da dependência e o código já construído.
    $prepared = @()
    $stories = @($open | Group-Object Story)
    $extDeps = { param($g) @($g.Group | ForEach-Object { $_.Deps } | Where-Object { $d = $_; $done -notcontains $d -and -not @($g.Group | Where-Object { $_.Id -eq $d }).Count -and @($open | Where-Object { $_.Id -eq $d }).Count }) }
    $stories = @(@($stories | Where-Object { -not @(& $extDeps $_).Count }) + @($stories | Where-Object { @(& $extDeps $_).Count }))
    foreach ($h in $stories) {
        $hIds = @(@($h.Group | ForEach-Object { [string]$_.Id }) + [string]$h.Name + "S$n")   # v3.67.6: o item do agente do preparo
        # v3.52.2 (C5): a correção do portão (Q-S<n>) não escreve cenário novo — o plano de correção sai dos achados.
        if ($h.Name -eq $script:GateStory) {
            $noPlan = @($h.Group | Where-Object { -not (Get-PlanFull $_ $S) })
            if (-not $noPlan.Count) { $prepared += $h.Name; if (@($h.Group | Where-Object { @(& $blockers $_).Count -eq 0 }).Count) { break }; continue }
            Assert-NoPrepAgent $hIds 'o plano de correção do portão' $h.Name
            foreach ($t in @($noPlan | Where-Object { $_.Mark -eq $todoMk })) { $mo = Set-Mark $t.Id 'plan' 'Arquiteto · plano de correção (run.ps1 next)'; if ($mo) { Out "  $mo" } }
            Out "PRÓXIMA AÇÃO: plano de correção do portão — $(($noPlan | ForEach-Object { $_.Id }) -join ', ') (Arquiteto)"
            Say 'A revisão final pediu ajustes; o arquiteto está planejando as correções.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"Escreva o plano de correção de $(($noPlan | ForEach-Object { $_.Id }) -join ', ') em .team-project/sprints/$n/plan/<ID>-correcao.md (template fix-plan ou o plano enxuto), a partir dos achados 'Volta para: dev' de .team-project/sprints/$n/validation.md: **Arquivos tocados:** com os arquivos dos achados, teste de regressão por achado. O ✅ das Tasks originais não muda (R25). Rode plan.ps1 e corrija até passar; o run.ps1 next grava o link na coluna Plano do quadro (v3.81.0). Volte em até 15 linhas.`""
            Out "  depois: plan.ps1 -Plan <caminho> e run.ps1 next (o executor de Task conduz a correção)"
            exit 0
        }
        # v3.53.6 (sprint 5 do garden, item 1): plano acima de 30 KB reprova no plan.ps1 e a Task vai à divisão (a mesma rota da
        # ficha grande), com os blocos do plano como base — antes ele passava com aviso e ia inteiro ao dev. Só Task ainda no
        # preparo; a que está em construção segue.
        $big = $null
        foreach ($bt in @($h.Group | Where-Object { $_.Mark -ne $E.Build -and $_.Mark -ne $E.QA })) { $bp = Get-OversizedPlan $bt; if ($bp) { $big = @{ T = $bt; P = $bp }; break } }
        if ($big) { Assert-NoPrepAgent $hIds "o preparo $(if (Test-NoStoryGroup $h.Name) { 'dos itens sem História' } else { "da História $($h.Name)" })" $h.Name; Write-SplitAction $big.T $h.Name (Get-Ficha $Root $n $big.T.Id) $big.P; exit 0 }
        # v3.67.4 (sprint 8 do garden, H-AA): o "(teste)" que o QA declarou no .scn ("# teste: SC-… — <por quê>") vai à coluna
        # Cenários do quadro e ao run-log pelo próprio next — era passo à mão da sessão, que no S8 não o deu: o next leu o quadro,
        # pediu os mesmos 8 cenários ao QA três vezes e a sessão parou o run. Get-SprintTasks já os conta como teste.
        $synced = @()
        foreach ($t in $h.Group) {
            $sIds = @($t.BacklogScenarios | Where-Object { $scnTestMap.Contains([string]$_) })
            if ($sIds.Count -and (Set-BoardTestScenarios $t.Id $sIds)) { $synced += $sIds }
        }
        $synced = @($synced | Select-Object -Unique)
        if ($synced.Count) {
            $sWhy = @($synced | ForEach-Object { $r = [string]$scnTestMap[$_].Reason; if ($r) { "${_}: $r" } else { $_ } }) -join '; '
            Add-RunLog $S $n $h.Name "cenários provados por teste, declarados pelo QA no .scn: $($synced -join ', ') → (teste) na coluna Cenários (next)" $sWhy "quality-assurance/scenarios/$($scnTestMap[$synced[0]].File)"
            Out "  cenários (teste) declarados pelo QA no .scn: $($synced -join ', ') — o next marcou a coluna Cenários e o run-log"
        }
        # v3.53.2: cenário declarado "# aguarda <T-ID>" no .scn não é pedido enquanto a Task que cria os nomes não fecha.
        $missScn = if ($hasTargets) { @($h.Group | ForEach-Object { $_.Scenarios } | Where-Object { $defined -notcontains $_ -and -not (& $waiting $_) } | Select-Object -Unique) } else { @() }
        $noPlan = @($h.Group | Where-Object { -not (Get-PlanFull $_ $S) })
        if ($missScn.Count -or $noPlan.Count) {
            # v3.67.6: antes do contador do pedido repetido de cenários e de qualquer disparo — o agente em voo ainda vai escrever.
            Assert-NoPrepAgent $hIds "o preparo $(if (Test-NoStoryGroup $h.Name) { 'dos itens sem História' } else { "da História $($h.Name)" })" $h.Name
            foreach ($t in @($h.Group | Where-Object { $_.Mark -eq $todoMk })) { $mo = Set-Mark $t.Id 'plan' 'Arquiteto · preparo (run.ps1 next)'; if ($mo) { Out "  $mo" } }
        }
        if ($missScn.Count) {
            $hLab = if (Test-NoStoryGroup $h.Name) { 'dos itens sem História' } else { "da História $($h.Name)" }   # v3.67.2
            $scnName = if (Test-NoStoryGroup $h.Name) { "S$n-itens-sem-historia" } else { $h.Name }
            $critTxt = if (Test-NoStoryGroup $h.Name) { "a partir da coluna 'Critério de pronto' de cada Task da seção '## Itens sem História' de .team-project/sprints/$n/sprint-backlog.md (não há História nem critérios de aceite)" } else { "a partir dos critérios de aceite da $($h.Name) e das fichas SC-nnn" }
            $gapPart = if (Test-NoStoryGroup $h.Name) { "S$n" } else { $h.Name }
            $raiseCmd = "impasse.ps1 raise -Type technical -Part $gapPart -Subject cenarios-$($scnName.ToLowerInvariant()) -Origin quality-assurance -Consulted none -Text `"<o que falta (id de teste, massa de dados) e de quais cenários>`""
            # v3.67.4 (sprint 8 do garden): o mesmo pedido de cenários, com a mesma lista, pela 2ª vez — o QA voltou sem escrever
            # nem declarar nenhum deles. Mandar de novo não muda a volta (no S8 a sessão disparou três vezes e parou o run);
            # o que falta é decisão de como cada cenário se prova, e ela é do Arquiteto (technical, impasse-matrix.md).
            $prepSt = Join-Path $S "handoff/prep-scn-$scnName.json"
            $prepSig = "$($h.Name)|$(@($missScn | Sort-Object) -join ',')"
            $prepN = 1
            if (Test-Path -LiteralPath $prepSt) { try { $po = Read-Text $prepSt | ConvertFrom-Json; if ([string]$po.sig -eq $prepSig) { $prepN = [int]$po.count + 1 } } catch { } }
            $null = New-Item -ItemType Directory -Force -Path (Split-Path $prepSt)
            [System.IO.File]::WriteAllText($prepSt, ([ordered]@{ sig = $prepSig; count = $prepN; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') } | ConvertTo-Json -Compress), $utf8)
            if ($prepN -ge 2) {
                Out "PRÓXIMA AÇÃO: preparo parado — o QA voltou sem escrever nem declarar $($missScn -join ', ') $hLab (o mesmo pedido pela $($prepN)ª vez) → Arquiteto"
                Say "Preparando $(Get-RunStory $h.Name): alguns testes do app não puderam ser escritos; o arquiteto decide como cada um se prova."
                Out "  não dispare o QA de novo com o mesmo pedido. A volta dele diz a causa de cada cenário; declare o impasse (dono: Arquiteto):"
                Out "  $raiseCmd"
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"/arc question — o QA não escreveu nem declarou os cenários $($missScn -join ', ') $hLab em .team-project/quality-assurance/scenarios/$scnName.scn. A causa, pela volta dele: <cole a volta do QA>. Para cada cenário, decida: (a) a Task deste sprint que cria o que falta — id de teste, ou massa de dados (o script do projeto que a carrega; a declaração em guards.json → targets.<alvo>.seeds é da sessão quando a Task fechar) —, gravado no plano dela ou na ficha (R9), e o QA declara '# aguarda <T-ID>: SC-…'; ou (b) a prova por teste, e o QA declara '# teste: SC-… — <por quê>'. Não escreva o .scn nem código. Volte em até 15 linhas, uma linha por cenário.`""
                Out "  depois: QA aplica a decisão no .scn (uma linha por cenário) e run.ps1 next; impasse.ps1 close quando o .scn estiver em dia"
                exit 0
            }
            Out "PRÓXIMA AÇÃO: preparo da construção — cenários executáveis $hLab (QA)"
            Say "Preparando $(Get-RunStory $h.Name): a qualidade está escrevendo os testes do app antes da construção."
            Out "  $(Get-AgentLine 'quality-assurance')"
            Out "  prompt: `"Escreva os cenários executáveis $($missScn -join ', ') em .team-project/quality-assurance/scenarios/$scnName.scn, na linguagem do accept.ps1 (cabeçalho do script), $critTxt. Use só os identificadores de teste do contrato; cada cenário com ao menos um assert-*. Cenário cujos identificadores nascem numa Task deste sprint: declare no .scn a linha '# aguarda <T-ID>: SC-…' em vez de escrevê-lo (o next o pede depois que ela fechar). Cenário que não se prova na tela (serviço, render, processo, gate, ação irreversível): declare no .scn a linha '# teste: SC-…, SC-… — <por quê>' (o next marca a coluna Cenários e o run-log; não basta dizer na volta). Cada cenário pedido sai em uma das três formas: scenario, '# aguarda' ou '# teste:'. Identificador de teste ou massa de dados (seed) que falta e nenhuma Task do sprint cria: 🔺 GAP — diga na volta o que falta e para quais cenários. Confira com accept.ps1 -ParseOnly; não rode o app. Volte em até 15 linhas.`""
            Out "  depois: run.ps1 next; com 🔺 GAP na volta do QA, antes: $raiseCmd"
            exit 0
        }
        # v3.53 (note.md itens 7 e 8): Task com ficha no breakdown ganha um Arquiteto próprio, que abre só a ficha, o template
        # e o plano da Task de que depende — a instância que planejava a História inteira foi 63 % dos subagentes no sprint 4
        # (cada chamada reenvia a conversa acumulada). Primeiro a Task cujas dependências já têm plano; uma por vez (R1).
        $withF = @($noPlan | ForEach-Object { $f = Get-Ficha $Root $n $_.Id; if ($f) { [pscustomobject]@{ T = $_; F = $f } } })
        # v3.53.4: plano externo — as Tasks com ficha (todas, ou as de run.tasks) vão num pacote da História, não ao Opus. A
        # ficha se confere antes, como antes do Opus: Task grande se divide e caminho que não existe se corrige (instância curta).
        $xpack = $null
        $extF = @($withF | Where-Object { Test-ExternalTask $planner $_.T.Id })
        if ($extF.Count) {
            # v3.60.0: faixa fora do arquivo também volta à correção antes do pacote, como no Arquiteto interno.
            $xbad = @($extF | Where-Object { (Test-FichaTooBig $Root $_.F) -or @(Get-FichaMissing $Root $_.F).Count -or @(Get-FichaBadRanges $Root $_.F (Get-FichaBase $S $_.T.Id)).Count }) | Select-Object -First 1
            if ($xbad) { $withF = @($xbad) }
            else {
                $xpack = Update-StoryPack $h.Name @($extF | ForEach-Object { $_.T })
                $xids = @($extF | ForEach-Object { $_.T.Id })
                $withF = @($withF | Where-Object { $xids -notcontains $_.T.Id })
                $noPlan = @($noPlan | Where-Object { $xids -notcontains $_.Id })
                Out "  external plan: $(if ($xpack.New) { "pacote $($xpack.Name) gerado ($($xpack.Tasks -join ', '); $($xpack.Kb) KB)" } else { "aguardando o retorno de $($xids -join ', ') (pacote $($xpack.Name))" }) — com o stakeholder"
            }
        }
        if ($withF.Count) {
            $ready = { param($t) @($t.Deps | Where-Object { $d = $_; $dt = @($tasks | Where-Object { $_.Id -eq $d }) | Select-Object -First 1; $dt -and $dt.Mark -ne $E.Done -and -not (Get-PlanFull $dt $S) }).Count -eq 0 }
            $pick = @($withF | Where-Object { & $ready $_.T }) | Select-Object -First 1
            if (-not $pick) { $pick = $withF[0] }
            $t = $pick.T
            # v3.53.2 (plugin-report prévio do sprint 5 do garden): o que a ficha já mostra se confere ANTES do Opus — Task
            # grande se divide (o custo do plano cresce mais rápido que ela) e caminho que não existe se corrige numa instância
            # curta (no garden, só o plan.ps1 o via, com o plano já escrito e a conversa em ~280 mil tokens).
            $bdRel = Get-FichaRel $pick.F
            if (Test-FichaTooBig $Root $pick.F) { Write-SplitAction $t $h.Name $pick.F $null; exit 0 }
            $miss = Get-FichaMissing $Root $pick.F
            # v3.60.0: faixa de linhas que passa do fim do arquivo também se corrige antes — o trecho copiado sairia vazio.
            $fBase = Get-FichaBase $S $t.Id
            $badR = if ($miss.Count) { @() } else { @(Get-FichaBadRanges $Root $pick.F $fBase) }
            if ($miss.Count -or $badR.Count) {
                Set-FichaBase $S $t.Id   # o Arquiteto corrige pelas linhas de hoje: a base da ficha passa a ser este commit
                $what = @($(if ($miss.Count) { "caminho que não existe: $($miss -join ', ')" }) + $(if ($badR.Count) { "faixa fora do arquivo: $($badR -join ', ')" }) | Where-Object { $_ }) -join '; '
                Out "PRÓXIMA AÇÃO: corrigir a ficha da $($t.Id) antes do plano — $what (Arquiteto, instância curta)"
                Say "Preparando $(Get-RunLabel $t.Id): o arquiteto está acertando a descrição antes de planejar."
                Out "  $(Get-AgentLine 'architect')"
                $fix = @($(if ($miss.Count) { "os caminhos que não existem: $($miss -join ', '). Ache a pasta certa com Glob; o que não existir sai da ficha" }) + $(if ($badR.Count) { "as faixas que passam do fim do arquivo: $($badR -join ', '). Ache o trecho certo com Grep e escreva a faixa nova como caminho:a-b" }) | Where-Object { $_ }) -join '; e '
                Out "  prompt: `"Na ficha da $($t.Id) em $bdRel, corrija $fix. Não escreva plano nem abra outros arquivos. Volte em até 3 linhas.`""
                Out "  depois: run.ps1 next"
                exit 0
            }
            # v3.75.0 (Entrega B, D-1 e D-2): Task nascida da divisão — a **Base:** diz os passos ou blocos do plano pai que ela
            # herda; o next grava o plano filho a partir do pai (New-ChildPlan) e o Arquiteto só o ajusta nas marcas <<ajustar.
            # guards.json → run.splitPlanCopy: false volta ao plano escrito do zero, com o pai como referência (antes da v3.75).
            $childRel = ''; $bref = Get-FichaBaseRef $pick.F.Body
            if ($bref -and (Get-RunSetting $Root 'splitPlanCopy') -ne $false) {
                $pPath = Join-Path $Root $bref.Plan
                $exist = @(Get-ChildItem -LiteralPath (Join-Path $S 'plan') -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match ('^' + [regex]::Escape($t.Id) + '-.*\.md$') } | Select-Object -First 1)
                $berr = $bref.Error
                if (-not $berr -and -not $exist.Count -and -not (Test-Path -LiteralPath $pPath -PathType Leaf)) { $berr = "a **Base:** aponta ``$($bref.Plan)``, que não existe" }
                $child = $null
                if (-not $berr -and -not $exist.Count) { $child = New-ChildPlan (Read-Text $pPath) $bref $t.Id $t.Title $bref.Plan; if ($child.Error) { $berr = $child.Error } }
                if ($berr) {
                    Out "PRÓXIMA AÇÃO: corrigir a linha **Base:** da ficha da $($t.Id) antes do plano — $berr (Arquiteto, instância curta)"
                    Say "Preparando $(Get-RunLabel $t.Id): o arquiteto está acertando a descrição antes de planejar."
                    Out "  $(Get-AgentLine 'architect')"
                    Out "  prompt: `"Na ficha da $($t.Id) em $bdRel, a linha **Base:** está fora da forma: $berr. Reescreva-a como **Base:** ``<plano pai>`` — passos 1, 2, 3, 5 (ou blocos 1-2), com os números de passo (ou bloco) da §4 do plano pai que esta Task herda (Grep '^#{3,4} (Passo|Bloco)' no plano pai). Não escreva plano nem abra outros arquivos. Volte em até 3 linhas.`""
                    Out "  depois: run.ps1 next"
                    exit 0
                }
                if ($exist.Count) { $childRel = ".team-project/sprints/$n/plan/$($exist[0].Name)" }
                else {
                    $cName = "$($t.Id)-$(ConvertTo-Slug ([string]$t.Title)).md"
                    New-Item -ItemType Directory -Force (Join-Path $S 'plan') | Out-Null
                    [System.IO.File]::WriteAllText((Join-Path $S "plan/$cName"), $child.Text, $utf8)
                    $childRel = ".team-project/sprints/$n/plan/$cName"
                    Out "  plano filho: $childRel gravado de $($bref.Plan) ($($bref.Kind) $($bref.Nums -join ', ')) — o Arquiteto ajusta (v3.75.0)"
                }
            }
            # v3.76.0 (plano-lote-de-planos.md, Entrega A): a semente passou nas conferências da ficha e não é plano filho — o
            # next junta a ela as fichas que leem o mesmo código (Get-PlanGroup), enquanto o contexto estimado couber. Ficam fora
            # do grupo, como antes, a Task a dividir, a com **Base:** e a com ficha a corrigir (quando for a semente, é corrigida
            # aqui em cima). Grupo de 1 segue abaixo, igual a antes; guards.json → run.planGroup.max: 1 desliga.
            $pgLim = Get-PlanGroupLimits $Root
            if (-not $childRel -and $pgLim.Max -gt 1 -and $withF.Count -gt 1) {
                $pgC = @($withF | Where-Object { $_.T.Id -eq $t.Id -or (-not (Test-FichaTooBig $Root $_.F) -and -not (Get-FichaBaseRef $_.F.Body) -and -not @(Get-FichaMissing $Root $_.F).Count) })
                $pgPend = @{}
                foreach ($c in $pgC) { $pgPend[$c.T.Id] = @($c.T.Deps | Where-Object { $d = $_; $dt = @($tasks | Where-Object { $_.Id -eq $d }) | Select-Object -First 1; $dt -and $dt.Mark -ne $E.Done -and -not (Get-PlanFull $dt $S) }) }
                $pg = $null
                for ($pgTry = 0; $pgTry -lt 5; $pgTry++) {
                    $pg = Get-PlanGroup $Root $pgC $t.Id $pgPend $pgLim
                    # faixa fora do arquivo: a Task sai do grupo e é corrigida quando for a semente
                    $pgBad = @($pg.Members | Where-Object { $_ -ne $t.Id } | Where-Object { $id = $_; $mf = @($pgC | Where-Object { $_.T.Id -eq $id })[0].F; @(Get-FichaBadRanges $Root $mf (Get-FichaBase $S $id)).Count })
                    if (-not $pgBad.Count) { break }
                    $pgC = @($pgC | Where-Object { $pgBad -notcontains $_.T.Id })
                }
                if ($pg -and @($pg.Members).Count -ge 2) {
                    $pgM = @($pg.Members | ForEach-Object { $id = $_; @($pgC | Where-Object { $_.T.Id -eq $id })[0] })
                    Write-PlanGroupAction $pgM $pg $h.Name $pgLim @($noPlan | Where-Object { $pg.Members -notcontains $_.Id } | ForEach-Object { $_.Id })
                    exit 0
                }
            }
            $dir = Join-Path $S 'handoff'; New-Item -ItemType Directory -Force $dir | Out-Null
            $depPlans = @($t.Deps | ForEach-Object { $d = $_; $dt = @($tasks | Where-Object { $_.Id -eq $d }) | Select-Object -First 1; if ($dt -and (Get-PlanFull $dt $S)) { ".team-project/sprints/$n/$($dt.Plan)" } })
            # v3.53.2: o resumo do plano da dependência vai no recorte; o plano inteiro só se abre no trecho que faltar.
            $depSum = @($depPlans | ForEach-Object { "## Plano da dependência — resumo de ``$_```n`n" + (Get-PlanSummary (Join-Path $Root $_)) })
            $card = "# Ficha da $($t.Id) — recorte de ``$bdRel```n`n> Gerado pelo ``run.ps1 next`` para o Arquiteto do plano (v3.53). A fonte é o breakdown: não edite aqui.`n`n" + $(if ($pick.F.Common) { $pick.F.Common + "`n`n" } else { '' }) + $pick.F.Body + "`n" + $(if ($depSum.Count) { "`n" + ($depSum -join "`n`n") + "`n" } else { '' }) + (Get-DecisionsDigest $Root $n) + (Get-KnowledgeDigest $Root) + (Get-StackPitfallDigest $Root $n $t.Id)   # v3.56.0 (B, C)
            # v3.60.0: os trechos que a ficha aponta e o guia de escrita vão no recorte — o Arquiteto lê um arquivo e escreve.
            $guide = Get-PlanGuide
            # v3.69.1 (B1): as medidas dos arquivos da ficha contra o limite e a régua, e a pasta de cada módulo do 03.
            $qmDig = ''; try { $qmDig = Get-QmFichaDigest $Root $pick.F } catch { $qmDig = "`n## Medidas — régua de qualidade (v3.69.1)`n`n(não medidas: $($_.Exception.Message))`n" }
            $card += (Get-FichaExcerpts $Root $pick.F $fBase) + $qmDig + $guide
            [System.IO.File]::WriteAllText((Join-Path $dir "$($t.Id)-ficha.md"), $card, $utf8)
            $depTxt = if ($depPlans.Count) { '. O resumo do plano da dependência (' + ($depPlans -join ', ') + ': arquivos, nomes, passos) está no fim da ficha: abra esse plano só no trecho que faltar, com offset e limit' } else { '' }
            $rest = @($noPlan | Where-Object { $_.Id -ne $t.Id } | ForEach-Object { $_.Id })
            # v3.53.6 (item 1): Task que nasceu da divisão de um plano grande — a ficha aponta o plano de origem em **Base:**.
            $bm0 = [regex]::Match($pick.F.Body, '\*\*Base:\*\*\s*`([^`]+)`')
            if ($bm0.Success -and -not $childRel) { $depTxt += ". A ficha tem **Base:** ``$($bm0.Groups[1].Value)`` — o plano da Task dividida: reaproveite os blocos e passos que ela cita (abra só esse trecho, com offset e limit); o que muda é o recorte, não as decisões" }
            Out "PRÓXIMA AÇÃO: preparo da construção — plano da $($t.Id) ($(if (Test-NoStoryGroup $h.Name) { 'item sem História' } else { "História $($h.Name)" })) pela ficha, um Arquiteto por Task (regra 25)"
            Say "Planejando $(Get-RunLabel $t.Id): o arquiteto está escrevendo o passo a passo da construção."
            Out "  $(Get-AgentLine 'architect')"
            # v3.60.0: com o guia e os trechos no recorte, a abertura é a ficha e o context.md numa chamada, e o que faltar vem
            # numa chamada só — a exploração era 84 % do custo do plano no garden (S6). Sem guia (template fora da forma), como antes.
            $openTxt = if ($guide) { "Abra a ficha .team-project/sprints/$n/handoff/$($t.Id)-ficha.md e o .team-project/architect/context.md, os dois na mesma chamada$depTxt. A ficha já traz os trechos do código e das fontes que ela aponta, com o número das linhas, e o guia de escrita do plano (o esqueleto e a primeira frase de cada regra): escreva a partir dela, sem abrir o template inteiro nem reler os arquivos copiados — uma regra inteira, só pela linha que o guia dá. Se faltar algo, peça tudo numa chamada só (leituras em paralelo, com offset e limit) e registre cada arquivo na linha **Li além da ficha:** do cabeçalho" } else { "Abra só a ficha .team-project/sprints/$n/handoff/$($t.Id)-ficha.md, o template `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/implementation-plan.md e o .team-project/architect/context.md$depTxt. Do código e das fontes, leia o trecho que a ficha aponta (caminho:linha e §), não o arquivo inteiro. Ler além dela vale: cada arquivo vai na linha **Li além da ficha:** do cabeçalho" }
            if ($childRel) {
                Out "  prompt: `"Ajuste o Plano de Implementação da $($t.Id) — $($t.Title) em ${childRel}: ele foi gerado do plano da Task dividida ($($bref.Plan)), com os $($bref.Kind) $($bref.Nums -join ', ') que esta Task herda. Em cada marca <<ajustar, tire o que é só da outra Task e acerte o cabeçalho (Arquivos tocados, Cenários, Estimativa); depois apague a marca. Não reescreva o que segue valendo: as decisões do plano pai já estão tomadas. A ficha .team-project/sprints/$n/handoff/$($t.Id)-ficha.md traz o recorte desta Task; abra-a só se precisar$depTxt. Rode plan.ps1 -Plan $childRel e corrija pelo que ele imprime (a regra 40 reprova enquanto houver <<ajustar). A sessão atualiza a coluna Plano do quadro. Volte em até 10 linhas.`""
                Out "  depois: plan.ps1 -Plan $childRel (exit 1 volta à mesma instância se ela respondeu há menos de 5 min; senão instância nova) e run.ps1 next$(if ($rest.Count) { " — faltam $($rest -join ', ')" })"
                exit 0
            }
            Out "  prompt: `"Escreva o Plano de Implementação da $($t.Id) — $($t.Title) em .team-project/sprints/$n/plan/$($t.Id)-<slug>.md, no template enxuto. $openTxt. O plano fica como sair: não o corte por tamanho (regra 22) — acima de $($script:PlanMaxKb) KB o plan.ps1 reprova e a Task se divide; aí volte dizendo 'tamanho', sem corrigir. Use os nomes comuns da ficha literalmente. Não abra o plan.ps1 nem plano de outro sprint: rode plan.ps1 e corrija pelo que ele imprime. A sessão atualiza a coluna Plano do quadro. Volte em até 15 linhas.`""
            Out "  depois: plan.ps1 -Plan <caminho> (exit 1 volta à mesma instância se ela respondeu há menos de 5 min; senão instância nova) e run.ps1 next$(if ($rest.Count) { " — faltam $($rest -join ', ')" })"
            exit 0
        }
        # v3.67.11 (garden S8): a Task sem ficha não cai calada no plano por História. No S8 a quebra da Planning veio sem
        # nenhuma "### Ficha" — o pedido da sessão não citou o modelo, e os itens sem História diziam "fichas de S7 mantidas",
        # referência que o Get-Ficha não segue (lê só o S<n>.md). Os 12 itens foram planejados numa instância (126 chamadas,
        # contexto até 463 mil, US$ 19,56) e a H-AA noutra (US$ 18,76), contra ~US$ 1,3 por plano pela ficha no S7. Primeiro o
        # Arquiteto escreve as fichas que faltam, numa instância curta e sem plano; o next seguinte segue pela ficha, um
        # Arquiteto por Task. Se ele voltar sem elas (o mesmo pedido pela 2ª vez), segue o plano por História, com o run-log.
        if ($noPlan.Count) {
            $fGrp = if (Test-NoStoryGroup $h.Name) { 'dos itens sem História' } else { "da História $($h.Name)" }
            $fKey = if (Test-NoStoryGroup $h.Name) { "S$n-itens-sem-historia" } else { $h.Name }
            $fIds = @($noPlan | ForEach-Object { [string]$_.Id })
            $fSt = Join-Path $S "handoff/prep-ficha-$fKey.json"
            $fSig = "$($h.Name)|$(@($fIds | Sort-Object) -join ',')"
            $fN = 1
            if (Test-Path -LiteralPath $fSt) { try { $fo = Read-Text $fSt | ConvertFrom-Json; if ([string]$fo.sig -eq $fSig) { $fN = [int]$fo.count + 1 } elseif ([int]$fo.count -ge 2) {
                # v3.76.0: o grupo anterior desta mesma lista já planejou parte dela — o resto segue em grupo, sem pedir as fichas de novo
                $was = @(([string]$fo.sig -split '\|', 2)[-1] -split ','); if (-not @($fIds | Where-Object { $was -notcontains $_ }).Count) { $fN = 2; $fSig = [string]$fo.sig } } } catch { } }
            if ($fN -le 2) {
                $null = New-Item -ItemType Directory -Force -Path (Split-Path $fSt)
                [System.IO.File]::WriteAllText($fSt, ([ordered]@{ sig = $fSig; count = $fN; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') } | ConvertTo-Json -Compress), $utf8)
            }
            $bdRel = ".team-project/architect/breakdown/S$n.md"
            $fSec = if (Test-NoStoryGroup $h.Name) { "'## Itens sem História'" } else { "da $($h.Name) ('## $($h.Name) …')" }
            if ($fN -eq 1) {
                Out "PRÓXIMA AÇÃO: preparo da construção — fichas que faltam no breakdown antes dos planos $fGrp ($($fIds -join ', ')): Arquiteto, instância curta, sem plano"
                Say "Preparando $(Get-RunStory $h.Name): o arquiteto está anotando o que cada tarefa precisa ler, para planejar uma de cada vez."
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"Em $bdRel, na seção $fSec (crie o arquivo ou a seção se faltar), escreva a '### Decisões comuns' do grupo se faltar e uma '### Ficha <T-ID> — <título>' para cada uma de $($fIds -join ', '), no modelo `${CLAUDE_PLUGIN_ROOT}/roles/architect/templates/breakdown.md (Regras da ficha 1 a 10): **Código a ler:** com a faixa do código de hoje (caminho:a-b) e o porquê, **Fontes:** com a seção, **Nomes comuns:**, **Arquivos previstos:** (acima de 6, diga na volta) e **Comandos implicados:**. Ficha ou plano de sprint anterior: copie para cá o que ainda vale e confira caminhos e faixas no código de hoje — referência a outro arquivo não vale, o run lê só esta seção. Não escreva plano nem código. Volte em até 5 linhas.`""
                Out "  depois: run.ps1 next — com as fichas, um Arquiteto por Task (regra 25)"
                exit 0
            }
            if ($fN -eq 2) { Add-RunLog $S $n $h.Name "preparo sem ficha: o Arquiteto voltou sem escrever as fichas de $($fIds -join ', ') → planos $fGrp em grupos do Arquiteto (regra 25)" 'o pedido das fichas pela 2ª vez não muda a volta; o plano por História é o caminho de antes da v3.53' $bdRel }
            # v3.76.0 (garden S9: 104 Tasks numa instância, cortada pelo limite de 5 h): sem ficha, o grupo tem o teto da mesma
            # conta de contexto, com a leitura média de uma ficha por Task; o next seguinte pede o grupo do resto.
            $ncAll = @($noPlan); $noPlan = @($ncAll | Select-Object -First (Get-PlanGroupNoFichaSize (Get-PlanGroupLimits $Root)))
            $ncRest = @($ncAll | Select-Object -Skip $noPlan.Count | ForEach-Object { $_.Id })
            Out "PRÓXIMA AÇÃO: preparo da construção — planos $fGrp numa instância do Arquiteto (regra 25)$(if ($ncRest.Count) { ": $($noPlan.Count) de $($ncAll.Count), pelo teto do grupo" })"
            Say "Planejando $(Get-RunStory $h.Name): o arquiteto está escrevendo o passo a passo da construção."
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"Escreva os Planos de Implementação de $(($noPlan | ForEach-Object { $_.Id }) -join ', ') (História $($h.Name)) em .team-project/sprints/$n/plan/<T-ID>-<slug>.md, no template enxuto (regras 22 a 25: cite em vez de copiar, sem cortar por tamanho, **Cenários:** com os da Task, **Risco:**, **Layout novo:**). Leia o SDD, os standards citados e o código uma vez para todas. Rode plan.ps1 em cada plano e corrija até passar — menos o 'tamanho' (acima de $($script:PlanMaxKb) KB): esse plano fica como está e a Task se divide no run.ps1 next; atualize a coluna Plano do quadro pela sessão. Volte em até 15 linhas.`""
            Out "  depois: para cada plano, plan.ps1 -Plan <caminho> (exit 1 volta à mesma instância se ela respondeu há menos de 5 min; senão instância nova) e run.ps1 next$(if ($ncRest.Count) { " — o next pede o grupo seguinte: faltam $($ncRest -join ', ')" })"
            exit 0
        }
        # v3.53.4: só falta o retorno do plano externo — a Task em construção segue; sem ela, o run espera o stakeholder.
        if ($xpack) { if ($cur) { break }; Write-ExternalWait }
        # v3.53.3: História preparada com Task a construir — constrói antes de preparar a próxima.
        $prepared += $h.Name
        if (@($h.Group | Where-Object { @(& $blockers $_).Count -eq 0 }).Count) { break }
    }
    # 2 · construção: Task em construção primeiro (retomada), depois a primeira elegível com as dependências fechadas — só
    # de História já preparada (v3.53.3: as outras ainda não têm plano nem .scn).
    $next = if ($cur) { $cur } else { @($open | Where-Object { $prepared -contains $_.Story -and $gapWait -notcontains $_.Id -and @(& $blockers $_).Count -eq 0 }) | Select-Object -First 1 }
    if ($gapWait.Count -and $next) { Out "  external plan: aguardando a decisão do 🔺 GAP de $($gapWait -join ', ') — com o stakeholder (pack/out/); a Task não se constrói até ela voltar" }
    # v3.52.2 (note.md item 4, C3): a construção é do executor de Task (team:task-runner), um por Task — ele roda start, dispara
    # o dev, roda done, leva o GAP ao Arquiteto e volta em UMA linha. A sessão não acumula o contexto da Task.
    if ($next) {
        # v3.80.0 (ajuste 4, D5): a Task nova só abre sem 2 ou mais 🔴 da mesma causa; a que já está em construção segue.
        if (-not $cur) { $scx = Invoke-SameCauseStop; if ($null -ne $scx) { exit $scx } }
        # v3.81.0 (I5, D-4): o 🔴 que segura outra Task leva ao degrau 1 antes de abrir Task nova.
        if (-not $cur) { $hbx = Invoke-HoldingBlockStop; if ($null -ne $hbx) { exit $hbx } }
        # v3.53.1 (plugin-report do sprint 4 do garden, item 3): executor ou dev desta Task ainda vivo — de outra sessão aberta
        # no mesmo projeto, ou desta, antes do aviso de volta. Redisparar punha dois devs no mesmo emulador.
        # v3.63.0 (Q-S6d do piloto, 17/11): o registro sem sinal de vida da Task sai do .active-agents com uma linha — antes o next
        # o ignorava calado, o "## Agora" o mostrava "trabalhando" e alguém renomeou o arquivo à mão. Só sem comando da Task vivo.
        if (Test-StaleSweep $next.Id) { foreach ($sa in @(Remove-StaleAgents $Root $next.Id)) { $sm0 = "registro ignorado: $(([string]$sa.type) -replace '^.*:', '') $([string]$sa.agent_id) sem ação desde $(try { ([datetime]::Parse([string]$(if ($sa.at) { $sa.at } else { $sa.desde }))).ToString('HH:mm') } catch { '?' }) ($([int]((Get-AgentIdleHours $sa) * 60)) min) — saiu do .active-agents (foi para o .interrupted)"; Out "  $sm0"; Add-RunLog $S $n $next.Id $sm0 'sem sinal de vida há 20 min ou mais e sem comando da Task vivo' '.team-project/.interrupted' } }
        $liveA = @(Select-LiveAgents @(Get-LiveAgents $Root $next.Id | Where-Object { ([string]$_.type -replace '^.*:', '') -in 'task-runner', 'developer' }) $next.Id)
        if ($liveA.Count) {
            $a = @($liveA | Sort-Object { [string]$_.at } -Descending)[0]
            $agTxt = "$(([string]$a.type) -replace '^.*:', '') vivo (última ação $(if ($a.last) { $a.last } else { 'disparado' }) há $([int]((Get-AgentIdleHours $a) * 60)) min$(if ($a.host_pid) { ", processo $($a.host_pid)" }))"
            # v3.58.3: o agente está vivo, mas o comando que ele espera parou — o mesmo POSSÍVEL TRAVAMENTO que o watcher acusa.
            $wA = Get-TaskWait $Root $next.Id
            if ($wA -and $wA.Pulse.Stalled -and -not ($wA.PSObject.Properties['NoProgress'] -and $wA.NoProgress)) { exit (Write-StallAction $next $S $n $wA) }
            Out "PRÓXIMA AÇÃO: esperar — a $($next.Id) já tem $agTxt. Não dispare outro executor nem dev: seriam duas instâncias no mesmo alvo. Dispare o watcher (abaixo) e encerre o turno; o aviso de volta do agente ou o do watcher reabre a sessão (se o agente é de outra sessão, a volta dele chega lá). Sem sinal de vida por 20 min, ou com a interrupção na transcrição dele, o registro deixa de valer e o next segue."
            Say "$(Get-RunLabel $next.Id) continua em construção; o time está trabalhando nela."
            # v3.53.5: o comando que o agente espera, com o sinal de vida (CPU, arquivo, POSSÍVEL TRAVAMENTO).
            if ($wA) { Out "  espera: $($wA.Text)"; if ($wA.PSObject.Properties['NoProgress'] -and $wA.NoProgress) { Set-AskRoute $Root 'sem-avanco' $next.Id $wA.NoProgress; Out "  SEM AVANÇO: $($wA.NoProgress). O accept não vai passar assim: leve ao stakeholder (formulário) — encerrar o accept (ele decide) e preparar o estado de partida (targets.android.baseline), ou seguir esperando. O cenário é da QA (/qa), sem formulário (v3.68.2)." } }
            Out (Get-WatcherLine "$(([string]$a.type) -replace '^.*:', '') $([string]$a.agent_id)")
            Set-NextVerdict $Root 'esperar' $next.Id "agente: $agTxt"
            exit 3
        }
        # v3.53.3: sem agente no registro, mas com verify/accept da Task vivo — o dev esperava o comando quando o registro saiu.
        # v3.53.5: também o reparo do alvo; a linha traz o sinal de vida e, parado, a saída (não esperar às cegas).
        $wN = Get-TaskWait $Root $next.Id
        # v3.62.2: verify em processo próprio sem agente nenhum — ele não acorda ninguém: o executor (e o dev novo dele) segue, e
        # o MESMO verify do dev reencontra a rodada (o start avisa). Esperar aqui parava o run até alguém digitar.
        if ($wN -and $wN.PSObject.Properties['Detached'] -and $wN.Detached -and -not $wN.Pulse.Stalled) { Out "  verify: $($wN.Text) — segue em processo próprio sem dev acompanhando; o executor dispara o dev, que a reencontra pelo mesmo comando"; $wN = $null }
        if ($wN) {
            $noProgN = $wN.PSObject.Properties['NoProgress'] -and $wN.NoProgress
            if ($wN.Pulse.Stalled -and -not $noProgN) { exit (Write-StallAction $next $S $n $wN) }
            Out "PRÓXIMA AÇÃO: esperar — a $($next.Id) ainda tem $($wN.Text) rodando (um dev esperava por ele). Não dispare executor nem dev: seriam dois na mesma Task e no mesmo alvo. Nenhum agente acompanha este comando: dispare o watcher (abaixo) e encerre o turno; rode run.ps1 next quando o aviso dele chegar."
            Say "$(Get-RunLabel $next.Id): esperando os testes ou a compilação terminarem."
            if ($noProgN) { Set-AskRoute $Root 'sem-avanco' $next.Id $wN.NoProgress; Out "  SEM AVANÇO: $($wN.NoProgress). O accept não vai passar assim: leve ao stakeholder (formulário) — encerrar o accept (ele decide) e preparar o estado de partida (targets.android.baseline), ou seguir esperando. O cenário é da QA (/qa), sem formulário (v3.68.2)." }
            Out (Get-WatcherLine)
            Set-NextVerdict $Root 'esperar' $next.Id "comando: $($wN.Text)"
            exit 3
        }
        # v3.81.0 (I1): a mesma conferência do run.ps1 start, antes do executor — o next só dispara o que o start aceita.
        $sgx = Invoke-StartGate $next; if ($null -ne $sgx) { exit $sgx }
        # v3.55.0 (F2): a parada única dos comandos dos planos da História, antes do primeiro dev. Dispara a sessão, não o executor.
        $csN = Get-CommandStop $next $tasks $S
        if ($csN.DeniedForT.Count) {
            Out "PRÓXIMA AÇÃO: a $($next.Id) declara comando negado pelo stakeholder ($($csN.DeniedForT -join '; ')) — Arquiteto em instância curta (/arc question) troca o comando no plano (### Comandos da Task), plan.ps1 reconfere e run.ps1 next de novo. Não dispare executor nem dev."
            Say "$(Get-RunLabel $next.Id) usava um comando que você não autorizou; o arquiteto vai ajustar o plano para seguir sem ele."
            exit 3
        }
        if ($csN.Pending.Count) {
            Set-AskRoute $Root 'comandos' $next.Id "comandos dos planos de $($next.Story) que a G14 não libera"
            Out "PRÓXIMA AÇÃO: formulário de comandos (uma vez) antes de construir $($next.Id) — não dispare executor nem dev."
            Say "Antes de construir $(Get-RunStory $next.Story), preciso da sua autorização para alguns comandos de compilação e teste. Vou perguntar uma vez só."
            Out (Format-CommandStop $csN $next)
            Out "  ao voltar: run.ps1 next"
            exit 3
        }
        $dv = Join-Path $S "delivery/$($next.Id).md"
        $rdN = Join-Path $S "handoff/$($next.Id)-replanned.md"
        # v3.64.4: plano emendado depois do último relatório — o relatório é de antes da emenda; começar pelo done mediria o código velho.
        $replannedN = (Test-Path -LiteralPath $rdN) -and (-not (Test-Path -LiteralPath $dv) -or (Get-Item -LiteralPath $dv).LastWriteTime -le (Get-Item -LiteralPath $rdN).LastWriteTime)
        $resume = if ($replannedN) { " O plano foi emendado com a decisão do stakeholder depois do último relatório (.team-project/sprints/$n/handoff/$($next.Id)-replanned.md): comece por run.ps1 start — o dev em instância nova aplica a emenda pelo cartão. Não comece por run.ps1 done: o relatório que existe é de antes da emenda." } elseif ($cur -and (Test-Path -LiteralPath $dv)) { " A Task já está em $($next.Mark) com relatório em .team-project/sprints/$n/delivery/$($next.Id).md: se o dev voltou com a entrega, comece por run.ps1 done; se caiu no meio, run.ps1 start retoma pelo cartão." } else { '' }
        # v3.69.4 (garden S8, T-111, S8-I43): a Task elegível é a MESMA da decisão do stakeholder ainda sem resposta — a fila não
        # andou. Antes a rota saía como "superado: a fila andou", o executor voltava à mesma Task e recusava ("já decidido").
        # Vale para a rota pronta (sem espera) das decisões sobre construir a Task, gravada há menos de 24 h.
        $arSame = Get-AskRoute $Root
        $arAge = 999.0; if ($arSame) { try { $arAge = ((Get-Date) - [datetime]::ParseExact([string]$arSame.at, 'yyyy-MM-dd HH:mm:ss', $null)).TotalHours } catch { } }
        if ($arSame -and [string]$arSame.task -eq $next.Id -and $arAge -lt 24 -and -not ($arSame.PSObject.Properties['ready'] -and $arSame.ready -eq $false) -and [string]$arSame.rota -in @('ambiente', 'ambiente-repetido', 'configuracao-do-alvo', 'estado-de-partida', 'vaivem-alvo', 'gap-produto')) {
            Out "PRÓXIMA AÇÃO: formulário ao stakeholder antes de construir $($next.Id) — a decisão sobre ela segue sem resposta (rota $([string]$arSame.rota) desde $([string]$arSame.at): $([string]$arSame.motivo)). Não dispare executor nem dev: ele voltaria ao mesmo ponto."
            $czSame = switch ([string]$arSame.rota) { 'configuracao-do-alvo' { 'target-configuration' } 'estado-de-partida' { 'starting-state' } 'gap-produto' { 'requirement' } default { 'environment' } }
            Out "  1. $plugin/mark.ps1 -Task $($next.Id) -To blocked -Reason `"$([string]$arSame.rota): decisão do stakeholder pendente`" -Cause $czSame (a fila segue sem ela)"
            Out "  2. $(Get-AskFormLine $Root)"
            Out "  3. respondido: run.ps1 start -Task $($next.Id) (apaga a rota) ou mark.ps1 -Task $($next.Id) -To build -Reopen resume"
            Say "$(Get-RunLabel $next.Id) está parada esperando uma decisão sua; vou perguntar antes de tentar de novo."
            Set-NextVerdict $Root ''   # formulário, não agente: o "agir" de um next anterior (disparar o executor) não vale mais
            exit 3
        }
        Set-AskRoute $Root '' -Because 'a fila andou (uma Task ficou elegível)'   # v3.58.3 (G24): a fila anda — nenhuma decisão do stakeholder pendente nesta rodada
        Out "PRÓXIMA AÇÃO: construir $($next.Id) — $($next.Title) (executor de Task)"
        Say "Construindo $(Get-RunLabel $next.Id)."
        # v3.65.10 (item B): o alvo android sem APK local a instalar e conferir é dito, não calado.
        # v3.65.11: com uma pasta só de APKs no disco, a declaração se infere — a sessão a grava antes do disparo, sem formulário.
        if ($next.Scenarios.Count) {
            $adn = Get-ApkDeclarationNote $Root
            if ($adn) {
                $inf = Get-ApkCandidateText $Root
                if ($inf) { Out "  antes do disparo (sem formulário; v3.65.11): a sessão grava em .team-project/guards.json, dentro de targets.android, as chaves do $inf e diz ao stakeholder em uma linha o que gravou e como desfazer — sem elas o accept prova o app que estiver no aparelho" }
                else { Out "  atenção (guards.json, do stakeholder): $adn" }
            }
        }
        Out "  $(Get-AgentLine 'task-runner')"
        Out "  prompt: `"Conduza a $($next.Id) até fechar ou parar, pelo ciclo do agents/task-runner.md: run.ps1 start -Task $($next.Id), dev, run.ps1 done -Task $($next.Id) -Result ok|gap|env|teto (gap: Arquiteto e start de novo; teto: start de novo).$resume Volte em UMA linha.`""
        Out "  ao voltar: run.ps1 next"
        exit 0
    }
    if ($gapWait.Count -or @(Get-ExternalPending).Count) { Write-ExternalWait }
    if ($open.Count) {
        # v3.81.0 (I5): sem Task elegível, o 🔴 que segura as outras vai ao degrau 1 pelo nome, antes da rota genérica.
        $hbx = Invoke-HoldingBlockStop; if ($null -ne $hbx) { exit $hbx }
        Out "PRÓXIMA AÇÃO: nenhuma Task elegível — $(($open | ForEach-Object { "$($_.Id) espera $((& $blockers $_) -join ',')" }) -join '; '). Bloqueio sobe pelo degrau 1 (R22)."
        Say 'Nada pode avançar agora: o que falta depende de partes que estão paradas. O dono do produto e o arquiteto vão tentar destravar; se não conseguirem, trago a decisão para você.'
        # v3.58.3 (G24): fila esgotada — o formulário de bloqueio passa a caber, DEPOIS do par PO + Arquiteto (R25 c).
        Set-AskRoute $Root 'bloqueio' (($open | ForEach-Object { [string]$_.Id }) -join ',') 'nenhuma Task elegível; formulário só com o degrau 1 (PO + Arquiteto) sem solução' -WaitsFor 'ladder'   # v3.68.2 (F4): a rota espera o impasse.ps1 ladder
        # v3.57.0 (item 6): diz por que — ciclo de espera (a Task espera a que a espera) e espera por Task que não está no quadro
        # (a mãe dividida em A/B, que nunca fecha) — em vez de deixar o Arquiteto descobrir relendo o .scn e os planos.
        Out "  sem solução no degrau 1: $plugin/impasse.ps1 ladder -Summary `"<o que o par concluiu>`" — só então o formulário (a G24 recusa antes, v3.68.2)"
        $edgesW = @{}; foreach ($ot in $open) { $edgesW[[string]$ot.Id] = @(& $blockers $ot) }
        $cycW = @(Find-WaitCycle $edgesW)
        if ($cycW.Count) { Out "  CICLO de espera: $($cycW -join ' → ') — nenhuma delas pode começar. Quem desfaz é o par PO + Arquiteto: o '# aguarda' do .scn aponta para a Task que CRIA os nomes de teste (não para uma que também espera), ou a dependência sai do plano." }
        $openIds = @($open | ForEach-Object { [string]$_.Id })
        $ghostW = @($edgesW.Values | ForEach-Object { $_ } | Select-Object -Unique | Where-Object { $openIds -notcontains $_ -and $done -notcontains $_ })
        if ($ghostW.Count) { Out "  espera por Task fora do quadro: $($ghostW -join ', ') não está em aberto nem fechada — Task-mãe dividida em A/B? O '# aguarda' deve apontar para a parte que cria os nomes de teste." }
        exit 3
    }

    # 3 · validação do sprint — o portão do QA por marcos (v3.63.0, gate.ps1): mede só o que venceu, ambiente não vira
    # veredito, a causa de cada achado decide o dono e a prova de cada rodada fica em sprints/<n>/proof/.
    # v3.82.0: o texto das novidades da versão entra antes da medição — o pacote que o QA prova é o que sai.
    $rn = Get-ReleaseNotesStep $Root $S ([string]$n); foreach ($rl in $rn.Lines) { Out $rl }
    if ($rn.Ask) {
        Out "PRÓXIMA AÇÃO: novidades da versão $($rn.Row.Version) — $($rn.Notes) não ganhou texto nesta branch; o PO escreve antes do portão"
        Say 'A construção terminou. Falta escrever, para quem usa o app, o que mudou nesta versão; depois vem a conferência final.'
        Out "  $(Get-AgentLine 'product-owner')"
        Out "  prompt: `"Escreva em $($rn.Notes) as novidades da versão $($rn.Row.Version), para quem usa o produto: o que passou a dar para fazer, o que mudou de lugar e o que foi corrigido, nas palavras da tela, sem termo técnico nem ID. Fontes: as Histórias e as Tasks de .team-project/sprints/$n/sprint-backlog.md, as correções fechadas e o que outra versão entregou sem contar (.team-project/releases.md, Nota). Mexa só no texto das novidades, no formato que o arquivo já tem. Não faça commit (o next faz). Volte em UMA linha.`""
        Out "  nada muda para quem usa: package.ps1 open -Id $n -NoNotes `"<motivo do PO>`""
        Out '  depois: run.ps1 next'
        exit 0
    }
    Invoke-GateStep
    # 5 · consolidação dos documentos vivos (A5) e 6 · Review.
    $cons = Join-Path $S 'docs-consolidation.md'
    # v3.67.0: a Task do SDD de cada História de evolução vai na consolidação — a análise (o que muda no 00/01/02/06) e o
    # Delta técnico (03/04/05) como fontes, e cada linha citando o ID da Task, que é por onde o run a fecha.
    $sddOpen = @($sddTasks | Where-Object { $_.Mark -ne $E.Done })
    $sddSrc = @(foreach ($st in $sddOpen) {
        $an = Get-StoryAnalysis $Root $S $st.Story
        $rel = { param($p) $q = ([string]$p) -replace '\\', '/'; $ix = $q.IndexOf('.team-project/'); if ($ix -ge 0) { $q.Substring($ix) } else { $q } }
        $parts = @("$($st.Id) (História $($st.Story)")
        if ($an -and $an.Path) { $parts += "análise $(& $rel $an.Path)" }
        if ($an -and $an.Delta) { $parts += "Delta técnico $(& $rel $an.Delta)" }
        ($parts -join ' · ') + ')'
    })
    $sddTxt = if ($sddSrc.Count) { " Tasks do SDD (Trilha sdd) deste sprint, que esta consolidação executa: $($sddSrc -join '; '). Para cada uma: aplique o Delta técnico em 03/04/05 (tabela 'Aplicado pelo Arquiteto') e peça ao PO o 'O que muda no SDD' da análise, o requisito proposto no 01-requirements, a versão no 06-changelog e o índice do SDD ('Pedidos aos donos', dono PO) — a coluna 'Task / decisão' (ou 'Origem') de cada linha cita o ID da Task do SDD." } else { '' }
    if (-not (Test-Path -LiteralPath $cons) -or (Read-Text $cons) -notmatch '(?m)^\*\*Estado:\*\*\s*feita') {
        Out "PRÓXIMA AÇÃO: consolidação dos documentos vivos (R12) — Arquiteto, uma vez no sprint (A5)"
        Say 'A revisão final passou. Atualizando a documentação com o que foi entregue.'
        Out "  $(Get-AgentLine 'architect')"
        Out "  prompt: `"Consolide os documentos vivos do sprint ${n}: leia as seções 'Documentos vivos (R12)' de .team-project/sprints/$n/delivery/*.md, atualize o SDD técnico e os ADRs que são seus e peça ao dono o que não é seu. Registre em .team-project/sprints/$n/docs-consolidation.md no modelo roles/architect/templates/docs-consolidation.md do plugin: **Estado:** feita na primeira linha e as tabelas '## Aplicado pelo Arquiteto', '## Pedidos aos donos' (a última coluna é o dono: PO, UX, SM ou QA) e '## Sem mudança', com o caminho de cada documento entre crases na primeira coluna. O run.ps1 confere no git cada documento da primeira tabela, leva os pedidos aos donos e faz o commit.$sddTxt Não faça commit. Volte em até 15 linhas.`""
        exit 0
    }
    # v3.59.2 (R12): a consolidação "feita" é conferida, os pedidos chegam aos donos e os documentos vão a um commit próprio.
    $dc = Get-DocsCheck $S; $rows = Get-ConsolidationRows (Read-Text $cons); $docGaps = @()
    if (-not $rows.HasArch) {
        if (-not $dc.format_redo) {
            $dc.format_redo = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: consolidação fora do modelo — o docs-consolidation.md não tem a tabela '## Aplicado pelo Arquiteto' (o run.ps1 não confere nem versiona o que não consegue ler)"
            Say 'A atualização da documentação foi registrada num formato que não consigo conferir; o Arquiteto vai reescrever o registro.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"Reescreva .team-project/sprints/$n/docs-consolidation.md no modelo roles/architect/templates/docs-consolidation.md do plugin, sem mudar o conteúdo: '## Aplicado pelo Arquiteto', '## Pedidos aos donos' (dono na última coluna) e '## Sem mudança', com o caminho de cada documento entre crases na primeira coluna. Não edite o SDD. Volte em até 5 linhas.`""
            exit 0
        }
        $docGaps += 'o docs-consolidation.md segue fora do modelo: os documentos do Arquiteto não foram conferidos'
    }
    # v3.67.0: consolidação "feita" sem linha de uma Task do SDD aberta — o Arquiteto volta uma vez para incluí-la.
    $consText = Read-Text $cons
    $sddNoRow = @($sddOpen | Where-Object { $cp = Get-ConsolidationTaskPaths $consText $_.Id; -not ($cp.Arch.Count + $cp.Req.Count) })
    if ($sddNoRow.Count -and -not $dc.commit) {
        if (-not $dc.sdd_redo) {
            $dc.sdd_redo = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: consolidação sem as linhas da Task do SDD — $(($sddNoRow | ForEach-Object { $_.Id }) -join ', ') (Arquiteto, uma vez)"
            Say 'A atualização da documentação ficou sem a parte das funcionalidades novas do sprint; o arquiteto vai completá-la.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"Em .team-project/sprints/$n/docs-consolidation.md faltam as linhas das Tasks do SDD.$sddTxt Acrescente as linhas, aplique o que é seu, e mantenha o resto do registro. Não faça commit. Volte em até 10 linhas.`""
            exit 0
        }
        $docGaps += "Task do SDD sem linha na consolidação: $(($sddNoRow | ForEach-Object { $_.Id }) -join ', ')"
    }
    $since = Get-SprintStart $S
    # Depois do commit, a conferência já foi feita: vale o que ficou registrado (o next seguinte não reconfere o versionado).
    $unchanged = if ($dc.commit) { @($dc.arch_gaps) } else { @($rows.Arch | Where-Object { -not (Test-DocChangedInSprint $_ $since) }) }
    if ($unchanged.Count) {
        if (-not $dc.arch_redo) {
            $dc.arch_redo = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: consolidação declarada sem mudança no disco — $($unchanged -join ', ') (nem alteração pendente nem commit desde $since)"
            Say 'A documentação foi dada como atualizada, mas alguns documentos não mudaram; o Arquiteto vai conferir.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"No .team-project/sprints/$n/docs-consolidation.md, a tabela '## Aplicado pelo Arquiteto' cita $($unchanged -join ', '), que não mudaram no sprint (git). Para cada um: aplique a mudança no documento, ou mova a linha para '## Sem mudança' com o motivo. Não faça commit. Volte em até 5 linhas.`""
            exit 0
        }
        $docGaps += "declarado pelo Arquiteto e sem mudança no disco: $($unchanged -join ', ')"
    }
    # Pedidos aos donos: a impressão (git hash-object) de cada documento ao ver o pedido; aplicado = a impressão mudou.
    $changedBase = $false
    foreach ($q in $rows.Req) { if (-not $dc.base.ContainsKey($q.Path)) { $dc.base[$q.Path] = (Get-DocHash $q.Path); $changedBase = $true } }
    if ($changedBase) { Set-DocsCheck $S $dc }
    foreach ($grp in @($rows.Req | Group-Object Owner)) {
        $own = [string]$grp.Name
        $open = @($grp.Group | Where-Object { (Get-DocHash $_.Path) -eq [string]$dc.base[$_.Path] } | ForEach-Object { $_.Path } | Select-Object -Unique)
        if (-not $open.Count) { continue }
        $role = Get-RoleByOwnerName $own   # v3.66.0: o papel pelo nome do dono, do hooks/ownership.json (fonte única)
        if ($role -and -not $dc.dispatched.ContainsKey($own)) {
            $dc.dispatched[$own] = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
            Out "PRÓXIMA AÇÃO: pedidos da consolidação ao dono $own — $($open -join ', ') (R12: o Arquiteto pediu, ninguém aplicou ainda)"
            Say "A documentação de responsabilidade do $own precisa ser atualizada com o que foi entregue no sprint."
            Out "  $(Get-AgentLine $role)"
            Out "  prompt: `"Aplique os pedidos ao $own da tabela '## Pedidos aos donos' de .team-project/sprints/$n/docs-consolidation.md nos documentos $($open -join ', '). Pedido que não procede: diga o motivo na volta (ele vai à Review). Não faça commit. Volte em até 10 linhas.`""
            exit 0
        }
        $docGaps += "pedido ao $own não aplicado: $($open -join ', ')$(if (-not $role) { " (dono '$own' sem papel no time)" })"
    }
    if (-not $dc.commit) {
        $docPaths = @(@($rows.Arch) + @($rows.Req | ForEach-Object { $_.Path }))
        $cm = Save-DocsCommit $docPaths $n
        Out $cm.Line
        if ($cm.Sha) { $dc.commit = $cm.Sha; $dc.arch_gaps = @($unchanged); Set-DocsCheck $S $dc; if ($cm.Sha -ne '-') { Add-RunLog $S $n "S$n" 'commit da consolidação dos documentos vivos (R12)' $cm.Line.Trim() "sprints/$n/docs-consolidation.md" } }
    }
    # v3.67.0: a Task do SDD fecha pela consolidação — com o commit feito e todas as linhas dela aplicadas (o documento do
    # Arquiteto mudou no sprint; o pedido ao dono mudou o documento depois de aparecer), o close.ps1 -Apply a marca ✅. Linha
    # pendente: a Task vai a 🔴 e a pendência vai à Review, como os outros documentos vivos.
    if ($dc.commit) {
        foreach ($st in $sddOpen) {
            $cp = Get-ConsolidationTaskPaths $consText $st.Id
            if (-not ($cp.Arch.Count + $cp.Req.Count)) { continue }
            $pend = @(@($cp.Arch | Where-Object { @($dc.arch_gaps) -contains $_ }) + @($cp.Req | Where-Object { $dc.base.ContainsKey($_) -and (Get-DocHash $_) -eq [string]$dc.base[$_] }))
            if ($pend.Count) {
                if ($st.Mark -ne $redMk) {
                    $mk = Invoke-Child 'mark.ps1' @('-Task', $st.Id, '-To', 'blocked', '-Reason', "SDD não aplicado na consolidação: $($pend -join ', ')", '-Cause', 'outside', '-Decision', 'a consolidação voltou sem aplicar o SDD (run.ps1 next)', '-By', 'sessão (run.ps1 next — Task do SDD)', '-Root', $Root)
                    if ($mk.Code -eq 0) { Out "  $((($mk.Out -split "`r?`n") | Where-Object { $_ -match '^mark:' } | Select-Object -First 1))" }
                }
                $docGaps += "Task do SDD $($st.Id) com documento não aplicado: $($pend -join ', ')"
                continue
            }
            $cl = Invoke-Child 'close.ps1' @('-Task', $st.Id, '-Apply', '-Root', $Root)
            if ($cl.Code -eq 0) { Out "  $($st.Id) (Task do SDD da $($st.Story)) ✅ — fechada pela consolidação"; Add-RunLog $S $n $st.Id 'Task do SDD fechada pela consolidação dos documentos vivos (R12)' "linhas aplicadas: $((@($cp.Arch) + @($cp.Req)) -join ', ')" "sprints/$n/docs-consolidation.md" }
            else { $docGaps += "Task do SDD $($st.Id) não fechou no close.ps1: $((($cl.Out -split "`r?`n") | Where-Object { $_ -match 'Não fecha|falhou' } | Select-Object -First 1))" }
        }
    }
    if ($docGaps.Count -and -not $dc.gaps_logged) {
        $dc.gaps_logged = (Get-Date -Format 'yyyy-MM-dd HH:mm'); Set-DocsCheck $S $dc
        Add-RunLog $S $n "S$n" 'documentos vivos: pendência que vai à Review (R12)' ($docGaps -join ' · ') "sprints/$n/docs-consolidation.md"
    }
    # v3.81.4: a consolidação pode ter fechado nesta mesma passada, com a Review já autorizada ou em curso
    $rvS = Get-ReviewState $Root $S $n
    if ($rvS.State -ne 'none') { Write-ReviewUnderway $rvS $n; exit 0 }
    Set-AskRoute $Root 'review' "S$n" 'fim da fila: formulário de autorização da Review'
    # v3.67.12: parada (a) — o run termina aqui, e o marcador sai pelo next (antes, pela sessão, que não o fazia). A rota da
    # Review vale sem ele (G24: rota não usada passa).
    $arF = Get-Marker $Root '.active-run'
    if ($null -ne $arF -and [string]$arF.trilha -eq 'sprint') { Remove-Item -LiteralPath (Join-Path $tp '.active-run') -Force -ErrorAction SilentlyContinue; Out "run: fim da fila — run ativo encerrado pelo next (.active-run apagado)" }
    Out "PRÓXIMA AÇÃO: fim da fila — formulário de autorização da Review ($(Get-RunbookRef 'Ao fim da fila')), no formato do H1: o problema simples, um exemplo, as opções e 'Pedir mais contexto' por último."
    if ($docGaps.Count) { Out "  documentos vivos com pendência (R12) — diga no formulário da Review, em palavras simples: $($docGaps -join ' · ')" }
    $ocF = Get-PluginOccurrenceNote $Root $S $n; if ($ocF) { Out "  para a Review (não neste formulário): $ocF" }   # v3.81.5
    Say 'Sprint concluído e revisado. Vou pedir sua autorização para a apresentação do que foi feito (Review).'
    exit 0
} catch {
    [Console]::Error.WriteLine("run: erro — $($_.Exception.Message)")
    exit 2
}
